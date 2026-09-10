//
//  MainTabView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import Combine
import SwiftUI

enum BottomTab: Equatable, Hashable {
    case ev      // KÖK — uygulama burada açılır (A.3). Vitrin'in flip karşılığı.
    case activity // VİTRİN — EV'in öteki yüzü; tek tuş ikisi arasında çevirir.
    case lfa     // Main-Navigator merkez tab — oyunun kalbi (LFAPlayView)
    case main    // Terminal — en sağda
    case pro
    case streak

    /// 🔴 İNİŞ YÜZEYİ — TEK KAYNAK.
    /// Hem görünen sekme (`MainTabView.selectedTab`) hem yönlendiricinin yığın
    /// seçicisi (`MainFlowRouter.activeTab` / `selectedBottomTab`) BURADAN doğar.
    /// İkisi ayrı ayrı yazıldığında oyuncu EV'e bakarken Terminal'in görünmeyen
    /// yığınına itiyordu (gerekçe: `MainFlowRouter.activeTab` başlığı).
    /// `iniş_tek_kaynak_guard` bu üç yerin ayrışmasını kırmızıya çevirir.
    static let landing: BottomTab = .ev
}

enum PageContext: String, CaseIterable, Equatable {
    case terminal
    case signal
    case cryptoMarket
    case lfa
    case rift
    case fall

    var icon: String { "swapButton" }
    var iconActive: String { "swapButtonActive" }
    var title: String { self.rawValue.capitalized }
}

struct MainTabView: View {
    @EnvironmentObject private var router: MainFlowRouter

    // Not: lfaStore observation'ı LFAOnegetsuOverlayHost ve LFAOmegatsuResultHost leaf'lerine
    // taşındı. MainTabView artık her LFA tap'inde re-render olmuyor (30 APS × kayıp).
    //
    // ═══ ÜÇ ABONELİK DAHA SÖKÜLDÜ (2026-08-22 · PK-teknik-02) ══════════════
    //
    // KUSUR: kökte BEŞ `@EnvironmentObject` vardı; üçü GÖZLENİYOR ama HİÇ
    // OKUNMUYORDU — kullanımlarının tamamı metot çağrısıydı:
    //   · `userVM`         (16 @Published) → yalnız `getUnreadNotificationCount()` ×2
    //   · `notificationsVM` (3 @Published) → yalnız `requestPermissionAndRegister(…)`
    //   · `coachmark`       (3 @Published) → yalnız `startIfNeeded(…)` ×2 +
    //                                        `updateAnchorFrames(…)`
    // Tek bir property okuması yoktu. Yani bu üç sınıfın HER yayını 1690
    // satırlık kökü ve altındaki ~20 overlay host'unu geçersiz kılıyor,
    // ekranda hiçbir şeyi değiştirmiyordu. `coachmark` en sinsisiydi:
    // `updateAnchorFrames` tur AKTİFKEN her scroll karesinde
    // `objectWillChange.send()` yolluyor → 120Hz bütçesinde kök her karede
    // yeniden değerlendiriliyordu.
    //
    // ÇÖZÜM İKİ YOLLU, ÇÜNKÜ SINIFLARIN SAHİPLİĞİ FARKLI:
    //   · `userVM` / `notificationsVM` → sınıfın kendisinde yayınsız
    //     `static shared` (bkz. o dosyaların başlıkları). Referans AÇILIŞTAN
    //     itibaren doludur; `onAppear` sırası hiçbir şeyi bekletmez.
    //   · `coachmark` → `CoachmarkBridge` (bu dosyanın sonunda). Emsal
    //     `OmegatsuTransparencyModifier`: modifier KENDİ
    //     `@EnvironmentObject`unu okur, yalnız modifier gövdesi yeniden
    //     değerlendirilir, kök gövdesi ELLENMEZ.
    //
    // KALANLAR MEŞRUDUR — ikisi de GERÇEK property okuyor:
    //   · `router`      → 83 kullanım (`router.activeTab` …)
    //   · `disclaimerVM` → `disclaimerVM.showFirstLaunchModal` (onChange + if)
    // Kuralı `tools/numbers/kok_gozlem_guard.py` çiviler: kökteki her
    // `@EnvironmentObject` EN AZ BİR property okumak ZORUNDA.
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @State private var showSidebar = false
    // 26.6 — push/pop zoom geçişinin TEK ad-uzayı; sabittir, gözlem açmaz.
    // Kaynak kartlar ve varış ekranları Environment'tan okur (ZoomGecisi.swift).
    @Namespace private var zoomNS
    @State private var showToast: Bool = false
    @State private var toastTitle: String = ""
    @State private var toastDeepLink: String = ""
    @State private var toastMessage: String = ""
    @State private var toastIcon: String = "info.circle.fill"
    @State private var toastColor: Color = .brand
    /// FIFO queue — Toast aktifken Barbell, Barbell aktifken Toast bu pending
    /// slot'larda bekler. Aktif notification dismiss'inden sonra sıradakini
    /// present eder. Maximinimalist: tek seferde tek sinyal.
    @State private var pendingToast: PendingToast? = nil
    @State private var pendingBarbell: PendingBarbell? = nil

    /// PK-teknik-02 (2026-08-22) — ikinci-dokunuş kapsülünün TETİĞİ.
    /// `coachmark.startIfNeeded(.secondTap)` eskiden burada, kökün kendi
    /// `@EnvironmentObject`u üzerinden çağrılıyordu; o abonelik söküldü.
    /// Koşul (hangi sekme + disclaimer engeli) KÖKTE kalır, çağrı
    /// `CoachmarkBridge` leaf'inde yapılır — token yalnız oyuncu ikinci kez
    /// dokunduğunda artar, yani turun kendi yayınları kökü artık ellemez.
    @State private var coachSecondTapToken: Int = 0

    // Barbell feedback
    @State private var showBarbellFeedback: Bool = false
    @State private var barbellFeedbackText: String = ""
    @State private var barbellFeedbackIcon: String = ""
    @State private var barbellFeedbackColor: Color = .brand

    @AppStorage("userThemePreference") private var themePreference: String = "dark"
    // DALGA 6 — kuşanılan doktrin (kök yalnız @AppStorage okur).
    @AppStorage("identityAmbienceLine") private var wornAmbienceRaw: String = ""
    // Plan §29.2 — show the Early Supporter welcome toast once per device.
    @AppStorage("earlySupporterToastShown") private var earlySupporterToastShown: Bool = false
    @State private var earlySupporterCancellable: AnyCancellable? = nil
    // Plan §29.4 — Streak tab "!" badge when today's chain is still pending.
    // Source: LFAOmegatsuResultHost writes lfaLastChainTs after every chain.
    // No signalVM observer needed (perf-safe: @AppStorage updates are rare).
    @AppStorage("lfaLastChainTs") private var lastChainTs: Double = 0
    @AppStorage("lfaLastChainStreak") private var lastChainStreak: Int = 0
    // PULSE — Activity tab'ina katlanan claim sayisi. Yazici: PulseLedger
    // (yalniz deger DEGISINCE yazar → dusuk frekans; lfaLastChainTs emsali).
    // MainTabView hicbir VM observe etmez (build 214 kurali korunur).
    // Anahtar literal'i PulseLedger.activityBadgeKey ile birebir aynidir.
    @AppStorage("pulseActivityClaims") private var activityPulseCount: Int = 0
    // İlk-oturum hook — brand-new kullanıcı sinyali (RootView onboarding
    // bitişinde `welcomeCarouselPending=true` yazar; carousel finish'te false)
    // + landing'in exactly-once bayrağı. İkisi birlikte: YALNIZ yeni oyuncu,
    // YALNIZ bir kez açılış tab'ını ilk-tap'e (LFAPlayView) indirir. Mevcut
    // kullanıcıda pending=false → tetiklenmez (sıfır regresyon).
    @AppStorage("welcomeCarouselPending") private var welcomeCarouselPending: Bool = false
    @AppStorage("firstSessionLanded") private var firstSessionLanded: Bool = false
    // N-22 — kapatılamaz disclaimer HENÜZ kabul edilmedi mi? `showFirstLaunchModal`
    // ile gate'lemek YETMEDİ: o `@Published`, `fetchDisclaimer()` içinde
    // set ediliyor ve kök `onAppear` ondan ÖNCE koşabiliyor (simülatörde
    // birebir gözlendi — izin alert'i yine metnin üstüne bindi). Bu anahtar
    // `DisclaimerViewModel.hasSeenKey` ile BİREBİR aynı ve UserDefaults'tan
    // SENKRON okunur → yarış yapısal olarak imkânsız.
    @AppStorage("hasSeenFirstLaunchDisclaimer") private var hasSeenDisclaimer: Bool = false

    /// `app_open` mükerrerlik kilidi — süreç ömrü boyunca tek atış.
    /// (LFAPlayView'daki `Self.dojoRitualShownThisSession` ile aynı desen.)
    private static var appOpenTracked = false

    /// ÖLÇÜM ALTYAPISI (`-uiProbe` / `-fbCustomToken` ile aynı sınıf, DEBUG-only).
    ///
    /// Sistem bildirim-izni alert'i simülatörde programatik olarak kapatılamaz
    /// (`simctl privacy` bu servisi desteklemiyor) ve ekranı kaplayarak görsel
    /// karne çekimini imkânsız kılıyor. `-noPushPrompt` yalnız SORUYU bastırır;
    /// izin durumu, cihaz kaydı ve Release davranışı DEĞİŞMEZ.
    /// Release'e derlenmez → yayın build'inde sabit `false`.
    private static var pushPromptSuppressed: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-noPushPrompt")
        #else
        return false
        #endif
    }()

    /// `true` when the user has an active streak but hasn't completed
    /// today's Omegatsu yet — show "!" badge on the Streak tab.
    private var streakAtRisk: Bool {
        guard lastChainStreak > 0, lastChainTs > 0 else { return false }
        let last = Date(timeIntervalSince1970: lastChainTs)
        // K1 (2026-08-12) — `Calendar.current.isDateInToday` CİHAZIN yerel
        // gününü sorar; sunucu günü 00:00 UTC'de keser. Türkiye'de 3 saat
        // fark var ve bu rozet oyunun BİRİNCİL "bugün oyna" sinyali.
        //
        // Kırığın bedeli: 02:00 TRT'de zincir yapan oyuncu (UTC'de DÜN)
        // ertesi gün boyunca rozeti GÖRMÜYOR — uygulama "her şey yolunda"
        // diyor, sunucu serinin bugün beslenmediğini biliyor, ve seri
        // sessizce kırılıyor. Oyunun tek satın alınamayan ekseni, bir
        // saat dilimi hatasıyla siliniyordu.
        //
        // Aynı hatanın kardeşi `StreakHubView.computeActivityPhase`teydi;
        // ikisi de tek kaynağa bağlandı (`DayClock`).
        return DayClock.utcDayDifference(from: last) > 0
    }

    /// PULSE — tab bar'da her an TEK rozet (ekonomi-guard #1), oncelik
    /// TERSINE CEVRILDI (sinyal agi adim 3, 2026-08-08): claim sayisi VARSA
    /// SAYI gosterilir; "!" yalniz toplanacak sey yokken konusur.
    ///
    /// Eski hal tam tersiydi ve tam da yanlis kisiyi cezalandiriyordu:
    /// gunlerdir gelmeyen oyuncu streakAtRisk=true ile acar, onu bekleyen
    /// 3 claim'i HIC goremez, yalniz "!" gorurdu — odul yerine odev.
    /// Kanon: kirmizi nokta "burada TOPLANACAK sey var mi" sorusuna cevap
    /// verir; claim kazanilmis-garantili degerdir, streak ise cozulmemis
    /// bir gorev. Odul gorevden once gelir. "!" kaybolmaz: sayiya tiklayan
    /// Activity'ye iner, LFACore zaten oradadir — topla-sonra-oyna dongusu
    /// kendini kapatir.
    private var activityPulseText: String? {
        if activityPulseCount > 0 { return "\(min(activityPulseCount, 9))" }
        return streakAtRisk ? "!" : nil
    }
    var selectedColorScheme: ColorScheme? {
        switch themePreference {
        case "dark": return .dark
        case "light": return .light
        default: return nil
        }
    }

    var tabBarStaticHeight: CGFloat { normalizeHeight(65) }

    /// Default LFA tab — Main-Navigator merkez "oyunun kalbi".
    /// 2026-05-02 — Activity tab eklendi (sol-en-sol). Default landing
    /// Terminal (.main) — kullanıcı "oyunun merkezi terminal" dedi.
    /// İlk-oturum istisnası: brand-new oyuncu (welcomeCarouselPending) oyunu ilk
    /// kez açtığında onAppear bu değeri BİR defalık `.streak`e (LFAPlayView)
    /// çevirir (firstSessionLanded exactly-once). 2. oturumdan itibaren `.main`
    /// korunur; tab bar ile çıkış her an serbest — zorlama huni yok.
    /// A.3 — VARSAYILAN İNİŞ ARTIK EV. Eski değer `.main` (Terminal) idi:
    /// oyuncu doğrudan mağazanın ortasına düşüyordu. Yeni anatomide uygulama
    /// EŞİKTE açılır; odalara EV'den inilir.
    /// Değer ELLE yazılmaz — `BottomTab.landing` tek kaynaktır (bkz. oradaki
    /// gerekçe: iki yerde ayrı yazılınca oyuncu görünmeyen yığına itiyordu).
    /// 🔴 GÖRÜNEN YÜZEY TEK KAYNAKTAN OKUNUR — `router.selectedBottomTab`.
    ///
    /// KAPATILAN KUSUR (2026-08-30, ölçümle bulundu): burada ayrıca bir
    /// `@State selectedTab` kopyası vardı. Tuşlar BASILIYOR, eylemler
    /// KOŞUYOR (paylaşılan nesneye yazılan iz bunu kanıtladı) ama
    /// `selectedTab = hedef` yazısı TUTMUYORDU — ekran değişmiyordu.
    /// Bütün gün "tuşlar çalışmıyor" diye kovalanan şey buydu: yazı,
    /// görünümün yaşamayan bir kopyasına gidiyordu.
    ///
    /// Çözüm kopyayı KALDIRMAK: yüzey bilgisi zaten yönlendiricinin malı
    /// (`activeTab` yığını seçer, `selectedBottomTab` görüneni söyler).
    /// İki yerde tutmak, bugün üç ayrı kusurun kaynağıydı.
    private var selectedTab: BottomTab { router.selectedBottomTab }

    /// TEST KANCASI (DEBUG) — `-inis oda|terminal|market|vitrin`.
    /// Aletin kör olmadığını kanıtlamak için oyunun KENDİ tuşuna basmak
    /// gerekiyor, o da bir odada. Üretim yolu değişmez.
    static func inisYuzeyi() -> BottomTab {
#if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-inis"), a.indices.contains(i + 1) {
            switch a[i + 1] {
            case "oda": return .streak
            case "terminal": return .main
            case "market": return .pro
            case "vitrin": return .activity
            default: break
            }
        }
#endif
        return .landing
    }

    /// Yüzeyi DEĞİŞTİR — tek kapı. Yığın seçici ile görünen yüzey birlikte yazılır.
    private func yuzeyYaz(_ t: BottomTab) {
        router.activeTab = t
        router.selectedBottomTab = t
    }
#if DEBUG
    /// A.1 KANIT KAPISI (DEBUG-only) — `-uiProbe ev` ile EV ekranı tam ekran
    /// açılır. Üretim yolu DEĞİŞMEZ: EV'in gerçek rotası ve varsayılan iniş
    /// A.3'ün işi. Bu kapı yalnız "ekran gerçekten çiziliyor mu" sorusunu
    /// SAYIYLA değil GÖZLE cevaplamak için var (probe izi doktrini: bir rota
    /// sessizce çalışmadığında kare PERDE gösterir — aletin en pahalı yalanı).
    @State private var evProbe: Bool = false
