//
//  PurchaseScreen.swift
//  CryptoHighway
//
//  Purchase-Screen — bağımsız sayfa.
//  Top-Navigator Gold-Count veya Side-Navigator Purchase butonu ile açılır.
//

import StoreKit
import SwiftUI

// MARK: - Tab Enum

enum PurchaseTab: String, CaseIterable {
    case subscriptions = "Subscriptions"
    case gold = "Gold"
    case packs = "Packs"

    /// Ekranda görünen ad. `rawValue` KİMLİKTİR (deep-link + durum) ve
    /// çevrilemez; gösterim ondan AYRI tutulur. `Gold` kanonik → EN kalır.
    var displayName: String {
        switch self {
        case .subscriptions: return AppLocale.t("purchase.tab.subscriptions")
        case .gold:          return AppLocale.t("purchase.tab.gold")
        case .packs:         return AppLocale.t("purchase.tab.packs")
        }
    }
}

// MARK: - IAP Product IDs

enum SubscriptionProductID: String, CaseIterable {
    case basic    = "com.cryptohighway.sub.basic"
    case premium  = "com.cryptohighway.sub.premium"
    case pro      = "com.cryptohighway.sub.pro"
    case ultimate = "com.cryptohighway.sub.ultimate"

    /// Backend `SubscriptionPlan.tierLevel` ile birebir eşleşmeli (seed: 1/2/3/4).
    var tierLevel: Int {
        switch self {
        case .basic:    return 1
        case .premium:  return 2
        case .pro:      return 3
        case .ultimate: return 4
        }
    }

    /// MONEY IN — TAÇ TÖRENİ + browse çerçevesi TEK kaynaktan okur: satın alma
    /// coronation payload'ı (buy success) ile browse kart çerçeve süsü aynı
    /// rank/renk/başlığı paylaşır → browse tarafı satın alınca DÜŞECEK TACI önizler.
    var ascension: (accentHex: String, rank: Int, title: String, subtitle: String) {
        switch self {
        // 🔴 HEX LİTERALLERİ SÖKÜLDÜ (2026-08-17) — palet artık `Color.swift`te
        // ve BURASI ONU OKUR. Sebep ölçüldü: bu tabloda Pro `A78BFA` (mor)
        // yazarken `Color.tierPro` `FF8C00` (turuncu) taşıyordu ve İKİSİ AYNI
        // EKRANDA kullanılıyordu (`:835 tierColor: .tierPro` + `:854 rank:
        // …ascension.rank`). Sonuç: browse'da turuncu, taç töreninde mor —
        // yani bu bloğun kendi sözü ("browse satın alınca DÜŞECEK TACI
        // önizler") yalnız Pro'da KIRIKTI. Token'a bağlanınca iki yerde iki
        // değer yazmak imkânsız hâle geldi. Gerekçe zinciri Color.swift'te.
        case .basic:    return (Color.tierBasicHex, 0, AppLocale.t("purchase.asc.basic.title"), AppLocale.t("purchase.asc.basic.sub"))
        case .premium:  return (Color.tierPremiumHex, 1, AppLocale.t("purchase.asc.premium.title"), AppLocale.t("purchase.asc.premium.sub"))
        case .pro:      return (Color.tierProHex, 2, AppLocale.t("purchase.asc.pro.title"), AppLocale.t("purchase.asc.pro.sub"))
        case .ultimate: return (Color.tierUltimateHex, 3, AppLocale.t("purchase.asc.ultimate.title"), AppLocale.t("purchase.asc.ultimate.sub"))
        }
    }
}

let starterPackProductID = "com.cryptohighway.pack.starter"

let allPurchaseProductIDs: [String] = SubscriptionProductID.allCases.map(\.rawValue) + [starterPackProductID]

// MARK: - Main View

struct PurchaseScreen: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var iapManager: IAPManager
    @ObservedObject private var vipVM = VIPViewModel.shared
    @Environment(\.dismiss) var dismiss

    @State var selectedTab: PurchaseTab
    @State private var vipCardAppeared = false
    /// Apple alımı tamamlamadan döndüğünde üstte beliren dürüst not.
    @State private var tamamlanmadiNotu = false
    /// X348 · D2 — bu kopya ekranda mı (yerinde sekme isteğine yalnız görünen kopya yanıtlar). SAYAÇ, bayrak değil:
    /// `onAppear` / `onDisappear` sırasız gelse de (yeni görünüm önce, eskinin kaybolması sonra) toplam doğru kalır.
    @State private var gorunurluk = 0
    private var ekranda: Bool { gorunurluk > 0 }
    /// X367 · denetim tur 18 madde 4 (Liderlik ile aynı kalıp) — görünmezken gelen Mağaza isteğinin sırası; `onAppear`ta uygulanır.
    @State private var bekleyenSira: Int?

    // MARK: - TEK SUNUM YUVASI (PK-teknik-03)
    //
    // ═══ KUSUR NEYDİ ═══════════════════════════════════════════════════════
    // Bu tipin modifier zincirinde ÜÇ ayrı sheet sunumu ARKA ARKAYA asılıydı —
    // `$showStoreGuide` · `$showTermsSheet` · `$showPrivacySheet`, hepsi
    // `.toolbar(.hidden, for: .navigationBar)` ile `.task { loadProducts }`
    // arasında.
    //
    // ═══ NASIL GÖRÜNÜYORDU ═════════════════════════════════════════════════
    // HİÇ GÖRÜNMÜYORDU — kusurun tamamı bu. SwiftUI'da aynı güncelleme turunda
    // iki sunum istenirse İKİNCİSİ SESSİZCE DÜŞER: hata yok, log yok, ekran
    // hiç oluşmaz. Ve burada sessiz düşüşün bedeli doğrudan İNCELEMEDİR:
    // Apple 3.1.2, abonelik paywall'ının Terms of Use (EULA) ve Privacy
    // Policy'ye FONKSİYONEL link taşımasını şart koşar — incelemeci tam bu iki
    // bağlantıyı dener. Açılmayan yasal sheet = RET, üstelik ekranda hiçbir iz
    // bırakmadan. Zincirin ikinci ve üçüncü halkası tam olarak o ikisiydi.
    //
    // ═══ NEDEN BU ÇÖZÜM ════════════════════════════════════════════════════
    // Yuva TEK olunca "aynı turda iki sunum" durumu artık TEMSİL EDİLEMEZ:
    // `PurchaseSheet?` tek değer taşır. Kaçan bir dal enum'a eklenmeden
    // yazılamaz, yani zincir sessizce yeniden doğamaz. `EmptyView().sheet`
    // ayrıştırması bu depoda ÇALIŞMIYOR (NewTerminalView'de kayıtlı,
    // GEREK-1499) — tek yol budur. Emsal: `ProfileSubViews/AccountInfo.swift`
    // (6 → 1, PK-teknik-04). Mandal: `tools/numbers/sheet_zinciri_guard.py`.
    //
    // ⚠ `GoldContent`teki `$showCurrencyPrimer` sheet'i BU YUVAYA ALINMADI:
    // ayrı `struct`, ayrı modifier zinciri. O tipin tek yuvası zaten odur ve
    // bu zincirle aynı sunum yarışını paylaşmaz.
    private enum PurchaseSheet: String, Identifiable {
        // Apple 3.1.2 — paywall'dan Terms (EULA) + Privacy Policy erişilebilir olmalı.
        case storeGuide, terms, privacy
        var id: String { rawValue }
    }

    @State private var activeSheet: PurchaseSheet?
    // MLBB "senin main'in sahnede parlar" — kuşanılan doktrin (STILL HAND altın /
    // STORMBORN cyan / UNBROKEN turuncu) mağaza girişinde present olur; kuşanılmamışsa
    // nil → nötr (mevcut brandCyan / brand görünümü BİREBİR korunur).
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var wornAccent: Color? { IdentitySet(rawValue: identityLineRaw)?.accent }
    /// Girişte tek-atış "senin mağazan" glow sürücüsü (PREMIUM sparkles). repeatForever YOK.
    @State private var entryReveal: CGFloat = 0
    /// Seçili sekme tek-atış accent bloom sürücüsü (Main-Navigator "senin ışığı" deseni).
    /// X310 · G14: ışık artık seçili HAPIN kendisinde (ayrı alt çizgi yok); durağanda 0.
    @State private var tabBloom: CGFloat = 0

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser scaffolding (IAP sayfası — MONEY IN'e
            // yakın, kullanıcı sıkça görür).
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 50,
                    height: normalizeHeight(280),
                    // MLBB sahne ışığı: kuşanılan doktrin accent'i (nötr: brandCyan).
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                // Header
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // HUD title strip
                // MLBB "senin mağazan" — kuşanılan doktrin girişte present olur:
                // sparkles + PREMIUM doktrin accent'iyle renklenir (nötr: brandCyan),
                // sparkles girişte tek-atış glow ile parlar (repeatForever YOK).
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "sparkles")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                        // F2.1 (2026-08-12) — KUŞANMA ŞARTI KALKTI. Glow'un rengi
                        // zaten `brandCyan`; yani bu ışık DOKTRİN BİLGİSİ TAŞIMIYOR,
                        // kapı yalnız kuşanmamış oyuncuya (hesapların %92'si)
                        // göstermiyordu. B0'ı fakirleştiriyor ama B1'i
                        // zenginleştirmiyordu — kimlik merdiveninin yasası
                        // "her basamak bir öncekinin GÖRÜNÜR farkı" (§4.10.D.2).
                        .shadow(
                            color: Color.brandCyan.glowShadow(),
                            radius: normalize(2 + 6 * entryReveal)
                        )
                    Text(AppLocale.t("etiket.premium"))
                        .foregroundStyle(Color.brandCyan)
                        .rdlYazi(.bolum)
                    Spacer()

                    // ══ K7 HÜKMÜ (2026-08-12) — MAĞAZA REHBERİ AÇILDI ═══════
                    //
                    // `StoreGuideModal` 104 satır YAZILI ve `showStoreGuide = true`
                    // repoda SIFIR sonuç veriyordu: mağazanın en dürüst anlatım
                    // yüzeyi hiç açılamıyordu.
                    //
                    // Skil `§8`: "bir arayüz kararı bir eşiği hareket
                    // ettiriyorsa motor konuşur." Bu yüzey KESİNLİK eşiğini
                    // düşürür → motor konuşur ve açılmasından yanadır.
                    //
                    // AMA AUTO-PRESENT DEĞİL: `CoachmarkEngine:157-162` ".purchase
                    // turu BİLEREK YOK" diye mühürlü ve 2025-26 retention bulgusu
                    // zorunlu anlatımın bağı DÜŞÜRDÜĞÜNÜ söylüyor. Kapı ⓘ'dir —
                    // isteyen çeker, kimse zorlanmaz. Emsal: aynı ekrandaki
                    // "WHAT IS GOLD?" bloğu (:1670).
                    Button {
                        hapticFeedback()
                        activeSheet = .storeGuide
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.brandCyan.opacity(0.75))
                    }
                    .buttonStyle(LFAPressStyle())
                    .accessibilityLabel(Text(LocalizedStringKey("purchase.guide.a11y")))
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))
                .onAppear {
                    vipVM.fetchIfStale()
                    // 🔴 MONEY IN — HUNİNİN EKSİK HALKASI (Ö-3, 2026-08-12).
                    // Bugüne dek mağazanın GÖRÜLDÜĞÜ hiçbir yerde ölçülmüyordu:
                    // `purchase_success` vardı ama paydası yoktu. "Kaç kişi
                    // vitrini gördü, kaçı ödedi" sorusunun payda tarafı burası.
                    // `store_view` = ekran açıldı; `store_tab_view` = hangi
                    // rafa baktı (abonelik / Gold / paket) — ikisi ayrı soru.
                    AnalyticsManager.shared.track(
                        "store_view", props: ["tab": selectedTab.rawValue.lowercased()]
                    )
                    // Oturum-girişi tek-atış glow: 1'e snap → 0'a easeOut decay.
                    entryReveal = 1
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.6))) { entryReveal = 0 }
                }

                // FAZ-5 — VIP status card (yalnız VIP aktifken; tap → VIP Hub).
                if vipVM.available, let s = vipVM.status {
                    vipStatusCard(s)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                        .scaleEffect(vipCardAppeared ? 1 : 0.96)
                        .opacity(vipCardAppeared ? 1 : 0)
                        .onAppear {
                            withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.8))) {
                                vipCardAppeared = true
                            }
                        }
                }

                // ═══ EKONOMİNİN SÖZLEŞMESİ — VİTRİNİN KENDİSİNDE ═══════
                //
                // 🔴 ÖLÇÜLDÜ (2026-09-08, TALEP-44 #18): sözleşme VARDI ama
                // bir DOKUNUŞ ARKASINDAYDI — "Subscriptions Guide" modalında
                // (`guide.p1x.i2`: *"P1X CANNOT be purchased with real money"*).
                // Yani oyuncunun ödeme kararını verdiği ekranda, bizim en
                // önemli sözümüz GÖRÜNMÜYORDU. Bir sözleşme, kararın ALINDIĞI
                // yerde okunmazsa sözleşme değildir.
                //
                // Cümle bir SATIŞ ARACI DEĞİL bir SINIRDIR: ne SATMADIĞIMIZI
                // söyler. Baskı dili yok, kıtlık yok, aciliyet yok — E-05'in
                // ("ödeme butonunun üstünde baskı aracı olmaz") tam tersi
                // yönde çalışır. Rehber modalı YERİNDE KALIR; bu satır onun
                // yerine geçmez, kapağı olur.
                //
                // ⚠ ALTIN DEĞİL: kazanılmışın rengi brandGold'dur; bu bir
                // beyan satırı, bir kazanım işareti değil.
                Text(AppLocale.t("purchase.economy.contract"))
                    .rdlYazi(.mantra)
                    .foregroundStyle(Color.rdlSolukAcik)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(8))
                    .accessibilityIdentifier("purchase.economy.contract")

                // Tab Bar
                purchaseTabBar
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))

                // Content
                ScrollView(showsIndicators: false) {
                    switch selectedTab {
                    case .subscriptions:
                        SubscriptionsContent()
                    case .gold:
                        GoldContent()
                    case .packs:
                        PacksContent()
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                // Footer disclaimer + legal links
                // Plan §60 PASS 8 — text polish
                // Apple 3.1.2 — abonelik ödeme ekranı Terms of Use (EULA) +
                // Privacy Policy'ye fonksiyonel link içermek ZORUNDA.
                // Görsel tur 2026-08 — (1) şerit Localizable üzerinden TR'ye
                // düşüyordu; store yüzeyi EN-kanonik (kart copy'leri, butonlar,
                // rozetler) → şerit de aynı dili takip eder (verbatim EN).
                // ⚠ 2026-08-16 — KURAL AYNI, PREMİS DEĞİŞTİ: yüzeyin kendisi
                // TR'ye çevrildi (Abonelikler · Paketler · İLK ALIMDA ·
                // Abone Ol · RONIN YOLU · KOLEKSİYONUNDA…). Aynı kural artık
                // şeridin de TR olmasını gerektiriyor. Üstelik bu COMPLIANCE
                // metnidir (F3.1: "TÜM compliance metni [Ç]") ve Apple 3.1.2
                // dipnotun görünmesini değil ANLAŞILMASINI ister.
                // (2) Şeridin arkasında scrim yoktu; kart başlıkları şeridin
                // gri metnine karışıyordu → tam-genişlik gradient scrim.
                VStack(spacing: normalizeHeight(4)) {
                    // 🔴 DİPNOT SEKMEYE GÖRE AYRIŞIR (2026-09-14).
                    //
                    // Bu blok `switch selectedTab`in DIŞINDA duruyor ve tek bir
                    // cümle basıyordu: "Auto-renew monthly. Cancel in Settings."
                    // Ama GOLD ve PACKS sekmelerindeki ürünler TÜKETİLİR
                    // (tek seferlik satın alma), abonelik DEĞİL. Oyuncu $0.99'luk
                    // altın kesesini alırken "aylık otomatik yenilenir" okuyordu:
                    //   · aldığı şey hakkında YANLIŞ bir cümle,
                    //   · ve tam PARA KAPISINDA üretilen bir tereddüt
                    //     ("beni her ay borçlandıracak mı?").
                    //
                    // ⚠ Apple 3.1.2 yenileme bildirimini ABONELİK ödeme
                    //   ekranında ŞART koşar — tüketilir ürün ekranında değil.
                    //   Terms/Privacy bağlantıları her sekmede KALIR (aşağıda);
                    //   ayrışan yalnız yenileme cümlesidir.
                    Text(AppLocale.t(selectedTab == .subscriptions
                                     ? "purchase.legal.autorenew"
                                     : "purchase.legal.onetime"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .multilineTextAlignment(.center)

                    HStack(spacing: normalizeWidth(6)) {
                        Button {
                            hapticFeedback()
                            activeSheet = .terms
                        } label: {
                            Text(AppLocale.t("purchase.legal.terms"))
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(Color.rdlVurgu)
                        }
                        Text("·")
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        Button {
                            hapticFeedback()
                            activeSheet = .privacy
                        } label: {
                            Text(AppLocale.t("purchase.legal.privacy"))
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(Color.rdlVurgu)
                        }
                    }
                }
                .padding(.horizontal, normalizeWidth(24))
                .padding(.top, normalizeHeight(8))
                .padding(.bottom, normalizeHeight(8))
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [
                            Color.rdlGolge(0),
                            Color.rdlGolge(0.45),
                            Color.rdlGolge(0.6),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                )
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // X60-550: sayfa başlığı EKRANIN kökünde. Önce yalnız Subscriptions
        // sekmesinin içindeydi → Gold/Packs doğrudan açılınca başlık önceki
        // sayfada kalıyordu (ölçüldü: Gold/Packs karesinde «ACTIVITY»).
        .pageTitle(AppLocale.t("page.store"))
        // ⬇︎ ÜÇ SUNUM, TEK YUVA (PK-teknik-03). Gerekçe `PurchaseSheet`
        // tanımında; kısası: burada üç `.sheet(isPresented:)` zincirlenmişti ve
        // SwiftUI aynı turda ikincisini SESSİZCE düşürüyordu — düşenler Apple
        // 3.1.2'nin zorunlu tuttuğu Terms ve Privacy yüzeyleriydi.
        .sheet(item: $activeSheet) { hangi in
            switch hangi {
            case .storeGuide: StoreGuideModal()
            case .terms:      TermsOfUseSheet()
            case .privacy:    PrivacyPolicySheet()
            }
        }
        .task {
            await iapManager.loadProducts(ids: allPurchaseProductIDs)
        }
        // 🔴 ÖDEYEN%'in PAYDASI (2026-08-22). `store_view` yukarıda (HUD
        // şeridinin `.onAppear`ında) DURUYOR ve anlamı değişmedi — "Store
        // ekranı açıldı". `paywall_view` ondan BAŞKA bir soruyu yanıtlar:
        // "oyuncu bir ödeme yüzeyi gördü mü?" — ve bu ekran o yüzeylerden
        // yalnız BİRİ. Diğer üçü (Highway Pass CTA · Live Event pack rafı ·
        // Caravan yetersiz-bakiye duvarı) aynı adı `surface` ile taşır, yani
        // payda dört yüzeyden toplanır ama yüzeye göre dilimlenebilir kalır.
        // Kök zincire bağlı: bu ekranın TAMAMI vitrindir, bir alt bloğu değil.
        .paywallView(.store)
        // 🔴 TAMAMLANMAYAN ALIM SESSİZ GEÇMEZ (2026-09-18 · Reader TestFlight 393).
        //   Apple onay sayfasını göstermeden "userCancelled" döndürdüğünde oyuncu
        //   şifre girip hiçbir şey görmüyordu. Cümle SUÇLAMAZ ("vazgeçtin" demez —
        //   çoğu kez vazgeçmedi) ve BASKI kurmaz; yalnız gerçeği söyler: ücret
        //   alınmadı, tekrar dokunabilirsin.
        .overlay(alignment: .top) {
            if tamamlanmadiNotu {
                Text(AppLocale.t("purchase.notCompleted"))
                    // Anlamsal rol: oyuncu yazıyı büyüttüyse not da büyür
                    // (dinamik_tip_guard — sabit punto mandalı).
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.rdlDerinlik)
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .stroke(Color.statusAlarm.opacity(0.3), lineWidth: 1)
                            )
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(24))
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
        // `.task(id:)` — yeni bir tamamlanmayan alım gelince önceki bekleme İPTAL
        // olur ve not yeniden sayar; ekran kapanırsa bekleme de biter.
        // `asyncAfter` BİLEREK kullanılmadı: zamanlayıcıyla kurulan ikinci vuruşu
        // Reduce Motion kapısı görmez (hareket_dili_guard H3).
        .task(id: iapManager.tamamlanmayanAlimAni) {
            guard iapManager.tamamlanmayanAlimAni != nil else { return }
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.25))) { tamamlanmadiNotu = true }
            try? await Task.sleep(nanoseconds: 4_500_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { tamamlanmadiNotu = false }
        }
    }

    // MARK: - Tab Bar

    /// FAZ-5 — kompakt VIP status card (paywall üstü). Tap → VIP Hub. Kozmetik/
    /// statü — pay-to-win yok. Karanlıkken (available:false) hiç render edilmez.
    private func vipStatusCard(_ s: VipStatusData) -> some View {
        let accent: Color = (s.color.flatMap { $0.isEmpty ? nil : Color(hex: $0) }) ?? .brandPurple
        let active = s.activePerksEnabled ?? false
        return Button {
            hapticFeedback()
            SFXManager.shared.playEnhanced(ActionSound.select)
            router.pushVipStatus()
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.16))
                        .frame(width: normalize(44), height: normalize(44))
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(16), weight: .bold))
                        .foregroundStyle(accent)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: normalizeWidth(6)) {
                        Text(s.tierName ?? "Standard")
                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                            .foregroundStyle(accent)
                            .tracking(0.5)
                        if active {
                            Text(AppLocale.t("purchase.vip.active"))
                                .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                                .foregroundStyle(Color.brandGreen)
                                .tracking(1)
                                .padding(.vertical, 2)
                                .padding(.horizontal, normalizeWidth(4))
                                .brandChipBackground(accent: Color.brandGreen)
                        }
                    }
                    if let next = s.nextTier {
                        ProgressView(value: min(1.0, Double(s.pointsIntoTier ?? 0) / Double(max(1, s.pointsForNextTier ?? 1))))
                            .progressViewStyle(SpacedLinearProgressStyle(
                                height: normalizeHeight(4),
                                filledColor: accent,
                                backgroundColor: Color.rdlGirdi
                            ))
                            .frame(width: normalizeWidth(150))
                        // ZERO LAW (Doktrin 2. Kural) — "0 pts to X" / "0 lifetime
                        // pts" basılmaz; VIP puanı efor sayacıdır, para değil.
                        Text(next.pointsNeeded > 0
                             ? AppLocale.plural("purchase.vip.ptsTo",
                                               formatToShortNumber(next.pointsNeeded, dil: AppLocale.paraDili), next.name,
                                               next.pointsNeeded)
                             : String(format: AppLocale.t("purchase.vip.ready"), next.name.buyukHarf(.kod)))
                            .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    } else {
                        let lifetime = s.lifetimePoints ?? 0
                        Text(lifetime > 0
                             ? AppLocale.plural("purchase.vip.lifetimeMax", formatToShortNumber(lifetime, dil: AppLocale.paraDili), lifetime)
                             : String(format: AppLocale.t("purchase.vip.lifetimeNone"), ZeroLaw.notYet))
                            .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12), weight: .bold))
                    .foregroundStyle(accent.opacity(0.6))
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(accent.opacity(0.1))
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(accent.opacity(0.35), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    /// Sekme geçişinin TEK yolu: şeritteki dokunuş ve yerinde Mağaza isteği (X348 · D2) aynı his + hareket.
    /// X367 · denetim tur 18 madde 4 — görünmezken gelen kendi isteği, Mağaza göründüğü an (Liderlik `bekleyeniUygula` ile
    /// aynı yol); başka kopya tüketip sıfırladıysa `onChange` bekleyeni düşürmüştür.
    private func bekleyeniUygula() {
        guard let sira = bekleyenSira else { return }
        bekleyenSira = nil
        guard let istek = router.yerindeIstek, istek.sira == sira, case let .purchase(sekme) = istek.ekran else { return }
        router.yerindeIstek = nil
        guard selectedTab != sekme else { return }
        sekmeyiSec(sekme)
    }

    private func sekmeyiSec(_ tab: PurchaseTab) {
        hapticFeedback()
        withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
            selectedTab = tab
        }
    }

    private var purchaseTabBar: some View {
        HStack(spacing: 0) {
            ForEach(PurchaseTab.allCases, id: \.self) { tab in
                Button {
                    sekmeyiSec(tab)
                } label: {
                    Text(tab.displayName)
                        .font(.inter(normalize(12), weight: .semibold))
                        // Seçili sekme 'senin' renginde (nötr: .white).
                        .foregroundStyle(selectedTab == tab ? Color.brandCyan : Color.rdlMetin.opacity(0.4))
                        // X60-F C9 → F2: segment rolü tek ölçü — dilim dokunma tabanı (44) + kap payı
                        // 2×2 = `RDLOlcu.seritBoyu` (48); Pro `DoctrineSegmentedControl` ile aynı (X60-C).
                        .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
                        .contentShape(Rectangle())
                        .background {
                            if selectedTab == tab {
                                Capsule()
                                    // Nötr: Color.brand.opacity(0.25) (mevcut), kuşanılmışsa accent tint.
                                    .fill(Color.brandCyan.opacity(0.25))
                                    // "Senin" ışığı (bloom) HAPIN ışığı: tek atış yükselir ve söner;
                                    // durağanda (`tabBloom` 0) görünmez — yerleşim kaymaz, ek şekil yok.
                                    .shadow(color: Color.brandCyan.glowShadow().opacity(tabBloom),
                                            radius: normalize(3 + 7 * tabBloom))
                            }
                        }
                        // X310 · G14 — seçili segmentin TEK işareti hap. Hapın altındaki alt çizgi
                        // kalktı: iki işaret üst üste biniyor, çizgi segment kenarına taşıyordu
                        // (TF 2017 tur 2 · 45 · 85). Emsal `DoctrineSegmentedControl` (Pro): yalnız hap.
                        // Bloom efekti korunur, hapa taşındı (orkestra 6fcba1c4 düzeltmesi).
                }
            }
        }
        .padding(RDLOlcu.seritKapPayi)
        .background(
            Capsule().fill(Color.rdlMetin.opacity(0.06))
        )
        .onChange(of: selectedTab) { _, newTab in
            AnalyticsManager.shared.track(
                "store_tab_view", props: ["tab": newTab.rawValue.lowercased()]
            )
            triggerTabBloom()
        }
        // X348 · D2 — Mağaza üstteyken gelen Mağaza rotası (yan menü › Store · `/store` · Caravan / Pass CTA'sı)
        // ikinci kopya itmez (çift itme yasası); istenen sekme BURADA, yerinde seçilir — `terminalDeeplink`
        // kalıbı. Sekme şeridindeki dokunuşla aynı his ve hareket; sekme zaten o ise hiçbir şey olmaz (sessiz).
        // Yalnız görünen kopya yanıtlar (başka sekmenin canlı yığınındaki Mağaza değil).
        .onChange(of: router.yerindeIstek) { _, istek in
            guard let istek, case let .purchase(sekme) = istek.ekran else { bekleyenSira = nil; return }
            guard ekranda else { bekleyenSira = istek.sira; return }
            router.yerindeIstek = nil
            guard selectedTab != sekme else { return }
            sekmeyiSec(sekme)
        }
        .onAppear {
            gorunurluk += 1
            bekleyeniUygula()
            // Girişte seçili sekme bir kez "senin" ışığıyla canlı gelir
            // (MLBB lobide main-hero'n parlar).
            triggerTabBloom()

            // 🔴 PARA KARARI EKRANDA (2026-08-17) — auto-present tören inmez.
            // Bulgu `karne/probe/store.png` ile ÖLÇÜLDÜ: set-tamamlama töreni
            // tam bu ekranın üstünde duruyordu, metinler üst üste binmişti.
            // Gerekçe ve sızma korumaları `CelebrationExclusion` tanımında.
            // BU EKRAN TEK YAZICIDIR; temizlik aşağıdaki `onDisappear`da.
            CelebrationExclusion.moneySurfaceActive = true
        }
        .onDisappear {
            gorunurluk -= 1
            // ÇİFTİN İKİNCİ YARISI — bu satır olmadan bayrak asılı kalır ve
            // TÜM auto-present törenler sessizce ölür. `modalSheetActive`in
            // `IdentityClaimCeremonyHost`teki set/clear deseniyle aynı.
            CelebrationExclusion.moneySurfaceActive = false
        }
    }

    /// Tek-atış bloom (sekme seçimi + giriş). repeatForever YOK; 1'e snap →
    /// 0'a easeOut decay. F2.1 (2026-08-12): eski `guard wornAccent != nil`
    /// kalktı — bloom `brandCyan` çiziyor, doktrin accent'i değil; kapı yalnız
    /// ödememiş oyuncunun mağazasını sessizleştiriyordu.
    private func triggerTabBloom() {
        tabBloom = 1
        withAnimation(RDLMotion.honest(RDLMotion.arrive)) { tabBloom = 0 }
    }

}

