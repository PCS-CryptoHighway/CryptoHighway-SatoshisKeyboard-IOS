#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `sk_rota_guard` gerçekten görüyor mu (M4 · I5-a)

Kaynak ağacın GEÇİCİ kopyası (yalnız okunan üç dosya + `CryptoHighway/SK`)
tek tek bozulur, nöbet `SK_ROTA_KOK=<kopya>` ile koşar: her mutant KIRMIZI
olmalı. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_rota_guard.py"

MUTANTLAR = [
    ("lfk-basliksiz", "CryptoHighway/SK/Lfk/SKLfkKoku.swift", "govde.pageTitle(AppLocale.t(Self.dilAnahtari))", "govde"),
    ("laser-iskelet", "CryptoHighway/SK/Lfk/SKLaserKoku.swift", "SKLaserSayfasi(odagaGec:", "SKM3KokIskeleti(dilAnahtari: \"x\", baslik: \"X\", bilgi: nil); SKLaserSayfasi(odagaGec:"),
    ("hedef-eslemesi", "CryptoHighway/Routing/MainFlowRouter.swift", "case .skLfkKoku: SKLfkKoku()", "case .skLfkKoku: EmptyView()"),
    ("itme", "CryptoHighway/Routing/MainFlowRouter.swift", "activePath.append(.skLaserKoku)", "activePath.append(.skLsaKoku)"),
    ("yurut", "CryptoHighway/SK/Kabuk/SKYol.swift", "case .lfk:                  router.pushSkLfk()", "case .lfk:                  break"),
    ("kare-kapisi", "CryptoHighway/SK/Kabuk/SKKokKabuk.swift", 'firstIndex(of: "-sk_yol")', 'firstIndex(of: "-sk_yok")'),
]


def kopya(td: Path) -> None:
    shutil.copytree(KOK / "CryptoHighway/SK", td / "CryptoHighway/SK")
    (td / "CryptoHighway/Routing").mkdir(parents=True)
    shutil.copy2(KOK / "CryptoHighway/Routing/MainFlowRouter.swift", td / "CryptoHighway/Routing/MainFlowRouter.swift")


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_ROTA_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if eski not in asil:
                print(f"🔴 {ad}: ÇAPA YOK")
                kotu += 1
                continue
            p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            r = kos(td)
            p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
