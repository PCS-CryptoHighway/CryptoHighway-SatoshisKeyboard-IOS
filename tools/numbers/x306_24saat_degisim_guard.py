#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X306: Pro 24 saat değişimi canlı fiyatla aynı anda değişir (TF 2017 öncesi, 2026-11-15)

Ölçüm (`TF-2017-kanit/son-dogrulama-9497a97e/tr/50…`, `52…`, `59…`): üç karede üç farklı fiyat, aynı tutar −$1.118,67.
Kaynak: `dayChange`/`dayChangePct` CoinGecko `/market/tickers` kaydından `start` başına bir kez yazılıyordu, fiyat Binance
tikinden akıyordu (1.3'te aynı kod). Kural: referans = aynı kaydın `currentPrice − priceChange24h` (CoinGecko tanımı),
gösterilen değişim = canlı − referans, yüzde = değişim / referans × 100; referans ya da canlı yoksa ticker sayıları aynen.

  D  DAVRANIŞ (swiftc probe) — `SK24SaatDegisim.referans` + `.goster`: ölçülen vaka · canlı = anlık → gelen tutar ·
     artı yön · değişim yok / NaN / ∞ → aynen · anlık 0 → aynen · referans ≤ 0 → aynen · canlı 0 / NaN / ∞ → aynen.
  R  ROL — `MarketViewModel`: iki canlı fiyat yazarı (`listenToPriceStore`, `listenToLivePrices`) `self.lastPrice = price`ın
     hemen ardından `degisimiCanliyaBagla()` çağırır · `loadTickerStats` referansı YALNIZ
     `ticker.gun24Referans` ile kurar ve bağlar (CoinGecko fiyatı `lastPrice`'a girmez, X227) ·
     sembol değişince referans sıfırlanır · `dayChange`/`dayChangePct` yalnız ticker ve bağlayıcıdan yazılır ·
     bağlayıcı `SK24SaatDegisim.goster(referans: gun24Referans, canli: lastPrice, …)` kullanır.
  K  KAYNAK — saf blok yalnız Foundation import eder; `MarketTicker.gun24Referans` = `SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h)`.
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x306_24saat_degisim_guard.py · Mutasyon: `x306_24saat_degisim_mutasyon.py` (SK_X306_KOK=<kopya>).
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

KOK = Path(os.environ.get("SK_X306_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAF = UYG / "NewComponents" / "Crypto" / "SK24SaatDegisim.swift"
MVM = UYG / "ViewModel" / "MarketViewModel.swift"
SERVIS = UYG / "Service" / "BackendService" / "MarketService.swift"
PROBE = Path(__file__).resolve().parent / "x306_24saat_degisim_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

VAKA = [
    dict(anlik=64630.36, degisim=-1162.60, canli=64700.0, gd=-1162.60, gy=-1.79),   # ölçülen: fiyat yürüdü, tutar yürür
    dict(anlik=64630.36, degisim=-1162.60, canli=64630.36, gd=-1162.60, gy=-1.79),  # canlı = anlık → gelen tutar
    dict(anlik=2000.0, degisim=100.0, canli=2090.0, gd=100.0, gy=5.26),             # artı yön
    dict(anlik=64630.36, degisim=None, canli=64700.0, gd=0.0, gy=-1.79),            # değişim yok → aynen
    dict(anlik=64630.36, degisim="nan", canli=64700.0, gd=-1.0, gy=-2.0),           # değişim NaN → aynen
    dict(anlik=64630.36, degisim="inf", canli=64700.0, gd=-1.0, gy=-2.0),           # değişim ∞ → aynen
    dict(anlik=0.0, degisim=-10.0, canli=64700.0, gd=-10.0, gy=-3.0),               # anlık yok → aynen
    dict(anlik=100.0, degisim=150.0, canli=64700.0, gd=150.0, gy=60.0),             # referans ≤ 0 → aynen
    dict(anlik=64630.36, degisim=-1162.60, canli=0.0, gd=-1162.60, gy=-1.79),       # canlı yok → aynen
    dict(anlik=64630.36, degisim=-1162.60, canli="nan", gd=-1162.60, gy=-1.79),     # canlı NaN → aynen
    dict(anlik=64630.36, degisim=-1162.60, canli="inf", gd=-1162.60, gy=-1.79),     # canlı ∞ → aynen
]
BEKLENEN = [
    [65792.96, -1092.96, -1.6612111690977367],
    [65792.96, -1162.60, -1.7670583600433842],
    [1900.0, 190.0, 10.0],
    [-1, 0.0, -1.79],
    [-1, -1.0, -2.0],
    [-1, -1.0, -2.0],
    [-1, -10.0, -3.0],
    [-1, 150.0, 60.0],
    [65792.96, -1162.60, -1.79],
    [65792.96, -1162.60, -1.79],
    [65792.96, -1162.60, -1.79],
]


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.relative_to(KOK) if p.is_relative_to(KOK) else p} ({e})")
        return ""


def davranis(yasa: dict[str, list[str]], saf: str) -> None:
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(saf.encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x306-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x306-") as d:
        if not onbellek.is_file():
            (Path(d) / "a.swift").write_text(saf, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "a.swift"), str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps({"vaka": VAKA}), encoding="utf-8")
        try:
            k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired as e:
            yasa["V1"].append(f"probe zaman aşımı: {e}")
            return
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    cikan = json.loads(k.stdout).get("vaka", [])
    if len(cikan) != len(BEKLENEN):
        yasa["D"].append(f"{len(cikan)} cevap · {len(BEKLENEN)} vaka")
        return
    for i, (a, b) in enumerate(zip(cikan, BEKLENEN)):
        if any(abs(float(x) - float(y)) > 1e-6 for x, y in zip(a, b)):
            yasa["D"].append(f"vaka {i}: çıkan {a} · beklenen {b}")


def govde(metin: str, imza: str) -> str:
    i = metin.find(imza)
    if i < 0:
        return ""
    j = metin.find("\n    }\n", i)
    return metin[i:j if j > 0 else len(metin)]


def rol(yasa: dict[str, list[str]], mvm: str) -> None:
    if not mvm:
        return
    for f in ("private func listenToPriceStore()", "private func listenToLivePrices()"):
        g = govde(mvm, f)
        if not g:
            yasa["R"].append(f"`{f}` bulunamadı")
        elif not re.search(r"self\.lastPrice = price\n\s*self\.degisimiCanliyaBagla\(\)", g):
            yasa["R"].append(f"`{f}`: `self.lastPrice = price`ın ardından `degisimiCanliyaBagla()` yok (tutar fiyatla yürümez)")
    t = govde(mvm, "private func loadTickerStats(")
    ref = re.findall(r"self\.gun24Referans\s*=\s*([^\n]+)", t)
    if [re.sub(r"\s+", "", r) for r in ref] != ["ticker.gun24Referans"]:
        yasa["R"].append(f"loadTickerStats referans ataması: {ref} (tek ve `ticker.gun24Referans` olmalı)")
    if not re.search(r"self\.gun24Referans\s*=[^\n]+\n\s*self\.degisimiCanliyaBagla\(\)", t):
        yasa["R"].append("loadTickerStats referansı kurduktan sonra `degisimiCanliyaBagla()` çağırmıyor")
    tum_ref = re.findall(r"(?:self\.)?gun24Referans\s*=(?!=)\s*([^\n;}]+)", mvm)
    if sorted(re.sub(r"\s+", "", r) for r in tum_ref) != sorted(["ticker.gun24Referans", "nil"]):
        yasa["R"].append(f"`gun24Referans` yazarları: {tum_ref} (ticker + sembol değişiminde nil olmalı)")
    st = govde(mvm, "func start(")
    if not re.search(r"if self\.symbol != cleanSymbol \{[^}\n]*self\.gun24Referans = nil", st):
        yasa["R"].append("start(): sembol değişince `gun24Referans = nil` yok (eski coinin referansı yeni coine)")
    b = govde(mvm, "private func degisimiCanliyaBagla()")
    if "SK24SaatDegisim.goster(referans: gun24Referans, canli: lastPrice, gelenDegisim: dayChange, gelenYuzde: dayChangePct)" not in b:
        yasa["R"].append("degisimiCanliyaBagla `SK24SaatDegisim.goster(referans: gun24Referans, canli: lastPrice, …)` kullanmıyor")
    for alan in ("dayChange", "dayChangePct"):
        yazarlar = re.findall(rf"(?:self\.)?\b{alan}\s*=(?!=)\s*([^\n}}]+)", mvm)
        izinli = {"dayChange": {"ticker.priceChange24h??0", "g.degisim"}, "dayChangePct": {"ticker.priceChangePercentage24h??0", "g.yuzde"}}[alan]
        gercek = {re.sub(r"\s+", "", y) for y in yazarlar if not y.strip().startswith("Double")}
        if gercek != izinli:
            yasa["R"].append(f"`{alan}` yazarları {sorted(gercek)} — yalnız {sorted(izinli)}")


def kaynak(yasa: dict[str, list[str]], servis: str, saf: str) -> None:
    if saf:
        importlar = re.findall(r"^import\s+(\w+)", saf, flags=re.M)
        if importlar != ["Foundation"]:
            yasa["K"].append(f"saf blok import: {importlar} (yalnız Foundation)")
    if servis:
        m = re.search(r"struct MarketTicker:[^{]*\{(.*?)\n\}", servis, flags=re.S)
        if not m or not re.search(r"let currentPrice: Double\n", m.group(1)) or "let priceChange24h: Double?" not in m.group(1):
            yasa["K"].append("MarketTicker `currentPrice: Double` + `priceChange24h: Double?` taşımıyor")
        elif "var gun24Referans: Double? { SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h) }" not in m.group(1):
            yasa["K"].append("MarketTicker `gun24Referans` = `SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h)` değil")


def main() -> int:
    yasa: dict[str, list[str]] = {"D": [], "R": [], "K": [], "V1": []}
    saf = oku(SAF, yasa)
    mvm = oku(MVM, yasa)
    servis = oku(SERVIS, yasa)
    if saf:
        davranis(yasa, saf)
    rol(yasa, mvm)
    kaynak(yasa, servis, saf)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x306_24saat_degisim:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x306_24saat_degisim: D {len(VAKA)} vaka swiftc'de koştu (değişim = canlı − (anlık − 24 sa değişim), referans/canlı yoksa aynen) · "
          "R iki fiyat yazarı + ticker bağlayıcıyı çağırır, referans tek kaynaktan, sembol değişiminde sıfır · K saf blok yalnız Foundation")
    return 0


if __name__ == "__main__":
    sys.exit(main())
