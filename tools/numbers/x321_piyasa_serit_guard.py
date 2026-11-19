#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 · Y2: Piyasa grafiği beyan şeridinin ALTINA girmez (TF 2017 son doğrulama, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/10-piyasa`): CryptoMarket açılışında beyan şeridi grafiğin saat
etiketlerinin (00:41 … 00:49) alt yarısını örtüyordu. Kök: X310 · G25 şeridi `safeAreaInset` + opak zemin yaptı
(doğru — sekmeler / düğmeler artık metnin altından görünmüyor); ama grafik sabit 250 pt ve kaydırma penceresi
(başlık + skor + alt kontroller arasında) ondan kısa → grafiğin dibi açılışta şeridin altında kalıyordu.
Onarım: grafik açılışta pencereye sığan boyu alır (en çok tasarım boyu, en az 180); şerit kendi yerinde.

  S1 SÖZLEŞME (Market) — `MarketChartSection(… yukseklik: piyasaGrafikBoyu)`; `piyasaGrafikBoyu` =
     `min(tasarim, max(normalizeHeight(180), sigan))`, `sigan = piyasaPencereBoyu - piyasaGrafikTepesi - normalizeHeight(6)
     - piyasaSekmeBoyu` (yapışkan sekme başlığı da pencerede). Pencere boyu kaydırmanın kendi çerçevesinden
     (`$0.size.height`; şerit çerçevenin DIŞINDA — 11-16 XCUITest: çerçeve 241→546 pt, şerit 545,6; `safeAreaInsets`
     düşülürse şerit iki kez düşer, grafik asgariye sıkışır) ve klavye açıkken donarak (`guard keyboard.height == 0`)
     okunur; grafik tepesi içerik koordinatında (`.named(Self.icerikAlani)`, `LazyVStack`e bağlı — kaydırınca değişmez);
     sekme boyu başlığın kendisinden.
  S2 SÖZLEŞME (bölüm) — `MarketChartSection` boyu tek yerden: `yukseklik ?? normalizeHeight(250)`; dört hâlin dördü
     (`ChartErrorView` ×2 · bekleme · grafik) `.frame(height: boy)`; sabit 250 çerçevesi kalmadı. Üst pay 6 (S1'in
     düştüğü pay) aynen. Çizim de aynı boyda: `PriceLineChart(… yukseklik: yukseklik)`; `PriceLineChart` iki çerçevesi
     (boş yer tutucu + `Chart`) `cizimBoyu` (`yukseklik ?? normalizeHeight(260)`) — sabit 260 çerçeveden taşıyordu
     (250'de 5 pt alttan şeride; küçülen çerçevede eksen sonraki içeriğin altına).
  O  ÖNKOŞUL — X310 · G25 sürer: beyan `safeAreaInset(edge: .bottom` şeridinde ve `rdlDerinlik` zeminli (onarım
     zemini sökerek yapılmadı); ProView grafiği `yukseklik` vermez (tasarım boyu aynen).
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x321_piyasa_serit_guard.py · Mutasyon: `x321_piyasa_serit_mutasyon.py` (SK_X321P_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X321P_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
PIYASA = APP / "View" / "Main" / "Market" / "Market.swift"
BOLUM = APP / "Components" / "Market" / "MarketChartSection.swift"
PRO = APP / "View" / "Main" / "Pro" / "ProView.swift"
GRAFIK = APP / "Components" / "CryptoMarket" / "CandleStickGraph.swift"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def kod(metin: str) -> str:
    return "\n".join(l for l in metin.splitlines() if not l.strip().startswith("//"))


def main() -> int:
    yasa: dict[str, list[str]] = {"S1": [], "S2": [], "O": [], "V1": []}
    m = kod(oku(PIYASA, yasa))
    b = kod(oku(BOLUM, yasa))
    p = kod(oku(PRO, yasa))
    gr = kod(oku(GRAFIK, yasa))
    if m:
        if not re.search(r"MarketChartSection\(\s*selectedSymbol: vm\.selectedSymbol,\s*selectedTime: vm\.selectedTime,\s*"
                         r"yukseklik: piyasaGrafikBoyu\s*(?:,\s*sahip: \"piyasa\"\s*)?\)", m):   # X358: + Piyasa'nın grafik sahibi
            yasa["S1"].append("Piyasa grafiği `yukseklik: piyasaGrafikBoyu` almıyor (sabit 250 pencereden uzun)")
        if "let sigan = piyasaPencereBoyu - piyasaGrafikTepesi - normalizeHeight(6) - piyasaSekmeBoyu" not in m:
            yasa["S1"].append("`sigan` pencere − grafik tepesi − üst pay − sekme başlığı değil")
        # X365: sekme boyu ve grafik tepesi bir kez yazılır (`guard … == 0`), pencere alt-nokta oynamasında yazılmaz —
        # kaydırılmış içerik kısalınca ölçü eylemleri düzen döngüsü kuruyordu (cihazda ölçüldü).
        if not re.search(r"Section\(header: stickyHeader\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.height \} "
                         r"action: \{ h in\s*guard piyasaSekmeBoyu == 0 else \{ return \}[^\n]*\n\s*piyasaSekmeBoyu = h\s*\}\)", m):
            yasa["S1"].append("yapışkan sekme başlığının boyu ölçülmüyor")
        if "return min(tasarim, max(normalizeHeight(180), sigan))" not in m:
            yasa["S1"].append("grafik boyu [180, tasarım] aralığına sıkıştırılmıyor")
        if "let tasarim = normalizeHeight(250)" not in m or "guard piyasaPencereBoyu > 0 else { return tasarim }" not in m:
            yasa["S1"].append("ölçü yokken tasarım boyu dönmüyor")
        if not re.search(r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.height \} action: \{ h in\s*"
                         r"guard keyboard\.height == 0 else \{ return \}\s*(?:guard abs\(h - piyasaPencereBoyu\) >= 1 else \{ return \}[^\n]*\n)?\s*piyasaPencereBoyu = h", m):
            yasa["S1"].append("pencere boyu kaydırmanın çerçevesinden (şerit bir kez) / klavyede donarak okunmuyor")
        if not re.search(r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.named\(Self\.icerikAlani\)\)\.minY \}"
                         r" action: \{ y in\s*(?:guard piyasaGrafikTepesi == 0 else \{ return \}\s*)?piyasaGrafikTepesi = y", m):
            yasa["S1"].append("grafik tepesi içerik koordinatında okunmuyor")
        if not re.search(r"\n            \}\n            \.coordinateSpace\(\.named\(Self\.icerikAlani\)\)\n"
                         r"(?:            \.frame\(minHeight: piyasaAsgariIcerik > 0 \? piyasaAsgariIcerik : nil, alignment: \.top\)[^\n]*\n)?        \}", m):
            yasa["S1"].append("`icerikAlani` koordinatı kaydırılan `LazyVStack`e bağlı değil (kaydırınca grafik boyu oynar)")
        k = m.find(".safeAreaInset(edge: .bottom")
        if k < 0 or ".background(Color.rdlDerinlik)" not in m[k:k + 300]:
            yasa["O"].append("beyan şeridi `safeAreaInset` + `rdlDerinlik` zemininde değil (X310 · G25)")
    if b:
        if "var yukseklik: CGFloat? = nil" not in b or "private var boy: CGFloat { yukseklik ?? normalizeHeight(250) }" not in b:
            yasa["S2"].append("bölüm boyu `yukseklik ?? normalizeHeight(250)` tek kaynağından değil")
        n = b.count(".frame(height: boy)")
        if n != 4:
            yasa["S2"].append(f"`.frame(height: boy)` {n} hâlde (4 bekleniyor)")
        if ".frame(height: normalizeHeight(250))" in b:
            yasa["S2"].append("sabit 250 çerçevesi kaldı (o hâl pencereye sığmaz)")
        if not re.search(r"PriceLineChart\(\s*symbol: [^\n]*,\s*interval: selectedTime,\s*yukseklik: yukseklik\s*\)", b):
            yasa["S2"].append("`PriceLineChart` bölümün boyunu almıyor (çizim çerçeveden taşar)")
        if ".padding(.top, normalizeHeight(6))" not in b:
            yasa["S2"].append("bölümün üst payı 6 değil (S1'in düştüğü pay)")
    if gr:
        if "private var cizimBoyu: CGFloat { yukseklik ?? normalizeHeight(260) }" not in gr:
            yasa["S2"].append("`PriceLineChart` çizim boyu `yukseklik ?? normalizeHeight(260)` değil")
        n2 = gr.count("height: cizimBoyu")
        if n2 != 2 or "normalizeHeight(260))" in gr:
            yasa["S2"].append(f"`PriceLineChart` çerçevelerinden {n2}/2'si `cizimBoyu`; sabit 260 çerçeve kaldıysa taşar")
    if p and re.search(r"MarketChartSection\([^)]*yukseklik", p):
        yasa["O"].append("ProView grafiği `yukseklik` veriyor (tasarım boyu değişti)")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x321_piyasa_serit:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    okunan = sum(1 for x in (m, b, p, gr) if x)
    print(f"✅ x321_piyasa_serit: S1 Piyasa grafiği + sekme başlığı pencereye sığar (şerit bir kez, klavyede donar, içerik koordinatı) · "
          f"S2 bölüm boyu tek kaynak, {b.count('.frame(height: boy)')}/4 hâl, çizim {gr.count('height: cizimBoyu')}/2 · O şerit zeminli + ProView tasarım boyu · "
          f"{okunan} dosya okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