// MARK: - Subscriptions Content

private struct SubscriptionsContent: View {
    @EnvironmentObject var iapManager: IAPManager
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var subscriptionVM = SubscriptionStatusViewModel()
    // MONEY IN — kuşanılan doktrin (Ryu): paywall'ı "yolunu sahiplen" ANDı
    // olarak çerçeveler. Kuşanılmamışsa nil → nötr paywall BİREBİR korunur.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var isRestoring = false
    // KALKAN §6-7 — restore geri bildirimi. `Bool` DEĞİL sonuç (2026-08-17):
    // bayrak, `AppStore.sync()` düşüp tarama hiç yapılamadığında bile
    // "tamamlandı · teslim bekleyenler yeniden işleme alındı" diyordu.
    @State private var restoreOutcome: IAPManager.RestoreOutcome?

    /// Restore akışı — hem alt buton hem PARA ALINDI hata alert'i çağırır.
    /// Tek yerden: iki kopya arasında davranış ayrışmasın.
    private func runRestore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task {
            let sonuc = await iapManager.restorePurchases()
            subscriptionVM.fetchActiveSubscription()
            userVM.getUserWallet(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
            isRestoring = false
            restoreOutcome = sonuc
        }
    }
    @State private var purchaseError: String?
    @State private var showError = false
    /// Hata BAŞLIĞI ödeme alınıp alınmadığına göre değişir. Sabit "Purchase Error"
    /// başlığı, gövdedeki "Ödemen alındı, teslimat kuyrukta" cümlesini yalanlıyordu
    /// (aynı ekranda iki karşıt gerçek). paymentTaken bugüne dek yalnız closure
    /// içinde yaşayan yerel bir değişkendi; başlığa ulaşamıyordu.
    @State private var purchaseErrorPaymentTaken = false
    /// Hata MİSAFİR DUVARI mı — alert'in ilerleten aksiyonunu belirler.
    /// Misafir duvarında `paymentTaken` false olduğu için eski kod HİÇBİR
    /// ilerleten aksiyon çizmiyordu: çıkmaz. Bkz. `PurchaseAlerts.swift`.
    @State private var purchaseErrorGuestWall = false
    @State private var isPurchasing = false
    // Dalga 4 P2 — jenerik "Success" alert'i emekli: satın alınan tier
    // kartının İÇİNDE grant-reveal sahnesi (2.2s, sonra ACTIVE haline döner).
    @State private var purchasedTier: SubscriptionProductID?

    /// Kullanıcının aktif tier seviyesi — 0 = yok, 1 = basic, 2 = premium, 3 = pro, 4 = ultimate.
    private var activeTierLevel: Int {
        subscriptionVM.subscription?.tierLevel ?? 0
    }

    /// Early adopter Basic grant'ı mı — Basic tier badge'ini farklı göstermek için.
    private var isBasicEarlyAdopter: Bool {
        guard let sub = subscriptionVM.subscription, sub.tierLevel == 1 else { return false }
        return sub.isEarlyAdopterGrant
    }

    private func isTierActive(_ productID: SubscriptionProductID) -> Bool {
        productID.tierLevel <= activeTierLevel
    }

    /// Kullanıcının BİR SONRAKİ basamağı mı — henüz aktif değil + tam bir üst tier.
    /// Ascension Ladder: bu kart "YOUR NEXT ASCENSION" olarak vurgulanır.
    private func isNextAscension(_ productID: SubscriptionProductID) -> Bool {
        !isTierActive(productID) && productID.tierLevel == activeTierLevel + 1
    }

