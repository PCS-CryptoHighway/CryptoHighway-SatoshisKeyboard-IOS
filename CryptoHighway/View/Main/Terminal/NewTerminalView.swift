import SwiftUI
import Combine

struct NewTerminalView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    /// Bağlamsal tutorial — ilk Terminal girişinde coachmark turu.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @StateObject private var vm = NewTerminalViewModel()

    /// 🔥 Kitabın ısısı — gözlemcisiz okuma (bkz. `HeaterPhaseBridge`).
    /// `ChamberPhase.rawValue`: 0 idle · 1 active · 2 ultimate.
    @AppStorage(HeaterPhaseBridge.key) private var heaterFaz: Int = 0

    @State private var priceInfoSheet = false
    /// SK pili (M1-E · E-2, notu §2.3): COINS · OFFERS. OFFERS bugünkü Item
    /// sekmesi (oyuncu ilanları, eşleşme motoru); COINS coin eşyaları (h.31)
    /// + Kasa (KARAR 27 a) — `SKCoinsGovdesi` (E-3/COINS).
    @State private var skSekme: SKTerminalSekmesi = SKTerminalSekmesi.acilis
    @Environment(\.skKabukIcinde) private var skKabukIcinde
    /// ADIM-6 [4] — alım başarısından kervana köprü: sheet kapanınca
    /// storeSection'a programatik kaydırma (proxy sheet scope'unda yok;
    /// coachmark scrollToken deseniyle aynı köprü).
    @State private var pendingCaravanScroll = false
    /// Select Pair sunumu view-local @State'te — vm yayınına ek ikinci tetik;
    /// cihaz-donması teşhisi sırasında eklendi, sunumu ViewModel yaşam
    /// döngüsünden bağımsız garantiler.
    @State private var showSelectPairState = false
    /// ScrollView'in y-offset'i. 0 = en üstte. Aşağı kaydırılınca artar.
    /// Threshold geçilince numpad fade-out + frame collapse → IAP cards
    /// yukarı çekilir, terminale yer açılır. Scroll yukarı geri gelince
    /// numpad re-appear.
    @State private var scrollOffset: CGFloat = 0
    /// Trade-success sheet için işlem miktarı — reset'ten ÖNCE yakalanır.
    /// Trade tamamlanınca handlePairSelection→reset() numpadValue'yu senkron
    /// "0"lıyor; .sheet(item:) içeriği lazy kurulduğunda numpadValue zaten
    /// sıfırlanmış oluyordu (quantity=0 → count-up görünmez). Success anında
    /// buraya dondurulur, sheet bu değeri okur.
    @State private var lastTradeQuantity: Int = 0

    var body: some View {
        applySheetListeners(
            to: applyDataListeners(
                to: applyInteractionListeners(to: rootLayout)
            )
        )
        .onAppear {
            HapticManager.prepare()
            setupView()
            vm.startTimer()
            resolvePendingPairDeeplink()
            // Bağlamsal tutorial — ilk Terminal girişinde (disclaimer kapalıysa).
            // İ-10 — TAZE oyuncuda (henüz tek chain'i yok) tur auto-start
            // ETMEZ: ilk oturumun odağı LFA'dır; Terminal turu PULL olarak
            // duruyor (CoachmarkReplayButton) ve ilk chain'den sonra doğal
            // gelir. Sinyal yerel son-chain damgası (lfaLastChainTs).
            if !disclaimerVM.showFirstLaunchModal,
               UserDefaults.standard.double(forKey: "lfaLastChainTs") > 0 {
                coachmark.startIfNeeded(.terminal)
            }
        }
        // Terminal varsayılan tab ise disclaimer modal arkasında açılır;
        // modal kapanınca turu yeniden dene.
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing,
               UserDefaults.standard.double(forKey: "lfaLastChainTs") > 0 {
                coachmark.startIfNeeded(.terminal)
            }
        }
        // 2026-07-19 — Identity Lines / reveal deep-link'i: kod yazıldığı
        // anda (ya da pairs geç yüklenirse yüklenince) pair'i seç.
        .onChange(of: router.pendingPairItemCode) { _, _ in
            resolvePendingPairDeeplink()
        }
        .onChange(of: marketplaceVM.pairs.count) { _, _ in
            resolvePendingPairDeeplink()
        }
        .onDisappear {
            vm.stopTimer()
            vm.reset()
            marketplaceVM.marketQuote = nil
        }
        // K28 — UYANIŞ: açılış başına BİR kez (karanlık → kalp atışı → taban
        // mantra harf harf → perde kalkar). Dokunuş atlar; celebrationsOn
        // kapısı AwakeningHost'un içinde. Ekran girişinin TEK töreni (RDL 2).
        .overlay(AwakeningHost())
    }

    // MARK: - Layout

    private var rootLayout: some View {
        ZStack(alignment: .top) {
            // 🔥 THE HEATER — TERMINAL ARTIK KİTABI HİSSEDİYOR (2026-08-25).
            //
            // Vizyonun #18 kalemi yarım inmişti ve karnesi bunu yazıyordu:
            // *"Yalnız Pro'da — Terminal (NewTerminalView) ÇIPLAK."*
            // Oysa Terminal oyunun VARSAYILAN İNİŞ EKRANI: dünya tam da en
            // çok bakılan yerde ölüydü. Burada statik bir `DoctrineAtmosphere`
            // vardı; açık pozisyonun olup olmadığına, kârda mı zararda mı
            // olduğuna dair TEK BİR İŞARET yoktu.
            //
            // Artık `CryptoView` ile AYNI motor ve AYNI kural:
            //   pozisyon yok → .idle · açık ve zararda → .active · kârda → .ultimate
            // Kâra dönüşte (`active → ultimate`) `FocusChamberEnvironment`ın
            // kendi tek-atış flash'ı patlar — sayıyı okumadan RUN'ı hissedersin.
            //
            // ⚠ FAZ KÖPRÜDEN OKUNUYOR, VM'DEN DEĞİL: `positionsVM`/`realTimeVM`
            // bu sekme kökünde ENJEKTE DEĞİL ve bir kök'e yeni
            // `@EnvironmentObject` eklemek bu deponun kayıtlı donma sınıfıdır
            // (AttributeGraph). `@AppStorage` köprüsü deponun kanonik cevabı —
            // `identityAmbienceLine` ~30 yüzeyde aynı desenle okunuyor.
            //
            // ⚠ Ve kuşanmamış oyuncu için NO-OP: `FocusChamberEnvironment`
            // worn yoksa nötr zemin çiziyor, yani %92'lik kohort için görüntü
            // bugünküyle aynı kalır — merdiven yasası (B0 fakirleşmez).
            FocusChamberEnvironment(phase: ChamberPhase(rawValue: heaterFaz) ?? .idle)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Yeni Top-Navigator — minimalist tek satır (HeaderView
                // default compact=true). Activity sayfası dışında her yerde
                // bu kompakt format aktif.
                // X60 (Reader 11-08 "hatlar oturmuyor"): ⓘ bandın ÜSTÜNE bindirilince «DAY ONE»u örtüyordu.
                // ⓘ artık bandın kendi kardeşi (547 B1 `replay:`) — yer kaplar, merdiven kalan genişliği ölçer.
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "Unknown", replay: .terminal)

                // SİNYAL AĞI adım 6 — toplama şeridi: varsayılan iniş ekranı
                // Terminal, MLBB lobisi gibi davranır ("her girişin kapısı ilk
                // ekranda"). Boşken sıfır iz (kendi içinde dark-launch gate'li).
                PulseCollectStrip()

                // E-3/COINS — pil gövdeyi seçer, bu yüzden SEÇTİĞİ gövdenin ÜSTÜNDE
                // durur (E2-3 açığı: "çift kartı SK'de pilin altına inmeli"):
                // COINS'te eşya çifti kartı yok (coin satırları kendi canlı
                // fiyatını taşır), OFFERS'ta kart pilin altında.
                if skKabukIcinde {
                    skPilSatiri
                }
                if !skCoinsSecili {
                // 2026-05-04 — Sticky pair card (Pro/CryptoView ProCoinCard
                // pattern'i). ScrollView'ın DIŞINDA → kullanıcı sayfayı
                // kaydırsa da seçili item kart üstte kalır. Tap → pair
                // seçim sheet açılır.
                TerminalMerchantsCard(
                    pair: vm.selectedPair,
                    userItem: vm.isBuyMode ? vm.quoteUserItem : vm.baseUserItem,
                    adet: vm.isBuyMode ? vm.quoteAdedi : vm.baseAdedi,
                    isBuyMode: vm.isBuyMode,
                    action: {
                        showSelectPairState = true
                        HapticManager.fire(.tap)
                        // Self-heal: pair listesi boşsa (ilk fetch sessizce
                        // başarısız olmuş olabilir) sheet açılırken yeniden dene —
                        // kullanıcı boş "Select Pair" çıkmazında kalmasın.
                        if marketplaceVM.pairs.isEmpty, !marketplaceVM.isLoading {
                            marketplaceVM.getPairs()
                        }
                        vm.showSelectPairSheet = true
                    },
                    // Yüzey-14 (2026-08-15) — ölü pushCoinDetail rotası CANLANDI:
                    // fiyat bloğuna dokunmak pair'in detay/grafik ekranını açar
                    // (CoinDetailView pairId bağlamını onAppear'da kendisi besler).
                    onDetail: {
                        guard let pair = vm.selectedPair else { return }
                        HapticManager.fire(.tap)
                        router.pushCoinDetail(
                            symbol: pair.baseItemName,
                            pairId: pair.id,
                            itemId: pair.baseItemId
                        )
                    }
                )
                // 26.6 — kart büyüyerek detaya açılır (iOS 18 zoom; altında no-op).
                .zoomKaynagi(ZoomYeri.coin(vm.selectedPair?.baseItemName ?? ""))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .coachmarkAnchor("terminal.pair")
                }

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 0) {
                            // 1) Item swap (4 card) — selectedPair UI
                            if skCoinsSecili {
                                // COINS (h.31 · KARAR 27): coin eşyaları + Kasa.
                                SKCoinsGovdesi()
                                    .id("itemSection")
                            } else {
                            ItemSectionContent(
                                vm: vm,
                                priceInfoSheet: $priceInfoSheet
                            )
                            .id("itemSection")
                            // NOT: terminal.items + terminal.swap anchor'ları
                            // ItemSectionContent İÇİNDE (value/cash card) — container'a
                            // anchor koymak içtekini gölgeliyordu (swap fade-only bug'ı).

                            // 2) Numpad eski yerinde — kayar kaymaz fade-out.
                            // scrollOffset > 20pt: numpad opacity 0 + height 0,
                            // IAP cards yukarı çekilir.
                            TerminalActionPanel(
                                vm: vm,
                                onTradeSuccess: handleTradeSuccess
                            )
                            .id("actionPanel")
                            .padding(.top, normalizeHeight(8))
                            .opacity(numpadVisible ? 1.0 : 0.0)
                            .frame(height: numpadVisible ? nil : 0, alignment: .top)
                            .clipped()
                            .allowsHitTesting(numpadVisible)
                            .animation(
                                .spring(response: 0.28, dampingFraction: 0.82),
                                value: numpadVisible
                            )
                            .coachmarkAnchor("terminal.action")

                            // Kimlik hatları vitrini — açılış tab'ında ilk-bakış
                            // sergisi (Merchant listesinin hemen üstü).
                            IdentityLinesRail()
                                .padding(.top, normalizeHeight(12))

                            // 3) Store — IAP CTA + marketplace listesi
                            // VITRIN-1 — al-sat onarımı: tap delegasyonu
                            // kaldırıldı; TerminalCaravanView owner→delete /
                            // non-owner→BuyItemModal sheet'lerini kendi açar.
                            // SK (E-3/COINS): OFFERS'ta gömülü gövde yalnız OYUNCU
                            // ilanlarını taşır (Merchant Zone · arama · "+" ilan);
                            // sistemin teklif rayları + resmi raf CARAVAN ekranında
                            // (üstteki "Official store ›"). Classic aynen.
                            TerminalCaravanView(gomulu: true)
                            .id("storeSection")
                            .padding(.top, normalizeHeight(16))
                            .coachmarkAnchor("terminal.store")
                            }

                            // Apple 3.1.5(a) — sanal pazar işareti (Terminal yüzeyi).
                            Text(AppLocale.t("terminal.simNotice"))
                                .font(.inter(normalize(10), weight: .regular))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, normalizeWidth(24))
                                .padding(.top, normalizeHeight(16))

                            // Kuyruk boşluğu — 600'DEN İNDİRİLDİ (2026-08-12).
                            //
                            // Amaç yazılıydı ve meşru: içerik ekrandan kısaysa
                            // ScrollView hiç kaydırılamaz ve coachmark turunun
                            // programatik `scrollTo("storeSection")` çağrısı
                            // hiçbir şey yapamaz. AMA bu boşluk KOŞULSUZDU:
                            // pazar DOLUYKEN de en altta 600pt hiçlik vardı ve
                            // oyuncu son içeriğin ardından boşluğa kayıyordu.
                            //
                            // 160pt hem taşmayı hem tab bar payını (~90pt)
                            // garanti eder, 440pt boşluğu siler.
                            // İzlenecek: tur "storeSection"ı tam ortalayamazsa
                            // sayı yükseltilir — bu kozmetik bir ayardır.
                            Color.clear.frame(height: normalizeHeight(160))
                                .id("terminal.son")   // X60b: sayfa sonu (kare argümanı `-sk_terminal_son`)
                        }
                    }
                    .modifier(ScrollOffsetTracker(scrollOffset: $scrollOffset))
                    // Coachmark turu — her adımda hedef bölüme programatik kaydır
                    // (tur dim'i kullanıcı scroll'unu bloke ediyor; fold-altı hedefler görünür olsun).
                    .onChange(of: pendingCaravanScroll) { _, go in
                        guard go else { return }
                        pendingCaravanScroll = false
                        withAnimation(RDLMotion.honest(.easeInOut(duration: RDLMotion.settleSuresi))) {
                            proxy.scrollTo("storeSection", anchor: .top)
                        }
                    }
                    .onChange(of: coachmark.scrollToken) { _, _ in
                        guard coachmark.activeScreen == .terminal,
                              let sid = coachmark.currentStep?.scrollID else { return }
                        withAnimation(RDLMotion.honest(.easeInOut(duration: RDLMotion.settleSuresi))) {
                            proxy.scrollTo(sid, anchor: .center)
                        }
                    }
                    .onChange(of: router.terminalDeeplink) { _, dl in
                        guard dl != nil else { return }
                        withAnimation(
                            .spring(response: 0.45, dampingFraction: 0.78)
                        ) {
                            proxy.scrollTo("itemSection", anchor: .top)
                        }
                        router.terminalDeeplink = nil
                    }
                    .onChange(of: router.terminalToggleTradeModeCounter) { _, _ in
                        // 2026-05-02 — Terminal re-tap iki aşamalı:
                        //  1) En üstte değilse → en üste scroll
                        //  2) Zaten en üstteyse → BUY/SELL toggle
                        // scrollOffset 20pt threshold (numpadVisible eşiği ile
                        // aynı) — küçük scroll'lar (header bounce) toggle'ı
                        // kaçırmaz, anlamlı scroll geri çağrı yapar.
                        HapticManager.fire(.selectionChanged)
                        if scrollOffset > 20 {
                            withAnimation(
                                .spring(response: 0.45, dampingFraction: 0.78)
                            ) {
                                proxy.scrollTo("itemSection", anchor: .top)
                            }
                        } else {
                            withAnimation(
                                .spring(response: 0.32, dampingFraction: 0.78)
                            ) {
                                vm.isBuyMode.toggle()
                            }
                        }
                    }
                    .onAppear {
                        // 2026-05-03 — Initial sync: Main-Navigator Terminal
                        // tab tint'i mevcut moda göre renk alabilsin.
                        router.terminalIsBuyMode = vm.isBuyMode
                        #if DEBUG
                        // KARE ARGÜMANI `-sk_terminal_magaza` — oyuncu ilanları
                        // bölgesine kaydırır (dokunuşsuz kare). RELEASE'te yok.
                        if ProcessInfo.processInfo.arguments.contains("-sk_terminal_magaza") {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 4) { pendingCaravanScroll = true }
                        }
                        // X60b · KARE ARGÜMANI `-sk_terminal_son` — gerçek sayfa sonuna (yüzen çubuğun örttüğü yer ölçülsün).
                        if ProcessInfo.processInfo.arguments.contains("-sk_terminal_son") {
                            for an in [4.0, 7.0] {   // iki kez: iç içe kervan kaydırıcısı ölçüsünü geç bitirebilir
                                DispatchQueue.main.asyncAfter(deadline: .now() + an) { proxy.scrollTo("terminal.son", anchor: .bottom) }
                            }
                        }
                        #endif
                    }
                    .onChange(of: vm.isBuyMode) { _, new in
                        // BUY/SELL toggle her değişiminde Main-Navigator
                        // Terminal tab'ı tint güncellesin.
                        router.terminalIsBuyMode = new
                    }
                }
            }

            TerminalWalletPrefetch()

            // Doctrine Signature Strike — dolan trade kuşandığın doktrinin silahını
            // ekrana çizer (.doctrineStrike ile ateşlenir). Terminal'in ilk gerçek
            // ekran-seviyesi payoff'u. Full-screen, hit-test kapalı — mekaniğe temassız.
            LFASlashOverlay()
                .allowsHitTesting(false)
        }
        .toolbar(.hidden, for: .navigationBar)
        .pageTitle(AppLocale.t("page.terminal"))
    }

    /// scrollOffset 20pt'den fazla olunca numpad fade-out → IAP cards
    /// yukarı çekilir. Yukarı geri scroll edilirse numpad re-appear.
    // MARK: - SK pili (COINS · OFFERS) + Official store ›

    private var skPilSatiri: some View {
        HStack(spacing: normalize(8)) {
            SKTerminalPili(secim: $skSekme)
            Spacer(minLength: 0)
            Button {
                hapticFeedback()
                router.pushTerminalCaravan()
            } label: {
                HStack(spacing: normalize(4)) {
                    Text(AppLocale.t("sk.terminal.official.link", value: "Official store"))
                    Text(verbatim: "›")
                }
                .rdlYazi(.satirMetni)
                .skTekSatir()
                .foregroundStyle(Color.rdlVurgu)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocale.t("sk.terminal.official.link.a11y", value: "Open the official store"))
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(8))
    }

    /// COINS seçili mi (yalnız SK kabuğunda; Classic'te pil yok).
    private var skCoinsSecili: Bool { skKabukIcinde && skSekme == .coins }

    private var numpadVisible: Bool {
        // Tutorial turu sırasında action panel'e scroll edilince scrollOffset 20'yi
        // geçip numpad gizlenirdi (spotlight'lanan eleman kaybolurdu); tur boyunca görünür tut.
        scrollOffset < 20 || coachmark.activeScreen == .terminal
    }

    // MARK: - Modifier Helpers (TerminalItemView'den taşındı)

    private func applyInteractionListeners<V: View>(to view: V) -> some View {
        view
            .onChange(of: vm.numpadValue) { _, _ in requestMarketQuote() }
            .onChange(of: vm.isBuyMode) { _, _ in handleModeOrSnapshotChange() }
    }

    private func applyDataListeners<V: View>(to view: V) -> some View {
        view
            .onChange(of: marketplaceVM.pairSnapshot?.tradePairId) { _, _ in
                handleModeOrSnapshotChange()
            }
            .onChange(of: marketplaceVM.isBuyAnItemError) { _, val in
                handleError(val)
            }
            .onChange(of: marketplaceVM.isSellAnItemError) { _, val in
                handleError(val)
            }
            // Denetim fix (CRITICAL, build 207) — SELL = LIMIT = createOrder;
            // failure'da onSuccess çağrılmıyor + onError yoktu → isTrading SONSUZA
            // kilitleniyordu (spinner + tüm tap'ler yutulur). Kardeş listener
            // deseni: handleError isTrading'i resetler + hata sheet'ini sunar.
            .onChange(of: marketplaceVM.isCreateOrderError) { _, val in
                handleError(val)
            }
            // İŞLEV #2 — snapshot/quote hatası sessiz kalmaz: 5sn timer zaten
            // kendini onarır (retry motoru); burada yalnız kullanıcıya dürüstçe
            // söylenir ("kopukum, bağlanıyorum"). 30sn throttle — spam yok.
            .onChange(of: marketplaceVM.isGetPairSnapshotError) { _, msg in
                notifySignalLoss(msg)
            }
            .onChange(of: marketplaceVM.isGetMarketQuoteError) { _, msg in
                notifySignalLoss(msg)
            }
            .onChange(of: marketplaceVM.pairs) { _, pairs in
                // Dalga 7 fix — deep-link beklerken restore atlanır: iki
                // handlePairSelection yarışı bayat snapshot'ın seçili
                // pair'in üstüne yazmasına yol açıyordu.
                if !pairs.isEmpty, vm.selectedPair == nil,
                   router.pendingPairItemCode == nil {
                    if let restored = vm.restoreLastSelectedPair(
                        availablePairs: pairs
                    ) {
                        handlePairSelection(restored)
                    } else if let first = pairs.first {
                        // İlk açılış: kullanıcının kayıtlı pair'i yok →
                        // listenin ilk pair'ini otomatik seç ki numpad/snapshot
                        // hemen aktif olsun (maxValue 0 kalmasın).
                        handlePairSelection(first)
                    }
                }
                // PAZAR HAVASI (kök-neden) — sticky pair kartı DONUKTU: 5sn'lik
                // getPairs yenilemesi vm.selectedPair KOPYASINA hiç işlenmiyordu;
                // fiyat/24h çipi seçim anında ne ise öyle kalıyordu. Aynı id'li
                // güncel kaydı yerine koy. handlePairSelection ÇAĞRILMAZ —
                // numpad/seçim/snapshot resetlenmez, yalnız görünen veri tazelenir.
                if let sel = vm.selectedPair,
                   let updated = pairs.first(where: { $0.id == sel.id }),
                   updated != sel {
                    vm.selectedPair = updated
                }
            }
            .onChange(of: marketplaceVM.errorMessage) { _, msg in
                // getPairs hatası sessiz kalmasın: pair listesi boşken fetch
                // başarısız olursa kullanıcıya söyle (Select Pair "ölü" algısının
                // kök nedeni). Toast global host'ta render edilir (MainTabView).
                guard let msg, marketplaceVM.pairs.isEmpty else { return }
                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: [
                        "title": AppLocale.t("terminal.err.pairsLoad"),
                        "message": msg,
                        "icon": "exclamationmark.triangle.fill",
                        "color": Color.hataMercanHex,
                    ]
                )
            }
    }

    /// Terminal'in olası sheet'leri — TEK sunum kapısı (aşağıya bak).
    private enum TerminalSheetKind: String, Identifiable {
        case selectPair, tradeSuccess, tradeError, priceInfo
        var id: String { rawValue }
    }

    /// 5 ayrı Bool'u tek Identifiable item'a indirger. SwiftUI'de aynı düğüme
    /// zincirlenmiş çoklu .sheet(isPresented:) GERÇEK CİHAZDA sessizce sunum
    /// iptal edebiliyor (build 77 canlı repro: haptic çalışıyor, state true
    /// oluyor, sheet gelmiyor — simülatörde AYNI kod sorunsuz). Tek
    /// .sheet(item:) bu çakışma sınıfını yapısal olarak bitirir.
    private var activeTerminalSheet: Binding<TerminalSheetKind?> {
        Binding<TerminalSheetKind?>(
            get: {
                if showSelectPairState || vm.showSelectPairSheet { return .selectPair }
                if vm.showSuccessSheet { return .tradeSuccess }
                if vm.showErrorSheet { return .tradeError }
                if priceInfoSheet { return .priceInfo }
                return nil
            },
            set: { newValue in
                if newValue == nil {
                    showSelectPairState = false
                    vm.showSelectPairSheet = false
                    vm.showSuccessSheet = false
                    vm.showErrorSheet = false
                    priceInfoSheet = false
                }
            }
        )
    }

    private func applySheetListeners<V: View>(to view: V) -> some View {
        // Sunum tarihi: (1) 5'li isPresented zinciri — cihazda kırılgan;
        // (2) .background(EmptyView().sheet) ayrıştırması — iOS 26'da hiç
        // sunmadı (73'te revert); (3) 2026-07-15: tek .sheet(item:) — nihai.
        view
            .sheet(item: activeTerminalSheet) { kind in
                Group {
                switch kind {
                case .selectPair:
                    SelectPairSheet(isBuyMode: vm.isBuyMode) { pair in
                        showSelectPairState = false
                        handlePairSelection(pair)
                    }
                case .tradeSuccess:
                    // 2026-07-19 görsel sentez P7 — ekonomik kalbin ölü anı
                    // canlandı: jenerik success görseli yerine ALINAN item'ın
                    // pixel-art ikonu + miktar count-up. Dismiss/reset akışı
                    // statusSheet ile birebir aynı.
                    tradeSuccessSheet
                case .tradeError:
                    statusSheet(image: "error", text: vm.errorText)
                case .priceInfo:
                    let info = vm.calculatePriceInfo(
                        pairSnapShot: marketplaceVM.pairSnapshot,
                        marketQuote: marketplaceVM.marketQuote
                    )
                    PriceInfoSheet(
                        rate: info.rate,
                        priceImpact: info.impact,
                        minReceived: info.minReceived
                    ) {
                        priceInfoSheet = false
                    }
                }
                }
                // Dalga 7 (sentez P3) — sheet açıkken auto-present sahneleri
                // (founder peak / daily return / reveal) görünmez sunulup
                // tek-atım bayraklarını yakmasın; kapanınca retry akar.
                .onAppear { CelebrationExclusion.modalSheetActive = true }
                .onDisappear { CelebrationExclusion.modalSheetActive = false }
            }
            .fullScreenCover(isPresented: $vm.showPriceSheet) {
                priceSheetContent
                    .onAppear { CelebrationExclusion.modalSheetActive = true }
                    .onDisappear { CelebrationExclusion.modalSheetActive = false }
            }
    }

    // MARK: - Logic

    private func setupView() {
        // Wallet ve pairs bağımsız — paralel çağrı. Eski nested completion
        // pattern'i wallet endpoint'i yavaş/hata olursa pairs hiç fetch
        // edilmemesine, dolayısıyla numpad maxValue=0 donmasına yol açıyordu.
        userVM.getUserWallet(forceRefresh: true)
        marketplaceVM.getPairs()

        vm.onRefresh = {
            marketplaceVM.getPairs()
            if let pair = vm.selectedPair {
                marketplaceVM.getPairSnapshot(pairId: pair.id)
                requestMarketQuote()
            }
        }

        if let pair = vm.selectedPair {
            userVM.fetchSingleItemOkuma(itemId: pair.baseItemId)
                .receive(on: DispatchQueue.main)
                .sink { vm.baseUserItem = $0.esya; vm.baseOkundu = $0.okundu }
                .store(in: &vm.cancellables)

            // İKİZ NÖBET (2026-09-09) — bu koşul iki yerde yaşar (onAppear
            // yolu + pair seçimi). Ham `!= "USD"` mandalı P1X çiftinde
            // YANLIŞLIKLA geçiyordu; sonuç yalnızca `quoteItemId` null
            // olduğu için doğru çıkıyordu: doğru sonuç, yanlış sebep.
            if !P1XSymbol.isSoftCurrency(pair.quoteAsset),
                let quoteId = pair.quoteItemId
            {
                userVM.fetchSingleItemOkuma(itemId: quoteId)
                    .receive(on: DispatchQueue.main)
                    .sink { vm.quoteUserItem = $0.esya; vm.quoteOkundu = $0.okundu }
                    .store(in: &vm.cancellables)
            }
        }

        if !marketplaceVM.pairs.isEmpty, vm.selectedPair == nil {
            if let restored = vm.restoreLastSelectedPair(
                availablePairs: marketplaceVM.pairs
            ) {
                handlePairSelection(restored)
            } else if let first = marketplaceVM.pairs.first {
                handlePairSelection(first)
            }
        }
    }

    private func handleModeOrSnapshotChange() {
        vm.clampNumpad(
            snapshot: marketplaceVM.pairSnapshot,
            wallet: userVM.wallet
        )
        requestMarketQuote()
    }

    /// İŞLEV #2 — sinyal kaybı dürüstlüğü. Toast global host'ta render edilir
    /// (MainTabView); 30sn throttle 5sn refresh timer'ının hata döngüsünde
    /// toast yağmurunu engeller. Retry eklenmez — 5sn timer zaten dener.
    @State private var lastSignalToastAt: Date = .distantPast

    private func notifySignalLoss(_ msg: String?) {
        guard msg != nil, vm.selectedPair != nil else { return }
        guard Date().timeIntervalSince(lastSignalToastAt) > 30 else { return }
        lastSignalToastAt = Date()
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": AppLocale.t("terminal.err.stalled.title"),
                "message": AppLocale.t("terminal.err.stalled.body"),
                "icon": "antenna.radiowaves.left.and.right",
                "color": Color.statusRehberHex,
            ]
        )
    }

    private func handleError(_ msg: String?) {
        // Denetim fix (build 207) — nil geçişi (istek-başı error-state temizliği)
        // isTrading'i UÇUŞ ORTASINDA sıfırlayıp çift-submit penceresi açıyordu;
        // yalnız GERÇEK hatada resetle (başarı yolu isTrading'i VM'de kapatır).
        guard let msg else { return }
        vm.isTrading = false
        SFXManager.shared.playEnhanced(ActionSound.error)
        HapticManager.fire(.error)
        vm.errorText = msg
        vm.showErrorSheet = true
    }

    /// Identity Lines / reveal kartından gelen pair deep-link'ini çözer:
    /// baseItemCode eşleşen pair (GOLD quote tercihli) seçilir, istek
    /// temizlenir. Pairs henüz boşsa dokunmaz — onChange(pairs.count)
    /// yüklenince yeniden dener.
    private func resolvePendingPairDeeplink() {
        guard let code = router.pendingPairItemCode else { return }
        let candidates = marketplaceVM.pairs.filter { $0.baseItemCode == code }
        // Dalga 7 fix — pairs yüklü ama eşleşme yoksa isteği TÜKET:
        // bayat kod her pairs yenilemesinde yeniden denenip dakikalar
        // sonra kullanıcının elle seçtiği pair'i değiştirebiliyordu.
        if !marketplaceVM.pairs.isEmpty && candidates.isEmpty {
            router.pendingPairItemCode = nil
            return
        }
        guard !candidates.isEmpty else { return }
        let pair = candidates.first {
            ($0.quoteItemName ?? $0.quoteAsset).localizedCaseInsensitiveContains("GOLD")
        } ?? candidates[0]
        router.pendingPairItemCode = nil
        handlePairSelection(pair)
    }

    private func handlePairSelection(_ pair: PairData) {
        vm.handlePairSelection(pair)
        marketplaceVM.marketQuote = nil
        vm.cancellables.removeAll()

        marketplaceVM.getPairSnapshot(pairId: pair.id)

        userVM.fetchSingleItemOkuma(itemId: pair.baseItemId)
            .receive(on: DispatchQueue.main)
            .sink { vm.baseUserItem = $0.esya; vm.baseOkundu = $0.okundu }
            .store(in: &vm.cancellables)

        // İKİZİN İKİNCİSİ (2026-09-09) — yukarıdaki `handleOnAppear` yolunun
        // aynısı, tek farkı girintisi. İlk düzeltme turunda `replace_all`
        // buraya DEĞMEDİ: ikiz, kılığını girintiyle değiştirmişti.
        if !P1XSymbol.isSoftCurrency(pair.quoteAsset),
            let quoteId = pair.quoteItemId
        {
            userVM.fetchSingleItemOkuma(itemId: quoteId)
                .receive(on: DispatchQueue.main)
                .sink { vm.quoteUserItem = $0.esya; vm.quoteOkundu = $0.okundu }
                .store(in: &vm.cancellables)
        }
    }

    private func requestMarketQuote() {
        guard let pair = vm.selectedPair, let qty = Int(vm.numpadValue), qty > 0
        else {
            if (Int(vm.numpadValue) ?? 0) <= 0 {
                marketplaceVM.marketQuote = nil
            }
            return
        }

        marketplaceVM.getMarketQuote(
            tradePairId: pair.id,
            side: vm.isBuyMode ? "BUY" : "SELL",
            quantity: String(qty)
        )
    }

    private func handleTradeSuccess() {
        // Miktarı reset'ten ÖNCE dondur: handlePairSelection→reset()
        // numpadValue'yu "0"lıyor. Trade-success sheet bu dondurulmuş değeri
        // okur (aksi halde lazy present'te quantity=0 → count-up görünmez).
        lastTradeQuantity = Int(vm.numpadValue) ?? 0
        if let current = vm.selectedPair {
            handlePairSelection(current)
        }
        requestMarketQuote()
    }

    // MARK: - Sheet Content (TerminalItemView'den taşındı)

    private var priceSheetContent: some View {
        let rawBase = vm.getInitialPriceForLimit(
            snapshot: marketplaceVM.pairSnapshot
        )
        let initial = rawBase.filter { $0.isNumber || $0 == "." || $0 == "," }

        let triggerTitle = AppLocale.t("terminal.triggerWhen")

        let baseImg =
            vm.baseUserItem?.imageUrl ?? vm.selectedPair?.baseItemImageUrl
        let quoteImg =
            vm.quoteUserItem?.imageUrl ?? vm.selectedPair?.quoteItemImageUrl

        // dalga-8 (h.34): yumuşak para kotasında fiyat P1X/birim gelir;
        // oyuncu SANAL $ görür ve yazar (÷100), emir P1X gider (×100).
        let kotaDolar = vm.selectedPair.map { P1XSymbol.isSoftCurrency($0.quoteAsset) } ?? false
        let dolarMetni = { (p1x: String) -> String in
            String(format: "%.2f", (Double(p1x.replacingOccurrences(of: ",", with: ".")) ?? 0) / P1XSymbol.p1xDolar)
        }
        return PriceSheet(
            isBuyMode: vm.isBuyMode,
            triggerTitle: triggerTitle,
            quoteAssetName: getQuoteUnit(),
            currentPrice: kotaDolar ? dolarMetni(rawBase) : rawBase,
            initialPrice: kotaDolar ? dolarMetni(initial) : initial,
            baseImageUrl: baseImg,
            quoteImageUrl: quoteImg,
            baseItemCode: vm.baseUserItem?.itemCode ?? vm.selectedPair?.baseItemCode,
            quoteItemCode: vm.quoteUserItem?.itemCode ?? vm.selectedPair?.quoteItemCode,
            kotaDolar: kotaDolar,
            onConfirm: { newPrice, expiresAt in
                if kotaDolar {
                    // X401 · 33-delta ŞD5: `Int64(Double)` 9,22e18 üstünde çöküyordu (17 haneli fiyat). Kesin sınır dışı
                    // fiyat yazılmaz (tuş takımı zaten izin vermez; bu ikinci kapı).
                    guard let p1x = SKTusTakimiGirdisi.kesinP1x(P1XSymbol.p1x(dolarGirdisi: SKTusTakimiGirdisi.sayi(newPrice))) else { return }
                    vm.limitPriceText = String(p1x)
                } else {
                    vm.limitPriceText = newPrice
                }
                vm.limitExpiresAt = expiresAt
            }
        )
    }

    private func getQuoteUnit() -> String {
        // PARA İŞARETİ (P1XSymbol.swift) — backend'in yumuşak para kodu
        // 2026-04-11'e kadar `"USD"`, o günden beri `"P1X"`; oyuncunun birimi
        // her hâlde P1X. Gösterim adı tek geçitten geçer; filtre/istek hâlâ
        // ham `quoteAsset` ile çalışır.
        // dalga-8 (h.34): kısa etiket "$" — sayı ayrıca ÷100 (PriceSheet `kotaDolar`).
        guard let pair = vm.selectedPair else { return P1XSymbol.isaret }
        return P1XSymbol.isSoftCurrency(pair.quoteAsset)
            ? P1XSymbol.isaret : (pair.quoteItemName ?? pair.quoteAsset)
    }

    private func statusSheet(image: String, text: String) -> some View {
        Image_TextSheet(imageName: image, text: text)
            .presentationDetents([.height(200)])
            .presentationDragIndicator(.visible)
            .onDisappear { resetAfterTradeSheet() }
    }

    /// P7 — trade success: item ikonlu, count-up'lı kutlama sheet'i.
    /// numpadValue reset'i onDisappear'da (statusSheet ile aynı sözleşme) —
    /// sheet açıkken miktar hâlâ okunabilir durumda.
    private var tradeSuccessSheet: some View {
        TradeSuccessSheetView(
            itemCode: vm.selectedPair?.baseItemCode,
            title: vm.isBuyMode ? AppLocale.t("terminal.itemBought") : AppLocale.t("terminal.itemSold"),
            quantity: lastTradeQuantity,
            // ADIM-6 [4] — yalnız ALIM sonrası: alınan şeyin yaşayacağı yere
            // (kervan/pazar bölümü) tek satır köprü. Satışta köprü yok.
            onToCaravan: vm.isBuyMode ? {
                activeTerminalSheet.wrappedValue = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    pendingCaravanScroll = true
                }
            } : nil
        )
        .presentationDetents([.height(220)])
        .presentationDragIndicator(.visible)
        .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        .onDisappear { resetAfterTradeSheet() }
    }

    private func resetAfterTradeSheet() {
        vm.numpadValue = "0"
        marketplaceVM.marketQuote = nil
        marketplaceVM.pairSnapshot = nil
        if let pair = vm.selectedPair {
            marketplaceVM.getPairSnapshot(pairId: pair.id)
        }
    }
}

