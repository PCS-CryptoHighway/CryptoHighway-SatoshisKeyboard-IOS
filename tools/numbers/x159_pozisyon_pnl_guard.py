#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X159: `/positions` yanıtı (30 sn önbellek) canlı pozisyon PnL'ini ve üst bar uPnL'ini eski değerle ezmez

`PositionsRepository` ilk sayfayı 30 sn önbellekte tutar; zorlasız yenileme (sekme geçişi, CryptoView girişi) o anlık
görüntüyü `setPositions` ile `openPositions`a yazıyor, canlı (WS fiyatından istemci hesabı · WS `pnlUpdates`) PnL'i
30 sn'e dek eski değere döndürüyordu; aynı anlık görüntünün toplamı `.uPnlUpdated` ile üst barın uPnL'ini eziyordu.
Kural X157'nin aynısı (`CanliOncelik`, terminalin 5 sn eşiği): canlı değer taze iken yanıt yazmaz, canlı susunca yanıt.

  D  DAVRANIŞ (swiftc probe) — `CanliOncelik.secim`: canlı yok → yanıt · canlı ≤ 5 sn → canlı · > 5 sn → yanıt.
  P  POZİSYON — `canliPnl` WS fiyat yolunda (`canli: true`) ve `applyPnL`de yazılır, depo yolunda yazılmaz;
     `setPositions(OPEN)` her pozisyonun PnL'ini `CanliOncelik.secim` ile seçer ve listede olmayan kayıtları atar;
     `refreshPositions` uPnL toplamını birleşmiş `self.openPositions`tan yayar (yanıtın kendisinden değil).
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/x159_pozisyon_pnl_guard.py
"""
from __future__ import annotations

import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

# `SK_X159_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_X159_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ONCELIK = UYG / "ViewModel" / "MarketVM" / "CanliOncelik.swift"
TAZELIK = UYG / "SK" / "Cekirdek" / "SKTerminalTazelik.swift"
POZ = UYG / "ViewModel" / "PositionsViewModel.swift"
PROBE = Path(__file__).resolve().parent / "x159_pozisyon_pnl_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

T0 = 1_794_543_000.0
SECIM = [
    dict(yanit="12.50", canli=None, an=None, simdi=T0),            # canlı yok → yanıt
    dict(yanit="12.50", canli="14.10", an=T0, simdi=T0 + 1),       # canlı taze → canlı
    dict(yanit="12.50", canli="14.10", an=T0, simdi=T0 + 5.0),     # sınır dahil taze → canlı
    dict(yanit="12.50", canli="14.10", an=T0, simdi=T0 + 5.001),   # bayat → yanıt
    dict(yanit="12.50", canli="14.10", an=T0, simdi=T0 + 31),      # 30 sn önbellek yaşı → yanıt (canlı sustu)
    dict(yanit="12.50", canli="14.10", an=None, simdi=T0),         # anı yok → yanıt
]
SECIM_BEKLENEN = ["12.50", "14.10", "14.10", "12.50", "12.50", "12.50"]


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.name} okunamadı: {e}")
        return ""


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return None


def davranis(yasa: dict[str, list[str]], oncelik: str, tazelik: str) -> None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(oncelik.encode() + tazelik.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x159-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x159-") as d:
        if not onbellek.is_file():
            (Path(d) / "a.swift").write_text(oncelik, encoding="utf-8")
            (Path(d) / "b.swift").write_text(tazelik, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "a.swift"), str(Path(d) / "b.swift"),
                                    str(PROBE), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps({"secim": SECIM}), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    cikan = json.loads(k.stdout).get("secim", [])
    if len(cikan) != len(SECIM_BEKLENEN):
        yasa["D"].append(f"secim: {len(cikan)} cevap · {len(SECIM_BEKLENEN)} vaka")
        return
    for i, (c, b) in enumerate(zip(cikan, SECIM_BEKLENEN)):
        if c != b:
            yasa["D"].append(f"secim vaka {i}: çıkan {c} · beklenen {b}")


def pozisyon(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    if not re.search(r"marketPriceUpdates[\s\S]{0,200}?self\?\.recalculatePnL\(with:\s*prices,\s*canli:\s*true\)", t):
        yasa["P"].append("WS fiyat yolu PnL'i canlı diye işaretlemiyor (`canli: true`)")
    if re.search(r"\$tickers[\s\S]{0,600}?recalculatePnL\(with:\s*prices,\s*canli:\s*true\)", t):
        yasa["P"].append("depo yolu (yoklama yedeği taşıyabilir) PnL'i canlı diye işaretliyor")
    r = govde(t, "private func recalculatePnL(")
    if r is None or not re.search(r"if\s+canli\s*\{\s*canliPnl\[pos\.id\]\s*=\s*\(newPnlStr,", r):
        yasa["P"].append("`recalculatePnL`: canlı PnL'in anı kaydedilmiyor")
    a = govde(t, "func applyPnL(")
    if a is None or "canliPnl[update.positionId] = (pnlString," not in a:
        yasa["P"].append("`applyPnL` (WS pnlUpdates) canlı PnL'in anını kaydetmiyor")
    s = govde(t, "private func setPositions(")
    if s is None:
        yasa["V1"].append("`setPositions` gövdesi yok")
    else:
        if not re.search(r"openPositions\s*=\s*positions\.map\s*\{[\s\S]*?CanliOncelik\.secim\(yanit:\s*pos\.pnlUsd,\s*canli:\s*c\?\.pnl,\s*canliAn:\s*c\?\.an", s):
            yasa["P"].append("`setPositions(OPEN)`: yanıt PnL'i canlıyla seçilmeden yazılıyor")
        if re.search(r"openPositions\s*=\s*positions\s*\n", s):
            yasa["P"].append("`setPositions(OPEN)`: `openPositions = positions` (eski hâl) geri geldi")
        if not re.search(r"canliPnl\s*=\s*canliPnl\.filter\s*\{\s*newIds\.contains\(\$0\.key\)\s*\}", s):
            yasa["P"].append("`setPositions(OPEN)`: kapanmış pozisyonların canlı kaydı atılmıyor")
    f = govde(t, "func refreshPositions(")
    # X189 (KARAR 153 K2): REST yenilemesi üst bara HİÇ toplam yaymaz (başlığın tek kaynağı Server) — X159'un «yanıt
    # anlık görüntüsü üst barı ezmez» kuralının güçlü hâli.
    if f is None or re.search(r"totalPnl|uPnlUpdated|\.reduce\(", f):
        yasa["P"].append("`refreshPositions`: üst bara istemci uPnL toplamı yayılıyor (X189: toplam yalnız Server'dan)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "P", "V1")}
    oncelik, tazelik, poz = oku(ONCELIK, yasa), oku(TAZELIK, yasa), oku(POZ, yasa)
    if oncelik and tazelik:
        davranis(yasa, oncelik, tazelik)
    if poz:
        pozisyon(yasa, poz)
    if any(yasa.values()):
        print("🔴 X159 POZİSYON PNL")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ x159_pozisyon_pnl: D swiftc {len(SECIM)} vaka · P canlı PnL anı (WS fiyatı + pnlUpdates) · yanıt taze canlıyı "
          "ezmez · kapanan kayıt atılır · yenileme üst bara toplam yaymaz (X189)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
