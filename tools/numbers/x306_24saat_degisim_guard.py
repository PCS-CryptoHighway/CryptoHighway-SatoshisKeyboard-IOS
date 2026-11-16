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
  B  K163 (c)+(d) BİRİM (swiftc probe `x306_k163_probe.swift`, `MarketService.swift`teki `struct MarketTicker` AYNEN kesilip
     derlenir; DERSLER KARAR 163, 2026-11-16) — alanlı JSON (`open24h` + `open24hAt`): referans = `open24h`, Pro başlığı ve
     Piyasa listesi AYNI yüzde (bit eşit) = canlı ÷ open24h − 1 · pencere kayar (yeni okuma → yeni referans) · canlı yok → gelen
     yüzde, ikisi aynı · alansız JSON (eski Server / Binance'te olmayan coin) ve yarım / geçersiz alan (yalnız biri, 0, eksi,
     null) → bugünkü hâl: referans CoinGecko türetmesi, liste CoinGecko yüzdesi.
  L  K163 LİSTE ROLÜ — `PriceTickService.yuzdeTazele` her `/market/tickers` okumasında `ticker.binanceAcilis`i base + USDT
     ikizine verir; `PriceStore.applyYuzdeler` açılışı HER girdide yazar (yoksa siler) ve yüzdeyi
     `SK24SaatDegisim.yuzde(referans: g.acilis, canli: eski.price, gelenYuzde: g.pct)` ile türetir; canlı fiyat yazarları
     (`listenToBackendPrices`, `applyYedek`) yüzdeyi `yuzde24(` ile açılıştan türetir; `yuzde24` =
     `SK24SaatDegisim.yuzde(referans: gun24Acilis[sym], …)`; Pro başlığı (`listenToPriceStore`) referansı
     `PriceStore.shared.gun24Acilis[self.symbol]`tan tazeler ve bağlar; Pro coin listesi (`CryptoTickerRow`) ve CoinDetail
     istatistik kartı (`gun24Binance`) açılış varken aynı sayıyı basar.
  X350 (2026-11-16, KARAR 163 «tek sayı»; kök `TF-2017-kanit/x350-kare/kok-kaniti.txt`): Server açılışı en çok 1,5 sn bekler,
     geç kalan `/market/tickers` okumasında `open24h` YOK. L şunu çiviler: `applyYuzdeler` açılışı saf DEFTERE
     (`SK24SaatAcilisDefteri`) yazar — alansız okuma kaydı SİLMEZ (eskiden siliyor, satır CoinGecko yüzdesine dönüyor,
     başlık Binance referansında kalıyordu) ama kayıt YAŞLANIR ve sınırı aşan kayıt her okumada BIRAKILIR (denetim tur 10
     § 1: süresiz tutulan açılış oturum başında donuyordu; yaşın davranışı `x350_acilis_yasi_guard`da KOŞAR) · yüzde KALAN
     açılıştan türer · `loadTickerStats` okuduğunu depoya yazar, başlığın Binance referansını YALNIZ depodan okur (yoksa
     başlığın kendi CoinGecko referansı), alansız yanıt kaydı tazelenmesi gereken coin için `acilisIcinYenidenOku()` ister ·
     `yuzdeTazele` kaydı TAZELENMESİ GEREKEN (hiç yok ya da bir tazeleme turundan eski) coin kalınca TEK yeniden okuma ister
     (zincirlemez; bekleyen varken ikincisi kurulmaz) · depo açılışı bırakınca başlık da bırakır (`bayatAcilisiBirak`) ·
     başlığın kendi yüzdesi ve açılışı yokken depodaki yüzde (arama satırının sayısı) alınır (`depodanYuzdeAl`).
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
PROBE163 = Path(__file__).resolve().parent / "x306_k163_probe.swift"
FIYAT_DEPO = UYG / "ViewModel" / "MarketVM" / "PriceStore.swift"
YOKLAMA = UYG / "Service" / "RealTime" / "PriceTickService.swift"
SATIR = UYG / "View" / "Main" / "Pro" / "CryptoTickerRow.swift"
DETAY = UYG / "View" / "Main" / "Pro" / "CoinDetailView.swift"