    private func purchase(_ productID: SubscriptionProductID) {
        guard !isPurchasing else { return }
        isPurchasing = true
        // 🔴 PAYDA BURADA DOĞAR (2026-08-22) — `purchase_fail`in ve
        // `purchase_success`in ikisi de bu ana bölünür.
        //
        // YER SEÇİMİ BİLEREK ÜRÜN ARAMASINDAN ÖNCE: aşağıdaki
        // `client.product_not_found` dalı da bir BAŞARISIZ satın almadır ve
        // start'ı StoreKit çağrısının dibine koysaydık o başarısızlığın
        // paydası olmazdı — `fail/start` 1'i aşabilir, yani imkânsız bir oran
        // basardık. Yeniden-giriş kilidi (`guard !isPurchasing`) YUKARIDA
        // olduğu için çift dokunuş burayı ikinci kez ateşleyemez.
        AnalyticsManager.shared.trackPurchaseStart(
            productID: productID.rawValue, kind: "sub", surface: .store
        )
        Task {
            guard let product = iapManager.products.first(where: { $0.id == productID.rawValue }) else {
                // KALKAN §6-2 + 2.1 riski: "birazdan gelir" vaadi yalan olabilirdi;
                // lock-step dürüst anahtar (ücret alınmadı cümlesiyle).
                purchaseError = AppLocale.t("offer.fault.productUnavailable")
                purchaseErrorPaymentTaken = false
                purchaseErrorGuestWall = false
                showError = true
                SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                AnalyticsManager.shared.trackPurchase(
                    "purchase_fail", productID: productID.rawValue, kind: "sub",
                    // Bu dalda Error nesnesi YOK: ürün StoreKit kataloğunda
                    // bulunamadı. Sebep uydurulmaz, olduğu gibi adlandırılır.
                    extra: ["reason": "client.product_not_found"]
                )
                isPurchasing = false
                return
            }
            // KALKAN §6-3 — ödeme-öncesi/sonrası hata AYNI cümleyi taşıyamaz:
            // para alındıktan sonra düşen backend çağrısında doğru söz korku
            // değil GÜVENCEDİR (kuyruk her açılışta yeniden teslim eder).
            var paymentTaken = false
            do {
                guard let transaction = try await iapManager.purchase(product) else {
                    // 🔴 SESSİZ SON KAPANDI (2026-08-22). Bu dal bugüne dek
                    // HİÇBİR ŞEY yazmıyordu: `purchase_start` gelince bu ray
                    // "başlayan ama hiç bitmeyen" satın almalarla dolar ve
                    // aradaki fark ÇÖKME mi İPTAL mi ayırt edilemezdi.
                    //
                    // SEBEP UYDURULMADI: `IAPManager.purchase` iki hâlde `nil`
                    // döner — `.userCancelled` ve `@unknown default`. Çağrı
                    // yeri ikisini AYIRT EDEMEZ, o yüzden ad çağrı yerinin
                    // BİLDİĞİ şeydir: işlem dönmedi. (Bugün tek gerçek üretici
                    // iptaldir; `.pending` ve misafir duvarı `throw` eder ve
                    // aşağıdaki `catch`e düşer.)
                    AnalyticsManager.shared.trackPurchase(
                        "purchase_fail", productID: productID.rawValue, kind: "sub",
                        extra: ["reason": "client.no_transaction"]
                    )
                    isPurchasing = false
                    return // User cancelled
                }
                paymentTaken = true
                // GERÇEĞİ APPLE SÖYLER, EKRAN DEĞİL (canlı bug, 2026-08-06).
                //
                // Burada `productID.rawValue` gönderiliyordu: yani kullanıcının
                // DOKUNDUĞU ürün. Ama `purchase()` her zaman o ürünün işlemini
                // döndürmez — kuyrukta BİTİRİLMEMİŞ eski bir işlem varsa
                // StoreKit onu teslim eder. Sonuç canlıda görüldü:
                //   expected: com.cryptohighway.sub.pro      (uygulamanın iddiası)
                //   received: com.cryptohighway.sub.premium  (Apple'ın makbuzu)
                // Sunucu bütünlük kontrolü haklı olarak 400 verdi — o kontrol
                // ucuz alıp pahalı tier istemeyi engelliyor, KALMALI.
                //
                // Kilit kendini besliyordu: işlem yanlış etiketlendiği için
                // hiç bitirilemiyor, bitirilemediği için kuyrukta kalıyor,
                // kuyrukta kaldığı için bir sonraki denemede yine dönüyordu.
                // Artık kaynak tek: `transaction.productID`.
                // Yanıt artık sunucunun FİİLEN uyguladığı grant'ın özetini taşır —
                // teslim töreni bundan kurulur (aşağı bak).
                let grantOutcome = try await PurchaseService.shared.purchaseSubscriptionAsync(
                    storeProductId: transaction.productID,
                    transactionId: String(transaction.id)
                )
                // Backend onayı alındı — ANCAK ŞİMDİ Apple'a "teslim edildi" de.
                await iapManager.finishTransaction(transaction)
                // Backend first-purchase bonuslarını (P1X, Gold, items, scrolls) ekledi —
                // wallet + items'ı zorla tazele ki kullanıcı header'da hemen görsün.
                userVM.getUserWallet(forceRefresh: true)
                userVM.getUserItems(forceRefresh: true)
                // Tier bilgisi yenilensin — satın alınan tier kart "ACTIVE" gösterebilsin.
                subscriptionVM.fetchActiveSubscription()
                // MONEY IN — peak dopamine moment. Rare chime + heavy
                // success haptic. Plus broadcast gameActionPerformed so
                // AchievementWatcher recomputes (subscription may unlock
                // milestones).
                AnalyticsManager.shared.trackPurchase(
                    "purchase_success",
                    productID: product.id,
                    kind: "sub",
                    price: "\(product.price)",
                    currency: product.priceFormatStyle.currencyCode
                )
                // MONEY IN — düz checkmark yerine TAÇ GİYME TÖRENİ (Ryu). Ses +
                // haptik ascension overlay'inde (worn.sting davulu) — çift ses yok.
                // Coronation payload'ı = browse çerçevesiyle AYNI tablo (tek kaynak).
                let a = productID.ascension
                let asc = PurchaseAscensionPayload(title: a.title, subtitle: a.subtitle, accentHex: a.accentHex, rank: a.rank, isSpend: true)
                NotificationCenter.default.post(name: .purchaseAscension, object: asc)
                // Denetim fix (MEDIUM) — sıra düzeltildi: ÖNCE coronation post'u
                // (host senkron observe edip purchaseAscensionActive'i kaldırır),
                // SONRA gameActionPerformed. Aksi halde recompute'un tetiklediği
                // achievement kutlaması taç töreninden önce fırlayıp üstüne
                // biniyordu; şimdi guard'a takılır, pending'e düşer, taç bitince
                // replay eksenlerinden oynar.
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                // MONEY IN — TESLİM TÖRENİ: abonelik first-grant'i AYNI cascade
                // motorunu (PackRevealHost) paylaşır. Taç töreninin ardından Gold
                // amber count-up + item ikonları tier çerçevede stagger pop.
                //
                // GERÇEĞİ SUNUCU SÖYLER (2026-08-12): tören artık `forSubscription`
                // temsilinden değil, sunucunun FİİLEN uyguladığı grant özetinden
                // kurulur — seviye ve adet dahil. Temsilî şerit her item'ı
                // `.standard` / adet 1 gösteriyordu; Tier 3 teçhizatı seviye 10,
                // Tier 4 ayrıca 20 boost parşömeni veriyor. Ödeyen oyuncuya
                // aldığından AZI gösteriliyordu — eksik-iddia da yanlış beyandır.
                //
                // Yedek yalnız sunucu özet DÖNDÜREMEZSE (eski sunucu sürümü)
                // devreye girer; grant `nil` ise (replay — hiçbir şey verilmedi)
                // tören HİÇ oynatılmaz, çünkü teslim edilen bir şey yok.
                let representative = PackRevealPayload.forSubscription(productID)
                switch grantOutcome {
                case .granted(let grant):
                    NotificationCenter.default.post(
                        name: .packReveal,
                        object: PackRevealPayload.forGrant(
                            grant,
                            accentHex: a.accentHex,
                            // Buff'ı sunucu özeti taşımaz (tier'a bağlı bir
                            // mekanik) — tier tablosundan okunur, uydurulmaz.
                            grantsLFABuff: representative.grantsLFABuff
                        )
                    )
                case .nothingGranted:
                    // Replay: para zaten alınmış, grant zaten verilmişti. Yeni
                    // teslim YOK → tören de yok. Aksi hâlde oyuncuya ikinci kez
                    // "işte aldıkların" denirdi; bu bir yalan olurdu.
                    break
                case .unreported:
                    NotificationCenter.default.post(name: .packReveal, object: representative)
                }
                withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.75))) {
                    purchasedTier = productID
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    if purchasedTier == productID {
                        withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { purchasedTier = nil }
                    }
                }
                isPurchasing = false
            } catch {
                purchaseError = paymentTaken
                    ? PurchaseOwnershipConflict.odemeSonrasiGovde(error)
                    : error.localizedDescription
                purchaseErrorPaymentTaken = paymentTaken
                purchaseErrorGuestWall = !paymentTaken && (error as? StoreError) == .accountLinkRequired
                showError = true
                SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                AnalyticsManager.shared.trackPurchase(
                    paymentTaken ? "purchase_fail_post" : "purchase_fail",
                    productID: productID.rawValue,
                    kind: "sub",
                    // SEBEP (2026-08-16) — sabit sözlükten; localizedDescription DEĞİL.
                    extra: ["reason": AnalyticsManager.purchaseFailCode(error)]
                )
                isPurchasing = false
            }
        }
    }

    // MONEY IN — pre-purchase KİMLİK çerçevesi (Ryu "yolunu sahiplen" ANDı).
    //
    // ═══ F2.1 (2026-08-11) — VİTRİNİN KÖR NOKTASI KAPANDI ═══
    //
    // Bu blok `if let set = IdentitySet(rawValue: wornRaw)` ile kapalıydı; yani
    // mağazanın İKNA KATMANI, mağazanın SATTIĞI şeye sahip olma şartına
    // bağlanmıştı. Henüz ödememiş oyuncu — yani hedef kitlenin kendisi —
    // `PathLedger`ı, `OrderStandingStrand`ı ve andı HİÇ görmüyordu.
    //
    // Daha da keskini: `PathLedger`in **"yeni oyuncu, hiç sinyal yok"** dalı
    // (`:1166-1172`) yalnız buradan mount ediliyordu → o cümle, tam olarak
    // kendisi için yazıldığı kişiye ULAŞAMAYAN ölü koddu.
    //
    // Ölçüm bunu görsel olarak kanıtladı (2026-08-11, iki hesap, simülatör):
    // kuşanmış oyuncu "THE UNBROKEN'S PATH — Not a purchase…" + rank +
    // "YOU ARE NOT ALONE" görüyor; kuşanmamış oyuncu kartın YERİNİ bile
    // görmüyor. Ve prod sayımı: **25 doğrulanmış hesabın yalnız 2'si** doktrin
    // kuşanıyor → bu "kenar durum" değil, **oyuncuların %92'si**.
    //
    // Çözüm YENİ YÜZEY DEĞİL: `PathLedger` ve `OrderStandingStrand` zaten
    // `title`/`accent` parametrik. Nötr hâl aynı yapıyı NÖTR DEĞERLERLE kurar —
    // kanonik emsal `CharacterHeroCard` (RONIN adı `:64`, `.brandCyan` accent
    // `:43`, hairline `:339`). Kuşanmışın gördüğünün nötr karşılığı; altın yok,
    // doktrin rengi yok, uydurma kimlik yok.
    //
    // Kapanış satırı BASKI DEĞİL: ödeme butonunun üstünde "kuşan da ol" demek
    // E-05'in kaldırdığı aidiyet-baskısının ikizi olurdu. Onun yerine oyunun
    // KENDİ kanonu basılır — kimliğin satılık OLMADIĞINI söyleyen cümle. Bu,
    // arzuyu yükseltmez; **güven eşiğini düşürür** (13-esikler).
    private var neutralPathTitle: String { "RONIN" }
    private var neutralPathAccent: Color { .brandCyan }

    @ViewBuilder
    private var pathVow: some View {
        let worn = IdentitySet(rawValue: wornRaw)
        let accent = worn?.accent ?? neutralPathAccent
        let title = worn?.title ?? neutralPathTitle
        Group {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(String(format: AppLocale.t("purchase.path.title"), title))
                    .foregroundStyle(accent)
                    .rdlYazi(.bolum)
                // MONEY IN — jenerik ANT satırı yerine GERÇEK-VERİ aynası: oyuncu
                // bağlanmadan KENDİ yürüdüğü yolu görür (kalıcı seri + tüm-zaman
                // zirve combo + Order rank). Hiç sinyal yoksa (yeni oyuncu) mevcut
                // jenerik ANDa döner → sıfır regresyon.
                PathLedger(accent: accent, title: title)
                // MONEY IN — Core 5 (Sosyal Etki, en güçlü anti-churn): bireysel
                // PathLedger'ın ALTINA KOLEKTİF aidiyeti bindir (GERÇEK Order verisi).
                // Kendi kapısı var (`ordersVM.available` + `me`) → Order'sız
                // oyuncuda hiç render etmez; kuşanma şartına gerek YOK.
                OrderStandingStrand(accent: accent)
                // Kuşanmışta ustanın sesi; kuşanmamışta oyunun kanonu.
                Text(worn?.doctrineLine
                     ?? AppLocale.t("purchase.path.doctrineFallback"))
                    .font(.inter(normalize(11), weight: .medium))
                    .italic()
                    .foregroundStyle(accent.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    // Nötr hâl daha SESSİZ: kuşanmışın 0.06/0.28'i kazanılmış bir
                    // vurgudur; kuşanmamışta aynı şiddet "sanki kazanmışsın" der.
                    .fill(accent.opacity(worn == nil ? 0.035 : 0.06))
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(accent.opacity(worn == nil ? 0.16 : 0.28), lineWidth: 1)
                    )
            )
        }
    }

    var body: some View {
        VStack(spacing: normalizeHeight(16)) {
            // SKILL ADIM-6 / denetçi WIIFM hükmü (2026-08-14): sekme-düzeyi
            // fayda cümlesi yoktu; grubun en iyi cümlesi kart içinde gömülüydü.
            // Eyebrow olarak terfi — 4 kartın ortak sözleşmesi tek satırda.
            Text(AppLocale.t("purchase.subs.wiifm"))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.mantra)
                .frame(maxWidth: .infinity, alignment: .center)

            // Ryu — kuşanılan doktrinde paywall "yolunu sahiplen" andıyla açılır.
            pathVow

            // PARA YÜZEYİNDE DOĞRULUK (canlı bildirim, 2026-08-07):
            // Kartlar "378 days of streaks" / "3.5 years of streaks" diyordu ve
            // satın alma butonunun yanında bu "bu kadar STREAK alacaksın" diye
            // okunuyordu — oyunun yazarı bile öyle okudu. Abonelik streak
            // VERMEZ; streak'in KARŞILIĞI olan item'ları verir. İfade artık
            // bunu açıkça söylüyor ("Worth X days of climbing" — oyun "grind" diye
            // ÇERÇEVELENMEZ; değer çıpası kalır, kaçış-satışı dili girmez).
            //
            // Ayrıca İKİ YANLIŞ İDDİA düzeltildi — grant koduyla karşılaştırıldı
            // (tier-grant.config: seviye 10 = Paragon +0, 1010 = Ancient):
            //   Ultimate "Every Item at Paragon 1000" → gerçekte Paragon +0
            //            (Paragon 1000 = seviye 1010 = ANCIENT, apayrı kademe)
            //   Pro      "Every Item at Paragon +1"   → gerçekte Paragon +0
            // Her iki kartın kendi madde listesi zaten doğruyu yazıyordu;
            // çelişen şey başlık cümlesiydi.
            SubscriptionTierCard(
                tier: "BASIC",
                tierColor: Color.rdlVurgu,
                streakBadge: AppLocale.t("subs.basic.badge"),
                title: AppLocale.t("purchase.tier.basic.name"),
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.basic.rawValue })?.displayPrice ?? "",
                trialLine: denemeSatiri(iapManager, .basic),
                description: AppLocale.t("subs.basic.desc"),
                firstPurchase: [
                    AppLocale.t("subs.basic.fp1"),
                    AppLocale.t("subs.basic.fp2"),
                    AppLocale.t("subs.basic.fp3"),
                    AppLocale.t("subs.basic.fp4")
                ],
                grantIcons: ["ITM_001", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"],
                everyMonth: [
                    AppLocale.t("subs.basic.em1"),
                    AppLocale.t("subs.basic.em2")
                ],
                isActive: isTierActive(.basic),
                isEarlyAdopter: isBasicEarlyAdopter,
                rank: SubscriptionProductID.basic.ascension.rank,
                isNextAscension: isNextAscension(.basic),
                onSubscribe: { purchase(.basic) }
            )
            .purchaseSuccessOverlay(
                active: purchasedTier == .basic,
                accent: Color.rdlVurgu,
                title: AppLocale.t("subs.basic.activated"),
                subtitle: AppLocale.t("subs.activated.sub"),
                lines: [AppLocale.t("subs.basic.ok1"), AppLocale.t("subs.activated.inv")]
            )

            SubscriptionTierCard(
                tier: "PREMIUM",
                tierColor: .tierPremium,
                streakBadge: AppLocale.t("subs.premium.badge"),
                title: AppLocale.t("purchase.tier.premium.name"),
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.premium.rawValue })?.displayPrice ?? "",
                trialLine: denemeSatiri(iapManager, .premium),
                description: AppLocale.t("subs.premium.desc"),
                firstPurchase: [
                    AppLocale.t("subs.premium.fp1"),
                    AppLocale.t("subs.premium.fp2"),
                    AppLocale.t("subs.premium.fp3"),
                    AppLocale.t("subs.premium.fp4")
                ],
                grantIcons: ["ITM_001", "ITM_002", "ITM_003", "ITM_004", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"],
                everyMonth: [
                    AppLocale.t("subs.premium.em1"),
                    AppLocale.t("subs.premium.em2"),
                    AppLocale.t("subs.premium.em3")
                ],
                isActive: isTierActive(.premium),
                rank: SubscriptionProductID.premium.ascension.rank,
                isNextAscension: isNextAscension(.premium),
                onSubscribe: { purchase(.premium) }
            )
            .purchaseSuccessOverlay(
                active: purchasedTier == .premium,
                accent: .tierPremium,
                title: AppLocale.t("subs.premium.activated"),
                subtitle: AppLocale.t("subs.activated.sub"),
                lines: [AppLocale.t("subs.premium.ok1"), AppLocale.t("subs.activated.inv")]
            )

            SubscriptionTierCard(
                tier: "PRO",
                tierColor: .tierPro,
                streakBadge: AppLocale.t("subs.pro.badge"),
                title: AppLocale.t("purchase.tier.pro.name"),
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.pro.rawValue })?.displayPrice ?? "",
                trialLine: denemeSatiri(iapManager, .pro),
                description: AppLocale.t("subs.pro.desc"),
                firstPurchase: [
                    AppLocale.t("subs.pro.fp1"),
                    AppLocale.t("subs.pro.fp2"),
                    AppLocale.t("subs.pro.fp3"),
                    AppLocale.t("subs.pro.fp4")
                ],
                grantIcons: ["ITM_001", "ITM_003", "ITM_005", "ITM_007", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"],
                everyMonth: [
                    AppLocale.t("subs.pro.em1"),
                    AppLocale.t("subs.pro.em2"),
                    AppLocale.t("subs.pro.em3"),
                    AppLocale.t("subs.pro.em4")
                ],
                isActive: isTierActive(.pro),
                rank: SubscriptionProductID.pro.ascension.rank,
                isNextAscension: isNextAscension(.pro),
                onSubscribe: { purchase(.pro) }
            )
            .purchaseSuccessOverlay(
                active: purchasedTier == .pro,
                accent: .tierPro,
                title: AppLocale.t("subs.pro.activated"),
                subtitle: AppLocale.t("subs.activated.sub"),
                lines: [AppLocale.t("subs.pro.ok1"), AppLocale.t("subs.activated.inv")]
            )

            SubscriptionTierCard(
                tier: "ULTIMATE",
                tierColor: .tierUltimate,
                streakBadge: AppLocale.t("subs.ultimate.badge"),
                title: AppLocale.t("purchase.tier.ultimate.name"),
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.ultimate.rawValue })?.displayPrice ?? "",
                trialLine: denemeSatiri(iapManager, .ultimate),
                description: AppLocale.t("subs.ultimate.desc"),
                firstPurchase: [
                    AppLocale.t("subs.ultimate.fp1"),
                    AppLocale.t("subs.ultimate.fp2"),
                    AppLocale.t("subs.ultimate.fp3"),
                    AppLocale.t("subs.ultimate.fp4")
                ],
                grantIcons: ["ITM_001", "ITM_002", "ITM_005", "ITM_007", "ITM_008", "REFINEMENT_BOOST_SCROLL"],
                everyMonth: [
                    AppLocale.t("subs.ultimate.em1"),
                    AppLocale.t("subs.ultimate.em2"),
                    AppLocale.t("subs.ultimate.em3"),
                    AppLocale.t("subs.ultimate.em4")
                ],
                isActive: isTierActive(.ultimate),
                rank: SubscriptionProductID.ultimate.ascension.rank,
                isNextAscension: isNextAscension(.ultimate),
                onSubscribe: { purchase(.ultimate) }
            )
            .purchaseSuccessOverlay(
                active: purchasedTier == .ultimate,
                accent: .tierUltimate,
                title: AppLocale.t("subs.ultimate.activated"),
                subtitle: AppLocale.t("subs.activated.sub"),
                lines: [AppLocale.t("subs.ultimate.ok1"), AppLocale.t("subs.activated.inv")]
            )

            // KARAR 66 (b) kapsam cümlesi — abonelik sanal $'ı satmaz ve
            // çarpmaz; eşyalar oyunu değiştirir. Teklifin dışı açıkça yazılır.
            Text(AppLocale.t("subs.ultimate.scope"))
                .rdlYazi(.bilgi)
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            // MONEY IN — paywall içi karşılaştırma (önceden Tutorial'da gizliydi).
            SubscriptionCompareStrip()

            // LFA Drop Rates
            LFADropRatesSection()

            // Compare tiers in Tutorial Hub — deep dive on each tier's
            // first-grant + monthly-renewal mechanics. Plan §29 cross-link.
            CompareTiersTutorialLink()

            // Restore Purchases — current entitlement'ları backend'e de bildirir.
            // Plan §50.2 — Apple Guideline 3.1.1 zorunlu IAP buton; LFAPressStyle
            // ile tactile feedback (PurchaseScreen üçüncü critical IAP path).
            Button {
                hapticFeedback()
                // Tek kaynak (`runRestore`) — hata alert'indeki restore ile
                // aynı yol; cüzdan/item tazelemesi de oraya taşındı, yoksa
                // geri yüklenen içerik ekranda görünmüyordu.
                runRestore()
            } label: {
                Group {
                    if isRestoring {
                        ProgressView().tint(Color.rdlVurgu)
                    } else {
                        Text(AppLocale.t("purchase.restore"))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlVurgu)
                    }
                }
                .frame(maxWidth: .infinity)
                // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt) — abonelik, Gold fiyatı, paket CTA, restore.
                .frame(minHeight: RDLOlcu.dokunmaTabani)
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.rdlVurgu.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(LFAPressStyle())
            .disabled(isRestoring)
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
        .onAppear {
            subscriptionVM.fetchActiveSubscription()
        }
        // Sayfa başlığı X60-550'den beri `PurchaseScreen` kökünde.
        // DÖRT AYRI SONUÇ, DÖRT AYRI CÜMLE (2026-08-17). Tek metin, taramanın
        // hiç yapılamadığı hâli başarı gibi gösteriyordu; copy tek kaynakta
        // (`IAPManager.RestoreOutcome`) ki üç çağrı yeri sürüklenmesin.
        // TEK KAYNAK (2026-08-17): sunum `PurchaseAlerts.swift`te.
        // Burada ÜÇ kopya vardı (bu dosyada iki, LiveEventDetailView'de bir) —
        // metin tek kaynaktaydı ama SÖZLEŞME değildi ([[feedback-ikiz-ekran]]).
        .restoreOutcomeAlert($restoreOutcome) { runRestore() }
        // TEK KAYNAK (2026-08-17): sunum + ALERT SÖZLEŞMESİNİN gerekçesi
        // `PurchaseAlerts.swift`te. Para alındıysa Restore ilerleten aksiyonu
        // orada; koşul ve buton sırası AYNEN taşındı (davranış farkı SIFIR).
        .purchaseFaultAlert(
            isPresented: $showError,
            paymentTaken: purchaseErrorPaymentTaken,
            body: purchaseError,
            isGuestWall: purchaseErrorGuestWall
        ) { runRestore() }
    }
}

