//
//  LiveEventsViewModel.swift
//  CryptoHighway
//
//  FAZ-4 — Live Events VM'leri.
//   • LiveEventsViewModel (.shared): takvim + available (calendar view + giriş
//     gate'leri). Server-authoritative; istemci skor/görünürlük üretmez.
//   • LiveEventDetailViewModel (per-screen): tek event detay + leaderboard +
//     enroll. Karanlık: EVENTS_ENABLED kapalı → calendar available:false →
//     tüm yüzeyler ve girişler görünmez.
//

import Combine
import Foundation

@MainActor
final class LiveEventsViewModel: ObservableObject {
    static let shared = LiveEventsViewModel()

    @Published private(set) var calendar: EventCalendarData?
    @Published private(set) var isLoading = false

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()

    private init() {}

    var available: Bool { calendar?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 30 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        isLoading = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EventCalendarResponse, Error> in
                EventsService.shared.getCalendar(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                self?.calendar = response.data
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
}

@MainActor
final class LiveEventDetailViewModel: ObservableObject {
    @Published private(set) var detail: EventDetailData?
    @Published private(set) var leaderboard: EventLeaderboardData?
    @Published private(set) var isLoading = false
    @Published private(set) var isEnrolling = false

    private var cancellables = Set<AnyCancellable>()

    func load(code: String) {
        isLoading = true
        loadDetail(code: code)
        loadLeaderboard(code: code)
    }

    func loadDetail(code: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EventDetailResponse, Error> in
                EventsService.shared.getDetail(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                self?.detail = response.data
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }

    func loadLeaderboard(code: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EventLeaderboardResponse, Error> in
                EventsService.shared.getLeaderboard(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                self?.leaderboard = response.data
            }
            .store(in: &cancellables)
    }

    func enroll(code: String, onEnrolled: @escaping () -> Void) {
        guard !isEnrolling else { return }
        isEnrolling = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EventEnrollResponse, Error> in
                EventsService.shared.enroll(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isEnrolling = false
            } receiveValue: { [weak self] response in
                self?.isEnrolling = false
                if response.data.enrolled {
                    SFXManager.shared.playEnhanced(ActionSound.login, haptic: .successPop)
                    self?.load(code: code) // detay+leaderboard tazele (enrolled)
                    onEnrolled()
                }
            }
            .store(in: &cancellables)
    }
}
