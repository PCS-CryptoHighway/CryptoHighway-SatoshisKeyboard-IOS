#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X157: REST/yoklama fiyatı canlı WS fiyatını ezmez («yanıt yerel yeniyi ezer»)

`/market/tickers` fiyatı CoinGecko'dan, sunucuda 30 sn önbellekte. `PriceTickService` (5 sn) onu ortak depoya,
Pro `MarketViewModel` (`start` + 24 sa okuması) `lastPrice`'a yazınca WS'nin taze fiyatı geri sıçrıyordu (X157 simi:
WS ≤ 1 sn önceyken depo + Pro 5 sn'de bir $69,104.00'a döndü, sapma $47'ye dek; 70 sn'de 18 / 22 kez).

  D  DAVRANIŞ (swiftc probe) — `CanliOncelik.yanitYazar`: WS tiki yok → yazar · son tik ≤ 5 sn (terminal eşiği
     `SKTerminalTazelik.tazeMs`, sınır dahil taze) → yazmaz · > 5 sn → yazar.
  P  DEPO — `PriceStore` WS akışı her sembolde `canliAn[base]` + `canliAn[base+"USDT"]` yazar; yedek yazıcı
     `applyYedek` (X227: Server `/market/prices.olcum`) WS tazeyken yazmaz — kapısı `YedekFiyat.yazar(o, sonCanliAn:
     canliAn[sym]…)`, yani `CanliOncelik.yanitYazar`; `manualUpdate` WS tazeyken döner; `PriceTickService` depoya
     yalnız `applyYedek` (fiyat) + `applyYuzdeler` (24 sa yüzdesi) ile yazar.
  M  PRO — `MarketViewModel`: grafiğin son noktası `lastPrice`'ı yalnız `lastPrice == 0` iken yazar (yedekte iki
     kaynak arasında 20 sn'lik sıçrama: $69,077 ↔ $68,989); X227: 24 sa ticker (CoinGecko) fiyatı `lastPrice`'a hiç
     yazılmaz; başka `lastPrice =` yok (WS + depo akışları hariç).
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴.

Koşum: python3 tools/numbers/x157_canli_oncelik_guard.py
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