#endif
    /// A.2 — DŌJŌ KİLİDİ. Basılı tut ile açılır/kapanır. Açıkken tuş ve
    /// kaydırma gezinme YAPMAZ: oyuncu odaya kapanmıştır. Kaza önlemi değil,
    /// TAAHHÜTtür (TME'nin navigasyona işlenmiş hâli).
    @State private var dojoLocked: Bool = false
    @State private var lastTabTapTime: Date = .distantPast
    @State private var lastTappedTab: BottomTab? = nil

    // Child view'ler (LFAPlayView gibi) `.preference(DisableTabSwipeKey, true)`
    // ile yatay tab swipe'ını kapatır. Tap-frequency hot path'inde yanlışlıkla
    // tab değiştirilmesini engeller.
    @State private var disableTabSwipe: Bool = false

    // CryptoMarket (Pro) tab visibility flag.
    /// Plan §60 PASS 5 (2026-04-27) — Pro tab AKTİVASYON. User direktifi:
    /// "aktiflestir". LongShortSheet `createOrder` request body'si
    /// ATTACK/REINFORCE'a backward-compat çevrildi (legacy + yeni backend
    /// her ikisi de accept eder); Market.swift close button'ları zaten
    /// ATTACK/REINFORCE; SideFormatter UI display'ini Long/Short'a unify
    /// eder backend response form bağımsız. Backend §57 PASS 1 deploy
    /// state'i bilinmiyor — deploy edildiyse z.preprocess çalışır, edilmediyse
    /// legacy z.nativeEnum yine ATTACK/REINFORCE accept ediyor → her iki
    /// durumda Pro tab functional. Pozisyon açma/kapama path'leri canlı.
    private let showProTab = true
    /// Plan §44 (2026-04-27) — LFA dedicated tap tab kaldırıldı. Streak hub
    /// "LFA" label'ıyla tek anchor; LFAPlayView'a Side-Navigator + StreakHub
    /// "Play to continue streak" CTA + LFACore Activity tap üzerinden push
    /// erişim korunur. Tab bar 2 tab gözükür: [LFA (eski Streak) | Terminal].
    /// Pro post-launch v1.1 açılınca 3. tab olarak sağa girer.
    private let showLfaTab = false
    // `showActivityTab = false` sabiti SİLİNDİ (omurga inişi, 2026-09-11): VİTRİN (Activity)
    // artık EV'in öteki yüzü olarak KAYITLI bir sekme (`.tag(BottomTab.activity)`, tek tuşla
    // geçilir). Sabit kalsaydı L2 eşik nöbeti haklı olarak "kapalı sekmeye rota" derdi —
    // bayat bir bayrak, açık bir kapıyı kapalı gösteriyordu.

    /// TALEP-50 çivisi (tab_gorunurluk_guard): Activity bir SEKME ÇUBUĞU DÜĞMESİ değildir — 5-buton
    /// denemesi Reader kararıyla geri alındı. Omurga inişinde (2026-09-11) çubuk zaten ÇİZİLMİYOR (A.2);
    /// VİTRİN, EV'in öteki yüzü olarak `.tag(BottomTab.activity)` ile KAYITLI ve tek tuşla geçilir.
    /// Bayrak `false` kalır (düğme yok); kapalılığı L2 eşik nöbeti bayraktan değil KAYITTAN okur.
    private let showActivityTab = false

    // Streak tab: günde en az 1 LFA Chain Complete = 1 streak.
    private let showStreakTab = true

    /// 2026-05-03 — Main-Navigator dinamik tint, aktif tab + ilgili state'e
    /// göre renk alır (TabView .tint() animated geçer):
    ///   • Pro tab + coin → BTC orange / ETH blue / SOL purple
    ///   • Terminal tab + mode → BUY yeşil / SELL kırmızı (TerminalActionPanel
    ///     button rengiyle bire bir; tab + button tek görsel sinyal)
    ///   • Diğer tab'larda → brand cyan
    /// Maximinimalist tokens (Color.swift): coinBTC/ETH/SOL + brandGreen/Red.
    /// Hardcoded hex'ler kaldırıldı; aynı renkler, tek dilden.
    private var currentTabTint: Color {
        switch router.activeTab {
        case .pro:
            switch router.proSelectedCoin {
            case "BTC": return .coinBTC
            case "ETH": return .coinETH
            case "SOL": return .coinSOL
            default:    return .brandTunes400
            }
        case .main:
            return router.terminalIsBuyMode ? .brandGreen : .brandRed
        default:
            // CHROME DALGA 6 — native TabView'ın tek bedava kazancı: kuşanılan
            // doktrin varsa nötr tab'larda tint kimlik rengidir. VERİ RENGİ
            // KİMLİĞİ YENER (pro coin + terminal BUY/SELL dalları yukarıda —
            // switch sırası zaten koruyor). Kök @AppStorage-yalnız kuralına
            // uygun (AttributeGraph dersi): yeni reaktif kaynak YOK.
            if let worn = IdentitySet(rawValue: wornAmbienceRaw) {
                return worn.accent
            }
            return .brandTunes400
        }
    }

    private var tabBinding: Binding<BottomTab> {
        Binding(
            get: { selectedTab },
            set: { newTab in
                // ═══ L3 · YÖN-ÖLÇEKLİ GEÇİŞ (doktrin §2.7) ═══════════════
                //
                // Zincir LFA( ItemTerminal( CryptoMarket ) ): soldan sağa
                // gitmek İÇERİ girmektir. Haptik bunu söyler — içeri
                // `.medium`, dışarı `.light`. "İçeri gitmek daha çok tutar."
                //
                // ⚠ Doktrin tablosu bunu "ERTELENDİ — MainTabView koruma
                // listesinde" diye işaretlemişti. Koruma kuralı (build 214)
                // MainTabView kökünde YENİ REAKTİF KAYNAK yasaklar; burası
                // bir `set` kapanışı, `zincirSirasi` saf bir sabit ve
                // `selectedTab` zaten var olan `@State`. Yani kural
                // ÇİĞNENMİYOR — erteleme bir tedbirdi, bir veto değil.
                // ⚠ YENİ SES ASSETİ YOK (MONEY IN): var olan haptik motoru.
                // 🔒 Nöbet: tools/perf/yon_haptigi_guard.py
                let zincirSirasi: [BottomTab] = [.activity, .streak, .lfa, .main, .pro]
                let eski = zincirSirasi.firstIndex(of: selectedTab)
                let yeni = zincirSirasi.firstIndex(of: newTab)
                if let e = eski, let y = yeni, y != e {
                    hapticFeedback(style: y > e ? .medium : .light)
                } else {
                    hapticFeedback()
                }
                let now = Date()
                let isDoubleTap = (newTab == lastTappedTab) && (now.timeIntervalSince(lastTabTapTime) < 0.4)
                lastTabTapTime = now
                lastTappedTab = newTab
                // TALEP-56 gözlem aleti — sekme değişimi (çift-tık ayrı olay değil, aynı kapı).
                if newTab != selectedTab {
                    FunnelTelemetry.shared.navTap(kaynak: "tabbar", hedef: String(describing: newTab))
                }

                let isAtRoot: Bool = {
                    switch newTab {
                    // C-15 MÜHÜR (2026-08-14): 3-sekmeli düzende `.activity` ve
                    // `.lfa` SEKME DEĞİL (showActivityTab/showLfaTab = false) —
                    // bu dallar bugün erişilemez. SİLİNMEDİ: 5-buton denemesi
                    // (`0d55508`→revert) sekmeleri geri getirirse dallar hazır;
                    // o gün pushActivity iki-ev dersi (fc047e0) da geri gelir.
                    case .ev: return router.evPath.isEmpty
                    case .activity: return router.activityPath.isEmpty
                    case .lfa: return router.lfaPath.isEmpty
                    case .main: return router.mainPath.isEmpty
                    case .pro: return router.proPath.isEmpty
                    case .streak: return router.streakPath.isEmpty
                    }
                }()

                if newTab == selectedTab {
                    if isDoubleTap || isAtRoot {
                        // Double-tap or already at root+top → go to depth screen
                        navigateToDepthScreen(for: newTab)
                    } else {
                        // Same tab, scroll to top + refresh
                        router.popToRoot()
                    }
                } else {
                    SFXManager.shared.playEnhanced(ActionSound.tab)
                    AnalyticsManager.shared.track("screen_view", props: ["tab": String(describing: newTab)])
                    yuzeyYaz(newTab)
                    router.activeTab = newTab
                    router.selectedBottomTab = newTab
                    router.popToRoot()
                }
            }
        )
    }

    // MARK: - A.2 · ESC KURALI

    /// TEK TUŞ — BAS. İşlevi asla değişmez:
    ///   · EV'de değilsen  → EV'e döner (hangi odada olursan ol).
    ///   · EV'deysen       → VİTRİN'e çevirir.
    ///   · Zaten o kökteysen ve yığın doluysa → köke kadar çıkar (yenile).
    /// Kilitliyken hiçbir şey yapmaz. Reddedişin SESİ ve HİSSİ madalyonun kendi
    /// gövdesindedir — bu fonksiyon yalnız GEZİNMEden sorumludur.
    ///
    /// ÜÇ DUYUNUN TAMAMI NİYE BİLEŞENDE: `MainTabView` içinde haptikli bir ses
    /// çağrısı bulundurmak, ±24 satır ötedeki MÜHÜRLÜ haptiksiz sekme sesini
    /// (`ActionSound.tab`) nöbetin gözünde "artık haptikli" gösteriyordu — o mühür
    /// bilinçli bir karardır ("şerit titremez"). Hissi dokunulan yere taşımak
    /// hem mührü korur hem doğru sınırı çizer: bileşen HİSSİ, kök GEZİNMEYİ tutar.
    private func escTapped() {
        guard !dojoLocked else { return }

        let hedef: BottomTab = (selectedTab == .ev) ? .activity : .ev

        if selectedTab == hedef {
            // Aynı yüzeydeyiz — yığını köke çek (başa kaydır/yenile).
            router.popToRoot()
            return
        }

        // Odadan çıkarken o odanın yığını KÖKE çekilir: geri dönüldüğünde
        // oyuncu yarım kalmış bir derinliğin ortasında uyanmaz.
        router.popToRoot()
        yuzeyYaz(hedef)
        AnalyticsManager.shared.track("screen_view", props: ["tab": String(describing: hedef)])
    }

    /// TEK TUŞ — BASILI TUT. DŌJŌ KİLİDİ'ni çevirir.
    /// Kilidin sesi/hissi de madalyonda (yukarıdaki gerekçe); burada yalnız hâl.
    private func toggleDojoLock() {
        withAnimation(RDLMotion.honest(RDLMotion.state, travel: false)) {
            dojoLocked.toggle()
        }
    }

    // MARK: - MATRUŞKA — halkalar arası geçiş
    //
    // NİYE `NavigationStack` PUSH'U DEĞİL, YÜZEY GEÇİŞİ:
    // Odalar (LFA · Terminal · Market) canlı oyunda ZATEN ayrı yüzeyler olarak
    // yaşıyor ve o geçiş yolu ÇALIŞIYOR (tek tuş de aynı yolu kullanıyor).
    // Matruşkanın vaadi "geri bir üst halkaya çıkar"dır; bunu yüzey sırasıyla
    // vermek, çalışan bir mekanizmanın üstüne kurmak demek. Yığın push'una
    // geçiş ayrı bir adımdır ve odaların gövdesine dokunmayı gerektirir.

    /// Halka sırası — dıştan içe. EV kök, sonra üç oda.
    private static let halkalar: [BottomTab] = [.ev, .streak, .main, .pro]

    private func halkaAdi(_ t: BottomTab) -> String {
        switch t {
        case .ev: return "EV"
        case .streak, .lfa: return "ODA"
        case .main: return "TERMINAL"
        case .pro: return "MARKET"
        case .activity: return "VİTRİN"
        }
    }

    /// O yüzeyin üst barı ne göstersin? EV ve VİTRİN bar taşımaz.
    private func halkaBilgisi(_ t: BottomTab) -> (ust: String?, alt: String?, baslik: String)? {
        guard let i = Self.halkalar.firstIndex(of: t), i > 0 else { return nil }
        let ust = halkaAdi(Self.halkalar[i - 1])
        // TERMİNAL'in alt kapısı ÜST BARDA DEĞİL, altta (CRYPTOMARKET barı).
        let alt: String? = (t == .main) ? nil
            : (i + 1 < Self.halkalar.count ? halkaAdi(Self.halkalar[i + 1]) : "PRO")
        return (ust, alt, halkaAdi(t))
    }

    /// Bir halka YUKARI (geri) — matruşka katman katman çıkar, atlama yok.
    private func halkaYukari() {
        guard let i = Self.halkalar.firstIndex(of: selectedTab), i > 0 else { return }
        yuzeyeGec(Self.halkalar[i - 1])
    }

    /// Bir halka AŞAĞI (ileri).
    private func halkaAsagi() {
        guard let i = Self.halkalar.firstIndex(of: selectedTab),
              i + 1 < Self.halkalar.count else { return }
        yuzeyeGec(Self.halkalar[i + 1])
    }

    /// Yüzey geçişi — üçlü BİRLİKTE yazılır (görünen sekme, yığın seçici, yayın).
    /// Ayrı yazmak, ekranın bir yüzeyi gösterip itmelerin başka yığına gitmesine
    /// yol açıyordu; o kusurun bedeli ödendi.
    func yuzeyeGec(_ hedef: BottomTab) {
        guard !dojoLocked else { return }
        guard selectedTab != hedef else { return }
        router.popToRoot()
        yuzeyYaz(hedef)
        AnalyticsManager.shared.track("screen_view", props: ["tab": String(describing: hedef)])
    }

    /// Odanın kendi ağacına takılacak halka barı.
    @ViewBuilder
    func halkaBariIcin(_ yuzey: BottomTab) -> some View {
        if let h = halkaBilgisi(yuzey) {
            HalkaBar(
                ustHalka: h.ust, altHalka: h.alt, baslik: h.baslik,
                onGeri: { yuzeyeGec(birUst(yuzey)) },
                onIleri: { yuzeyeGec(birAlt(yuzey)) }
            )
        }
    }

    private func birUst(_ t: BottomTab) -> BottomTab {
        guard let i = Self.halkalar.firstIndex(of: t), i > 0 else { return .ev }
        return Self.halkalar[i - 1]
    }

    private func birAlt(_ t: BottomTab) -> BottomTab {
        guard let i = Self.halkalar.firstIndex(of: t),
              i + 1 < Self.halkalar.count else { return t }
        return Self.halkalar[i + 1]
    }

    /// Same-tab tap actions
    private func navigateToDepthScreen(for tab: BottomTab) {
        // ADIM-6 kapsül — oyuncu İLK ikinci-tap'ini az önce yaptı: üç görünmez
        // davranış (LFA→Hub · Terminal toggle · Pro cycle) bir kez adlanır.
        // .activity (drawer) ve ölü .lfa dalı tetiklemez; done-flag motorda.
        if tab == .main || tab == .pro || tab == .streak,
           !CelebrationExclusion.firstLaunchDisclaimerBlocking {
            // PK-teknik-02 — koşul burada, çağrı `CoachmarkBridge`de.
            // Kök artık TutorialCoordinator'ı GÖZLEMİYOR (bkz. :34 başlığı).
            coachSecondTapToken += 1
        }
        switch tab {
        case .ev:
            // EV'in derinliği YOKTUR — eşiktir. İkinci dokunuş bir yere daha
            // götürmez; oyunun kendisi kartın içindedir (InstantComboView).
            // Boş dal bilinçli: burada bir şey yapmak EV'i dashboard'laştırır.
            break
        case .activity:
            showSidebar = true
        case .lfa:
            // LFA tab zaten oyun — double-tap LFACore Settings (item equip + badges) açar.
            router.pushLFACoreSettings()
        case .main:
            // Plan §62 (2026-05-02) — Terminal'deyken tekrar tap → BUY/SELL
            // toggle. Her tap'te sürekli toggle. NewTerminalView observer
            // bu counter'ı izler ve `vm.isBuyMode.toggle()` çağırır.
            router.terminalToggleTradeModeCounter += 1
        case .pro:
            // Plan §66 (2026-05-02) — Pro'dayken tekrar tap → selectedCoin
            // cycle (BTC → ETH → SOL → BTC). CryptoView observer counter'ı
            // izler; her artış bir sonraki coin'e geçer + chart yeniden
            // fetch olur. Eski popToRoot() davranışı kaldırıldı (zaten
            // root'tan başka yere push yok).
            // 2026-05-04 — User: "ayni islevini korurken uzerine bir de
            // eger sayfanin yukarisinda degilse sayfayi yukari alsin".
            // Cycle korunur, ek olarak scroll-to-top fire edilir.
            router.proScrollToTopCounter += 1
            router.proCoinCycleCounter += 1
        case .streak:
            // 2026-05-02 (yeni direktif) — "LFA'dayken LFA'ya tıklayınca
            // Activity ekranı açılacak." LFA tab artık sol-en-sol; tek-tap
            // LFAPlayView (gameplay), tab içindeyken tekrar tap → Activity
            // (oyuncunun "bana ait" hub sayfası). StreakHub erişimi
            // Side-Navigator > "LFA Hub" üzerinden korunur.
            router.pushActivity()
        }
    }

    /// ODALARIN yığın taşıyıcısı. EV burada DEĞİL — gerekçe yukarıda.
    /// 7.20 — yüzey (EV ya da TabView) + kabuk şeridi, DİKEY kardeş: sayfa şeridin
    /// üstünde biter. `openSidebar` kapaması yüzeye uygulanır (şeride değil).
    @ViewBuilder
    private var yuzeyVeSerit: some View {
        VStack(spacing: 0) {
            YuzeyKabi {
                if router.selectedBottomTab == .ev {
                    // EV artık İTMİYOR — matruşkanın halkaları YÜZEY GEÇİŞİYLE
                    // dolaşılıyor (oyunun zaten çalışan yolu). Bu yüzden EV'in
                    // kendi yığın kabı ve tam-kaydırma sarmalayıcısı KALDIRILDI:
                    // ölçüldü, o iki sarmalayıcı EV'in tuşlarını sağırlaştırıyordu
                    // (sarmalayıcısız `TAP=1`, sarmalayıcılı `TAP=0`).
                    // Çekmece/zil gibi İTEN yüzeyler kendi köklerinde açılır.
                    EVView(showSidebar: $showSidebar,
                           onOdayaGir: { yuzeyeGec(.streak) })
                } else {
                    tabGovdesi
                }
            }
            .environment(\.openSidebar, { showSidebar = true })

            // TEK TUŞ + MARKET KAPISI — yüzeyin altında GERÇEK kardeş.
                AltSerit(
                    yuzey: router.selectedBottomTab,
                    locked: dojoLocked,
                    dimmed: disableTabSwipe,
                    onMarket: { yuzeyeGec(.pro) },
                    onEsc: { escTapped() },
                    onHold: { toggleDojoLock() }
                )
        }
    }

    @ViewBuilder
    private var tabGovdesi: some View {
        // 🔴 SEÇİM DOĞRUDAN YÖNLENDİRİCİYE BAĞLI (2026-09-04, ölçüldü): eski
        // `Binding(get:set:)` ile programatik geçiş bazen UYGULANMIYORDU —
        // router `.main` yazıldı, kök yeniden değerlendirildi, TabView LFA'da
        // kaldı (⑤/④ iki koşuda da; ③ aynı adımla geçti). `$router.x`
        // yönlendiricinin yayınlanan alanına bağlı gerçek bir Binding'dir.
        // `activeTab` senkronu kökteki `.onChange(of: router.selectedBottomTab)`
        // (08-12 dersi) ile ZATEN yapılıyor; burada ikinci bir kopya yok.
        // Eski setter'ın çift-dokunuş/aynı-sekme-başa-sar davranışı YALNIZ
        // sekme çubuğu tıklamasında vardı; çubuk anatomide çizilmeyecek (A.2).
        TabView(selection: $router.selectedBottomTab) {

                // MARK: - ACTIVITY (LEFT-MOST) — Plan §61 (2026-05-02) user
                // direktifi: "Main-Navigator'un soluna basınca Activity
                // sayfası açılacak." Oyuncunun "bana ait" hub sayfası
                // (P1X balance + LFAEquipment + LFABadge + uPNL).
                // Side-Navigator destination olarak da erişilebilir kalır
                // (MainFlowRouter `.activity` case korunur — backward-compat).
                //
                // SİNYAL AĞI adım 3 (2026-08-08): buradaki ölü `if
                // showActivityTab` bloğu (tab + kendi rozeti) SİLİNDİ —
                // bayrak 2026-05-02'den beri false ve bloğun içindeki rozet
                // gelecekteki okuyucuya "Activity'nin rozeti var" yalanını
                // söylüyordu. Activity'nin CANLI yolu: LFA tab çift-tık →
                // pushActivity() (aşağıda) + Side-Navigator destination.
                // Yeniden tab yapılacaksa: NavigationStack(activityPath) +
                // ActivityView + .badge(activityPulseText) + .tag(.activity).

                // MARK: - LFA — Plan §64 (2026-05-02) user direktifi:
                // "Main-Navigator deki LFA ya basınca LFA sayfası açılsın."
                // LFA = oyun (Laser Focus Again). Tab tap → LFAPlayView.
                // LFAGame (Equipment) Sidebar > Try-Train > "LFA Equipment"
                // link'inden erişilir. StreakHubView (Hub) Sidebar > "LFA Hub".
                NavigationStack(path: $router.streakPath) {
                    LFAPlayView()
                        .halkaBariyle(.streak, self)
                        .ekranKimligi("oda.root")
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.hidden, for: .tabBar)   // A.2: çubuk ÇİZİLMEZ (d9095292 bisect'te .visible bırakmıştı; ölçüldü: madalyonun dokunuşunu çalıyordu)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("scope"))
                    Text("LFA")
                }
                // PULSE — görünür tüketici. Öncelik activityPulseText'in
                // İÇİNDE ve TERSİNE ÇEVRİLMİŞ durumda: claim sayısı varsa
                // SAYI (ödül), yoksa streak "!" (görev). Dönen oyuncu artık
                // önce "beni bekleyen var"ı görür.
                .badge(activityPulseText)
                .tag(BottomTab.streak)
                // MARK: - LFA dedicated tap tab — Plan §44'te tab bar'dan
                // kaldırıldı. LFAPlayView destination router'da kalır,
                // Side-Navigator + StreakHub Play CTA ile push edilir.
                // showLfaTab = false default; flag bırakıldı çünkü post-launch
                // re-enable kolay olsun.

                // MARK: - TERMINAL (CENTER) — marketplace, purchase, intel
                NavigationStack(path: $router.mainPath) {
                    NewTerminalView()
                        .halkaBariyle(.main, self)
                        .ekranKimligi("terminal.root")
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.hidden, for: .tabBar)   // A.2: çubuk ÇİZİLMEZ (d9095292 bisect'te .visible bırakmıştı; ölçüldü: madalyonun dokunuşunu çalıyordu)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("arrow.up.arrow.down"))
                    Text("Terminal")
                }
                .tag(BottomTab.main)

                // MARK: - PRO (RIGHT) — CryptoMarket sandbox sim. User direktifi
                // (2026-04-27): "Pro tab'ı Main-Navigator'un sağına koy".
                // Plan §57 PASS 2 ROLLBACK: showProTab=false → backend deploy
                // edilince true flip. Tab order: [LFA | Terminal | Pro].
                NavigationStack(path: $router.proPath) {
                    CryptoView()
                        .halkaBariyle(.pro, self)
                        .ekranKimligi("market.root")
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.hidden, for: .tabBar)   // A.2: çubuk ÇİZİLMEZ (d9095292 bisect'te .visible bırakmıştı; ölçüldü: madalyonun dokunuşunu çalıyordu)
                .tabItem {
                    Image(uiImage: Self.tabSymbolImage("chart.line.uptrend.xyaxis"))
                    Text("Pro")
                }
                .tag(BottomTab.pro)

                // 🔴 SIRA HAYATİ — YENİ SAYFALAR EN SONA YAZILIR (2026-08-30).
                //
                // ÖLÇÜLEN KUSUR: EV ve VİTRİN başta (mevcut `if showStreakTab {…}`
                // bloklarının ÖNÜNDE) tanımlıyken, o sayfalar EKRANDA ÇİZİLİYOR
                // ama HİÇBİR DOKUNUŞ ALMIYORDU. Sade bir `Button` bile ölüydü;
                // koordinatla basmak da işe yaramıyordu. Diğer sayfalar (Terminal)
                // aynı anda gayet çalışıyordu — yani uygulama donmuş değildi.
                //
                // SEBEP: `TabView`ın ViewBuilder'ı çocukları KONUM kimliğiyle
                // eşler. Koşullu blokların (`if showStreakTab`, `if showProTab`)
                // ÖNÜNE koşulsuz sayfa eklemek bu eşlemeyi kaydırıyor: görünen
                // sayfa ile dokunuşu alan sayfa AYRIŞIYOR.
                //
                // BİSECT KANITI: blok aynen SONA taşındı, tek satır içerik
                // değişmeden sayfa CANLANDI (tuş sayısı 31→29 = dokunuş işledi).
                //
                // ⚠ Bu sıra GÖRSEL sırayı belirlemez — sekme çubuğu zaten
                // çizilmiyor; oyuncunun gördüğü sıra tek tuş ve kaydırma
                // listesindedir (`order` dizisi, aşağıda). Burayı "mantıklı
                // olsun" diye başa almak kusuru geri getirir.


                // MARK: - VİTRİN (Activity) — EV'in öteki yüzü.
                // 2026-05-02'de sekme çubuğundan çıkarılmıştı (showActivityTab
                // = false) ve yalnız çekmece + LFA çift-tık ile açılıyordu.
                // Tek tuş anatomisinde VİTRİN yeniden KÖK olur: tuş EV'deyken
                // buraya çevirir. Sekme çubuğu gizli olduğu için görsel kalabalık
                // eklemez — yalnız yığın kazanır.
                NavigationStack(path: $router.activityPath) {
                    ActivityView()
                        .ekranKimligi("vitrin.root")
                        .withRouterDestinations(router: router)
                        .enableFullSwipeBack()
                }
                .toolbar(.hidden, for: .tabBar)   // A.2: çubuk ÇİZİLMEZ (d9095292 bisect'te .visible bırakmıştı; ölçüldü: madalyonun dokunuşunu çalıyordu)
                .tabItem { Image(uiImage: Self.tabSymbolImage("square.grid.2x2")); Text("Vitrin") }
                .tag(BottomTab.activity)


            
        }
        .tint(currentTabTint)
    }

    var body: some View {
        ZStack {
            // A.2 — SEKME ÇUBUĞU ÇİZİLMEZ. Eskiden burada 3 eşit sekme vardı
            // (LFA | Terminal | Pro) ve her sekme kendi kökünü iddia ediyordu;
            // yeni anatomide TEK KÖK var (EV) ve TEK TUŞ (aşağıdaki madalyon).
            // TabView SÖKÜLMEDİ, GÖRÜNMEZ KILINDI: her yüzeyin kendi
            // NavigationStack'i, rozetleri ve erişilebilirliği yerinde kalır —
            // sökülseydi 120Hz invariantı ve LFA tap-zone korumaları yeniden
            // hak edilmek zorunda kalırdı (CustomTabBar mührünün dersi).
            // Yüzey sırası: EV (kök) · VİTRİN · LFA · Terminal · Pro.
            // 🔴 EV, SEKME DEĞİL — KÖKTÜR (2026-08-30, ölçümle varıldı).
            //
            // ÖNCE SEKME OLARAK DENENDİ VE ÖLÇÜLDÜ: EV bir `TabView` sayfası
            // olarak eklendiğinde ekranda ÇİZİLİYOR ama HİÇBİR dokunuş almıyordu
            // — içine konan SADE bir `Button` bile ölüydü, koordinatla basmak da
            // işe yaramadı. Aynı anda Terminal sayfası gayet çalışıyordu, yani
            // uygulama donmuş değildi. Sıra değiştirmek, koşullu blokları
            // kaldırmak, `.tabItem` eklemek — hiçbiri çözmedi.
            //
            // Ve doğrusu ZATEN BUYDU: yeni anatomide EV bir sekme değil, tek
            // KÖKtür (matruşkanın dış halkası). Sekme çubuğu da çizilmiyor.
            // Bu yüzden EV kendi `NavigationStack`i olarak TabView'ın DIŞINDA
            // yaşar; TabView yalnız ODALARIN yığın taşıyıcısı olarak kalır.
            //
            // Kazanç: EV'in yığını (`evPath`) bozulmadan durur, geri yolu
            // katmanlı çıkar, ve tek tuş iki kök arasında çevirmeye devam eder.
            // 🔴 YÜZEY + ŞERİT = DİKEY KARDEŞ (7.20, 2026-09-04, ölçüldü — E26/E30/E31):
            // şerit `safeAreaInset` iken sayfanın ÇERÇEVESİ tam ekran kalıyor,
            // yalnız safe-area'sı daralıyordu; ODA'nın tam-ekran UIKit dokunuş
            // yüzeyi (`MultiTouchTapView`, `ignoresSafeArea`) madalyonun altına
            // uzanıyor ve UIKit hit-test'te (TabView görünümü sonradan kurulduğu
            // için şeridin ÜSTÜNDE) dokunuşu alıyordu — SwiftUI Button da, UIKit
            // kalkan da, sayfaya verilen pay da yenilemedi. VStack'te TabView'ın
            // çerçevesi şeridin üstünde BİTER; `ignoresSafeArea` çerçeveyi aşamaz;
            // UIKit hit-test o noktaya inmez. Oda gövdesi değişmez, madalyon aynı
            // yerde (§2.1 Konum). Ayrı özellik: kök gövdesinin tip-kontrol bütçesi.
            yuzeyVeSerit


            // MARK: - A.2 TEK TUŞ — ESC madalyonu
            // Sekme çubuğunun yerini alan TEK kontrol. Her yüzeyde aynı yerde,
            // aynı boyutta durur (yüzeyler kendi başlarına çizmez — sabit yıldız).
            // Çekmece ve törenler bunun ÜSTÜNDE açılır: SideMenuView sonra gelir.
            //
            // 🔴 NİYE `overlay` DEĞİL `safeAreaInset` (2026-08-29 düzeltmesi):
            // İlk hâli `.overlay` idi — yani madalyon HİÇ YER KAPLAMIYOR, sadece
            // üste biniyordu. Sekme çubuğunun bıraktığı ~65-83pt'lik güvenli alan
            // da kalkınca ALTTA YAŞAYAN HER ŞEY yukarı kaydı ve madalyonun altına
            // girdi. En ağırı `CoinDetailView`: Apple'ın ZORUNLU kıldığı işlem
            // uyarısı (Guideline 1.4.1 / 3.1.5a) ve birincil "Trade" tuşu tam
            // madalyonun altına düşüyor, madalyon o tuşa giden dokunuşu yiyordu.
            // Ayrıca listelerin son satırı madalyonun altında kayboluyor,
            // alt kartlar (`PackReveal` 90 · `DojoHandoff` 92 · `OrderToast` 96)
            // artık var olmayan bir çubuğa göre hizalandığı için boşlukta duruyordu.
            // `safeAreaInset` madalyonu GERÇEK bir alt kenar yapar: çubuğun
            // bıraktığı boşluk geri gelir, altta yaşayan her şey yine üstünde durur.

            // MARK: - Side Menu
            SideMenuView(isShowing: $showSidebar)
#if DEBUG
                // Kapağın GÖRÜNÜR ÇIKIŞI `EVProbeCover`ın içindedir (§4.10.D.1):
                // `fullScreenCover` parmakla kapanmaz, çıkış tuşsuz kapak kilittir.
                .fullScreenCover(isPresented: $evProbe) {
                    EVProbeCover(showSidebar: $showSidebar)
                }
#endif
        }
        .environment(\.zoomNamespace, zoomNS)   // 26.6 — üç numune yer bunu okur
        .ignoresSafeArea(.keyboard, edges: .bottom)
        // Main-Navigator oyunun her yerinde aktif — TabBarHiddenKey artık ignore edilir.
        // .preference(key: TabBarHiddenKey.self, value: true) çağırıları no-op olur,
        // depth screen'lerde de tab bar kalır.
        // LFA overlay'leri — lfaStore observation scoped host'lara taşındı.
        // MainTabView tap başına re-render olmaz; host'lar yalnız ilgili @Published değiştiğinde tetiklenir.
        .overlay(alignment: .center) {
            GlobalLoadingOverlayHost()
        }
        .overlay(alignment: .top) {
            // Ultimate basıldığında consumed_combo lock'lanır → dedicated banner.
            DropMultiplierLockedOverlayHost()
        }
        .overlay(alignment: .center) {
            LFAOnegetsuOverlayHost()
        }
        .overlay(alignment: .center) {
            // Achievement unlock celebration — sci-fi badge + SFX + haptic.
            // Fires on first-crossing of any milestone.
            AchievementCelebrationHost()
        }
        // Misafir köprüsü (2026-08-15) — ACCOUNT_LINK_REQUIRED yakalayan yüzey
        // .presentAccountLink post eder; kapı burada İLERLETEN aksiyona döner
        // (alert sözleşmesi). Tek modifier: MainTabView'ın bilinen
        // type-check sınırına takılmamak için state+onReceive+sheet üçlüsü
        // AccountLinkBridge içinde kapsüllü (kökte yeni reaktif kaynak yok).
        // B1 (2026-08-18) — drop→envanter köprüsü de bu zincire katıldı ve
        // argümanları BURADAN geçiyor. Kök ifadeye YENİ `.modifier(...)`
        // EKLENMEDİ: denendi ve type-check bütçesi patladı (:319) — tek bir
        // modifier çağrısının bile bütçeyi aştığı, AccountLinkBridge'in kendi
        // başlığında zaten yazılıydı. `router` bu view'da ZATEN observe
        // ediliyor (:33) → closure yeni abonelik AÇMAZ.
        .modifier(AccountLinkBridge(
            showSidebar: $showSidebar,
            openInventory: { router.pushInventory() }
        ))
        .onReceive(NotificationCenter.default.publisher(for: .achievementCTA)) { note in
            // Convergence zaferi gibi ctaRoute'lu kutlamalarda CONTINUE bir VARIŞ:
            // aidiyet salonuna (Order Hub) yürü — zirve-duyguda geri-dönüş hook'u.
            // Router bu view'da ZATEN observe ediliyor → yeni observation eklenmez;
            // yeni full-screen host YOK (mevcut kutlama elevated). ctaRoute nil olan
            // tüm achievement'lar hiç post etmez → sıfır regresyon.
            guard let route = note.object as? AchievementCTA else { return }
            // Denetim fix — Side-Navigator açıksa route menünün ARKASINA gömülürdü;
            // önce menüyü kapat (SideMenuView.handleAction zamanlaması), sonra yürü.
            if showSidebar {
                withAnimation(.easeInOut(duration: 0.3)) { showSidebar = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                    switch route {
                    case .orderHub: router.pushOrderHub()
                    }
                }
            } else {
                switch route {
                case .orderHub: router.pushOrderHub()
                }
            }
        }
        // Denetim fix — drawer açıkken auto-present kartlar (DojoReturn/Handoff/
        // FounderPeak/Daily) üstüne binmesin: sideMenuActive aynası.
        .onChange(of: showSidebar) { _, open in
            CelebrationExclusion.sideMenuActive = open
        }
        // Denetim fix — menü açıkken MainTabView sökülürse (logout) statik bayrak
        // sızıp sonraki oturumun auto-present'lerini süresiz kilitlemesin.
        .onDisappear { CelebrationExclusion.sideMenuActive = false }
        .background {
            // GLOBAL tier announcer (build 207) — LFA combo ilanı artık HER
            // yüzeyden (LFA Play + Activity/InstantComboView) tetiklenir; sıfır
            // boyutlu leaf kendi observe eder (RealizePopHost emsali).
            TierAnnouncerWatcher()
        }
        .overlay(alignment: .center) {
            // Kanonik feedback host — PnL realize ($+5) + oyundaki her genel
            // feedback (.realizePop). Tek merkez, tek animasyon dili.
            RealizePopHost()
        }
        .overlay(alignment: .center) {
            // MONEY IN — her gerçek satın alma taç giyme töreni (.purchaseAscension).
            PurchaseAscensionHost()
        }
        .overlay(alignment: .bottom) {
            // MONEY IN — TESLİM TÖRENİ. Taç töreninin ARDINDAN (.purchaseAscensionEnded)
            // satın alınan paketin BİLİNEN içeriği iner: Gold amber count-up + her item
            // kendi tier çerçevesinde stagger pop. Leaf host; non-blocking, one-shot,
            // .packReveal ile tetiklenir (founder + subscription aynı motoru paylaşır).
            PackRevealHost()
        }
        .overlay(alignment: .bottom) {
            // MONEY IN — DÖNGÜ KAPANIŞI. LFA buff grant eden teslim töreni
            // (subscription Premium/Pro/Ultimate) bitince alttan TEK, non-blocking
            // dojo hand-off CTA'sı: "Your edge is live — return to the dojo." Saf
            // navigasyon + copy (LFA mekaniğine temas YOK). Leaf host;
            // quietForAutoPresent gate'ler, zaten dojo kökündeyse hiç açmaz.
            DojoHandoffHost()
        }
        .overlay(alignment: .bottom) {
            // Community — Order katkı momentum chip'i (leaf host; LFA'ya temas
            // yok, omegatsu WS event'ini gözler; Order yoksa/kapalıysa sıfır iz).
            OrderContributionToastHost()
        }
        // SÖKÜLDÜ — İKİNCİ fps sayacı buraya monte oluyordu (bayrakla kapalı bir
        // dev overlay'i). Kaldırıldı çünkü ÖLÇTÜĞÜ ŞEYİ BOZUYORDU: açıldığında
        // bu kökün overlay zincirine @StateObject + 2Hz @Published bir gövde
        // ekliyordu — build 212/214'te "Activity açılmıyor" olarak kayda geçen
        // desenin ta kendisi (bkz. Components/Settings/FPSCounterHUD.swift
        // başlığı). Tek ölçüm aleti artık O: SwiftUI ağacının tamamen dışında,
        // ayrı passthrough UIWindow'da. Sahip olduğu tek benzersiz yetenek olan
        // hitch biriktirmesi oraya TAŞINDI (silinmedi), min fps de eklendi.
        // BURAYA YENİ FPS/HUD OVERLAY'İ EKLENMEZ — kök hiyerarşiye reaktif
        // kaynak eklenmez kuralı bu satırın varlık sebebidir.
        .overlay(alignment: .bottom) {
            // MONEY IN peak-end — ilk kârlı kapanışta alttan kayan Founder
            // kartı. Leaf host; MainTabView'e observation EKLENMEZ.
            FounderPeakCardHost()
        }
        .overlay(alignment: .bottom) {
            // KALP döngüsü — likidasyon (THE HURT) sonrası alttan kayan dōjō
            // dönüş kartı (hurt→train linki: acı çıkışsız değil). Leaf host;
            // MainTabView'e observation EKLENMEZ. FounderPeak DNA'sı + üç çıkış.
            DojoReturnCardHost()
        }
        .overlay {
            // MİSAFİR S8 — isim töreni sunum kararı. Leaf host (Color.clear +
            // sheet); MainTabView'e observation EKLENMEZ (tap re-render
            // invariant'ı). Flag kapalıyken GET enabled:false → hiç sunulmaz.
            // Uzak-push deepLink tüketicisi de aynı overlay'de yaşar — yeni
            // zincir halkası type-checker'ı taşırıyordu; iki leaf tek ZStack.
            ZStack {
                IdentityClaimCeremonyHost()
                PushDeepLinkHost()
            }
        }
        .overlay(alignment: .center) {
            // FAZ-2 — Daily Return sahnesi. Kendi VM'ini observe eden leaf;
            // MainTabView'e store observation EKLENMEZ (tap re-render
            // invariant'ı). Flag kapalıyken server available:false döner,
            // host EmptyView kalır (dark-launch). Omegatsu modalı yapısal
            // olarak ÜSTTE kalır; host ayrıca CelebrationExclusion gate'ler.
            DailyReturnSceneHost()
        }
        .overlay(alignment: .center) {
            // Ryu Etkisi — celebration-anchored reveal (Primal/Ancient
            // zirvesi sonrası yeni hat tanıtımı; hat başına ömürde bir,
            // baskısız). Router/userVM observe eder — lfaStore ETMEZ;
            // gate'ler CelebrationExclusion üzerinden imperatif.
            IdentityRevealHost()
        }
        .overlay(alignment: .center) {
            // MONEY IN — Welcome Carousel (yalnız YENİ kullanıcı; pending
            // bayrağı pre-auth Onboarding bitişinde yazılır). Disclaimer ve
            // coachmark katmanları yapısal olarak ÜSTTE kalır; host ayrıca
            // imperatif gate'ler.
            WelcomeCarouselHost()
        }
        .overlay(alignment: .center) {
            // Kimlik seti 5/5 kabul töreni (tek seferlik) — exclusion'lara
            // tam tabi; userVM observation'ı BalanceDeltaWatcher emsali.
            SetCompletionHost()
        }
        .overlay(alignment: .center) {
            // Ryu Etkisi (The Investiture) — doktrin KUŞANMA töreni. Hat
            // geçişinde (none→X / X→Y) ~1.6s dönüşüm anı; .doctrineInvested
            // ile tetiklenir, gate'ler imperatif okunur. LFAViewModel equip
            // yolundan gelir; lfaStore/tap frekansı OBSERVE EDİLMEZ.
            DoctrineInvestitureHost()
        }
        // RDL §priority focus (2026-05-10) — Omegatsu chain complete aktifken
        // alttaki TabView içeriği + tab bar + diğer celebration host'lar
        // opacity 0.30'a fade. Modal kendisi BU MODIFIER'IN ALTINDA olduğu
        // için (chain'in en sonu), opacity'den etkilenmez ve 1.0'da kalır.
        // ViewModifier wrapper ile lfaStore observation MainTabView'in
        // kendisine eklenmedi (tap-frequency re-render invariant'ı korunur).
        .modifier(OmegatsuTransparencyModifier())
        // LFAOmegatsuResultHost .traumaShake() DIŞINA taşındı (body sonu) — omegatsu
        // ceremony (siyah lazer + beyaz flash) shake'ten BAĞIMSIZ/sabit kalır
        // (kullanıcı: "shake olurken omegatsu animasyonları bağımsız olmalı").
        // Plan §42 PASS 1 ayrı overlay yanlış spec'ti — Try Again katmanı
        // mevcut Chain Complete pop-up'ının İÇİNE entegre edildi
        // (LFAOmegatsuResultHost.omegatsuResultOverlay), ek host gerek yok.
        // Invisible leaf watching userVM + signalVM for milestone crossings.
        // Triggers detect+fire via AchievementsViewModel.
        .background(AchievementWatcher())
        // Invisible leaf watching wallet/items balance changes —
        // fires floating "+X P1X" / "+X GOLD" toast on increases.
        .background(BalanceDeltaWatcher())
        .overlay(alignment: .top) {
            if showToast {
                ToastMessageView(title: toastTitle, message: toastMessage, icon: toastIcon, accentColor: toastColor)
                    // C-16 — toast'a dokunmak bildirime dokunmakla aynı varışa
                    // gider (rota varsa); ardından toast kapanır.
                    .onTapGesture {
                        // 12.0 · toast bir BİLDİRİMDİR; dokunuş bir varışa götürüyor.
                        hapticFeedback()
                        if !toastDeepLink.isEmpty {
                            PushDeepLinkRouter.shared.handle(toastDeepLink)
                        }
                        withAnimation(.easeOut(duration: 0.2)) { showToast = false }
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    // Top'tan ince offset slide + opacity — Apple notification banner hissi
                    .transition(
                        .move(edge: .top)
                            .combined(with: .opacity)
                    )
                    .onAppear {
                        // Compact toast = daha kısa süre (3.0s yerine 3.0s, eski 4.0s'den kısa)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                            withAnimation(.easeInOut(duration: 0.25)) { showToast = false }
                            // RDL §FIFO — toast dismiss sonrası bekleyen barbell varsa present
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                                drainPendingNotificationsAfterToast()
                            }
                        }
                    }
                    .onTapGesture {
                        SFXManager.shared.haptic(.light)
                        withAnimation(.easeInOut(duration: 0.2)) { showToast = false }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            drainPendingNotificationsAfterToast()
                        }
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    // Kaydır (yukarı) → kapat. "Action Rejected" gibi toast'lar
                    // sadece tap/3sn ile kapanıyordu; kullanıcı swipe bekliyordu.
                    // Üstteki global TabView DragGesture'ına kaptırmamak için highPriority.
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 10)
                            .onEnded { value in
                                if value.translation.height < -10 {
                                    SFXManager.shared.haptic(.light)
                                    withAnimation(.easeInOut(duration: 0.2)) { showToast = false }
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                                        drainPendingNotificationsAfterToast()
                                    }
                                }
                            }
                    )
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .showInAppToast)
        ) { notification in
            if let userInfo = notification.userInfo,
               let title = userInfo["title"] as? String,
               let message = userInfo["message"] as? String
            {
                let icon = (userInfo["icon"] as? String) ?? "info.circle"
                let color: Color
                if let colorHex = userInfo["color"] as? String {
                    color = Color(hex: colorHex)
                } else {
                    color = .brand
                }
                // RDL §FIFO — Barbell aktifse toast'ı pending'e yaz, dismiss
                // sonra present. Tek sinyal, tek seferde.
                if showBarbellFeedback {
                    pendingToast = PendingToast(title: title, message: message, icon: icon, color: color)
                    return
                }
                self.toastTitle = title
                self.toastMessage = message
                self.toastIcon = icon
                self.toastColor = color
                // C-16 — toast'un varış rotası (boş = rotasız bilgi toast'ı).
                self.toastDeepLink = (userInfo["deepLink"] as? String) ?? ""
                // Subtle SFX + selection haptic — bayağı değil
                SFXManager.shared.play(.combo, haptic: .selectionChange)
                withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) { self.showToast = true }
                // PK-teknik-02 — abonesiz çağrı. `shared` açılışta dolar
                // (AppCoordinator'ın örneği), bu yüzden burada nil olamaz;
                // yine de opsiyonel zincir, testte/preview'da sessiz çakmayı
                // önler.
                UserViewModel.shared?.getUnreadNotificationCount()
            }
        }
        .onReceive(
            NotificationCenter.default.publisher(for: .barbellToggled)
        ) { notification in
            if let activated = notification.userInfo?["activated"] as? Bool {
                let text = activated
                    ? "Barbell Activated"
                    : "Barbell Deactivated\nAll Positions Closed"
                let icon = activated
                    ? "bolt.shield.fill"
                    : "xmark.shield.fill"
                let color: Color = activated ? Color.brandCyan : .colorError
                // RDL §FIFO — Toast aktifse barbell'i pending'e yaz.
                if showToast {
                    pendingBarbell = PendingBarbell(text: text, icon: icon, color: color)
                    return
                }
                hapticFeedback()
                barbellFeedbackText = text
                barbellFeedbackIcon = icon
                barbellFeedbackColor = color
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    showBarbellFeedback = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        showBarbellFeedback = false
                    }
                    // RDL §FIFO — barbell dismiss sonrası bekleyen toast varsa present
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        drainPendingNotificationsAfterBarbell()
                    }
                }
            }
        }
        .onAppear { handleRootAppear() }
        .onChange(of: router.activeTab) { _, newTab in
            // Saliesine fiyat polling — Pro tab visible iken çalışır,
            // diğer tab'larda kapalı (battery saving).
            PriceTickService.shared.setProTabVisible(newTab == .pro)
        }
        // N-22 — disclaimer kabul edilince izin İSTENİR. Ertelenen tek şey
        // SORU'dur: `requestPermissionAndRegister` zaten durum-duyarlıdır
        // (`.authorized` ise sormadan cihazı kaydeder), yani push kaydı
        // gecikmez, yalnız kapatılamaz metnin üstüne alert binmez.
        // ADIM-6 [22] — .notDetermined'da sistem diyaloğu artık soğuk
        // ateşlenmez: GUARD THE STREAK ön-kartı bağlamı kurar, diyalog
        // oyuncunun "KORU" niyetinin üstüne gelir (StreakGuardBridge).
        .onChange(of: disclaimerVM.showFirstLaunchModal) { wasShowing, isShowing in
            guard wasShowing, !isShowing, !Self.pushPromptSuppressed else { return }
            requestPushPermissionContextual()
        }
        .overlay {
            if showBarbellFeedback {
                VStack(spacing: normalizeHeight(6)) {
                    Image(systemName: barbellFeedbackIcon)
                        .font(.system(size: normalize(28), weight: .semibold))
                        .foregroundStyle(barbellFeedbackColor)
                    Text(barbellFeedbackText)
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, normalizeWidth(24))
                .padding(.vertical, normalizeHeight(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(Color.colorTabBar.opacity(0.95))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(barbellFeedbackColor.opacity(0.3), lineWidth: 1)
                        )
                        .shadow(color: barbellFeedbackColor.opacity(0.2), radius: 12)
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .overlay {
            if disclaimerVM.showFirstLaunchModal {
                DisclaimerModal()
                    .transition(.opacity)
            }
        }
        // Bağlamsal tutorial (coachmark) — en üst katman. 2026-07-15 CİHAZ FIX:
        // .overlayPreferenceValue SENKRON preference okuması gerçek cihazda
        // kalıcı AttributeGraph döngüsü yaratıyordu (Terminal donması, build
        // 71-78). ASENKRON .onPreferenceChange + coordinator'da yayınsız
        // saklama + düz .overlay bu döngüyü yapısal olarak kırar.
        // PK-teknik-02 (2026-08-22) — burada eskiden düz bir
        // `.onPreferenceChange(CoachmarkAnchorKey.self)` vardı ve closure'ı
        // kökün `@EnvironmentObject var coachmark`ını okuyordu. Modifier
        // AYNI YERDE durur (preference akışı değişmez), ama artık
        // TutorialCoordinator'ı `CoachmarkBridge` tutar. Kök ifadeye YENİ
        // bir `.modifier(...)` EKLENMEDİ — bire bir TAKAS: bu dosyanın
        // bilinen type-check bütçesi (:312 / :319 ölçümleri) korunur.
        .modifier(CoachmarkBridge(
            secondTapToken: $coachSecondTapToken,
            chainBadgeGate: {
                streakAtRisk && !CelebrationExclusion.firstLaunchDisclaimerBlocking
            }
        ))
        .overlay {
            CoachmarkOverlayView()
        }
        .background(Color.colorSurfaceDark3.ignoresSafeArea())
        .preferredColorScheme(selectedColorScheme)
        .onPreferenceChange(DisableTabSwipeKey.self) { disableTabSwipe = $0 }
        .onChange(of: router.selectedBottomTab) { _, newTab in
            // `activeTab` DA taşınır (2026-08-12): `MainFlowRouter.activePath`
            // yığını `activeTab`tan seçiyor. Yalnız `selectedBottomTab`
            // yazılınca (push deep-link yolu: `PushDeepLinkHost:35-44`) görünen
            // sekme değişiyor ama push'lar GÖRÜNMEYEN yığına gidiyordu —
            // bildirimle gelen oyuncuda o sekmedeki her dokunuş sessizce
            // hiçbir yere gitmiyordu. Emsal `:1013-1016` üçünü birlikte yazar.
            if router.activeTab != newTab {
                router.activeTab = newTab
            }
        }
        .onChange(of: selectedTab) { _, tab in
            AmbienceManager.shared.transition(to: Self.ambience(for: tab))
        }
        // Foundations of Feel — büyük anlar ekranı fiziksel SARSAR (.screenShake).
        // GeometryEffect transform (leaf, cycle-safe); rest'te identity.
        .traumaShake()
        // Omegatsu ceremony trauma shake DIŞINDA: dünya sarsılırken omegatsu'nun
        // siyah lazer çizgisi + beyaz flash'ı SABİT/odaklı kalır ("Laser Focus
        // Again" hissi — ceremony bağımsız). Leaf host, root anchor yok → freeze-safe.
        .overlay(alignment: .center) {
            LFAOmegatsuResultHost()
        }
    }

    // MARK: - TabView Variants

    // MARK: - Tab Bar Appearance

    /// Tab → ambiyans track eşlemesi (AmbienceManager).
    static func ambience(for tab: BottomTab) -> AmbienceTrack {
        switch tab {
        case .main: return .terminal
        case .lfa, .streak: return .lfa
        case .pro: return .pro
        // EV eşiktir, oda değil: vitrinle aynı sakin ambiyansı taşır —
        // EV'in kendi sesi (usta nezaret ediyor) sahnenin işidir, track'in değil.
        case .ev, .activity: return .menu
        }
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundColor = UIColor(Color.colorTabBar)
        appearance.shadowColor = UIColor.white.withAlphaComponent(0.2)
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().unselectedItemTintColor = UIColor(Color.colorTextDark)
    }

    /// SF Symbol'ü belirtilen punto boyutunda UIImage olarak üretir.
    /// tabItem içinde frame/resizable çalışmadığı için UIImage seviyesinde boyut belirliyoruz.
    private static func tabSymbolImage(_ name: String, pointSize: CGFloat = 20) -> UIImage {
        let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: .regular, scale: .medium)
        return UIImage(systemName: name, withConfiguration: config) ?? UIImage()
    }

    /// Asset catalog'daki görseli belirtilen boyuta (pt) sığdırır.
    private static func tabAssetImage(_ name: String, size: CGFloat = 20) -> UIImage {
        guard let original = UIImage(named: name) else { return UIImage() }
        let target = CGSize(width: size, height: size)
        return UIGraphicsImageRenderer(size: target).image { _ in
            original.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    /// Plan §29.2 — Early Supporter welcome toast. Fires once per device
    /// when a user first lands in the main app and the backend confirms
    /// an early-adopter (originalTransactionId == nil) Basic subscription.
    /// Idempotent across app launches via @AppStorage flag.
    private func checkEarlySupporterWelcome() {
        guard !earlySupporterToastShown else { return }
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        earlySupporterCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<(ActiveSubscriptionResponse, Bool), Error> in
                let subscription = SubscriptionStatusService.shared
                    .getActiveSubscription(bearerToken: token)
                    .mapError { $0 as Error }

                // DENETİM BLOKER 3 — klavye iddiası artık GERÇEK envantere
                // bağlı. `isEarlyAdopterGrant` klavyeyi KANITLAMAZ: backend'in
                // backfill/self-heal dalı (early-user-reward.service.ts:281
                // `grantBasicSubscriptionOnly`) YALNIZ Basic subscription +
                // tier grant yazar, welcome item döngüsünü (KEYBOARD dahil)
                // ÇALIŞTIRMAZ. O daldaki oyuncuya "KEYBOARD EQUIPPED" basmak
                // yalan olurdu. Tek doğru sinyal: crypto slotlarında gerçekten
                // takılı item listesi. Hata → false (yalan basmaktansa sus).
                let keyboardEquipped = LFAService.shared
                    .getCryptoEquippedItems(userId: userId, bearerToken: token)
                    .map { equipped in
                        equipped.data.contains { $0.itemCode == "KEYBOARD" }
                    }
                    .replaceError(with: false)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()

                return Publishers.Zip(subscription, keyboardEquipped)
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { response, isKeyboardEquipped in
                    guard let sub = response.data,
                          sub.isActive,
                          sub.isEarlyAdopterGrant
                    else { return }

                    presentEarlySupporterPop(
                        attempt: 0,
                        isKeyboardEquipped: isKeyboardEquipped
                    )
                }
            )
    }

    /// T15 — oyuncunun aldığı İLK GERÇEK TAT (ömür boyu bir hediye) bugün
    /// disclaimer + carousel + coachmark trafiğinin altında kaybolan gri bir
    /// bildirimdi; üstelik copy yalan söylüyordu ("Open the Streak tab to
    /// begin" — first-session landing hook oyuncuyu ZATEN .streak'e indiriyor).
    /// Kanonik dile (RealizePop) taşınır.
    ///
    /// SINIR: MainTabView köküne HİÇBİR reaktif kaynak eklenmez — bu ayrı,
    /// imperatif bir helper'dır; kök body / overlay hiyerarşisi ve
    /// AchievementCTA enum'u TEMASSIZ. RealizePopHost zaten kökte monteli.
    private func presentEarlySupporterPop(attempt: Int, isKeyboardEquipped: Bool, startedAt: Date = Date()) {
        guard !earlySupporterToastShown else { return }
        // İ-03 (2026-08-14) — tavan SAYI değil SÜRE (dōjō ritüeliyle aynı
        // desen): 10×1.5s=15 sn ilk oturumun engel zincirinden kısaydı;
        // bütçe ≈60 sn. Sakin değilse flag YAKILMAZ → bütçe dolarsa sonraki
        // açılışta tekrar denenir. (Planın "coachmark.complete() tetiği"
        // önerisi bu bütçeye KATLANDI: 1.5 sn'lik yoklama, tur bitişini
        // zaten aynı saniyede yakalıyor — ayrı tetik ayrı sinyal kablosu
        // gerektirirdi, kazanç sıfırdı.)
        guard CelebrationExclusion.quietForAutoPresent else {
            guard Date().timeIntervalSince(startedAt) < 60 else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                presentEarlySupporterPop(
                    attempt: attempt + 1,
                    isKeyboardEquipped: isKeyboardEquipped,
                    startedAt: startedAt
                )
            }
            return
        }
        earlySupporterToastShown = true
        // İ-12 — kurucu töreninin görülme oranı ölçülür (k:founder).
        FunnelTelemetry.shared.emit(.ceremonyShown, props: ["k": "founder"])
        Self.postFounderRealizePop()
        // İ-07 (2026-08-12) — İKİNCİ VURUŞ SİLİNDİ; ders bloğu helper'ın
        // altında durur (payload TEK yerde yaşar — DEBUG çekim probe'u da
        // AYNI fonksiyonu basar, kare oyuncunun gördüğünden farklı olamaz).
        // `isKeyboardEquipped` çağrı yerinde KALIR — ikinci vuruş geri
        // gelirse değil, kararın gerekçesi okunabilir kalsın diye burada
        // tüketilir (gerekçenin tamamı helper'ın altında).
        _ = isKeyboardEquipped
    }

    /// Kurucu töreninin payload'ı — `presentEarlySupporterPop`'un tek basım
    /// noktası VE `-uiProbe foundernow` çekim sahnesinin ortak kaynağı.
    static func postFounderRealizePop() {
        NotificationCenter.default.post(
            name: .realizePop,
            object: RealizePayload(
                heroText: "FOUNDER",
                // İ-07 (2026-08-12) — ALT YAZI VERİLENİ SÖYLEMİYORDU.
                // Eski hâli "BASIC — YOURS FOR LIFE": doğruydu ama grant'ın
                // yalnız 1/5'iydi. Sunucunun fiilen verdiği
                // (`early-user-reward.service.ts:36,44` + Basic aboneliği):
                //   3.000 Gold · KEYBOARD · FIRE_MASTER · REFINE_MASTER ·
                //   ömür boyu Basic
                // Oyuncu, hayatındaki en büyük tek hediyeyi alırken onun
                // yalnız bir parçasını duyuyordu. Sayılar koddan; abartı yok.
                // "TWO MASTERS" = FIRE + REFINE (APS/OMEGATSU listeden çıktı,
                // aynı dosyanın yorumu bunu yazıyor — eski üçlü sayılmaz).
                subtitle: AppLocale.t("founder.hero.subtitle"),
                header: AppLocale.t("founder.hero.header"),
                magnitude: .massive,
                tone: .gain,
                sound: .reward
            )
        )
        // İ-07 dersi (taşındı): ikinci pop KEYBOARD'u ayrı tören olarak duyuruyordu.
        // Artık ilk pop'un alt yazısı klavyeyi ZATEN söylüyor
        // ("3,000 GOLD · KEYBOARD · TWO MASTERS") → aynı hediye iki kez
        // kutlanıyordu ve 2,2 saniyelik ikinci vuruş, ilk törenin nefesini
        // kesiyordu. Bir hediye, bir tören.
        //
        // Silinen dalın taşıdığı iki ders KAYBOLMASIN diye burada durur:
        //  · Klavye takılı değilse o pop hiç basılmamalıydı (envanter
        //    doğrulaması) — yeni tek-pop hâlinde bu sorun yapısal olarak yok:
        //    alt yazı grant'ın kendisini sayıyor, cihaz durumunu değil.
        //  · `heroText: "1x"` bir kez kaldırılmıştı çünkü kaldıraç = klavye
        //    level + 1 ve equipped yanıtı level ALANINI DÖNMÜYOR
        //    (`user.item.service.ts:666-676`) → yükseltilmiş klavyesi olana
        //    "1x" demek yalan olurdu. Aynı kural geçerli: yalnız
        //    DOĞRULANABİLİR olan söylenir.
        //
    }

    #if DEBUG
    /// MAĞAZA SAYFASI ÇEKİMİ — kurucu töreni sahnesi (yalnız DEBUG).
    ///
    /// `presentEarlySupporterPop` ile AYNI bekleme disiplini: sakin değilse
    /// basma, yeniden dene. Tek fark bu fonksiyonun hiçbir kalıcı bayrak
    /// yakmaması ve hiçbir grant/ödül yolu çalıştırmaması — yalnız sahneyi
    /// çizer. Payload gerçek törenle BİREBİR aynı; çekilen kare oyuncunun
    /// gördüğünden farklı olamaz.
    ///
    /// 40 deneme × 0,75 sn = 30 sn tavan: kuyruk o süre içinde boşalmazsa
    /// çekim sessizce vazgeçer (sonsuz döngü yok).
    private func probeFounderWhenQuiet(attempt: Int) {
        guard attempt < 40 else { return }
        guard CelebrationExclusion.quietForAutoPresent else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                probeFounderWhenQuiet(attempt: attempt + 1)
            }
            return
        }
        NotificationCenter.default.post(
            name: .realizePop,
            object: RealizePayload(
                heroText: "FOUNDER",
                subtitle: AppLocale.t("founder.hero.subtitle"),
                header: AppLocale.t("founder.hero.header"),
                magnitude: .massive,
                tone: .gain,
                sound: .reward
            )
        )
    }
    #endif

    // MARK: - In-App Notification FIFO Drain
    //
    // RDL §FIFO queue helpers. Toast/Barbell biri dismiss olduğunda
    // pending slot'larda bekleyen diğer notification'ı present eder.
    // İki helper, yön belirsizliğini engellemek için ayrı (toast bittiğinde
    // sadece barbell drain, barbell bittiğinde sadece toast drain).

    private func drainPendingNotificationsAfterToast() {
        guard let pending = pendingBarbell else { return }
        pendingBarbell = nil
        hapticFeedback()
        barbellFeedbackText = pending.text
        barbellFeedbackIcon = pending.icon
        barbellFeedbackColor = pending.color
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            showBarbellFeedback = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeOut(duration: 0.3)) {
                showBarbellFeedback = false
            }
        }
    }

    private func drainPendingNotificationsAfterBarbell() {
        guard let pending = pendingToast else { return }
        pendingToast = nil
        toastTitle = pending.title
        toastMessage = pending.message
        toastIcon = pending.icon
        toastColor = pending.color
        SFXManager.shared.play(.combo, haptic: .selectionChange)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) { showToast = true }
        // PK-teknik-02 — abonesiz çağrı (bkz. :34 başlığı).
        UserViewModel.shared?.getUnreadNotificationCount()
    }


    /// N-22 turu (2026-08-11): kök `onAppear` gövdesi buraya taşındı.
    /// Sebep teknik ve serttir — tek bir koşul eklemek SwiftUI tip
    /// denetleyicisini "unable to type-check in reasonable time" hatasına
    /// düşürdü. Gövde bir view ifadesi değil, yan-etki listesi; metoda
    /// alınınca hem derlenir hem okunur. Davranış BİREBİR aynı.
    private func handleRootAppear() {
            // İlk-oturum hook (Core 1 Epic / Core 2 Accomplishment / Core 3
            // empowerment) — onboarding'in "LFA = oyunun KALBİ" vaadini İLK
            // eylemle kapatır: brand-new oyuncu ilk oturumda Terminal'e (pazar)
            // değil, LFAPlayView'a iner → ilk eylem = ilk tap = ilk dopamin.
            // Kapsam: YALNIZ welcomeCarouselPending (brand-new cohort → mevcut
            // kullanıcı ETKİLENMEZ) VE bir kez firstSessionLanded (force-quit'e
            // karşı exactly-once; carousel bitmese bile 2. oturumda re-land yok).
            // Doğrudan @State ataması tabBinding.set'i çağırmaz → sessiz landing.
            // Mekanik/gesture/combo temassız; yalnız başlangıç tab seçimi.
            //
            // ═══ 🔒 GENİŞLETME HÜKMÜ — "GÜNÜN İLK İNİŞİ" (FAZ 1.7) = HAYIR ═══
            // 2026-08-17. Envanter kalemi [161] bu genişletmeyi ("her kullanıcı
            // / her gün", `dojoLandedDayKey`) bir EVET/HAYIR onayı olarak
            // taşıyordu. Uygulanmadı ve UYGULANMAYACAK. Gerekçe tercih değil;
            // üçü de `Doctrine/CHAIN_NESTING_VERDICTS.md`in KENDİ hükmünden:
            //
            //  1. ÜRÜN ZARARI — belge bunu "TEK GERÇEK ÜRÜN ZARARI" ilan ediyor
            //     (:41): genişletmek, "AÇIK KALDIRAÇLI POZİSYONU olan abonenin
            //     uygulamayı pozisyonunu kontrol etmek için açtığında önce
            //     oyuna düşmesi" demek. ÖDEYEN oyuncunun canlı pozisyonu
            //     üstündeki kontrolünü bir alışkanlık döngüsü için almak,
            //     dürüst-Octalysis kararının tam karşıtı.
            //  2. KABUL ÖLÇÜTÜ KENDİ VERİSİYLE KARŞILANAMIYOR — belge (:79) iki
            //     BAĞIMSIZ ihlal sayıyor: (i) `dojoLandedDayKey` ile sunucunun
            //     `dayKeyUtc` sınırı uyuşmazsa zinciri az önce bitiren oyuncu
            //     yönlendirilir; (ii) `lastChainTs` cihaz-yerel `@AppStorage` →
            //     YENİDEN KURULUMDA/YENİ CİHAZDA 0, yani o gün antrenman yapmış
            //     oyuncu YİNE yönlendirilir. İkisi de özelliğin §10 kabul
            //     satırını ("bugün zincir yapmış oyuncu yönlendirilmez") ihlal
            //     eder. Kabul ölçütü kendi veri kaynağıyla karşılanamayan
            //     özellik hazır DEĞİLDİR.
            //  3. GETİRİ ÖLÇÜLMEMİŞ — D1/D7 tutma §4.10.D.5'te ARAŞTIRILMADI.
            //     Bilinen bir zararı bilinmeyen bir kazanç için almak, ölçümün
            //     verebileceği bir karar değil.
            //
            // VE AŞAĞIDAKİ DAR KAPSAM ZATEN NİYETİ TESLİM EDİYOR: onboarding'in
            // "LFA = kalp" vaadi ilk oturumda kapanıyor; genişletmenin eklediği
            // tek şey mevcut (ve ödeyen) oyuncuya sürtünme.
            //
            // YENİDEN AÇILIRSA ÖN KOŞUL (belgenin kendi FIX'leri, ikisi birden):
            //   · `positionsVM.openPositions` boş değilse yönlendirme ATLANIR
            //     (ya da likidasyon bildiriminden gelindiyse),
            //   · gün anahtarı sunucu `signalProgress`/streak ile CROSS-CHECK
            //     edilir — cihaz-yerel damga tek kaynak olamaz.
            // Reader'ın vetosu saklı; denetim gerekçesiz genişletirse: REJECTED.
            // 🔴 İNİŞ HİZASI — HER AÇILIŞTA, KOŞULSUZ.
            // `AppCoordinator.startMainFlow()` her girişte YENİ `MainFlowRouter`
            // kurar; onun `activeTab`i varsayılanında doğar. `MainTabView`in
            // `selectedTab`i de varsayılanında doğar. İkisi aynı sabitten
            // (`BottomTab.landing`) türese bile, ileride biri değişirse kusur
            // SESSİZ olur — ve bu kusurun bedeli ödendi: oyuncu EV'e bakarken
            // bastığı her kapı görünmeyen yığına gidiyordu. Bu üç satır o
            // sessizliği imkânsız kılar: görünen yüzey NE İSE, yığın seçici odur.

            // İLK OTURUM İNİŞİ — eskiden `.streak` (LFAPlayView) idi ve yeni
            // anatomiyi EZİYORDU: EV'i kök yaptık ama yeni oyuncu EV'i hiç
            // görmüyordu. Artık iniş herkes için AYNI: EŞİK. Onboarding'in
            // "LFA = kalp" vaadi EV'in kendi oynanabilir kartıyla zaten
            // ilk dokunuşta kapanıyor — ayrı bir zorlama huniye gerek yok.
            if showStreakTab, welcomeCarouselPending, !firstSessionLanded {
                firstSessionLanded = true
                yuzeyYaz(.landing)
                router.activeTab = .landing
                router.selectedBottomTab = .landing
            }
            configureTabBarAppearance()
            // FPS sayacı — ayrı UIWindow'da yaşar (build 214 kuralı: MainTabView
            // hiyerarşisine reaktif HUD monte edilemez; push render'ını kırar).
            // Statik senkronizasyon çağrısı — reaktif bağ değil.
            FPSCounterWindow.sync()
            FrameRatePump.senkronize()
            // Sekme geçişi bir PUSH değildir; `triggerNavLoading`den geçmez.
            // Yazılmazsa sekme içindeki tüm örnekler bir önceki ekranın
            // adıyla damgalanır — ölçüm yanlış yeri suçlar.
            // `BottomTab` betimlemesi sade (`main`, `streak`…) ama yine de
            // kırpılır: kapı 32 karakter üstünü SESSİZCE düşürür.
            UserDefaults.standard.set(
                String(("tab." + String(describing: router.activeTab)).prefix(24)),
                forKey: "perf.ekran")
            #if DEBUG
            // UI-PROBE (yalnız DEBUG — Release'e derlenmez): sim görsel-doğrulama
            // demir kuralı için launch-arg ile ekran açtırma. Kullanım:
            // simctl launch <sim> com.pcs.cryptohighway -uiProbe inventory
            // Reaktif kaynak DEĞİL (tek imperatif, build 214 kuralı korunur).
            if let ix = ProcessInfo.processInfo.arguments.firstIndex(of: "-uiProbe"),
               ProcessInfo.processInfo.arguments.indices.contains(ix + 1) {
                let probe = ProcessInfo.processInfo.arguments[ix + 1]
                // ═══ PROBE İZİ — "alet kendini ölçemiyor" borcunun kapısı ═══
                // 2026-08-17. `-uiProbe streak` iki kez Terminal'e indi ve KÖK
                // BULUNAMADI; üç hipotez tahminle çürütüldü, dördüncüsü için
                // envanter reçetesi şuydu: *"probe'a geçici bir logger koy
                // (push öncesi/sonrası activeTab + mainPath.count) ve simctl
                // konsolundan oku — semptomu TAHMİN etmek yerine SAYIYLA gör."*
                // Bu blok o reçete. Kalıcı, çünkü sorun tek seferlik değil:
                // bir rota sessizce çalışmadığında kare PERDE gösterir ve
                // "yüzey böyle" diye raporlanır — aletin en pahalı yalanı.
                // Ölçüm ÜÇ ANDA alınır: push'tan hemen önce, hemen sonra ve
                // +2 sn sonra (sonradan gelen bir sıfırlamayı yakalamak için).
                // ⚠ Tek uzun interpolasyon `unable to type-check in reasonable
                // time` verdi (planın kayıtlı derleyici sınırı). Parçalar ayrı
                // ayrı `String`e çevrilip birleştiriliyor — davranış aynı.
                func probeTrace(_ an: String) {
                    let tabs = "activeTab=" + String(describing: router.activeTab)
                        + " selectedTab=" + String(describing: selectedTab)
                    let counts = " main=" + String(router.mainPath.count)
                        + " streak=" + String(router.streakPath.count)
                        + " lfa=" + String(router.lfaPath.count)
                        + " activity=" + String(router.activityPath.count)
                        + " pro=" + String(router.proPath.count)
                    // `activePath` router içinde `private` — dışarıdan okunamaz;
                    // bu yüzden BEŞ yığın tek tek sayılıyor. Bilgi kaybı yok:
                    // hangi yığının büyüdüğü zaten `activeTab` ile eşleşir.
                    let mainSon = router.mainPath.last.map { String(describing: $0) } ?? "—"
                    let streakSon = router.streakPath.last.map { String(describing: $0) } ?? "—"
                    print("[uiProbe:" + probe + "] " + an + " " + tabs + counts
                          + " mainSon=" + mainSon + " streakSon=" + streakSon)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    probeTrace("ÖNCE ")
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { probeTrace("SONRA") }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { probeTrace("+2sn ") }
                    switch probe {
                    // A.1 — EV ekranı kanıt kapısı (DEBUG-only).
                    //   simctl launch <sim> com.pcs.cryptohighway.anatomi -uiProbe ev
                    case "ev":
                        evProbe = true

                    // ÇÖKME NÖBETİ (2026-08-14, DEBUG-only).
                    // Telefonda ölçülen çökmeyi otomatik üretir: Activity'yi
                    // İKİ AYRI sekme yığınına sokar. `TabView` her iki yığını
                    // da canlı tuttuğu için iki `ActivityView` monteli kalır →
                    // `AmbientBreath 'activity.heroRing'` sayacı 2 → assert →
                    // signal 5. Düzeltilmiş kodda `pushActivity` önce tüm
                    // yığınlardan Activity'yi söktüğü için ikinci örnek doğmaz.
                    //
                    // MUTASYON KANITI: `stripActivityFromAllStacks()` çağrısını
                    // sil → bu rota uygulamayı KAPATMALI. Kapatmıyorsa nöbet
                    // yalancıdır ve düzeltme kanıtlanmamış sayılır.
                    case "dupactivity":
                        for round in 0..<3 {
                            let base = Double(round) * 5.0
                            DispatchQueue.main.asyncAfter(deadline: .now() + base) {
                                router.activeTab = .streak
                                router.selectedBottomTab = .streak
                                router.pushActivity()
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + base + 2.5) {
                                router.activeTab = .main
                                router.selectedBottomTab = .main
                                router.pushActivity()
                            }
                        }
                    case "inventory": router.pushInventory()
                    case "settings":  router.pushSettings()
                    case "graphics":  router.pushGraphicsSettings()
                    case "highwaypass": router.pushHighwayPass()
                    // DALGA 5 KARNE rotaları (plan: "-uiProbe'a 6 satır"):
                    case "activity":  router.pushActivity()
                    case "orderhub":  router.pushOrderHub()
                    // 2026-08-28 — BAYRAK AÇILDI, CİLA ÖLÇÜLMEDİ. `§4n`in
                    // kendi uyarısı: *"açılınca oyuncu üç yeni yüzey görür ve
                    // onların cilası ölçülmedi."* Ölçmek için rota gerekiyordu;
                    // yoktu. Kanıt yasası metin değil GÖRÜNTÜ.
                    case "gameshub":  router.pushGamesHub()
                    case "dojo":      router.pushFightArenaGate()
                    case "clash":     router.pushClashLobby()
                    case "rift":      router.pushRift()
                    case "riftnow":   router.pushRift()  // + `-riftProbeRun`
                    // 2026-08-11 — gün-sınırı satırının (DayClock) görsel kanıtı
                    // için: seri ekranı probe'la açılabilir olmalıydı, değildi.
                    case "streak":    router.pushStreakHub()
                    case "sidemenu":  withAnimation { showSidebar = true }
                    case "pro":       yuzeyYaz(.pro)
                    case "terminal":  yuzeyYaz(.main)
                    // Akış-avı doğrulama rotaları (para yüzeyleri):
                    case "store":     router.pushPurchase()
                    case "packs":     router.pushPurchase(tab: .packs)
                    case "gold":      router.pushPurchase(tab: .gold)
                    case "wallet":    router.pushWallet()
                    // 2026-08-12: koşan etkinlik YOKKEN takvim ekranının ne
                    // dediğinin görsel kanıtı için (prod'da canlı etkinlik 0,
                    // `past` penceresi 14 gün olduğu için ekran yalnız bitmiş
                    // etkinlikleri listeliyordu).
                    case "events":    router.pushLiveEvents()
                    // Tur 3 rotaları:
                    // N-04 (2026-08-11): `.lfa` sekmesi `showLfaTab = false`
                    // olduğu için TabView'a HİÇ kayıtlı değil — probe bu rotayı
                    // seçince hiçbir şey olmuyordu. LFAPlayView'ın gerçek evi
                    // `.streak` tag'idir (`:298-314`).
                    case "lfa":       yuzeyYaz(.streak)
                    // ARKADAŞ YÜZEYİ (2026-08-27) — `friendsSurfaceEnabled`
                    // açıldığı turda eklendi. Kapı açıldı ama KANITI yoktu:
                    // rota probe listesinde olmayınca kare alınamıyor ve
                    // "yüzey canlandı" iddiası metinde kalıyordu.
                    case "friends":   router.pushFriends()
                    case "chat":      router.pushWorldChat()
                    // TESLİM TÖRENİ ÇEKİMİ (2026-08-12). Gerçek bir pack satın
                    // alması simülatörde uçtan uca koşamaz: StoreKit test
                    // makbuzu Apple'a doğrulatılamaz, backend 400 verir. Tören
                    // yine de GÖRSEL olarak kanıtlanmalı ([[feedback-done-list-
                    // reporting]] — rapor metin değil görüntüdür). Bu rota
                    // yalnız SAHNEYİ açar; hiçbir satın alma/grant tetiklemez.
                    case "packreveal":
                        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
                            NotificationCenter.default.post(
                                name: .packReveal,
                                object: PackRevealPayload(
                                    gold: 3_000,
                                    accentHex: PackRevealPayload.currentAccentHex(),
                                    items: [
                                        PackRevealItem(code: "ITM_001", quantity: 1, tier: .ancient),
                                        PackRevealItem(code: "REFINEMENT_BOOST_SCROLL", quantity: 20, tier: .standard),
                                        PackRevealItem(code: "REFINEMENT_COPY_SCROLL", quantity: 10, tier: .standard),
                                        PackRevealItem(code: "ITM_002", quantity: 1, tier: .paragon),
                                    ]
                                )
                            )
                        }
                    case "forge":     router.pushQuantumForge()
                    // Rehber sheet'i Forge ekranı içinden açılır
                    // (`QuantumForgeView` `.task` probe dalı).
                    case "forgetut":  router.pushQuantumForge()
                    case "leaderboard": router.pushLeaderBoard(context: .lfa)
                    // Mağaza karesi için ikinci tablo hâli: market modülü.
                    // Gerekçe gizlilik — LFA tablosu gerçek oyuncuların
                    // kullanıcı adlarını (ve bir tam ad-soyadı) listeliyor ve
                    // App Store görselleri HERKESE AÇIK. Aynı başlık cümlesi
                    // ("This board cannot be bought") isim içermeyen bir
                    // tablo hâlinde de yaşıyor.
                    case "leaderboard2": router.pushLeaderBoard(context: .cryptoMarket)
                    // Para primer'i `ScoreHeading` içinde yaşıyor; o da
                    // Profile/Market/Home/MineRift ekranlarında. Terminal'de
                    // YOK — ilk deneme bu yüzden boş döndü. Probe primer'i
                    // açan ekrana gider, sheet'i ScoreHeading kendi açar.
                    case "primer": router.pushProfile(context: .terminal)
                    // C9 kanıt kareleri için 3 rota (2026-08-14, DEBUG-only) —
                    // emsal: plan "Dalga 5 karne rotaları: -uiProbe'a 6 satır".
                    case "caravan":   router.pushTerminalCaravan()
                    case "daily":     router.pushDailyChallenge()
                    case "vip":       router.pushVipStatus()
                    case "pnl":       router.pushPnlAnalysisView()
                    // İsim töreni sheet'i yalnız sunucu "hak doğdu" dediğinde
                    // ya da AccountInfo'daki kalıcı girişten açılır; ikisi de
                    // otomasyonla kurulamıyor. Karne rotası doğrudan açar.
                    case "identityclaim":
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            NotificationCenter.default.post(name: .identityClaimCandidate, object: nil)
                        }
                    // ── MAĞAZA SAYFASI ÇEKİM ROTALARI (2026-08-12) ──────────
                    //
                    // `screenshot-captions.md` altı kare istiyor; dördünün
                    // rotası zaten vardı (lfa · terminal · forge · leaderboard).
                    // Kalan ikisi TÖREN: biri sunucudan gelen bir Omegatsu
                    // sonucuyla, biri ömürde bir kez basılan kurucu pop'uyla
                    // doğuyor — ikisi de otomasyonla kurulamıyor.
                    //
                    // `packreveal` emsaliyle AYNI disiplin: bu rotalar yalnız
                    // SAHNEYİ açar. Hiçbir grant, hiçbir skor yazımı, hiçbir
                    // sunucu çağrısı tetiklemezler. DEBUG-only (Release'e
                    // derlenmez), yani mağazaya giden binary'de yoklar.
                    //
                    // Değerler UYDURMA DEĞİL: caption'ların dayandığı gerçek
                    // sayılar (`lfa.service.ts:23` Omegatsu eşiği 1.000.000).
                    // Omegatsu sonucu `lfaStore`dan doğar ve MainTabView
                    // KÖKÜNDE lfaStore BİLEREK observe EDİLMEZ (build 214
                    // AttributeGraph kuralı — cihaz donmasının kök nedeni).
                    // Bu yüzden rota BURADA yalnız sekmeyi seçer; sahneyi
                    // `LFAOmegatsuResultHost` kendi içinde kurar (aynı arg'ı
                    // okur). `forgetut` ile aynı desen: probe, açtığı ekranın
                    // içinde yaşar.
                    // 🪞 TEK `case "omegatsu"` YETMİYORDU — VE BU SESSİZ BİR
                    // KANIT KUSURUYDU (2026-08-31).
                    //
                    // Host tarafında dört varyant var (`omegatsu` ·
                    // `omegatsunow` · `omegatsuflagged*`) ama BURADA yalnız
                    // biri sekmeyi seçiyordu. Diğerleri Terminal'de kalıyor,
                    // `LFAOmegatsuResultHost` hiç mount olmuyor, sahne
                    // kurulmuyor — ve script "PROBE OK" diyip Terminal'in
                    // karesini yazıyordu. Yani **başarısızlık başarının
                    // şekline sahipti** ([[feedback_vakum_basari]]); kareye
                    // bakmayan biri "kanıt aldım" sanırdı.
                    //
                    // ⇒ Kural TEK YERE çakılır: `omegatsu` ile BAŞLAYAN her
                    // nöbet LFA sekmesini seçer. Yeni bir varyant eklendiğinde
                    // burayı da düzenlemek gerekmez — kopya kural bir gün
                    // ayrışır ([[feedback_muhur_kapsami_tiptir]]).
                    case let probe where probe.hasPrefix("omegatsu"):
                        // İNİŞ (2026-09-11): canlı kural (ÖNEK) + anatomi mekanizması (yuzeyYaz: activeTab + selectedBottomTab birlikte).
                        yuzeyYaz(.streak)
                        router.activeTab = .streak
                    // Kurucu töreni — ömürde bir kez basılır ve `earlySupporter
                    // ToastShown` ile mühürlenir; çekim için sahne doğrudan
                    // açılır. Payload `presentEarlySupporterPop` ile BİREBİR
                    // aynı (İ-07 sonrası hâli) — çekilen kare oyuncunun
                    // gördüğünden farklı olamaz.
                    case "founder":
                        // ÇEKİM SIRASINDA ÖĞRENİLDİ: sabit gecikme İŞE YARAMIYOR.
                        // Her hesabın bir otomatik-tören KUYRUĞU var (Daily
                        // Return · Set Complete · achievement kutlamaları) ve
                        // 2,5 sn'lik sabit gecikme her seferinde meşgul bir
                        // slota basıyordu — üç ayrı denemede üç farklı tören
                        // kadraja girdi, kurucu pop'u hiç görünmedi.
                        //
                        // Doğru çözüm gecikmeyi büyütmek değil, uygulamanın
                        // KENDİ disiplinini kullanmak: `presentEarlySupporterPop`
                        // zaten `quietForAutoPresent` bekler ve sakin değilse
                        // bayrağı YAKMADAN yeniden dener (`:918-927`). Probe
                        // aynı deseni birebir izler.
                        //
                        // SEKME DEĞİŞTİRİLMEZ — denendi ve ÖLÇÜLDÜ.
                        //
                        // Önce LFA'ya almak "sadakat" gerekçesiyle mantıklı
                        // görünmüştü (tören gerçekte ilk oturumda, LFA'da
                        // basılır). Pratikte TERS TEPTİ: LFA odasındaki dōjō
                        // mantra kartı ekranda KALICI duruyor ve
                        // `quietForAutoPresent` hiç `true` olmuyor → probe
                        // 30 sn tavanına dayanıp sessizce vazgeçiyor.
                        // Terminal'de kuyruk boşalıyor ve pop basılıyor.
                        // Ölçüm kazandı, gerekçe kaybetti.
                        probeFounderWhenQuiet(attempt: 0)
                    // VİTRİN VARYANTI (2026-08-14) — `founder` probe'u Terminal'de
                    // basıyor ve kare trade klavyesinin üstüne biniyor (RealizePop
                    // zemin karartmaz; 06-founder-KANIT.png). Vitrin karesi için
                    // sahne LFA dōjō'su — törenin GERÇEK ilk-oturum sahnesi — ve
                    // quiet beklenmez (LFA'da mantra kartı yüzünden quiet hiç
                    // gelmiyor; probe'un tek işi sahneyi kurmak). Payload
                    // `postFounderRealizePop` — oyuncunun gördüğüyle bit-birebir.
                    case "foundernow":
                        // Sekme geçişi GECİKMELİ: iniş mantığı (2. oturum →
                        // Terminal) onAppear sonrasında selectedTab'i eziyor;
                        // erken set edilen .streak kayboluyordu (ölçüldü —
                        // 06-d serisi Terminal'de kaldı). Önce iniş otursun,
                        // sonra sahne kurulsun, sonra pop.
                        // İniş mantığıyla yarışı deterministik kes: set
                        // İDEMPOTENT olduğu için üç kez tekrarlanır — hangi
                        // sırada ezilirse ezilsin son söz probe'un olur.
                        for delay in [1.5, 2.8, 4.0] {
                            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                                yuzeyYaz(.streak)
                                router.activeTab = .streak
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 9.5) {
                            Self.postFounderRealizePop()
                        }
                    // B1 KANIT KARESİ (2026-08-18) — drop popup'ının köprü
                    // satırı artık bir KAPI mı? Sahne `foundernow` ile aynı
                    // desende kurulur: önce iniş otursun (üç idempotent set),
                    // sonra drop sahnelensin. Kareye bakılacak şey: köprü
                    // satırında chevron VAR mı ve dokunulunca envantere
                    // iniyor mu.
                    case "dropnow":
                        for delay in [1.5, 2.8, 4.0] {
                            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                                yuzeyYaz(.streak)
                                router.activeTab = .streak
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                            NotificationCenter.default.post(name: .debugStageItemDrop, object: nil)
                        }
                    // B1 KAPI NÖBETİ — köprü satırının DOKUNUŞU gerçekten
                    // envantere iniyor mu? Simülatörde sentetik dokunuş yolu
                    // YOK (idb kurulu değil · System Events −25204 · Quartz
                    // yok), yani `dropnow` karesi yalnız kapının VARLIĞINI
                    // kanıtlıyor — chevron ancak `onOpenInventory != nil`
                    // iken çiziliyor. Bu nöbet kalan yarıyı kanıtlar:
                    // popup'ın `onTapGesture`ının attığı SİNYALİN AYNISINI
                    // atar; kare envanteri gösteriyorsa alıcı + rota canlıdır.
                    // Kanıtlamadığı tek şey parmağın kendisi — ve o, kapının
                    // çizildiği kareyle birlikte okunur.
                    case "dropgate":
                        for delay in [1.5, 2.8, 4.0] {
                            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                                yuzeyYaz(.streak)
                                router.activeTab = .streak
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 6.0) {
                            NotificationCenter.default.post(name: .debugStageItemDrop, object: nil)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) {
                            NotificationCenter.default.post(name: .dropOpenInventory, object: nil)
                        }
                    // B3 KANIT KARESİ — forge başarısından sonra "kuşan"
                    // kapısı çiziliyor mu. Önce Forge ekranına inilir,
                    // defter yüklensin diye beklenir, sonra tören sahnelenir.
                    case "forgenow":
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            router.pushQuantumForge()
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                            NotificationCenter.default.post(name: .debugStageForgeSuccess, object: nil)
                        }
                    case "forgegate":
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            router.pushQuantumForge()
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                            NotificationCenter.default.post(name: .debugStageForgeSuccess, object: nil)
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 9.0) {
                            NotificationCenter.default.post(name: .debugForgeEquipGate, object: nil)
                        }
                    case "orderjoin":
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            router.pushOrderHub()
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                            NotificationCenter.default.post(name: .debugForceOrderJoinState, object: nil)
                        }
                    default: break
                    }
                }
            }
            #endif
            // FAZ-0 — dark-launch altyapısı: flag/deney seti + oturum açılış olayı
            RemoteConfigManager.shared.refresh()
            ExperimentManager.shared.refresh()
            // HUNİNİN ÇIKIŞI (2026-08-06) — "kaç kişi oyuna ULAŞTI".
            // AppDelegate'teki `app_launch` ile birlikte oran hesaplanabilir
            // hâle gelir. Tek imperatif satır; reaktif kaynak DEĞİL (kök
            // seviyede reaktif ölçüm/overlayPreferenceValue YASAK — build
            // 71-78 AttributeGraph donması dersi). Tek-atış koruması
            // FunnelTelemetry içindedir: `.onAppear` tek seferlik değildir.
            FunnelTelemetry.shared.emit(.reachedGame, dedupe: "reached_game")
            // `.onAppear` view yeniden göründüğünde tekrar çalışır ve sessionId
            // süreç ömrü boyunca sabittir → mükerrer app_open mümkündü. Kesildi.
            if !Self.appOpenTracked {
                Self.appOpenTracked = true
                AnalyticsManager.shared.track("app_open")
            }
            AmbienceManager.shared.transition(to: Self.ambience(for: selectedTab))
            // N-22 (2026-08-11) — BİLDİRİM İZNİ KAPATILAMAZ DISCLAIMER'IN
            // ÜSTÜNE BİNİYORDU. Bu çağrı koşulsuzdu ve `MainTabView.onAppear`
            // ilk açılışta `DisclaimerModal` (`:811`) ile AYNI anda koşuyor;
            // simülatör kaydı bunu birebir gösterdi: App Review'ın okumak
            // ZORUNDA olduğu compliance metninin üstünde bir sistem alert'i.
            // İki ayrı zarar: (1) zorunlu metin örtülür — red riski,
            // (2) izin, karşılığı HENÜZ DOĞMAMIŞKEN isteniyor; oyuncu daha
            // tek bir tuşa basmadan "bildirim gönderelim mi" sorusu geliyor.
            // İzin, metin kabul edildikten SONRA istenir (aşağıdaki onChange).
            if hasSeenDisclaimer && !disclaimerVM.showFirstLaunchModal && !Self.pushPromptSuppressed {
                requestPushPermissionContextual()
            }
            checkEarlySupporterWelcome()
            // ADIM-6 kapsül — "!" rozeti şu an EKRANDAYSA bir kez adlanır
            // (streakAtRisk = rozetin kendi koşulu; gün içinde sonradan
            // doğarsa sonraki açılış yakalar — kök zincire reaktif bağ YOK).
            //
            // PK-teknik-02 (2026-08-22) — ÇAĞRI BURADAN TAŞINDI, SİLİNMEDİ:
            // aynı koşul `CoachmarkBridge`in KENDİ `.onAppear`ında koşuyor
            // (kapı `chainBadgeGate` closure'ı). Sebep: kök artık
            // TutorialCoordinator'a abone değil ve bu çağrı `onAppear`
            // anında yapılıyor — referansı "sonra dolacak bir kutudan"
            // okumak sessiz kayıp riski doğururdu. Nesneyi ZATEN elinde
            // tutan leaf'in kendi appear'ı bu riski yapısal olarak siler.
            // PULSE — defter aktivasyonu: TEK imperatif cagri (reaktif bag
            // degil; tum watcher'lar PulseLedger sinifinin icinde yasar).
            PulseLedger.shared.activate()
            // 2026-05-02 — PriceTickService driver: launch'ta açık tab Pro mu
            // hemen bildir; sonraki tab değişimleri .onChange handler'da.
            PriceTickService.shared.setProTabVisible(router.activeTab == .pro)
    }

    /// ADIM-6 [22] — .notDetermined'da soğuk sistem diyaloğu yerine
    /// GUARD THE STREAK ön-kartına sinyal (StreakGuardBridge sunar).
    /// ViewBuilder zincirinde iç-closure type-check bütçesini aşıyordu;
    /// gövde bu yüzden üye fonksiyonda yaşar.
    private func requestPushPermissionContextual() {
        // PK-teknik-02 — abonesiz çağrı. Bu yol `handleRootAppear`dan da
        // çağrılır; sıra bağımlılığı YOKTUR çünkü `shared` uygulama
        // AÇILIŞINDA dolar (AppCoordinator'ın stored property'si, SwiftUI
        // ağacı kurulmadan ÖNCE) — MainTabView göründüğünde çoktan doludur.
        NotificationsDevicesViewModel.shared?.requestPermissionAndRegister(onNotDetermined: {
            NotificationCenter.default.post(name: .streakGuardAsk, object: nil)
        })
    }
}