// MARK: - P7 Trade Success Sheet (görsel sentez — CR ödül grameri, tek nefes)

private struct TradeSuccessSheetView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let itemCode: String?
    let title: String
    let quantity: Int
    var onToCaravan: (() -> Void)? = nil

    @State private var qtyDisplay: Double = 0
    @State private var appearOpacity: Double = 0
    @State private var iconPop: CGFloat = 0.5
    @State private var flashOpacity: Double = 0

    /// Kuşanılan doktrin accent'i — kanonik $+5 dili (worn bond).
    /// nil doktrin -> brandCyan (eski davranışla parity).
    private var wornAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? .brandCyan
    }

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            Group {
                if let itemCode, ItemIcon.localAsset(for: itemCode) != nil {
                    ItemIcon(itemCode: itemCode, imageUrl: nil, size: normalize(48))
                } else {
                    Image("success-2")
                        .resizable()
                        .scaledToFit()
                        .frame(width: normalize(48), height: normalize(48))
                }
            }
            .scaleEffect(iconPop)

            Rectangle()
                .fill(wornAccent.opacity(0.55))
                .frame(width: normalizeWidth(40), height: 1)

            Text(title)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            if quantity > 0 {
                CountingText(
                    value: qtyDisplay,
                    formatter: { "\(Int($0.rounded()))x" },
                    font: .monoOlcekli(normalize(20), relativeTo: .title2, weight: .black),
                    color: wornAccent
                )
                .shadow(color: wornAccent.opacity(0.6), radius: 8)
            }

            if let onToCaravan {
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    onToCaravan()
                } label: {
                    Text(AppLocale.t("trade.success.toCaravan"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(wornAccent)
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(2))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(appearOpacity)
        // $+5 açılış beat'i — tek-atım softLight accent flash (obje reveal'i
        // clutter etmeden vurur; sheet zaten başka flash/dim taşımıyor).
        .overlay(
            wornAccent
                .opacity(flashOpacity)
                .blendMode(.softLight)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        )
        .onAppear {
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { appearOpacity = 1 }
            // spring pop (0.5 -> overshoot -> settle) — kanonik $+5 reveal.
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { iconPop = 1.06 }
            withAnimation(RDLMotion.honest(RDLMotion.tapOut)?.delay(0.15)) { iconPop = 1.0 }
            // accent flash — ayarlardan "Full-screen Flash" kapalıysa atlanır.
            if EffectsSettings.flashesOn {
                withAnimation(RDLMotion.honest(RDLMotion.tapIn)) { flashOpacity = 0.15 * EffectsSettings.intensity }
                withAnimation(RDLMotion.honest(RDLMotion.settle.delay(0.08))) { flashOpacity = 0 }
            }
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.6).delay(0.15))) {
                qtyDisplay = Double(quantity)
            }
        }
    }
}

