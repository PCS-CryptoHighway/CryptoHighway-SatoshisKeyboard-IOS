#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `terminal_rotasi_guard`

Her mutasyon KENDİ yasasını kırmalı; kontroller yeşil kalmalı.
⚠ Mutasyon YORUMA yazılmaz ve ÇAPA UYDURULMAZ — ikisi de bu oturumda birer
  kez sınavı sessizce geçirdi.

Koşum:  python3 tools/numbers/terminal_rotasi_mutasyon.py
Karne:  reports/terminal-rotasi/karne.txt
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/terminal_rotasi_guard.py"
KARNE = KOK / "reports/terminal-rotasi/karne.txt"

YOL = KOK / "CryptoHighway/Components/MainTab/PushDeepLinkHost.swift"
ROUTER = KOK / "CryptoHighway/Routing/MainFlowRouter.swift"

MUTASYONLAR = [
    (
        "M1 · T1 — deep-link yeniden sekmeye yazarsa",
        "T1", YOL,
        '        case "/terminal":\n            router.navigateToTerminal(.item)',
        '        case "/terminal":\n            router.selectedBottomTab = .main',
        "KIRMIZI",
    ),
    (
        "M2 · T2 — kapının GÖVDESİ boşalırsa (T1 süse döner)",
        "T2", ROUTER,
        "    func navigateToTerminal(_ tab: TerminalTab) {",
        "    func navigateToTerminalSOKULDU(_ tab: TerminalTab) {",
        "KIRMIZI",
    ),
    (
        "KONTROL-1 · başka sekmeye yazmak serbest (Pro)",
        "—", YOL,
        '        case "/pro":\n            router.selectedBottomTab = .pro',
        '        case "/pro":\n            router.selectedBottomTab = .pro\n            router.activeTab = .pro',
        "YESIL",
    ),
]


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK)).returncode


def main() -> int:
    yedek = {p: p.read_text(encoding="utf-8") for p in (YOL, ROUTER)}
    satirlar: list[str] = []

    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)                    çıkış {m0}   "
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
                satirlar.append(f"{ad:<44} 🔴 ÇAPA TUTMADI ({metin.count(ara)} eşleşme)")
                hata = 1
                continue
            yol.write_text(metin.replace(ara, yerine, 1), encoding="utf-8")
            gercek = "KIRMIZI" if nobet_kos() else "YESIL"
            iyi = gercek == beklenen
            hata |= 0 if iyi else 1
            satirlar.append(f"{ad:<44} [{yasa}] beklenen {beklenen:<7} "
                            f"gerçek {gercek:<7} {'✓' if iyi else '🔴'}")
    finally:
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")

    geri = nobet_kos()
    satirlar.append(f"GERİ ALINDI                               çıkış {geri}   "
                    f"{'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ KALDI'}")
    hata |= 0 if geri == 0 else 1

    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    print(f"\nkarne → {KARNE.relative_to(KOK)}")
    return hata


# ⚠ KEŞİF DESENİNİ TAŞIMAZ — kaynağı yazıp geri koyar.
_kod = main()
sys.exit(_kod)
