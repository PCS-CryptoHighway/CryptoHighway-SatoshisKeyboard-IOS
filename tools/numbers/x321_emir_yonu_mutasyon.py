#!/usr/bin/env python3
"""X321 · Y7 EMİR YÖNÜ — mutasyon koşusu (2026-11-16) · tools/numbers/x321_emir_yonu_guard.py

İki kaynağın GEÇİCİ kopyası bozulur; nöbet `SK_X321E_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x321_emir_yonu_guard.py"
C = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
S = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"

MUTANTLAR = [
    ("M1 eski hâl: yakalama listesi yok", C,
     "                ) { [yon = tradeIsShort] in\n", "                ) {\n", "S"),
    ("M2 sayfa çıplak tradeIsShort okur", C, "LongShortSheet(coinName: piyasa, isShort: yon)",
     "LongShortSheet(coinName: piyasa, isShort: tradeIsShort)", "S"),
    ("M3 kimlik çıplak tradeIsShort", C, "                        .id(yon)\n", "                        .id(tradeIsShort)\n", "S"),
    ("M4 kimlik yok", C, "                        .id(yon)\n", "", "S"),
    ("M5 yanlış yakalama", C, "[yon = tradeIsShort]", "[yon = showTradeSheet]", "S"),
    ("M6 REINFORCE yön yazmaz", C, "                    tradeIsShort = false\n                    showTradeSheet = true\n",
     "                    showTradeSheet = true\n", "O"),
    ("M7 ATTACK yönü sunumdan sonra", C, "                    tradeIsShort = true\n                    showTradeSheet = true\n",
     "                    showTradeSheet = true\n                    tradeIsShort = true\n", "O"),
    ("M8 sayfa yönü sabit", S, "self._isShort = State(initialValue: isShort)", "self._isShort = State(initialValue: false)", "O"),
    ("KONTROL yorum satırı", C, "                ) { [yon = tradeIsShort] in\n",
     "                ) { [yon = tradeIsShort] in\n                    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321E_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321e-mut-") as d:
        kopya = Path(d)
        for f in (C, S):
            (kopya / f).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / f, kopya / f)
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