// MARK: - Helper Extension
extension View {
    fileprivate func withRouterDestinations(router: MainFlowRouter) -> some View {
        self.navigationDestination(for: MainFlowRouter.Screen.self) { screen in
            router.destinationView(for: screen)
        }
    }
}

// MARK: - TabBar Hidden Preference Key

/// ⚠️ MÜHÜRLÜ MEKANİZMA — ÜRETİCİSİZ, VE BİLEREK ÖYLE (2026-08-24).
///
/// ÖLÇÜM: `.preference(key: TabBarHiddenKey.self, …)` çağrısı **7 yerdeydi**
/// (Settings · GraphicsSettings · UpdatePassword · CoinDetail · PnlAnalysis ·
/// HistoryDetail), `onPreferenceChange(TabBarHiddenKey…)` ise **0**.
/// Yani 7 ekran "tab bar'ı gizle" diyordu ve kimse dinlemiyordu.
///
/// 🔴 AMA BU ÖLÜ KOD DEĞİL, BİR KARARIN ARTIĞIYDI. Bu dosyanın kendi yorumu
/// (yukarıda, kök `.overlay` zincirinin başında) açıkça yazıyor:
///     "Main-Navigator oyunun her yerinde aktif — TabBarHiddenKey artık
///      ignore edilir … depth screen'lerde de tab bar kalır."
/// Yani özellik kaybı YOK; karar verilmiş, tüketici bilerek sökülmüş.
///
/// Kalan tek şey ÖLÜ MALİYETTİ: SwiftUI her layout pass'inde bu preference'ı
/// toplayıp ağaçta yukarı taşıyor — 7 ekranda, hiç okunmadan. Üreticiler
/// 2026-08-24'te kaldırıldı.
///
/// 🔓 GERİ AÇILIRSA: bu tip ve `reduce` mantığı YERİNDE — yalnız (a) bir
/// `onPreferenceChange` tüketicisi ve (b) ilgili ekranlarda `.preference`
/// çağrıları geri gelir. Silinmedi ([[feedback-transform-dont-delete]]):
/// korunan şey çağrı yolu değil, KARARIN geri alınabilirliği.
struct TabBarHiddenKey: PreferenceKey {
    static var defaultValue: Bool = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

// MARK: - PageContext Environment Key
private struct PageContextKey: EnvironmentKey {
    static let defaultValue: PageContext = .terminal
}

extension EnvironmentValues {
    var pageContext: PageContext {
        get { self[PageContextKey.self] }
        set { self[PageContextKey.self] = newValue }
    }
}

extension View {
    func pageContext(_ context: PageContext) -> some View {
        environment(\.pageContext, context)
    }
}

// MARK: - Sidebar Environment Key
struct OpenSidebarKey: EnvironmentKey {
    static let defaultValue: () -> Void = {}
}

extension EnvironmentValues {
    var openSidebar: () -> Void {
        get { self[OpenSidebarKey.self] }
        set { self[OpenSidebarKey.self] = newValue }
    }
}

// MARK: - Disable Tab Swipe Preference Key
//
// 2026-06-11 — Child→parent flag. LFAPlayView (ve diğer tap-frequency
// sayfaları) `.preference(key: DisableTabSwipeKey.self, value: true)` set
// edince MainTabView root onPreferenceChange ile flag'i okur, DragGesture
// .onEnded'de erken return yapar. SwiftUI-native (PreferenceKey upward flow),
// zero global mutate. TabView pasif sayfayı render etmediği için sayfa
// kapanınca defaultValue (false) doğal olarak baskın olur, cleanup gerekmez.
struct DisableTabSwipeKey: PreferenceKey {
    static var defaultValue: Bool = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

// MARK: - In-App Notification Pending Payloads (FIFO queue)
//
// RDL §FIFO queue (2026-05-10) — Toast ve Barbell feedback aynı anda
// tetiklenirse görsel çakışma (top banner + center scale-pop). Bunlar
// presentation öncesi diğeri aktifse pending slot'a yazılır; aktif
// notification dismiss'inden sonra .now() + 0.30s'de present edilir.

struct PendingToast {
    let title: String
    let message: String
    let icon: String
    let color: Color
}

struct PendingBarbell {
    let text: String
    let icon: String
    let color: Color
}

// MARK: - Omegatsu Transparency Modifier
//
// RDL §priority focus (2026-05-10). Omegatsu chain complete modal aktifken
// (`lfaStore.omegatsuResult != nil`) alttaki UI zincirini opacity 0.30'a
// fade eder. Modifier wrapper kullanım sebebi: lfaStore observation'ı
// MainTabView'in kendisine koymamak — tap başına re-render invariant'ı
// (line 363) korunur. Modifier kendi @EnvironmentObject'unu okur, sadece
// modifier body re-evaluate olur.
//
// easeInOut 0.30s — modal entry spring(0.4, 0.78) ile uyumlu. Modal modifier
// chain'inden SONRA eklendiği için opacity'den etkilenmez, 1.0'da kalır.

private struct OmegatsuTransparencyModifier: ViewModifier {
    @EnvironmentObject var lfaStore: LFAStore

