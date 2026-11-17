import SwiftUI

struct LeaderBoard: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    @EnvironmentObject var authVM: AuthViewModel
    /// X265: SK itilen ekranında (LFA bağlamı) çubuk içerikte — kabuk inset koymaz.
    @Environment(\.skCubukIcerikte) private var skCubukIcerikte
    @Environment(\.skSeciliDunya) private var skSeciliDunya
    let context: PageContext

    // UI state
    @State private var period: LBPeriod = .daily
    @State private var module: LBModule = .market
    @State private var silkroadIconVisibility: Bool = true
    @State private var cryptoIconVisibility: Bool = false
    @State private var didBootstrap = false
    // "Hall of Fame" girişte bir kez yaşar — trophy glow + başlık draw-in
    // (WR sezon-crest lobisi damarı; sosyal-kanıt yüzeyi). repeatForever YOK.
    @State private var hallIn = false
    /// X348 · D2 — bu kopya ekranda mı (yerinde «başa dön» isteğine yalnız görünen kopya yanıtlar). SAYAÇ, bayrak değil:
    /// `onAppear` / `onDisappear` sırasız gelse de toplam doğru kalır.
    @State private var gorunurluk = 0
    private var ekranda: Bool { gorunurluk > 0 }
    /// X367 · denetim tur 18 madde 4 — görünmezken gelen kendi isteğinin sırası (`onAppear`ta uygulanır, `bekleyeniUygula`).
    @State private var bekleyenSira: Int?

    /// Filtre değişti ⇒ EKRANIN TAMAMI yeni tahtaya taşınır.
    ///
    /// 🔴 26.6 (2026-09-10) — ÖDÜL ŞERİDİ BU TAŞINMANIN DIŞINDA KALMIŞTI.
    /// `loadRewardPreview` YALNIZ `.onAppear`de çağrılıyordu; oyuncu dönemi
    /// ya da tahtayı değiştirince liste ve "üstündeki insan" şeridi
    /// yenileniyor, ödül şeridi ÖNCEKİ tahtanın kademelerini çizmeye devam
    /// ediyordu. Ekran, oyuncuya OLMAYAN bir ödül vaat ediyordu.
    ///
    /// Ölçüm (seed `leaderboard-rewards.seed.json`, 15 konfigürasyon):
    /// iOS'ta seçilebilen 4 tahta × 3 dönem = 12 ikilinin **10'u yanlış**
    /// gösteriliyordu; bunların **6'sında** (streak ×3 · mindLeague ×3)
    /// sunucunun ödül konfigürasyonu HİÇ YOK (`active:false`) — yani ekran
    /// var olmayan bir ödülü söz veriyordu. Kalan 4'ünde dönem yanlıştı
    /// (haftalık 1000 Gold yerine günlük 300 Gold).
    ///
    /// ⚠ SATIŞ DEĞİL, KAZANIM: şerit yalnız OYNAYARAK kazanılan kademeleri
    /// basar; telafi/atlama kapısı açılmaz (T10 — zorluk satılamaz).
    /// ⚠ YENİ KAYNAK YOK: `leaderBoardVM` bu ekranda zaten enjekte.
    private func applyFilters() {
        let result = LeaderBoardQueryBuilder.buildQueries(
            sourceIsCrypto: (context == .cryptoMarket),
            period: period,
            module: module
        )
        leaderBoardVM.setFilters(title: result.title, queries: result.queries)
        // ⚠ SIRA ÖNEMLİ: `setFilters` şeridi ve anahtarını DÜŞÜRÜR, bu çağrı
        // yenisini sorar. Ters sırada anahtar hemen silinir ve gelen cevap
        // yutulurdu.
        leaderBoardVM.loadRewardPreview(
            leaderboardId: module.rewardBoardId,
            periodType: period.rewardPeriodType
        )
    }
    
    private func setupInitialState() {
        if !didBootstrap {
            // Context'e göre default module pre-select.
            // .lfa context: TopNavigatorBar tap (live sync bar) + Side-Navigator → Leaderboards.
            // .cryptoMarket context: Pro tab post-launch.
            // default: LFA-only launch'ta tek active leaderboard `.lfa` (plan §16);
            // trading-pair `.market` post-launch açılınca buraya geri döner.
            module = Self.ilkModul(context)

            didBootstrap = true
            applyFilters()
        }
    }

    /// Girişteki modül — `setupInitialState` ve yerinde «başa dön» aynı kaynaktan okur.
    private static func ilkModul(_ context: PageContext) -> LBModule {
        switch context {
        case .lfa:           return .lfa
        case .cryptoMarket:  return .market
        default:             return .lfa
        }
    }

    /// X348 · D2 — aynı bağlamın tahtası üstteyken aynı rota: tahta YERİNDE girişteki hâline döner (taban bunu yeni
    /// bir kopyayla yapıyordu; çift itme kapısından sonra hiçbir şey olmuyordu). Zaten girişteki hâldeyse sessiz.
    private func basaDon() {
        let modul = Self.ilkModul(context)
        guard period != .daily || module != modul || !silkroadIconVisibility || cryptoIconVisibility else { return }
        hapticFeedback()
        withAnimation(RDLMotion.honest(RDLMotion.state)) {
            period = .daily
            module = modul
            silkroadIconVisibility = true
            cryptoIconVisibility = false
        }
        applyFilters()
    }

    /// X367 · denetim tur 18 madde 4 — Pro › LİDERLİK › Haftalık › avatar (profil Pro yığınına itilir, tahta `onDisappear`) ›
    /// çekmece › LİDERLİK: `raydaAc` yığını boşaltıp isteği AYNI turda yazar; `onChange` tahta henüz görünmezken koşar,
    /// istek uygulanmadan kalıyordu (`onAppear` pop geçişiyle sonra gelir). Görünmezken gelen kendi isteği burada, tahta
    /// göründüğü an uygulanır — yalnız istek hâlâ duruyorsa (başka kopya tüketip sıfırladıysa `onChange` bekleyeni düşürür).
    private func bekleyeniUygula() {
        guard let sira = bekleyenSira else { return }
        bekleyenSira = nil
        guard let istek = router.yerindeIstek, istek.sira == sira, istek.ekran == .leaderBoard(context: context) else { return }
        router.yerindeIstek = nil
        basaDon()
    }

    var body: some View {
            ZStack {
                DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

                // 2026-05-04 — Terminal pattern parite: StarfieldBackdrop kaldırıldı.

                VStack(spacing: 0) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    // X265: liste kendi kabında (`LeaderBoardListView`) kayar, üst bölüm sabit; çubuk
                    // inset olsaydı liste kayınca gider, yerinde boş bant kalırdı. Çubuk burada, sabit.
                    if skCubukIcerikte {
                        SKCamCubuk(dunya: skSeciliDunya, etkinCip: nil)
                    }

                    // 2026-05-04 — LFA pages cross-page sticky pair-card.
                    // Sadece LFA context'inde göster (cryptoMarket leaderboard
                    // farklı bir modül; LFA ailesi dışında).
                    if context == .lfa {
                        LFAModeStickyHeader(currentMode: .rank)
                    }

                    // HUD-style title strip
                    HStack(spacing: 6) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .shadow(color: Color.brandGold.glowShadow(), radius: hallIn ? normalize(7) : 0)
                        Text(AppLocale.t("leaderboard.hallOfFame"))
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .tracking(hallIn ? 2.5 : 1.2)
                    }
                    .padding(.top, normalizeHeight(8))
                    .opacity(hallIn ? 1 : 0)
                    .offset(y: hallIn ? 0 : normalizeHeight(6))

                    // EKSEN ŞERİDİ (2026-08-12, ADIM 6) — TÜM PARA YOLUNUN
                    // GÜVEN ZEMİNİ.
                    //
                    // Mağazası, VIP'i, abonelikleri ve paketleri olan bir
                    // oyunda "bir şey satın alınamaz" iddiasının TEK kanıt
                    // yüzeyi burasıdır — ve o cümle bugüne dek oyunun HİÇBİR
                    // yerinde yazmıyordu (repo taraması: 0 sonuç). Sıralama
                    // gerçekten çiğ parmak sayısıdır (`lfa.redis.ts:190-200`
                    // → `scoreBN += 1n`); iddia doğru, yalnız söylenmemişti.
                    //
                    // YALNIZ .lfa bağlamında: crypto market tahtası ekonomiyle
                    // sürülür ve orada aynı cümle YANLIŞ olurdu.
                    if context == .lfa {
                        VStack(spacing: normalizeHeight(2)) {
                            Text(LocalizedStringKey("lfa.rank.axis.headline"))
                                .foregroundStyle(Color.brandCyan.opacity(0.95))
                                .rdlYazi(.mantra)
                            Text(LocalizedStringKey("lfa.rank.axis.body"))
                                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, normalizeWidth(24))
                        }
                        .padding(.top, normalizeHeight(6))
                        .opacity(hallIn ? 1 : 0)
                    }

                    // 🥇 ÖDÜL ŞERİDİ — "ne kazanacağımı bilmiyorum" (2026-08-31)
                    //
                    // The Reader: *"ne ödül alacaklarını bile bilmiyorlar ...
                    // görsel deneyim çok kusurlu."* Ölçüm haklı çıkardı: bu
                    // ekranın HİÇBİR bileşeninde "ödül" geçmiyordu — ne
                    // önizleme, ne kazanılan, ne kademe. Oyuncu yarıştığı
                    // şeyin karşılığını hiçbir yerde göremiyordu.
                    //
                    // ⚠ `active == false` iken şerit HİÇ ÇİZİLMEZ — boş bir
                    // ödül kutusu "ödül var ama alamadın" gibi okunur. Ve
                    // `nil` (henüz sorulmadı) ile `active:false` (ödül yok)
                    // AYNI ŞEY DEĞİL: ikisi de çizmez ama sebepleri ayrı
                    // ve VM onları ayırıyor.
                    //
                    // ⚠ YENİ KAYNAK YOK: `leaderBoardVM` bu ekranda ZATEN
                    // enjekte (satır 6). Yeni gözlem doğmuyor.
                    if let odul = leaderBoardVM.rewardPreview, odul.active, !odul.tiers.isEmpty {
                        odulSeridi(odul)
                    }

                    // 🆕 F25.6 — ÜSTÜNDEKİ İNSAN: soyut sıra değil, bir KİŞİ
                    // (2026-09-04). "Onu geçmeme 40 tık kaldı" — hemen üstündeki
                    // oyuncu + ÇİĞ tık farkı (`scoreBN += 1n` kanonu, çarpan yok).
                    // Canlı sinyal (25.1) taptıkça `loadFirstPage(forceRefresh:)`
                    // çağırır; bu şerit o sinyalin ilk gerçek tüketicisi.
                    //
                    // ⚠ YALNIZ `me` gelirse çizilir: tahtada değilsen satır YOK,
                    // sayı uydurulmaz (footer `kendiSatirin` o hâli zaten anlatır).
                    // ⚠ SAHTE RAKİP YOK: ad sunucudaki GERÇEK satırdan, bot elenmiş.
                    // ⚠ YENİ KAYNAK YOK: `leaderBoardVM` zaten enjekte.
                    // İÇ-A4 (2026-09-04) — `context == .lfa` KAPISI KALKTI: `me`
                    // hangi tahtadan geldiyse orada çizilir (market / streak /
                    // mindLeague zarfı da `me` taşıyınca). Tahta/dönem değişince
                    // VM `me`yi sıfırlar — başka tahtanın sırası sızmaz.
                    if let me = leaderBoardVM.me {
                        ustundekiSeridi(me, module: module)
                    }

                    // 🆕 F25.7 — GEÇİLME ANI: *"it is going to hurt more"*un
                    // sıralamadaki hâli. Biri seni geçtiğinde dünya tepki verir:
                    // kayıp dili (`brandRed` burada MEŞRU bölge), tek atış, 2,4 s
                    // sonra söner. Kutlama DEĞİL — `PnLCelebrationOverlay` DNA'sı
                    // kutlama içindir; bu onun kardeş grameri (aynı zamanlama
                    // disiplini, ters duygu). Satış tetiklemez: "geri al" teklifi
                    // YASAK (T10 — zorluk satılamaz). `.task(id:)` ekran kapanınca
                    // iptal olur (onDisappear yasası).
                    if context == .lfa, let g = leaderBoardVM.gecilme {
                        Text(String(format: AppLocale.t("lfa.rank.passed.line"), g.ad, g.eskiSira, g.yeniSira))
                            .foregroundStyle(Color.brandRed)
                            .rdlYazi(.ad)
                            .padding(.top, normalizeHeight(4))
                            .transition(.opacity)
                            .task(id: g.id) {
                                try? await Task.sleep(nanoseconds: 2_400_000_000)
                                if leaderBoardVM.gecilme?.id == g.id {
                                    withAnimation(RDLMotion.honest(RDLMotion.state)) { leaderBoardVM.gecilme = nil }
                                }
                            }
                    }

                    ZStack(alignment: .top) {
                        // Liste
                        LeaderBoardListView(module: module)
                            .padding(.top, normalizeHeight(64))
                            .padding(.bottom, normalizeHeight(64))

                        // Filtre bar
                        LeaderBoardFilterBar(
                            sourceIsCrypto: (context == .cryptoMarket),
                            period: $period,
                            module: $module,
                            silkroadIconVisibility: $silkroadIconVisibility,
                            cryptoIconVisibility: $cryptoIconVisibility,
                            onChanged: { applyFilters() }
                        )
                    }

                    Spacer()
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .onChange(of: router.yerindeIstek) { _, istek in
                guard let istek, istek.ekran == .leaderBoard(context: context) else { bekleyenSira = nil; return }
                guard ekranda else { bekleyenSira = istek.sira; return }
                router.yerindeIstek = nil
                basaDon()
            }
            .onAppear {
                gorunurluk += 1
                setupInitialState()
                bekleyeniUygula()
                // Tek-atış giriş — trophy glow + başlık tracking draw-in.
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.55).delay(0.05))) { hallIn = true }

                // 🥇 Bu tahtada NE KAZANILIR — ve tahta CANLI görünsün.
                //
                // ⚠ 26.6 — BU ÇAĞRI TEK BAŞINA YETMEZ ve bu yüzden `applyFilters`
                // de sorar: burası yalnız GİRİŞ kapısıdır, filtre değişimini
                // görmez. Buradaki çağrının hâlâ var olma sebebi ise ekrana
                // GERİ DÖNÜŞ (`didBootstrap` true ⇒ `applyFilters` koşmaz) ve
                // ikiz ekranın (`.cryptoMarket` bağlamı, aynı VM) şeridi
                // ezmiş olma ihtimalidir ([[feedback_ikiz_ekran]]).
                // Anahtar aynıysa ağ dürtülmez — çift GET doğmaz.
                leaderBoardVM.loadRewardPreview(
                    leaderboardId: module.rewardBoardId,
                    periodType: period.rewardPeriodType
                )
                leaderBoardVM.startLiveRefresh()

                // 🆕 F25.9 — yeni MÜHÜR düştüyse kapanış töreni (sunucu mührü;
                // tek atış; mevcut host → üç yasa orada).
                if context == .lfa, let uid = authVM.user?.id {
                    leaderBoardVM.muhurKontrol(userId: uid)
                }
            }
            // ⚠ TIMER EKRAN KAPANINCA SÖKÜLÜR. Arka planda dönen bir tazeleme,
            // bu deponun kayıtlı `repeatForever`/pil dersinin ağ karşılığıdır
            // ([[feedback_animation_lifecycle]]).
            .onDisappear {
                gorunurluk -= 1
                leaderBoardVM.stopLiveRefresh()
            }
            .listenToLiveEquity(using: userVM)
            .pageTitle(AppLocale.t("page.leaderboard"))
    }
}

