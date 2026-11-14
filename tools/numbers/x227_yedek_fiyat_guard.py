#!/usr/bin/env python3
"""X227 YEDEK FİYAT KİPİ (X163-S2, 2026-11-14) · mutasyon: x227_yedek_fiyat_mutasyon.py

Kök (X163 ölçümü): WS sustuğunda iOS yedeği CoinGecko `/market/tickers` idi (sunucuda 30 sn önbellek, zaman damgası
yok; sakin piyasada BTC ort $69 geride) ve Pro rozeti `lastPrice > 0 && soket bağlı` ise LIVE diyordu — Server akışı
durunca CoinGecko yedeği ya da grafiğin son noktası LIVE görünüyordu (tabandaki kural swiftc'de üretildi:
`X227-kare/uretim-eski-rozet.txt`). Artık yedek Server `/market/prices.olcum` (Binance tiki, coin başına an + eşik);
rozet tazelikten.

  D  DAVRANIŞ (swiftc) — gerçek `YedekFiyat` + `CanliOncelik` + `SKTerminalTazelik`: yedek yalnız WS bayatken, ölçüm
     eşik içindeyken (sınır dahil), depodakinden yeniyken yazar; PAXG 33 sn eşiği; fiyat 0 yazmaz. Rozet: akış ölü +
     fiyat var → OFFLINE (LIVE değil) · taze → LIVE · sembol sessiz + akış canlı → LAST TRADE · KEY / adres yok → OFFLINE.
  C  COINGECKO FİYATI YOK — `PriceTickService.tick()` `getPrices(` + `applyYedek(`; `getTickers(` yalnız yüzde yolunda
     ve yalnız `applyYuzdeler(`e akar; `applyYuzdeler` fiyat yazmaz (`putInto` yok); uygulamada `manualUpdate(` /
     `updatePrice(` / `updateWithTickers(` / `applyBatch(` çağrısı yok; `MarketViewModel.loadTickerStats` `ticker.currentPrice` / `lastPrice =` taşımaz.
  R  ROZET TAZELİKTEN — `CryptoView.beslemeDurumu` `YedekFiyat.rozet(` çağırır, `isSocketConnected` okumaz, `fiyatTaze`
     + `akisCanli` verir; `MarketViewModel` bayrakları `PriceStore.taze` / `akisCanli`dan; `PriceStore.applyYedek`
     `YedekFiyat.yazar` kapısından geçer ve `fiyatAn`ı `asOf`tan yazar; WS akışı `fiyatAn` yazar; `taze` `esikMs`
     (Server `tazeMs`) okur; yanıt modeli `olcum` alanını çözer.
  V1 ÖLÇÜLEBİLİRLİK — kaynaklar okunur, probe derlenir; değilse ⚪ (çıkış 2).

Kök: `SK_X227_KOK` (mutasyon kopyası) yoksa depo kökü.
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

KOK = Path(os.environ.get("SK_X227_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
YEDEK = UYG / "ViewModel" / "MarketVM" / "YedekFiyat.swift"
ONCELIK = UYG / "ViewModel" / "MarketVM" / "CanliOncelik.swift"
TAZELIK = UYG / "SK" / "Cekirdek" / "SKTerminalTazelik.swift"
DEPO = UYG / "ViewModel" / "MarketVM" / "PriceStore.swift"
YOKLAMA = UYG / "Service" / "RealTime" / "PriceTickService.swift"
PRO_VM = UYG / "ViewModel" / "MarketViewModel.swift"
PRO = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"
SERVIS = UYG / "Service" / "BackendService" / "MarketService.swift"
PROBE = Path(__file__).resolve().parent / "x227_yedek_fiyat_probe.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"
YASALAR = ("D", "C", "R", "V1")

BEKLENEN = {
    "yazar_ws_taze": False, "yazar_ws_yok_olcum_taze": True, "yazar_ws_bayat_olcum_taze": True,
    "yazar_olcum_esik_disi": False, "yazar_olcum_sinir": True, "yazar_paxg_30sn": True,
    "yazar_eski_olcum_geri_sarmaz": False, "yazar_fiyat_sifir": False, "yazar_gelecek_an": True,
    "taze_yok": False, "taze_4sn": True, "taze_sinir": True, "taze_60sn": False, "taze_paxg_30sn": True,
    "rozet_akis_olu_fiyat_var": "cevrimdisi", "rozet_taze": "canli", "rozet_sembol_sessiz_akis_canli": "sonIslem",
    "rozet_yukleniyor": "baglaniyor", "rozet_fiyat_yok_taze_bayrak": "cevrimdisi", "rozet_key": "cevrimdisi",
    "rozet_adres_yok": "cevrimdisi",
}


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur."""
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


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


