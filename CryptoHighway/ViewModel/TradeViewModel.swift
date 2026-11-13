//
//  TradeViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Combine
import Foundation

final class TradeViewModel: ObservableObject {
    @Published var trades: [TradeHistoryData] = []
    @Published var isLoadingFirstPage: Bool = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()
    private var currentCursor: String? = nil
    private let limit: Int = 20
    /// X162: ilk sayfa numaralı; devam sayfası hangi ilk sayfanın devamıysa o
    /// nesli taşır. Çekip yenileme `isLoadingMore`a bakmaz — uçuştaki eski 2.
    /// sayfa yenilenen 1. sayfanın üstüne eklenip imleci eziyordu.
    private var sira = SKYanitSirasi()

    func fetchTrades(isPagination: Bool, onSuccess: (() -> Void)? = nil) {
        let nesil = isPagination ? sira.sonNo() : sira.basla()

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TradeService.shared.getUserTradeHistory(
                    limit: self.limit,
                    cursor: self.currentCursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                if isPagination {
                    self.isLoadingMore = false
                }
                guard self.sira.yazar("", nesil) else { return }
                if !isPagination {
                    self.isLoadingFirstPage = false
                }
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self, self.sira.yazar("", nesil) else { return }
                self.currentCursor = resp.cursor
                if resp.cursor == nil || resp.cursor?.isEmpty == true
                    || resp.data.count < self.limit
                {
                    self.canLoadMore = false
                } else {
                    self.canLoadMore = true
                }
                if isPagination {
                    self.trades.append(contentsOf: resp.data)
                } else {
                    self.trades = resp.data
                }
                
            }
            .store(in: &cancellables)

    }
    
    func loadFirstPage(onSuccess: (()-> Void)? = nil){
        guard !isLoadingFirstPage else { return }
        isLoadingFirstPage = true
        errorMessage = nil
        currentCursor = nil
        canLoadMore = true
        
        fetchTrades(isPagination: false, onSuccess: onSuccess)
    }
    
    func loadMore(){
        guard !isLoadingMore, canLoadMore, !isLoadingFirstPage else { return }
        isLoadingMore = true
        errorMessage = nil
        fetchTrades(isPagination: true)
    }
}