    func body(content: Content) -> some View {
        content
            .opacity(lfaStore.omegatsuResult != nil ? 0.08 : 1.0)
            .animation(.easeInOut(duration: 0.30), value: lfaStore.omegatsuResult != nil)
    }
}

// MARK: - Coachmark Bridge (PK-teknik-02 · 2026-08-22)
//
// ═══ NEDEN VAR ═══════════════════════════════════════════════════════════
// `MainTabView` kökü `TutorialCoordinator`a `@EnvironmentObject` ile
// ABONEYDİ ama tek bir property'sini bile okumuyordu: dört kullanımın
// dördü de metot/yorumdu. Karşılığında ödediği bedel sessiz ve BÜYÜKTÜ —
// `updateAnchorFrames` tur AKTİFKEN elle `objectWillChange.send()`
// yolluyor ve anchor frame'leri SCROLL'un HER KARESİNDE üretiliyor. Yani
// bir tutorial turu boyunca 1690 satırlık kök ve altındaki ~20 overlay
// host'u her karede yeniden değerlendiriliyordu (120Hz = 8.33ms bütçe).
//
// ═══ NEDEN BU ÇÖZÜM (emsal: OmegatsuTransparencyModifier) ════════════════
// Aynı dosyada aynı ders zaten yazılı: nesneyi MODIFIER tutar, kök
// tutmaz — yayın gelince yalnız modifier gövdesi yeniden değerlendirilir,
// `content` opak kalır ve kök gövdesi ELLENMEZ. İkinci bir mekanizma
// icat edilmedi.
//
// ⚠ NEDEN `shared` DEĞİL (userVM/notificationsVM'den farklı yol):
// `TutorialCoordinator` `CoachmarkEngine.swift`te yaşıyor ve o dosya bu
// turun dokunma kapsamı DIŞINDA. Ama fark yalnız pratik değil: bu üç
// çağrının biri (`.chainBadge`) `onAppear` ANINDA koşuyor. Sonradan
// dolan bir referans kutusundan okumak, kutu boşken çağrıyı SESSİZCE
// yutardı — turun hiç açılmaması ile her şeyin yolunda olması aynı şekle
// sahip olurdu. Nesneyi zaten elinde tutan leaf'in KENDİ `.onAppear`ı bu
// yarışı yapısal olarak yok eder.
//
// KÖKTE KALAN: yalnız KOŞULLAR (hangi sekme · disclaimer engeli ·
// streakAtRisk). Karar kökün, çağrı leaf'in.
private struct CoachmarkBridge: ViewModifier {
    @EnvironmentObject private var coachmark: TutorialCoordinator

