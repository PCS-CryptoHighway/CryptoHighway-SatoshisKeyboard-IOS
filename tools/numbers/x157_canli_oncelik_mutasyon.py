#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X157 nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (730bf32d: yoklama/ticker/grafik noktası fiyatı koşulsuz yazar) geri
getirir; `x157_canli_oncelik_guard` onunla ölmek zorundadır (çıkış 1). Davranış mutantı DERLENMELİ («probe
derlenmedi» ile ölen sayılmaz). Dosyaların GEÇİCİ kopyası bozulur, nöbet `SK_X157_KOK=<kopya>` ile koşar.
Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x157_canli_oncelik_guard.py"
ONC = "CryptoHighway/ViewModel/MarketVM/CanliOncelik.swift"
TAZ = "CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift"
DEP = "CryptoHighway/ViewModel/MarketVM/PriceStore.swift"
PRO = "CryptoHighway/ViewModel/MarketViewModel.swift"
YOK = "CryptoHighway/Service/RealTime/PriceTickService.swift"

MUTANTLAR = [
    # ── D · davranış ──
    ("M1 hep yazar", ONC, "        guard let an = sonCanliAn else { return true }\n", "        return true\n        guard let an = sonCanliAn else { return true }\n"),
    ("M2 WS yokken yazmaz", ONC, "guard let an = sonCanliAn else { return true }", "guard let an = sonCanliAn else { return false }"),
    ("M3 tersine", ONC, "        return SKTerminalTazelik.bayat(", "        return !SKTerminalTazelik.bayat("),
    ("M4 eşik saniye/ms karışık", ONC, "Int(((simdi - an) * 1000).rounded())", "Int((simdi - an).rounded())"),
    # ── P · depo ──
    ("M5 eski hâl: yedek fiyat koşulsuz", DEP, "                guard YedekFiyat.yazar(o, sonCanliAn: canliAn[sym], sonFiyatAn: fiyatAn[sym], simdi: simdi) else { continue }\n", ""),
    ("M6 yedek kapısı WS anına bakmaz", DEP, "YedekFiyat.yazar(o, sonCanliAn: canliAn[sym],", "YedekFiyat.yazar(o, sonCanliAn: nil,"),
    ("M7 eski hâl: manualUpdate koşulsuz", DEP, "        guard yanitYazar(symbol) else { return }\n", ""),
    ("M8 WS anı yazılmaz (base)", DEP, "                    self.canliAn[base] = simdi\n", ""),
    ("M9 WS anı yazılmaz (USDT)", DEP, '                    self.canliAn[base + "USDT"] = simdi\n', ""),
    ("M10 yoklama depoyu atlar", YOK, "                PriceStore.shared.applyYedek(olcum)",
     "                for (k, o) in olcum { PriceStore.shared.updatePrice(symbol: k, price: o.price, pct: 0) }"),
    # ── M · Pro ──
    ("M11 eski hâl: grafik noktası koşulsuz", PRO, "if let lastCandle = self.candles.last, self.lastPrice == 0 {",
     "if let lastCandle = self.candles.last {"),
    ("M12 grafik noktası yalnız WS bayatken (yedekte sıçrar)", PRO, "if let lastCandle = self.candles.last, self.lastPrice == 0 {",
     "if let lastCandle = self.candles.last, PriceStore.shared.yanitYazar(cleanSymbol) {"),
    ("M13 eski hâl: ticker (CoinGecko) fiyatı lastPrice'a", PRO, "                    self.dayChange = ticker.priceChange24h ?? 0\n",
     "                    if PriceStore.shared.yanitYazar(symbol) { self.lastPrice = ticker.currentPrice }\n                    self.dayChange = ticker.priceChange24h ?? 0\n"),
    ("M14 yeni bir ezici atama", PRO, "                guard self.symbol == cleanSymbol else { return }\n",
     "                guard self.symbol == cleanSymbol else { return }\n                self.lastPrice = response.data.last?[1] ?? self.lastPrice\n"),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_X157_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in (ONC, TAZ, DEP, PRO, YOK):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r, _ = kos(td)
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
                r, cikti = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            if "probe derlenmedi" in cikti:
                print(f"🔴 {ad}: mutant DERLENMEDİ (ölü sayılmaz)")
                kotu += 1
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
