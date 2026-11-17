//
//  CaravanSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.11.2025.
//

import SwiftUI

struct CaravanSection: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    // 2026-05-04 — Premium aktifse Terminal'deki promo CTA yerine "Premium
    // Active" muhteşem kart gösterilir. SubscriptionStatusVM Profile + Purchase
    // ekranlarında local @StateObject pattern kullanıyor; burada da aynı.
    @StateObject private var subscriptionVM = SubscriptionStatusViewModel()

    // Premium default tab. Gold tab = satılık (PurchaseScreen'e yönlendirir).
    // P1X tab = "earned in gameplay only" açıklayıcı (satılmaz).
    // Items tab = "Coming Soon" (post-launch Gold Auction House).
    @State private var selectedTab: CaravanTab = .premium

    // FAZ-1 — Genesis Founder rail. Görünürlük TAMAMEN server kararı
    // (OFFERS_ENABLED flag + pack.active + 72h pencere + alınmamış olma);
    // flag kapalıyken available:false gelir ve hiçbir şey render olmaz.
    // Shared instance: RealizePopHost ilk-kâr dürtmesi aynı durumu okur.
    @ObservedObject private var founderVM = FounderOfferViewModel.shared
    @EnvironmentObject var iapManager: IAPManager

    // Dalga 8 — dürüst pencere kapanışı: countdown leaf'i onExpire deyince
    // founder kartı client'ta da gizlenir (server zaten reddeder).
    @State private var founderWindowExpired = false

    // Dalga 10 — server-driven ray: OFFERS_ENABLED açıkken /rail teklifleri
    // devralır; kapalıyken (boş liste) statik fallback ikilisi yaşar.
    @ObservedObject private var offersVM = OffersRailViewModel.shared

    /// E-3/COINS — SK'nin CARAVAN ekranı (h.50): yalnız sistemin teklif rayları
    /// (founder · OFFERS mini-rayı `/store-offers/rail` · ödüllü reklam rayı) +
    /// IAP feragati. Premium/Gold/$ sekmeli CTA'lar SK'de kendi evlerinde
    /// (çekmece STORE › SUBSCRIPTIONS · GOLD · PACKS); Classic'te aynen.
    var skVitrin: Bool = false

    var body: some View {
        founderOfferRail

        // Dalga 8 (FAZ-1) — OFFERS mini-ray: mevcut GERÇEK teklifler tek
        // vitrinde (starter pack + best-rate gold; founder üstte tam kart).
        // Sahte kıtlık/değer iddiası YOK — yalnız gerçek içerik + gerçek
        // StoreKit fiyatı + gerçek orandan BEST RATE.
        offersMiniRail

        // FAZ-2 rewarded-ads — opt-in "ücretsiz Gold" rayı (DAILY SPIN /
        // DOUBLE UP). SDK bağlı değilken / ADS_ENABLED kapalıyken (E-09: gerçek
        // anahtar adı — RewardedAdManager.swift flagKey ile aynı)
        // hazır placement yok → hiçbir şey render etmez (çifte karanlık).
        RewardedAdsRail()

        if !skVitrin {
        CaravanTabs(selectedTab: $selectedTab)
            .padding(.horizontal, normalizeWidth(16))   // X60: kardeşleri (ray, kartlar) gibi kendi 16 pt payı
            .padding(.top, normalizeHeight(12))

        Group {
            switch selectedTab {
            case .premium:
                if subscriptionVM.hasActiveSubscription {
                    premiumActiveCard
                } else {
                    premiumCTA
                }
            case .gold:
                goldCTA
            case .usd:
                p1xEarnedOnlyPlaceholder
            case .items:
                comingSoonPlaceholder
            }
        }
        .onAppear {
            if subscriptionVM.subscription == nil {
                subscriptionVM.fetchActiveSubscription()
            }
            founderVM.fetchIfStale()
            offersVM.fetchIfStale()
            // BLOKER-0 (2026-08-12) — reklam rayı kendi `.onAppear`ını BOŞ bir
            // `Group`a asmıştı. Boş `Group` = `EmptyView`; `EmptyView` hiç
            // görünmez, dolayısıyla `.onAppear` HİÇ ATEŞLENMEZ. Ve o çağrı
            // `readyShopPlacements`i dolduran TEK şeydi:
            //   boş → onAppear yok → refresh yok → boş
            // Kendi kendini kilitleyen döngü. Flag AÇILSA bile ray kalıcı
            // karanlıkta kalırdı ve sebebi görünmezdi.
            // Çağrı, HER ZAMAN görünen ebeveynin yaşam döngüsüne taşındı.
            RewardedAdManager.shared.refreshAvailability()
        }
        }

        // IAP Disclaimer
        // Plan §60 PASS 8 — text polish
        Text(AppLocale.t("caravan.iapDisclaimer"))
            .font(.inter(normalize(9), weight: .medium))
            .foregroundStyle(Color.rdlSolukIkincil)
            .multilineTextAlignment(.center)
            .padding(.top, normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(16))
            // SK vitrininde sekme grubu yok ⇒ rayların tazelemesi HER ZAMAN
            // görünen feragatin yaşam döngüsünde (BLOKER-0 dersi: boş ebeveyne
            // asılan `.onAppear` hiç ateşlenmez).
            .onAppear {
                guard skVitrin else { return }
                founderVM.fetchIfStale()
                offersVM.fetchIfStale()
                RewardedAdManager.shared.refreshAvailability()
            }
    }

    // MARK: - Genesis Founder Rail (FAZ-1)
    //
    // Sınırlı pencereli kurucu paketi — amber founder kimliği (premium cyan'dan
    // ayrışır). Kartın kendisi tıklanmaz; yalnız CTA kapsülü satın alır
    // (yanlışlıkla IAP prompt'u açılmaz). Countdown server-authoritative
    // (FounderOfferViewModel.serverOffset), cihaz saati oynatmak işe yaramaz.
    @ViewBuilder
    private var founderOfferRail: some View {
        // Rail satın alma başarısı artık global TAÇ TÖRENİ (PurchaseAscension)
        // ile kutlanır — yerel grant-reveal badge kaldırıldı (çift kutlama yok).
        if !founderWindowExpired,
                  let offer = founderVM.offer, offer.available, let pack = offer.pack {
            // Dalga 8 — TimelineView sarmalı kalktı (P7 perf): kart gövdesi
            // statik; 1Hz yalnız FounderCountdownLabel leaf'inde yaşar.
                    VStack(spacing: normalizeHeight(8)) {
                        // FİYAT HENÜZ YOKKEN SATIN ALINMAZ (2026-08-22):
                        // PurchaseScreen'deki founder kartının BİREBİR ikizi.
                        // CTA etiketinin `displayPrice.isEmpty` ternary'si HİÇ
                        // ateşlenmiyordu — `FounderOfferViewModel.displayPrice`
                        // ürün yüklenmemişken `""` değil `"—"` döndürür — yani
                        // kapsülde "—" yazıyor ama kapsül CANLI kalıp `buy()`u
                        // çağırıyor, o da `storeProduct` guard'ına takılıp hata
                        // basıyordu. Readiness stringe değil KAYNAĞA sorulur.
                        // (CTA kapsülü ile sebep satırı AYNI kapıyı okusun diye
                        // HStack'in ÜSTÜNDE durur.) [[feedback-ikiz-ekran]]
                        let founderPriceReady = founderVM.storeProduct != nil
                        HStack(spacing: normalizeWidth(12)) {
                            // Crown glyph — amber radial
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color.kervanAltini.opacity(0.30), .clear],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: normalize(24)
                                        )
                                    )
                                    .frame(width: normalize(44), height: normalize(44))
                                Image(systemName: "crown.fill")
                                    .font(.system(size: normalize(20), weight: .black))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color.brandAmberBright, Color.brandAmber],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }

                            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                                Text(pack.name.buyukHarf(.kod))
                                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                                    .foregroundStyle(Color.kervanAltini)
                                    .tracking(1)

                                Text(FounderOfferViewModel.contentsLine(pack))
                                    .font(.inter(normalize(11), weight: .medium))
                                    .foregroundStyle(Color.rdlSolukIkincil)
                                    .lineLimit(2)

                                // Dalga 8 — 1Hz yalnız bu leaf'te (P7 perf).
                                FounderCountdownLabel(founderVM: founderVM) {
                                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                                        founderWindowExpired = true
                                    }
                                }
                            }

                            Spacer(minLength: normalizeWidth(8))

                            // CTA — yalnız bu kapsül satın alır.
                            Button {
                                hapticFeedback()
                                founderVM.buy()
                            } label: {
                                Group {
                                    if founderVM.isPurchasing {
                                        ProgressView()
                                            .tint(Color.inkOnAccent)
                                    } else {
                                        Text(founderPriceReady ? founderVM.displayPrice : "GET")
                                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                                            .skHarfAraligi(0.5)
                                            .skTekSatir()
                                    }
                                }
                                .foregroundStyle(Color.inkOnAccent)
                                .padding(.horizontal, normalizeWidth(12))
                                .padding(.vertical, normalizeHeight(8))
                                .background(
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.brandAmberBright, Color.brandAmber],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                )
                            }
                            .buttonStyle(ScaleButtonStyle())
                            .disabled(founderVM.isPurchasing || !founderPriceReady)
                            .opacity(founderPriceReady ? 1 : 0.5)
                        }

                        // Sebep satırı — PurchaseScreen ikizlerinin BASTIĞI
                        // anahtarın aynısı (yeni anahtar üretilmedi).
                        if !founderPriceReady && !founderVM.isPurchasing {
                            Text(AppLocale.t("offer.fault.storeNotReady"))
                                .font(.inter(normalize(10), weight: .medium))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .multilineTextAlignment(.center)
                        }

                        if let error = founderVM.errorMessage {
                            Text(error)
                                .font(.inter(normalize(10), weight: .medium))
                                .foregroundStyle(Color.brandRed.opacity(0.9))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .fill(Color.deepNavy.opacity(0.7))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(16))
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [
                                                Color.kervanAltini.opacity(0.5),
                                                Color.brandAmber.opacity(0.3),
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 1.2
                                    )
                            )
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))
        }
    }

    // MARK: - Dalga 8 (FAZ-1) — OFFERS mini-ray

    /// En iyi Gold/USD oranlı paket (dalga 4'ün gerçek-oran hesabı).
    // GEREK-1218 FIX (2026-08-20) — "BEST RATE" KATALOĞA DEĞİL ÖDENENE BAKAR.
    //
    // Eski hâl `pack.defaultPrice`i (katalog USD'si) okuyordu; oyuncu ise
    // StoreKit'in storefront fiyatını öder. Apple fiyat bantları storefront'lar
    // arasında doğrusal eşlenmez → rozet, oyuncunun PARA BİRİMİNDE en iyi
    // olmayan paketi "BEST RATE" diye işaretleyebiliyordu.
    //
    // Bu dosya AYNI kusuru `starterDisplayPrice` için ZATEN kapatmıştı
    // (*"TR/EU storefront'ta gördüğün ≠ ödediğin oluyordu"*) — ikizi geride
    // kalmıştı. [[feedback-ikiz-ekran]]
    //
    // Emsal birebir `PurchaseScreen.bestRateID`: (a) fiyat StoreKit'ten gelir,
    // (b) paketlerin HEPSİ fiyatlanamıyorsa rozet HİÇ çizilmez — eski
    // `guard … else { return 0 }` fiyatsız paketi elemek yerine 0 puanlıyordu,
    // yani `max` yine bir şey döndürüyordu. Ölçülemeyeni "en kötü" saymak da
    // bir iddiadır. (c) tek paket varken "en iyisi" demek anlamsızdır.
    private var bestGoldPack: CaravanTopups? {
        let paketler = caravanTopupsVM.gold
        guard paketler.count > 1 else { return nil }
        let oranli = paketler.compactMap { p -> (CaravanTopups, Double)? in
            guard let r = goldRate(p) else { return nil }
            return (p, r)
        }
        guard oranli.count == paketler.count else { return nil }
        return oranli.max { $0.1 < $1.1 }?.0
    }

    /// Gold/para-birimi kuru — fiyatlanamıyorsa `nil` (0 DEĞİL).
    private func goldRate(_ pack: CaravanTopups) -> Double? {
        let amount = Double(pack.amount) ?? 0
        guard let product = iapManager.products.first(where: { $0.id == pack.appleProductId })
        else { return nil }
        let price = NSDecimalNumber(decimal: product.price).doubleValue
        guard price > 0, amount > 0 else { return nil }
        return amount / price
    }

    private var starterDisplayPrice: String {
        // Authenticity D1 (yasa 1,4) — hardcoded "$4.99" fallback kaldırıldı:
        // TR/EU storefront'ta gördüğün ≠ ödediğin oluyordu. StoreKit ürünü
        // yüklenmeden serverOfferCard'ın "VIEW" chip deseniyle aynı dile düşer;
        // gerçek yerelleştirilmiş fiyat yalnız StoreKit'ten basılır.
        iapManager.products.first(where: { $0.id == starterPackProductID })?.displayPrice ?? "VIEW"
    }

    /// Yatay teklif rayı — Dalga 10: server-driven (offer-engine /rail);
    /// ray boşsa (flag kapalı / kesinti) statik fallback ikilisi. Kıtlık
    /// dili yok, sahte değer iddiası yok (Omnibus); fiyatlar StoreKit'ten;
    /// endsAt yalnız GERÇEK kişisel pencereyi gösterir (server yazdı).
    /// 🔴 ÖLÜ ÜRÜNE İŞARET EDEN KART ÇİZİLMEZ.
    ///
    /// Üç hâl vardır ve üçü BİRBİRİNDEN AYRI:
    ///  · `pid == nil` → teklif bir SKU'ya değil bir SEKMEYE gidiyor
    ///    (`gold_best_rate` böyle) → **meşru navigasyon kartı**, çizilir.
    ///  · `pid` Apple'ın tanıdığı bir ürün → fiyatlı kart, çizilir.
    ///  · `pid` var ve `unknownProductIDs` içinde → **Apple sorduğumuzda bu
    ///    ürünü tanımadı** → kart ÇİZİLMEZ; basılsa mağazada karşılığı yok.
    ///
    /// ⚠ Dördüncü bir hâl daha var ve kasten bu listede DEĞİL: cevap henüz
    /// gelmedi (ya da ağ düştü). Orada `unknownProductIDs` boştur ve kart
    /// çizilir — bilinmeyeni "yok" saymak sağlam bir teklifi raydan silerdi.
    private func teklifCizilebilir(_ offer: RailOfferDTO) -> Bool {
        guard let pid = offer.payload?.appleProductId else { return true }
        return !iapManager.unknownProductIDs.contains(pid)
    }

    @ViewBuilder
    private var offersMiniRail: some View {
        // Ray tamamen boşalabiliyorsa (her teklif ölü + starter ölü + gold kuru
        // okunamıyor) eyebrow'lu BOŞ bir şerit bırakmak dürüst değil — başlık
        // bir şey vaat edip altında hiçbir şey göstermez. Boş ray hiç çizilmez.
        let sunucuKartlari = offersVM.offers.filter(teklifCizilebilir)
        let fallbackVar = !iapManager.unknownProductIDs.contains(starterPackProductID)
            || bestGoldPack != nil
        if !sunucuKartlari.isEmpty || fallbackVar {
            offersMiniRailGovde(sunucuKartlari)
        }
    }

    @ViewBuilder
    private func offersMiniRailGovde(_ sunucuKartlari: [RailOfferDTO]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            // Dalga X — OFFERS rayı kuşanılan doktrinin SESİYLE selamlar:
            // kimlik giyiliyse eyebrow'a doktrin unvanı + aidiyet satırı
            // (accent tinted). Ryu "dünyanın adını bildiği an" — ray artık
            // anonim bir vitrin değil, yolunu tanıyan bir ses. Leaf: yalnız
            // identityAmbienceLine'a bağlı; kimlik değişimi nadir + izole.
            DoctrineOffersEyebrow()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: normalizeWidth(8)) {
                    if !sunucuKartlari.isEmpty {
                        // Hüküm 6 (karar yükü ≤3): sunucu kaç teklif gönderirse
                        // göndersin ray 3 kartla sınırlı — priority sırası sunucudan.
                        // ⚠ Eleme `prefix`ten ÖNCE: ölü teklif önce elenir, sonra
                        // üç sayılır. Ters sırada ilk teklif ölüyse ray sessizce
                        // iki karta düşerdi — kotayı bir hayalet yerdi.
                        ForEach(sunucuKartlari.prefix(3)) { offer in
                            serverOfferCard(offer)
                        }
                    } else {
                        staticFallbackCards
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
            }
        }
        .padding(.top, normalizeHeight(12))
    }

    /// Server teklifini karta çevirir — payload.purchaseTab yönlendirir,
    /// endsAt varsa kompakt kalan-süre satırı (dürüst pencere).
    @ViewBuilder
    private func serverOfferCard(_ offer: RailOfferDTO) -> some View {
        // ALTIN YASASI (2026-09-08): kart aksanı EYLEM kromasıdır —
        // `appleProductId`/`displayPrice` taşıyor ve `pushPurchase`e gidiyor.
        // Ürünün Gold olması, satın alma eylemini altın yapmaz.
        let accent: Color = Color.brandAmber
        let icon = offer.kind == "GOLD" ? "dollarsign.circle.fill" : "shippingbox.fill"
        let price = offer.payload?.appleProductId
            .flatMap { pid in iapManager.products.first(where: { $0.id == pid })?.displayPrice }
        // Anchor değer satırı — yalnız server anchorGold gönderdiyse (dürüst).
        let anchorLine: String? = {
            guard let g = offer.payload?.anchorGold, g > 0 else { return nil }
            let label = offer.payload?.anchorLabel ?? AppLocale.t("caravan.anchor.fallbackLabel")
            // SAYI POLİTİKASI §7b.2 FACT-4 — anchor DEĞER satırı bir IAP
            // teklifinin yanında duruyor; satın alma kararını besleyen her
            // rakam tam olmak zorundadır ("1.2K Gold" → "1,240 Gold").
            return AppLocale.t("caravan.anchor.line", label, TrueScale.exact(g, dil: AppLocale.paraDili))
        }()

        offerCard(
            icon: icon,
            accent: accent,
            title: offer.title,
            line: offer.line ?? "",
            price: price ?? "VIEW",
            analyticsKey: offer.code,
            anchorLine: anchorLine,
            // endsAt yalnız server GERÇEK kişisel pencere yazdıysa dolu gelir →
            // kart altında canlı "HH:MM:SS LEFT"; evergreen'de nil → sayaç yok.
            endsAt: offer.endsAt
        ) {
            offersVM.trackTap(offer.code)
            // MONEY IN — kişiselleştirilmiş taç: bu teklifin crafted adı + satırı,
            // appleProductId ile kaydedilir; kullanıcı store'da o ürünü alınca taç
            // generic yerine bu offer'ın adıyla giyilir (consume-once, fallback korunur).
            if let pid = offer.payload?.appleProductId {
                CaravanOfferCrowns.register(
                    productId: pid,
                    title: offer.title,
                    subtitle: offer.line ?? AppLocale.t("caravan.claimedByName")
                )
            }
            router.pushPurchase(tab: offer.payload?.purchaseTab == "gold" ? .gold : .packs)
        }
        .onAppear { offersVM.trackView(offer.code) }
    }

    /// Flag kapalı / ray boş — dalga 8'in statik gerçek-teklif ikilisi.
    @ViewBuilder
    private var staticFallbackCards: some View {
        // İKİZ: sunucu kartına uygulanan kural buraya da uygulanır. Starter
        // fallback'i somut bir SKU'ya (`starterPackProductID`) işaret ediyor —
        // Apple onu tanımıyorsa kart bir ölü butondur. Tek yerde kapatılan
        // kusur ikizinde yaşar; iki dal aynı `unknownProductIDs`i okur.
        if !iapManager.unknownProductIDs.contains(starterPackProductID) {
            offerCard(
                icon: "shippingbox.fill",
                accent: Color.brandAmber,
                title: AppLocale.t("purchase.starter.name"),
                line: AppLocale.t("caravan.static.starter.line"),
                price: starterDisplayPrice,
                analyticsKey: "starter"
            ) {
                router.pushPurchase(tab: .packs)
            }
        }

        // DENETLENDİ 2026-08-22 — burada `"—"` fiyatlı kart ÇIKAMAZ, ama
        // gerekçe YEREL DEĞİL: `bestGoldPack` yalnız paketlerin HEPSİ
        // `goldRate` ile fiyatlanabildiğinde dolu döner, `goldRate` da ürünü
        // `iapManager.products` içinde bulmayı şart koşar. Yani buraya
        // gelindiğinde `getLocalizedPrice` placeholder'a DÜŞEMEZ.
        // ⚠ `bestGoldPack`in bu ön koşulu gevşerse kart sessizce "—" basmaya
        // başlar; kanıt oradadır, burada değil. (Bu kart satın ALMAZ,
        // `router.pushPurchase` yapar — o yüzden `cta_fiyat_bosluk_guard`ın
        // satın-alma tanımının dışındadır.)
        if let best = bestGoldPack {
            offerCard(
                icon: "dollarsign.circle.fill",
                accent: Color.brandGold,
                title: AppLocale.t("caravan.static.goldBest.title"),
                line: AppLocale.t("caravan.static.goldBest.line", formattedQuantity(best.amount, dil: AppLocale.paraDili)),
                price: caravanTopupsVM.getLocalizedPrice(for: best),
                analyticsKey: "gold_best_rate"
            ) {
                router.pushPurchase(tab: .gold)
            }
        }
    }

    private func offerCard(
        icon: String,
        accent: Color,
        title: String,
        line: String,
        price: String,
        analyticsKey: String,
        anchorLine: String? = nil,
        // Server GERÇEK kişisel pencere gönderdiyse dolu (evergreen'de nil) —
        // dolu ise fiyat chip'inin altına canlı kalan-süre leaf'i çizilir.
        endsAt: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            hapticFeedback()
            SFXManager.shared.playEnhanced(ActionSound.select)
            AnalyticsManager.shared.track(
                "offers_rail_tap",
                props: ["offer": analyticsKey]
            )
            action()
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: icon)
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .foregroundStyle(accent)
                        .rdlYazi(.bolum)
                    Text(line)
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .lineLimit(1)
                    // Anchor-pricing değer satırı (server'dan gerçek à-la-carte
                    // içerik değeri; Omnibus-uyumlu, istemci sahte değer üretmez).
                    if let anchorLine {
                        Text(anchorLine)
                            .foregroundStyle(accent.opacity(0.6))
                            .rdlYazi(.satir)
                            .lineLimit(1)
                    }
                }

                // Fiyat chip + (yalnız server GERÇEK kişisel pencere gönderdiyse)
                // altında ince amber "HH:MM:SS LEFT" leaf'i. Evergreen teklifte
                // endsAt yok → sayaç HİÇ çizilmez (sıfır sahte kıtlık). 1Hz yalnız
                // bu tek satırda yaşar; kart gövdesi statik (P7 dersi korunur).
                VStack(alignment: .trailing, spacing: normalizeHeight(2)) {
                    BrandChip(price, accent: accent, size: .regular)
                    if let endsAt {
                        RailOfferCountdownLabel(offersVM: offersVM, endsAt: endsAt) {
                            // Pencere dolunca teklifi raydan gizle (available:false
                            // disiplini). Server cards'ta analyticsKey == offer.code.
                            withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                                offersVM.expire(code: analyticsKey)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.deepNavy.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(accent.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // İçerik satırı + geri sayım helper'ları FounderOfferViewModel'e taşındı
    // (Caravan rail + Founder Peak Card ortak kullanır).

    private var comingSoonPlaceholder: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(40), weight: .semibold))
                .foregroundStyle(Color.brandCyan.opacity(0.7))

            Text("Sealed.")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .tracking(1.5)

            Text(AppLocale.t("caravan.sealed.body"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, normalizeWidth(32))
            // Resmi mağazanın anlatısı ⓘ'de (Server `ch.terminal.caravan`, h.50).
            SKBilgiDugmesi(kimlik: "ch.terminal.caravan")
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(32))
        .padding(.top, normalizeHeight(12))
    }

    // P1X satılmaz — yalnız gameplay ile kazanılır. Satın alma CTA'sı yok.
    private var p1xEarnedOnlyPlaceholder: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "bolt.circle")
                .font(.system(size: normalize(40), weight: .semibold))
                .foregroundStyle(Color.brandCyan.opacity(0.7))

            Text(AppLocale.t("caravan.p1x.earnedTitle"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .tracking(1.5)

            Text(AppLocale.t("caravan.p1x.earnedBody"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
            SKBilgiDugmesi(kimlik: "ch.terminal.caravan")
                .padding(.horizontal, normalizeWidth(32))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(32))
        .padding(.top, normalizeHeight(12))
    }

    // MARK: - Gold CTA (PurchaseScreen → Gold tab'a yönlendirir)

    private var goldCTA: some View {
        Button {
            hapticFeedback()
            router.pushPurchase(tab: .gold)
        } label: {
            VStack(spacing: normalizeHeight(12)) {
                Image(systemName: "bag.fill")
                    .font(.system(size: normalize(32), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.kervanAltini, Color.brandAmber],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Gold")
                    .font(.inter(normalize(20), weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(1.5)

                Text(AppLocale.t("caravan.gold.blurb"))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, normalizeWidth(24))

                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("caravan.openGold"))
                        .font(.inter(normalize(13), weight: .bold))
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                }
                .foregroundStyle(Color.brandAmber)
                .padding(.top, normalizeHeight(4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.kervanAltini.opacity(0.4),
                                        Color.brandAmber.opacity(0.3),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Premium ACTIVE — "ele geçirme" deneyimi
    //
    // 2026-05-04 — User talebi: "premium aktifken muhteşem görsel deneyim,
    // Terminal'i ele geçirmeli". Multi-tier (Basic / Premium / Pro / Ultimate)
    // aktif subscription için zengin readout: tier-specific renk, crown icon
    // + radial glow, expiry countdown, auto-renew status, manage CTA.
    // Performans: hiç repeatForever animation YOK — static gradient + glow
    // (HoloFrame docstring uyarısı uyarınca AttributeGraph cycle riski sıfır).
    private var premiumActiveCard: some View {
        let sub = subscriptionVM.subscription
        let tierLevel = sub?.tierLevel ?? 0
        let tierName = sub?.tierName ?? "Premium"
        let isAutoRenew = sub?.isAutoRenewing ?? false
        let isGrant = sub?.isEarlyAdopterGrant ?? false

        // Tier renkleri — backend tierLevel'a göre cosmic accent.
        let (primary, secondary): (Color, Color) = {
            switch tierLevel {
            case 4:  return (Color.brandAmber, Color.brandAmberBright)   // Ultimate — gold/amber
            case 3:  return (Color.brandPurple, Color.tierProParlak)   // Pro — purple
            case 2:  return (Color.brandCyan, Color.brandBlue)   // Premium — teal/blue
            default: return (Color.brandMuted, Color.tierGumus)   // Basic / fallback — silver
            }
        }()

        return Button {
            hapticFeedback()
            router.pushSubscriptionStatus()
        } label: {
            VStack(spacing: normalizeHeight(12)) {
                // Hero glyph — büyük crown + concentric ring + radial glow
                ZStack {
                    Circle()
                        .stroke(primary.opacity(0.45), lineWidth: 1)
                        .frame(width: normalize(96), height: normalize(96))

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [primary.opacity(0.35), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(48)
                            )
                        )
                        .frame(width: normalize(80), height: normalize(80))

                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(40), weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [secondary, primary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: primary.opacity(0.6), radius: 10)
                }
                .frame(height: normalize(100))

                // HUD wordmark
                Text(AppLocale.t("caravan.premium.active"))
                    .foregroundStyle(primary)
                    .rdlYazi(.bolum)

                // Tier name — büyük HUD title
                Text(tierName.buyukHarf(.kod))
                    .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [secondary, primary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .tracking(2)

                // Status row: expiry / auto-renew / grant
                HStack(spacing: normalizeWidth(8)) {
                    if let expiryDate = sub?.expiryDate {
                        statusChip(
                            icon: "calendar",
                            text: formattedExpiry(expiryDate,
                                                  isAutoRenewing: sub?.isAutoRenewing ?? false),
                            tint: primary
                        )
                    }
                    if isGrant {
                        statusChip(
                            icon: "gift.fill",
                            text: AppLocale.t("caravan.chip.earlyAdopter"),
                            tint: secondary
                        )
                    } else {
                        statusChip(
                            icon: isAutoRenew ? "arrow.triangle.2.circlepath" : "exclamationmark.circle",
                            text: isAutoRenew ? AppLocale.t("caravan.chip.autoRenewOn") : AppLocale.t("caravan.chip.autoRenewOff"),
                            tint: isAutoRenew ? primary : Color.brandAmber
                        )
                    }
                }
                .padding(.top, normalizeHeight(2))

                // Manage CTA
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: normalize(11), weight: .bold))
                    Text(AppLocale.t("caravan.premium.manage"))
                        .rdlYazi(.bolum)
                    Image(systemName: "arrow.right")
                        .font(.system(size: normalize(10), weight: .bold))
                }
                .foregroundStyle(Color.inkOnAccent)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [secondary, primary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: primary.opacity(0.4), radius: 8)
                .padding(.top, normalizeHeight(6))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                ZStack {
                    // Deep gradient bg — tier'a özel cosmic readout
                    LinearGradient(
                        colors: [
                            primary.opacity(0.18),
                            Color.inkOnAccent.opacity(0.85),
                            primary.opacity(0.10),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Radial accent glow
                    RadialGradient(
                        colors: [primary.opacity(0.20), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(180)
                    )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(16))
                    .strokeBorder(
                        LinearGradient(
                            colors: [primary.opacity(0.6), secondary.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: primary.opacity(0.25), radius: 18, y: 4)
        }
        .buttonStyle(PrimaryCTAStyle())
    }

    /// Premium-active status chip — ikon + label, tier-tinted capsule.
    /// Dalga 6 — BrandChip tek reçetesine geçirildi (ikon+metin varyantı
    /// ViewBuilder üzerinden; görsel çıktı birebir aynı).
    private func statusChip(icon: String, text: String, tint: Color) -> some View {
        BrandChip(accent: tint, size: .regular) {
            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: icon)
                    .font(.system(size: normalize(9), weight: .bold))
                Text(text)
                    .rdlYazi(.bolum)
            }
            .foregroundStyle(tint)
        }
    }

    /// "expiry → '3 days left' / '21 Mart' okuma.
    /// 🔴 İKİZ EKRAN KUSURU KAPANDI (2026-08-25 · GEREK-0245).
    ///
    /// `SubscriptionStatus` bu kusuru çoktan düzeltmişti — orada etiket DURUMU
    /// okuyor (`isAutoRenewing ? "Renews" : "Expires"`) ve gerekçesi yazılı:
    /// *"ödemiş abone 'aboneliğim bitiyor' sanıp ya iptal eder ya ikinci kez
    /// satın alır."* Ama BU YÜZEY aynı tarihi basıyor ve durumu HİÇ SORMUYORDU:
    /// otomatik yenilenen bir abonelikte kart **"Expires today" / "Bugün
    /// doluyor"** yazıyordu.
    ///
    /// ⚠ Bu tam olarak [[feedback_ikiz_ekran]]ın tanımı: *tek yerde kapatılan
    /// kusur İKİZİNDE yaşar.* Ve ikizi bulan şey bir denetim değil, kuralın
    /// kendi ikinci yarısıydı — GEREK-0245 birebir *"iki yüzey tek formülü
    /// kullanmalı"* diyor.
    ///
    /// ⚠ SAYI DEĞİŞMEDİ: aynı tarih, aynı gün sayısı, aynı biçim. Değişen
    /// yalnız ADIN doğru olması.
    private func formattedExpiry(_ date: Date, isAutoRenewing: Bool) -> String {
        let interval = date.timeIntervalSinceNow
        let days = Int(interval / 86400)
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"

        // ⚠ YENİLENEN ABONELİKTE GÜN SAYACI YOK — ve bu bir sadeleştirme değil,
        // ANLAMIN kendisi: "3 gün kaldı" bir ACİLİYET cümlesidir ve yenilenen
        // bir abonelikte aciliyet YOKTUR. Oyuncunun bilmesi gereken tek şey
        // TARİHTİR. (Yan kazanç: C19 çoğul-kaçak cırcırı artmıyor — yeni bir
        // elle-dallanmış `.day`/`.days` çifti doğmuyor.)
        if isAutoRenewing {
            return days <= 0
                ? AppLocale.t("caravan.renews.today")
                : AppLocale.t("caravan.renews.until", formatter.string(from: date))
        }

        // BİTEN abonelikte gün sayacı KALIR: orada aciliyet gerçektir.
        if days <= 0 {
            return AppLocale.t("caravan.expiry.today")
        } else if days <= 30 {
            // ÇOĞUL KURALI KODDA DEĞİL VERİDE (PK-dil-22): eski hâl
            // `days == 1 ? …day : …days` idi — İngilizcenin grameri karar
            // katmanına gömülüydü. `.stringsdict` CLDR'yi sorar.
            return AppLocale.plural("caravan.expiry", days)
        } else {
            return AppLocale.t("caravan.expiry.until", formatter.string(from: date))
        }
    }

    // MARK: - Premium CTA

    private var premiumCTA: some View {
        Button {
            hapticFeedback()
            router.pushPurchase()
        } label: {
            VStack(spacing: normalizeHeight(12)) {
                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: normalize(32), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.brandCyan, Color.brandBlue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Premium")
                    .font(.inter(normalize(20), weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(1.5)

                // Tekilleştirme (inceleme #1) + zahmetsizlik-dili temizliği:
                // "Speed up your progress" konumlamayla çelişiyordu. Tek
                // varyant: yol azığı metaforu; CTA zaten "plans"e götürüyor.
                Text(AppLocale.t("caravan.premium.body"))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, normalizeWidth(24))

                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("caravan.openPlans"))
                        .font(.inter(normalize(13), weight: .bold))
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                }
                .foregroundStyle(Color.brandCyan)
                .padding(.top, normalizeHeight(4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.brandCyan.opacity(0.4),
                                        Color.brandBlue.opacity(0.3),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Doctrine Offers Eyebrow (Ryu — offers-rail kimlik sesi)
//
// OFFERS rayının başlığı kuşanılan kimliğin diliyle konuşur: doktrinin unvanı +
// o doktrine özgü aidiyet cümlesi ("the storm remembers those who stayed"). Bir
// TANINMA/aidiyet dokunuşu — GÜÇ/DEĞER/İNDİRİM/FİYAT/ORAN/acele İDDİASI DEĞİL.
//
// Coherence (2026-07-24): combat sicili (all-time combo zirvesi + Omegatsu nöbet
// günü + birikim diff'i) AYNI TerminalCaravanView ekranındaki header ledger'da
// (CaravanLedgerLine) zaten var. Eyebrow bu iki sayıyı TEKRAR ETMEZ — yoksa çift
// ledger + iki ayrı snapshot key'inden çelişen "+N since last" olurdu. İş bölümü:
// header = combat rekoru, eyebrow = kimlik sesi. Kimlik yoksa yalnız nötr "OFFERS"
// (sıfır regresyon). Leaf izolasyon: gövde yalnız @AppStorage'a bağlı, statik —
// animasyon yok. accent = worn.accent (doktrin hex), brandGold DEĞİL.
private struct DoctrineOffersEyebrow: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    // GERÇEK-VERİ kaynakları — hepsi SALT-OKUNUR (LFA-freeze korunur):
    @AppStorage("lfaPeakCombo") private var peakCombo: Int = 0
    @AppStorage("lfaLastChainStreak") private var chainStreak: Int = 0

    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    // Ledger satırı onAppear/onChange'de GERÇEK veriden BİR KEZ türetilir ve
    // @State'e sabitlenir; ack yazımı body'yi mid-render değiştirip flash
    // yapamaz (leaf-safe, RDL animation-lifecycle uyumlu).
    @State private var ledgerLine: String?

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(AppLocale.t("etiket.offers"))
                .foregroundStyle(Color.rdlSoluk)
                .rdlYazi(.satir)

            if let worn, let ledgerLine {
                // Unvan (accent) + GERÇEK-VERİ tanınma satırı (muted accent) —
                // tek satır. Fiyat/oran/pencere iddiası İÇERMEZ.
                (Text(worn.title).foregroundColor(worn.accent)
                    + Text("  ·  \(ledgerLine)").foregroundColor(worn.accent.opacity(0.5)))
                    .rdlYazi(.satir)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .onAppear { buildLedger() }
        // Oyuncu LFA'da rekoru kırıp Terminal'e dönerse (mount survive etse
        // bile) defter tazelensin — @AppStorage gözlemli, tek güncelleme.
        .onChange(of: peakCombo) { _, _ in buildLedger() }
    }

    /// Ledger satırını GERÇEK persist veriden türet + birikim ack'ini yaz.
    private func buildLedger() {
        guard let worn else { ledgerLine = nil; return }
        // Coherence — combat sicili (peak/nöbet) header ledger'ının işi; eyebrow
        // yalnız doktrin sesini taşır (aynı ekranda tekrar/çelişen diff olmasın).
        ledgerLine = Self.recognition(worn, peak: peakCombo, watch: chainStreak, isNewHigh: false)
    }

    /// Doktrine özgü TANINMA satırı — oyuncunun KENDİ persist rekorundan türer
    /// (combo zirvesi + nöbet günü). Güç/değer/fiyat iddiası YOK. Veri yoksa
    /// mevcut statik doktrin sesine düşer (sıfır regresyon).
    private static func recognition(_ set: IdentitySet, peak: Int, watch: Int, isNewHigh: Bool) -> String {
        // Coherence (2026-07-24): combat sicili (peak combo + nöbet günü) aynı
        // TerminalCaravanView ekranındaki header CaravanLedgerLine'da ZATEN var →
        // offers eyebrow AYNI iki sayıyı tekrar etmez (çift ledger + çelişen +N
        // diff'i olurdu). Eyebrow saf DOKTRİN sesini taşır; combat rekoru header'ın
        // işi. peak/watch salt-okuma kaynağı kaldı ama artık satıra girmiyor.
        return voice(set)
    }

    /// Doktrine özgü statik aidiyet sesi — GERÇEK rekor henüz yokken (fallback).
    /// Kanon unvanla (STILL HAND / STORMBORN / UNBROKEN) uyumlu.
    /// DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ (2026-08-16): bu üç satır USTANIN SESİ
    /// sınıfıdır, betimleyici chrome değil. `IdentitySet.doctrineLine` F3.1'de
    /// açıkça [K] ve K4 kararı dōjō koçu için aynı hükmü verdi. Bir denetim
    /// bunları "çevrilmemiş" diye raporlarsa: REDDEDİLİR.
    private static func voice(_ set: IdentitySet) -> String {
        switch set {
        case .bushido: return "the path offers what the still hand has earned"
        case .tempest: return "the storm remembers those who stayed"
        case .tetsu:   return "the forge greets its own"
        }
    }
}