    /// Kökten gelen ikinci-dokunuş tetiği. Değer ANLAMSIZ, ARTIŞI anlamlı:
    /// oyuncu ikinci kez dokundu demektir. `startIfNeeded` kendi done-flag
    /// guard'ını taşıdığı için tekrar-güvenlidir.
    @Binding var secondTapToken: Int
    /// `.chainBadge` kapsülünün kök koşulu — closure olarak geçer, çünkü
    /// `streakAtRisk` APPEAR ANINDA okunmalı (body anında değil).
    let chainBadgeGate: () -> Bool

    func body(content: Content) -> some View {
        content
            // Anchor frame akışı: modifier ZİNCİRDE AYNI YERDE durduğu için
            // preference yayılımı değişmez; yalnız alıcı kök yerine bu leaf.
            .onPreferenceChange(CoachmarkAnchorKey.self) { frames in
                coachmark.updateAnchorFrames(frames)
            }
            .onChange(of: secondTapToken) { _, _ in
                coachmark.startIfNeeded(.secondTap)
            }
            .onAppear {
                // Kökün `handleRootAppear`ından TAŞINDI (silinmedi).
                // `.onAppear` bu depoda tek-atış DEĞİLDİR (kök başlığında
                // yazılı) — davranış birebir aynı kalsın diye koşul her
                // görünüşte yeniden okunur.
                if chainBadgeGate() {
                    coachmark.startIfNeeded(.chainBadge)
                }
            }
    }
}


/// Misafir köprüsü (2026-08-15) — ACCOUNT_LINK_REQUIRED'ın İLERLETEN kapısı.
/// state + onReceive + sheet üçlüsü kapsüllü: MainTabView zincirine tek
/// modifier ekler (bilinen type-check sınırı) ve köke reaktif kaynak sokmaz.
/// B1 — BAĞ ZİNCİRİ (2026-08-18): item düştü → **envanterde gör**.
///
/// ═══ NEDEN VAR ═══════════════════════════════════════════════════════════
/// Ölçüm: `LFAPlayView`ın `router.push*` sayısı **0**'dı — üç ekran LFA'ya
/// gidiyor, LFA hiçbir yere gitmiyordu. `ItemDropPopup`ın HER dokunuşu
/// `dismissNow()` idi: oyuncu item kazanıyor, kutlama oluyor, popup
/// kapanıyor — *"bununla ne yapacağım"*ın cevabı YOK. Skill hükmü
/// (`referans/24 §3.1`) bunu birebir yasaklıyor: *"her zihinsel adımın bir
/// tetikleyicisi olmalı… sonraki adımı tetikleyen somut öğe ne?"*
///
/// Köprü `ItemDropPopup`ın köprü satırından post edilir, rota burada iner.
/// Router **host'a enjekte EDİLMEZ** — host MainTabView kökünde mount
/// oluyor ve orada yeni reaktif kaynak yasak; kanonik emsal `.achievementCTA`.
private struct DropInventoryBridge: ViewModifier {
    @Binding var showSidebar: Bool
    let openInventory: () -> Void

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .dropOpenInventory)) { _ in
                // `.achievementCTA`nın denetim fix'i BİREBİR: drawer açıkken
                // route menünün ARKASINA gömülür. Drop popup'ı Omegatsu
                // host'unun içinde (:856) yaşıyor ve drawer'dan (:466) SONRA
                // mount oluyor — yani popup görünürken menü tıklanamaz ama
                // faz sırasında açılmış olabilir; guard o kenar için.
                if showSidebar {
                    withAnimation(.easeInOut(duration: 0.3)) { showSidebar = false }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                        openInventory()
                    }
                } else {
                    openInventory()
                }
            }
    }
}