// MARK: - Scroll Offset Tracker
// iOS 18+ onScrollGeometryChange resmi API'si scroll için PreferenceKey
// pattern'inden çok daha güvenilir. Eski cihazlarda (iOS 17.x) tracking
// disabled — numpad her zaman görünür.

private struct ScrollOffsetTracker: ViewModifier {
    @Binding var scrollOffset: CGFloat

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(
                for: CGFloat.self,
                of: { $0.contentOffset.y }
            ) { _, newValue in
                scrollOffset = max(0, newValue)
            }
        } else {
            content
        }
    }
}

// MARK: - Wallet prefetch (scoped userVM observer)

private struct TerminalWalletPrefetch: View {
    @EnvironmentObject var userVM: UserViewModel

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onAppear {
                userVM.getUserWallet()
            }
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        NewTerminalView()
            .environmentObject(UserViewModel())
            .environmentObject(RealTimeViewModel())
            .environmentObject(MarketPlaceViewModel())
            .environmentObject(UserViewModel())
            .environmentObject(AuthViewModel())
            .environmentObject(MainFlowRouter())
            .environmentObject(TutorialCoordinator())
            .environmentObject(DisclaimerViewModel())
    }
}


// MARK: - SK terminal pili (M1-E · E-2)

enum SKTerminalSekmesi: String, CaseIterable {
    case coins, offers
    var etiket: String { self == .coins ? "COINS" : "OFFERS" }
    var dilAnahtari: String { "sk.terminal.pil." + rawValue }

