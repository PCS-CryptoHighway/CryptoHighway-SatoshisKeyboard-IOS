//
//  SideMenuView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 7.01.2026.
//

import SwiftUI

// MARK: - Main Side Menu View
struct SideMenuView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @ObservedObject private var seasonVM = HighwayPassViewModel.shared
    @ObservedObject private var eventsVM = LiveEventsViewModel.shared
    @ObservedObject private var vipVM = VIPViewModel.shared
    @ObservedObject private var ordersVM = OrdersViewModel.shared
    // PULSE — satir isaretleri tek merkezden (dusuk frekans; kaynak VM'lerin
    // fetch sonuclarindan turetilir, yeni istek uretmez).
    @ObservedObject private var pulse = PulseLedger.shared
    /// 19.7 · Clash girişi sunucu bayrağına bağlı — bayrak yenilenince yeniden çizilsin.
    @ObservedObject private var remoteFlags = RemoteConfigManager.shared
    /// DM okunmamış rozeti — TEK KOPYA (liste ve rozet aynı gerçeği okur).
    @ObservedObject private var dmInbox = DmInboxViewModel.shared
    @Binding var isShowing: Bool
    @State private var dragOffset: CGFloat = 0
    // CHROME DALGA 2 — isDragging @State'ten ÇIKTI: drag'in her karesinde
    // bayrak yazımı re-render tetiklemesin (hot-path hijyeni). Referans kutu
    // mutasyonu render üretmez; okuma yalnız tap anında (handleAction).
    private final class DragFlag { var active = false }
    private let dragFlag = DragFlag()
    // CHROME DALGA 2 — "bıraktığın yerde açılır": kullanıcının son AÇIK
    // bıraktığı kategori. SİNYAL HAFIZAYI EZER (autoExpandCategory önce
    // bakılır); kapalı bırakıldıysa boş = hiçbiri açık doğmaz (NN/g kanıtı:
    // zorla açık ilk bölüm sayfa yapısını gizler).
    @AppStorage("sideMenu.lastSection") private var lastSection: String = ""
    // CHROME DALGA 2 — giriş koreografisi: kategoriler 35ms kademeyle iner
    // (tavan 6 → 210ms; panel kayması İÇİNDE biter — tek jest hissi).
    @State private var sectionsIn = false
    // Ryu Etkisi — açılış "hero-select" anı: doktrin aura'sı + kenar ışık
    // süzülmesi (tek atış her açılışta) + karakter selamı (oturumda bir kez).
    /// MİSAFİR HÂLİ — chrome'un TEK kalıcı işareti (PK-gorsel-24, 2026-09-08).
    ///
    /// 🔴 ÖLÇÜLDÜ: `isGuest`/`isAnonymous` ağaçta 11 dosyada okunuyordu ama
    /// HİÇBİRİ chrome değildi — ne `MainTabView`, ne `HeaderView`, ne bu
    /// çekmece. Oyuncu misafir olduğunu hiçbir yerde GÖRMÜYORDU; prod'da
    /// misafir→kalıcı dönüşüm 0/14 idi.
    ///
    /// Kaynak Firebase oturumudur (`isAnonymous`), backend satırı değil —
    /// `GuestSession`ın kendi notu: *"UI'nin okuyacağı tek gerçek."*
    @ObservedObject private var guestSession = GuestSession.shared
    @State private var headerAura: CGFloat = 0   // MLBB main-hero presence (avatar ardı bloom)
    @State private var edgeSweep: CGFloat = 0    // DI panel-open ışığı (kenar çizgisi süzülmesi)
    @MainActor private static var greetedThisSession = false

    // MARK: - Ryu Etkisi: kuşanılan doktrin kimliği side bar'ı boyar
    // MLBB menü açılışı = main hero'nu görürsün. Burada: menüyü açınca
    // hangi doktrindesin (BUSHIDŌ/TEMPEST/TETSU), hangi unvana yaklaştığın
    // header'da karşılar; o hattın aksanı tüm çekmeceye sızar. Kimlik
    // SAHİPLİKTEN türer (satın alınmaz) — en çok parçasına sahip olunan hat
    // baskındır; 5/5 tamamlanmışa öncelik.
    private var activeLine: IdentitySet? {
        let items = userVM.userItems
        if let completed = IdentitySet.allCases.first(where: { $0.isComplete(in: items) }) {
            return completed
        }
        let owned = Set(items.filter { $0.quantity > 0 }.map(\.itemCode))
        return IdentitySet.allCases
            .map { (line: $0, count: $0.codes.filter { owned.contains($0) }.count) }
            .filter { $0.count > 0 }
            .max { $0.count < $1.count }?
            .line
    }

    /// Side bar aksanı — kuşanılan hat rengi, yoksa nötr brand cyan.
    private var accent: Color { activeLine?.accent ?? Color.brandCyan }

    /// Kimlik durum satırı: tamamlanmış unvan / ilerleme / henüz yok.
    private var identityStatus: (text: String, isTitle: Bool, kanitli: Bool) {
        let items = userVM.userItems
        if let line = activeLine, line.isComplete(in: items) {
            // unvan (STILL HAND ...) — altın yalnız beşi de kazanılmışsa (tur 14)
            return (line.title, true, line.isProven(in: items))
        }
        if let line = activeLine {
            let owned = Set(items.filter { $0.quantity > 0 }.map(\.itemCode))
            let have = line.codes.filter { owned.contains($0) }.count
            return ("\(line.rawValue.buyukHarf(.kod)) · \(have)/\(line.codes.count)", false, false)
        }
        return ("UNSWORN INITIATE", false, false)
    }

    // Plan §16 — "Dönüştür, silme" prensibi.
    // Crypto (§16.2), Item-Terminal (§16.5), Fun-Games (v1.1+) launch'ta
    // tıklanmaz AMA kullanıcı modülleri GÖRÜR — locked state ("Coming
    // Soon" badge). Silme/gizleme yok. Showcase, plan'daki post-launch
    // dönüşüm yol haritasını user'a transparan iletmek için.
    // Bu modüller post-launch transformation hazır olduğunda isLocked=false
    // ile activate edilir.

    var body: some View {
        ZStack(alignment: .leading){
            // Background Dimming
            if isShowing {
                Color.rdlOrtu.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    // his:[YOK] — menü arka planına dokunup kapatma; kayma animasyonu geri bildirimdir.
                    .onTapGesture {
                        withAnimation(RDLMotion.honest(RDLMotion.panel)) {
                            isShowing = false
                        }
                    }
                    .zIndex(1)
            }

            // Menu Content
            if isShowing {
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {

                        // User Header Profile Section
                        headerSection

                        // M1-B4 · ÇEKMECENİN TEPESİNDEKİ KABUK ANAHTARI
                        // (plan §0.3 · h.46; Reader hükmü 1a, 2026-09-22).
                        // Çizim burada DEĞİL, `SKKabukAnahtari`de: SK
                        // çekmecesi de aynı bileşeni aynı yerde çağırır, yani
                        // "aynı rol, iki gramer" bir söz değil tek koddur.
                        // Bileşen yalnız rol token'ları okur — bu dosyaya
                        // yedinci bir ham hex girmez.
                        // Classic'in kendi zamanlaması (`handleAction` 0,18 sn) aynen;
                        // anahtar kapanış bitince çalışacak işi alır (SK #50).
                        SKKabukAnahtari(kapanis: { sonra in
                            closeMenu()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { sonra() }
                        })
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(12))

                        ScrollView(.vertical, showsIndicators: false) {
                            // 2026-05-02 — Kullanıcı direktifi: kategori
                            // tıklayınca alt itemler açılır (accordion).
                            // İsimler aynen korunur, minimalist görsel akış.
                            // Default: hepsi collapsed → tek bakışta tüm
                            // kategoriler görünür, kalabalık yok.
                            VStack(alignment: .leading, spacing: 0) {
                                // C-07 (2026-08-14) — TEK satırlık "Activity-Hub" akordiyonu
                                // SÖKÜLDÜ: bir satırı bir akordiyonun içine saklamak oyuncuya
                                // fazladan bir dokunuş + boş bir hiyerarşi satıyordu. Satır
                                // üst seviyeye indi; rozet AYNEN satırda (rollup zaten satırın
                                // kendisiydi). PulseCategory.activityHub LEDGER'da yaşamaya
                                // devam eder (tab rozeti katlaması ondan türetiliyor).
                                MenuRowButton(
                                    icon: "bolt.horizontal.circle", title: AppLocale.t("etiket.activity"),
                                    pulseCount: pulse.count(PulseCategory.activityHub), pulseKind: .claim
                                ) {
                                    handleAction { router.pushActivity() }
                                }

                                CollapsibleMenuSection(
                                    title: "Account-Management", accent: accent,
                                    pulseCount: pulse.count(PulseCategory.accountManagement),
                                    pulseKind: .notice,
                                    initiallyExpanded: initialSection == "Account-Management",
                                    onToggle: { open in lastSection = open ? "Account-Management" : "" },
                                    revealIndex: 1, revealOn: sectionsIn
                                ) {
                                    MenuRowButton(icon: "clock.arrow.circlepath", title: AppLocale.t("page.history")) {
                                        handleAction { router.pushHistoryView() }
                                    }
                                    MenuRowButton(icon: "archivebox", title: AppLocale.t("page.inventory")) {
                                        handleAction { router.pushInventory() }
                                    }
                                    MenuRowButton(icon: "trophy", title: AppLocale.t("menu.row.leaderboards")) {
                                        handleAction { router.pushLeaderBoard(context: .lfa) }
                                    }
                                    // 🔴 MARKET — 2026-09-14'te ölü yüzeyden
                                    // diriltildi. Ekran kodda 2026-08-14'ten
                                    // beri duruyordu ama HİÇBİR yol oraya
                                    // çıkmıyordu. Giriş kapısı BURASI: kodda
                                    // olup menüde olmayan ekran, oyuncu için
                                    // YOK demektir.
                                    MenuRowButton(icon: "chart.xyaxis.line",
                                                  title: AppLocale.t("menu.market")) {
                                        handleAction { router.pushMarket() }
                                    }
                                    // DÜNYA SOHBETİ (M2, 2026-08-27).
                                    // ⚠ Yüzey App Store 1.2 gereği rapor+engelle
                                    // İLE BİRLİKTE doğdu; ikisi de her mesajın
                                    // iki dokunuş ötesinde.
                                    MenuRowButton(icon: "bubble.left", title: AppLocale.t("page.chat")) {
                                        handleAction { router.pushWorldChat() }
                                    }
                                    // 🔴 DM GELEN KUTUSU (M2c, 2026-08-27).
                                    // DM bir tur önce indi ama sana YAZILDIĞINI
                                    // görmenin yolu YOKTU — tek giriş Profil →
                                    // Arkadaşlar → o kişiyi bulup açmaktı.
                                    // Rozet SUNUCUNUN saydığı okunmamış; uydurma
                                    // sayı basılmaz.
                                    MenuRowButton(icon: "envelope",
                                                  title: AppLocale.t("page.dm.inbox"),
                                                  pulseCount: dmInbox.toplamOkunmamis,
                                                  pulseKind: .notice) {
                                        handleAction { router.pushDmInbox() }
                                    }
                                    // 🔒 CLASH (M4f, 2026-08-27) — KAPI ARKASINDA.
                                    // Sunucu bayrağı (`CLASH_ENABLED`) kapalı
                                    // olduğu sürece giriş ÇİZİLMEZ: uçlar 404
                                    // döner ve oyuncu gidemeyeceği bir yere
                                    // davet edilirdi (`a5b1ad2` emsali).
                                    // ⚠ Rota SİLİNMEZ, gizlenir — bayrak açılınca
                                    // tek satır değişikliğiyle canlanır.
                                    if FeatureGate.clashSurfaceEnabled {
                                        MenuRowButton(icon: "square.on.square",
                                                      title: AppLocale.t("clash.lobby.title")) {
                                            handleAction { router.pushClashLobby() }
                                        }
                                    }
                                    // C-10 — okunmamis bildirim yapragi (notice: okununca soner).
                                    MenuRowButton(icon: "bell", title: AppLocale.t("chrome.notifications"),
                                                  pulseCount: pulse.count(.unreadNotices),
                                                  pulseKind: .notice) {
                                        handleAction { router.pushNotificationsScreen() }
                                    }
                                    MenuRowButton(icon: "creditcard", title: AppLocale.t("page.wallet")) {
                                        handleAction { router.pushWallet() }
                                    }
                                }

                                CollapsibleMenuSection(
                                    title: "Try-Train", accent: accent,
                                    // REFORGE_TRIAL blokeri 1/3: pulse parametreleri
                                    // gecilmiyordu — trial hakki dusen oyuncu akordiyon
                                    // kapaliyken sinyali HIC gormezdi (kirik vaat).
                                    //
                                    // ⚠ YORUM GUNCELLENDI (2026-08-12): son cumle
                                    // "showTrialPulse kapaliyken count=0 → gorsel fark
                                    // sifir" diyordu — BAYAT. `PulseLedger:150`
                                    // `showTrialPulse = true` ve prod flag'i
                                    // (`REFORGE_TRIAL_ENABLED`) da ACIK. Yani bu rozet
                                    // BUGUN yanabiliyor; "gorsel fark sifir" varsayimiyla
                                    // okunmamali. Varis rotasi da bu turda duzeltildi
                                    // (Activity → Pro; tadim karti Pro sekmesinde yasiyor).
                                    pulseCount: pulse.count(PulseCategory.tryTrain),
                                    pulseKind: .notice,
                                    initiallyExpanded: initialSection == "Try-Train",
                                    onToggle: { open in lastSection = open ? "Try-Train" : "" },
                                    revealIndex: 2, revealOn: sectionsIn
                                ) {
                                    MenuRowButton(icon: "scope", title: AppLocale.t("lfa.name")) {
                                        handleAction { router.pushLFA() }
                                    }
                                    MenuRowButton(icon: "wrench.and.screwdriver", title: AppLocale.t("lfa.equipment.name")) {
                                        handleAction { router.pushLFACoreSettings() }
                                    }
                                    MenuRowButton(icon: "rays", title: AppLocale.t("lfa.laser.name")) {
                                        handleAction { router.pushLFALaser() }
                                    }
                                    MenuRowButton(icon: "flame", title: AppLocale.t("lfa.hub.name")) {
                                        handleAction { router.pushStreakHub() }
                                    }
                                    // Community — Doctrine Orders (yalnız aktifken).
                                    if ordersVM.available {
                                        MenuRowButton(icon: "person.3.fill", title: AppLocale.t("page.orders")) {
                                            handleAction { router.pushOrderHub() }
                                        }
                                    }
                                }

                                CollapsibleMenuSection(
                                    title: "Trade-Reforge", accent: accent,
                                    initiallyExpanded: initialSection == "Trade-Reforge",
                                    onToggle: { open in lastSection = open ? "Trade-Reforge" : "" },
                                    revealIndex: 3, revealOn: sectionsIn
                                ) {
                                    MenuRowButton(icon: "hammer", title: AppLocale.t("menu.row.quantumReforge")) {
                                        handleAction { router.pushQuantumForge() }
                                    }
                                    MenuRowButton(icon: "bag", title: AppLocale.t("menu.row.itemTerminal")) {
                                        handleAction { router.navigateToTerminal(.item) }
                                    }
                                    // C-13 — Pro, Try-Train'den BURAYA taşındı: Pro bir
                                    // antrenman yüzeyi değil işlem/piyasa yüzeyi (Trade
                                    // ailesi). C-08 yaprak rozeti satırla birlikte taşındı;
                                    // .reforgeTrial kategorisi .tryTrain KALIR (tadım
                                    // sinyalinin rollup'ı orada — çelişki değil: satırın
                                    // rotası neredeyse rozet oraya işaret eder).
                                    MenuRowButton(icon: "chart.line.uptrend.xyaxis", title: AppLocale.t("page.pro"),
                                                  pulseCount: pulse.count(.reforgeTrial),
                                                  pulseKind: .notice) {
                                        handleAction {
                                            router.selectedBottomTab = .pro
                                            router.activeTab = .pro
                                        }
                                    }
                                }

                                CollapsibleMenuSection(
                                    title: "Fun-Games", accent: accent,
                                    initiallyExpanded: initialSection == "Fun-Games",
                                    onToggle: { open in lastSection = open ? "Fun-Games" : "" },
                                    revealIndex: 4, revealOn: sectionsIn
                                ) {
                                    // C-13 — üç ayrı kilitli satır TEK mühürlü satıra indi:
                                    // açılmamış üç dünyayı üç ayrı satırda saymak menüye
                                    // vaat kalabalığı satıyordu; tek satır "kazanılan
                                    // dünyalar" sözleşmesini taşır. Satır adları [K] olarak
                                    // toast gövdesinde yaşar; rotalar zaten yoktu.
                                    MenuRowButton(icon: "lock.square.stack", title: AppLocale.t("common.sealed"), isLocked: true, accent: accent) {}
                                }

                                CollapsibleMenuSection(
                                    title: "Daily", accent: accent,
                                    pulseCount: pulse.count(PulseCategory.daily),
                                    // Kategoride claim varsa altin konusur (claim > notice).
                                    pulseKind: (pulse.count(.dailyChallenge) + pulse.count(.seasonTiers)) > 0 ? .claim : .notice,
                                    initiallyExpanded: initialSection == "Daily",
                                    onToggle: { open in lastSection = open ? "Daily" : "" },
                                    revealIndex: 5, revealOn: sectionsIn
                                ) {
                                    // PULSE — sinyal aginin buldugu "gercek 8. kaynak":
                                    // hedef karsilandi && !claimed (server alanlari).
                                    MenuRowButton(
                                        icon: "target", title: AppLocale.t("page.dailyChallenge"),
                                        pulseCount: pulse.count(.dailyChallenge), pulseKind: .claim
                                    ) {
                                        handleAction { router.pushDailyChallenge() }
                                    }
                                    MenuRowButton(icon: "rosette", title: AppLocale.t("page.achievements")) {
                                        handleAction { router.pushAchievements() }
                                    }
                                    // FAZ-3 — Highway Pass; yalnız aktif sezon varsa görünür
                                    // (server available:false → satır yok, çift karanlık).
                                    if seasonVM.available {
                                        // PULSE — claim-hazir tier sayisi (server `claimable`).
                                        MenuRowButton(
                                            icon: "flag.checkered", title: AppLocale.t("page.highwayPass"),
                                            pulseCount: pulse.count(.seasonTiers), pulseKind: .claim
                                        ) {
                                            handleAction { router.pushHighwayPass() }
                                        }
                                    }
                                    // FAZ-4 — Live Events; yalnız aktif etkinlik varsa görünür.
                                    if eventsVM.available {
                                        // PULSE — katilabilir etkinlik (kazanilmamis → notice).
                                        MenuRowButton(
                                            icon: "calendar.badge.clock", title: AppLocale.t("page.liveEvents"),
                                            pulseCount: pulse.count(.liveEventJoin), pulseKind: .notice
                                        ) {
                                            handleAction { router.pushLiveEvents() }
                                        }
                                    }
                                }

                                CollapsibleMenuSection(
                                    title: "Marketplace", accent: accent,
                                    initiallyExpanded: initialSection == "Marketplace",
                                    onToggle: { open in lastSection = open ? "Marketplace" : "" },
                                    revealIndex: 6, revealOn: sectionsIn
                                ) {
                                    // FAZ-5 — VIP/Membership; yalnız VIP aktifken görünür.
                                    if vipVM.available {
                                        MenuRowButton(icon: "crown", title: AppLocale.t("menu.row.vip")) {
                                            handleAction { router.pushVipStatus() }
                                        }
                                    }
                                    MenuRowButton(icon: "hammer.circle", title: AppLocale.t("menu.row.goldAuction"), isLocked: true, accent: accent) {}
                                }

                                CollapsibleMenuSection(
                                    title: "Help", accent: accent,
                                    initiallyExpanded: initialSection == "Help",
                                    onToggle: { open in lastSection = open ? "Help" : "" },
                                    revealIndex: 7, revealOn: sectionsIn
                                ) {
                                    MenuRowButton(icon: "book", title: AppLocale.t("chrome.tutorials")) {
                                        handleAction { router.pushTutorials() }
                                    }
                                }
                            }
                            .padding(.top, normalizeHeight(12))
                        }
                        // Görsel tur 2026-08 — HELP ile alt bar arasındaki
                        // ölü lacivert alan: kimlik glifi (brand "scope",
                        // kuşanılan hat aksanında) ile hafif doku. Statik,
                        // dokunulmaz, veri yok; içerik uzayınca üstünden
                        // scroll eder (opacity 0.05 — okunurluğu bozmaz).
                        .overlay(alignment: .bottom) {
                            Image(systemName: "scope")
                                .font(.system(size: normalize(120), weight: .ultraLight))
                                .foregroundStyle(accent.opacity(0.05))
                                .padding(.bottom, normalizeHeight(16))
                                .allowsHitTesting(false)
                        }


                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .safeAreaInset(edge: .bottom, content: {
                        bottomActionButtons
                    })
                    .frame(width: normalizeWidth(314))
                    // 2026-05-02 — App'in geri kalanıyla görsel dil
                    // tutarlılığı: LFALaser bgDeep gradient (Activity, LFA
                    // Hub, Quantum Forge, Equipment slotları aynı palette).
                    // Sağ kenarda ince accent çizgisi sayfayı arkadaki
                    // overlay'den ayırır — minimalist depth cue.
                    .background(
                        LinearGradient(
                            colors: TemaYonetici.ortak.etkinTema == .pro ? [Color.deepNavy, Color.bgDeepEnd] : [Color.rdlDerinlik, Color.rdlZemin],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(alignment: .trailing) {
                        // Sağ kenar kimlik çizgisi — kuşanılan doktrinin rengi
                        // (nötr cyan yerine): çekmecenin sınırı bile "senin".
                        // Açılışta yukarıdan aşağı bir ışık süzülür (DI panel-open;
                        // tek atış, sin-bump ile görün→parla→sön). repeatForever YOK.
                        Rectangle()
                            .fill(accent.opacity(activeLine == nil ? 0.18 : 0.4))
                            .frame(width: activeLine == nil ? 0.5 : 1)
                            .overlay(alignment: .top) {
                                if activeLine != nil {
                                    GeometryReader { geo in
                                        let segH = geo.size.height * 0.26
                                        Rectangle()
                                            .fill(
                                                LinearGradient(
                                                    colors: [.clear, accent, .white.opacity(0.9), accent, .clear],
                                                    startPoint: .top, endPoint: .bottom
                                                )
                                            )
                                            .frame(width: 1.5, height: segH)
                                            .offset(y: edgeSweep * (geo.size.height + segH) - segH)
                                            .opacity(Double(sin(min(max(edgeSweep, 0), 1) * .pi)))
                                    }
                                    .frame(width: 1.5)
                                    .allowsHitTesting(false)
                                }
                            }
                            .ignoresSafeArea()
                    }
                    .offset(x: dragOffset)
                    // DALGA 2 — hot-path korkuluğu: parmak hareketi hiçbir
                    // miras animasyona takılmadan birebir izlenir; yaylanma
                    // yalnız bırakınca (aşağıdaki explicit withAnimation).
                    .animation(nil, value: dragOffset)
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                                if value.translation.width < 0 {
                                    dragOffset = value.translation.width
                                    if abs(dragOffset) > 5 {
                                        dragFlag.active = true
                                    }
                                }
                            }
                            .onEnded { value in
                                DispatchQueue.main.asyncAfter(
                                    deadline: .now() + 0.1
                                ) {
                                    dragFlag.active = false
                                }

                                if -dragOffset > 100 {
                                    isShowing = false
                                    dragOffset = 0
                                } else {
                                    withAnimation(RDLMotion.honest(.spring)) {
                                        dragOffset = 0
                                    }
                                }
                            }
                    )

                    Spacer()
                }
                .transition(.move(edge: .leading))
                .zIndex(2)
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { if isShowing { withAnimation(RDLMotion.honest(RDLMotion.panel)) { isShowing = false } } }
        .animation(
            .spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0),
            value: isShowing
        )
        .onChange(of: isShowing) { _, newValue in
            // Menü açılınca sezon + event durumunu tazele (satır gate'leri).
            if newValue {
                seasonVM.fetchIfStale()
                eventsVM.fetchIfStale()
                vipVM.fetchIfStale()
                ordersVM.fetchIfStale()
                // DM rozeti — çekmece açılınca tazelenir (60 sn pencere).
                DmInboxViewModel.shared.fetchIfStale()
                // PULSE — satir isaretleri icin kalan kaynaklari da tazele
                // (DailyReturn + Quest + DailyChallenge; hepsi 60s throttle'li,
                // refresh() DailyChallenge'i da kapsar).
                PulseLedger.shared.refresh()
                // ITEMS (2026-08-12, C-09): cekmecenin AKSAN RENGI ve KIMLIK
                // SATIRI `userVM.userItems`ten turuyor (`:50` activeLine,
                // `:67` identityStatus). Liste bayatken oyuncu yeni kazandigi
                // hattin rengini/unvanini cekmecede goremiyordu — kimlik
                // merdiveninin B0→B1 gecisi tam da burada okunur.
                userVM.getUserItems()
                // C-09k (2026-08-14) — OKUYUCU ARTIK VAR (C-10 defter yapragi:
                // Notifications satiri rozeti + Account-Management rollup) →
                // fetch mesrulasti. Asagidaki eski gerekce tarihce olarak kalir.
                userVM.getUnreadNotificationCount()
                // NOT — `getUnreadNotificationCount()` BILEREK EKLENMEDI.
                // Plan (C-09) onu da istiyor ama bu ekranda okunmamis-bildirim
                // sayisini GOSTEREN hicbir sey yok (grep: 0). Okuyucusu olmayan
                // bir fetch, her cekmece acilisinda bedava ag yuku demektir.
                // Once okuyucu (C-10: okunmamis bildirim defter yapragi olur),
                // sonra fetch — AYNI commit'te.
                openReveal()
            } else {
                // Kapanışta sıfırla → sonraki açılışta tekrar oynar.
                headerAura = 0
                edgeSweep = 0
                sectionsIn = false
            }
        }
        // M1-B4 · kare argümanı (DEBUG-only). Gerekçe ve gövde `SKKareProbu`da:
        // çekmece bir DOKUNUŞ ister, bu Mac'te simülatör sürücüsü kapalı.
        .skKareProbu(cekmece: $isShowing)
    }

    /// SİNYAL AĞI adım 4 — çekmece açılışında EN FAZLA BİR kategori açık
    /// doğar: en yüksek öncelikli KAZANILMIŞ (claim) sinyalin kategorisi.
    /// Notice asla oto-açmaz (haber kapı açtırmaz, ganimet açtırır). Menü alt
    /// ağacı `if isShowing` içinde — her açılışta yeniden tohumlanır, kalıcı
    /// durum ve canlı-ağaç animasyonu yok. Görülemeyen rozet bozuk bir
    /// vaattir; sinyal hafızayı ezer.
    private var autoExpandCategory: PulseCategory? {
        guard let key = pulse.topPriorityKey, key.kind == .claim else { return nil }
        return key.category
    }

    /// DALGA 2 — açılışta hangi kategori açık doğar: canlı claim sinyali
    /// HAFIZAYI EZER; sinyal yoksa son açık bırakılan kategori (lastSection).
    /// En fazla BİR kategori (iki kaynak tek değere katlanır).
    private var initialSection: String? {
        if let cat = autoExpandCategory { return Self.sectionTitle(for: cat) }
        return lastSection.isEmpty ? nil : lastSection
    }

    private static func sectionTitle(for cat: PulseCategory) -> String {
        switch cat {
        // C-07 — Activity-Hub akordiyonu söküldü; satır üst seviyede her an
        // görünür → auto-expand hedefi yok (boş dönmek "hiçbirini açma" demek).
        case .activityHub: return ""
        case .daily: return "Daily"
        case .tryTrain: return "Try-Train"
        case .accountManagement: return "Account-Management"
        }
    }


    /// Açılış "hero-select" seremonisi (tek atış): doktrin aura'sı avatar ardında
    /// açılıp söner, kenar kimlik çizgisinde yukarıdan aşağı bir ışık süzülür, ve
    /// kuşandığın doktrinin leitmotif'i seni karşılar (oturumda bir kez, spam yok).
    /// repeatForever YOK. Kuşanılmamışsa sessiz — sadece kimlik sahiplerine.
    private func openReveal() {
        headerAura = 0
        edgeSweep = 0
        // DALGA 2 — kademe: her kategori kendi staggerDelay'iyle iner
        // (menuReveal value-based animation; tek state, tek jest).
        sectionsIn = false
        DispatchQueue.main.async { sectionsIn = true }
        // 🔴 ŞERİT KATMANI TÖREN TAŞIMAZ (2026-09-15 · rdl_benimseme_guard)
        //    Süreler token adlarını alınca bu iki çağrı 0.85/0.80 ile
        //    `ceremony`ye (0.90) düştü ve nöbet kırmızı yandı. Yasası:
        //    *"Şerit %100 ekranda kalır; oradaki bir döngü KALICI bir pil
        //    vergisidir ve hiçbir ANa ait değildir."*
        //
        //    ⚠ VE NÖBET HAKLIYDI — SAYIDAN ÖTE: `ceremony` bir KUTLAMA
        //      ölçüsüdür (drop · set tamamlama · omegatsu). Bir menünün
        //      açılması kutlama değil VARIŞTIR. Token yalnız süre değil
        //      ANLAM taşır; 0.85'i "ceremony" diye adlandırmak sözlüğü
        //      yalancı yapardı. Doğru token `arrive` (0.45) ve yan etkisi
        //      de doğru yönde: kroma daha çabuk yerine oturuyor.
        withAnimation(RDLMotion.honest(RDLMotion.arrive)) { headerAura = 1 }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.08)) { edgeSweep = 1 }
        if let sting = activeLine?.sting, !Self.greetedThisSession {
            Self.greetedThisSession = true
            SFXManager.shared.playEnhanced(sting, haptic: .light)
        }
    }

    /// Menüyü kapatır ve varsa router işlemi yapar.
    ///
    /// CHROME DALGA 1 (build 232) — 300ms EL DEĞİŞİMİ GECİKMESİ SİLİNDİ:
    /// push artık ANINDA yapılır; çekmece kayarak kapanırken altındaki yeni
    /// ekran zaten açılıyordur. Dikişsizlik tam olarak budur — perde değil,
    /// perdenin çekilmesi. Eski toplam: 300ms (burada) + 450ms (koşulsuz
    /// perde) ≈ 750ms tap→içerik; yeni: anında (perde şartlı, grace 120ms
    /// içinde hazır sinyaliyle hiç açılmaz).
    func handleAction(extraAction: (() -> Void)? = nil) {
        hapticFeedback()
        guard !dragFlag.active else { return }
        closeMenu()
        extraAction?()
    }

    /// Sadece menüyü kapatır (Animasyonlu)
    private func closeMenu() {
        withAnimation(RDLMotion.honest(RDLMotion.panel)) {
            isShowing = false
        }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        let status = identityStatus
        return HStack(spacing: normalizeWidth(12)) {
            // Avatar — kuşanılan hattın aksanıyla çevrili ince halka
            // (MLBB: main hero'nun rank çerçevesi). Hat yoksa nötr.
            Avatar(
                imageName: authVM.user?.avatarUrl ?? "",
                frame: 40,
                showBadge: true
            )
            .background(
                // Doktrin aura'sı — açılışta avatar ardında bir kez açılıp söner
                // (MLBB: main hero portresinin aurası). Yalnız kimlik sahiplerine.
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.4 * Double(1 - headerAura)), .clear],
                            center: .center, startRadius: 0, endRadius: normalize(46)
                        )
                    )
                    .scaleEffect(0.5 + headerAura)
                    .opacity(activeLine == nil ? 0 : 1)
                    .allowsHitTesting(false)
            )
            .overlay(
                // DALGA 4 — çekmece avatar halkası nefesi (izinli 3 noktadan
                // biri; YALNIZ çekmece açıkken yaşar — menü ağacı `if
                // isShowing` içinde). Sürücü tek: AmbientBreath (20fps,
                // kapılar içinde); genlik ±%2 sınıfı opaklık — pil dostu.
                AmbientBreath(screenKey: "sideMenu.avatarRing") { breath in
                    Circle()
                        .strokeBorder(
                            accent.opacity(
                                (activeLine == nil ? 0.25 : 0.7) + (breath - 0.5) * 0.14
                            ),
                            lineWidth: 1.5
                        )
                        .frame(width: normalizeWidth(44), height: normalizeWidth(44))
                }
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(authVM.user?.username ?? "—")
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color(hex: "E6EEF0"))
                    .lineLimit(1)

                // MİSAFİR HÂLİ — kimlik satırının ÜSTÜNDE, çünkü söylediği
                // şey unvandan önce gelir: bu ilerleme henüz kimseye ait
                // değil, bu CİHAZA ait.
                //
                // ⚠ ROZET ALTIN DEĞİL, BİLEREK. brandGold KAZANILMIŞ olana
                // ayrılmıştır ([[feedback_protected_lfacard_pop]] komşusu
                // kural: kazanılmamış işaret altın taşıyamaz). Misafirlik bir
                // kazanım değil bir HÂLDİR — nötr krom taşır.
                //
                // ⚠ VE BASKI DİLİ YOK: geri sayım yok, sahte kıtlık yok,
                // "hemen bağla" emri yok. Söylenen tek şey OLGU — ilerlemenin
                // nerede yaşadığı. Yol zaten sağdaki chevron'da (Profil →
                // hesap bağlama); ikinci bir CTA baskı olurdu.
                if guestSession.isGuestSession {
                    BrandChip(
                        AppLocale.t("menu.identity.guest"),
                        accent: Color.colorTextMutedDark2
                    )
                    Text(AppLocale.t("menu.identity.guest.note"))
                        .font(.inter(normalize(9), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .lineLimit(2)
                }

                // Kimlik satırı: kazanılmış unvan brandGold kapsül;
                // ilerleme/henüz-yok mono eyebrow (hat aksanında).
                if status.isTitle {
                    BrandChip(status.text, accent: status.kanitli ? Color.brandGold : accent)
                } else {
                    Text(status.text)
                        .foregroundStyle(accent.opacity(activeLine == nil ? 0.5 : 0.85))
                        .rdlYazi(.satir)

                    // C-14 — hat yokken davet: iki kazanım yolu OLDUĞUNU
                    // isimlendirir (öğretmez, vaat etmez); hat kazanılınca düşer.
                    if activeLine == nil {
                        Text(AppLocale.t("menu.identity.tworoads"))
                            .font(.inter(normalize(9), weight: .medium))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
            }

            Spacer(minLength: 0)

            // Profile — aksanlı ince kapsül (token'lı; hardcoded hex gitti)
            Button {
                hapticFeedback()   // 12.0 · profile geçiş
                handleAction { router.pushProfile(context: .terminal) }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12), weight: .black))
                    .foregroundStyle(accent.opacity(0.9))
                    .frame(width: normalizeWidth(34), height: normalizeWidth(34))
                    .background(
                        Circle().fill(accent.opacity(0.12))
                            .overlay(Circle().strokeBorder(accent.opacity(0.3), lineWidth: 0.5))
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(4))
        .contentShape(Rectangle())
        .onTapGesture {
            // 12.0 · chevron ile AYNI varış; ikizi hisliyken satır sessiz kalamaz.
            hapticFeedback()
            handleAction { router.pushProfile(context: .terminal) }
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    private var bottomActionButtons: some View {
        HStack(spacing: 0) {
            LargeActionButton(
                icon: "comet",
                title: "Store",
                // C-12 — kimlik aksanı satın-alma CTA'sını SÜSLEYEMEZ
                // (E-05/InsufficientBalance ile aynı yasa): Store kapısı
                // kuşanmadan bağımsız nötr/çelik.
                iconColor: .brandTunes500,
                textColor: .brandTunes500,
                backgroundColor: .brand.opacity(0.1),
                paddingEdge: .leading
            ) {
                handleAction {
                    router.pushPurchase()
                }
            }

            Spacer()

            LargeActionButton(
                icon: "GearSix",
                title: AppLocale.t("common.settings"),
                iconColor: Color(hex: "B9C7C7"),
                textColor: Color(hex: "B9C7C7"),
                backgroundColor: Color(hex: "000304").opacity(0.26),
                paddingEdge: .trailing
            ) {
                // Settings Action
                handleAction {
                    router.pushSettings()
                }
            }
        }
    }
}

// MARK: - Reusable Components

/// MÜHÜR (Dalga 2, 2026-08-09) — çağrısız "flat varyant": akordiyonsuz düz
/// başlık. SİLİNMEZ (transform-don't-delete): akordiyon deneyi geri alınırsa
/// ya da tek-seviyeli bir menü yüzeyi doğarsa kanonik başlık budur. Korunan
/// şey render yolu değil BİLGİ.
struct MenuSectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.inter(normalize(11), weight: .medium))
            .foregroundStyle(Color(hex: "6D7E82"))
            .padding(.horizontal, normalizeWidth(16))
    }
}

