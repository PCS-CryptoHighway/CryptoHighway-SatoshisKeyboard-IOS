#!/usr/bin/env python3
"""
`sk_strike_yoklama_guard` mutasyonu — her bozulma KIRMIZI olmalı, kontrol yeşil.
Gerçek dosyaya dokunmaz: bozuk kopya geçici dizine, nöbet
`SK_STRIKE_YOKLAMA_SERVIS` / `SK_STRIKE_YOKLAMA_AKIS` ile ona bakar.

  M1 Y1 · aralık 1000 → 250 (eski hız: saniyede ~4)
  M2 Y1 · serviste ikinci sabit `static let yoklamaMs = 250` geri gelir
  M3 Y2 · döngü sayı yazılmış uykuya döner (`.milliseconds(250)`)
  M4 Y3 · son uyanış hizası sökülür (kalan ne olursa olsun aralık) → sonuç gecikir
  M5 Y3 · `min` sökülür (kalan uzunken 14 sn uyur) → canlı işaret donar / hız bozulur
  M6 Y3 · kalan ≤ 0 kapısı sökülür → sıkı döngü (0 ms uyku)

Elle koşum:  python3 tools/numbers/sk_strike_yoklama_mutasyon.py
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_strike_yoklama_guard.py"
SERVIS = KOK / "CryptoHighway/SK/Uyanis/SKUyanisStrikeServisi.swift"
AKIS = KOK / "CryptoHighway/SK/Uyanis/SKUyanisAkisi.swift"

# (ad, dosya, eski, yeni)
MUTASYONLAR = [
    ("M1 aralık 250", "servis", "static let aralikMs = 1000", "static let aralikMs = 250"),
    ("M2 ikinci sabit", "servis", "    static let ortak = SKStrikeServisi()\n",
     "    static let ortak = SKStrikeServisi()\n    static let yoklamaMs = 250\n"),
    ("M3 sayı yazılmış uyku", "akis",
     "try? await Task.sleep(for: .milliseconds(SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: kalanMs)))",
     "try? await Task.sleep(for: .milliseconds(250))"),
    ("M4 hiza yok", "servis", "return min(aralikMs, k)", "return aralikMs"),
    ("M5 min yok", "servis", "return min(aralikMs, k)", "return k"),
    ("M6 sıkı döngü", "servis", "guard let k = kalanMs, k > 0 else { return aralikMs }",
     "guard let k = kalanMs else { return aralikMs }"),
]


def kos(servis: Path, akis: Path) -> int:
    env = dict(os.environ, SK_STRIKE_YOKLAMA_SERVIS=str(servis), SK_STRIKE_YOKLAMA_AKIS=str(akis))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def main() -> int:
    ham = {"servis": SERVIS.read_text(encoding="utf-8"), "akis": AKIS.read_text(encoding="utf-8")}
    sonuc = []
    with tempfile.TemporaryDirectory() as d:
        yol = {"servis": Path(d) / SERVIS.name, "akis": Path(d) / AKIS.name}
        for k, v in ham.items():
            yol[k].write_text(v, encoding="utf-8")
        kontrol = kos(yol["servis"], yol["akis"])
        print(f"kontrol (değişmemiş kopya): çıkış {kontrol} {'✅' if kontrol == 0 else '🔴'}")
        for ad, dosya, eski, yeni in MUTASYONLAR:
            if ham[dosya].count(eski) != 1:
                print(f"{ad}: ÇIPA {ham[dosya].count(eski)} kez — mutasyon uygulanamadı 🔴")
                sonuc.append(False)
                continue
            yol[dosya].write_text(ham[dosya].replace(eski, yeni, 1), encoding="utf-8")
            k = kos(yol["servis"], yol["akis"])
            yol[dosya].write_text(ham[dosya], encoding="utf-8")
            print(f"{ad}: çıkış {k} {'✅ kırmızı' if k == 1 else '🔴 yakalanmadı'}")
            sonuc.append(k == 1)
    print(f"MUTASYON {sum(sonuc)}/{len(MUTASYONLAR)} kırmızı · kontrol {'yeşil' if kontrol == 0 else 'KIRMIZI'}")
    return 0 if kontrol == 0 and all(sonuc) else 1


if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
