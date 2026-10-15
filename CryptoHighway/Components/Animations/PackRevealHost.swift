//
//  PackRevealHost.swift
//  CryptoHighway
//
//  MONEY IN — TESLİM TÖRENİ (receiving ceremony, Ryu). Oyunun en pahalı satın
//  alma anı (Genesis Founder PACK + abonelik first-grant) taç töreninin
//  (PurchaseAscension) ARDINDAN paketin BİLİNEN içeriğini onurla İNDİRİR: önce
//  satın alınan Gold miktarı amber count-up ile yuvarlanır, sonra her item kendi
//  tier çerçevesinde ~0.25s stagger ile pop eder. Sahiplik görselleşir.
//
//  DÜRÜSTLÜK: içerik satın almadan ÖNCE karta açıkça yazılı (shown up front) →
//  bu bir mystery-box DEĞİL, bir teslim töreni. Rigged reveal yok, sahte rarity
//  yok, şans yok — oyuncu tam olarak ödediği şeyin indiğini görür. Gold amber
//  gösterilir (satın-alınan miktar; kazanılmış brandGold DEĞİL — kanon).
//
//  Tek-atış, non-blocking (allowsHitTesting false), repeatForever YOK, dismiss'te
//  disablesAnimations snap. Coronation'dan SONRA (.purchaseAscensionEnded) sahneye
//  girer → taç töreniyle üst üste binmez. Omegatsu/drop popup penceresinde açılmaz
//  (bounded retry) + CelebrationExclusion.packRevealActive ile auto-present sahneleri
//  bu pencerede bekler. Leaf host — MainTabView'e store observation EKLENMEZ.
//

import SwiftUI

extension Notification.Name {
    /// Satın alma grant'i backend'de doğrulandıktan SONRA post edilir
    /// (founder / subscription). object: PackRevealPayload. Coronation'dan sonra
    /// teslim töreni oynar (yeni ürün/StoreKit/grant YOK — yalnız reveal).
    static let packReveal = Notification.Name("packReveal")
}

/// Teslim edilecek TEK item — code + adet + gerçek tier (level'dan türetilir).
struct PackRevealItem: Equatable {
    let code: String
    let quantity: Int
    let tier: ItemTier
}

/// Bir paketin BİLİNEN içeriği (satın almadan önce kartta gösterilen). Gold amber
/// count-up; accentHex çerçeve hairline'ı = coronation ascHex ile AYNI (worn
/// doktrin / nötr FACC15). brandGold ASLA (kazanılmış 5/5 dili korunur).
struct PackRevealPayload: Equatable {
    let gold: Int
    let accentHex: String
    let items: [PackRevealItem]
    /// Bu teslim töreni FİİLEN bir LFA buff grant ediyor mu? (yalnız subscription
    /// Premium/Pro/Ultimate first-grant). true ise reveal kapanınca dojo hand-off
    /// (.dojoHandoff) post edilir → oyuncu edge'i hissedeceği yere (LFA) çağrılır.
    /// Basic buff vermez (compare-strip "—") + founder pack items/gold verir, buff
    /// level DEĞİL → default false → hand-off HİÇ yok (dürüst; uydurma "edge" yok).
    /// `var`+default: FounderOfferViewModel memberwise call site KIRILMAZ.
    var grantsLFABuff: Bool = false
}

// MARK: - Teslim edilebilir paket sözleşmesi

/// İki backend paket DTO'su (`PackCatalogPackDTO` = pack kataloğu ·
/// `FounderPackDTO` = kurucu teklifi) alan-alan AYNI şekle sahip ama ayrı
/// tiplerdi; teslim töreni ikisi için iki kez yazılmıştı. Sözleşme tek yerde
/// tanımlanır → tören tek fabrikadan doğar, iki yol ayrışamaz.
protocol RevealableGrantItem {
    var itemCode: String { get }
    var quantity: Int { get }
    var level: Int? { get }
    /// KARAR 105: sunucunun katalog adı (`esyaAdi` = `name ?? itemCode`).
    var name: String? { get }
}

protocol RevealablePack {
    associatedtype GrantItem: RevealableGrantItem
    var gold: Int { get }
    var items: [GrantItem] { get }
}

extension PackCatalogItemDTO: RevealableGrantItem {}
extension FounderPackItemDTO: RevealableGrantItem {}
extension PackCatalogPackDTO: RevealablePack {}
extension FounderPackDTO: RevealablePack {}

