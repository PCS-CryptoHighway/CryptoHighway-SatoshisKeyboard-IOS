//
//  OrdersViewModel.swift
//  CryptoHighway
//
//  Community — Doctrine Orders VM (.shared). Haftalık Convergence standings +
//  senin Order'ın/katkın. Karanlık: ORDERS_ENABLED kapalı → available:false →
//  Order Hub + SideMenu girişi görünmez.
//

import Combine
import Foundation

@MainActor
final class OrdersViewModel: ObservableObject {
    static let shared = OrdersViewModel()

    @Published private(set) var standings: OrderStandingsData?
    @Published private(set) var isLoading = false

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()

    private init() {}

    var available: Bool { standings?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 45 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        isLoading = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<OrderStandingsResponse, Error> in
                OrdersService.shared.getStandings(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                self?.standings = response.data
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
}
