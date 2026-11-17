//
//  ItemStageView.swift
//  CryptoHighway
//
//  Vitrin-1 — MLBB skin vitrini × Diablo duruşu: envanter satırına tık artık
//  metin sheet'i değil TAM EKRAN SAHNE açar. Her item bir KARAKTER gibi
//  sergilenir: tier künyesi iner (drop-reveal kadansının yankısı), relic
//  .stage TierFrame'de .display duruşuyla (dövülmüş-metal bevel + oturma
//  gölgesi) kendi zemin ışığında yükselir, kimlik relic'i hattının doktrin
//  satırı + sting'iyle karşılanır, kimlik-dışı relic RelicLore'dan kazınmış
//  cümlesini söyler; altta mono sicil bandı DTO'daki gerçek kaydı İLK KEZ
//  sergiler: OWNED / LEVEL / MASTERY / FORGED / GILDED (dürüst eksiklikle).
//
//  Perf: giriş TEK ATIŞ (spot → relic → bant kademeli); repeatForever yalnız
//  Primal çerçevenin kendi (onDisappear temizlikli) overlay'i. Sahne ışıkları
//  statik RadialGradient. Pixel-art SANATINA dokunulmadı — sahnesi kuruldu.
//

import SwiftUI

struct ItemStageView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let item: UserItem
    @Environment(\.dismiss) private var dismiss

    // VITRIN-1 işlev kapanışı — sergi sahnesi aksiyon kazanır. Equip/unequip
    // MEVCUT LFAViewModel servisleri, listeleme MEVCUT OpenMerchant akışı.
    // App-level EnvironmentObject'ler — fullScreenCover environment'ı miras alır
    // (AppCoordinator kökten enjekte ediyor).
    @EnvironmentObject private var lfaVM: LFAViewModel
    @EnvironmentObject private var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject private var userVM: UserViewModel
    // KÖKEN KAPISI (2026-09-10) — sicil bandının köken hücresi bir ROTA açar;
    // perde kapanır ve parçayı ÜRETEN sisteme inilir. Rota haritası burada
    // DEĞİL `KokenKapisi.yurut` içindedir (tek yer).
    @EnvironmentObject private var router: MainFlowRouter

    // Tek-atış giriş kademeleri (sahne ışığı → relic → sicil bandı → aksiyon).
    @State private var lit = false
    @State private var heroIn = false
    @State private var bandIn = false
    @State private var actionsIn = false

    // Aksiyon bandı durumu — hepsi SERVİS DÖNÜŞÜNE göre (optimistic-UI yok).
    private enum EquipGame { case dojo, market }
    @State private var showSlotDialog = false
    @State private var slotDialogGame: EquipGame? = nil
    @State private var sealPulse = false
    @State private var inlineError: String? = nil
    @State private var showListSheet = false
    // Listeleme reddi — cover altında MainTab toast'u GÖRÜNMEZ (kesif-3 §7);
    // hata OpenMerchant'ın kendi satırında gösterilir.
    @State private var listError: String? = nil
    @State private var listPrice = ""
    @State private var listQuantity = "1"
    @State private var listTotal = ""
    @State private var listNote = ""
    @State private var listed = false

    /// Item bir kimlik hattına aitse hattı (sahne aksanı + doktrin + sting).
    private var line: IdentitySet? {
        IdentitySet.allCases.first { $0.codes.contains(item.itemCode) }
    }

    /// Sahne ışığının rengi — kimlik hattı imzası, yoksa tier çerçeve rengi.
    private var accent: Color {
        line?.accent ?? item.tierInfo.tier.frameBorderColor
    }

    var body: some View {
        ZStack {
            Color.rdlZemin.ignoresSafeArea()
            DoctrineAtmosphere()

            // Sahne spotu — üstten tek ışık (statik; girişte bir kez açılır).
            RadialGradient(
                colors: [accent.opacity(0.22), accent.opacity(0.06), .clear],
                center: .top,
                startRadius: 0,
                endRadius: normalizeHeight(460)
            )
            .ignoresSafeArea()
            .opacity(lit ? 1 : 0)
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                header
                Spacer(minLength: normalizeHeight(8))
                stageBlock
                Spacer(minLength: normalizeHeight(12))
                bottomPanel
                actionBand
            }
        }
        .onAppear {
            enter()
            // FightBout deseni — cover açıkken auto-present sahneleri görünmez
            // sunulup tek-atım bayraklarını yakmasın (CelebrationExclusion).
            CelebrationExclusion.modalSheetActive = true
        }
        // Blok 263 — ağ çağrıları ilk kuruluş turundan sonraki tura (`.task`);
        // LFAEquipmentSection ile aynı rol, sıra ve sayı aynen.
        .task {
            // Üyelik + slot durumu SERVER'dan okunur (client'ta itemCode→oyun
            // haritası YOK): item hangi oyun listesindeyse o slota kuşanılır.
            lfaVM.fetchEquippedItems()
            lfaVM.fetchAvailableItems()
            lfaVM.fetchCryptoEquippedItems()
            lfaVM.fetchCryptoAvailableItems()
        }
        .onDisappear { CelebrationExclusion.modalSheetActive = false }
        // Cover açıkken MainTab toast overlay'i GÖRÜNMEZ (kesif-3 §7) —
        // Equip/Unequip hatası bandın kendi satırında gösterilir.
        .onReceive(NotificationCenter.default.publisher(for: .showInAppToast)) { notif in
            guard let title = notif.userInfo?["title"] as? String,
                  title.hasSuffix("Failed"),
                  let message = notif.userInfo?["message"] as? String else { return }
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { inlineError = message }
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { inlineError = nil }
            }
        }
        // Tüm slotlar doluysa hangi slot değişecek — dojo confirmationDialog dili.
        // 🔴 KARIŞIK DİLLİ KARAR YÜZEYİ (PK-gorsel-30, 2026-09-09):
        // başlık ve üç slot satırı HAM İNGİLİZCEYDİ, ama aynı diyaloğun
        // İPTAL tuşu ZATEN `AppLocale.t("common.cancel")` çağırıyordu.
        // Türkçe oyuncu hangi slotunu feda edeceğine üç İngilizce satıra
        // bakarak karar veriyordu — `AppLocale.swift`in başlığındaki ders:
        // "karışık dilli tek panel, o yüzeyin bütün dürüstlük kredisini
        // harcar." 🔒 Nöbet: tools/numbers/kusanma_dili_guard.py
        .confirmationDialog(
            AppLocale.t("equip.slotSwap.title"),
            isPresented: $showSlotDialog,
            titleVisibility: .visible
        ) {
            ForEach(1...3, id: \.self) { slot in
                let current = slotDialogGame == .market
                    ? lfaVM.cryptoEquippedItem(forSlot: slot)
                    : lfaVM.equippedItem(forSlot: slot)
                Button(String(format: AppLocale.t("equip.slotSwap.row"),
                              "\(slot)",
                              current?.displayName ?? AppLocale.t("equip.slotSwap.empty"))) {
                    if let game = slotDialogGame { equip(game, slot: slot) }
                }
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        }
        // LIST ON TERMINAL — MEVCUT OpenMerchant + createStoreItem akışının
        // ön-dolu sürümü (envanter picker'ı atlanır; sahiplik dili).
        .sheet(isPresented: $showListSheet) {
            OpenMerchant(
                item: item,
                price: $listPrice,
                quantity: $listQuantity,
                total: $listTotal,
                note: $listNote,
                errorText: listError,
                cancelAction: { showListSheet = false },
                listForSaleAction: {
                    // Yeni deneme — bayat hata satırı temizlenir.
                    listError = nil
                    storeItemsVM.createStoreItem(
                        userItemId: item.id,
                        price: listPrice,
                        quantity: Int(listQuantity) ?? 1,
                        note: listNote
                    ) {
                        showListSheet = false
                        userVM.getUserItems(forceRefresh: true)
                        // Terminal listeleme akışıyla birebir aynı kasa sesi.
                        SFXManager.shared.playEnhanced(.sell)
                        HapticManager.fire(.success)
                        withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { listed = true }
                    } onFailure: { message in
                        // Sheet açık kalır (alanlar durur, retry doğal), hata
                        // sheet'in içinde söylenir — toast cover altında kalırdı.
                        SFXManager.shared.playEnhanced(ActionSound.error)
                        HapticManager.fire(.error)
                        withAnimation(RDLMotion.honest(RDLMotion.reveal)) { listError = message }
                    }
                }
            )
            .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text(AppLocale.t("item.relic.record"))
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.satir)
            Spacer()
            Button {
                hapticFeedback()
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))
                    .frame(width: normalize(34), height: normalize(34))
                    .background(Circle().fill(Color.rdlMetin.opacity(0.08)))
            }
            .buttonStyle(LFAPressStyle())
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(12))
    }

    // MARK: - Stage

    private var tierBanner: String {
        let tag = item.tierInfo.stageTag
        return tag.isEmpty ? AppLocale.t("item.stage.standard") : "◆ \(tag) ◆"
    }

    private var stageBlock: some View {
        VStack(spacing: normalizeHeight(12)) {
            // Künye önce iner — drop reveal kadansının sahne yankısı.
            Text(tierBanner)
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(
                    item.tierInfo.tier == .standard
                        ? Color.rdlMetin.opacity(0.5)
                        : item.tierInfo.tier.nameColor
                )
                .tracking(2)
                .opacity(lit ? 1 : 0)
                .offset(y: lit ? 0 : normalizeHeight(-6))

            ZStack {
                // Zemin ışığı — relic kendi ışığında durur (radyal, statik).
                Ellipse()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.38), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalizeWidth(95)
                        )
                    )
                    .frame(width: normalizeWidth(190), height: normalizeHeight(46))
                    .offset(y: normalizeHeight(84))
                    .opacity(heroIn ? 1 : 0)
                    .allowsHitTesting(false)

                // Diablo DURUŞU — .display: dövülmüş-metal bevel + zemine
                // oturma gölgesi. Relic havada asılı değil, sahnede DURUR.
                TierFrameView(
                    tier: item.tierInfo.tier,
                    size: .stage,
                    motif: TierFrameMotif.forItemCode(item.itemCode),
                    staging: .display
                ) {
                    ItemIcon(
                        itemCode: item.itemCode,
                        imageUrl: item.imageUrl.isEmpty ? nil : item.imageUrl,
                        tier: item.tierInfo.tier,
                        gilded: item.isGilded
                    )
                    .padding(normalize(8))
                }
                .scaleEffect(heroIn ? 1 : 0.9)
                .opacity(heroIn ? 1 : 0)

                // VITRIN-1 — kuşanma mührü: servis başarısında TEK-ATIŞ
                // (repeatForever YOK; ses/haptik zaten VM'de — çift-sting yok).
                if sealPulse {
                    VStack(spacing: normalizeHeight(4)) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: normalize(24), weight: .bold))
                        Text(AppLocale.t("etiket.worn"))
                            .rdlYazi(.satir)
                    }
                    .foregroundStyle(accent)
                    .padding(normalize(12))
                    .background(Circle().fill(Color.rdlGirdi))
                    .overlay(Circle().stroke(accent.opacity(0.6), lineWidth: 1))
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
                    .allowsHitTesting(false)
                }
            }

            VStack(spacing: normalizeHeight(6)) {
                // Temiz relic adı — tier öneki künyede, burada tekrar yok.
                Text(item.name)
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))

                if let line {
                    Text(line.rawValue.buyukHarf(.kod))   // set adı (bushido) Latin harfli özel ad: TR yereli BUSHİDO yapardı
                        .foregroundStyle(line.accent)
                        .rdlYazi(.satir)
                }

                // Kazınmış kimlik cümlesi — RelicLore (kimlik relic'inde
                // parçanın kendi cümlesi; bilinmeyende dürüst sessizlik).
                if let lore = RelicLore.line(for: item.itemCode) {
                    Text("“\(lore)”")
                        .font(.inter(normalize(11), weight: .medium))
                        .italic()
                        .foregroundStyle((line?.accent ?? Color.rdlMetin).opacity(0.65))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(32))
                }
            }
            .opacity(heroIn ? 1 : 0)
            .offset(y: heroIn ? 0 : normalizeHeight(8))
        }
    }

    // MARK: - Bottom Panel (mono sicil bandı + inscription)

    /// Bant KÜNYE ile uzadı (2026-09-10): dört hücre + köken + üç blok +
    /// inscription bir kısa ekrana sığmayabilir. `ViewThatFits` sığdığı sürece
    /// eski yerleşimi AYNEN korur (sahne kompozisyonu değişmez); sığmadığı
    /// ekranda yalnız bant kaydırılır — sahne ve aksiyon bandı yerinde durur.
    /// Kaydırma bir ScrollView'dur, yeni animasyon DEĞİLDİR; tek-atış giriş
    /// (`bandIn`) dış sarmalayıcıda kalır ve her iki dalı da kapsar.
    private var bottomPanel: some View {
        ViewThatFits(in: .vertical) {
            sicilBandi
            ScrollView(showsIndicators: false) { sicilBandi }
        }
        .opacity(bandIn ? 1 : 0)
        .offset(y: bandIn ? 0 : normalizeHeight(10))
    }

    private var sicilBandi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                // ZERO LAW (Doktrin 2. Kural) — tükenmiş relic "×0" basmaz.
                statCell(AppLocale.t("item.band.owned"), item.quantity > 0 ? formattedQuantity(item.quantity, dil: AppLocale.paraDili) + "x" : ZeroLaw.notYet)
                statCell(AppLocale.t("item.band.level"), levelLabel)
                if let m = item.masteryCount, m > 0 {
                    // E-12 — merdiven GÖRÜNÜR: eşik sunucu gerçeği
                    // (identity-mastery.service.ts GILD_THRESHOLD = 25).
                    // Gilded sonrası ham sayı kalır — "27/25" gibi taşmış
                    // kesir basmak merdiveni yalanlar; hedef aşılmıştır.
                    statCell(AppLocale.t("item.band.mastery"), item.isGilded ? "\(m)" : "\(m)/25")
                }
            }
            HStack(spacing: normalizeWidth(8)) {
                // ZERO LAW — tarih çözülemezse "—" yokluk işareti değil, mühür dili.
                statCell(AppLocale.t("item.band.forged"), RelicTime.stampLabel(item.createdAt) ?? ZeroLaw.unmarked)
                // ══ REJECTED-BY-DESIGN (2026-08-12) — İDDİA ÇÜRÜTÜLDÜ ══════
                // Plan (§4.14/B5) ve doğrulama ajanı "GILDED prefix denetimi
                // yok, gerçek prefix olmadan gilded çiziliyor" diyordu.
                // YANLIŞ: `isGilded` = `gildedAt != nil` (UserItem.swift:28) ve
                // sunucu `gildedAt`i YALNIZ `masteryCount >= GILD_THRESHOLD`
                // iken yazıyor (identity-mastery.service.ts:42-45, idempotent
                // + null guard). Yani işaret SUNUCU GERÇEĞİDİR; kazanılmadan
                // çizilmesi mümkün değil. Aşağıdaki else dalı da dürüst:
                // "NOT YET — EARNED IN USE".
                //
                // Ajanın önerdiği düzeltme (kimlik-seti kontrolüne bağlamak)
                // YANLIŞ OLURDU: yaldız MASTERY sayısıyla kazanılır, set
                // üyeliğiyle değil. İki ayrı eksen.
                if item.isGilded {
                    // Yaldız KAZANILIR (kullanımla) → brandGold kanon dili.
                    statCell(AppLocale.t("item.band.gilded") + " ★", RelicTime.stampLabel(item.gildedAt) ?? AppLocale.t("koken.band.earned"), accent: .brandGold)
                } else {
                    // Dürüst eksiklik — kazanılmamış yaldız brandGold DEĞİL.
                    statCell(AppLocale.t("item.band.gilded"), ZeroLaw.notYet + " — " + AppLocale.t("item.gilded.inUse"), accent: Color.white.opacity(0.35))
                }
            }

            // ═══ KÜNYE — ÜÇ BLOK (2026-09-10) — ETKİ hücresinin HALEFİ ═════
            // 2026-09-09'da bant "NE YAPAR" demeyi öğrendi (ETKİ hücresi: sekiz
            // taslaktan iOS motoruna bağlı üçü). Künye o cümlenin halefidir:
            // ① IN PLAY sekiz dalın sekizini SUNUCU motorundan yankılar (skor
            // sunucuda: lfa.socket → LFAService → lfa.redis), dalsız eşyada
            // dürüst sessizlik · ② THE LADDER (dört basamak, kilitli olan da
            // şartıyla; sayılar Reforge önizlemesinden OKUNUR) · ③ IN HAND
            // (kopya · yakılınca ne olur · set yeri · daha fazlası nereden).
            //
            // ⚠ ETKİ hücresi BİLEREK ÇİZİLMİYOR: aynı ekranda iki "ne yapar"
            //   grameri yaşamaz — ve OMEGATSU'da iki sayı AYRIŞIRDI (iOS
            //   taslağı 1+level, sunucu motoru max(1, level); bulgu ana oturuma
            //   raporlandı, LFA DONUK, sayı DEĞİŞTİRİLMEDİ). Taslağın
            //   `statLabel` okuyucuları Reforge ve Anteroom'da duruyor
            //   (kazanc_beyani_guard Y2 yeşil kalır).
            //
            // ⚠ Sayı OKUNUR, üretilmez: künye hiçbir formül hesaplamaz; sunucu
            //   cevap vermezse susar. Kaynak/nöbet:
            //   Components/Inventory/KunyeUcBlok.swift ·
            //   tools/numbers/kunye_uc_blok_guard.py (Y11: monte + tek gramer).
            KunyeUcBlok(item: item)

            // ═══ KÖKEN (2026-09-10) ══════════════════════════════════════
            // 🔴 BANT NE KADAR · NE ZAMAN · NE YAPAR diyordu; NEREDEN GELDİ
            // demiyordu. Kazanılmış her parça artık kendi kökenini üstünde
            // taşır ve o köken bir METİN DEĞİL bir KAPIDIR: dokunuş, parçayı
            // üreten sisteme iner (LFA · sıralama tahtası).
            //
            // ⚠ Satın alınan satır burada SESSİZDİR — hücre yalnız sunucunun
            //   kazanım kafesi (`kazanilmisMi`) EVET derse doğar. Gerekçe ve
            //   kanal kanıtı: `Components/Inventory/KokenKapisi.swift`.
            //
            // ⚠ Sarmalayıcı HStack YOK ve bu bilinçli: gövdesi boş bir
            //   sarmalayıcıya da `VStack` boşluk ayırır; kazanılmamış parçanın
            //   bandında 10pt'lik sessiz bir delik kalırdı.
            if KokenHucresi.gorunur(item.acquisition) {
                KokenHucresi(
                    acquisition: item.acquisition,
                    sourceLabel: item.sourceLabel
                ) { kapi in
                    // Perde ÖNCE kapanır: cover açıkken push edilen rota
                    // perdenin ARKASINA girerdi (emsal: IdentityClaimSheet,
                    // LongShortSheet — dismiss + asyncAfter).
                    dismiss()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        kapi.yurut(router)
                    }
                }
            }

            if !item.description.isEmpty {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("etiket.inscription"))
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.satir)
                    Text(item.description)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.rdlKart)
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .stroke(accent.opacity(0.18), lineWidth: 0.5)
                        )
                )
            }

            // KARAR 105 (b) · Blok 306: künye alt satırı ham eşya kodu
            // ("ITM_001") basıyordu → sunucu adı; kod yalnız ad yoksa.
            // Blok 328: ad rolden önce kelime düzeyinde büyür (TR «FIRE MASTER»).
            RDLBuyukMetin(EsyaAdi.goster(item.name, kod: item.itemCode))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(24))
    }

    private func statCell(_ label: String, _ value: String, accent: Color? = nil) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(label)
                .foregroundStyle((accent ?? Color.rdlMetin).opacity(accent == nil ? 0.4 : 0.8))
                .rdlYazi(.satir)
            Text(value)
                .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                .foregroundStyle(accent ?? Color.rdlMetin)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.rdlKart)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .stroke(Color.rdlMetin.opacity(0.06), lineWidth: 0.5)
                )
        )
    }

    // MARK: - Action Band (VITRIN-1 işlev kapanışı)

    /// Üyelik testi SERVER listeleriyle (kanonik): item LFA listesindeyse dojo,
    /// crypto listesindeyse market. Statik client haritası yok.
    private var isDojoRelic: Bool {
        lfaVM.availableItems.contains { $0.id == item.id }
            || lfaVM.equippedItems.contains { $0.id == item.id }
    }
    private var isMarketRelic: Bool {
        lfaVM.cryptoAvailableItems.contains { $0.id == item.id }
            || lfaVM.cryptoEquippedItems.contains { $0.id == item.id }
    }
    /// Gerçek takılılık: yalnız equippedSlot != nil (backend havuz semantiği).
    private var dojoEquippedSlot: Int? {
        lfaVM.equippedItems.first { $0.id == item.id && $0.equippedSlot != nil }?.equippedSlot
    }
    private var marketEquippedSlot: Int? {
        lfaVM.cryptoEquippedItems.first { $0.id == item.id && $0.equippedSlot != nil }?.equippedSlot
    }
    /// Satılabilirliğin tek evi `UserItem.pazaraCikabilir` (CreateStoreItem
    /// envanter seçicisi de onu okur): +N eşyada «Sat» yok (KARAR 130 a).
    private var isSellable: Bool {
        item.pazaraCikabilir
    }

    private var actionBand: some View {
        VStack(spacing: normalizeHeight(8)) {
            if let msg = inlineError {
                Text(msg)
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                    .foregroundStyle(Color.hataMercan)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if item.consumable {
                // Dürüst durum — tüketilebilir relic slot taşımaz.
                // KARAR 133 (d): Copy Scroll malzemedir → tüketilir / used up;
                // Gold ve Boost Scroll bedeldir → harcanır / spent.
                if item.itemCode == "REFINEMENT_COPY_SCROLL" {
                    bandStatus(AppLocale.t("item.band.consumed.material"))
                } else {
                    bandStatus(AppLocale.t("item.band.consumed"))
                }
            } else if let slot = dojoEquippedSlot {
                HStack(spacing: normalizeWidth(8)) {
                    bandStatus(AppLocale.t("item.band.equippedDojo", slot), color: accent)
                    bandButton(AppLocale.t("item.unequip.upper"), prominent: false) {
                        inlineError = nil
                        lfaVM.unequipItem(slot: slot)
                    }
                    .frame(width: normalizeWidth(110))
                }
            } else if let slot = marketEquippedSlot {
                HStack(spacing: normalizeWidth(8)) {
                    bandStatus(AppLocale.t("item.band.equippedMarket", slot), color: accent)
                    bandButton(AppLocale.t("item.unequip.upper"), prominent: false) {
                        inlineError = nil
                        lfaVM.unequipCryptoItem(slot: slot)
                    }
                    .frame(width: normalizeWidth(110))
                }
            } else if isDojoRelic {
                bandButton(AppLocale.t("item.equip.dojo"), prominent: true) { requestEquip(.dojo) }
            } else if isMarketRelic {
                bandButton(AppLocale.t("item.equip.market"), prominent: true) { requestEquip(.market) }
            }
            // Üyelik henüz çözülmediyse (listeler yükleniyor) İDDİA YOK —
            // bant yalnız kanıtlanmış aksiyonu gösterir.

            if isSellable {
                bandButton(listed ? AppLocale.t("item.stage.listed") : AppLocale.t("item.stage.list"), prominent: false) {
                    listError = nil  // önceki oturumun hatası yeni sheet'e sızmaz
                    showListSheet = true
                }
                .disabled(listed)
                .opacity(listed ? 0.55 : 1)
            } else if item.seviyeliIlanRedi {
                // Pazar yalnız +0 işlem görür (KARAR 130 a): düğme yok, sebebi var.
                Text(AppLocale.t("market.leveled.reject"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlSoluk)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(24))
        .opacity(actionsIn ? 1 : 0)
        .offset(y: actionsIn ? 0 : normalizeHeight(10))
    }

    private func bandButton(_ title: String, prominent: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .rdlYazi(.bolum)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(prominent ? Color.rdlZemin : accent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(prominent ? accent : accent.opacity(0.10))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .stroke(accent.opacity(prominent ? 0 : 0.45), lineWidth: 1)
                )
        }
        .buttonStyle(LFAPressStyle())
        .disabled(lfaVM.isEquipActionLoading)
    }

    private func bandStatus(_ text: String, color: Color = Color.white.opacity(0.4)) -> some View {
        Text(text)
            .rdlYazi(.satir)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .foregroundStyle(color)
            .frame(maxWidth: .infinity)
    }

    /// İlk boş slot (1...3); hepsi doluysa slot-değişim dialog'u (dojo deseni).
    private func requestEquip(_ game: EquipGame) {
        inlineError = nil
        let occupant: (Int) -> EquippedGameItem? = game == .dojo
            ? lfaVM.equippedItem(forSlot:)
            : lfaVM.cryptoEquippedItem(forSlot:)
        if let free = (1...3).first(where: { occupant($0) == nil }) {
            equip(game, slot: free)
        } else {
            slotDialogGame = game
            showSlotDialog = true
        }
    }

    /// MEVCUT servisler — tier/itemCode geçilir (seremoni doğru tier'da; dojo
    /// picker imzasıyla birebir). Başarı feedback zinciri zaten VM'de.
    private func equip(_ game: EquipGame, slot: Int) {
        switch game {
        case .dojo:
            lfaVM.equipItem(userItemId: item.id, slot: slot, tier: item.tierInfo.tier, itemCode: item.itemCode) {
                fireSeal()
            }
        case .market:
            lfaVM.equipCryptoItem(userItemId: item.id, slot: slot, tier: item.tierInfo.tier, itemCode: item.itemCode) {
                fireSeal()
            }
        }
    }

    /// Tek-atış mühür — servis DÖNÜŞÜNDE; kendi kapanışını planlar.
    private func fireSeal() {
        withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.7))) { sealPulse = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) { sealPulse = false }
        }
    }

    // MARK: - Derived

    private var levelLabel: String {
        let info = item.tierInfo
        if info.isPrimalAncient { return "MAX" }
        // ZERO LAW (Doktrin 2. Kural) — dövülmemiş relic "+0" basmaz; taban
        // seviyesi kendi adıyla söylenir (uydurma seviye YOK).
        let lvl = info.displayLevel ?? 0
        return lvl > 0 ? "+\(lvl)" : AppLocale.t("item.level.base")
    }

    // MARK: - Entrance (tek atış)

    private func enter() {
        guard !lit else { return }
        // Kimlik relic'i kendi sting'iyle karşılanır; diğerleri yakın select.
        if let line {
            SFXManager.shared.playEnhanced(line.sting, haptic: .light)
        } else {
            SFXManager.shared.playEnhanced(.select, haptic: .light)
        }
        withAnimation(RDLMotion.honest(RDLMotion.settle)) { lit = true }
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8).delay(0.15)) { heroIn = true }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.35)) { bandIn = true }
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.5)) { actionsIn = true }
    }
}

#Preview {
    ItemStageView(item: UserItem(
        id: "1", userId: "u", itemId: "i", itemCode: "BUSHIDO_ZANSHIN_BLADE",
        quantity: 2, availableQuantity: 2, level: 1015, consumable: false,
        name: "Zanshin Blade",
        description: "The cut that remains after the cut.",
        imageUrl: "",
        createdAt: "2026-05-12T10:00:00.000Z",
        masteryCount: 12,
        gildedAt: "2026-06-01T10:00:00.000Z",
        // Köken hücresi önizlemede de DOLU gelsin — boş bir band, yeni
        // hücrenin yokluğunu "tasarım" gibi gösterirdi.
        acquisition: "EARNED_DROP",
        sourceLabel: "LFA düşüşü · Ancient"
    ))
    .environmentObject(LFAViewModel())
    .environmentObject(StoreItemsViewModel())
    .environmentObject(UserViewModel())
    .environmentObject(MainFlowRouter())
}