extension PackRevealPayload {
    /// Kuşanmış doktrin aksanı / nötr amber — teslim töreninin hairline'ı taç
    /// töreninin ascHex'iyle AYNI olmak zorunda (iki tören tek renk konuşur).
    /// Kuşanmasız oyuncuda FACC15 nötr (F2.1: ikna katmanı kuşanma-şartlı olamaz).
    static func currentAccentHex() -> String {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accentHex ?? Color.kervanAltiniHex
    }

    /// Backend pack kataloğundan teslim töreni — **sunucu verisi**, elle ayna DEĞİL.
    /// `gold`/`quantity`/`level` doğrudan `PackCatalogPackDTO`dan gelir; tier
    /// `TierDisplayInfo.from(internalLevel:)` ile türetilir. Bu yüzden içerik
    /// sunucuda değişirse tören kendiliğinden doğru kalır — drift imkânsız.
    ///
    /// NEDEN VAR (2026-08-12, ADIM 1): `.packReveal` yalnız Founder ve abonelik
    /// yollarından atılıyordu. Prod'da satılabilen TEK pack `starter_499` ise
    /// hiçbir tören almıyordu — ilk ödemeyi yapan oyuncunun huni halkası
    /// kapanmıyordu; tek karşılık 2,2 sn'lik kart-içi rozetti. Founder yolu
    /// zaten bu payload'ı elle kuruyordu; artık ikisi de buradan geçiyor.
    static func forPack<P: RevealablePack>(_ pack: P, accentHex: String? = nil) -> PackRevealPayload {
        PackRevealPayload(
            gold: pack.gold,
            accentHex: accentHex ?? currentAccentHex(),
            items: pack.items.map { item in
                PackRevealItem(
                    code: item.itemCode,
                    quantity: item.quantity,
                    tier: TierDisplayInfo.from(internalLevel: item.level ?? 0).tier
                )
            }
            // grantsLFABuff: pack buff level vermez (yalnız abonelik first-grant)
            // → dojo hand-off HİÇ yok. Uydurma "edge" vaadi verilmez.
        )
    }

    /// SUNUCUNUN FİİLEN VERDİĞİ — teslim töreninin tek doğru kaynağı.
    ///
    /// `forSubscription` bir TEMSİLDİ: her item `.standard`, adet 1. Sunucu ise
    /// Tier 3'te teçhizatı **seviye 10**, Tier 4'te ayrıca 4 master ve 20 boost
    /// parşömeni veriyor. İstemci bunu bilemezdi çünkü satın alma yanıtı grant'ı
    /// döndürmüyordu — artık döndürüyor (`GrantSummary`, 2026-08-12).
    /// Eksik-iddia da bir yanlış beyandır: ödeyene aldığından AZI gösterilirdi.
    ///
    /// `grantsLFABuff` istemcinin bileceği bir şey değil (buff sunucu tarafında
    /// tier'a bağlı) → çağıran verir; verilmezse dojo hand-off HİÇ olmaz.
    static func forGrant(
        _ grant: GrantSummaryDTO,
        accentHex: String,
        grantsLFABuff: Bool = false
    ) -> PackRevealPayload {
        PackRevealPayload(
            gold: grant.gold,
            accentHex: accentHex,
            items: grant.items.map {
                PackRevealItem(
                    code: $0.itemCode,
                    quantity: $0.quantity,
                    tier: TierDisplayInfo.from(internalLevel: $0.level).tier
                )
            },
            grantsLFABuff: grantsLFABuff
        )
    }