/// 2026-05-02 — Side-Navigator collapsible kategori (accordion).
/// LFALaser görsel diliyle tutarlı: kapanıkken muted, açıkken cyan accent
/// title + chevron + sol-kenar 1pt accent çizgisi (visual hierarchy).
/// Default: collapsed. Minimalist = nefesli ve okunaklı, küçük değil.
struct CollapsibleMenuSection<Content: View>: View {
    let title: String
    /// Başlığın görünen hâliyle aynı sözlük anahtarı (W8/K3) — VoiceOver için.
    private var sesliBaslik: String {
        AppLocale.t(title.replacingOccurrences(of: "-", with: " ").buyukHarf(.kod))
    }
    /// Kuşanılan doktrin aksanı — açık kategori bu renkte yanar (Ryu etkisi).
    var accent: Color = .brandCyan
    /// SİNYAL AĞI adım 4 — rollup rozeti: kapalı akordiyonun İÇİNDEKİ yaprak
    /// sinyallerinin toplamı (Σ çocuklar; asla elle atanmaz). Yalnız
    /// KAPALIYKEN görünür — açılınca nokta çocuklara "iner" (MLBB takip hissi)
    /// ve aynı sayı asla iki kez basılmaz (rozet enflasyonunun mekanik sebebi).
    var pulseCount: Int = 0
    var pulseKind: PulseMark.Kind = .claim
    /// Çekmece açılışında bu kategori açık mı doğsun (sinyal hafızayı ezer —
    /// canlı claim'li kategori kapalı kapı ardında bırakılmaz). Menü alt
    /// ağacı `if isShowing` içinde yaşadığı için @State her açılışta yeniden
    /// tohumlanır — kalıcı durum yok, canlı ağaçta animasyon yok.
    var initiallyExpanded: Bool = false
    /// DALGA 2 — "bıraktığın yerde": kullanıcı eliyle açıp kapatınca üst
    /// katman lastSection'ı günceller. Varsayılan no-op (başka kullanımlar
    /// etkilenmez).
    var onToggle: (Bool) -> Void = { _ in }
    /// DALGA 2 — giriş kademesi: kategori, çekmece açılırken kendi
    /// staggerDelay'iyle iner (35ms × index, tavan 6 → 210ms; panel kayması
    /// içinde biter). revealOn=true sabitse (varsayılan) hiç oynamaz —
    /// başka kullanım yerleri etkilenmez. repeatForever YOK; tek atış.
    var revealIndex: Int = 0
    var revealOn: Bool = true
    @ViewBuilder let content: Content
    @State private var isExpanded: Bool

