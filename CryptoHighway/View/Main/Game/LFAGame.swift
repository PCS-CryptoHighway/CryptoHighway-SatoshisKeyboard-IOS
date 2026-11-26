//
//  LFAGame.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

struct LFAGame: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @State private var mrPulse: Bool = false

    @EnvironmentObject var router: MainFlowRouter
    @State private var showInfoSheet = false
    @State private var showPassiveSheet = false

    /// X333 (TF 2017 öncesi) — sayfanın süreçteki İLK açılışı tek turda kuruluyordu: Instruments Microhang 3 / 3,
    /// 266–317 ms (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-HIZ.md`). Pay tek bir görünümde değil (ablation,
    /// `TF-2017-kanit/x333-hiz/OLCUM.md`): Train dünyasının ilk kuruluşu ≈ 100–135 ms + bu sayfanın ağacı ≈ 290 ms
    /// (kıvrımın altı dahil: içerik tembel yığının TEK çocuğu) aynı turdaydı. İçerik KADEMELİ kurulur (X256
    /// `CryptoView` · X277 `Settings` emsali) ve kademeler arasında ana thread GERÇEKTEN boşa düşer (`SKBosta`):
    ///   0 zemin (atmosfer) + başlık + kaydırma kabı + SK üst çubuğu + ray + yapışkan kart · 1 hero + alt şerit
    ///   (çıplak zincir · köprü · PLAY) · 2 FOOTING + STATS · 3 kıvrımın altı (zincir sahnesi · EQUIPMENT · BADGE).
    /// Chrome (çubuk + ray + kart) kademelenmez: kap 1. kademedeyken çipe her basışta çubuk + ray kırpışıyordu.
    /// Görünüm ve hareket aynı; yalnız ilk ≈ 0,1–0,2 sn sayfa yukarıdan aşağı dolar. Sayaç bir kez ilerler, geri
    /// dönmez (sekmeye dönüşte yeniden başlamaz).
    /// 🔒 Nöbet: tools/numbers/x333_lfa_acilis_guard.py.
    @State private var kademe = 0
    @State private var kademeBasladi = false
    private static let sonKademe = 3
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            kademe += 1
            kademeIlerlet()
        }
    }

    /// STATS kartının nabzı (lazer çizgisi + MR çizgisi). X333: kart 2. kademede kurulur; nabız kart
    /// KURULDUKTAN sonra başlar — kart yokken `true` yazılırsa sonradan gelen kart değeri hazır bulur ve
    /// döngü ona bağlanmaz (hareket eksilirdi). İlk açılışta kartın `.onAppear`ı, sekmeye dönüşte (kart
    /// zaten kurulu) kökün `.onAppear`ı çağırır.
    private func mrNabziBaslat() {
        guard kademe >= 2 else { return }
        withAnimation(RDLMotion.honest(.easeInOut(duration: 2).repeatForever(autoreverses: true))) {
            mrPulse = true
        }
    }

    // 2026-05-02 — Görsel deneyim LFALaserView ile birebir hizalandı:
    // minimalist hero (concentric rings + scope icon) + bgEnd card'lar +
    // monospaced HUD typography + accent solid PLAY button.
    private static var accent: Color { Color.brandCyan }
    private static var textBright: Color { Color.rdlMetinYumusak }
    private static var textMuted: Color { Color.brandMuted }
    private static var bgEnd: Color { TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlZemin }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {

                // Header — minimalist top-nav (compact mode default)
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // 2026-05-04 — LFA pages cross-page sticky pair-card.

                // X333 (denetim 11-16) — kaydırma kabı + yapışkan kart 0. KADEMEDE: SK'de üst çubuk + ray bu kabın
                // içindedir (`LFAYapiskanIcerik` → `SKCamCubuk`, `skCubukIcerikte`). Kap 1. kademeye ertelenince çipe
                // her basışta ve itilen sayfada çubuk + ray bir-iki kare YOK çiziliyordu (kayıt:
                // `TF-2017-kanit/x333-hiz/OLCUM.md` § 7). Chrome ilk karede; kademelenen yalnız İÇERİK.
                ScrollView(showsIndicators: false) {
                    // X265: kart kaydırma kabının sabitlenen başlığı; SK itilen ekranında çubuk içerikte.
                    LFAYapiskanIcerik(mod: .equipment) {
                    if kademe >= 1 {   // X333 kademe 1 — hero (alt şerit aşağıdaki ikinci blokta)
                    // 2026-05-04 — StarfieldBackdrop kaldırıldı. Backdrop'un
                    // 280pt LinearGradient (#020617→#0A1128→#020617) bg'si
                    // sayfanın `colorTabBar` zeminiyle tonal kontrast yapıp
                    // Top-Navigator altında "fazladan plate" hissi veriyordu.
                    // Sarmalayan ZStack(.top) de gereksiz kalktı; VStack
                    // doğrudan ScrollView'ın çocuğu. (DailyChallengeView'daki
                    // backdrop kullanımı korunur — sadece LFA sayfası temizlendi.)
                    VStack(spacing: normalizeHeight(32)) {
                        // Hero — concentric rings + scope icon + monospaced title
                        heroSection
                            .padding(.top, normalizeHeight(20))

                        if kademe >= 2 {   // X333 kademe 2 — FOOTING + STATS
                        // THE FOOTING — oyuncunun kendi yazdığı dizilim.
                        // Sayfanın TEPESİNDE: dizilim kuşanmadan ÖNCE
                        // hatırlanır; aşağıda dursaydı oyuncu altı yuvayı
                        // elleriyle kurduktan SONRA görürdü ve emek zaten
                        // harcanmış olurdu.
                        FootingSerit(alan: .lfa)
                            .padding(.horizontal, normalizeWidth(16))

                        // STATS card
                        cardWrap {
                            VStack(spacing: normalizeHeight(16)) {
                                statsHeader
                                HStack {
                                    // Authenticity D1 (yasa 1,4) — etiketler gerçeğe
                                    // hizalandı: kutularda CANLI displayScore/displayCombo
                                    // akıyor; 'Best Score'/'Last Score' etiketi gösterilen
                                    // veriyle uyuşmuyordu. Yalnız etiket metni değişti —
                                    // LFA mekaniğine sıfır dokunuş.
                                    LFAScoreView(
                                        title: AppLocale.t("lfa.score.title"),
                                        rank: "-",
                                        score: lfaStore.displayScore
                                    )
                                    // 🔴 MOR, OYUNDA BAŞKA HİÇBİR YERDE YOKTU
                                    //    (2026-09-14 · indeks:21.201): `lfaFirstPurple`
                                    //    ailesinin TEK çağrı yeri burasıydı. Yani
                                    //    kardeş iki kutudan biri, oyunun hiçbir
                                    //    yerinde anlamı olmayan bir renge boyanıyordu
                                    //    — ve bileşen o rengi yalnız BAŞLIĞA
                                    //    uyguladığı için ekranda MOR başlık + MAVİ
                                    //    kutu + MAVİ sayı çıkıyordu.
                                    // ⇒ İki kardeş TEK dil konuşur; onları AYIRAN
                                    //   şey etiketleri ve sayılarıdır, renkleri değil.
                                    LFAScoreView(
                                        title: AppLocale.t("clash.card.combo"),
                                        rank: "-",
                                        // #517: HAM sayı — LFAScoreView kendisi biçimler (tek
                                        // biçimleyici); hazır `displayCombo` ikinci kez biçimlenirdi.
                                        score: lfaStore.rawCombo
                                    )
                                    Spacer()
                                    mrBox
                                }
                            }
                        }
                        // X333 — nabız kart kurulunca başlar (`mrNabziBaslat`).
                        .onAppear { mrNabziBaslat() }
                        }   // X333 kademe 2

                        if kademe >= 3 {   // X333 kademe 3 — kıvrımın altı
                        // 🔴 SAYFANIN GEOMETRİSİ BOZUKTU (2026-09-15 · indeks:21.210)
                        //    Reader: *"sadece VIP membership sayfasında görsel
                        //    authenticity hâkim ... en azından ANATOMİK olarak
                        //    NİZAMİ duruyor"* + *"sayfadaki işin GEOMETRİSİNDEN
                        //    bahsediyorum, geometrik olarak görsel olarak."*
                        //
                        //    VIP'in nizamı: her şey TEK DİKEY EKSENDE ve ÜÇ
                        //    KATMAN derinlik (zemin → ışık → nesne). Ekipmanda
                        //    eksen YOKTU: başlık ortalı, kartlar sola yaslı,
                        //    skor kutuları solda, MR sağda — göz her blokta yeni
                        //    bir hizaya atlıyordu. Ve tek düzlem: zemin yok,
                        //    ışık yok, kaide yok.
                        //
                        //    Sahne o üç katmanı kurar ve parçaları EKSENE dizer.
                        //    Yeni görsel dil icat edilmedi; VIP'in kanıtlanmış
                        //    dağarcığı çağrıldı (Starfield · hale · ThronePlinth
                        //    · TierFrameView · kazınmış metin).
                        ZincirSahnesi(yuvalar: (1...3).map { s in
                            lfaVM.equippedItem(forSlot: s).map {
                                (kademe: $0.tierInfo.tier, ad: $0.name, kod: $0.itemCode)
                            }
                        })
                        .padding(.bottom, normalizeHeight(4))

                        // EQUIPMENT card (3 item slots)
                        cardWrap {
                            LFAItemEquipSection()
                        }

                        // BADGE PASSIVE card
                        if let badgeSlot = lfaVM.badgeSlot(forSlot: 1) {
                            cardWrap {
                                badgePassiveSection(badgeSlot)
                            }
                        }
                        }   // X333 kademe 3

                        Spacer().frame(height: normalizeHeight(40))
                    }
                    .padding(.horizontal, normalizeWidth(20))
                    }   // X333 kademe 1 (içerik)
                    }
                }

                if kademe >= 1 {   // X333 kademe 1 — alt şerit (çıplak zincir · köprü · PLAY)
                // ⛓️ ÇIPLAK ZİNCİR SATIRI (2026-09-12 · 21.17) — yemin
                // KUŞANIMLA ilgilidir ve kuşanımın yönetildiği yer burasıdır.
                // Oyuncu slotlarını hemen yukarıda boşaltır; satır tam o
                // kararın yanında durup NE ANLAMA GELDİĞİNİ söyler.
                //
                // ⚠ CTA DEĞİL: PLAY bu ekranın tek birincil eylemi kalır.
                //   Satır köprü satırının görsel dilini aynen kullanır ve
                //   dokunuşu yalnız yemin notunu açar.
                // ⚠ ÇENTİĞİ SUNUCU YAZAR: `vow.bareChain` SUNUCU MÜHÜRLÜDÜR
                //   (`user-record.service.ts`), cihaz yalnız OKUR. Yerel
                //   değer `RekorDefteri.sadeceInen` yoluyla iner.
                BareChainSatiri(
                    kusanilanSayisi: lfaVM.equippedItems.count,
                    rozetPasifi: lfaVM.badgeSlot(forSlot: 1)?.selectedPassive,
                    kusanilabilirSahiplik: lfaVM.availableItems.count,
                    centikVar: UserDefaults.standard.integer(forKey: "vowBareChain") > 0
                )
                .padding(.horizontal, normalizeWidth(20))

                // 🔗 ZİNCİR KÖPRÜSÜ B6 (2026-08-24) — TALEP-34'ün ölçülmüş
                // kopukluğu: "(LFA(ItemTerminal(CryptoMarket))) authenticity
                // is True Power."
                //
                // ÖLÇÜM: bu ekran LFA EKİPMAN ekranıdır — oyuncu slotlarını
                // burada yönetir. Ama tek çıkışı `pushLFAPlay()`ti; yani
                // **ekipman ekranı koleksiyonu göremiyordu**. Zincirin
                // LFA → ENVANTER → FORGE → EQUIPMENT → LFA halkasında
                // EQUIPMENT→LFA vardı (`equip.empty.cta`), ama buradan
                // koleksiyona dönen yol yoktu: halka tek yönlüydü.
                //
                // ⚠ Görsel dil emsalden AYNEN alındı (`drop.owned.bridge`):
                // `<durum> · <sonraki eylem>` + chevron, 9pt mono bold,
                // tracking 2, opacity 0.35 — BUTON DEĞİL. Yeni bir CTA
                // hiyerarşisi doğmaz; PLAY tek birincil eylem kalır.
                // ⚠ Yeni animasyon/SFX/haptik EKLENMEDİ.
                HStack(spacing: normalizeWidth(4)) {
                    Text(AppLocale.t("equip.collection.bridge"))
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(7), weight: .bold))
                }
                .rdlYazi(.eylem)
                .foregroundStyle(Color.rdlSolukIkincil)
                .contentShape(Rectangle())
                .onTapGesture {
                    // His: bu dosyanın kendi deseni (`hapticFeedback()`,
                    // aynı ekranda zaten kullanılıyor). `dokunus_hissi_guard`
                    // taban 180'i çiviliyor — sessiz dokunuş eklenmez.
                    hapticFeedback()
                    router.pushInventory()
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                .padding(.bottom, normalizeHeight(12))

                // PLAY Button — LFALaser harvest button stili: accent solid,
                // monospaced, foregroundStyle bgEnd-dark. Gradient kaldırıldı.
                // A · SONUÇLU — PLAY: oyunun kendisine giriş.
                Button {
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    lfaStore.configureEquipmentStats(
                        cpsMaxLimit: lfaVM.cpsMaxLimit,
                        mugetsuMultiplier: lfaVM.mugetsuMultiplier,
                        cpsPerTrigger: lfaVM.cpsPerTrigger,
                        hasCPSMaster: lfaVM.hasCPSMaster
                    )
                    router.pushLFAPlay()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "scope")
                            .font(.system(size: normalize(13), weight: .bold))
                        Text("PLAY")
                            .tracking(2)
                    }
                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.rdlVurguUstu)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Self.accent)
                    )
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.bottom, normalizeHeight(32))
                }   // X333 kademe 1 (alt şerit)
            }
        }
        // X333 — sekmeye DÖNÜŞTE (kart zaten kurulu) nabız buradan yeniden başlar; ilk açılışta kart
        // 2. kademede gelir ve kendi `.onAppear`ında başlatır (`mrNabziBaslat` kart yokken koşmaz).
        .onAppear { mrNabziBaslat() }
        // X333 — kademeli kuruluş bir kez başlar (sekmeye her dönüşte değil).
        .onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }
        // Blok 263 — ağ çağrıları ilk kuruluş turundan sonraki tura (`.task`);
        // sıra ve koşul aynen (LFAEquipmentSection ile aynı rol).
        .task {
            lfaVM.fetchEquippedItems()
            lfaVM.fetchAllBadgeSlots()
            // MR box reads signalVM.signalProgress.bestPeakAps — fetch
            // if cache empty so the value populates on first entry.
            if signalVM.signalProgress == nil {
                signalVM.fetchSignalProgress()
            }
        }
        // R1 — laser pulse ekran dışında yaşamaya devam etmesin.
        .onDisappear {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { mrPulse = false }
        }
        .listenToLiveEquity(using: userVM)
        .pageTitle(AppLocale.t("page.lfaEquipment"))
        .sheet(isPresented: $showInfoSheet) {
            // İnceleme #7 — iki el kitabı kapısı TEK sunum dili (LFAPlayView ile birebir).
            LFATutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .confirmationDialog(
            AppLocale.t("lfa.passive.picker.title"),
            isPresented: $showPassiveSheet,
            titleVisibility: .visible
        ) {
            // KARAR 67 — aday listesi SUNUCUNUN sahiplik süzgecinden gelir
            // (`availablePassives` = envanterde quantity > 0 ∩ havuz ∖ kuşanılı).
            // Düğme ham kodu değil eşyanın adını okur.
            if let badgeSlot = lfaVM.badgeSlot(forSlot: 1) {
                ForEach(badgeSlot.availablePassives, id: \.self) { passive in
                    Button(lfaVM.pasifEsyaAdi(passive)) {
                        lfaVM.selectPassive(slot: 1, itemCode: passive) {
                            lfaVM.fetchAllBadgeSlots()
                        }
                    }
                }
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        } message: {
            // Kapsam yazılır (KARAR 67 d): canlı kural seçicinin üstünde.
            // Aday yoksa (kuşanılı üçün dışında sahip olunan LFA eşyası yok)
            // boş liste sessiz kalmaz, nedenini söyler.
            if lfaVM.badgeSlot(forSlot: 1)?.availablePassives.isEmpty ?? true {
                Text(AppLocale.t("lfa.passive.picker.empty"))
            } else {
                Text(AppLocale.t("lfa.passive.picker.rule"))
            }
        }
    }

    // MARK: - Hero Section (LFALaserView mirror)

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(20)) {
            ZStack {
                Circle()
                    .stroke(Self.accent.opacity(0.18), lineWidth: 1)
                    .frame(width: normalize(140), height: normalize(140))

                Circle()
                    .stroke(Self.accent.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(96), height: normalize(96))

                Image(systemName: "scope")
                    .font(.system(size: normalize(32), weight: .semibold))
                    .foregroundStyle(Self.accent)
            }

            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("lfa.equipment.title"))
                    .foregroundStyle(Self.accent)
                    .rdlYazi(.bolum)

                Text(AppLocale.t("lfa.equipment.subtitle"))
                    .font(.monoOlcekli(normalize(24), relativeTo: .title2, weight: .black))
                    .foregroundStyle(Self.textBright)
                    .tracking(0.5)

                // 2026-08-11 — "CPS" oyunun sözlüğünde YOK; ölçü **APS**
                // (`glossary_lfa`, LFAPlayView HUD'u, PathLedger etiketi hepsi
                // APS diyor). Tek ekranda iki ad, oyuncuya iki ayrı mekanik
                // varmış gibi okunur.
                Text(AppLocale.t("lfa.equipment.hero"))
                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .regular))
                    .foregroundStyle(Self.textMuted.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.top, normalizeHeight(4))
            }
        }
    }

    // MARK: - Card Wrapper (Terminal pair-card pattern parite)
    //
    // 2026-05-04 — Terminal master pattern: 12pt full corner +
    // .colorBlack.opacity(0.2) bg + 12pt all padding. Eski 18pt corner +
    // bgEnd.opacity(0.5) + accent border yapısı Terminal/Pro/LFA pair-card
    // diliyle çelişiyordu; uniform "authentic" görünüm için Terminal-eşit.
    @ViewBuilder
    private func cardWrap<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity)
            .padding(normalizeWidth(12))
            // 🔴 YEREL KABUK, KANONU AZINLIĞA DÜŞÜREN ŞEYDİ (indeks:21.208).
            //    Bu fonksiyon oyunun kart malzemesini DOĞRU seçmişti ama
            //    kendi başına seçmişti: aynı ekranda `cardStyle` kullanan
            //    FOOTING opak gri, burası şeffaf çıkıyordu — tek karede İKİ
            //    kart malzemesi. Malzeme artık `Color.kartZemini` adıyla
            //    kanonun içinde; bu kabuk onu ÇAĞIRIYOR, kopyalamıyor.
            .cardStyle()
    }

    // MARK: - Badge Passive Section

    /// Sunucu kodunu oyuncunun okuyacağı ada çevirir (`stat.<KOD>`).
    ///
    /// Kod camelCase gelirse (JSON alan adı: `omegatsuMultiplier`) önce
    /// SCREAMING_SNAKE'e çevrilir — sözlük anahtarları o biçimde.
    /// Karşılığı YOKSA kod olduğu gibi döner: uydurma ad ICAT EDİLMEZ,
    /// ve `ham_kayit_ekranda_guard` o hâli görebilsin diye gizlenmez.
    static func pasifAdi(_ kod: String) -> String {
        let buyuk = kod.contains("_")
            ? kod.buyukHarf(.kod)
            : kod.reduce(into: "") { acc, ch in
                if ch.isUppercase, !acc.isEmpty { acc.append("_") }
                acc.append(Character(ch.buyukHarf(.kod)))
            }
        let cozulen = AppLocale.t("stat.\(buyuk)")
        return cozulen == "stat.\(buyuk)" ? kod : cozulen
    }

    /// Pasif durum satırı (D6): "Lv 10 · ACTIVE" ya da "ASLEEP" (eşya adı
    /// bir üst satırda). Eski sunucu `passiveLevel` göndermezse yalnız durum.
    static func pasifDurumSatiri(_ slot: BadgeSlot) -> String {
        if slot.pasifUyuyor { return AppLocale.t("lfa.passive.state.asleep") }
        let durum = AppLocale.t("lfa.passive.state.active")
        guard let lvl = slot.passiveLevel else { return durum }
        return AppLocale.t("lfa.passive.level", TrueScale.exact(lvl, dil: AppLocale.paraDili)) + " · " + durum
    }

    private func badgePassiveSection(_ slot: BadgeSlot) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack {
                Text(AppLocale.t("lfa.badgePassive"))
                    .font(.inter(normalize(11), weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .tracking(1.5)
                Spacer()
                if slot.setComplete {
                    // 🔴 KADEME RENGİ BEŞ YÜZEYE BİRDEN BASILIYORDU
                    //    (2026-09-14 · indeks:21.199 · `karne/probe/equip-alt.png`)
                    //    etiket + ikon + değer + kart zemini + kart kenarı.
                    //    Sonuç: doygun pikselin %19'u KIRMIZI — oyuncunun
                    //    kazandığı kanıt, bir hata yüzeyi gibi okunuyordu.
                    // ⇒ KADEME KAPTA YAŞAR (zemin + kenar). İÇERİK bilgidir.
                    //   Üstelik bu etiket kademeyi ZATEN KELİMEYLE söylüyor
                    //   ("PARAGON"); rengi de taşıması saf tekrardır.
                    Text("PARAGON \(slot.paragon)")
                        .font(.inter(normalize(11), weight: .bold))
                        .foregroundStyle(Color.rdlSoluk)
                }
            }

            // B · KÖPRÜ — pasif kazanç sayfası.
            Button {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                showPassiveSheet = true
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "sparkles")
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(Color.brandCyan)

                    if let passive = slot.selectedPassive {
                        // 🔴 HAM KAYIT EKRANDAYDI (2026-09-15, alt kare kanıtı).
                        //
                        // Kare (`karne/probe/equip-alt.png`) şunu gösterdi:
                        //     OMEGATSU_MASTER
                        //     omegatsuMultiplier: 34031
                        // Birincisi sunucunun ENUM değeri, ikincisi JSON
                        // ALAN ADIdır. Oyuncu veritabanının kendi kelimelerini
                        // okuyordu — üstelik kuşanımın en gururlu satırında.
                        //
                        // ⚠ EMSAL ZATEN VARDI VE İKİZİ KULLANIYORDU:
                        //   `AnteroomShortlist` aynı kodları `stat.<KOD>`
                        //   anahtarlarıyla çeviriyor ve kendi başlığında
                        //   *"ham anahtar basılmaz"* diye yazıyor. Sözlükte
                        //   üç anahtar EN+TR hazır duruyordu. İKİZ KURALI.
                        //
                        // ⚠ ÇEVİRİSİ OLMAYAN KOD UYDURULMAZ: `AppLocale.t`
                        //   anahtar bulunamazsa anahtarın kendisini döndürür;
                        //   o yüzden `stat.` öneki düşürülüp kod OLDUĞU GİBİ
                        //   gösterilir — yanlış bir ad icat etmektense
                        //   ham kodu göstermek dürüsttür ve nöbet onu sayar.
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lfaVM.pasifEsyaAdi(passive))
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                            // KARAR 67 (D6) — pasif kendi (sahip olunan en
                            // yüksek kopyanın) seviyesinde çalışır; paragon
                            // rütbe ve çerçeve olarak yukarıda kalır. Uyuyan
                            // pasif silinmez, durumunu söyler.
                            Text(Self.pasifDurumSatiri(slot))
                                .rdlYazi(.rozet)
                                .skSatirSarar()   // #469: durum satırı küçülmez; sığmazsa sözcük arasından alt satır
                                .foregroundStyle(slot.pasifUyuyor ? Color.rdlSoluk : Color.brandCyan)
                            if slot.pasifUyuyor {
                                Text(AppLocale.t("lfa.passive.asleep.line"))
                                    .rdlYazi(.bilgi)
                                    .foregroundStyle(Color.rdlSoluk)
                            }
                            if let passives = slot.passives {
                                // ⚠ ADLANDIRAMADIĞIMI GÖSTERMİYORUM (ölçüldü):
                                //   sunucuda `passives` bir `Record<string, number>`
                                //   — SABİT bir anahtar listesi YOK, dolayısıyla
                                //   sözlüğe "hepsini" eklemek mümkün değil ve
                                //   eksik olanlara ad UYDURMAK yasak.
                                //   ⇒ Adı çözülen anahtar "Ad değer" olur;
                                //     çözülemeyen anahtarın ADI BASILMAZ, yalnız
                                //     DEĞERİ yazılır. Başlık zaten pasifin adını
                                //     söylüyor; makinenin alan adını oyuncuya
                                //     okutmaktansa sessiz kalmak dürüsttür.
                                let display = passives
                                    .map { çift -> String in
                                        // KARAR 66 — Ultimate statı Gold bonusudur ve
                                        // tavanıyla birlikte tek satırda okunur.
                                        if çift.key == LFAGoldBonusu.statAnahtari {
                                            return LFAGoldBonusu.satir(yuzde: çift.value)
                                        }
                                        let ad = Self.pasifAdi(çift.key)
                                        let deger = TrueScale.exactAmount(çift.value, dil: AppLocale.paraDili)
                                        return ad == çift.key ? deger : "\(ad) \(deger)"
                                    }
                                    .joined(separator: " · ")
                                Text(display)
                                    .font(.inter(normalize(10), weight: .medium))
                                    .foregroundStyle(Color.brandCyan)
                            }
                        }
                    } else {
                        Text(AppLocale.t(slot.setComplete ? "lfa.passive.select" : "lfa.passive.locked"))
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
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color(hex: slot.frameColor).opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .strokeBorder(Color(hex: slot.frameColor).opacity(0.2), lineWidth: 1)
                        )
                )
            }
            .disabled(!slot.setComplete)
        }
    }

    // MARK: - STATS Header — Laser Focus Line + Tutorial entry

    private var statsHeader: some View {
        ZStack {
            VStack(spacing: normalizeHeight(6)) {
                Text("STATS")
                    .font(.inter(normalize(11), weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .tracking(3)

                // Laser Focus Line
                LaserFocusLine(pulse: mrPulse)
                    .frame(maxWidth: normalizeWidth(220))
            }

            // Tutorial entry — info button on the trailing edge.
            // The sheet was declared but never reachable in this view; users
            // had to enter LFAPlayView and tap its info icon. Surfacing it
            // here too lets the Side-Navigator → Laser Focus Again row open
            // a populated stats screen + the in-game How to Play.
            HStack {
                Spacer()
                Button {
                    hapticFeedback()
                    showInfoSheet = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: normalize(14), weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(width: normalizeWidth(34), height: normalizeWidth(34))
                        .background(
                            Circle()
                                .fill(Color.rdlKart)
                                .overlay(
                                    Circle()
                                        .strokeBorder(Color.brandCyan.accentBorder(), lineWidth: 0.5)
                                )
                        )
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - MR Box

    /// MR (Match Rating) — kullanıcının en yüksek peak APS değeri (effort metric).
    /// signalVM.signalProgress.bestPeakAps WS sync ile güncel kalır.
    /// ZERO LAW (Doktrin 2. Kural) — ölçüm hiç alınmadıysa "—" yokluk işareti
    /// değil UNMEASURED. Yalnız GÖSTERİM; LFA mekaniğine/sayısına temas YOK.
    /// Okunmadıysa (ilerleme yok / alan gelmedi) "—": UNMEASURED bir SIFIR
    /// sözüdür ("ölçüldü, boş"), yokluğun değil (okunamaz_sifir_guard O1).
    private var mrValue: String {
        (signalVM.signalProgress?.bestPeakAps).map { ZeroLaw.measure($0) } ?? ZeroLaw.unknownTight
    }

    private var mrBox: some View {
        VStack(spacing: normalizeHeight(4)) {
            HStack(spacing: 4) {
                // 🔴 KADEME RENGİ, KADEME OLMAYAN BİR YÜZEYE SIZMIŞTI
                //    (2026-09-14 · indeks:21.201): `tierAncient` bir EŞYA
                //    KADEMESİ rengidir; MR bir eşya değil, SCORE ve COMBO'nun
                //    kardeşi olan bir ölçümdür. Aynı satırdaki üç ölçüm üç
                //    ayrı dilde konuşuyordu (camgöbeği · mor · turuncu).
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.system(size: normalize(7), weight: .medium))
                    .foregroundStyle(Color.brandCyan)

                Text(AppLocale.t("etiket.mr"))
                    .font(.inter(normalize(7), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))
                    .appBuyukHarf()
            }

            Text(mrValue)
                // ZERO LAW — kelimeye düşerse punto küçülür, kutu sıçramaz.
                .font(.inter(normalize(ZeroLaw.isWord(mrValue) ? 8 : 18), weight: .bold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: normalize(22))
                .accessibilityLabel((signalVM.signalProgress?.bestPeakAps).map { ZeroLaw.measureVoice($0, label: AppLocale.t("a11y.noun.matchRating")) }
                    ?? "\(AppLocale.t("a11y.noun.matchRating")) \(ZeroLaw.unknown)")
                // MR, SCORE ve COMBO ile AYNI ailedendir — üçü de bir
                // koşunun ölçüsüdür. Elle kurulmuş üç duraklı turuncu
                // gradyan yerine kardeşlerinin dili.
                .foregroundStyle(
                    LinearGradient(
                        colors: [.lfaFirstBlue, .lfaSecondBlue, .lfaThirdBlue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .contentTransition(.numericText())

            Text(AppLocale.t("lfa.mr.peakAps"))
                .font(.inter(normalize(6), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)

            // Mini laser accent
            Rectangle()
                .fill(Color.rdlMetin.opacity(mrPulse ? 0.25 : 0.08))
                .frame(width: normalizeWidth(40), height: 0.5)
                .shadow(color: .white.opacity(mrPulse ? 0.2 : 0.05), radius: 2)
        }
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(12))
        // 2026-05-04 — User feedback: "Laser Focus Again" yazısının altındaki
        // beyaz translucent rounded-rect zemin (background + border + shadow)
        // istenmiyordu. mrBox content (MR header + value + caption + accent
        // line) artık flat — sayfa zemini üzerinde sade gözükür.
    }
}

#Preview {
    LFAGame()
        .environmentObject(LFAViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAStore())
        .environmentObject(MainFlowRouter())
}
