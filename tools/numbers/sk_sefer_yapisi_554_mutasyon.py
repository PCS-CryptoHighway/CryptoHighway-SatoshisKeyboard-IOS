#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_sefer_yapisi_554_guard.py (554 K1, 2026-11-02)

  M1  K · hep reveal (`if true`) — 548 penceresinin hâli: her saniye animasyonlu transaction
  M2  K · hiç reveal (reveal dalı da animasyonsuz)
  M3  D · iz tur durumunu atlar (tur kapanışı → karne reveal'i kaybolur)
  M4  D · iz sefer durumunu atlar (BITTI/IFLAS reveal'i kaybolur)
  M5  D · ilk okuma reveal'siz (`eski == nil` → false)
  M6  K · `yapiIzi` sefer durumunu sabitler
  M7  K · saf katman SwiftUI içe aktarıyor
  M8  D · iz P09 ara karnesini atlar (iniş d1 Z1)
  M9  D · iz tur içi an sayısını atlar (P09 okuma · P06 dolum; iniş d1 Z1)
  M10 K · oynatıcı ara karneyi ize koymaz (Z1)
  M11 K · oynatıcı okumaları saymaz (Z1)

Her mutasyon kopya ağaçta (`SK_TRAIN_KOK`), kaynak YAZILMAZ. ⚠ Nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_sefer_yapisi_554_guard.py")
SAF = "CryptoHighway/SK/Train/SKSeferYapisi.swift"
OYN = "CryptoHighway/SK/Train/SKDersOynatici.swift"
DOSYALAR = (SAF, OYN, "tools/numbers/sk_sefer_yapisi_554_probe.swift", "tools/numbers/sk_sefer_yapisi_554_guard.py")

MUTANTLAR = (
    ("M1 hep reveal", OYN, "            if SKSeferYapisi.degisti(eski: sefer.map(Self.yapiIzi), yeni: Self.yapiIzi(yeni)) {\n", "            if true {\n"),
    ("M2 hiç reveal", OYN, "                RDLMotion.akici(RDLMotion.reveal) { sefer = yeni }\n            } else {\n",
     "                sefer = yeni\n            } else {\n"),
    ("M3 iz tur durumsuz", SAF, 'turlar.map { $0.id + ":" + $0.durum + ":" + String($0.anlar) }', 'turlar.map { $0.id + ":" + String($0.anlar) }'),
    ("M4 iz sefer durumsuz", SAF, '[durum, araKarne ? "araKarne" : "-"] + turlar.map', '["-", araKarne ? "araKarne" : "-"] + turlar.map'),
    ("M8 iz ara karneyi atlar (Z1)", SAF, '[durum, araKarne ? "araKarne" : "-"] + turlar.map', '[durum, "-"] + turlar.map'),
    ("M9 iz an sayısını atlar (Z1)", SAF, 'turlar.map { $0.id + ":" + $0.durum + ":" + String($0.anlar) }', 'turlar.map { $0.id + ":" + $0.durum + ":0" }'),
    ("M5 ilk okuma reveal'siz", SAF, "guard let eski else { return true }", "guard let eski else { return false }"),
    ("M6 yapiIzi sefer durumu sabit", OYN, "SKSeferYapisi.iz(durum: s.durum.rawValue, araKarne:", 'SKSeferYapisi.iz(durum: "ACIK", araKarne:'),
    ("M10 yapiIzi ara karneyi atlar (Z1)", OYN, "araKarne: s.araKarne != nil,", "araKarne: false,"),
    ("M11 anSayisi okumaları saymaz (Z1)", OYN, 'return [g["okumalar"]?.dizi ?? [], dolumlar].flatMap { $0 }.count', "return dolumlar.count"),
    ("M7 saf katman SwiftUI", SAF, "import Foundation\n", "import Foundation\nimport SwiftUI\n"),
)


def kos(kok: Path) -> int:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=dict(os.environ, SK_TRAIN_KOK=str(kok)))
    return r.returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory(prefix="sk-sefer-yapisi-554-mut-") as d:
        td = Path(d)
        for rel in DOSYALAR:
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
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