private struct AccountLinkBridge: ViewModifier {
    @State private var show = false
    /// Duvarı AÇAN yüzeyin adı (PK-surec-09). Bildirimin `object`inden okunur
    /// ve sheet'e geçirilir; böylece `guest_wall_shown` · `account_link_start`
    /// · `account_link_done` ÜÇÜ DE aynı etiketle eşleşir ve huni ray bazında
    /// okunabilir. Yeni bir ABONELİK değil, düz bir `@State` değeri — kökteki
    /// reaktif kaynak sayısı DEĞİŞMEZ (aşağıdaki bütçe notu geçerliliğini korur).
    @State private var kaynak = "unknown"
    /// B1 köprüsünün ihtiyaçları — kök ifadeye ikinci bir `.modifier(...)`
    /// eklemek yerine BURADAN geçiriliyor (aynı bütçe dersi, aşağıya bak).
    @Binding var showSidebar: Bool
    let openInventory: () -> Void

    func body(content: Content) -> some View {
        content
            // ADIM-6 [22] — StreakGuardBridge kök zincirine EKLENEMEDİ: tek
            // modifier bile MainTabView body'sinin type-check bütçesini aşıyor
            // (:312 hatasıyla ölçüldü). ViewModifier gövdesi AYRI ifade =
            // taze bütçe; köprüler bu yüzden burada zincirlenir.
            .modifier(StreakGuardBridge())
            // B1 (2026-08-18) — aynı ders ikinci kez ölçüldü (:319): drop→
            // envanter köprüsü de kök yerine BU zincire katıldı.
            .modifier(DropInventoryBridge(
                showSidebar: $showSidebar,
                openInventory: openInventory
            ))
            // 🔴 HUNİNİN TEK SAYIM NOKTASI (2026-08-22, PK-surec-09).
            //
            // KUSUR NEYDİ: köprü bugün indi ve "misafir→kalıcı dönüşüm 0/14"i
            // düzelttiği İDDİA edildi — ama hiçbir yerinde ölçüm yoktu. İddia
            // ile hiç inmemiş olmak AYIRT EDİLEMİYORDU: ikisinde de sayı 0.
            //
            // NEDEN BURADA, dört post noktasında DEĞİL: `.presentAccountLink`
            // dört yerden post ediliyor. Olay POST'ta basılsaydı TEK duvar
            // gösterimi 2-4 kez sayılır ve dönüşümün PAYDASI şişerdi — yani
            // ölçü, düzeltmeyi başarısız GÖSTERİRDİ. Sayım sunumun FİİLEN
            // doğduğu tek yerde: burada.
            .onReceive(NotificationCenter.default.publisher(for: .presentAccountLink)) { note in
                // `as?` KONTROL EDER, `as` SUSTURUR ([[feedback-cast-iddiadir]]).
                // `object` gevşek tipli ve DIŞARIDAN gelir; etiketsiz post hâlâ
                // yasal olmalı — ölçü o hâlde susmaz, "unknown" der.
                let gelen = (note.object as? String) ?? "unknown"
                // ÇİFT SAYIM KAPISI: duvar ZATEN açıkken `show = true` SwiftUI'da
                // NO-OP'tur — ikinci bir sunum OLMAZ. Olayı koşulsuz basmak,
                // hiç gerçekleşmemiş bir gösterimi saydırırdı. Sayım bu yüzden
                // sunumu doğuran false→true GEÇİŞİNE bağlı, bildirimin
                // varlığına değil.
                guard !show else { return }
                kaynak = gelen
                show = true
                FunnelTelemetry.shared.emit(.guestWallShown, props: ["source": gelen])
            }
            .sheet(isPresented: $show) {
                LinkAccountSheet(source: kaynak)
            }
    }
}