#Preview {
    LeaderBoard(context: .terminal)
        .environmentObject(LeaderBoardViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}

// MARK: - 🥇 ÖDÜL ŞERİDİ (2026-08-31, canlı şikâyetle)

extension LeaderBoard {

    /// Bu tahtada NE KAZANILIR — sıra aralığı + ödül, tek satırda.
    ///
    /// 🔴 The Reader: *"ne ödül alacaklarını bile bilmiyorlar ... görsel
    /// deneyim çok kusurlu."* Ölçüm: bu ekranın hiçbir bileşeninde "ödül"
    /// geçmiyordu (0 dosya).
    ///
    /// ⚠ YENİ TASARIM DİLİ İCAT EDİLMEDİ: mono uppercase eyebrow + hairline
    /// ayraç — `TrueMindCard` ve `PnlInfoCard` grameriyle aynı. Yeni bir dil
    /// açmak bu deponun kayıtlı kusuru.
    /// ⚠ ANİMASYON YOK, `repeatForever` YOK: şerit bir BİLGİDİR, bir tören
    /// değil. Tören ödül GELDİĞİNDE bildirimle olur.
    /// 🆕 F25.6 — ÜSTÜNDEKİ İNSAN şeridi. Eksen şeridiyle aynı mono/eyebrow
    /// grameri. VAY: anında (WS) · okunur (`N TIK ÖNDE`) · kişisel (senin farkın).
    /// Sayı YOL ALMAZ (26.13 okunabilirlik): metin tazelenir, animasyon yok.
    ///
    /// İÇ-A4 (2026-09-04) — her modülde çizilir. "TIK" dili (`gap`, `score`)
    /// YALNIZ LFA'nın çiğ tık kanonudur; öteki tahtalarda sıra + modülün kendi
    /// skor biçimi basılır (`leaderboard.self.row`). `above == nil` tek başına
    /// ZİRVE değildir: market/streak/mindLeague zarfı `above` taşımaz — zirve
    /// yalnız `rank == 1`de; aksi hâlde yalnız kendi satırın (uydurma yok).
    @ViewBuilder
    func ustundekiSeridi(_ me: LeaderBoardMe, module: LBModule) -> some View {
        VStack(spacing: normalizeHeight(2)) {
            if module == .lfa, let ust = me.above {
                Text(AppLocale.plural("lfa.rank.above.line", ust.gorunenAd, ust.gap))
                    .foregroundStyle(Color.brandCyan.opacity(0.95))
                    .rdlYazi(.mantra)
            } else if me.above == nil, me.rank == 1 {
                // Altın yasası: brandGold bu dosyada kutsanmış iki tintle sınırlı
                // (taç şeridi); zirve satırı eksen şeridiyle aynı cyan grameri.
                Text(AppLocale.t("lfa.rank.above.top"))
                    .foregroundStyle(Color.brandCyan.opacity(0.95))
                    .rdlYazi(.mantra)
            }
            if module == .lfa {
                Text(AppLocale.plural("lfa.rank.above.you", me.rank, me.score))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            } else {
                Text(String(format: AppLocale.t("leaderboard.self.row"),
                            me.rank, LeaderBoardListView.skorMetni(me.gosterilenSkor, module: module)))
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            }
            // 🆕 F25.8 — RAKİP: oyun onu ADLANDIRIR. Aynı kişi bu hafta ≥2 günlük
            // dönemde önündeyse: "BU HAFTA 3. KEZ". Rakiplik kazanılır, atanmaz;
            // sayı sunucunun gerçek satırlarından. Rakip yoksa satır ÇİZİLMEZ.
            // Yeni sosyal kanal doğmaz: ad zaten tahtada görünen ad.
            if module == .lfa, let ust = me.above, let n = ust.rivalDays, n >= 2 {
                Text(String(format: AppLocale.t("lfa.rank.rival.line"), ust.gorunenAd, n))
                    .foregroundStyle(Color.brandCyan.opacity(0.75))
                    .rdlYazi(.mantra)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.top, normalizeHeight(6))
        .padding(.horizontal, normalizeWidth(24))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    func odulSeridi(_ odul: LeaderboardRewardPreview) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("leaderboard.rewards.title"))
                .rdlYazi(.bolum)
                .foregroundStyle(Color.rdlSoluk)

            ForEach(odul.tiers) { kademe in
                HStack(spacing: normalizeWidth(8)) {
                    // Sıra aralığı — sabit genişlik yuvası: "1" ile "4-10"
                    // arasında satırlar KAYMAZ (şerit yasası: genişlik
                    // değişmez).
                    Text(verbatim: kademe.rankLabel)
                        .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                        .foregroundStyle(kademe.minRank == 1 ? Color.brandAmber : Color.brandCyan)
                        .frame(width: normalizeWidth(38), alignment: .leading)

                    Text(verbatim: kademe.summary)
                        .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                        .foregroundStyle(Color.rdlMetin.opacity(0.75))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.horizontal, normalizeWidth(24))
        .padding(.top, normalizeHeight(8))
        .padding(.bottom, normalizeHeight(2))
    }
}