def oku(p: Path, yasa: dict) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def davranis(yasa: dict, yedek: str, oncelik: str, tazelik: str) -> None:
    for ad, t in (("YedekFiyat", yedek), ("CanliOncelik", oncelik)):
        if re.search(r"^\s*import (?!Foundation\b)", yorumsuz(t), re.M):
            yasa["D"].append(f"{ad} Foundation dışı içe aktarma taşıyor (swiftc sınavı kırılır)")
    env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
    ozet = hashlib.sha256((yedek + oncelik + tazelik).encode() + PROBE.read_bytes()).hexdigest()[:16]
    onbellek = Path(tempfile.gettempdir()) / f"sk-x227-{ozet}"
    if not onbellek.is_file():
        with tempfile.TemporaryDirectory(prefix="sk-x227-") as d:
            dosyalar = []
            for ad, t in (("a.swift", yedek), ("b.swift", oncelik), ("c.swift", tazelik)):
                (Path(d) / ad).write_text(t, encoding="utf-8")
                dosyalar.append(str(Path(d) / ad))
            cikti = Path(d) / "probe"
            try:
                r = subprocess.run(["xcrun", "swiftc", "-parse-as-library", *dosyalar, str(PROBE), "-o", str(cikti)],
                                   capture_output=True, text=True, env=env, timeout=600)
            except (OSError, subprocess.TimeoutExpired) as e:
                yasa["V1"].append(f"swiftc koşmadı: {e}")
                return
            if r.returncode != 0:
                h = [l for l in r.stderr.splitlines() if "error:" in l] or r.stderr.strip().splitlines() or ["?"]
                yasa["D"].append(f"probe derlenmedi: {h[0][-220:]}")
                return
            cikti.replace(onbellek)
    k = subprocess.run([str(onbellek)], capture_output=True, text=True, timeout=120)
    if k.returncode != 0:
        yasa["D"].append(f"probe çöktü ({k.returncode})")
        return
    cikan = json.loads(k.stdout)
    for ad, b in BEKLENEN.items():
        if cikan.get(ad) != b:
            yasa["D"].append(f"{ad}: çıkan {cikan.get(ad)!r} · beklenen {b!r}")
    return len(BEKLENEN)


def coingecko(yasa: dict, yoklama: str, depo: str, pro_vm: str) -> None:
    y = yorumsuz(yoklama)
    tk = govde(y, "private func tick()") or ""
    if "getPrices(" not in tk or "applyYedek(" not in tk:
        yasa["C"].append("`PriceTickService.tick()` `/market/prices` + `applyYedek` yolunda değil")
    if "getTickers(" in tk:
        yasa["C"].append("`tick()` `/market/tickers` (CoinGecko) okuyor — yedek fiyat CoinGecko'ya döndü")
    for m in re.finditer(r"getTickers\(", y):
        f = max(y.rfind("private func ", 0, m.start()), y.rfind("func ", 0, m.start()))
        imza = y[f:y.find("(", f)]
        g = govde(y, imza + "(") or ""
        if "applyYuzdeler(" not in g or re.search(r"applyYedek\(|updatePrice\(|manualUpdate\(|applyBatch\(|updateWithTickers\(", g):
            yasa["C"].append(f"`{imza.split()[-1]}`: CoinGecko yanıtı yüzde dışında depoya yazıyor")
    d = yorumsuz(depo)
    yz = govde(d, "func applyYuzdeler(") or ""
    if not yz:
        yasa["C"].append("`PriceStore.applyYuzdeler` yok")
    elif "putInto(" in yz or re.search(r"\.price\s*=", yz):
        yasa["C"].append("`applyYuzdeler` fiyat yazıyor (yalnız 24 sa yüzdesi yazmalı)")
    for dosya in sorted(UYG.rglob("*.swift")):
        if dosya.name == "PriceStore.swift":
            continue
        s = yorumsuz(dosya.read_text(encoding="utf-8", errors="replace"))
        for m in re.finditer(r"\.(manualUpdate|updatePrice|updateWithTickers|applyBatch)\(", s):
            yasa["C"].append(f"{dosya.relative_to(KOK)}:{s.count(chr(10), 0, m.start()) + 1}: `{m.group(1)}(` — "
                             "tazelik kapısız depo yazımı (CoinGecko yedeği yolu)")
    lt = govde(yorumsuz(pro_vm), "private func loadTickerStats(") or ""
    if not lt:
        yasa["V1"].append("`MarketViewModel.loadTickerStats` bulunamadı")
    elif "ticker.currentPrice" in lt or re.search(r"self\.lastPrice\s*=(?!=)", lt):
        yasa["C"].append("`loadTickerStats` 24 sa ticker fiyatını (CoinGecko) `lastPrice`'a/depoya yazıyor — yedek geri geldi")