    /// Abonelik first-grant'i AYNI teslim töreni motorunu paylaşır. İkonlar
    /// PurchaseScreen kartındaki TEMSİLÎ şeridin (grantIcons) kozmetik aynası —
    /// gerçek grant server-otoriter (backend). Tier neutral (.standard): asla
    /// fazla-iddia (over-claim) etmez; Gold amber (satın-alınan miktar).
    /// NOT: kart grantIcons/gold ile senkron tutulmalı (tek amaç kozmetik reveal).
    ///
    /// 🔴 SEKİZİNCİ YÜZEY (2026-08-22, PK-compliance-33) — GOLD MERDİVENİ BURADA
    /// ESKİ KALMIŞTI. 2026-08-17'de Gold ladder'ı düz hizmete çevrildi
    /// (Basic 1.500 · Premium 4.000 · Pro 22.500 · Ultimate 225.000) ve sunucu
    /// (`tier-grant.config.ts` → `firstGrant.gold`) ile mağaza metni
    /// (`subs.<tier>.fp1`) o gün hizalandı. Bu fabrika hizalanmadı; hâlâ
    /// 1.000 / 10.000 / 100.000 / **10.000.000** diyordu.
    ///
    /// KUSUR NASIL GÖRÜNÜYORDU: `PurchaseScreen.purchase(_:)` bu payload'ı
    /// `.unreported` dalında (grant özeti DÖNDÜREMEYEN sunucu sürümü) doğrudan
    /// `.packReveal`e post eder. O dalda Ultimate satın alan oyuncu, kartında
    /// "225,000 Gold" yazarken teslim töreninde **+10,000,000 GOLD** count-up'ı
    /// izliyordu — kataloğun EN PAHALI ürününde 44× fazla-iddia, hem de paranın
    /// karşılığının hissedildiği TEK anda. Dört kademenin DÖRDÜ de sapmıştı.
    /// Bu tam olarak `eb34e8e`de yaşanan hatanın tekrarıydı (o turda mağazanın
    /// yedi yüzeyi düzeltilmiş, bu tören fabrikası atlanmıştı).
    ///
    /// NEDEN BU ÇÖZÜM: sayı sunucunun FİİLEN verdiğidir; istemci onu ancak
    /// AYNALAYABİLİR. Değerler `TIER_GRANTS[n].firstGrant.gold` ile birebir
    /// eşitlendi. Drift'in bir daha sessiz kalmaması için nöbet yazıldı:
    /// `tools/numbers/toren_sabitligi_guard.py` bu dört sayıyı `subs.*.fp1`
    /// (EN+TR) ile karşılaştırır — iki taraf AYRI kaynaktan okunur, aynı
    /// sabitten değil.
    static func forSubscription(_ id: SubscriptionProductID) -> PackRevealPayload {
        let accent = id.ascension.accentHex
        func rep(_ codes: [String]) -> [PackRevealItem] {
            codes.map { PackRevealItem(code: $0, quantity: 1, tier: .standard) }
        }
        switch id {
        case .basic:
            return .init(gold: 1_500, accentHex: accent,
                         items: rep(["ITM_001", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"]))
        case .premium:
            return .init(gold: 4_000, accentHex: accent,
                         items: rep(["ITM_001", "ITM_002", "ITM_003", "ITM_004", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"]),
                         grantsLFABuff: true)
        case .pro:
            return .init(gold: 22_500, accentHex: accent,
                         items: rep(["ITM_001", "ITM_003", "ITM_005", "ITM_007", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"]),
                         grantsLFABuff: true)
        case .ultimate:
            return .init(gold: 225_000, accentHex: accent,
                         items: rep(["ITM_001", "ITM_002", "ITM_005", "ITM_007", "ITM_008", "REFINEMENT_BOOST_SCROLL"]),
                         grantsLFABuff: true)
        }
    }
}

// MARK: - Host

struct PackRevealHost: View {
    @State private var payload: PackRevealPayload? = nil
    /// Coronation töreni açıkken gelen reveal burada bekler; .purchaseAscensionEnded'de iner.
    @State private var pending: PackRevealPayload? = nil

    // Tek-atış cascade sürücüleri (dismiss'te disablesAnimations ile snap).
    @State private var cardOpacity: Double = 0
    @State private var cardOffset: CGFloat = 24
    @State private var headerOpacity: Double = 0
    @State private var goldOpacity: Double = 0
    @State private var goldValue: Double = 0
    @State private var shownItemCount: Int = 0
    @State private var dismissWork: DispatchWorkItem? = nil

    var body: some View {
        ZStack {
            if let p = payload {
                cascade(p)
                    .transition(.opacity)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .packReveal)) { note in
            guard let p = note.object as? PackRevealPayload else { return }
            // Taç töreni açıksa BEKLE (üst üste binme yok); değilse satın alma
            // haptic'i otursun diye kısa gecikmeyle gir.
            if CelebrationExclusion.purchaseAscensionActive {
                pending = p
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { present(p) }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .purchaseAscensionEnded)) { _ in
            guard let p = pending else { return }
            pending = nil
            // Taç fade'i (~0.35s) bitsin, sonra teslim töreni insin.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { present(p) }
        }
        // Denetim fix — host sökülürse statik bayrak sızmasın (auto-present kilidi).
        .onDisappear {
            if payload != nil {
                CelebrationExclusion.packRevealActive = false
                payload = nil
            }
        }
    }

    private func present(_ p: PackRevealPayload, attempt: Int = 0) {
        // Overlay-exclusion (guardrail): omegatsu modalı / drop popup penceresinde
        // teslim töreni AÇILMAZ (LFA kutlama önceliği). Bounded retry — purchase
        // LFA ile eş zamanlı olmadığından pratikte hiç tetiklenmez.
        // 2026-08-12 — KAPI GENİŞLETİLDİ (skil ADIM 4, ön koşul 0.3).
        // İki durum eksikti ve ikisi de teslim törenini GÖRÜNMEDEN yakardı:
        //   • `modalSheetActive` — satın alma bir SHEET'ten geldiğinde
        //     (LongShortSheet/pack sheet'leri) tören sheet'in ALTINDA açılıp
        //     kendi kendine kapanıyordu; oyuncu parasının karşılığını hiç
        //     görmüyordu. Paranın karşılığının hissedildiği TEK an burası.
        //   • `firstLaunchDisclaimerBlocking` — kapatılamaz compliance metni
        //     ekrandayken (N-10) tören onun altında yanardı.
        if CelebrationExclusion.omegatsuActive || CelebrationExclusion.dropPopupActive
            || CelebrationExclusion.achievementActive
            || CelebrationExclusion.modalSheetActive
            || CelebrationExclusion.firstLaunchDisclaimerBlocking {
            // Denetim fix — achievement kutlaması da aynı .purchaseAscensionEnded
            // ekseninde replay ediyor; teslim töreni onu BEKLER (çift sting/shake yok).
            guard attempt < 12 else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { present(p, attempt: attempt + 1) }
            return
        }

        dismissWork?.cancel()
        // Temiz başlangıç (önceki tören state'i taşmasın).
        goldValue = 0
        goldOpacity = 0
        headerOpacity = 0
        shownItemCount = 0
        cardOpacity = 0
        cardOffset = 24
        CelebrationExclusion.packRevealActive = true
        payload = p

        // Kart alttan yumuşak girer.
        withAnimation(RDLMotion.honest(.spring(response: 0.42, dampingFraction: 0.82), travel: false)) {
            cardOpacity = 1
            cardOffset = 0
        }
        AmbienceManager.shared.duck(to: 0.10, restoreAfter: 3.0)
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.3).delay(0.05))) { headerOpacity = 1 }

        var t: TimeInterval = 0.25

        // 1) Gold count-up — satın alınan miktar amber yuvarlanır (brandGold DEĞİL).
        if p.gold > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + t) {
                guard payload == p else { return }
                SFXManager.shared.play(.success, haptic: .successPop)
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { goldOpacity = 1 }
                withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { goldValue = Double(p.gold) }
            }
            t += 0.45
        }

        // 2) Her item kendi tier çerçevesinde ~0.25s stagger ile pop eder.
        for i in 0..<p.items.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + t) {
                guard payload == p else { return }
                SFXManager.shared.haptic(.light)
                withAnimation(RDLMotion.honest(.spring(response: 0.40, dampingFraction: 0.72))) {
                    shownItemCount = i + 1
                }
            }
            t += 0.25
        }

        // Otoritatif kapanış — cascade bitince + dwell.
        let work = DispatchWorkItem { dismiss(p) }
        dismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + t + 1.8, execute: work)
    }

    private func dismiss(_ p: PackRevealPayload) {
        guard payload == p else { return }
        dismissWork?.cancel()
        dismissWork = nil
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.3), travel: false)) {
            cardOpacity = 0
            cardOffset = 20
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
            // Denetim fix (build 206) — re-guard: bu 0.32s içinde YENİ tören
            // present edildiyse (payload değişti) eski kapanış onu yıkmasın.
            guard payload == p else { return }
            // onDisappear snap — kalan sürücüler bir sonraki tören için temiz.
            var tx = Transaction(); tx.disablesAnimations = true
            withTransaction(tx) {
                payload = nil
                goldValue = 0
                goldOpacity = 0
                headerOpacity = 0
                shownItemCount = 0
            }
            CelebrationExclusion.packRevealActive = false
            // MONEY IN — DÖNGÜ KAPANIŞI (Ryu). Yalnız FİİLEN LFA buff grant eden
            // teslim töreninde (subscription Premium/Pro/Ultimate): satın alınan
            // edge artık live → oyuncuyu dojo'ya (LFA tab) çağıran TEK, non-blocking,
            // kolay-yok-say nudge. DojoHandoffHost alır; ortam sakinse alttan CTA
            // sunar, zaten dojo kökündeyse hiç açmaz. Basic/founder → grantsLFABuff
            // false → hiç post edilmez (dürüst; uydurma "edge" yok). Saf navigasyon.
            if p.grantsLFABuff {
                NotificationCenter.default.post(name: .dojoHandoff, object: nil)
            }
        }
    }

    // MARK: - Cascade card

    private func cascade(_ p: PackRevealPayload) -> some View {
        let accent = Color(hex: p.accentHex)
        return VStack(spacing: normalizeHeight(12)) {
            // Başlık — TESLİM töreni ("kazandın" değil; içerik zaten senin, iniyor).
            // F3.3 — LocalizedStringKey (NSLocalizedString dil değişimine
            // aynı karede cevap VERMEZ). Bu tören ödeme sonrası ilk kelimedir;
            // ödeyen oyuncuya kendi dilinde konuşmak pazarlık konusu değil.
            Text(LocalizedStringKey("packreveal.header.delivered"))
                .foregroundStyle(accent)
                .rdlYazi(.bolum)
                .opacity(headerOpacity)

            // Gold count-up chip — amber (satın-alınan miktar; brandGold DEĞİL).
            if p.gold > 0 {
                HStack(spacing: normalizeWidth(8)) {
                    ItemIcon(itemCode: "GOLD", imageUrl: nil, size: normalize(20))
                    CountingText(
                        value: goldValue,
                        formatter: { "+\(formatGold($0)) GOLD" },
                        font: .system(size: normalize(14), weight: .black, design: .monospaced),
                        color: Color.brandAmber
                    )
                    .contentTransition(.numericText())
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(6))
                .background(
                    Capsule()
                        .fill(Color.brandAmber.opacity(0.12))
                        .overlay(
                            // RDL çip reçetesi hizalandı (2026-08-17): stroke
                            // 0.35 → 0.4 (`BrandChip` kanonik değeri). Sayımda
                            // gerekçesi OLMAYAN tek değer sapmasıydı — "üç ayrı
                            // çip reçetesi" kalıntısı. Komponente GEÇİRİLMEDİ:
                            // buradaki padding 14/7, BrandChip'in boyutları
                            // 6/2 ve 10/5 → geçiş görünür bir boyut değişimi
                            // olurdu (tören ölçeği korunuyor). Yalnız değer
                            // hizalandı; 0.5pt kenarda 0.05 alfa algı-altıdır.
                            Capsule().strokeBorder(Color.brandAmber.opacity(0.4), lineWidth: 0.5)
                        )
                )
                .opacity(goldOpacity)
            }

            // Item cascade — her biri kendi tier çerçevesinde stagger pop eder.
            if !p.items.isEmpty {
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(Array(p.items.enumerated()), id: \.offset) { idx, item in
                        let shown = idx < shownItemCount
                        ZStack(alignment: .topTrailing) {
                            TierFrameView(
                                tier: item.tier,
                                size: .small,
                                motif: TierFrameMotif.forItemCode(item.code)
                            ) {
                                ItemIcon(itemCode: item.code, imageUrl: nil, contentMode: .fit)
                                    .padding(normalize(4))
                            }
                            if item.quantity > 1 {
                                Text("\(item.quantity)x")
                                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                                    .foregroundStyle(Color.rdlMetin)
                                    .padding(.horizontal, normalize(4))
                                    .padding(.vertical, normalize(0))
                                    .background(
                                        Capsule()
                                            .fill(Color.rdlDerinlik.opacity(0.92))
                                            .overlay(Capsule().strokeBorder(accent.opacity(0.4), lineWidth: 0.5))
                                    )
                                    .offset(x: normalize(6), y: -normalize(4))
                                    .skTekSatir()
                            }
                        }
                        .opacity(shown ? 1 : 0)
                        .scaleEffect(shown ? 1 : 0.6)
                    }
                }
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.rdlDerinlik.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(
                            LinearGradient(
                                colors: [accent.opacity(0.45), accent.opacity(0.08)],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.7
                        )
                )
                .shadow(color: accent.opacity(0.18), radius: 16, y: 6)
        )
        .padding(.horizontal, normalizeWidth(24))
        .padding(.bottom, normalizeHeight(64))
        .opacity(cardOpacity)
        .offset(y: cardOffset)
        .allowsHitTesting(false)
    }

    /// Binlik ayraçlı Gold, uygulamanın SEÇİLİ dilinde (K6 I-K6-8, KARAR 52 b/i):
    /// EN `+1,250 GOLD` · TR `+1.250 GOLD`. Tek Gold biçimi `TrueScale.exact`;
    /// eski hâli her karede yeni bir `en_US_POSIX` NumberFormatter kuruyordu.
    private func formatGold(_ v: Double) -> String {
        TrueScale.exact(Int(v.rounded()), dil: AppLocale.paraDili)
    }
}