// MARK: - Halka barı, ODANIN KENDİSİNE takılır

/// 🔴 NİYE ODANIN İÇİNE: kabuğa (`Group`) takılan her katman — ister
/// `safeAreaInset` ister `overlay` ister kardeş — ÇİZİLİYOR ama DOKUNUŞ
/// ALMIYOR (ölçüldü). Odanın KENDİ tuşları ise çalışıyor. Bu yüzden bar,
/// odanın kendi görünüm ağacına takılır: dokunuşun çalıştığı yere.
extension View {
    @ViewBuilder
    func halkaBariyle(_ yuzey: BottomTab, _ kok: MainTabView) -> some View {
        self.safeAreaInset(edge: .top, spacing: 0) {
            kok.halkaBariIcin(yuzey)
        }
    }
}


// MARK: - YÜZEY KABI — yayını DUYAN yaprak

/// 🔴 NİYE VAR (2026-08-30, ölçümle bulundu):
/// `MainTabView` kökü, bu kod tabanının kendi kuralı gereği hiçbir şeyi
/// gözlemiyor (build 214: "kök hiçbir VM observe etmez"). Bunun bedeli
/// bugün ölçüldü: tuşa basılıyor, eylem koşuyor, yönlendiriciye DOĞRU değer
/// yazılıyor (`YAZ:EV` izi düştü) — ama KÖK bu yayını duymadığı için ekran
/// değişmiyordu. Bütün gün "tuşlar çalışmıyor" sanılan şey buydu.
///
/// Çözüm kodun kendi deseni: yayını KÖK değil, küçük bir YAPRAK duyar
/// (emsal: `GlobalLoadingOverlayHost`, `CoachmarkBridge`). Kök ellenmez,
/// yalnız hangi yüzeyin çizileceği bu yaprakta kararlaşır.
private struct YuzeyKabi<Icerik: View>: View {
    @EnvironmentObject private var router: MainFlowRouter
    @ViewBuilder let icerik: () -> Icerik
    var body: some View { icerik() }
}


