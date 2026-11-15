#!/usr/bin/env python3
"""X310 PİYASA · PROFİL · HESAP · MAĞAZA YERLEŞİMİ (2026-11-15, TF 2017 tur 2) · mutasyon: x310_piyasa_profil_mutasyon.py

Kaynak: `TF-2017-kanit/son-dogrulama-9497a97e/RAPOR-TUR2.md` (G25 · G23 · G24 · G14; G13 kusur değil, kodsuz).

  P1 TEK ÇEKİCİ (G25) — `PriceLineChart` (`CandleStickGraph.swift`) mum ÇEKMEZ: gövdesinde `marketVM.start(` yok.
     Çekmenin tek sahibi `MarketChartSection` (`.task(id:)` → `startFetching()` → `marketVM.start(`). İkisi birden
     çekince `start` mumları boşaltıyor → bölüm çarka dönüyor → grafik sökülüp yeniden doğuyor → yine `start`:
     sunucu günlüğünde saniyede ~20 `/market/chart` + 429, ekranda bitmeyen çark.
  P2 BEYAN ŞERİDİ ZEMİNLİ (G25) — `Market.swift`te beyan kaydırmanın DIŞINDA kalır (`.safeAreaInset(edge: .bottom`,
     dirilişin 4. şartı + GEREK-0159) ve şerit ZEMİN taşır (`.background(Color.rdlDerinlik)`, yapışık sekme başlığıyla
     aynı). Zeminsiz şerit kayan sekmeler ve Kapat düğmeleriyle üst üste biniyordu. Beyan tek, kaydırma içinde değil.
  P3 SKOR BAŞLIĞI PAYI (G23) — `ScoreHeading` dış yığını üstte de altta da `normalizeHeight(8)` pay alır; «● 1» hapı
     ve GOLD / $ kutusu `Header` çizgisine yapışık değil. Bileşen tek: Profil · Piyasa · HighwayStores · MineRift.
  P4 HESAP SATIRLARI KARTLI (G24) — `AccountInfo`te İsim Rengi · Arkadaşını çağır · Yasal Uyarı · Çıkış yap satırlarının
     dördü de aynı kart kalıbında: iç pay `.padding(normalizeWidth(12))`, zemin `rdlGirdi`, dış pay
     `.padding(.horizontal, normalizeWidth(16))`; kartsız `.padding(.vertical, normalizeHeight(8))` satırı yok.
  P5 MAĞAZA SEGMENTİ TEK İŞARET, EFEKT KORUNUR (G14) — `PurchaseScreen.purchaseTabBar` seçili segmenti yalnız hapla
     işaretler (`Capsule()` + `brandCyan.opacity(0.25)`); alt çizgi bindirmesi (`.overlay(alignment: .bottom)`) yok.
     Eksiltme yasak: tek atış bloom HAPIN ışığı olarak yaşar — hapta `tabBloom`a bağlı gölge, `triggerTabBloom()`
     iki yerden (sekme değişimi + `onAppear`), hareket `RDLMotion.honest(RDLMotion.arrive)`, `repeatForever` yok.
  V1 ÖLÇÜLEMEDİ — dosya ya da çapa yoksa (yeşil sayılmaz, çıkış 2).

Kök: `SK_X310_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X310_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
GRAFIK = APP / "Components/CryptoMarket/CandleStickGraph.swift"
BOLUM = APP / "Components/Market/MarketChartSection.swift"
PIYASA = APP / "View/Main/Market/Market.swift"
SKOR = APP / "Components/Silkroad/ScoreHeading.swift"
HESAP = APP / "View/Main/Profile/ProfileSubViews/AccountInfo.swift"
MAGAZA = APP / "View/Main/Purchase/PurchaseScreen.swift"
HESAP_SATIRLARI = [
    ("İsim Rengi", "namecolor.row.title"),
    ("Arkadaşını çağır", "ShareLink("),
    ("Yasal Uyarı", "disclaimerVM.presentDisclaimerAgain()"),
    ("Çıkış yap", "aktifSheet = .accountSwitch"),
]


def yorumsuz(s: str) -> str:
    """Satır yorumlarını atar (dizgi içindeki `//` için kaba ama yeterli: bu dosyalarda URL yok)."""
    return "\n".join(re.sub(r"//.*$", "", l) for l in s.splitlines())


def govde(t: str, imza: str) -> str | None:
    """`imza`dan sonraki ilk `{` ile eşleşen `}` arası; yoksa None."""
    i = t.find(imza)
    if i < 0:
        return None
    j = t.find("{", i)
    if j < 0:
        return None
    derin = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            derin += 1
        elif t[k] == "}":
            derin -= 1
            if derin == 0:
                return t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    if not p.is_file():
        yasa["V1"].append(f"dosya yok: {p.relative_to(KOK)}")
        return ""
    return yorumsuz(p.read_text(encoding="utf-8"))


def main() -> int:
    yasa: dict[str, list[str]] = {"P1": [], "P2": [], "P3": [], "P4": [], "P5": [], "V1": []}

    # P1 — tek çekici
    g = oku(GRAFIK, yasa)
    if g:
        pl = govde(g, "struct PriceLineChart: View")
        if pl is None:
            yasa["V1"].append("`struct PriceLineChart: View` bulunamadı")
        elif "marketVM.start(" in pl or "marketVM.stop(" in pl:
            yasa["P1"].append("`PriceLineChart` mum çekiyor (`marketVM.start/stop`) — çekmenin tek sahibi `MarketChartSection`")
    b = oku(BOLUM, yasa)
    if b:
        if ".task(id:" not in b or "startFetching()" not in b:
            yasa["P1"].append("`MarketChartSection` `.task(id:)` ile `startFetching()` çağırmıyor — çekici kalmadı")
        sf = govde(b, "private func startFetching()")
        if sf is None:
            yasa["V1"].append("`startFetching()` bulunamadı")
        elif "marketVM.start(" not in sf:
            yasa["P1"].append("`startFetching()` `marketVM.start(` çağırmıyor")

    # P2 — beyan şeridi zeminli, kaydırmanın dışında
    m = oku(PIYASA, yasa)
    if m:
        k = m.find(".safeAreaInset(edge: .bottom")
        if k < 0:
            yasa["P2"].append("`Market.swift` beyanı `safeAreaInset(edge: .bottom)` şeridinde değil — kaydırmanın dışında olmalı")
        else:
            sa = govde(m, ".safeAreaInset(edge: .bottom") or ""
            if "TradingDisclaimerFooter()" not in sa:
                yasa["P2"].append("alt şerit beyanı taşımıyor")
            elif ".background(Color.rdlDerinlik)" not in sa:
                yasa["P2"].append("beyan şeridi zeminsiz — kayan içerik metnin altından görünüp üst üste biner")
        ms = govde(m, "private func mainScrollView(")
        if ms is None:
            yasa["V1"].append("`mainScrollView(` bulunamadı")
        elif "TradingDisclaimerFooter()" in ms:
            yasa["P2"].append("beyan kaydırma içinde (GEREK-0159)")
        if m.count("TradingDisclaimerFooter()") != 1:
            yasa["P2"].append(f"`TradingDisclaimerFooter()` {m.count('TradingDisclaimerFooter()')} kez (tek beyan)")

    # P3 — skor başlığı payı
    sh = oku(SKOR, yasa)
    if sh:
        g3 = govde(sh, "var body: some View")
        if g3 is None:
            yasa["V1"].append("`ScoreHeading.body` bulunamadı")
        else:
            for kenar in ("top", "bottom"):
                if f".padding(.{kenar}, normalizeHeight(8))" not in g3:
                    yasa["P3"].append(f"`ScoreHeading` dış yığınında `.padding(.{kenar}, normalizeHeight(8))` yok — kutular çizgiye yapışır")

    # P4 — hesap satırları kartlı
    h = oku(HESAP, yasa)
    if h:
        yerler = []
        for ad, capa in HESAP_SATIRLARI:
            i = h.find(capa)
            if i < 0:
                yasa["V1"].append(f"Hesap satırı çapası yok: {ad} (`{capa}`)")
            yerler.append(i)
        if all(i >= 0 for i in yerler):
            if yerler != sorted(yerler):
                yasa["V1"].append("Hesap satırlarının sırası beklenenden farklı — ölçüm kayar")
            else:
                son = h.find(".listenToLiveEquity", yerler[-1])   # satır kendi `Spacer()`ını taşır; sayfa sonu bu
                sinirlar = yerler[1:] + [son if son > 0 else len(h)]
                for (ad, _), bas, bit in zip(HESAP_SATIRLARI, yerler, sinirlar):
                    parca = h[bas:bit]
                    for isaret in (".padding(normalizeWidth(12))", "Color.rdlGirdi", ".padding(.horizontal, normalizeWidth(16))"):
                        if isaret not in parca:
                            yasa["P4"].append(f"«{ad}» satırında `{isaret}` yok — kart kalıbı dışında")
                    if ".padding(.vertical, normalizeHeight(8))" in parca:
                        yasa["P4"].append(f"«{ad}» satırı kartsız dikey payla (`.padding(.vertical, normalizeHeight(8))`)")

    # P5 — mağaza segmenti tek işaret
    mg = oku(MAGAZA, yasa)
    if mg:
        tb = govde(mg, "private var purchaseTabBar: some View")
        if tb is None:
            yasa["V1"].append("`purchaseTabBar` bulunamadı")
        else:
            if "Capsule()" not in tb or "Color.brandCyan.opacity(0.25)" not in tb:
                yasa["P5"].append("seçili segmentin hapı yok (`Capsule()` + `brandCyan.opacity(0.25)`)")
            if ".overlay(alignment: .bottom)" in tb:
                yasa["P5"].append("seçili segmentte alt çizgi bindirmesi var — hap + çizgi iki işaret")
            if not re.search(r"\.shadow\(color:[^\n]*tabBloom", tb):
                yasa["P5"].append("hapta `tabBloom`a bağlı ışık (gölge) yok — bloom efekti silinmiş")
            if tb.count("triggerTabBloom()") < 2:
                yasa["P5"].append(f"`triggerTabBloom()` {tb.count('triggerTabBloom()')} yerden — sekme değişimi + giriş, iki tetik olmalı")
        if "@State private var tabBloom: CGFloat = 0" not in mg:
            yasa["P5"].append("`tabBloom` sürücüsü yok (durağanda 0 olmalı)")
        tf = govde(mg, "private func triggerTabBloom()")
        if tf is None:
            yasa["P5"].append("`triggerTabBloom()` yok — bloom efekti silinmiş")
        else:
            if "RDLMotion.honest(RDLMotion.arrive)" not in tf or "tabBloom = 1" not in tf:
                yasa["P5"].append("`triggerTabBloom()` tek atış değil (`tabBloom = 1` → `RDLMotion.honest(RDLMotion.arrive)` ile 0)")
            if "repeatForever" in tf:
                yasa["P5"].append("bloom `repeatForever` — tek atış olmalı")

    print("X310 PİYASA · PROFİL · HESAP · MAĞAZA YERLEŞİMİ")
    for k in yasa:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b_ in yasa[k]:
            print(f"      · {b_}")
    if any(yasa[k] for k in yasa if k != "V1"):
        print("🔴 KIRMIZI")
        return 1
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    print("✅ yeşil · tek mum çekici, beyan şeridi zeminli, skor başlığı çizgiden ayrık, hesap satırları kartlı, mağaza segmenti tek işaret, bloom hapta")
    return 0


if __name__ == "__main__":
    sys.exit(main())