// MARK: - Compare Tiers Link
//
// PurchaseScreen tier kartlarında her tier'ın first/monthly grant'ı
// kısaca listeleniyor. Daha detaylı karşılaştırma + compliance bilgisi
// (P1X never sold, auto-renew etc) için TutorialHub'daki SubscriptionTutorial
// link verir. Plan §29 cross-link.

private struct CompareTiersTutorialLink: View {
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        Button {
            hapticFeedback()
            router.pushTutorials()
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: normalize(14), weight: .semibold))
                VStack(alignment: .leading, spacing: 2) {
                    Text(AppLocale.t("purchase.compare.title"))
                        .font(.inter(normalize(13), weight: .bold))
                    Text(AppLocale.t("purchase.compare.sub"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            .foregroundStyle(Color.rdlVurgu)
            .padding(normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlVurgu.opacity(0.08))
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(Color.rdlVurgu.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
    }
}

// MARK: - Subscription Tier Card

/// F11.14 — 7 GÜNLÜK DENEME İFŞASI (Apple 3.1.2, 2026-09-04).
///
/// Ölçüldü: `IAPManager.introOffers` StoreKit'ten 4/4 abonelikte ücretsiz
/// denemeyi (P1W ×1) OKUYORDU ama hiçbir görünüm tüketmiyordu — oyuncuya
/// deneme hiç söylenmiyordu, Apple'ın istediği üç şey (süre · sonra fiyat ·
/// otomatik yenileme) ekranda yoktu. Bu satır yalnız `canPromiseTrial`
/// (uygun VE ücretsiz) iken çizilir; uygun değilse hiçbir vaat doğmaz.
/// Süre StoreKit'in bildirdiği dönemden TÜRETİLİR, elle "7" yazılmaz; fiyat
/// `renewalDisplayPrice` (deneme sonrası gerçek fiyat) — uydurma sayı yok.
@MainActor
private func denemeSatiri(_ iap: IAPManager, _ urun: SubscriptionProductID) -> String? {
    guard let teklif = iap.introOffers[urun.rawValue], teklif.canPromiseTrial else { return nil }
    let birim: Int
    switch teklif.period.unit {
    case .day: birim = 1
    case .week: birim = 7
    case .month: birim = 30
    case .year: birim = 365
    @unknown default: return nil
    }
    let gun = birim * teklif.period.value * max(1, teklif.periodCount)
    guard gun > 0 else { return nil }
    return AppLocale.plural("subs.trial.line", gun, teklif.renewalDisplayPrice)
}

private struct SubscriptionTierCard: View {
    let tier: String
    let tierColor: Color
    let streakBadge: String
    let title: String
    var price: String = ""
    /// F11.14 — deneme ifşası (nil ⇒ satır çizilmez; boş vaat yok).
    var trialLine: String? = nil
    let description: String
    let firstPurchase: [String]
    /// P3c — first-grant'ın temsilî pixel-art ikonları (boşsa şerit yok).
    var grantIcons: [String] = []
    let everyMonth: [String]
    var isActive: Bool = false
    var isEarlyAdopter: Bool = false
    /// MONEY IN — Ascension Ladder: çerçeve süsü (taç + stroke + glow) rank'la
    /// yükselir; browse tarafı satın alınca düşecek TACI önizler (coronation ile
    /// aynı tablo). 0 Basic · 1 Premium · 2 Pro · 3 Ultimate.
    var rank: Int = 0
    /// Kullanıcının BİR SONRAKİ basamağı mı — "YOUR NEXT ASCENSION" vurgusu.
    var isNextAscension: Bool = false
    /// ⚠️ MÜHÜRLÜ SLOT — ÇAĞRISIZ, VE BİLEREK ÖYLE (2026-08-17).
    ///
    /// Bu alan "MOST POPULAR" / "BEST VALUE" gibi bir çıpa kurdelesi çizmek
    /// için var ve render yolu AŞAĞIDA CANLI (`:1203`) — ama `ribbon:` HİÇBİR
    /// yerden geçilmiyor (repo taraması: tek isabet bu tanım satırı). Dizeler
    /// de yok: `grep "MOST POPULAR"` → 0.
    ///
    /// 🔴 NEDEN AÇILMAZ: motorun hükmü (`skill iç-dünya` 🟡13/14) bu şeritleri
    /// **kanıtsız** diye kaldırttı. "En popüler" bir SOSYAL KANIT iddiasıdır ve
    /// bugün onu doğrulayacak veri YOK: satın alma sayısı 9 ve dağılımı
    /// ölçülmüyor. Kanıtsız sosyal kanıt, para yüzeyinde uydurma bir çapadır —
    /// DÜRÜST yasasının ihlali, ve tam olarak fiyat-uydurma sınıfının kardeşi.
    ///
    /// 🔓 GERİ AÇILIRSA ÖN KOŞUL (tek satır flag YETMEZ): kurdele metni GERÇEK
    /// bir dağılımdan doğmalı — sunucu tarafında "hangi tier en çok satıldı"
    /// sayacı + eşik (anlamlı bir N'in altında hiç gösterilmez). O sayaç
    /// yazılmadan buraya bir dize geçmek, ölçülmemiş bir iddiayı ekrana
    /// basmaktır.
    ///
    /// Silinmedi ([[feedback-transform-dont-delete]]): korunan şey render yolu
    /// değil, yukarıdaki ÖN KOŞUL. Slot silinirse o koşul da kaybolur ve şerit
    /// bir gün gerekçesiz geri gelir.
    var ribbon: String? = nil
    /// Grind-atlama kancası — backend gerçeği (ücretsiz yol Lv2=316g, Lv3=640g seri).
    var grindSkipLine: String? = nil
    var onSubscribe: () -> Void = {}
    // DI mağaza-reveal: kuşanılan doktrin accent'i (yoksa nötr) + kartın
    // tek-atış sahne girişi. identityAmbienceLine kanonik key (HeaderView emsali).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var revealed = false
    private var accent: Color? { IdentitySet(rawValue: wornRaw)?.accent }

    private var actionLabel: String {
        if isActive && isEarlyAdopter { return AppLocale.t("purchase.action.activeEarly") }
        if isActive { return AppLocale.t("purchase.action.active") }
        // FİYATSIZ ABONELİK BUTONU (2026-08-12): dört çağrı yeri de
        // `?? "—"` geçiyordu; "—" boş DEĞİLDİR, yani etiket
        // "Subscribe — —/mo" oluyor ve buton BASILABİLİYORDU (`.disabled`
        // yalnız `isActive`a bakıyordu) → basınca `productUnavailable`.
        // Apple 3.1.2 fiyatı ve süreyi satın alma yüzeyinde şart koşar;
        // fiyat bilinmiyorsa uydurulmaz, buton KAPANIR (aşağıda).
        return price.isEmpty ? AppLocale.t("purchase.action.subscribe")
                             : String(format: AppLocale.t("purchase.action.subscribePrice"), price)
    }

    /// Ürün StoreKit'ten gelmemişse satın alma yolu yok — ölü buton çizilmez.
    private var isPurchaseBlocked: Bool { price.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Tier header
            HStack {
                HStack(spacing: 6) {
                    // Rank insignia — çerçeve süsü rank'la yükselir (basamak taç:
                    // rank 0 küçük+sönük → rank 3 iri+parlak); satın alınca DÜŞECEK
                    // tacı önizler. Coronation supernova eşiğiyle (rank>=2) uyumlu.
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(9 + 2 * CGFloat(rank)), weight: .black))
                        .foregroundStyle(tierColor.opacity(0.5 + 0.166 * Double(rank)))
                        .shadow(color: tierColor.opacity(0.16 * Double(rank)), radius: normalize(1.5 * CGFloat(rank)))
                    Text(tier)
                        .font(.inter(normalize(16), weight: .black))
                        .foregroundStyle(tierColor)
                    if isActive {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: normalize(14), weight: .bold))
                            .foregroundStyle(tierColor)
                    }
                }

                Spacer()

                Text(streakBadge)
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(tierColor.opacity(0.3))
                    )
                    .skTekSatir()
            }

            // MONEY IN — kullanıcının bir sonraki basamağı: somut "sıradaki tacın"
            // (upsell merdiveni). Yalnız isNextAscension kartında görünür.
            if isNextAscension {
                Text(AppLocale.t("purchase.card.nextAscension"))
                    .foregroundStyle(tierColor)
                    .rdlYazi(.satir)
            }

            // Title & description
            Text(title)
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(description)
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // Grind-atlama satırı — tier'ın asıl kancası (LFA buff süresi).
            if let grindSkipLine {
                HStack(spacing: normalizeWidth(4)) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: normalize(10), weight: .bold))
                    Text(grindSkipLine)
                        .font(.inter(normalize(11), weight: .bold))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(tierColor)
            }

            // First Purchase
            SectionLabel(icon: "gift.fill", text: AppLocale.t("purchase.sec.firstPurchase"))
            // Dalga 4 P3c → Core 4 sahiplik: grant içeriği ilk bakışta GÖRÜNÜR
            // AMA oyuncunun KENDİ envanterine bağlı — sahip olduğu soluk+checkmark
            // (receded), eksik olan parlak+tier-accent ring; altında "FILLS N NEW
            // SLOTS" dürüst koleksiyon-boşluğu aynası (Monopoly Go albüm mantığı).
            if !grantIcons.isEmpty {
                GrantCollectionStrip(grantIcons: grantIcons, accent: tierColor)
            }
            ForEach(firstPurchase, id: \.self) { item in
                BulletRow(text: item, color: Color.rdlVurgu)
            }

            // Every Month
            SectionLabel(icon: "calendar", text: AppLocale.t("purchase.sec.everyMonth"))
            ForEach(everyMonth, id: \.self) { item in
                BulletRow(text: item, color: .brandAmber)
            }

            // Subscribe / Active button
            // Plan §50 — LFAPressStyle ortak press feedback (IAP conversion
            // noktası). Touch-down 0.92 scale + 0.82 opacity, release spring
            // 0.7 damping. iPhone Air 120fps GPU-only modifier.
            Button {
                guard !isActive else { return }
                hapticFeedback()
                onSubscribe()
            } label: {
                Text(actionLabel)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(isActive ? tierColor : Color.inkOnGold)
                    .frame(maxWidth: .infinity)
                    // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt) — abonelik, Gold fiyatı, paket CTA, restore.
                    .frame(minHeight: RDLOlcu.dokunmaTabani)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(isActive ? tierColor.opacity(0.15) : tierColor)
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .stroke(isActive ? tierColor.opacity(0.6) : .clear, lineWidth: 1)
                            )
                    )
            }
            .buttonStyle(PrimaryCTAStyle())
            .disabled(isActive || isPurchaseBlocked)
            // ÖLÇÜM KAYDI (DEBUG-only, 21.298) — `-probeAction purchase.sub.<tier>`.
            // Üretimin `onSubscribe`u referansla çağrılır; `etkin:` düğmenin
            // kendi disabled koşuluyla birebir (aktif abonelik / fiyatsız kart
            // kayda girmez — oyuncu ona basamıyor).
            .probeEylem("purchase.sub." + tier, etkin: !(isActive || isPurchaseBlocked)) {
                hapticFeedback()
                onSubscribe()
            }

            // F11.14 — deneme ifşası: süre · sonra fiyat · otomatik yenileme
            // (Apple 3.1.2). Yalnız uygun ve ücretsiz denemede; abone olana
            // gösterilmez (o artık denemede değil).
            if let trialLine, !isActive, !isPurchaseBlocked {
                Text(trialLine)
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, alignment: .center)
            }

            // ADIM-6 [44] — fiyat StoreKit'ten gelmemişse buton kapalı ama
            // NEDENİ söylenmiyordu (sessiz ölü buton). Tek satır durum.
            if isPurchaseBlocked && !isActive {
                Text(AppLocale.t("offer.fault.storeNotReady"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.04))
                // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                .background(RoundedRectangle(cornerRadius: normalize(16)).fill(Color.rdlDerinlik.opacity(0.97)))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        // Çerçeve süsü rank'la yükselir — üst basamak daha görkemli
                        // (Ascension Ladder: yükselen taht hattı).
                        .stroke(tierColor.opacity(0.22 + 0.09 * Double(rank)), lineWidth: 1 + 0.16 * CGFloat(rank))
                )
        )
        // Çıpa kurdelesi — kartın üst kenarına oturur (MONEY IN klasiği).
        .overlay(alignment: .top) {
            if let ribbon {
                Text(ribbon)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.inkOnGold)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Capsule().fill(tierColor))
                    .offset(y: -normalizeHeight(9))
                    .skTekSatir()
            }
        }
        // DI-tarzı reveal: kart sahneye tek-atış fade+scale ile GİRER ("bu
        // senin olabilir" ağırlığı). Öne-çıkan (ribbon) + kuşanılan doktrinde
        // accent halo tek kez belirir; kuşanılmamışsa/ribbon'suzda nötr (0 radius).
        .shadow(
            color: (ribbon != nil && accent != nil ? Color.brandCyan.glowShadow() : nil) ?? .clear,
            radius: (revealed && ribbon != nil && accent != nil) ? normalize(10) : 0
        )
        // Sıradaki basamak — tier-accent glow ile kartı ÖNE çıkar (upsell odağı).
        // Tek-atış (revealed'a bağlı); repeatForever YOK.
        .shadow(
            color: isNextAscension ? tierColor.opacity(0.32) : .clear,
            radius: (isNextAscension && revealed) ? normalize(12) : 0
        )
        .opacity(revealed ? 1 : 0)
        .scaleEffect(revealed ? 1 : 0.985)
        .onAppear {
            withAnimation(RDLMotion.honest(.spring(response: 0.5, dampingFraction: 0.85))) {
                revealed = true
            }
        }
    }
}

// MARK: - Grant Collection Strip (Core 4 — sahiplik görselleştirmesi)
//
// grantIcons şeridini oyuncunun KENDİ envanterine bağlar (Monopoly Go "albümünü
// doldur" mantığı): sahip olunan ikon SOLUK + nötr checkmark (receded — 'zaten
// sende'), eksik ikon TAM PARLAK + ince tier-accent ring (bu paketin dolduracağı
// GERÇEK boşluk). Altında tek dürüst satır: "FILLS N NEW SLOTS IN YOUR COLLECTION"
// (N = envanterde OLMAYAN ikon sayısı, gerçek diff); hepsi zaten sahipse dürüst
// downgrade "YOU OWN THESE — renews your stock". brandGold YOK — satın-alınan/
// sahip-olunan ikona 'kazanıldı' yaldızı verilmez (nötr işaret; altın yalnız 5/5
// kazanımın dili). Statik: kendi animasyonu YOK — kartın mevcut reveal spring'iyle
// (parent opacity/scale) girer; repeatForever/onDisappear gerekmez. Leaf-izole:
// yalnız userVM.userItems'e bağlı → büyük tier kartı gövdesi envanter değişiminde
// yeniden değerlenmez. Uydurma sayı YOK: owned = envanter cache'inde itemCode
// presence; cache boşsa hepsi "new" (dürüst under-informed default, sahte kıtlık değil).
private struct GrantCollectionStrip: View {
    let grantIcons: [String]
    let accent: Color
    @EnvironmentObject var userVM: UserViewModel

    private func owned(_ code: String) -> Bool {
        userVM.userItems.contains { $0.itemCode == code }
    }

    private var newCount: Int {
        grantIcons.filter { !owned($0) }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                ForEach(grantIcons, id: \.self) { code in
                    let isOwned = owned(code)
                    ItemIcon(itemCode: code, imageUrl: nil, size: normalize(22))
                        .opacity(isOwned ? 0.4 : 1)
                        // Eksik ikon = bu paketin dolduracağı boşluk: ince tier-accent
                        // ring (brandGold DEĞİL — 'kazanıldı' değil, 'kazanacaksın' vurgusu).
                        .overlay {
                            if !isOwned {
                                RoundedRectangle(cornerRadius: normalize(4))
                                    .strokeBorder(accent.opacity(0.75), lineWidth: 1)
                            }
                        }
                        // Sahip olunan = nötr checkmark (receded; ItemIcon gilded-star
                        // deseni: legibility için shadow). brandGold yaldız YOK.
                        .overlay(alignment: .topTrailing) {
                            if isOwned {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: normalize(9), weight: .black))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.75))
                                    .shadow(color: Color.rdlKazima(0.9), radius: 1)
                                    .offset(x: normalize(3), y: -normalize(3))
                                    .allowsHitTesting(false)
                            }
                        }
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 2)

            if newCount > 0 {
                Text(newCount == 1
                     ? AppLocale.t("purchase.grant.fillsOne")
                     : String(format: AppLocale.t("purchase.grant.fillsMany"), newCount))
                    .foregroundStyle(accent.opacity(0.9))
                    .rdlYazi(.mantra)
            } else {
                // X60-F C10: başlık üstü (eyebrow) tek biçim — «YOU OWN THESE — renews your stock»
                // satırında BÜYÜK baş ile küçük kuyruk aynı rolde iki yazımdı. Kuyruk aynı role
                // katılır: uygulama dilinin büyük harfi (TR İ/I doğru), yeni TR baytı yok.
                Text(AppLocale.t("purchase.subs.ownedRenews").buyukHarf(.dil))
                    .foregroundStyle(Color.rdlSoluk)
                    .rdlYazi(.mantra)
            }
        }
    }
}

// MARK: - Path Ledger (Ryu — commitment threshold: the path already walked)
//
// pathVow'un jenerik "yolunu sahiplen" cümlesini GERÇEK-VERİ aynasına çevirir:
// oyuncu bağlanmadan önce KENDİ yürüdüğü yolu görür — kalıcı seri
// (lfaLastChainStreak), tüm-zaman zirve combo (lfaPeakCombo yüksek-su-işareti)
// ve — Order açıksa — dünyanın zaten bildiği rank (OrdersViewModel.me). "Son
// duruşundan bu yana +N" snapshot diff'i (pathVowLastStreak) birikim ekler.
// Uydurma sayı YOK: veri yoksa satır render edilmez (koşullu); hiç sinyal
// yoksa jenerik ANDa döner (yeni oyuncu — sıfır regresyon). Statik metin:
// animasyon/glow YOK (120Hz güvenli, cleanup gerekmez). accent = worn.accent
// (doktrin hex) — brandGold DEĞİL; satın-alınan değere "kazanıldı" boyası yok.
private struct PathLedger: View {
    let accent: Color
    let title: String
    @ObservedObject private var ordersVM = OrdersViewModel.shared

