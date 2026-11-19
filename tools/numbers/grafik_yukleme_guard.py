#!/usr/bin/env python3
"""
GRAFİK YÜKLEME NÖBETİ — fiyat grafiği gelen mumu çizer, alan hiç boş kalmaz
(sk-grafik-sembol ← sk-k6-birlesim-6, orkestra 9c7e1221, 2026-10-08)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
birlesim-6 kare turları (6da14d2d `dalga6/00-acilis-tr`, cekmece-gorev
`30-v6-tr`): SK Terminal fiyat grafiği ~240 pt BOŞ, üstünde yazı yok. Ölçüldü
(SK-m1c, yerel 3000, os_log): `GET /market/chart?symbol=BTC&interval=1m` 127
mum döndürüyor, `SKFiyatGrafigi` 127 mumu `TradingChart`a veriyor, ama
`updateUIView` her seferinde `loaded=false` görüyor; `lightweightChartsDidLoad`
HİÇ gelmiyor, yerine `didFailLoadWithError`:
  WKErrorDomain Code=5 "JavaScript execution returned a result of an
  unsupported type"
Kök: LightweightChartsIOS `createChart` betiği
  `var options = {…}; options.localization.priceFormatter = <JS>; var chart = …;`
ile biter. `var` deyimi boş tamamlama değeri verir → betiğin değeri SON
İFADE DEYİMİNİN değeri = atanan JS **function**. WKWebView function'ı Swift'e
taşıyamaz → hata → paket "yükleme düştü" der → koordinatör `isLoaded` hiç
`true` olmaz, mumlar beklemede kalır. K6 (I-K6-3) biçimleyiciyi kurulum
seçeneklerine koyduğu an her `TradingChart` (SK Terminal · Arena · LSA ·
Classic Terminal · Pro) boş kaldı; `didFail` gövdesi boştu (yalnız yorum),
katman da "mum var" sandığı için tek satır basmadı. Başsız Chrome'da aynı JS +
aynı 127 mum ÇİZİYOR (kare scratchpad) — kusur JS'te değil, köprüde.

═══ BEŞ YASA ════════════════════════════════════════════════════════════════
  G1 · KURULUŞTA JS YOK — `TradingChart.makeUIView` seçeneklerine JS işlevi
       (`priceFormatter`, `.javaScript(`, `yerellestirme(`) girmez; kurulumda
       yalnız yerel (`LocalizationOptions(locale:`). Biçimleyici yüklemeden
       SONRA `applyOptions` ile yazılır (o betiğin sonucu okunmaz).
  G2 · YÜKLEME BİÇİMLER — `lightweightChartsDidLoad` ekseni `eksenUygula(`
       ile kurar (kurulumda bekleyen hane + dil).
  G3 · DÜŞÜŞ GÖRÜNÜR — `didFailLoadWithError` gövdesi `cizimHatasi` geri
       çağrısını çağırır; `SKFiyatGrafigi` onu bağlar ve katman satır basar.
  G4 · BOŞ ZEMİN YOK — `SKGrafikCanlilikKatmani.satir`: mum yokken ve not
       yokken "yükleniyor" (`sk.terminal.grafik.bekliyor`, rol =
       `sk.terminal.*.bekliyor`), çizim düştüyse `sk.terminal.grafik.cizimYok`;
       iki anahtar EN + TR `Localizable.strings`te.
  G5 · MUM VAR ≠ ÇİZİLDİ (X381 denetim 2, sk-orkestra #381) — ön yükleme mumları
       ilk karede hazır getirir; grafik motoru (WKWebView) ≈ 1 sn sonra çizer.
       O arada alan boş kalıyordu (ne mum ne «Grafik yükleniyor…»; kare
       `k-sartli/son-uc-65f94c44f/k1-h07.22.jpg`). Koordinatör motor yüklü +
       seri dolu olunca, sayfa yazımı BOYADIKTAN sonra (ölçüldü: yazım ≠ boyama,
       ≤ 0,85 sn) `ilkCizim`i bir kez çağırır; katmanı kullanan HER
       grafik (`SKFiyatGrafigi` · `SKTrainGrafigi`, aynı rol) onu bağlar ve
       katmana `cizildi:` verir; `satir` «mum yok YA DA çizilmedi»de bekliyor
       satırını basar. `cizildi`nin varsayılanı yoktur (unutan derlenmez).

Çıkış: 0 yeşil · 1 sapma · 2 ölçülemedi (ölçülemedi ≠ temiz).
Mutasyon sınavı: `python3 tools/numbers/grafik_yukleme_mutasyon.py`.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TC = KOK / "CryptoHighway" / "NewComponents" / "Crypto" / "TradingChart.swift"
FG = KOK / "CryptoHighway" / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
TG = KOK / "CryptoHighway" / "SK" / "Train" / "SKTrainGrafigi.swift"
LOC = {d: KOK / "CryptoHighway" / "Localization" / f"{d}.lproj" / "Localizable.strings" for d in ("en", "tr")}
ANAHTARLAR = ("sk.terminal.grafik.bekliyor", "sk.terminal.grafik.cizimYok")


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str | None:
    """`imza`yla başlayan işlevin süslü gövdesi (dengeli)."""
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    if j < 0:
        return None
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j + 1:k]
    return None


def denetle(tc: str, fg: str, loc: dict[str, str], tg: str | None = None) -> list[str]:
    s: list[str] = []
    tc, fg = yorumsuz(tc), yorumsuz(fg)
    tg = yorumsuz(TG.read_text(encoding="utf-8") if tg is None else tg)

    mk = govde(tc, "func makeUIView(")
    if mk is None:
        s.append("G1 · `makeUIView` bulunamadı")
    else:
        for y in ("priceFormatter", ".javaScript(", "yerellestirme("):
            if y in mk:
                s.append(f"G1 · kurulum seçeneklerinde JS işlevi (`{y}`) — createChart betiği function döndürür, didFail")
        if "LocalizationOptions(locale:" not in mk:
            s.append("G1 · kurulumda yerel (`LocalizationOptions(locale:`) yok")

    dl = govde(tc, "func lightweightChartsDidLoad(")
    if dl is None or "eksenUygula(" not in dl:
        s.append("G2 · `lightweightChartsDidLoad` ekseni `eksenUygula(` ile kurmuyor")

    df = govde(tc, "didFailLoadWithError")
    if df is None or "cizimHatasi" not in df:
        s.append("G3 · `didFailLoadWithError` `cizimHatasi`nı çağırmıyor (düşüş sessiz)")
    if not re.search(r"TradingChart\([^)]*cizimHatasi:", fg, re.S):
        s.append("G3 · `SKFiyatGrafigi` `TradingChart(… cizimHatasi:)` bağlamıyor")

    st = govde(fg, "private func satir(")
    if st is None:
        s.append("G4 · `SKGrafikCanlilikKatmani.satir` bulunamadı")
    else:
        for a in ANAHTARLAR:
            if f'"{a}"' not in st:
                s.append(f"G4 · katman `{a}` satırını basmıyor")
        if re.search(r"if !mumVar, let not \{[^}]*\}\s*return nil", st):
            s.append("G4 · mum yok + not yok → `nil` (boş zemin)")
    for d, metin in loc.items():
        for a in ANAHTARLAR:
            if not re.search(rf'^"{re.escape(a)}" = ".+";\s*$', metin, re.M):
                s.append(f"G4 · {d}.lproj `{a}` yok")

    # G5 · mum var ≠ çizildi.
    sd = govde(tc, "func setData(candles: [Candle])")
    if sd is None or not re.search(
            r"if isLoaded, !candles\.isEmpty, !ilkCizimBildirildi \{\s*ilkCizimBildirildi = true\s*"
            r"boyaninca \{ \[weak self\] in self\?\.ilkCizim\?\(\) \}", sd):
        s.append("G5 · `setData` motor yüklü + seri doluyken `ilkCizim`i (boyamadan sonra, bir kez) çağırmıyor")
    by = govde(tc, "private func boyaninca(")
    if by is None or "callAsyncJavaScript(Self.boyamaBetigi" not in by or "{ _ in bitti() }" not in by \
            or "DispatchQueue.main.async(execute: bitti)" not in by:
        s.append("G5 · `boyaninca` sayfanın boyamasını beklemiyor ya da düşüşte bildirimi yutuyor (satır asılı kalır)")
    if 'boyamaBetigi = "await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))"' not in tc:
        s.append("G5 · boyama betiği yazımdan sonraki ikinci kareyi beklemiyor")
    for imza in ("func makeUIView(", "func updateUIView("):
        g = govde(tc, imza)
        if g is None or "oordinator.ilkCizim = ilkCizim" not in g:
            s.append(f"G5 · `{imza.rstrip('(')}` `ilkCizim`i koordinatöre vermiyor")
    for ad, kaynak in (("SKFiyatGrafigi", fg), ("SKTrainGrafigi", tg)):
        if not re.search(r"@State private var cizildi = false", kaynak):
            s.append(f"G5 · `{ad}` `cizildi` durumu yok ya da `false` doğmuyor")
        if not re.search(r"TradingChart\((?:[^()]|\([^()]*\))*ilkCizim: \{ cizildi = true \}", kaynak, re.S):
            s.append(f"G5 · `{ad}` `TradingChart(… ilkCizim:)` bağlamıyor")
        if not re.search(r"SKGrafikCanlilikKatmani\([^)]*cizildi: cizildi[,)]", kaynak, re.S):
            s.append(f"G5 · `{ad}` katmana `cizildi:` vermiyor")
    if not re.search(r"^\s*let cizildi: Bool\s*$", fg, re.M):
        s.append("G5 · katmanda `let cizildi: Bool` (varsayılansız) yok")
    if st is not None and not re.search(
            r'if !mumVar \|\| !cizildi \{\s*if !mumVar, let not \{[^}]*\}\s*return AppLocale\.t\("sk\.terminal\.grafik\.bekliyor"', st):
        s.append("G5 · katman «mum var ama çizilmedi»de bekliyor satırını basmıyor (boş zemin)")
    return s


def main() -> int:
    for p in (TC, FG, TG, *LOC.values()):
        if not p.is_file():
            print(f"🔴 ÖLÇÜLEMEDİ: {p.relative_to(KOK)} yok")
            return 2
    s = denetle(TC.read_text(encoding="utf-8"), FG.read_text(encoding="utf-8"),
                {d: p.read_text(encoding="utf-8") for d, p in LOC.items()})
    if s:
        for x in s:
            print(f"🔴 {x}")
        print(f"🔴 grafik_yukleme: {len(s)} SAPMA")
        return 1
    print(f"✅ grafik_yukleme: 5 yasa tutuyor — kurulumda JS işlevi 0 · biçimleyici yüklemede · düşüş görünür · boş zemin yok · mum var ≠ çizildi (2 grafik) · {len(ANAHTARLAR)} anahtar × {len(LOC)} dil")
    return 0


if __name__ == "__main__":
    sys.exit(main())