    init(
        title: String,
        accent: Color = .brandCyan,
        pulseCount: Int = 0,
        pulseKind: PulseMark.Kind = .claim,
        initiallyExpanded: Bool = false,
        onToggle: @escaping (Bool) -> Void = { _ in },
        revealIndex: Int = 0,
        revealOn: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.accent = accent
        self.pulseCount = pulseCount
        self.pulseKind = pulseKind
        self.initiallyExpanded = initiallyExpanded
        self.onToggle = onToggle
        self.revealIndex = revealIndex
        self.revealOn = revealOn
        self.content = content()
        _isExpanded = State(initialValue: initiallyExpanded)
    }

    private let mutedTitle = Color(hex: "6D7E82")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                hapticFeedback()
                // RDLMotion sözlüğü: gövde .reveal (0.22) — chrome, .state/.reveal
                // dışına çıkmaz (kalıcılık ile süre terstir).
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                    isExpanded.toggle()
                }
                onToggle(isExpanded)
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    // DALGA 2 — kapalıyken de 1pt aksan kılavuzu: kapalı kapı
                    // "ölü" değil, kimlik rengiyle işaretli (worn yoksa accent
                    // zaten nötr brandCyan). Statik — sıfır kare maliyeti.
                    if !isExpanded {
                        Rectangle()
                            .fill(accent.opacity(0.14))
                            .frame(width: 1, height: normalizeHeight(12))
                    }
                    // RDL mono eyebrow — kategori başlığı artık tipografik olarak
                    // net (Inter gri karışıklığı yerine uppercase tracking mono).
                    // W8 — başlık da satırlar gibi sözlükten geçer (K3): dönüşmüş
                    // uppercase hâli anahtardır; [K] adlar EN tabloda kendine eşit.
                    // ⚠ BURADAKİ `.uppercased()` BİR ANAHTAR ÜRETİR, bir görüntü
                    //   DEĞİL (yukarıdaki W8/K3 notu): dönüşmüş uppercase hâli
                    //   sözlük anahtarıdır. Yerele duyarlı yapmak anahtarı
                    //   bozar ve satır çevrilmez. DOKUNULMAZ.
                    Text(LocalizedStringKey(title.replacingOccurrences(of: "-", with: " ").buyukHarf(.kod)))
                        .rdlYazi(.bolum)
                        .foregroundStyle(isExpanded ? accent : mutedTitle)
                    Spacer()
                    // Rollup — mevcut PulseMark aynen (yeni görsel dil YOK);
                    // yalnız kapalıyken: açık kapıda duran rozet körlük üretir.
                    if pulseCount > 0, !isExpanded {
                        PulseMark(count: pulseCount, kind: pulseKind)
                            .padding(.trailing, normalizeWidth(2))
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(10), weight: .black))
                        .foregroundStyle(isExpanded ? accent : mutedTitle.opacity(0.7))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        // DALGA 3 sözleşmesi: durum glifi .state (0.14) ile
                        // döner — gövde .reveal'ından bağımsız, çıtır tepki.
                        .animation(RDLMotion.honest(RDLMotion.state), value: isExpanded)
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))
                .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            // Blok 132 — VoiceOver gördüğünü duyar: ham `title` ("Account-Management")
            // değil, başlığın sözlükten geçmiş hâli (yukarıdaki `Text` ile aynı anahtar).
            .accessibilityLabel(
                pulseCount > 0
                    ? AppLocale.t("menu.section.a11y.ready", sesliBaslik, pulseCount)
                    : sesliBaslik
            )

            if isExpanded {
                HStack(spacing: 0) {
                    // Ryu Etkisi — açık (seçili) kategorinin sol kılavuz çizgisi
                    // düz değil, tepeden inen worn-accent gradient: kimliğin
                    // (sağ kenar spine) açtığın kategorinin içine süzülür. Statik
                    // fill — animasyon/flash/glow YOK; yapısal nav rengine dokunmaz,
                    // yalnız dekoratif indent kılavuzu. Worn yoksa accent=brandCyan → nötr.
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [accent.opacity(0.5), accent.opacity(0.08)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .frame(width: 1)
                        .padding(.leading, normalizeWidth(16))

                    VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                        content
                    }
                    .padding(.leading, normalizeWidth(8))
                }
                .padding(.top, normalizeHeight(4))
                .padding(.bottom, normalizeHeight(16))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        // DALGA 2 — giriş kademesi (value-based; revealOn sabitse no-op).
        .opacity(revealOn ? 1 : 0)
        .offset(y: revealOn ? 0 : -normalizeHeight(4))
        .animation(
            RDLMotion.honest(RDLMotion.reveal)?.delay(RDLMotion.staggerDelay(revealIndex)),
            value: revealOn
        )
    }
}

