//
//  PulseLedger.swift
//  CryptoHighway
//
//  PULSE — "toplanacak sey" defteri (MLBB red-dot aginin RDL karsiligi).
//  TEK merkez client-side turetme: {key, count, rota}; yuzeyler yalniz okur.
//
//  Mimari kurallar (build 214 / ekonomi-guard):
//   • MainTabView kokune reaktif bag YOK — kok yalniz dusuk frekansli
//     @AppStorage("pulseActivityClaims") okur (lfaLastChainTs emsali);
//     watcher'lar bu sinifin ICINDE yasar (view-tree disi Combine).
//   • Kaynaklar server-authoritative alanlar; client kural UYDURMAZ
//     (available:false → SIFIR iz, dark-launch cift karanlik korunur).
//   • Satis yuzeyi (Offers/Founder/Purchase/Ads) deftere GIRMEZ — pulse
//     asla satin-almaya isaret eden aciliyet uretmez (ekonomi-guard #5).
//   • LFA temassiz: zincir-bitisi dongusu LFAViewModel'in ZATEN attigi
//     .gameActionPerformed sinyaline baglanir; LFA dosyalarina dokunulmaz.
//   • Yazim yalniz deger degisince (redundant-write guard).
//

import Combine
import Foundation
import UIKit

/// Tek "toplanacak sey" kaynagi — her key bir yuzeye ve tek-tik rotaya bagli.
enum PulseKey: String, CaseIterable {
    /// Daily Return bugunku odul claim-hazir (Activity karti / sahne).
    case dailyReturn
    /// Quest board'da completed && !claimed gorev(ler) (Activity seridi).
    case questBoard
    /// Highway Pass'te server `claimable` tier(lar) (SideMenu > Highway-Pass).
    case seasonTiers
    /// Katilabilir canli etkinlik: ACTIVE && !enrolled (SideMenu > Live-Events).
    case liveEventJoin

    /// Tek-tik varis — isaretin oturdugu yuzeyin KENDI tap'i bu rotayi zaten
    /// uygular (yeni gesture EKLENMEZ); programatik kullanim icin tanimli.
    @MainActor
    func route(_ router: MainFlowRouter) {
        switch self {
        case .dailyReturn, .questBoard:
            // OLU ROTA FIX — eski satirlar `.activity` tab'ina geciyordu, ama o
            // tab bar'dan kaldirilmis durumda (MainTabView `showActivityTab =
            // false`): defterin isaret ettigi yuzeyi kabuk kaldirmisti, cagri
            // SESSIZ NO-OP oluyordu. Activity artik push destination; canli
            // kullanicinin yolu da bu (MainTabView `navigateToDepthScreen`
            // → `router.pushActivity()`). Rota o TEK dogru varisa baglandi;
            // idempotent (ust uste cagri no-op) ve yeni gesture EKLENMEZ.
            router.pushActivity()
        case .seasonTiers:
            router.pushHighwayPass()
        case .liveEventJoin:
            router.pushLiveEvents()
        }
    }
}

@MainActor
final class PulseLedger: ObservableObject {
    static let shared = PulseLedger()

    /// Aktif sinyaller — yalniz count > 0 girer; yuzeyler `count(_:)` okur.
    @Published private(set) var signals: [PulseKey: Int] = [:]

    /// MainTabView Activity tab rozetinin anahtari.
    /// (MainTabView.swift'teki @AppStorage literal'i ile birebir ayni KALMALI.)
    static let activityBadgeKey = "pulseActivityClaims"

    private var cancellables = Set<AnyCancellable>()
    private var started = false

    private init() {}

    // MARK: - Yasam dongusu

