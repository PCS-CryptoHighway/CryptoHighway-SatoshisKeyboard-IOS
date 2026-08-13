import Foundation
import SwiftUI

@MainActor
final class MainFlowRouter: ObservableObject {
    // MARK: - Properties
    @Published var activityPath: [Screen] = []
    @Published var lfaPath: [Screen] = []
    @Published var mainPath: [Screen] = []
    @Published var proPath: [Screen] = []
    /// 2026-08-14 — 5-buton navigatörünün 4. sekmesi (Leaderboards).
    /// Kendi yığını ŞART: `activePath` bu switch'ten seçiyor ve dalı
    /// eksik kalırsa push'lar GÖRÜNMEYEN yığına gider (bilinen bug sınıfı,
    /// MainTabView.swift:789-794 yorumunda yazılı).
    @Published var leaderboardsPath: [Screen] = []
    @Published var streakPath: [Screen] = []
    /// Plan §61 (2026-05-02) — Activity tab eklendi (sol-en-sol). Default
    /// landing Terminal (.main) — "oyunun merkezi terminal". Önceki default
    /// `.streak` (LFA hub) ikinci tab olarak kalmaya devam.
    @Published var activeTab: BottomTab = .main
    @Published var selectedBottomTab: BottomTab = .main
    @Published var terminalDeeplink: TerminalTab? = nil
    /// 2026-07-19 — Identity Lines / reveal kartından Terminal'e pair
    /// deep-link'i: baseItemCode buraya yazılır, NewTerminalView pairs
    /// yüklüyse hemen (değilse yüklenince) o pair'i seçer ve temizler.
    @Published var pendingPairItemCode: String? = nil
    @Published var selectedTerminalTab: TerminalTab = .store
    /// Plan §62 (2026-05-02) — Terminal'deyken Terminal tab'a tekrar tap →
    /// vm.isBuyMode toggle. Counter pattern (her artış bir toggle tetikler).
    @Published var terminalToggleTradeModeCounter: Int = 0
    /// Plan §66 (2026-05-02) — Pro'dayken Pro tab'a tekrar tap → selectedCoin
    /// cycle (BTC → ETH → SOL → BTC). CryptoView onChange handler counter
    /// her artışında bir sonraki coin'e geçer.
    @Published var proCoinCycleCounter: Int = 0

    /// 2026-05-04 — Pro tab tap'inde "sayfanın yukarısında değilse yukarı al"
    /// davranışı. Mevcut cycle (proCoinCycleCounter) işlevi korunur; bu
    /// counter ek olarak fire eder ve CryptoView ScrollViewReader proxy
    /// ile "top" anchor'a scroll yapar. Zaten en üstteyse no-op.
    @Published var proScrollToTopCounter: Int = 0

    /// 2026-05-05 — DailyChallenge'da "Take Today's Position" tuşuna basınca
    /// bu field set edilip Pro tab'a navigate edilir. CryptoView observe
    /// ediyor: set olduğunda selectedCoin offer.coin'e atanır, LongShortSheet
    /// otomatik açılır (side preset = ATTACK→short, REINFORCE→long), sonra
    /// field nil'e döner. User mevcut LongShortSheet UI'da pozisyonu özgürce
    /// edit edebilir (size / leverage / side hepsi değiştirilebilir).
    /// Barbell strategy aktif değilse showBarbellWarning tetiklenir.
    @Published var proPendingMarketOffer: MarketOffer? = nil

    /// 2026-05-03 — Pro tab seçili iken Main-Navigator Pro tuşunun rengi
    /// aktif coin'e göre değişir (BTC=orange, ETH=blue, SOL=purple).
    /// CryptoView selectedCoin'i bu state'e yazar; MainTabView .tint()
    /// computed property'si activeTab == .pro iken bu değere bakar.
    @Published var proSelectedCoin: String = "BTC"

    /// 2026-05-03 — Terminal tab seçili iken Main-Navigator Terminal tuşunun
    /// rengi BUY/SELL moduna göre değişir (BUY=yeşil, SELL=kırmızı).
    /// NewTerminalView vm.isBuyMode'u bu state'e yazar; MainTabView
    /// .tint() activeTab == .main iken bu değere bakar.
    @Published var terminalIsBuyMode: Bool = true

