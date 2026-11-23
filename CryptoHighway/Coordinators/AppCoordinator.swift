import Combine
import FirebaseAuth
import SwiftUI
import UIKit

@MainActor
final class AppCoordinator: Coordinator {
    private var window: UIWindow?
    private var cancellables: Set<AnyCancellable> = []
    private let session = SessionManager.shared

    private var isInInitialSignupFlow = false
    private var isShowingAuthFlow = false

    private let userVM = UserViewModel()
    private let realTimeVM = RealTimeViewModel()
    private let storeItemsVM = StoreItemsViewModel()
    private let friendsVM = FriendsViewModel()
    private let marketVM = MarketViewModel()
    // OrderViewModel now created locally in each view that needs it
    private let signalVM = SignalViewModel()
    private let positionsVM = PositionsViewModel()
    private let favoritesVM = FavoritesViewModel()
    private let symbolSearchVM = SymbolSearchViewModel()
    private let authVM = AuthViewModel()
    private let caravanVM = CaravanViewModel()
    private let caravanTopupsVM = CaravanTopupsViewModel()
    private let leaderBoardVM = LeaderBoardViewModel()
    private let lfaVM = LFAViewModel()
    private let lfaStore = LFAStore()
    private let avatarVM = AvatarViewModel()
    private let appInfoVM = AppInfoViewModel()
    private let itemsVM = ItemsViewModel()
    private let gamesVM = GamesViewModel()
    private let notificationsVM = NotificationsDevicesViewModel()
    private let notificationsPreferencesVM = NotificationsPreferencesViewModel()
    private let marketplaceVM = MarketPlaceViewModel()
    private let pnlStatsVM = PnlStatsViewModel()
    private let tradeVM = TradeViewModel()
    private let disclaimerVM = DisclaimerViewModel()
    // Bağlamsal tutorial (coachmark) — app lifecycle boyunca tek instance,
    // tüm ekranlar paylaşır (per-screen done flag'leri içeride UserDefaults'ta).
    private let tutorialCoordinator = TutorialCoordinator()

    private var isVideoFinished: Bool = false
    private var isDataFetchFinished: Bool = false
    
    /// İnternet kesildiğinde önceki ViewController'ı saklamak için
    private var savedViewController: UIViewController?
    /// MaintenanceView gösterilip gösterilmediğini takip eder
    private var isShowingNoInternet: Bool = false
    /// #461: perde açıkken sunucuya geri çekilmeli soran döngü (1 · 2 · 4 … 30 sn). Perde YALNIZ yol
    /// bildirimine bağlı kalmaz — bildirim takılırsa (19 dk olayı) yoklama kapatır.
    private let cevrimdisiYoklama = CevrimdisiDonusYoklamasi()
    /// Zorla-güncelleme perdesi açık mı — TERMİNAL durumdur, geri dönüşü yoktur.
    /// `isShowingNoInternet`den ayrı tutuluyor: o perde geçicidir ve
    /// `restorePreviousView()` onu kaldırır; bu perde kaldırılmaz.
    private var isShowingForceUpdate: Bool = false
    /// Ekrandaki (ya da çevrimdışı perdenin arkasında bekleyen) uyanış kökü.
    /// ZAYIF: auth akışı kökü değiştirirse kendiliğinden düşer ve kilit
    /// açılır — ayrı bir sıfırlama yolu unutulamaz.
    private weak var uyanisHost: UIViewController?
    /// Uyanış "Open the terminal" ile bitti ve oyuncunun seçimi Classic'te kaldı
    /// (h.46a): etiket = varış — Classic'in Terminal ekranı yeni kökte itilir.
    private var classicTerminalIstegi = false
    /// M5 · I6-b sunum paneli: bir sonraki uyanış kökü bu vuruştan başlar (`SKSunumKapisi`).
    private var sunumVurusu: SKVurus?

    init(window: UIWindow?) {
        self.window = window
    }