    // Kalıcı gerçek-veri (grep-doğrulandı): LFAOmegatsuResultHost chain'de güncel
    // seriyi, LFAPlayView tüm-zaman zirve combo'yu yazar. Salt-okuma.
    private var streak: Int { UserDefaults.standard.integer(forKey: "lfaLastChainStreak") }
    private var peakCombo: Int { UserDefaults.standard.integer(forKey: "lfaPeakCombo") }

    // Birikim — bu paywall'ı en son gördüğünde kaydedilen seri; "son duruşundan
    // bu yana" diff'i. İlk duruşta gösterilmez (yalnız 2. duruştan itibaren).
    @AppStorage("pathVowLastStreak") private var lastSeenStreak: Int = 0
    @State private var gained: Int = 0
    // Tek-atış — kardeş defterlerdeki (OrderHomecoming/Caravan/Road/Throne) desen.
    // Yoksa NavigationStack push→pop retained view'ın onAppear'ını tekrar
    // tetikliyor: koşul false iken `gained` sıfırlanmadığından bayat +N kalıcı
    // görünüyordu (gerçek delta 0 iken hâlâ "+3" → uydurma-sayı guardrail'i ihlali).
    @State private var appeared = false

    private var hasSignal: Bool {
        streak > 0 || peakCombo > 0 || (ordersVM.available && ordersVM.standings?.me?.rank != nil)
    }

    var body: some View {
        Group {
            if hasSignal {
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    Text(String(format: AppLocale.t("purchase.path.walked"), title))
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.82))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: normalizeWidth(16)) {
                        if streak > 0 {
                            ledgerStat(
                                formatToShortNumber(streak, dil: AppLocale.paraDili),
                                gained > 0 ? String(format: AppLocale.t("purchase.path.dayStreakGain"), "\(gained)") : AppLocale.t("purchase.path.dayStreak")
                            )
                        }
                        if peakCombo > 0 {
                            // TEK SAYI LEHÇESİ (2026-08-11, simülatör çekimiyle
                            // görüldü): burada ham `\(peakCombo)` basılıyordu ve
                            // ekranda "747394027310" olarak taşıyordu — aynı sayı
                            // kimlik kartında (CharacterHeroCard:164) "747.3B"
                            // görünüyor. Oyunun en büyük rakamı, para yüzeyinde
                            // okunamaz hâlde ve satırı kırarak duruyordu.
                            ledgerStat(formatToShortNumber(peakCombo, dil: AppLocale.paraDili), AppLocale.t("purchase.path.peakCombo"))
                        }
                        if ordersVM.available, let me = ordersVM.standings?.me, let rank = me.rank {
                            ledgerStat("#\(rank)", String(format: AppLocale.t("purchase.path.rank"), me.order))
                        }
                    }
                }
            } else {
                // Yeni oyuncu — hiç sinyal yok: mevcut jenerik ANT birebir korunur.
                Text(AppLocale.t("purchase.pathVow.neutral"))
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear {
            ordersVM.fetchIfStale()
            // Birikim diff SADECE bir kez (tek-atış) — re-appear'da bayat +N tekrarı yok.
            guard !appeared else { return }
            appeared = true
            // Yalnız daha önce duran oyuncuda (lastSeenStreak > 0), seri arttıysa
            // farkı göster; sonra su-işaretini güncelle.
            let s = UserDefaults.standard.integer(forKey: "lfaLastChainStreak")
            if lastSeenStreak > 0, s > lastSeenStreak { gained = s - lastSeenStreak }
            lastSeenStreak = s
        }
    }

    private func ledgerStat(_ value: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value)
                .font(.system(size: normalize(16), weight: .black, design: .monospaced))
                .foregroundStyle(accent)
            Text(label)
                .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                .foregroundStyle(Color.rdlSolukIkincil)
                .tracking(0.5)
        }
    }
}

// MARK: - Order Standing Strand (Ryu — Core 5 belonging/aspiration at conversion)
//
// PathLedger BİREYSEL yolu aynalar; bu şerit onun ALTINA KOLEKTİF aidiyeti bindirir
// (Octalysis Core 5 — Sosyal Etki, en güçlü anti-churn): oyuncu bağlanırken YALNIZ
// değil, Order'ıyla durur. GERÇEK-VERİ (OrdersViewModel server-authoritative): kaç
// kişi bu hafta ayakta (members) + Vanguard lideri (aspirasyon — başkasının KAZANILMIŞ
// statüsü). Ascension KOLEKTİFE bağlanır ama TANINMA olarak — GÜÇ DEĞİL: satın-alma
// server'da Order puanı ÜRETMEZ, sahte "+N katkı" DENMEZ. Denetim salvage (build 202):
// (1) rank "#N" ÇIKARILDI — PathLedger zaten "#N ORDER RANK" gösteriyor (dilüsyon);
// (2) ascension "standing rise" → saf TANINMA ("will know your name"), rank-yükseliş
// iması yok (satın-alma rank üretmez). Kuşanmasız/Order'sız HİÇ render etmez → nötr
// paywall birebir. accent = worn.accent (brandGold DEĞİL). Statik, leaf-izole.
private struct OrderStandingStrand: View {
    let accent: Color
    @ObservedObject private var ordersVM = OrdersViewModel.shared

    private func set(_ order: String) -> IdentitySet? { IdentitySet(rawValue: order.lowercased()) }
    private func peopleUpper(_ order: String) -> String {
        switch set(order) {
        case .bushido: return "STILL HAND"
        case .tempest: return "STORMBORN"
        case .tetsu: return "UNBROKEN"
        case .none: return "ORDER"
        }
    }
    private func peopleLower(_ order: String) -> String {
        switch set(order) {
        case .bushido: return AppLocale.t("purchase.orders.people.bushido")
        case .tempest: return AppLocale.t("purchase.orders.people.tempest")
        case .tetsu: return AppLocale.t("purchase.orders.people.tetsu")
        case .none: return AppLocale.t("purchase.orders.people.none")
        }
    }

    // Aspirasyon — Vanguard lideri KAZANILMIŞ statü (gerçek isim). Rank "#N" YOK
    // (PathLedger sahibi → dilüsyon önlendi); "rise to meet them" imrenme/hedef.
    private func vanguardLine(leader: OrderVanguardItemDTO, order: String) -> String {
        if leader.isMe { return String(format: AppLocale.t("purchase.orders.lead"), peopleLower(order)) }
        return String(format: AppLocale.t("purchase.orders.vanguard"), leader.name.buyukHarf(.kod))
    }

    var body: some View {
        Group {
            if ordersVM.available, let me = ordersVM.standings?.me {
                let members = ordersVM.standings?.orders?.first(where: { $0.order == me.order })?.members
                let leader = ordersVM.standings?.vanguard?.first
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("purchase.orders.notAlone"))
                        .foregroundStyle(accent.opacity(0.85))
                        .rdlYazi(.satir)

                    if let members, members > 0 {
                        Text(String(format: AppLocale.t("purchase.orders.stand"), formatToShortNumber(members, dil: AppLocale.paraDili), peopleUpper(me.order)))
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin.opacity(0.82))
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if let leader {
                        Text(vanguardLine(leader: leader, order: me.order))
                            .foregroundStyle(accent.opacity(0.9))
                            .rdlYazi(.satir)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }

                    // Denetim fix — "will know your name" satın-almaya SOSYAL TANIMA
                    // vaadiydi (server böyle bir kalıcı tanıma üretmez → dürüst değil).
                    // Vaat KALDIRILDI: aidiyet değeri zaten üstteki GERÇEK members +
                    // Vanguard satırlarında; coronation Order-witness'ı kendi anında
                    // yalnız gerçekleşeni söyler.
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, normalizeHeight(4))
            }
        }
        .onAppear { ordersVM.fetchIfStale() }
    }
}

// MARK: - Vault Provision Line (Ryu — topup-provision belonging voice)
//
// GOLD VAULT hero'sunun satın-alma ÖNCESİ kimlik eşiği. Kimlik KAZANILDIĞINDA
// (5/5 set → LFA dominant → identityAmbienceLine) Vault, kuşanılan Order'ın
// unvanıyla selamlar ve "yolunu donat" der. Bu bir TANINMA/aidiyet dokunuşudur
// — GÜÇ, DEĞER, İNDİRİM ya da acele İDDİASI DEĞİL: fiyat/miktar/oran framing'i
// değişmez, yalnız ses kişiselleşir. Kimlik yoksa hiçbir şey render etmez
// (sıfır regresyon — nötr Vault birebir korunur). Statik metin: animasyon,
// glow ya da repeatForever YOK (EffectsSettings gate gerekmez). accent =
// worn.accent (doktrin hex); brandGold DEĞİL — altın yalnız 5/5 kazanımın dili,
// satın-alınan Gold'a "kazanıldı" görseli verilmez (dürüst).
private struct VaultProvisionLine: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        // F2.1 (2026-08-11) — Gold sekmesinin TEK anlatım satırı da kuşanma
        // şartlıydı; kuşanmamış oyuncu (hesapların %92'si) Gold sekmesini
        // cümlesiz görüyordu. Nötr karşılık aynı yapıyı RONIN/brandCyan ile
        // kurar (kanonik emsal `CharacterHeroCard:43,:64`) — uydurma kimlik yok.
        let name = worn?.title ?? "RONIN"
        let tint = worn?.accent ?? Color.brandCyan
        return Group {
            (
                Text(AppLocale.t("purchase.goldRail.orderLine.prefix"))
                    .foregroundColor(Color.rdlSolukIkincil)
                + Text(name)
                    .foregroundColor(tint)
                + Text(AppLocale.t("purchase.goldRail.orderLine.suffix"))
                    .foregroundColor(Color.rdlSolukIkincil)
            )
            .font(.inter(normalize(10), weight: .medium))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .padding(.horizontal, normalizeWidth(24))
            .padding(.top, normalizeHeight(2))
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Gold Content

private struct GoldContent: View {
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var iapManagerRef: IAPManager

    // Dalga 4 P2 — Gold alımı TAMAMEN sessiz bitiyordu (alert bile yok):
    // satın alınan satırın buy butonu 1.6s checkmark'a morph olur + '+N'
    // mono onay satırı belirir. One-shot, transient @State (id-keyed).
    @State private var purchasedGoldID: String?
    /// Hangi Gold satırına basıldı — bekleme çarkı YALNIZ o satırda döner.
    /// Temizlenmesi gerekmez: çark `caravanTopupsVM.isPurchasing` ile de
    /// koşullu, alım bitince (başarı · iptal · hata) kendiliğinden söner.
    @State private var purchasingGoldID: String?
    // K4 tekrar kapısı — Gold sekmesi maksimum karışıklık anı ("Gold
    // alıyorum, P1X de alabilir miyim?"): kural satırı tık = primer.
    @State private var showCurrencyPrimer = false
    // 2026-07-21 — Gold Vault "kasa açılışı" tek-atış ışık teatral dokunuşu
    // (CR hazine sunumu DNA: tek varış parıltısı, dönen dürtme değil).
    // Girişte bir kez bloom edip söner; resting statik altın ambiyans korunur.
    // repeatForever YOK — iki faz (bloom easeOut → settle easeInOut), GPU-only.
    @State private var vaultFlash = false
    @State private var vaultExpand = false
    /// Işık tonu: nötr brandGold — RDL token (Gold reward yüzeyi authentic kalır;
    /// yapısal doktrin sızıntısı revert edildi; satın alınan Gold'a "kazanıldı" görseli vermez — dürüst).
    private var vaultAccent: Color { Color.brandGold }

    // Dalga 4 P3 GÜVEN — hardcoded USD kaldırıldı: satırlar backend
    // kataloğundan (caravanTopupsVM.gold) türer, fiyat StoreKit
    // displayPrice'tan gelir (yoksa backend default) — "gördüğün =
    // ödediğin", TR storefront'ta da doğru. Eşleme index değil id.
    private var goldPacks: [CaravanTopups] {
        caravanTopupsVM.gold.sorted {
            (Double($0.amount) ?? 0) < (Double($1.amount) ?? 0)
        }
    }

    /// P3 kimlik — üç pakete isim: küçükten büyüğe Pouch/Chest/Vault.
    private func packName(_ index: Int) -> String {
        let names = ["Gold Pouch", "Gold Chest", "Gold Vault"]
        return index < names.count ? names[index] : "Gold Pack \(index + 1)"
    }

    /// P3 dürüst BEST RATE — SUBMISSION DENETİMİ (2026-08-09): backend
    /// defaultPrice seed'de hiç yazılmıyor (0) → rozet ilk pakete keyfî
    /// düşüyordu. Oran artık STOREKIT fiyatından (kullanıcının gerçek
    /// storefront'u); StoreKit fiyatı olmayan pakete rozet HİÇ basılmaz.
    private var bestRateID: String? {
        let rated = goldPacks.compactMap { p -> (String, Double)? in
            guard let r = rate(of: p) else { return nil }
            return (p.id, r)
        }
        guard rated.count == goldPacks.count, !rated.isEmpty else { return nil }
        return rated.max { $0.1 < $1.1 }?.0
    }

    private func rate(of pack: CaravanTopups) -> Double? {
        let amount = Double(pack.amount) ?? 0
        guard let product = iapManagerRef.products.first(where: { $0.id == pack.appleProductId }) else { return nil }
        let price = NSDecimalNumber(decimal: product.price).doubleValue
        guard price > 0, amount > 0 else { return nil }
        return amount / price
    }

    /// P3 değer çıpası — kümülatif forge maliyeti Σ1..N = N(N+1)/2 ≤ G
    /// → N ≈ √(2G): "sıfırdan kaç forge seviyesi" (deterministik, dürüst).
    private func forgeLevels(_ amountString: String) -> Int {
        let g = Double(amountString) ?? 0
        return Int((2 * g).squareRoot())
    }

    private func formattedGoldAmount(_ amountString: String) -> String {
        // X60-550: POSIX yerelinde binlik ayraç YOK → "1000 GOLD"; aynı
        // sayfadaki abonelik satırları "1,500 Gold" / "1.500 Gold" yazıyor.
        // Tek adet lehçesi (`formattedQuantity`): EN 1,000 · TR 1.000.
        guard let n = Double(amountString) else { return amountString }
        return formattedQuantity(Int(n), dil: AppLocale.paraDili)
    }

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            // 2026-07-08 — Gold Vault hero: para yüzeyine statik altın ambiyans
            // (animasyon yok — 120Hz bütçe dostu). Mono HUD dili + tek mesaj.
            VStack(spacing: normalizeHeight(6)) {
                Text(AppLocale.t("purchase.goldRail.title"))
                    .foregroundStyle(Color.rdlAltinMetin)
                    .rdlYazi(.bolum)

                Text(AppLocale.t("purchase.goldRail.subtitle"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)

                // MONEY IN — satın-alma ÖNCESİ aidiyet dokunuşu (Coronation
                // satın-alma SONRASI; bu onun eşiği). Kuşanılan doktrin Vault'u
                // KAZANILMIŞ ADIYLA karşılar: "Order seni sağlar / yolunu donat".
                // Leaf-izole (yalnız identity'e bağlı) — büyük GoldContent gövdesi
                // kimlik değişiminde yeniden değerlenmez.
                VaultProvisionLine()

                // K4 kural satırı — ScoreHeading reçetesi birebir (7pt mono,
                // sessiz); Gold satın alma anında iki-para kuralı bir dokunuş.
                Button {
                    hapticFeedback()
                    showCurrencyPrimer = true
                } label: {
                    Text(LocalizedStringKey("currency.rule.strip"))
                        .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(LFAPressStyle())
                .accessibilityLabel(Text(LocalizedStringKey("currency.rule.title")))
                .padding(.top, normalizeHeight(2))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.brandGold.opacity(0.10),
                                Color.brandGold.opacity(0.02),
                            ],
                            center: .center,
                            startRadius: 4,
                            endRadius: 180
                        )
                    )
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(Color.brandGold.opacity(0.18), lineWidth: 1)
                    )
            )
            // Kasa açılışı tek-atış ışık — resting ambiyansın ÜZERİNE geçici katman;
            // bir kez bloom edip söner (var olan statik gradient'e DOKUNMAZ).
            // CR hazine sunumu DNA: tek varış parıltısı (dönen dürtme değil).
            .overlay {
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(
                        RadialGradient(
                            colors: [
                                vaultAccent.opacity(0.30),
                                Color.clear,
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: normalize(150)
                        )
                    )
                    .scaleEffect(vaultExpand ? 1.06 : 0.82)
                    .opacity(vaultFlash ? 1 : 0)
                    .blendMode(.plusLighter)
                    .allowsHitTesting(false)
            }
            .onAppear {
                // Tek-atış: bloom (easeOut) → settle/söner (easeInOut). repeatForever YOK, ses YOK.
                withAnimation(.easeOut(duration: 0.6)) { vaultExpand = true }
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { vaultFlash = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 1.0))) { vaultFlash = false }
                }
            }
            .sheet(isPresented: $showCurrencyPrimer) {
                CurrencyPrimerSheet()
            }

            // Denetim fix (MEDIUM) — Gold tab'ın hata yüzeyi YOKTU: StoreKit ürün
            // bulunamadı / backend verify düştü → kullanıcı sessizlikte kalıyordu
            // (Apple ücreti çekilmişken bile). VM errorMessage'ı zaten üretiyor;
            // burada gösterilir. Integrity: net, suçlamasız, yeniden-dene dili.
            // HATA YERİNDE: liste üstünde yalnız YÜKLEME hatası kalır; alım
            // hatası basılan satırın hemen altında (aşağıda, `errorItemID`).
            if let goldErr = caravanTopupsVM.errorMessage, caravanTopupsVM.errorItemID == nil {
                goldHataSeridi(goldErr)
            }

            ForEach(Array(goldPacks.enumerated()), id: \.element.id) { index, pack in
                GoldTierRow(
                    name: packName(index),
                    amount: "\(formattedGoldAmount(pack.amount)) GOLD",
                    price: caravanTopupsVM.getLocalizedPrice(for: pack),
                    coinTier: index,
                    isBestRate: pack.id == bestRateID && goldPacks.count > 1,
                    coversLine: AppLocale.plural("purchase.gold.forgeLevels", forgeLevels(pack.amount)),
                    justBought: purchasedGoldID == pack.id,
                    // 🔴 KOF ANI — Reader, TestFlight 393 (2026-09-18): *"çok lag
                    //   var şifreyi giriyorum … 10 saniye sonra purchase butonu
                    //   çıkıyor."* Şifreden sonraki bekleme Apple'ın; ama o
                    //   sürede bu satır HİÇBİR ŞEY göstermiyordu (bekleme
                    //   göstergesi sayımı: 0 — paket/starter/founder ikizlerinde
                    //   VAR). Ve bir alım sürerken öbür Gold satırları basılabilir
                    //   görünüp `buyItem`in `guard !isPurchasing` kapısında
                    //   SESSİZCE yutuluyordu: basıyorsun, hiçbir şey olmuyor.
                    purchasing: caravanTopupsVM.isPurchasing && purchasingGoldID == pack.id,
                    busy: caravanTopupsVM.isPurchasing
                ) {
                    purchasingGoldID = pack.id
                    // PAYDA — Gold rayı da `purchase_success` basıyor (aşağı
                    // bak), dolayısıyla `purchase_start` basmak ZORUNDA:
                    // yalnız başarıyı sayan bir ray `success > start` gibi
                    // imkânsız bir oran üretirdi. StoreKit çağrısı
                    // `CaravanTopupsViewModel.buyItem` içinde başlar; bu satır
                    // ona giden son andır.
                    AnalyticsManager.shared.trackPurchaseStart(
                        productID: pack.appleProductId, kind: "gold", surface: .store
                    )
                    caravanTopupsVM.buyItem(pack) {
                        userVM.getUserWallet(forceRefresh: true)
                        userVM.getUserItems(forceRefresh: true)
                        // Ses/haptik ascension overlay'inde (buyItem coronation post eder) —
                        // çift ses yok (abonelik yoluyla aynı disiplin, adversarial-verify).
                        AnalyticsManager.shared.trackPurchase(
                            "purchase_success",
                            productID: pack.appleProductId,
                            kind: "gold",
                            price: pack.defaultPrice,
                            currency: pack.defaultPriceCurrency
                        )
                        NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                        // P2 — satır-içi onay morph'u (1.6s).
                        withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.7))) {
                            purchasedGoldID = pack.id
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                            if purchasedGoldID == pack.id {
                                withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                                    purchasedGoldID = nil
                                }
                            }
                        }
                    }
                }
                // HATA YERİNDE (Kasa `durumSatiri` emsali): alım reddi basılan
                // BUY'ın hemen altında söylenir; listenin tepesindeki şerit
                // uzun listede ekran dışında kalıyordu.
                if caravanTopupsVM.errorItemID == pack.id, let goldErr = caravanTopupsVM.errorMessage {
                    goldHataSeridi(goldErr)
                }
            }

            // Katalog henüz yüklenmediyse — hardcoded fiyat ASLA basılmaz.
            // AKIŞ AVI: katalogun TEK tetiği cold-boot'tu; startup yüklemesi
            // düşerse burası retry'sız sonsuz 'Loading packs…' idi. Sekme
            // kendi verisini tazeler; 'Loading' yalnız gerçekten yüklenirken.
            if goldPacks.isEmpty {
                if caravanTopupsVM.isLoading {
                    Text(AppLocale.t("purchase.gold.loading"))
                        .font(.system(size: normalize(11), weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(20))
                } else {
                    Button {
                        hapticFeedback()
                        caravanTopupsVM.load(forceRefresh: true)
                    } label: {
                        Text(AppLocale.t("purchase.reread"))
                            .rdlYazi(.bolum)
                            .foregroundStyle(Color.rdlVurgu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(20))
                    }
                    .buttonStyle(LFAPressStyle())
                    .onAppear { caravanTopupsVM.load(forceRefresh: true) }
                }
            }

            // What is Gold?
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.system(size: normalize(14)))
                        .foregroundStyle(Color.rdlVurgu)
                    Text(AppLocale.t("purchase.gold.what"))
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                }

                Text(AppLocale.t("purchase.gold.body"))
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, normalizeHeight(16))
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
    }

    /// Gold hata şeridi — tek biçim, iki yer: yükleme hatası liste üstünde,
    /// alım hatası basılan satırın altında.
    private func goldHataSeridi(_ goldErr: String) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: normalize(12), weight: .bold))
                .foregroundStyle(Color.statusAlarm)
            Text(goldErr)
                .font(.inter(normalize(11), weight: .semibold))
                .foregroundStyle(Color.rdlMetin.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(normalize(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.statusAlarm.opacity(0.08))
                // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.statusAlarm.opacity(0.3), lineWidth: 1)
                )
        )
    }

}

