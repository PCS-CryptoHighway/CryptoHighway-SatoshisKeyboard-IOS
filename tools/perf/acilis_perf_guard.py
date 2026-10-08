#!/usr/bin/env python3
"""
AÇILIŞ PERF NÖBETİ — grafik WKWebView'i takılma turuna geri dönemez
(2026-10-03, iOS açılış takılması Ö1; dal `sk-acilis-perf`)

═══ KAPATILAN KUSUR (ölçüldü) ══════════════════════════════════════════
Release 2009 Time Profiler (sim): splash biter bitmez ilk SwiftUI ağacının
kurulduğu TEK runloop turu 405–550 ms (Hang eşiği 500). Turun içinde
`TradingChart.makeUIView` → `LightweightCharts.init` → `WKWebView.init`
SENKRON 22–31 ms. 2008'de grafik yoktu (Terminal yer tutucuydu) ve tur
358–424 ms'ydi. Grafik artık o turda kurulmaz: `SKFiyatGrafigi` ilk gövdede
240 pt boş zemin çizer, görünür olduğu turdan SONRAKİ turda (`onAppear` →
`DispatchQueue.main.async`) `TradingChart`i takar. WKWebView zaten saydam
doğup HTML yüklenene dek hiçbir şey çizmediğinden piksel farkı yoktur.

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 `SKFiyatGrafigi.body` gövdesinde `TradingChart(` YOK; çağrı yalnız
   `grafik` yardımcı gövdesinde ve `if grafikHazir {` dalının içinde.
Y2 `grafikHazir` bir `@State`tir ve `false` doğar; `true` yazımı YALNIZ
   `DispatchQueue.main.async { grafikHazir = true }` kalıbıyla (aynı turda
   değil, sonraki turda) ve o kalıp `.onAppear` içinde durur.
Y3 Yer tutucu yüksekliği aynen: `grafik` üstüne `.frame(height: normalize(240))`
   uygulanır (ilk kare ile grafik karesi aynı yerleşim; sıçrama yok).
Y4 `else` dalı `Color.clear`dır — yer tutucu kart, shimmer ya da yazı değil
   (WKWebView'in yüklenmemiş hâliyle birebir aynı piksel).
Y5 Ölçüm betiği yerinde: `scripts/acilis-olc.sh` `xctrace record`u
   `perl -e 'alarm` dış sınırıyla koşar (itemterm dersi: süre dolunca asılı
   kalan kayıt); `scripts/acilis-trace-oku.py` hangs + takılma turu okur.
Y0 VAKUM: dosya ve `SKFiyatGrafigi` gövdesi bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir (yorumdaki `TradingChart(` sayılmaz).
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
GRAFIK = KOK / "CryptoHighway" / "SK" / "Terminal" / "SKFiyatGrafigi.swift"
OLC = KOK / "scripts" / "acilis-olc.sh"
OKU = KOK / "scripts" / "acilis-trace-oku.py"


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (satır sayısı korunur)."""
    out = []
    i, n = 0, len(metin)
    while i < n:
        c = metin[i]
        if metin.startswith("//", i):
            j = metin.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif metin.startswith("/*", i):
            j = metin.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", metin[i:j])); i = j
        elif c == '"':
            j = i + 1
            while j < n and metin[j] != '"':
                j += 2 if metin[j] == "\\" else 1
            j = min(n, j + 1)
            out.append('"' + " " * max(0, j - i - 2) + '"'); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(kaynak: str, baslik_deseni: str):
    """`baslik_deseni` ile başlayan bloğun süslü parantez gövdesini döndürür."""
    m = re.search(baslik_deseni, kaynak)
    if not m:
        return None
    i = kaynak.find("{", m.end())
    if i < 0:
        return None
    derinlik, j = 0, i
    while j < len(kaynak):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:j + 1]
        j += 1
    return None