    /// 🔴 KABUK KARNE ROTASI — DEBUG-only (M1-B2 · h.51, Reader onayı
    /// 2026-09-21). Kabuk oturumun ARKASINDA yaşıyor: `startMainFlow()`
    /// yalnız `SessionManager.phase == .signedIn` olunca koşuyor ve bu
    /// oturumun `secrets/` izni kapalı olduğu için `sim-probe.sh`ın token
    /// yolu da kapalı. Yani kabuğun karesi başka türlü ALINAMIYORDU.
    ///
    /// ⚠ NE YAPMAZ: sahte oturum kurmaz, ağa yazmaz, sahte veri üretmez.
    ///   ViewModel'ler boş doğar; bakiye `-`, seri `DAY ONE` gösterir —
    ///   yani "her şey gerçek" kuralının dürüst boş hâli. Ölçülen şey
    ///   KABUKTUR; gövde için raporda "ölçülemedi" yazar.
    /// ⚠ Release'e derlenmez.
    static let kabukProbu: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-kabukProbe")
        #else
        return false
        #endif
    }()

    func start() {
        SKSunumKapisi.ortak.bagla(pencere: window) { [weak self] v in   // M5 · I6-b presenter (yetkisizde jest yok)
            self?.sunumVurusu = v; self?.uyanisHost = nil; self?.startMainFlow()
        }
        #if DEBUG
        if SKOrsProbu.kur(window) { return }   // M2 I3-a: `-sk_ors` kare kökü (SKOrsPaneli.swift)
        // #455 — `-sk_p10_375` de P11 ölçümü gibi oturumsuz kökte: kabuk overlay'i hesapsız simde tanıtım ekranının
        // arkasında kalıyor, ölçüm hiç başlamıyordu (fikstür, ağ/yazım/hesap yok).
        if SKP10GenislikOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP10GenislikOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // I-P11b — `-sk_p11_375`: 375 pt sığma ölçümü oturumsuz kökte (yalıtım; fikstür, ağ/yazım/hesap yok). Kabuktaki
        // overlay girişten sonra çizilir: hesapsız simde giriş ekranında, hesaplı simde canlı oturumla takılıyordu.
        if SKP11GenislikOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP11GenislikOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // #459 — `-sk_x459_pop_vitrin <ilk|tasindi>`: Signal kutlama pop'u (gerçek `RealizePopView`, SignalViewModel'in
        // gerçek dizeleri; canlıda 1,4 sn yaşar, kare yakalanamıyordu). Oturumsuz kök; ağ/yazım/hesap yok.
        if SKX459PopVitrini.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKX459PopVitrini())
            window?.makeKeyAndVisible()
            return
        }
        // #490 — `-sk_x490_pozisyon_olcum`: Terminal açık pozisyon kartının yan yana satırları + CH_13 satırı (gerçek
        // bileşenler, oturumsuz kök; ağ/yazım/hesap yok). Kare `simctl io screenshot`.
        if SKX490PozisyonOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKX490PozisyonOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // #483 — `-sk_x483_kayit_olcum`: Terminal imzalı işlem kaydı + kapanış karnesi (gerçek bileşenler, oturumsuz kök;
        // ağ/yazım/hesap yok, kayıt Terminal probunun `kapali-satir` durumu). Kare `simctl io screenshot`.
        if SKX483KayitOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)   // Terminal SK kabuğunda: oyuncunun teması (lansman Default = mono gövde)
            window?.rootViewController = UIHostingController(rootView: SKX483KayitOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // #470 — `-sk_x470_activity_olcum`: Classic › Activity PNL satırı + kart alt satırı (gerçek bileşenler, oturumsuz kök;
        // ağ/yazım/hesap yok). Kare `simctl io screenshot`, yazı boyu simin `content_size`ı.
        if SKX470ActivityOlcumu.acik {
            _ = LanguageManager.shared
            window?.rootViewController = UIHostingController(rootView: SKX470ActivityOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // #469 — `-sk_x469_rozet_olcum`: rozet puntosu + Terminal satırı sığma ölçümü (ref402, oturumsuz kök; ağ/yazım/hesap yok).
        if SKX469RozetOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            SKX469RozetOlcumu.tohumla()
            window?.rootViewController = UIHostingController(rootView: SKX469RozetOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // #458 — `-sk_p03_karne_olcum`: P03 «Kırılım defterin» + P05 tablosu sığma ölçümü, P12'ninki gibi oturumsuz kökte
        // (canlı karnenin sayıları fikstürde; ağ/yazım/hesap yok).
        if SKP03KarneOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP03KarneOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // I-P12b — `-sk_p12_375`: P12 karnesinin 375 pt sığma ölçümü, P11'inki gibi oturumsuz kökte (fikstür, ağ/yazım/hesap yok).
        if SKP12GenislikOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP12GenislikOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // I-P14 rol düzeltmesi — `-sk_tus_vitrini`: tuş vitrini de oturumsuz kökte (hesapsız simde kabuk overlay'i giriş
        // ekranının arkasında kalıyordu; P11 ölçümüyle aynı yalıtım, fikstürsüz gerçek sözler, ağ/yazım yok).
        if SKTusVitrini.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKTusVitrini())
            window?.makeKeyAndVisible()
            return
        }
        // X131 — `-sk_perde_vitrini`: Reader yükleme perdesinin görsel kabul karesi (gerçek bileşen + gerçek not;
        // perde bugün yalnız bekleme anında görünür, kare yakalayamıyordu). Oturumsuz kök, ağ/yazım yok.
        if ProcessInfo.processInfo.arguments.contains("-sk_perde_vitrini") {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: ReaderLoadingView(note: AppLocale.t("loading.firstMaster")))
            window?.makeKeyAndVisible()
            return
        }
        // I-P16a — `-sk_p16_vitrin`: P16 ekranının görsel kabul karesi (C-P16 dersi Server'da yok; aynı yalıtım, fikstür Server
        // şemalarıyla doğrulanmış, ağ yalnız grafiğin canlı mumu).
        // I-P18b — `-sk_p18_vitrin`: P18 ekranının görsel kabul karesi (P18 dersi Server'da `denetimli`; P16 vitrini emsali).
        if SKP18Vitrini.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP18Vitrini().environment(\.skKotasyonEtiketiSarar, true))  // #443: Train yığınıyla aynı
            window?.makeKeyAndVisible()
            return
        }
        if SKP16Vitrini.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP16Vitrini().environment(\.skKotasyonEtiketiSarar, true))  // #443: Train yığınıyla aynı
            window?.makeKeyAndVisible()
            return
        }
        // I-P17a — `-sk_p17_vitrin`: P17 ekranının on bir ara hâli + ders kartı (ders `denetimli`, 72 sa bölge canlıda tetiklenemez;
        // aynı yalıtım, fikstür Server şemalarıyla doğrulanmış, ağ yalnız grafiğin canlı mumu).
        if SKP17Vitrini.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP17Vitrini().environment(\.skKotasyonEtiketiSarar, true))  // #443: Train yığınıyla aynı
            window?.makeKeyAndVisible()
            return
        }
        // #462 — `-sk_p03_vitrin`: P03 çağrı kartının canlı kırılıma bağlı hâlleri + tur sonu karnesi (TF 2017 son tarama 7–10'da
        // ölçülemedi); aynı yalıtım, fikstür Server'ın kendi yolundan + Zod'lu, ağ yalnız grafiğin canlı mumu.
        if SKP03Vitrini.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP03Vitrini().environment(\.skKotasyonEtiketiSarar, true))  // #443: Train yığınıyla aynı
            window?.makeKeyAndVisible()
            return
        }
        // I-P14a — `-sk_p14_375`: P14 kare 2 görsel kabul + 375 pt sığma ölçümü (aynı yalıtım; fikstür Server'ın gerçek cevabı).
        if SKP14GenislikOlcumu.acik {
            _ = LanguageManager.shared
            TemaYonetici.ortak.kapsamSec(.sk)
            window?.rootViewController = UIHostingController(rootView: SKP14GenislikOlcumu())
            window?.makeKeyAndVisible()
            return
        }
        // sk-bonjour — `-sk_kesif_probe`: sunucu keşfinin kare kanıtı (yalıtım;
        // oturum ve faz gözlemcisi kurulmaz, ölçüm `SKSunucuKesfiProbu`da).
        if SKSunucuKesfiProbuKapisi.acik {
            window?.rootViewController = UIHostingController(rootView: SKSunucuKesfiProbu())
            window?.makeKeyAndVisible()
            return
        }
        // h.53 — `-skEsik`: SK eşiği oturumsuz (yalıtım; faz gözlemcisi yok).
        // Disclaimer kararı YEREL okumadır (`checkFirstLaunch`), ağ yok.
        if SKEsikProbu.acik {
            _ = LanguageManager.shared
            disclaimerVM.checkFirstLaunch()
            window?.makeKeyAndVisible()
            startAuthFlow()
            return
        }
        if Self.kabukProbu || SKUyanisProbu.baslangic != nil {
            _ = LanguageManager.shared
            // Uyanış probe'u da disclaimer'a uyar: kabul edilmemişse modal
            // gelir ve intro saati bekler (h.53 ölçümü). Kabuk probe'u değişmez.
            if SKUyanisProbu.baslangic != nil { disclaimerVM.checkFirstLaunch() }
            window?.makeKeyAndVisible()
            // Faz gözlemcisi KURULMAZ: kurulsaydı `.signedOut` gelir ve auth
            // akışı kabuğun üstüne binerdi. Probe bir kısayol değil, bir
            // YALITIMDIR.
            startMainFlow()
            return
        }
        #endif
        // Dil default'unu (cihaz dili/bölgesi → tr/en) ilk render'dan ÖNCE
        // hesaplat — LanguageManager.init app_language anahtarını set eder.
        _ = LanguageManager.shared
        // YEREL SUNUCU KEŞFİ KAPISI (2026-09-28, sk-bonjour): ilk ağ çağrıları
        // Bonjour keşfini en çok `SKSunucuKesfi.acilisTavani` bekler (splash
        // videosunun arkasında), bulunamazsa gömülü adresle gider. Keşif
        // kapalı derlemede (App Store) blok SENKRON koşar — sıra bugünküyle
        // aynı. Faz gözlemcisi `.loading`te splash'ta kalır; beklemek onu bozmaz.
        SKSunucuKesfi.shared.bekle {
            SessionManager.shared.start()
            self.disclaimerVM.fetchDisclaimer()
        }
        self.observePhaseAndRoute()
        self.observeNetworkStatus()
        // Splash'ı root olarak göster ve ardından mevcut oturum durumuna göre yönlendir
        let splash = SplashVideoView { [weak self] in
            self?.handleVideoFinished()
        }
        let splashHost = UIHostingController(rootView: splash.skMetinBoyuSiniri())
        window?.rootViewController = splashHost
        window?.makeKeyAndVisible()
        // Sürüm kapısı KÖK KURULDUKTAN SONRA çağrılır. Sırası ters olsaydı
        // DEBUG probe dalı (senkron) perdeyi kurar, hemen ardından splash onu
        // EZERDİ — kanıt karesi hiç görünmezdi. (`getAppInfo` ağa çıkar:
        // keşif kapısının ardında, yukarıdaki bloktan SONRA sıraya girer.)
        SKSunucuKesfi.shared.bekle { self.checkMinVersionGate() }
    }

    // MARK: - Zorla Güncelleme (minVersion)

    /// ═══ NEDEN VAR ═══════════════════════════════════════════════════════
    /// Sahadaki bozuk bir build'i durduracak TEK mekanizma buydu ve ölüydü:
    /// `AppInfoViewModel.getAppInfo()` hiçbir yerden çağrılmıyor, `minVersion`
    /// hiçbir yerde okunmuyordu (2026-08-22 · PK-guvenlik-02). Sunucu doğru
    /// cevabı veriyordu, dinleyen yoktu.
    ///
    /// ═══ AN-0'A AĞIR YÜK BİNMEZ ══════════════════════════════════════════
    /// Çağrı ATEŞLE-UNUT: `startPrefetchingData`ın `withTaskGroup`ına
    /// KATILMIYOR, `isDataFetchFinished` kapısına dokunmuyor. Cevap gecikirse
    /// ya da hiç gelmezse oyun bugünküyle birebir aynı hızda açılır.
    private func checkMinVersionGate() {
        #if DEBUG
        // ── UI-PROBE (yalnız DEBUG) — İKİ YÖNLÜ kanıt karesi içindir.
        //   simctl launch <sim> com.pcs.cryptohighway -minVersionProbe 99.0.0 → perde
        //   simctl launch <sim> com.pcs.cryptohighway -minVersionProbe 1.0.0  → normal akış
        // Tek kare KABUL EDİLMEZ: "her zaman perde gösteren" kırık bir
        // uygulama da tek kareyi geçerdi.
        //
        // Probe kapıyı BYPASS ETMEZ — gerçek `SemanticVersion.isBelow`
        // karşılaştırmasını koşar, yalnız ağ cevabının yerine sabit bir
        // sürüm koyar. Böylece kare, sahada koşacak mantığın kanıtıdır.
        if let ix = ProcessInfo.processInfo.arguments.firstIndex(of: "-minVersionProbe"),
           ProcessInfo.processInfo.arguments.indices.contains(ix + 1) {
            let enjekte = ProcessInfo.processInfo.arguments[ix + 1]
            if SemanticVersion.isBelow(appInfoVM.localAppVersion, enjekte) {
                showForceUpdateGate()
            }
            return  // ağa BİLEREK çıkılmaz: kare deterministik olsun
        }
        #endif

        appInfoVM.getAppInfo(onSuccess: { [weak self] in
            self?.enforceMinVersionGate()
        })
    }

    /// Kararın TEK noktası. `isBelowMinVersion` fail-open'dır: `appInfo` nil,
    /// alan boş ya da ayrıştırılamaz ise `false` döner ve buradan hiçbir şey
    /// olmaz. Bir seed hatası ("minVersion" = "" / "latest") oyuncuları
    /// topluca kilitleyemez.
    private func enforceMinVersionGate() {
        guard appInfoVM.isBelowMinVersion else { return }
        showForceUpdateGate()
    }

    /// ═══ NEDEN PUSH DEĞİL, KÖK DEĞİŞİMİ ══════════════════════════════════
    /// `MainFlowRouter.pushMaintenance` bu iş için YETMEZ: oraya itilen bakım
    /// ekranının "Try again" düğmesi `pop()` çağırır (MainFlowRouter, SEMBOL
    /// `case .maintenance` dalı) ve geri jesti de açıktır. Yani zorla-güncelleme
    /// duvarı tek dokunuşla aşılırdı — VAR OLAN ama ANLAM TAŞIMAYAN bir kapı.
    /// Emsal olarak bu dosyanın kendi `showNoInternetView()` mekanizması
    /// kullanılıyor: kökün kendisi değişir, altında yığın kalmaz.
    ///
    /// ═══ NEDEN "Try again" YOK (onRetry: nil) ════════════════════════════
    /// `MaintenanceView`ın başarısızlık satırı bağlantı hikâyesine bağlıdır
    /// ("Still no connection. Check Wi-Fi or mobile data."). Sürüm duvarında
    /// o cümleyi basmak oyuncuya YANLIŞ sebep söylemek olurdu. Sessiz bir
    /// düğme de butonsuz ekran kadar kötüdür (MaintenanceView'ın kendi dersi).
    /// Bu perdenin çıkışı gerçek ve tek: App Store'dan güncellemek.
    private func showForceUpdateGate() {
        guard !isShowingForceUpdate else { return }
        guard let window = window else { return }
        isShowingForceUpdate = true

        let gate = MaintenanceView(
            title: "forceUpdate.title",
            description: "forceUpdate.body"
        )
        .environment(\.locale, LanguageManager.shared.locale)
        let hosting = UIHostingController(rootView: gate.skMetinBoyuSiniri())

        // Çevrimdışı perdesi açıkken kökü yazmak onu EZERDİ; sözleşme
        // `startAuthFlow`/`startMainFlow` ile aynı: dönülecek ekranı değiştir.
        if isShowingNoInternet {
            savedViewController = hosting
            return
        }

        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.
                UIView.performWithoutAnimation {
                    window.rootViewController = hosting
                }
            },
            completion: nil
        )
    }

    private func observePhaseAndRoute() {
        SessionManager.shared.$phase
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] phase in
                guard let self = self else { return }
                switch phase {
                case .loading:
                    // splash'ta kal
                    break
                case .signedOut:
                    self.isInInitialSignupFlow = false
                    self.startAuthFlow()
                case .signingUp:
                    // Ekranda AKTİF bir signup var — kullanıcının yazdıklarını
                    // sıfırlamayız (mevcut davranış, aynen korunur).
                    if self.isInInitialSignupFlow { break }

                    // YETİM HESAP KURTARMA (2026-08-05, canlı bug):
                    // Firebase oturumu geçerli + e-posta doğrulanmış, ama
                    // backend'de kayıt YOK. Bu kullanıcıyı AuthOptions'a atmak
                    // kalıcı kilit üretiyordu: "Register" → Firebase "email
                    // already in use", "Sign in" → başarıyla girer ve yine
                    // AuthOptions. Çıkışsız döngü. Doğru hedef baştan kayıt
                    // değil, PROFİL TAMAMLAMA.
                    //
                    // `isShowingAuthFlow` guard'ından ÖNCE duruyor: kilitli
                    // kullanıcı çoğu zaman tam da Sign In ekranındayken bu
                    // phase'e düşüyor ve o guard yüzünden hiçbir şey olmuyordu
                    // ("giriş yaptım, ekran öylece kaldı").
                    if self.isPendingProfileRecovery {
                        self.startAuthFlow(resumeProfile: true)
                        break
                    }

                    if self.isShowingAuthFlow { break }

                    self.startAuthFlow()
                case .needsEmailVerify( _):
                    // Email verification gerekiyor
                    self.isInInitialSignupFlow = false
                    self.startAuthFlow()
                case .signedIn(_):
                    self.isInInitialSignupFlow = false
                    self.startPrefetchingData()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Network Monitoring
    
    private func observeNetworkStatus() {
        NetworkMonitor.shared.$isConnected
            .dropFirst() // Başlangıçtaki değeri atla, sadece değişimleri dinle
            .removeDuplicates()
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main) // Ek güvenlik için debounce
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isConnected in
                guard let self = self else { return }
                if isConnected {
                    // İnternet geri geldi - önceki ekrana dön
                    self.restorePreviousView()
                } else {
                    // İnternet kesildi - MaintenanceView göster
                    self.showNoInternetView()
                }
            }
            .store(in: &cancellables)

        // #461: her yol bildirimi (Wi-Fi geldi, arayüz değişti — durum "unsatisfied" kalsa da) perde açıkken
        // geri çekilmeyi sıfırlar ve hemen yoklar.
        NetworkMonitor.shared.yolGuncellendi
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                guard let self, self.isShowingNoInternet else { return }
                self.cevrimdisiYoklama.hemenDene()
            }
            .store(in: &cancellables)

        // #461: arkadayken yoklama askıda (pil/ağ); öne gelişte hemen yoklanır, geri çekilme baştan.
        NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .sink { [weak self] _ in self?.cevrimdisiYoklama.askiyaAl() }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                guard let self, self.isShowingNoInternet else { return }
                self.cevrimdisiYoklama.hemenDene()
            }
            .store(in: &cancellables)
    }

    /// #461: sunucu bağlantıyı kanıtladı (yoklama ya da «Tekrar dene»). Önce bayrak döner (`RealTimeService`
    /// soketi yeniden açar, `.skBaglantiDondu` ile ekranlar sunucudan tazelenir), sonra perde kalkar ve kullanıcı
    /// kaldığı köke döner. Bayrak zaten döndüyse sink'in `restorePreviousView`ı guard'la zararsız no-op olur.
    private func baglantiKanitlandi() {
        NetworkMonitor.shared.yoklamaUlasti()
        restorePreviousView()
    }

    /// `probeConnectivity`nin async yüzü (yoklama döngüsü için).
    private func baglantiyiYokla() async -> Bool {
        await withCheckedContinuation { devam in
            let tek = TekAtisDevami(devam)
            probeConnectivity { tek.dondur($0) }
        }
    }
    
    private func showNoInternetView() {
        guard !isShowingNoInternet else { return }
        guard let window = window else { return }
        // ÇIKIŞSIZLIK KORUMASI (2026-08-05): geri dönülecek bir ekran YOKSA
        // devralma da yapılmaz. Eskiden root nil iken de devralınıyordu;
        // `savedViewController` nil kalıyor, `restorePreviousView` guard'ında
        // düşüyor ve bağlantı geri gelse bile ekran KALICI oluyordu.
        guard let currentRoot = window.rootViewController else { return }

        // Mevcut ViewController'ı sakla
        savedViewController = currentRoot
        isShowingNoInternet = true

        let maintenanceView = MaintenanceView(
            title: AppLocale.t("maintenance.offline.title"),
            description: AppLocale.t("maintenance.offline.body"),
            onRetry: { [weak self] done in
                self?.retryAfterNoInternet(done)
            }
        )
        .environment(\.locale, LanguageManager.shared.locale)

        let hosting = UIHostingController(rootView: maintenanceView.skMetinBoyuSiniri())

        // #461: perde artık yol bildirimini BEKLEMEZ — sunucuya geri çekilmeli sorar, cevap gelince kendiliğinden kapanır.
        cevrimdisiYoklama.baslat(
            yokla: { [weak self] in await self?.baglantiyiYokla() ?? false },
            dondu: { [weak self] in self?.baglantiKanitlandi() }
        )

        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.
                UIView.performWithoutAnimation {
                    window.rootViewController = hosting
                }
            },
            completion: nil
        )
    }
    
    private func restorePreviousView() {
        guard isShowingNoInternet else { return }
        guard let window = window,
              let savedVC = savedViewController else { return }
        
        isShowingNoInternet = false
        // #461: perde kalktı — yoklama döngüsü biter (ağa artık sorulmaz).
        cevrimdisiYoklama.durdur()

        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.
                UIView.performWithoutAnimation {
                    window.rootViewController = savedVC
                }
            },
            completion: { [weak self] _ in
                self?.savedViewController = nil
            }
        )
    }

    /// "Tekrar dene" — çevrimdışı ekranının çıkış kapısı.
    ///
    /// NEDEN MONİTÖRE SORMUYORUZ: ekranı açan `NWPathMonitor` yalnız YOL
    /// durumunu bildirir. VPN kill-switch'i, kaptif portal ve yol raporu
    /// takılı kalan kurulumlarda monitör "unsatisfied" derken URLSession
    /// pekâlâ çalışır — o hâlde monitörün fikrini beklemek kullanıcıyı
    /// süresiz hapsetmek olurdu. Karar sunucunun cevabına bırakılır.
    private func retryAfterNoInternet(_ completion: @escaping (Bool) -> Void) {
        probeConnectivity { [weak self] isReachable in
            guard let self, isReachable else {
                completion(false)
                return
            }
            // Önce görünüm durumunu kapat, SONRA ekranı değiştir: sırası ters
            // olsaydı @State'i kaldırılmakta olan bir host üzerinde
            // güncellerdik.
            completion(true)
            // #461: eskiden NetworkMonitor'a BİLEREK dokunulmuyordu; `isConnected` false kalınca
            // `RealTimeService` (aynı bayrağa kapılı) soketi açmıyor, perde kalksa da oyun bayat kalıyordu.
            // Sunucu cevabı kanıttır: bayrak döner (soket + ekran tazelemesi), sonra perde kalkar.
            self.baglantiKanitlandi()
        }
    }

    /// Bağlantının GERÇEK kanıtı: HERHANGİ bir HTTP cevabı (404 dahil) yeter —
    /// gövde değil, cevabın kendisi aranıyor. Önbellek bilerek atlanır, yoksa
    /// çevrimdışıyken bile "başarılı" bir cevap dönebilirdi.
    private func probeConnectivity(completion: @escaping (Bool) -> Void) {
        // API adresi yok (OFFLINE derleme): sunucu cevabı gelemez.
        guard let taban = APIConfig.adres else {
            DispatchQueue.main.async { completion(false) }
            return
        }
        var hedef = taban
        #if DEBUG
        // #461 prova: kopuş penceresinde yoklama çözülemeyen ada gider (`.invalid`, RFC 2606 — 05:23 olayındaki
        // `getaddrinfo ENOTFOUND`un birebiri: HTTP cevabı yok).
        if SKX461KopusProvasi.kopuk, let kapali = URL(string: "http://sk-x461-kopus.invalid/") { hedef = kapali }
        #endif
        var request = URLRequest(
            url: hedef,
            cachePolicy: .reloadIgnoringLocalAndRemoteCacheData,
            timeoutInterval: 8
        )
        request.httpMethod = "HEAD"
        URLSession.shared.dataTask(with: request) { _, response, _ in
            let isReachable = (response as? HTTPURLResponse) != nil
            DispatchQueue.main.async { completion(isReachable) }
        }.resume()
    }

    // Plan §60 PASS 5 (2026-04-27) — Pro tab AKTİF (showProTab=true).
    // Cold-boot prefetch storeItems firstPage + currentSignal aktif; Pro tab
    // (CryptoView, Market) açıldığında ilk render'da empty state yerine
    // pre-fetched veri görünür.
    private static let isTradingFeaturesEnabled = true

    private func startPrefetchingData() {
        Task {

            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    await self.caravanVM.getCurrentCaravanRotation()
                }
                group.addTask { await self.caravanTopupsVM.load() }
                group.addTask { await self.authVM.getAuthUser() }
                // h.52 — uyanış kapısının hesap kaydı (tavan 2 sn; gerekmiyorsa ağa çıkmaz).
                group.addTask { @MainActor in
                    await SKUyanisHesapKaydi.yukle(sorguGerekli: SKUyanisKapisi.sorguGerekli)
                }
                // Blok 245 — kaybolan uyanış bitişi (`complete`) yeniden; kapıdan
                // bağımsız, ateşle-unut (grubu bekletmez).
                group.addTask { @MainActor in SKUyanisHesapKaydi.bitisiGarantile() }
                // X381 — SK kabuğunda açılışın ilk ekranı Terminal: fiyat deposu + tik saati video sürerken dinlemeye,
                // grafiğin mum okuması da o sırada başlar (ateşle-unut, grubu bekletmez). Classic'te başlamaz.
                group.addTask { @MainActor in
                    guard SKKabukSecimi.ortak.mod == .sk else { return }
                    SKTerminalBesleme.erkenDinle()
                    SKGrafikOnYukleme.baslat(sembol: SKTerminalDurumu.ortak.sembol)
                }

                if Self.isTradingFeaturesEnabled {
                    group.addTask {
                        await self.storeItemsVM.loadFirstPage(forceRefresh: true)
                    }
                    group.addTask { await self.signalVM.getCurrentSignal() }
                }
            }

            self.handleDataFinished()
        }
    }

    private func handleVideoFinished() {
        isVideoFinished = true
        checkAndNavigate()
    }

    private func handleDataFinished() {
        isDataFetchFinished = true
        // Blok 355 · Ö2-a: Living Glass pipeline ön-ısıtma — arka iş parçacığı,
        // bir kez; Pro'ya ilk dokunuşta ana thread Metal derlemesini beklemez.
        LivingGlassPipeline.shared.isit()
        checkAndNavigate()
    }

    /// Uyanış töreninin kapı penceresi — ana pencerenin ÜSTÜNDE, kendi kökünde. Kabuk
    /// altta kurulurken perde zaten çizilidir (yarım kabuk görünmez). Açılış başına bir kez
    /// (`AwakeningGate`); `NewTerminalView`'daki `AwakeningHost` aynı bayrağa bakar, ikinci kez
    /// oynamaz. `celebrationsOn` kapalıysa tören yok (eski davranış).
    private var uyanisPenceresi: UIWindow?

    /// X279 · DEBUG kare kapısı `-sk_yol itemTerminal` açılışı Item Terminal'e götürür (`SKKokKabuk.yolArgumaniyla`);
    /// 11-10 ölçümünün (`XIT-OLCUM-550.md`) yolu budur. RELEASE'te argüman okunmaz: her zaman `false`.
    private static var yolArgumaniItemTerminal: Bool {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-sk_yol"), ix + 1 < a.count {
            return SKYol(rawValue: a[ix + 1]) == .itemTerminal
        }
        #endif
        return false
    }

    private func uyanisiKapidaBaslat() {
        guard uyanisPenceresi == nil, !AwakeningGate.hasAwakenedThisLaunch,
              EffectsSettings.celebrationsOn, let sahne = window?.windowScene else { return }
        AwakeningGate.hasAwakenedThisLaunch = true
        let perde = UIWindow(windowScene: sahne)
        SKMetinSozlesmesi.pencereSiniri(perde)   // Onay 294 · 1.b: aynı sınır
        perde.windowLevel = .normal + 1
        perde.backgroundColor = .clear
        let kok = UIHostingController(rootView: AwakeningOverlay(bitti: { [weak self] in
            self?.uyanisPenceresi?.isHidden = true
            self?.uyanisPenceresi = nil
        }).skMetinBoyuSiniri())
        kok.view.backgroundColor = .clear
        perde.rootViewController = kok
        perde.isHidden = false
        uyanisPenceresi = perde
    }

    private func checkAndNavigate() {
        if isVideoFinished && isDataFetchFinished {
            startMainFlow()
        }
    }

    /// Kurtarma YALNIZ gerçekten yetim durumda açılır:
    /// Firebase oturumu var + e-posta doğrulanmış + backend'in son kararı
    /// `.notFound` (kayıt hiç yok) + token'da e-posta var (POST /users
    /// `toCreateCommand` e-postasız 400 döner).
    ///
    /// `.incomplete` (kayıt VAR, username eksik/kısa) BİLEREK kapsam dışı:
    /// o kullanıcı için POST /users "already exists" ile düşer, username'i
    /// güncelleyecek bir uç yok (PUT /users/:id şeması `.strict()` ve username
    /// kabul etmiyor). Onu bu yola sokmak hatayı gizlemek olurdu — davranışı
    /// bugünküyle birebir aynı bırakıldı.
    private var isPendingProfileRecovery: Bool {
        guard session.lastBackendUserStatus == .notFound else { return false }
        guard let user = Auth.auth().currentUser, user.isEmailVerified else {
            return false
        }
        return !(user.email ?? "").isEmpty
    }

    private func startAuthFlow(resumeProfile: Bool = false) {
        isShowingAuthFlow = true
        TemaYonetici.ortak.girisAkisiSec(true)   // X130: giriş oyuncunun temasını giyer (Classic değil)
        SKSunumKapisi.ortak.sok()   // M5 · I6-b: oturum yok → presenter sökülür
        // CRITICAL FIX: Splash video auth akışına geçince root'tan kaldırılır;
        // bu durumda `AVPlayerItemDidPlayToEndTime` hiç tetiklenmez →
        // `handleVideoFinished()` çağrılmaz → `isVideoFinished` false kalır.
        // Sonuç: yeni kullanıcı signup'ı bitirip `.signedIn` olunca
        // `checkAndNavigate` (isVideoFinished && isDataFetchFinished) ASLA
        // geçmiyor ve oyun "en sonda başlamıyordu". Splash'tan çıktığımıza göre
        // video kapısını burada kapatıyoruz (returning-user cold-start yolu
        // etkilenmez — orada splash tam oynar, startAuthFlow çağrılmaz).
        isVideoFinished = true
        let router = AuthFlowRouter()
        #if DEBUG
        // ── AUTH UI-PROBE (2026-08-17, vitrin-6) — YALNIZ DEBUG.
        //
        // `MainTabView`in `-uiProbe`u POST-AUTH akışı açıyor; auth zincirinin
        // 11 ekranına ulaşmanın TEK yolu elle dokunmaktı ve simülatörde
        // programatik dokunuş yok. Sonuç: giriş zincirinin hiçbir kaleminin
        // GÖRSEL kanıtı alınamıyordu — oysa karne disiplini "rapor metin değil
        // GÖRÜNTÜDÜR" diyor. Bu kanca o boşluğu kapatır.
        //
        // Kullanım:
        //   simctl launch <sim> com.pcs.cryptohighway -authProbe forgotPassword
        //
        // Release'e DERLENMEZ. Reaktif kaynak değil: tek imperatif push,
        // akışın kendi router'ı üzerinden (yeni mekanizma yok).
        if let ix = ProcessInfo.processInfo.arguments.firstIndex(of: "-authProbe"),
           ProcessInfo.processInfo.arguments.indices.contains(ix + 1) {
            let probe = ProcessInfo.processInfo.arguments[ix + 1]
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                switch probe {
                case "signIn":                router.pushSignIn()
                case "createAccount":         router.pushCreateAccount()
                case "verifyEmail":           router.pushVerifyEmail()
                case "forgotPassword":        router.pushForgotPassword()
                case "forgotPasswordVerify":  router.pushForgotPasswordVerify()
                case "resetPassword":         router.pushResetPassword()
                case "resetPasswordSuccess":  router.pushResetPasswordSuccess()
                case "createName":            router.pushCreateName()
                case "createUsername":        router.pushCreateUsername()
                case "createPassword":        router.pushCreatePassword()
                case "avatarSelection":       router.pushAvatarSelection()
                case "start":                 router.pushStart()
                case "guestEntry":            router.pushGuestEntry()
                default:                      break
                }
            }
        }
        #endif
        // MÜHÜR (2026-08-11) — `onSignedIn` KASITLI olarak boştur; ölü değil,
        // GEREKSİZ. Auth sonrası kök geçişini `SessionManager`ın Firebase
        // `addStateDidChangeListener`ı (`:90-92`) sürüyor; bu closure onun
        // ikinci bir kopyası olurdu ve iki sürücü yarışırdı.
        //
        // Neden SİLİNMİYOR: yedi çağrı yeri (`SignIn` ×3, `CreateAccount` ×2,
        // `StartView` ×2) auth akışının "buradan sonrası oturumdur" anlamını
        // taşıyor. Kanca ileride gerçek bir işe (analytics, ilk-oturum tohumu)
        // bağlanabilir; bugün no-op olduğu YAZILI olsun ki bir sonraki okuyan
        // "bu neden hiçbir şey yapmıyor" diye tekrar araştırmasın.
        // (Keşif belgesi `giris-zinciri-scout.md` bunu "ölü closure" diye
        // işaretlemişti — teşhis eksikti: davranış doğru, dokümantasyon yoktu.)
        router.onSignedIn = {}

        router.onSignupStarted = { [weak self] in
            self?.isInInitialSignupFlow = true
        }

        if resumeProfile, let user = Auth.auth().currentUser {
            // Firebase hesabı ZATEN var ve e-posta doğrulanmış → e-posta,
            // parola ve doğrulama adımları atlanır. Eksik olan tam olarak
            // backend `POST /users`'ın istedikleri: isim, kullanıcı adı,
            // avatar (+ yaş kapısı). `isOAuthFlow` deseninin anlamı zaten
            // budur: StartView Firebase signUp'ı atlar, doğrudan createAuthUser
            // çağırır. Yeni ekran/uç icat edilmez, mevcut kuyruk kullanılır.
            router.createEmail = user.email ?? ""
            router.createName = user.displayName ?? ""
            router.isOAuthFlow = true
            router.isProfileRecovery = true
            router.path.append(AuthFlowRouter.Screen.createName)
            // Akış ekranda: phase yeniden `.signingUp` üretirse (ör. StartView
            // retry'ı) bu kez sıfırlanmasın.
            isInInitialSignupFlow = true
        }

        // 1b: SK eşiği SK'nin kapısıdır — seçici önizlemesi SK kapsamında çizilir
        // (kök kurulmadan ÖNCE; görünüm gövdesinde yayın yapılmaz).
        if SKEsikKapisi.acik { TemaYonetici.ortak.kapsamSec(.sk) }
        let rootView = RootView()
            .environmentObject(router)
            // h.53 — SK eşiği disclaimer adımını bu nesneyle yürütür.
            .environmentObject(disclaimerVM)
            .environment(\.locale, LanguageManager.shared.locale)
            .id(LanguageManager.shared.currentLanguage)
        let hosting = UIHostingController(rootView: rootView.skMetinBoyuSiniri())

        guard let window = window else { return }

        // ÇEVRİMDIŞI PERDE ALTINDA KÖK DEĞİŞTİRME (2026-08-12):
        // Perde açıkken kökü doğrudan yazmak İKİ şeyi birden bozuyordu:
        // (1) bağlantı yokken oyuncuya bağlıymış gibi ekran gösterilir,
        // (2) `savedViewController` BAYAT kalır — `restorePreviousView`
        //     bağlantı gelince o eski kökü geri koyar (soğuk açılışta =
        //     bitmiş splash host'u; `finished` @State hâlâ true olduğu için
        //     `finish()` bir daha çalışmaz → çıkışsız donma).
        // Çözüm mevcut sözleşmeyi kullanır: perde kalkınca dönülecek ekranı
        // TAZE olanla değiştir, kökü şimdi değiştirme.
        // SÜRÜM DUVARI ÜSTÜNE KÖK YAZILMAZ. Kapı splash sırasında kapanabilir
        // ve faz makinesi bundan habersiz akmaya devam eder; guard olmasaydı
        // duvar SESSİZCE auth ekranıyla değiştirilirdi. `savedViewController`a
        // da yazılmaz — bu perdenin arkasına dönülecek bir ekran YOKTUR.
        if isShowingForceUpdate { return }

        if isShowingNoInternet {
            savedViewController = hosting
            return
        }

        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.
                UIView.performWithoutAnimation {
                    window.rootViewController = hosting
                }
            },
            completion: nil
        )
    }

    private func startMainFlow() {
        TemaYonetici.ortak.girisAkisiSec(false)  // X130: giriş bitti; kabuk kapsamı geri gelir (Classic yine Pro)
        // 🔴 YENİDEN-GİRİŞ KİLİDİ (M1-C, `yayinda=true`dan önce şart —
        //   `sk_uyanis_kapisi_guard` U6). Uyanış sürerken faz yeniden
        //   `.signedIn` olursa (token tazelemesi, Apple/Google bağlama)
        //   prefetch → `checkAndNavigate` → buraya gelir; kapı hâlâ açık
        //   olduğu için YENİ bir uyanış kökü kurulur ve oyuncunun dakikası
        //   baştan başlardı. Uyanışı yalnız kendi bitişi söker.
        if let h = uyanisHost, window?.rootViewController === h || savedViewController === h {
            return
        }
        isShowingAuthFlow = false
        SKSunumKapisi.ortak.yokla()   // M5 · I6-b: sunucu yetki verirse jest bağlanır
        // Real-time subscription'ları başlat (bir kere, app lifecycle boyunca)
        realTimeVM.startListening()
        // X165 B1: başlık yaşı açık pozisyon sayısını bilir (tek PositionsViewModel; sıfır pozisyonda yaş yok).
        realTimeVM.baglaAcikPozisyonlar(positionsVM.$openPositions.map(\.count).eraseToAnyPublisher())
        
        let currentLocale = LanguageManager.shared.locale
        let currentLangCode = LanguageManager.shared.currentLanguage

        let router = MainFlowRouter()
        // X279 · açılışın hedefi Item Terminal mi — `classicTerminalIstegi` aşağıda sıfırlanmadan ÖNCE yakalanır.
        let hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal
        if classicTerminalIstegi {
            classicTerminalIstegi = false
            router.navigateToTerminal(.signal)
        }
        // Kabuk değişimi bu router'ı sıfırlar (denetim #43; gerekçe
        // `MainFlowRouter.kabukDegisimindeSifirla`).
        SKKabukSecimi.ortak.bagla(router)
        // 🔴 KABUK SEÇİMİ BURADA, `MainTabView`İN İÇİNDE DEĞİL (M1-B2).
        //   `SKKabukKapisi` tek bir `if`tir; `MainTabView.swift` bu adımda
        //   TEK SATIR değişmedi ve *"Classic kabuk değişmemiş"* kabulü
        //   böylece bir ümit değil bir `git diff --stat` oldu.
        //
        // 🔴 UYANIŞ BURADA, KABUKTAN ÖNCE (M1-C · not §1). Kapı senkron bir
        //   `UserDefaults` okumasıdır; açıksa ikinci kök `SKUyanisRoot`
        //   kurulur, kapalıysa bugünkü yol AYNEN. Uyanış bitince bu fonksiyon
        //   yeniden koşar (kapı artık kapalı) ve aynı cross-dissolve SK
        //   kabuğunu Fun › Terminal'de açar. Sürüm duvarı ve çevrimdışı perde
        //   guard'ları aşağıda olduğu için İKİ yolu da korur.
        let hosting: UIViewController
        let uyanisAcik = SKUyanisKapisi.acik || sunumVurusu != nil
        // Tema kapsamı kökle birlikte (1b): uyanış SK'dir; öteki yol açık kabuk.
        TemaYonetici.ortak.kapsamSec(uyanisAcik ? .sk : SKKabukSecimi.ortak.mod)
        if uyanisAcik {
            // h.46a: cevapsız oyuncunun kabuk seçimi BAŞLARKEN SK yazılır
            // (yarıda kesilirse Classic'te açılmasın); cevaplıysa korunur.
            let yanitliydi = SKUyanisKaydi.basla()
            let akis = SKUyanisAkisi(baslangic: sunumVurusu ?? SKUyanisProbu.baslangic ?? .intro,
                                     basladigindaYanitliydi: yanitliydi) { [weak self] varis in
                self?.uyanisHost = nil
                self?.sunumVurusu = nil
                // Plan §0.3: "Open the terminal → Fun › Terminal". SK'de kabuk durumu
                // Fun › Terminal'i seçti (`SKUyanisKaydi.tamamla`); Classic'te (seçim
                // korunur) aynı söz Classic'in Terminal ekranına gider — düğme ne diyorsa oraya.
                self?.classicTerminalIstegi = (varis == .classicTerminal)
                self?.startMainFlow()
            }
            hosting = UIHostingController(rootView: ortakOrtam(SKUyanisRoot(akis: akis), router: router,
                                                               locale: currentLocale, dil: currentLangCode))
            uyanisHost = hosting
        } else {
            hosting = UIHostingController(rootView: ortakOrtam(SKKabukKapisi(), router: router,
                                                               locale: currentLocale, dil: currentLangCode))
        }

        // MainCoordinator'ı tamamen bypass ediyoruz
        // Çünkü SwiftUI NavigationStack kendi navigation'ını hallediyor
        guard let window = window else { return }

        // ÇEVRİMDIŞI PERDE ALTINDA KÖK DEĞİŞTİRME — gerekçe `startAuthFlow`
        // içindeki aynı blokta yazılı. Bu dal daha tehlikelidir: soğuk açılışta
        // faz ~16 sn sonra `.signedIn` olur, yani uçak modunda açan oyuncuda
        // perde SESSİZCE oyunla değiştirilir ve bayat splash tuzağı kurulur.
        // SÜRÜM DUVARI ÜSTÜNE KÖK YAZILMAZ — gerekçe `startAuthFlow` içindeki
        // aynı guard'da yazılı. Bu dal daha tehlikelidir: `/app-info` cevabı
        // prefetch'ten önce gelirse duvar kurulur, ~16 sn sonra faz `.signedIn`
        // olur ve guard olmasaydı oyun duvarın üstüne SESSİZCE açılırdı — yani
        // zorla-güncelleme kolu bir zamanlama yarışına bağlı olurdu.
        if isShowingForceUpdate { return }

        if isShowingNoInternet {
            savedViewController = hosting
            return
        }

        // Item Terminal perdesi (orkestra kararı 2026-11-10): uyanış töreni kapı açılınca başlar,
        // kabuk perdenin ALTINDA kurulur. Ölçüldü: tören eskiden Terminal göründükten sonra
        // başlıyordu (kapı → Terminal 2,1 sn bekleme + 4,5 sn tören). Tören, video ve süreler aynen.
        // 🔴 X279 (orkestra hükmü 2026-11-15, `TF-2017-kanit/hukum-x279-acilis-alinti.md`): YALNIZ açılışın
        //   hedefi Item Terminal iken. İlk hâl koşulsuzdu: tören HER açılışta kapıda oynuyor, oyuncu
        //   4 sn video + ≈ 5,5 sn alıntı bekliyordu. Resmi 1.3'te, M0'da ve prototipte açılışta alıntı
        //   yok; tören Item Terminal'e İLK girişte oynar (`NewTerminalView` › `AwakeningHost`, açılış
        //   başına bir kez — `AwakeningGate`). Öteki açılışlarda o yol aynen çalışır; tören, metin ve
        //   süre değişmedi.
        if !uyanisAcik, hedefItemTerminal { uyanisiKapidaBaslat() }
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                // X279 · kök, geçişin animasyon bağlamının DIŞINDA yazılır: yalnız cross-dissolve kalır.
                // Ölçüldü (`X256-kare/x279/sonra/montaj-1-gecis-60hz.png`): blok içindeki çıplak atama
                // yeni kökün ilk yerleşimini de anime ediyordu — kabuk ≈ 0,2 sn boyunca sol üst köşeden
                // büyüyerek geliyordu. Perde kalkınca (X279) bu, varsayılan açılışta göz önünde.
                UIView.performWithoutAnimation {
                    window.rootViewController = hosting  // Direkt hosting controller
                }
            },
            completion: nil
        )
        #if DEBUG || SK_ISITMA_OLCUM
        // Blok 356 · K2 · Ö2-b ÖLÇÜM PROTOTİPİ (ürün davranışı değil; Release'te
        // derlenmez, DEBUG'da varsayılan kapalı): gerçek kök kurulduktan sonra
        // boşta, görünmez host'ta Pro + ACTIVITY tip kümesi — aynı router, aynı
        // `ortakOrtam` zinciri. Kanıt `SKIsitmaSayaci` (`SKIsitmaPrototipi.swift`).
        SKIsitmaPrototipi.planla(router: router) { [weak self] kok in
            guard let self else { return kok }
            return AnyView(self.ortakOrtam(kok, router: router, locale: currentLocale, dil: currentLangCode))
        }
        #endif
    }

    /// 🔴 İKİ KÖK, TEK ORTAM (M1-C · not §1). Aşağıdaki 28'lik
    /// `environmentObject` zinciri M1-B2'den beri AYNEN korunur: kabuk ve
    /// uyanış kökü aynı ViewModel'leri aynı sırayla alır. Zincir tek yerde
    /// yaşadığı için "bir kökte eksik nesne = çalışma anı çöküşü" yapısal
    /// olarak kapanır.
    private func ortakOrtam<Kok: View>(_ kok: Kok, router: MainFlowRouter,
                                       locale: Locale, dil: String) -> some View {
        kok
            .environmentObject(router)
            .environmentObject(userVM)
            .environmentObject(realTimeVM)
            .environmentObject(storeItemsVM)
            .environmentObject(friendsVM)
            .environmentObject(marketVM)
            .environmentObject(signalVM)
            .environmentObject(positionsVM)
            .environmentObject(favoritesVM)
            .environmentObject(symbolSearchVM)
            .environmentObject(authVM)
            .environmentObject(caravanVM)
            .environmentObject(caravanTopupsVM)
            .environmentObject(leaderBoardVM)
            .environmentObject(lfaVM)
            .environmentObject(lfaStore)
            .environmentObject(avatarVM)
            .environmentObject(appInfoVM)
            .environmentObject(itemsVM)
            .environmentObject(gamesVM)
            .environmentObject(notificationsVM)
            .environmentObject(notificationsPreferencesVM)
            .environmentObject(marketplaceVM)
            .environmentObject(pnlStatsVM)
            .environmentObject(tradeVM)
            .environmentObject(disclaimerVM)
            .environmentObject(tutorialCoordinator)
            .environmentObject(IAPManager.shared)
            .environment(\.locale, locale)
            .id(dil)
            .skMetinBoyuSiniri()   // Onay 294 · 1.a: SwiftUI kökünde AX1 sınırı
    }
}