// MARK: - Gold Tier Row

private struct GoldTierRow: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let name: String
    let amount: String
    let price: String
    // P3 kimlik — paket büyüdükçe coin yığını büyür (0/1/2 = 1/2/3 coin).
    var coinTier: Int = 0
    var isBestRate: Bool = false
    var coversLine: String? = nil
    var justBought: Bool = false
    /// Bu satırın alımı Apple'da bekliyor → fiyat yerine çark.
    var purchasing: Bool = false
    /// HERHANGİ bir Gold alımı sürüyor → bu satır da kapalı (sessiz yutma yok).
    var busy: Bool = false
    let action: () -> Void
    // DI mağaza-reveal: kuşanılan doktrin accent (yoksa nötr) + satırın
    // tek-atış sahne girişi. Best-rate satırda accent halo tek kez.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var revealed = false
    private var accent: Color? { IdentitySet(rawValue: wornRaw)?.accent }

    /// FİYAT HENÜZ GELMEDİ — buton çizilir ama BASILAMAZ.
    ///
    /// KUSUR (2026-08-22): bu satırın satın alma butonunun TEK kapısı
    /// `.disabled(justBought)` idi; `price` yükleminde SIFIR kontrol vardı.
    /// `CaravanTopupsViewModel.getLocalizedPrice(for:)` StoreKit ürünü
    /// yüklenene dek `"—"` döndürdüğü için oyuncu üzerinde "—" yazan CANLI
    /// bir altın buton görüyor, basınca `buyItem` ürünü bulamayıp
    /// `productUnavailable` hatası veriyordu (ödeme yolu yok, sebep yok).
    ///
    /// İKİZLERİ AYNI DOSYADA ZATEN KAPALIYDI: `SubscriptionTierCard`in
    /// `isPurchaseBlocked`i ve starter paketinin `starterReady`si aynı hâli
    /// KAPALI buton + `offer.fault.storeNotReady` satırıyla karşılıyor.
    /// Üç para satırının ikisi korumalıydı, bu değildi. [[feedback-ikiz-ekran]]
    ///
    /// ⚠ YÜK TAŞIYAN AYRINTI: ikizin yüklemi `price.isEmpty` ama Gold'un
    /// placeholder'ı BOŞ DEĞİL, literal `"—"`. `isPurchaseBlocked`in
    /// kopyala-yapıştır'ı bu kusuru YAKALAMAZDI — placeholder literali
    /// burada AYRICA sınanır (tek kaynak: `getLocalizedPrice`in dönüşü).
    private var isPriceUnready: Bool {
        let kirpilmis = price.trimmingCharacters(in: .whitespaces)
        return kirpilmis.isEmpty || kirpilmis == "—"
    }

    var body: some View {
        HStack {
            HStack(spacing: normalizeWidth(12)) {
                // P3 — coin yığını: üç özdeş '$' dairesi yerine tier ile
                // büyüyen statik yığın (değer hissi; animasyon yok).
                ZStack {
                    ForEach(0...coinTier, id: \.self) { i in
                        Circle()
                            .fill(Color.brandGold)
                            .overlay(
                                Circle().stroke(Color.inkOnGold.opacity(0.35), lineWidth: 1)
                            )
                            .frame(width: 40, height: 40)
                            .offset(x: CGFloat(i - coinTier) * 5)
                    }
                    // PARA İŞARETİ (P1XSymbol.swift) — yığın GOLD sikkesidir,
                    // üstündeki '$' onu dolar sanılır kılıyordu (fiyat zaten
                    // satırın sağında, StoreKit'in yerelleştirilmiş hâliyle).
                    Text("G")
                        .font(.inter(normalize(20), weight: .black))
                        .foregroundStyle(Color.inkOnGold)
                }
                .frame(width: 46, height: 40)

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                    Text(amount)
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(Color.rdlAltinMetin.opacity(0.7))
                    // P3 değer çıpası — deterministik forge karşılığı.
                    if let coversLine {
                        // X60-550 (c): 9 pt mono + ikincil soluk renk okunmuyordu
                        // (orkestra karesi, TR 402 pt). Satır ailesi ve miktar
                        // satırının puntosu; renk bir kademe açık.
                        Text(coversLine)
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    // FİYAT YOKKEN SEBEP SÖYLENİR — sessiz ölü buton yok.
                    // İkizlerin (SubscriptionTierCard / starter) BASTIĞI
                    // anahtarın AYNISI; yeni anahtar üretilmedi, katalog aynı.
                    if isPriceUnready {
                        Text(AppLocale.t("offer.fault.storeNotReady"))
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    // P2 — satın alma onayı: '+N GOLD' mono satır (1.6s).
                    if justBought {
                        Text("+\(amount)")
                            .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }

            Spacer()

            // Plan §50.2 — Gold tier Buy button LFAPressStyle reuse.
            // IAP conversion noktası, milyarder grade tactile feedback.
            Button(action: {
                hapticFeedback()
                action()
            }) {
                Group {
                    if justBought {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: normalize(16), weight: .black))
                            .transition(.scale(scale: 0.6).combined(with: .opacity))
                    } else if purchasing {
                        // Paket/starter ikizleriyle AYNI dil: amber zemin üstünde çark.
                        ProgressView()
                            .tint(Color.rdlVurguUstu)
                    } else {
                        Text(price)
                            .font(.inter(normalize(14), weight: .bold))
                    }
                }
                .foregroundStyle(Color.rdlVurguUstu)
                .padding(.horizontal, normalizeWidth(16))
                // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt) — abonelik, Gold fiyatı, paket CTA, restore.
                .frame(minHeight: RDLOlcu.dokunmaTabani)
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        // ALTIN YASASI (2026-09-08) — GEREK-2816: satın-alma
                        // CTA'sı nötr. Jeton/miktar ALTIN kalır (nesne),
                        // eylemin kendisi altın boyanmaz.
                        .fill(Color.brandAmber)
                )
            }
            .buttonStyle(PrimaryCTAStyle())
            // starter paketinin disiplini birebir: kapalı buton + sönük opaklık.
            .disabled(justBought || isPriceUnready || busy)
            .opacity(isPriceUnready ? 0.5 : 1)
            // ÖLÇÜM KAYDI (DEBUG-only, 21.297) — bu düğme kof avına açılır.
            //   `-uiProbe store -probeAction purchase.gold.<name>`
            // Eylem KOPYALANMAZ, üretimin gövdesi referansla verilir; kopya
            // zamanla ayrışır ve sonda gerçekte olmayanı ölçer.
            // `etkin:` kapısı düğmenin KENDİ disabled koşuluyla birebir aynı:
            // oyuncu basamıyorsa kayıt da yoktur.
            .probeEylem("purchase.gold." + name, etkin: !(justBought || isPriceUnready || busy)) {
                hapticFeedback()
                action()
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: justBought)
        // P3 — dürüst BEST RATE rozeti (gerçek Gold/USD oranından; sahte
        // indirim/geri sayım YOK). Mevcut ribbon kalıbı.
        .overlay(alignment: .topTrailing) {
            if isBestRate {
                Text(AppLocale.t("purchase.gold.bestRate"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlVurguUstu)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(2))
                    // "BEST RATE" bir SATIŞ iddiasıdır, bir kazanım değil.
                    .background(Capsule().fill(Color.brandAmber))
                    .offset(x: -normalizeWidth(10), y: -normalizeHeight(7))
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlMetin.opacity(0.04))
                // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.brandGold.opacity(0.15), lineWidth: 1)
                )
        )
        // DI-tarzı reveal: satır tek-atış fade+scale ile girer. Best-rate'te
        // (dürüst oran rozeti) kuşanılan doktrin accent halo tek kez; nötr yoksa.
        .shadow(
            color: (isBestRate && accent != nil ? Color.brandCyan.glowShadow() : nil) ?? .clear,
            radius: (revealed && isBestRate && accent != nil) ? normalize(8) : 0
        )
        .opacity(revealed ? 1 : 0)
        .scaleEffect(revealed ? 1 : 0.99)
        .onAppear {
            withAnimation(RDLMotion.honest(.spring(response: 0.5, dampingFraction: 0.85))) {
                revealed = true
            }
        }
    }
}

// MARK: - Packs Content

private struct PacksContent: View {
    @EnvironmentObject var iapManager: IAPManager
    @EnvironmentObject var userVM: UserViewModel
    /// PARA ALINDI hâlinin ilerleten aksiyonu — bkz. Store sekmesindeki ikizi.
    /// Bu struct'ın kendi restore durumu var; iki sekme birbirinin durumunu
    /// paylaşmaz, davranış AYNIDIR.
    @State private var isRestoring = false
    @State private var restoreOutcome: IAPManager.RestoreOutcome?

    private func runRestore() {
        guard !isRestoring else { return }
        isRestoring = true
        Task {
            let sonuc = await iapManager.restorePurchases()
            userVM.getUserWallet(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
            isRestoring = false
            restoreOutcome = sonuc
        }
    }
    @State private var purchaseError: String?
    @State private var showError = false
    /// Hata BAŞLIĞI ödeme alınıp alınmadığına göre değişir. Sabit "Purchase Error"
    /// başlığı, gövdedeki "Ödemen alındı, teslimat kuyrukta" cümlesini yalanlıyordu
    /// (aynı ekranda iki karşıt gerçek). paymentTaken bugüne dek yalnız closure
    /// içinde yaşayan yerel bir değişkendi; başlığa ulaşamıyordu.
    @State private var purchaseErrorPaymentTaken = false
    /// Hata MİSAFİR DUVARI mı — alert'in ilerleten aksiyonunu belirler.
    /// Misafir duvarında `paymentTaken` false olduğu için eski kod HİÇBİR
    /// ilerleten aksiyon çizmiyordu: çıkmaz. Bkz. `PurchaseAlerts.swift`.
    @State private var purchaseErrorGuestWall = false
    @State private var isPurchasing = false
    // Dalga 4 P2 — alert yerine kart-içi grant-reveal (2.2s).
    @State private var starterPurchased = false
    // Dalga 8 — countdown leaf'i süre dolunca kartı gizler (P7 perf:
    // TimelineView artık yalnız sayaç satırını sarar).
    @State private var founderWindowExpired = false
    // FAZ-1 — Genesis Founder kartı (Caravan rail ile aynı paylaşımlı VM,
    // aynı karanlık kural: server available:false iken sıfır render).
    @ObservedObject private var founderVM = FounderOfferViewModel.shared
    // SUBMISSION BLOCKER — backend-güdümlü dinamik pack kartları
    // (starter_099 + season1_premium_pass: satın alma yüzeyi olmayan SKU
    // Apple reddi). Katalog server-driven; kart YALNIZ StoreKit ürünü
    // yüklendiyse render edilir (ölü buton yasak).
    @StateObject private var packCatalogVM = PackCatalogViewModel()
    /// Dinamik kartlarda in-flight kilidi — aynı anda tek satın alma.
    @State private var purchasingPackKey: String?
    /// Dinamik kart grant-reveal sürücüsü (starterPurchased ikizi, key bazlı).
    @State private var packPurchasedKey: String?

    var body: some View {
        VStack(spacing: normalizeHeight(16)) {
            founderPackCard

            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                // Header
                HStack {
                    Text(AppLocale.t("purchase.starter.name"))
                        .font(.inter(normalize(16), weight: .black))
                        .foregroundStyle(Color.rdlVurgu)

                    Spacer()

                    Text(AppLocale.t("purchase.starter.oneTime"))
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(Color.rdlVurgu.opacity(0.3))
                        )
                        .skTekSatir()
                }

                Text(AppLocale.t("purchase.starter.blurb"))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))