def rozet(yasa: dict, pro: str, pro_vm: str, depo: str, servis: str) -> None:
    p = yorumsuz(pro)
    b = govde(p, "private var beslemeDurumu: SKBeslemeDurumu") or ""
    if "YedekFiyat.rozet(" not in b:
        yasa["R"].append("`beslemeDurumu` `YedekFiyat.rozet` kuralından geçmiyor")
    if "isSocketConnected" in b:
        yasa["R"].append("`beslemeDurumu` soket bağlılığından karar veriyor (X163: soket bağlı ≠ LIVE)")
    if not re.search(r"fiyatTaze:\s*marketVM\.fiyatTaze", b) or not re.search(r"akisCanli:\s*marketVM\.akisCanli", b):
        yasa["R"].append("`beslemeDurumu` rozete depo tazeliğini (`fiyatTaze` / `akisCanli`) vermiyor")
    v = yorumsuz(pro_vm)
    tz = govde(v, "private func tazelikYaz()") or ""
    if "PriceStore.shared.taze(symbol" not in tz or "PriceStore.shared.akisCanli(" not in tz:
        yasa["R"].append("`MarketViewModel.tazelikYaz` bayrakları `PriceStore.taze` / `akisCanli`dan okumuyor")
    if "PriceStore.shared.tazelikTiki" not in v or not re.search(
            r"let tazelikTiki = Timer\.publish\(every:\s*Double\(SKTerminalTazelik\.denetimMs\)", yorumsuz(depo)):
        yasa["R"].append("tazelik zamanla denetlenmiyor (`PriceStore.tazelikTiki` yok/dinlenmiyor — yazım durunca rozet LIVE'da kalır)")
    d = yorumsuz(depo)
    ay = govde(d, "func applyYedek(") or ""
    if "YedekFiyat.yazar(" not in ay or not re.search(r"fiyatAn\[sym\]\s*=\s*o\.asOf\s*/\s*1000", ay):
        yasa["R"].append("`applyYedek` `YedekFiyat.yazar` kapısından geçmiyor ya da `fiyatAn`ı `asOf`tan yazmıyor")
    if "esikMs[sym] = o.tazeMs" not in ay:
        yasa["R"].append("`applyYedek` coin eşiğini (`tazeMs`) kaydetmiyor")
    if not re.search(r"self\.fiyatAn\[base\]\s*=\s*simdi\s*\n\s*self\.fiyatAn\[base \+ \"USDT\"\]\s*=\s*simdi", d):
        yasa["R"].append("WS akışı `fiyatAn` yazmıyor (canlı fiyat taze sayılmaz)")
    tg = govde(d, "func taze(") or ""
    if "fiyatAn[symbol]" not in tg or "esikMs[symbol]" not in tg or "YedekFiyat.taze(" not in tg:
        yasa["R"].append("`PriceStore.taze` `fiyatAn` + `esikMs` + `YedekFiyat.taze` okumuyor")
    if not re.search(r"let olcum: \[String: YedekFiyat\.Olcum\]\?", yorumsuz(servis)):
        yasa["R"].append("`MarketPricesResponse` `olcum` alanını çözmüyor")


def main() -> int:
    yasa: dict[str, list[str]] = {y: [] for y in YASALAR}
    yedek, oncelik, tazelik = oku(YEDEK, yasa), oku(ONCELIK, yasa), oku(TAZELIK, yasa)
    depo, yoklama, pro_vm, pro, servis = (oku(p, yasa) for p in (DEPO, YOKLAMA, PRO_VM, PRO, SERVIS))
    vaka = 0
    if yedek and oncelik and tazelik:
        vaka = davranis(yasa, yedek, oncelik, tazelik) or 0
    if yoklama and depo and pro_vm:
        coingecko(yasa, yoklama, depo, pro_vm)
    if pro and pro_vm and depo and servis:
        rozet(yasa, pro, pro_vm, depo, servis)
    kirmizi = [(y, m) for y in YASALAR for m in yasa[y]]
    if kirmizi:
        for y, m in kirmizi:
            print(f"  ✕ {y} · {m}")
        vakum = any(y == "V1" for y, _ in kirmizi)
        print(f"{'⚪ ÖLÇÜLEMEDİ' if vakum else '🔴'} x227_yedek_fiyat: {len(kirmizi)} ihlal")
        return 2 if vakum else 1
    print(f"✅ x227_yedek_fiyat: D swiftc {vaka} vaka (yedek yalnız WS bayat + ölçüm taze + yeni; akış ölü → LIVE değil) · "
          "C CoinGecko fiyatı depoya/lastPrice'a girmez (yalnız 24 sa yüzdesi) · R rozet depo tazeliğinden, soketten değil")
    return 0


if __name__ == "__main__":
    sys.exit(main())