struct MenuRowButton: View {
    /// SF Symbol adı — her satır anlamlı, tekil ikon (eski tekrarlı
    /// custom asset karmaşası gitti: side-wallet ×3 / flash-icon ×5).
    let icon: String
    let title: String
    var isLocked: Bool = false
    /// Kuşanılan doktrin aksanı — kilitli satır "ölü gri" değil, bu renkte
    /// ayrılmış-koltuk gibi durur (Ryu etkisi; CR locked-card kimliği).
    var accent: Color = .brandCyan
    /// PULSE — satir sonunda "toplanacak sey" isareti; 0 = isaret yok.
    /// Statik (ekonomi-guard: hareketli pulse yasak); rota = satirin kendisi
    /// (yeni gesture EKLENMEZ, mevcut Button action'i varistir).
    var pulseCount: Int = 0
    var pulseKind: PulseMark.Kind = .claim
    let action: () -> Void

    // CR "kilitli-kart ışıldaması" — satır göründüğünde (kategori açılınca)
    // aksan bir kez soldan sağa süzülür: kilitli ama VAAT gibi canlı. Tek
    // atış (onAppear + withAnimation), repeatForever YOK; yalnız kilitli satır.
    @State private var revealSweep: CGFloat = -1

    var body: some View {
        // ADIM-6 [13] — kilitli satır sessiz no-op değil: tap sebebini
        // söyler (tarihsiz, öğretmez; "Sealed" toast dili). Görsel aynen.
        Button(action: {
            if isLocked {
                HapticManager.fire(.warning)
                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: [
                        "title": AppLocale.t("menu.sealed.title"),
                        "message": AppLocale.t("menu.sealed.body"),
                        "icon": "lock.fill",
                        "color": "8AA0AA",
                    ]
                )
            } else {
                // TALEP-56 gözlem aleti — hangi satıra basıldı (ikon adı, kapalı sözlük).
                FunnelTelemetry.shared.navTap(kaynak: "menu", hedef: icon)
                action()
            }
        }) {
            HStack(spacing: normalizeWidth(12)) {
                Image(systemName: icon)
                    .font(.system(size: normalize(14), weight: .medium))
                    .foregroundStyle(isLocked ? accent.opacity(0.5) : Color.rdlSoluk)
                    .frame(width: normalizeWidth(22), alignment: .center)

                // ADIM-6 [12] — satır adı sözlükten geçer: kanonik adlar
                // ([K]: Pro, Orders, LFA…, EN tabloda kendine eşit) aynen,
                // betimleyici adlar TR sözlük çiftinden okunur (K3 hükmü).
                Text(LocalizedStringKey(title))
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin.opacity(isLocked ? 0.42 : 0.9))

                if isLocked {
                    // "SOON" korunur ama artık doktrin aksanında ayrılmış-koltuk
                    // çipi (brandTunes değil): kilitli slot senin renginde bekliyor.
                    Text("SEALED") // 'SOON' zımni vaatti — mühür bugünün gerçeği (hüküm 5)
                        .rdlYazi(.satir)
                        .foregroundStyle(accent.opacity(0.9))
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(6))
                        .brandChipBackground(accent: accent)
                }

