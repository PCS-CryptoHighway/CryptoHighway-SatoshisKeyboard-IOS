//
//  CaravanTopupsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 07.11.2025.
//

import Combine
import Foundation
import StoreKit
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

enum TopupsCurrencyFilter: Equatable {
    case all
    case usd
    case gold

    var rawValue: String? {
        switch self {
        case .all: return nil
        case .usd: return "USD"
        case .gold: return "GOLD"
        }
    }
}

@MainActor
final class CaravanTopupsViewModel: ObservableObject {

    // MARK: - Dependencies
    private let iapManager = IAPManager.shared  // EKLENDİ

    // Raw data
    @Published var all: [CaravanTopups] = []
    @Published var usd: [CaravanTopups] = []
    @Published var gold: [CaravanTopups] = []

    // UI state
    @Published var displayed: [CaravanTopups] = []
    @Published var selectedFilter: TopupsCurrencyFilter = .all

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    /// HATA YERİNDE (Kasa `durumSatiri` emsali): `errorMessage` bir ALIMDAN
    /// geldiyse basılan paketin `id`'si — hata yalnız o satırın altında
    /// çizilir. `nil` = hata yüklemeden (liste üstü şerit).
    @Published var errorItemID: String? = nil

    @Published var isPurchasing: Bool = false

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Public

    func load(forceRefresh: Bool = false) {
        guard !isLoading else { return }
        errorMessage = nil
        errorItemID = nil
        isLoading = true

        CaravanTopupsRepository.shared.fetchAll(
            forceRefresh: forceRefresh,
            prefetchLimit: 100
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else { return }
            self.isLoading = false
            if case .failure(let err) = completion {
                let appError = ErrorMapper.toAppError(err)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] items in
            guard let self else { return }
            self.applyIncoming(items)
            self.applyFilter(self.selectedFilter)

            // Backend verisi geldikten sonra Apple ürünlerini de yükle
            self.fetchIAPProducts(for: items)
        }
        .store(in: &cancellables)
    }

    func refresh() {
        CaravanTopupsRepository.shared.invalidate()
        load(forceRefresh: true)
    }

    func applyFilter(_ filter: TopupsCurrencyFilter) {
        selectedFilter = filter
        switch filter {
        case .all:
            displayed = all
        case .usd:
            displayed = usd
        case .gold:
            displayed = gold
        }
    }

    // MARK: - IAP Integration (YENİ)

    /// Backend'den gelen items içindeki ID'leri alıp StoreKit'ten fiyatlarını çeker
    private func fetchIAPProducts(for items: [CaravanTopups]) {
        // NOT: CaravanTopups modelinde App Store Product ID'sinin olduğu bir alan olmalı.
        // Örn: item.appleProductId veya item.sku
        // Burayı senin modeline göre güncellemelisin:

        let productIds = items.compactMap { $0.appleProductId }

        guard !productIds.isEmpty else {
            return
        }

        Task {
            await iapManager.loadProducts(ids: productIds)
            // UI'ı tetiklemek için gerekirse objectWillChange.send()
            self.objectWillChange.send()
        }
    }

    /// UI'da fiyat gösterirken Backend'deki statik "$0.99" yerine
    /// Apple'dan gelen yerel "₺34,99" fiyatını kullanmak için.
    func getLocalizedPrice(for item: CaravanTopups) -> String {
        // Backend item'ı ile Apple product'ını eşleştir
        if let product = iapManager.products.first(where: {
            $0.id == item.appleProductId
        }) {
            return product.displayPrice  // Örn: "₺39,99"
        }
        // BACKEND USD FALLBACK'İ SÖKÜLDÜ (2026-08-12): backend bu alanı GERÇEK
        // USD ile dolduruyor (`backfill-store-prices.ts:20-35`), yani TR/EU
        // storefront'ta butonun üstünde "4.99 USD" yazarken Apple bambaşka bir
        // tutar tahsil ediyordu — "gördüğün ≠ ödediğin" (Apple 2.3.1 / 3.1.1).
        // Bu sınıf 2026-08-09 denetiminde ZATEN kapatılmıştı ama yalnız
        // `FounderOfferViewModel:112-119`'da; Gold sekmesi ve Terminal offers
        // rayı aynı fonksiyonu kullandığı hâlde atlanmıştı.
        // Fiyat UYDURULMAZ: StoreKit yüklenene dek placeholder.
        return "—"
    }

