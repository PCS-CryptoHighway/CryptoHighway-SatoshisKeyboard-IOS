#!/usr/bin/env python3
"""MUTASYON — `canli_dil_guard`: rozet eski dile dönünce KIRMIZI mı?
M1 · `sim.badge` EN değeri "SIMULATED" yapılır → kırmızı (taban aşıldı).
M2 · Swift'e `Text("Simulated trade")` eklenir → kırmızı.
Sonda dosyalar birebir geri yüklenir ve nöbet yeşil olmalı.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
G = KOK / "tools/numbers/canli_dil_guard.py"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
SW = KOK / "CryptoHighway/View/Main/Settings/Settings.swift"


def kos() -> int:
    return subprocess.run([sys.executable, str(G)], capture_output=True).returncode


def main() -> int:
    en, sw = EN.read_text(encoding="utf-8"), SW.read_text(encoding="utf-8")
    sonuc = []
    try:
        EN.write_text(en.replace('"sim.badge" = "VIRTUAL $";', '"sim.badge" = "SIMULATED";'), encoding="utf-8")
        sonuc.append(("M1 rozet SIMULATED'a döndü", kos() == 1))
        EN.write_text(en, encoding="utf-8")
        SW.write_text(sw + '\nprivate let _m = Text("Simulated trade")\n', encoding="utf-8")
        sonuc.append(("M2 Swift literal 'Simulated'", kos() == 1))
    finally:
        EN.write_text(en, encoding="utf-8")
        SW.write_text(sw, encoding="utf-8")
    sonuc.append(("geri yüklendi → yeşil", kos() == 0))
    for ad, ok in sonuc:
        print(("✅ " if ok else "🔴 ") + ad)
    return 0 if all(ok for _, ok in sonuc) else 1


if __name__ == "__main__":
    raise SystemExit(main())
