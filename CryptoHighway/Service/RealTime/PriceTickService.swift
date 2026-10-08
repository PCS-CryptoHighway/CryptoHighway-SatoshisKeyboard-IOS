//
//  PriceTickService.swift
//  CryptoHighway
//
//  Fiyat akışı sigorta — backend WS market:price_update artık saliesine
//  yayınlanıyor (binance.service.ts → Redis Pub/Sub → wssOnline.ts fanout).
//  Bu service WS sessiz kaldığında devreye giren battery-friendly fallback.
//
//  Dumb client mantığı: client backend'e bağlanır, backend canlı fiyat
//  push eder. PriceStore.shared.tickers tek source-of-truth.
//
//  Şarj-friendly: polling AÇIK iken iki bağımsız neden var (OR logic):
//   • Pro tab visible (chart canlı olmak için)
//   • Open position var (PnL canlı recompute için)
//  İkisi de false ise polling KAPALI — sıfır CPU/network/battery.
//
//  Cadence: 5sn fallback. WS canlı çalıştığı için polling sadece güvenlik
//  ağı; saliesine fiyat zaten WS push'tan geliyor.
//

import Combine
import Foundation

@MainActor
final class PriceTickService {
    static let shared = PriceTickService()

    /// Polling cadence in seconds. WS canlı push olduğu için bu sadece
    /// fallback — 5sn'de bir REST tickers fetch (battery dostu, network
    /// minimum). WS sessiz kaldığında bile chart/PnL bayatlamaz.
    private let interval: TimeInterval = 5.0

    /// Aktif polling timer cancellable. nil iken polling kapalı (battery saving).
    private var pollCancellable: AnyCancellable?

    /// Driver state — bu ikisinden **HERHANGİ BİRİ** true iken polling açık
    /// (kod `||`, aşağıdaki `reconcile()`).
    ///
    /// ⚠ 2026-08-24 — bu satır "bu üçü AND iken" diyordu ve **hem sayı hem
    /// operatör yanlıştı** (iki alan var, ve bağlaç OR). Kod DOĞRU: açık
    /// pozisyonu olan oyuncunun uPNL'si Pro sekmesinde olmasa da güncel
    /// kalmalı — hemen altındaki kendi cümlesi ("ikisi de false ise sıfır
    /// polling") zaten OR mantığını anlatıyor. Yani kusur koddaydı değil
    /// YORUMDAYDI; ve bayat bir yorum, okuyanı yanlış yeri onarmaya
    /// gönderdiği için sessiz bir tuzaktır.
    private var hasOpenPositions: Bool = false
    private var isProTabVisible: Bool = false

    /// Son fetch in-flight ise yeni tick atlanır (network back-pressure).
    private var inFlight: Bool = false

    private var fetchCancellable: AnyCancellable?

    /// İstek seli onarımı (2026-10-02): üst üste boş / hatalı / 429 yanıtta kadans
    /// `IstekGeriCekilme` ile seyrelir (5 s ızgarada → tavan 30 s; 429 → tavan);
    /// dolu yanıt sıfırlar. Kapatıp açmak (sekme gidip gelmek) beklemeyi aşamaz:
    /// `startPolling`in anlık tik'i de bu kapıdan geçer.
    private var ardisikBasarisiz = 0
    private var sonrakiIzin: Date = .distantPast

    private init() {}

    // MARK: - Public state setters (PositionsViewModel + MainFlowRouter çağırır)

    func setHasOpenPositions(_ value: Bool) {
        guard hasOpenPositions != value else { return }
        hasOpenPositions = value
        reconcile()
    }

    func setProTabVisible(_ value: Bool) {
        guard isProTabVisible != value else { return }
        isProTabVisible = value
        reconcile()
    }

    // MARK: - Reconcile — driver state'ten polling on/off karar verir

    /// Polling açık olması için iki bağımsız neden var:
    /// • Pro tab visible → chart canlı tick'lemeli (pozisyon olmasa da)
    /// • Open position var → PnL canlı recompute edilmeli (Pro'da olmasan da
    ///   uPNL Activity Top-Navigator gibi yerlerde anlık görünür)
    /// İkisi de false ise sıfır polling — şarj minimum.
    private func reconcile() {
        let shouldPoll = hasOpenPositions || isProTabVisible
        if shouldPoll {
            startPolling()
        } else {
            stopPolling()
        }
    }