                // Core 4 sahiplik — starter pack'in KENDİ envanterinde dolduracağı
                // gerçek boşluk (sahip olduğun soluk+checkmark, eksik parlak+ring;
                // "FILLS N NEW SLOTS" dürüst aynası). ITM_001 + iki refinement scroll.
                GrantCollectionStrip(
                    grantIcons: ["ITM_001", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"],
                    accent: .brandAmber
                )

                // Items list
                VStack(alignment: .leading, spacing: 8) {
                    PackItem(text: AppLocale.t("purchase.starter.item1"), color: Color.rdlVurgu)
                    PackItem(text: AppLocale.t("purchase.starter.item2"), color: .brandAmber)
                    PackItem(text: AppLocale.t("purchase.starter.item3"), color: .brandAmber)
                    PackItem(text: AppLocale.t("purchase.starter.item4"), color: Color.rdlVurgu)
                }

                // Price button
                // ADIM-6 [50] — ürün StoreKit'ten yüklenmemişse "—" basan
                // tıklanabilir buton yerine: kapalı buton + durum satırı
                // (abonelik kartlarının isPurchaseBlocked kalıbının kardeşi).
                let starterReady = iapManager.products.contains { $0.id == starterPackProductID }
                // 🔴 TEK SEFERLİK PAKET "SAHİPSİN" DER (2026-09-18 · Reader TestFlight 393):
                //   *"starter pack aldım … owned olmadı … sürekli alabiliyorum."* Kart
                //   "one time" yazıyordu ama sahipliğe HİÇ bakmıyordu — `starterPurchased`
                //   2,2 sn sonra sönen bir tören bayrağıydı, sahiplik değil. İkizi (paket
                //   rafındaki First Step) `purchasedProductsID`e bakıyor ve doğru
                //   "Owned" diyordu ([[feedback_ikiz_ekran]]). Ürün Apple'da
                //   NON_CONSUMABLE; hak Apple'ın kendi yetki listesinden okunur.
                let starterOwned = iapManager.purchasedProductsID.contains(starterPackProductID)
                Button {
                    hapticFeedback()
                    guard !isPurchasing else { return }
                    isPurchasing = true
                    // PAYDA — abonelik rayıyla AYNI an ve AYNI sıra: ürün
                    // aramasından ÖNCE (bkz. `purchase(_:)` gerekçesi).
                    AnalyticsManager.shared.trackPurchaseStart(
                        productID: starterPackProductID, kind: "pack", surface: .store
                    )
                    Task {
                        guard let product = iapManager.products.first(where: { $0.id == starterPackProductID }) else {
                            purchaseError = AppLocale.t("offer.fault.productUnavailable")
                            purchaseErrorPaymentTaken = false
                            showError = true
                            SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                            AnalyticsManager.shared.trackPurchase(
                                "purchase_fail", productID: starterPackProductID, kind: "pack",
                                // Bu dalda Error nesnesi YOK: ürün StoreKit
                                // kataloğunda bulunamadı. Sebep uydurulmaz.
                                extra: ["reason": "client.product_not_found"]
                            )
                            isPurchasing = false
                            return
                        }
                        var paymentTaken = false
                        do {
                            guard let transaction = try await iapManager.purchase(product) else {
                                // Sessiz son kapandı — abonelik rayının ikizi;
                                // sebep çağrı yerinin BİLDİĞİ addır.
                                AnalyticsManager.shared.trackPurchase(
                                    "purchase_fail", productID: starterPackProductID, kind: "pack",
                                    extra: ["reason": "client.no_transaction"]
                                )
                                isPurchasing = false
                                return // User cancelled
                            }
                            paymentTaken = true
                            // Backend'e bildir — fail olursa unfinished kalır, StoreKit retry yapar.
                            // Starter Pack = PACK (com.cryptohighway.pack.starter). Direct yol
                            // PACK göndermeli ki recovery/notifyBackend (pack-prefix → purchasePackAsync)
                            // ile AYNI kontrat olsun (eski ITEM/PACK çelişkisi → çift-grant/non-delivery).
                            // GERÇEĞİ APPLE SÖYLER — burada SABİT bir kimlik
                            // gönderiliyordu, yani hangi işlem dönerse dönsün
                            // "starter aldım" deniyordu. Kuyrukta başka bir
                            // bitirilmemiş işlem varsa bu YANLIŞ ÜRÜNÜ grant
                            // ettirmeye çalışır ve sunucu haklı olarak reddeder.
                            try await PurchaseService.shared.purchasePackAsync(
                                packProductId: transaction.productID,
                                transactionId: String(transaction.id)
                            )
                            // Backend onayladı — şimdi Apple'a "teslim edildi" de.
                            await iapManager.finishTransaction(transaction)
                            // Wallet + items hemen taze görünsün — kullanıcı ödemeye karşılık
                            // aldığı P1X/Gold/scroll'ları üst katmanda anında görür.
                            userVM.getUserWallet(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                            // MONEY IN — Starter Pack purchase dopamine.
                            SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)
                            AnalyticsManager.shared.trackPurchase(
                                "purchase_success",
                                productID: product.id,
                                kind: "pack",
                                price: "\(product.price)",
                                currency: product.priceFormatStyle.currencyCode
                            )
                            NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                            withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.75))) {
                                starterPurchased = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                                withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { starterPurchased = false }
                            }
                            isPurchasing = false
                        } catch {
                            purchaseError = paymentTaken
                                ? PurchaseOwnershipConflict.odemeSonrasiGovde(error)
                                : error.localizedDescription
                            purchaseErrorPaymentTaken = paymentTaken
                            purchaseErrorGuestWall = !paymentTaken && (error as? StoreError) == .accountLinkRequired
                            showError = true
                            SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                            AnalyticsManager.shared.trackPurchase(
                                paymentTaken ? "purchase_fail_post" : "purchase_fail",
                                productID: starterPackProductID,
                                kind: "pack",
                                extra: ["reason": AnalyticsManager.purchaseFailCode(error)]
                            )
                            isPurchasing = false
                        }
                    }
                } label: {
                    Group {
                        if starterOwned {
                            // Paket rafının "Owned" diliyle birebir.
                            HStack(spacing: normalizeWidth(6)) {
                                Image(systemName: "checkmark.seal.fill")
                                Text(AppLocale.t("purchase.cta.owned"))
                            }
                        } else {
                            Text(iapManager.products.first(where: { $0.id == starterPackProductID })?.displayPrice
                                 ?? AppLocale.t("purchase.cta.connecting"))
                        }
                    }
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlVurguUstu)
                        .frame(maxWidth: .infinity)
                        // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt) — abonelik, Gold fiyatı, paket CTA, restore.
                        .frame(minHeight: RDLOlcu.dokunmaTabani)
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(Color.brandAmber)
                        )
                }
                // Plan §50.2 — Starter Pack price button LFAPressStyle.
                // IAP conversion noktası, tactile cevap milyarder grade.
                .buttonStyle(PrimaryCTAStyle())
                .disabled(isPurchasing || !starterReady || starterOwned)
                .opacity(starterReady ? 1 : 0.5)

                if !starterReady {
                    Text(AppLocale.t("offer.fault.storeNotReady"))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlMetin.opacity(0.04))
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(16)).fill(Color.rdlDerinlik.opacity(0.97)))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(Color.rdlVurgu.opacity(0.2), lineWidth: 1)
                    )
            )
            .purchaseSuccessOverlay(
                active: starterPurchased,
                accent: .brandAmber,
                title: AppLocale.t("purchase.starter.delivered.title"),
                subtitle: AppLocale.t("purchase.starter.delivered.sub"),
                // KARAR 105 (Blok 296): içerik satırı sunucu kataloğundan
                // (`starter_499` itemsJson + `name`); sabit EN satır kalktı.
                // Katalog okunamadıysa satır yok — uydurma ad yazılmaz.
                lines: packCatalogVM.starterPaketi
                    .map { dynamicPackContentsLine($0) }
                    .map { $0.isEmpty ? [] : [$0] } ?? []
            )

            // Dinamik pack kartları — mevcut kartların ALTINDA. Founder
            // (genesis_founder) + starter_499 VM tarafında hariç (çift kart
            // yasak); StoreKit ürünü yüklenmemiş pack hiç görünmez (dürüstlük:
            // fiyatı/satın alması olmayan kart = ölü buton).
            ForEach(packCatalogVM.packs) { pack in
                if let product = iapManager.products.first(where: { $0.id == pack.appleProductId }) {
                    dynamicPackCard(pack, product: product)
                }
            }

            // GÖRÜNÜR RESTORE (2026-08-12) — Apple 3.1.1.
            //
            // Bu sekme NON-CONSUMABLE satıyor (`pack.starter`,
            // `pack.hpremium.s1`). Kural gereği kalıcı satın almalar için
            // erişilebilir bir geri yükleme mekanizması ŞART; oysa repodaki
            // tek görünür "Restore Purchases" Subscriptions sekmesindeydi.
            // Buradaki `runRestore()` VARDI ama yalnız para-alındı hata
            // alert'inin içinden çağrılıyordu — yani oyuncunun onu görmesi
            // için ÖNCE ödemenin düşmesi gerekiyordu.
            //
            // Yeni mekanizma yok: yerel `runRestore()`/`isRestoring` zaten
            // burada, blok Subscriptions'takinin birebir kardeşi.
            Button {
                hapticFeedback()
                runRestore()
            } label: {
                Group {
                    if isRestoring {
                        ProgressView().tint(Color.rdlVurgu)
                    } else {
                        Text(AppLocale.t("purchase.restore"))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlVurgu)
                    }
                }
                .frame(maxWidth: .infinity)
                // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt).
                .frame(minHeight: RDLOlcu.dokunmaTabani)
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.rdlVurgu.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(LFAPressStyle())
            .disabled(isRestoring)
            .padding(.top, normalizeHeight(8))
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
        .onAppear {
            founderVM.fetchIfStale()
            packCatalogVM.fetchIfStale()
        }
        // TEK KAYNAK (2026-08-17): sunum + ALERT SÖZLEŞMESİNİN gerekçesi
        // `PurchaseAlerts.swift`te. Para alındıysa Restore ilerleten aksiyonu
        // orada; koşul ve buton sırası AYNEN taşındı (davranış farkı SIFIR).
        .purchaseFaultAlert(
            isPresented: $showError,
            paymentTaken: purchaseErrorPaymentTaken,
            body: purchaseError,
            isGuestWall: purchaseErrorGuestWall
        ) { runRestore() }
        // Restore SESSİZ OLMAZ (KALKAN §6-7): tarama bitince ne olduğu söylenir.
        // DÖRT AYRI SONUÇ, DÖRT AYRI CÜMLE (2026-08-17). Tek metin, taramanın
        // hiç yapılamadığı hâli başarı gibi gösteriyordu; copy tek kaynakta
        // (`IAPManager.RestoreOutcome`) ki üç çağrı yeri sürüklenmesin.
        // TEK KAYNAK (2026-08-17): sunum `PurchaseAlerts.swift`te.
        // Burada ÜÇ kopya vardı (bu dosyada iki, LiveEventDetailView'de bir) —
        // metin tek kaynaktaydı ama SÖZLEŞME değildi ([[feedback-ikiz-ekran]]).
        .restoreOutcomeAlert($restoreOutcome) { runRestore() }
    }

    // MARK: - Genesis Founder Card (FAZ-1)
    //
    // Sınırlı pencereli kurucu paketi — Starter Pack kartının üstünde, amber
    // founder kimliğiyle. Satın alma akışı FounderOfferViewModel.buy()'da
    // (atomik: finish YALNIZ backend grant sonrası); burada yalnız cüzdan
    // tazelenir. Countdown server-authoritative.
    @ViewBuilder
    private var founderPackCard: some View {
        // Founder satın alma başarısı artık global TAÇ TÖRENİ (PurchaseAscension)
        // ile kutlanır — yerel grant-reveal badge kaldırıldı (çift kutlama yok).
        if !founderWindowExpired,
                  let offer = founderVM.offer, offer.available, let pack = offer.pack {
            // Dalga 8 — TimelineView sarmalı kalktı; 1Hz yalnız leaf'te.
                    VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                        HStack {
                            HStack(spacing: normalizeWidth(6)) {
                                Image(systemName: "crown.fill")
                                    .font(.system(size: normalize(14), weight: .black))
                                Text(pack.name.buyukHarf(.kod))
                                    .font(.inter(normalize(16), weight: .black))
                            }
                            .foregroundStyle(Color.kervanAltini)

                            Spacer()

                            Text(AppLocale.t("purchase.founder.genesisOnly"))
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule().fill(Color.brandAmber.opacity(0.35))
                                )
                                .skTekSatir()
                        }

                        Text(pack.description ?? AppLocale.t("purchase.founder.blurb"))
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(Color.rdlMetin.opacity(0.6))

                        VStack(alignment: .leading, spacing: 8) {
                            if pack.gold > 0 {
                                PackItem(text: "\(formattedFounderGold(pack.gold)) Gold", color: .brandAmber)
                            }
                            ForEach(pack.items, id: \.itemCode) { item in
                                PackItem(
                                    text: item.quantity > 1
                                        ? "\(item.quantity)x \(item.esyaAdi)"
                                        : item.esyaAdi,
                                    color: Color.rdlVurgu,
                                    itemCode: item.itemCode  // C-20 codex kapısı
                                )
                            }
                        }

                        FounderCountdownLabel(founderVM: founderVM, compact: false) {
                            withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                                founderWindowExpired = true
                            }
                        }

                        // GOLD SATIRIYLA AYNI KUSUR, AYNI TURDA (2026-08-22).
                        // Buradaki tek kapı `.disabled(founderVM.isPurchasing)`
                        // idi ve etiketin `displayPrice.isEmpty` ternary'si HİÇ
                        // ateşlenmiyordu: `FounderOfferViewModel.displayPrice`
                        // ürün yüklenmemişken `""` değil `"—"` döndürür. Yani
                        // oyuncu "—" yazan CANLI amber butona basıyor, `buy()`
                        // `storeProduct` guard'ına takılıyor ve hata satırı
                        // okuyordu. Readiness'i STRİNGDEN değil KAYNAKTAN
                        // sor: ürün var mı? [[feedback-ikiz-ekran]]
                        let founderPriceReady = founderVM.storeProduct != nil
                        Button {
                            hapticFeedback()
                            founderVM.buy {
                                userVM.getUserWallet(forceRefresh: true)
                                userVM.getUserItems(forceRefresh: true)
                            }
                        } label: {
                            Group {
                                if founderVM.isPurchasing {
                                    ProgressView()
                                        .tint(Color.rdlVurguUstu)
                                } else {
                                    Text(founderPriceReady ? founderVM.displayPrice : AppLocale.t("purchase.founder.get"))
                                        .font(.inter(normalize(16), weight: .bold))
                                }
                            }
                            .foregroundStyle(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt) — abonelik, Gold fiyatı, paket CTA, restore.
                            .frame(minHeight: RDLOlcu.dokunmaTabani)
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(
                                        LinearGradient(
                                            colors: TemaYonetici.ortak.etkinTema == .pro ? [Color.brandAmberBright, Color.brandAmber] : [Color.rdlAmber, Color.rdlAmber],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                        }
                        .buttonStyle(PrimaryCTAStyle())
                        .disabled(founderVM.isPurchasing || !founderPriceReady)
                        .opacity(founderPriceReady ? 1 : 0.5)

                        // Sebep satırı — starter/abonelik ikizlerinin BASTIĞI
                        // anahtarın aynısı (yeni anahtar yok).
                        if !founderPriceReady && !founderVM.isPurchasing {
                            Text(AppLocale.t("offer.fault.storeNotReady"))
                                .font(.inter(normalize(10), weight: .medium))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .frame(maxWidth: .infinity, alignment: .center)
                        }

                        if let error = founderVM.errorMessage {
                            Text(error)
                                .font(.inter(normalize(10), weight: .medium))
                                .foregroundStyle(Color.brandRed.opacity(0.9))
                        }
                    }
                    .padding(normalizeWidth(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .fill(Color.rdlMetin.opacity(0.04))
                            // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                            .background(RoundedRectangle(cornerRadius: normalize(16)).fill(Color.rdlDerinlik.opacity(0.97)))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(16))
                                    .stroke(Color.kervanAltini.opacity(0.35), lineWidth: 1)
                            )
                    )
        }
    }

    /// X340: ayraç uygulama dilinden (`formattedQuantity`); yerelsiz biçimleyici
    /// cihaz yerelini izliyordu (TR süreçte en_US cihazda «5,000»).
    private func formattedFounderGold(_ gold: Int) -> String {
        formattedQuantity(gold, dil: AppLocale.paraDili)
    }

    // KARAR 105 (Blok 296): `prettyFounderItemName` (kod → `split("_")
    // .capitalized`) kalktı — "Itm 001", "Refinement Boost Scroll" uyduruyordu.
    // Satırlar adı sunucudan okur: `item.esyaAdi` = `name ?? itemCode`.

    // MARK: - Dynamic Pack Cards (SUBMISSION BLOCKER)
    //
    // Backend kataloğundaki her aktif pack için kart — Starter Pack kartının
    // gramerinin birebiri (PackItem satırları, StoreKit displayPrice, amber
    // CTA). Satın alma yolu founder/starter ile AYNI atomik kural: finish
    // YALNIZ backend grant sonrası; yabancı işlem kendi kimliğiyle teslim
    // edilir (CaravanTopupsViewModel zehirli-kuyruk kapısının ikizi).
    @ViewBuilder
    private func dynamicPackCard(_ pack: PackCatalogPackDTO, product: Product) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Header
            HStack {
                Text(pack.name.buyukHarf(.kod))
                    .font(.inter(normalize(16), weight: .black))
                    .foregroundStyle(Color.rdlVurgu)

                Spacer()

                Text(AppLocale.t("purchase.starter.oneTime"))
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(Color.rdlVurgu.opacity(0.3))
                    )
                    .skTekSatir()
            }

            if let description = pack.description, !description.isEmpty {
                Text(description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
            }

            // Items list — içerik server-driven (gold + itemsJson).
            VStack(alignment: .leading, spacing: 8) {
                if pack.gold > 0 {
                    PackItem(text: "\(formattedFounderGold(pack.gold)) Gold", color: .brandAmber)
                }
                ForEach(pack.items, id: \.itemCode) { item in
                    PackItem(
                        text: item.quantity > 1
                            ? "\(item.quantity)x \(item.esyaAdi)"
                            : item.esyaAdi,
                        color: Color.rdlVurgu,
                        itemCode: item.itemCode  // C-20 codex kapısı
                    )
                }
            }

            // Price button — fiyat DAİMA StoreKit displayPrice (kart yalnız
            // ürün yüklüyken render edildiği için placeholder gerekmez).
            // W8 (C-19) — non-consumable zaten sahipliyse fiyat CTA'sı yalan
            // söyler: kalıcı "✓ OWNED" hâli (entitlement kaynağı
            // IAPManager.purchasedProductsID, @Published → kart canlı döner).
            let packOwned = iapManager.purchasedProductsID.contains(product.id)
            Button {
                buyDynamicPack(pack)
            } label: {
                Group {
                    if purchasingPackKey == pack.key {
                        ProgressView()
                            .tint(Color.rdlVurguUstu)
                    } else if packOwned {
                        HStack(spacing: normalizeWidth(6)) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: normalize(13)))
                            Text(AppLocale.t("purchase.cta.owned"))
                                .font(.inter(normalize(14), weight: .bold))
                        }
                    } else {
                        Text(product.displayPrice)
                            .font(.inter(normalize(16), weight: .bold))
                    }
                }
                .foregroundStyle(packOwned ? Color.brandCyan : Color.rdlVurguUstu)
                .frame(maxWidth: .infinity)
                // X60-F C8: satın alma düğmeleri tek yükseklik (44 pt) — abonelik, Gold fiyatı, paket CTA, restore.
                .frame(minHeight: RDLOlcu.dokunmaTabani)
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(packOwned ? Color.brandCyan.opacity(0.12) : Color.brandAmber)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(packOwned ? Color.brandCyan.opacity(0.35) : .clear, lineWidth: 1)
                )
            }
            .buttonStyle(PrimaryCTAStyle())
            .disabled(purchasingPackKey != nil || packOwned)
            // ÖLÇÜM KAYDI (DEBUG-only, 21.298) — `-probeAction purchase.pack.<key>`.
            // Sahip olunan paket ve süren alım kayda girmez (oyuncu basamıyor).
            .probeEylem("purchase.pack." + pack.key, etkin: !(purchasingPackKey != nil || packOwned)) {
                buyDynamicPack(pack)
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlMetin.opacity(0.04))
                // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                .background(RoundedRectangle(cornerRadius: normalize(16)).fill(Color.rdlDerinlik.opacity(0.97)))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.rdlVurgu.opacity(0.2), lineWidth: 1)
                )
        )
        .purchaseSuccessOverlay(
            active: packPurchasedKey == pack.key,
            accent: .brandAmber,
            title: String(format: AppLocale.t("purchase.founder.delivered"), pack.name.buyukHarf(.kod)),
            // ERİŞİM ÜRÜNÜ ≠ İÇERİK ÜRÜNÜ (2026-08-10 skill denetimi): Highway
            // Pass Premium gibi paketler `gold: 0, itemsJson: []` taşır — sattığı
            // şey bir ERİŞİM kilidi. Eski hâl her pakete "Items added to
            // inventory." diyor ve boş içerik satırını dolu sayıp töreni boş bir
            // satırla çiziyordu: $4.99 ödeyen oyuncu "ne aldım?" ekranı görüyordu.
            subtitle: dynamicPackContentsLine(pack).isEmpty
                ? AppLocale.t("purchase.pack.unlockedOnAccount")
                : AppLocale.t("purchase.pack.itemsAdded"),
            lines: dynamicPackContentsLine(pack).isEmpty
                ? []
                : [dynamicPackContentsLine(pack)]
        )
    }

    /// "5,000 Gold + 3x Boost Scroll" — grant-reveal içerik satırı.
    private func dynamicPackContentsLine(_ pack: PackCatalogPackDTO) -> String {
        var parts: [String] = []
        if pack.gold > 0 {
            parts.append("\(formattedFounderGold(pack.gold)) Gold")
        }
        for item in pack.items {
            let ad = item.esyaAdi
            parts.append(item.quantity > 1 ? "\(item.quantity)x \(ad)" : ad)
        }
        return parts.joined(separator: " + ")
    }

    private func buyDynamicPack(_ pack: PackCatalogPackDTO) {
        hapticFeedback()
        guard purchasingPackKey == nil else { return }
        // PAYDA — yeniden-giriş kilidinden SONRA, ürün aramasından ÖNCE
        // (bkz. `purchase(_:)` gerekçesi). Highway Pass premium'u da bu raydan
        // satılır: CTA `router.pushPurchase(tab: .packs)` ile buraya getirir.
        AnalyticsManager.shared.trackPurchaseStart(
            productID: pack.appleProductId, kind: "pack", surface: .store
        )
        guard let product = iapManager.products.first(where: { $0.id == pack.appleProductId }) else {
            // Kart yalnız ürün yüklüyken render edilir — bu dal yarış artığı.
            purchaseError = AppLocale.t("offer.fault.productUnavailable")
            purchaseErrorPaymentTaken = false
            showError = true
            SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
            AnalyticsManager.shared.trackPurchase(
                "purchase_fail", productID: pack.appleProductId, kind: "pack",
                // Bu dalda Error nesnesi YOK: ürün StoreKit kataloğunda
                // bulunamadı. Sebep uydurulmaz.
                extra: ["reason": "client.product_not_found"]
            )
            return
        }
        purchasingPackKey = pack.key
        Task {
            var paymentTaken = false
            do {
                guard let transaction = try await iapManager.purchase(product) else {
                    // Sessiz son kapandı — abonelik/starter raylarının ikizi.
                    AnalyticsManager.shared.trackPurchase(
                        "purchase_fail", productID: pack.appleProductId, kind: "pack",
                        extra: ["reason": "client.no_transaction"]
                    )
                    purchasingPackKey = nil
                    return // User cancelled
                }
                paymentTaken = true
                // GERÇEĞİ APPLE SÖYLER (zehirli-kuyruk kapısı, Caravan/Topup
                // yolunun ikizi): kuyruktan YABANCI işlem döndüyse dokunulan
                // pack'in kimliğiyle verify ETME — işlem kendi kimliğiyle
                // teslim edilir, kuyruk temizlenir, kullanıcı bilgilendirilir.
                if transaction.productID != pack.appleProductId {
                    try await iapManager.deliverForeignTransaction(transaction)
                    purchaseError = AppLocale.t("purchase.fault.queuedDelivered")
                    purchaseErrorPaymentTaken = true
                    showError = true
                    purchasingPackKey = nil
                    return
                }
                // Backend'e bildir — fail olursa unfinished kalır, StoreKit retry yapar.
                let outcome = try await PurchaseService.shared.purchasePackAsync(
                    packProductId: transaction.productID,
                    transactionId: String(transaction.id)
                )
                // Backend onayladı — şimdi Apple'a "teslim edildi" de.
                await iapManager.finishTransaction(transaction)
                // Wallet + items hemen taze görünsün.
                userVM.getUserWallet(forceRefresh: true)
                userVM.getUserItems(forceRefresh: true)
                AnalyticsManager.shared.trackPurchase(
                    "purchase_success",
                    productID: product.id,
                    kind: "pack",
                    price: "\(product.price)",
                    currency: product.priceFormatStyle.currencyCode
                )
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                // MONEY IN — HUNİNİN İLK HALKASI (2026-08-12, ADIM 1).
                // Buraya kadar paket satın alma oyunun TEK törensiz ödeme yoluydu:
                // abonelik taç+teslim alıyor, Founder taç+teslim alıyor, Gold taç
                // alıyor — prod'da satılabilen tek pack (`starter_499`) ise yalnız
                // 2,2 sn'lik kart-içi rozet alıyordu. İlk ödemesini yapan oyuncu
                // paranın karşılığını HİÇBİR YERDE hissetmiyordu.
                // Founder emsalinin birebir ikizi: önce taç, ardından
                // (.purchaseAscensionEnded ile) paketin içeriği teslim edilir.
                // Ses/haptik ARTIK PurchaseAscensionHost'un — yerel `.win`
                // kaldırıldı (Gold/Founder yollarıyla aynı disiplin, çift ses yok).
                // SAHTE TÖREN YASAĞI (2026-08-12): sunucu "bu çağrıda hiçbir
                // şey vermedim" dediyse (non-consumable zaten sahipli, ya da
                // yarışı diğer istek kazandı) taç + teslim OYNAMAZ. Oyuncuya
                // az önce verilmemiş içeriği "işte aldıkların" diye göstermek
                // yalandır; abonelik yolu bunu zaten `nothingGranted` ile
                // doğru modelliyor. Cüzdan/item tazelemesi YUKARIDA kaldı —
                // restore niteliğindeki bu çağrı ekranı yine güncellemeli.
                // 🔴 O-4 (2026-08-29) — GERİ ALINMIŞ SATIN ALMA "ZATEN SENİN" DEĞİL.
                //
                // Eskiden `.alreadyOwned` dalı `delivered == false` gelen HER
                // yanıtı sahiplik sayıyordu ve yeşil onaylı tost basıyordu:
                // "Already yours — nothing was charged." Satır REFUNDED ise
                // o cümlenin İKİ yarısı da yalandı — paket hesapta DEĞİL
                // (clawback aldı) ve ücret alınıp İADE EDİLDİ.
                //
                // ⚠ Sunucu bunu YILLARDIR gövdede söylüyordu (`data.status`);
                // okunmuyordu. Yani düzeltme yeni bir uç değil, var olan
                // gerçeğin OKUNMASI.
                if outcome == .reversed {
                    purchasingPackKey = nil
                    HapticManager.fire(.warning)
                    NotificationCenter.default.post(name: .showInAppToast, object: nil, userInfo: [
                        "title": AppLocale.t("purchase.reversed.title"),
                        "message": AppLocale.t("purchase.reversed.body"),
                        // Onay değil UYARI ikonu ve rengi: bu bir başarı anı
                        // değil. Yeşil onay mührü tam olarak yalanı taşıyan
                        // şeydi ([[feedback_language_tone]] — dürüst çerçeve).
                        "icon": "arrow.uturn.backward.circle.fill",
                        "color": "F0B23A",
                    ])
                    return
                }

                if outcome == .alreadyOwned {
                    purchasingPackKey = nil
                    // W8 (C-19) — sessiz no-op yasağı: oyuncu bastı, tören
                    // OYNAMAZ (sahte tören yasağı aynen) ama sebep söylenir.
                    HapticManager.fire(.warning)
                    NotificationCenter.default.post(name: .showInAppToast, object: nil, userInfo: [
                        "title": AppLocale.t("purchase.owned.title"),
                        "message": AppLocale.t("purchase.owned.body"),
                        "icon": "checkmark.seal.fill",
                        "color": Color.brandCyanHex,
                    ])
                    return
                }

                let ascHex = PackRevealPayload.currentAccentHex()
                NotificationCenter.default.post(
                    name: .purchaseAscension,
                    object: PurchaseAscensionPayload(
                        title: "purchase.crown.pack.title",
                        // Altyazı paketin KENDİ adı — oyuncunun az önce dokunduğu
                        // kartla aynı kelime. Veri taşır → verbatim (Y-04 kuralı).
                        subtitle: pack.name,
                        accentHex: ascHex,
                        // Şiddet içerikten türer (Gold'un miktar-ölçeğiyle aynı
                        // ruh) — uydurma sabit değil. starter_499: 0 gold + 3 item.
                        rank: pack.gold >= 100_000 ? 3 : ((pack.gold >= 10_000 || pack.items.count >= 3) ? 2 : 1),
                        isSpend: true  // gerçek harcama — Order-witness
                    )
                )
                NotificationCenter.default.post(
                    name: .packReveal,
                    object: PackRevealPayload.forPack(pack, accentHex: ascHex)
                )
                withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.75))) {
                    packPurchasedKey = pack.key
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) {
                        if packPurchasedKey == pack.key { packPurchasedKey = nil }
                    }
                }
                purchasingPackKey = nil
            } catch {
                purchaseError = paymentTaken
                    ? PurchaseOwnershipConflict.odemeSonrasiGovde(error)
                    : error.localizedDescription
                purchaseErrorPaymentTaken = paymentTaken
                purchaseErrorGuestWall = !paymentTaken && (error as? StoreError) == .accountLinkRequired
                showError = true
                SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                AnalyticsManager.shared.trackPurchase(
                    paymentTaken ? "purchase_fail_post" : "purchase_fail",
                    productID: pack.appleProductId,
                    kind: "pack",
                    extra: ["reason": AnalyticsManager.purchaseFailCode(error)]
                )
                purchasingPackKey = nil
            }
        }
    }

}