// MARK: - ALT ŞERİT — yayını KENDİ gövdesinde duyan bileşen

/// Tek tuş + Market kapısı. Kök (`MainTabView`) yayını duymadığı için
/// "hangi yüzeydeyiz" koşulları BURADA okunur; gezinildikçe tazelenir.
/// (Ölçüldü: kökte okununca Market kapısı Terminal'e varınca belirmiyordu.)
private struct AltSerit: View {
    /// 🔴 YÜZEY PARAMETRE OLARAK GELİR, BURADA GÖZLENMEZ (2026-08-30, ölçüldü).
    /// Bu şerit `@EnvironmentObject` ile yönlendiriciyi gözlüyordu ve YAYINI
    /// DUYMUYORDU: gezinildikten sonra kök doğru değeri görürken (`SB=main`)
    /// şerit eskide kalıyordu (`SB=streak`) — Market kapısı bu yüzden
    /// Terminal'e varınca belirmiyordu. Aynı nesne (id eşitti), farklı görüş.
    /// Değer yukarıdan geçince şerit girdisi değişir ve kesin tazelenir.
    /// 🔴 YÜZEY PARAMETRE OLARAK GELİR ve bu şerit KÖKÜN DOĞRUDAN ÇOCUĞU
    /// DEĞİL, `YuzeyKabi`nin içindedir (2026-09-04, E2…E8 izleriyle ölçüldü):
    /// kökün doğrudan çocuğuyken yeni değer ona TESLİM EDİLMİYORDU —
    /// parametre, @EnvironmentObject, Equatable, environment anahtarı: hiçbiri
    /// gövdeyi yeniden koşturmadı; `.id` koşturdu ama şeridi yeniden kurup
    /// madalyonu bir an yok etti. Yaprağın içindeki çocuklar (EV↔ODA geçişi,
    /// TabView seçimi) yeni değeri alıyor; şerit oraya taşındı.
    let yuzey: BottomTab
    let locked: Bool
    let dimmed: Bool
    let onMarket: () -> Void
    let onEsc: () -> Void
    let onHold: () -> Void

    var body: some View {
        // Şerit içerik boyutundadır; yerleşimi `safeAreaInset(edge: .bottom)` verir.
        VStack(spacing: 0) {
            // MARKET'İN TEK KAPISI (SPEC §1) — yalnız TERMİNAL'de.
            // 🔴 PADDING'LER SABİT, `normalize*` DEĞİL (2026-09-04, 21 ölçüm turu):
            // bu gövde `.padding(.bottom, normalizeHeight(6))` çağırırken şerit
            // yüzey değişince BİR DAHA GÜNCELLENMİYORDU — madalyon etiketi EV'de
            // kalıyor, Market kapısı Terminal'de doğmuyordu. Aynı gövde sabit
            // `6` ile güncelleniyor; `.padding`in kendisi değil, `normalizeHeight`
            // (gövde değerlendirmesi ortasında UIKit penceresinden
            // `safeAreaInsets` okur — `Normalize.computeUsableSize`) sonucu
            // değiştiriyor. SwiftUI'ın bu güncellemeyi neden düşürdüğü ÖLÇÜLEMEDİ;
            // ölçülen tek değişkenli fark budur. Alt bileşenler (`EscMedallion`,
            // `MarketKapisi`) kendi gövdelerinde `normalize*` kullanıyor ve
            // güncelleniyor; kural bu KÖK-seviyesi şeridin gövdesi için.
            // Parmak testleri ④ (kapı) ve ⑥ (etiket) bunu nöbet tutar.
            if yuzey == .main {
                MarketKapisi(onGir: onMarket)
                    .padding(.horizontal, 14)
                    .padding(.bottom, 6)
            }
            EscMedallion(
                isOnEV: yuzey == .ev,
                isLocked: locked,
                dimmed: dimmed,
                onTap: onEsc,
                onHold: onHold
            )
            .padding(.bottom, 6)
        }
        .frame(maxWidth: .infinity)
        // Şerit artık sayfanın DIŞINDA (dikey kardeş, 7.20): altındaki zemin kökün
        // arka planı olurdu (gri). Tuvalin zemini deepNavy (SPEC tasarım dili);
        // ev göstergesinin altına da uzanır.
        .background(Color.deepNavy.ignoresSafeArea(edges: .bottom))
    }
}





