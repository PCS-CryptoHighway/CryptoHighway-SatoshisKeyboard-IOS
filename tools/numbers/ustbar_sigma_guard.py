#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — ÜST ÇUBUK SIĞMASI (sk-ustbar-sigma, 2026-10-08; Blok 27)

═══ NEDEN VAR ══════════════════════════════════════════════════════════════
Kare `karne/ustbar-h2o-entegre/01-ustbar-terminal-tr.png` (402 pt): üst
çubuk şeridi `REHBER · $29,90 · 207 gold · 385,56 H2O · 🔥` — serinin SAYISI
sağ solmanın altında. M0'da (`M0/build/parts/chrome.js` topbar) aynı şerit
`$ · gold · H2O · 🔥 Day 1` tek satırda sığıyor. İki kök sebep ölçüldü:

  1. ANATOMİ KAYBI: dört ikon tuşu (≡ · avatar · sohbet · zil) satıra 44 pt'lik
     HEDEF kutusuyla giriyordu: 4 × 44 = 176 pt. M0'da aynı dört tuş 13 + 24 +
     24 + 24 = 85 pt. Şerit 402 pt'te 213 pt'e düşüyordu.
  2. SÖZLEŞME ULAŞMIYORDU: çipler `skTekSatir()` taşıyor (lineLimit 1 +
     0,76'ya kadar ölçek) ama şerit bir `ScrollView`deydi; kayan kabın öneri
     genişliği SONSUZ, ölçek hiç devreye girmiyor.

Çözüm iki parça, ikisi de ölçülür: hedef 44 KALIR (HIG), AYAK İZİ M0'ınki
(`skAyakIzi`: negatif yatay pay); şerit `SKSigmaMerdiveni`den geçer — önce
1,0 · 0,92 · 0,84 · 0,76'da TEK ORANLA (beş çip aynı puntoda) ölçülür,
tabanda da sığmazsa M0'ın kendi davranışı: kayan şerit.

═══ YASALAR ════════════════════════════════════════════════════════════════
  S1 ANATOMİ — `SKUstBar` gövdesinde dört `.frame(dokunmaTabani × 2)` tuşunun her biri
     `skAyakIzi(20|24)` taşır (≡ 20 · avatar 24 · sohbet 24 · zil 24); dış pay
     12 + 12 (ray satırıyla aynı; M0 px-2.5 = 10 ritim alfabesinde yok, K4); avatar→nokta→şerit 4 · 4; sohbet/zil aralığı 4; şerit iç aralığı
     4; `skAyakIzi` formülü `-(dokunmaTabani - normalize(genislik)) / 2` (X97 #2: hedef ölçeksiz).
  S2 MERDİVEN — veri şeridi `SKSigmaMerdiveni` içinde, `ScrollView` yalnız
     `tasarsa:` dalında, merdiven `.layoutPriority(1)` taşır; çekmece şeridi
     (`SKBakiyeSeridi`) aynı merdivenden geçer; merdivenin basamakları
     `[1, 0.92, 0.84, asgariOlcek]`, `ViewThatFits(in: .horizontal)` dört
     basamak + `tasarsa()` sırasıyla; `rdlYazi` puntoyu VE aralığı
     `skYaziOlcegi` ile çarpar.
  S3 BÜTÇE — sabit kalemler (kaynaktan okunur) + örnek şeritler (aşağıdaki
     tablo, CoreText ölçümü) → gereken oran ≥ 0,76 olmalı; üç örnek, iki
     yazı ailesi (SF Mono · Inter — `SKYaziPreseti`nin iki gövde ailesi):
       · kare    : REHBER · $29,90 · 207 gold · 385,56 H2O · 🔥 1
       · m0      : REHBER · $10,038 · 40.000 gold · 40 H2O · 🔥 1
       · gercek  : REHBER · $10.038,00 · 40.000 gold · 385,56 H2O · 🔥 1
     `buyuk` ($ 7 hane · gold 6 · H2O 385,56 · 🔥 365) yasa DEĞİL, ölçüm:
     oranı yazılır. KARAR 72 (`KARAR-NOTU-USTBAR-ROL-2026-10-08.md`): 12 pt
     rol ve 2 haneli `$` kalır, tabanda sığmayan şerit M0 gibi KAYAR (kayma
     kabulü); yeniden açılma koşulu gerçek oyuncu karesinde kayma.

═══ ÖLÇÜM TABLOSU — NEREDEN GELDİ ═════════════════════════════════════════
Genişlikler pt, `CTLineGetTypographicBounds` (macOS, 2026-10-08): SF Mono =
`NSFont.monospacedSystemFont(12, .regular)`, Inter = pakete gömülü
`Inter_18pt-Regular.ttf` 12 pt; REHBER/GUIDE rozet rolü: 10 pt bold,
`tracking 1.5` (0,15 em × 10). Çip anatomisi `SKParaCipi`: sayı + 2 + sonek;
rozet iç boşluğu `rdlTusIcBoslugu(.rozet, 4)` = 4 + 1,5 + 4; seri çipi alev
12 + 4 + sayı. Normalize ölçeği (393 taban) her kalemi aynı oranla çarptığı
için bütçe genişlikten bağımsızdır: 393 = 402 = aynı oran.

═══ KÖR NOKTA — YAZILI ═════════════════════════════════════════════════════
  · Piksel ölçmez; tablo bu Mac'te ölçüldü, cihaz fontu Dynamic Type'ta
    büyürse oran düşer (kare hâlâ gereklidir).
  · `.sistem` (SF Pro) ailesi tabloda yok: Inter'den dar, Mono'dan dar;
    en geniş iki aile sınanır.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UST = KOK / "CryptoHighway/SK/Kabuk/SKUstBar.swift"
KATMAN = KOK / "CryptoHighway/SK/Bilgi/SKIkiKatman.swift"
YAZI = KOK / "CryptoHighway/Extensions&Enums/RDLYazi.swift"

TABAN_GENISLIK = 393.0
ASGARI_OLCEK = 0.76
ALEV = 12.0
SERI_ARALIK = 4.0
CIP_IC_ARALIK = 2.0
ROZET_IC = 4.0 + 1.5 + 4.0

# (SF Mono, Inter) — bkz. dosya başı "ölçüm tablosu".
GENISLIK = {
    "$29,90": (44.51, 40.31),
    "$10,038": (51.93, 45.40),
    "$10.038,00": (74.18, 63.72),
    "$1.000.000,00": (96.43, 82.41),
    "207": (22.25, 21.37),
    "40.000": (44.51, 41.04),
    "400.000": (51.93, 48.57),
    "40": (14.84, 15.20),
    "385,56": (44.51, 39.45),
    "1": (7.42, 4.76),
    "365": (22.25, 21.78),
    "gold": (29.67, 24.33),
    "H2O": (22.25, 25.15),
    "GUIDE": (38.41, 38.23),
    "REHBER": (46.09, 48.23),
}
ORNEKLER = {
    "kare": ("REHBER", "$29,90", "207", "385,56", "1"),
    "m0": ("REHBER", "$10,038", "40.000", "40", "1"),
    "gercek": ("REHBER", "$10.038,00", "40.000", "385,56", "1"),
}
BUYUK = ("REHBER", "$1.000.000,00", "400.000", "385,56", "365")


def suz(t: str) -> str:
    t = re.sub(r"^[^\S\n]*//.*$", "", t, flags=re.M)
    return re.sub(r"/\*.*?\*/", "", t, flags=re.S)


def blok(t: str, bas: str) -> str | None:
    """`bas` ile başlayan bloğu (süslü parantez dengesiyle) döndürür."""
    i = t.find(bas)
    if i < 0:
        return None
    j = t.find("{", i)
    d, k = 0, j
    while k < len(t):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[i:k + 1]
        k += 1
    return None


def merdiven_blogu(t: str) -> str | None:
    """`SKSigmaMerdiveni { … } tasarsa: { … }` — iki kapanışı birden alır."""
    ilk = blok(t, "SKSigmaMerdiveni {")
    if not ilk:
        return None
    kalan = t[t.find(ilk) + len(ilk):]
    m = re.match(r"\s*tasarsa:\s*\{", kalan)
    if not m:
        return ilk
    ikinci = blok(kalan, "tasarsa:")
    return ilk + kalan[:kalan.find(ikinci)] + ikinci if ikinci else ilk


def serit_genisligi(ornek, aile: int) -> float:
    rehber, para, gold, h2o, seri = ornek
    g = lambda s: GENISLIK[s][aile]
    cipler = [
        g(rehber) + ROZET_IC,
        g(para),
        g(gold) + CIP_IC_ARALIK + g("gold"),
        g(h2o) + CIP_IC_ARALIK + g("H2O"),
        ALEV + SERI_ARALIK + g(seri),
    ]
    return sum(cipler) + 4 * (len(cipler) - 1)


def main() -> int:
    for p in (UST, KATMAN, YAZI):
        if not p.exists():
            print("🔴 VAKUM: %s yok — ölçülemedi." % p.relative_to(KOK))
            return 1
    ust = suz(UST.read_text(encoding="utf-8"))
    katman = suz(KATMAN.read_text(encoding="utf-8"))
    yazi = suz(YAZI.read_text(encoding="utf-8"))
    ihlal: list[str] = []

    # ── S1 · anatomi ────────────────────────────────────────────────────
    govde = blok(ust, "struct SKUstBar: View")
    if not govde:
        print("🔴 VAKUM: `struct SKUstBar` bulunamadı.")
        return 1
    ayak = re.findall(
        r"\.frame\(width: RDLOlcu\.dokunmaTabani, height: RDLOlcu\.dokunmaTabani\)\s*\n\s*\.contentShape\(Rectangle\(\)\)\s*\n\s*\.skAyakIzi\((\d+)\)",
        govde)
    if sorted(int(a) for a in ayak) != [20, 24, 24, 24]:
        ihlal.append("S1 dört ikon tuşu 44 hedef + M0 ayak izi (20·24·24·24) taşımıyor: %r" % ayak)
    if not re.search(r"func skAyakIzi\(_ genislik: CGFloat\)[^{]*\{\s*padding\(\.horizontal, -\(RDLOlcu\.dokunmaTabani - normalize\(genislik\)\) / 2\)", ust):
        ihlal.append("S1 `skAyakIzi` formülü `-(dokunmaTabani - normalize(genislik)) / 2` değil.")
    for desen, ad in (
        (r"\.padding\(\.leading, normalizeWidth\(12\)\)\s*\n\s*\.padding\(\.trailing, normalizeWidth\(12\)\)", "dış pay 12 + 12 (ray satırıyla aynı, T5 ızgarası)"),
    ):
        if not re.search(desen, govde):
            ihlal.append("S1 %s yok." % ad)
    sekiz = len(re.findall(r"Spacer\(\)\.frame\(width: normalizeWidth\(8\)\)", govde))
    dort = len(re.findall(r"Spacer\(\)\.frame\(width: normalizeWidth\(4\)\)", govde))
    if sekiz != 1 or dort != 3:
        ihlal.append("S1 aralıklar M0 değil: 8'lik %d (1 bekleniyor: ≡→avatar) · 4'lük %d (3: avatar→nokta, sohbet, zil)." % (sekiz, dort))
    if "Spacer(minLength: normalizeWidth(4))" not in govde:
        ihlal.append("S1 nokta→şerit esnek boşluğun tabanı 4 değil.")
    serit = blok(govde, "private var veriSeridi: some View")
    if not serit or "HStack(spacing: normalizeWidth(4))" not in serit:
        ihlal.append("S1 veri şeridi `HStack(spacing: normalizeWidth(4))` değil (M0 gap-1).")

    # ── S2 · merdiven ───────────────────────────────────────────────────
    merdiven = merdiven_blogu(govde)
    if not merdiven:
        ihlal.append("S2 üst çubuk şeridi `SKSigmaMerdiveni` içinde değil.")
    else:
        if "veriSeridi" not in merdiven.split("tasarsa:")[0]:
            ihlal.append("S2 merdivenin ilk dalı `veriSeridi` değil.")
        tasma = blok(merdiven, "tasarsa:")
        if not tasma or "ScrollView(.horizontal" not in tasma or ".defaultScrollAnchor(.leading)" not in tasma:
            ihlal.append("S2 `tasarsa:` dalı baştan çapalı yatay `ScrollView` değil.")
        if not re.search(r"SKSigmaMerdiveni \{.*?\n\s*\}\s*\n\s*\.layoutPriority\(1\)", govde, flags=re.S):
            ihlal.append("S2 merdiven `.layoutPriority(1)` taşımıyor (Spacer ile genişliği bölüşür).")
    if govde.count("ScrollView(.horizontal") != 1 or (merdiven and "ScrollView(.horizontal" not in merdiven):
        ihlal.append("S2 `ScrollView` merdivenin dışında ya da birden çok.")
    bakiye = blok(ust, "struct SKBakiyeSeridi: View")
    if not bakiye or not re.search(r"SKSigmaMerdiveni \{ satir \} tasarsa: \{ satir \}", bakiye):
        ihlal.append("S2 çekmece şeridi (`SKBakiyeSeridi`) merdivenden geçmiyor (aynı rol).")
    if not re.search(r"static let seritBasamaklari: \[CGFloat\] = \[1, 0\.92, 0\.84, asgariOlcek\]", katman):
        ihlal.append("S2 merdiven basamakları `[1, 0.92, 0.84, asgariOlcek]` değil.")
    m = blok(katman, "struct SKSigmaMerdiveni")
    if not m:
        ihlal.append("S2 `SKSigmaMerdiveni` sözleşme dosyasında yok.")
    else:
        vtf = blok(m, "ViewThatFits(in: .horizontal)")
        beklenen = [r"icerik\(\)\.environment\(\\\.skYaziOlcegi, b\[%d\]\)" % i for i in range(4)] + [r"tasarsa\(\)"]
        if not vtf or not re.search(r"\s*\n\s*".join(beklenen), vtf):
            ihlal.append("S2 `ViewThatFits` dört basamak + `tasarsa()` sırasıyla değil.")
    if not re.search(r"normalize\(rol\.punto\) \* olcek", yazi) or not re.search(r"\.tracking\(rol\.araliki \* olcek \* aralikCarpani\)", yazi) \
            or r"@Environment(\.skYaziOlcegi) private var olcek" not in yazi:
        ihlal.append("S2 `rdlYazi` punto ve aralığı `skYaziOlcegi` ile çarpmıyor.")

    # ── S3 · bütçe ──────────────────────────────────────────────────────
    sabit = 12 + 20 + 8 + 24 + 4 + 5 + 4 + 4 + 24 + 4 + 24 + 12
    if ayak and sorted(int(a) for a in ayak) == [20, 24, 24, 24]:
        pass
    else:
        sabit = 12 + 44 + 8 + 44 + 4 + 5 + 4 + 4 + 44 + 4 + 44 + 12
    serit_pt = TABAN_GENISLIK - sabit
    satirlar = []
    for ad, ornek in ORNEKLER.items():
        for aile, aile_ad in ((0, "SF Mono"), (1, "Inter")):
            w = serit_genisligi(ornek, aile)
            oran = min(1.0, serit_pt / w)
            satirlar.append("   · %-7s %-8s %6.1f pt → oran %.3f" % (ad, aile_ad, w, oran))
            if oran < ASGARI_OLCEK:
                ihlal.append("S3 %s/%s şeridi %.1f pt, şerit %.0f pt → oran %.3f < %.2f (seri çipi solmanın altına düşer)."
                             % (ad, aile_ad, w, serit_pt, oran, ASGARI_OLCEK))
    buyuk = ["   · buyuk   %-8s %6.1f pt → oran %.3f (KARAR 72 · kayma kabulü; yasa değil)" %
             (aile_ad, serit_genisligi(BUYUK, aile), min(1.0, serit_pt / serit_genisligi(BUYUK, aile)))
             for aile, aile_ad in ((0, "SF Mono"), (1, "Inter"))]

    if ihlal:
        print("🔴 ÜST ÇUBUK SIĞMASI — %d ihlal" % len(ihlal))
        for h in ihlal:
            print("   " + h)
        return 1
    print(f"✅ ÜST ÇUBUK SIĞMASI: sabit {sabit} pt · şerit {serit_pt:.0f} pt (393 tabanı) · "
          f"{len(ayak)} tuş 44 hedef/M0 ayak izi · {len(satirlar)} örnek×aile ≥ {ASGARI_OLCEK} · merdiven 1→0,76 → kayar")
    for s in satirlar + buyuk:
        print(s)
    return 0


if __name__ == "__main__":
    sys.exit(main())
