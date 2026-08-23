//
//  CosmeticViewModel.swift
//  CryptoHighway
//
//  [52] — İKİ GOLD SINK: vitrin slotu (1.000) + isim rengi (500).
//
//  🔴 HİÇBİR SAYI BURADA YAZILI DEĞİL. Fiyat, tavan ve palet SUNUCUDAN
//  gelir. Sebep ölçülmüş bir kusur: `ShowcaseViewModel.toggleItem` tavanı
//  `< 3` diye HARDCODE ediyordu — yani oyuncu 1.000 Gold ödeyip slot alsa
//  bile istemci dördüncüyü seçtirmezdi. "Ödedin ama değişmedi" bu deponun
//  kayıtlı en pahalı satış kusuru sınıfıdır ve backend tarafı aynı gün
//  düzeltilmişti; ikizi burada duruyordu.
//

import Combine
import Foundation

final class CosmeticViewModel: ObservableObject {
    static let shared = CosmeticViewModel()

    @Published var catalog: CosmeticCatalog? = nil
    @Published var isLoading = false
    @Published var isPurchasing = false
    @Published var errorMessage: String? = nil
    /// Son satın alma sonucu — kutlama/toast tetiklemek için.
    @Published var lastPurchase: CosmeticPurchaseResult? = nil

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date? = nil

    private init() {}

    /// Slot tavanı — sunucu bilmiyorsa (henüz yüklenmedi) TABAN 3 varsayılır.
    /// Bu tek yer; ekranlar kendi sayılarını yazmaz.
    var showcaseSlots: Int { catalog?.showcase.slots ?? 3 }
    var canBuyMoreSlots: Bool { catalog?.showcase.nextPriceGold != nil }

    func fetchIfStale(maxAge: TimeInterval = 60) {
        if let t = lastFetch, Date().timeIntervalSince(t) < maxAge, catalog != nil { return }
        fetch()
    }

    func fetch() {
        isLoading = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CosmeticService.shared.getCatalog(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.catalog = response.data
                self?.lastFetch = Date()
            }
            .store(in: &cancellables)
    }

    func buySlot(onDone: @escaping (Bool) -> Void = { _ in }) {
        guard !isPurchasing else { return }
        isPurchasing = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CosmeticService.shared.buyShowcaseSlot(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isPurchasing = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                    onDone(false)
                }
            } receiveValue: { [weak self] response in
                self?.lastPurchase = response.data
                // Katalog TAZELENİR: yeni slot sayısı ve sıradaki fiyat
                // sunucudan yeniden okunur — istemci kendi hesabını yapmaz.
                self?.fetch()
                onDone(true)
            }
            .store(in: &cancellables)
    }

    func buyNameColor(_ color: String, onDone: @escaping (Bool) -> Void = { _ in }) {
        guard !isPurchasing else { return }
        isPurchasing = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                CosmeticService.shared.buyNameColor(color, bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isPurchasing = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                    onDone(false)
                }
            } receiveValue: { [weak self] response in
                self?.lastPurchase = response.data
                self?.fetch()
                onDone(true)
            }
            .store(in: &cancellables)
    }
}
