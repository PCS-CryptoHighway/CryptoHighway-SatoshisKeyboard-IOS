#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — eski build tuzağı (P11 sabitleri → `SKTpSlKipYok`) nöbeti gerçekten görüyor mu

Her mutant bir yasayı bozar (P11 adı eski tetikleyiciyle kesişir · sunucu-açar çifti · boş hâl bağı); `sk_tpsl_kip_yok_p11_guard`
onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_tpsl_kip_yok_p11_guard.py"
ADL = "tools/numbers/sk_p11_sabit_adlari.txt"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipTpSlTur.swift"

MUTANTLAR = [
    ("M1 P11 TP_SL_MIN taşır", ADL, "STOP_MIN\n", "STOP_MIN\nTP_SL_MIN\n"),
    ("M2 P11 FLAG_MS taşır", ADL, "TP_KAT\n", "TP_KAT\nFLAG_MS\n"),
    ("M3 P11 TP_SL_VARSAYILAN taşır", ADL, "STOP_VARSAYILAN\n", "TP_SL_VARSAYILAN\n"),
    ("M4 P11 SERIES + SYMS", ADL, "AYNI_UCRET\n", "AYNI_UCRET\nSERIES\nSYMS\n"),
    ("M5 boş hâl bağı kopar", KAL, "            case nil: SKTpSlKipYok()\n", "            case nil: EmptyView()\n"),
    ("M6 boş hâl görünümü yok", KAL, "private struct SKTpSlKipYok: View", "private struct SKTpSlKipYokX: View"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        (td / ADL).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / ADL, td / ADL)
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


# Mutasyon betiği nöbet DEĞİL (süit keşif desenini taşımaz). Elle koşum: python3 tools/numbers/sk_tpsl_kip_yok_p11_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
