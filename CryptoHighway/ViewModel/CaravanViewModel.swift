//
//  CaravanViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Combine
import Foundation
import StoreKit
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

@MainActor
final class CaravanViewModel: ObservableObject {
    private let iapManager = IAPManager.shared
    @Published var items: [CaravanItem] = []
    @Published var nextCursor: String? = nil

    @Published var isLoading: Bool = false
    @Published var isLoadingMore: Bool = false
    @Published var errorMessage: String? = nil
    @Published var canLoadMore: Bool = true

    @Published var isPurchasing: Bool = false

    private var cancellables = Set<AnyCancellable>()
    /// X162: yalnız EN SON çıkan ilk sayfa isteği yazar; alım sonrası `refresh`
    /// (forceRefresh) uçuştaki okumayla atılmaz. Devam sayfası nesil kapısından geçer.
    private var sira = SKYanitSirasi()

    // İlk sayfa
    func getCurrentCaravanRotation(forceRefresh: Bool = false, limit: Int = 10)
    {
        guard !isLoading || forceRefresh else { return }
        let n = sira.basla("rotasyon")
        errorMessage = nil
        isLoading = true

        CaravanRepository.shared.fetchFirstPage(
            limit: limit,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self, self.sira.yazar("rotasyon", n) else { return }
            self.isLoading = false
            if case .failure(let err) = completion {
                let appError = ErrorMapper.toAppError(err)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] output in
            guard let self, self.sira.yazar("rotasyon", n) else { return }
            self.items = output.items
            self.nextCursor = output.nextCursor
            self.canLoadMore = (output.nextCursor?.isEmpty == false)
            self.fetchIAPProducts(for: output.items)
        }
        .store(in: &cancellables)
    }

