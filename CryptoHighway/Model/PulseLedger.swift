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

/// Agacin IC dugumleri — side menu akordiyonlarinin kendisi (rollup rozetleri
/// bu kategorilerde toplanir). Kategori sayilari ASLA elle atanmaz:
/// count(kategori) = Σ(cocuk yapraklar) — red-dot kanonunun yaprak-tek-giris
/// kurali ("her ust dugum cocuklarinin istatistigidir").
enum PulseCategory: String, CaseIterable {
    /// Daily Return + Quest board (Activity-Hub akordiyonu).
    ///
    /// 🔴 BU YORUM KODU YALANLIYORDU (2026-09-08, indeks:26.38): eskiden
    /// "+ Daily Challenge" yazıyordu, ama `PulseKey.category` onu `.daily`ye
    /// koyuyor. Yani çekmecede Daily Challenge'ın rozeti Activity-Hub'da
    /// DEĞİL Daily akordiyonunda yanıyor. Yorum bir KAYITTIR; kodu
    /// yalanlayan kayıt, bir sonraki okuyucuyu yanlış yere gönderir
    /// ([[feedback_yorum_kodu_taklit_eder]] tersinden: bu kez yorum kodu
    /// taklit etmiyor, ONA AYKIRI konuşuyordu).
    case activityHub
    /// Highway Pass + Live Events (Daily akordiyonu).
    case daily
    /// Reforge Trial (Try-Train akordiyonu) — compile-flag arkasinda.
    case tryTrain
    /// C-10 — okunmamis bildirimler (Account-Management akordiyonu).
    case accountManagement
}

/// Tek "toplanacak sey" kaynagi — her key bir yuzeye ve tek-tik rotaya bagli.
enum PulseKey: String, CaseIterable {
    /// Daily Return bugunku odul claim-hazir (Activity karti / sahne).
    case dailyReturn
    /// Quest board'da completed && !claimed gorev(ler) (Activity seridi).
    case questBoard
    /// Daily Challenge hedefi karsilandi && !claimed (SideMenu + Activity karti).
    /// Sinyal agi kesfinin buldugu "gercek 8. kaynak": claim alanlari da
    /// ekranlari da vardi, defteri yoktu.
    case dailyChallenge
    /// Highway Pass'te server `claimable` tier(lar) (SideMenu > Highway-Pass).
    case seasonTiers
    /// Katilabilir canli etkinlik: ACTIVE && !enrolled && !seen (SideMenu > Live-Events).
    case liveEventJoin
    /// Reforge Trial hazir — "tat, sonra kazan" hunisinin sinyali.
    ///
    /// KARAR VERILDI (2026-08-12, The Reader): sinyal BAGLANIR. Gerekce sunucu
    /// tarafinda yazili — `trial.service.ts` basligi birebir: *"REFORGE TRIAL
    /// servisi — 'tat, sonra kazan' (MLBB skin-trial DNA'si)"*: 3 islem boyunca
    /// 11010x en-ust klavye hissi. Prod flag'i (`REFORGE_TRIAL_ENABLED`) ACIK,
    /// kart yazili (`LongShortSheet:116`) — eksik olan TEK sey oyuncuyu oraya
    /// goturen noktaydi.
    case reforgeTrial
    /// C-10 — okunmamis bildirim(ler): .notice (okununca soner; sunucu
    /// sayaci zaten okundu-bilgisini dusuyor). Kaynak: UserViewModel
    /// `unreadNotificationCount` → `setUnreadNotices` koprusu.
    case openOrders
    case unreadNotices

    /// Sondurme semantigi — kanonun iki turu ASLA karistirilmaz:
    /// .claim YALNIZ claim'de soner (kazanilmis ganimet "gorulmekle" olmez);
    /// .notice gorunce/katilinca sonebilir (haber okununca biter).
    var kind: PulseMark.Kind {
        switch self {
        case .dailyReturn, .questBoard, .dailyChallenge, .seasonTiers, .openOrders: return .claim
        case .liveEventJoin, .reforgeTrial, .unreadNotices: return .notice
        }
    }

