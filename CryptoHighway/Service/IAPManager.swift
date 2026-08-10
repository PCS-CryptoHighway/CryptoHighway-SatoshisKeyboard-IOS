//
//  IAPManager.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.01.2026.
//
//  Atomik purchase flow: transaction.finish() YALNIZ backend doğruladıktan sonra.
//  Transaction.updates (auto-renew, offline-pending) ve Transaction.unfinished
//  (app killed mid-purchase) backend'e dispatch eder, başarısız olursa unfinished
//  bırakır — Apple StoreKit otomatik retry yapar.
//

import FirebaseAuth
import os
import StoreKit
import SwiftUI

private let iapLog = Logger(subsystem: Bundle.main.bundleIdentifier ?? "CryptoHighway", category: "IAP")

@MainActor
class IAPManager: ObservableObject {
    static let shared = IAPManager()

    @Published private(set) var purchasedProductsID = Set<String>()

    @Published var products: [Product] = []

    @Published var isLoading = false

    private var updates: Task<Void, Never>? = nil

    private init() {
        updates = newTransactionListenerTask()

        // App açılışında askıda kalan transaction'ları temizle — purchase sonrası
        // crash ya da network fail olduğunda burası retry başlatır.
        Task {
            await processUnfinishedTransactions()
        }
    }

    deinit {
        updates?.cancel()
    }

    // MARK: - 1. Ürünleri Getir (Fetch Products)
    /// Backend'den veya ViewModel'den gelen Product ID listesini parametre olarak alır.
    func loadProducts(ids: [String]) async {
        isLoading = true
        do {
            // App Store'a soruyoruz: "Bu ID'lere sahip ürünler var mı?"
            let storeProducts = try await Product.products(for: ids)

            // MERGE (replace DEĞİL) — loadProducts 3 AYRIK ID setinden çağrılıyor
            // (abonelik+starter / GOLD-USD topup / caravan item). Düz atama önceki
            // set'in Product'larını SİLİYORDU → o sekmede satın-alma "product not
            // found" ile başarısız. id'ye göre upsert + fiyata göre sırala.
            var merged = Dictionary(self.products.map { ($0.id, $0) }, uniquingKeysWith: { _, new in new })
            for p in storeProducts { merged[p.id] = p }
            self.products = merged.values.sorted(by: { $0.price < $1.price })

            iapLog.info("Loaded \(storeProducts.count) products (merged total \(self.products.count))")

        } catch {
            iapLog.error("Failed to load products: \(error.localizedDescription)")
        }
        isLoading = false
    }

    //MARK: -2. Satın Alma
    /// Apple StoreKit ile ödeme alır. Transaction'ı finish ETMEZ — caller
    /// backend'i doğruladıktan sonra `finishTransaction(_:)` çağırmalıdır.
    /// Bu kural paranın alınıp ürünün teslim edilememesi riskini ortadan kaldırır.
    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        // MİSAFİR S7/B1 — KAPI TAM BURADA, StoreKit akışı BAŞLAMADAN: misafir
        // oturum parayla temas edemez; "önce hesabını bağla" çağırana tipli
        // hatayla söylenir. `nil` DEĞİL `throw` (nil = "iptal", sessizce
        // yutulur). Teslim/restore yolları (handleIncoming → notifyBackend)
        // bu kapıdan GEÇMEZ — parası alınmış ürün daima teslim edilir.
        if Auth.auth().currentUser?.isAnonymous == true {
            throw StoreError.accountLinkRequired
        }
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            iapLog.info("Purchase succeeded (unfinished), transaction ID: \(transaction.id)")
            // finish YOK — caller backend doğrulaması sonrası finishTransaction çağırır.
            return transaction

        case .userCancelled:
            return nil

        case .pending:
            // KALKAN §6-4 — .pending ≠ iptal: Ask-to-Buy/SCA onayı bekleyen
            // işlem sessizce yutuluyordu (çocuk hesabı "hiçbir şey olmadı"
            // sanıyordu). Haber tipli fırlatılır; teslim onay gelince
            // Transaction.updates'ten kendiliğinden akar.
            throw StoreError.purchasePending

