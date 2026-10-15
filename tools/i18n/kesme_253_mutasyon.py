#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — iOS Blok 253: `tr_onay4_guard` K1/K5 (Server 216 kesme
aynası) + `kaldirac_uyari_guard` L1–L3 · V1

Her mutasyon bu dalın ONARDIĞI bir kusuru kaynağa GERİ KOYAR ve:
  · nöbetin onu ADIYLA söylediğini (exit ≠ 0 + beklenen iz),
  · K1/K5 mutasyonlarında TABAN nöbetin (`2fc7dabd`, dalın çıktığı yer) aynı
    izi TAŞIMADIĞINI gösterir (taban bu ağaçta kapanan istisnalar için BAYAT
    der, exit'i tek başına kanıt değildir).

⚠ Her koşudan sonra dokunulan bütün dosyalar bayt bayt geri konur; taban
  nöbet kopyası koşu bitince silinir.
⚠ Bu bir KOŞUCUdur, nöbet değil — ana çağrı kuyruğu bilerek ayrık yazılı.
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

BURASI = Path(__file__).resolve().parent
KOK = BURASI.parents[1]
TABAN_COMMIT = "2fc7dabd"
ONAY4 = BURASI / "tr_onay4_guard.py"
ESKI_ONAY4 = BURASI / "_taban253_tr_onay4_guard.py"
KALDIRAC = BURASI / "kaldirac_uyari_guard.py"
DEFTER = BURASI / "kaldirac253_onaysiz_tr.txt"
CH = KOK / "CryptoHighway"
GUN_EN = CH / "Localization/en.lproj/DayLedger.strings"
SEFER_TR = CH / "Localization/tr.lproj/Sefer.strings"
PAKET = CH / "SK/Paket/SKPaketMetin.swift"
MANIP = CH / "SK/Ekranlar/Manipulation/SKManipulationEkrani.swift"
SAYFA = CH / "Components/Market/LeverageWarningSheet.swift"
TR_LOC = CH / "Localization/tr.lproj/Localizable.strings"

KORUNAN = [GUN_EN, SEFER_TR, PAKET, MANIP, SAYFA, TR_LOC, DEFTER]


def kos(hedef: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(hedef)], capture_output=True, text=True, cwd=str(KOK))
    return r.returncode, r.stdout + r.stderr


def degistir(dosya: Path, eski: str, yeni: str) -> None:
    t = dosya.read_text(encoding="utf-8")
    assert t.count(eski) == 1, f"çıpa tek değil ({dosya.name}): {eski[:60]}"
    dosya.write_text(t.replace(eski, yeni, 1), encoding="utf-8")


# (ad, değişen dosya, uygula, nöbet, taban ikizi | None, yasa, beklenen iz)
MUTASYONLAR = [
    ("k1-gun-defteri", GUN_EN,
     lambda: degistir(GUN_EN, "the season's end date", "the season’s end date"),
     ONAY4, ESKI_ONAY4, "K1 — Server aynası istisnası kapandı (DayLedger EN)",
     "K1 en.lproj/DayLedger.strings dayLedger.clock.season"),
    ("k1-sefer", SEFER_TR,
     lambda: degistir(SEFER_TR, "LFA'da düşen", "LFA’da düşen"),
     ONAY4, ESKI_ONAY4, "K1 — Server aynası istisnası kapandı (Sefer TR)",
     "K1 tr.lproj/Sefer.strings sefer.empty"),
    ("k5-paket-sozlugu", PAKET,
     lambda: degistir(PAKET, "KEYS can't open packs yet.", "KEYS can’t open packs yet."),
     ONAY4, ESKI_ONAY4, "K5 — Swift metin sözlüğü",
     "K5 SK/Paket/SKPaketMetin.swift"),
    ("k5-yedek-metin", MANIP,
     lambda: degistir(MANIP, '"TODAY\'S MANIPULATION BOARD"', '"TODAY’S MANIPULATION BOARD"'),
     ONAY4, ESKI_ONAY4, "K5 — `…Metin.t(anahtar, EN)` yedeği (aynı rol)",
     "K5 SK/Ekranlar/Manipulation/SKManipulationEkrani.swift"),
    ("l1-ham-literal", SAYFA,
     lambda: degistir(SAYFA, 'text: AppLocale.t("market.leverage.liveVirtual")',
                      'text: "This is a game on live market data with virtual money"'),
     KALDIRAC, None, "L1 — 236 bulgusu geri (ham EN literal)",
     'warningRow ham metin "This is a game'),
    ("l1-cumle-anahtar-sarili", SAYFA,
     lambda: degistir(SAYFA, 'text: AppLocale.t("You are acting outside the analysis on the Streak page")',
                      'text:\n                            "You are acting outside the analysis on the Streak page"'),
     KALDIRAC, None, "L1 — Text(String) yolu, sarılı satır (tabloda anahtar olsa da)",
     'warningRow ham metin "You are acting outside'),
    ("l2-tr-deger", TR_LOC,
     lambda: degistir(TR_LOC, '"market.leverage.liveVirtual" = "Bu oyun canlı',
                      '"market.leverage.liveVirtual" = "Bu oyun simüle'),
     KALDIRAC, None, "L2 — TR değer sapması", "L2 TR market.leverage.liveVirtual"),
    ("l3-defter", DEFTER,
     lambda: degistir(DEFTER, "market.leverage.liveVirtual           #",
                      "# market.leverage.liveVirtual         #"),
     KALDIRAC, None, "L3 — onaysız defterden çıkarıldı (KARAR 81)",
     "L3 market.leverage.liveVirtual onaysız defterde yok"),
    ("v1-vakum", SAYFA,
     lambda: SAYFA.write_text(SAYFA.read_text(encoding="utf-8").replace("warningRow(", "uyariSatiri("),
                              encoding="utf-8"),
     KALDIRAC, None, "V1 — çağrı adı değişirse VAKUM", "V1 VAKUM warningRow"),
]