    /// Yapragin agactaki ebeveyni. KURAL: kategori = yapragin SATIRININ
    /// yasadigi akordiyon (agacin ic dugumleri side menu'nun kendisidir) —
    /// aksi halde kapali akordiyonun rozeti yanlis kapiyi gosterir ve nokta
    /// takip edilemez. dailyChallenge'in SATIRI "Daily" akordiyonunda; tab
    /// rozetine katlanmasi (activityFoldCount) ayri bir yuzeydir, celiski degil.
    var category: PulseCategory {
        switch self {
        case .dailyReturn, .questBoard: return .activityHub
        case .dailyChallenge, .seasonTiers, .liveEventJoin: return .daily
        case .reforgeTrial: return .tryTrain
        // Kilitli varlık hesap durumudur — günlük döngüye ait değil.
        case .openOrders: return .accountManagement
        case .unreadNotices: return .accountManagement
        }
    }

    /// Rota onceligi — kazanilmis-ve-gunle-sinirli olan ONCE (dusuk = once).
    var priority: Int {
        switch self {
        // KİLİTLİ VARLIK EN ÖNDE (2026-08-17): diğer yapraklar oyuncunun
        // KAZANACAĞI şeyi işaret eder; bu, ZATEN ONUN OLAN ve tutulan şeyi.
        // Bir oyuncu "bugün ne toplayabilirim"den önce "param nerede"nin
        // cevabını hak eder.
        case .openOrders: return 0
        case .dailyReturn: return 1
        case .questBoard: return 2
        case .dailyChallenge: return 3
        case .seasonTiers: return 4
        case .liveEventJoin: return 5
        case .reforgeTrial: return 6
        case .unreadNotices: return 7
        }
    }

    /// Tek-tik varis — isaretin oturdugu yuzeyin KENDI tap'i bu rotayi zaten
    /// uygular (yeni gesture EKLENMEZ); programatik kullanim icin tanimli.
    @MainActor
    func route(_ router: MainFlowRouter) {
        switch self {
        case .dailyReturn, .questBoard, .dailyChallenge:
            // OLU ROTA FIX — eski satirlar `.activity` tab'ina geciyordu, ama o
            // tab bar'dan kaldirilmis durumda: defterin isaret ettigi yuzeyi
            // kabuk kaldirmisti, cagri SESSIZ NO-OP oluyordu. Activity artik
            // push destination. dailyChallenge'in kendi ekrani var — dogrudan.
            if self == .dailyChallenge { router.pushDailyChallenge() } else { router.pushActivity() }
        case .openOrders:
            router.pushMyOrders()
        case .seasonTiers:
            router.pushHighwayPass()
        case .liveEventJoin:
            // TEK katilabilir etkinlik varsa dogrudan DETAYA in (uc dokunusu
            // bire indirir: nokta → etkinligin icindesin); birden coksa takvim.
            if let code = PulseLedger.shared.singleJoinableEventCode {
                router.pushLiveEventDetail(code: code)
            } else {
                router.pushLiveEvents()
            }
        case .reforgeTrial:
            // 🔴 ROTA DUZELTILDI (2026-08-12) — nokta YANLIS KAPIYI gosteriyordu.
            //
            // Eski yorum "deneme LFA cevresinde yasar" diyor ve `pushActivity()`
            // cagiriyordu. Kod bunu CURUTTU: tadim karti (`reforgeTrialCard`)
            // `LongShortSheet.swift:116`'da; o sheet `CryptoView.swift:448`'den
            // aciliyor; `CryptoView` ise **Pro sekmesinin** icerigi
            // (`MainTabView.swift:389`). Yani oyuncu noktayi takip edip
            // Activity'ye dusuyordu ve tadimi ORADA bulamiyordu.
            //
            // Kategori (.tryTrain) ZATEN DOGRUYDU — "Pro" satiri o akordiyonda
            // yasiyor (`SideMenuView.swift:188`). Yanlis olan yalniz varisti.
            // Navigasyon ICAT EDILMEDI: o satirin kendi iki satiri kopyalandi.
            router.selectedBottomTab = .pro
            router.activeTab = .pro
        case .unreadNotices:
            router.pushNotificationsScreen()
        }
    }
}

