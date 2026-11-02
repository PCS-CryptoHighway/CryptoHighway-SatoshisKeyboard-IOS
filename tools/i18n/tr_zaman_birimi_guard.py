#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
TR ZAMAN BİRİMİ NÖBETİ — TR ekranda süre/aralık birimi SN · DK · SA · GÜN, tek harf yok
(iOS KUYRUK-549, 2026-11-02 · DERSLER KARAR 58 d)

═══ NEDEN ═════════════════════════════════════════════════════════════════
KUYRUK kartı: Manipulation piyasa kartının çipi `sk.m3.piyasa.grafik.1sa`
TR'de «1S» yazıyordu — TR'de «s» ürünün başka yerinde saniyedir («60 s»),
KARAR 58 d tek harfi yasaklar (Train emsali `SKTrainZaman.aralik` «15DK» ·
«1SA»). Rol taraması (bir örnek → aynı roldeki her yer) aynı sınıftan altı
yer daha buldu: `7d` «7g» · `pro.stats.travers24h` «24s» · `fight.dojo.kataLine`
«%ds» · `sk.train.ikiplan.gun` «%1$@g» · `arena.result.void` «60 s» ve klasik
grafik aralık tuşları (`TimeButtons`) TR'de ham EN jeton «1m · 1h · 1D · 1W».
`tr_k6_etiket_guard` Y4 yalnız Swift'teki enterpolasyonu görür; tablo
değerini ve tuş etiketini görmüyordu.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  Z1 TABLO — `tr.lproj` her `.strings` ve `.stringsdict` değerinde sayı ya da
     sayı yer tutucusu (`%d` · `%1$@` · `{{p1}}`) ardından tek harf birim
     (s · g · h · d · m, büyük/küçük) → 🔴. İzinli (KARAR 58 d'nin kendi
     istisnaları, `IZINLI`): gold «+%dg» ve arena «G · B · M». Server aynası
     anahtar (`SERVER_BEKLIYOR`) Server düzeltene dek bugünkü baytıyla bekler.
     Bayat izin (anahtar yok ya da artık isabet değil) → 🔴.
  Z2 TUŞ ETİKETİ — `TimeButtons.swift` saf blok (`GRAFIK-ARALIGI-ETIKETI-SAF`)
     swiftc ile derlenir; `MarketIntervals` (tick + uzun) her aralık için
     (Süre `1s` ve Tümü `ALL` tablodan, dışarıda): TR etiket
     `^\\d+(SN|DK|SA|GÜN|AY)$`, EN etiket aralığın kendisi (`7D` → `1W`).
  Z3 KABLO — `TimeButtons.displayLabel` saf işlevi uygulamanın diliyle
     çağırır (`AppLocale.paraDili == .tr`); Manipulation çipi
     `sk.m3.piyasa.grafik.1sa` TR «1SA», `5dk` «5DK» (Train «1SA» ile aynı söz).
  V  VAKUM — TR tablosu < 30 dosya ya da < 5000 satır, Z2 < 6 vaka → ölçülemedi (🔴).

