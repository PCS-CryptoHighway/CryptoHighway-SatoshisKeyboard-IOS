//
//  OffersRailViewModel.swift
//  CryptoHighway
//
//  Dalga 10 (FAZ-1 offer-engine v1) — server-driven teklif rayının okuma
//  katmanı. Hangi teklif kime/hangi pencerede TAMAMEN server kararı;
//  istemci yalnız okur ve huni event'lerini (view/tap) bildirir.
//
//  Karanlık uyum: OFFERS_ENABLED kapalıyken /rail boş döner → CaravanSection
//  statik fallback ikilisini (starter + gold best-rate) göstermeye devam
//  eder. Flag açılınca server rayı sessizce devralır — istemci güncellemesi
//  gerekmez.
//

import Combine
import Foundation

/// MONEY IN — kişiselleştirilmiş ray teklifinin TAÇ metadata'sı, appleProductId ile
/// anahtarlanır (consume-once). Offer TAP'inde yazılır (kullanıcı store'a yönlenir);
/// satın alma (Topups/Caravan) o productId için varsa taç generic yerine BU offer'ın
/// crafted adıyla giyilir → kişiselleştirme döngüsü kapanır. Yoksa generic (fallback,
/// sıfır regresyon). Ana thread'de erişilir (buy path'ler + offer tap).
enum CaravanOfferCrowns {
    struct Crown { let title: String; let subtitle: String }
    private static var byProduct: [String: Crown] = [:]

    static func register(productId: String, title: String, subtitle: String) {
        byProduct[productId] = Crown(title: title, subtitle: subtitle)
    }
    /// Tek kullanımlık: okunca silinir (bir sonraki generic alım eski offer'ı taşımaz).
    static func consume(productId: String) -> Crown? {
        defer { byProduct[productId] = nil }
        return byProduct[productId]
    }
}

@MainActor
final class OffersRailViewModel: ObservableObject {
    static let shared = OffersRailViewModel()

    @Published private(set) var offers: [RailOfferDTO] = []

    private var lastFetch: Date?
    private var sentViewCodes = Set<String>()
    private var cancellables = Set<AnyCancellable>()

    /// Server saati − cihaz saati (fetch anında) — rail endsAt sayaçları
    /// server-authoritative; cihaz saatini kaydırarak pencere uzatılamaz
    /// (FounderOfferViewModel.serverOffset ile aynı disiplin).
    private var serverOffset: TimeInterval = 0

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private init() {}

    /// Bir teklifin kalan penceresi (sn) — server endsAt'ına göre. Server
    /// endsAt GÖNDERMEDİYSE (evergreen teklif) nil döner → sayaç HİÇ çizilmez
    /// (sıfır sahte kıtlık). Pencere kapandıysa <= 0.
    func remainingSeconds(endsAt: String?, now: Date = Date()) -> TimeInterval? {
        // Denetim fix (build 206) — yalnız-fractional parse: server düz-ISO
        // gönderirse sayaç + expire sessizce ölürdü. Kardeş parser deseni
        // (SubscriptionStatusService/PatronTenure): fractional → düz fallback.
        guard let endsAt else { return nil }
        guard let end = Self.iso.date(from: endsAt) ?? Self.isoPlain.date(from: endsAt) else { return nil }
        return end.timeIntervalSince(now.addingTimeInterval(serverOffset))
    }

    private static let isoPlain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// Pencere dolunca teklifi raydan gizler (available:false disiplini) —
    /// bir sonraki /rail fetch'i zaten göndermez; istemci saniyesinde uyar.
    func expire(code: String) {
        offers.removeAll { $0.code == code }
    }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<OfferRailResponse, Error> in
                StoreOffersService.shared.getOfferRail(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — ray kritik yol değil; statik fallback yaşar.
            } receiveValue: { [weak self] response in
                guard let self else { return }
                // Dürüst sayaç için server saatini yakala — rail endsAt'ları
                // OffersRailViewModel.serverOffset üzerinden değerlendirilir
                // (cihaz saati kaydırmak işe yaramaz; Founder deseniyle aynı).
                if let serverNow = Self.iso.date(from: response.data.serverNow) {
                    self.serverOffset = serverNow.timeIntervalSinceNow
                }
                self.offers = response.data.offers.sorted { $0.priority < $1.priority }
                self.storeKitUrunleriniSor()
            }
            .store(in: &cancellables)
    }

    /// 🔴 RAY KENDİ ÜRÜNÜNÜ SORAR — bugüne dek HİÇ sormuyordu.
    ///
    /// Ray, `IAPManager.products` **paylaşımlı** listesine bakıyor ama o listeyi
    /// yalnız BAŞKA ekranlar dolduruyor: pack kimliklerini `PackCatalogViewModel`
    /// (yalnız `PurchaseScreen` içinde `@StateObject`), abonelik+starter'ı
    /// `PurchaseScreen.onAppear`, GOLD'u `CaravanTopupsViewModel`.
    ///
    /// Sonuç ölçüldü: ray Terminal'de yaşıyor, prod'daki aktif teklif
    /// (`starter_099`) bir PACK kimliği taşıyor, ve Terminal'de o kimlik hiç
    /// sorulmuyordu → fiyat `nil` → kart `"VIEW"` yazıyordu. Yani **rayın fiyat
    /// gösterip göstermemesi, oyuncunun daha önce mağazaya girmiş olmasına
    /// bağlıydı.** Mağazaya hiç girmemiş oyuncu — yani rayın tam hedef kitlesi —
    /// fiyatı ASLA görmüyordu.
    ///
    /// `loadProducts` MERGE'li; başka setleri klobber etmez (dosyanın kendi
    /// kayıtlı dersi).
    private func storeKitUrunleriniSor() {
        // Ray boş dönse bile `CaravanSection.staticFallbackCards` starter
        // kartını çiziyor ve fiyatını AYNI paylaşımlı listeden okuyor — o
        // yüzden fallback kimliği de sorulur, yoksa kusurun ikizi yaşar.
        var kimlikler = Set(offers.compactMap { $0.payload?.appleProductId })
        kimlikler.insert(starterPackProductID)
        guard !kimlikler.isEmpty else { return }
        Task { await IAPManager.shared.loadProducts(ids: Array(kimlikler)) }
    }

    /// Ray görünümü hunisi — oturum başına teklif başına BİR view event'i.
    func trackView(_ code: String) {
        guard !sentViewCodes.contains(code) else { return }
        sentViewCodes.insert(code)
        sendEvent(code: code, type: "view")
        AnalyticsManager.shared.track("offers_rail_view", props: ["offer": code])
    }

    func trackTap(_ code: String) {
        sendEvent(code: code, type: "tap")
        AnalyticsManager.shared.track("offers_rail_tap", props: ["offer": code])
    }

    private func sendEvent(code: String, type: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<OfferEventResponse, Error> in
                StoreOffersService.shared.postOfferEvent(
                    templateCode: code,
                    type: type,
                    bearerToken: token
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Fire-and-forget — telemetri kaybı oyunu etkilemez.
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
}
