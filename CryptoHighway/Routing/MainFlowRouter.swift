import Foundation
import SwiftUI

@MainActor
final class MainFlowRouter: ObservableObject {
    // MARK: - Properties
    // X348 — beş yığının HER yazımı `yiginYazildi`ya düşer (tur başı görüntüsü; aşağıda «TUR SONU YASASI»).
    @Published var activityPath: [Screen] = [] { didSet { yiginYazildi(.activity, eski: oldValue) } }
    @Published var lfaPath: [Screen] = [] { didSet { yiginYazildi(.lfa, eski: oldValue) } }
    @Published var mainPath: [Screen] = [] {
        // Blok 262 (DEBUG-only, yalnız `-uiProbe` koşusunda): 253'te probe'un
        // ittiği ekran kareye varmadan kayboldu. Yığın KISALIRSA kim kısalttı
        // görünsün — kusur tahminle değil çağrı yığınıyla okunur.
        didSet {
            yiginYazildi(.main, eski: oldValue)
            #if DEBUG
            if mainPath.count < oldValue.count, Self.probeKosusu {
                print("[uiProbe] mainPath " + String(oldValue.count) + " → " + String(mainPath.count)
                      + " · " + Thread.callStackSymbols.dropFirst().prefix(6).joined(separator: " | "))
            }
            #endif
        }
    }
    #if DEBUG
    private static let probeKosusu = ProcessInfo.processInfo.arguments.contains("-uiProbe")
    #endif
    @Published var proPath: [Screen] = [] { didSet { yiginYazildi(.pro, eski: oldValue) } }
    @Published var streakPath: [Screen] = [] { didSet { yiginYazildi(.streak, eski: oldValue) } }
    /// Plan §61 (2026-05-02) — Activity tab eklendi (sol-en-sol). Default
    /// landing Terminal (.main) — "oyunun merkezi terminal". Önceki default
    /// `.streak` (LFA hub) ikinci tab olarak kalmaya devam.
    @Published var activeTab: BottomTab = .main
    @Published var selectedBottomTab: BottomTab = .main
    @Published var terminalDeeplink: TerminalTab? = nil
    /// X348 · D2 — YERİNDE İSTEK (`terminalDeeplink` kalıbının genel hâli): iç durumu rota değerinden tohumlanan bir
    /// ekran üstteyken aynı rota gelince ikinci kopya itilmez; ekran isteği görür, YERİNDE istenen hâle döner
    /// (Mağaza › istenen sekme · Liderlik Tablosu › girişteki dönem + modül), sıfırlar. Yalnız görünen kopya yanıtlar.
    /// Her istek kendi sırasını taşır: tüketilmeden kalan eski istek aynı rotanın yeni isteğini yutamaz.
    struct YerindeIstek: Equatable { let ekran: Screen; let sira: Int }
    @Published var yerindeIstek: YerindeIstek? = nil
    private var yerindeIstekSirasi = 0

    private func yerindeIste(_ ekran: Screen) {
        yerindeIstekSirasi += 1
        yerindeIstek = YerindeIstek(ekran: ekran, sira: yerindeIstekSirasi)
    }

    /// X367 — SK'de dünya İÇİNDE açık ray çipinin ekranı aynı çağrıyla (çekmece satırı · rayın kendi çipi) yeniden
    /// istendi. Çip yolu `push…`a uğramaz (ekran yığında değil, dünyanın kökünde): Liderlik dönem / modül değişmişken
    /// çekmece › LİDERLİK TABLOLARI hiçbir şey yapmıyordu (Mağaza yan menüden yerinde dönüyordu). Kural aynı, yol aynı:
    /// yerinde isteği yalnız yerinde yanıt veren ekran alır; öteki çiplerin sayfası (LASER koşusu, düello odası) dokunulmaz.
    func ayniCipCagrisi(_ ekran: Screen) {
        guard Self.yerindeYanitlar(ekran) else { return }
        yerindeIste(ekran)
    }

    /// Yerinde isteği tüketen ekranlar (`.onChange(of: router.yerindeIstek)`): Mağaza · Liderlik Tablosu.
    static func yerindeYanitlar(_ ekran: Screen) -> Bool {
        switch ekran {
        case .purchase, .leaderBoard: return true
        default: return false
        }
    }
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
    /// X348 · D2 — en geç kurulan emniyet ağının son tarihi (`showCurtainNow`; ağ oturuma değil buna bakar).
    private var emniyetSonu: DispatchTime?

