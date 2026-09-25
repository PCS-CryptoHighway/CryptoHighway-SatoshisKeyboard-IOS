#!/usr/bin/env python3
"""
`sk_strike_sozlesme_guard` mutasyonu — her bozulma KIRMIZI olmalı, kontrol yeşil.
Gerçek dosyaya dokunmaz: bozuk kopya geçici dizine, nöbet `SK_STRIKE_SWIFT` ile ona bakar.

  M1 S1 · canlı `pnlPct` → `pnlYuzde` (yazım farkı: alan hep nil)
  M2 S2 · alan `percentile: Int?` → `Int` (sunucu null gönderir: decode çöker)
  M3 S2 · `playersLive: Int?` → `Int` (sunucu ölçemezse null)
  M4 S3 · `windowHours: Double` → `Int` (sunucuda `ALAN_PENCERE_MS / 3_600_000`)
  M5 S1 · maliyet `slippage` → `slip`

Elle koşum:  python3 tools/numbers/sk_strike_sozlesme_mutasyon.py
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_strike_sozlesme_guard.py"
KAYNAK = KOK / "CryptoHighway/SK/Uyanis/SKUyanisStrikeServisi.swift"

MUTASYONLAR = [
    ("M1 ad", "    let pnlPct: Double?\n}\n\nprivate struct SKStrikeAcGovdesi", "    let pnlYuzde: Double?\n}\n\nprivate struct SKStrikeAcGovdesi"),
    ("M2 null percentile", "    let percentile: Int?", "    let percentile: Int"),
    ("M3 null playersLive", "    let playersLive: Int?", "    let playersLive: Int"),
    ("M4 tamsayı windowHours", "    let windowHours: Double", "    let windowHours: Int"),
    ("M5 ad maliyet", "    let slippage: Double", "    let slip: Double"),
]


def kos(yol: Path) -> int:
    env = dict(os.environ, SK_STRIKE_SWIFT=str(yol))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    ham = KAYNAK.read_text(encoding="utf-8")
    sonuc = []
    with tempfile.TemporaryDirectory() as d:
        kopya = Path(d) / KAYNAK.name
        kopya.write_text(ham, encoding="utf-8")
        kontrol = kos(kopya)
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, eski, yeni in MUTASYONLAR:
            if ham.count(eski) != 1:
                print(f"{ad}: ÇIPA {ham.count(eski)} kez — mutasyon uygulanamadı 🔴")
                sonuc.append(False)
                continue
            kopya.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            k = kos(kopya)
            print(f"{ad}: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'}")
            sonuc.append(k == 1)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} kırmızı · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
