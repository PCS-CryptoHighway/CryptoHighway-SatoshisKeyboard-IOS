#!/usr/bin/env python3
"""X321 YAPIŞKAN KART BANDI — mutasyon koşusu (2026-11-16) · tools/numbers/x321_yapiskan_bant_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X321_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x321_yapiskan_bant_guard.py"
KRT = "CryptoHighway/Components/LFAGame/LFAPairSelectCard.swift"
KB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
STR = "CryptoHighway/View/Main/Streak/StreakHubView.swift"
LB = "CryptoHighway/View/Main/LeaderBoard/LeaderBoard.swift"

MUTANTLAR = [
    ("M1 zemin başlıkta biter (x311 hâli)", KRT,
     "                    .background(alignment: .bottom) {\n                        if yapisikMi {\n                            DoctrineBarTint()\n                                .frame(height: max(0, olcu.kartAlt))\n",
     "                    .background {\n                        if yapisikMi {\n                            DoctrineBarTint()\n", "Z"),
    ("M2 boy sabit sayı", KRT, ".frame(height: max(0, olcu.kartAlt))", ".frame(height: 120)", "Z"),
    ("M3 hizası tepe (aşağı uzar)", KRT, "                    .background(alignment: .bottom) {\n                        if yapisikMi {",
     "                    .background(alignment: .top) {\n                        if yapisikMi {", "Z"),
    ("M4 yeni renk", KRT, "                            DoctrineBarTint()\n                                .frame",
     "                            Color.black\n                                .frame", "Z"),
    ("M5 kaydırmada @State", KRT, "    @State private var yapisikMi = false\n",
     "    @State private var yapisikMi = false\n    @State private var ustPay: CGFloat = 0\n", "Z"),
    ("M6 saat şeridi tam opak (kök değişti)", KB, "static let dolu: Double = 0.8", "static let dolu: Double = 1", "O"),
    ("M7 Streak kalıp dışı", STR, "LFAYapiskanIcerik(mod: .hub)", "LFAYapiskanIcerikEski(mod: .hub)", "O"),
    ("M8 yeni kalıp dışı yapışkan kart", LB, "LFAModeStickyHeader(currentMode: .rank)", "LFAModeStickyHeader(currentMode: .hub)", "O"),
    ("M9 kart dosyası yok", KRT, None, None, "V1"),
    ("KONTROL yorum satırı", KRT, "                LFAModeStickyHeader(currentMode: mod)\n",
     "                // kontrol\n                LFAModeStickyHeader(currentMode: mod)\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X321_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x321y-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.jpg", "*.mp3", "*.wav", "*.ttf", "*.otf", "*.json"))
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