    private var activePath: [Screen] {
        get {
            switch activeTab {
            case .activity: return activityPath
            case .lfa: return lfaPath
            case .main: return mainPath
            case .pro: return proPath
            case .streak: return streakPath
            }
        }
        set {
            // X348 — ÇİFT İTME YASASI (tek yer): üstteki ekranın AYNISI üstüne itilmez. Bütün `push…`
            // işlevleri yığına buradan yazar (`activePath.append(…)`); hızlı çift dokunuş ve «aynı
            // ekran üstteyken aynı satır» ikinci kopyayı buradan geçiremez. Yutulan itmenin kurduğu
            // perde süresini «TUR SONU YASASI» düşürür (itme olmadı); dokunuş sesini `itmeYutuldu` düşürür
            // («bastım, ses geldi, bir şey olmadı» yok — «SES YASASI»).
            if Self.ustuneAyniEkran(eski: activePath, yeni: newValue) { itmeYutuldu(); return }
            switch activeTab {
            case .activity: activityPath = newValue
            case .lfa: lfaPath = newValue
            case .main: mainPath = newValue
            case .pro: proPath = newValue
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
        case worldChat
        /// 1:1 MESAJLAŞMA — Reader'ın listesindeki kapanmamış kalem.
        /// ⚠ `peerId` ROTADA taşınır: kanal anahtarını SUNUCU kurar, istemci
        /// yalnız kiminle konuştuğunu bilir.
        case directMessage(peerId: String, peerUsername: String)
        /// DM GELEN KUTUSU — "kim bana yazdı".
        case dmInbox
        /// 🔴 MARKET — 2026-09-14'te ÖLÜ YÜZEY MÜHÜRÜNDEN çıkarıldı.
        /// Ekran 2026-08-14'ten beri kodda duruyordu ama gezinme grafiğinde
        /// DEĞİLDİ: `Market()` yalnız kendi `#Preview`'ünde doğuyordu. Mühür
        /// diriliş için DÖRT şart yazmıştı; üçü zaten kapanmıştı, dördüncüsü
        /// (compliance şeridi kaydırmanın içinde) bu turda kapatıldı.
        case market
        /// CLASH LOBİSİ — kuyruk · aktif maçlar · sıralama (M4f).
        case clashLobby
        /// CLASH MAÇI. ⚠ Yalnız `id` taşınır: tahtanın tamamı SUNUCUDAN
        /// okunur. Rotada durum taşısaydım, geri gelen oyuncu BAYAT bir
        /// tahta görürdü ve sunucunun gerçeğiyle ayrışırdı.
        case clashMatch(id: String)
        /// MINERIFT — co-op derinlik koşusu (M5f).
        case rift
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
        case openSourceLicenses
        // 🔴 TERMINAL ARTIK BİR EKRAN (2026-09-15). Orta sekme Reader
        //    talimatıyla Streak oldu; Terminal sekmeden çıktı ama KAPISI
        //    kapanmadı — `muhur_envanter_guard` ve `yuzey_an_guard`
        //    yüzeyin karanlıkta kaldığını AYNI turda yakaladı.
        case newTerminal
        case terminalCaravan
        case lfaPlay
        case quantumForge
        /// M2 PACKS — SK açık oranlı paketler (`SKYol.skPacks`, I3-b).
        case skPaketlerKoku
        /// GÜN DEFTERİ — bugün harcanan her hak, dört katmanda (21.7).
        case dayLedger
        /// KAYIT SALONU — düşüşlerinin dosyası, deseni ve seansı (21.8).
        case recordHall
        /// KAZANIM DOLABI — her kapısı camdan, kilitli karo da anahtarını yazar (21.11).
        case kazanimDolabi
        /// SEFER — oynanmayan varlık sahadan ÇEKİLEREK getiri üretir (21.13).
        case sefer
        case huntLedger
        /// SINANMA DEFTERİ — gösterilen oran ile yaşanan oran yan yana (21.27).
        case provingLedger
        case coinDetail(symbol: String, pairId: String? = nil, itemId: String? = nil)
        case purchase(tab: PurchaseTab = .subscriptions)
        case lfaCoreSettings
        case lfaLaser   // Side-Navigator → Try-Train → passive income hub (memory glossary_lfa.md)
        case cryptoEquipment   // Activity > CryptoHighway slot → push (eski sheet `CryptoMarketEquipSection` yerine)
        case streakHub   // Plan §63 (2026-05-02) — LFA tab artık LFAGame; StreakHubView'a erişim Side-Navigator push'tan
        case tutorials  // Side-Navigator → Help → centralized tutorial hub
        /// h.53 — CH'nin ilk açılış `Onboarding` sayfaları. SK eşiği yayındayken
        /// eşikte çıkmazlar; silinmez, çekmeceden (SK + Classic) açılır.
        case onboarding
        case dailyChallenge   // Side-Navigator → Daily → Plan §16.3 modifier rotator
        case achievements     // Side-Navigator + Profile → milestone wall (client-side computed)
        case subscriptionStatus
        /// 🏯 THE DŌJŌ — kimliğin kendi odası (vizyon #17, 2026-08-25).
        /// Kimlik bir profil satırıydı; artık GİDİLEN bir yer.
        case dojoHome
        case showcaseManagement
        case userStats
        case rewards
        /// 🥇 KAZANIM SİCİLİ — Profile → kalıcı raf (üç kazanım kanalı).
        /// Rota DOĞUMDA atandı ([[feedback_route_at_birth]]): yüzey ilk
        /// commit'inde ulaşılabilir, `= true` sabitine park EDİLMEDİ.
        case kazanimSicili
        case kanitKozmetikleri
        case highwayPass       // FAZ-3 — Season/Battle Pass otoban ekranı
        case liveEvents        // FAZ-4 — Live Events takvim
        case liveEventDetail(code: String) // FAZ-4 — event detay + leaderboard
        case vipStatus         // FAZ-5 — VIP Hub / durum
        case orderHub          // Community — Doctrine Orders aidiyet salonu
        case myOrders          // EMİRLERİM — oyuncunun varlığını KİLİTLEYEN açık emirler
        case gamesHub          // Faz A — Activity > GAME MODULES → üç oyun vitrini
        case fightArenaGate    // Faz A — DŌJŌ giriş (kata merdiveni + Stance Chamber)
        case stanceChamber     // Faz A — duruş vitrini (MLBB skin-preview damarı)
        // ── M3 · SK yüzeyleri (I4-K) — bugün boş kök, `SK/Ekranlar/*Koku` ──
        case skArcadeKoku
        case skEventsKoku
        case skManipulationKoku
        case skTokenLaunchKoku
        case skCouncilKoku
        case skVoteKoku
        case skHallOfChampionsKoku
        case skTransparencyKoku
        case skInviteGiftKoku
        /// SK › STREAK (sk-streak-anatomi): M0 `streak` sayfası; `streakHub` CH'nin, Pro rayında kalır.
        case skStreakKoku
        // ── M4 · SK yüzeyleri (I5-0) — bugün boş kök, `SK/Ekranlar/*Koku` ──
        case skLfkKoku
        case skLaserKoku
        case skLsaKoku
        case skMergeFallKoku
        case skArenaDuelKoku
        case skArenaRoyaleKoku
        case skBtcFallKoku
        // ── Kabuk 2 · SK sayfaları (I4-K2) — `SK/Ekranlar/*`; çağıran tek yer `SKYol.yurut` ──
        case skEnvanterKoku
        case skBoardsKoku
        case skUyarilarKoku
        case skAkisSayfasi
        case skJetonSayfasi
        case skSinyalTahtasiSayfasi
        // ── TRAIN (TI-0) — `SK/Train/*`; çip yolları `SKYol.yurut`, oynatıcı ders kartından ──
        case skDersListesi
        case skTrainDers(id: String)
        case skTrainYollar(cipa: String?)
        case skTrainIlerleme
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
    /// Telemetri için KISA ve GÜVENLİ ekran adı.
    ///
    /// 🔴 İlk yazım `String(describing:)` çıktısını ham gönderiyordu ve alan
    /// hiç ulaşmadı (2026-08-24, canlı ölçümle yakalandı). Sebep:
    /// `FunnelTelemetry` her prop'u `AuthTelemetry.acceptToken`dan geçirir —
    /// yalnız `[a-zA-Z0-9._-:]`, en fazla 32 karakter. `Screen` enum'ının
    /// betimlemesi `profile(context: CryptoHighway.PageContext.main)` gibi
    /// BOŞLUK ve PARANTEZ taşır; kapı onu **sessizce düşürür** (kırpmaz,
    /// hata vermez — çift hiç yazılmaz).
    ///
    /// Ders: bir alanı GÖNDERMEK, karşı tarafın onu KABUL ETTİĞİ anlamına
    /// gelmez. Kapıdan geçebilen bir ad burada üretilir.
    static func perfEkranAdi(_ ekran: Screen?) -> String {
        guard let ekran else { return "kok" }
        let ham = String(describing: ekran)
        // Parantezden önceki kısım = case adı. Kalanı ayrıştırmaya gerek yok:
        // hitch'in adresi için ekran KİMLİĞİ yeter, parametreleri değil.
        let bas = ham.prefix(while: { $0.isLetter || $0.isNumber || $0 == "_" })
        let ad = bas.isEmpty ? "bilinmeyen" : String(bas)
        return String(ad.prefix(24))
    }

    func triggerNavLoading(durationMs: Int = 450) {
        // 🔴 ÖLÇÜM KÖPRÜSÜ — hitch NEREDE oluyor?
        //
        // Release ölçümü geldi ve KAPI-1 kapalı çıktı (min fps medyan 97,
        // hitch medyan 62,7 ms/s — eşiğin 12 katı). Ama "nerede" sorusunun
        // cevabı YOKTU: `perf_sample` hangi ekranda alındığını söylemiyordu.
        // Ölçüm, sebebi göstermiyorsa yalnız bir alarmdır.
        //
        // Ekran adı burada YAZILIR (rota başına bir kez — düşük frekans) ve
        // `FpsTracker` örnek gönderirken OKUR. Sıcak yolda ne gözlem ne
        // yazma var; `PulseLedger.persistTabBadge` emsali.
        UserDefaults.standard.set(Self.perfEkranAdi(activePath.last), forKey: "perf.ekran")

        // 🔴 120 Hz TALEBİ — 46 push rotasının ORTAK yolu burasıdır.
        // Ölçüldü (2026-08-24): oyunun 558 SwiftUI animasyonundan hiçbiri
        // yüksek kare hızı TALEP etmiyordu; `preferredFrameRateRange` yalnız
        // FPS HUD'unda geçiyordu. iPhone'da sistem otomatik kare-pacing
        // yapmaz — istenmeyen hız verilmez. Tek satır, bütün geçişler.
        FrameRatePump.iste(Double(durationMs) / 1000.0 + 0.2)
        loadingDismissTask?.cancel()
        loadingSession += 1
        let mySession = loadingSession
        // Ses/haptik perdeye bağlı değil, İTMEYE bağlı (X348 · «SES YASASI» aşağıda): burada sıraya girer,
        // yığın gerçekten değiştiği AN (aynı senkron çağrıda, eskisiyle aynı anda) çalar; yutulan itmede düşer.
        bekleyenSes = true
        curtainArmedSession = mySession
        // X348 — süre İTMEYE bağlıdır: bu turda görünür bir itme olmazsa tur sonunda düşer.
        buTurKurulanSure = mySession
        turSonunuKur()
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(120)) { [weak self] in
            guard let self, self.curtainArmedSession == mySession else { return }
            self.showCurtainNow(durationMs: durationMs, session: mySession)
        }
    }

    // MARK: - X348 · TUR SONU YASASI — perde süresi itmesiz kurulu kalmaz
    //
    // KUSUR (ölçüm `TF-2017-kanit/x348-kare/OLCUM.md`): süreyi düşüren tek şey hedefin görünmesidir
    // (`hedefGorundu` / `dismissNavLoading`). Süre kurulup görünecek hedef DOĞMAYINCA 120 ms sonra perde
    // kurulmuş ekranın üstünde açılıp 450 ms duruyordu. Üç yol, tek kök:
    //   · itmeyen dal — `pushActivity` (Classic: sekme geçişi) · `navigateToTerminal` (SK `.signal`:
    //     dünya geçişi; `.newTerminal` zaten üstteyken);
    //   · yerinde yeniden itme — yığın boşaltılıp AYNI turda aynı hedef itilir (çekmece satırı,
    //     `SKKabukDurumu.raydaAc`): yığın tur sonunda tur başındakiyle aynıdır, görünüm değişmez;
    //   · yutulan çift itme (yukarıda `activePath` kapısı).
    // KÖK burada kapanır, dal dal değil: süreyi kuran turun SONUNDA yönlendirici bakar — bu turda
    // hiçbir yığının ucuna yeni ekran gelmediyse o turda kurulan süre düşer. Yeni bir itmesiz dal
    // yazılsa da perde açamaz. Gerçek itmede süre kurulu kalır, hedef göründüğü turda düşürür (X345).
    // Nöbet: `x348_perde_itme_guard`.

    /// Bu turda yazılan yığınların tur BAŞINDAKİ hâli (ilk yazımda alınır, tur sonunda boşalır).
    private var turBasiYiginlari: [BottomTab: [Screen]] = [:]
    private var turSonuKurulu = false
    /// Bu turda kurulan perde süresinin oturumu (yalnız o düşürülür; önceki turun süresine dokunulmaz).
    private var buTurKurulanSure: Int?

    // MARK: - X348 · D2 · SES YASASI — dokunuş sesi + titreşim yalnız gezinme GERÇEKTEN olunca
    //
    // KUSUR (denetim tur 12 madde 7): ses `triggerNavLoading`in ilk işiydi, çift itme kapısından ÖNCE; kendi
    // koruması olmayan 78 işlevde yutulan dokunuş ses + titreşim veriyor, ekranda hiçbir şey olmuyordu (kendi
    // koruması olan 14'ü sessiz: kodun «standart deseni» önce koruma, sonra kuruluş). 78 gövde aynen kalır;
    // kök burada kapanır: ses sıraya girer ve
    //   · yığın GERÇEKTEN değiştiği an çalar (`yiginYazildi`, yazımın kendisi; itme · geri · boşaltma) —
    //     gerçek itmede eskisiyle aynı senkron çağrıda, aynı ses, aynı titreşim (eksiltme yok);
    //   · çift itme kapısı yutunca ya da hedef zaten üstteyken (`navigateToTerminal`) DÜŞER (`itmeYutuldu`);
    //   · yığına yazmayan ama görünür gezinme (sekme / dünya geçişi) için tur sonunda çalar (`turSonu`).
    // Nöbet: `x348_perde_itme_guard` yasa S + yürütme vakaları.
    private var bekleyenSes = false

    private func dokunusSesi() {
        guard bekleyenSes else { return }
        bekleyenSes = false
        SFXManager.shared.play(.tap, haptic: .light)
    }

    /// İtme olmadı (üstteki ekranın aynısı): sıradaki dokunuş sesi düşer.
    private func itmeYutuldu() {
        bekleyenSes = false
    }

    private func yiginYazildi(_ sekme: BottomTab, eski: [Screen]) {
        if turBasiYiginlari[sekme] == nil { turBasiYiginlari[sekme] = eski }
        if sekme == activeTab, eski != activePathFor(sekme) { dokunusSesi() }
        turSonunuKur()
    }

    /// Ana kuyruğun sonuna TEK blok: süreyi kuran / yığına yazan turun bütün eşzamanlı işi bittikten
    /// sonra koşar; 120 ms'lik perde bloğu aynı kuyruğa daha geç girer, yani hep bundan sonra.
    private func turSonunuKur() {
        guard !turSonuKurulu else { return }
        turSonuKurulu = true
        DispatchQueue.main.async { [weak self] in self?.turSonu() }
    }

    private func turSonu() {
        turSonuKurulu = false
        // Yalnız GÖRÜNEN yığın (`activeTab`) sayılır (D2 · orkestra): görünmeyen yığına itmenin hedefi görünmez, hazır
        // sinyali doğmaz — süre kalsaydı perde kurulmuş ekranın üstünde 450 ms açılırdı (Classic Pro sekmesinde
        // `navigateToTerminal` → `streakPath`). Ses de öyle: yalnız görünmeyen yığın değiştiyse ekranda bir şey olmadı.
        let itildi = turBasiYiginlari.contains { $0.key == activeTab && Self.itmeMi(eski: $0.value, yeni: activePathFor($0.key)) }
        let gorunenDegisti = turBasiYiginlari[activeTab].map { $0 != activePathFor(activeTab) } ?? false
        let gorunmeyenDegisti = turBasiYiginlari.contains { $0.key != activeTab && $0.value != activePathFor($0.key) }
        turBasiYiginlari.removeAll()
        if gorunenDegisti || !gorunmeyenDegisti { dokunusSesi() } else { itmeYutuldu() }
        let kurulan = buTurKurulanSure
        buTurKurulanSure = nil
        // Perde AÇIKKEN süre düşmez (D2 · denetim tur 12 madde 2): `triggerNavLoading` açık perdenin sönüş
        // görevini iptal etti; kapanışı 120 ms'lik blok yeniden kurar (`showCurtainNow`, tabandaki gibi) ve
        // geç görünen hedef (`hedefGorundu`) perdeyi yine kapatabilir. Düşürülseydi perde kilitli kalırdı.
        guard !itildi, !isLoadingDestination, let kurulan, curtainArmedSession == kurulan else { return }
        curtainArmedSession = nil
    }

    /// İTME = yığının ucunda, tur başında AYNI derinlikte durmayan bir ekran var. Boşalma, geri dönüş
    /// (uç zaten o derinlikteydi) ve boşalt + aynı hedefi yeniden it (yığın değişmedi) itme DEĞİLDİR.
    static func itmeMi(eski: [Screen], yeni: [Screen]) -> Bool {
        guard let uc = yeni.last else { return false }
        return !(yeni.count <= eski.count && eski[yeni.count - 1] == uc)
    }

    /// ÇİFT İTME = `yeni`, `eski`nin ucuna ucundaki ekranın aynısını eklemiş hâlidir.
    static func ustuneAyniEkran(eski: [Screen], yeni: [Screen]) -> Bool {
        guard let uc = eski.last, yeni.count == eski.count + 1, yeni.last == uc else { return false }
        return yeni.dropLast().elementsEqual(eski)
    }

    /// Perdeyi GERÇEKTEN aç (grace penceresi doldu ya da destination bilerek
    /// bekletiyor). Otomatik sönüş + hard-cap emniyeti aynen korunur.
    /// `session` çağıranın oturumu; X348 D2'den beri ağ oturuma değil son tarihe bağlı (aşağıda).
    private func showCurtainNow(durationMs: Int, session _: Int) {
        isLoadingDestination = true
        loadingDismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(durationMs) * 1_000_000)
            guard !Task.isCancelled else { return }
            isLoadingDestination = false
        }
        // Safety net — Task scheduler MainActor bloke olduğunda dismiss kuyruğa
        // alınamayabilir. Bağımsız main-queue dispatch ile en geç hard-cap'te
        // overlay zorla kapanır.
        //
        // X348 · D2 — EMNİYET AĞI YASASI: perde hiçbir yolda sonsuza dek açık kalamaz. Eski ağ OTURUMA
        // bağlıydı (`loadingSession == session`): perde açıkken gelen her `triggerNavLoading` oturumu
        // artırıp ağı düşürüyordu; yeni oturum perdeyi yeniden açmazsa (itmesiz / yutulan tur) perdeyi
        // kapatacak kimse kalmıyordu (perde tam ekran dokunuş yutar → uygulama kilitli). Ağ artık SON
        // TARİHE bağlı: her açılış kendi son tarihini yazar; ağ ateşlendiğinde daha geç bir ağ kuruluysa
        // ona bırakır (o kapatır), değilse kapatır. `isLoadingDestination = true` yalnız burada yazılır,
        // yani açık perdenin her an bekleyen bir ağı vardır. Yeni açılış eski ağın kapatmasını erteler:
        // «yeni push'un overlay'ine dokunmama» güvencesi aynen. Nöbet: `x348_perde_itme_guard` (A + Y).
        let capMs = max(durationMs + 1000, 1500)
        let son = DispatchTime.now() + .milliseconds(capMs)
        emniyetSonu = son
        DispatchQueue.main.asyncAfter(deadline: son) { [weak self] in
            guard let self, self.isLoadingDestination else { return }
            if let sonraki = self.emniyetSonu, sonraki > son { return }
            self.isLoadingDestination = false
        }
    }

