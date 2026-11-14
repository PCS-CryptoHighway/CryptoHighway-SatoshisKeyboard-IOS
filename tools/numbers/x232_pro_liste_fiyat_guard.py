#!/usr/bin/env python3
"""X232 PRO ARAMA / LİSTE SATIRI FİYATI — yedek fiyat yolundan, etiketsiz CoinGecko fiyatı yok (2026-11-14)
· mutasyon: x232_pro_liste_fiyat_mutasyon.py

Kök (X227 raporu, X232 ölçümü): `CryptoTickerRow` fiyatı `ticker.lastPrice`tan basıyordu; o alan
`MarketViewModel.fetchAllTickers`te `String(ticker.currentPrice)` — CoinGecko `coins/markets` (sunucuda 30 sn önbellek,
zaman damgası yok; X163: sakin piyasada BTC ort $69 geride), biçimsiz ham `Double` dizesi, canlı etiketi yok. Satır
yalnız `ProSearchView` (`.signal`) ve `ProView.CoinSelectSheet`te çizilir (ikisi ölü yüzey; canlı Pro `CryptoView`un
coin seçicisi fiyat basmaz) — yüzey bir gün açılırsa borçsuz doğsun. Artık satır fiyatı depodan
(`PriceStore`: WS ya da X227 yedeği `/market/prices.olcum`) ve yalnız depodaki fiyat coin eşiği içindeyken basar;
değilse «—» (erişilebilirlik: OFFLINE). 24 sa yüzdesi ve hacim CoinGecko'dan kalır (canlı fiyat değil; X163 §4).

  F  FİYAT KAYNAĞI — `CryptoTickerRow` `ticker.lastPrice` / `currentPrice` okumaz; fiyatı `PriceStore` deposundan
     (`depo.tickers[`) alır ve yalnız `depo.taze(` doğruyken basar; basılan değer `SKSayi.fiyat(` ile biçimlenir.
  M  MODEL — `MarketViewModel.fetchAllTickers` `currentPrice`'ı `Ticker24h.lastPrice`a koymaz (liste yalnız sembol,
     24 sa yüzdesi, hacim taşır); uygulamada `updateWithTickers(` çağrısı yok (liste fiyatı depoya da girmez).
  T  TAZELİK SAATİ — satır `tazelikTiki`ni dinler (yeni yazım gelmese de eşik geçince «—»ye düşer); boş hâl «—» ve
     erişilebilirlikte `sk.rozet.cevrimdisi` (var olan anahtar; yeni söz yok).
  D  VİTRİN DEBUG — `SKProListeVitrini` (ölçüm/kare aracı) dosyası ve kabuktaki çağrısı `#if DEBUG` içinde.
  S  İŞARET (GEREK-0137, orkestra «A olur») — satırın her hostu (`ProView` · `ProSearchView` · vitrin) var olan
     `TradingDisclaimerFooter()` beyanını taşır; satırı çağıran ve beyanı taşımayan görünüm 🔴.
  V1 ÖLÇÜLEBİLİRLİK — kaynaklar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X232_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X232_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
SATIR = UYG / "View" / "Main" / "Pro" / "CryptoTickerRow.swift"
VM = UYG / "ViewModel" / "MarketViewModel.swift"
VITRIN = UYG / "View" / "Main" / "Pro" / "SKProListeVitrini.swift"
KABUK = UYG / "SK" / "Kabuk" / "SKKokKabuk.swift"
YASALAR = ("F", "M", "T", "D", "S", "V1")


def yorumsuz(s: str) -> str:
    """`//` ve `/* */` yorumlarını boşlukla örter; dize içi korunur; satır yapısı korunur."""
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


def debug_icinde(metin: str, konum: int) -> bool:
    yigin: list[bool] = []
    for m in re.finditer(r"^\s*#(if\b.*|elseif\b.*|else\b|endif\b)", metin[:konum], re.M):
        g = m.group(1)
        if g.startswith("if"):
            yigin.append(bool(re.match(r"if\s+DEBUG\s*$", g.strip())))
        elif g.startswith("else") and yigin:
            yigin[-1] = False
        elif g.startswith("endif") and yigin:
            yigin.pop()
    return any(yigin)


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
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    satir, vm, vitrin, kabuk = (oku(p, yasa) for p in (SATIR, VM, VITRIN, KABUK))

    # F — satır fiyatı depodan, tazeyken
    if satir:
        if "struct CryptoTickerRow" not in satir:
            yasa["V1"].append("`struct CryptoTickerRow` bulunamadı")
        for yasak in ("ticker.lastPrice", ".currentPrice", "lastPrice)"):
            if yasak in satir:
                yasa["F"].append(f"CryptoTickerRow `{yasak}` okuyor (CoinGecko fiyatı satıra döner)")
        if "PriceStore.shared" not in satir or "depo.tickers[" not in satir:
            yasa["F"].append("CryptoTickerRow fiyatı `PriceStore` deposundan (`depo.tickers[`) almıyor")
        g = govde(satir, "private var canliFiyat")
        if g is None:
            yasa["V1"].append("CryptoTickerRow `canliFiyat` bulunamadı")
        else:
            if not re.search(r"depo\.taze\(", g):
                yasa["F"].append("`canliFiyat` depodaki fiyatın tazeliğini (`depo.taze(`) denetlemiyor")
            if not re.search(r">\s*0", g):
                yasa["F"].append("`canliFiyat` sıfır/eksi fiyatı ayıklamıyor")
        if not re.search(r"SKSayi\.fiyat\(\s*f\b", satir):
            yasa["F"].append("canlı fiyat `SKSayi.fiyat(` ile biçimlenmiyor (ham Double dizesi)")

    # M — model CoinGecko fiyatını taşımaz
    if vm:
        g = govde(vm, "func fetchAllTickers()")
        if g is None:
            yasa["V1"].append("MarketViewModel.fetchAllTickers bulunamadı")
        else:
            if "currentPrice" in g:
                yasa["M"].append("fetchAllTickers `currentPrice`'ı listeye taşıyor (CoinGecko fiyatı)")
            if not re.search(r'lastPrice:\s*""', g):
                yasa["M"].append("fetchAllTickers `lastPrice`'ı boş bırakmıyor")
    for p in sorted(UYG.rglob("*.swift")):
        if p == UYG / "ViewModel" / "MarketVM" / "PriceStore.swift":
            continue
        t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        if re.search(r"\.updateWithTickers\(", t):
            yasa["M"].append(f"{p.relative_to(KOK)} `updateWithTickers(` çağırıyor (liste fiyatı depoya girer)")

    # T — tazelik saati + boş hâl
    if satir:
        if not re.search(r"\.onReceive\(\s*depo\.tazelikTiki\s*\)", satir):
            yasa["T"].append("CryptoTickerRow `tazelikTiki`ni dinlemiyor (eşik geçince fiyat ekranda kalır)")
        if '"—"' not in satir:
            yasa["T"].append("boş hâl «—» yok")
        if 'AppLocale.t("sk.rozet.cevrimdisi")' not in satir:
            yasa["T"].append("boş hâlin erişilebilirlik etiketi `sk.rozet.cevrimdisi` değil")

    # D — vitrin yalnız DEBUG
    for ad, t in (("SKProListeVitrini.swift", vitrin), ("SKKokKabuk.swift", kabuk)):
        n = 0
        for m in re.finditer(r"SKProListeVitrini\b|-sk_pro_liste_vitrini\b", t):
            n += 1
            if not debug_icinde(t, m.start()):
                yasa["D"].append(f"{ad}:{t[:m.start()].count(chr(10)) + 1} vitrin `#if DEBUG` dışında")
        if n == 0:
            yasa["V1"].append(f"{ad}: vitrin geçişi yok")

    # S — satırın her hostu beyanı taşır
    hostlar = []
    for p in sorted(UYG.rglob("*.swift")):
        if p == SATIR:
            continue
        t = yorumsuz(p.read_text(encoding="utf-8", errors="replace"))
        if re.search(r"(?<![\w.])CryptoTickerRow\s*\(", t):
            hostlar.append(p.name)
            if "TradingDisclaimerFooter()" not in t:
                yasa["S"].append(f"{p.relative_to(KOK)} satırı çiziyor, `TradingDisclaimerFooter()` taşımıyor")
    for beklenen in ("ProView.swift", "ProSearchView.swift", "SKProListeVitrini.swift"):
        if beklenen not in hostlar:
            yasa["V1"].append(f"beklenen host {beklenen} satırı çağırmıyor (host grafiği değişti)")

    print("X232 PRO ARAMA / LİSTE SATIRI FİYATI")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil")
    return 0


if __name__ == "__main__":
    sys.exit(main())
