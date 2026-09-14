#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — YAZI ROLÜ (G7/G10 · görsel authenticity)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
The Reader (2026-09-13): *"baştan sonra kopuk bir deneyim veriyor."*

Dört alfabe ölçeğe çekildikten SONRA (yarıçap 21→9 · punto 41→20 · boşluk
64→13 · harf aralığı 20→6) geriye asıl kusur kaldı ve o bir SAYI kusuru
değildi:

    ⚠ Oyunun 5 gerçek yazı ROLÜ var ama mono ailesinde 22 ayrı İMZA vardı.
      Kopukluk "çok imza" değil, imzaların role KARŞILIK GELMEMESİYDİ.
      Oyuncunun gözü "bu şekil şu anlama gelir" diye ÖĞRENEMİYOR.

Süpürge: **75 saha · 15 dosya · 22 imza → 5 rol** (`.rdlYazi(_:)`).

═══ YASALAR ════════════════════════════════════════════════════════════════
  R1  ROL SİLİNMEZ. `RDLYaziRolu` beş rolü de taşır (bolum · satir · eylem
      · ad · mantra). Biri sessizce kaybolursa çağıranlar derlenmez ama
      DAHA ÖNCE biri "sadeleştirme" diye rolü ezip hepsini tek reçeteye
      bağlayabilir — o zaman kopukluk geri gelir, kimse görmez.
  R2  KASA ROLE BAĞLIDIR. `.bolum` `.satir` `.eylem` BÜYÜK harfe çevrilir;
      `.ad` ve `.mantra` DOKUNULMAZ (bir ad ve bir vecize CÜMLEDİR).
  R3  KASA YERELE DUYARLI YAPILIR. Bileşende `.uppercased()` GEÇMEZ —
      Türkçe'de `i → I` (noktasız) üretirdi. (hüküm 21.179)
  R4  ELLE KURULAN MONO EYEBROW ARTMAZ. Bileşen dışında kalan mono
      `Text + ağır punto(8-11) + tracking` bitişik ikilisi `MONO_TABAN`ı
      aşamaz.
      ⚠ INTER ailesi bu sayıya GİRMEZ ve bu KASITLIDIR: metinleri ölçüldü
        (`barter.sheet.title` · `clash.lobby.title` · `friends.gift.cta` ·
        `lfa.drop.locked.banner`) — bunlar BAŞLIK ve CTA'dır, eyebrow
        DEĞİL. Mono'ya çevirmek gerçek rolleri yok ederdi.

