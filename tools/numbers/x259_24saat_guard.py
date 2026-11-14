#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X259: Pro 24 saat uçları canlı fiyatla çelişmez (TF 2017 öncesi, 2026-11-14)

Ölçüm (`TF-2017-kanit/elle-deneme-yeni-aday/en/15-pro*.png`): «24h Low $66,482.00» o anki canlı fiyat $65,952.01'den
YÜKSEKTİ. Kaynak: 24 saatlik uçlar CoinGecko `/market/tickers` (sunucuda 30 sn önbellek; `MarketViewModel.loadTickerStats`,
`start` başına bir kez), canlı fiyat Binance WS tiki. Kural («her şey gerçek», uydurma yok): canlı fiyat son 24 saatin
içindedir → gösterilen en düşük = min(gelen, canlı), en yüksek = max(gelen, canlı); veri yoksa (0) «—», canlı yoksa aynen.

  D  DAVRANIŞ (swiftc probe) — `SK24SaatAraligi.goster`: düşük > canlı → düşük = canlı · yüksek < canlı → yüksek = canlı ·
     ikisi de kapsıyorsa aynen · canlı 0 / NaN / ∞ → aynen · düşük 0 (veri yok) → 0 kalır, yüksek canlıya çekilir ·
     ters uçlar (düşük > yüksek) → ikisi de canlıya çekilir.
  R  ROL — `CoinValue` «24h High / 24h Low» satırları YALNIZ `aralik24.yuksek` / `aralik24.dusuk` yazar (ham `high24` /
     `low24` `formatPrice`e girmez); `aralik24` tek yerde `SK24SaatAraligi.goster(dusuk: low24, yuksek: high24, canli: price)`
     ile kurulur (canlı = ekrandaki fiyat, başka bir sayı değil). Uygulamada «24h High»/«24h Low» yazan başka dosya yok.
  K  KAYNAK — `MarketViewModel` `day24High`/`day24Low` yalnız `/market/tickers` yanıtının `high24h`/`low24h`inden yazılır
     (`MarketService.getTickers`, uç `/market/tickers`); saf blok Foundation dışında import etmez.
  V1 VAKUM — kaynaklar okunur, probe derlenir; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x259_24saat_guard.py · Mutasyon: `x259_24saat_mutasyon.py` (SK_X259_KOK=<kopya>).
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

