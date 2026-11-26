#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — Terminal pazar kalıntısı nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (pazar değişince form kalır) geri getirir; `terminal_pazar_guard`
onunla ölmek zorundadır (çıkış 1). `CryptoHighway/SK/Terminal/` GEÇİCİ kopyası bozulur, nöbet
`SK_TPAZAR_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/terminal_pazar_guard.py"
TER = "CryptoHighway/SK/Terminal"
TDUR = f"{TER}/SKTerminalDurumu.swift"
LISTE = f"{TER}/SKPazarListesi.swift"
TAHTA = f"{TER}/SKTahtaPaneli.swift"
AJAN = f"{TER}/SKAjanDurumu.swift"
KAPI = 'var sembol = "BTC" { didSet { if sembol != oldValue { pazarDegisti() } } }'

MUTANTLAR = [
    ("M1 pazar değişince form kalır (eski)", TDUR, KAPI, 'var sembol = "BTC"'),
    ("M2 aynı pazarda da siler (oldValue kapısı yok)", TDUR, KAPI, 'var sembol = "BTC" { didSet { pazarDegisti() } }'),
    ("M3 TP kalır", TDUR, '        tpMetni = ""; slMetni = ""; trailMetni = ""\n', '        slMetni = ""; trailMetni = ""\n'),
    ("M4 SL kalır", TDUR, '        tpMetni = ""; slMetni = ""; trailMetni = ""\n', '        tpMetni = ""; trailMetni = ""\n'),
    ("M5 TRAIL kalır", TDUR, '        tpMetni = ""; slMetni = ""; trailMetni = ""\n', '        tpMetni = ""; slMetni = ""\n'),
    ("M6 eski kotasyon kalır (ETH formunda BTC likidasyonu)", TDUR, "        sonKotasyon = nil\n        bant.girdiDegisti()\n", "        bant.girdiDegisti()\n"),
    ("M7 marj da silinir (pilot korur)", TDUR, '        sonKotasyon = nil\n        bant.girdiDegisti()\n', '        sonKotasyon = nil\n        marjMetni = ""\n        bant.girdiDegisti()\n'),
    ("M8 önerilen yön silinir (ön dolum yönü düşer)", TDUR, '        sonKotasyon = nil\n        bant.girdiDegisti()\n', '        sonKotasyon = nil\n        onerilenYon = nil\n        bant.girdiDegisti()\n'),
    ("M9 kaldıraç silinir", TDUR, '        sonKotasyon = nil\n        bant.girdiDegisti()\n', '        sonKotasyon = nil\n        kaldirac = nil\n        bant.girdiDegisti()\n'),
    ("M10 saklı sembol alanı (kapıyı atlayan)", TDUR, KAPI, KAPI + '\n    var _sembol: String { get { sembol } }'),
    ("M11 dördüncü yazan (nöbete girmeden)", LISTE, "                            durum.sembol = s\n",
     "                            durum.sembol = s\n                            durum.sembol = s\n"),
    ("M12 tahta kopyası sıfırlamayı kendisi yapar", TAHTA, "        durum.sembol = m\n",
     '        durum.sembol = m\n        durum.tpMetni = ""\n'),
    ("M13 SK·AI pazarı başka kapıdan yazar", AJAN, "            if let sembol { d.sembol = sembol }\n", "            _ = sembol\n"),
    ("M14 sıfırlama didSet dışında da çağrılır", TDUR, "    func kotasyonDustu() { sonKotasyon = nil }\n",
     "    func kotasyonDustu() { sonKotasyon = nil; pazarDegisti() }\n"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TPAZAR_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for p in (KOK / TER).rglob("*.swift"):
            h = td / p.relative_to(KOK)
            h.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, h)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