    // Sonraki sayfa
    func loadMoreCaravanRotation(limit: Int = 10) {
        guard canLoadMore, !isLoadingMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("rotasyon")
        errorMessage = nil
        isLoadingMore = true

        CaravanRepository.shared.fetchNextPage(limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                guard self.sira.yazar("rotasyon", nesil) else { return }
                if case .failure(let err) = completion {
                    if let repoErr = err
                        as? CaravanRepository.CaravanRepositoryError,
                        case .noMorePages = repoErr
                    {
                        self.canLoadMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.errorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("rotasyon", nesil) else { return }
                // Repo zaten merge+dedup yaptı; yine de güvenli kalsın:
                self.items = Self.dedup(self.items + output.items, by: \.id)
                self.nextCursor = output.nextCursor
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
                self.fetchIAPProducts(for: output.items)
            }
            .store(in: &cancellables)
    }

    // Pull-to-refresh veya zorunlu yenileme
    func refresh() {
        CaravanRepository.shared.invalidate()
        getCurrentCaravanRotation(forceRefresh: true)
    }

    // MARK: - IAP Integration
    /// Items içindeki 'appleProductId'leri toplayıp StoreKit'e sorar
    private func fetchIAPProducts(for items: [CaravanItem]) {
        let productIds = items.map { $0.appleProductId }  // ID'leri al
        guard !productIds.isEmpty else { return }

        Task {
            await iapManager.loadProducts(ids: productIds)
            self.objectWillChange.send()  // UI'ı tetikle
        }
    }

    /// UI'da gösterilecek fiyat (Örn: ₺34,99)
    func getLocalizedPrice(for item: CaravanItem) -> String {
        if let product = iapManager.products.first(where: {
            $0.id == item.appleProductId
        }) {
            return product.displayPrice
        }
        // İKİZİ (2026-08-12): bugün UI'dan çağıranı YOK ama fonksiyon duruyor —
        // aynı yanlış-fiyat tuzağını kurulu bırakmak, bir sonraki çağıranı
        // sessizce zehirlemektir. Gerekçe: `CaravanTopupsViewModel`in aynı satırı.
        return "—"
    }

    /// Satın Al
    func buyItem(_ item: CaravanItem, onSuccess: (() -> Void)? = nil) {
        errorMessage = nil // bayat banner'la yeni alışverişe başlanmaz
        guard
            let product = iapManager.products.first(where: {
                $0.id == item.appleProductId
            })
        else {
            self.errorMessage = "Item not found in App Store"
            return
        }

        guard !isPurchasing else { return }
        isPurchasing = true

        // Recovery/pending yolu (IAPManager.notifyBackend) direct ile AYNI kanonik
        // isteği göndersin: appleProductId → (ITEM, backend UUID) route'unu persist et.
        IAPManager.rememberRoute(appleProductId: item.appleProductId, type: "ITEM", backendId: item.id)

        Task {
            do {
                // 1. Apple Satın Alımı
                if let transaction = try await iapManager.purchase(product) {

                    // GERÇEĞİ APPLE SÖYLER (zehirli-kuyruk kilidi — LiveEventDetail
                    // emsaliyle aynı sınıf): yabancı işlem kendi kimliğiyle teslim edilir.
                    if transaction.productID != item.appleProductId {
                        try await iapManager.deliverForeignTransaction(transaction)
                        await MainActor.run {
                            self.isPurchasing = false
                            self.errorMessage = AppLocale.t("purchase.fault.queuedDelivered")
                        }
                        return
                    }

                    // 2. Backend Doğrulama (Combine)
                    CaravanRepository.shared.verifyPurchase(
                        caravanItemId: item.id,
                        transactionId: String(transaction.id)  // UInt64 -> String
                    )
                    .receive(on: DispatchQueue.main)
                    .sink { [weak self] completion in
                        // İşlem tamamen bittiğinde loading'i kapat
                        self?.isPurchasing = false
                        switch completion {
                        case .finished:
                            // FIX (audit MEDIUM): backend satın almayı doğruladı → StoreKit
                            // transaction'ı ŞİMDİ finish et. Önceden hiç finish edilmiyordu →
                            // transaction unfinished kuyrukta kalıp Apple re-prompt + sonraki
                            // açılışta redundant re-verify'a yol açıyordu (MONEY-IN / Apple uyum).
                            // Hata (.failure) durumunda finish ETME — safety-net retry için unfinished kalmalı.
                            Task { await IAPManager.shared.finishTransaction(transaction) }
                            NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                            // MONEY IN — caravan pack/item satın alma da TAÇ GİYME TÖRENİ.
                            // Kişiselleştirilmiş ray teklifinden gelindiyse taç O offer'ın
                            // adıyla (consume-once); yoksa item adı (fallback korunur).
                            let crown = CaravanOfferCrowns.consume(productId: item.appleProductId)
                            NotificationCenter.default.post(
                                name: .purchaseAscension,
                                object: PurchaseAscensionPayload(
                                    title: crown?.title ?? item.name.buyukHarf(.kod),
                                    subtitle: crown?.subtitle ?? "Secured to your arsenal.",
                                    accentHex: Color.brandAmberBrightHex,
                                    rank: 1,
                                    isSpend: true  // gerçek harcama — Order-witness satırı görünebilir
                                )
                            )
                            onSuccess?()
                        case .failure(let error):
                            // KALKAN §6-3 — bu dal ödeme SONRASIDIR (StoreKit
                            // parayı aldı, backend doğrulaması düştü): korku
                            // değil güvence — işlem finish edilmedi, kuyruk
                            // her açılışta yeniden teslim eder, hiçbir şey
                            // kaybolmaz. Ham hata log'a, oyuncuya gerçek söz.
                            _ = error
                            self?.errorMessage = PurchaseOwnershipConflict.odemeSonrasiGovde(error)
                        }
                    } receiveValue: { [weak self] response in
                        self?.refresh()
                    }
                    .store(in: &cancellables)

                } else {
                    // Kullanıcı iptal etti
                    isPurchasing = false
                }
            } catch {
                // Misafir duvarıysa MESAJ değil YOL göster (tek köprü).
                if misafirDuvariniAc(error) { self.isPurchasing = false; return }
                self.errorMessage =
                    String(format: AppLocale.t("purchase.fault.generic"), error.localizedDescription)
                self.isPurchasing = false
            }
        }
    }

    // MARK: - Helpers

    private static func dedup<T, K: Hashable>(
        _ items: [T],
        by keyPath: KeyPath<T, K>
    ) -> [T] {
        var seen = Set<K>()
        var result: [T] = []
        result.reserveCapacity(items.count)
        for item in items {
            let key = item[keyPath: keyPath]
            if seen.insert(key).inserted {
                result.append(item)
            }
        }
        return result
    }
}