_TABAN = ('"symbol":"BTC","name":"Bitcoin","image":null,"currentPrice":64630.36,"high24h":66000,"low24h":64000,'
          '"priceChange24h":-1162.60,"priceChangePercentage24h":-1.79,"priceChangePercentage1h":null,'
          '"priceChangePercentage7d":null,"totalVolume":1,"marketCap":1')
CG_REF = 64630.36 - (-1162.60)


def _j(ek: str = "") -> str:
    return "{" + _TABAN + ek + "}"


def _y(canli: float, r: float) -> float:
    return (canli - r) / r * 100


K163 = [
    (_j(',"open24h":65000.0,"open24hAt":1763251200000'), 64700.0, [65000.0, 65000.0, _y(64700.0, 65000.0), _y(64700.0, 65000.0), 1]),
    (_j(',"open24h":64000,"open24hAt":1763254800000'), 64700.0, [64000.0, 64000.0, _y(64700.0, 64000.0), _y(64700.0, 64000.0), 1]),  # pencere kaydı
    (_j(',"open24h":65000.0,"open24hAt":1763251200000'), 0.0, [65000.0, 65000.0, -1.79, -1.79, 1]),          # canlı yok
    (_j(), 64700.0, [CG_REF, -1, _y(64700.0, CG_REF), -1.79, 0]),                                            # eski Server / alan yok
    (_j(',"open24h":65000.0'), 64700.0, [CG_REF, -1, _y(64700.0, CG_REF), -1.79, 0]),                         # yarım alan
    (_j(',"open24h":65000.0,"open24hAt":null'), 64700.0, [CG_REF, -1, _y(64700.0, CG_REF), -1.79, 0]),
    (_j(',"open24h":0,"open24hAt":1763251200000'), 64700.0, [CG_REF, -1, _y(64700.0, CG_REF), -1.79, 0]),
    (_j(',"open24h":-5,"open24hAt":1763251200000'), 64700.0, [CG_REF, -1, _y(64700.0, CG_REF), -1.79, 0]),
]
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


