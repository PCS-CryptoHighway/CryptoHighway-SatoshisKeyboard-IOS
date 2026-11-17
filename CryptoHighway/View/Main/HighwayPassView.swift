//
//  HighwayPassView.swift
//  CryptoHighway
//
//  FAZ-3 — Highway Pass "otoban" ekranı. Yatay iki şerit (FREE altta, PREMIUM
//  üstte); her tier bir gişe (toll booth), her 5. tier büyük kavşak
//  (interchange), sezon sonu finish-line. Kilitli node'lar .dimmed()/.ghost();
//  claim-edilebilirler accent glow. Node tap → claim → merkezi kutlama
//  (AchievementCelebrationHost) + BalanceDeltaWatcher +N GOLD toast'ı.
//  Premium satın alımı retro-unlock kaskadını açar (claim-all).
//
//  Server-authoritative: tüm durum /season/home'dan; istemci sahte
//  ilerleme/değer üretmez. available:false → ekran boş (çift karanlık).
//

import SwiftUI

struct HighwayPassView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    // ADIM-6 [58] — CTA fiyat söylesin diye (kök enjeksiyon: AppCoordinator:420).
    @EnvironmentObject var iapManager: IAPManager
    @EnvironmentObject var userVM: UserViewModel
    @ObservedObject private var vm = HighwayPassViewModel.shared
    // EARN HXP kartındaki Arena satırı için — FIGHTARENA_ENABLED karanlıkken
    // satır GİZLİ (var olmayan kazanım yolu reklam edilmez; GamesHubView deseni).
    @ObservedObject private var arenaVM = FightArenaViewModel.shared
    // 🔴 PREMIUM SKU'SUNU BU EKRAN KENDİ SORAR (2026-08-22).
    // Bu ekran `iapManager.products` içinde `com.cryptohighway.pack.hpremium…`
    // ARIYOR ama onu YÜKLEYEN kimse yoktu: `loadProducts` bu dosyada 0 kez
    // geçiyordu ve `allPurchaseProductIDs` (PurchaseScreen) yalnız abonelikler
    // + starter pack'i taşıyor — hpremium ailesi orada YOK. Tek yükleyen
    // `PackCatalogViewModel`di ve onun tek tüketicisi Purchase→Packs sekmesiydi.
    // Sonuç: o sekmeye HİÇ girmemiş bir oyuncu Highway Pass'e geldiğinde iki
    // CTA da `premiumPurchasable == false` görüyor, `offer.fault.storeNotReady`
    // toast'ı yiyor ve yol BİTİYOR — kataloğun tek SEZONLUK gelir ürünü, ait
    // olduğu ekrandan yapısal olarak satılamıyordu.
    // `loadProducts` MERGE'li (IAPManager kendi yorumunda yazılı) — abonelik/
    // topup setlerini klobber etmez. `fetchIfStale` 60 sn'de bir sorar.
    @StateObject private var packCatalogVM = PackCatalogViewModel()

    /// `.linkRequired` (KARAR 53 d): kazanıldı, sunucu bu hesaptan toplamayı
    /// REDDEDECEK → "Topla" çizilmez; düğüm bağlama yolunu açar.
    private enum NodeState { case claimable, claimed, premiumLocked, locked, linkRequired }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            if let home = vm.home, home.available,
               let season = home.season, season.maxTier > 0, let progress = home.progress, let tiers = home.tiers {
                content(season: season, progress: progress, tiers: tiers)
            } else if vm.isLoading {
                ProgressView().tint(Color.brandGold)
            } else {
                unavailableState
            }
        }
        .pageTitle(AppLocale.t("page.highwayPass"))
        .onAppear {
            vm.fetchIfStale()
            arenaVM.fetchIfStale() // yalnız okuma — Arena satırı görünürlüğü
            // Premium CTA'nın fiyat basabilmesi için hpremium SKU'su BURADA
            // yüklenir; başka bir ekrana uğramış olmak şart değildir.
            packCatalogVM.fetchIfStale()
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(season: SeasonInfoDTO, progress: SeasonProgressDTO, tiers: [SeasonTierDTO]) -> some View {
        // KARAR 53 (d): "Claim All" yalnız sunucunun KABUL EDECEĞİ bir düğüm
        // varken çizilir; kapısı kapalı (`linkRequired`) düğüm sayılmaz.
        let hasClaimable = tiers.contains { $0.toplanabilir }
        // Sezon GERÇEKTEN kapanıyor mu (server endsAt ≤48h & >0)? Kapanış anı =
        // dürüst aciliyet: claim edilmemiş tier'lar reset'te kilitlenir, premium
        // lane kapanır. Aksan kuşanılan doktrin; yoksa amber (brandGold DEĞİL).
        let finalWindow = isFinalWindow(season.endsAt)
        let closingAccent = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.brandAmber
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(16)) {
                header(season: season, progress: progress, finalWindow: finalWindow, closingAccent: closingAccent)

                // GEREK-1076 — ÖNCE UYARI, SONRA SATIŞ. Şerit CTA'dan ÖNCE
                // gelir: ödülü toplayamayacak bir hesaba önce pass satmak,
                // kusuru büyütmek olurdu.
                guestRewardNotice

                // CTA yalnız SATILABİLİRSE çizilir (bkz. SeasonInfoDTO
                // `premiumPurchasable`). `hasPremium` şeridin VARLIĞINI
                // söyler — kilitli tier'lar onunla çizilmeye devam eder.
                if season.premiumPurchasable == true && !progress.premium {
                    premiumCTA(finalWindow: finalWindow, accent: closingAccent)
                }

                if hasClaimable {
                    claimAllButton
                }

                // 2026-08-11 — GEÇMİŞ SEZONDA SENİ BEKLEYEN VAR.
                // Backend `pendingArchives` yalnız GERÇEKTEN toplanacak ödülü
                // olan arşiv sezonlarını gönderir (boş giriş ölü buton olurdu).
                // Bu şerit olmadan, Sezon 2 başladığı an Sezon 1'in kazanılmış
                // ama alınmamış ödülleri ekrandan kayboluyordu — claim çalışsa
                // bile oyuncunun onları göreceği bir yol kalmıyordu.
                pendingArchivesStrip

                otoban(season: season, progress: progress, tiers: tiers)

                // Görsel tur 2026-08 — track'in altı bomboştu ("yarım yüklenmiş").
                // İki dürüst bölüm: HXP'nin GERÇEK kaynakları (backend XP_CONFIG
                // birebir) + sıradaki kilometre taşı (server tier verisinden türev).
                earnHxpCard
                nextMilestone(season: season, progress: progress, tiers: tiers)
                seasonEndsRow(season.endsAt)
            }
            .padding(.top, normalizeHeight(8))
            .padding(.bottom, normalizeHeight(48))
        }
    }

    // MARK: - Header (starfield + title + countdown + XP bar)

    @ViewBuilder
    private func header(season: SeasonInfoDTO, progress: SeasonProgressDTO, finalWindow: Bool, closingAccent: Color) -> some View {
        ZStack(alignment: .center) {
            StarfieldBackdrop(starCount: 46, height: normalizeHeight(176), accent: Color.brandGold)

            VStack(spacing: normalizeHeight(6)) {
                HStack(spacing: 6) {
                    Image(systemName: "flag.checkered")
                        .font(.system(size: normalize(12), weight: .bold))
                        .foregroundStyle(Color.rdlAltinMetin)
                    Text(AppLocale.t("pass.title"))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .rdlYazi(.bolum)
                }

                Text(seasonDisplayTitle(season.title))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)

                // MONEY IN — Ryu: pass yolculuğu KUŞANILAN doktrinin YOLU/seferi, ama
                // artık STATİK felsefe değil — GERÇEK tırmanış hafızası. RoadLedgerLine
                // kalıcı sinyalleri birleştirir: kuşanılan doktrin adı + bu sezonun tier'ı
                // + TÜM sezonlar boyu en yüksek tier (high-water mark) + "sen yokken"
                // tırmandığın tier farkı. Veri yoksa (cold start) doktrin baseline'a düşer;
                // doktrin yoksa satır hiç çizilmez. Aksan worn (brandGold DEĞİL, earned-only).
                if let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
                    RoadLedgerLine(tier: progress.tier, seasonCode: season.code, worn: worn)
                }

                if finalWindow {
                    // Sezon GERÇEKTEN kapanıyor — nötr gri sayaç yerine 1Hz canlı
                    // aciliyet leaf'i + GERÇEK kayıp çerçevesi (server endsAt'ten).
                    SeasonClosingLabel(endsAt: season.endsAt, accent: closingAccent)
                } else {
                    // >48h — mevcut nötr gri metin AYNEN (sıfır regresyon).
                    Text(remainingText(season.endsAt))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.bolum)
                        .accessibilityLabel(remainingText(season.endsAt, bicim: { TimeWindow.sesli($0, duragan: true) }))   // X347
                }

                xpBar(season: season, progress: progress)
                    .padding(.horizontal, normalizeWidth(24))
                    .padding(.top, normalizeHeight(4))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    @ViewBuilder
    private func xpBar(season: SeasonInfoDTO, progress: SeasonProgressDTO) -> some View {
        let atMax = progress.tier >= season.maxTier || progress.xpForNextTier <= 0
        let fraction = atMax ? 1.0 : min(1.0, Double(progress.xpIntoTier) / Double(max(1, progress.xpForNextTier)))
        VStack(spacing: normalizeHeight(4)) {
            HStack {
                // ZERO LAW (Doktrin 2. Kural) — sezona yeni giren oyuncu
                // "TIER 0" + "0 / 500 HXP" görüyordu. Sayaç kımıldamadıysa
                // rakam değil ileri bakan dil; hedef HXP korunur.
                // KARAR 123 S1 (Blok 427): literal TR'de de «TIER» çiziyordu; EN bayt aynı («TIER %d»), TR «KADEME %d».
                Text(progress.tier > 0
                     ? String(format: AppLocale.t("highway.milestone.tier", value: "TIER %d"), progress.tier)
                     : AppLocale.t("pass.tier.approaching"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.rdlAltinMetin)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer()
                // Görsel tur 2026-08 — sayaç LocalizedStringKey interpolasyonuna
                // düşüp cihaz yereliyle "1.000" basıyordu; yüzey EN-kanonik →
                // EN gruplamalı sabit String ("390 / 1,000 HXP").
                Text(verbatim: atMax
                     ? "MAX"
                     : "\(progress.xpIntoTier > 0 ? hxpNumber(progress.xpIntoTier) : ZeroLaw.notYet) / \(hxpNumber(progress.xpForNextTier)) HXP")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            HeroXPBar(fraction: fraction)
        }
    }

    // MARK: - Premium CTA + Claim All

    private func premiumCTA(finalWindow: Bool, accent: Color) -> some View {
        VStack(spacing: normalizeHeight(6)) {
            // ADIM-6 [58] — hedefsiz CTA fiyat kazandı: ürün yüklüyse fiyat
            // başlıkta (sezon pass SKU'su hpremium ailesi); yüklü değilse
            // fiyatsız başlık (uydurma fiyat yasağı).
            GradientButton(
                title: {
                    let price = iapManager.products
                        .first { $0.id.hasPrefix("com.cryptohighway.pack.hpremium") }?
                        .displayPrice
                    return price.map { AppLocale.t("pass.unlockPremium.priced", $0) }
                        ?? AppLocale.t("pass.unlockPremium")
                }(),
                gradientColors: [Color.tierPremium, Color.brandBlue]
            ) {
                hapticFeedback()
                // W8 (Y12) — node fix'iyle aynı kapı: SKU yüklü değilse mağazaya
                // itmek yerine sebep söylenir.
                let premiumPurchasable = iapManager.products
                    .contains { $0.id.hasPrefix("com.cryptohighway.pack.hpremium") }
                if premiumPurchasable {
                    SFXManager.shared.playEnhanced(ActionSound.select)
                    router.pushPurchase(tab: .packs)
                } else {
                    HapticManager.fire(.warning)
                    NotificationCenter.default.post(name: .showInAppToast, object: nil, userInfo: [
                        "title": AppLocale.t("pass.unlockPremium"),
                        "message": AppLocale.t("offer.fault.storeNotReady"),
                        "icon": "cart.badge.questionmark",
                        "color": "8AA0AA",
                    ])
                }
            }
            // Kapanış penceresinde copy dürüst aciliyete döner: premium satın alım
            // retro-unlock kaskadını açar → kazanılmış premium tier'ları reset
            // KİLİTLEMEDEN önce claim edebilirsin. Dışında mevcut nötr copy korunur.
            // ⚠ 2026-08-16 — "Season 1" SABİT YAZILMIŞTI. Bu satır yalnız
            // KAPANIŞ penceresinde görünür; Sezon 2 kapanırken de "Season 1"
            // diyecekti = para yüzeyinde canlı yalan (yasa-1 GERÇEK). Sayı
            // kaldırıldı — cümlenin ona ihtiyacı yok ve bir daha bayatlayamaz.
            Text(finalWindow
                 ? AppLocale.t("pass.buy.closing")
                 : AppLocale.t("pass.buy.neutral"))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(finalWindow ? accent : Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
        }
        // 🔴 ÖDEYEN%'in PAYDASI (2026-08-22) — EKRANA DEĞİL, CTA'YA BAĞLI.
        //
        // Bu ekran bugüne dek ölçüde HİÇ yoktu: sezonun tek gelir ürünü
        // görülüyor, tıklanıyor, satılıyordu ama "kaç kişi bu teklifi gördü"
        // sorusunun cevabı hiçbir tabloda doğmuyordu.
        //
        // Bağlantı yeri kasıtlı: `content(...)` bu bloğu YALNIZ
        // `premiumPurchasable == true && !progress.premium` iken çizer. Ekranın
        // `.onAppear`ına koysaydık premium'u ZATEN olan oyuncu ve pass'in
        // satılmadığı sezon da paydaya girer, ÖDEYEN% olduğundan DÜŞÜK
        // görünürdü — "gelir yok" teşhisi ölçüm hatasından doğardı.
        //
        // Sayım sunum başına TEK (bkz. `PaywallViewOnce`): CTA gövde yeniden
        // çizildiğinde tekrar sayılmaz, ekrandan çıkıp yeniden girildiğinde
        // ikinci görünürlük gerçekten sayılır.
        .paywallView(.highwayPass)
    }

    private var claimAllButton: some View {
        GradientButton(
            title: vm.claimingKey == "ALL" ? AppLocale.t("etiket.claiming") : AppLocale.t("etiket.claimAll"),
            gradientColors: [Color.brandGold, Color.brandAmber],
            murekkep: .inkOnGold
        ) {
            guard vm.claimingKey == nil else { return }
            hapticFeedback()
            vm.claimAll { _ in userVM.refreshAfterAction() }
        }
    }

    // MARK: - Pending Archives (geçmiş sezonda bekleyen ödül)

    /// Sıfır-iz sözleşmesi: liste yoksa/boşsa HİÇ render edilmez — dark-launch
    /// deseni (`PulseCollectStrip` emsali). Sahte aciliyet yok, geri sayım yok;
    /// yalnız GERÇEK sayı. Aksan brandGold DEĞİL: altın yalnız kazanılmışın
    /// dili ve burada henüz alınmamış bir şeyden söz ediliyor.
    /// GEREK-1076 — MİSAFİRE **ÖNCEDEN** SÖYLENİR (2026-08-23).
    ///
    /// Kural iki yarımdı ve yalnız biri kapalıydı: sunucu `claimReward`ı
    /// 403 `ACCOUNT_LINK_REQUIRED` ile zaten kapatıyordu, ama bunu ancak
    /// oyuncu **butona bastığında** söylüyordu. Ölçülen hâl: misafir şeridi
    /// görüyor, HXP kazanıyor, kademe ilerliyor — ve duvara en sonda
    /// çarpıyordu. *Emek harcandıktan SONRA söylemek, hiç söylememenin
    /// pahalı biçimidir; kaybedilen ödül değil, o ödüle harcanan ZAMANDIR.*
    ///
    /// ⚠ METİN YALAN SÖYLEMİYOR, KODA KARŞI ÖLÇÜLDÜ: `tickSeasonXp`te
    /// misafir kapısı **yok** — HXP gerçekten birikiyor. Yani *"tırmanış
    /// sayılıyor"* bir teselli cümlesi değil, [KANIT] etiketli bir olgudur.
    /// Kilidi sadece ÖDÜL taşıyor.
    ///
    /// Karar sunucunun: `rewardEligible` yalnız açık `false` iken çizer.
    /// `nil` (eski sunucu) → çizilmez; *bilinmeyeni kısıt saymak, bilmeyen
    /// oyuncuyu cezalandırırdı.*
    @ViewBuilder
    private var guestRewardNotice: some View {
        if vm.home?.rewardEligible == false {
            Button {
                hapticFeedback()
                // Köprü zaten var; huni sayımı TEK noktada (MainTabView'ın
                // `.presentAccountLink` alıcısı) — burada saymıyoruz, yoksa
                // paydayı şişirirdik.
                NotificationCenter.default.post(name: .presentAccountLink, object: "season")
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "person.crop.circle.badge.exclamationmark")
                        .font(.system(size: normalize(14), weight: .semibold))
                        .foregroundStyle(Color.brandAmber)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizedStringKey("season.guest.notice.title"))
                            .foregroundStyle(Color.brandAmber.opacity(0.9))
                            .rdlYazi(.bolum)
                        // KARAR 53 (e): ödül duvarının TEK metni (misafir + e-posta;
                        // Server i18n aynası `sk.terminal.hata.hesapBagla`).
                        Text(LocalizedStringKey("sk.terminal.hata.hesapBagla"))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.rdlMetin.opacity(0.85))
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                    }

                    Spacer(minLength: 0)

                    Text(LocalizedStringKey("season.guest.notice.cta"))
                        .foregroundStyle(Color.brandAmber)
                        .rdlYazi(.eylem)
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(Color.brandAmber.opacity(0.7))
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(Color.brandAmber.opacity(0.07))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                                .stroke(Color.brandAmber.opacity(0.28), lineWidth: 1)
                        )
                )
                .padding(.horizontal, normalizeWidth(16))
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var pendingArchivesStrip: some View {
        let archives = vm.home?.pendingArchives ?? []
        if !archives.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(LocalizedStringKey("highway.archive.title"))
                    .foregroundStyle(Color.brandAmber.opacity(0.9))
                    .rdlYazi(.bolum)

                ForEach(archives) { a in
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: "archivebox.fill")
                            .font(.system(size: normalize(13), weight: .semibold))
                            .foregroundStyle(Color.brandAmber)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(a.title)
                                .font(.inter(normalize(12), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                            // Çoğul: `.stringsdict` altyapısı henüz yok
                            // (plan S-08) → tekil/çoğul iki AYRI anahtar.
                            // Elle dize birleştirme YAPILMAZ.
                            // Tekil: LocalizedStringKey (ortam-duyarlı).
                            // Çoğul: sayı biçimlendirmesi gerektiği için
                            // `String(format:)` şart — o dal `Bundle.main`
                            // önbelleğine tabidir (F3.3), yeniden açılana
                            // kadar eski dilde kalabilir. Kabul edilen borç:
                            // alternatifi elle dize birleştirmektir, o daha kötü.
                            a.claimableCount == 1
                                ? Text(LocalizedStringKey("highway.archive.waiting.one"))
                                : Text(String(format: AppLocale.t("highway.archive.waiting.n", value: "%d rewards still waiting"),
                                              a.claimableCount))
                                .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }
                        Spacer()
                        // Şerit kapanmaz sözleşmesinin görünür hâli.
                        Text(LocalizedStringKey("highway.archive.open"))
                            .foregroundStyle(Color.brandAmber)
                            .rdlYazi(.eylem)
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.brandAmber.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .strokeBorder(Color.brandAmber.opacity(0.22), lineWidth: 1)
                            )
                    )
                }

                Text(LocalizedStringKey("highway.archive.footnote"))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil.opacity(0.75))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - Otoban (horizontal two-lane node rail)

    @ViewBuilder
    private func otoban(season: SeasonInfoDTO, progress: SeasonProgressDTO, tiers: [SeasonTierDTO]) -> some View {
        let byTier = Dictionary(grouping: tiers, by: { $0.tier })
        // Görsel tur 2026-08 — lane'lerin satır etiketi yoktu; ayrımı yalnız
        // kilit ikonları taşıyordu. Sol kenara sabit (scroll etmeyen) dikey
        // mono mini etiketler: PREMIUM üst şerit / FREE alt şerit.
        HStack(spacing: normalizeWidth(2)) {
            VStack(spacing: normalizeHeight(6)) {
                laneTag(AppLocale.t("pass.lane.premium"), accent: Color.tierPremium)
                Color.clear.frame(width: 1, height: normalize(24))
                laneTag(AppLocale.t("pass.lane.free"), accent: Color.brandGold)
            }
            .padding(.leading, normalizeWidth(4))

            // 🔴 AUTO-SCROLL (2026-08-24) — ölçüm: bu dosyada `ScrollViewReader`
            // ve `scrollTo` SIFIR isabetti. Sonuç: 50. tier'daki oyuncu ekranı
            // her açtığında otoban TIER 1'de duruyordu ve kendi konumuna elle
            // sürüklemek zorundaydı. Kazanılmış ilerleme, onu görmek için emek
            // isteyen bir yerde saklanıyordu.
            //
            // ⚠ KATMAN BÜTÇESİ (§4.10.D.1) — HighwayPass bir ODA'dır
            // (`pushHighwayPass` push rotası) ve ODA yasası: "giriş töreni EN
            // FAZLA BİR". Bu ekranda o bir tane ZATEN VAR: `HeroXPBar`in
            // fill + shimmer'ı. Bu yüzden konumlanma **ANİMASYONSUZ** yapılır —
            // `withAnimation` YOK. Animasyonsuz scroll bir HAREKET değil, bir
            // BAŞLANGIÇ KONUMUDUR; hareket bütçesine hiç girmez ve shimmer'la
            // yarışmaz.
            //
            // ⚠ Depoda `onAppear` + `scrollTo` deseni YOKTU (8 dosyanın hepsi
            // `onChange` tabanlı) — bu yeni bir desen, o yüzden iki güvence:
            //   1. Sütuna AÇIK `.id(t)` verilir (ForEach identity'sine güvenilmez).
            //   2. `ScrollViewReader` YALNIZ iç yatay ScrollView'ı sarar —
            //      dış dikey ScrollView'ı hedeflememesi için.
            ScrollViewReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: normalizeWidth(8)) {
                        ForEach(1...season.maxTier, id: \.self) { t in
                            let free = byTier[t]?.first { $0.track == "FREE" }
                            let premium = byTier[t]?.first { $0.track == "PREMIUM" }
                            VStack(spacing: normalizeHeight(6)) {
                                laneNode(premium, track: "PREMIUM", progress: progress, premiumOwned: progress.premium)
                                tollMarker(tier: t, currentTier: progress.tier, maxTier: season.maxTier)
                                laneNode(free, track: "FREE", progress: progress, premiumOwned: progress.premium)
                            }
                            .id(t)
                        }
                    }
                    .padding(.leading, normalizeWidth(6))
                    .padding(.trailing, normalizeWidth(16))
                }
                .onAppear {
                    // Tier 1'deki oyuncu zaten doğru yerde — gereksiz iş yok.
                    guard progress.tier > 1 else { return }
                    proxy.scrollTo(progress.tier, anchor: .center)
                }
                // Claim/tier-up sonrası `fetch(showLoading: false)` ağacı yeniden
                // KURMAZ (yalnız veriyi tazeler) ⇒ `onAppear` bir daha koşmaz.
                // Tier gerçekten yükseldiyse oyuncuyu yeni konumuna taşı.
                .onChange(of: progress.tier) { _, yeni in
                    guard yeni > 1 else { return }
                    proxy.scrollTo(yeni, anchor: .center)
                }
            }
        }
    }

    /// Dikey mono lane etiketi — layout genişliği sabit (rotationEffect
    /// layout'u değiştirmez; fixedSize + dar frame ile ince kolon).
    private func laneTag(_ text: String, accent: Color) -> some View {
        Text(verbatim: text)
            .font(.system(size: normalize(7), weight: .black, design: .monospaced))
            .tracking(1.5)
            .foregroundStyle(accent.opacity(0.65))
            .fixedSize()
            .rotationEffect(.degrees(-90))
            .frame(width: normalizeWidth(12), height: normalizeHeight(78))
            .allowsHitTesting(false)
    }

    private func tollMarker(tier: Int, currentTier: Int, maxTier: Int) -> some View {
        // KAVŞAK ADIMI TEK YERDE DURUR. Buradaki `tier % 5 == 0` literali
        // `InterchangeCore.step` ile AYNI sayıydı ve iki yerde duran bir sayı
        // bir gün ikiye ayrılır: biri 5 kalır, öteki 6 olur ve kimse fark
        // etmez. Karar çekirdekte, çizim burada.
        let isInterchange = InterchangeCore.isInterchange(tier: tier)
        let isFinish = tier == maxTier
        let reached = tier <= currentTier
        // 🔴 KONUM İMLECİ (2026-08-24) — otobanda oyuncunun KENDİ yeri
        // görünmüyordu. Ölçüm: `reached` yalnız bir SINIR çiziyor (buraya
        // kadar altın, sonrası gri) ve tier 12'deki oyuncu için ilk on iki
        // dairenin **on ikisi de birbirinin aynısı**. Auto-scroll (aynı
        // dosyada, hemen yukarıda) oyuncuyu doğru yere GÖTÜRÜYOR ama
        // vardığı yerde "buradasın" diyen hiçbir şey yoktu — yarım kalmış
        // bir hareket: götüren var, gösteren yok.
        //
        // ⚠ İSİM İCAT EDİLMEDİ. Vizyon buna "rig" diyor; ölçüm `rig`/`car.fill`/
        // `location.fill` için repoda **0 isabet** buldu ⇒ oyunun kendi dili
        // değil. Yeni ad + yeni glif getirmek [[glossary-naming]] ihlali
        // olurdu; işaret oyunun MEVCUT diliyle yapılır: aynı daire, TERS
        // KONTRAST (dolu altın zemin + koyu rakam) + dış halka.
        //
        // ⚠ LAYOUT NÖTR: dış halka `.padding(-3)` ile **overlay** olarak
        // çizilir → sütun genişliği DEĞİŞMEZ, `LazyHStack` hizası kaymaz ve
        // taşma VStack'in 7pt spacing'i içinde kalır. Hareket YOK: bu ekran
        // ODA katmanı ve giriş töreni kotası `HeroXPBar` shimmer'ında dolu
        // (RDL §4.10.D.1 — "giriş töreni EN FAZLA BİR").
        //
        // ⚠ ZeroLaw: tier 0 = yola hiç çıkmamış ⇒ imleç ÇİZİLMEZ. Aynı
        // dosyanın kendi kuralı (`progress.tier > 0 ? "TIER n" : notYet`) ve
        // auto-scroll'un `guard progress.tier > 1`'i ile aynı hizada.
        let isHere = currentTier >= 1 && tier == currentTier
        let accent: Color = reached ? Color.brandGold : Color.rdlSolukIkincil
        return ZStack {
            Circle()
                .fill(isHere ? accent.opacity(0.92)
                             : (reached ? accent.opacity(0.16) : Color.rdlGirdi.opacity(0.5)))
                .overlay(Circle().strokeBorder(accent.opacity(reached ? 0.7 : 0.25),
                                               lineWidth: isInterchange ? 1.4 : 0.8))
                .overlay {
                    // Konum halkası — yalnız oyuncunun durduğu sütunda.
                    if isHere {
                        Circle()
                            .strokeBorder(accent.opacity(0.32), lineWidth: normalize(1))
                            .padding(normalize(-3))
                    }
                }
                .frame(
                    width: normalize(isInterchange ? 30 : 24),
                    height: normalize(isInterchange ? 30 : 24)
                )
            if isFinish {
                Image(systemName: "flag.checkered")
                    .font(.system(size: normalize(13), weight: .bold))
                    .foregroundStyle(isHere ? Color.inkOnGold : accent)
            } else {
                Text("\(tier)")
                    .font(.system(size: normalize(isInterchange ? 12 : 10), weight: .black, design: .monospaced))
                    .foregroundStyle(isHere ? Color.inkOnGold : accent)
            }
        }
    }

    // MARK: - Lane node

    @ViewBuilder
    private func laneNode(_ tier: SeasonTierDTO?, track: String, progress: SeasonProgressDTO, premiumOwned: Bool) -> some View {
        let accent: Color = track == "PREMIUM" ? Color.tierPremium : Color.brandGold
        if let tier {
            let state = nodeState(tier, premiumOwned: premiumOwned)
            let isClaiming = vm.claimingKey == tier.id
            Button {
                switch state {
                case .claimable:
                    guard !isClaiming else { return }
                    hapticFeedback()
                    vm.claim(tier: tier.tier, track: tier.track) { _ in userVM.refreshAfterAction() }
                case .premiumLocked:
                    hapticFeedback()
                    // W8 (Y12) — satılamazken mağazaya İTİLMEZ: hpremium SKU'su
                    // StoreKit'te yüklü değilse rota boş vaattir; sebep söylenir
                    // (sessiz ölü buton yasağı, ADIM-6 [44] ailesi).
                    let premiumPurchasable = iapManager.products
                        .contains { $0.id.hasPrefix("com.cryptohighway.pack.hpremium") }
                    if premiumPurchasable {
                        SFXManager.shared.playEnhanced(ActionSound.select)
                        router.pushPurchase(tab: .packs)
                    } else {
                        HapticManager.fire(.warning)
                        NotificationCenter.default.post(name: .showInAppToast, object: nil, userInfo: [
                            "title": AppLocale.t("pass.unlockPremium"),
                            "message": AppLocale.t("offer.fault.storeNotReady"),
                            "icon": "cart.badge.questionmark",
                            "color": "8AA0AA",
                        ])
                    }
                case .linkRequired:
                    // Reddedilecek toplama basılmaz: bağlama sayfası açılır
                    // (huni sayımı tek noktada, `.presentAccountLink` alıcısı).
                    hapticFeedback()
                    NotificationCenter.default.post(name: .presentAccountLink, object: "season")
                case .claimed, .locked:
                    break
                }
            } label: {
                nodeLabel(tier, accent: accent, state: state, isClaiming: isClaiming)
            }
            .buttonStyle(ScaleButtonStyle())
        } else {
            // Bu tier/track için ödül yok — boş yer tutucu (hizalama korunur).
            Color.clear.frame(width: normalizeWidth(74), height: normalizeHeight(78))
        }
    }

    private func nodeState(_ tier: SeasonTierDTO, premiumOwned: Bool) -> NodeState {
        if tier.claimed { return .claimed }
        if tier.baglamaGerekli { return .linkRequired }
        if tier.claimable { return .claimable }
        if tier.track == "PREMIUM" && !premiumOwned { return .premiumLocked }
        return .locked
    }

    private func nodeLabel(_ tier: SeasonTierDTO, accent: Color, state: NodeState, isClaiming: Bool) -> some View {
        let dim: Double = {
            switch state {
            case .claimable: return 1.0
            case .linkRequired: return 0.8
            case .claimed: return 0.55
            case .premiumLocked: return 0.5
            case .locked: return 0.35
            }
        }()
        return VStack(spacing: normalizeHeight(2)) {
            // Ödül görseli — item varsa ilk item ikonu, yoksa Gold sikke.
            ZStack {
                if let first = tier.items.first {
                    ItemIcon(itemCode: first.itemCode, imageUrl: nil, size: normalize(26))
                } else {
                    Image(systemName: "circle.hexagongrid.fill")
                        .font(.system(size: normalize(20), weight: .bold))
                        .foregroundStyle(accent)
                }
                if isClaiming {
                    ProgressView().tint(accent).scaleEffect(0.7)
                }
            }
            .frame(height: normalize(28))

            if tier.deltaGold > 0 {
                // Ödül düğümü BİRİMSİZ basıyordu ("+120") — hemen yanındaki
                // kardeş düğüm ITEM ikonu; kompakt "g" soneki (DailyReturn
                // grid'inin kanonik dili) hangi kabı verdiğini söyler.
                // GEREK-0084 · Gold ödülü tam yazılır ("+1,500g"); "g" soneki kalır.
                Text("+\(TrueScale.exact(tier.deltaGold, dil: AppLocale.paraDili))g")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
            } else if let label = tier.label {
                Text(label)
                    .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                    .foregroundStyle(accent.opacity(0.8))
                    .lineLimit(1)
            }
        }
        .frame(width: normalizeWidth(74), height: normalizeHeight(78))
        .background(nodeBackground(accent: accent, state: state))
        .overlay(alignment: .topTrailing) { nodeBadge(state: state, accent: accent) }
        .opacity(dim)
    }

    @ViewBuilder
    private func nodeBackground(accent: Color, state: NodeState) -> some View {
        let claimable = state == .claimable
        RoundedRectangle(cornerRadius: normalize(12))
            .fill(claimable ? accent.opacity(0.14) : Color.rdlKart)
            .overlay(
                RoundedRectangle(cornerRadius: normalize(12))
                    .strokeBorder(accent.opacity(claimable ? 0.75 : 0.28), lineWidth: claimable ? 1.2 : 0.8)
            )
            .shadow(color: claimable ? accent.glowShadow() : .clear, radius: claimable ? normalize(8) : 0)
    }

    @ViewBuilder
    private func nodeBadge(state: NodeState, accent: Color) -> some View {
        switch state {
        case .claimed:
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: normalize(12), weight: .bold))
                .foregroundStyle(accent)
                .padding(normalize(4))
        case .premiumLocked:
            Image(systemName: "lock.fill")
                .font(.system(size: normalize(10), weight: .bold))
                .foregroundStyle(accent.opacity(0.8))
                .padding(normalize(4))
        case .linkRequired:
            // Ödül duvarının işareti (`guestRewardNotice` ile aynı simge).
            Image(systemName: "person.crop.circle.badge.exclamationmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.brandAmber)
                .padding(normalize(4))
        case .claimable, .locked:
            EmptyView()
        }
    }

    // MARK: - EARN HXP (CANLI KOTA — sunucunun XP_CONFIG sayacı)

    /// 🔴 ELLE YAZILI TABLO SÖKÜLDÜ — CANLI SAYAÇ GELDİ (2026-09-10).
    ///
    /// ═══ ESKİ HÂL VE İKİ KUSURU ═════════════════════════════════════════
    /// Burada `hxpSources` adında ELLE yazılmış bir tablo duruyordu
    /// (100/1 · 20/50 · 30/30 · 40/25 · 25/10) ve iki ayrı şey yanlıştı:
    ///
    ///  ① KURAL İKİ YERDEYDİ. Aynı ekonomi hem sunucuda (`XP_CONFIG`) hem
    ///     burada yazılıydı. İki kopya kaçınılmaz olarak iki gerçeğe ayrışır
    ///     ve ayrıştığında hangisinin yalan söylediği GÖRÜNMEZ. (Aynı depoda
    ///     `xpPerTier` DÖRT yerde yaşamış ve ÜÇÜ ayrışmıştı.)
    ///  ② CANLI SAYAÇ HİÇBİR YERDE YOKTU. Kart "×50/gün" diyordu ama oyuncu
    ///     bugün 50'yi doldurup doldurmadığını ÖĞRENEMİYORDU. Sunucu tavanı
    ///     sessizce uyguluyor (`if (used >= cfg.dailyCap) return;`), oyuncu
    ///     aynı emeği verip **0 HXP** alıyordu. Kaybedilen ödül değil, o
    ///     ödüle harcanan ZAMANDIR.
    ///
    /// ═══ YENİ HÂL ═══════════════════════════════════════════════════════
    /// Satırlar sunucunun `dailyQuota` alanından gelir. Burada TEK kalan
    /// şey SUNUM sözlüğüdür: ikon + lokalize ad. Sayı yok, cap yok, çarpan
    /// yok — **istemci HESAPLAMAZ, OKUR.**
    ///
    /// ⚠ Bilinmeyen bir metrik adı gelirse satır ÇİZİLMEZ (uydurma ad
    /// göstermek yerine susmak). Arena satırı, sunucu gönderse bile,
    /// `FIGHTARENA_ENABLED` karanlıkken gizlidir (`arenaVM.isAvailable`) —
    /// karanlık bir özelliğe kota vaadi verilmez.
    private struct HxpSource: Identifiable {
        let icon: String
        let name: String
        let kota: SeasonQuotaDTO
        var id: String { kota.metric }
    }

    /// metric → (ikon, lokalize ad). Sunucu sözlüğünün SUNUM karşılığı.
    private func hxpGorunum(_ metric: String) -> (icon: String, name: String)? {
        switch metric {
        case "LOGIN":
            return ("sunrise.fill", AppLocale.t("highway.earn.login", value: "Daily login"))
        case "OMEGATSU_COMPLETE":
            return ("bolt.fill", AppLocale.t("highway.earn.omegatsu", value: "Omegatsu complete"))
        case "LFA_DROP":
            return ("gift.fill", AppLocale.t("highway.earn.drop", value: "LFA drop"))
        case "TRADE_COMPLETE":
            return ("arrow.left.arrow.right", AppLocale.t("highway.earn.trade", value: "Market trade"))
        case "FIGHTARENA_BOUT":
            guard arenaVM.isAvailable else { return nil }
            return ("figure.martial.arts", AppLocale.t("highway.earn.arena", value: "Arena bout"))
        default:
            return nil
        }
    }

    private var hxpSources: [HxpSource] {
        (vm.home?.dailyQuota ?? []).compactMap { kota in
            guard let g = hxpGorunum(kota.metric) else { return nil }
            return HxpSource(icon: g.icon, name: g.name, kota: kota)
        }
    }

    /// Bugün en az bir kaynağın kotası doldu mu — dipnot buna bakar.
    private var kotasiDolanVar: Bool { hxpSources.contains { $0.kota.dolu } }

    @ViewBuilder
    private var earnHxpCard: some View {
        // ⚠ SUNUCU KOTA GÖNDERMEDİYSE KART HİÇ ÇİZİLMEZ. Elle yazılmış bir
        // tabloya düşmek, az önce kapatılan kusuru geri getirirdi: YANLIŞ
        // sayı gösteren bir kart, hiç kart olmamasından KÖTÜDÜR. (Arşiv
        // sezonunda sunucu bu alanı zaten göndermez — HXP orada işlemez.)
        if !hxpSources.isEmpty {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: 6) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(Color.rdlAltinMetin)
                    // Görsel tur 2026-08 (tur 3) — mono eyebrow'lar EN-kanonik
                    // ("HIGHWAY PASS" ile aynı konvansiyon); TR cihazda "HXP KAZAN"
                    // basıp eyebrow dilini bölüyordu → verbatim EN. Satır İÇERİKLERİ
                    // (Günlük giriş vb.) lokalize kalır.
                    Text(AppLocale.t("pass.earnHxp"))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .rdlYazi(.bolum)
                    Spacer()
                    // 2× ROZETİ — sunucu bayrağı. `xp` değerleri zaten 2×
                    // İÇERİYOR; rozet onları AÇIKLAR, çarpmaz.
                    if vm.home?.doubleYield == true {
                        Text(AppLocale.t("highway.earn.double", value: "2x ACTIVE"))
                            .font(.monoOlcekli(normalize(8), relativeTo: .caption2, weight: .black))
                            .foregroundStyle(Color.inkOnGold)
                            .padding(.horizontal, normalizeWidth(6))
                            .padding(.vertical, normalizeHeight(2))
                            .background(Capsule().fill(Color.brandGold))
                            .skTekSatir()
                    }
                }

                VStack(spacing: normalizeHeight(8)) {
                    ForEach(hxpSources) { source in
                        HStack(spacing: normalizeWidth(8)) {
                            Image(systemName: source.icon)
                                .font(.system(size: normalize(12), weight: .semibold))
                                .foregroundStyle(Color.rdlAltinMetin.opacity(source.kota.dolu ? 0.35 : 0.8))
                                .frame(width: normalize(18))
                            Text(source.name)
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(source.kota.dolu ? Color.rdlSolukIkincil : Color.rdlMetin)
                            Spacer()
                            Text(verbatim: "+\(source.kota.xp)")
                                .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .black))
                                .foregroundStyle(source.kota.dolu
                                                 ? Color.brandGold.opacity(0.35)
                                                 : Color.brandGold)
                            // 🔴 CANLI SAYAÇ — eskiden burada yalnız "×50/gün"
                            // yazıyordu, yani KURAL vardı DURUM yoktu.
                            Text(verbatim: "\(source.kota.used)/\(source.kota.dailyCap)")
                                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .bold))
                                .foregroundStyle(source.kota.dolu
                                                 ? Color.rdlSolukIkincil
                                                 : Color.rdlMetin.opacity(0.7))
                                .frame(width: normalizeWidth(48), alignment: .trailing)
                                .accessibilityLabel(
                                    TurkceSayiEki.bicimle(AppLocale.t("highway.earn.usedA11y",
                                                                     value: "%1$@: %2$d of %3$d today"),
                                                  [source.name, source.kota.used, source.kota.dailyCap],
                                                  dil: AppLocale.code))
                        }
                    }
                }

                // 🔴 SESSİZ KAYBIN SÖZE DÖKÜLDÜĞÜ YER.
                //
                // Ve dikkat: cümlenin İKİNCİ yarısı birincisi kadar önemli.
                // "Kota doldu" tek başına oyuncuya *"boşuna mı oynuyorum"*
                // dedirtir — oysa gerçek bu DEĞİL: vuruş sayılmaya devam
                // eder, skor · P1X · drop hiç etkilenmez. Yalnız HXP durur
                // ve yarın yenilenir. Eksik söylenen doğru, yanlıştan az
                // zarar vermez.
                if kotasiDolanVar {
                    Text(AppLocale.t("highway.earn.capReached",
                                     value: "Today's HXP quota is full for the dimmed rows. "
                                          + "Your runs still count — score, Virtual $ and drops are "
                                          + "unaffected. HXP renews tomorrow."))
                        .font(.inter(normalize(9), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, normalizeHeight(2))
                }
            }
            .padding(normalize(12))
            .cardStyle(cornerRadius: 12, accent: .brandGold, fill: Color.rdlKart)
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - Next milestone (ilk claim edilmemiş, şeridi açık tier vitrini)

    /// Server tier verisinden TÜREV — yeni endpoint/istek yok. Server sırası
    /// tier asc + track asc (FREE < PREMIUM) → ilk eşleşme kanonik "sıradaki".
    /// Şeridi kapalı PREMIUM tier'lar aday değil (oyuncunun ulaşamayacağı ödül
    /// "sıradaki" diye gösterilmez). Gösterilecek ödül yoksa bölüm HİÇ çizilmez.
    @ViewBuilder
    private func nextMilestone(season: SeasonInfoDTO, progress: SeasonProgressDTO, tiers: [SeasonTierDTO]) -> some View {
        if let next = tiers.first(where: { !$0.claimed && ($0.track == "FREE" || progress.premium) }),
           next.items.first != nil || next.deltaGold > 0 || next.label != nil {
            let accent: Color = next.track == "PREMIUM" ? Color.tierPremium : Color.brandGold
            // Sahte ilerleme YOK — eşik server xpPerTier'den, fark salt gösterim.
            let needed = max(0, next.tier * season.xpPerTier - progress.xp)
            VStack(spacing: normalizeHeight(8)) {
                // Görsel tur 2026-08 (tur 3) — eyebrow EN-kanonik (verbatim);
                // altındaki durum satırları lokalize kalır.
                Text(AppLocale.t("pass.nextMilestone"))
                    .foregroundStyle(accent)
                    .rdlYazi(.bolum)

                HStack(spacing: normalizeWidth(8)) {
                    if let first = next.items.first {
                        ItemIcon(itemCode: first.itemCode, imageUrl: nil, size: normalize(44))
                    }
                    if next.deltaGold > 0 {
                        HStack(spacing: normalizeWidth(4)) {
                            if next.items.first == nil {
                                Image(systemName: "circle.hexagongrid.fill")
                                    .font(.system(size: normalize(24), weight: .bold))
                                    .foregroundStyle(accent)
                            }
                            Text(verbatim: "+\(TrueScale.exact(next.deltaGold, dil: AppLocale.paraDili))g")   // GEREK-0084 · tam
                                .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                                .foregroundStyle(accent)
                        }
                    }
                    if next.items.first == nil, next.deltaGold <= 0, let label = next.label {
                        Text(label)
                            .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                            .foregroundStyle(accent)
                            .lineLimit(1)
                    }
                }

                Text(String(format: AppLocale.t("highway.milestone.tier", value: "TIER %d"), next.tier))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .rdlYazi(.satir)

                if next.baglamaGerekli {
                    // KARAR 53 (d/e): kazanıldı ama bu hesap toplayamaz —
                    // "READY TO CLAIM" vaat edilmez; ödül duvarının tek metni.
                    Text(AppLocale.t("sk.terminal.hata.hesapBagla"))
                        .foregroundStyle(Color.brandAmber)
                        .rdlYazi(.satir)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                } else if next.claimable {
                    Text(AppLocale.t("highway.milestone.ready", value: "READY TO CLAIM"))
                        .foregroundStyle(accent)
                        .rdlYazi(.satir)
                } else if needed > 0 {
                    Text(String(format: AppLocale.t("highway.milestone.away", value: "%@ HXP TO GO"), hxpNumber(needed)))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.satir)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(normalize(12))
            .cardStyle(cornerRadius: 12, accent: accent, fill: Color.rdlKart)
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - Season ends (server endsAt — statik satır, sahte sayaç yok)

    /// Header'daki canlı sayacın alt-bölge yankısı — track+kartların altında
    /// scroll'da bağlam kaybolmasın diye. Statik (1Hz tick YOK; header zaten
    /// final-window'da canlı). Süre geçtiyse satır hiç çizilmez.
    @ViewBuilder
    private func seasonEndsRow(_ endsAt: String) -> some View {
        if let secs = remainingSeconds(endsAt), secs > 0 {
            // Görsel tur 2026-08 (tur 3) — mono eyebrow satırı EN-kanonik (verbatim).
            Text(String(format: AppLocale.t("pass.seasonEndsIn"), TimeWindow.uzak(secs)))
                .foregroundStyle(Color.rdlSolukIkincil)
                .rdlYazi(.satir)
                .monospacedDigit()   // X347b: sayaç rakamı sabit genişlik
                .accessibilityLabel(String(format: AppLocale.t("pass.seasonEndsIn"), TimeWindow.sesli(secs, duragan: true)))   // X347
        }
    }

    // MARK: - Unavailable (dark) state

    // CR "kilitli-sandık beklentisi": boş sezon ÖLÜ değil, gelecek bir VAAT.
    // Girişte bayrağın ardında aksan bir kez açılıp söner (tek atış) + bayrak
    // spring ile oturur. Sahte tarih/geri sayım YOK — dürüst bekleyiş.
    private var unavailableState: some View {
        SeasonPromiseState()
    }

    // MARK: - Road ledger
    // doctrineRoadLine (statik felsefe) → dosya sonundaki RoadLedgerLine
    // (gerçek-veri tırmanış hafızası) ile değiştirildi; baseline oraya taşındı.

    // MARK: - Display helpers (görsel tur 2026-08)

    /// Eyebrow "HIGHWAY PASS" + başlık "HIGHWAY PASS — SEASON 1" aynı ismi
    /// üst üste basıyordu. Görüntü-düzeyi dedup: başlık eyebrow'la çakışan
    /// öneki düşürür (backend copy'ye dokunulmaz; önek yoksa birebir aynı).
    private func seasonDisplayTitle(_ raw: String) -> String {
        let prefix = "HIGHWAY PASS"
        var t = raw.trimmingCharacters(in: .whitespaces)
        guard t.buyukHarf(.kod).hasPrefix(prefix) else { return t }
        t = String(t.dropFirst(prefix.count))
        t = t.trimmingCharacters(in: CharacterSet(charactersIn: " -—–·:"))
        return t.isEmpty ? raw : t
    }

    /// HXP sayacı gruplu: EN «1,000» · TR «1.000». X340: yüzey artık iki dilli
    /// (`pass.*` anahtarları); sabit en_US biçimleyici TR'de virgül basıyordu.
    private func hxpNumber(_ n: Int) -> String {
        formattedQuantity(n, dil: AppLocale.paraDili)
    }

    // MARK: - Countdown helper (server endsAt — honest, no fake timer)

    /// Server endsAt'ten kalan saniye (nil = parse edilemedi). Tek kaynak —
    /// remainingText + isFinalWindow buradan türer (çıktı davranışı birebir aynı).
    private func remainingSeconds(_ iso: String) -> Int? {
        // Kanonik kaynak — TimeWindow (parse + kalan-saniye tek yerde).
        TimeWindow.secondsRemaining(iso: iso)
    }

    /// Sezon GERÇEKTEN kapanış penceresinde mi: server endsAt'e ≤48h VE >0.
    /// Kalıcı/uzatılmış teklife asla true dönmez (yalnız gerçek son pencere).
    private func isFinalWindow(_ iso: String) -> Bool {
        guard let secs = remainingSeconds(iso) else { return false }
        return secs > 0 && secs <= 48 * 3600
    }

    /// `bicim`: görünen metin `TimeWindow.uzak`; VoiceOver etiketi aynı kalıbı `TimeWindow.sesli` ile kurar (X347).
    private func remainingText(_ iso: String, bicim: (Int) -> String = TimeWindow.uzak) -> String {
        guard let secs = remainingSeconds(iso) else { return "" }
        if secs <= 0 { return AppLocale.t("pass.seasonEnded") }
        return String(format: AppLocale.t("pass.endsIn"), bicim(secs))
    }
}

// MARK: - Road ledger line (worn kimlik + GERÇEK tırmanış hafızası → "yol seni hatırlar")

/// doctrineRoadLine'ın (statik felsefe cümlesi) yerine geçen gerçek-veri mekanizması.
/// Battle-pass'te oyuncunun KENDİ hikâyesi = tırmanışıdır; bu satır onu ismiyle VE
/// sayısıyla hatırlar. Kalıcı sinyaller birleşir:
///  (1) kuşanılan doktrin adı  (worn.title — kazanılmış unvan),
///  (2) bu sezonun tier'ı      (progress.tier — server-authoritative),
///  (3) TÜM sezonlar boyu en yüksek tier (high-water mark; UserDefaults, yalnız yükselir),
///  (+) "sen yokken": bu sezon önceki ziyaretten bu yana tırmandığın tier farkı.
/// Sahte sayı YOK — hafıza boşken (ilk sezon/ilk tırmanış) doktrin baseline'a düşer
/// (checkTierUp'ın "ilk görüş = sessiz seed" deseni). Kalıcılık yazımı SADECE onAppear'da
/// (body saf). checkTierUp'ın highwaySeenTier.<code> anahtarına DOKUNMAZ (ayrı anahtarlar).
private struct RoadLedgerLine: View {
    let tier: Int
    let seasonCode: String
    let worn: IdentitySet

    // Kalıcı hafıza — doctrine celebration anahtarlarından bağımsız.
    private static let peakKey = "highwayPeakTierAllTime"                 // tüm sezonlar high-water mark
    private static func visitKey(_ code: String) -> String { "highwayLedgerLastTier.\(code)" }

    @State private var line: String = ""
    @State private var didLoad = false

    var body: some View {
        // Satır çözülene kadar (ilk frame) hiçbir şey çizme — flash/zıplama yok.
        Group {
            if !line.isEmpty {
                Text(line)
                    .foregroundStyle(worn.accent)
                    .rdlYazi(.satir)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
            }
        }
        .onAppear(perform: resolve)
    }

    /// Kalıcı hafızayı oku/güncelle + duruma göre satırı seç. YALNIZ onAppear (body saf).
    private func resolve() {
        guard !didLoad else { return }
        didLoad = true
        let d = UserDefaults.standard

        // (3) All-time peak — yalnız yükselir; bu ziyaret önceki rekoru geçti mi?
        let storedPeak = d.integer(forKey: Self.peakKey)          // hiç yoksa 0
        let isNewPeak = storedPeak > 0 && tier > storedPeak
        let peak = max(storedPeak, tier)
        if peak != storedPeak { d.set(peak, forKey: Self.peakKey) }

        // (+) "sen yokken" — bu sezon önceki ziyaretten bu yana tırmanış farkı.
        let vKey = Self.visitKey(seasonCode)
        let firstVisitThisSeason = d.object(forKey: vKey) == nil
        let lastTier = d.integer(forKey: vKey)
        let climbed = firstVisitThisSeason ? 0 : max(0, tier - lastTier)
        d.set(tier, forKey: vKey)                                  // yeni snapshot (sessiz seed)

        line = pick(isNewPeak: isNewPeak, peak: peak, climbed: climbed)
    }

    /// Öncelik: yeni all-time rekor → dönüş farkı → rekorun altında → doktrin baseline.
    private func pick(isNewPeak: Bool, peak: Int, climbed: Int) -> String {
        let who = worn.title
        // 1) Bu ziyaret yeni bir all-time rekor kurdu (önceki peak'i AŞTI).
        if isNewPeak {
            return String(format: AppLocale.t("pass.ledger.newPeak"), who, tier)
        }
        // 2) Sen yokken tırmandın (bu sezon önceki ziyaretten ileri).
        if climbed > 0 {
            return AppLocale.plural("pass.ledger.climbed", who, climbed)
        }
        // 3) Rekorun altında koşuyorsun — yol geçmişini tutar (kimlik + peak + current).
        if peak > tier {
            return String(format: AppLocale.t("pass.ledger.belowPeak"), who, peak, tier)
        }
        // 4) Cold start / henüz hikâye yok → doktrin baseline (eski satır).
        return baseline
    }

    /// Eski doctrineRoadLine felsefesi — YALNIZ hafıza boşken (ilk sezon/ilk tırmanış).
    private var baseline: String {
        switch worn {
        case .bushido: return String(format: AppLocale.t("pass.ledger.bushido"), worn.title)
        case .tempest: return String(format: AppLocale.t("pass.ledger.tempest"), worn.title)
        case .tetsu:   return String(format: AppLocale.t("pass.ledger.tetsu"), worn.title)
        }
    }
}

// MARK: - Season closing label (final-window honest urgency — 1Hz live leaf)

/// Sezon endsAt'e GERÇEKTEN ≤48h kaldığında header'ın nötr gri sayacının yerini
/// alır. Kayıp gerçek + server-authoritative: claim edilmemiş tier ödülleri
/// reset'te kilitlenir, premium lane kapanır. Sahte tarih/uzatma YOK — süre
/// server endsAt'ten türer; dolunca "SEASON ENDED"e düşer (parent refetch eder).
/// TimelineView SADECE ticking satırı sarar (FounderCountdownLabel P7 dersi:
/// 1Hz tüm header'ı re-render etmesin) ve unmount'ta kendini temizler — bu yüzden
/// repeatForever/onDisappear snap gerekmez. Aksan çağıran taraftan gelir
/// (worn.accent varsa o, yoksa brandAmber — brandGold DEĞİL, satılana altın yok).
private struct SeasonClosingLabel: View {
    let endsAt: String
    let accent: Color

    var body: some View {
        VStack(spacing: normalizeHeight(2)) {
            TimeWindowLabel(
                remaining: { now in TimeWindow.secondsRemaining(iso: endsAt, now: now) },
                format: .hms,
                prefix: AppLocale.t("pass.closing.prefix"),
                expiredText: AppLocale.t("pass.closing.expired"),
                accent: accent,
                fontSize: 10
            )
            Text(AppLocale.t("pass.closing.note"))   // "Season 1" sabiti kaldırıldı — bkz. yukarıdaki not
                .rdlYazi(.mantra)
                .foregroundStyle(Color.rdlSolukIkincil)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(20))
        }
    }

    // secondsRemaining/hms → TimeWindow.secondsRemaining / TimeWindow.hms (kanonik kaynak).
}

// MARK: - Hero XP bar (animasyonlu dolum + tek-atış shimmer sweep)

/// Battle-pass'in çekirdek görsel hazzı: XP bar'ın DOLMASI ışıkla akar. Statik
/// snap yerine dolum easeOut ile büyür + parlak bir streak fill boyunca soldan
/// sağa süzülür (tek atış). Dolum gradyanı KUŞANILAN doktrin accent'i → gold
/// (karakterin ışığı barında). repeatForever YOK: shimmer her gerçek XP artışında
/// (onChange) + ilk açılışta bir kez animate edilir, sonra static (görünmez).
private struct HeroXPBar: View {
    let fraction: Double
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    @State private var fill: CGFloat = 0
    @State private var shimmer: CGFloat = -0.45   // fill genişliğine oranla streak merkezi
    @State private var didInitialFill = false

    private var accent: Color { .brandGold }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = normalizeHeight(6)
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.rdlGirdi)
                    .frame(height: h)

                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [accent, Color.brandGold],
                            startPoint: .leading, endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, w * fill), height: h)
                    .overlay(
                        // Shimmer sweep — parlak streak, fill içinde soldan sağa.
                        GeometryReader { fgeo in
                            let fw = fgeo.size.width
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [.clear, .white.opacity(0.85), .clear],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .frame(width: max(1, fw * 0.32), height: h)
                                .offset(x: shimmer * max(1, fw))
                        }
                        .mask(Capsule())
                    )
                    .shadow(color: accent.glowShadow(), radius: normalize(5))
            }
        }
        .frame(height: normalizeHeight(6))
        .onAppear { animateFill(to: fraction) }
        .onChange(of: fraction) { _, new in animateFill(to: new, sweep: true) }
    }

    private func animateFill(to target: Double, sweep: Bool = false) {
        let clamped = CGFloat(min(1, max(0, target)))
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.7))) { fill = clamped }
        // İlk açılış giriş juice'u + sonraki her artışta sweep.
        guard sweep || !didInitialFill else { return }
        didInitialFill = true
        shimmer = -0.45
        withAnimation(RDLMotion.honest(.easeInOut(duration: 0.85).delay(0.18))) { shimmer = 1.45 }
    }
}