    /// Plan §59 — Page title (sol-üst, Top-Navigator'un YUKARISINDA gösterilir).
    /// Her sayfa onAppear'da `router.pageTitle = "X"` set eder; navigation
    /// pop'unda yeni sayfa override eder. Boş ise TopNavigatorBar render etmez.
    @Published var pageTitle: String = "LFA"

    /// Navigation push anında siyah ekran + back-chevron race condition'ı kapatır.
    /// GlobalLoadingOverlayHost bu flag'i observe eder → ReaderLoadingView render eder.
    @Published var isLoadingDestination: Bool = false
    private var loadingDismissTask: Task<Void, Never>?
    /// Chrome Dalga 1 — kurulu grace penceresinin oturumu; dismissNavLoading
    /// nil'ler → gecikmeli perde açılışı iptal olur (perde hiç görünmez).
    private var curtainArmedSession: Int?
    /// Her trigger için artan session id; safety-net dispatch'in eski session'a
    /// ait dismiss'i yeni push'un üstüne bindirmesini engeller.
    private var loadingSession: Int = 0

    private var activePath: [Screen] {
        get {
            switch activeTab {
            case .activity: return activityPath
            case .lfa: return lfaPath
            case .main: return mainPath
            case .pro: return proPath
            case .leaderboards: return leaderboardsPath
            case .streak: return streakPath
            }
        }
        set {
            switch activeTab {
            case .activity: activityPath = newValue
            case .lfa: lfaPath = newValue
            case .main: mainPath = newValue
            case .pro: proPath = newValue
            case .leaderboards: leaderboardsPath = newValue
            case .streak: streakPath = newValue
            }
        }
    }

