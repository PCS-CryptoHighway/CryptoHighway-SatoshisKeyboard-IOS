//
//  QuantumForgeView.swift
//  CryptoHighway
//
//  Quantum Forge — Item refinement screen (LoL-inspired)
//

import SwiftUI
import Kingfisher

struct QuantumForgeView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    /// Bağlamsal tutorial — ilk Forge girişinde coachmark turu + header ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    @StateObject private var vm = RefinementViewModel()
    @State private var showItemPicker = false
    @State private var showSacrificePicker = false
    @State private var showForgeAnimation = false
    @State private var showForgeTutorial = false
    @State private var showFullPathCost = false
    /// B3 — dövülen item'ın **kuşanma sahnesi**. `nil` = kapalı.
    /// Emsal `Inventory.swift`: satıra tık → `fullScreenCover(item:)`.
    @State private var stageItem: UserItem? = nil
    /// DI tören girişi — altar tek-atış reveal bayrağı (repeatForever YOK).
    @State private var didRevealEntry = false
    @State private var skSecili: String?   // M2 I3-a K4 — SK klavye motoru seçimi (SK/Ors/SKOrsKancalari.swift)

    // 2026-05-02 — Görsel deneyim LFALaserView ile birebir hizalandı.
    private static var accent: Color { Color.brandCyan }
    private static var textBright: Color { Color.rdlMetinYumusak }
    private static var textMuted: Color { Color.brandMuted }
    private static var bgEnd: Color { TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlZemin }
    /// Kuşanılan doktrin accent'i — YALNIZ giriş chrome'u için (StarfieldBackdrop
    /// + eyebrow başlık + reveal). Forge mekaniği/sayı renkleri Self.accent'te
    /// BİREBİR kalır. Doktrin kuşanılmamışsa mevcut cyan'a düşer (nötr/sessiz).
    private var entryAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Self.accent
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {

                ScrollView(showsIndicators: false) {
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    // X60 · ⓘ başlığın kardeşi (bindirme seri dilimini örtüyordu).
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "", replay: .forge)
                    ZStack(alignment: .top) {
                        // LFALaser ile aynı starfield arka plan.
                        StarfieldBackdrop(
                            starCount: 36,
                            height: normalizeHeight(280),
                            accent: entryAccent
                        )
                        // Görsel tur 3 (2026-08-10) — bandın alt kenarı hero
                        // paragrafının ortasından sert bir yatay dikişle
                        // geçiyordu (backdrop kendi bottom rengine fade ediyor,
                        // o renk DoctrineAtmosphere'in o satırdaki rengiyle aynı
                        // değil). Settings'teki desenin ikizi: alfa-mask ile alt
                        // %25 şeffafa erisin → zemin ne olursa olsun yumuşak geçiş.
                        .mask(
                            LinearGradient(
                                stops: [
                                    .init(color: .white, location: 0),
                                    .init(color: .white, location: 0.75),
                                    .init(color: .clear, location: 1),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                        VStack(spacing: normalizeHeight(24)) {
                            // Hero — concentric rings + flame icon + monospaced title.
                            heroSection
                                .padding(.top, normalizeHeight(20))
                                .coachmarkAnchor("forge.hero")                                // DI tören girişi — altar tek-atış uyanışı:
                                // ekran açılışında başlık bloğu yerine oturur.
                                // Tek-atış (onAppear + withAnimation), repeatForever YOK.
                                // Doktrin kuşanılmamışsa görsel BİREBİR aynı; yalnız reveal.
                                .opacity(didRevealEntry ? 1 : 0)
                                .offset(y: didRevealEntry ? 0 : normalizeHeight(8))
                                .onAppear {
                                    guard !didRevealEntry else { return }
                                    withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                                        didRevealEntry = true
                                    }
                                }

                            // Tutorial + Full Path Cost — ikiz text-link'ler.
                            // Full path cost: 0 → Primal toplam fiyat şeffaflığı
                            // (kumar-değil kanıtı + oyuncu güveni, MONEY IN).
                            HStack(spacing: normalizeWidth(12)) {
                                Button {
                                    hapticFeedback()
                                    showForgeTutorial = true
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "info.circle")
                                            .font(.system(size: normalize(12), weight: .semibold))
                                        Text(LocalizedStringKey("forge.link.howItWorks"))
                                            .rdlYazi(.bolum)
                                    }
                                    .foregroundStyle(Self.accent.opacity(0.85))
                                }
                                .buttonStyle(LFAPressStyle())
                                .coachmarkAnchor("forge.guide")

                                Rectangle()
                                    .fill(Self.textMuted.opacity(0.35))
                                    .frame(width: 0.5, height: normalize(12))

                                Button {
                                    hapticFeedback()
                                    showFullPathCost = true
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: "list.number")
                                            .font(.system(size: normalize(12), weight: .semibold))
                                        // Görsel tur 3 (2026-08-10) — ikiz link "Nasıl çalışır"
                                        // TR'ye çevrilirken bu sabit EN kalmıştı (aynı satırda
                                        // iki dil). Anahtara bağlandı; TR karşılığı
                                        // "Tüm yol maliyeti" Localizable.strings'e eklenecek.
                                        Text(LocalizedStringKey("forge.fullPathCost"))
                                            .rdlYazi(.bolum)
                                    }
                                    .foregroundStyle(Self.textMuted)
                                }
                                .buttonStyle(LFAPressStyle())
                            }

                            // Item Selection / Preview — mevcut sub-section'lar bgEnd
                            // card pattern'i içine taşınır.
                            if let sk = SKOrsKancaDurumu.nesne(skSecili) { SKOrsGovdeKancasi(nesne: sk) } else   // M2 I3-a K2
                            if let item = vm.selectedItem, let preview = vm.preview {
                                targetItemSection(item: item, preview: preview)
                                if vm.isAtMaxLevel {
                                    primalMaxSection
                                    // ÖLÜ KONTROL SÖKÜLDÜ (2026-08-12, ADIM 2/e).
                                    // `forgeButton` burada da çiziliyordu ama
                                    // `canForge` Primal'de HER ZAMAN false
                                    // (`RefinementViewModel:76-77`) → basılamayan
                                    // bir buton, kapanmış bir yolun üstünde
                                    // duruyordu. Kapanışı `primalMaxSection`
                                    // zaten söylüyor; ölü buton onu yalanlıyordu.
                                } else {
                                    costAndChanceSection(preview: preview)
                                    sacrificeSection(preview: preview)
                                    boostScrollSection
                                    refineFireSection(preview: preview)
                                    forgeButton
                                }
                            } else {
                                emptyState
                            }
                            SKOrsKartlarKancasi().yukleyerek()   // M2 I3-a K3 — merdiven · FAIRNESS · log (SK eşyası yoksa boş)

                            // ═══ PARA BEYANI — YÜZEYİN KENDİSİNDE (2026-08-22) ═══
                            //
                            // KUSUR NEYDİ: bu ekranda "P1X ve Gold gerçek para
                            // DEĞİLDİR" beyanı HİÇ YOKTU. NASIL GÖRÜNÜYORDU:
                            // `costAndChanceSection` para birimini HAM basıyor
                            // (`Text("P1X")` + Gold noktası), hemen yanında bir
                            // başarı YÜZDESİ ve altında "QUANTUM REFORGE" ateşleme
                            // butonu duruyor. Apple'ın simulated-gambling
                            // incelemesinde savunmanın oturduğu tam yüzey burası.
                            //
                            // Beyan aslında YAZILMIŞTI ama ULAŞILAMIYORDU: tek
                            // taşıyıcısı `forge.tut.transparency.currency.*` ve o
                            // anahtarları render eden TEK yer `ForgeTutorialView`.
                            // Oraya yalnız "How it works" metin-linkine dokunarak
                            // girilir (`.sheet(isPresented: $showForgeTutorial)`),
                            // yani beyan OPSİYONELDİ. Otomatik koşan tur da
                            // taşımıyor: `CoachmarkEngine` `case .forge` yalnız iki
                            // adım döndürüyor (`forge.hero` · `forge.guide`) ve
                            // ikisinde de para beyanı yok. Kayıp ifşası
                            // (`forge.chance.miss.cost`) inmişti; eksik olan
                            // "gerçek para değildir" yarısıydı.
                            //
                            // NEDEN BU ÇÖZÜM — VE NEDEN TAM BURAYA:
                            // Beyan sheet'te DEĞİL kalıcı gövdede ve KOŞULSUZ.
                            // Kalem onu `forge.chance.miss.cost`un yaşadığı karta
                            // koymayı söylüyordu; ölçüldü ve o kart ÜÇ KOŞULUN
                            // ardında: `selectedItem != nil` + `preview != nil` +
                            // `!isAtMaxLevel`. Temiz kurulumda Forge'a giren
                            // oyuncu `emptyState` görür — beyan GÖRÜNMEZDİ ve
                            // kalemin kendi KARE KAPISI ("temiz kurulumda tek
                            // karede beyan görünür olmalı") düşerdi. Primal
                            // tavandaki oyuncu da (`primalMaxSection` dalı) hiç
                            // göremezdi. Bu yüzden satır item seçiminden DE
                            // bağımsız; kart grameri (padding 12 +
                            // RoundedRectangle 14, `.colorBlack.opacity(0.3)`)
                            // komşu kartlarla birebir aynı tutuldu.
                            //
                            // ⚠ `TradingDisclaimerFooter()` BİLEREK kullanılmadı:
                            // (a) başka bir iddia taşıyor ("Simulated prices from
                            // public data. No real trading occurs.") — fiyatın
                            // simüle olduğunu söyler, PARA BİRİMİNİN oyun-içi
                            // olduğunu değil; (b) gövdesi `if !tradingFooterText
                            // .isEmpty` ile kapılı, yani sunucu boş dize
                            // döndürürse HİÇBİR ŞEY basmaz. Sessizce kaybolabilen
                            // bir beyan, beyan değildir.
                            Text(AppLocale.t("forge.compliance.currency"))
                                .font(.inter(normalize(10), weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity)
                                .padding(normalizeWidth(12))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .fill(Color.rdlCukur(0.3))
                                )

                            Spacer().frame(height: normalizeHeight(40))
                        }
                        // 🔴 SAYFA KENARI HİZAYA ÇEKİLDİ (20pt → 16pt · 2026-09-15 · hüküm 21.233)
                        //    39 sayfanın 32'si 16pt; bu sayfaya girince bütün
                        //    içerik 4pt içeri kayıyordu.
                        .padding(.horizontal, normalizeWidth(16))
                    }
                }
            }

            // Forge animation overlay
            if showForgeAnimation, let result = vm.forgeResult {
                ForgeAnimationOverlay(
                    result: result,
                    itemName: vm.selectedItem?.name ?? "",
                    itemCode: vm.selectedItem?.itemCode,
                    imageUrl: vm.selectedItem?.imageUrl ?? "",
                    onDismiss: {
                        showForgeAnimation = false
                        vm.resetForgeState()
                    },
                    // B3 — dövülen gücü KUŞAN. Hedef `ItemStageView`, çünkü
                    // kuşanmanın gerçekten olduğu tek yüzey orası ve İKİ oyunu
                    // birden taşıyor (`EquipGame { dojo, market }`) — `UserItem`
                    // hangi oyuna ait olduğunu SÖYLEMİYOR (ölçüldü: modelde
                    // `gameSlug` yok), yani oyuncuyu iki ekipman ekranından
                    // birine yollamak TAHMİN olurdu.
                    //
                    // ⚠ TAZELİK: dövülen item'ın SEVİYESİ değişti; elimizdeki
                    // `vm.selectedItem` bayat olabilir ve bayat tier göstermek
                    // yalandır. Defter `receiveValue`da (sonucun geldiği an,
                    // yani bu törenden SANİYELER önce) `loadRefinableItems()`
                    // ile yeniden okunuyor → taze kayıt `refinableItems`ta.
                    // `resetForgeState` de zaten TAM BU aramaya güveniyor.
                    // Bulunamazsa (item artık dövülemez = tavanda) sahne
                    // AÇILMAZ, envantere inilir — orası sunucudan taze okur.
                    onEquip: { b3OpenStage() }
                )
                .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden()
        .onAppear {
            vm.loadRefinableItems()
            if !disclaimerVM.showFirstLaunchModal {
                coachmark.startIfNeeded(.forge)
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { coachmark.startIfNeeded(.forge) }
        }
        // B3 — kuşanma sahnesi. Envanterle AYNI sunum (fullScreenCover),
        // çünkü oyuncunun gördüğü şey aynı ekran olmalı; forge'a özel ikinci
        // bir item sahnesi ikilik üretirdi.
        .fullScreenCover(item: $stageItem) { item in
            ItemStageView(item: item)
        }
        #if DEBUG
        // `-uiProbe forgenow` (2026-08-18) — B3'ün KANIT KARESİ kapısı.
        // Sahne GERÇEK yolundan kurulur: aynı `forgeResult`, aynı overlay,
        // aynı `onEquip`. Hedef item listeden alınır (uydurulmaz) — yoksa
        // sahne kurulmaz, çünkü kanıt karesi gerçek veriyle çekilmelidir.
        .onReceive(NotificationCenter.default.publisher(for: .debugStageForgeSuccess)) { _ in
            guard let hedef = vm.selectedItem ?? vm.refinableItems.first else { return }
            vm.selectedItem = hedef
            vm.forgeResult = RefinementResultResponse(
                success: true,
                newLevel: hedef.level + 1,
                tier: ItemTier.ancient.rawValue,
                displayLevel: hedef.level + 1,
                costPaid: RefinementCost(p1xAmount: 0, goldAmount: 0),
                message: "",
                boostItemsUsed: 0,
                effectiveChance: 100,
                equalLevelBonus: false
            )
            withAnimation { showForgeAnimation = true }
        }
        // `-uiProbe forgegate` — kapının ROTASINI sınar (B1'deki `dropgate`
        // ile aynı sözleşme): törenin `onTapGesture`ının çağırdığı gövdenin
        // AYNISI koşar. Kare `ItemStageView`ı gösteriyorsa kapı canlıdır.
        .onReceive(NotificationCenter.default.publisher(for: .debugForgeEquipGate)) { _ in
            b3OpenStage()
        }
        #endif
        .pageTitle(AppLocale.t("page.quantumForge"))
        .onChange(of: skSecili) { _, y in if y != nil { vm.selectedItem = nil; showItemPicker = false } }   // M2 I3-a K4
        .onChange(of: vm.selectedItem?.id) { _, y in if y != nil { skSecili = nil } }                       // M2 I3-a K4
        .sheet(isPresented: $showItemPicker) {
            itemPickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .sheet(isPresented: $showSacrificePicker) {
            sacrificePickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .onChange(of: vm.forgeResult) { _, result in
            if result != nil {
                showForgeAnimation = true
            }
        }
        .sheet(isPresented: $showForgeTutorial) {
            ForgeTutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        // GÖRSEL KARNE ROTASI (`-uiProbe forgetut`, DEBUG-only — `packreveal`
        // ile aynı sınıf). Bu sheet yalnız bir metin-linkine dokunarak açılıyor;
        // otomasyon o linke ulaşamadığı için rehberin görsel kanıtı hiç
        // üretilememişti. Release'e derlenmez, davranış değişmez.
        .task {
            #if DEBUG
            if let ix = ProcessInfo.processInfo.arguments.firstIndex(of: "-uiProbe"),
               ix + 1 < ProcessInfo.processInfo.arguments.count,
               ProcessInfo.processInfo.arguments[ix + 1] == "forgetut" {
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                showForgeTutorial = true
            }
            #endif
        }
        .sheet(isPresented: $showFullPathCost) {
            FullPathCostView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
    }

    // MARK: - Hero Section (LFALaserView mirror)

    /// B3 — "kuşan" kapısının TEK gövdesi. Hem törenin `onEquip`i hem de
    /// `-uiProbe forgegate` nöbeti BURAYI çağırır; nöbet kendi yolunu değil
    /// ÜRETİM yolunu koşar, aksi hâlde kanıt değeri sıfır olurdu.
    ///
    /// ⚠ TAZELİK: dövülen item'ın seviyesi değişti ve bayat tier göstermek
    /// yalandır. Defter sonucun geldiği an `loadRefinableItems()` ile
    /// yeniden okunuyor (bu törenden saniyeler önce) → taze kayıt orada.
    /// Bulunamazsa (item artık dövülemez = tavanda) sahne AÇILMAZ, envantere
    /// inilir; orası sunucudan taze okur. Arama `vm.selectedItem` üzerinden
    /// yapılıyor ki `resetForgeState`in ÖNCE ya da SONRA koşması fark etmesin.
    private func b3OpenStage() {
        let hedefId = vm.selectedItem?.id
        if let hedefId, let taze = vm.refinableItems.first(where: { $0.id == hedefId }) {
            stageItem = taze
        } else {
            router.pushInventory()
        }
    }

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(20)) {
            ZStack {
                Circle()
                    .stroke(Self.accent.opacity(0.18), lineWidth: 1)
                    .frame(width: normalize(140), height: normalize(140))

                Circle()
                    .stroke(Self.accent.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(96), height: normalize(96))

                Image(systemName: "flame.fill")
                    .font(.system(size: normalize(32), weight: .semibold))
                    .foregroundStyle(Self.accent)
            }

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("forge.quantum.title"))
                    .foregroundStyle(entryAccent)
                    .rdlYazi(.bolum)

                // Görsel tur 3 (2026-08-10) — hero başlık + paragraf sabit EN'di;
                // ekranın alt yarısı TR lokalize (Eşya Seç / Rehberi oku) olunca
                // üst yarı EN adası kalıyordu. Anahtara bağlandı (EN değer aynı);
                // TR karşılıkları Localizable.strings'e eklenecek. Mono eyebrow
                // "◇ QUANTUM FORGE ◇" korunan desen — EN kalır.
                Text(AppLocale.t("forge.hero.title", value: "Item Refinement"))
                    .font(.monoOlcekli(normalize(24), relativeTo: .caption2, weight: .black))
                    .foregroundStyle(Self.textBright)
                    .tracking(0.5)

                Text(AppLocale.t("forge.hero.desc", value: "Sacrifice items to push your gear toward Ancient and Primal tiers. Higher refinement levels amplify Master passives."))
                    .font(.monoOlcekli(normalize(13), relativeTo: .caption2, weight: .regular))
                    .foregroundStyle(Self.textMuted.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.top, normalizeHeight(4))
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(20)) {
            // Görsel tur 3 (2026-08-10) — 60pt sabit boşluk + 28pt VStack
            // spacing'i link satırı ile ikon arasında ~%12-15'lik ölü bant
            // bırakıyordu; blok kalan alana ortalanmamış duruyordu. Üst boşluk
            // kısaldı → blok hero altındaki bandın dikey ortasına oturur.
            Spacer().frame(height: normalizeHeight(32))

            // 2026-07-19 görsel denetim — Forge'un çift kimliği birleşti:
            // ekran accent'i cyan iken alakasız turuncu-kırmızı süsler cyan
            // ailesine hizalandı (tierAncient→brandRed YALNIZ tier-atlama
            // bağlamında kalır — "turuncu asla yalan söylemez" kuralı).
            Image(systemName: "flame.fill")
                .font(.system(size: normalize(60)))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.brandBlue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text(LocalizedStringKey("forge.empty.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(LocalizedStringKey("forge.empty.body"))
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)

            Button {
                hapticFeedback()
                showItemPicker = true
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "plus.circle.fill")
                    Text(LocalizedStringKey("forge.cta.chooseItem"))
                }
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.horizontal, normalizeWidth(24))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.brandBlue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            }
            // Plan §53 + P10 — Choose Item primer CTA (sheen'li press grameri)
            .buttonStyle(PrimaryCTAStyle())

            // First-time Forge user education — empty state has the
            // "Choose Item" CTA but new players also benefit from the
            // dedicated tutorial. Plan §29 onboarding gap fix.
            Button {
                hapticFeedback()
                showForgeTutorial = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: normalize(11), weight: .semibold))
                    Text(LocalizedStringKey("forge.link.guide"))
                        .font(.inter(normalize(12), weight: .semibold))
                }
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .padding(.top, normalizeHeight(4))
            }
            .buttonStyle(LFAPressStyle())
        }
    }

    // MARK: - Target Item Section

    private func targetItemSection(item: UserItem, preview: RefinementPreviewResponse) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            // Current item with tier frame
            Button {
                hapticFeedback()
                showItemPicker = true
            } label: {
                VStack(spacing: normalizeHeight(8)) {
                    TierFrameView(tier: item.tierInfo.tier, size: .hero) {
                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl)
                    }

                    // 🔴 İKİZ KUSUR (indeks:21.199) — üstte `TierFrameView` var.
                    //    ⚠ SINIR: bu kural DİNLENEN yüzeyler içindir (kart, liste,
                    //    yuva). TÖREN yüzeylerinde (ForgeAnimationOverlay, drop
                    //    açılışı) kademe rengi ekranı basabilir — orada kademe
                    //    süs değil OLAYIN KENDİSİDİR. Aşağıdaki "sonraki kademe"
                    //    önizlemesi de dokunulmadan kaldı: orada kademe KONUdur.
                    Text(item.displayName)
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }
            }
            // 🔴 BASIŞ EKSİKTİ (2026-09-15 · hüküm 21.234) — kart dokunulabilir
            //    ama parmağın altında kımıldamıyordu. Basamak TAKILMADI:
            //    `ucuncul` bu hero kartı sönük bir metne çevirirdi.
            .buttonStyle(ScaleButtonStyle())

            // Arrow down — dekoratif ok ekran accent'ine hizalı.
            Image(systemName: "arrow.down")
                .font(.system(size: normalize(20), weight: .bold))
                .foregroundStyle(Self.accent.opacity(0.6))

            // Next level preview
            VStack(spacing: 4) {
                let nextInfo = TierDisplayInfo.from(internalLevel: preview.nextLevel)
                Text(formatItemName(item.name, level: preview.nextLevel))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(nextInfo.tier.nameColor)

                if preview.isTierUpgrade {
                    Text(LocalizedStringKey("forge.result.tierUpgrade"))
                        .font(.inter(normalize(11), weight: .black))
                        .foregroundStyle(Color.rdlMetin)
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.vertical, normalizeHeight(4))
                        // Rozet HEDEF tier'ın renginde (Paragon mavi / Ancient
                        // turuncu / Primal kırmızı) — ForgeAnimationOverlay ile
                        // senkron; sabit turuncu-kırmızı her yükseltmede yalan söylüyordu.
                        .background(
                            LinearGradient(
                                colors: [nextInfo.tier.nameColor, nextInfo.tier.nameColor.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                }

                // ═══ KAZANÇ SATIRI (2026-09-09) ═══════════════════════════
                // 🔴 BU EKRAN BEDELİ KURUŞUNA KADAR YAZIYOR, GETİRİYİ HİÇ.
                // Ölçüldü: P1X tam (`formattedP1xCost`, "asla kısaltılmaz"),
                // Gold, taban+etkin yüzde, bonus çipleri ve ıskalama hâlinde
                // TAM kayıp cümlesi ekranda; kazanç tarafında yalnız yeni AD
                // ve "TIER UPGRADE!" rozeti vardı. 7 bölümlük Reforge
                // rehberinde maliyet/kayıp için ~10 satır, kazanç için 0.
                //
                // ⚠ SATIR BEDEL BLOĞUNUN YANINA DEĞİL İÇİNE GİRMEZ:
                // `costAndChanceSection` metinleri tarihli düzeltmelerin
                // (kısaltılmış maliyet yalanı · half-up yuvarlama) mührüdür
                // ve bu değişiklik oraya DOKUNMAZ. Kazanç, önce/sonra
                // bloğunun kendi yerinde durur.
                //
                // ⚠ SAYILAR OKUNUR, ÜRETİLMEZ: `computeStat` LFA mekaniğidir
                // ve DONUKTUR. Motora bağlı olmayan taslakta satır HİÇ
                // çizilmez — olmayan bir gücü vaat etmek sessizlikten kötüdür.
                if let taslak = ItemBlueprint.from(itemCode: item.itemCode),
                   let delta = taslak.statDeltaMetni(from: preview.currentLevel,
                                                     to: preview.nextLevel) {
                    HStack(spacing: normalizeWidth(6)) {
                        // i18n:[K] 2026-09-10 — KANONİK STAT ETİKETİ — mekaniğin adı (faz/yığın); çevrilirse Reforge sözlüğü ikiye böler.
                        Text(taslak.statLabel)
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.satir)
                        Text(delta)
                            .font(.monoOlcekli(normalize(12), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(Self.accent)
                            .monospacedDigit()
                    }
                    .padding(.top, normalizeHeight(2))
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlCukur(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(Self.accent.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .padding(.top, normalizeHeight(8))
    }

    // MARK: - Primal Ancient MAX Section
    // Shown in place of cost/chance/sacrifice when target is at the
    // absolute cap (level >= ancientMax = 11010). Apple compliance: clear
    // visual closure of the upgrade path; no resource sink possible.

    private var primalMaxSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "crown.fill")
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(Color.brandRed)
                Text(AppLocale.t("forge.primalAncient"))
                    .font(.inter(normalize(14), weight: .black))
                    .foregroundStyle(Color.brandRed)
                    .tracking(1)
            }

            Text(LocalizedStringKey("forge.primal.max.body"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(20))

            // §6 — kapanışın da bir tetikleyicisi olmalı. Yol burada bitiyor
            // ama OYUN bitmiyor: sıradaki eylem adıyla söylenir (ölü butonun
            // yerine geçen dürüst satır).
            Text(LocalizedStringKey("forge.primal.max.next"))
                .foregroundStyle(Color.brandRed.opacity(0.55))
                .rdlYazi(.satir)
                .padding(.top, normalizeHeight(2))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(20))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.brandRed.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.brandRed.opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - Cost & Chance Section

    private func costAndChanceSection(preview: RefinementPreviewResponse) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            // Cost card
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(LocalizedStringKey("forge.label.cost"))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)

                // 2026-07-19'da "$" yerine mono "P1X" etiketi gelmişti; dalga-8
                // (h.34 + C8): P1X adı oyuncuya görünmez — maliyet sanal $
                // (÷100) olarak, "$" önekiyle tek metinde.
                HStack(spacing: 6) {
                    Text(preview.formattedP1xCost)
                        .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.rdlMetin)
                }

                HStack(spacing: 6) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(Color.rdlAltinMetin)
                    Text(preview.formattedGoldCost)
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(Color.rdlAltinMetin)
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlCukur(0.3))
            )

            // Chance card — compact 4-row layout (Plan §35.2 + §26):
            //   1) header label + bonus chips inline (right-aligned)
            //   2) big effective % (focal point) + GUARANTEED / base hint
            //   3) progress bar
            //   4) single contextual footer (reachability OR compliance)
            // Eski 7-row stacked layout küçük ekranlarda dağınık + GUARANTEED
            // capsule overflow oluşturuyordu (user: "olcekleri gorsel olarak
            // iyi degil"). Aynı bilgiyi daha net, daha kompakt veriyor.
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                // Row 1 — SUCCESS RATE label (left) + bonus chips (right)
                HStack(spacing: normalizeWidth(6)) {
                    Text(LocalizedStringKey("forge.label.successRate"))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.satir)

                    Spacer()

                    if vm.hasEqualLevelBonus {
                        bonusChip(AppLocale.t("forge.chip.equal", SKSayi.yuzde(50, dil: AppLocale.paraDili, hane: 0)), color: Color.brandGold)   // EN +50% Equal · TR +%50 Eş Seviye
                    }
                    if vm.boostScrollsUsed > 0 {
                        bonusChip(AppLocale.t("forge.chip.boost", SKSayi.yuzde(Double(vm.boostScrollsUsed * 5), dil: AppLocale.paraDili, hane: 0)), color: Color.brandBlue)   // EN +10% Boost · TR +%10 Boost
                    }
                }

                // Row 2 — big effective % + GUARANTEED inline (or "Base X%" hint)
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(verbatim: SKSayi.bps(vm.effectiveChance * 100, dil: AppLocale.paraDili, hane: 0...0))   // EN 75% · TR %75
                        .font(.inter(normalize(24), weight: .black))
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())

                    // P4 — GUARANTEED anı: oyuncunun kaynak yatırıp kesinliği
                    // satın aldığı an (MONEY IN'e en yakın forge duygusu)
                    // one-shot spring + successPop ile mühürlenir.
                    if vm.effectiveChance >= 100 {
                        HStack(spacing: 2) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: normalize(11), weight: .bold))
                            Text(LocalizedStringKey("forge.label.guaranteed"))
                                .font(.inter(normalize(10), weight: .black))
                                .tracking(1)
                        }
                        .foregroundStyle(Color.brandCyan)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                    } else {
                        Text(verbatim: AppLocale.t("forge.tut.rate.base.title") + " " + SKSayi.bps(preview.baseChance * 100, dil: AppLocale.paraDili, hane: 0...0))   // EN Base 50% · TR Taban %50
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSoluk)
                    }

                    Spacer()
                }
                .animation(
                    .spring(response: 0.35, dampingFraction: 0.7),
                    value: vm.effectiveChance >= 100
                )
                .onChange(of: vm.effectiveChance) { old, new in
                    if old < 100 && new >= 100 {
                        // Dalga 7 (ses denetimi) — GUARANTEED anı artık sessiz
                        // değil: kesinliği satın aldığın an kulakla da mühürlenir.
                        SFXManager.shared.play(.success, haptic: .successPop)
                    }
                }

                // Row 3 — progress bar
                chanceProgressBar

                // Row 4 — single contextual footer.
                // Not-yet-100% AND reachable: "add equal sac + 5 boost".
                // Otherwise: compliance footnote (gambling defense).
                // ═══ ATEŞTEN ÖNCE BEDELİ SÖYLE (2026-08-12) ═══
                //
                // Bu blok iki cümle basıyordu ve İKİSİ DE ıskanın bedelini
                // söylemiyordu: biri %100'e nasıl çıkılacağını, diğeri
                // %100'de sonucun deterministik olduğunu anlatıyordu.
                // Oyuncu ateşlemeden önce şunu HİÇBİR YERDE göremiyordu:
                // **para zardan ÖNCE alınıyor ve ıskada geri gelmiyor.**
                //
                // Sunucudan birebir doğrulandı (`refinement.service.ts`):
                //   adım 6  `withDrawFunds` → P1X çekilir
                //   adım 7  `burnItem(userGold)` → Gold yakılır
                //   adım 9  `Math.random()` → ZAR
                //   :395-408 fail dalı → `costPaid` döner, İADE YOK;
                //           feda ve boost parşömenleri de tüketilmiş
                //   fonksiyonun kendi mesajı: "Materials burned. Item preserved."
                //
                // Bu, oyunun tezinin (`it is going to hurt more`) tam yeri:
                // acı GİZLENMEZ, önceden ve net söylenir. Gizlemek `13-esikler`in
                // "karşılanmamış vaat güveni metin çalışırken düşürür"
                // maddesidir — ve burası aynı zamanda simulated-gambling
                // ifşasının taşındığı yüzey.
                if vm.effectiveChance < 100 {
                    Text(String(format: AppLocale.t("forge.chance.miss.cost", value: "Fire at %@%% and it can miss. The Virtual $ and Gold are taken before the roll and do not come back; the sacrifice is used up and the Boost Scrolls are spent — your item stays at its level."),
                                     SKSayi.sayi(vm.effectiveChance, hane: 0, dil: AppLocale.paraDili)))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.brandAmber.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)

                    if preview.baseChance + 75 >= 100 {
                        Text(LocalizedStringKey("forge.chance.path.hundred"))
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.brandCyan.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text(LocalizedStringKey("forge.chance.deterministic"))
                        .font(.inter(normalize(9), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlCukur(0.3))
            )
        }
    }

    /// Dalga 6 — BrandChip tek reçetesine geçirildi (RDL: mikro-etiket
    /// mono; kart başına max 2 çip kuralı BrandChip.swift'te).
    private func bonusChip(_ text: String, color: Color) -> some View {
        BrandChip(text, accent: color)
    }

    private var chanceProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.rdlMetin.opacity(0.1))

                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: chanceBarColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * min(vm.effectiveChance / 100.0, 1.0))
                    // P4 — bar yanındaki .numericText yüzdesiyle senkron
                    // akar; eski snap bitişi karar anını ucuzlatıyordu.
                    .animation(.easeOut(duration: 0.3), value: vm.effectiveChance)
            }
        }
        .frame(height: normalizeHeight(8))
    }

    private var chanceBarColors: [Color] {
        if vm.effectiveChance >= 90 {
            return [Color.yesilParlak, Color.brandCyan]
        } else if vm.effectiveChance >= 50 {
            return [Color.tierAncient, Color.brandGold]
        } else {
            return [Color.brandRed, Color.tierAncient]
        }
    }

    // MARK: - Sacrifice Section

    private func sacrificeSection(preview: RefinementPreviewResponse) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(LocalizedStringKey("forge.label.material"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)

            if !vm.useCopyScroll {
                // Sacrifice item slot
                Button {
                    hapticFeedback()
                    showSacrificePicker = true
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        if let sacrifice = vm.selectedSacrifice {
                            TierFrameView(tier: sacrifice.tierInfo.tier, size: .small) {
                                ItemIcon(
                                    itemCode: sacrifice.itemCode,
                                    imageUrl: sacrifice.imageUrl,
                                    contentMode: .fit
                                )
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(sacrifice.displayName)
                                    .font(.inter(normalize(13), weight: .semibold))
                                    .foregroundStyle(Color.rdlMetin)

                                if vm.hasEqualLevelBonus {
                                    Text(AppLocale.t("forge.equalLevelBonus"))
                                        .font(.inter(normalize(10), weight: .black))
                                        .foregroundStyle(Color.rdlAltinMetin)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .brandChipBackground(accent: Color.brandGold)
                                }
                            }
                        } else {
                            Image(systemName: "plus.circle")
                                .font(.system(size: normalize(24)))
                                .foregroundStyle(Color.tierAncient)
                            Text(LocalizedStringKey("forge.cta.selectSacrifice"))
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(12)))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlCukur(0.3))
                    )
                }
            }

            // Copy Scroll toggle
            if vm.isCopyScrollAllowed {
                Button {
                    // Boost stepper ile AYNI his: bu da bir SEÇİM değişimi,
                    // bir onay değil. `hapticFeedback()` burada fazla ağır
                    // olurdu — üç duyu grameri şiddeti eylemin ağırlığına
                    // bağlar (ana forge ≠ toggle).
                    SFXManager.shared.haptic(.selectionChange)
                    vm.toggleCopyScroll()
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        Image(systemName: vm.useCopyScroll ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(vm.useCopyScroll ? Color.brandCyan : Color.rdlMetin.opacity(0.3))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(AppLocale.t("forge.copyScroll"))
                                .font(.inter(normalize(13), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)
                            (Text(LocalizedStringKey("forge.count.available")) + Text(verbatim: " · \(vm.copyScrollCount)"))
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }

                        Spacer()

                        if vm.copyScrollCount == 0 {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlKart)
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .stroke(
                                        vm.useCopyScroll ? Color.brandCyan.opacity(0.4) : .clear,
                                        lineWidth: 1
                                    )
                            )
                    )
                }
                .disabled(vm.copyScrollCount == 0)
            } else if let preview = vm.preview, !preview.copyScrollAllowed {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(Color.rdlSolukIkincil)
                    (Text(verbatim: "Copy Scroll ") + Text(LocalizedStringKey("forge.copyscroll.range")))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                .padding(normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.rdlCukur(0.15))
                )
            }
        }
    }

    // MARK: - Boost Scroll Section

    private var boostScrollSection: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(LocalizedStringKey("forge.label.boostScrolls"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)

            HStack {
                // P4 — her değerli aksiyon hissedilir (WR buton grameri):
                // stepper'a selection haptic + sayaca numericText geçişi.
                Button {
                    SFXManager.shared.haptic(.selectionChange)
                    vm.decrementBoost()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: normalize(24)))
                        .foregroundStyle(vm.boostScrollsUsed > 0 ? Color.brandBlue : Color.rdlMetin.opacity(0.2))
                }
                .disabled(vm.boostScrollsUsed == 0)

                Spacer()

                VStack(spacing: 2) {
                    Text("\(vm.boostScrollsUsed)/5")
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                        .animation(.snappy(duration: 0.25), value: vm.boostScrollsUsed)
                    Text(LocalizedStringKey("forge.boost.rule"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    (Text(LocalizedStringKey("forge.count.available")) + Text(verbatim: " · \(vm.boostScrollCount)"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }

                Spacer()

                Button {
                    SFXManager.shared.haptic(.selectionChange)
                    vm.incrementBoost()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: normalize(24)))
                        .foregroundStyle(vm.boostScrollsUsed < 5 && vm.boostScrollsUsed < vm.boostScrollCount ? Color.brandBlue : Color.rdlMetin.opacity(0.2))
                }
                .disabled(vm.boostScrollsUsed >= 5 || vm.boostScrollsUsed >= vm.boostScrollCount)
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlCukur(0.3))
            )
        }
    }

    // MARK: - Refine Fire Section

    private func refineFireSection(preview: RefinementPreviewResponse) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // i18n:[K] — MEKANİK ADI. `RefineMaster` kanonik item, "REFINE FIRE"
                // onun eylemi; ikisi de F3.1 [K] listesinde.
                Text(AppLocale.t("forge.refineFire"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.bolum)

            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: vm.isRefineMasterExempt ? "checkmark.circle.fill" : (vm.refineMasterSufficient ? "checkmark.circle.fill" : "xmark.circle.fill"))
                    .font(.system(size: normalize(20)))
                    .foregroundStyle(vm.isRefineMasterExempt || vm.refineMasterSufficient ? Color.brandCyan : Color.brandRed)

                if vm.isRefineMasterExempt {
                    Text(LocalizedStringKey("forge.rfm.exempt"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.brandCyan)
                } else if vm.refineMasterSufficient {
                    (Text(verbatim: "\(vm.refineMasterAdi) +\(vm.refineMasterLevel) ") + Text(LocalizedStringKey("forge.rfm.sufficient")))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.brandCyan)
                } else if vm.hasRefineMaster {
                    (Text(LocalizedStringKey("forge.rfm.insufficient")) + Text(verbatim: " · \(vm.refineMasterAdi) +\(preview.refineFireRequired)"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.brandRed)
                } else {
                    Text(LocalizedStringKey("forge.rfm.required"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.brandRed)
                }
            }
            .padding(normalizeWidth(12))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
            //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
            //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
            //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
            .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
        }
    }

    // MARK: - Forge Button

    /// User-facing reason the Forge button is disabled. Returns nil when
    /// the button is enabled (canForge=true) so we don't render a hint.
    private var disabledReason: String? {
        guard !vm.canForge else { return nil }
        if vm.isForging { return nil }
        guard vm.selectedItem != nil else { return AppLocale.t("forge.selectItem") }
        // Primal Ancient guard — explain the cap before the user spends
        // resources trying to refine an already-max item.
        if vm.isAtMaxLevel {
            return AppLocale.t("forge.status.maxLevel")
        }
        if !vm.refineMasterSufficient && !vm.isRefineMasterExempt {
            if vm.hasRefineMaster {
                return String(format: AppLocale.t("forge.status.rmRequired.owned"),
                              vm.refineMasterRequired, vm.refineMasterLevel)
            } else {
                return String(format: AppLocale.t("forge.status.rmRequired.none"),
                              vm.refineMasterRequired)
            }
        }
        if vm.useCopyScroll {
            return vm.copyScrollCount == 0
                ? AppLocale.t("forge.status.scroll.out")
                : AppLocale.t("forge.status.scroll.ready")
        }
        if vm.selectedSacrifice == nil {
            return AppLocale.t("forge.status.pickSacrifice")
        }
        return nil
    }

    private var forgeButton: some View {
        VStack(spacing: normalizeHeight(6)) {
            Button {
                // 🔴 OYUNUN EN AĞIR EYLEMİ SESSİZDİ (2026-08-23 ölçümü).
                // `ForgeAnimationOverlay` SONUCU duyuluyor ama dokunuşun
                // kendisi hiçbir şey söylemiyordu — oyuncu Gold + scroll
                // harcayıp bir şey olup olmadığını ancak tören başlayınca
                // anlıyordu. Üç duyu yasası: eylem ANINDA cevap verir.
                hapticFeedback()
                vm.forge()
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    if vm.isForging {
                        ProgressView()
                            .tint(Color.rdlMetin)
                    } else {
                        Image(systemName: "flame.fill")
                        // i18n:[K] — ÖZELLİK ADI (glossary_naming: Quantum · Forge).
                        Text(AppLocale.t("forge.quantumReforge.caps"))
                    }
                }
                .font(.inter(normalize(16), weight: .black))
                .foregroundStyle(Color.rdlMetin)
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(16))
                .background(
                    Group {
                        if vm.canForge {
                            LinearGradient(
                                colors: [Color.brandCyan, Color.brandBlue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        } else {
                            // Jenerik gri RDL dışıydı — token tabanlı disabled.
                            Color.rdlMetin.opacity(0.15)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
                .shadow(color: vm.canForge ? Color.brandCyan.glowShadow() : .clear, radius: 12)
            }
            // Plan §53 + P10 — Quantum Forge primer para CTA'sı: press
            // fiziği + bırakışta tek sheen (PrimaryCTAStyle, RDL ladder).
            .buttonStyle(PrimaryCTAStyle())
            .disabled(!vm.canForge)

            // Disabled-reason hint — explains WHY the button is disabled
            // so the player isn't left guessing (RefineMaster missing,
            // sacrifice not picked, etc.).
            if let reason = disabledReason {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: normalize(10), weight: .semibold))
                    Text(reason)
                        .font(.inter(normalize(11), weight: .semibold))
                }
                .foregroundStyle(Color.rdlSoluk)
                .padding(.horizontal, normalizeWidth(8))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, normalizeHeight(8))
    }

    // MARK: - Item Picker Sheet

    private var itemPickerSheet: some View {
        VStack(spacing: 0) {
            Text(LocalizedStringKey("forge.sheet.selectItem"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            if vm.refinableItems.isEmpty && !vm.isLoading {
                // Backend ITEM_BLUEPRINTS sadece master + utility item'larını
                // refineable kabul ediyor (cosmetic ITM_xxx'ler refineable
                // değil). User'a NEDEN boş gözüktüğünü ve nasıl reach
                // edeceğini açıkla.
                VStack(spacing: normalizeHeight(12)) {
                    Spacer()

                    Image(systemName: "wand.and.stars")
                        .font(.system(size: normalize(32), weight: .light))
                        .foregroundStyle(Color.rdlSolukIkincil)

                    Text(LocalizedStringKey("forge.empty.items.title"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))

                    Text(LocalizedStringKey("forge.empty.items.reason"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(24))

                    Text(LocalizedStringKey("forge.empty.items.how"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(32))

                    Spacer()
                }
            } else {
                ScrollView(showsIndicators: false) {
                    SKOrsSeciciKancasi(secili: $skSecili)   // M2 I3-a K1 — SK klavye/Master satırları CH listesinin üstünde
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(vm.refinableItems) { item in
                            Button {
                                hapticFeedback()
                                vm.selectItem(item)
                                showItemPicker = false
                            } label: {
                                itemRow(item: item)
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // MARK: - Sacrifice Picker Sheet

    private var sacrificePickerSheet: some View {
        VStack(spacing: 0) {
            Text(LocalizedStringKey("forge.sheet.selectSacrifice"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            if vm.sacrificeCandidates.isEmpty {
                // Backend rules (refinement.service.ts getSacrificeCandidates):
                //   Standard target:    same itemId, EXACT same level
                //   Paragon/Ancient/Primal target at tier-floor (e.g. Paragon
                //                       +0, Ancient +0): only same level
                //                       (floor == current → single option)
                //   Paragon/Ancient/Primal target above floor: tier-floor
                //                       (no bonus) OR same level (+50%)
                // Boş gözükmesi user'a NEDEN olduğunu net açıklasın — copy
                // duplication ("Ancient +0 OR Ancient +0") yok.
                VStack(spacing: normalizeHeight(12)) {
                    Spacer()

                    Image(systemName: "scribble.variable")
                        .font(.system(size: normalize(32), weight: .light))
                        .foregroundStyle(Color.rdlSolukIkincil)

                    Text(LocalizedStringKey("forge.empty.sacrifice.title"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))

                    if let target = vm.selectedItem {
                        Text(sacrificeNeedCopy(for: target))
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(Color.rdlSoluk)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, normalizeWidth(24))
                    }

                    if vm.isCopyScrollAllowed && vm.copyScrollCount > 0 && !vm.useCopyScroll {
                        // Actionable alternative — single tap dismisses
                        // picker and toggles Copy Scroll on the main page.
                        Button {
                            SFXManager.shared.haptic(.selectionChange)
                            vm.toggleCopyScroll()
                            showSacrificePicker = false
                        } label: {
                            HStack(spacing: normalizeWidth(8)) {
                                Image(systemName: "scroll.fill")
                                    .font(.system(size: normalize(13), weight: .semibold))
                                (Text(LocalizedStringKey("forge.copyscroll.use")) + Text(verbatim: " · \(vm.copyScrollCount)"))
                                    .font(.inter(normalize(12), weight: .black))
                                    .tracking(0.5)
                            }
                            .foregroundStyle(Color.rdlVurguUstu)
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                Capsule()
                                    .fill(Color.brandCyan)
                            )
                        }
                        .buttonStyle(LFAPressStyle())
                        .padding(.top, normalizeHeight(4))
                    } else if vm.isCopyScrollAllowed && vm.copyScrollCount == 0 {
                        // ADIM-6 [57] — kaynak metni kısaldı + mağaza köprüsü:
                        // scroll'suz oyuncu kaynağa TEK dokunuşta gider.
                        VStack(spacing: normalizeHeight(8)) {
                            Text(AppLocale.t("forge.scroll.source"))
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)
                                .multilineTextAlignment(.center)
                            Button {
                                hapticFeedback()
                                router.pushPurchase(tab: .subscriptions)
                            } label: {
                                Text(AppLocale.t("forge.scroll.openPlans"))
                                    .rdlYazi(.bolum)
                                    .foregroundStyle(Color.brandCyan)
                                    .padding(.horizontal, normalizeWidth(12))
                                    .padding(.vertical, normalizeHeight(6))
                                    .overlay(Capsule().strokeBorder(Color.brandCyan.opacity(0.4), lineWidth: 1))
                                    .skTekSatir()
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                        .padding(.horizontal, normalizeWidth(24))
                    }

                    Spacer()
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(vm.sacrificeCandidates) { candidate in
                            let isEqualLevel = candidate.level == vm.selectedItem?.level
                            let isSameStack = candidate.id == vm.selectedItem?.id
                            Button {
                                hapticFeedback()
                                vm.selectedSacrifice = candidate
                                showSacrificePicker = false
                            } label: {
                                HStack(spacing: normalizeWidth(12)) {
                                    itemRow(item: candidate)

                                    VStack(alignment: .trailing, spacing: 2) {
                                        if isEqualLevel {
                                            // Equal-level → +50% bonus chip
                                            Text(verbatim: SKSayi.yuzde(50, dil: AppLocale.paraDili, hane: 0))   // EN +50% · TR +%50
                                                .font(.inter(normalize(10), weight: .black))
                                                .foregroundStyle(Color.rdlAltinMetin)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .brandChipBackground(accent: Color.brandGold)
                                        } else {
                                            // Tier-floor → no bonus, but valid.
                                            Text(LocalizedStringKey("forge.badge.tierFloor"))
                                                .font(.inter(normalize(9), weight: .black))
                                                .foregroundStyle(Color.brandMuted)
                                                .tracking(0.5)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .brandChipBackground(accent: Color.brandMuted)
                                        }

                                        if isSameStack {
                                            // Same-stack candidate (qty >= 2):
                                            // user'a "ayrı item değil, aynı
                                            // stack'ten 1 adet" iletmek için.
                                            Text(LocalizedStringKey("forge.badge.sameStack"))
                                                .font(.inter(normalize(8), weight: .black))
                                                .foregroundStyle(Color.tierAncient)
                                                .tracking(0.5)
                                                .padding(.horizontal, 4)
                                                .padding(.vertical, 2)
                                                .brandChipBackground(accent: Color.tierAncient)
                                        }
                                    }
                                }
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // MARK: - Sacrifice Need Copy
    // Backend `acceptableSacrificeLevels` mantığını mirror'la → empty
    // state user'a NEDEN boş gözüktüğünü "Ancient +0 OR Ancient +0" gibi
    // duplicate copy olmadan açıklasın. Floor-target durumunda tek seçenek
    // gösterilir, normal Paragon+ durumunda iki seçenek "OR" ile gösterilir.

    private func sacrificeNeedCopy(for target: UserItem) -> String {
        let info = TierDisplayInfo.from(internalLevel: target.level)
        let displayLvl = info.displayLevel ?? 0
        let tierName = info.prefix.isEmpty ? "Standard" : info.prefix
        let baseName = target.name

        // Standard: only same level (display name has no prefix at +0)
        if info.tier == .standard {
            let levelTag = displayLvl == 0 ? "Standard +0" : "Standard +\(displayLvl)"
            return String(format: AppLocale.t("forge.need.standard"), levelTag, baseName)
        }

        // Tier-floor target (Paragon +0, Ancient +0, Primal): single option
        if displayLvl == 0 {
            return String(format: AppLocale.t("forge.need.tierFloor"), tierName, baseName)
        }

        // Above tier-floor: two options (floor without bonus / same level +50%)
        return String(format: AppLocale.t("forge.need.twoOptions"),
                      tierName, tierName, displayLvl, baseName)
    }

    // MARK: - Shared Item Row

    private func itemRow(item: UserItem) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            TierFrameView(tier: item.tierInfo.tier, size: .small) {
                ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.displayName)
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                (Text(LocalizedStringKey("forge.qty")) + Text(verbatim: " " + formattedQuantity(item.availableQuantity, dil: AppLocale.paraDili)))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: normalize(12)))
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        .padding(normalizeWidth(12))
        // 🔴 KENAR ARTIK KARTIN — VIP'İN DİLİ (2026-09-15 · hüküm 21.230)
        //    Satır bir EŞYAYI gösteriyor; ikonu zaten `TierFrameView(tier:)`
        //    ile kademesinin rengini taşıyor, kabı taşımıyordu.
        .cardStyle(
            cornerRadius: normalize(12),
            accent: item.tierInfo.tier.frameBorderColor
        )
    }
}
