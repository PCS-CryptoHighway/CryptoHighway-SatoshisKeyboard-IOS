#!/usr/bin/env python3
"""
MUTASYON SINAVI — sk_train_sembol_guard.py (P09 pencere bulgusu 1, 2026-11-02)

  M1  S1 · P09 ham SYM (555'in bulduğu hata: `SKKalipRejim` temizlemez → 400)
  M2  S1 · P04 ham SYM (`SKKalipBolge` temizlemez)
  M3  S1 · P08 `taban` ham (`SKTasfiyeKurulumu`)
  M4  S1 · P02 grafiğe ham `s` (satır içi temizle söküldü)
  M5  S1 · P06 plan sembolü ham (`SKP06Parcalari`)
  M6  S1 · P05 literal «BTCUSDT» (ilan dışı literal)
  M7  S3 · `temizle` USDT ekini düşürmüyor
  M8  S1 · Server listesi dışında yeni literal («DOGE»)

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
NOBET = Path(__file__).with_name("sk_train_sembol_guard.py")
T = "CryptoHighway/SK/Train/"
REJ, BOL, TAS, SIN, P06, P05 = (T + "Kalip/SKKalipRejim.swift", T + "Kalip/SKKalipBolge.swift", T + "Kalip/SKKalipTasfiye.swift",
                                 T + "Kalip/SKKalipSinyal.swift", T + "SKP06Parcalari.swift", T + "SKP05Parcalari.swift")
BES = "CryptoHighway/SK/Terminal/SKTerminalBesleme.swift"

MUTANTLAR = (
    ("M1 P09 ham SYM (555 bulgusu)", REJ, 'sabitler["SYM"]?.deger ?? .yok { return SKTerminalBeslemeSaati.temizle(s) }', 'sabitler["SYM"]?.deger ?? .yok { return s }'),
    ("M2 P04 ham SYM", BOL, "        return SKTerminalBeslemeSaati.temizle(s)\n", "        return s\n"),
    ("M3 P08 taban ham", TAS, "taban = SKTerminalBeslemeSaati.temizle(sym)", "taban = sym"),
    ("M4 P02 grafiğe ham s", SIN, "SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik:", "SKTrainGrafigi(sembol: s, aralik:"),
    ("M5 P06 plan sembolü ham", P06, "let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)", "let sembol = g.plan.sembol"),
    ("M6 P05 literal BTCUSDT", P05, 'SKPiyasaServisi.ortak.klines(sembol: "BTC", aralik: "15m", limit: 16,', 'SKPiyasaServisi.ortak.klines(sembol: "BTCUSDT", aralik: "15m", limit: 16,'),
    ("M7 temizle USDT düşürmez", BES, '.replacingOccurrences(of: "USDT", with: "")', '.replacingOccurrences(of: "USDC", with: "")'),
    ("M8 ilan dışı literal DOGE", P05, 'SKPiyasaServisi.ortak.klines(sembol: "BTC", aralik: "15m", limit: 16,', 'SKPiyasaServisi.ortak.klines(sembol: "DOGE", aralik: "15m", limit: 16,'),
)


def kos(kok: Path) -> int:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=dict(os.environ, SK_TRAIN_KOK=str(kok)))
    return r.returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory(prefix="sk-train-sembol-mut-") as d:
        td = Path(d)
        shutil.copytree(KOK / T, td / T)
        (td / BES).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / BES, td / BES)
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
