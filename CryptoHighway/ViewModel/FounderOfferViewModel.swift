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
    /// Satın alma başarı sinyali — Founder Peak Card sahne-içi success'i
    /// bundan çizer (buy→fetch available:false kartın içeriğini boşaltamaz).
    @Published private(set) var justPurchased = false

    // Dalga 7 fix (çakışma denetimi) — acknowledge tek sahipli: üç yüzey
    // (peak card / rail / pack kartı) kendi 2.2s timer'larını kuruyordu;
    // ilk ateşlenen paylaşılan bayrağı düşürünce diğerinin sahnesi yarıda
    // ANİ kesiliyordu. Artık VM tek timer kurar (2.6s — yüzey kapanışları
    // 2.2s'de kendi akışında biter, VM süpürge olarak kalanları toplar).
    private var ackWorkItem: DispatchWorkItem?

    func acknowledgePurchaseCelebration() {
        ackWorkItem?.cancel()
        ackWorkItem = nil
        justPurchased = false
    }

    private func scheduleAutoAcknowledge() {
        ackWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.justPurchased = false
            self?.ackWorkItem = nil
        }
        ackWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6, execute: work)
    }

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

    // MARK: - Paylaşılan sunum helper'ları (Caravan rail + Peak Card)

    /// "5,000 Gold + Fire Master + 5× Boost Scroll" içerik satırı.
    static func contentsLine(_ pack: FounderPackDTO) -> String {
        var parts: [String] = []
        if pack.gold > 0 {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            let goldText = formatter.string(from: NSNumber(value: pack.gold)) ?? "\(pack.gold)"
            parts.append("\(goldText) Gold")
        }
        for item in pack.items {
            let pretty = item.itemCode
                .split(separator: "_")
                .map { $0.capitalized }
                .joined(separator: " ")
            parts.append(item.quantity > 1 ? "\(item.quantity)× \(pretty)" : pretty)
        }
        return parts.joined(separator: " + ")
    }

    /// Kalan pencere: 71:59:59 formatı (saat toplam — aciliyet okunur).
    static func countdownText(_ remaining: TimeInterval) -> String {
        let total = max(0, Int(remaining))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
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
                    justPurchased = true
                    scheduleAutoAcknowledge()
                    SFXManager.shared.playEnhanced(ActionSound.win, haptic: .heavy)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    // Peak Card açıkken kart kendi success sahnesini gösterir —
                    // toast tekrarı/çakışması olmaz (Caravan rail yolunda toast kalır).
                    if !CelebrationExclusion.founderPeakActive {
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
                    }
                    // available:false döner → rail kendiliğinden kapanır.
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
