#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X159 nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (17ca8332: `openPositions = positions`, uPnL yanıttan) geri getirir;
`x159_pozisyon_pnl_guard` onunla ölmek zorundadır (çıkış 1). Davranış mutantı DERLENMELİ. Dosyaların GEÇİCİ kopyası
bozulur, nöbet `SK_X159_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x159_pozisyon_pnl_guard.py"
ONC = "CryptoHighway/ViewModel/MarketVM/CanliOncelik.swift"
TAZ = "CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift"
POZ = "CryptoHighway/ViewModel/PositionsViewModel.swift"

MUTANTLAR = [
    # ── D ──
    ("M1 hep yanıt", ONC, "        guard let canli, !yanitYazar(sonCanliAn: canliAn, simdi: simdi) else { return yanit }\n        return canli\n",
     "        return yanit\n"),
    ("M2 hep canlı", ONC, "        guard let canli, !yanitYazar(sonCanliAn: canliAn, simdi: simdi) else { return yanit }\n        return canli\n",
     "        return canli ?? yanit\n"),
    ("M3 tersine", ONC, "guard let canli, !yanitYazar(sonCanliAn: canliAn, simdi: simdi) else { return yanit }",
     "guard let canli, yanitYazar(sonCanliAn: canliAn, simdi: simdi) else { return yanit }"),
    # ── P ──
    ("M4 eski hâl: openPositions = positions", POZ,
     "            openPositions = positions.map { pos in\n                var p = pos\n                let c = canliPnl[pos.id]\n"
     "                p.pnlUsd = CanliOncelik.secim(yanit: pos.pnlUsd, canli: c?.pnl, canliAn: c?.an, simdi: simdi)\n",
     "            openPositions = positions\n            _ = simdi\n            _ = positions.map { pos in\n                var p = pos\n                let c = canliPnl[pos.id]\n"),
    ("M5 WS yolu canlı işaretlemez", POZ, "self?.recalculatePnL(with: prices, canli: true)", "self?.recalculatePnL(with: prices)"),
    ("M6 depo yolu da canlı", POZ, "                self?.recalculatePnL(with: prices)\n", "                self?.recalculatePnL(with: prices, canli: true)\n"),
    ("M7 canlı an yazılmaz", POZ, "            if canli { canliPnl[pos.id] = (newPnlStr, Date().timeIntervalSince1970, nil) }\n", ""),
    ("M8 pnlUpdates canlı an yazmaz", POZ, "            canliPnl[update.positionId] = (pnlString, Date().timeIntervalSince1970, update.asOf)\n", ""),
    ("M9 kapanan kayıt atılmaz", POZ, "            canliPnl = canliPnl.filter { newIds.contains($0.key) }\n", ""),
    # X189: yenileme toplam yaymaz — mutant eski hâli (yanıttan toplam yayını) geri getirir.
    ("M10 eski hâl: uPnL yanıttan", POZ, "                // X189 (KARAR 153 K2): REST yenilemesi üst bara satır toplamı yaymaz — başlığın tek kaynağı Server\n",
     "                let totalPnl = uniquePositions.reduce(0.0) { $0 + (Double($1.pnlUsd) ?? 0) }\n"
     "                NotificationCenter.default.post(name: .uPnlUpdated, object: nil, userInfo: [\"totalPnl\": totalPnl])\n"),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_X159_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in (ONC, TAZ, POZ):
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
