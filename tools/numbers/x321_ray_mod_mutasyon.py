#!/usr/bin/env python3
"""X321 RAY MOD ANAHTARI — mutasyon koşusu (2026-11-16) · tools/numbers/x321_ray_mod_guard.py

`CryptoHighway/SK/Kabuk`un GEÇİCİ kopyası bozulur; nöbet `SK_X321_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x321_ray_mod_guard.py"
RS = "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"

MUTANTLAR = [
    ("M1 pil kabın içinde (eski hâl)", RS,
     "                HStack(spacing: normalizeWidth(2)) {\n                    ForEach(",
     "                HStack(spacing: normalizeWidth(2)) {\n                    pil\n                    ForEach(", "S"),
    ("M2 ayraç kabın içinde", RS,
     "                HStack(spacing: normalizeWidth(2)) {\n                    ForEach(",
     "                HStack(spacing: normalizeWidth(2)) {\n                    ayrac\n                    ForEach(", "S"),
    ("M3 ⓘ sabit bloktan düşer", RS, "                pil\n                bilgiDugmesi\n", "                pil\n", "S"),
    ("M4 pil bloğu sıkışabilir", RS, "            .fixedSize(horizontal: true, vertical: false)\n", "", "D"),
    ("M5 pil bloğu 44'e uzamaz", RS,
     "            .padding(.bottom, Self.hedefTasmasi)\n            .padding(.bottom, -Self.hedefTasmasi)\n            .fixedSize",
     "            .fixedSize", "D"),
    ("M6 sağ pay içerik dolgusu (eski hâl)", RS,
     "                .frame(height: Self.satirBoyu)\n                .padding(.bottom, Self.hedefTasmasi)\n            }",
     "                .padding(.horizontal, normalizeWidth(12))\n                .frame(height: Self.satirBoyu)\n                .padding(.bottom, Self.hedefTasmasi)\n            }", "P"),
    ("M7 sağ kenar payı yok", RS, "            .contentMargins(.trailing, normalizeWidth(12), for: .scrollContent)\n", "", "P"),
    ("M8 sağ kenar payı 0", RS, ".contentMargins(.trailing, normalizeWidth(12)", ".contentMargins(.trailing, normalizeWidth(0)", "P"),
    ("M9 sol pay yok", RS, "            .contentMargins(.leading, normalizeWidth(2), for: .scrollContent)\n", "", "P"),
    ("M10 dosya yok", RS, None, None, "V1"),
    ("KONTROL yorum satırı", RS, "            ScrollViewReader { ray in\n",
     "            // kontrol\n            ScrollViewReader { ray in\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321r-mut-") as d:
        kopya = Path(d)
        (kopya / "CryptoHighway/SK").mkdir(parents=True)
        shutil.copytree(KOK / "CryptoHighway/SK/Kabuk", kopya / "CryptoHighway/SK/Kabuk")
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski is None:
                p.unlink()
            elif eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            else:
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
