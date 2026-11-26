//
//  ProOrtuluAyna.swift
//  CryptoHighway
//
//  #449 — Pro kökü (`CryptoView`) ÖRTÜLÜYKEN tikle yeniden kurulmaz.
//
//  ÖLÇÜM (#448, Release, Time Profiler): Pro sekmesinden çekmece › PİYASA açılınca Pro yığının dibinde kurulu kalır.
//  Pro `MarketViewModel`i `@EnvironmentObject` ile izliyordu; Piyasa aynı modelin sahipliğini alınca (X354) modelin
//  her tiki (`lastPrice`, `candles`) GÖRÜNMEYEN Pro'nun gövdesini de yeniden kuruyordu: `CoinValue` (metin çözme +
//  yığın düzeni) ve `TradingChart.updateUIView` → `WebView.evaluateScript`. Charts dışı iş 75–83 ms/s (doğrudan
//  yolda ≤ 50). `onDisappear` yalnız `stop(sahip: "pro")` diyordu — o da sahip Piyasa olduğu için akışı kesmez.
//
//  ÇÖZÜM: `@EnvironmentObject` aboneliği susturulamaz; bu yüzden Pro gövdesi modeli DOĞRUDAN izlemez. Araya bir ayna
//  girer: görünürken modelin her yayını aynen geçer ve değerler canlı okunur (davranış ve zamanlama eskisiyle aynı);
//  `ort()` (ekran örtüldü) o anki değerleri saklar ve yayını keser — gövde yeniden kurulmaz, başka bir sebeple
//  kurulursa SON GÖRÜLEN değeri okur (yapraklar değişmez, web grafiğine yazı gitmez); `ac()` (ekran geri geldi)
//  saklananı bırakır ve bir kez yayınlar — gövde canlı değerle kurulur. Komutlar (`start` / `stop`) her hâlde modele
//  gider. Aynı desen Pro'nun uPnL kaynağı `RealTimeViewModel` için de geçerli (equity yayını ≤ 10 Hz).
//
//  Nöbet: `tools/numbers/x449_ortulu_pro_guard.py` (bu dosya macOS'ta taklit modellerle derlenip sınanır).
//

import Combine
import Foundation

// ORTULU-KAPI:BAS
/// Saf kapı: örtülüyken son görülen değeri tutar. `donuk == nil` ⇔ ekran görünür (yayın geçer, değer canlı okunur).
struct SKOrtuluDondurucu<Deger> {
    private(set) var donuk: Deger?
    /// Görünürken modelin yayını gövdeye geçer; örtülüyken geçmez.
    var yayinGecer: Bool { donuk == nil }
    /// Ekran örtüldü: o anki değer saklanır. Zaten örtülüyse İLK saklanan kalır (ikinci çağrı son görüleni ezmez —
    /// örtülüyken okunan «şimdiki» değer oyuncunun görmediği değerdir).
    mutating func ort(_ simdiki: @autoclosure () -> Deger) {
        if donuk == nil { donuk = simdiki() }
    }
    /// Ekran geri geldi. `true` = örtülüydü → gövde canlı değerle BİR kez yeniden kurulmalı.
    mutating func ac() -> Bool {
        guard donuk != nil else { return false }
        donuk = nil
        return true
    }
}
// ORTULU-KAPI:SON

/// Modelin yayınını örtülüyken kesen ayna. `Goruntu` = gövdenin okuduğu alanların anlık kopyası.
@MainActor
class SKOrtuluAyna<Model: ObservableObject, Goruntu>: ObservableObject {
    let model: Model
    private var kapi = SKOrtuluDondurucu<Goruntu>()
    private let goruntuAl: (Model) -> Goruntu
    private var abonelik: AnyCancellable?

    init(_ model: Model, goruntuAl: @escaping (Model) -> Goruntu) {
        self.model = model
        self.goruntuAl = goruntuAl
        abonelik = model.objectWillChange.sink { [weak self] _ in
            guard let self, self.kapi.yayinGecer else { return }
            self.objectWillChange.send()
        }
    }

    var ortulu: Bool { !kapi.yayinGecer }

    /// Ekran örtüldü (`onDisappear`).
    func ort() { kapi.ort(goruntuAl(model)) }

    /// Ekran geri geldi (`onAppear`).
    func ac() {
        if kapi.ac() { objectWillChange.send() }
    }

    /// Örtülüyken saklanan, görünürken canlı değer.
    func oku<T>(_ donuk: KeyPath<Goruntu, T>, canli: @autoclosure () -> T) -> T {
        if let d = kapi.donuk { return d[keyPath: donuk] }
        return canli()
    }
}