                Spacer()

                // PULSE — trailing isaret; kilitli satirda gosterilmez.
                if pulseCount > 0, !isLocked {
                    PulseMark(count: pulseCount, kind: pulseKind)
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(20))
            .contentShape(Rectangle())
            .overlay {
                // Tek-atış varış parıltısı — yalnız kilitli satır, satır şekline kırpılı.
                if isLocked {
                    GeometryReader { geo in
                        let w = geo.size.width
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [.clear, accent.opacity(0.18), .clear],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .frame(width: w * 0.4)
                            .offset(x: revealSweep * w * 1.4)
                            .allowsHitTesting(false)
                    }
                    .clipped()
                    .allowsHitTesting(false)
                }
            }
        }
        // Plan §52 — Side-Navigator menu row tactile feedback. 9+ menu
        // entry tek tactile language; user "Side-Navigator açtım, tap'liyorum"
        // her seferinde aynı feel. iPhone Air 120fps GPU-only.
        .buttonStyle(LFAPressStyle())
        // ⚠ KENDİ HATAM YAKALANDI (2026-08-14): [13] "kilitli satır tap'te
        // sebep söyler" toast'ı eklendiğinde `.disabled(isLocked)` burada
        // kaldı — buton disabled'ken action HİÇ ateşlenmez, toast ÖLÜ doğdu.
        // disabled kalktı; kilit mantığı action içindeki dala taşınmış
        // durumda (görsel soluk hâl opacity'lerle aynen duruyor).
        // C-11 — a11y: ad sözlükten; kilitli satır durumunu SÖYLER.
        .accessibilityLabel(Text(LocalizedStringKey(title)))
        .accessibilityHint(isLocked ? Text(LocalizedStringKey("menu.row.a11y.sealed")) : Text(""))
        .onAppear {
            guard isLocked else { return }
            revealSweep = -1
            withAnimation(RDLMotion.honest(.easeInOut(duration: 0.9).delay(0.1))) { revealSweep = 1 }
        }
    }
}