# `SK_X157_KOK`: mutasyon sınavının geçici kopyası (yalnız `*_mutasyon.py`).
KOK = Path(os.environ.get("SK_X157_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ONCELIK = UYG / "ViewModel" / "MarketVM" / "CanliOncelik.swift"
TAZELIK = UYG / "SK" / "Cekirdek" / "SKTerminalTazelik.swift"
DEPO = UYG / "ViewModel" / "MarketVM" / "PriceStore.swift"
PRO = UYG / "ViewModel" / "MarketViewModel.swift"
YOKLAMA = UYG / "Service" / "RealTime" / "PriceTickService.swift"
PROBE = Path(__file__).resolve().parent / "x157_canli_oncelik_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

T0 = 1_794_541_000.0
YAZAR = [[None, T0], [T0, T0], [T0, T0 + 4.999], [T0, T0 + 5.0], [T0, T0 + 5.001], [T0, T0 + 30], [T0 + 1, T0]]
YAZAR_BEKLENEN = [True, False, False, False, True, True, False]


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
    if re.search(r"^\s*import (?!Foundation\b)", yorumsuz(oncelik), re.M):
        yasa["D"].append("CanliOncelik Foundation dışı içe aktarma taşıyor")
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(oncelik.encode() + tazelik.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x157-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x157-") as d:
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
        g.write_text(json.dumps({"yazar": YAZAR}), encoding="utf-8")
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    cikan = json.loads(k.stdout).get("yazar", [])
    if len(cikan) != len(YAZAR_BEKLENEN):
        yasa["D"].append(f"yazar: {len(cikan)} cevap · {len(YAZAR_BEKLENEN)} vaka")
        return
    for v, c, b in zip(YAZAR, cikan, YAZAR_BEKLENEN):
        if c != b:
            yas = None if v[0] is None else round(v[1] - v[0], 3)
            yasa["D"].append(f"yanitYazar(yaş {yas} sn): çıkan {c} · beklenen {b}")


def depo(yasa: dict[str, list[str]], t: str, yoklama: str) -> None:
    t = yorumsuz(t)
    if not re.search(r"self\.canliAn\[base\]\s*=\s*simdi\s*\n\s*self\.canliAn\[base \+ \"USDT\"\]\s*=\s*simdi", t):
        yasa["P"].append("WS akışı `canliAn[base]` + `canliAn[base+\"USDT\"]` yazmıyor")
    b = govde(t, "func applyYedek(")
    if b is None or not re.search(r"guard\s+YedekFiyat\.yazar\(o,\s*sonCanliAn:\s*canliAn\[sym\][^)]*\)\s*else\s*\{\s*continue\s*\}\s*putInto",
                                  b):
        yasa["P"].append("`applyYedek`: yedek fiyat WS tazeyken (ya da kapısız) yazılıyor")
    m = govde(t, "func manualUpdate(")
    if m is None or not re.search(r"^\s*\{\s*guard\s+yanitYazar\(symbol\)\s+else\s*\{\s*return\s*\}", m):
        yasa["P"].append("`manualUpdate`: WS tazeyken 24 sa ticker fiyatı yazılıyor")
    y = yorumsuz(yoklama)
    if "PriceStore.shared.applyYedek(" not in y or re.search(r"\.(updatePrice|manualUpdate|applyBatch|updateWithTickers)\(", y):
        yasa["P"].append("`PriceTickService` depoya `applyYedek`/`applyYuzdeler` dışında yazıyor (tazelik kapısını atlar)")


def pro(yasa: dict[str, list[str]], t: str) -> None:
    t = yorumsuz(t)
    if not re.search(r"if\s+let\s+lastCandle\s*=\s*self\.candles\.last,\s*self\.lastPrice\s*==\s*0\s*\{\s*self\.lastPrice\s*=\s*lastCandle\.close", t):
        yasa["M"].append("`start`: grafiğin son noktası `lastPrice`'ı yalnız fiyat yokken yazmıyor")
    if "ticker.currentPrice" in (govde(t, "private func loadTickerStats(") or "ticker.currentPrice"):
        yasa["M"].append("`loadTickerStats`: 24 sa ticker (CoinGecko) fiyatı `lastPrice`'a yazılıyor (X227: hiç yazılmaz)")
    atamalar = re.findall(r"self\.lastPrice\s*=(?!=)\s*([^\n]+)", t)
    beklenen = sorted(["price", "price", "lastCandle.close"])
    if sorted(a.strip() for a in atamalar) != beklenen:
        yasa["M"].append(f"`lastPrice` atamaları beklenen üç değil: {atamalar}")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("D", "P", "M", "V1")}
    oncelik, tazelik = oku(ONCELIK, yasa), oku(TAZELIK, yasa)
    d, p, y = oku(DEPO, yasa), oku(PRO, yasa), oku(YOKLAMA, yasa)
    if oncelik and tazelik:
        davranis(yasa, oncelik, tazelik)
    if d and y:
        depo(yasa, d, y)
    if p:
        pro(yasa, p)
    if any(yasa.values()):
        print("🔴 X157 CANLI ÖNCELİK")
        for k, l in yasa.items():
            for h in l:
                print(f"   · {k} · {h}")
        return 1
    print(f"✅ x157_canli_oncelik: D swiftc {len(YAZAR)} vaka (eşik terminalin 5 sn'si) · P depo WS tazeyken yoklama/ticker "
          "fiyatı yazmaz · M Pro lastPrice: grafik noktası yalnız ilk boyama, 24 sa ticker (CoinGecko) fiyatı lastPrice'a hiç (X227)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
