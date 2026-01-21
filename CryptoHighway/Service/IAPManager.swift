//
//  IAPManager.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.01.2026.
//

import StoreKit
import SwiftUI

@MainActor
class IAPManager: ObservableObject {
    static let shared = IAPManager()

    @Published private(set) var purchasedProductsID = Set<String>()

    @Published var products: [Product] = []

    @Published var isLoading = false

    private var updates: Task<Void, Never>? = nil

    private init() {
        updates = newTransactionListenerTask()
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

            // Gelen ürünleri fiyata göre sıralayalım (Düşükten yükseğe)
            self.products = storeProducts.sorted(by: { $0.price < $1.price })

            print(
                "✅ IAP Manager: \(self.products.count) ürün başarıyla yüklendi."
            )

        } catch {
            print("❌ IAP Manager - Ürünleri yükleme hatası: \(error)")
        }
        isLoading = false
    }

    //MARK: -2. Satın Alma
    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            // Transaction'ı doğruluyoruz
            let transaction = try checkVerified(verification)
            
            // İşlemi hemen bitiriyoruz
            await transaction.finish()
            
            print("✅ Satın alma başarılı ID: \(transaction.id)")
            
            // ARTIK TRANSACTION'I GERİ DÖNDÜRÜYORUZ 🚀
            return transaction
            
        case .userCancelled:
            print("⚠️ Kullanıcı iptal etti.")
            return nil
            
        case .pending:
            print("⏳ İşlem beklemede.")
            return nil
            
        @unknown default:
            return nil
        }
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
    // Uygulama açıkken dışarıdan gelen (örn: Abonelik yenileme, askıdaki işlemin onaylanması) olayları dinler.
    private func newTransactionListenerTask() -> Task<Void, Never> {
        Task(priority: .background) {
            for await verification in Transaction.updates {
                do {
                    let transaction = try checkVerified(verification)

                    // Consumable ürünler için burası çok kritik değil çünkü purchase anında finish() ediyoruz.
                    // Ancak işlem yarım kalırsa buraya düşebilir.
                    await transaction.finish()
                } catch {
                    print("❌ Transaction update hatası: \(error)")
                }
            }
        }
    }
}

// Basit hata yönetimi için
enum StoreError: Error {
    case failedVerification
}