struct LargeActionButton: View {
    let icon: String
    let title: String
    var iconColor: Color? = nil
    var textColor: Color? = nil
    var backgroundColor: Color? = nil
    var gradient: LinearGradient? = nil
    var isStroked: Bool = false
    var paddingEdge: Edge.Set
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isStroked {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .stroke(
                            gradient
                                ?? LinearGradient(
                                    colors: [.white],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                            lineWidth: 2
                        )
                        .frame(
                            width: normalizeWidth(136),
                            height: normalizeHeight(43)
                        )
                } else {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .foregroundStyle(
                            gradient != nil
                                ? AnyShapeStyle(gradient!)
                                : AnyShapeStyle(backgroundColor ?? Color.rdlCukur(1))
                        )
                        .frame(
                            width: normalizeWidth(136),
                            height: normalizeHeight(43)
                        )
                }

                HStack {
                    Image(icon)
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(
                            isStroked && gradient != nil
                                ? AnyShapeStyle(gradient!)
                                : AnyShapeStyle(iconColor ?? Color.rdlMetin)
                        )

                    // Görsel tur 2026-08 — çekmece EN-kanonik (ACCOUNT
                    // MANAGEMENT, HELP, Activity...); LocalizedStringKey
                    // "Settings"i TR'de "Ayarlar"a çevirip ekrandaki tek TR
                    // kelimeyi üretiyordu. İki çağrı da kanonik isim → verbatim.
                    Text(verbatim: title)
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(
                            isStroked && gradient != nil
                                ? AnyShapeStyle(gradient!)
                                : AnyShapeStyle(textColor ?? Color.rdlMetin)
                        )
                }
            }
        }
        // Plan §52 — Side-Navigator large action button tactile feedback.
        .buttonStyle(LFAPressStyle())
        .padding(paddingEdge, normalizeWidth(16))
    }
}

// MARK: - Preview
#Preview {
    @Previewable @State var isShowing: Bool = true
    SideMenuView(isShowing: $isShowing)
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(MainFlowRouter())
}
