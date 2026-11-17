//
//  Inventory.swift
//  CryptoHighway
//
//  Inventory hub with tier filtering + actionable empty state +
//  tap-to-detail. The previous version showed plain text "No Items Yet"
//  with no path forward — Plan §29 onboarding gap fix.
//

import SwiftUI

struct Inventory: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var selectedFilter: TierFilter = .all
    @State private var detailItem: UserItem? = nil
    // ANLATIM ADIM 7 — envanter turu (auto-start; motorun kendi tek-atış
    // kilidi var: isDone → bir daha başlamaz).
    @EnvironmentObject var coachmark: TutorialCoordinator
    // K5 — tier merdiveni rehberi (summaryHeader ⓘ → TierSystemTutorialView).
    @State private var showTierGuide = false
    // F21.6 (2026-09-10) — ENVANTER HARİTASI deposu: düşük frekanslı, TTL'li
    // okuma (`fetchIfStale` deseni). Kartlar SUNUCUDAN gelir; iOS kanal
    // listesi KURMAZ (`Model/EnvanterHaritasi.swift` başlığı).
    @StateObject private var harita = EnvanterHaritasiStore()

    // 2026-07-21 — Koleksiyon presence (MLBB koleksiyon bağı): kuşanılan
    // doktrin envanteri "aydınlatır". Kuşanılmamışsa nötr/sessiz — mevcut
    // görsel birebir korunur. One-shot giriş; repeatForever yok.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var entered = false

    /// Takılı doktrin (main). Kuşanılmamışsa nil → tüm presence sessiz.
    private var wornSet: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    /// Header/başlık aksanı — kuşanılmamışsa nötr (brandCyan birebir korunur).
    private var wornAccent: Color? { wornSet?.accent }

    /// Bir item kodunun ait olduğu kimlik hattı imza rengi — hiçbir hatta
    /// değilse nil. MLBB: sahip olunan parça kendi imza renginde parlar.
    private func lineAccent(for code: String) -> Color? {
        IdentitySet.allCases.first { $0.codes.contains(code) }?.accent
    }

    enum TierFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case standard = "Standard"
        case paragon = "Paragon"
        case ancient = "Ancient"
        case primal = "Primal"
        case master = "Masters"

        var id: String { rawValue }

        /// Vitrin-1 — çift kaynak kapatıldı: chip rengi tier'ın kanonik
        /// nameColor token'ından türer (Inventory kendi hex'ini taşımaz).
        /// Görsel parite: eski hex'ler zaten nameColor aileleriydi.
        var color: Color {
            switch self {
            case .all, .standard: return Color.brandMuted
            case .paragon:  return ItemTier.paragon.nameColor
            case .ancient:  return ItemTier.ancient.nameColor
            case .primal:   return ItemTier.primalAncient.nameColor
            case .master:   return Color.brandGold
            }
        }
    }

    private var filteredItems: [UserItem] {
        let items = userVM.userItems.filter { $0.quantity > 0 }
        switch selectedFilter {
        case .all:
            return items
        case .standard:
            return items.filter { $0.tierInfo.tier == .standard }
        case .paragon:
            return items.filter { $0.tierInfo.tier == .paragon }
        case .ancient:
            return items.filter { $0.tierInfo.tier == .ancient }
        case .primal:
            return items.filter { $0.tierInfo.tier == .primalAncient }
        case .master:
            return items.filter { $0.itemCode.hasSuffix("_MASTER") }
        }
    }

    private var totalCount: Int {
        userVM.userItems.reduce(0) { $0 + $1.quantity }
    }

    // Görsel tur 2026-08 — özet sayacı verbatim EN interpolasyondu ("99 shown
    // · N total"): TR başlık ("ENVANTER") altında EN kelime + ayraçsız ham
    // sayı. Kalıp lokalize (value: EN fallback), sayı yüzey diline göre
    // gruplanır. ZeroLaw glifi ("NOT YET") korunan EN — kalıba parametre girer.
    private func groupedCount(_ n: Int) -> String {
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = LanguageManager.shared.locale
        return nf.string(from: NSNumber(value: n)) ?? "\(n)"
    }

    /// 🔴 İKİ FARKLI BİRİM TEK CÜMLEDE (2026-09-13, `karne/probe/inventory.png`).
    ///
    /// Satır "100 shown · 16,861 total" diyordu. Soldaki sayı KART (satır)
    /// sayısı, sağdaki PARÇA (adet) toplamıydı — "shown/total" kalıbı ikisini
    /// bir ORAN gibi okutuyordu: *"16.861 şeyimin 100'ünü görüyorum."*
    ///
    /// İki ayrı kusurdu ve ikisi de kapandı:
    ///   ① Liste gerçekten KIRPIKTI (sayfa 2 hiç istenmiyordu) —
    ///      `UserRepository.sayfalariYuru`. Ölçüm: 100 → 139 satır,
    ///      16.861 → 1.066.282 parça.
    ///   ② Cümle artık BİRİMLERİ SÖYLÜYOR: "139 relics · 1,066,282 items held".
    ///      "relic" icat edilmiş bir kelime değil — boş durum zaten onu
    ///      kullanıyor ("your first relic awaits").
    private var summaryCountText: String {
        if totalCount > 0 {
            if filteredItems.count > 0 {
                return AppLocale.plural("inventory.summary.count",
                                        groupedCount(filteredItems.count), groupedCount(totalCount),
                                        filteredItems.count, totalCount)
            }
            return AppLocale.plural("inventory.summary.emptyTier",
                                    ZeroLaw.notYet, groupedCount(totalCount), totalCount)
        }
        return String(
            format: AppLocale.t("inventory.summary.empty", value: "%@ — your first relic awaits"),
            ZeroLaw.notYet
        )
    }

    // MARK: - Vitrin-1: tier ağırlık sıralaması (Diablo hiyerarşisi)

    /// ForEach kimliği için struct (tuple element keypath desteklenmez).
    private struct TierSection: Identifiable {
        let tier: ItemTier
        let items: [UserItem]
        var id: String { tier.rawValue }
    }

    /// En ağır tier en üstte durur; aynı tier içinde yüksek level önce
    /// (sicil kıdemi). Filtre seçiliyken doğal olarak tek bölüm kalır.
    private var tierSections: [TierSection] {
        let order: [ItemTier] = [.primalAncient, .ancient, .paragon, .standard]
        return order.compactMap { tier in
            let group = filteredItems
                .filter { $0.tierInfo.tier == tier }
                .sorted { $0.level > $1.level }
            return group.isEmpty ? nil : TierSection(tier: tier, items: group)
        }
    }

    private func tierHeading(_ tier: ItemTier) -> String {
        switch tier {
        case .standard:      return "STANDARD"
        case .paragon:       return "PARAGON"
        case .ancient:       return "ANCIENT"
        case .primalAncient: return "PRIMAL ANCIENT"
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser scaffolding.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // HUD title strip
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                        .shadow(color: Color.brandCyan.glowShadow(), radius: normalize(3))
                    Text("INVENTORY")
                        .foregroundStyle(Color.brandCyan)
                        .rdlYazi(.bolum)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))
                .padding(.bottom, normalizeHeight(4))
                // Koleksiyon presence — kuşanılıysa başlık hafifçe belirir
                // (one-shot); kuşanılmamışsa sabit/nötr (mevcut davranış).
                .opacity(wornSet == nil ? 1 : (entered ? 1 : 0))
                .offset(y: wornSet == nil ? 0 : (entered ? 0 : normalizeHeight(-4)))

                if userVM.isLoading && userVM.userItems.isEmpty {
                    Spacer()
                    ProgressView().tint(Color.rdlAmberCH)
                    Spacer()
                } else if userVM.userItems.isEmpty {
                    // İÇ-A1 (2026-09-04) — CODEX KAPISI. Boş envanter yalnız
                    // "ilk relic seni bekliyor" kartını basıyordu; CODEX ve
                    // kilitli katalog `itemList`in içindeydi — sıfır item'lı
                    // oyuncu koleksiyonun bütününü HİÇ görmüyordu. Aynı dil,
                    // aynı bölümler, tek desen: kart üstte, altında kataloğun
                    // tamamı. Coachmark turu boş durumda DURUR (onAppear
                    // guard'ı — anchor yok, tur boşluğa spot açamaz).
                    ScrollView {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            inventoryEmptyState
                            codexSection
                            remainingCatalogSection  // F21.6 — harita; düşüşte kilitli ızgara
                        }
                        .padding(.top, normalizeHeight(4))
                        .padding(.bottom, normalizeHeight(RDLOlcu.altBarPayi))
                    }
                } else {
                    summaryHeader
                    filterChips
                        .coachmarkAnchor("inventory.filters")
                    itemList
                }
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async { userVM.getUserItems() }
            // İ3 — düşük frekanslı, TTL'li: `fetchIfStale` deseni
            // (`PulseLedger`/`CosmeticViewModel` emsali).
            userVM.getItemCatalogIfStale()
            // F21.6 — harita da aynı ritimle okunur (5 dk TTL; düşüş dürüst).
            harita.oku()
            if !entered {
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { entered = true }
            }
            // ADIM 7 — envanter turu: yalnız DOLU envanterde (boş durumda
            // anchor'lar render olmaz; tur boşluğa spotlight açamaz). Motorun
            // tek-atış kilidi tekrarları keser.
            if !userVM.userItems.isEmpty {
                coachmark.startIfNeeded(.inventory)
            }
        }
        // Vitrin-1 — MLBB skin vitrini: satıra tık TAM EKRAN SAHNE açar
        // (ItemStageView; tek-atış sahne girişi, kendi kapatma tuşu).
        // Emsal desen: DojoGateView fullScreenCover(item:).
        .fullScreenCover(item: $detailItem) { item in
            ItemStageView(item: item)
        }
        .pageTitle(AppLocale.t("page.inventory"))
    }

    // MARK: - Summary Header

    private var summaryHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                // Görsel tur 2026-08 — "INVENTORY/ENVANTER" ~80px arayla iki
                // kez basılıyordu (HUD başlık + bu eyebrow); eyebrow bilgi
                // taşıyan etikete çevrildi.
                Text(AppLocale.t("inventory.summary.eyebrow", value: "COLLECTION"))
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(Color.rdlSoluk)
                    .tracking(1.5)
                // ZERO LAW (Doktrin 2. Kural) — "0 shown" basılmaz. Filtre boşsa
                // ya da envanter hiç başlamadıysa kelime konuşur; gerçek toplam
                // korunur (veri uydurulmaz, yalnız sıfır glifi kaldırılır).
                Text(summaryCountText)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
            }
            Spacer()
            // K5 (Adım 5) — TIER KÖPRÜSÜ: "Ancient +1 Keyboard" bağlamsız
            // basılıyordu; TierSystemTutorialView VAR ama yalnız TutorialHub'ın
            // derinliğindeydi (dosyanın kendi yorumu boşluğu itiraf ediyor).
            // Merdivenin anlatımı artık merdivenin YAŞADIĞI yerden tek dokunuş.
            RDLInfoButton(accessibility: AppLocale.t("inventory.tiers.a11y")) {
                showTierGuide = true
            }
        }
        .sheet(isPresented: $showTierGuide) {
            TierSystemTutorialView(onOpenForge: {
                // Sheet inerken atılan push yutulabiliyor — kapanış bitince.
                showTierGuide = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    router.pushQuantumForge()
                }
            })
        }
        .coachmarkAnchor("inventory.summary")
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(8))
    }

    // MARK: - Filter Chips

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                ForEach(TierFilter.allCases) { filter in
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        withAnimation(RDLMotion.honest(.easeOut(duration: 0.18))) {
                            selectedFilter = filter
                        }
                    } label: {
                        let isSelected = selectedFilter == filter
                        // Onay 287 G15 (8a): «All» süzgeç rolü → tablo («Tümü»); kademe adları (KARAR 69) EN kalır.
                        Text(filter == .all ? AppLocale.t("All") : filter.rawValue)
                            .font(.inter(normalize(12), weight: isSelected ? .black : .semibold))
                            .foregroundStyle(isSelected ? Color.rdlZemin : filter.color)
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                Capsule()
                                    .fill(isSelected ? filter.color : filter.color.opacity(0.12))
                            )
                            .skTekSatir()
                    }
                    .buttonStyle(LFAPressStyle())
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .padding(.bottom, normalizeHeight(12))
    }

    // MARK: - Item List

    private var itemList: some View {
        // İÇ-A1 (2026-09-04) — ScrollView dalların DIŞINA çıktı: CODEX ve
        // kilitli katalog artık tier süzgeci boş dönse de görünür
        // (koleksiyonun bütünü bir filtreye bağlı değil). Tek desen: baş
        // (kart ya da liste) + kuyruk (codexSection · remainingCatalogSection).
        ScrollView {
            LazyVStack(spacing: normalizeHeight(8)) {
                if filteredItems.isEmpty {
                    VStack(spacing: normalizeHeight(8)) {
                        Image(systemName: "tray")
                            .font(.system(size: normalize(32), weight: .light))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        Text(AppLocale.t("inventory.filter.empty.title", selectedFilter.rawValue))
                            .font(.inter(normalize(14), weight: .semibold))
                            .foregroundStyle(Color.rdlSoluk)
                        Text(AppLocale.t("inventory.filter.empty.body"))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(24))
                        // E-10 — şablonun dördüncü ayağı: İLERLETEN buton
                        // (glif → başlık → sebep → CTA; altın standart kapsül).
                        Button {
                            hapticFeedback()
                            router.pushLFA()
                        } label: {
                            Text(AppLocale.t("empty.cta.openLFA"))
                                .font(.inter(normalize(13), weight: .black))
                                .foregroundStyle(Color.rdlVurguUstu)
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.vertical, normalizeHeight(12))
                                .background(Capsule().fill(Color.brandCyan))
                                .skTekSatir()
                        }
                        .buttonStyle(LFAPressStyle())
                        .padding(.top, normalizeHeight(6))
                    }
                    // Spacer'lar gitti: ScrollView içinde ortalamazlar,
                    // kartın altında artık CODEX var.
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(24))
                } else {
                    ForEach(tierSections) { section in
                        // Vitrin-1 — tier eşiği (Diablo ağırlığı): ağır
                        // olan üstte durur; monospaced mühür başlığı +
                        // tier hairline (RDL). Statik, animasyonsuz.
                        HStack(spacing: normalizeWidth(6)) {
                            Rectangle()
                                .fill(section.tier.frameBorderColor.opacity(0.6))
                                .frame(width: normalizeWidth(3), height: normalize(10))
                            Text(tierHeading(section.tier))
                                .foregroundStyle(section.tier.nameColor.opacity(0.85))
                                .rdlYazi(.satir)
                            Text("· \(section.items.count)")
                                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                                .foregroundStyle(Color.rdlSolukIkincil)
                            Rectangle()
                                .fill(section.tier.frameBorderColor.opacity(0.25))
                                .frame(height: 0.5)
                        }
                        .padding(.horizontal, normalizeWidth(20))
                        .padding(.top, normalizeHeight(8))

                        ForEach(section.items) { item in
                            Button {
                                hapticFeedback()
                                // Vitrin-1 — metin sheet'i değil TAM EKRAN
                                // SAHNE (bağ kurulacak kadar derin sergi).
                                detailItem = item
                            } label: {
                                InventoryPageItem(
                                    imageName: item.imageUrl,
                                    quantity: item.quantity,
                                    title: item.name,
                                    description: item.description,
                                    tierInfo: item.tierInfo,
                                    itemCode: item.itemCode,
                                    gilded: item.isGilded,
                                    masteryCount: item.masteryCount,
                                    isNew: RelicTime.isFreshForge(item.createdAt),
                                    // Köken mührü — sunucunun kazanım izi,
                                    // olduğu gibi. İstemci burada değer
                                    // ÜRETMEZ, yalnız yankılar.
                                    acquisition: item.acquisition
                                )
                            }
                            .buttonStyle(LFAPressStyle())
                            // Koleksiyon imza vurgusu — doktrin kuşanılıyken
                            // sahip olunan kimlik parçası kendi imza renginde
                            // hafifçe parlar (MLBB). Kuşanılmamışsa/kimlik-dışı
                            // item'da .clear → sessiz. Salt katman.
                            .shadow(
                                color: wornSet != nil
                                    ? (lineAccent(for: item.itemCode)?.glowShadow() ?? .clear)
                                    : .clear,
                                radius: normalize(4)
                            )
                            // ÖLÇÜM KAYDI (DEBUG-only, Blok 139) — `-uiProbe inventory
                            // -probeAction inventory.item.<KOD>`: satırın kendi eylemi
                            // (eşya sahnesi), mono bandın EN/TR karesi için.
                            .probeEylem("inventory.item." + item.itemCode) { detailItem = item }
                        }
                    }
                }

                // Dalga 4 P6 — CODEX: koleksiyonun bütünü (Diablo
                // set sayfası gestalt'ı). Sahip olunmayan yalnız
                // silüettir — dürüst eksiklik, sahte kıtlık değil.
                // İÇ-A1 (2026-09-04): kuyruk dalların DIŞINDA — süzgeç
                // boş dönünce de basılır.
                codexSection             // İÇ-A1 kuyruğu
                // İ3 (2026-08-24) — CODEX yalnız 3 doktrin setini (15
                // kalem) kapsıyordu; ölçüldü: medyan oyuncu kataloğun
                // %24'ünü görüyordu (10/41), kalanı hiçbir yerde
                // adı geçmiyordu. Aynı dil, tam kapsam.
                remainingCatalogSection  // İÇ-A1 kuyruğu · F21.6 — harita; düşüşte kilitli ızgara
            }
            .padding(.top, normalizeHeight(4))
            .padding(.bottom, normalizeHeight(RDLOlcu.altBarPayi))
        }
    }

    // MARK: - CODEX (Dalga 4 P6 — kimlik hattı koleksiyon gestalt'ı)

    private var codexSection: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(AppLocale.t("etiket.codex"))
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.bolum)
                .padding(.top, normalizeHeight(20))

            ForEach(IdentitySet.allCases, id: \.rawValue) { set in
                codexRow(set)
            }
        }
        .padding(.horizontal, normalizeWidth(4))
    }

    @ViewBuilder
    private func codexRow(_ set: IdentitySet) -> some View {
        let ownedItems = userVM.userItems.filter { $0.quantity > 0 }
        let ownedCodes = Set(ownedItems.map(\.itemCode))
        let complete = set.isComplete(in: userVM.userItems)
        // İÇ-A2 (2026-09-04) — YALDIZ SAYACI: set içindeki yaldızlı relic
        // adedi. `gildedAt` kazanılır ve geri alınmaz; satılmaz. Eşik
        // burada YAZILMAZ (tek kopya ItemStageView) — yalnız yıldız + adet.
        let setGilded = ownedItems.filter { set.codes.contains($0.itemCode) && $0.isGilded }.count

        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(set.rawValue.buyukHarf(.kod))   // set adı (bushido) Latin harfli özel ad: TR yereli BUSHİDO yapardı
                    .foregroundStyle(set.accent)
                    .rdlYazi(.satir)
                if complete {
                    // Unvan — altın yalnız beşi de kazanılmışsa (`isProven`, tur 14).
                    let kanitli = set.isProven(in: userVM.userItems)
                    Text(set.title)
                        .rdlYazi(.satir)
                        .foregroundStyle(kanitli ? Color.inkOnGold : set.accent)
                        .padding(.horizontal, normalizeWidth(4))
                        .padding(.vertical, 2)
                        .background(Capsule().fill(kanitli ? Color.brandGold : set.accent.opacity(0.12)))
                        .skTekSatir()
                }
                Spacer()
                // ZERO LAW — CODEX satırı hiç toplanmamışta "0/5" yerine hedef.
                let setOwned = set.codes.filter { ownedCodes.contains($0) }.count
                Text(setOwned > 0 ? "\(setOwned)/\(set.codes.count)" : ZeroLaw.toTarget(set.codes.count))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
                // ZERO LAW — "★ 0/5" basılmaz; yaldız yoksa sayaç sessiz.
                // brandGold yıldız = ItemIcon köşe yıldızıyla aynı kanon
                // (kazanılan dil), InventoryPageItem mühür fontuyla aynı sınıf.
                if setGilded > 0 {
                    HStack(spacing: 2) {
                        Image(systemName: "star.fill")
                            .font(.system(size: normalize(7), weight: .black))
                        Text("\(setGilded)/\(set.codes.count)")
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    }
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.85))
                }
            }

            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                ForEach(set.codes, id: \.self) { code in
                    if let owned = ownedItems.first(where: { $0.itemCode == code }) {
                        ItemIcon(
                            itemCode: code,
                            imageUrl: nil,
                            size: normalize(40),
                            tier: owned.tierInfo.tier,
                            gilded: owned.isGilded
                        )
                    } else {
                        // E-10 (2026-08-14) — ESKİ YORUM BAYATTI: "DROP-ONLY,
                        // Caravan Coming Soon" diyordu; oyuncu pazarı CANLI ve
                        // relic'ler oyuncular arası LİSTELENEBİLİR (CreateStoreItem
                        // filtresi kimlik itemlarını dışlamaz). İki yol da GERÇEK:
                        // dōjō'da kazan YA DA Terminal pazarından al. Tek butona
                        // tek yol sıkıştırmak ikinci gerçeği gizlerdi → Menu
                        // (state'siz iki-seçenek; sahte satın-alma yolu değil,
                        // oyuncu pazarı).
                        Menu {
                            Button {
                                hapticFeedback()
                                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                router.pushLFA()
                            } label: {
                                Label(AppLocale.t("inventory.unforged.winLfa"), systemImage: "scope")
                            }
                            Button {
                                hapticFeedback()
                                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                router.pushTerminalCaravan()
                            } label: {
                                Label(AppLocale.t("inventory.unforged.findMarket"), systemImage: "cart")
                            }
                        } label: {
                            VStack(spacing: 2) {
                                ItemIcon(itemCode: code, imageUrl: nil, size: normalize(40))
                                    .opacity(0.12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: normalize(8))
                                            .stroke(
                                                set.accent.opacity(0.25),
                                                style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                                            )
                                    )
                                // 🔴 OKUNMAYAN ETİKET HİÇBİR DURUMU ADLANDIRMAZ (21.253)
                                //    Ölçüm: 6pt · beyaz α=0.25 → kontrast 2.18 (WCAG 4.5 ister)
                                //    ve gömülü İngilizce. 6 punto alfabede AYKIRI (2092 içinde 4).
                                //    Kilitlilik sinyalini ÜSTTEKİ İKON taşıyor (opacity 0.12 +
                                //    kesikli çerçeve); etiketin işi durumu ADLANDIRMAK.
                                //    ⇒ nesne hayalet KALIR, adı OKUNUR. α=0.5 → 5.30.
                                Text(AppLocale.t("item.unforged"))
                                    .font(.system(size: normalize(7), weight: .bold, design: .monospaced))
                                    .foregroundStyle(Color.rdlSoluk)
                                    .tracking(0.5)
                            }
                        }
                        .buttonStyle(LFAPressStyle())
                    }
                }
                Spacer(minLength: 0)
            }

            // Devre durumu — tam set kesintisiz, eksikte kesikli (P6 dili).
            IdentityCircuitLine()
                .stroke(
                    complete ? set.accent.opacity(0.25) : Color.rdlMetin.opacity(0.12),
                    style: StrokeStyle(lineWidth: 1, dash: complete ? [] : [2, 3])
                )
                .frame(height: 1)

            // LINE DEPTH (21.6 · hat-ocagi, 2026-09-10) — koleksiyon ekseninin
            // yanına YATIRIM ekseni: hattın zincir toplamı → düğüm → kademe,
            // tavan streak'ten. Yeni ekran AÇILMAZ (0 dokunuş; katkı listesi
            // tek dokunuşla yerinde açılır). Hareket YOK (ölçüm borcu, taban
            // kırmızı). Nöbet: tools/numbers/hat_ocagi_guard.py Y8.
            LineDepthRail(hat: set, items: userVM.userItems)

            // Edinme köprüsü — DÜRÜST kaynak + yakınlık. Eksik sette silüetler
            // LFA drop'undan gelir (doğrulanmış tek gerçek kaynak; sahte
            // satın-alma yolu YOK). 3-4/5'te CharacterHeroCard köprü diliyle
            // birebir tutarlı eşik-yakınlığı; <3/5'te nötr keşif. accent
            // (kazanılmamış → brandGold DEĞİL). Tek-atış, statik, repeatForever
            // yok. Silüet dolduğunda mevcut SetCompletionHost töreni ateşlenir.
            if !complete {
                let remaining = set.codes.filter { !ownedCodes.contains($0) }.count
                let nearing = (set.codes.count - remaining) >= 3
                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    router.pushLFA()
                } label: {
                    HStack(spacing: normalizeWidth(4)) {
                        Text(nearing
                             ? AppLocale.plural("relic.bridge", remaining, set.title)
                             : AppLocale.t("inventory.origin.line"))
                            .foregroundStyle(set.accent.opacity(nearing ? 0.9 : 0.55))
                            .rdlYazi(.satir)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(7), weight: .bold))
                            .foregroundStyle(set.accent.opacity(0.5))
                    }
                    .padding(.top, normalizeHeight(2))
                    .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(.vertical, normalizeHeight(4))
    }

    // MARK: - HARİTA (F21.6, 2026-09-10) — kataloğun yerine; düşüşte katalog

    /// Sarf kodları — `itemCatalog`tan TÜRETİLİR; GOLD/scroll literali YOK.
    /// Evren kuralı `HaritaBolumuHesap.evren` (doktrin + sarf dışarıda).
    private var sarfKodlari: Set<String> {
        Set(userVM.itemCatalog.filter(\.consumable).map(\.itemCode))
    }

    /// KALAN KATALOG = HARİTA. Okunduysa harita (kanallar sunucudan, sahip
    /// olunmayan kart şartını söyler); okunamadıysa eski kilitli ızgara + bunu
    /// SÖYLEYEN not. Düşüş dürüsttür, sessiz değil (`EnvanterHaritasiStore`).
    /// Ad korundu: `kilitli_vitrin_guard` iki kapıyı bu sembolün çağrı
    /// yerlerinden ölçer (boş envanter dalı + süzgeç kuyruğu); ızgara artık
    /// `lockedCatalogGrid`, kapılar aynı yerde açık.
    @ViewBuilder
    private var remainingCatalogSection: some View {
        if let kartlar = harita.kartlar {
            HaritaBolumu(kartlar: kartlar, doktrinKodlari: doktrinCodes, sarfKodlari: sarfKodlari)
        } else {
            if harita.basarisiz {
                HaritaOkumaNotu { harita.oku(zorla: true) }
            }
            lockedCatalogGrid
        }
    }

    // MARK: - Catalog (İ3, 2026-08-24) — CODEX'in kalan kataloğu (düşüş yolu)

    /// Doktrin setlerine ait KODLAR — bunlar zaten `codexSection`de
    /// gösteriliyor; burada TEKRAR edilmez (çifte-sayım = çifte-vitrin).
    private var doktrinCodes: Set<String> {
        Set(IdentitySet.allCases.flatMap(\.codes))
    }

    /// `itemCatalog` (TÜM oyun) − sahip olunanlar − doktrin setleri
    /// − sarf malzemeleri (GOLD/scroll — bunlar "kilitli" bir vitrin
    /// kalemi değil, farklı bir ekonomik sınıf).
    private var lockedCatalogItems: [Item] {
        let ownedCodes = Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode))
        // İÇ-A1 (2026-09-04) — sunucu `listItem` status SÜZMÜYOR; pasif bir
        // katalog satırı vitrine sızmasın (oyuncuya kazanılamaz bir "kilit").
        return userVM.itemCatalog.filter {
            $0.status == "ACTIVE"
                && !$0.consumable
                && !doktrinCodes.contains($0.itemCode)
                && !ownedCodes.contains($0.itemCode)
        }
    }

    @ViewBuilder
    private var lockedCatalogGrid: some View {
        let locked = lockedCatalogItems
        if !locked.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("etiket.catalog"))
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.bolum)
                    Spacer()
                    // ZeroLaw ile aynı sözleşme: yalnız kilitli SAYISI —
                    // hiçbir tier/olasılık iddiası taşımaz.
                    Text(String(format: AppLocale.t("inventory.catalog.lockedCount", value: "%@ LOCKED"),
                                groupedCount(locked.count)))
                        .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                .padding(.top, normalizeHeight(20))

                // CODEX'in her set-satırında taşıdığı DÜRÜST kanal özeti —
                // burada bölüm başına BİR kez (41 kart için 41 kez tekrar
                // etmek gürültü olurdu; her kart zaten kendi Menu'sünde
                // aynı iki seçeneği taşıyor).
                Text(AppLocale.t("inventory.origin.line"))
                    .foregroundStyle(Color.brandCyan.opacity(0.55))
                    .rdlYazi(.mantra)

                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible(), spacing: normalizeWidth(8)), count: 5),
                    spacing: normalizeHeight(8)
                ) {
                    ForEach(locked) { item in
                        LockedRelicTile(
                            itemCode: item.itemCode,
                            imageUrl: item.imageUrl,
                            onWinInLFA: {
                                router.pushLFA()
                            },
                            onFindMarket: {
                                router.pushTerminalCaravan()
                            },
                            // ⛏ AV DEFTERİ — ulaşamadığın şeyi İŞARETLE.
                            //
                            // ⚠ MESAFE "0" GÖNDERİLİYOR VE BU BİR EKSİKLİK
                            //   DEĞİL BİR DÜRÜSTLÜK: kilitli relic RASTGELE
                            //   DÜŞÜŞLE gelir ve rastgele düşüşün "şu kadar
                            //   kaldı"sı YOKTUR. İçerik kanonu bunu adıyla
                            //   yasaklıyor: *"kalan tahmini uydurma
                            //   sinyaldir; yalnız yapılan zincir sayılır."*
                            //   Sunucu da buna göre davranır — `menzildeMi`
                            //   ilk mesafe 0 iken HER ZAMAN false döner, yani
                            //   sahte bir "menzile girdin" haberi doğmaz.
                            //   Bu hedefin dili MESAFE değil PUSULADIR.
                            onMarkIt: {
                                HuntViewModel.shared.bildir(
                                    slot: 1,
                                    hedefTuru: "kilitli-relic",
                                    hedefKodu: item.itemCode,
                                    categoryId: nil,
                                    ilkMesafe: "0",
                                )
                                router.pushHuntLedger()
                            }
                        )
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(4))
        }
    }

    // MARK: - Empty State (no items at all)

    private var inventoryEmptyState: some View {
        // İÇ-A1 (2026-09-04) — Spacer'lar kaldırıldı: kart artık bir
        // ScrollView'un başında durur, altında CODEX + katalog var.
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "shippingbox.fill")
                .font(.system(size: normalize(60), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandBlue, Color.brandMuted],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // E-01 (2026-08-13) — ŞABLON ANAHTARLANDI. Bu blok 10 boş durumun
            // altın standardıydı ama dört dizesi de ham İngilizce literal'di:
            // TR cihazda şablonun KENDİSİ karışık dil üretiyordu. Buton metni
            // zaten `empty.cta.openLFA` anahtarında vardı — literal onun
            // kopyasıydı ve ikisi zamanla ayrışabilirdi.
            Text(AppLocale.t("empty.inventory.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("empty.inventory.body"))
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(32))

            Button {
                // Plan §51 — Plan §44 defect fix. BottomTab.lfa tab bar'dan
                // kaldırıldı; LFAPlayView push destination olarak kayıtlı.
                hapticFeedback()
                router.pushLFA()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "scope")
                    Text(AppLocale.t("empty.cta.openLFA"))
                        .skTekSatir()
                }
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(Color.rdlVurguUstu)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    Capsule().fill(Color.brandCyan)
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(8))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, normalizeHeight(32))
        .padding(.bottom, normalizeHeight(8))
    }
}

// (Detay sahnesi taşındı → ProfileSubViews/ItemStageView.swift — Vitrin-1 tam ekran sahne)

#Preview {
    Inventory()
        .environmentObject(UserViewModel())
        .environmentObject(MainFlowRouter())
}
