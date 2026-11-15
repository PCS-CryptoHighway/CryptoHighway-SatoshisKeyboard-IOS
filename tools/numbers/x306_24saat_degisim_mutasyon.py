#!/usr/bin/env python3
"""X306 24 SAAT DEĞİŞİM — mutasyon koşusu (2026-11-15) · tools/numbers/x306_24saat_degisim_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X306_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x306_24saat_degisim_guard.py"
SAF = "CryptoHighway/NewComponents/Crypto/SK24SaatDegisim.swift"
MVM = "CryptoHighway/ViewModel/MarketViewModel.swift"
SERVIS = "CryptoHighway/Service/BackendService/MarketService.swift"

MUTANTLAR = [
    ("M1 referans işareti ters (anlık + değişim)", SAF, "let r = anlik - degisim", "let r = anlik + degisim", "D"),
    ("M2 yüzde anlık fiyata bölünür", SAF, "yuzde: d / referans * 100", "yuzde: d / canli * 100", "D"),
    ("M3 canlı yokken sıfır uydurulur", SAF, "return Goruntu(degisim: gelenDegisim, yuzde: gelenYuzde)", "return Goruntu(degisim: 0, yuzde: 0)", "D"),
    ("M4 anlık 0 iken referans kurulur", SAF, "guard let degisim, degisim.isFinite, anlik.isFinite, anlik > 0", "guard let degisim, degisim.isFinite, anlik.isFinite", "D"),
    ("M5 negatif referans geçer", SAF, "return r.isFinite && r > 0 ? r : nil", "return r", "D"),
    ("M6 sonsuz canlı geçer", SAF, "canli.isFinite, canli > 0 else", "canli > 0 else", "D"),
    ("M7 depo yazarı bağlamaz (eski hâl)", MVM, "                self.lastPrice = price\n                self.degisimiCanliyaBagla()\n                self.applyTickToCandles(price: price)\n                self.tazelikYaz()",
     "                self.lastPrice = price\n                self.applyTickToCandles(price: price)\n                self.tazelikYaz()", "R"),
    ("M8 WS yazarı bağlamaz", MVM, "                self.lastPrice = price\n                self.degisimiCanliyaBagla()\n                self.applyTickToCandles(price: price)\n            }",
     "                self.lastPrice = price\n                self.applyTickToCandles(price: price)\n            }", "R"),
    ("M9 referans yüksek uçtan", MVM, "self.gun24Referans = ticker.gun24Referans",
     "self.gun24Referans = SK24SaatDegisim.referans(anlik: ticker.high24h ?? 0, degisim: ticker.priceChange24h)", "R"),
    ("M16 ticker referansı yüksek uçtan", SERVIS, "SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h)",
     "SK24SaatDegisim.referans(anlik: high24h ?? 0, degisim: priceChange24h)", "K"),
    ("M10 ticker gelince bağlanmaz", MVM, "                    self.degisimiCanliyaBagla()\n                    self.day24High", "                    self.day24High", "R"),
    ("M11 sembol değişince referans kalır", MVM, "self.dayChangeBilinen = false; self.gun24Referans = nil }", "self.dayChangeBilinen = false }", "R"),
    ("M12 bağlayıcı ticker fiyatını kullanır", MVM, "canli: lastPrice, gelenDegisim", "canli: day24High, gelenDegisim", "R"),
    ("M13 başka bir yazar dayChange'i sıfırlar", MVM, "        if canliTikUygulandi { canliTikUygulandi = false }\n",
     "        if canliTikUygulandi { canliTikUygulandi = false }\n        self.dayChange = 0\n", "R"),
    ("M14 saf blok UIKit alır", SAF, "import Foundation\n", "import Foundation\nimport UIKit\n", "K"),
    ("M15 ticker currentPrice taşımaz", SERVIS, "    let currentPrice: Double\n    let high24h", "    let currentPrice: Double?\n    let high24h", "K"),
    ("KONTROL yorum satırı", SAF, "enum SK24SaatDegisim {\n", "enum SK24SaatDegisim {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X306_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=900)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x306-mut-") as d:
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