═══ VAKUM ══════════════════════════════════════════════════════════════════
  V1  `RDLYazi.swift` yoksa ölçülecek bir dil yoktur → kırmızı.
  V2  Hiç `rdlYazi(` çağrısı yoksa süpürge YAPILMAMIŞTIR; "0 elle kurulan"
      o zaman iyi haber değil KÖRLÜKTÜR.
  V3  ÇIPA: `fikstur/YaziRoluFiksturu.swift.ornek` elle kurulmuş bir mono
      eyebrow taşır. Sayımda görünmezse R4 taraması kördür.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Bir rolün DOĞRU seçildiğini söylemez; rol ADLARININ kaynakta yazılı
    olduğunu ve kasanın role bağlı kaldığını sayar. Eşleşmenin kendisi
    `karne/rol-eslesme.txt`te satır satır denetlenebilir (51'i anahtar
    adından okundu, 24'ü puntodan TAHMİN edildi ve öyle işaretlendi).
  · Inter ailesi ölçülmez (yukarıdaki gerekçe).
  · Bitişik OLMAYAN (`.font` ile `.tracking` arasına başka satır giren)
    sahalar sayılmaz — 654 `.tracking` kullanımının tamamı taranmaz.
"""

from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
BILESEN = KAYNAK / "Extensions&Enums/RDLYazi.swift"
CIPA = Path(__file__).resolve().parent / "fikstur/YaziRoluFiksturu.swift.ornek"

ROLLER = ("bolum", "satir", "eylem", "ad", "mantra")
BUYUK_ROLLER = ("bolum", "satir", "eylem")
DOKUNULMAZ_ROLLER = ("ad", "mantra")
MONO_TABAN = 6          # ÖLÇÜLDÜ 2026-09-14, süpürgeden SONRA (81 idi)

BITISIK = re.compile(
    r"\.font\(\s*\.monoOlcekli\(\s*normalize\((?P<punto>\d+)\)"
    r"[^\n]*?weight:\s*\.(?P<agirlik>black|bold|semibold|heavy)\s*\)\s*\)[ \t]*\n"
    r"[ \t]*\.tracking\((?P<tr>-?\d+(?:\.\d+)?)\)",
)


def suz(t: str) -> str:
    """ÖNCE satır yorumu, SONRA blok (2026-09-13 dersi)."""
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def elle_kurulan(kokler: list[Path]) -> tuple[Counter, list[str]]:
    imza: Counter = Counter()
    yer: list[str] = []
    for kk in kokler:
        dosyalar = sorted(kk.rglob("*.swift")) if kk.is_dir() else [kk]
        for p in dosyalar:
            if p.resolve() == BILESEN.resolve():
                continue            # bileşenin KENDİ reçetesi sayılmaz
            try:
                t = suz(p.read_text(encoding="utf-8"))
            except (OSError, UnicodeDecodeError):
                continue
            for m in BITISIK.finditer(t):
                punto = int(m.group("punto"))
                if not (8 <= punto <= 11):
                    continue
                imza[(punto, m.group("agirlik"), float(m.group("tr")))] += 1
                satir = t[:m.start()].count("\n") + 1
                try:
                    ad = p.relative_to(KOK)
                except ValueError:
                    ad = p.name
                yer.append(f"{ad}:{satir}")
    return imza, yer


def main() -> int:
    rapor = "--rapor" in sys.argv

    # ── V1 ───────────────────────────────────────────────────────────────
    if not BILESEN.exists():
        print(f"🔴 VAKUM V1 — bileşen YOK: {BILESEN.relative_to(KOK)}")
        print("   Ölçülecek bir dil yok; 'elle kurulan 0' burada iyi haber DEĞİL.")
        return 1
    kaynak = BILESEN.read_text(encoding="utf-8")
    govde = suz(kaynak)

    # ── V2 ───────────────────────────────────────────────────────────────
    kullanim = 0
    kullanan_dosya = 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        try:
            t = suz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError):
            continue
        n = len(re.findall(r"\.rdlYazi\(", t))
        if n:
            kullanim += n
            kullanan_dosya += 1
    if kullanim == 0:
        print("🔴 VAKUM V2 — hiç `.rdlYazi(` çağrısı YOK; süpürge yapılmamış.")
        return 1

    # ── V3 ───────────────────────────────────────────────────────────────
    if not CIPA.exists():
        print(f"🔴 VAKUM V3 — çıpa yok: {CIPA}")
        return 1
    c_imza, _ = elle_kurulan([CIPA])
    if not c_imza:
        print("🔴 VAKUM V3 — ÇIPADA elle kurulmuş mono eyebrow GÖRÜLMEDİ. R4 taraması kör.")
        return 1

    imza, yer = elle_kurulan([KAYNAK])
    elle = sum(imza.values())

    print(f"ⓘ YAZI ROLÜ: `.rdlYazi(` **{kullanim} çağrı · {kullanan_dosya} dosya**")
    print(f"   elle kurulan MONO eyebrow: {elle} (taban {MONO_TABAN}) · "
          f"{len(imza)} imza")
    print(f"   çıpa görüldü: {sorted(c_imza)} ✓")
    print("   ⚠ INTER ailesi bu sayıya GİRMEZ (başlık/CTA, eyebrow değil) · "
          "bitişik olmayan sahalar taranmaz")
    if rapor and imza:
        print("\n   ── elle kalanlar ──")
        for y in yer:
            print(f"   · {y}")

    kirmizi = False

    # ── R1 ───────────────────────────────────────────────────────────────
    eksik = [r for r in ROLLER if not re.search(rf"\bcase {r}\b", govde)]
    if eksik:
        print(f"🔴 R1 ROL SİLİNMİŞ: {' · '.join(eksik)}")
        print("   Rolleri tek reçeteye ezmek kopukluğu geri getirir.")
        kirmizi = True

    # ── R2 ───────────────────────────────────────────────────────────────
    m = re.search(r"var kasa:[^\n]*\n(?P<govde>(?:.*\n)*?\s*\}\s*\n)", govde)
    if not m:
        print("🔴 R2 — `var kasa` bulunamadı; kasa artık role bağlı DEĞİL.")
        kirmizi = True
    else:
        kasa = m.group("govde")
        buyuk_satir = next((s for s in kasa.splitlines() if ".uppercase" in s), "")
        nil_satir = next((s for s in kasa.splitlines()
                          if "return nil" in s), "")
        # `.uppercase` dönen dalda BÜYÜK roller, `nil` dönen dalda
        # DOKUNULMAZ roller olmalı. Dallar `case a, b, c:` biçiminde.
        def dal_rolleri(satirlar: list[str], hedef: str) -> set[str]:
            bulunan: set[str] = set()
            son_case: list[str] = []
            for s in satirlar:
                cm = re.match(r"\s*case\s+(.+?):", s)
                if cm:
                    son_case = re.findall(r"\.(\w+)", cm.group(1))
                if hedef in s and son_case:
                    bulunan |= set(son_case)
            return bulunan

        satirlar = kasa.splitlines()
        buyuk = dal_rolleri(satirlar, ".uppercase")
        dokunulmaz = dal_rolleri(satirlar, "return nil")
        if set(BUYUK_ROLLER) != buyuk:
            print(f"🔴 R2 BÜYÜK-HARF ROLLERİ KAYDI: beklenen {set(BUYUK_ROLLER)} · "
                  f"bulunan {buyuk or 'hiç'}")
            kirmizi = True
        if set(DOKUNULMAZ_ROLLER) != dokunulmaz:
            print(f"🔴 R2 DOKUNULMAZ ROLLER KAYDI: beklenen {set(DOKUNULMAZ_ROLLER)} · "
                  f"bulunan {dokunulmaz or 'hiç'}")
            print("   Bir AD ya da bir VECİZE büyütülürse bağırır ve anlamı bozulur.")
            kirmizi = True
        _ = (buyuk_satir, nil_satir)

    # ── R3 ───────────────────────────────────────────────────────────────
    if ".uppercased(" in govde:
        print("🔴 R3 `.uppercased()` KULLANILMIŞ — yerele duyarlı DEĞİL.")
        print("   Türkçe'de `i → I` (noktasız) üretir: `İSTATİSTİK` değil `ISTATISTIK`.")
        print("   Doğrusu `.textCase(.uppercase)` (hüküm 21.179).")
        kirmizi = True

    # ── R4 ───────────────────────────────────────────────────────────────
    if elle > MONO_TABAN:
        print(f"🔴 R4 ELLE KURULAN MONO EYEBROW MANDALI KIRILDI: {elle} > {MONO_TABAN}")
        for y in yer[:12]:
            print(f"   · {y}")
        kirmizi = True
    elif elle < MONO_TABAN:
        print(f"🟢 R4 MANDAL SIKILABİLİR: {elle} < {MONO_TABAN}")

    return 1 if kirmizi else 0


sys.exit(main())
