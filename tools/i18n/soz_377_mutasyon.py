#!/usr/bin/env python3
"""soz_377_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "soz_377_guard.py"
HUK = KOK / "CryptoHighway" / "ViewModel" / "DisclaimerViewModel.swift"
DEFTER = KOK / "tools" / "i18n" / "soz377_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 TR abonelik yine «ekipman» (H1+H2)", HUK, "— Gold, teçhizat ve eşyalar;", "— Gold, ekipman ve eşyalar;", True),
    ("M2 TR reforge yine «eşit seviye kurban» (H1+H2)", HUK, "(aynı seviye feda + 5", "(eşit seviye kurban + 5", True),
    ("M3 TR başka maddeye «ekipman» (H2 tarama)", HUK,
     "Yalnızca oyunun içinde kullanılır (Quantum Reforge", "Yalnızca oyunun içinde ekipmanla kullanılır (Quantum Reforge", True),
    ("M4 TR başka maddeye «Kurban» büyük harf (H2)", HUK, "• Devam ederek, bunun", "• Kurban ederek, bunun", True),
    ("M5 EN abonelik «equipment» → «gear» (H1 EN)", HUK, "content — Gold, equipment and items — some", "content — Gold, gear and items — some", True),
    ("M6 EN reforge değişir (H1 EN)", HUK, "(equal-level sacrifice + 5 Boost Scrolls)", "(same-level sacrifice + 5 Boost Scrolls)", True),
    ("M7 yazan defterden satır çıkarır (H3)", DEFTER, "DisclaimerViewModel.swift fallbackTR reforge.feda\n", "", True),
    ("M8 defterde fazla satır (H3)", DEFTER, "DisclaimerViewModel.swift fallbackTR abonelik.techizat\n",
     "DisclaimerViewModel.swift fallbackTR abonelik.techizat\nmut.fazla\n", True),
    ("M9 TR çapa iki kez (H1 tekillik)", HUK, "— Gold, teçhizat ve eşyalar;", "— Gold, teçhizat ve eşyalar; — Gold, teçhizat ve eşyalar;", True),
    ("C1 TR «teçhizatı» ekli biçim başka maddede yeşil", HUK,
     "Yalnızca oyunun içinde kullanılır (Quantum Reforge", "Yalnızca oyunun içinde teçhizatla kullanılır (Quantum Reforge", False),
    ("C2 Swift yorumunda «ekipman» blok dışı", HUK, "    private static let fallbackTR = DisclaimerData(",
     "    // eski söz: ekipman\n    private static let fallbackTR = DisclaimerData(", False),
]


def kos() -> bool:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True).returncode != 0


def main() -> int:
    if kos():
        print("🔴 taban kırmızı — mutasyon koşulmaz")
        return 1
    hata, gecen = [], 0
    for ad, dosya, eski, yeni, kirmizi in MUTASYON:
        asil = dosya.read_bytes()
        metin = asil.decode("utf-8")
        if metin.count(eski) != 1:
            hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
            sonuc = kos()
        finally:
            dosya.write_bytes(asil)
        if sonuc == kirmizi:
            gecen += 1
            print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
        else:
            hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    if kos():
        hata.append("geri alma sonrası nöbet kırmızı")
    if hata:
        print(f"🔴 soz_377 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ soz_377 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + {sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