Mutasyon sınavı: `python3 tools/i18n/tr_zaman_birimi_mutasyon.py`.
Koşu: python3 tools/i18n/tr_zaman_birimi_guard.py
"""
import plistlib
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TR = KOK / "CryptoHighway/Localization/tr.lproj"
TUS = KOK / "CryptoHighway/Components/CryptoMarket/TimeButtons.swift"
ARALIK = KOK / "CryptoHighway/Extensions&Enums/MarketIntervals.swift"

# KARAR 58 d: «gold "+%dg" ve arena "G · B · M" kalır».
IZINLI = {
    "daily.waiting": "gold +%dg (KARAR 58 d)",
    "quest.claimGold": "gold +%dg (KARAR 58 d)",
    "mf.games.gold": "gold +%dg (KARAR 58 d)",
    "arena.record": "arena G · B · M (KARAR 58 d)",
}
CIP = {"sk.m3.piyasa.grafik.1sa": "1SA", "sk.m3.piyasa.grafik.5dk": "5DK"}
# Server aynası (`sk_i18n_ayna_guard`): bu iki TR değer Server kataloğundan gelir (`m3:piyasa.grafik.1sa`,
# `train:ikiplan.gun`); iOS kendi baytını yazamaz. Server dilimi KARAR 58 d düzeltmesini yazıp ayna
# taşıyana dek BUGÜNKÜ bayt birebir burada bekler; değer değişirse satır BAYAT (🔴) → sil.
# Beklenen Server baytı: «1SA» · «%1$@ gün %2$@» (Onay adayı, KUYRUK-549).
# 2026-11-02 · Server e59fa696 KARAR 58 d düzeltmesini yazdı, ayna taşıdı («1SA» · «%1$@ gün %2$@») → bekleyiş boşaldı.
SERVER_BEKLIYOR: dict[str, str] = {}

SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)+)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;', re.M)
TEK_HARF = re.compile(r'(?:(?<![^\W_])(?<!%)\d+(?:[.,]\d+)?|%(?:\d+\$)?(?:ll|l)?[d@i]|\{\{\w+\}\})'
                      r' ?([sSgGhHdDmM])(?![^\W_])')
TR_ETIKET = re.compile(r"^\d+(SN|DK|SA|GÜN|AY)$")
SAF = re.compile(r"// GRAFIK-ARALIGI-ETIKETI-SAF:BAS\n(.*?)// GRAFIK-ARALIGI-ETIKETI-SAF:SON", re.S)
KABLO = "GrafikAraligiEtiketi.displayLabel(for: interval, tr: AppLocale.paraDili == .tr)"


def degerler():
    """(dosya, anahtar, değer) — `.strings` satırları ve `.stringsdict` içindeki her dize."""
    out = []
    for f in sorted(TR.glob("*.strings")):
        out += [(f.name, k, v) for k, v in SATIR.findall(f.read_text(encoding="utf-8"))]

    def gez(o):
        if isinstance(o, dict):
            for x in o.values():
                yield from gez(x)
        elif isinstance(o, str):
            yield o
    for f in sorted(TR.glob("*.stringsdict")):
        for k, o in plistlib.loads(f.read_bytes()).items():
            out += [(f.name, k, v) for v in gez(o)]
    return out


def bilinen():
    s = ARALIK.read_text(encoding="utf-8")
    liste = []
    for ad in ("tick", "uzun"):
        m = re.search(r"static let " + ad + r": \[String\] = \[([^\]]*)\]", s)
        liste += re.findall(r'"([^"]+)"', m.group(1)) if m else []
    return [a for a in liste if a not in ("1s", "ALL")]


def etiketler(araliklar, kirmizi):
    m = SAF.search(TUS.read_text(encoding="utf-8"))
    if not m:
        kirmizi.append("Z2 saf blok yok: GRAFIK-ARALIGI-ETIKETI-SAF")
        return {}
    probe = "import Foundation\n" + m.group(1) + "\nfor a in CommandLine.arguments.dropFirst() {\n" \
        '    print(a + "\\t" + GrafikAraligiEtiketi.displayLabel(for: a, tr: false) + "\\t" + ' \
        'GrafikAraligiEtiketi.displayLabel(for: a, tr: true))\n}\n'
    with tempfile.TemporaryDirectory() as d:
        kaynak, ikili = Path(d) / "p.swift", Path(d) / "p"
        kaynak.write_text(probe, encoding="utf-8")
        r = subprocess.run(["xcrun", "swiftc", "-O", str(kaynak), "-o", str(ikili)], capture_output=True, text=True)
        if r.returncode != 0:
            kirmizi.append("Z2 swiftc derlemedi: " + r.stderr.strip()[:300])
            return {}
        r = subprocess.run([str(ikili)] + araliklar, capture_output=True, text=True)
    return {a: (en, tr) for a, en, tr in (l.split("\t") for l in r.stdout.splitlines())}


def main():
    kirmizi = []
    tum = degerler()
    dosya = len(list(TR.glob("*.strings"))) + len(list(TR.glob("*.stringsdict")))

    # Z1
    isabet = set()
    for f, k, v in tum:
        if k in SERVER_BEKLIYOR:
            if v != SERVER_BEKLIYOR[k]:
                kirmizi.append(f"Z1 BAYAT Server bekleyişi: {k} = «{v}» (beklenen bugünkü «{SERVER_BEKLIYOR[k]}») — "
                               f"Server yazdıysa SERVER_BEKLIYOR satırını sil")
            continue
        if TEK_HARF.search(v):
            isabet.add(k)
            if k not in IZINLI:
                kirmizi.append(f"Z1 tek harf süre birimi: {f} {k} = «{v[:70]}» → SN · DK · SA · GÜN (KARAR 58 d)")
    for k in sorted(set(IZINLI) - isabet):
        kirmizi.append(f"Z1 BAYAT izin: {k} artık isabet değil (ya da yok) — IZINLI'dan sil")

    # Z2
    araliklar = bilinen()
    sonuc = etiketler(araliklar, kirmizi)
    for a in araliklar:
        if a not in sonuc:
            kirmizi.append(f"Z2 {a}: etiket üretilmedi")
            continue
        en, tr = sonuc[a]
        if en != ("1W" if a == "7D" else a):
            kirmizi.append(f"Z2 EN {a} → «{en}» (beklenen {'1W' if a == '7D' else a}; EN değişmez)")
        if not TR_ETIKET.match(tr):
            kirmizi.append(f"Z2 TR {a} → «{tr}» (SN · DK · SA · GÜN · AY, tek harf yok)")

    # Z3
    tus = TUS.read_text(encoding="utf-8")
    govde = re.search(r"private func displayLabel\(for interval: String\) -> String \{(.*?)\n    \}", tus, re.S)
    if not govde or KABLO not in govde.group(1):
        kirmizi.append("Z3 TimeButtons.displayLabel saf etiketi uygulamanın diliyle çağırmıyor")
    tablo = {k: v for f, k, v in tum if f == "Localizable.strings"}
    for k, beklenen in CIP.items():
        if tablo.get(k) != beklenen and tablo.get(k) != SERVER_BEKLIYOR.get(k):
            kirmizi.append(f"Z3 çip {k} = «{tablo.get(k)}» (beklenen «{beklenen}», Train 1SA emsali)")

    # V
    if dosya < 30 or len(tum) < 5000 or len(sonuc) < 6:
        kirmizi.append(f"V VAKUM: {dosya} dosya · {len(tum)} değer · {len(sonuc)} tuş etiketi — ölçülemedi")

    if kirmizi:
        print(f"🔴 tr_zaman_birimi: {len(kirmizi)} ihlal")
        for s in kirmizi:
            print("  · " + s)
        return 1
    ornek = " · ".join(sonuc[a][1] for a in araliklar)
    print(f"✅ tr_zaman_birimi: Z1 {len(tum)} TR değer, tek harf 0 (izinli {len(IZINLI)}, Server bekliyor {len(SERVER_BEKLIYOR)}) · "
          f"Z2 {len(sonuc)} tuş TR {ornek} · EN birebir · Z3 kablo + çip 1SA/5DK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
