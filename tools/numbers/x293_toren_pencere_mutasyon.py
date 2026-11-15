#!/usr/bin/env python3
"""X293 TÖREN PENCERESİ — mutasyon koşusu (2026-11-15) · tools/numbers/x293_toren_pencere_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X293_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x293_toren_pencere_guard.py"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"
PERDE = "CryptoHighway/NewComponents/Pulse/LivingGlassLayer.swift"
TERMINAL = "CryptoHighway/View/Main/Terminal/NewTerminalView.swift"

MUTANTLAR = [
    ("M1 SK'de pencere yolu sökülür (kapsül yine görünür)", PERDE, '            if SKKabukSecimi.ortak.mod == .sk, AwakeningPenceresi.ac() { return }\n',
     '', 'P1'),
    ("M2 pencere yolu Classic'e uygulanır", PERDE, '            if SKKabukSecimi.ortak.mod == .sk, AwakeningPenceresi.ac() { return }\n',
     '            if SKKabukSecimi.ortak.mod == .classic, AwakeningPenceresi.ac() { return }\n', 'P1'),
    ('M3 pencere yolu bayraktan önce (tören iki kez)', PERDE, '            AwakeningGate.hasAwakenedThisLaunch = true\n            // X293',
     '            if SKKabukSecimi.ortak.mod == .sk, AwakeningPenceresi.ac() { return }\n            AwakeningGate.hasAwakenedThisLaunch = true\n            // X293', 'P1'),
    ('M4 ikinci çağrı doğar', TERMINAL, '        .overlay(AwakeningHost())\n',
     '        .overlay(AwakeningHost())\n        .onAppear { _ = AwakeningPenceresi.ac() }\n', 'P1'),
    ('M5 perde ana pencerenin altında', PERDE, '        perde.windowLevel = .normal + 1\n        perde.backgroundColor = .clear\n        let kok = UIHostingController(rootView: AwakeningOverlay(bitti: {\n            pencere',
     '        perde.windowLevel = .normal\n        perde.backgroundColor = .clear\n        let kok = UIHostingController(rootView: AwakeningOverlay(bitti: {\n            pencere', 'P2'),
    ('M6 perde bitince kalkmaz', PERDE, '            pencere?.isHidden = true\n            pencere = nil\n',
     '            pencere = nil\n', 'P2'),
    ('M7 perde tutulmaz (hemen düşer)', PERDE, '        pencere = perde\n        return true',
     '        return true', 'P2'),
    ('M8 iki perde koruması kalkar', PERDE, '        guard pencere == nil,\n              let sahne',
     '        guard let sahne', 'P2'),
    ('M9 kapı penceresi seviyesi ayrışır', KOORD, '        perde.windowLevel = .normal + 1\n',
     '        perde.windowLevel = .alert\n', 'P2'),
    ('M10 Classic bindirmesi sökülür', PERDE, '            if show { AwakeningOverlay() }\n',
     '            EmptyView()\n', 'P3'),
    ('KONTROL yorum satırı', PERDE, 'enum AwakeningGate {\n',
     'enum AwakeningGate {\n    // kontrol\n', None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X293_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x293-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings", "*.mp4", "*.mp3", "*.wav"))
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
                ok = k != 0 and any(l.strip().startswith(f"🔴 X293 {beklenen}:") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