def main() -> int:
    ihlaller = []
    for p in (GRAFIK, OLC, OKU):
        if not p.exists():
            print(f"🔴 Y0 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi.")
            return 1
    kaynak = maskele(GRAFIK.read_text(encoding="utf-8"))
    tip = govde(kaynak, r"struct SKFiyatGrafigi\s*:\s*View")
    if tip is None:
        print("🔴 Y0 VAKUM: `struct SKFiyatGrafigi: View` gövdesi bulunamadı — ölçülemedi.")
        return 1
    body = govde(tip, r"\bvar body\s*:\s*some View")
    grafik = govde(tip, r"private var grafik\s*:\s*some View")
    if body is None or grafik is None:
        print("🔴 Y0 VAKUM: `body` / `grafik` gövdesi bulunamadı — ölçülemedi.")
        return 1

    # Y1 — grafik yalnız `grafik` içinde, `if grafikHazir` dalında.
    if "TradingChart(" in body:
        ihlaller.append("Y1 `body` gövdesi `TradingChart(` kuruyor — WKWebView takılma turuna geri döndü.")
    hazir_dali = govde(grafik, r"\bif\s+grafikHazir\s*")
    if hazir_dali is None or "TradingChart(" not in hazir_dali:
        ihlaller.append("Y1 `TradingChart(` `if grafikHazir {` dalının içinde değil.")
    if tip.count("TradingChart(") != 1:
        ihlaller.append(f"Y1 `TradingChart(` tipte {tip.count('TradingChart(')} kez geçiyor (tek yer olmalı: `grafik`).")

    # Y2 — bayrak false doğar, yalnız sonraki turda true olur, onAppear içinde.
    if not re.search(r"@State\s+private\s+var\s+grafikHazir\s*=\s*false", tip):
        ihlaller.append("Y2 `@State private var grafikHazir = false` yok — bayrak false doğmuyor.")
    yazimlar = re.findall(r"grafikHazir\s*=\s*(true|false)", tip)
    if yazimlar.count("true") != 1:
        ihlaller.append(f"Y2 `grafikHazir = true` {yazimlar.count('true')} kez yazılıyor (tek yer olmalı).")
    kalip = re.compile(r"DispatchQueue\.main\.async\s*\{\s*grafikHazir\s*=\s*true\s*\}")
    if not kalip.search(tip):
        ihlaller.append("Y2 `DispatchQueue.main.async { grafikHazir = true }` kalıbı yok — grafik aynı turda kuruluyor.")
    on_appear = govde(body, r"\.onAppear\s*")
    if on_appear is None or not kalip.search(on_appear):
        ihlaller.append("Y2 kalıp `.onAppear` içinde değil — görünmeyen grafik için WKWebView doğar.")

    # Y3 — yerleşim aynen.
    if not re.search(r"\bgrafik\s*\n?\s*\.frame\(height:\s*normalize\(240\)\)", body):
        ihlaller.append("Y3 `grafik` üstünde `.frame(height: normalize(240))` yok — yer tutucu ile grafik farklı yerleşim.")

    # Y4 — yer tutucu saydam.
    else_dali = govde(grafik, r"\}\s*else\s*")
    if else_dali is None or "Color.clear" not in else_dali:
        ihlaller.append("Y4 `else` dalı `Color.clear` değil — yer tutucu piksel çiziyor.")

    # Y5 — ölçüm betiği dış sınırlı.
    olc = OLC.read_text(encoding="utf-8")
    if "perl -e 'alarm" not in olc or "xctrace record" not in olc:
        ihlaller.append("Y5 `scripts/acilis-olc.sh` `xctrace record`u `perl -e 'alarm` dış sınırıyla koşmuyor.")
    oku = OKU.read_text(encoding="utf-8")
    if "potential-hangs" not in oku or "swift_conformsToProtocol" not in oku:
        ihlaller.append("Y5 `scripts/acilis-trace-oku.py` hangs tablosunu / conformance payını okumuyor.")

    if ihlaller:
        print(f"🔴 AÇILIŞ PERF İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: Release 2009 Time Profiler (sim) — DURUM.md › 2026-10-03 · iOS açılış takılması Ö1.")
        return 1
    cagri = tip.count("TradingChart(")
    yazim = yazimlar.count("true")
    yukseklik = body.count("normalize(240)")
    print(f"✅ AÇILIŞ PERF TEMİZ: `TradingChart(` {cagri}/1 yerde, `if grafikHazir` dalında · "
          f"`grafikHazir = true` {yazim}/1 yazım, onAppear → sonraki tur · "
          f"yer tutucu {yukseklik}/1 × 240 pt saydam · ölçüm betiği alarm'lı · 5 yasa")
    return 0


sys.exit(main())