        @unknown default:
            return nil
        }
    }

    /// Backend doğrulaması başarılı olduktan sonra çağrılır — Apple'a "teslim edildi" der.
    func finishTransaction(_ transaction: StoreKit.Transaction) async {
        await transaction.finish()
        purchasedProductsID.insert(transaction.productID)
        iapLog.info("Transaction finished after backend confirm: \(transaction.id)")
    }

    // MARK: - 3. Transaction Doğrulama
    func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        // Apple'ın imzasını kontrol et (JWS)
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - 4. Transaction Listener (Dinleyici)
    // Auto-renewal, ask-to-buy onayı, offline-pending onayı → buradan gelir.
    // Backend başarısız olursa finish etmiyoruz; StoreKit tekrar dener.
    private func newTransactionListenerTask() -> Task<Void, Never> {
        Task.detached(priority: .background) {
            for await verification in StoreKit.Transaction.updates {
                await self.handleIncoming(verification)
            }
        }
    }

    /// App başlangıcında askıda kalan transaction'ları işler.
    /// Purchase sonrası crash/network-fail senaryolarının doğal retry noktası.
    func processUnfinishedTransactions() async {
        for await verification in StoreKit.Transaction.unfinished {
            await handleIncoming(verification)
        }
    }

    /// Restore Purchases — current entitlement'ları backend'e yansıtır.
    /// Kullanıcı "Restore" butonuna basınca çağrılır.
    func restorePurchases() async {
        do {
            try await AppStore.sync()
        } catch {
            iapLog.error("AppStore.sync failed: \(error.localizedDescription)")
        }

        for await verification in StoreKit.Transaction.currentEntitlements {
            await handleIncoming(verification)
        }
    }

    /// Tek bir verification'ı işler: doğrula → backend'e gönder → finish.
    /// Backend fail → finish ETMEZ, Apple otomatik retry yapar.
    private func handleIncoming(_ verification: VerificationResult<StoreKit.Transaction>) async {
        let transaction: StoreKit.Transaction
        do {
            transaction = try checkVerified(verification)
        } catch {
            iapLog.error("Unverified transaction — ignored")
            return
        }
        do {
            try await notifyBackend(transaction)
            await transaction.finish()
            purchasedProductsID.insert(transaction.productID)
            iapLog.info("Transaction processed + finished: \(transaction.id) productID: \(transaction.productID)")
        } catch {
            // 409 = backend'de bu transaction ZATEN işlenmiş (abonelik zaten var /
            // TRANSACTION_ALREADY_CLAIMED). Consumable /purchases idempotent-200 döner
            // (buraya düşmez); abonelik endpoint'i existing'de 409 fırlatır + renewal
            // grant'ı webhook'la yapılır → retry ÇÖZMEZ. Finish et; yoksa StoreKit her
            // açılışta yeniden teslim eder (sonsuz loop + log spam). Yalnız 409'da —
            // transient hata (network/500) unfinished kalır, StoreKit doğru retry yapar.
            if let apiError = error as? APIError, case .server(let status, _) = apiError, status == 409 {
                // Denetim fix (CRITICAL, build 207) — 409 iki farklı şeydi:
                // "zaten işlendi" (finish doğru) vs "abonelik BAŞKA hesapta"
                // (SUBSCRIPTION_OWNED_BY_OTHER_ACCOUNT — finish YANLIŞ: kullanıcı
                // doğru hesaba girince Apple yeniden teslim etmeli). Backend artık
                // upgrade/replay'i 200 idempotent dönüyor; kalan 409'lar finish
                // edilir, YALNIZ owned-by-other unfinished bırakılır.
                //
                // DİZE → KOD (2026-08-10): burada `msg.contains("another account")`
                // aranıyordu. Backend aynı durumu ÜÇ ayrı cümleyle yazıyor
                // ("different account" / "another account" / "a different account")
                // ve üçü de sahiplik çakışması. İki tanesi bu eşleşmeyi kaçırıp
                // else dalına düşüyor, transaction FINISH ediliyordu → işlemin
                // gerçek sahibi doğru hesaba girse bile Apple bir daha teslim
                // etmiyor, hak kalıcı olarak kayboluyordu. Artık makine-okunur
                // koda bakılıyor (PurchaseOwnershipConflict).
                if PurchaseOwnershipConflict.matches(apiError) {
                    iapLog.error("Purchase owned by another account (409) → left unfinished: \(transaction.id)")
                } else {
                    await transaction.finish()
                    purchasedProductsID.insert(transaction.productID)
                    iapLog.info("Transaction already processed (409) → finished to stop redelivery: \(transaction.id)")
                }
            } else {
                iapLog.error("Transaction dispatch failed: \(error.localizedDescription) — left unfinished for retry")
            }
        }
    }

    // MARK: - Grant Route (recovery/pending yolu = direct ile AYNI kanonik istek)
    //
    // notifyBackend consumable (ITEM/TOPUP) için Apple productID → (backend UUID,
    // type) haritasına ihtiyaç duyar: recovery yolu (Transaction.updates /
    // .unfinished / currentEntitlements) TESTED direct yolun AYNI isteğini
    // göndersin. Aksi halde Apple ID yanlış identifier + TOPUP branch eksik →
    // grant fail → "kullanıcı ödedi, ürün almadı" + sonsuz retry. VM'ler
    // satın-alma başlatılırken rememberRoute çağırır. (Sub/pack prefix'le netleşir
    // + backend appleProductId çözer → route gerekmez.)
    struct GrantRoute: Codable { let type: String; let backendId: String }
    private static let grantRoutesKey = "iap.grantRoutes.v1"

    static func rememberRoute(appleProductId: String, type: String, backendId: String) {
        var map = grantRoutes()
        map[appleProductId] = GrantRoute(type: type, backendId: backendId)
        if let data = try? JSONEncoder().encode(map) {
            UserDefaults.standard.set(data, forKey: grantRoutesKey)
        }
    }

    static func grantRoutes() -> [String: GrantRoute] {
        guard let data = UserDefaults.standard.data(forKey: grantRoutesKey),
              let map = try? JSONDecoder().decode([String: GrantRoute].self, from: data)
        else { return [:] }
        return map
    }

    /// ProductID prefix'i + persist edilen route ile doğru backend endpoint'ine
    /// yönlendirir. Backend (provider, transactionId) üzerinden idempotent — aynı
    /// transaction birden fazla kez POST edilirse ENTITY_ALREADY_EXISTS, sorun yok.
    /// AKIŞ AVI (2026-08-09) — kuyruktan dönen YABANCI işlemi kendi kimliğiyle
    /// teslim eder (verify + finish). 2026-08-06 zehirli-kuyruk sınıfının
    /// Gold-topup/Caravan yollarındaki ikizini kapatmak için: purchase()
    /// dokunulan ürünün işlemini DEĞİL kuyruktakini döndürdüyse, verify
    /// dokunulan kimlikle değil işlemin kendi kimliğiyle yapılmalı.
    func deliverForeignTransaction(_ transaction: StoreKit.Transaction) async throws {
        try await notifyBackend(transaction)
        await transaction.finish()
    }

    private func notifyBackend(_ transaction: StoreKit.Transaction) async throws {
        let productID = transaction.productID
        let transactionId = String(transaction.id)

        if productID.hasPrefix("com.cryptohighway.sub.") {
            try await PurchaseService.shared.purchaseSubscriptionAsync(
                storeProductId: productID,
                transactionId: transactionId
            )
        } else if productID.hasPrefix("com.cryptohighway.pack.") {
            // FAZ-1 — çok-içerikli paketler; backend appleProductId ile çözer.
            try await PurchaseService.shared.purchasePackAsync(
                packProductId: productID,
                transactionId: transactionId
            )
        } else if let route = Self.grantRoutes()[productID] {
            // Consumable (ITEM/TOPUP) — direct ile AYNI istek: backend UUID + type.
            switch route.type {
            case "TOPUP":
                try await PurchaseService.shared.purchaseTopupAsync(
                    topupId: route.backendId,
                    transactionId: transactionId
                )
            default: // "ITEM"
                try await PurchaseService.shared.purchaseItemAsync(
                    caravanItemId: route.backendId,
                    transactionId: transactionId
                )
            }
        } else {
            // Route bilinmiyor (route persist edilmeden önceki eski tx / edge) —
            // eski davranış korunur (en azından eskisi kadar; regresyon yok).
            try await PurchaseService.shared.purchaseItemAsync(
                caravanItemId: productID,
                transactionId: transactionId
            )
        }
    }
}