// MARK: - Boş-sezon "vaat" durumu (CR locked-chest anticipation; one-shot)

/// Ölü placeholder değil, "otoban yeniden açılacak" vaadi: giriş bloom'u bir
/// kez açılıp söner, bayrak spring ile oturur, metin fade+rise ile gelir.
/// Aksan kuşanılan doktrin; yoksa sezonun kendi brandGold dili (bu ekranın
/// header'ı zaten baştan sona gold). repeatForever YOK, ses YOK.
private struct SeasonPromiseState: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var bloom: CGFloat = 0
    @State private var iconScale: CGFloat = 0.7
    @State private var textIn = false

    private var accent: Color { .brandGold }

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(0.32), accent.opacity(0.07), .clear],
                            center: .center, startRadius: 0, endRadius: normalize(60)
                        )
                    )
                    .frame(width: normalize(120), height: normalize(120))
                    .scaleEffect(0.5 + bloom)
                    .opacity(Double(1 - bloom))
                    .allowsHitTesting(false)
                Image(systemName: "flag.checkered")
                    .font(.system(size: normalize(32), weight: .bold))
                    .foregroundStyle(accent.opacity(0.85))
                    .scaleEffect(iconScale)
                    .shadow(color: accent.glowShadow(), radius: normalize(8))
            }
            VStack(spacing: normalizeHeight(8)) {
                Text(AppLocale.t("pass.noSeason"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(AppLocale.t("pass.next.paving"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(40))
            }
            .opacity(textIn ? 1 : 0)
            .offset(y: textIn ? 0 : normalizeHeight(6))
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) { iconScale = 1 }
            withAnimation(RDLMotion.honest(RDLMotion.ceremony)) { bloom = 1 }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.1)) { textIn = true }
        }
    }
}
