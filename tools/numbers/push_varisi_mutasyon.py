#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `push_varisi_guard`

Her mutasyon KENDİ yasasını kırmalı; kontroller yeşil kalmalı.
⚠ Bu sınav SUNUCU deposuna da yazar (şablon dosyası) ve HER KOŞUDA geri
  koyar. Yedek ÖNCE alınır, `finally` ile geri yazılır — yarım kalan bir
  koşum başka deponun ağacını kirletemez.

Koşum:  python3 tools/numbers/push_varisi_mutasyon.py
Karne:  reports/push-varisi/karne.txt
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/push_varisi_guard.py"
KARNE = KOK / "reports/push-varisi/karne.txt"
HOST = KOK / "CryptoHighway/Components/MainTab/PushDeepLinkHost.swift"

SUNUCU_ADAYLARI = ortak_adaylar("ev")
SABLON = next((a / "src/seed/notification-templates.data.ts"
               for a in SUNUCU_ADAYLARI
               if (a / "src/seed/notification-templates.data.ts").is_file()), None)


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK)).returncode


def main() -> int:
    if SABLON is None:
        print("🔴 sunucu şablonu bulunamadı — sınav koşulamaz (nöbetin V1'i de düşer).")
        return 1

    yedek = {HOST: HOST.read_text(encoding="utf-8"),
             SABLON: SABLON.read_text(encoding="utf-8")}
    satirlar: list[str] = []

    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)                     çıkış {m0}   "
                    f"{'✓ YESIL' if m0 == 0 else '🔴 BEKLENEN YESIL DEĞİL'}")
    if m0 != 0:
        satirlar.append("🔴 M0 kırmızı — mutasyon sınavı ANLAMSIZ, durduruldu.")
        KARNE.parent.mkdir(parents=True, exist_ok=True)
        KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
        print("\n".join(satirlar))
        return 1

    MUTASYONLAR = [
        (
            "M1 · P1 — sunucu KARŞILIKSIZ bir yol yollarsa",
            "P1", SABLON,
            "deepLink: '/inventory'",
            "deepLink: '/hicbiryer-xyz'",
            "KIRMIZI",
        ),
        (
            "M2 · P1 — iOS'tan bir KAPI sökülürse",
            "P1", HOST,
            '        case "/store":\n            router.pushPurchase()',
            '        case "/store-SOKULDU":\n            router.pushPurchase()',
            "KIRMIZI",
        ),
        (
            "M3 · P2 — `default` dalı sökülürse (eski build kırılır)",
            "P2", HOST,
            "        default:",
            "        case \"/asla\":",
            "KIRMIZI",
        ),
        (
            "KONTROL-1 · sunucuda BAŞLIK değişir, yol aynı",
            "—", SABLON,
            "deepLink: '/inventory'",
            "deepLink: '/inventory'  ",
            "YESIL",
        ),
        (
            "KONTROL-2 · iOS'a sunucuda OLMAYAN bir kapı eklenir (ihlal DEĞİL)",
            "—", HOST,
            '        case "/store":',
            '        case "/ic-gezinme-xyz":\n            break\n        case "/store":',
            "YESIL",
        ),
    ]

    hata = 0
    try:
        for ad, yasa, yol, ara, yerine, beklenen in MUTASYONLAR:
            for p, metin in yedek.items():
                p.write_text(metin, encoding="utf-8")
            metin = yedek[yol]
            if metin.count(ara) < 1:
                satirlar.append(f"{ad:<52} 🔴 ÇAPA TUTMADI (0 eşleşme)")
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
    satirlar.append(f"GERİ ALINDI (iki depo da)                  çıkış {geri}   "
                    f"{'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ KALDI'}")
    hata |= 0 if geri == 0 else 1

    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    print(f"\nkarne → {KARNE.relative_to(KOK)}")
    return hata


# ⚠ KEŞİF DESENİNİ TAŞIMAZ — kaynağı (İKİ DEPODA) yazıp geri koyar.
_kod = main()
sys.exit(_kod)