    private func startPolling() {
        guard pollCancellable == nil else { return }
        // Hemen bir tick at — interval beklemeden ilk fiyatı çek.
        tick()
        pollCancellable = Timer
            .publish(every: interval, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopPolling() {
        guard pollCancellable != nil else { return }
        pollCancellable?.cancel()
        pollCancellable = nil
        fetchCancellable?.cancel()
        fetchCancellable = nil
        inFlight = false
    }

    // MARK: - Tick — /market/tickers fetch + PriceStore push
    //
    // 2026-05-02 — `/market/prices` defined ama hiçbir code path tarafından
    // kullanılmıyor (proven endpoint olmayabilir). `/market/tickers`
    // MarketViewModel.fetchAllTickers tarafından zaten çalıştırılıyor → güvenli
    // path. Trade-off: payload daha ağır (24h high/low/volume içerir) ama
    // saliesine 500ms polling için makul (10-15 coin × ~10 field).

    private func tick() {
        guard !inFlight else { return }  // önceki istek bitmediyse atla
        guard Date() >= sonrakiIzin else { return }  // geri çekilme sürüyor
        inFlight = true

        fetchCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.inFlight = false
                // Sessiz fallback — bir sonraki izinli tick yine dener.
                if case .failure(let hata) = completion {
                    var sinirli = false
                    if let api = hata as? APIError, case .server(let status, _) = api { sinirli = status == 429 }
                    self?.basarisiz(sinirli: sinirli)
                }
            } receiveValue: { [weak self] response in
                let store = PriceStore.shared
                guard !response.data.isEmpty else {
                    self?.basarisiz(sinirli: false)
                    return
                }
                self?.ardisikBasarisiz = 0
                self?.sonrakiIzin = .distantPast
                // Tek yayınla uygulanacak yığın — döngü boyunca birikir.
                var yigin: [(symbol: String, price: Double, pct: Double)] = []
                yigin.reserveCapacity(response.data.count * 2)
                for ticker in response.data {
                    let price = ticker.currentPrice
                    guard price > 0 else { continue }
                    // Backend "BTC" formatında symbol döner (MarketViewModel
                    // line 190'da +USDT eklenip Ticker24h'a koyuyor). Hem
                    // "BTC" hem "BTCUSDT" form PriceStore'a yazılır; tüm
                    // observer'lar (PositionsVM "BTC", MarketVM "BTC",
                    // legacy USDT-formatted leaf'ler) match eder.
                    let upper = ticker.symbol.buyukHarf(.kod)
                    let base = upper
                        .replacingOccurrences(of: "USDT", with: "")
                        .replacingOccurrences(of: "USD", with: "")
                        .replacingOccurrences(of: "P1X", with: "")
                    guard !base.isEmpty else { continue }
                    let pct = ticker.priceChangePercentage24h ?? 0
                    // 🔴 BATCH (2026-08-24) — eskiden burada iki `updatePrice`
                    // çağrısı vardı ve her biri AYRI bir `objectWillChange`
                    // yayınıydı. 10-15 coin ⇒ tek tick'te **20-30 yayın**,
                    // her biri tam sözlük kopyasıyla, hepsi TEK SENKRON
                    // BLOKTA. Ve her yayın `PositionsViewModel`in sink'ini
                    // tetikleyip O(N) sözlük yeniden kurduruyordu ⇒ tick
                    // başına **O(N²)**. Artık biriktirilip TEK yayınla
                    // uygulanıyor (`PriceStore.applyBatch`).
                    yigin.append((base, price, pct))
                    yigin.append((base + "USDT", price, pct))
                }
                store.applyBatch(yigin)
            }
    }

    private func basarisiz(sinirli: Bool) {
        ardisikBasarisiz += 1
        let bekle = IstekGeriCekilme.gecikme(deneme: ardisikBasarisiz, sinirli: sinirli,
                                             rastgele: Double.random(in: 0...1))
        sonrakiIzin = Date().addingTimeInterval(bekle)
    }
}
