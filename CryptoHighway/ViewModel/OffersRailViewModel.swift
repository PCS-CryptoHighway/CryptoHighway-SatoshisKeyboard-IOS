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

@MainActor
final class OffersRailViewModel: ObservableObject {
    static let shared = OffersRailViewModel()

    @Published private(set) var offers: [RailOfferDTO] = []

    private var lastFetch: Date?
    private var sentViewCodes = Set<String>()
    private var cancellables = Set<AnyCancellable>()

    private init() {}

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
                self?.offers = response.data.offers.sorted { $0.priority < $1.priority }
            }
            .store(in: &cancellables)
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