    /// Destination view'ın kendi async fetch'i için loading perdesi ister.
    /// Örn. PurchaseScreen IAP ürünlerini yüklerken çağırır. GRACE YOK —
    /// çağıran GERÇEKTEN beklediğini beyan ediyor; perde anında açılır
    /// (dürüst bekleme göstergesi).
    /// 🗄 C-20 MÜHÜRÜ (2026-08-14) — SAYIM YAPILDI: 0 çağrı. Chrome Dalga
    /// 1'in perde sözleşmesi (120ms grace + PageTitleModifier.onAppear
    /// dismiss) gerçekten bekleyen rotaları da kapsıyor: ekran iskeleti
    /// göründüğü an perde iner, içerik kendi yüzeyinde yüklenir. Bu API
    /// gelecekte "iskeletsiz uzun bekleme" çıkarsa diye SİLİNMEDİ
    /// (feedback_transform_dont_delete); yeni çağrı eklenmeden önce bu
    /// mühür okunmalı.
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

    /// X345 — HAZIR SİNYALİNİN KÖKÜ: itilen hedefin KENDİSİ göründü.
    ///
    /// Sinyalin tek evi `PageTitleModifier` idi, yani sinyal BAŞLIĞA bağlıydı:
    /// başlığı kendi çizen (Piyasa · Streak · LFA Core · Günlük Görev ·
    /// Activity), hiç başlık yazmayan (LFA Laser · Tutorials · Signal · …) ve
    /// başlığı yalnız Classic'te yazan SK sayfaları (`if kabukIcinde { … } else
    /// { ….pageTitle(…) }`; `SKItilenKabuk` itilen ekranda `skKabukIcinde`i
    /// açar) sinyal vermiyordu → 120 ms dolunca perde KURULMUŞ ekranın üstünde
    /// açılıp 450 ms duruyordu (ölçüm: `TF-2017-kanit/x345-kare/OLCUM.md`).
    /// Sinyal artık hedef tablosunun kendisinde (`destinationView(for:)`):
    /// tabloya giren her hedef, başlığı olsun olmasın, göründüğü turda verir.
    ///
    /// ÇİFT SİNYAL ZARARSIZ (başlıklı ekran `dismissNavLoading`i de çağırır;
    /// sıra fark etmez):
    ///   · önce `dismissNavLoading` → kurulu süre düşmüş → burası ilk satırda döner;
    ///   · önce burası → süre düşer (düz alan, yayın yok), perde kapalıysa
    ///     `@Published` alana YAZMAZ → başlıklı ekranın bugünkü tek yayınına
    ///     ikincisini eklemez; ardından `dismissNavLoading` bugünkü işini yapar.
    /// Perde itmeden açılmışsa `dismissNavLoading` ile aynı sonu yazar.
    ///
    /// ⚠ BİLEREK AÇILAN PERDEYE DOKUNMAZ: `extendLoading` kurulu süreyi düşürür
    ///   (`curtainArmedSession = nil`), yani ilk satır o perdeyi tanır ve
    ///   bırakır — hedef `extendLoading`i kendi `.onAppear`ında çağırsa da, bu
    ///   sinyal ondan önce de sonra da koşsa perde açık kalır.
    /// Nöbet: `x345_hazir_sinyali_guard`.
    func hedefGorundu() {
        guard curtainArmedSession != nil else { return }
        curtainArmedSession = nil
        guard isLoadingDestination else { return }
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

    /// 🔴 ACTIVITY'NİN TEK EVİ VAR — ikinci canlı örnek uygulamayı KAPATIYORDU.
    ///
    /// KANIT (gerçek telefon, `devicectl --console`):
    ///   `AmbientBreath.swift:75: Assertion failed:
    ///    'activity.heroRing' ekranında İKİNCİ sürücü` → `signal 5`
    ///
    /// ZİNCİR: `CharacterHeroCard`ın (ActivityView'ın tek çağrı yeri) ambient
    /// sürücüsü ekran başına TEK olmak zorunda (Dalga 4 kuralı, `755d354`,
    /// 2026-08-09). Ama Activity her sekmenin KENDİ yığınına push
    /// edilebiliyordu ve `TabView` tüm sekme yığınlarını CANLI TUTAR:
    ///   · LFA'da çift-tık → `streakPath`e Activity
    ///   · Terminal'e geç → yan menü → `mainPath`e İKİNCİ Activity
    /// İki `ActivityView` aynı anda monteli → sayaç 2 → assert → kapanma.
    /// Sekme değişiminde çağrılan `popToRoot()` de bunu KURTARMIYOR: o,
    /// `activeTab` yeni değere yazıldıktan SONRA koştuğu için YENİ sekmenin
    /// yığınını temizliyor, eskisindeki Activity hayatta kalıyor.
    ///
    /// DÜZELTME: push etmeden önce Activity TÜM yığınlardan sökülür. Yan
    /// kazanç: Activity'nin içinden bir yere gidip (örn. Wallet) sonra yan
    /// menüden tekrar Activity'ye basmak artık üst üste ikinci kopya
    /// yığmıyor, o sayfaya GERİ DÖNÜYOR.
    ///
    /// ⚠ Bu düzeltme navigatör anatomisine DOKUNMAZ — 3 sekme aynen kalır.
    func pushActivity() {
        // 🔴 SK KABUĞUNDA ACTIVITY BİR SEKME DEĞİL (2026-09-22, denetim #42).
        //   Aşağıdaki Classic yolu `.main`e geçer; SK'de `.main` Fun/Ranked
        //   Terminal dünyasıdır. "/activity" deep link'i ve "Activity'ye dön"
        //   düğmeleri SK'de Activity yerine boş Terminal'e düşerdi. SK'de
        //   Activity itilen ekrandır — tek evi `skPushActivity()`. Classic dalı
        //   değişmedi.
        if SKKabukSecimi.ortak.mod == .sk { skPushActivity(); return }
        // 🔴 ACTIVITY ARTIK BİR SEKME (2026-09-15) — PUSH EDİLMEZ.
        //    Eskiden yığına ekleniyordu; sekme kökü de Activity olunca ekranda
        //    İKİ ActivityView birden yaşadı ve `AmbientGate` DEBUG assert'i
        //    ("aynı ambiyans iki kez") uygulamayı AÇILIŞTA çökertti.
        //    Kapı doğru öttü: iki kalıcı ambiyans üst üste, Reader'ın
        //    "ekstra background" dediği kusurun kod tarafındaki hâlidir.
        stripActivityFromAllStacks()
        // X348: bu dal İTMEZ (sekme geçişi) — dokunuş sesi + kare hızı talebi kalır, kurulan perde
        // süresini «TUR SONU YASASI» düşürür (önce: perde Activity kökünün üstünde 450 ms).
        triggerNavLoading()
        // X348 · D2 (delta denetimi madde 3) — sekmeyi DEĞİŞTİREN dal sesini kendi çalar: geçiş bir sonraki turda,
        // tur sonu yalnız görünmeyen yığının değiştiğini görüp sesi düşürürdü (taban: ses vardı). Activity'de zaten
        // kökteyken (sekme aynı) karar tur sonunun: görünen yığın boşalıyorsa ses o yazımda çalar.
        if selectedBottomTab != .main || activeTab != .main { dokunusSesi() }
        mainPath.removeAll()
        DispatchQueue.main.async {
            self.selectedBottomTab = .main
            self.activeTab = .main
        }
    }

    /// Bir sekmenin yığını — SALT OKUR. `activePath` `private`tır ve öyle
    /// kalmalı (yazma yolu tek kapıdan geçsin); ama SK kabuğunun "kendi
    /// tuşu" davranışı *"itilmiş ekran var mı"* sorusunu sormak zorunda.
    /// Bu metot o soruyu sorar ve BAŞKA hiçbir şey yapmaz.
    func activePathFor(_ tab: BottomTab) -> [Screen] {
        switch tab {
        case .activity: return activityPath
        case .lfa:      return lfaPath
        case .main:     return mainPath
        case .pro:      return proPath
        case .streak:   return streakPath
        }
    }

    /// 🔴 SK KABUĞUNUN ACTIVITY'Sİ — `pushActivity()` BURADA KULLANILAMAZ.
    ///
    /// `pushActivity()` 2026-09-15'te Classic'in anatomisine göre yeniden
    /// yazıldı: Activity bir SEKME olduğu için o metot artık PUSH ETMEZ,
    /// `.main` sekmesine geçip yığını TEMİZLER. SK kabuğunda `.main`
    /// sekmesinin kökü CryptoTerminal'dir; o metot SK'de çağrılsaydı oyuncu
    /// Activity yerine terminale düşerdi ve düğme SESSİZCE yanlış yere
    /// giderdi — bir ölçüm aletinin yanlış yüzeyi başarıyla döndürmesiyle
    /// aynı sınıf kusur.
    ///
    /// Bu metot Activity'yi 2026-09-15 ÖNCESİNDEKİ gibi İTER; güvenlidir,
    /// çünkü SK kabuğunda hiçbir dünyanın kökü Activity DEĞİLDİR, yani
    /// `AmbientGate`in yakaladığı "aynı ambiyans iki kez" hâli doğamaz.
    /// Yine de tedbir aynen korunur: önce bütün yığınlardan sökülür.
    ///
    /// ⚠ Classic bu metodu ÇAĞIRMAZ — `MainTabView` ve `SideMenuView` tek
    ///   satırla bile değişmedi (M1-B2 kararı).
    func skPushActivity() {
        stripActivityFromAllStacks()
        guard activePath.last != .activity else { return }
        triggerNavLoading()
        activePath.append(.activity)
    }

    /// Her yığında `.activity` görülen ilk yerden İTİBAREN keser (o ekranın
    /// üstündeki sayfalara Activity üzerinden gidilmişti; onlar da gider).
    private func stripActivityFromAllStacks() {
        func strip(_ path: [Screen]) -> [Screen] {
            guard let ix = path.firstIndex(of: .activity) else { return path }
            return Array(path.prefix(ix))
        }
        activityPath = strip(activityPath)
        lfaPath = strip(lfaPath)
        mainPath = strip(mainPath)
        proPath = strip(proPath)
        streakPath = strip(streakPath)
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

    /// DÜNYA SOHBETİ (M2, 2026-08-27).
    /// ⚠ App Store 1.2: bu yüzey rapor+engelle olmadan AÇILAMAZ; ikisi de
    /// `WorldChatView` içinde, her mesajın iki dokunuş ötesinde.
    func pushWorldChat() {
        if activePath.last == .worldChat { return }
        triggerNavLoading()
        activePath.append(.worldChat)
    }

    /// 1:1 MESAJLAŞMA (M2c, 2026-08-27).
    /// ⚠ App Store 1.2: bu yüzey de rapor+engelle taşır — dünya sohbetiyle
    /// AYNI moderasyon dili, ikinci bir kalıp doğmaz.
    func pushDirectMessage(peerId: String, peerUsername: String) {
        // ⚠ Aynı kişiye ikinci kez push YOK: yığında iki aynı sohbet,
        // geri tuşunu anlamsız kılar.
        if case let .directMessage(mevcut, _) = activePath.last, mevcut == peerId { return }
        triggerNavLoading()
        activePath.append(.directMessage(peerId: peerId, peerUsername: peerUsername))
    }

    /// MINERIFT (M5f, 2026-08-28) — co-op derinlik koşusu.
    func pushRift() {
        if activePath.last == .rift { return }
        triggerNavLoading()
        activePath.append(.rift)
    }

    /// MARKET (diriliş, 2026-09-14) — canlı fiyat + yerel grafik + emir.
    func pushMarket() {
        if activePath.last == .market { return }
        triggerNavLoading()
        activePath.append(.market)
    }

    /// CLASH LOBİSİ (M4f, 2026-08-27).
    func pushClashLobby() {
        if activePath.last == .clashLobby { return }
        triggerNavLoading()
        activePath.append(.clashLobby)
    }

    /// CLASH MAÇI. Aynı maça ikinci kez push YOK — yığında iki aynı tahta,
    /// geri tuşunu anlamsız kılar (DM emsali).
    func pushClashMatch(id: String) {
        if case let .clashMatch(mevcut) = activePath.last, mevcut == id { return }
        triggerNavLoading()
        activePath.append(.clashMatch(id: id))
    }

    /// DM GELEN KUTUSU (M2c, 2026-08-27) — mesajın GELDİĞİNİ görebilme yolu.
    func pushDmInbox() {
        if activePath.last == .dmInbox { return }
        triggerNavLoading()
        activePath.append(.dmInbox)
    }

    func pushSettings() {
        triggerNavLoading()
        activePath.append(.settings)
    }

    func pushLeaderBoard(context: PageContext) {
        // X348 · D2 — aynı bağlamın tahtası üstteyse ikinci kopya itilmez; tahta YERİNDE girişteki dönem + modüle döner
        // (`yerindeIstek`). Kapı aynı rotayı yutuyordu: dönem / modül değişmişken başlığın çevrimiçi sayacı · yan menü ›
        // Liderlik hiçbir şey yapmıyordu (taban: yeni kopya, girişteki hâlinde). Başka bağlam = başka ekran: itilir.
        if activePath.last == .leaderBoard(context: context) { yerindeIste(.leaderBoard(context: context)); return }
        triggerNavLoading()
        activePath.append(.leaderBoard(context: context))
    }

    // ═══ SİLİNDİ: `pushMaintenance(title:description:)` — 2026-08-22 ═══════
    // KUSUR: 47 rota sarmalayıcısından biriydi ve HİÇBİR ÇAĞIRANI YOKTU.
    // Swift, kullanılmayan `internal` bir metot için UYARI ÜRETMEZ; bu yüzden
    // sessizce duruyor ve sonraki okuyucuya "demek ki bu ekrana push ile
    // gidiliyor" dedirten YANLIŞ bir emsal oluşturuyordu. Adı depoda tek bir
    // yerde daha geçiyordu: `AppCoordinator.swift` içinde bir YORUM — üstelik
    // bu yolu REDDEDEN cümlenin içinde.
    //
    // NEDEN GERİ GELMEMELİ: bakım/duvar ekranı push ile açılırsa "Try again"
    // `pop()` çağırır ve geri jesti de açık kalır — zorla-güncelleme duvarı
    // tek dokunuşla aşılırdı. Gerekçenin tamamı `AppCoordinator.swift` SEMBOL
    // `showForceUpdateGate()` üstündeki yorum bloğundadır.
    //
    // EKRAN ÖLÜ DEĞİL, ölü olan ROTAYDI: `MaintenanceView` iki canlı yoldan
    // KÖK DEĞİŞTİRİLEREK açılıyor — `AppCoordinator.swift` SEMBOL
    // `showForceUpdateGate()` ve SEMBOL `showNoInternetView()`.
    //
    // ⚠ ARTAKALAN: `Screen` SEMBOL `case maintenance` ve aşağıdaki
    // `case .maintenance` render dalı DURUYOR, ama artık onu inşa eden hiçbir
    // çağrı yok. Kapsam kararıyla bu turda bırakıldı; nöbet
    // `tools/numbers/olu_rota_guard.py` yalnız `push*` sarmalayıcılarını ölçer.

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

    func pushOpenSourceLicenses(){
        triggerNavLoading()
        activePath.append(.openSourceLicenses)
    }

    func pushTerminalCaravan(){
        triggerNavLoading()
        activePath.append(.terminalCaravan)
    }

    func pushQuantumForge() {
        triggerNavLoading()
        activePath.append(.quantumForge)
    }

    // ── M3 · SK yüzeyleri (I4-K). Çağıran tek yer `SKYol.yurut` (+ `/invite`). ──
    func pushSkArcade() {
        triggerNavLoading()
        activePath.append(.skArcadeKoku)
    }

    func pushSkEvents() {
        triggerNavLoading()
        activePath.append(.skEventsKoku)
    }

    func pushSkManipulation() {
        triggerNavLoading()
        activePath.append(.skManipulationKoku)
    }

    func pushSkTokenLaunch() {
        triggerNavLoading()
        activePath.append(.skTokenLaunchKoku)
    }

    func pushSkCouncil() {
        triggerNavLoading()
        activePath.append(.skCouncilKoku)
    }

    func pushSkVote() {
        triggerNavLoading()
        activePath.append(.skVoteKoku)
    }

    func pushSkHallOfChampions() {
        triggerNavLoading()
        activePath.append(.skHallOfChampionsKoku)
    }

    func pushSkTransparency() {
        triggerNavLoading()
        activePath.append(.skTransparencyKoku)
    }

    func pushSkInviteGift() {
        triggerNavLoading()
        activePath.append(.skInviteGiftKoku)
    }

    /// SK › STREAK — SK üst çubuğu 🔥 ve çekmece STREAK (`SKYol.skStreak`).
    func pushSkStreak() {
        triggerNavLoading()
        activePath.append(.skStreakKoku)
    }

    // ── M4 · SK yüzeyleri (I5-0). Çağıran tek yer `SKYol.yurut`. ──
    func pushSkLfk() {
        triggerNavLoading()
        activePath.append(.skLfkKoku)
    }

    func pushSkLaser() {
        triggerNavLoading()
        activePath.append(.skLaserKoku)
    }

    func pushSkLsa() {
        triggerNavLoading()
        activePath.append(.skLsaKoku)
    }

    func pushSkMergeFall() {
        triggerNavLoading()
        activePath.append(.skMergeFallKoku)
    }

    func pushSkArenaDuel() {
        triggerNavLoading()
        activePath.append(.skArenaDuelKoku)
    }

    func pushSkArenaRoyale() {
        triggerNavLoading()
        activePath.append(.skArenaRoyaleKoku)
    }

    func pushSkBtcFall() {
        triggerNavLoading()
        activePath.append(.skBtcFallKoku)
    }

    // ── Kabuk 2 · SK sayfaları (I4-K2). Çağıran tek yer `SKYol.yurut`. ──
    func pushSkEnvanter() {
        triggerNavLoading()
        activePath.append(.skEnvanterKoku)
    }

    func pushSkBoards() {
        triggerNavLoading()
        activePath.append(.skBoardsKoku)
    }

    func pushSkUyarilar() {
        triggerNavLoading()
        activePath.append(.skUyarilarKoku)
    }

    func pushSkAkis() {
        triggerNavLoading()
        activePath.append(.skAkisSayfasi)
    }

    func pushSkJeton() {
        triggerNavLoading()
        activePath.append(.skJetonSayfasi)
    }

    func pushSkSinyalTahtasi() {
        triggerNavLoading()
        activePath.append(.skSinyalTahtasiSayfasi)
    }

    // ── TRAIN (TI-0). MASTERCLASS = PATHS ekranının `ustalik` çıpası (plan §4 K-6); oynatıcı itmesi TI-2'de kartla doğar. ──
    func pushSkTrainDersler() { triggerNavLoading(); activePath.append(.skDersListesi) }
    func pushSkTrainYollar(cipa: String? = nil) { triggerNavLoading(); activePath.append(.skTrainYollar(cipa: cipa)) }
    func pushSkTrainIlerleme() { triggerNavLoading(); activePath.append(.skTrainIlerleme) }
    /// TI-2: oynatıcı ders kartından itilir (`SKDersKarti`; TI-0 sapma (a)).
    /// Aynı dersin oynatıcısı üst üste itilmez (543-T8: çift itiş = iki oynatıcı, iki nabız, iki `GET /sefer`).
    func pushSkTrainDers(id: String) {
        if case let .skTrainDers(mevcut) = activePath.last, mevcut == id { return }
        triggerNavLoading()
        activePath.append(.skTrainDers(id: id))
    }

    /// M2 PACKS — Keyboard › Workshop › PACKS (I3-b).
    func pushSKPaketler() {
        triggerNavLoading()
        activePath.append(.skPaketlerKoku)
    }

    /// GÜN DEFTERİ — Profile › DAY LEDGER. İki dokunuş (UX sözleşmesi).
    func pushDayLedger() {
        triggerNavLoading()
        activePath.append(.dayLedger)
    }

    /// KAYIT SALONU — Profile › THE RECORD HALL. İki dokunuş.
    func pushRecordHall() {
        triggerNavLoading()
        activePath.append(.recordHall)
    }

    /// KAZANIM DOLABI — Profile › THE PROOF LOCKER. İki dokunuş.
    func pushKazanimDolabi() {
        triggerNavLoading()
        activePath.append(.kazanimDolabi)
    }

    /// SEFER — Profile › THE OUTBOUND. İki dokunuş.
    func pushSefer() {
        triggerNavLoading()
        activePath.append(.sefer)
    }

    /// THE HUNT (AV DEFTERİ) — ulaşamadığın şeyi İŞARETLERSİN ve
    /// kazanılmış teslim noktasında havuz o işarete yaslanır.
    func pushHuntLedger() {
        triggerNavLoading()
        activePath.append(.huntLedger)
    }

    /// THE PROVING (SINANMA DEFTERİ) — "%25 dendi, kırk denemede yedisi tuttu."
    /// Oyunun kendi dürüstlüğünü sınadığı yer; satılan hiçbir şey yoktur.
    func pushProvingLedger() {
        triggerNavLoading()
        activePath.append(.provingLedger)
    }

    func pushPurchase(tab: PurchaseTab = .subscriptions) {
        // X348 · D2 (denetim tur 12 madde 1) — Mağaza zaten üstteyse ikinci kopya itilmez; istenen sekme YERİNDE
        // seçilir (`yerindeIstek`, `terminalDeeplink` kalıbı; Mağaza'nın kendi sekme geçişi + titreşimi).
        // Çift itme kapısı aynı rota değerini yutuyordu: Mağaza içinde sekme değişmişken yan menü › Store /
        // `/store` hiçbir şey yapmıyordu (taban: ikinci kopya, istenen sekmede).
        if case .purchase = activePath.last { yerindeIste(.purchase(tab: tab)); return }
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

    func pushOnboarding() {
        triggerNavLoading()
        activePath.append(.onboarding)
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

    /// 🏯 Kimlik odası. `route` DOĞUMDA atandı ([[feedback_route_at_birth]]):
    /// yüzey kendi rotasıyla birlikte doğuyor, sonradan bağlanmıyor.
    func pushDojoHome() {
        triggerNavLoading()
        activePath.append(.dojoHome)
    }

    func pushUserStats() {
        triggerNavLoading()
        activePath.append(.userStats)
    }

    func pushRewards() {
        triggerNavLoading()
        activePath.append(.rewards)
    }

    func pushKazanimSicili() {
        triggerNavLoading()
        activePath.append(.kazanimSicili)
    }

    /// KANIT KOZMETİKLERİ — üç raf (yaldız · mühür · dövme izi), satılmaz.
    func pushKanitKozmetikleri() {
        triggerNavLoading()
        activePath.append(.kanitKozmetikleri)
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

    /// EMİRLERİM — kilitli P1X/item'ın tek ulaşılabilir yüzeyi (2026-08-17).
    /// Bid ekranı (`Trade.swift`) `Profile.swift:125-129` kararıyla ölü koda
    /// düşmüştü; bu rota o boşluğun yerine geçer.
    func pushMyOrders() {
        if activePath.last == .myOrders { return }
        triggerNavLoading()
        activePath.append(.myOrders)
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
        // #476 · BOŞ YIĞINA YAZMA YAYINDIR: `activePath.removeAll()` yığın zaten boşken de `@Published` alana yazar →
        // `objectWillChange` → router'ı gözleyen HER görünüm (beş dünyanın kökü, üst çubuk, sinyal şeridi, tören
        // sahneleri) aynı karede yeniden değerlendirilir. SK'de FUN ↔ RANKED hapı her basışta buraya düşer (ray kökü
        // çipi, `SKRaySatiri.cipGit` `.kok`) ve yığın hep boştur: Release izinde geçiş patlamasında `SKSinyalSeridi` ve
        // `DailyReturnSceneHost` gövdeleri koşuyordu (ikisi de yalnız router'ı gözler). Boşsa alana YAZILMAZ; yazımın
        // yan etkisi (`yiginYazildi`: tur başı görüntüsü + tur sonu → bekleyen dokunuş sesi) AYNEN çağrılır.
        guard !activePath.isEmpty else { yiginYazildi(activeTab, eski: []); return }
        activePath.removeAll()
    }

    /// 🔴 KABUK DEĞİŞİMİ ROUTER'I SIFIRLAR (2026-09-22, denetim #43).
    ///
    /// İki kabuk AYNI router'ı paylaşır ama yığınların anlamı farklıdır
    /// (`.main` Classic'te Activity, SK'de Terminal). Canlı değişimde eski
    /// kabuğun yığınları ve `activeTab`i yeni kabuğa TAŞINIYORDU: SK'de Pro'da
    /// açılmış bir ekranla Classic'e dönen oyuncunun `activeTab`i `.pro` kalıyor,
    /// görünen sekme ise Activity oluyordu ⇒ sonraki her push GÖRÜNMEYEN yığına.
    ///
    /// Çağıran `SKKabukSecimi.sec(_:)`tir, `mod` yazılmadan ÖNCE ve senkron —
    /// yeni kök kurulurken router zaten temizdir. İki kabuğun açılış sekmesi
    /// de `.main`dir (Classic Activity, SK Terminal), yani yeni kökün
    /// `onAppear`ı ile sıra yarışı yoktur.
    func kabukDegisimindeSifirla() {
        mainPath.removeAll()
        streakPath.removeAll()
        lfaPath.removeAll()
        activityPath.removeAll()
        proPath.removeAll()
        terminalDeeplink = nil
        activeTab = Self.kabukAcilisSekmesi
        selectedBottomTab = Self.kabukAcilisSekmesi
    }

    /// İki kabuğun ORTAK açılış sekmesi. Bir hedef değil bir BAŞLANGIÇ:
    /// kabuk değişiminde yığınlar boşalınca iki kök de buradan açılır.
    static let kabukAcilisSekmesi: BottomTab = .main

    func navigateToTerminal(_ tab: TerminalTab) {
        // Terminal sekme DEĞİL: mevcut yığına PUSH edilir. Eskiden
        // `.main`e geçiyordu ve orta sekme Streak olunca bu satır sessizce
        // YANLIŞ EKRANI açardı (yan menü "Item-Terminal" → Streak).
        // X348: aşağıdaki dallardan ikisi İTMEZ (SK `.signal` dünya geçişi; `.newTerminal` zaten üstteyken) —
        // o turda kurulan perde süresini «TUR SONU YASASI» düşürür.
        terminalDeeplink = tab
        triggerNavLoading()
        // 🔴 SK: GÖRÜNEN DÜNYANIN YIĞINI (2026-09-22, denetim #22). Aşağıdaki
        //   Classic kuralı "`.main` değilse `streakPath`" der — SK'de Pro
        //   dünyasındaki ITEM TERMINAL çipi Item Terminal'i görünmeyen Train
        //   yığınına itiyordu: ekran değişmiyor, Train'de beklenmedik bir
        //   ekran birikiyordu. SK kökü `activeTab`i görünen dünyaya eşitler
        //   (#42), yani `activePath` görünen yığındır. Classic de artık aynı (aşağıda, X348 · D2).
        if SKKabukSecimi.ortak.mod == .sk {
            // Streak/Signal sekmesi SK'de Item Terminal'in içinde DEĞİL (M1-E ·
            // E-2, notu §2.3): aynı görünüm iki yerde çizilmez; Signal'in evi
            // Signal dünyasıdır. Öteki sekmeler Item Terminal'i açar.
            if tab == .signal {
                terminalDeeplink = nil
                SKKabukDurumu.ortak.dunyaIste(.signal)
                return
            }
            if activePath.last == .newTerminal { itmeYutuldu() }   // zaten üstte: itme yok, ses düşer
            if activePath.last != .newTerminal { activePath.append(.newTerminal) }
            return
        }
        // 🔴 CLASSIC DA GÖRÜNEN YIĞINA (X348 · D2 · orkestra, 2026-11-17). Eski kural «`.main` değilse
        //   `streakPath`» idi (2026-09-15, sekme yeniden dizilişi): Pro sekmesinde yan menü › Item Terminal ve
        //   `/terminal` bağlantısı Item Terminal'i görünmeyen Streak yığınına itiyordu — oyuncu dokunuyor, ekran
        //   değişmiyordu (SK'deki denetim #22'nin Classic ikizi). Görünen yığın `activePath`tir (`activeTab`,
        //   iki-alan deseni); yönlendiricide adı verilmiş yığına İTEN satır kalmadı (nöbet yasa V).
        if activePath.last == .newTerminal { itmeYutuldu() }   // zaten üstte: itme yok, ses düşer
        if activePath.last != .newTerminal { activePath.append(.newTerminal) }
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
            case .inventory: Inventory().zoomVarisi(ZoomYeri.inventory)   // 26.6 — Profil kartından zoom
            case .friends: Friends()
            case .worldChat: WorldChatView()
            case let .directMessage(peerId, peerUsername):
                DirectMessageView(peerId: peerId, peerUsername: peerUsername)
            case .dmInbox: DmInboxView()
            case .clashLobby: ClashLobbyView()
            case .rift: RiftView()
            // 🔴 `onOpenSilkroad` GERÇEK BİR EYLEM ALIR (2026-09-14).
            //    Mührün 1. şartı *"onOpenTerminal zaten ZORUNLU parametre"*
            //    diyordu — ama ÖYLE DEĞİLDİ: `init`teki varsayılan `{}` idi.
            //    Yani diriltilseydi o düğme HİÇBİR ŞEY YAPMAYACAKTI ve bu
            //    tam olarak bu deponun yasakladığı ölü tuştur. Şart çürüktü;
            //    eylem burada bağlanıyor: Terminal sekmesine dön.
            case .market:
                Market(onOpenSilkroad: { [weak self] in
                    guard let self else { return }
                    self.popToRoot()
                    // 🔴 `.main` bir zamanlar TERMINAL'di; sekme dizilişi
                    //    değişince ACTIVITY oldu ve bu satır okunmadı —
                    //    "Terminal sekmesine dön" diyen yorum ile yapılan iş
                    //    ayrışmıştı (hüküm 21.226'nın kardeşi).
                    self.navigateToTerminal(.item)
                })
            case let .clashMatch(id): ClashMatchView(clashId: id)
            case .settings: Settings()
            case .leaderBoard(let context): LeaderBoard(context: context).zoomVarisi(ZoomYeri.leaderBoard)   // 26.6 — skor başlığından zoom
            case .maintenance(let title, let description):
                // N-11 (2026-08-11): `onRetry` verilmediği için `MaintenanceView`
                // SEMBOL `if onRetry != nil` dalına hiç girmiyordu → ÇIKMAZ
                // EKRAN, tek çıkış geri jesti. Emsal: `AppCoordinator.swift`
                // SEMBOL `showNoInternetView()` (`retryAfterNoInternet` bağlar).
                // Burada "yeniden dene" = ekrandan çık; router'a itilen bakım
                // ekranının arkasında zaten canlı bir yığın var.
                //
                // ⚠ 2026-08-22: bu dalı İNŞA EDEN kimse kalmadı —
                // `pushMaintenance` silindi (yukarıdaki SİLİNDİ notu). Dal
                // bilerek bırakıldı; rotayı yeniden açan olursa sözleşme hazır.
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
            case .openSourceLicenses: OpenSourceLicensesSheet()
            case .newTerminal: NewTerminalView()
            case .terminalCaravan: TerminalCaravanView()
            case .quantumForge: QuantumForgeView()
            case .skPaketlerKoku: SKPaketlerKoku()
            case .dayLedger: DayLedgerView()
            case .recordHall: RecordHallView()
            case .kazanimDolabi: KazanimDolabiView()
            case .sefer: SeferView()
            case .huntLedger: HuntLedgerView()
            case .provingLedger: ProvingLedgerView()
            case .coinDetail(let symbol, let pairId, let itemId):
                CoinDetailView(symbol: symbol, pairId: pairId, itemId: itemId)
                    .zoomVarisi(ZoomYeri.coin(symbol))   // 26.6 — Terminal kartından zoom
            case .purchase(let tab): PurchaseScreen(selectedTab: tab)
            case .lfaCoreSettings: LFAGame()
            case .lfaLaser: LFALaserView()
            case .cryptoEquipment: CryptoEquipmentView()
            case .streakHub: StreakHubView()
            case .tutorials: TutorialHubView()
            // Bitince (Skip ya da son sayfa) geldiği yere döner.
            case .onboarding: Onboarding(onFinished: { [weak self] in self?.pop() })
            case .dailyChallenge: DailyChallengeView()
            case .achievements: AchievementsView()
            case .subscriptionStatus: SubscriptionStatus()
            case .dojoHome: DojoHomeView()
            case .showcaseManagement: ShowcaseManagement()
            case .userStats: UserStats()
            case .rewards: RewardsView()
            case .kazanimSicili: KazanimSiciliView()
            case .kanitKozmetikleri: KanitKozmetikleriView()
            case .highwayPass: HighwayPassView()
            case .liveEvents: LiveEventCalendarView()
            case .liveEventDetail(let code): LiveEventDetailView(code: code)
            case .vipStatus: VIPStatusView()
            case .orderHub: OrderHubView()
            case .myOrders: MyOrdersView()
            case .gamesHub: GamesHubView()
            case .fightArenaGate: DojoGateView()
            case .stanceChamber: StanceChamberView()
            case .skArcadeKoku: SKArcadeKoku()
            case .skEventsKoku: SKEventsKoku()
            case .skManipulationKoku: SKManipulationKoku()
            case .skTokenLaunchKoku: SKTokenLaunchKoku()
            case .skCouncilKoku: SKCouncilKoku()
            case .skVoteKoku: SKVoteKoku()
            case .skHallOfChampionsKoku: SKHallOfChampionsKoku()
            case .skTransparencyKoku: SKTransparencyKoku()
            case .skInviteGiftKoku: SKInviteGiftKoku()
            case .skStreakKoku: SKStreakKoku()
            case .skLfkKoku: SKLfkKoku()
            case .skLaserKoku: SKLaserKoku()
            case .skLsaKoku: SKLsaKoku()
            case .skMergeFallKoku: SKMergeFallKoku()
            case .skArenaDuelKoku: SKArenaDuelKoku()
            case .skArenaRoyaleKoku: SKArenaRoyaleKoku()
            case .skBtcFallKoku: SKBtcFallKoku()
            case .skEnvanterKoku: SKEnvanterKoku()
            case .skBoardsKoku: SKBoardsKoku()
            case .skUyarilarKoku: SKUyarilarKoku()
            case .skAkisSayfasi: SKAkisSayfasi()
            case .skJetonSayfasi: SKJetonSayfasi()
            case .skSinyalTahtasiSayfasi: SKSinyalTahtasiSayfasi()
            case .skDersListesi: SKDersListesi()
            case .skTrainDers(let id): SKDersOynatici(dersId: id)
            case .skTrainYollar(let cipa): SKYollar(cipa: cipa)
            case .skTrainIlerleme: SKTrainIlerleme()
            }
        }
        // X345 — HAZIR SİNYALİ, HEDEF TABLOSUNUN KENDİSİNDE (`hedefGorundu`): yukarıdaki her dal aynı
        // `Group`un içindedir, sinyali göründüğü turda verir. Yeni hedef bu `switch`e girer, sinyali
        // kendiliğinden taşır; `Group`un dışına hedef çizilmez (nöbet `x345_hazir_sinyali_guard`).
        .onAppear { [weak self] in self?.hedefGorundu() }
        // Yığın boşaltılıp AYNI turda yeniden itilince (çekmece › DİĞER · SK satırı: `SKKabukDurumu.raydaAc`
        // → `skYiginiBosalt` + itme) gezinme yığını üstteki ekranı YERİNDE değiştirir: bu `Group` yeniden
        // görünmez, yalnız `screen` değişir (ölçüldü: LFK üstündeyken MERGE FALL → perde 445 ms).
        .onChange(of: screen) { [weak self] _, _ in self?.hedefGorundu() }
        .navigationBarBackButtonHidden()
        // X111 (548 X109) — ROL: yüzen sekme kapsülünün altına giren kaydırma içeriği her itilen
        // ekranda aynı yumuşar (boş durum yazıları kapsülün camının ardında keskin okunuyordu).
        // Ortam değeri: bu ekranın içindeki bütün kaydırma görünümlerine geçer.
        .modifier(AltKenarSolmasi())
        .interactiveDismissDisabled(false)
    }
}