    /// Satın alma işlemini başlatır
    func buyItem(_ item: CaravanTopups, onSuccess: (() -> Void)? = nil) {
        // AKIŞ AVI: bayat 'paidQueued' banner'ı başarılı retry sonrası bile
        // kalıyordu — her deneme temiz sayfayla başlar.
        errorMessage = nil
        errorItemID = item.id
        guard
            let product = iapManager.products.first(where: {
                $0.id == item.appleProductId
            })
        else {
            self.errorMessage = AppLocale.t("offer.fault.productUnavailable")
            return
        }

        guard !isPurchasing else { return }
        isPurchasing = true

        // Recovery/pending yolu (IAPManager.notifyBackend) direct ile AYNI kanonik
        // isteği göndersin: appleProductId → (TOPUP, backend UUID) route'unu persist et.
        IAPManager.rememberRoute(appleProductId: item.appleProductId, type: "TOPUP", backendId: item.id)

        Task {
            do {
                // 1. Apple Satın Alma
                if let transaction = try await iapManager.purchase(product) {

                    // GERÇEĞİ APPLE SÖYLER (zehirli-kuyruk kilidi, bu yolun ikizi):
                    // kuyruktaki yabancı işlem teslim edildiyse dokunulan item'ın
                    // kimliğiyle verify ETME — işlem kendi kimliğiyle teslim edilir,
                    // kuyruk temizlenir, kullanıcı bilgilendirilir.
                    if transaction.productID != item.appleProductId {
                        try await iapManager.deliverForeignTransaction(transaction)
                        await MainActor.run {
                            self.isPurchasing = false
                            self.errorMessage = AppLocale.t("purchase.fault.queuedDelivered")
                        }
                        return
                    }

                    // 2. Backend Doğrulama
                    CaravanTopupsRepository.shared.verifyPurchase(
                        topupId: item.id,
                        transactionId: String(transaction.id)
                    )
                    .receive(on: DispatchQueue.main)
                    .sink { [weak self] completion in
                        self?.isPurchasing = false  // İşlem bitti
                        switch completion {
                        case .finished:
                            // Backend doğruladı → transaction'ı HEMEN finish et.
                            // Eskiden finish çağrılmıyordu; consumable next-launch'a
                            // kadar unfinished kalıp StoreKit re-prompt'una yol açıyordu.
                            // PurchaseScreen ile aynı atomik kural (finish = backend ACK sonrası).
                            Task { await IAPManager.shared.finishTransaction(transaction) }
                            NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                            // MONEY IN — Gold/P1X top-up de TAÇ GİYME TÖRENİ (ascension).
                            // Şiddet MİKTARA göre ölçekli: küçük kıvılcım → büyük supernova.
                            let amt = Int(item.amount) ?? 0
                            let isGold = item.currency.buyukHarf(.kod).contains("GOLD")
                            let rank = amt >= 100_000 ? 3 : (amt >= 10_000 ? 2 : (amt >= 1_000 ? 1 : 0))
                            // MONEY IN — kişiselleştirilmiş ray teklifinden gelindiyse taç
                            // O offer'ın adıyla (consume-once); yoksa generic (fallback).
                            // Accent/rank aynı (miktar ölçekli, brandGold DEĞİL).
                            let crown = CaravanOfferCrowns.consume(productId: item.appleProductId)
                            NotificationCenter.default.post(
                                name: .purchaseAscension,
                                object: PurchaseAscensionPayload(
                                    // Taç metni ham backend kodunu basıyordu ("USD
                                    // SECURED" / "+1000 USD"). Yumuşak para sanal $
                                    // (÷100, h.34; P1X adı görünmez), Gold adıyla.
                                    title: crown?.title ?? (isGold ? AppLocale.t("topup.secured.gold")
                                                                   : AppLocale.t("topup.secured.other", P1XSymbol.kisaAd(item.currency).buyukHarf(.kod))),
                                    subtitle: crown?.subtitle ?? (isGold ? "+" + formattedQuantity(item.amount, dil: AppLocale.paraDili) + " Gold"
                                                                         : "+" + P1XSymbol.tutar(item.amount, birim: item.currency, dil: AppLocale.paraDili)),
                                    accentHex: isGold ? Color.brandAmberBrightHex : Color.tierProHex,
                                    rank: rank,
                                    isSpend: true  // gerçek harcama — Order-witness
                                )
                            )
                            self?.errorMessage = nil
                            onSuccess?()
                        case .failure(let error):
                            // KALKAN §6-3 — bu dal ödeme SONRASIDIR (StoreKit
                            // parayı aldı, backend doğrulaması düştü): korku
                            // değil güvence — işlem finish edilmedi, kuyruk
                            // her açılışta yeniden teslim eder, hiçbir şey
                            // kaybolmaz. Ham hata log'a, oyuncuya gerçek söz.
                            _ = error
                            self?.errorMessage = PurchaseOwnershipConflict.odemeSonrasiGovde(error)
//                            print(self?.errorMessage)
                        }
                    } receiveValue: { _ in
                    }
                    .store(in: &cancellables)

                } else {
                    isPurchasing = false
                }
            } catch {
                // Misafir duvarıysa MESAJ değil YOL göster — tek köprü
                // (`misafirDuvariniAc`, IAPManager.swift). Gold rayı en yüksek
                // trafikli impuls yüzeyi; burada çıkmaz en pahalıya patlar.
                if misafirDuvariniAc(error) { self.isPurchasing = false; return }
                self.errorMessage = String(format: AppLocale.t("purchase.fault.generic"), error.localizedDescription)
                self.isPurchasing = false
            }
        }
    }

    // (Opsiyonel) Server-side filtreli özel yükleme — normalde gerek yok.
    func loadCurrencyServerSide(_ currency: String) {
        guard !isLoading else { return }
        errorMessage = nil
        errorItemID = nil
        isLoading = true

        CaravanTopupsRepository.shared.fetchByCurrency(
            currency,
            forceServerFilter: true,
            prefetchLimit: 100
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else { return }
            self.isLoading = false
            if case .failure(let err) = completion {
                let appError = ErrorMapper.toAppError(err)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] list in
            guard let self else { return }
            // Server-side USD/PCS döndü; all’ı da güncellemek istersen burada birleştirip dedup edebilirsin.
            if currency.buyukHarf(.kod) == "USD" {
                self.usd = list
            } else if currency.buyukHarf(.kod) == "GOLD" {
                self.gold = list
            }
            self.displayed = list
        }
        .store(in: &cancellables)
    }

    // MARK: - Helpers

    private func applyIncoming(_ items: [CaravanTopups]) {
        all = items
        usd = items.filter { $0.currency.buyukHarf(.kod) == "USD" }
        gold = items.filter { $0.currency.buyukHarf(.kod) == "GOLD" }
    }
}
