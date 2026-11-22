#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""SK KÖK ZEMİNİ — yönlendiriciden ya da dünyadan açılan her SK ekranı zeminini kendi çizer.

═══ NİYE VAR (X76 D4 · X79, 2026-11-09) ════════════════════════════════════
`SKPaketlerKoku` zemin çizmiyordu: Packs karesi 0,0,0, kardeşleri `rdlZemin`
4,24,35. Hiçbir nöbet görmedi, çünkü eksik olan bir satırdı; açık tema nöbeti
yanlış zemini sayar, olmayan zemini saymaz. Ekran zemini rol kuralıdır.

K1 · Kök listesi iki kaynaktan çıkar: `MainFlowRouter.destinationView` ve
     `SKDunyaKoku.ekran`. Parametreyle bağlananlar (`SKYollar(cipa:)`,
     `SKTerminalKoku(mod:)`) da listededir.
K2 · Her kök (View olan SK struct'ı) gövdesinde tam zemin taşır:
     `.skM3KokZemini()`, `.background(Color.rdlZemin)`,
     `Color.rdlZemin.ignoresSafeArea()` ya da `.skKabukSayfasi(...)`.
     Saydam zemin (`.opacity`) ve yorum satırı SAYILMAZ.
K3 · İki ortak yardımcı gerçekten zemin çizer: `skM3KokZemini` rdlZemin'i,
     `skKabukSayfasi` (SKKabukSayfaDavranisi) skM3KokZemini'yi çağırır.
K4 · VAKUM: kaynak yoksa, kök bulunamıyorsa, liste tabanın altındaysa ya da
     çapa kökler listede değilse KIRMIZI.

SINIR: statik sayımdır. Zeminin struct gövdesinde olduğunu görür; en dış
katmanda ve her dalda çizildiğini görmez. Onu kare ölçer.

Mutasyon: `tools/numbers/sk_kok_zemin_mutasyon.py`.
"""
import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_KOK_ZEMIN_KOK") or Path(__file__).resolve().parents[2])
KAYNAK = KOK / "CryptoHighway"
YONLENDIRICI = KAYNAK / "Routing/MainFlowRouter.swift"
DUNYA = KAYNAK / "SK/Kabuk/SKDunyaKoku.swift"

KOK_TABANI = 33
CAPALAR = ("SKPaketlerKoku", "SKTerminalKoku", "SKYollar", "SKDersOynatici", "SKEnvanterKoku")
ZEMIN = re.compile(
    r"\.skM3KokZemini\(\)"
    r"|\.skKabukSayfasi\("
    r"|\.background\(\s*Color\.rdlZemin\s*(?:\)|\.ignoresSafeArea)"
    r"|\bColor\.rdlZemin\.ignoresSafeArea\("
)
UST_DUZEY = re.compile(
    r"(?m)^(?:(?:private|fileprivate|public|internal|final) )*(?:struct|extension|class|enum|func) "
)


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", "", metin, flags=re.S)
    return re.sub(r"(?m)(?<![:\"])//.*$", "", metin)


def blok(metin: str, bas: int) -> str:
    """`bas`tan sonraki ilk `{ ... }` bloğu; dize içi parantezler atlanır."""
    i, derinlik, dizede = metin.find("{", bas), 0, False
    if i < 0:
        return ""
    for j in range(i, len(metin)):
        c = metin[j]
        if c == '"' and metin[j - 1] != "\\":
            dizede = not dizede
        elif not dizede and c == "{":
            derinlik += 1
        elif not dizede and c == "}":
            derinlik -= 1
            if derinlik == 0:
                return metin[i : j + 1]
    return metin[i:]


def main() -> int:
    if not YONLENDIRICI.is_file() or not DUNYA.is_file():
        print("🔴 K4 · VAKUM — yönlendirici ya da SKDunyaKoku yok; ölçülecek kök yok.")
        return 1
    dosyalar = {p: yorumsuz(p.read_text(encoding="utf-8")) for p in KAYNAK.rglob("*.swift")}
    yon, dun = dosyalar[YONLENDIRICI], dosyalar[DUNYA]
    yi, di = yon.find("func destinationView"), dun.find("private var ekran")
    if yi < 0 or di < 0:
        print("🔴 K4 · VAKUM — `destinationView` ya da `ekran` bulunamadı; kök listesi çıkarılamaz.")
        return 1
    desen = r"\b(SK[A-Z]\w*)\s*\("
    adlar = set(re.findall(desen, blok(yon, yi))) | set(re.findall(desen, blok(dun, di)))

    gorunum, hata = {}, []
    for ad in sorted(adlar):
        tanim = None
        for yol, metin in dosyalar.items():
            m = re.search(r"(?m)^(?:(?:private|fileprivate|public) )?struct " + ad + r"\b([^{]*)\{", metin)
            if m:
                tanim = (yol, m, metin)
                break
        if tanim is None:
            # #474: `SKMod(rawValue:)` gibi enum kurucusu kök değildir (dal koşulu, View değil).
            if any(re.search(r"(?m)^(?:(?:private|fileprivate|public) )?enum " + ad + r"\b", t)
                   for t in dosyalar.values()):
                continue
            hata.append(f"{ad}: struct bulunamadı (yönlendirici çağırıyor)")
            continue
        yol, m, metin = tanim
        if not re.search(r"\bView\b", m.group(1)):
            continue  # kök değil, veri tipi (ör. SKCip)
        ust = UST_DUZEY.search(metin, m.end())
        gorunum[ad] = (yol, metin[m.start() : ust.start() if ust else len(metin)])

    eksik_capa = [c for c in CAPALAR if c not in gorunum]
    if eksik_capa or len(gorunum) < KOK_TABANI:
        print(f"🔴 K4 · VAKUM — {len(gorunum)} kök (taban {KOK_TABANI}), eksik çapa: {eksik_capa or 'yok'}.")
        return 1

    for ad, (yol, govde) in sorted(gorunum.items()):
        if not ZEMIN.search(govde):
            hata.append(f"{ad}: zemin yok · {yol.relative_to(KOK)} → `.skM3KokZemini()`")

    tum = "\n".join(dosyalar.values())
    m3 = re.search(r"func skM3KokZemini\(\)", tum)
    if not m3 or not re.search(r"\.background\(\s*Color\.rdlZemin\s*\)", blok(tum, m3.start())):
        hata.append("skM3KokZemini: rdlZemin çizmiyor")
    ks = re.search(r"struct SKKabukSayfaDavranisi\b", tum)
    if not ks or ".skM3KokZemini()" not in blok(tum, ks.start()):
        hata.append("skKabukSayfasi: SKKabukSayfaDavranisi skM3KokZemini çağırmıyor")

    if hata:
        for h in hata:
            print(f"  🔴 {h}")
        print(f"🔴 SK KÖK ZEMİNİ KIRILDI — {len(hata)} ihlal / {len(gorunum)} kök.")
        return 1
    print(f"✅ SK KÖK ZEMİNİ TUTUYOR — {len(gorunum)} kök zeminini çiziyor, 2 ortak yardımcı doğrulandı.")
    return 0


sys.exit(main())
