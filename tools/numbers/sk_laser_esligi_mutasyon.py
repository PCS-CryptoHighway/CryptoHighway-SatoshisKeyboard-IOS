#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_laser_esligi_guard` gerçekten görüyor mu (M4 · I5-a)

Motorun (`CryptoHighway/SK/Lfk/SKLaserMotoru.swift`) GEÇİCİ bir kopyası tek
tek bozulur ve nöbet `--motor <kopya>` ile koşar: her mutant KIRMIZI olmalı.
Kaynak dosyaya YAZILMAZ (kopya geçici dizinde). Çapa bulunamayan mutant da
KIRMIZI sayılır (sınav sessizce küçülmesin).

⚠ BİLİNEN SAĞ KALANLAR (yazılı, sınava alınmadı — 2026-10-01 ölçümü):
  · sönme ↔ kırılma sırası: iki olayın TAM aynı ms'ye düşmesi gerekir
    (kayan noktada sentetik oyuncu bunu üretmedi; Cool Head varken fark
    `windowEnd`in 450 ms'sidir).
  · Slow Glow bitişinin `<` ↔ `<= +1 ms` sınırı: bir doğumun o 1 ms'ye
    düşmesi gerekir. Slow Glow'un kendisi (×2 ömür) aşağıda ölçülür.

Koşum: python3 tools/numbers/sk_laser_esligi_mutasyon.py
(Bu dosya nöbet DEĞİLDİR: kuyruğunda `main` çağrısı `raise SystemExit` ile.)
"""
from __future__ import annotations

import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
MOTOR = KOK / "CryptoHighway/SK/Lfk/SKLaserMotoru.swift"
NOBET = KOK / "tools/numbers/sk_laser_esligi_guard.py"

MUTANTLAR = [
    ("dahil-sinir", "(dahil ? t > sinir : t >= sinir)", "(t >= sinir)"),
    ("iska-cezasi", "pencereSonu -= SKLaserSabitleri.iskaCezasiMs", "pencereSonu -= 0"),
    ("erime", "pencereMaks / (1 - etkiler.erimeYuzde / 100)", "pencereMaks"),
    ("yavas-yok", "(t < yavasSonu ? 2 : 1)", "1"),
    ("asiri-yuk", "kombo += asiriYuk > 0 ? 2 : 1", "kombo += 1"),
    ("kalkan", "if kalkan {", "if false {"),
    ("sansli", "(sansli ? 100 : 0)", "0"),
    ("ilk-esya", "zorla: esyaZorla ? .item : nil", "zorla: nil"),
    ("ulp", "t0 <= sonDefterAni ? sonDefterAni.nextUp : t0", "t0"),
    ("gec-teslim", "let t0 = max(t, simdi)", "let t0 = t"),
    ("ilk-dogus", "static let ilkDogusMs: Double = 250", "static let ilkDogusMs: Double = 251"),
]


def main() -> int:
    asil = MOTOR.read_text(encoding="utf-8")
    kotu = 0
    # Kontrol: bozulmamış kopya YEŞİL olmalı.
    with tempfile.TemporaryDirectory() as td:
        k = Path(td) / "SKLaserMotoru.swift"
        k.write_text(asil, encoding="utf-8")
        r = subprocess.run([sys.executable, str(NOBET), "--motor", str(k)], capture_output=True, text=True)
        print(f"{'✅' if r.returncode == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r.returncode}")
        kotu += r.returncode != 0
        for ad, eski, yeni in MUTANTLAR:
            if eski not in asil:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            k.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            r = subprocess.run([sys.executable, str(NOBET), "--motor", str(k)], capture_output=True, text=True)
            ok = r.returncode == 1
            print(f"{'✅' if ok else '🔴'} {ad} → çıkış {r.returncode}")
            kotu += not ok
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
