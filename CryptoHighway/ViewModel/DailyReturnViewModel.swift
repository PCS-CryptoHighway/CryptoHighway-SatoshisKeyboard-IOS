//
//  DailyReturnViewModel.swift
//  CryptoHighway
//
//  FAZ-2 — Daily Return istemci durumu (paylaşımlı: sahne host'u +
//  Activity kartı aynı state'i okur, çift fetch yok).
//
//  Kurallar:
//  - Tek otorite server: `home.available` — istemcide flag gate YOK.
//  - Countdown yalnız KOZMETİK (serverOffset ile); claimability her zaman
//    server alanından okunur, cihaz saati oynatmak davranışı değiştirmez.
//  - dismissScene() `.gameActionPerformed` post eder (cüzdan/envanter
//    server-gerçeğine tazelenir).
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class DailyReturnViewModel: ObservableObject {
    static let shared = DailyReturnViewModel()

    @Published private(set) var home: DailyReturnHomeData?
    @Published var isScenePresented = false
    @Published var isClaiming = false
    @Published var errorMessage: String?
    /// Claim anında sahne-içi one-shot kutlama hedefi (hücre flip + count-up).
    @Published private(set) var justClaimedDay: Int?
    /// Altın parçacık patlamasının zaman referansı (stateless Canvas okur).
    @Published private(set) var claimedAt: Date?
    /// MONEY IN — bekleyen NADİR ardışık-dönüş milestone tacı; sahne kapanışında
    /// (dismissScene) patlar (in-scene burst'le çakışmasın). nil = bekleyen yok.
    private var pendingCrownStreak: Int?

    /// Server saati − cihaz saati (fetch anında) — countdown server-authoritative.
    private var serverOffset: TimeInterval = 0

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    // MARK: - Fetch

    /// Ekran görünümlerinde/foreground dönüşünde çağrılır — 60sn throttle.
    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<DailyReturnHomeResponse, Error> in
                DailyReturnService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — daily return kritik yol değil; yüzeyler görünmez kalır.
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.home = response.data
                if let serverNow = Self.iso.date(from: response.data.serverNow) {
                    self.serverOffset = serverNow.timeIntervalSinceNow
                }
                // B4 — 7 günlük seri mantra milestone'u (server-authoritative longest).
                if let longest = response.data.streak?.longest {
                    MantraVault.refreshStreakUnlock(longest: longest)
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Presentation

    /// Sahneyi açma isteği — available guard'lı; auto/manuel/deep-link hepsi buraya düşer.
    func requestPresentation(source: String) {
        guard home?.available == true else { return }
        guard !isScenePresented else { return }
        // Omegatsu modalı üstüne sahne açılmaz (manuel yol dahil — §overlay
        // exclusion); coachmark spotlight'ı da aynı kural.
        guard CelebrationExclusion.quietForAutoPresent else { return }
        isScenePresented = true
        errorMessage = nil
        AnalyticsManager.shared.track("daily_return_scene_open", props: ["source": source])
        SFXManager.shared.playEnhanced(ActionSound.login, haptic: .light)
    }

    func dismissScene() {
        guard isScenePresented else { return }
        isScenePresented = false
        justClaimedDay = nil
        claimedAt = nil
        SFXManager.shared.haptic(.light)
        // Cüzdan/envanter server-gerçeğine tazelensin (claim olduysa toast burada patlar).
        NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
        // MONEY IN — bekleyen NADİR milestone tacı sahne KAPANDIKÇA patlar (in-scene
        // burst'le çakışmaz). Guard yaz + tek-atış; rank seri ile yükselir. accentHex
        // worn doktrin / amber (brandGold earned-only). Title saf statü (sadakat).
        if let s = pendingCrownStreak {
            pendingCrownStreak = nil
            UserDefaults.standard.set(s, forKey: "dailyReturnCrownedStreak")
            let wornHex = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accentHex ?? "F59E0B"
            let rank = s >= 365 ? 3 : (s >= 100 ? 2 : 1)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                NotificationCenter.default.post(
                    name: .purchaseAscension,
                    object: PurchaseAscensionPayload(
                        title: "THE VIGIL CROWNED",
                        subtitle: "\(s) days unbroken.",
                        accentHex: wornHex,
                        rank: rank
                    )
                )
            }
        }
    }

    // MARK: - Claim

    func claim() {
        guard !isClaiming, home?.today?.claimable == true else { return }
        isClaiming = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<DailyReturnClaimResponse, Error> in
                DailyReturnService.shared.claim(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isClaiming = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                    SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.apply(claimResult: response.data)
            }
            .store(in: &cancellables)
    }

    /// Claim cevabı otoritedir — home in-place güncellenir (yeniden fetch yok).
    private func apply(claimResult r: DailyReturnClaimResult) {
        if let serverNow = Self.iso.date(from: r.serverNow) {
            serverOffset = serverNow.timeIntervalSinceNow
        }

        if r.claimed {
            justClaimedDay = r.day
            let burstStart = Date()
            claimedAt = burstStart
            // Patlama one-shot: 1.4s süre + pay → referans temizlenir ki
            // GoldBurst unmount olsun (denetim bulgusu: aksi hâlde sahne
            // açık kaldıkça TimelineView 60Hz boş tik atıyordu).
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
                guard let self, self.claimedAt == burstStart else { return }
                self.claimedAt = nil
            }
            AnalyticsManager.shared.track(
                "daily_return_claim",
                props: ["day": String(r.day), "streak": String(r.streak.current)]
            )
            playClaimCeremony(day: r.day, milestone: r.milestone)
            // MONEY IN — Ryu: NADİR ardışık-dönüş milestone'ları (30/60/100/200/365
            // gün KESİNTİSİZ) → sahne kapanışında TAÇ TÖRENİ (sadakat döngüsünün
            // nadir payoff'u; 100+/365-gün çekirdeğini taçlar). Sahne-içi 7/14/21/28
            // burst'lerinden ayrı (floor 30). Guard: en yüksek taçlanan seri.
            let s = r.streak.current
            let crowned = UserDefaults.standard.integer(forKey: "dailyReturnCrownedStreak")
            if [30, 60, 100, 200, 365].contains(s), s > crowned {
                pendingCrownStreak = s
            }
        } else {
            // alreadyClaimed — retry/yarış; hata değil, sessiz nötr onay.
            SFXManager.shared.playEnhanced(ActionSound.step, haptic: .light)
        }

        guard let current = home else { return }
        let newTrack: [DailyReturnTrackEntry]? = current.track.map { track in
            track.map { entry in
                guard entry.day == r.day else { return entry }
                return DailyReturnTrackEntry(
                    day: entry.day, gold: entry.gold, items: entry.items,
                    milestone: entry.milestone, state: "claimed"
                )
            }
        }
        home = DailyReturnHomeData(
            available: current.available,
            serverNow: r.serverNow,
            today: DailyReturnToday(
                dateKey: current.today?.dateKey ?? "",
                cycleDay: r.day,
                claimable: false,
                claimed: true,
                nextClaimAt: r.nextClaimAt
            ),
            streak: r.streak,
            track: newTrack
        )
    }

    // MARK: - Claim seremonisi (milestone'a göre NİRVANA'ya yükselir)
    //
    // playEquip(tier:) kaskad idiomuyla aynı dil: temel coin sesi her
    // claim'de; milestone kademesi üstüne biner — 7/14 Paragon, 21 Ancient,
    // 28 PRIMAL (tam nirvana: çift vuruş + yükselen haptic). Hepsi one-shot,
    // ses sözleşmesine uygun (yalnız playEnhanced / kütüphane sesleri).
    /// Ryu Etkisi — claim kutlaması kuşanılan doktrinin sesinde açılır;
    /// milestone equip-katmanları (Paragon/Ancient/Primal) üstüne biner.
    private var wornSting: ActionSound {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? .win
    }

    private func playClaimCeremony(day: Int, milestone: Bool) {
        SFXManager.shared.playEnhanced(wornSting, haptic: .successPop)
        guard milestone else { return }
        switch day {
        case 28:
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
                SFXManager.shared.playEnhanced(ActionSound.equipPrimal, haptic: .heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                SFXManager.shared.haptic(.successPop)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                SFXManager.shared.haptic(.heavy)
            }
        case 21:
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                SFXManager.shared.playEnhanced(ActionSound.equipAncient, haptic: .heavy)
            }
        default: // 7, 14
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                SFXManager.shared.playEnhanced(ActionSound.equipParagon, haptic: .medium)
            }
        }
    }

    // MARK: - Countdown (yalnız kozmetik)

    /// Gün UTC'de devrildiyse (nextClaimAt geçti) taze veri çek — app hiç
    /// background'a gitmeden gece yarısını geçiren oturumlar için (denetim
    /// bulgusu #4; host'taki 60sn timer çağırır). Devrilme yoksa no-op.
    func refetchIfDayRolled(now: Date = Date()) {
        guard let remaining = secondsUntilNextClaim(now: now), remaining <= 0 else { return }
        fetch()
    }

    /// "Yarın 00:00 UTC"ye kalan — server saatine göre; sahne countdown pill'i için.
    func secondsUntilNextClaim(now: Date = Date()) -> TimeInterval? {
        guard let iso = home?.today?.nextClaimAt, let target = Self.iso.date(from: iso) else {
            return nil
        }
        return max(0, target.timeIntervalSince(now.addingTimeInterval(serverOffset)))
    }

    func countdownText(now: Date = Date()) -> String {
        guard let s = secondsUntilNextClaim(now: now) else { return "" }
        let total = Int(s)
        return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }
}
