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

extension Notification.Name {
    /// Daily Return sahnesi kapandı — opak sahne yüzünden ertelenen kutlamalar
    /// (AchievementCelebrationHost pendingPayload) bu eksende replay edilir.
    static let dailyReturnSceneDismissed = Notification.Name("dailyReturnSceneDismissed")
}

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
    /// MONEY IN — bekleyen TAÇ (sahne kapanışında patlar, in-scene burst'le
    /// çakışmasın). Kaynak: NADİR ardışık-dönüş streak milestone'u (rank 1-3) YA DA
    /// 28-günlük döngü APEX'i (gün 28, rank 0). streakGuard set ise en-yüksek-taçlanan
    /// UserDefaults'a yazılır. nil = bekleyen yok. Rank 6 reconcile: haftalık 7/14/21
    /// TAM taç ALMAZ (in-scene burst kalır — gold-standard: taç nadir).
    private struct PendingCrown { let title: String; let subtitle: String; let rank: Int; let streakGuard: Int? }
    private var pendingCrown: PendingCrown?

    /// Server saati − cihaz saati (fetch anında) — countdown server-authoritative.
    private var serverOffset: TimeInterval = 0

    /// Cold-start bildirim tap'i sahneyi açmak ister ama `home` henüz yüklü
    /// değilse kaynağı burada tutar; fetch tamamlanınca available guard'ıyla
    /// tek-atış açılır (yalnız notif deep-link yolu bu dalı kullanır).
    private var pendingPresentationSource: String?
    /// Denetim fix — pending damgası: fetch başarısız olup pending temizlenmezse
    /// saatler sonra alakasız bir fetch'te sahne aniden pop olmasın (60s bayatlar).
    private var pendingPresentationAt: Date = .distantPast

    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()
    private var lastFetch: Date?

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    // MARK: - Return Tenure Ledger (BİRİKİM — oturumlar-arası kalıcı dönüş hafızası)
    //
    // Ryu Etkisi — bu yüzey "oyuncu GİTTİ ve GERİ DÖNDÜ" ritüelidir; wave-1
    // gerçek-veri + çok-sinyal + anlatı getirdi ama tek eksik KALICI HAFIZAYDI.
    // Ledger her SERVER-ONAYLI claim'de +1 artar (istemci-tahmini DEĞİL) ve
    // UserDefaults'ta yaşar. streak KOPUNCA sıfırlanmaz — "Day 1" cezasını
    // oyuncunun tüm sadakat geçmişiyle telafi eder. İlk gözlemde gerçek TABANLA
    // (longest/current alt sınırı) seed edilir; asla abartmaz, yalnız artar.
    private static let ledgerKey = "dailyReturnLifetimeCount"
    private static let ledgerSeededKey = "dailyReturnLifetimeSeeded"

    /// Tüm zamanlar toplam dönüş (kalıcı; sahne footer'ı okur). Alt sınır —
    /// oyuncunun gerçek sadakatini asla abartmaz. wornSet gibi imperatif okunur.
    var lifetimeReturns: Int { UserDefaults.standard.integer(forKey: Self.ledgerKey) }

    /// İlk gözlemde gerçek TABANLA seed — veteran oyuncuya "1. dönüş" gösterme.
    /// claim ÖNCESİ home.streak: claimable iken current bugünü İÇERMEZ, o yüzden
    /// max(current, longest) geçerli bir alt sınırdır (veri yoksa seed YOK).
    private func seedLedgerIfNeeded(from streak: DailyReturnStreak?) {
        guard !UserDefaults.standard.bool(forKey: Self.ledgerSeededKey) else { return }
        guard let streak else { return }
        UserDefaults.standard.set(max(streak.current, streak.longest), forKey: Self.ledgerKey)
        UserDefaults.standard.set(true, forKey: Self.ledgerSeededKey)
    }

    /// Server-onaylı dönüşü kalıcı ledger'a işler. fetch'ten önce claim edilmiş
    /// nadir yol için (henüz seed yok) güvenli taban (current-1) yazar — post-claim
    /// current bugünü içerir, o yüzden -1 önceki dönüş alt sınırıdır.
    private func recordConfirmedReturn(newStreakCurrent: Int) {
        if !UserDefaults.standard.bool(forKey: Self.ledgerSeededKey) {
            UserDefaults.standard.set(max(0, newStreakCurrent - 1), forKey: Self.ledgerKey)
            UserDefaults.standard.set(true, forKey: Self.ledgerSeededKey)
        }
        let led = UserDefaults.standard.integer(forKey: Self.ledgerKey)
        UserDefaults.standard.set(led + 1, forKey: Self.ledgerKey)
    }

    // MARK: - Fetch

    /// Ekran görünümlerinde/foreground dönüşünde çağrılır — 60sn throttle.
    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        let n = sira.basla("home")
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
                guard let self, self.sira.yazar("home", n) else { return }
                self.home = response.data
                // BİRİKİM — ilk gözlemde ledger'ı gerçek streak tabanıyla seed et
                // (claim öncesi; veteran oyuncuya "1. dönüş" göstermemek için).
                self.seedLedgerIfNeeded(from: response.data.streak)
                if let serverNow = Self.iso.date(from: response.data.serverNow) {
                    self.serverOffset = serverNow.timeIntervalSinceNow
                }
                // B4 — 7 günlük seri mantra milestone'u (server-authoritative longest).
                if let longest = response.data.streak?.longest {
                    MantraVault.refreshStreakUnlock(longest: longest)
                }
                // Bekleyen bildirim-tap sunumu (cold-start) — home artık yüklü,
                // available guard'ıyla sahneyi aç (tek-atış).
                if let src = self.pendingPresentationSource {
                    self.pendingPresentationSource = nil
                    // Denetim fix — 60s'ten bayat pending DÜŞER (kullanıcı bildirime
                    // saat önce dokunduysa sahne şimdi aniden pop olmaz).
                    if Date().timeIntervalSince(self.pendingPresentationAt) <= 60 {
                        self.requestPresentation(source: src)
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Presentation

    /// Sahneyi açma isteği — available guard'lı; auto/manuel/deep-link hepsi buraya düşer.
    func requestPresentation(source: String) {
        // Cold-start bildirim tap'i: home henüz yoksa kaynağı sakla + fetch;
        // yüklenip available doğrulanınca fetch receiveValue burayı tekrar çağırır.
        guard let home else {
            pendingPresentationSource = source
            pendingPresentationAt = Date()  // denetim fix — bayatlama damgası
            fetch()
            return
        }
        guard home.available else { return }
        guard !isScenePresented else { return }
        // Denetim fix (build 206) — MANUEL yol (kart tap / bildirim tap) genişleyen
        // quietForAutoPresent'e (achievement/sideMenu/dojo kartları...) takılıp
        // SESSİZCE yutuluyordu; kullanıcının açık niyeti yalnız GERÇEK engelleyicilere
        // (omegatsu modalı + coachmark spotlight) tabi olmalı. Auto yol aynen quiet.
        let isManual = source == "activity_card" || source == "notif"
        if isManual {
            // Guard korunur (by-design) — yalnız sessizlik tek duyulur nabza
            // döner: "duyuldu, şu an değil" (toast YOK; Omegatsu/spotlight
            // ekranın sahibi — görsel yarış Overlay Exclusion'ı ihlal ederdi).
            guard !CelebrationExclusion.omegatsuActive,
                  !CelebrationExclusion.coachmarkActive else {
                HapticManager.fire(.warning)
                return
            }
        } else {
            guard CelebrationExclusion.quietForAutoPresent else { return }
        }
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
        // Denetim fix (HIGH) — sahne kapandı: opak sahne yüzünden ertelenen
        // achievement kutlaması (ör. haftalık Convergence zaferi) replay edilsin.
        NotificationCenter.default.post(name: .dailyReturnSceneDismissed, object: nil)
        // MONEY IN — bekleyen taç (streak sadakat VEYA döngü apex) sahne KAPANDIKÇA
        // patlar (in-scene burst'le çakışmaz). streakGuard varsa en-yüksek-taçlanan
        // yazılır (tek-atış). accentHex worn / amber (brandGold earned-only). Statü.
        if let c = pendingCrown {
            pendingCrown = nil
            if let g = c.streakGuard { UserDefaults.standard.set(g, forKey: "dailyReturnCrownedStreak") }
            let wornHex = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accentHex ?? Color.brandAmberHex
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                Self.postCrownWhenClear(PurchaseAscensionPayload(
                    title: c.title, subtitle: c.subtitle, accentHex: wornHex, rank: c.rank
                ))
            }
        }
    }

    /// Denetim fix (MEDIUM) — bekleyen taç, sahne kapanışında REPLAY EDİLEN bir
    /// achievement kutlamasının (ör. Convergence zaferi — sceneDismissed tam da
    /// onun replay tetikleyicisi) ÜSTÜNE binmesin: achievement aktifse sınırlı
    /// tekrar denemeyle bekle (5 × 1.2s), sonra yine de post et (taç kaybolmaz).
    private static func postCrownWhenClear(_ payload: PurchaseAscensionPayload, attempt: Int = 0) {
        if CelebrationExclusion.achievementActive && attempt < 5 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                postCrownWhenClear(payload, attempt: attempt + 1)
            }
            return
        }
        NotificationCenter.default.post(name: .purchaseAscension, object: payload)
    }

    // MARK: - Claim

    func claim() {
        // KARAR 53 (d): sunucunun reddedeceği toplama gönderilmez.
        guard !isClaiming, home?.today?.toplanabilir == true else { return }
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
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                    SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                    // Misafir köprüsü — mesaj bir çıkmaz değil: kapı
                    // LinkAccountSheet'e İLERLETİR (alert sözleşmesi).
                    if appError.code == .accountLinkRequired {
                        // `object` = duvarı açan yüzeyin adı (PK-surec-09) —
                        // etiketsiz post, dört rayı tek isimsiz sayıya düşürüp
                        // "hangi ray tıkandı"yı ölçülemez kılıyordu. Olay
                        // BURADA basılmaz: tek sayım noktası AccountLinkBridge.
                        NotificationCenter.default.post(
                            name: .presentAccountLink,
                            object: "daily_return"
                        )
                    }
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.apply(claimResult: response.data)
            }
            .store(in: &cancellables)
    }

    /// Claim cevabı otoritedir — home in-place güncellenir (yeniden fetch yok).
    private func apply(claimResult r: DailyReturnClaimResult) {
        // X162: talep cevabı, ondan önce çıkmış her `fetch`ten yenidir — uçuştaki eski
        // okuma `toplanabilir`i geri `true` yapmaz.
        sira.basla("home")
        if let serverNow = Self.iso.date(from: r.serverNow) {
            serverOffset = serverNow.timeIntervalSinceNow
        }

        if r.claimed {
            justClaimedDay = r.day
            // Return Tenure Ledger — SERVER-ONAYLI dönüş +1 (BİRİKİM). Yalnız
            // r.claimed dalı; alreadyClaimed'e girmez → çift sayım yok.
            recordConfirmedReturn(newStreakCurrent: r.streak.current)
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
            // Daily Return reset reminder — geri-dönüş için tek-atış local
            // bildirim. Tetik GERÇEK UTC reset (r.nextClaimAt); body server
            // gerçeğinden örülür (streak.current + nextCycleDay + yarının track
            // ödülü + kuşanılan Order unvanı). Toggle gate'li; izin yoksa sessiz
            // noop. removePending ile tek slot değiştirilir (her claim tazeler).
            let returnRemindersOn =
                (UserDefaults.standard.object(forKey: "dailyReturnRemindersEnabled") as? Bool) ?? true
            if returnRemindersOn {
                DailyReturnReminderScheduler.schedule(
                    nextClaimAt: r.nextClaimAt,
                    streakCurrent: r.streak.current,
                    nextCycleDay: r.nextCycleDay,
                    rewardHint: rewardHint(forCycleDay: r.nextCycleDay)
                )
            }
            playClaimCeremony(day: r.day, milestone: r.milestone)
            // MONEY IN — Ryu: sahne kapanışında TEK taç (streak > cycle önceliği).
            // (a) NADİR ardışık-dönüş milestone'u (30/60/100/200/365 KESİNTİSİZ) →
            //     sadakat tacı (rank streak ile; 100+/365 çekirdeğini taçlar). Guard:
            //     en yüksek taçlanan seri. (b) yoksa 28-günlük döngü APEX'i (gün 28)
            //     → hafif döngü-tamamlama tacı (rank 0). Haftalık 7/14/21 TAM taç
            //     ALMAZ (in-scene playClaimCeremony burst'ü kalır — gold-standard).
            let s = r.streak.current
            let crowned = UserDefaults.standard.integer(forKey: "dailyReturnCrownedStreak")
            if [30, 60, 100, 200, 365].contains(s), s > crowned {
                let rank = s >= 365 ? 3 : (s >= 100 ? 2 : 1)
                pendingCrown = PendingCrown(
                    title: AppLocale.t("daily.ms.vigil.title"), subtitle: AppLocale.plural("daily.ms.vigil.sub", s),
                    rank: rank, streakGuard: s
                )
            } else if r.day == 28, r.milestone {
                pendingCrown = PendingCrown(
                    title: AppLocale.t("daily.ms.circle.title"), subtitle: AppLocale.t("daily.ms.circle.sub"),
                    rank: 0, streakGuard: nil
                )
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
                nextClaimAt: r.nextClaimAt,
                rewardEligible: current.today?.rewardEligible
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

    // MARK: - Return Reset Reminder (geri-dönüş local notification)

    /// nextCycleDay'in track ödülünden kısa DÜRÜST metin ipucu — yalnız gerçek
    /// gold miktarı (item isimleri koda gömülü; yanlış etiketleme riski → atlanır).
    /// Track yoksa / gold 0 ise nil (bildirim ipucusuz kurulur).
    private func rewardHint(forCycleDay day: Int) -> String? {
        guard let entry = home?.track?.first(where: { $0.day == day }), entry.gold > 0
        else { return nil }
        return AppLocale.t("daily.waiting", entry.gold)
    }

    /// Ayarlardaki reminder toggle'ı AÇILINCA çağrılır — mevcut home'dan (bugün
    /// claim edilmişse) tek-atış reset reminder'ı yeniden kurar. Home yüklü
    /// değilse / bugün hâlâ claimable ise sessiz atlar (sonraki claim kurar).
    func rescheduleReturnReminderFromCurrentState() {
        guard let today = home?.today, today.claimed,
              let nextClaimAt = today.nextClaimAt,
              let streak = home?.streak else { return }
        let cycleCount = home?.track?.count ?? 28
        let nextCycleDay = (today.cycleDay % cycleCount) + 1
        DailyReturnReminderScheduler.schedule(
            nextClaimAt: nextClaimAt,
            streakCurrent: streak.current,
            nextCycleDay: nextCycleDay,
            rewardHint: rewardHint(forCycleDay: nextCycleDay)
        )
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
        return TimeWindow.sayac(Int(s))
    }

    /// `countdownText`in VoiceOver karşılığı (X347): aynı saniye, kısaltmasız.
    func countdownSesli(now: Date = Date()) -> String {
        guard let s = secondsUntilNextClaim(now: now) else { return "" }
        return TimeWindow.sesli(Int(s))
    }
}
