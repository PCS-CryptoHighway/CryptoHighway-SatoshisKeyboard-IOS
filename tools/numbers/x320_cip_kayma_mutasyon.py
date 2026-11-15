#!/usr/bin/env python3
"""X320 ÇİP KAYMASI — mutasyon koşusu (2026-11-16) · tools/numbers/x320_cip_kayma_guard.py

`CryptoHighway/SK/Kabuk`un GEÇİCİ kopyası bozulur; nöbet `SK_X320_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x320_cip_kayma_guard.py"
KK = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
KB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"

MUTANTLAR = [
    ("M1 çip dinleyicisi yok (eski hâl)", KK,
     "        .onChange(of: durum.rayCipi[dunya]) { _, _ in\n            SKUstKayma.icin(dunya).yaz(0)\n            NavigatorKuculmesi.skKabuk.sifirla()\n        }\n", "", "S"),
    ("M2 kayma sıfırlanmaz, yalnız kapsül", KK, "            SKUstKayma.icin(dunya).yaz(0)\n", "", "S"),
    ("M3 kapsül sıfırlanmaz", KK, "            NavigatorKuculmesi.skKabuk.sifirla()\n        }\n    }", "        }\n    }", "S"),
    ("M4 yanlış dünyanın kayması", KK, "SKUstKayma.icin(dunya).yaz(0)", "SKUstKayma.icin(.terminal).yaz(0)", "S"),
    ("M5 pil değişimini dinler, çipi değil", KK, ".onChange(of: durum.rayCipi[dunya]) { _, _ in", ".onChange(of: durum.altPil[dunya]) { _, _ in", "S"),
    ("M6 sıfır yerine tavan", KK, "SKUstKayma.icin(dunya).yaz(0)", "SKUstKayma.icin(dunya).yaz(SKUstKayma.tavan)", "S"),
    ("M7 görünen çip başka kaynaktan", KK, ".skKabugu(dunya, etkinCip: durum.rayCipi[dunya] ??", ".skKabugu(dunya, etkinCip: nil ??", "O"),
    ("M8 efekt dokunuşu hep açık", KB, ".allowsHitTesting(o <= 0.5)", ".allowsHitTesting(true)", "O"),
    ("M9 yaz alt sınırı kalkar", KB, "let yeni = min(max(0, ham), Self.tavan)", "let yeni = min(ham, Self.tavan)", "O"),
    ("KONTROL yorum satırı", KK, "        .onChange(of: durum.rayCipi[dunya]) { _, _ in\n",
     "        .onChange(of: durum.rayCipi[dunya]) { _, _ in\n            // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X320_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x320-mut-") as d:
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