private struct PackItem: View {
    let text: String
    let color: Color
    /// C-20 (2026-08-15) — CODEX L3 YERİNDE-KATMANI: kod verilirse ve
    /// RelicLore satırı varsa satır tıklanabilir olur, lore satırın ALTINDA
    /// açılır (tam-ekran modal DEĞİL — "her kelime yerinde incelenebilir").
    /// Lore yoksa dürüst sessizlik: ⓘ çizilmez, tap ölüdür (ölü işaret
    /// basılmaz). Kod verilmeyen çağrılar (Gold satırı) birebir eski hâl.
    var itemCode: String? = nil
    // DI-tarzı içerik reveal: paket satırı görünürken tek-atış fade+slide
    // ile "açılır" — ne aldığın sahnelenir. One-shot, GPU-only, nötr renk.
    @State private var shown = false
    @State private var loreOpen = false

    private var lore: String? { itemCode.flatMap { RelicLore.line(for: $0) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
                Text(text)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.8))
                if lore != nil {
                    // RDLInfoButton reçetesi: dairesiz, alçak voltaj (0.45).
                    Image(systemName: "info.circle")
                        .font(.system(size: normalize(11)))
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            if loreOpen, let lore {
                Text(lore)
                    .font(.inter(normalize(10), weight: .medium))
                    .italic()
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 16)
                    .transition(.opacity)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            guard lore != nil else { return }
            hapticFeedback()   // 12.0
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.18))) { loreOpen.toggle() }
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        .opacity(shown ? 1 : 0)
        .offset(x: shown ? 0 : -normalizeWidth(6))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.settle)) { shown = true }
        }
    }
}

// MARK: - LFA Drop Rates

private struct LFADropRatesSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("purchase.drop.title"))
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))

            Text(AppLocale.t("purchase.drop.sub"))
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)

            // Hüküm süpürmesi: tablo backend gerçeğinden (lfa.config.ts) sapmıştı —
            // iki tier tek satıra sıkışmış, Primal 10× yanlış basılmıştı.
            //
            // 🔴 2026-09-09 — YORUM KODU TAKLİT EDİYORDU. Buradaki eski satır
            // *"Kanonik merdiven StreakHub ile birebir"* diyordu; ÖLÇÜM birebir
            // OLMADIĞINI gösterdi: ilk satır `Common … 100%` basıyordu, sunucu
            // ise `LFA_CONFIG.BASE_DROP_RATES.Basic = 1.00` ve birim YÜZDE
            // (`lfa.waterfall.ts` → `const roll = Math.random() * 100`, eşikler
            // `threshold += dBasic`). Ekrandaki sayı 100 KAT şişikti — ve
            // tablonun kendi toplamı %100,11 ediyordu: bir olasılık tablosu
            // %100'ü aşamaz, yani tablo kendi kendini çürütüyordu.
            //
            // ⚠ DÜZELTİLEN EKRANDAKİ SAYIDIR, SUNUCUDAKİ DEĞİL. Sunucu değeri
            // `tests/lfa/lfa-freeze.test.ts` (ALTIN_BASE_DROP_RATES.Basic = 1.0)
            // ve `tests/lfa/serelti-davranisi.test.ts` ile ÇİVİLİ, üstelik LFA
            // mekaniği anayasa ile DONUK. "Ayrışmada suçlu backend'dir" refleksi
            // BU VAKANIN İSTİSNASIDIR: Basic'i 100 yapmak her Omegatsu'ya
            // garantili Gold/Scroll musluğu açardı.
            //
            // Ad da düzeltildi: sunucunun tier anahtarı `Basic`; `Common` diye
            // bir kademe YOK (StreakHub zaten `Basic` diyordu — iki ekran iki
            // ad kullanıyordu).
            //
            // HİÇBİRİ SATIRI EKLENDİ: Σ taban = 0,00009 + 0,0009 + 0,0099 +
            // 0,0999 + 1,00 = %1,11079 ⇒ vuruşların %98,9'unda HİÇBİR ŞEY
            // düşmez. Bu sayı ödemenin verildiği ekranda gizlenemez (T10:
            // zorluk satılamaz/gizlenemez) ve yumuşatılamaz — "bazen
            // düşmeyebilir" kusurun kılık değiştirmiş hâlidir. En üstte
            // duruyor çünkü en olası sonuç odur.
            //
            // NÖBET: tools/numbers/drop_merdiveni_aynasi_guard.py — bu tablo,
            // LFATutorialView ve StreakHubView sunucuyla ayrışırsa kırmızı yanar.
            VStack(spacing: 4) {
                DropRateRow(tier: AppLocale.t("purchase.drop.none.tier"), subtitle: AppLocale.t("purchase.drop.none.sub"), chance: "98.9%", color: Color.brandMuted)
                DropRateRow(tier: "Basic", subtitle: AppLocale.t("purchase.drop.basic.sub"), chance: "1.0%", color: Color.dropBasicGri)
                DropRateRow(tier: "Normal", subtitle: AppLocale.t("purchase.drop.normal.sub"), chance: "0.0999%", color: Color.dropNormal)
                DropRateRow(tier: "Paragon", subtitle: AppLocale.t("purchase.drop.paragon.sub"), chance: "0.0099%", color: Color.brandGold)
                DropRateRow(tier: "Ancient", subtitle: AppLocale.t("purchase.drop.ancient.sub"), chance: "0.0009%", color: Color.dropAncientKor)
                DropRateRow(tier: "Primal", subtitle: AppLocale.t("purchase.drop.primal.sub"), chance: "0.00009%", color: Color.tierPrimal)
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.rdlMetin.opacity(0.03))
                    // X60-F C1: opak taban (mevcut derinlik malzemesi) — yıldız bandı yarı saydam kartın içinden geçmesin.
                    .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.rdlDerinlik.opacity(0.97)))
            )
        }
        .padding(.top, normalizeHeight(20))
    }
}

private struct DropRateRow: View {
    let tier: String
    let subtitle: String
    let chance: String
    let color: Color

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(tier)
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.7))
                Text("— \(subtitle)")
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            Spacer()
            Text(KanonikYuzde.yerel(chance))   // kaynak EN kanonik (drop_merdiveni nöbeti), TR %98,9
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(color)
        }
    }
}

// MARK: - Helpers

private struct SectionLabel: View {
    /// SF Symbol adı — paywall'ın geri kalanı SF Symbol dilinde; ham
    /// 🎁/📅 emojileri (tint almayan, sürümler arası değişen) kaldırıldı.
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: normalize(11)))
                .foregroundStyle(Color.rdlSoluk)
            Text(text)
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(Color.rdlSoluk)
        }
        .padding(.top, 4)
    }
}

private struct BulletRow: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .padding(.top, 4)
            Text(text)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.8))
        }
    }
}

// MARK: - Subscriptions Guide Modal

private struct StoreGuideModal: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                HStack {
                    // 🔴 KAPANIŞ TUŞU KANONUN ÜÇÜNCÜ BASAMAĞINA (2026-09-15)
                    //    `ucuncul` = çıplak metin AMA kanon puntosu + kanon
                    //    sessiz rengi + 44pt dokunma alanı. Görünüş neredeyse
                    //    aynı; değişen şey, artık merdivenin BİR BASAMAĞI
                    //    olması — ve elin 44pt'yi bulması.
                    Button(AppLocale.t("common.done")) {
                        dismiss()
                    }
                    .rdlTus(.ucuncul)
                    .buttonStyle(LFAPressStyle())
                    Spacer()
                    Text(AppLocale.t("guide.title"))
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                    Spacer()
                    // Balance spacer
                    Text(AppLocale.t("purchase.done")).opacity(0)
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: normalizeHeight(20)) {
                        guideSection(
                            title: AppLocale.t("guide.p1x.title"),
                            items: [
                                AppLocale.t("guide.p1x.i1"),
                                AppLocale.t("guide.p1x.i2"),
                                AppLocale.t("guide.p1x.i3")
                            ]
                        )

                        guideSection(
                            title: AppLocale.t("guide.gold.title"),
                            items: [
                                AppLocale.t("guide.gold.i1"),
                                AppLocale.t("guide.gold.i2"),
                                AppLocale.t("guide.gold.i3")
                            ]
                        )

                        guideSection(
                            title: AppLocale.t("guide.subs.title"),
                            items: [
                                // 2026-08-11 — DÖRT UYDURMA SAYI SÖKÜLDÜ. "378 / 840 / 1260
                                // günlük streak ödülü" diye bir şey kodda YOK (grep: 0 sonuç);
                                // bu yüzey erişilemez olduğu için `ff522a8`in kart temizliğinden
                                // de kaçmıştı. Satırlar tier-grant.config.ts'ten türetildi ve
                                // 2. ay gerçeği (katalog §2.1) açıkça yazıldı.
                                AppLocale.t("guide.subs.i1"),
                                AppLocale.t("guide.subs.i2"),
                                AppLocale.t("guide.subs.i3"),
                                AppLocale.t("guide.subs.i4")
                            ]
                        )

                        guideSection(
                            title: AppLocale.t("guide.drop.title"),
                            items: [
                                // Oranlar lfa.config.ts BASE_DROP_RATES'ten BİREBİR; eskiden
                                // %10 kaymış yazılıyordu. "Paragon 1000" diye bir kademe YOK:
                                // tier-grant.config.ts:15-16 → level 10 = Paragon +0,
                                // 1010 = ANCIENT. Yani "legendary" satırı yanlış kademeyi
                                // adlandırıyordu.
                                AppLocale.t("guide.drop.i1"),
                                AppLocale.t("guide.drop.i2"),
                                AppLocale.t("guide.drop.i3"),
                                AppLocale.t("guide.drop.i4"),
                                AppLocale.t("guide.drop.i5")
                            ]
                        )

                        guideSection(
                            title: AppLocale.t("guide.forge.title"),
                            items: [
                                AppLocale.t("guide.forge.i1"),
                                AppLocale.t("guide.forge.i2"),
                                AppLocale.t("guide.forge.i3"),
                                AppLocale.t("guide.forge.i4")
                            ]
                        )
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(32))
                }
            }
        }
    }

    @ViewBuilder
    private func guideSection(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.inter(normalize(13), weight: .bold))
                .foregroundStyle(Color.rdlSoluk)

            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Text("▸")
                        .font(.sistemOlcekli(normalize(12), relativeTo: .footnote))
                        .foregroundStyle(Color.rdlVurgu)
                    Text(item)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
