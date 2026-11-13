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
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()

    private init() {}

    var available: Bool { standings?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 45 { return }
        fetch()
    }

    func fetch() {
        let n = sira.basla("standings")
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
                guard let self, self.sira.yazar("standings", n) else { return }
                self.isLoading = false
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("standings", n) else { return }
                self.standings = response.data
                self.isLoading = false
                self.checkVictory(response.data)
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
            // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
            // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
            // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
            // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
            // alınınca nöbet AYNI GÜN 15 kopya saydı.
            // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
            case .bushido: return KimlikRenkleri.bushido
            case .tempest: return KimlikRenkleri.tempest
            case .tetsu: return KimlikRenkleri.tetsu
            case .none: return KimlikRenkleri.tempest
            }
        }()

        NotificationCenter.default.post(
            name: .achievementUnlocked,
            object: AchievementUnlockPayload(
                id: "order-win-\(win.weekKey)",
                title: AppLocale.t("orders.win.title"),
                description: AppLocale.t("orders.win.body"),
                categoryColor: color,
                icon: "flame.fill",
                headerLabel: String(format: AppLocale.t("orders.win.header"), people),
                isMilestone: true,
                // Zirve-duyguda geri-dönüş hook'u — CONTINUE bir VARIŞ olur:
                // aidiyet salonuna yürü, yeni Crest'ini gör. Gerçek server-truth
                // yüzeyi (Order Hub); uydurma yok. checkVictory zaten data.available
                // guard'ının içinde → asla boş/kapalı hub'a yönlendirmez. Yalnız bu
                // zafer payload'ı set eder (diğer tüm achievement'lar nötr).
                ctaRoute: .orderHub,
                ctaLabel: AppLocale.t("orders.cta.enterHall")
            )
        )
    }

    /// Streak reminder'ının Convergence override'ı — server-truth OLMADAN ASLA:
    /// (1) oyuncu bir Order'da, (2) server GERÇEK settlement deadline bildiriyor
    /// (standings.settlementAt), (3) reminder'ın ateşleneceği an deadline'dan
    /// ÖNCE ve ona ≤24h mesafede (teslimde "closes soon" hâlâ doğru — haftalık
    /// settlement sabittir, kaymaz), (4) per-capita yarışı GERÇEKTEN yakın (≤%15
    /// fark: lider kovalanıyor ya da ince fark savunuluyor). Eksik sinyal ⇒ nil ⇒
    /// kanonik streak reminder aynen kalır. Uydurma aciliyet YOK.
    func convergenceReminderOverride(fireInSeconds seconds: TimeInterval) -> ConvergenceReminderOverride? {
        guard let s = standings, s.available,
              let me = s.me, let orders = s.orders,
              let settlementAt = s.settlementAt else { return nil }

        // Gerçek settlement deadline (ISO8601 — fractional + düz format).
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        guard let deadline = iso.date(from: settlementAt) ?? plain.date(from: settlementAt) else { return nil }

        // Reminder now+seconds'ta ateşlenir; deadline'dan ÖNCE ve ≤24h yakınında
        // olmalı ki "closes soon" teslim anında dürüstçe doğru olsun.
        let fireTime = Date().addingTimeInterval(seconds)
        let leadBeforeDeadline = deadline.timeIntervalSince(fireTime)
        guard leadBeforeDeadline > 0, leadBeforeDeadline <= 24 * 60 * 60 else { return nil }

        // Gerçekten yakın per-capita yarışı (lideri kovala ya da ince farkı savun).
        // Yakın yarış yoksa uydurma "Order'ın sana ihtiyacı var" YOK.
        guard orders.count >= 2,
              let mine = orders.first(where: { $0.order == me.order }) else { return nil }
        let sorted = orders.sorted { $0.perCapita > $1.perCapita }
        guard let leader = sorted.first else { return nil }
        let strikingFraction = 0.15
        let closeRace: Bool = {
            if leader.order == me.order {
                let rival = sorted[1]
                let lead = mine.perCapita - rival.perCapita
                guard lead >= 0 else { return false }
                return Double(lead) / Double(max(1, mine.perCapita)) <= strikingFraction
            } else {
                let gap = leader.perCapita - mine.perCapita
                guard gap > 0 else { return false }
                return Double(gap) / Double(max(1, leader.perCapita)) <= strikingFraction
            }
        }()
        guard closeRace else { return nil }

        // Halk adı TABLODAN (iOS Blok 163; OrderHub ile aynı anahtar). EN bayt
        // bayt eski söz; TR'de "the" taşınmaz. Önce kodda sabit EN'di.
        let people: String = {
            switch IdentitySet(rawValue: me.order.lowercased()) {
            case .bushido: return AppLocale.t("purchase.orders.people.bushido")
            case .tempest: return AppLocale.t("purchase.orders.people.tempest")
            case .tetsu: return AppLocale.t("purchase.orders.people.tetsu")
            case .none: return AppLocale.t("purchase.orders.people.none")
            }
        }()

        return ConvergenceReminderOverride(
            title: AppLocale.t("orders.closingSoon.title"),
            body: String(format: AppLocale.t("orders.closingSoon.body"), people)
        )
    }
}
