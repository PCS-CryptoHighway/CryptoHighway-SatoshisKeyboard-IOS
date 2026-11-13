//
//  ReforgeTrialViewModel.swift
//  CryptoHighway
//
//  REFORGE TRIAL durum katmanı — singleton, leaf'ler kendi observe eder
//  (MainTabView köküne reaktif kaynak EKLENMEZ — build 214 invariant'ı).
//  60s throttle (OffersRail cadence'i); tüm karar server'da.
//
//  PULSE entegrasyonu: `pulseReady` — trial hakkı düştü, henüz başlatılmadı.
//  PulseLedger bu VM'i diğer claimable kaynaklarla birlikte LEAF içinde okur.
//

import Combine
import Foundation

@MainActor
final class ReforgeTrialViewModel: ObservableObject {
    static let shared = ReforgeTrialViewModel()

    @Published private(set) var status: ReforgeTrialStatusData?
    @Published private(set) var isStarting = false
    /// start() fail işareti — yüzey tek dürüst satır basar; yeni denemede sıfırlanır.
    @Published private(set) var startFailed = false

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()
    private init() {}

    /// PULSE kaynağı — nokta yalnız gerçek, kullanılmamış hak varken yanar.
    var pulseReady: Bool {
        status?.available == true && status?.eligible == true
    }

    /// Trial aktifken server-türetilmiş leverage (display-only).
    var activeLeverage: Int? {
        guard status?.active == true else { return nil }
        return status?.leverage
    }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    /// Kullanım sonrası tazeleme — throttle bypass (sayaç server'da düştü).
    func refresh() {
        lastFetch = nil
        fetch()
    }

    func fetch() {
        let n = sira.basla("status")
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<ReforgeTrialStatusResponse, Error> in
                ReforgeTrialService.shared.getStatus(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — trial kritik yol değil; yüzeyler self-gating.
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("status", n) else { return }
                self.status = response.data
            }
            .store(in: &cancellables)
    }

    /// İdempotent başlatma — server unique grant; çift tap zararsız.
    func start() {
        guard !isStarting, status?.eligible == true else { return }
        startFailed = false
        isStarting = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<ReforgeTrialStatusResponse, Error> in
                ReforgeTrialService.shared.start(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                // İŞLEV — start fail artık SESSİZ değil: kart tek dürüst satır
                // gösterir ("THE FORGE DID NOT ANSWER"); buton retry olarak kalır.
                if case .failure = completion { self?.startFailed = true }
                self?.isStarting = false
            } receiveValue: { [weak self] response in
                self?.status = response.data
                AnalyticsManager.shared.track("reforge_trial_start", props: ["surface": "pro_sheet"])
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
            }
            .store(in: &cancellables)
    }
}
