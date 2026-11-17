#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X332: Piyasa (CryptoMarket) ekranının açılışı tek turda kurulmaz (TF 2017 · doğrulama 79c36e7e, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-HIZ.md` + iz dökümü `TF-2017-kanit/x332-hiz/OLCUM.md`, Debug sim
SK-ork-2017, xctrace Time Profiler + Hangs, a11y sorgusu yok): Piyasa'nın süreçteki ilk açılışı 4/4 koşuda 315–396 ms
Microhang; ana thread o aralığın %92–100'ünde koşuyor. Aralığın içinde (3 iz, aynı sıra):
  · itme + Piyasa ağacının kuruluşu (başlık · skor · emir kontrolleri · liste) ≈ 85–110 ms;
  · grafik bölümü ÖNCEKİ ekranın (Pro) ortak `MarketViewModel`de kalan mumlarıyla bir Swift Charts grafiği kuruyor
    (67–70 ms, 3/3), bölümün kendi `.task`ı aynı turda `start` → `candles = []` ile o grafiği söküyor (boşa iş);
  · `onAppear` yayınları + işlem akıtma ≈ 25–30 ms · CA commit + UIKit geçiş yerleşimi ≈ 50–60 ms.
Onarım X256 (`CryptoView`) · X277 (`Settings`) emsali: içerik kademeli kurulur, kademeler arasında ana thread GERÇEKTEN
boşa düşer; mumlar grafik bölümü kurulmadan devredilir (bölüm bekleme hâlinde doğar, grafik bir kez kurulur).

  K  KADEME — `Market`: `@State private var kademe = 0` · `private static let sonKademe = 3` · `kademeIlerlet()` atlamayı
     `SKBosta.calistir {` ile yapar (`DispatchQueue.main.async` değil), `guard kademe < Self.sonKademe` ile durur; sayaç
     YALNIZ orada artar; kuruluş `handleOnAppear` içinde `kademeBasladi` ile bir kez başlar. `body` içinde tam bir
     `if kademe >= 1 {` bloğu (yalnız `ScoreHeading()`), tam bir `if kademe >= 2 {` bloğu (kaydırma `ScrollViewReader` →
     `mainScrollView` · beyan `TradingDisclaimerFooter()` · `MarketBottomControls(`), onun `else` dalı yalnız yer tutucu
     (`Color.clear.frame(maxHeight: .infinity)`: başlık + skor tepede kalır); tam iki `if kademe >= 3 {` bloğu: `body`de
     vuruş katmanı (`MarketAttackOverlay(`), `mainScrollView` içinde defter (`listContent`). Kademe 0 (blokların dışı):
     `DoctrineAtmosphere(` · `Header(`; skor / kaydırma / emir kontrolleri / vuruş katmanı taşımaz. `mainScrollView(`
     yalnız kademe 2 bloğundan çağrılır. `body` ve `mainScrollView` içinde başka biçimde kademe koşulu yok.
  D  DEVİR — `kademeIlerlet` grafik bölümünün kademesini açmadan HEMEN ÖNCE, aynı işlemde mumları devreder
     (`if kademe == 1, hasAppeared { marketVM.grafigiDevret() }` → `kademe += 1`: grafik bölümü 2. kademede). `MarketViewModel.grafigiDevret()`:
     önceki isteğin yanıtını düşürür (`grafikIstekNo += 1`), yükleniyor + hatasız + mumsuz hâle geçer; istek ATMAZ
     (`getChart` / `start(` / `loadTickerStats` yok — isteği bölümün `.task`ı atar), sembol / aralık yazmaz.
     `MarketChartSection` isteği hâlâ kendi `.task`ında atar (`startFetching()`).
  V  İLK VERİ — ekran görününce atılan istekler (`positionsVM.refreshPositions(targetStatus: "OPEN", mode: "MARKET")`
     boşsa · `favoritesVM.refreshFavorites()`) tek yerde: `ilkVeriyiIste()`. İlk açılışta SON kademeyle atılır
     (`kademeIlerlet`: `if kademe == Self.sonKademe, hasAppeared { ilkVeriyiIste() }`), sonraki görünüşlerde hemen
     (`handleOnAppear`: `hasAppeared = true` ardından `if kademe >= Self.sonKademe { ilkVeriyiIste() }`). Ölçüm
     (`sonra/` c2 · c3): istekler itme turundayken yayınları kabuğu ve alttaki ekranları yeniden hesaplatıyor, itme turu
     207–234 ms sürüyordu. İstek DÜŞMEZ: 0,5 sn sonraki kapalı pozisyon + emir istekleri `handleOnAppear`da aynen.
  H  HAZIR SİNYALİ — `handleOnAppear` ilk satırda `router.dismissNavLoading()` çağırır (`hasAppeared` kapısından önce):
     öteki itilen ekranların `.pageTitle` ile verdiği sinyal (`PageTitleModifier`). Yoksa 120 ms'lik perde süresi kuruluş
     turu bitince dolmuş olur; yükleme perdesi (`ReaderLoadingView` + `MatrixRainView`) aynı kesintisiz aralıkta kurulur
     (izde ≈ 100–130 ms) ve hazır ekranı 450 ms örter. Yönlendiricinin sözleşmesi yerinde (`dismissNavLoading` perde
     süresini iptal eder).
  E  EKSİLTME YOK — ekranın bütün parçaları yerinde (birer kez): başlık · skor · aralık çipleri · coin seçici · grafik
     bölümü · beyan şeridi · emir kontrolleri · vuruş katmanı · üç liste · sekme seçici · zaman makinesi; 3 kapatma
     düğmesi; 7 `.sheet(`. Kademe bir parça düşürerek "hızlanamaz".
  B  BOŞA DÜŞME — `SKBosta`: run loop `beforeWaiting` / `afterWaiting` gözcüsü, uyku ≥ `enAzUyku` (5 ms), en geç `enGec`,
     iş tam bir kez (X256 · X277 ile ortak yardımcı; Piyasa'nın kademesi de ona dayanır).
  İ  İSKELE — ölçüm iskelesi (`-sk_x332`) hiçbir Swift dosyasında yok.
  V1 VAKUM — kaynaklar okunur, gövdeler bulunur; okunamayan / bulunamayan = 🔴.

Koşum: python3 tools/numbers/x332_piyasa_acilis_guard.py · Mutasyon: `x332_piyasa_acilis_mutasyon.py` (SK_X332_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X332_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PIYASA = UYG / "View" / "Main" / "Market" / "Market.swift"
KAPAT_TUSLARI = UYG / "View" / "Main" / "Market" / "PiyasaKapatTuslari.swift"
VM = UYG / "ViewModel" / "MarketViewModel.swift"
BOLUM = UYG / "Components" / "Market" / "MarketChartSection.swift"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
BOSTA = UYG / "Components" / "Common" / "SKBosta.swift"
SAYAC: dict[str, int] = {"swift": 0, "parca": 0, "sheet": 0}

BEKLENEN = {   # E · bütün dosyada (yorumsuz) geçiş sayısı
    "DoctrineAtmosphere(": 1, "Header(pageName:": 1, "ScoreHeading()": 1, "TimeButtons(": 1,
    "FavoritesCoinsAndSearch(": 1, "MarketChartSection(": 1, "TradingDisclaimerFooter()": 1,
    "MarketBottomControls(": 1, "MarketAttackOverlay(": 1, "PositionsList(mode:": 1, "OrdersList(mode:": 1,
    "TradesList(mode:": 1, "UnderlineSegmentedPicker(": 1, "TimeMachineAnimation {": 1,
    "closeButton(direction: .short": 1, "closeButton(direction: .long": 1, "closeButton(direction: nil": 1, ".sheet(": 7,
}
K2_ICERIK = ("ScrollViewReader { proxy in", "mainScrollView(proxy: proxy)", "TradingDisclaimerFooter()", "MarketBottomControls(")
AGIR = ("ScoreHeading()", "ScrollViewReader", "mainScrollView(", "TradingDisclaimerFooter()", "MarketBottomControls(", "MarketAttackOverlay(",
        "MarketChartSection(", "TimeButtons(", "FavoritesCoinsAndSearch(", "listContent")


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p} ({e})")
        return ""


def kodsuz(t: str) -> str:
    """Yorum satırları düşer (`//`), kod kalır."""
    return "\n".join(l for l in t.splitlines() if not l.strip().startswith("//"))


def blok_araligi(t: str, bas: int) -> tuple[int, int]:
    """`bas` konumundan sonraki ilk `{`'den eşleşen `}`'e: (gövde başı, gövde sonu). Dize ve satır sonu yorumu sayılmaz."""
    i = t.index("{", bas)
    derinlik, k, n = 0, i, len(t)
    while k < n:
        c = t[k]
        if c == '"':
            k += 1
            while k < n and t[k] != '"':
                k += 2 if t[k] == "\\" else 1
        elif c == "/" and t[k:k + 2] == "//":
            while k < n and t[k] != "\n":
                k += 1
        elif c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return i + 1, k
        k += 1
    return i + 1, n


def yorumsuz(g: str) -> str:
    """Satır sonu yorumları (`… {   // X332 kademe 2 — …`) düşer; blok gövdesi yalnız kodla karşılaştırılır."""
    return "\n".join(l.split("//", 1)[0] for l in g.splitlines())


def bloklar(t: str, baslik: str) -> list[tuple[int, int]]:
    return [blok_araligi(t, m.start()) for m in re.finditer(re.escape(baslik), t)]


def govde(t: str, baslik: str, yasa: dict[str, list[str]], ad: str) -> str:
    b = bloklar(t, baslik)
    if len(b) != 1:
        yasa["V1"].append(f"{ad} gövdesi bulunamadı (`{baslik}` {len(b)} kez)")
        return ""
    return t[b[0][0]:b[0][1]]


def kademe(yasa: dict[str, list[str]], piyasa: str) -> None:
    if not piyasa:
        return
    t = kodsuz(piyasa)
    for parca, ad in (("@State private var kademe = 0", "`kademe` sayacı"),
                      ("@State private var kademeBasladi = false", "`kademeBasladi` bayrağı"),
                      ("private static let sonKademe = 3", "`sonKademe = 3`")):
        if parca not in t:
            yasa["K"].append(f"Market {ad} yok (`{parca}`)")
    g = govde(t, "private func kademeIlerlet()", yasa, "Market `kademeIlerlet`")
    if g:
        if "SKBosta.calistir {" not in g:
            yasa["K"].append("Market `kademeIlerlet` atlamayı `SKBosta.calistir {` ile yapmıyor (turlar ardışık koşar)")
        if "DispatchQueue.main.async" in g or "Task {" in g or "Task.sleep" in g:
            yasa["K"].append("Market `kademeIlerlet` içinde uyku beklemeyen atlama (`DispatchQueue.main.async` / `Task`)")
        if "guard kademe < Self.sonKademe else { return }" not in g:
            yasa["K"].append("Market `kademeIlerlet` son kademede durmuyor (`guard kademe < Self.sonKademe else { return }`)")
        gy = yorumsuz(g)
        if not re.search(r"kademe \+= 1\s*(?:if [^\n]*\n\s*)?kademeIlerlet\(\)\s*\}", gy):
            yasa["K"].append("Market `kademeIlerlet` gövdesi `kademe += 1` + `kademeIlerlet()` ile bitmiyor")
        if not re.search(r"SKBosta\.calistir \{\s*if kademe == 1, hasAppeared \{ marketVM\.grafigiDevret\(\) \}\s*kademe \+= 1", gy):
            yasa["D"].append("Market mumları grafik bölümünün kademesinden (2) hemen önce, aynı işlemde devretmiyor "
                             "(`if kademe == 1, hasAppeared { marketVM.grafigiDevret() }` → `kademe += 1`)")
        if not re.search(r"kademe \+= 1\s*if kademe == Self\.sonKademe, hasAppeared \{ ilkVeriyiIste\(\) \}\s*kademeIlerlet\(\)", gy):
            yasa["V"].append("Market ilk açılışın isteklerini son kademeyle atmıyor "
                             "(`kademe += 1` → `if kademe == Self.sonKademe, hasAppeared { ilkVeriyiIste() }`)")
    n_artis = len(re.findall(r"\bkademe\s*\+=", t))
    n_atama = len(re.findall(r"\bkademe\s*=[^=]", t))   # yalnız `@State private var kademe = 0`
    if n_artis != 1 or n_atama != 1:
        yasa["K"].append(f"Market `kademe` {n_artis} yerde artıyor, {n_atama} yerde atanıyor (1 artış · yalnız ilk değer)")
    if t.count("marketVM.grafigiDevret()") != 1:
        yasa["D"].append(f"Market `marketVM.grafigiDevret()` {t.count('marketVM.grafigiDevret()')} kez (1 olmalı: yalnız kademe atlamasında)")
    ac = govde(t, "private func handleOnAppear()", yasa, "Market `handleOnAppear`")
    if ac:
        basla = "if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }"
        kapi = ac.find("guard !hasAppeared else { return }")
        if ac.count(basla) != 1 or t.count(basla) != 1 or t.count("kademeIlerlet()") != 3 or kapi < 0 or ac.find(basla) > kapi:
            yasa["K"].append(f"Market kademeli kuruluş `handleOnAppear`da bir kez başlamıyor (`{basla}` {t.count(basla)} kez · "
                             f"`kademeIlerlet()` {t.count('kademeIlerlet()')} kez; 1 ve 3 olmalı, `hasAppeared` kapısından önce)")
        sinyal = ac.find("router.dismissNavLoading()")
        if sinyal < 0 or kapi < 0 or sinyal > kapi or t.count("router.dismissNavLoading()") != 1:
            yasa["H"].append("Market `handleOnAppear` hazır sinyali vermiyor (`router.dismissNavLoading()` bir kez, `hasAppeared` "
                             "kapısından önce) — perde hazır ekranın üstüne açılır")
        acy = yorumsuz(ac)
        if not re.search(r"hasAppeared = true\s*if kademe >= Self\.sonKademe \{ ilkVeriyiIste\(\) \}", acy):
            yasa["V"].append("Market `handleOnAppear` sonraki görünüşlerde istekleri hemen atmıyor "
                             "(`hasAppeared = true` → `if kademe >= Self.sonKademe { ilkVeriyiIste() }`)")
        if 'targetStatus: "OPEN"' in acy or "favoritesVM.refreshFavorites()" in acy:
            yasa["V"].append("Market `handleOnAppear` açık pozisyon / favori isteğini doğrudan atıyor (itme turunda yayın)")
        if 'targetStatus: "CLOSED"' not in acy or 'targetStatus: "PENDING"' not in acy or "Task.sleep(nanoseconds: 500_000_000)" not in acy:
            yasa["V"].append("Market `handleOnAppear` 0,5 sn sonraki kapalı pozisyon + emir isteklerini taşımıyor (istek düştü)")
    iv = govde(t, "private func ilkVeriyiIste()", yasa, "Market `ilkVeriyiIste`")
    if iv:
        if not re.search(r'if positionsVM\.openPositions\.isEmpty \{\s*positionsVM\.refreshPositions\(targetStatus: "OPEN", mode: "MARKET"\)\s*\}'
                         r"\s*favoritesVM\.refreshFavorites\(\)", yorumsuz(iv)):
            yasa["V"].append("Market `ilkVeriyiIste` açık pozisyon (boşsa) + favori isteğini taşımıyor")
    if t.count("ilkVeriyiIste()") != 3:
        yasa["V"].append(f"Market `ilkVeriyiIste()` {t.count('ilkVeriyiIste()')} kez (tanım + kademe + dönüş = 3 olmalı)")
    if not re.search(r"\.onAppear\(perform: handleOnAppear\)", t):
        yasa["K"].append("Market `.onAppear(perform: handleOnAppear)` yok (kademe hiç başlamaz)")
    b = govde(t, "var body: some View", yasa, "Market `body`")
    kay = govde(t, "private func mainScrollView(proxy: ScrollViewProxy) -> some View", yasa, "Market `mainScrollView`")
    if not b or not kay:
        return
    kosullar = re.findall(r"if\s+kademe\b[^{\n]*\{", b + kay)
    if sorted(kosullar) != ["if kademe >= 1 {", "if kademe >= 2 {", "if kademe >= 3 {", "if kademe >= 3 {"] \
            or re.search(r"if\s+(?:true|false)\s*\{\s*//\s*X332", piyasa):
        yasa["K"].append(f"Market `body` / `mainScrollView` kademe koşulları `>= 1` · `>= 2` · `>= 3` ×2 değil ({', '.join(kosullar) or 'yok'})")
        return
    b1, b2, b3 = bloklar(b, "if kademe >= 1 {"), bloklar(b, "if kademe >= 2 {"), bloklar(b, "if kademe >= 3 {")
    k3 = bloklar(kay, "if kademe >= 3 {")
    if len(b1) != 1 or len(b2) != 1 or len(b3) != 1 or len(k3) != 1:
        yasa["K"].append(f"Market kademe blokları yerinde değil (`body`: 1→{len(b1)} · 2→{len(b2)} · 3→{len(b3)}; `mainScrollView`: 3→{len(k3)})")
        return
    if not (b1[0][1] < b2[0][0] < b2[0][1] < b3[0][0]):
        yasa["K"].append("Market `body` kademe blokları sırayla ve ayrı değil (1 · 2 · 3; iç içe ya da ters sıra)")
        return
    if yorumsuz(b[b1[0][0]:b1[0][1]]).strip() != "ScoreHeading()":
        yasa["K"].append("Market kademe 1 bloğu yalnız `ScoreHeading()` değil")
    g2 = b[b2[0][0]:b2[0][1]]
    for p in K2_ICERIK:
        if p not in g2:
            yasa["K"].append(f"Market kademe 2 bloğu `{p}` taşımıyor")
    kalan = b[b2[0][1] + 1:]
    m = re.match(r"\s*else \{", kalan)
    if not m:
        yasa["K"].append("Market kademe 2 bloğunun `else` yer tutucusu yok (kademe 0–1'de başlık + skor ekranın ortasına düşer)")
        else_son = b2[0][1]
    else:
        e0, e1 = blok_araligi(kalan, 0)
        if yorumsuz(kalan[e0:e1]).strip() != "Color.clear.frame(maxHeight: .infinity)":
            yasa["K"].append("Market kademe 0–1 yer tutucusu `Color.clear.frame(maxHeight: .infinity)` değil (içerik taşıyor ya da boy vermiyor)")
        else_son = b2[0][1] + 1 + e1
    if "MarketAttackOverlay(" not in b[b3[0][0]:b3[0][1]]:
        yasa["K"].append("Market vuruş katmanı (`MarketAttackOverlay(`) kademe 3 bloğunda değil")
    gk3 = yorumsuz(kay[k3[0][0]:k3[0][1]])
    if not re.fullmatch(r"\s*listContent\s*Spacer\(\)\s*", gk3):
        yasa["K"].append("Market defter (`listContent` + `Spacer()`) `mainScrollView`daki kademe 3 bloğunun tamamı değil")
    if "listContent" in kay[:k3[0][0]] + kay[k3[0][1]:]:
        yasa["K"].append("Market `listContent` kademe 3 bloğunun dışında da çağrılıyor (defter erken kurulur)")
    if "Section(header: stickyHeader" not in kay[:k3[0][0]]:
        yasa["K"].append("Market sekme başlığı (`Section(header: stickyHeader`) kademe 3 bloğunu sarmıyor")
    disari = b[:b1[0][0]] + b[b1[0][1]:b2[0][0]] + b[else_son:b3[0][0]] + b[b3[0][1]:]
    for p in AGIR:
        if p in disari:
            yasa["K"].append(f"Market kademe 0 (blokların dışı) `{p}` taşıyor — içerik ilk turda kurulur")
    for p in ("DoctrineAtmosphere(", "Header(pageName:"):
        if p not in disari:
            yasa["K"].append(f"Market `{p}` kademe 0'da değil (zemin + başlık ilk turda gelmeli)")
    if t.count("mainScrollView(") != 2:
        yasa["K"].append(f"Market `mainScrollView(` {t.count('mainScrollView(')} kez (tanım + kademe 2'deki tek çağrı = 2 olmalı)")
    if "MarketChartSection(" not in kay:
        yasa["D"].append("Market grafik bölümü `mainScrollView` içinde değil (devirden önce kurulabilir)")


def devir(yasa: dict[str, list[str]], vm: str, bolum: str) -> None:
    if vm:
        t = kodsuz(vm)
        g = govde(t, "func grafigiDevret()", yasa, "MarketViewModel `grafigiDevret`")
        if g:
            for parca, ad in (("grafikIstekNo += 1", "önceki isteğin yanıtını düşürmüyor"),
                              ("if !isLoading { isLoading = true }", "yükleniyor hâline geçmiyor (bölüm «veri yok» hatasıyla doğar)"),
                              ("if lastError != nil { lastError = nil }", "eski hatayı silmiyor (bölüm hata hâliyle doğar)"),
                              ("if !candles.isEmpty { candles = [] }", "mumları bırakmıyor (bölüm önceki ekranın mumlarıyla grafik kurar)"),
                              ("if canliTikUygulandi { canliTikUygulandi = false }", "canlı tik bayrağını sıfırlamıyor (X272)")):
                if parca not in g:
                    yasa["D"].append(f"MarketViewModel `grafigiDevret` {ad} (`{parca}`)")
            for yasak in ("getChart", "start(", "loadTickerStats", "getTickers", "self.symbol =", "self.interval =", "symbol =", "interval ="):
                if yasak in g:
                    yasa["D"].append(f"MarketViewModel `grafigiDevret` `{yasak}` taşıyor (devir istek atmaz, seçim yazmaz)")
        s = govde(t, "func start(", yasa, "MarketViewModel `start`")
        if s and "self.candles = []" not in s:
            yasa["D"].append("MarketViewModel `start` mumları silmiyor (devrin dayandığı davranış değişti: nöbeti yeniden kur)")
    if bolum:
        t = kodsuz(bolum)
        if not re.search(r"\.task\(id: [^\n]*\) \{\s*startFetching\(\)\s*\}", t) or "marketVM.start(" not in t:
            yasa["D"].append("MarketChartSection isteği kendi `.task`ında atmıyor (devirden sonra grafiği dolduracak kimse yok)")


def hazir(yasa: dict[str, list[str]], router: str) -> None:
    if not router:
        return
    t = kodsuz(router)
    g = govde(t, "func dismissNavLoading()", yasa, "MainFlowRouter `dismissNavLoading`")
    if g and ("curtainArmedSession = nil" not in g or "isLoadingDestination = false" not in g):
        yasa["H"].append("MainFlowRouter `dismissNavLoading` perde süresini iptal etmiyor / açık perdeyi kapatmıyor (sözleşme değişti)")


def eksiltme(yasa: dict[str, list[str]], piyasa: str) -> None:
    if not piyasa:
        return
    t = kodsuz(piyasa)
    # X403 (Onay 294 3.b + Onay 295): üç kapatma tuşu + onay sayfası kendi tipinde (`PiyasaKapatTuslari`, tek
    # yuva — sheet_zinciri); Market onu bir kez çizer, tuşlar orada birer kez.
    try:
        tuslar = kodsuz(KAPAT_TUSLARI.read_text(encoding="utf-8"))
    except OSError:
        tuslar = ""
        yasa["V1"].append("PiyasaKapatTuslari.swift okunamadı")
    if t.count("PiyasaKapatTuslari {") != 1:
        yasa["E"].append(f"Market `PiyasaKapatTuslari {{` {t.count('PiyasaKapatTuslari {')} kez (1 olmalı)")
    for p, n in BEKLENEN.items():
        k = (t + tuslar).count(p) if p.startswith("closeButton") else t.count(p)
        if k != n:
            yasa["E"].append(f"Market `{p}` {k} kez ({n} olmalı)")
    SAYAC["parca"] = sum(1 for p in BEKLENEN if not p.startswith(("closeButton", ".sheet")))
    SAYAC["sheet"] = t.count(".sheet(")


def bosta(yasa: dict[str, list[str]], kaynak: str) -> None:
    if not kaynak:
        return
    b = kodsuz(kaynak)
    for parca, ad in (("CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.afterWaiting.rawValue", "run loop gözcüsü"),
                      ("} else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {", "uyku eşiği"),
                      ("static let enAzUyku: CFTimeInterval = 0.005", "`enAzUyku` 5 ms"),
                      ("DispatchQueue.main.asyncAfter(deadline: .now() + enGec) { kos() }", "en geç koşu"),
                      ("guard !kutu.bitti else { return }", "tek koşu")):
        if parca not in b:
            yasa["B"].append(f"SKBosta: {ad} yok (`{parca[:60]}`)")


def iskele(yasa: dict[str, list[str]]) -> None:
    for p in UYG.rglob("*.swift"):
        SAYAC["swift"] += 1
        if "-sk_x332" in p.read_text(encoding="utf-8", errors="ignore"):
            yasa["İ"].append(f"{p.relative_to(UYG)}: ölçüm iskelesi `-sk_x332` repoda")
    if SAYAC["swift"] < 500:
        yasa["V1"].append(f"yalnız {SAYAC['swift']} Swift dosyası tarandı (≥ 500 beklenir) — tarama daralmış")


def main() -> int:
    yasa: dict[str, list[str]] = {"K": [], "D": [], "V": [], "H": [], "E": [], "B": [], "İ": [], "V1": []}
    piyasa = oku(PIYASA, yasa)
    kademe(yasa, piyasa)
    devir(yasa, oku(VM, yasa), oku(BOLUM, yasa))
    hazir(yasa, oku(ROUTER, yasa))
    eksiltme(yasa, piyasa)
    bosta(yasa, oku(BOSTA, yasa))
    iskele(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x332_piyasa_acilis:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x332_piyasa_acilis: K Piyasa içeriği kademeli (kademe 0→3, atlama SKBosta: gerçek uyku; 0 zemin + başlık · 1 skor · "
          f"2 kaydırma + beyan + emir kontrolleri · 3 defter + vuruş katmanı) · D mumlar grafik kademesiyle aynı işlemde devredilir "
          f"(istek atmaz; bölüm kendi `.task`ında ister) · V ilk açılışın istekleri son kademeyle (dönüşte hemen; düşen istek yok) · H hazır sinyali (`dismissNavLoading`, perde hazır ekranı örtmez) · "
          f"E eksiltme yok ({SAYAC['parca']} parça birer kez · 3 kapatma düğmesi · {SAYAC['sheet']} sheet) · B SKBosta uyku gözcüsü · "
          f"İ ölçüm iskelesi repoda yok ({SAYAC['swift']} Swift dosyası tarandı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
