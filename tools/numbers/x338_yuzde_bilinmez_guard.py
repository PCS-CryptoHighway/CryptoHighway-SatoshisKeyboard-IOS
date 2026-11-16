#!/usr/bin/env python3
"""X338 BİLİNMEYEN 24 SA YÜZDESİ 0 DEĞİLDİR — Piyasa arama satırı (2026-11-16) · mutasyon: x338_yuzde_bilinmez_mutasyon.py

Ölçülen (X335 karesi `TF-2017-kanit/x335-kare/sonra/sonra-tr-6-piyasa-eth.png` + `-2-new`): arama satırlarında üç coin de
«%0,00» / «0.00%», aynı anda Piyasa başlığı ETH «+%2,29». Kök iki katlı:
  · Başlık yüzdesini kendi `/market/tickers` okumasından alır (`MarketViewModel.loadTickerStats`); satır `PriceStore`
    `changePercent`ini okur. Depoya yüzdeyi yalnız `PriceTickService.yuzdeTazele` yazar ve o yalnız yoklamada koşar
    (Pro görünür ya da açık pozisyon) → Fun › Piyasa'da depo yüzdesi hiç okunmuyordu.
  · Okunmamış yüzde depoda `?? 0` ile 0 yazılıyordu (`listenToBackendPrices` · `applyYedek` · `manualUpdate`) → satır
    bilinmeyeni «%0,00» diye bastı. KARAR 163 (c+d): liste ve başlık TEK sayı; «her şey gerçek»: bilinmeyen 0 değil.

  T  TİP — `TickerData.changePercent: Double?` (nil = bilinmiyor); `putInto` ve `updatePrice` `pct: Double?` alır.
  Y  YÜRÜTME — `PriceStore.yuzde24`ün gerçek gövdesi + gerçek `SK24SaatDegisim` swiftc'de 5 vaka: yüzde yok + açılış yok →
     nil · yüzde yok + açılış → canlıdan türer (başlıkla aynı formül) · yüzde var + açılış yok → aynen · yüzde var + açılış
     → türer · geçersiz açılış (0) + yüzde yok → nil.
  S  SIFIR TARAMASI — uygulamada `changePercent ?? 0` (ve `changePercent ?? 0.0`) hiçbir yerde yok; `PriceStore`un yüzde
     yazarları `eski: next[sym]?.changePercent)` ile çağırır. Depo yüzdesini okuyan dosyalar sınıflı (11-16 ölçüldü: 2 —
     arama satırı · `CryptoTickerRow` açılış varken); sınıflanmamış yeni okuyucu 🔴.
  K  KÖPRÜ — arama sayfası `.onAppear`ta `PriceTickService.shared.yuzdeleriOku()`i çağırır, o `yuzdeTazele()`yi koşar
     (yoklamadan bağımsız okuma); satır bilinmeyende `?? "—"` basar; `FavoritesRow` «—»yu `Color.rdlSoluk` ile çizer.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, swiftc koşar; değilse 🔴.

Kök: `SK_X338_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X338_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
DEPO = UYG / "ViewModel" / "MarketVM" / "PriceStore.swift"
YOKLAMA = UYG / "Service" / "RealTime" / "PriceTickService.swift"
DEGISIM = UYG / "NewComponents" / "Crypto" / "SK24SaatDegisim.swift"
SAYFA = UYG / "Components" / "CryptoMarket" / "SearchAndFavoritesSheet" / "SearchAndFavoritesSheet.swift"
SATIR = UYG / "Components" / "CryptoMarket" / "FavoritesCoins.swift"
OKUYUCU_ONAYLI = {
    "Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift",
    "View/Main/Pro/CryptoTickerRow.swift",
    # X350 (b) — başlık, kendi yüzdesi ve Binance açılışı yokken depodaki yüzdeyi (arama satırının sayısı) alır. Bilinmeyen
    # (nil) hâli sınıflandı: yalnız `depodanYuzdeAl(_ yuzde: Double?)`e ve sembol değişiminde saf
    # `SK24SaatDegisim.sembolGecisi(… depoYuzdesi:)`e akar; ikisi de nil'de hiçbir şey yazmaz (başlık «—» kalır). Aşağıda çapalı.
    "ViewModel/MarketViewModel.swift",
}
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

PROBE = """
func yaz(_ d: Double?) -> String { d.map { String(format: "%.4f", $0) } ?? "nil" }
func vaka(_ n: Int, _ ad: String, _ sonuc: Double?, _ beklenen: Double?) {
    let ok: Bool
    switch (sonuc, beklenen) {
    case (nil, nil): ok = true
    case let (s?, b?): ok = abs(s - b) < 1e-9
    default: ok = false
    }
    print(ok ? "OK \\(n) \\(ad)" : "FAIL \\(n) \\(ad): \\(yaz(sonuc)) ≠ \\(yaz(beklenen))")
}
gun24Acilis = [:]
vaka(1, "yüzde yok, açılış yok → nil", yuzde24("ETH", fiyat: 2000, eski: nil), nil)
gun24Acilis = ["ETH": 1955]
vaka(2, "yüzde yok, açılış var → canlıdan", yuzde24("ETH", fiyat: 2000, eski: nil), (2000 - 1955) / 1955 * 100)
gun24Acilis = [:]
vaka(3, "yüzde var, açılış yok → aynen", yuzde24("ETH", fiyat: 2000, eski: 1.5), 1.5)
gun24Acilis = ["ETH": 1955]
vaka(4, "yüzde var, açılış var → canlıdan", yuzde24("ETH", fiyat: 2000, eski: 1.5), (2000 - 1955) / 1955 * 100)
gun24Acilis = ["ETH": 0]
vaka(5, "geçersiz açılış, yüzde yok → nil", yuzde24("ETH", fiyat: 2000, eski: nil), nil)
"""


def kodsuz(s: str) -> str:
    return "\n".join(l.split("//")[0] if "//" in l and '"' not in l.split("//")[0] else l for l in s.split("\n")
                     if not l.strip().startswith("//"))


def govde(t: str, bas: str) -> str:
    i = t.find(bas)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yurut(depo: str, degisim: str, yasa: dict[str, list[str]]) -> int:
    g = govde(depo, "private func yuzde24(")
    if not g:
        yasa["V1"].append("`private func yuzde24(` gövdesi yok")
        return 0
    imza = re.search(r"private func yuzde24\(([^)]*)\)\s*->\s*([\w?]+)", depo)
    if not imza:
        yasa["V1"].append("`yuzde24` imzası okunamadı")
        return 0
    src_ = ("import Foundation\n" + degisim + "\nvar gun24Acilis: [String: Double] = [:]\n"
            + f"func yuzde24({imza.group(1)}) -> {imza.group(2)} " + g + "\n" + PROBE)
    with tempfile.TemporaryDirectory(prefix="x338-yuzde-") as t:
        src = Path(t) / "main.swift"
        src.write_text(src_, encoding="utf-8")
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        try:
            d = subprocess.run(["xcrun", "swiftc", "-swift-version", "5", str(src), "-o", str(Path(t) / "p")], env=env,
                               capture_output=True, text=True, timeout=300)
            if d.returncode != 0:
                hata = [x for x in d.stderr.splitlines() if "error:" in x][:1] or d.stderr.strip().splitlines()[-1:]
                yasa["Y"].append(f"yuzde24 swiftc derlenmedi (tip?): {hata[0][:200] if hata else ''}")
                return 0
            k = subprocess.run([str(Path(t) / "p")], capture_output=True, text=True, timeout=60)
        except (FileNotFoundError, subprocess.TimeoutExpired) as e:
            yasa["V1"].append(f"swiftc koşulamadı: {e}")
            return 0
    satir = k.stdout.splitlines()
    ok = [x for x in satir if x.startswith("OK ")]
    if len(ok) != 5:
        yasa["Y"].extend([x for x in satir if not x.startswith("OK ")] or [f"vakalar eksik ({len(ok)}/5)"])
    return len(ok)


def main() -> int:
    yasa: dict[str, list[str]] = {"T": [], "Y": [], "S": [], "K": [], "V1": []}
    depo_ham = oku(DEPO, yasa)
    yokla = kodsuz(oku(YOKLAMA, yasa))
    degisim = oku(DEGISIM, yasa)
    sayfa = kodsuz(oku(SAYFA, yasa))
    satir = kodsuz(oku(SATIR, yasa))
    if yasa["V1"]:
        print("🔴 x338_yuzde_bilinmez:")
        for s in yasa["V1"]:
            print(f"   V1  {s}")
        return 1
    depo = kodsuz(depo_ham)

    td = govde(depo, "struct TickerData")
    if not re.search(r"var changePercent:\s*Double\?", td):
        yasa["T"].append("`TickerData.changePercent` `Double?` değil (bilinmeyen yüzde 0'a düşer)")
    if not re.search(r"private func putInto\(\s*_ dict: inout \[String: TickerData\],\s*symbol: String, price: Double, pct: Double\?\s*\)", depo):
        yasa["T"].append("`putInto` `pct: Double?` almıyor")
    if "func updatePrice(symbol: String, price: Double, pct: Double?)" not in depo:
        yasa["T"].append("`updatePrice` `pct: Double?` almıyor")

    vaka = yurut(depo_ham, degisim, yasa)

    for s in ("pct: self.yuzde24(sym, fiyat: price, eski: next[sym]?.changePercent)",
              "pct: yuzde24(sym, fiyat: o.price, eski: next[sym]?.changePercent)"):
        if s not in depo:
            yasa["S"].append(f"PriceStore yüzde yazarı `{s}` değil")
    if not re.search(r"let currentPct = tickers\[symbol\]\?\.changePercent\s*$", depo, re.M):
        yasa["S"].append("`manualUpdate` yüzdeyi `tickers[symbol]?.changePercent` (nil kalabilir) ile taşımıyor")

    sifir = 0
    okuyucu = 0
    for p in sorted(UYG.rglob("*.swift")):
        try:
            s = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        rel = p.relative_to(UYG).as_posix()
        n0 = len(re.findall(r"changePercent\s*\?\?\s*0(?:\.0)?\b", s))
        if n0:
            sifir += n0
            yasa["S"].append(f"{rel}: `changePercent ?? 0` {n0} yerde (bilinmeyen yüzde 0 yazılır)")
        if rel == "ViewModel/MarketVM/PriceStore.swift":
            continue
        if re.search(r"\.changePercent\b", s):
            okuyucu += 1
            if rel not in OKUYUCU_ONAYLI:
                yasa["S"].append(f"{rel}: depo yüzdesini okuyor — bilinmeyen (nil) hâli ölçülüp sınıflanmadı")
    if okuyucu == 0:
        yasa["V1"].append("rol taraması depo yüzdesi okuyucusunu hiç bulmadı")
    # X350 (b): MarketViewModel'in depo yüzdesi okumaları YALNIZ `depodanYuzdeAl(…)`in argümanıdır; işlev nil'de yazmaz.
    try:
        mvm = kodsuz((UYG / "ViewModel/MarketViewModel.swift").read_text(encoding="utf-8"))
    except OSError as e:
        mvm = ""
        yasa["V1"].append(f"okunamadı: MarketViewModel.swift ({e})")
    if mvm:
        sinifli = len(re.findall(r"depodanYuzdeAl\([^()\n]*\.changePercent\)", mvm)) + len(re.findall(r"depoYuzdesi: [^()\n]*\.changePercent\)", mvm))
        if len(re.findall(r"\.changePercent\b", mvm)) != sinifli:
            yasa["S"].append("ViewModel/MarketViewModel.swift: depo yüzdesi `depodanYuzdeAl(…)` / `sembolGecisi(… depoYuzdesi:)` dışında okunuyor (nil hâli sınıfsız)")
        da = govde(mvm, "private func depodanYuzdeAl(_ yuzde: Double?) -> Bool")
        if not re.search(r"guard [^\n]*\blet yuzde, yuzde\.isFinite[^\n]* else \{ return false \}", da):
            yasa["S"].append("`MarketViewModel.depodanYuzdeAl` nil / sonsuz yüzdede yazmadan dönmüyor")

    if "PriceTickService.shared.yuzdeleriOku()" not in govde(sayfa, ".onAppear"):
        yasa["K"].append("arama sayfası açılışta `PriceTickService.shared.yuzdeleriOku()`i çağırmıyor")
    if "yuzdeTazele()" not in govde(yokla, "func yuzdeleriOku()"):
        yasa["K"].append("`PriceTickService.yuzdeleriOku()` yok ya da `yuzdeTazele()`yi koşmuyor")
    kap = govde(sayfa, "struct FavoritesRowContainer")
    if not re.search(r'let pnlString = data\?\.changePercent\.map \{ formattedPnl\(\$0, dil: AppLocale\.paraDili\) \} \?\? "—"', kap):
        yasa["K"].append("arama satırı bilinmeyen yüzdede «—» basmıyor")
    if not re.search(r'pnl == "—" \? Color\.rdlSoluk :', satir):
        yasa["K"].append("`FavoritesRow` «—»yu soluk çizmiyor (yeşil basar)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x338_yuzde_bilinmez:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x338_yuzde_bilinmez: T changePercent Double? · Y yuzde24 swiftc {vaka} vaka (bilinmeyen nil, açılıştan türer) · "
          f"S `changePercent ?? 0` {sifir}, okuyucu {okuyucu} dosya sınıflı · K sayfa yüzdeyi okutur, bilinmeyen «—» soluk")
    return 0


if __name__ == "__main__":
    sys.exit(main())
