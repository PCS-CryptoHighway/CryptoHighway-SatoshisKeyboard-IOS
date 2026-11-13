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
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()

    private init() {}

    var available: Bool { calendar?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 30 { return }
        fetch()
    }

    func fetch() {
        let n = sira.basla("calendar")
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
                guard let self, self.sira.yazar("calendar", n) else { return }
                self.isLoading = false
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("calendar", n) else { return }
                self.calendar = response.data
                self.isLoading = false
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
    private var currentCode: String?
    /// X162: «detay» · «board» yalnız EN SON çıkan okumanın yanıtıyla, o anki etkinlik
    /// için yazılır. WS canlı sıralaması uçuştaki REST sıralamasını geçersiz kılar:
    /// istekten SONRA gelen canlı sıralama eski yanıtla ezilmez.
    private var sira = SKYanitSirasi()
    private var liveSubscribed = false

    func load(code: String) {
        currentCode = code
        isLoading = true
        loadDetail(code: code)
        loadLeaderboard(code: code)
        subscribeLive(code: code)
    }

    /// FAZ-4 — WS canlı leaderboard: topic'e abone + tek observer (kendi
    /// event'ini filtreler). Polled leaderboard fallback kalır (bağlantı yoksa).
    private func subscribeLive(code: String) {
        RealTimeCenter.shared.subscribeLiveEvents()
        guard !liveSubscribed else { return }
        liveSubscribed = true
        RealTimeCenter.shared.liveEventLeaderboardUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                guard let self, update.code == self.currentCode else { return }
                self.sira.basla("board")   // X162: canlı sıralama uçuştaki REST sıralamasından yenidir
                let mine = update.entries.first(where: { $0.isMe })
                self.leaderboard = EventLeaderboardData(
                    entries: update.entries,
                    me: mine.map { EventLeaderboardMe(rank: $0.rank, score: $0.score) }
                )
            }
            .store(in: &cancellables)
    }

    func loadDetail(code: String) {
        let n = sira.basla("detay")
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EventDetailResponse, Error> in
                EventsService.shared.getDetail(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self, self.sira.yazar("detay", n), code == self.currentCode else { return }
                self.isLoading = false
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("detay", n), code == self.currentCode else { return }
                self.detail = response.data
                self.isLoading = false
            }
            .store(in: &cancellables)
    }

    func loadLeaderboard(code: String) {
        let n = sira.basla("board")
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<EventLeaderboardResponse, Error> in
                EventsService.shared.getLeaderboard(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("board", n), code == self.currentCode else { return }
                self.leaderboard = response.data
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
            .sink { [weak self] completion in
                self?.isEnrolling = false
                if case .failure = completion {
                    // İŞLEV #9 — enroll sessiz düşmez: kapı duruyor, tekrar dene.
                    HapticManager.fire(.warning)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": AppLocale.t("event.err.title"),
                            "message": AppLocale.t("event.err.body"),
                            "icon": "seal",
                            "color": RenkHex.statusRehber,
                        ]
                    )
                }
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
