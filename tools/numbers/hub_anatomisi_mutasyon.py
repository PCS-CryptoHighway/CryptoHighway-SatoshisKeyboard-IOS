#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `hub_anatomisi_guard`

Her mutasyon KENDİ yasasını kırmalı; kontroller yeşil kalmalı.
⚠ Mutasyon YORUMA yazılmaz — nöbet yorumu ayıklar, yeşil kalır ve sınav
  "nöbet kör" der. Nöbet haklı, SINAV yanlış olur.

Koşum:  python3 tools/numbers/hub_anatomisi_mutasyon.py
Karne:  reports/hub-anatomisi/karne.txt
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/hub_anatomisi_guard.py"
KARNE = KOK / "reports/hub-anatomisi/karne.txt"

KART = KOK / "CryptoHighway/NewComponents/Activity/OrderPresenceCard.swift"
BOLUM = KOK / "CryptoHighway/View/Main/Activity/ActivityView.swift"

# (ad, yasa, dosya, ara, yerine, beklenen)
MUTASYONLAR = [
    (
        "M1 · H1 — bir karttan HoloFrame sökülür",
        "H1", KART,
        "        .holoFrame(accent: .cyan)\n",
        "",
        "KIRMIZI",
    ),
    (
        "M2 · H1 — bir karttan hero glyph sökülür",
        "H1", KART,
        'Image(systemName: "chevron.right")',
        'Text(verbatim: ">")',
        "KIRMIZI",
    ),
    (
        "M3 · H2 — ADLANDIRILMIŞ sapmanın kaydı kalkarsa kırmızı yanmalı",
        "H2", KOK / "tools/numbers/hub_anatomisi_guard.py",
        '    ("GameModulesCard", "giriş çağrısı"): (',
        '    ("GameModulesCardSOKULDU", "giriş çağrısı"): (',
        "KIRMIZI",
    ),
    (
        "M4 · H3 — hub'a ölçülmemiş yeni bir kart girerse görülmeli",
        "H3", BOLUM,
        "            GameModulesCard()",
        "            MutasyonHayaletCard()\n            GameModulesCard()",
        "KIRMIZI",
    ),
    (
        "KONTROL-1 · karttaki metin değişir, anatomi durur",
        "—", KART,
        'Image(systemName: "chevron.right")',
        'Image(systemName: "chevron.forward")',
        "YESIL",
    ),
    (
        "KONTROL-2 · bölüme YORUM eklenir (yorum kodu taklit eder)",
        "—", BOLUM,
        "            GameModulesCard()",
        "            // SahteCard() — bu bir YORUM, kart değil\n            GameModulesCard()",
        "YESIL",
    ),
]


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK)).returncode


def main() -> int:
    yedek = {p: p.read_text(encoding="utf-8") for p in {m[2] for m in MUTASYONLAR}}
    satirlar: list[str] = []

    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)              çıkış {m0}   "
                    f"{'✓ YESIL' if m0 == 0 else '🔴 BEKLENEN YESIL DEĞİL'}")
    if m0 != 0:
        satirlar.append("🔴 M0 kırmızı — mutasyon sınavı ANLAMSIZ, durduruldu.")
        KARNE.parent.mkdir(parents=True, exist_ok=True)
        KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
        print("\n".join(satirlar))
        return 1

    hata = 0
    try:
        for ad, yasa, yol, ara, yerine, beklenen in MUTASYONLAR:
            for p, metin in yedek.items():
                p.write_text(metin, encoding="utf-8")
            metin = yedek[yol]
            if metin.count(ara) != 1:
                satirlar.append(f"{ad:<52} 🔴 ÇAPA TUTMADI ({metin.count(ara)} eşleşme)")
                hata = 1
                continue
            yol.write_text(metin.replace(ara, yerine, 1), encoding="utf-8")
            gercek = "KIRMIZI" if nobet_kos() else "YESIL"
            iyi = gercek == beklenen
            hata |= 0 if iyi else 1
            satirlar.append(f"{ad:<52} [{yasa}] beklenen {beklenen:<7} "
                            f"gerçek {gercek:<7} {'✓' if iyi else '🔴'}")
    finally:
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")

    geri = nobet_kos()
    satirlar.append(f"GERİ ALINDI                         çıkış {geri}   "
                    f"{'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ KALDI'}")
    hata |= 0 if geri == 0 else 1

    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    print(f"\nkarne → {KARNE.relative_to(KOK)}")
    return hata


# ⚠ KEŞİF DESENİNİ TAŞIMAZ — bu betik kaynağı YAZIP geri koyuyor; suite'e
#    nöbet diye girerse öteki nöbetlerin okuduğu ağacı oyar (ölçülmüş:
#    TestFlight 347 kapısı). Kuyruk bilerek iki parça.
_kod = main()
sys.exit(_kod)