    // MARK: - Destinations
    enum Screen: Hashable {
        case profile(context: PageContext)
        case accountInfo
        case wallet
        case trade
        case activity   // Side-Navigator'dan push edilen Activity hub
        case inventory
        case friends
        case settings
        case leaderBoard(context: PageContext)
        case maintenance(title: String?, description: String?)
        case notifications
        case signal
        case lfa
        case history
        case historyDetail(params: HistoryDetailParams)
        case pnlAnalysis
        case notificationsSettings
        case graphicsSettings
        case chooseLanguage
        case updatePassword
        case privacyPolicy
        case termsOfUse
        case terminalCaravan
        case lfaPlay
        case quantumForge
        case coinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil)
        case purchase(tab: PurchaseTab = .subscriptions)
        case lfaCoreSettings
        case lfaLaser   // Side-Navigator → Try-Train → passive income hub (memory glossary_lfa.md)
        case cryptoEquipment   // Activity > CryptoHighway slot → push (eski sheet `CryptoMarketEquipSection` yerine)
        case streakHub   // Plan §63 (2026-05-02) — LFA tab artık LFAGame; StreakHubView'a erişim Side-Navigator push'tan
        case tutorials  // Side-Navigator → Help → centralized tutorial hub
        case dailyChallenge   // Side-Navigator → Daily → Plan §16.3 modifier rotator
        case achievements     // Side-Navigator + Profile → milestone wall (client-side computed)
        case subscriptionStatus
        case showcaseManagement
        case userStats
        case rewards
        case highwayPass       // FAZ-3 — Season/Battle Pass otoban ekranı
        case liveEvents        // FAZ-4 — Live Events takvim
        case liveEventDetail(code: String) // FAZ-4 — event detay + leaderboard
        case vipStatus         // FAZ-5 — VIP Hub / durum
        case orderHub          // Community — Doctrine Orders aidiyet salonu
        case gamesHub          // Faz A — Activity > GAME MODULES → üç oyun vitrini
        case fightArenaGate    // Faz A — DŌJŌ giriş (kata merdiveni + Stance Chamber)
        case stanceChamber     // Faz A — duruş vitrini (MLBB skin-preview damarı)
    }

    // MARK: - Navigation Loading Overlay
    //
    // CHROME DALGA 1 (build 232) — PERDE ARTIK ŞARTLI.
    //
    // Eski hâl: HER push'ta perde (tam ekran Matrix Rain) KOŞULSUZ 450ms
    // gösteriliyordu — 46 rota × her geçiş. Ekran çoktan hazırken bile perde
    // duruyordu: oyunun en büyük takılma kaynağı ve DÜRÜST ihlali (hiçbir
    // şey yüklenmiyorken yükleme göstergesi). TopNavigatorBar'ın perdeyi
    // elle bastırması (dismissNavLoading çağrısı) yamaydı; kural buydu.
    //
    // Yeni hâl: perde hemen AÇILMAZ — 120ms grace penceresi kurulur. Hedef
    // ekran bu pencerede hazır sinyali verirse (PageTitleModifier.onAppear →
    // dismissNavLoading; 46 rotanın tamamını tek satır kurtarır) perde HİÇ
    // görünmez. 120ms altındaki perde zaten "geçiş" değil TİTREMEdir (HIG
    // hareket tabanı 100ms). Gerçekten bekleyenler (IAP/HighwayPass/
    // LiveEvents) extendLoading ile perdeyi KENDİLERİ çağırır — perde artık
    // geçiş süsü değil BEKLEME göstergesidir.
    func triggerNavLoading(durationMs: Int = 450) {
        loadingDismissTask?.cancel()
        loadingSession += 1
        let mySession = loadingSession
        // Ses/haptik ANINDA kalır — dokunuşa cevap hissi perdeye bağlı değil.
        SFXManager.shared.play(.tap, haptic: .light)
        curtainArmedSession = mySession
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(120)) { [weak self] in
            guard let self, self.curtainArmedSession == mySession else { return }
            self.showCurtainNow(durationMs: durationMs, session: mySession)
        }
    }

    /// Perdeyi GERÇEKTEN aç (grace penceresi doldu ya da destination bilerek
    /// bekletiyor). Otomatik sönüş + hard-cap emniyeti aynen korunur.
    private func showCurtainNow(durationMs: Int, session: Int) {
        isLoadingDestination = true
        loadingDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(durationMs) * 1_000_000)
            guard !Task.isCancelled else { return }
            isLoadingDestination = false
        }
        // Safety net — Task scheduler MainActor bloke olduğunda dismiss kuyruğa
        // alınamayabilir. Bağımsız main-queue dispatch ile en geç hard-cap'te
        // overlay zorla kapanır. session check'i, bu arada yeni bir push
        // başlamışsa onun overlay'ine dokunmamayı garanti eder.
        let capMs = max(durationMs + 1000, 1500)
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(capMs)) { [weak self] in
            guard let self, self.loadingSession == session else { return }
            self.isLoadingDestination = false
        }
    }

    /// Destination view'ın kendi async fetch'i için loading perdesi ister.
    /// Örn. PurchaseScreen IAP ürünlerini yüklerken çağırır. GRACE YOK —
    /// çağıran GERÇEKTEN beklediğini beyan ediyor; perde anında açılır
    /// (dürüst bekleme göstergesi).
    func extendLoading(durationMs: Int = 600) {
        loadingDismissTask?.cancel()
        loadingSession += 1
        curtainArmedSession = nil
        showCurtainNow(durationMs: durationMs, session: loadingSession)
    }

    /// Destination hazır sinyali — PageTitleModifier.onAppear her rotada
    /// çağırır: kurulmuş grace penceresi varsa iptal (perde hiç açılmaz),
    /// açık perde varsa kapanır.
    func dismissNavLoading() {
        curtainArmedSession = nil
        loadingDismissTask?.cancel()
        isLoadingDestination = false
    }

    // MARK: - Navigation Actions
    func pushProfile(context: PageContext) {
        if activePath.last == .profile(context: context) {
            return
        }
        triggerNavLoading()
        activePath.append(.profile(context: context))
    }

    func pushAccountInfo() {
        triggerNavLoading()
        activePath.append(.accountInfo)
    }

    func pushTrade() {
        triggerNavLoading()
        activePath.append(.trade)
    }

    /// 🔴 2026-08-14 — ARTIK PUSH DEĞİL, **SEKME SEÇİMİ**. Çökmenin kök nedeni buydu.
    ///
    /// KANIT (cihaz konsolu, `devicectl --console`, gerçek telefon):
    ///   `AmbientBreath.swift:75: Assertion failed:
    ///    'activity.heroRing' ekranında İKİNCİ sürücü — ekran başına BİR`
    ///   `App terminated due to signal 5.`
    ///
    /// ZİNCİR: 5-buton anatomisiyle Activity bir **sekme kökü** oldu. Ama bu
    /// fonksiyon onu hâlâ BAŞKA bir sekmenin yığınına PUSH ediyordu (yan menü,
    /// LFA çift-tık, deep-link, PulseLedger). SwiftUI `TabView` tüm sekme
    /// yığınlarını canlı tuttuğu için iki `ActivityView` örneği aynı anda
    /// monteli kalıyor → `CharacterHeroCard:387` iki kez `AmbientBreath`
    /// kaydediyor → Dalga-4 tekillik assert'i ateşliyor → uygulama kapanıyor.
    /// The Reader'ın tarifi birebir buydu: *"main navigatörü kullanırken
    /// sayfalar arasında geçiş yapmaya çalışırken oyun kapanıyor direkt."*
    ///
    /// Aynı ekranın İKİ EVİ olamaz. Activity'nin evi artık sekmedir; bu
    /// fonksiyon oraya **götürür**, ikinci bir kopya yaratmaz. Yan kazanç:
    /// yan menüdeki "Activity" satırı artık navigatörde gördüğün sekmeye
    /// iner — çift yüzey hissi de biter.
    ///
    /// `Screen.activity` destination'ı SİLİNMEDİ ([[feedback-transform-dont-delete]]):
    /// yığında kalmış eski girdiler hâlâ çizilebilsin diye duruyor; yeni
    /// girdi üreten yol kalmadı.
    func pushActivity() {
        // Zaten Activity sekmesinin kökündeysek hiçbir şey yapma (çift-tık
        // sözleşmesi bozulmasın).
        if activeTab == .activity && activityPath.isEmpty { return }
        // Tur DIŞINA: bu fonksiyon `tabBinding` setter'ından da çağrılıyor
        // (LFA çift-tık → `navigateToDepthScreen(.streak)`), yani SwiftUI'ın
        // güncelleme turunun içinden. Orada @Published yazmak "Modifying
        // state during view update" sınıfıdır.
        DispatchQueue.main.async {
            self.activityPath.removeAll()
            self.selectedBottomTab = .activity
            self.activeTab = .activity
        }
    }

    func pushWallet() {
        if activePath.last == .wallet {
            return
        }
        triggerNavLoading()
        activePath.append(.wallet)
    }

    func pushInventory() {
        if activePath.last == .inventory {
            return
        }
        triggerNavLoading()
        activePath.append(.inventory)
    }

    func pushFriends() {
        triggerNavLoading()
        activePath.append(.friends)
    }

    func pushSettings() {
        triggerNavLoading()
        activePath.append(.settings)
    }

    /// 2026-08-14 — AYNI SINIF, AYNI GÜN YAKALANDI (Activity'nin ikizi).
    ///
    /// 5-buton anatomisiyle `LeaderBoard(context: .lfa)` bir **sekme kökü**
    /// oldu. `.lfa` bağlamını ayrıca push etmek, aynı ekranın ikinci evini
    /// açar — Activity'de bu tam olarak çökmeye yol açtı (bkz. `pushActivity`).
    /// Burada henüz bir assert yok, yani "kanıtlı çökme" değil; ama yapı
    /// birebir aynı ve düzeltmesi bedava, o yüzden aynı turda kapanıyor
    /// ([[feedback-no-defer]]).
    ///
    /// AYRIM: yalnız **`.lfa`** sekmeye gider. Diğer bağlamlar (`.cryptoMarket`
    /// gibi) sekmenin GÖSTERMEDİĞİ bir tabloyu çizer — onlar push olarak
    /// kalır, yoksa oyuncuyu istemediği tabloya götürmüş oluruz.
    func pushLeaderBoard(context: PageContext) {
        if context == .lfa {
            if activeTab == .leaderboards && leaderboardsPath.isEmpty { return }
            DispatchQueue.main.async {
                self.leaderboardsPath.removeAll()
                self.selectedBottomTab = .leaderboards
                self.activeTab = .leaderboards
            }
            return
        }
        triggerNavLoading()
        activePath.append(.leaderBoard(context: context))
    }

    func pushMaintenance(title: String? = nil, description: String? = nil) {
        triggerNavLoading()
        activePath.append(.maintenance(title: title, description: description))
    }

    func pushNotificationsScreen() {
        triggerNavLoading()
        activePath.append(.notifications)
    }

    func pushSignal() {
        triggerNavLoading()
        activePath.append(.signal)
    }

    func pushLFA() {
        triggerNavLoading()
        activePath.append(.lfa)
    }

    func pushLFAPlay() {
        triggerNavLoading()
        activePath.append(.lfaPlay)
    }

    func pushHistoryView() {
        triggerNavLoading()
        activePath.append(.history)
    }

    func pushHistoryDetailView(params: HistoryDetailParams){
        triggerNavLoading()
        activePath.append(.historyDetail(params: params))
    }

    func pushPnlAnalysisView() {
        triggerNavLoading()
        activePath.append(.pnlAnalysis)
    }

    func pushNotificationsSettings(){
        triggerNavLoading()
        activePath.append(.notificationsSettings)
    }

    func pushGraphicsSettings(){
        triggerNavLoading()
        activePath.append(.graphicsSettings)
    }

    func pushChooseLanguage(){
        triggerNavLoading()
        activePath.append(.chooseLanguage)
    }

    func pushUpdatePassword(){
        triggerNavLoading()
        activePath.append(.updatePassword)
    }

    func pushPrivacyPolicy(){
        triggerNavLoading()
        activePath.append(.privacyPolicy)
    }

    func pushTermsOfUse(){
        triggerNavLoading()
        activePath.append(.termsOfUse)
    }

    func pushTerminalCaravan(){
        triggerNavLoading()
        activePath.append(.terminalCaravan)
    }

    func pushQuantumForge() {
        triggerNavLoading()
        activePath.append(.quantumForge)
    }

    func pushPurchase(tab: PurchaseTab = .subscriptions) {
        triggerNavLoading()
        activePath.append(.purchase(tab: tab))
    }

    func pushLFACoreSettings() {
        triggerNavLoading()
        activePath.append(.lfaCoreSettings)
    }

    func pushLFALaser() {
        triggerNavLoading()
        activePath.append(.lfaLaser)
    }

    func pushCryptoEquipment() {
        triggerNavLoading()
        activePath.append(.cryptoEquipment)
    }

    func pushStreakHub() {
        triggerNavLoading()
        activePath.append(.streakHub)
    }

    func pushTutorials() {
        triggerNavLoading()
        activePath.append(.tutorials)
    }

    func pushDailyChallenge() {
        triggerNavLoading()
        activePath.append(.dailyChallenge)
    }

    func pushAchievements() {
        triggerNavLoading()
        activePath.append(.achievements)
    }

    func pushSubscriptionStatus() {
        triggerNavLoading()
        activePath.append(.subscriptionStatus)
    }

    func pushShowcaseManagement() {
        triggerNavLoading()
        activePath.append(.showcaseManagement)
    }

    func pushUserStats() {
        triggerNavLoading()
        activePath.append(.userStats)
    }

    func pushRewards() {
        triggerNavLoading()
        activePath.append(.rewards)
    }

    func pushGamesHub() {
        triggerNavLoading()
        activePath.append(.gamesHub)
    }

    func pushHighwayPass() {
        triggerNavLoading()
        activePath.append(.highwayPass)
    }

    func pushLiveEvents() {
        triggerNavLoading()
        activePath.append(.liveEvents)
    }

    func pushLiveEventDetail(code: String) {
        triggerNavLoading()
        activePath.append(.liveEventDetail(code: code))
    }

    func pushVipStatus() {
        triggerNavLoading()
        activePath.append(.vipStatus)
    }

    func pushOrderHub() {
        // Denetim fix — dedup guard (standart desen): Convergence-victory
        // "ENTER THE HALL" CTA'sı Hub zaten üstteyken çift push yapmasın.
        if activePath.last == .orderHub { return }
        triggerNavLoading()
        activePath.append(.orderHub)
    }

    func pushFightArenaGate() {
        triggerNavLoading()
        activePath.append(.fightArenaGate)
    }

    func pushStanceChamber() {
        triggerNavLoading()
        activePath.append(.stanceChamber)
    }

    func pushCoinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil) {
        triggerNavLoading()
        activePath.append(.coinDetail(symbol: symbol, pairId: pairId, itemId: itemId))
    }

    func pop() {
        if !activePath.isEmpty {
            activePath.removeLast()
        }
    }

    func popToRoot() {
        activePath.removeAll()
    }

    func navigateToTerminal(_ tab: TerminalTab) {
        mainPath.removeAll()
        DispatchQueue.main.async {
            self.selectedBottomTab = .main
            self.activeTab = .main
            self.terminalDeeplink = tab
        }
    }

    // MARK: - View Builder
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        Group {
            switch screen {
            case .profile(let context): Profile(context: context)
            case .accountInfo: AccountInfo()
            case .wallet: Wallet()
            case .trade: Trade()
            case .activity: ActivityView()
            case .inventory: Inventory()
            case .friends: Friends()
            case .settings: Settings()
            case .leaderBoard(let context): LeaderBoard(context: context)
            case .maintenance(let title, let description):
                // N-11 (2026-08-11): `onRetry` verilmediği için `MaintenanceView`
                // `:56 if onRetry != nil` dalına hiç girmiyordu → ÇIKMAZ EKRAN,
                // tek çıkış geri jesti. Emsal `AppCoordinator.swift:158`.
                // Burada "yeniden dene" = ekrandan çık; router'a itilen bakım
                // ekranının arkasında zaten canlı bir yığın var.
                let retry: (@escaping (Bool) -> Void) -> Void = { [weak self] done in
                    self?.pop()
                    done(true)
                }
                if let title, let description {
                    MaintenanceView(title: title, description: description, onRetry: retry)
                } else {
                    MaintenanceView(onRetry: retry)
                }
            case .notifications: Notifications()
            // 2026-08-11 — ÖLÜ KONTROL KAPANDI. `onOpenMarket` BOŞ closure
            // geçiliyordu ve `Signal.swift:159` onu `SignalPositionsList`in
            // `onTapPosition`ına bağlıyor: yani ekrandaki AÇIK POZİSYONA
            // dokunmak hiçbir şey yapmıyordu. Dokunulabilir görünen ama
            // dokununca susan kontrol, oyuncuya "uygulama bozuk" dedirtir.
            //
            // Bu ekranın tek girişi sunucu push'u (`/signals` — üç şablon:
            // signal_created / signal_updated / signal_executed). Yani
            // oyuncu buraya BİLDİRİMLE geliyor, pozisyonuna dokunuyor ve
            // hiçbir yere gidemiyor. Pozisyonun evi Terminal'dir.
            case .signal: Signal(onOpenMarket: { [weak self] in
                self?.navigateToTerminal(.signal)
            })
            case .lfa: LFAPlayView()
            case .lfaPlay: LFAPlayView()
            case .history: HistoryView()
            case .historyDetail(let params): HistoryDetailView(params: params)
            case .pnlAnalysis: PnlAnalysisView()
            case .notificationsSettings: NotificationsSettingsView()
            case .graphicsSettings: GraphicsSettingsView()
            case .chooseLanguage: ChooseLanguageView()
            case .updatePassword: UpdatePasswordView()
            case .privacyPolicy: PrivacyPolicySheet()
            case .termsOfUse: TermsOfUseSheet()
            case .terminalCaravan: TerminalCaravanView()
            case .quantumForge: QuantumForgeView()
            case .coinDetail(let symbol, let pairId, let itemId): CoinDetailView(symbol: symbol, pairId: pairId, itemId: itemId)
            case .purchase(let tab): PurchaseScreen(selectedTab: tab)
            case .lfaCoreSettings: LFAGame()
            case .lfaLaser: LFALaserView()
            case .cryptoEquipment: CryptoEquipmentView()
            case .streakHub: StreakHubView()
            case .tutorials: TutorialHubView()
            case .dailyChallenge: DailyChallengeView()
            case .achievements: AchievementsView()
            case .subscriptionStatus: SubscriptionStatus()
            case .showcaseManagement: ShowcaseManagement()
            case .userStats: UserStats()
            case .rewards: RewardsView()
            case .highwayPass: HighwayPassView()
            case .liveEvents: LiveEventCalendarView()
            case .liveEventDetail(let code): LiveEventDetailView(code: code)
            case .vipStatus: VIPStatusView()
            case .orderHub: OrderHubView()
            case .gamesHub: GamesHubView()
            case .fightArenaGate: DojoGateView()
            case .stanceChamber: StanceChamberView()
            }
        }
        .navigationBarBackButtonHidden()
        .interactiveDismissDisabled(false)
    }
}
