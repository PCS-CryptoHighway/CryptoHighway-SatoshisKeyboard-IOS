#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #449: Pro kökü (`CryptoView`) ÖRTÜLÜYKEN tikle yeniden kurulmaz (2026-11-26)

Ölçüm (#448, Release, Time Profiler): Pro sekmesinden çekmece › PİYASA açılınca Pro yığının dibinde kurulu kalıyor,
`MarketViewModel`i `@EnvironmentObject` ile izlediği için Piyasa'nın her tiki görünmeyen Pro'nun gövdesini de
kuruyordu (`CoinValue` metin + yığın düzeni, `TradingChart.updateUIView` → `WebView.evaluateScript`): Charts dışı iş
75–83 ms/s (doğrudan yolda ≤ 50). `onDisappear` yalnız `stop(sahip: "pro")` diyordu; sahip Piyasa iken akış kesilmez.

  K  KURAL (swiftc, macOS; ürün dosyası `ProOrtuluAyna.swift` taklit modellerle derlenir, 8 vaka):
     K1 görünürken modelin her yayını aynadan geçer, değer canlı · K2 `ort()` sonrası modelin yayını aynadan GEÇMEZ ·
     K3 örtülüyken on dört alanın hepsi SON GÖRÜLEN değer · K4 `ac()` tam BİR kez yayınlar, değer canlıya döner, yayın
     yeniden geçer · K5 ikinci `ort()` ilk saklananı ezmez; örtülü değilken `ac()` yayınlamaz · K6 `start` / `stop`
     örtülüyken de modele gider (argümanlar aynen) · K7 uPnL aynası aynı kural (üç alan) · K8 saf kapı
     `SKOrtuluDondurucu`.
  B  BAĞ — `CryptoView.swift`: modelleri `@EnvironmentObject` ile YALNIZ ince kabuk `ProKoku` izler; gövdesi
     `CryptoView(piyasaModeli:pnlModeli:).equatable()`. `CryptoView: View, Equatable`; `marketVM` = `ProPiyasaAynasi`,
     `realTimeVM` = `ProPnlAynasi` (`@StateObject`, `init`te modelden kurulur); eşitlik yalnız iki başvurunun kimliği;
     gövde ham modelden okumaz (`piyasaModeli.` / `pnlModeli.` yok — izlenmeyen modelden okunan değer bayat kalır).
     `stop(sahip: "pro")` diyen `onDisappear` hemen ardından iki aynayı örter; aynı zincirin `onAppear`i ikisini açar.
     Uygulamada `CryptoView(` yalnız `ProKoku` içinde kurulur (kökler `ProKoku()` çağırır).
  R  ROL — `MarketViewModel` / `RealTimeViewModel`i izleyen (`@EnvironmentObject` / `@ObservedObject` /
     `@StateObject`) dosyalar sayılı listedir; her biri için örtülüyken tikle kurulma hükmü aşağıda yazılıdır. Yeni
     izleyici = 🔴 (hükmü yaz: görünürken mi yaşar, örtülünce akışı keser mi, aynadan mı okur). Piyasa (`Market.swift`)
     örtülünce kendi akışını keser: `handleOnDisappear` içinde `marketVM.stop(sahip: "piyasa")`.
  V  VAKUM — kaynak okunamaz / swiftc derlemez / vaka koşmaz = 🔴.

Koşum: python3 tools/numbers/x449_ortulu_pro_guard.py · Mutasyon: `x449_ortulu_pro_mutasyon.py` (SK_X449_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X449_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PRO = UYG / "View/Main/Terminal/CryptoView.swift"
AYNA = UYG / "View/Main/Pro/ProOrtuluAyna.swift"
PIYASA = UYG / "View/Main/Market/Market.swift"
DEVELOPER_DIR = os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")

# R — izleyiciler ve hükümleri (dosya → (model, izleme sayısı, hüküm)).
IZLEYENLER: dict[str, tuple[str, int, str]] = {
    "View/Main/Terminal/CryptoView.swift|MarketViewModel": ("MarketViewModel", 1, "yalnız ince kabuk `ProKoku`; gövde aynadan okur (B)"),
    "View/Main/Terminal/CryptoView.swift|RealTimeViewModel": ("RealTimeViewModel", 1, "yalnız ince kabuk `ProKoku`; gövde aynadan okur (B)"),
    "View/Main/Market/Market.swift|MarketViewModel": ("MarketViewModel", 1, "Piyasa: örtülünce kendi akışını keser (`stop(sahip: \"piyasa\")`) — tik yok"),
    "Components/Market/MarketChartSection.swift|MarketViewModel": ("MarketViewModel", 1, "Piyasa'nın yaprağı: Piyasa ile birlikte örtülür, akış kesilir"),
    "Components/CryptoMarket/CandleStickGraph.swift|MarketViewModel": ("MarketViewModel", 1, "Piyasa'nın yaprağı (grafik)"),
    "Components/CryptoMarket/LeverageLimitMarket.swift|MarketViewModel": ("MarketViewModel", 1, "Piyasa'nın yaprağı (emir alanı)"),
    "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift|MarketViewModel": ("MarketViewModel", 1, "sayfa (sheet): yalnız açıkken yaşar"),
    "View/Main/Pro/ProView.swift|MarketViewModel": ("MarketViewModel", 2, "yalnız `#Preview`da doğar (mühürlü eski yüzey)"),
    "View/Main/CryptoHighway/CryptoMarket.swift|MarketViewModel": ("MarketViewModel", 1, "yalnız `#Preview`da doğar (mühürlü eski yüzey)"),
    "View/Main/Pro/ProSearchView.swift|MarketViewModel": ("MarketViewModel", 1, "uygulamada kurulmuyor (mühürlü eski yüzey)"),
    "View/Main/Pro/SKProListeVitrini.swift|MarketViewModel": ("MarketViewModel", 1, "yalnız vitrin bayrağıyla (ölçüm yüzeyi)"),
    "View/Main/Pro/CoinDetailView.swift|MarketViewModel": ("MarketViewModel", 1, "kendi modeli (`@StateObject`); ortak modelin tikini almaz"),
    "SK/Kabuk/SKUstBar.swift|RealTimeViewModel": ("RealTimeViewModel", 1, "chrome yaprağı (küçük gövde)"),
    "NewComponents/Activity/HeaderView.swift|RealTimeViewModel": ("RealTimeViewModel", 3, "chrome yaprakları (küçük gövde)"),
    "NewComponents/Common/TopNavigatorBar.swift|RealTimeViewModel": ("RealTimeViewModel", 1, "chrome yaprağı (küçük gövde)"),
    "Components/Silkroad/ScoreHeading.swift|RealTimeViewModel": ("RealTimeViewModel", 1, "başlık yaprağı (küçük gövde)"),
    "View/Main/Profile/ProfileSubViews/Wallet.swift|RealTimeViewModel": ("RealTimeViewModel", 1, "Cüzdan: itilen ekran; üstüne itilen ekranla örtülürse equity yayınıyla kurulur — #449 taramasında listelendi, ölçülmedi"),
}

VAKA_ADLARI = {
    "K1": "görünürken modelin yayını aynadan geçmiyor ya da değer canlı değil",
    "K2": "örtülüyken modelin yayını aynadan geçiyor (gövde tikle kurulur)",
    "K3": "örtülüyken okunan değer son görülen değil",
    "K4": "`ac()` tam bir kez yayınlamıyor / değer canlıya dönmüyor / yayın yeniden geçmiyor",
    "K5": "ikinci `ort()` son görüleni eziyor ya da örtülü değilken `ac()` yayınlıyor",
    "K6": "`start` / `stop` modele gitmiyor (örtülüyken ya da argümanlar değişmiş)",
    "K7": "uPnL aynası aynı kurala uymuyor",
    "K8": "saf kapı `SKOrtuluDondurucu` bozuk",
}

TAKLIT = r'''
import Combine
import Foundation

struct Candle: Equatable { let openTime: Double; let close: Double }

@MainActor final class MarketViewModel: ObservableObject {
    @Published var candles: [Candle] = []
    @Published var isLoading = false
    @Published var lastError: String?
    @Published var lastPrice: Double = 0
    @Published var dayChangePct: Double = 0
    @Published var dayChangeBilinen = false
    @Published var dayChangePctBilinen: Double?
    @Published var dayChangeTutarBilinen: Double?
    @Published var day24High: Double = 0
    @Published var day24Low: Double = 0
    @Published var day24Vol: Double = 0
    @Published var fiyatTaze = false
    @Published var akisCanli = false
    @Published var canliTikUygulandi = false
    var cagrilar: [String] = []
    func start(symbol: String = "BTCUSDT", interval: String = "1D", forceRefresh: Bool = false, sahip: String? = nil) {
        cagrilar.append("start \(symbol) \(interval) \(forceRefresh) \(sahip ?? "nil")")
    }
    func stop(sahip: String? = nil) { cagrilar.append("stop \(sahip ?? "nil")") }
}

@MainActor final class RealTimeViewModel: ObservableObject {
    @Published var unrealizedPnl: Decimal = 0
    @Published var unrealizedPnlAn: TimeInterval? = nil
    @Published var unrealizedPnlBilinen = false
}
'''

SINAV = r'''
import Combine
import Foundation

func yaz(_ ad: String, _ d: Bool) { print("\(ad)|\(d)") }

@MainActor func doldur(_ m: MarketViewModel, _ k: Double) {
    m.candles = [Candle(openTime: k, close: k * 2)]; m.isLoading = k.truncatingRemainder(dividingBy: 2) == 1
    m.lastError = "hata \(k)"; m.lastPrice = 100 + k; m.dayChangePct = k / 10; m.dayChangeBilinen = k.truncatingRemainder(dividingBy: 2) == 1
    m.dayChangePctBilinen = k / 10; m.dayChangeTutarBilinen = k * 3; m.day24High = 200 + k; m.day24Low = 50 + k; m.day24Vol = 1000 + k
    m.fiyatTaze = k.truncatingRemainder(dividingBy: 2) == 1; m.akisCanli = k.truncatingRemainder(dividingBy: 2) == 1
    m.canliTikUygulandi = k.truncatingRemainder(dividingBy: 2) == 1
}

@MainActor func ayni(_ a: ProPiyasaAynasi, _ k: Double) -> Bool {
    let tek = k.truncatingRemainder(dividingBy: 2) == 1
    return a.candles == [Candle(openTime: k, close: k * 2)] && a.isLoading == tek && a.lastError == "hata \(k)" && a.lastPrice == 100 + k
        && a.dayChangePct == k / 10 && a.dayChangeBilinen == tek && a.dayChangePctBilinen == k / 10 && a.dayChangeTutarBilinen == k * 3
        && a.day24High == 200 + k && a.day24Low == 50 + k && a.day24Vol == 1000 + k && a.fiyatTaze == tek && a.akisCanli == tek
        && a.canliTikUygulandi == tek
}

@MainActor func sinav() {
    // K1
    let m = MarketViewModel(); let a = ProPiyasaAynasi(m)
    var yayin = 0
    let abone = a.objectWillChange.sink { _ in yayin += 1 }
    doldur(m, 1)
    let k1a = yayin == 14 && ayni(a, 1) && !a.ortulu
    m.lastPrice = 7; let k1b = yayin == 15 && a.lastPrice == 7
    m.lastPrice = 101
    yaz("K1", k1a && k1b)
    // K2 + K3
    let once = yayin
    a.ort()
    let ortAnindaYayin = yayin == once
    doldur(m, 2); m.lastPrice = 9; m.lastError = nil; m.dayChangePctBilinen = nil; m.candles = []
    yaz("K2", ortAnindaYayin && yayin == once && a.ortulu)
    yaz("K3", ayni(a, 1))
    // K6 (örtülüyken)
    a.start(symbol: "ETHUSDT", interval: "1h", forceRefresh: true, sahip: "pro"); a.stop(sahip: "pro"); a.start(); a.stop()
    yaz("K6", m.cagrilar == ["start ETHUSDT 1h true pro", "stop pro", "start BTCUSDT 1D false nil", "stop nil"] && yayin == once)
    // K5a — ikinci ort ilk saklananı ezmez
    a.ort()
    let k5a = ayni(a, 1) && yayin == once
    // K4
    a.ac()
    let k4a = yayin == once + 1 && !a.ortulu && a.lastPrice == 9 && a.lastError == nil && a.dayChangePctBilinen == nil && a.candles.isEmpty && a.day24High == 202
    m.lastPrice = 11
    let k4b = yayin == once + 2 && a.lastPrice == 11
    yaz("K4", k4a && k4b)
    // K5b — örtülü değilken ac yayınlamaz
    let simdi = yayin
    a.ac(); a.ac()
    yaz("K5", k5a && yayin == simdi)
    // K7
    let r = RealTimeViewModel(); let p = ProPnlAynasi(r)
    var py = 0
    let pabone = p.objectWillChange.sink { _ in py += 1 }
    r.unrealizedPnl = 12; r.unrealizedPnlAn = 5; r.unrealizedPnlBilinen = true
    let k7a = py == 3 && p.unrealizedPnl == 12 && p.unrealizedPnlAn == 5 && p.unrealizedPnlBilinen
    p.ort()
    r.unrealizedPnl = -3; r.unrealizedPnlAn = nil; r.unrealizedPnlBilinen = false
    let k7b = py == 3 && p.unrealizedPnl == 12 && p.unrealizedPnlAn == 5 && p.unrealizedPnlBilinen
    p.ac()
    let k7c = py == 4 && p.unrealizedPnl == -3 && p.unrealizedPnlAn == nil && !p.unrealizedPnlBilinen
    yaz("K7", k7a && k7b && k7c)
    // K8
    var k = SKOrtuluDondurucu<Int>()
    var okuma = 0
    func deger(_ v: Int) -> Int { okuma += 1; return v }
    let k8a = k.yayinGecer && k.donuk == nil && k.ac() == false
    k.ort(deger(4)); let k8b = !k.yayinGecer && k.donuk == 4 && okuma == 1
    k.ort(deger(5)); let k8c = k.donuk == 4 && okuma == 1
    let k8d = k.ac() == true && k.yayinGecer && k.donuk == nil && k.ac() == false
    yaz("K8", k8a && k8b && k8c && k8d)
    _ = abone; _ = pabone
}

@main struct Sinav { @MainActor static func main() { sinav() } }
'''


def yorumsuz(t: str) -> str:
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def blok(t: str, bas: str) -> str | None:
    """`bas` ile başlayan satırdan sonraki ilk `{ … }` bloğunun içi (parantez dengeli)."""
    i = t.find(bas)
    if i < 0:
        return None
    ac = t.find("{", i + len(bas) - 1 if bas.endswith("{") else i)
    if ac < 0:
        return None
    d = 0
    for j in range(ac, len(t)):
        if t[j] == "{":
            d += 1
        elif t[j] == "}":
            d -= 1
            if d == 0:
                return t[ac + 1:j]
    return None


IZLEME = re.compile(r"@(?:EnvironmentObject|ObservedObject|StateObject)\b[^\n=]*?\bvar\s+\w+\s*(?::\s*(MarketViewModel|RealTimeViewModel)\b|=\s*(MarketViewModel|RealTimeViewModel)\s*\()")


def main() -> int:
    hata: list[str] = []
    try:
        pro = yorumsuz(PRO.read_text(encoding="utf-8"))
        ayna_ham = AYNA.read_text(encoding="utf-8")
        piyasa = yorumsuz(PIYASA.read_text(encoding="utf-8"))
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1

    # K — ürün dosyası taklit modellerle derlenir
    if not re.search(r"// ORTULU-KAPI:BAS\n.*?struct SKOrtuluDondurucu<Deger> \{.*?// ORTULU-KAPI:SON", ayna_ham, re.S):
        hata.append("V `ProOrtuluAyna.swift` içinde ORTULU-KAPI:BAS…SON bloğu / `SKOrtuluDondurucu` yok")
    else:
        env = dict(os.environ, DEVELOPER_DIR=DEVELOPER_DIR)
        with tempfile.TemporaryDirectory(prefix="x449-") as d:
            (Path(d) / "taklit.swift").write_text(TAKLIT, encoding="utf-8")
            (Path(d) / "sinav.swift").write_text(SINAV, encoding="utf-8")
            try:
                r = subprocess.run(["xcrun", "--sdk", "macosx", "swiftc", "-parse-as-library", str(AYNA), str(Path(d) / "taklit.swift"),
                                    str(Path(d) / "sinav.swift"), "-o", str(Path(d) / "p")],
                                   capture_output=True, text=True, env=env, timeout=600)
                if r.returncode != 0:
                    hata.append("V swiftc derlemedi: " + r.stderr.strip()[-400:])
                else:
                    c = subprocess.run([str(Path(d) / "p")], capture_output=True, text=True, timeout=120)
                    cikti = dict(s.split("|", 1) for s in c.stdout.splitlines() if "|" in s)
                    if c.returncode != 0:
                        hata.append(f"V sınav çöktü (çıkış {c.returncode})")
                    for k, ne in VAKA_ADLARI.items():
                        if cikti.get(k) != "true":
                            hata.append(f"{k} {ne}" + ("" if k in cikti else " — vaka koşmadı"))
            except (OSError, subprocess.TimeoutExpired) as e:
                hata.append(f"V swiftc / sınav koşmadı: {e}")

    # B — bağ
    kabuk = blok(pro, "struct ProKoku: View {")
    govde = blok(pro, "struct CryptoView: View, Equatable {")
    if kabuk is None or govde is None:
        hata.append("B `struct ProKoku: View {` / `struct CryptoView: View, Equatable {` bulunamadı")
    else:
        if "@EnvironmentObject private var piyasaModeli: MarketViewModel" not in kabuk \
                or "@EnvironmentObject private var pnlModeli: RealTimeViewModel" not in kabuk:
            hata.append("B ince kabuk `ProKoku` iki modeli `@EnvironmentObject` ile almıyor")
        if not re.search(r"var body: some View \{\s*CryptoView\(piyasaModeli: piyasaModeli, pnlModeli: pnlModeli\)\s*\.equatable\(\)\s*\}", kabuk):
            hata.append("B `ProKoku.body` = `CryptoView(piyasaModeli: piyasaModeli, pnlModeli: pnlModeli).equatable()` değil (eşitlik kapısı yoksa tik gövdeyi kurar)")
        if IZLEME.search(govde):
            hata.append("B `CryptoView` `MarketViewModel` / `RealTimeViewModel`i doğrudan izliyor (örtülüyken tikle kurulur)")
        if "@StateObject private var marketVM: ProPiyasaAynasi\n" not in govde or "@StateObject private var realTimeVM: ProPnlAynasi\n" not in govde:
            hata.append("B `CryptoView` `marketVM` / `realTimeVM` ayna değil (`@StateObject private var marketVM: ProPiyasaAynasi` · `realTimeVM: ProPnlAynasi`)")
        if "_marketVM = StateObject(wrappedValue: ProPiyasaAynasi(piyasaModeli))" not in govde \
                or "_realTimeVM = StateObject(wrappedValue: ProPnlAynasi(pnlModeli))" not in govde:
            hata.append("B aynalar `init`te verilen modelden kurulmuyor")
        if not re.search(r"nonisolated static func == \(a: CryptoView, b: CryptoView\) -> Bool \{\s*"
                         r"a\.piyasaModeli === b\.piyasaModeli && a\.pnlModeli === b\.pnlModeli\s*\}", govde) or govde.count("static func ==") != 1:
            hata.append("B `CryptoView` eşitliği iki model başvurusunun kimliği değil")
        if re.search(r"(?<![.\w])(?:self\.)?(piyasaModeli|pnlModeli)\s*\.\s*\w", govde.replace("self.piyasaModeli = piyasaModeli", "").replace("self.pnlModeli = pnlModeli", "")):
            hata.append("B `CryptoView` ham modelden okuyor (`piyasaModeli.` / `pnlModeli.`) — izlenmeyen modelin değeri bayat kalır; aynadan oku")
        kapanis = [m.start() for m in re.finditer(r"\.onDisappear \{", govde)]
        ortulen = [blok(govde[i:], ".onDisappear {") or "" for i in kapanis]
        ortulen = [b for b in ortulen if 'marketVM.stop(sahip: "pro")' in b]
        if len(ortulen) != 1 or not re.search(r'marketVM\.stop\(sahip: "pro"\)\s*marketVM\.ort\(\)\s*realTimeVM\.ort\(\)\s*$', ortulen[0]):
            hata.append('B `onDisappear` `marketVM.stop(sahip: "pro")`dan sonra iki aynayı örtmüyor (`marketVM.ort()` · `realTimeVM.ort()`)')
        if govde.count(".ort()") != 2 or govde.count(".ac()") != 2:
            hata.append("B `CryptoView` içinde `.ort()` / `.ac()` ikişer kez değil (örtme ve açma tek çift olmalı)")
        ia = govde.find("router.proSelectedCoin = selectedCoin\n")
        acilis = None
        if ia >= 0:
            bas = govde.rfind(".onAppear {", 0, ia)
            acilis = blok(govde[bas:], ".onAppear {") if bas >= 0 else None
        if acilis is None or not re.search(r"marketVM\.ac\(\)\s*realTimeVM\.ac\(\)", acilis):
            hata.append("B akış zincirinin `onAppear`i aynaları açmıyor (`marketVM.ac()` · `realTimeVM.ac()`) — Pro dönüşte donuk kalır")
        else:
            ib = govde.find('marketVM.stop(sahip: "pro")\n', ia)
            ic = govde.find('.onDisappear {', ia)
            arada = govde[ia:ic] if ic > ia else ""
            if ib < 0 or ic < 0 or ib < ic or arada.count("{") != arada.count("}") - 1:
                hata.append("B açan `onAppear` ile örten `onDisappear` aynı görünüm zincirinde ardışık değil")
    for p in sorted(UYG.rglob("*.swift")):
        if p == PRO:
            continue
        try:
            t = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if re.search(r"\bCryptoView\s*\(", t):
            hata.append(f"B {p.relative_to(UYG)}: `CryptoView(` doğrudan kuruluyor (kök `ProKoku()` olmalı)")
    if len(re.findall(r"\bCryptoView\s*\(", pro)) != 1:
        hata.append("B `CryptoView(` `CryptoView.swift`te tam bir kez (yalnız `ProKoku.body`) kurulmalı")

    # R — rol: izleyici listesi
    bulunan: dict[str, int] = {}
    for p in sorted(UYG.rglob("*.swift")):
        try:
            t = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            hata.append(f"V okunamadı: {p} ({e})")
            continue
        for m in IZLEME.finditer(t):
            anahtar = f"{p.relative_to(UYG).as_posix()}|{m.group(1) or m.group(2)}"
            bulunan[anahtar] = bulunan.get(anahtar, 0) + 1
    for anahtar, n in sorted(bulunan.items()):
        if anahtar not in IZLEYENLER:
            hata.append(f"R yeni izleyici {anahtar.replace('|', ' → ')} ({n}): örtülüyken tikle kurulur mu? Hükmü `IZLEYENLER`e yaz (aynadan okusun / örtülünce akışı kessin)")
        elif IZLEYENLER[anahtar][1] != n:
            hata.append(f"R {anahtar.replace('|', ' → ')}: izleme {n} kez (listede {IZLEYENLER[anahtar][1]}) — hükmü yenile")
    for anahtar in sorted(set(IZLEYENLER) - set(bulunan)):
        hata.append(f"R listede var, kaynakta yok: {anahtar.replace('|', ' → ')} (listeyi güncelle)")
    kapanis = blok(piyasa, "private func handleOnDisappear() {")
    if kapanis is None or 'marketVM.stop(sahip: "piyasa")' not in kapanis:
        hata.append('R Piyasa örtülünce kendi akışını kesmiyor (`handleOnDisappear` içinde `marketVM.stop(sahip: "piyasa")`)')

    if hata:
        print(f"🔴 x449_ortulu_pro_guard: {len(hata)} ihlal")
        for h in hata:
            print(f"   ✕ {h}")
        return 1
    print(f"✅ x449_ortulu_pro_guard: K 8 vaka (swiftc, ürün aynası taklit modellerle) · B bağ (ince kabuk `ProKoku` izler, `CryptoView` aynadan okur, "
          f"örtülünce `ort()` / dönünce `ac()`) · R {len(bulunan)} izleyici hükümlü, Piyasa örtülünce akışını keser")
    return 0


if __name__ == "__main__":
    sys.exit(main())