KOK = Path(os.environ.get("SK_X259_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SAF = UYG / "NewComponents" / "Crypto" / "SK24SaatAraligi.swift"
DEGER = UYG / "NewComponents" / "Crypto" / "CoinValue.swift"
MVM = UYG / "ViewModel" / "MarketViewModel.swift"
SERVIS = UYG / "Service" / "BackendService" / "MarketService.swift"
PROBE = Path(__file__).resolve().parent / "x259_24saat_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

VAKA = [
    dict(dusuk=66482.0, yuksek=69507.0, canli=65952.01),   # ölçülen kusur: düşük canlının üstünde
    dict(dusuk=66482.0, yuksek=69507.0, canli=70010.5),    # yüksek canlının altında
    dict(dusuk=66482.0, yuksek=69507.0, canli=67000.0),    # kapsıyor → aynen
    dict(dusuk=66482.0, yuksek=69507.0, canli=0.0),        # canlı yok → aynen
    dict(dusuk=66482.0, yuksek=69507.0, canli="nan"),      # canlı NaN → aynen
    dict(dusuk=66482.0, yuksek=69507.0, canli="inf"),      # canlı ∞ → aynen
    dict(dusuk=0.0, yuksek=0.0, canli=65952.01),           # veri yok → düşük 0 («—»), yüksek 0 («—»)
    dict(dusuk=0.0, yuksek=69507.0, canli=70010.5),        # düşük yok, yüksek çekilir
    dict(dusuk=70000.0, yuksek=60000.0, canli=65000.0),    # ters uçlar → ikisi de canlıya
    dict(dusuk=65952.01, yuksek=65952.01, canli=65952.01), # sınır dahil → aynen
]
BEKLENEN = [
    [65952.01, 69507.0], [66482.0, 70010.5], [66482.0, 69507.0], [66482.0, 69507.0], [66482.0, 69507.0],
    [66482.0, 69507.0], [0.0, 0.0], [0.0, 70010.5], [65000.0, 65000.0], [65952.01, 65952.01],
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
    onbellek = Path(tempfile.gettempdir()) / f"sk-x259-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x259-") as d:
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
        k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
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


def rol(yasa: dict[str, list[str]], deger: str) -> None:
    if not deger:
        return
    for ham in ("formatPrice(high24)", "formatPrice(low24)"):
        if ham in deger:
            yasa["R"].append(f"CoinValue ham uç yazıyor: {ham}")
    for ad in ("aralik24.yuksek", "aralik24.dusuk"):
        n = deger.count(f"formatPrice({ad})")
        if n != 1:
            yasa["R"].append(f"CoinValue `formatPrice({ad})` {n} kez (1 olmalı)")
    kurulum = re.findall(r"SK24SaatAraligi\.goster\(([^)]*)\)", deger)
    if len(kurulum) != 1:
        yasa["R"].append(f"CoinValue `SK24SaatAraligi.goster(` {len(kurulum)} kez (1 olmalı)")
    elif re.sub(r"\s+", "", kurulum[0]) != "dusuk:low24,yuksek:high24,canli:price":
        yasa["R"].append(f"CoinValue kurulum argümanları: `{kurulum[0]}` (dusuk: low24, yuksek: high24, canli: price olmalı)")
    baskalari = []
    for p in UYG.rglob("*.swift"):
        if p == DEGER or "Test" in p.parts:
            continue
        t = p.read_text(encoding="utf-8", errors="ignore")
        if 'AppLocale.t("24h High")' in t or 'AppLocale.t("24h Low")' in t:
            baskalari.append(str(p.relative_to(UYG)))
    if baskalari:
        yasa["R"].append(f"«24h High/Low» etiketi başka dosyada: {baskalari} (kural oraya da gerekir)")


def kaynak(yasa: dict[str, list[str]], mvm: str, servis: str, saf: str) -> None:
    if mvm:
        for alan, kaynak_alani in (("day24High", "high24h"), ("day24Low", "low24h")):
            atamalar = re.findall(rf"self\.{alan}\s*=\s*([^\n]+)", mvm)
            if not atamalar:
                yasa["K"].append(f"MarketViewModel `{alan}` ataması bulunamadı")
            for a in atamalar:
                if re.sub(r"\s+", "", a) != f"ticker.{kaynak_alani}??0":
                    yasa["K"].append(f"MarketViewModel `{alan} = {a.strip()}` — yalnız `ticker.{kaynak_alani} ?? 0` olmalı")
    if servis and '"/market/tickers"' not in servis:
        yasa["K"].append("MarketService `getTickers` ucu `/market/tickers` değil")
    if saf:
        importlar = re.findall(r"^import\s+(\w+)", saf, flags=re.M)
        if importlar != ["Foundation"]:
            yasa["K"].append(f"saf blok import: {importlar} (yalnız Foundation)")


def main() -> int:
    yasa: dict[str, list[str]] = {"D": [], "R": [], "K": [], "V1": []}
    saf = oku(SAF, yasa)
    deger = oku(DEGER, yasa)
    mvm = oku(MVM, yasa)
    servis = oku(SERVIS, yasa)
    if saf:
        davranis(yasa, saf)
    rol(yasa, deger)
    kaynak(yasa, mvm, servis, saf)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x259_24saat:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x259_24saat: D {len(VAKA)} vaka swiftc'de koştu (düşük = min, yüksek = max, canlı yok → aynen) · "
          "R CoinValue yalnız `aralik24` yazar, kurulum tek ve `price` ile · K day24High/Low ← /market/tickers high24h/low24h, saf blok yalnız Foundation")
    return 0


if __name__ == "__main__":
    sys.exit(main())
