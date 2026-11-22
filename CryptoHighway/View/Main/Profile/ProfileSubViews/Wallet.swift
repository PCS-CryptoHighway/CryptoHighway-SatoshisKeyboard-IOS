//
//  Wallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI
import Combine

struct Wallet: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @EnvironmentObject var authVM: AuthViewModel

    // Ryu Etkisi — cüzdan hero'su kuşanılan doktrinde nefes alır; yoksa cyan.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var walletAccent: Color { IdentitySet(rawValue: identityLineRaw)?.accent ?? Color.brandCyan }
    // Ryu-bond — hazine presence: cüzdan girişinde tek-atış ışık blooması,
    // sonra dinlenme seviyesine oturur (repeatForever YOK, GPU-only).
    @State private var treasureBloom: CGFloat = 0

    // Dalga 8 — servet kilometre taşı reveal (PnLCelebration subtle-DNA):
    // yalnız all-time-high yukarı eşik geçişinde, merkezi/non-blocking/~1.4s.
    // Baseline ilk açılışta sessizce set → mevcut zengin oyuncu retro-spam almaz.
    @AppStorage("wallet.lastMilestone") private var lastMilestone: Double = -1
    private let walletMilestones: [Double] = [10_000, 100_000, 1_000_000, 10_000_000, 100_000_000]
    // K4 tekrar kapısı — hero dipnotu tık = iki-para primer'ı.
    @State private var showCurrencyPrimer = false

    @State private var milestoneValue: Double? = nil
    @State private var mFlash: Double = 0
    @State private var mScale: CGFloat = 0.5
    @State private var mOpacity: Double = 0
    @State private var mDismissWork: DispatchWorkItem? = nil

    private func checkWalletMilestone(_ balance: Double) {
        let highest = walletMilestones.last(where: { balance >= $0 }) ?? 0
        if lastMilestone < 0 {
            lastMilestone = highest // baseline — sessiz
            return
        }
        guard highest > lastMilestone else { return }
        lastMilestone = highest
        presentMilestone(highest)
    }

    private func presentMilestone(_ value: Double) {
        // 10-kapı gate — başka bir sahne açıkken üstüne binme.
        guard CelebrationExclusion.quietForAutoPresent else { return }
        CelebrationExclusion.walletMilestoneActive = true
        milestoneValue = value
        mScale = 0.5; mOpacity = 0; mFlash = 0
        withAnimation(RDLMotion.honest(RDLMotion.tapIn)) { mFlash = 0.12 }
        withAnimation(RDLMotion.honest(RDLMotion.settle.delay(0.08))) { mFlash = 0 }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) { mScale = 1.0; mOpacity = 1 }
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.4).delay(0.9))) { mOpacity = 0 }
        SFXManager.shared.playEnhanced(.win, haptic: .light)
        let work = DispatchWorkItem { dismissMilestone() }
        mDismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: work)
    }

    private func dismissMilestone() {
        mDismissWork?.cancel(); mDismissWork = nil
        var t = Transaction(); t.disablesAnimations = true
        withTransaction(t) {
            milestoneValue = nil; mOpacity = 0; mScale = 0.5; mFlash = 0
        }
        CelebrationExclusion.walletMilestoneActive = false
    }

    @ViewBuilder
    private var milestoneReveal: some View {
        if let v = milestoneValue {
            ZStack {
                walletAccent.opacity(mFlash).ignoresSafeArea().blendMode(.softLight)
                VStack(spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("wallet.milestone.new"))
                        .foregroundStyle(walletAccent.opacity(0.75))
                        .rdlYazi(.bolum)
                    // GEREK-0084 · bakiye eşiği bir FACT'tir; "1M" değil tam.
                    // dalga-8: eşik P1X'tir (10K…100M) → sanal $ (÷100, h.34).
                    Text(P1XSymbol.dolar(Double(v), dil: AppLocale.paraDili))
                        .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                        .foregroundStyle(walletAccent)
                        .shadow(color: walletAccent.opacity(0.5), radius: 12)
                }
                .scaleEffect(mScale)
                .opacity(mOpacity)
            }
            .allowsHitTesting(false)
        }
    }
    /// Bağlamsal tutorial — ilk Wallet girişinde coachmark turu + ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @State private var showItems: Bool = false
    @State private var showRealizeSheet: Bool = false
    @State private var showBarbellInfo: Bool = false

    // Plan §60 (2026-04-27) — User direktifi: "barbell strategy modulu neden
    // yok / sana eksiltme silme yok dedim / barbell full proaktif çalışır
    // şekilde gerçekten işlevsel var olmak zorunda".
    // BarbellToggleCard işlevsel — backend `userVM.toggleBarbellStrategy()`
    // endpoint mevcut; LFA P1X kazançlarının %10'u otomatik CryptoMarket
    // sandbox sim'e ayrılır (gameplay-tied risk hedge).
    private let showExtraModules = true

    // Barbell durumunun tek türevi `UserWallet.isBarbellActive`
    // (Server `MemoryCore.strategyMode`); ham dize karşılaştırması burada
    // ikinci bir tanım olurdu (sk_barbell_kaynak_guard B2).
    private var isBarbellOn: Bool {
        userVM.wallet?.isBarbellActive == true
    }

    // MARK: - Computed Values

    private var totalBalance: Double {
        userVM.wallet?.totalBalanceDouble ?? 0
    }

    // ══ GÖSTERİM DEĞERLERİ — DECIMAL, DOUBLE DEĞİL ══════════════════════
    // 🔴 `karne/probe/wallet.png` (2026-09-13): üç kart yan yana duruyordu ve
    //    parçalar bütünü 0,30 AŞIYORDU. Sebep `Double` paylaştırmaydı; ayrıntı
    //    ve yapısal çözüm `UserWallet.marketPoolAllocationDecimal` künyesinde.
    //    Ekranda yan yana duran üç sayı TOPLANIR; toplanan sayılar Double'dan
    //    geçemez.
    private var toplamGosterim: Decimal {
        userVM.wallet?.totalBalanceDecimal ?? 0
    }

    /// ReaderSignals şeridi — bakiyenin KALANI (bkz. modeldeki yapısal not).
    private var sinyalGosterim: Decimal {
        userVM.wallet?.signalPoolAllocationDecimal ?? toplamGosterim
    }

    /// CryptoMarket şeridi — aşağı yuvarlanmış pay.
    private var pazarGosterim: Decimal {
        userVM.wallet?.marketPoolAllocationDecimal ?? 0
    }

    /// Total item quantity across all user items
    private var totalItemCount: Int {
        userVM.userItems.reduce(0) { $0 + $1.quantity }
    }

    // Görsel tur 2026-08 — yüzde biçimi tek locale kuralına bağlandı: TR
    // yüzeyde "%90", EN yüzeyde "90%". Barbell kartının localized "%10"
    // metniyle aynı ekranda ham EN "90%" biçimi çakışıyordu.
    private func percentLabel(_ value: Int) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .percent
        nf.maximumFractionDigits = 0
        nf.locale = LanguageManager.shared.locale
        return nf.string(from: NSNumber(value: Double(value) / 100.0)) ?? SKSayi.bps(Double(value) * 100, dil: AppLocale.paraDili, hane: 0...0)
    }

    // Görsel tur 2026-08 — "1596732" ham basımı tek ayraçsız sayıydı.
    // X340 (TF 2017 söz doğrulaması, kare `soz/tr/s25-cuzdan-kutular`): sabit
    // en_US biçimleyici TR'de «43,222 Eşya» basıyordu (Envanter «43.222», aynı
    // sayfada para «$97,94»). Adet tek rolden: `formattedQuantity(_, dil:)`.
    private var itemCountLabel: String {
        let n = formattedQuantity(totalItemCount, dil: AppLocale.paraDili)
        // "Items" Localizable'da mevcut ("Eşyalar") — interpolasyon localization'ı
        // atlıyordu, TR ekranda EN kelime sızdırıyordu.
        return AppLocale.plural("wallet.itemCount", n, totalItemCount)
    }

    /// User items sorted by quantity descending
    private var sortedItems: [UserItem] {
        userVM.userItems.sorted { $0.quantity > $1.quantity }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser görsel diliyle hizalandı: starfield
            // backdrop heroBalanceCard'ın arkasında. Mevcut içerik
            // (BarbellToggle, category cards, item card) korunur.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(280),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    // Header
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    // HUD title strip (LFALaser dilinde)
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "creditcard.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(walletAccent)
                        Text(AppLocale.t("wallet.eyebrow"))
                            .foregroundStyle(walletAccent)
                            .rdlYazi(.bolum)
                        Spacer()
                        // X60-550: ⓘ ekranın KENDİ başlık satırında (Store ·
                        // Inventory emsali). Önce ZStack'in sağ üstüne
                        // çiviliydi ve üst şeridin ›'sının ÜSTÜNE biniyordu.
                        CoachmarkReplayButton(screen: .wallet)
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(8))

                    // Hero Balance Card
                    heroBalanceCard
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(4))
                        .coachmarkAnchor("wallet.balance")

                    if showExtraModules {
                        // Barbell Strategy Toggle
                        BarbellToggleCard()
                            .padding(.horizontal, normalizeWidth(16))
                            .id("wallet.barbell")
                            .coachmarkAnchor("wallet.barbell")

                        // Category Cards
                        categoryCard(
                            title: "ActivityTerminal",
                            balance: toplamGosterim,
                            // i18n:[K] — ÜÇ KANONİK AD ve bir artı işareti;
                            // çevrilecek kelime yok (glossary_naming).
                            subtitle: "ReaderSignals + CryptoMarket + Item"
                        )
                        .padding(.horizontal, normalizeWidth(16))

                        categoryCard(
                            title: "ReaderSignals",
                            balance: sinyalGosterim,
                            // Etiket ŞERİTLE aynı kaynaktan (2026-09-10, ÇÜRÜK-1): elle "90"
                            // yazmak MARKET=%30 tablosunda 700'ün üstüne "90%" basardı.
                            subtitle: percentLabel(userVM.wallet?.signalPayYuzde ?? (isBarbellOn ? 90 : 100))
                        )
                        .padding(.horizontal, normalizeWidth(16))

                        // Crypto Card — tappable realize sheet
                        cryptoMarketCard
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    // Item Card
                    itemCategoryCard
                        .padding(.horizontal, normalizeWidth(16))

                    // ALT ŞERİT AÇIKLIĞI — 32pt pay yüzen sekme şeridini
                    // KARŞILAMIYORDU ve eşya kartı onun arkasında kesiliyordu
                    // (ölçüm: karne/probe/wallet.png, 2026-09-12). Ölçü tek
                    // yerde; kardeş okuma yüzeyleri aynı sabiti okuyor.
                    Spacer()
                        .frame(height: AltSeritAcikligi.pay)
                }
            }
            .onChange(of: coachmark.scrollToken) { _, _ in
                guard coachmark.activeScreen == .wallet,
                      let sid = coachmark.currentStep?.scrollID else { return }
                withAnimation(RDLMotion.honest(.easeInOut(duration: RDLMotion.settleSuresi))) {
                    proxy.scrollTo(sid, anchor: .center)
                }
            }
            }
        }
        // ⓘ replay — X60-550'den beri başlık şeridinde (yukarıda).
        // Dalga 8 — servet kilometre taşı merkezi reveal (üstte, non-blocking).
        .overlay { milestoneReveal }
        .onChange(of: totalBalance) { _, v in checkWalletMilestone(v) }
        .onDisappear { dismissMilestone() }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            userVM.getUserWallet(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
            if showExtraModules {
                positionsVM.refreshPositions(
                    targetStatus: "OPEN",
                    mode: nil,
                    forceRefresh: false
                )
            }
            if !disclaimerVM.showFirstLaunchModal { coachmark.startIfNeeded(.wallet) }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { coachmark.startIfNeeded(.wallet) }
        }
        // isBarbellOn is now a computed property — auto-updates when wallet changes
        .refreshable {
            userVM.getUserWallet(forceRefresh: true)
            if showExtraModules {
                positionsVM.refreshPositions(
                    targetStatus: "OPEN",
                    mode: nil,
                    forceRefresh: true
                )
            }
        }
        // Barbell alert handled by BarbellToggleCard component
        .sheet(isPresented: $showBarbellInfo) {
            barbellInfoSheet
        }
        .sheet(
            isPresented: $showRealizeSheet,
            onDismiss: {
                // İŞLEV — hüküm bandı state'i sheet kapanınca temizlenir;
                // yeniden açılışta bayat hata konuşmaz.
                positionsVM.closeAllPositionsError = nil
            }
        ) {
            cryptoMarketRealizeSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .pageTitle(AppLocale.t("page.wallet"))
    }

    // MARK: - Barbell Info Sheet

    private var barbellInfoSheet: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(20)) {

                // Header
                HStack {
                    Spacer()
                    VStack(spacing: normalizeHeight(8)) {
                        Image(systemName: "scalemass.fill")
                            .font(.system(size: normalize(40)))
                            .foregroundStyle(Color.brandCyan)

                        Text(AppLocale.t("wallet.barbellStrategy"))
                            .font(.inter(normalize(20), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                    Spacer()
                }
                .padding(.top, normalizeHeight(8))

                // What is it?
                infoSection(
                    icon: "questionmark.circle.fill",
                    title: AppLocale.t("wallet.barbell.what.title"),
                    body: AppLocale.t("wallet.barbell.what.body")
                )

                // How it works
                infoSection(
                    icon: "gearshape.2.fill",
                    title: AppLocale.t("wallet.barbell.how.title"),
                    body: AppLocale.t("wallet.barbell.how.body"),
                    iz: SKIzKodu("MJKS4MHN")
                )

                // Benefits
                infoSection(
                    icon: "graduationcap.fill",
                    title: AppLocale.t("wallet.barbell.benefits.title"),
                    body: AppLocale.t("wallet.barbell.benefits.body")
                )

                // Depth
                infoSection(
                    icon: "lightbulb.fill",
                    title: AppLocale.t("wallet.barbell.why.title"),
                    body: AppLocale.t("wallet.barbell.why.body")
                )

                // E-13 — Aşama-5 konum cümlesi: oyunun tezini bu ekrana
                // mühürler (kaynak: ana plan karşı-konumlama kararı).
                Text(AppLocale.t("wallet.barbell.positioning"))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.mantra)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(6))

                Spacer()
                    .frame(height: normalizeHeight(32))
            }
            .padding(.horizontal, normalizeWidth(20))
        }
        .background { DoctrineAtmosphere() }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        .skIzAltSahnesi("barbellBilgi")
    }

    /// `iz`: bölümün anlattığı kuralın KAYNAK İZİ kodu (başlığın yanında).
    private func infoSection(icon: String, title: String, body: String, iz: SKIzKodu? = nil) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: icon)
                    .font(.system(size: normalize(16)))
                    .foregroundStyle(Color.brandCyan)

                Text(title)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)

                if let iz {
                    Spacer(minLength: normalizeWidth(8))
                    iz
                }
            }

            Text(body)
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.75))
                .lineSpacing(4)
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlMetin.opacity(0.05))
        )
    }

    // MARK: - Hero Balance Card

    /// X416 — kahraman kartın kutusu: tasarım 240, kahramanın (32 pt bakiye) rol çapası `.largeTitle` ile büyür
    /// (AX1 sınırlı, `Font.sinirliOlcek`). L'de ölçek 1. Görünüm `dinamikTip`i okur → boy değişince yeniden hesaplanır.
    private var heroKartBoyu: CGFloat { Font.sinirliOlcek(normalizeHeight(240), .largeTitle) }

    private var heroBalanceCard: some View {
        ZStack(alignment: .bottom) {
            // Sci-fi deep-space gradient base
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(
                    LinearGradient(
                        colors: [
                            TemaYonetici.ortak.etkinTema == .pro ? Color.zeminBosluk.opacity(0.5) : Color.rdlDerinlik.opacity(0.5),
                            TemaYonetici.ortak.etkinTema == .pro ? Color.deepNavy.opacity(0.5) : Color.rdlKart.opacity(0.5),
                            TemaYonetici.ortak.etkinTema == .pro ? Color.zeminBosluk.opacity(0.5) : Color.rdlDerinlik.opacity(0.5)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Starfield overlay — gives the wallet hero deep-space depth
            StarfieldBackdrop(
                starCount: 40,
                height: heroKartBoyu,   // X416: kartla aynı boy (AX1'de kart uzar, yıldız alanı da)
                accent: Color.brandCyan
            )
            .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            .opacity(0.85)

            // Holo border with corner brackets — walletAccent (worn=nil → brandCyan, birebir nötr)
            RoundedRectangle(cornerRadius: normalize(16))
                .stroke(
                    LinearGradient(
                        colors: [
                            walletAccent.opacity(0.5),
                            Color.brandBlue.opacity(0.3),
                            walletAccent.opacity(0.2)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )

            // Central radial glow — focus on balance number
            Circle()
                .fill(Color.brandCyan.opacity(0.12))
                .frame(width: normalizeWidth(200), height: normalizeWidth(200))
                .blur(radius: 60)
                .offset(y: -normalizeHeight(30))
            // Ryu-bond hazine ışığı — girişte tek-atış bloom (treasureBloom);
            // dinlenmede hafif kalır. Kuşanılmamışsa walletAccent = brandCyan (nötr).
            Circle()
                .fill(walletAccent.opacity(0.16 * treasureBloom))
                .frame(width: normalizeWidth(230), height: normalizeWidth(230))
                .blur(radius: 72)
                .offset(y: -normalizeHeight(30))
                .blendMode(.plusLighter)
                .allowsHitTesting(false)

            VStack(spacing: normalizeHeight(8)) {
                // Brand glyph — LFA-aligned (was cat placeholder)
                ZStack {
                    Circle()
                        .stroke(walletAccent.opacity(0.35), lineWidth: 1.5)
                        .frame(width: normalize(80), height: normalize(80))

                    Image(systemName: "scope")
                        .font(.system(size: normalize(40), weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [walletAccent, Color.brandBlue],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .padding(.top, normalizeHeight(20))

                Spacer()

                // Wallet label
                Text(AppLocale.t("wallet.p1x"))
                    .font(.inter(normalize(10), weight: .black))
                    .foregroundStyle(Color.rdlSoluk)
                    .tracking(2)

                // Balance — primary display.
                // Ekranın EN BÜYÜK rakamı: P1X bakiyesi → sanal $ (÷100,
                // h.34 + KARAR 52). X⃒ glifi 2026-10-03'te kalktı.
                HStack(alignment: .firstTextBaseline, spacing: 0) {
                    Text(P1XSymbol.dolar(toplamGosterim, dil: AppLocale.paraDili))
                        .contentTransition(.numericText())
                }
                // X416 (TF 2017 son tarama 3 ✗5) · DERSLER (i) 39-delta: 32 pt büyük sayı kendi rolünün çapasıyla
                // (`.largeTitle`) büyür, gövdeyle (`.inter(` = `.body`) değil. L'de ölçek 1 → piksel aynı.
                .font(.interOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                .foregroundStyle(Color.rdlMetin)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                // X416: dikeyde SIKIŞMAZ (küçültme yalnız yatay sığmayan dev bakiyede); kart kutusu `heroKartBoyu` ile uzar.
                .fixedSize(horizontal: false, vertical: true)
                // Görsel tur 2026-08 — katrilyon ölçekli bakiye kartın iç
                // kenarlarına sıfır padding ile dayanıyordu; minimum yatay
                // nefes garantisi (minimumScaleFactor zaten mevcut).
                .padding(.horizontal, normalizeWidth(16))

                // 🔴 PK-compliance-11 — Apple 3.1.5(a): BAKİYE İŞARETSİZDİ.
                //
                // KUSUR NEYDİ: bu ekran oyunun EN BÜYÜK para rakamını basıyor
                // ve hiçbir simüle işareti taşımıyordu. `simulated_kapsam_guard`
                // onu "açık borç" listesinde ADIYLA sayıyordu (15 kalemden biri).
                //
                // ⚠ Alttaki "Asla satılmaz — oyunda kazanılır" satırı BU DEĞİL:
                //   o PARA ETİĞİ cümlesidir (P1X satılmaz). "Bu bakiye gerçek
                //   para değildir" demiyor. İkisi örtüşür ama aynı şey değildir;
                //   birini ötekinin yerine saymak, kapının kendisini yanıltmaktı.
                //
                // NİYE YENİ ANAHTAR YOK: ibare EN kalır — kanonik emsal
                // `SimulatedChartWatermark` ve onu izleyen CoinValue ·
                // TerminalValueCard · HistoryDetailView. Kapsül biçimi de
                // CoinValue'dan BİREBİR (yeniden tasarım DEĞİL, aynı reçete).
                Text(AppLocale.t("sim.badge"))
                    .rdlYazi(.rozet)   // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard`)
                    .foregroundStyle(Color.rdlSoluk)
                    .padding(.horizontal, normalizeWidth(4))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Capsule().fill(Color.rdlMetin.opacity(0.10)))
                    .padding(.top, normalizeHeight(6))
                    .skSatirSarar(dogalEn: true)

                // Compliance footnote — gameplay-only currency.
                // K4 tekrar kapısı: cüzdan hero'su paranın EN BÜYÜK göründüğü
                // yer — kural satırı artık dokunulur, tık = CurrencyPrimerSheet
                // (ScoreHeading kural satırıyla aynı reçete). EN-hardcoded
                // metin lock-step'e alındı.
                Button {
                    hapticFeedback()
                    showCurrencyPrimer = true
                } label: {
                    Text(LocalizedStringKey("currency.rule.wallet"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .contentShape(Rectangle())
                }
                .buttonStyle(LFAPressStyle())
                .accessibilityLabel(Text(LocalizedStringKey("currency.rule.title")))
                .padding(.bottom, normalizeHeight(16))
            }
        }
        // X416 (TF 2017 son tarama 3 ✗5): kart SABİT 240 pt'ti. AX1'de etiket · mühür · kural satırı büyüyünce yığın
        // 240'a sığmadı; sıkışan tek öğe `minimumScaleFactor(0.5)` taşıyan bakiye oldu → bakiye L'dekinden KÜÇÜK
        // (`son-tarama-bb93d7ef/en/w4-wallet-hero-L-vs-AX1-kirpma`). Kart kutusu kahramanının rol çapasıyla büyür
        // (`heroKartBoyu`; emsal X415 balon glif kutusu `Font.sinirliOlcek(20, .body)`): L'de ölçek 1 → aynı 240 (piksel
        // aynı), AX1'de kutu uzar, bakiye sıkışmaz (dikeyde `fixedSize`).
        .frame(height: heroKartBoyu)
        .sheet(isPresented: $showCurrencyPrimer) {
            CurrencyPrimerSheet()
        }
        .onAppear {
            // Hazine presence — girişte tek-atış: bloom yüksel → dinlen.
            treasureBloom = 0
            withAnimation(.easeOut(duration: 0.55)) { treasureBloom = 1 }
            withAnimation(RDLMotion.honest(.easeInOut(duration: 0.9).delay(0.55))) { treasureBloom = 0.4 }
        }
    }

    // Barbell Strategy Card — uses shared BarbellToggleCard

    // MARK: - Category Card

    private func categoryCard(
        title: String,
        balance: Decimal,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(walletAccent)
                    .frame(width: normalize(8), height: normalize(8))

                Text(title)
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))

                Text(subtitle)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.brandCyan.opacity(0.6))
            }

            // Cüzdan bakiyesi P1X → sanal $ (÷100, h.34).
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(P1XSymbol.dolar(balance, dil: AppLocale.paraDili))
                    .font(.system(size: normalize(24), weight: .bold, design: .monospaced))
                    .contentTransition(.numericText())
            }
            .foregroundStyle(Color.rdlMetin)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlMetin.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - Item Category Card

    private var itemCategoryCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(spacing: normalizeWidth(6)) {
                    Circle()
                        .fill(walletAccent)
                        .frame(width: normalize(8), height: normalize(8))

                    Text("Item")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                }

                // ZERO LAW (Doktrin 2. Kural) — koleksiyon sayacı ("0 Items")
                // bir para bakiyesi değildir; sıfırken kelime basar.
                // (Yanındaki USD/GOLD/P1X bakiyeleri PARA yüzeyi — dokunulmaz.)
                Text(totalItemCount > 0 ? itemCountLabel : ZeroLaw.notYet)
                    .font(.system(size: normalize(totalItemCount > 0 ? 28 : 18),
                                  weight: .bold, design: .monospaced))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(Color.rdlMetin)
                    .contentTransition(.numericText())
                    .accessibilityLabel(ZeroLaw.countVoice(totalItemCount, label: AppLocale.t("a11y.noun.items")))
            }
            .padding(.bottom, normalizeHeight(12))

            // Expandable Items Section
            Button {
                hapticFeedback()
                withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                    showItems.toggle()
                }
            } label: {
                HStack {
                    Text(AppLocale.t("wallet.yourItems"))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)

                    Spacer()

                    // Görsel tur 2026-08 — String ternary Text(String) init'ine
                    // düşüyordu (verbatim): TR ekranda "Show"/"Hide" EN kalıyordu.
                    Text(showItems
                         ? AppLocale.t("Hide")
                         : AppLocale.t("Show"))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.brandCyan)
                }
                .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
            }
            // 🔴 BASIŞ EKSİKTİ (2026-09-15 · hüküm 21.234) — açaç satırı
            //    dokunulabilir ama basıldığını söylemiyordu.
            .buttonStyle(ScaleButtonStyle())

            if showItems {
                VStack(spacing: normalizeHeight(12)) {
                    if sortedItems.isEmpty {
                        // E-03 (2026-08-13) — anahtarlandı + İLERLETEN BUTON
                        // eklendi. Blok "drop kazan" diyordu ama gidecek yeri
                        // söylemiyordu: boş durum şablonunun üçüncü parçası
                        // (yönlendiren aksiyon) eksikti. Buton kapsülü
                        // Inventory altın standardıyla aynı dilde, yalnız
                        // bölüm-içi olduğu için daha küçük ölçekte.
                        VStack(spacing: normalizeHeight(8)) {
                            Text(AppLocale.t("empty.wallet.items.title"))
                                .font(.inter(normalize(13), weight: .semibold))
                                .foregroundStyle(Color.rdlSoluk)
                            Text(AppLocale.t("empty.wallet.items.body"))
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .multilineTextAlignment(.center)
                            // B · KÖPRÜ — boş durum CTA'sı.
                            Button {
                                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                router.pushLFA()
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "scope")
                                    Text(AppLocale.t("empty.cta.openLFA"))
                                        .skTekSatir()
                                }
                                .font(.inter(normalize(11), weight: .black))
                                .foregroundStyle(Color.rdlVurguUstu)
                                .padding(.horizontal, normalizeWidth(12))
                                .padding(.vertical, normalizeHeight(8))
                                .background(Capsule().fill(Color.brandCyan))
                            }
                            .buttonStyle(LFAPressStyle())
                            .padding(.top, normalizeHeight(2))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(12))
                    } else {
                        ForEach(sortedItems) { item in
                            walletItemRow(
                                imageUrl: item.imageUrl,
                                name: item.name,
                                quantity: item.quantity,
                                itemCode: item.itemCode
                            )
                        }
                    }
                }
                .padding(.top, normalizeHeight(12))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlMetin.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - CryptoMarket Card (Tappable)

    private var cryptoMarketCard: some View {
        let pnl = realTimeVM.unrealizedPnl
        // X358 tur 13 § 5: renk GÖSTERİLEN (cent'e yuvarlanmış) tutarın yönünden — küçük zarar «$0.00» olunca nötr
        // (eskiden ham `pnl >= 0` / `pnl == 0`: «$0.00» zarar kırmızısında). Metinle aynı kapı (`SKSanalDolar.yon`).
        let yon = SKSanalDolar.yon(NSDecimalNumber(decimal: pnl).doubleValue / P1XSymbol.p1xDolar)
        // X358 (denetim tur 10 delta 5 · X352 kapısı, Pro uPnL çubuğunun aynısı): Server toplamı gelmediyse «—» soluk;
        // eskiden bilinmeyen 0 «$0,00» basılıyordu. Gerçek 0 «$0,00» kalır.
        let bilinen = realTimeVM.unrealizedPnlBilinen
        // X381 · Onay 292 Kalem 1: Terminal uPnL çubuğuyla aynı rol → nötr ton `rdlSoluk` (eskiden `rdlMetin.opacity(0.5)`).
        let pnlColor: Color = !bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)
        let hasPositions = !positionsVM.openPositions.isEmpty

        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(walletAccent)
                    .frame(width: normalize(8), height: normalize(8))

                Text("CryptoMarket")
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))

                Text(percentLabel(userVM.wallet?.marketPayYuzde ?? (isBarbellOn ? 10 : 0)))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.brandCyan.opacity(0.6))

                Spacer()

                if hasPositions {
                    HStack(spacing: normalizeWidth(4)) {
                        Text(AppLocale.t("positions.openCount", positionsVM.openPositions.count))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)

                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(10), weight: .semibold))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                }
            }

            // CryptoMarket havuzu P1X → sanal $ (÷100, h.34).
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(P1XSymbol.dolar(pazarGosterim, dil: AppLocale.paraDili))
                    .font(.system(size: normalize(24), weight: .bold, design: .monospaced))
                    .contentTransition(.numericText())
            }
            .foregroundStyle(Color.rdlMetin)
            .lineLimit(1)
            .minimumScaleFactor(0.5)

            // uPNL mini bar if positions exist
            if hasPositions {
                // dalga-8 (h.34 + KARAR 52): uPNL P1X'tir → sanal $ (÷100).
                // Kâr "+$12.34", zarar "-$12.34" (eskiden eksi düşüyor, yalnız renk söylüyordu).
                let pnlString = !bilinen ? "—"
                    : (pnl > 0 ? P1XSymbol.isaretliDolar(NSDecimalNumber(decimal: pnl).doubleValue, dil: AppLocale.paraDili)
                               : P1XSymbol.dolar(pnl, dil: AppLocale.paraDili))

                HStack(spacing: normalizeWidth(6)) {
                    Text("uPNL")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(Color.rdlSolukIkincil)

                    Text(pnlString)
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(pnlColor)
                        .contentTransition(.numericText(countsDown: pnl < 0))
                        .animation(.easeInOut(duration: 0.3), value: pnl)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        // X165 K3: uPnL fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
                        .skPnlYasi(an: realTimeVM.unrealizedPnlAn)
                }
                .padding(.top, normalizeHeight(2))
            }

            // ── Apple 3.1.5(a) — SİMÜLE ÇERÇEVESİ (PK-compliance-11, 2026-08-22)
            //
            // KUSUR NEYDİ: Bu kart ROTA GÖVDESİNDE (pushWallet → Wallet.body)
            // bir TÜREV TİCARET yüzeyi basıyor — CryptoMarket havuz bakiyesi +
            // `uPNL` + "N open" — ve üstünde sanal-para beyanı YOKTU.
            //
            // NASIL GÖRÜNÜYORDU: Dosyada "Simulated" iki kez GEÇİYOR, ama
            // ikisi de gövdede DEĞİL: `barbell.positioning` ayrı bir
            // `.sheet`in içinde, `wallet.realizeAll.body.*` ise ancak karta
            // DOKUNUNCA açılan onay dialogunda. Karta hiç dokunmayan oyuncu
            // ikisini de görmez. Üstteki `heroBalanceCard`ın
            // `currency.rule.wallet` satırı ise P1X'in SATILMADIĞINI söyler —
            // bu bir para-politikası kuralı, "gerçek ticaret yok" beyanı değil.
            // Dosya-düzeyi grep bu yüzden yanılttı: anahtar VARDI, gövdede yoktu.
            //
            // NEDEN BU ÇÖZÜM: Mevcut `sim.notice.positions` anahtarı yeniden
            // kullanılıyor — katalog DEĞİŞMİYOR (EN+TR ikisi de dolu). Stil
            // TpSlSheet emsalidir (dmSans 10 + colorTextMutedDark2), böylece
            // beyan tüm ticaret yüzeylerinde AYNI sesle konuşur.
            //
            // ⚠ `hasPositions` KOŞULUNA BAĞLANMADI — bilerek. Pozisyonu
            // olmayan oyuncu da bu türev havuzun bakiyesini görüyor; beyanı
            // koşullu yapmak, "pozisyon yokken kaybolan uyarı" demekti.
            // `heroBalanceCard`a İKİNCİ bir hukuk satırı eklenmedi: P1X saf
            // oyun-içi paradır ve orada `currency.rule.wallet` yerini tutar.
            Text(AppLocale.t("sim.notice.positions"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .padding(.top, normalizeHeight(6))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlMetin.opacity(0.08), lineWidth: 1)
                )
        )
        .onTapGesture {
            if hasPositions {
                // A · SONUÇLU — para hareketi sayfası (Realize). His KOŞULUN
                // İÇİNDE: pozisyon yokken ses çalmak olmayan bir eylemi onaylar.
                SFXManager.shared.playEnhanced(.action, haptic: .medium)
                showRealizeSheet = true
            }
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    // MARK: - CryptoMarket Realize Sheet

    private var cryptoMarketRealizeSheet: some View {
        let pnl = realTimeVM.unrealizedPnl
        // X358 tur 13 § 5: renk GÖSTERİLEN (cent'e yuvarlanmış) tutarın yönünden — küçük zarar «$0.00» olunca nötr
        // (eskiden ham `pnl >= 0` / `pnl == 0`: «$0.00» zarar kırmızısında). Metinle aynı kapı (`SKSanalDolar.yon`).
        let yon = SKSanalDolar.yon(NSDecimalNumber(decimal: pnl).doubleValue / P1XSymbol.p1xDolar)
        // X358: kartla aynı kapı — Server toplamı gelmediyse «—» soluk (Pro realize sayfasının kalıbı).
        let bilinen = realTimeVM.unrealizedPnlBilinen
        // X381 · Onay 292 Kalem 1: Terminal uPnL çubuğuyla aynı rol → nötr ton `rdlSoluk` (eskiden `rdlMetin.opacity(0.5)`).
        let pnlColor: Color = !bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)
        // dalga-8 (h.34 + KARAR 52): realize edilecek PnL P1X'tir → sanal $ (÷100).
        // Kâr "+$12.34", zarar "-$12.34" (eskiden eksi düşüyor, yalnız renk söylüyordu).
        let pnlString = !bilinen ? "—"
            : (pnl > 0 ? P1XSymbol.isaretliDolar(NSDecimalNumber(decimal: pnl).doubleValue, dil: AppLocale.paraDili)
                       : P1XSymbol.dolar(pnl, dil: AppLocale.paraDili))
        let count = positionsVM.openPositions.count

        return VStack(spacing: normalizeHeight(20)) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: normalize(60)))
                .foregroundStyle(pnlColor)
                .padding(.top, normalizeHeight(8))

            Text(AppLocale.t("wallet.realizeAll"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            VStack(spacing: normalizeHeight(12)) {
                HStack {
                    Text(AppLocale.t("wallet.openPositions"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    Text("\(count)")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }

                Divider().background(Color.rdlMetin.opacity(0.1))

                HStack {
                    Text(AppLocale.t("wallet.cmBalance"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    // havuz bakiyesi P1X → sanal $ (÷100, h.34; P1XSymbol.dolar).
                    // X337: şeritle AYNI kaynak (`pazarGosterim`, tam cent) — Double pay yarım centi yukarı basıyordu.
                    Text(P1XSymbol.dolar(pazarGosterim, dil: AppLocale.paraDili))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Divider().background(Color.rdlMetin.opacity(0.1))

                HStack {
                    Text(AppLocale.t("wallet.unrealizedPnl"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    Spacer()
                    Text(pnlString)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(pnlColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        // X165 K3: uPnL fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
                        .skPnlYasi(an: realTimeVM.unrealizedPnlAn, hiza: .trailing)
                }
            }
            .padding(normalizeWidth(16))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
            //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
            //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
            //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
            // X60 (547 kuralı): kart köşesi tek kaynak `RDLOlcu.kartKosesi`, ölçeksiz.
            .cardStyle()
            .padding(.horizontal, normalizeWidth(24))

            // ÇOĞUL KURALI VERİDE (PK-dil-22) — bkz. Localizable.stringsdict.
            Text(AppLocale.plural("wallet.realizeAll.body", count))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            // İŞLEV — closeAllPositionsError bu yüzeyde SIFIR observer'dı: fail'de
            // buton sessizce geri aktifleşiyordu. CryptoView hüküm bandının ikizi;
            // "Nothing was closed" = server-authoritative gerçek. Tek atış haptic.
            if positionsVM.closeAllPositionsError != nil {
                VStack(spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("pro.closeAll.heldTitle"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlZararCH.opacity(0.85))
                    Text(AppLocale.t("pro.closeAll.heldBody"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlZararCH.opacity(0.85))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.rdlZararCH.opacity(0.08))
                        .stroke(Color.rdlZararCH.opacity(0.25), lineWidth: 0.5)
                )
                .padding(.horizontal, normalizeWidth(32))
                .onAppear { HapticManager.fire(.warning) }
            }

            CustomButton(
                title: positionsVM.isClosingAllPositions ? AppLocale.t("etiket.realizing") : AppLocale.t("wallet.realizeAll.confirm"),
                bgColor: pnlColor,
                textColor: Color.rdlMetin,
                cornerRadius: 12
            ) {
                let totalPnl = NSDecimalNumber(decimal: realTimeVM.unrealizedPnl).doubleValue
                let totalMargin = positionsVM.openPositions
                    .compactMap { Double($0.marginUsd) }
                    .reduce(0, +)
                let walletPct = totalMargin > 0 ? (totalPnl / totalMargin) * 100 : 0
                positionsVM.closeAllPositions {
                    showRealizeSheet = false
                    userVM.getUserWallet(forceRefresh: true)
                    positionsVM.refreshPositions(
                        targetStatus: "OPEN",
                        mode: nil,
                        forceRefresh: true
                    )
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: PnLClosePayload(
                            pnlUsd: totalPnl,
                            pnlPercent: walletPct,
                            symbol: "ALL",
                            side: "REALIZE"
                        )
                    )
                }
            }
            .disabled(positionsVM.isClosingAllPositions)
            .padding(.horizontal, normalizeWidth(32))

            Spacer()
        }
        .padding(.top, normalizeHeight(24))
    }

    // MARK: - Item Row

    private func walletItemRow(
        imageUrl: String,
        name: String,
        quantity: Int,
        itemCode: String? = nil
    ) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            // Bilinen item (master/GOLD/scroll) → yerel pixel-art SVG; aksi halde
            // mevcut CustomAsyncImage (initials fallback'i korunur, sıfır regresyon).
            // Tek kaynak: ItemIcon (yerel pixel-art → URL → item-default).
            ItemIcon(itemCode: itemCode, imageUrl: imageUrl, size: normalizeWidth(36))
                .clipShape(Circle())

            Text(name)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlMetin)

            Spacer()

            // ZERO LAW — tükenmiş item satırı "x0" basmaz.
            Text(quantity > 0 ? formattedQuantity(quantity, dil: AppLocale.paraDili) + "x" : ZeroLaw.notYet)
                .font(.inter(normalize(quantity > 0 ? 14 : 11), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
        }
    }

}

#Preview {
    Wallet()
        .environmentObject(UserViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