@MainActor
final class PulseLedger: ObservableObject {
    static let shared = PulseLedger()

    /// Aktif sinyaller — yalniz count > 0 girer; yuzeyler `count(_:)` okur.
    @Published private(set) var signals: [PulseKey: Int] = [:]

    /// TEK katilabilir etkinligin kodu (birden cok varsa nil) — .liveEventJoin
    /// rotasinin dogrudan-detay kararini besler. recompute'ta turetilir.
    private(set) var singleJoinableEventCode: String?

    /// MainTabView Activity tab rozetinin anahtari.
    /// (MainTabView.swift'teki @AppStorage literal'i ile birebir ayni KALMALI.)
    static let activityBadgeKey = "pulseActivityClaims"
    /// ILERI KOPRU anahtarlari — BUGUN OKUYUCULARI YOK (as-built hüküm #6
    /// duzeltmesi): SideMenu ve HeaderView/PulseRootDot defteri leaf-izole
    /// @ObservedObject ile DOGRUDAN observe eder. Bu anahtarlar, MainTabView
    /// koku gibi "yalniz @AppStorage okuyabilen" GELECEK tuketiciler icin
    /// yazilir (Pro tab rozeti vb.). Yazim ucuz + redundant-guard'li; anahtar
    /// eklemek okuyucu eklemek DEGILDIR.
    static let menuBadgeKey = "pulseMenuClaims"
    static let rootKindKey = "pulseRootKind"

