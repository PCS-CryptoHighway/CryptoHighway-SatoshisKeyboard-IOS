#!/usr/bin/env python3
"""X305 ARALIK ÇİPİ DOKUNMA ALANI — mutasyon koşusu (2026-11-15) · tools/numbers/x305_aralik_hedef_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X305_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x305_aralik_hedef_guard.py"
TUS = "CryptoHighway/Components/CryptoMarket/TimeButtons.swift"
SAYFA = "CryptoHighway/Components/CryptoMarket/IntervalsSheet.swift"
SEKIL6 = "                                .contentShape(RoundedRectangle(cornerRadius: normalize(6)))\n"

MUTANTLAR = [
    ("M1 eski hâl: TimeButtons dokunma şekli yok", TUS, SEKIL6, "", "R1"),
    ("M2 dokunma şekli yalnız yazıya (kenar boşluğundan önce)", TUS,
     "                            Text(displayLabel(for: time))\n",
     "                            Text(displayLabel(for: time))\n" + SEKIL6, "R1"),
    ("M3 şekil yorumda kalır", TUS, SEKIL6, "                                // .contentShape(RoundedRectangle(cornerRadius: normalize(6)))\n", "R1"),
    ("M4 zemin köşesi şekilden ayrılır", TUS, "                                    RoundedRectangle(cornerRadius: normalize(6))\n                                        .foregroundStyle(selectedTime",
     "                                    RoundedRectangle(cornerRadius: normalize(10))\n                                        .foregroundStyle(selectedTime", "R1"),
    ("M5 eski hâl: IntervalsSheet içi dokunulmaz", SAYFA, "                            .contentShape(RoundedRectangle(cornerRadius: normalize(8)))\n", "", "R2"),
    ("M6 IntervalsSheet şekli dokunuştan sonra", SAYFA,
     "                            .contentShape(RoundedRectangle(cornerRadius: normalize(8)))\n                            .onTapGesture {",
     "                            .onTapGesture {", "R2"),
    ("M7 başka dosyada aralık çipi doğar", "CryptoHighway/NewComponents/Crypto/CoinIconView.swift",
     "    var body: some View {\n", "    var body: some View {\n        let _ = MarketIntervals.bilinen\n", "R3"),
    ("KONTROL yorum satırı", TUS, "struct TimeButtons: View {\n", "struct TimeButtons: View {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X305_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x305-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
