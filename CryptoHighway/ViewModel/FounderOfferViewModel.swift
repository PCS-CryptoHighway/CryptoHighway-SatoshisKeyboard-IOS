//
//  FounderOfferViewModel.swift
//  CryptoHighway
//
//  FAZ-1 — Genesis Founder teklifi istemci durumu.
//  Görünürlük TAMAMEN server kararı (dark-launch: flag kapalıyken
//  available:false gelir, kart hiç render olmaz). StoreKit ürünü kendi
//  içinde yüklenir — IAPManager.products paylaşımlı listesini KLOBBER ETMEZ
//  (PurchaseScreen/Topups kendi setlerini yönetiyor).
//  Satın alma atomik kuralı: finish YALNIZ backend doğrulaması sonrası
//  (CaravanTopupsViewModel ile aynı disiplin).
//

import Combine
import Foundation
import StoreKit

@MainActor
final class FounderOfferViewModel: ObservableObject {
    /// Paylaşımlı instance — CaravanSection rail'i ve PnLCelebrationHost
    /// ilk-kâr dürtmesi aynı teklif durumunu okur (çift fetch yok).
    static let shared = FounderOfferViewModel()

    @Published private(set) var offer: FounderOfferData?
    @Published private(set) var storeProduct: Product?
    @Published var isPurchasing = false
    @Published var errorMessage: String?

    /// Server saati − cihaz saati (fetch anında) — countdown server-authoritative,
    /// cihaz saati kaydırılarak hile yapılamaz.
    private var serverOffset: TimeInterval = 0
    private(set) var windowEnd: Date?

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    /// Ekran görünümlerinde çağrılır — 60sn içinde tekrar sormaz.
    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<FounderOfferResponse, Error> in
                StoreOffersService.shared.getFounderOffer(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — teklif kritik yol değil; kart görünmez kalır.
            } receiveValue: { [weak self] response in
                self?.apply(response.data)
            }
            .store(in: &cancellables)
    }

    private func apply(_ data: FounderOfferData) {
        offer = data
        if let serverNow = Self.iso.date(from: data.serverNow) {
            serverOffset = serverNow.timeIntervalSinceNow
        }
        windowEnd = data.windowEndsAt.flatMap { Self.iso.date(from: $0) }
        guard data.available, let pack = data.pack else { return }
        AnalyticsManager.shared.track("founder_offer_view", props: ["pack": pack.key])
        Task { await loadProduct(id: pack.appleProductId) }
    }

    private func loadProduct(id: String) async {
        guard storeProduct?.id != id else { return }
        storeProduct = (try? await Product.products(for: [id]))?.first
    }

    /// Kalan süre (sn) — server penceresine göre; kapandıysa <= 0.
    func remainingSeconds(now: Date = Date()) -> TimeInterval? {
        guard let windowEnd else { return nil }
        return windowEnd.timeIntervalSince(now.addingTimeInterval(serverOffset))
    }

    /// StoreKit yerelleştirilmiş fiyat; ürün henüz yüklenmediyse backend fallback.
    var displayPrice: String {
        if let product = storeProduct { return product.displayPrice }
        if let usd = offer?.pack?.priceUsd { return "$\(usd)" }
        return ""
    }

    /// Apple purchase → backend PACK doğrulaması → finish → cüzdan tazele.
    func buy(onSuccess: (() -> Void)? = nil) {
        guard let pack = offer?.pack, !isPurchasing else { return }
        guard let product = storeProduct, product.id == pack.appleProductId else {
            errorMessage = "Store not ready yet — try again in a moment."
            Task { await loadProduct(id: pack.appleProductId) }
            return
        }
        isPurchasing = true
        errorMessage = nil
        AnalyticsManager.shared.track("founder_offer_purchase_tap", props: ["pack": pack.key])

        Task {
            do {
                if let transaction = try await IAPManager.shared.purchase(product) {
                    try await PurchaseService.shared.purchasePackAsync(
                        packProductId: product.id,
                        transactionId: String(transaction.id)
                    )
                    // Backend grant tamam — Apple'a "teslim edildi" de.
                    await IAPManager.shared.finishTransaction(transaction)

                    AnalyticsManager.shared.track(
                        "founder_offer_purchase_success",
                        props: ["pack": pack.key]
                    )
                    SFXManager.shared.playEnhanced(ActionSound.win, haptic: .heavy)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": "Genesis Founder",
                            "message": "Pack unlocked — welcome to the first wave.",
                            "icon": "crown.fill",
                            "color": "FACC15",
                        ]
                    )
                    // available:false döner → kart kendiliğinden kapanır.
                    fetch()
                    onSuccess?()
                }
            } catch {
                errorMessage = ErrorMapper.toAppError(error).localizedDescription
            }
            isPurchasing = false
        }
    }
}