    /// Reforge Trial pulse'i — KARAR (2026-08-09, The Reader "olmasi gerekeni
    /// yap" delegasyonu; strategic-marketing yargisi): pulse DURUST-FOMO
    /// sinyalidir, satis yuzeyi DEGIL — pulseReady sunucu gercegi
    /// (available && eligible), duyurdugu sey KAZANILMIS kullanim hakki,
    /// vardigi yuzey ucretsiz trial baslatma (MLBB tadim deseni, 1x→10x
    /// direktifi). Ekonomi-guard #5 ihlali yok: ledger'a satin-alma CTA'si
    /// girmiyor. Upsell ancak trial deneyiminin ICINDE, baglamiyla dogar.
    static let showTrialPulse = true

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
            LiveEventsViewModel.shared.objectWillChange.eraseToAnyPublisher(),
            DailyChallengeViewModel.shared.objectWillChange.eraseToAnyPublisher(),
            // REFORGE_TRIAL blokeri 3/3: trial VM degisimi recompute tetiklemiyordu.
            ReforgeTrialViewModel.shared.objectWillChange.eraseToAnyPublisher()
        )
        .debounce(for: .milliseconds(350), scheduler: DispatchQueue.main)
        .sink { [weak self] _ in self?.recompute() }
        .store(in: &cancellables)

        // 2) "Cikista yeni sey" dongusu — MEVCUT sinyallere baglanir (yeni
        //    watcher view YOK): LFA zincir bitisi + tum claim akislari
        //    .gameActionPerformed atar; pozisyon kapanisi .positionClosed;
        //    Daily Return sahnesi kapanisi .dailyReturnSceneDismissed.
        //
        //    ─────────────────────────────────────────────────────────────
        //    🔴 CLAIM SÖZLEŞMESİ (2026-08-17, plan §2B denetimi) — YAZILI
        //    DEĞİLDİ ve tam o yüzden bir yol kopmuştu.
        //
        //    Her claim yolu İKİ ŞEYİ birden yapmak zorunda:
        //      (a) KENDİ VM'ini tazelemek → objectWillChange → recompute →
        //          ROZET SÖNER. (Bunu yapmayan yol, claim'den sonra da
        //          yanan bir nokta bırakır: sahte sinyal.)
        //      (b) `.gameActionPerformed` atmak → 1 sn debounce → refresh()
        //          → DİĞER kaynaklar tazelenir → YENİ ROZET DOĞAR.
        //          (Bunu yapmayan yol rozetini söndürür ama turu kapatmaz;
        //          MLBB kadansının — "topladım, hemen yenisi geldi" —
        //          sessizce kırıldığı yer burasıdır.)
        //
        //    DENETİM SONUCU (koda karşı, 2026-08-17):
        //      Quest ............... (a) fetch()  (b) ✅
        //      DailyChallenge ...... (a) ✅       (b) ✅
        //      DailyReturn ......... (a) apply() home'u YERİNDE günceller
        //                            (b) .dailyReturnSceneDismissed ile karşılar
        //      HighwayPass ......... (a) fetch()  (b) 🔴 YOKTU → EKLENDİ
        //
        //    Yeni bir claim yolu yazan: bu iki maddeyi karşıla, yoksa tur
        //    senin yolunda kopar ve kimse fark etmez.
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
        DailyChallengeViewModel.shared.fetchIfStale()
        // REFORGE_TRIAL blokeri 2/3: trial VM tazelenmiyordu — hak dusse de
        // defter ogrenemezdi. Flag kapaliyken sunucu available=false doner →
        // pulse 0; istek 60s throttle'li hafif GET (firtina yok).
        ReforgeTrialViewModel.shared.fetchIfStale()
        Task { @MainActor in MyOrdersViewModel.shared.fetchIfStale() }
        trainNabziniTazele()
    }

    // MARK: - Okuma (agac API'si — kategori sayilari HER ZAMAN turetilir)

    /// C-10 koprusu — UserViewModel.unreadNotificationCount buraya akar.
    private var unreadNoticesBridge: Int = 0
    /// EMİRLERİM köprüsü — MyOrdersViewModel'den akar (2026-08-17).
    /// Kilitli P1X/item bir SATIŞ yüzeyi DEĞİL, oyuncunun KENDİ varlığının
    /// geri alınmasıdır; ekonomi korkuluğu #5 ("satış yüzeyi ledger'a girmez")
    /// bu yaprağı kapsamaz. Ayrım burada yazılı ki denetim söküp atmasın.
    private var openOrdersBridge: Int = 0
    func setOpenOrders(_ n: Int) {
        guard openOrdersBridge != n else { return }
        openOrdersBridge = n
        recompute()
    }

    func setUnreadNotices(_ n: Int) {
        guard unreadNoticesBridge != n else { return }
        unreadNoticesBridge = n
        recompute()
    }

    // TI-4 · Train nabzı: `GET /sk/train/home` › `nabiz` (bekleyen karne + açık sinyal).
    // Okuyucusu I4-K2 rozeti (defteri gözler; yeni UserDefaults anahtarı yok); bayrak/oturum yoksa 0, 60 sn'de bir.
    @Published private(set) var trainNabiz = 0
    private var trainNabizAni = Date.distantPast
    private func trainNabziniTazele() {
        guard Date().timeIntervalSince(trainNabizAni) > 60 else { return }
        trainNabizAni = Date()
        Task { @MainActor in
            let acik = FeatureGate.trainSurfaceEnabled && SKTrainServisi.istenebilir
            let n = acik ? ((try? await SKTrainServisi.ortak.home()).map { $0.nabiz.bekleyenKarne + $0.nabiz.acikSinyal } ?? 0) : 0
            if trainNabiz != n { trainNabiz = n }
        }
    }

    func count(_ key: PulseKey) -> Int { signals[key] ?? 0 }

    /// Kategori = Σ(cocuklar). ASLA elle atanmaz — yaprak-tek-giris kurali.
    func count(_ category: PulseCategory) -> Int {
        PulseKey.allCases
            .filter { $0.category == category }
            .reduce(0) { $0 + count($1) }
    }

    var total: Int { signals.values.reduce(0, +) }

    /// Kok sinyalin TURU — hamburger noktasi sayi degil renk tasir:
    /// ganimet (claim) haberden (notice) ustundur; hicbiri yoksa nil = karanlik.
    var rootKind: PulseMark.Kind? {
        let lit = signals.filter { $0.value > 0 }.keys
        if lit.contains(where: { $0.kind == .claim }) { return .claim }
        if !lit.isEmpty { return .notice }
        return nil
    }

    /// Yanan sinyaller icinde en oncelikli yaprak — toplama seridinin ve
    /// cekmece oto-acilisinin tek karari buradan okunur.
    var topPriorityKey: PulseKey? {
        signals.filter { $0.value > 0 }.keys.min(by: { $0.priority < $1.priority })
    }

    /// Activity'ye katlanan claim sayisi (DailyReturn + Quest + DailyChallenge)
    /// — ekonomi-guard #1: birden cok sinyal TEK sayi rozetine katlanir.
    ///
    /// ⚠ BU KÜME `count(.activityHub)` İLE AYNI DEĞİLDİR VE OLMAMALIDIR —
    /// iki AYRI soruyu cevaplıyorlar ve fark bilerektir (2026-09-08):
    ///
    ///   · `activityFoldCount`  → "Activity'ye GİDEREK ne toplayabilirim?"
    ///     Daily Challenge buraya GİRER çünkü `ActivityView`de kendi kartı
    ///     var (`DailyChallengeActivityCard`). Sekme rozetinin sözü budur:
    ///     noktaya basan oyuncu Activity'de aradığını BULUR.
    ///
    ///   · `count(.activityHub)` → "çekmecenin HANGİ akordiyonu rozet taşır?"
    ///     Daily Challenge oraya girmez; onun satırı Daily akordiyonunda.
    ///
    /// Bu fark yazılmadan duruyordu ve üç yüzey üç farklı sayı gösteriyordu.
    /// Sayıların farklı olması kusur DEĞİL; farkın SEBEPSİZ olması kusurdu —
    /// bir sonraki tur birini "yanlış" sanıp ötekine eşitlerdi ve nokta
    /// YANLIŞ KAPIYI göstermeye başlardı (aynı dosyanın `reforgeTrial` için
    /// bir kez düzelttiği kusur).
    var activityFoldCount: Int {
        count(.dailyReturn) + count(.questBoard) + count(.dailyChallenge)
    }

    // MARK: - Notice okuma durumu (yalniz .notice turu icin)

    /// Bakan ama katilmayan oyuncu KALICI kirmizi tasimasin (duvar kagidi =
    /// guven kaybi). Token event koduna + startsAt'ine baglidir: AYNI etkinlik
    /// bir daha yakmaz, YENI etkinlik (yeni kod) yeniden yakar.
    func markSeen(eventCode: String, startsAt: String) {
        let key = "pulse.seen.event.\(eventCode)"
        if UserDefaults.standard.string(forKey: key) != startsAt {
            UserDefaults.standard.set(startsAt, forKey: key)
            recompute()
        }
    }

    private func isSeen(eventCode: String, startsAt: String?) -> Bool {
        UserDefaults.standard.string(forKey: "pulse.seen.event.\(eventCode)") == (startsAt ?? "")
    }

    // MARK: - Turetme

    /// Server-authoritative alanlardan saf turetme. available:false olan
    /// kaynak SIFIR iz birakir (cift karanlik aynen korunur).
    private func recompute() {
        var next: [PulseKey: Int] = [:]

        // Açık emir — oyuncunun KİLİTLİ varlığı. Prod: 91/91 emirde
        // `expiresAt` YOK, yani kendiliğinden sönmez; görünmezse kayıptır.
        if openOrdersBridge > 0 { next[.openOrders] = openOrdersBridge }

        // Daily Return — bugun claim-hazir VE sunucu kabul edecek (KARAR 53 d:
        // reddedilecek toplama nabız da çağırmaz).
        if let home = DailyReturnViewModel.shared.home, home.available,
           home.today?.toplanabilir == true {
            next[.dailyReturn] = 1
        }

        // Quest board — completed && !claimed (QuestStripView glow kosulunun
        // birebir aynisi; DTO'da ayri claimable alani yok).
        if let quests = QuestHomeViewModel.shared.home, quests.available, !quests.baglamaGerekli {
            let ready = (quests.quests ?? []).filter { $0.completed && !$0.claimed }.count
            if ready > 0 { next[.questBoard] = ready }
        }

        // Highway Pass — server `claimable` tier sayisi.
        if let season = HighwayPassViewModel.shared.home, season.available {
            let ready = (season.tiers ?? []).filter(\.toplanabilir).count
            if ready > 0 { next[.seasonTiers] = ready }
        }

        // Daily Challenge — hedef karsilandi && !claimed (server alanlari).
        if DailyChallengeViewModel.shared.pulseClaimable {
            next[.dailyChallenge] = 1
        }

        // Live Events — katilabilir etkinlik (kazanilmis degil → notice turu).
        // Seen-token filtresi: bakan ama katilmayan oyuncu kalici kirmizi
        // TASIMAZ (nokta duvar kagidina donerse sinyal olur, guven olmez).
        if let cal = LiveEventsViewModel.shared.calendar, cal.available {
            let joinable = (cal.now ?? []).filter {
                $0.status == "ACTIVE" && !$0.enrolled && !isSeen(eventCode: $0.code, startsAt: $0.startsAt)
            }
            singleJoinableEventCode = joinable.count == 1 ? joinable.first?.code : nil
            if !joinable.isEmpty { next[.liveEventJoin] = joinable.count }
        } else {
            singleJoinableEventCode = nil
        }

        // Reforge Trial — compile-flag arkasinda (karar The Reader'in).
        if Self.showTrialPulse, ReforgeTrialViewModel.shared.pulseReady {
            next[.reforgeTrial] = 1
        }

        // C-10 — okunmamis bildirim yapragi. Kaynak UserViewModel (singleton
        // degil) → setUnreadNotices koprusuyle buraya yazar; recompute yalniz
        // okur (yaprak-tek-giris korunur: kategori yine Σ(cocuklar)).
        if unreadNoticesBridge > 0 {
            next[.unreadNotices] = unreadNoticesBridge
        }

        guard next != signals else { return }
        signals = next
        persistTabBadge()
    }

    /// Dusuk frekans kopruler — MainTabView/HeaderView VM observe ETMEZ;
    /// yalniz bu anahtarlari okur. Redundant yazim guard'li.
    private func persistTabBadge() {
        let defaults = UserDefaults.standard
        let fold = activityFoldCount
        if defaults.integer(forKey: Self.activityBadgeKey) != fold {
            defaults.set(fold, forKey: Self.activityBadgeKey)
        }
        // SideMenu katmani: yalniz cekmecede yasayan kategoriler (Daily +
        // Try-Train) — dusuk frekansli kok okuyucular icin kopru.
        let menuFold = count(PulseCategory.daily) + count(PulseCategory.tryTrain)
        if defaults.integer(forKey: Self.menuBadgeKey) != menuFold {
            defaults.set(menuFold, forKey: Self.menuBadgeKey)
        }
        // Kok tur: 0 karanlik / 1 haber / 2 ganimet.
        let rootValue: Int
        switch rootKind {
        case .claim: rootValue = 2
        case .notice: rootValue = 1
        case nil: rootValue = 0
        }
        if defaults.integer(forKey: Self.rootKindKey) != rootValue {
            defaults.set(rootValue, forKey: Self.rootKindKey)
        }
    }
}