    /// Açılış sekmesi OFFERS. Kare argümanı `-sk_terminal_pil coins` (DEBUG)
    /// yalnız kare çekimi içindir; RELEASE'te derlenmez.
    static var acilis: SKTerminalSekmesi {
        #if DEBUG
        let a = ProcessInfo.processInfo.arguments
        if let ix = a.firstIndex(of: "-sk_terminal_pil"), ix + 1 < a.count,
           let s = SKTerminalSekmesi(rawValue: a[ix + 1]) {
            return s
        }
        #endif
        return .offers
    }
}

/// İki seçenekli pil — ray pilinin geometrisi (`SKRaySatiri.pil` ile aynı rol).
struct SKTerminalPili: View {
    @Binding var secim: SKTerminalSekmesi

    var body: some View {
        HStack(spacing: 0) {
            ForEach(SKTerminalSekmesi.allCases, id: \.rawValue) { s in
                let secili = s == secim
                Button {
                    hapticFeedback(style: .light)
                    secim = s
                } label: {
                    Text(AppLocale.t(s.dilAnahtari, value: s.etiket))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        // Ray pilinin birebir görünümü (`SKRaySatiri.pil`: aynı rol, aynı malzeme).
                        .foregroundStyle(secili ? Color.inkOnAccent : Color.rdlSoluk)
                        .padding(.horizontal, normalizeWidth(8))
                        .padding(.vertical, normalize(2))
                        .background {
                            if secili {
                                RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
                                    .fill(Color.brandCyan)
                            }
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(secili ? [.isButton, .isSelected] : .isButton)
            }
        }
        .padding(normalize(2))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
        .fixedSize()
    }
}