def main() -> int:
    yedek = {p: p.read_bytes() for p in KORUNAN}
    r = subprocess.run(["git", "show", f"{TABAN_COMMIT}:tools/i18n/tr_onay4_guard.py"],
                       capture_output=True, text=True, cwd=str(KOK), check=True)
    ESKI_ONAY4.write_text(r.stdout, encoding="utf-8")

    def geri_koy() -> None:
        for p, b in yedek.items():
            p.write_bytes(b)

    satirlar: list[str] = []
    gorulen = kacan_taban = taban_beklenen = 0
    m0 = False
    try:
        k1, c1 = kos(ONAY4)
        k2, c2 = kos(KALDIRAC)
        m0 = k1 == 0 and k2 == 0
        satirlar.append(f"M0 (mutasyonsuz)          → tr_onay4 {k1} · kaldirac {k2}  "
                        f"{'🟢' if m0 else '🔴 M0 YEŞİL DEĞİL'}")
        if not m0:
            satirlar.append("   " + (c1 + c2).strip()[-400:])

        for ad, dosya, uygula, hedef, ikiz, yasa, iz in MUTASYONLAR:
            geri_koy()
            oncesi = dosya.read_bytes()
            uygula()
            if dosya.read_bytes() == oncesi:
                satirlar.append(f"{ad:<26} → 🔴 KOŞUCU HATASI: {dosya.name} HİÇ DEĞİŞMEDİ — kanıt değil")
                continue
            kod, cikti = kos(hedef)
            gordu = kod != 0 and iz in cikti
            gorulen += 1 if gordu else 0
            taban = ""
            if ikiz is not None:
                taban_beklenen += 1
                ek, eski_cikti = kos(ikiz)
                # Taban bu ağaçta öbür (artık düz) istisnalar için "BAYAT" der → exit
                # tek başına kanıt değil; kör nokta = beklenen izi TAŞIMAMASI.
                kacti = iz not in eski_cikti
                kacan_taban += 1 if kacti else 0
                taban = f"  · taban {TABAN_COMMIT}: exit {ek} {'(KAÇIRDI ✓)' if kacti else '(gördü — kör nokta DEĞİL)'}"
            satirlar.append(f"{ad:<26} → exit {kod}  {'🔴 GÖRDÜ' if gordu else '🟢 KAÇTI'}  "
                            f"[{hedef.name}] [{yasa}]{taban}")
            if not gordu:
                satirlar.append(f"   ⚠ beklenen iz yok: {iz!r}")
                satirlar.append("   " + cikti.strip().replace("\n", "\n   ")[:600])
    finally:
        geri_koy()
        ESKI_ONAY4.unlink(missing_ok=True)

    satirlar.append(f"\nKARNE: {gorulen}/{len(MUTASYONLAR)} mutasyon görüldü · "
                    f"taban nöbet {kacan_taban}/{taban_beklenen} kör noktayı KAÇIRDI")
    print("\n".join(satirlar))
    ok = gorulen == len(MUTASYONLAR) and kacan_taban == taban_beklenen and m0
    return 0 if ok else 1


_kod = main()
sys.exit(_kod)