def davranis163(yasa: dict[str, list[str]], saf: str, servis: str) -> None:
    m = re.search(r"\nstruct MarketTicker: Decodable, Identifiable \{.*?\n\}\n", servis, flags=re.S)
    if not m:
        yasa["B"].append("`struct MarketTicker: Decodable, Identifiable` MarketService.swift'te kesilemedi")
        return
    yapi = "import Foundation\n" + m.group(0)
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256(saf.encode() + yapi.encode() + PROBE163.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x306-k163-{ozet}"
    with tempfile.TemporaryDirectory(prefix="sk-x306-k163-") as d:
        if not onbellek.is_file():
            (Path(d) / "a.swift").write_text(saf, encoding="utf-8")
            (Path(d) / "b.swift").write_text(yapi, encoding="utf-8")
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", str(Path(d) / "a.swift"), str(Path(d) / "b.swift"),
                                    str(PROBE163), "-o", str(cikti)], capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc (K163) koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["B"].append(f"K163 probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
        g = Path(d) / "girdi.json"
        g.write_text(json.dumps({"k163": [{"json": j, "canli": c} for j, c, _ in K163]}), encoding="utf-8")
        try:
            k = subprocess.run([str(onbellek), str(g)], capture_output=True, text=True, timeout=120)
        except subprocess.TimeoutExpired as e:
            yasa["V1"].append(f"K163 probe zaman aşımı: {e}")
            return
    if k.returncode != 0:
        yasa["B"].append(f"K163 probe çöktü ({k.returncode}): {k.stderr.strip()[-200:]}")
        return
    cikan = json.loads(k.stdout).get("k163", [])
    if len(cikan) != len(K163):
        yasa["B"].append(f"K163: {len(cikan)} cevap · {len(K163)} vaka")
        return
    for i, (a, (_, _, b)) in enumerate(zip(cikan, K163)):
        if len(a) != len(b) or any(abs(float(x) - float(y)) > 1e-9 for x, y in zip(a, b)):
            yasa["B"].append(f"K163 vaka {i}: çıkan {a} · beklenen {b}")


def liste(yasa: dict[str, list[str]], mvm: str, servis: str) -> None:
    yok = ""
    def oku2(p: Path) -> str:
        try:
            return p.read_text(encoding="utf-8")
        except OSError as e:
            yasa["V1"].append(f"okunamadı: {p.name} ({e})")
            return yok
    depo, yokla, satir, detay = oku2(FIYAT_DEPO), oku2(YOKLAMA), oku2(SATIR), oku2(DETAY)
    if yokla:
        g = govde(yokla, "private func yuzdeTazele()")
        for s in ("yigin.append((base, pct, ticker.binanceAcilis, ticker.open24hAt))", 'yigin.append((base + "USDT", pct, ticker.binanceAcilis, ticker.open24hAt))'):
            if s not in g:
                yasa["L"].append(f"PriceTickService.yuzdeTazele `{s}` yok — açılış her okumada depoya gitmez")
        # X350 — açılışı hiç bilinmeyen coin kaldıysa TEK yeniden okuma
        for s, ne in (("if ticker.binanceAcilis == nil, PriceStore.shared.acilisTazelenmeli(base, simdi: simdi) { acilisEksik = true }",
                       "kaydı tazelenmesi gereken (hiç yok / bir turdan eski) coini saymıyor"),
                      ("if acilisEksik, self?.buOkumaYeniden == false { self?.acilisIcinYenidenOku() }",
                       "açılış eksikken yeniden okuma istemiyor ya da yeniden okuma zincirliyor"),
                      ("self?.buOkumaYeniden = false", "okuma bitince yeniden okuma bayrağını bırakmıyor")):
            if s not in g:
                yasa["L"].append(f"PriceTickService.yuzdeTazele {ne} (`{s}` yok)")
        if g.find("PriceStore.shared.applyYuzdeler(yigin, simdi: simdi)") > g.find("if acilisEksik, self?.buOkumaYeniden == false") >= 0 \
                or "PriceStore.shared.applyYuzdeler(yigin, simdi: simdi)" not in g:
            yasa["L"].append("PriceTickService.yuzdeTazele yeniden okumayı depoya yazmadan önce istiyor")
        y = govde(yokla, "func acilisIcinYenidenOku()")
        for s, ne in (("guard !acilisYenidenOkumaBekliyor else { return }", "bekleyen yeniden okuma varken ikincisini kuruyor (istek seli)"),
                      ("asyncAfter(deadline: .now() + acilisYenidenOkumaSn)", "yeniden okumayı `acilisYenidenOkumaSn` sonra kurmuyor"),
                      ("self.acilisYenidenOkumaBekliyor = false", "bekleme bayrağını bırakmıyor (bir kez dener, sonra hiç)"),
                      ("guard self.yuzdeCancellable == nil else { return }", "uçan okuma varken bayrağı yazıyor"),
                      ("self.buOkumaYeniden = true\n            self.yuzdeTazele()", "yeniden okumayı işaretleyip koşmuyor")):
            if s not in y:
                yasa["L"].append(f"PriceTickService.acilisIcinYenidenOku {ne}")
        if not re.search(r"private let acilisYenidenOkumaSn: TimeInterval = \d+(?:\.\d+)?\s*\n", yokla):
            yasa["L"].append("`acilisYenidenOkumaSn` sabiti yok")
    if depo:
        a = govde(depo, "func applyYuzdeler(")
        # X350: açılış saf deftere yazılır (sembol depoda yokken de); alansız okuma kaydı silmez — defter `nil`i yazmaz
        # (davranışı `x350_acilis_yasi_guard` koşar). Yaşı sınırı aşan kayıt okumanın BAŞINDA bırakılır.
        i = a.find("if acilisDefteri.yaz(g.symbol, acilis: g.acilis, pencereBasi: g.acilisAn, simdi: simdi) { degisti = true }")
        j = a.find("guard let eski = next[g.symbol] else { continue }")
        if not (0 <= i < j):
            yasa["L"].append("applyYuzdeler açılışı her girdide (sembol depoda yokken de) deftere yazmıyor")
        if not (0 <= a.find("var degisti = yaslananlariBirak(simdi: simdi, next: &next)") < i):
            yasa["L"].append("applyYuzdeler yaşı sınırı aşan açılışı okumanın başında bırakmıyor (bayat açılış süresiz kalır)")
        if "var gun24Acilis: [String: Double] { acilisDefteri.fiyatlar }" not in depo or re.search(r"gun24Acilis\[[^\]]+\]\s*=(?!=)", depo):
            yasa["L"].append("`gun24Acilis` defterin sözlüğü değil ya da defter dışından yazılıyor (yaşsız açılış)")
        if "SK24SaatDegisim.yuzde(referans: gun24Acilis[g.symbol], canli: eski.price, gelenYuzde: g.pct)" not in a:
            yasa["L"].append("applyYuzdeler yüzdeyi KALAN açılıştan `SK24SaatDegisim.yuzde(referans: gun24Acilis[g.symbol], canli: eski.price, gelenYuzde: g.pct)` ile türetmiyor")
        if "SK24SaatDegisim.yuzde(referans: gun24Acilis[sym], canli: fiyat, gelenYuzde: eski)" not in govde(depo, "private func yuzde24("):
            yasa["L"].append("`yuzde24` açılıştan türetmiyor")
        b = govde(depo, "private func listenToBackendPrices()")
        if "pct: self.yuzde24(sym, fiyat: price, eski: next[sym]?.changePercent)" not in b:
            yasa["L"].append("listenToBackendPrices canlı fiyatla yüzdeyi açılıştan türetmiyor (liste eski yüzdede kalır)")
        if "pct: yuzde24(sym, fiyat: o.price, eski: next[sym]?.changePercent)" not in govde(depo, "func applyYedek("):
            yasa["L"].append("applyYedek yedek fiyatla yüzdeyi açılıştan türetmiyor")
    p = govde(mvm, "private func listenToPriceStore()")
    if not re.search(r"if let acilis = PriceStore\.shared\.gun24Acilis\[self\.symbol\] \{\s*if acilis != self\.gun24Referans \{\s*"
                     r"self\.gun24Referans = acilis\s*if !self\.gun24Binance \{ self\.gun24Binance = true \}\s*self\.degisimiCanliyaBagla\(\)", p):
        yasa["L"].append("listenToPriceStore Pro referansını depodaki açılıştan tazeleyip bağlamıyor (pencere kaymaz)")
    if not re.search(r"\} else if self\.gun24Binance \{\s*self\.bayatAcilisiBirak\(\)", p):
        yasa["L"].append("listenToPriceStore depo açılışı bırakınca başlığın Binance referansını bırakmıyor (başlık bayat referansta kalır)")
    bb = govde(mvm, "private func bayatAcilisiBirak()")
    # X358 (tur 10 delta 1): bırakınca başlık satırın kaydını (depodaki yüzde) okur — kendi yaşlanan CoinGecko referansını değil.
    for s in ("guard gun24Binance, PriceStore.shared.gun24Acilis[symbol] == nil else { return }", "gun24Binance = false",
              "let b = SK24SaatDegisim.acilisBirakilinca(canli: lastPrice, depoYuzdesi: PriceStore.shared.tickers[symbol]?.changePercent)",
              "gun24Referans = b.referans", "depodanYuzde = b.depodanYuzde", "tickerYuzdeGeldi = false"):
        if s not in bb:
            yasa["L"].append(f"bayatAcilisiBirak: `{s}` yok (başlık bırakılan açılışla türetmeyi sürdürür)")
    if "cgReferans" in bb:
        yasa["L"].append("bayatAcilisiBirak başlığın kendi CoinGecko referansına düşüyor (son `start`tan beri yaşlanır; satırla iki sayı)")
    if not bb.rstrip().endswith("degisimiCanliyaBagla()"):
        yasa["L"].append("bayatAcilisiBirak referansı bıraktıktan sonra bağlamıyor")
    lt = govde(mvm, "private func loadTickerStats(")
    if "let binance = binanceAcilis != nil\n                    if self.gun24Binance != binance { self.gun24Binance = binance }" not in lt:
        yasa["L"].append("loadTickerStats `gun24Binance` kaynağını yazmıyor")
    # X350 — başlık ve arama satırı AYNI açılışı okur
    yaz = "PriceStore.shared.applyYuzdeler([(symbol, pct, ticker.binanceAcilis, ticker.open24hAt),"
    al = "let binanceAcilis = PriceStore.shared.gun24Acilis[symbol]"
    if not (0 <= lt.find(yaz) < lt.find(al)):
        yasa["L"].append("loadTickerStats okuduğu yüzde + açılışı depoya (açılışı okumadan önce) yazmıyor — satır başlığın referansını görmez")
    if al not in lt or "ticker.binanceAcilis ??" in lt:
        yasa["L"].append("loadTickerStats başlığın Binance referansını YALNIZ depodan okumuyor (depo bırakınca başlık bırakamaz)")
    tz = "let tazelenmeli = ticker.binanceAcilis == nil && PriceStore.shared.acilisTazelenmeli(symbol)"
    if not (0 <= lt.find(tz) < lt.find(yaz)) or "if tazelenmeli { PriceTickService.shared.acilisIcinYenidenOku() }" not in lt:
        yasa["L"].append("loadTickerStats alansız yanıtta kaydı tazelenmesi gereken coin için yeniden okuma istemiyor (ya da depoya yazdıktan sonra soruyor)")
    if "self.depodanYuzde = nil" not in lt:
        yasa["L"].append("loadTickerStats kendi yanıtı gelince depodan alınan yüzdeyi bırakmıyor")
    if "if self.depodanYuzdeAl(data.changePercent) { self.degisimiCanliyaBagla() }" not in p:
        yasa["L"].append("listenToPriceStore başlığın yüzdesi yokken depodaki yüzdeyi (arama satırının sayısı) almıyor")
    da = govde(mvm, "private func depodanYuzdeAl(")
    if "guard gun24Referans == nil, !tickerYuzdeGeldi, let yuzde, yuzde.isFinite, yuzde != depodanYuzde else { return false }" not in da \
            or "depodanYuzde = yuzde" not in da or "if dayChangePct != yuzde { dayChangePct = yuzde }" not in da:
        yasa["L"].append("`depodanYuzdeAl` kapısı (açılış yok · kendi ticker'ı yok · sonlu · değişmiş) ya da yazımı bozuk")
    if satir and "depo.gun24Acilis[ticker.symbol] != nil, let p = depo.tickers[ticker.symbol]?.changePercent" not in satir:
        yasa["L"].append("CryptoTickerRow açılış varken depodaki (canlıdan türeyen) yüzdeyi basmıyor")
    if detay and "change24h: isItemContext ? nil : (marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h)" not in detay:
        yasa["L"].append("CoinDetail istatistik kartı açılış varken başlıkla aynı 24 sa'yi basmıyor")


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
    if [re.sub(r"\s+", "", r) for r in ref] != ["binanceAcilis??self.cgReferans"] or "self.cgReferans = ticker.cgReferans" not in t:
        yasa["R"].append(f"loadTickerStats referans ataması: {ref} (tek ve `binanceAcilis ?? self.cgReferans`, `cgReferans = ticker.cgReferans` olmalı)")
    if not re.search(r"self\.gun24Referans\s*=[^\n]+\n\s*self\.degisimiCanliyaBagla\(\)", t):
        yasa["R"].append("loadTickerStats referansı kurduktan sonra `degisimiCanliyaBagla()` çağırmıyor")
    tum_ref = re.findall(r"(?:self\.)?gun24Referans\s*=(?!=)\s*([^\n;}]+)", mvm)
    if sorted(re.sub(r"\s+", "", r) for r in tum_ref) != sorted(["binanceAcilis??self.cgReferans", "g.referans", "acilis", "b.referans"]):
        yasa["R"].append(f"`gun24Referans` yazarları: {tum_ref} (ticker + depodaki Binance açılışı + sembol geçişi + bırakılan açılışın saf hâli olmalı)")
    st = govde(mvm, "func start(")
    sg = govde(mvm, "private func semboleGec(")
    # X353: sembol değişimi tek işlevde (`semboleGec`); start() onu `self.symbol` yazılmadan ÖNCE çağırır.
    if not re.search(r"if self\.symbol != cleanSymbol \{ self\.semboleGec\(cleanSymbol\) \}\n\s*self\.symbol = cleanSymbol\n", st):
        yasa["R"].append("start(): sembol değişince `semboleGec(cleanSymbol)` (sembol yazılmadan önce) çağrılmıyor")
    if "depoAcilisi: depo.gun24Acilis[yeni]" not in sg or "gun24Referans = g.referans" not in sg:
        yasa["R"].append("semboleGec: referans yeni coinin depodaki açılışına (yoksa nil) çekilmiyor (eski coinin referansı yeni coine)")
    b = govde(mvm, "private func degisimiCanliyaBagla()")
    if "SK24SaatDegisim.goster(referans: gun24Referans, canli: lastPrice, gelenDegisim: dayChange, gelenYuzde: dayChangePct)" not in b:
        yasa["R"].append("degisimiCanliyaBagla `SK24SaatDegisim.goster(referans: gun24Referans, canli: lastPrice, …)` kullanmıyor")
    # X346 + X353: sembol değişince sıfırlama (bilinmiyor = 0 + «—»; eski coin'in sayısı yeni coin'in altında kalmaz) YALNIZ
    # `semboleGec` gövdesinde izinli; gövde çıkarılıp öteki yazarlar sayılır. X350 (b): `dayChangePct = yuzde` yalnız
    # `depodanYuzdeAl`de (depodaki yüzde = arama satırının sayısı).
    for s in ("if dayChange != 0 { dayChange = 0 }", "if dayChangePct != (g.depodanYuzde ?? 0) { dayChangePct = g.depodanYuzde ?? 0 }"):
        if s not in sg:
            yasa["R"].append(f"semboleGec: `{s}` yok (eski coinin 24 sa'si yeni coinde)")
    # X350: bırakılan açılışta başlığın kendi sayıları da bırakılır — yalnız `bayatAcilisiBirak` gövdesinde.
    bbr = govde(mvm, "private func bayatAcilisiBirak()")
    mvm_y = (mvm.replace(sg, "") if sg else mvm).replace(bbr, "") if bbr else mvm
    for alan in ("dayChange", "dayChangePct"):
        yazarlar = re.findall(rf"(?:self\.)?\b{alan}\s*=(?!=)\s*([^\n}}]+)", mvm_y)
        izinli = {"dayChange": {"ticker.priceChange24h??0", "g.degisim"},
                  "dayChangePct": {"ticker.priceChangePercentage24h??0", "g.yuzde", "yuzde"}}[alan]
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
        elif "var gun24Referans: Double? { SK24SaatDegisim.referans(acilis: open24h, acilisAn: open24hAt, anlik: currentPrice, degisim: priceChange24h) }" not in m.group(1):
            yasa["K"].append("MarketTicker `gun24Referans` = `SK24SaatDegisim.referans(acilis: open24h, acilisAn: open24hAt, anlik: currentPrice, degisim: priceChange24h)` değil")
        if m and ("let open24h: Double?\n" not in m.group(1) or "let open24hAt: Double?\n" not in m.group(1)):
            yasa["K"].append("MarketTicker K163 İSTEĞE BAĞLI `open24h: Double?` + `open24hAt: Double?` taşımıyor (zorunlu alan eski Server'da çözümü kırar)")
        if m and "var cgReferans: Double? { SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h) }" not in m.group(1):
            yasa["K"].append("MarketTicker `cgReferans` = `SK24SaatDegisim.referans(anlik: currentPrice, degisim: priceChange24h)` değil (X350: bırakılan açılışta başlığın döndüğü referans)")
        if m and "var binanceAcilis: Double? { SK24SaatDegisim.binanceAcilis(open24h, open24hAt) }" not in m.group(1):
            yasa["K"].append("MarketTicker `binanceAcilis` = `SK24SaatDegisim.binanceAcilis(open24h, open24hAt)` değil")


def main() -> int:
    yasa: dict[str, list[str]] = {"D": [], "B": [], "R": [], "L": [], "K": [], "V1": []}
    saf = oku(SAF, yasa)
    mvm = oku(MVM, yasa)
    servis = oku(SERVIS, yasa)
    if saf:
        davranis(yasa, saf)
    if saf and servis:
        davranis163(yasa, saf, servis)
    rol(yasa, mvm)
    liste(yasa, mvm, servis)
    kaynak(yasa, servis, saf)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x306_24saat_degisim:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x306_24saat_degisim: D {len(VAKA)} vaka swiftc'de koştu (değişim = canlı − (anlık − 24 sa değişim), referans/canlı yoksa aynen) · "
          f"B K163 {len(K163)} JSON vakası (alanlı → referans open24h, Pro = liste bit eşit; alansız / yarım → bugünkü hâl) · "
          "R iki fiyat yazarı + ticker bağlayıcıyı çağırır, referans ticker'dan ya da depodaki açılıştan, sembol değişiminde `semboleGec` · "
          "L açılış GELİNCE depoya (açılışsız okuma silmez, X350), başlık = satır aynı açılış, tek yeniden okuma, liste yüzdesi canlıdan türer · "
          "K saf blok yalnız Foundation, MarketTicker iki isteğe bağlı alan")
    return 0


if __name__ == "__main__":
    sys.exit(main())
