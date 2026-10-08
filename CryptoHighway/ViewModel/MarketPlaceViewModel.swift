//
//  MarketPlaceViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Combine
import QuartzCore
import SwiftUI

class MarketPlaceViewModel: ObservableObject {
    @Published var pairs: [PairData] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    //MARK: GET PAIR SNAPSHOT
    @Published var pairSnapshot: PairSnapshotData?
    @Published var isGetPairSnapshotLoading = false
    @Published var isGetPairSnapshotError: String? = nil

    //MARK: GET MARKET QUOTE
    @Published var marketQuote: MarketQuoteData?
    @Published var isGetMarketQuoteLoading = false
    @Published var isGetMarketQuoteError: String? = nil

    //MARK: POST BUY AN ITEM
    @Published var isBuyAnItemLoading: Bool = false
    @Published var isBuyAnItemError: String? = nil

    //MARK: POST SELL AN ITEM
    @Published var isSellAnItemLoading: Bool = false
    @Published var isSellAnItemError: String? = nil

    //MARK: CREATE ORDER
    @Published var isCreateOrderLoading: Bool = false
    @Published var isCreateOrderError: String? = nil

    private var cancellables = Set<AnyCancellable>()

    init() {
        // ── YAYIN İZİ (2026-09-13) ──────────────────────────────────────
        // Takılmanın adresini bir EKRAN genişliğinden bir YAYINCI
        // genişliğine indirir. Prod ölçümü: takılmanın %78'i `tab.main·diger`
        // adlı İSİMSİZ kovada; isimsiz kova adres değil ALARMDIR.
        // Maliyet: tek `CFTimeInterval` yazımı (sözlük/kilit/ayırma yok).
        // Gerekçenin tamamı `Extensions&Enums/YayinIzi.swift` başlığında.
        objectWillChange
            .sink { YayinIzi.marketplaceVM = CACurrentMediaTime() }
            .store(in: &cancellables)
    }

    private let repository = MarketPlaceRepository.shared
    private let service = MarketPlaceService.shared

    func getPairs(onSuccess: (() -> Void)? = nil) {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service.getPairs(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.pairs = resp.data
                // E-3/COINS — coin ağları (METİN adet) OFFERS'ın tamsayı akışına girmez.
                self.pairs.removeAll { $0.coinSymbol != nil }
            }
            .store(in: &cancellables)
    }

    func getPairSnapshot(pairId: String, onSuccess: (() -> Void)? = nil) {
        isGetPairSnapshotLoading = true
        isGetPairSnapshotError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service
                    .getPairSnapshot(bearerToken: token, pairId: pairId)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isGetPairSnapshotLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.isGetPairSnapshotError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.pairSnapshot = resp.data
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    private var marketQuoteCancellable: AnyCancellable?

    func getMarketQuote(
        tradePairId: String,
        side: String,
        quantity: String,
        onSuccess: (() -> Void)? = nil
    ) {
        // Cancel any pending request
        marketQuoteCancellable?.cancel()
        
        isGetMarketQuoteLoading = true
        isGetMarketQuoteError = nil

        marketQuoteCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service
                    .getMarketQuote(
                        bearerToken: token,
                        tradePairId: tradePairId,
                        side: side,
                        quantity: quantity
                    )
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isGetMarketQuoteLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.isGetMarketQuoteError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.marketQuote = resp.data
                onSuccess?()
            }
    }

    //MARK: Buy An Item
    func buyAnItem(
        tradePairId: String,
        quantity: Int,
        onSuccess: (() -> Void)? = nil
    ) {
        isBuyAnItemLoading = true
        isBuyAnItemError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service.buyAnItem(
                    bearerToken: token,
                    tradePairId: tradePairId,
                    quantity: quantity
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isBuyAnItemLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.isBuyAnItemError = appError.localizedMessage
                    SFXManager.shared.play(.error, haptic: .warning)
                } else {
                    // Marketplace BUY success — soft chime + haptic +
                    // gameActionPerformed broadcast for AchievementWatcher
                    // (e.g. "Hoarder" 100-item milestone).
                    SFXManager.shared.play(.success, haptic: .successPop)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    //MARK: Sell An Item
    func sellAnItem(
        tradePairId: String,
        quantity: Int,
        onSuccess: (() -> Void)? = nil
    ) {
        isSellAnItemLoading = true
        isSellAnItemError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service.sellAnItem(
                    bearerToken: token,
                    tradePairId: tradePairId,
                    quantity: quantity
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSellAnItemLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.isSellAnItemError = appError.localizedMessage
                    SFXManager.shared.play(.error, haptic: .warning)
                } else {
                    // Marketplace SELL success — P1X comes back to the
                    // wallet, satisfying yield. `.rare` chime since selling
                    // is the cash-flow side of the loop (MONEY IN sign).
                    SFXManager.shared.play(.rare, haptic: .successPop)
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    //MARK: Create Order
    func createOrder(tradePairId: String, side: String, type: String, price: String, quantity: Int, expiresAt: String, onSuccess: (()->Void)? = nil) {
        isCreateOrderLoading = true
        isCreateOrderError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service.createOrder(bearerToken: token, tradePairId: tradePairId, side: side, type: type, price: price, quantity: quantity, expiresAt: expiresAt)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isCreateOrderLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.isCreateOrderError = appError.localizedMessage
                }else{
                    onSuccess?()
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }
}
