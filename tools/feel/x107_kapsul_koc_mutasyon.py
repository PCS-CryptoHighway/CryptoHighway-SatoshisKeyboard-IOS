#!/usr/bin/env python3
"""x107_kapsul_koc_guard mutasyonu — her mutant geçici kopyada nöbeti KIRMIZI yakmalı (çıkış 1)."""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/feel/x107_kapsul_koc_guard.py"
NAV = "CryptoHighway/SK/Kabuk/SKAltNavigator.swift"
KABUK = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
LFA = "CryptoHighway/View/Main/Game/LFAPlayView.swift"
FIG = "CryptoHighway/NewComponents/Reader/ReaderFigure.swift"
PRES = "CryptoHighway/NewComponents/Reader/ReaderPresence.swift"
DOSYALAR = [NAV, KABUK, LFA, FIG, PRES]

MUTANTLAR = [
    ("M1 kapsül eski −12'ye döndü", KABUK, "normalize(SKAltNavigator.altPay))", "normalize(SKAltNavigator.insetAlt))"),
    ("M2 altPay güvenli alanı yok sayar", NAV, "altGuvenliAlan > 0 ? insetAlt : insetAltKenarsiz", "insetAlt"),
    ("M3 kenarsız pay negatif", NAV, "static let insetAltKenarsiz: CGFloat = 8", "static let insetAltKenarsiz: CGFloat = -4"),
    ("M4 ortuPayi eski −12", NAV, "normalize(yukseklik + altPay + insetUst)", "normalize(yukseklik + insetAlt + insetUst)"),
    ("M5 koç satırı sabit 20 pt", LFA, ".padding(.top, coachUstPay)", ".padding(.top, normalizeHeight(20))"),
    ("M6 koç ölçüsü ustayı okumaz", LFA, "ReaderFigure.koniSonuY(", "Swift.max(0, "),
    ("M7 çizim ham koni sonu", FIG, "sBot = h * Self.koniSonuOrani", "sBot = h * 0.80"),
    ("M8 çizim ham tepe", FIG, "let top = CGPoint(x: cx, y: h * Self.tepeOrani + bob)", "let top = CGPoint(x: cx, y: h * 0.14 + bob)"),
    ("M9 çizim ölçeği ham sayı", PRES, "case .ultimate: return (0.75, Self.olcek(phase), -8)", "case .ultimate: return (0.75, 1.07, -8)"),
    ("M10 koç ölçüsü fazı okumaz", LFA, "olcek: ReaderPresence.olcek(lfaPhase))", "olcek: 1)"),
    ("M11 tavan yok (sayıya biner)", LFA, "if let combo = comboUstY { pay = min(pay, combo - coachKutuBoyu - ust) }", ""),
    ("M12 kutu boyu ikinci kaynak", LFA, ".frame(height: coachKutuBoyu)", ".frame(height: normalizeHeight(28))"),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_X107_KOK": str(td)}).returncode


def kopya(td: Path) -> None:
    if (td / "CryptoHighway").exists():
        shutil.rmtree(td / "CryptoHighway")
    for d in DOSYALAR:
        (td / d).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, td / d)


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            kopya(td)
            p = td / dosya
            s = p.read_text(encoding="utf-8")
            if eski not in s:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            p.write_text(s.replace(eski, yeni, 1), encoding="utf-8")
            r = kos(td)
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
