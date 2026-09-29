#!/usr/bin/env python3
"""
`disclaimer_ayna_guard` mutasyonu — her bozulma KIRMIZI olmalı, kontrol yeşil.
Gerçek dosyaya dokunmaz: bozuk kopya scratch'e yazılır, nöbet
`DISCLAIMER_AYNA_IOS` ile ona bakar.

  M1 "Virtual money" → "Fake money" (EN, orkestra ders düzeltmesi geri)
  M2 TR "Kaynak İzi" satırı eski mutlak iddiaya ("gerçek borsa kurallarını izler")
  M3 EN başlık 1.3'e ("Welcome to CryptoHighway")
  M4 TR son satır silinir (satır sayısı)
  M5 EN düğme ("I understand", büyük/küçük harf)
  M6 EN Jupiter maddesinin JUP referans cümlesi sökülür (09-28 hâli)
  M7 TR Jupiter maddesinde PAXG düşer
  M8 EN Jupiter maddesi Binance maddesinin önüne geçer (sıra)

Elle koşum:  python3 tools/numbers/disclaimer_ayna_mutasyon.py
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/disclaimer_ayna_guard.py"
KAYNAK = KOK / "CryptoHighway/ViewModel/DisclaimerViewModel.swift"

MUTASYONLAR = [
    ("M1 sahte para", "Real prices. Virtual money.", "Real prices. Fake money."),
    ("M2 mutlak iddia", "oyunun yayımlanmış kurallarını izler; kurallar gerçek borsa kurallarından alınmıştır ve gerçek dünyadan gelen her sayı kaynak kodunu taşır (Kaynak İzi)",
     "canlı fiyata karşı gerçek borsa kurallarını izler"),
    ("M3 eski başlık", 'title: "Live Data · Virtual $"', 'title: "Welcome to CryptoHighway"'),
    ("M4 satır sil", '                "• Devam ederek, bunun gerçek dünya parasal değeri olmayan bir oyun olduğunu anladığını ve bu şartları kabul ettiğini onaylarsın.",\n', ""),
    ("M5 düğme", 'acceptLabel: "I Understand"', 'acceptLabel: "I understand"'),
    # 09-29 Jupiter maddesi (Server 4c470974): JUP referans cümlesi + PAXG + yer.
    ("M6 JUP cümlesi sökülür", '"• BTC, ETH, SOL, JUP and PAXG appear only as live price references for gameplay. CryptoHighway',
     '"• CryptoHighway'),
    ("M7 TR PAXG düşer", "• BTC, ETH, SOL, JUP ve PAXG yalnızca", "• BTC, ETH, SOL ve JUP yalnızca"),
    ("M8 Jupiter Binance'in önüne",
     '                "• Binance is a trademark of its owner. CryptoHighway is not affiliated with, endorsed by, sponsored by or licensed by Binance. We only read its public market data.",\n'
     '                "• BTC, ETH, SOL, JUP and PAXG appear only as live price references for gameplay. CryptoHighway is not affiliated with Jupiter or any other crypto project, and it does not sell, hold or transfer any crypto asset.",\n',
     '                "• BTC, ETH, SOL, JUP and PAXG appear only as live price references for gameplay. CryptoHighway is not affiliated with Jupiter or any other crypto project, and it does not sell, hold or transfer any crypto asset.",\n'
     '                "• Binance is a trademark of its owner. CryptoHighway is not affiliated with, endorsed by, sponsored by or licensed by Binance. We only read its public market data.",\n'),
]


def kos(yol: Path) -> int:
    env = dict(os.environ, DISCLAIMER_AYNA_IOS=str(yol))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    ham = KAYNAK.read_text(encoding="utf-8")
    sonuc = []
    with tempfile.TemporaryDirectory() as d:
        kopya = Path(d) / "DisclaimerViewModel.swift"
        kopya.write_text(ham, encoding="utf-8")
        kontrol = kos(kopya)
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, eski, yeni in MUTASYONLAR:
            if eski not in ham:
                print(f"{ad}: ÇIPA YOK — mutasyon uygulanamadı 🔴")
                sonuc.append(False)
                continue
            kopya.write_text(ham.replace(eski, yeni, 1), encoding="utf-8")
            k = kos(kopya)
            print(f"{ad}: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'}")
            sonuc.append(k == 1)
    yakalanan = sum(sonuc)
    print(f"MUTASYON {yakalanan}/{len(MUTASYONLAR)} kırmızı · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and yakalanan == len(MUTASYONLAR) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