// MARK: - Piyasa modeli (fiyat + mumlar)

/// Pro gövdesinin `MarketViewModel`den okuduğu alanlar.
struct ProPiyasaGoruntusu {
    let candles: [Candle]
    let isLoading: Bool
    let lastError: String?
    let lastPrice: Double
    let dayChangePct: Double
    let dayChangeBilinen: Bool
    let dayChangePctBilinen: Double?
    let dayChangeTutarBilinen: Double?
    let day24High: Double
    let day24Low: Double
    let day24Vol: Double
    let fiyatTaze: Bool
    let akisCanli: Bool
    let canliTikUygulandi: Bool
}

/// Pro'nun `marketVM`i: adlar `MarketViewModel` ile aynı, gövde metni değişmez.
@MainActor
final class ProPiyasaAynasi: SKOrtuluAyna<MarketViewModel, ProPiyasaGoruntusu> {
    init(_ model: MarketViewModel) {
        super.init(model) { m in
            ProPiyasaGoruntusu(
                candles: m.candles, isLoading: m.isLoading, lastError: m.lastError, lastPrice: m.lastPrice,
                dayChangePct: m.dayChangePct, dayChangeBilinen: m.dayChangeBilinen,
                dayChangePctBilinen: m.dayChangePctBilinen, dayChangeTutarBilinen: m.dayChangeTutarBilinen,
                day24High: m.day24High, day24Low: m.day24Low, day24Vol: m.day24Vol,
                fiyatTaze: m.fiyatTaze, akisCanli: m.akisCanli, canliTikUygulandi: m.canliTikUygulandi)
        }
    }

    var candles: [Candle] { oku(\.candles, canli: model.candles) }
    var isLoading: Bool { oku(\.isLoading, canli: model.isLoading) }
    var lastError: String? { oku(\.lastError, canli: model.lastError) }
    var lastPrice: Double { oku(\.lastPrice, canli: model.lastPrice) }
    var dayChangePct: Double { oku(\.dayChangePct, canli: model.dayChangePct) }
    var dayChangeBilinen: Bool { oku(\.dayChangeBilinen, canli: model.dayChangeBilinen) }
    var dayChangePctBilinen: Double? { oku(\.dayChangePctBilinen, canli: model.dayChangePctBilinen) }
    var dayChangeTutarBilinen: Double? { oku(\.dayChangeTutarBilinen, canli: model.dayChangeTutarBilinen) }
    var day24High: Double { oku(\.day24High, canli: model.day24High) }
    var day24Low: Double { oku(\.day24Low, canli: model.day24Low) }
    var day24Vol: Double { oku(\.day24Vol, canli: model.day24Vol) }
    var fiyatTaze: Bool { oku(\.fiyatTaze, canli: model.fiyatTaze) }
    var akisCanli: Bool { oku(\.akisCanli, canli: model.akisCanli) }
    var canliTikUygulandi: Bool { oku(\.canliTikUygulandi, canli: model.canliTikUygulandi) }

    // Komutlar örtülü / görünür ayırmaz: her zaman modele gider.
    func start(symbol: String = "BTCUSDT", interval: String = "1D", forceRefresh: Bool = false, sahip: String? = nil) {
        model.start(symbol: symbol, interval: interval, forceRefresh: forceRefresh, sahip: sahip)
    }

    func stop(sahip: String? = nil) {
        model.stop(sahip: sahip)
    }
}

// MARK: - uPnL modeli

/// Pro gövdesinin `RealTimeViewModel`den okuduğu alanlar.
struct ProPnlGoruntusu {
    let unrealizedPnl: Decimal
    let unrealizedPnlAn: TimeInterval?
    let unrealizedPnlBilinen: Bool
}

/// Pro'nun `realTimeVM`i: adlar `RealTimeViewModel` ile aynı.
@MainActor
final class ProPnlAynasi: SKOrtuluAyna<RealTimeViewModel, ProPnlGoruntusu> {
    init(_ model: RealTimeViewModel) {
        super.init(model) { m in
            ProPnlGoruntusu(unrealizedPnl: m.unrealizedPnl, unrealizedPnlAn: m.unrealizedPnlAn,
                            unrealizedPnlBilinen: m.unrealizedPnlBilinen)
        }
    }

    var unrealizedPnl: Decimal { oku(\.unrealizedPnl, canli: model.unrealizedPnl) }
    var unrealizedPnlAn: TimeInterval? { oku(\.unrealizedPnlAn, canli: model.unrealizedPnlAn) }
    var unrealizedPnlBilinen: Bool { oku(\.unrealizedPnlBilinen, canli: model.unrealizedPnlBilinen) }
}
