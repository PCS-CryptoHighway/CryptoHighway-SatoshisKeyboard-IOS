//
//  PackCatalogViewModel.swift
//  CryptoHighway
//
//  SUBMISSION BLOCKER — dinamik pack kartlarının istemci durumu.
//  Katalog server-driven (bugün boş; ASC aktivasyonu sonrası starter_099 +
//  season1_premium_pass dolar). Kart YALNIZ StoreKit ürünü yüklendiyse
//  render edilir (ölü buton yasak) — bu VM kataloğu çeker, ID'leri
//  IAPManager.loadProducts'a verir (merge'li, paylaşımlı listeyi klobber
//  etmez). Founder (genesis_founder) + starter_499 özel kartlarıyla çift
//  kart olmasın diye dinamik listeden düşülür.
//  shared YOK — @StateObject olarak tüketilir. İKİ tüketici var:
//  PacksContent (dinamik kart listesi) ve HighwayPassView (2026-08-22 —
//  premium CTA'sının hpremium SKU'sunu kendi ekranından yükleyebilmesi için;
//  öncesinde o ekran ürünü ARIYOR ama hiç YÜKLEMİYORDU ve Packs sekmesine
//  uğramamış oyuncuda sezon pass'i satılamıyordu). Her tüketici kendi
//  örneğini tutar; `loadProducts` MERGE'li olduğu için setler çakışmaz ve
//  `fetchIfStale` 60 sn'lik penceresiyle çift isteği kendiliğinden keser.
//

import Combine
import Foundation

@MainActor
final class PackCatalogViewModel: ObservableObject {

    @Published private(set) var packs: [PackCatalogPackDTO] = []
    /// KARAR 105 (Blok 296): `starter_499`un katalog satırı. Özel Starter
    /// kartı dinamik listede yok (çift kart yasak) ama teslim satırındaki
    /// eşya adlarını buradan okur — sabit "Chaos Blade + 3x Boost + 3x Copy"
    /// istemcinin yazdığı addı (KARAR 105 d: Boost Scroll · Copy Scroll).
    @Published private(set) var starterPaketi: PackCatalogPackDTO?
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?

    /// Özel kartı zaten var olan pack'ler — dinamik bölümden HARİÇ (çift kart yasak).
    private static let excludedKeys: Set<String> = ["genesis_founder", "starter_499"]
    private static let excludedProductIds: Set<String> = [
        "com.cryptohighway.pack.founder",
        starterPackProductID,
    ]

    /// Ekran görünümlerinde çağrılır — 60sn içinde tekrar sormaz
    /// (FounderOfferViewModel.fetchIfStale ile aynı disiplin).
    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        guard !isLoading else { return }
        lastFetch = Date()
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<PackCatalogResponse, Error> in
                PackCatalogService.shared.getCatalog(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    // Katalog kritik yol değil — bölüm görünmez kalır; hata
                    // yalnız durum olarak tutulur (kart yüzeyinde alarm yok).
                    self.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                let visible = response.data.filter {
                    !Self.excludedKeys.contains($0.key)
                        && !Self.excludedProductIds.contains($0.appleProductId)
                }
                self.packs = visible
                self.starterPaketi = response.data.first {
                    $0.key == "starter_499" || $0.appleProductId == starterPackProductID
                }
                let ids = visible.map(\.appleProductId)
                guard !ids.isEmpty else { return }
                // loadProducts MERGE'li (replace değil) — abonelik/starter/topup
                // setlerini klobber etmez; güvenli.
                Task { await IAPManager.shared.loadProducts(ids: ids) }
            }
            .store(in: &cancellables)
    }
}