    /// MainTabView.onAppear'dan TEK imperatif cagri (reaktif bag degil).
    /// Ikinci cagri no-op — abonelikler bir kez kurulur.
    func activate() {
        guard !started else { return }
        started = true

        // 1) Kaynak VM degisimi → debounce'lu recompute. Hepsi dusuk frekans:
        //    30-60s throttle'li fetch sonuclari + claim anlari.
        Publishers.MergeMany(
            DailyReturnViewModel.shared.objectWillChange.eraseToAnyPublisher(),
            QuestHomeViewModel.shared.objectWillChange.eraseToAnyPublisher(),
            HighwayPassViewModel.shared.objectWillChange.eraseToAnyPublisher(),
            LiveEventsViewModel.shared.objectWillChange.eraseToAnyPublisher()
        )
        .debounce(for: .milliseconds(350), scheduler: DispatchQueue.main)
        .sink { [weak self] _ in self?.recompute() }
        .store(in: &cancellables)

        // 2) "Cikista yeni sey" dongusu — MEVCUT sinyallere baglanir (yeni
        //    watcher view YOK): LFA zincir bitisi + tum claim akislari
        //    .gameActionPerformed atar; pozisyon kapanisi .positionClosed;
        //    Daily Return sahnesi kapanisi .dailyReturnSceneDismissed.
        for name: Notification.Name in [.gameActionPerformed, .positionClosed, .dailyReturnSceneDismissed] {
            NotificationCenter.default.publisher(for: name)
                .debounce(for: .seconds(1.0), scheduler: DispatchQueue.main)
                .sink { [weak self] _ in self?.refresh() }
                .store(in: &cancellables)
        }

        // 3) Gun donumu / foreground — VM throttle'lari firtinayi keser.
        for name in [UIApplication.willEnterForegroundNotification,
                     UIApplication.significantTimeChangeNotification] {
            NotificationCenter.default.publisher(for: name)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] _ in self?.refresh() }
                .store(in: &cancellables)
        }

        refresh()
        recompute()
    }

    /// Kaynaklari tazele — her VM kendi 30-60s throttle'ina sahip; bu cagri
    /// hicbir zaman istek firtinasi uretmez. Sonuclar geldikce (1) recompute eder.
    func refresh() {
        DailyReturnViewModel.shared.fetchIfStale()
        QuestHomeViewModel.shared.fetchIfStale()
        HighwayPassViewModel.shared.fetchIfStale()
        LiveEventsViewModel.shared.fetchIfStale()
    }

    // MARK: - Okuma

    func count(_ key: PulseKey) -> Int { signals[key] ?? 0 }

    /// Activity'ye katlanan claim sayisi (DailyReturn + Quest) —
    /// ekonomi-guard #1: birden cok sinyal TEK sayi rozetine katlanir.
    var activityFoldCount: Int { count(.dailyReturn) + count(.questBoard) }

    // MARK: - Turetme

    /// Server-authoritative alanlardan saf turetme. available:false olan
    /// kaynak SIFIR iz birakir (cift karanlik aynen korunur).
    private func recompute() {
        var next: [PulseKey: Int] = [:]

        // Daily Return — bugun claim-hazir (server `claimable`).
        if let home = DailyReturnViewModel.shared.home, home.available,
           home.today?.claimable == true {
            next[.dailyReturn] = 1
        }

        // Quest board — completed && !claimed (QuestStripView glow kosulunun
        // birebir aynisi; DTO'da ayri claimable alani yok).
        if let quests = QuestHomeViewModel.shared.home, quests.available {
            let ready = (quests.quests ?? []).filter { $0.completed && !$0.claimed }.count
            if ready > 0 { next[.questBoard] = ready }
        }

        // Highway Pass — server `claimable` tier sayisi.
        if let season = HighwayPassViewModel.shared.home, season.available {
            let ready = (season.tiers ?? []).filter(\.claimable).count
            if ready > 0 { next[.seasonTiers] = ready }
        }

        // Live Events — katilabilir etkinlik (kazanilmis degil → notice turu).
        if let cal = LiveEventsViewModel.shared.calendar, cal.available {
            let joinable = (cal.now ?? []).filter { $0.status == "ACTIVE" && !$0.enrolled }.count
            if joinable > 0 { next[.liveEventJoin] = joinable }
        }

        guard next != signals else { return }
        signals = next
        persistTabBadge()
    }

    /// Activity tab rozeti koprusu — MainTabView VM observe ETMEZ; yalniz bu
    /// dusuk frekansli anahtari okur. Redundant yazim guard'li.
    private func persistTabBadge() {
        let fold = activityFoldCount
        let defaults = UserDefaults.standard
        if defaults.integer(forKey: Self.activityBadgeKey) != fold {
            defaults.set(fold, forKey: Self.activityBadgeKey)
        }
    }
}
