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
                self?.checkVictory(response.data)
            }
            .store(in: &cancellables)
    }

    /// Convergence zaferi — Order'ın kazandı VE bu hafta kutlanmadıysa: "THE
    /// STORMBORN RISE" seremonisi (achievement host, milestone → worn.sting).
    /// "Bireysel emeğin kolektifi zafere taşıdı." Günde/haftada bir (@AppStorage).
    private func checkVictory(_ data: OrderStandingsData) {
        guard data.available, let win = data.lastWin else { return }
        let key = "orderWinCelebrated"
        guard UserDefaults.standard.string(forKey: key) != win.weekKey else { return }
        UserDefaults.standard.set(win.weekKey, forKey: key)

        let set = IdentitySet(rawValue: win.order.lowercased())
        let people: String = {
            switch set {
            case .bushido: return "STILL HAND"
            case .tempest: return "STORMBORN"
            case .tetsu: return "UNBROKEN"
            case .none: return "ORDER"
            }
        }()
        let color: String = {
            switch set {
            case .bushido: return "D9A441"
            case .tempest: return "35E0FF"
            case .tetsu: return "E0562B"
            case .none: return "35E0FF"
            }
        }()

        NotificationCenter.default.post(
            name: .achievementUnlocked,
            object: AchievementUnlockPayload(
                id: "order-win-\(win.weekKey)",
                title: "The Convergence Won",
                description: "Your Order took the week — a Crest is yours. You carried the collective; you were never alone.",
                categoryColor: color,
                icon: "flame.fill",
                headerLabel: "◇  THE \(people) RISE  ◇",
                isMilestone: true,
                // Zirve-duyguda geri-dönüş hook'u — CONTINUE bir VARIŞ olur:
                // aidiyet salonuna yürü, yeni Crest'ini gör. Gerçek server-truth
                // yüzeyi (Order Hub); uydurma yok. checkVictory zaten data.available
                // guard'ının içinde → asla boş/kapalı hub'a yönlendirmez. Yalnız bu
                // zafer payload'ı set eder (diğer tüm achievement'lar nötr).
                ctaRoute: .orderHub,
                ctaLabel: "ENTER THE HALL →"
            )
        )
    }
}