// Basit hata yönetimi için
enum StoreError: Error, LocalizedError {
    case failedVerification
    /// MİSAFİR S5/B1 — satın alma kapısı İSTEMCİDE durur: misafir oturumda
    /// `purchase(_:)` StoreKit akışını BAŞLATMADAN bu hatayı fırlatır (S7'de
    /// bağlanır; S5'te henüz hiç fırlatılmıyor). `nil` dönmek YASAK: nil
    /// "kullanıcı iptal etti" demek ve çağıranlar onu sessizce yutuyor —
    /// oyuncu Satın Al'a basar, hiçbir şey olmaz. Teslim/restore yolları
    /// (handleIncoming → notifyBackend) ASLA gate'lenmez: parası alınmış
    /// ürün kimin adına geldiyse ona teslim edilir.
    case accountLinkRequired
    /// KALKAN §6-4 — Ask-to-Buy/SCA onayı bekliyor: iptal DEĞİL, haber.
    case purchasePending

    // Altı çağıranın beşi hatayı localizedDescription ile ekrana basıyor —
    // conformance sayesinde kapı mesajı her yüzeyde bedavaya görünür (R4).
    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return NSLocalizedString("store.error.failedVerification", comment: "")
        case .accountLinkRequired:
            return NSLocalizedString("store.error.accountLinkRequired", comment: "")
        case .purchasePending:
            return NSLocalizedString("store.error.purchasePending", comment: "")
        }
    }
}
