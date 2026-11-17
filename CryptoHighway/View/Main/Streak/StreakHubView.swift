//
//  StreakHubView.swift
//  CryptoHighway
//
//  Main-Navigator en sağ tab — günlük LFA alışkanlık panosu.
//  Streak = günde BİR NİTELİKLİ EYLEM: Omegatsu zinciri · pozisyon kapanışı ·
//  günlük görev claim'i (sunucu `recordActivity` çağıranları — lfa.socket ·
//  activeMission · daily-challenge). Uygulamayı açmak SAYMAZ (auth yolu söküldü).
//  Backend: GET /intel/progress (SignalViewModel.fetchSignalProgress).
//

import SwiftUI

// MARK: - Palet (LFACore ile uyumlu)

private enum StreakPalette {
    static var bgDeepStart: Color { Color.rdlDerinlik }
    static var bgDeepEnd: Color { TemaYonetici.ortak.etkinTema == .pro ? Color.bgDeepEnd : Color.rdlGirdi }
    static var laserCyan: Color { Color.brandCyan }
    static var laserBlue: Color { Color.brandBlue }
    static var focusHeat: Color { Color.brandAmber }     // amber — canlı streak
    static var flameRed: Color { Color.brandRed }     // kırık / risk
    static var flowPurple: Color { Color.brandPurple }
    static var textBright: Color { Color.rdlMetinYumusak }
    static var textMuted: Color { Color.brandMuted }
}

struct StreakHubView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    /// Bağlamsal tutorial — ilk Streak girişinde coachmark turu + header ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    // NOTE: LFAStore env-object kasten alınmıyor. WS lfa:state_update her
    // saniye rawCombo'yu güncelliyor → bu sayfa ile birleşince AttributeGraph
    // cycle + /intel/progress stampede oluyordu. Drop analysis artık sadece
    // streak çarpanını gösterir; live combo Activity tab'ında zaten görünür.

    /// Detaylı tutorial sheet — sağ üstteki info butonu açar.
    @State private var showTutorial: Bool = false
    @State private var streakPulse: Bool = false
    // THE ROAD (F04 §5.5, 2026-09-10) — KİLOMETRE TAŞI SEREMONİSİ BU DOSYADAN
    // ÇIKTI. Eski `@AppStorage("streak.milestone.celebrated")` +
    // `("streak.milestone.seeded")` çifti geçişi CİHAZDA çıkarıyordu:
    // tekrar-koruması yeniden kurulumda sıfırlanıyor (ikinci kez kutluyor),
    // aynı cihazdaki ikinci hesapta hiç kutlamıyor, "ilk gözlemde zemin"
    // kuralı 40 günlük oyuncunun retro kaskadını yutuyordu. Şimdi kaynak
    // SUNUCU: `pendingCeremony` (`ceremonyShownAt IS NULL`) →
    // `SignalViewModel.handleRoad` → `POST /intel/streak/ceremony-ack`.
    // İstemci merdiveni BİLMEZ (§8.8). Nöbet: tools/numbers/the_road_guard.py
    // Ryu Etkisi — ekran girişinde tek-atış chrome reveal: kuşanılan doktrin
    // accent'i header hairline'da belirir. Kuşanma yoksa katman hiç render
    // olmaz → mevcut çıplak görünüm BİREBİR korunur.
    // Streak sayıları/mekaniği/gesture'ı HİÇ değişmez; yalnız görsel chrome.
    @State private var chromeRevealed: Bool = false

    /// X333 (TF 2017 öncesi) — sayfanın süreçteki İLK açılışı tek turda kuruluyordu: Instruments Microhang 1 / 3,
    /// 254 ms; öteki iki koşuda en uzun blok 401–467 ms (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-HIZ.md`).
    /// İçerik KADEMELİ kurulur (X256 `CryptoView` · X277 `Settings` emsali) ve kademeler arasında ana thread
    /// GERÇEKTEN boşa düşer (`SKBosta`):
    ///   0 zemin (atmosfer) + başlık + kaydırma kabı + SK üst çubuğu + ray + yapışkan kart · 1 sayfa başlığı + hero +
    ///   gün sınırı + zincir karoları · 2 düşüş oranı kartı ve altı (rozet merdiveni · istatistik · nasıl · PLAY).
    /// Chrome (çubuk + ray + kart) kademelenmez: kap 1. kademedeyken çipe her basışta çubuk + ray kırpışıyordu.
    /// Görünüm ve hareket aynı; yalnız ilk ≈ 0,1 sn sayfa yukarıdan aşağı dolar. Sayaç bir kez ilerler, geri
    /// dönmez (sekmeye dönüşte yeniden başlamaz).
    /// 🔒 Nöbet: tools/numbers/x333_lfa_acilis_guard.py.
    @State private var kademe = 0
    @State private var kademeBasladi = false
    private static let sonKademe = 2
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            kademe += 1
            kademeIlerlet()
        }
    }

    // Ryu Etkisi — kuşanılan doktrin LFA ritüelinin kalbinde konuşur:
    // streak halosu doktrin renginde yanar, kilometre taşı geçişi doktrin
    // sesiyle mühürlenir, felsefe satırı hero'nun altında durur. @AppStorage
    // equip frekansında yazılır (tap frekansı DEĞİL); kuşanma yoksa mevcut
    // amber davranış bit-for-bit korunur (self-gating).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    // 15s polling ve WS rawCombo onChange'i kaldırıldı: birlikte network
    // stampede (/intel/progress 20+ paralel timeout) + AttributeGraph cycle
    // üretiyorlardı. Re-sync artık event-driven (gameActionPerformed).
    // syncPulse/lastSyncDate state'leri ile liveStatusFooter da bu refactor'da
    // kaldırıldı (silent footer ekrana minimum eklenti yapıyordu).

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                // X60: ⓘ bandın kardeşi (547 B1 `replay:`) — bindirme «DAY ONE»u örtüyordu. Terminal ile aynı.
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "", replay: .streak)

                // 2026-05-04 — LFA pages cross-page sticky pair-card.

                // 2026-05-04 — Terminal pattern parite: StarfieldBackdrop ve
                // sarmalayan ZStack(.top) kaldırıldı.
                // X333 (denetim 11-16) — kaydırma kabı + yapışkan kart 0. KADEMEDE: SK'de üst çubuk + ray bu kabın
                // içindedir (`LFAYapiskanIcerik` → `SKCamCubuk`, `skCubukIcerikte`). Kap 1. kademeye ertelenince
                // Pro › STREAK çipine her basışta ve itilen sayfada çubuk + ray bir-iki kare YOK çiziliyordu (kayıt:
                // `TF-2017-kanit/x333-hiz/OLCUM.md` § 7). Chrome ilk karede; kademelenen yalnız İÇERİK.
                ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    // X265: kart kaydırma kabının sabitlenen başlığı; SK itilen ekranında çubuk içerikte.
                    LFAYapiskanIcerik(mod: .hub) {
                    if kademe >= 1 {   // X333 kademe 1 — başlık + hero + gün sınırı + karolar
                    VStack(spacing: normalizeHeight(20)) {
                        // Page header — HUD title + info button
                        streakPageHeader
                            .padding(.top, normalizeHeight(8))
                            // Ryu Etkisi — chrome accent'i oturumda TEK kez içeri açılır (yalnız
                            // doktrin kuşanılmışsa). Guard !chromeRevealed → tab yeniden
                            // göründüğünde tekrar tetiklenmez. Mekaniğe/sayıya temas yok.
                            // X333: tetik başlık KURULUNCA (1. kademe); kök `.onAppear`ında başlık henüz
                            // yoktu — sonradan gelen çizgi açılmış doğar, açılış hareketi eksilirdi.
                            .onAppear {
                                if worn != nil && !chromeRevealed {
                                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.7))) {
                                        chromeRevealed = true
                                    }
                                }
                            }

                        streakHero
                            .padding(.top, normalizeHeight(8))
                            .coachmarkAnchor("streak.hero")

                        // THE ROAD — kırılma gerçeği. Sunucu söyledi (tek atış),
                        // VM oturum boyunca tutuyor; seri 2'ye yürüyünce düşer.
                        if let brk = signalVM.roadBreak {
                            roadBreakCard(brk)
                        }

                        // Gün sınırı hero'nun HEMEN ALTINDA: oyuncunun "bugün
                        // ne kadar vaktim kaldı" sorusu ekranın tepesinde
                        // cevaplanır (referans analizi G40 — geri sayım
                        // checklist'in tepesinde duruyor, dibinde değil).
                        dayBoundaryLine

                        chainsAndBonusRow

                        if kademe >= 2 {   // X333 kademe 2 — düşüş oranı kartı ve altı
                        dropAnalysisCard
                            .id("streak.drop")
                            .coachmarkAnchor("streak.drop")

                        streakFramesShowcase

                        statsRow

                        howToCard

                        playButton
                            .padding(.top, normalizeHeight(8))
                            .id("streak.play")
                            .coachmarkAnchor("streak.play")
                        }   // X333 kademe 2

                        Spacer(minLength: normalizeHeight(40))
                            .id("streak.son")   // X60b: sayfa sonu (`-sk_streak_kaydir streak.son`)
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    }   // X333 kademe 1
                    }
                }
                .refreshable {
                    triggerSyncedRefresh()
                }
                #if DEBUG
                // KARE ARGÜMANI `-sk_streak_kaydir <id>` (X60) — sayfanın alt kartlarına (rozetler · istatistik ·
                // PLAY) kaydırır; dokunuşsuz kare. Emsal `-sk_terminal_magaza`. RELEASE'te yok.
                .onAppear {
                    let a = ProcessInfo.processInfo.arguments
                    guard let ix = a.firstIndex(of: "-sk_streak_kaydir"), ix + 1 < a.count else { return }
                    let hedef = a[ix + 1]
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                        proxy.scrollTo(hedef, anchor: .bottom)
                    }
                }
                #endif
                .onChange(of: coachmark.scrollToken) { _, _ in
                    guard coachmark.activeScreen == .streak,
                          let sid = coachmark.currentStep?.scrollID else { return }
                    withAnimation(RDLMotion.honest(.easeInOut(duration: RDLMotion.settleSuresi))) {
                        proxy.scrollTo(sid, anchor: .center)
                    }
                }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // X333 — kademeli kuruluş bir kez başlar (sekmeye her dönüşte değil).
        .onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }
        .onAppear {
            // X333 — HAZIR SİNYALİ (yönlendiricinin perde sözleşmesi, `MainFlowRouter.triggerNavLoading`): itilen öteki
            // ekranlar bunu `.pageTitle` ile verir (`PageTitleModifier`); bu sayfa başlığı elle yazdığı için vermiyordu →
            // sayfa İTİLDİĞİNDE 120 ms'lik süre doluyor, yükleme perdesi kurulmuş sayfayı örtüyordu (kayıt:
            // `TF-2017-kanit/x333-hiz/OLCUM.md` § 8). Perde bekleme göstergesidir, geçiş süsü değil.
            router.dismissNavLoading()
            triggerSyncedRefresh()
            // Plan §59 — Page title sol-üst Top-Navigator'un yukarısında.
            router.pageTitle = AppLocale.t("lfa.hub.name")
            if !disclaimerVM.showFirstLaunchModal {
                coachmark.startIfNeeded(.streak)
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { coachmark.startIfNeeded(.streak) }
        }
        // Event-driven re-sync — Omegatsu / streak claim sonrası tek fetch.
        // 15s polling YOK, WS rawCombo dependency YOK (cycle + stampede risk).
        .onReceive(NotificationCenter.default.publisher(for: .gameActionPerformed)) { _ in
            triggerSyncedRefresh()
        }
        .onChange(of: signalVM.signalProgress?.currentStreak) { old, new in
            guard let new, new > 0, old != new else { return }
            // THE ROAD (F04 §5.5) — burada yalnız günün YUMUŞAK NABZI kalır.
            // Kilometre taşı seremonisi sunucu-otoriterdir (`pendingCeremony`
            // → `SignalViewModel.handleRoad` → AchievementCelebrationHost);
            // ses/haptik AUTHORITY seremonidedir, burada ÇİFTLENMEZ. Bu dosya
            // merdiveni BİLMEZ: `StreakTier.milestones` ne okunur ne kutlanır.
            withAnimation(RDLMotion.honest(.spring(response: 0.25, dampingFraction: 0.5))) {
                streakPulse = true
            }
            SFXManager.shared.haptic(.medium)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.7))) {
                    streakPulse = false
                }
            }
        }
        .sheet(isPresented: $showTutorial) {
            StreakTutorialSheet()
        }
    }

    // MARK: - Page Header (title + info button)

    private var streakPageHeader: some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            Image(systemName: "flame.fill")
                .font(.system(size: normalize(12), weight: .bold))
                .foregroundStyle(StreakPalette.focusHeat)

            Text(AppLocale.t("streak.hub.protocol"))
                .foregroundStyle(StreakPalette.focusHeat)
                .rdlYazi(.bolum)

            Spacer()

            // X60-D (548 çapraz #7) · tek ⓘ reçetesi: üst şeritle aynı `RDLInfoButton`
            // (sabit 44 pt dokunma, dairesiz). Elle çizilen daire SE'de 20,5 pt / ~36 pt
            // dokunmaya düşüyordu. Simge sağ kenar payına oturur (üst şerit gibi);
            // dikey -8 ile satır 28 pt kalır, dokunma alanı 44 pt.
            RDLInfoButton(ikonHizasi: .trailing, accessibility: AppLocale.t("coachmark.replay.a11y")) {
                showTutorial = true
            }
            .padding(.vertical, -8)
        }
        // Ryu Etkisi — HUD başlığının altında kuşanılan doktrin accent'i ince
        // bir çizgi olarak SOLDAN sağa açılır (tek-atış scaleEffect, GPU-only).
        // Kuşanma yoksa çizgi hiç render olmaz → başlık BİREBİR mevcut amber
        // görünümünde kalır. Kopya/layout değişmez, üstüne katman.
        .overlay(alignment: .bottomLeading) {
            if let worn {
                Capsule()
                    .fill(worn.accent)
                    .frame(width: normalizeWidth(54), height: normalize(2))
                    .shadow(color: worn.accent.glowShadow(), radius: chromeRevealed ? 5 : 0)
                    .scaleEffect(x: chromeRevealed ? 1 : 0, anchor: .leading)
                    .opacity(chromeRevealed ? 0.85 : 0)
                    .offset(y: normalizeHeight(9))
                    .allowsHitTesting(false)
            }
        }
    }

    /// SignalProgress fetch — onAppear + gameActionPerformed event'inde.
    private func triggerSyncedRefresh() {
        signalVM.fetchSignalProgress()
    }

    // MARK: - Okunan seri (tek okuma noktası)

    /// Oyuncuya gösterilecek seri — `nil` = ilerleme henüz OKUNMADI.
    ///
    /// 🔴 OKUNAMAYAN SAYI 0 BASILMAZ (2026-10-08, RN `sk-rn-okunamaz` emsali).
    ///   `signalProgress` yalnız başarılı cevapta yazılır; eskiden dört yer
    ///   `currentStreak ?? 0` okuyordu ve ilerleme gelmeden kahraman "DAY ONE",
    ///   karolar "NOT YET / UNMARKED" basıyordu — okununca "12"ye sıçrıyordu.
    ///   "Sunucu 0 dedi" ile "cevap gelmedi" AYRI şeylerdir: ilki sıfır sözü,
    ///   ikincisi `ZeroLaw.unknownTight`. Nöbet: `okunamaz_sifir_guard` (O1·O5).
    private var okunanSeri: Int? {
        guard let p = signalVM.signalProgress else { return nil }
        return DurustSeri.gosterilecek(sayac: p.currentStreak, sonAktifISO: p.lastActiveDate)
    }

    /// Okunmayan sayacın VoiceOver metni — "0" ya da sıfır sözü söylenmez.
    private func bilinmeyenSes(_ label: String) -> String {
        "\(label) \(ZeroLaw.unknown)"
    }

    // MARK: - Hero: Current Streak

    private var streakHero: some View {
        // 🔴 KIRIK SERİ SAYI GÖSTERMEZ (2026-09-13, karne/probe/streak.png).
        //   Kare şunu gösteriyordu:
        //       1
        //       DAY STREAK
        //       Streak broken — restart today
        //   Yani aynı kart hem "bir günlük serin var" hem "serin kırıldı"
        //   diyordu. Sebep: kahraman sayı `currentStreak`i HAM okuyordu,
        //   faz ise `lastActive`ten hesaplanıyor. Sunucu seriyi bir sonraki
        //   oyuna kadar SIFIRLAMIYOR, yani sayı BAYAT kalıyor.
        //   ⇒ Faz KIRIK derken sayı 0 sayılır ve ZERO LAW devreye girer
        //     ("DAY ONE"). Kırık bir seriyi sayıyla göstermek, oyuncuya
        //     sahip olmadığı bir şeyi göstermektir.
        //   ⇒ Karar TEK YERDE: `DurustSeri` (üst şerit de aynı kuralı okur).
        //   ⇒ Okunmadıysa (`nil`) sayı da sıfır sözü de yok: "—" (okunanSeri).
        let okunan = okunanSeri
        let canli = okunan.map { $0 > 0 } ?? false
        // Ryu Etkisi — streak halosu kuşanılan doktrinin renginde yanar
        // (disiplinin en görünür artefaktı senin doktrinin); yoksa amber.
        let color: Color = canli ? (worn?.accent ?? StreakPalette.focusHeat) : StreakPalette.textMuted

        return VStack(spacing: normalizeHeight(8)) {
            // ZERO LAW (Doktrin 2. Kural) — oyundaki EN BÜYÜK sıfır buradaydı:
            // yeni oyuncu bu ekranı açtığında ortada 80pt siyah mono bir "0"
            // duruyordu, yani vazgeçmenin glifi. Sayaç henüz başlamadıysa
            // rakam değil KELİME basılır.
            // Veri uydurma YOK: streak gerçekten 0 iken "1" yazılmaz —
            // "DAY ONE" der, ki bu bir skor iddiası değil bir eşik bildirimi.
            // Tipografi: kelime 34pt + tracking ile rakam kadar ağır durur;
            // sabit yükseklikli kap (96pt) 0→1 geçişinde layout sıçratmaz.
            Group {
                if let streak = okunan, streak > 0 {
                    Text("\(streak)")
                        .font(.monoOlcekli(normalize(80), relativeTo: .largeTitle, weight: .black))
                        .contentTransition(.numericText())
                } else {
                    // OKUNMADI (`okunan == nil`) — "DAY ONE" bir sıfır sözüdür,
                    // okunmamış seriye basılmaz: "—". Aynı kap (96pt) korunur,
                    // okununca sıçrama yok.
                    Text(okunan != nil ? ZeroLaw.dayOne : ZeroLaw.unknownTight)
                        .font(.monoOlcekli(normalize(32), relativeTo: .largeTitle, weight: .black))
                        .tracking(okunan != nil ? normalize(7) : 0)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .frame(height: normalize(96))
            .foregroundStyle(StreakPalette.textBright)
            .shadow(color: color.opacity(canli ? 0.35 : 0.0), radius: streakPulse ? 28 : 14)
            .scaleEffect(streakPulse ? 1.08 : 1.0)
            .accessibilityLabel(okunan.map { ZeroLaw.daysVoice($0) } ?? AppLocale.t("sk.m3.durum.soruluyor"))

            // 2026-05-05 — Streak tier badge: 1d→T7 entry, 76d+→T1 legendary.
            // Hero page'de büyük (48pt) + halo, achievement signature.
            //
            // ═══ 2026-08-11 — SIFIRDA ROZET ÇİZİLMEZ (ölçümle görüldü) ═══
            //
            // `StreakTier.forStreak` `..<7` dalında `.t7` döndürüyor ve bu
            // dal 0'ı DA kapsıyor: hiç oynamamış oyuncu, "DAY ONE" yazısının
            // hemen altında 48pt bir rank rozeti + halo görüyordu.
            //
            // `StreakBadge.swift`in yorumu bunu "UI placeholder" diye
            // gerekçelendiriyor. O gerekçenin ASIL derdi LAYOUT: 0→1
            // geçişinde ekran sıçramasın. Ama bir rank rozeti bir boşluk
            // dolgusu değil, KAZANILMIŞ bir işarettir. İkisi ayrılır:
            // **yer korunur, işaret çizilmez.**
            //
            // Skil hükmü (`referans/24 §8` — "bir arayüz kararı bir eşiği
            // hareket ettiriyorsa motor konuşur"): kazanılmamış rozet
            // KESİNLİK eşiğini düşürür. `13-esikler`in üçüncü hatası bu
            // sınıftır — *"metnin kendi hatalarıyla seviyeleri kazara
            // DÜŞÜRMEK: eksik yapmak değil, ZARAR vermektir."* Rozet bedava
            // verilirse sonraki HER rozet değersizleşir ve merdivenin
            // tamamı anlamını yitirir.
            //
            // Bu, hemen üstteki ZeroLaw kararının birebir ikizidir: orada
            // "vazgeçmenin glifi" (80pt 0) söküldü; burada "kazanılmamışın
            // glifi" sökülüyor. Aynı doktrin, aynı ekran.
            // X60: yuva yalnız seri OKUNMAMIŞKEN (veri gelince kart zıplamasın) ve rozet varken durur.
            // Sunucu "0" dediğinde (DAY ONE) 48 pt boş yuva «DAY ONE» ile alt satır arasında kartın en büyük
            // boşluğuydu (kare X60-549-kare/once/L-en-streak). 0 bilinen bir hâldir; sonradan zıplama yok.
            if okunan != 0 {
                Group {
                    if let streak = okunan, streak > 0 {
                        StreakBadgeView(streak: streak, size: normalize(48), showHalo: true)
                    } else {
                        // Yer korunur (layout sıçramaz), işaret yok.
                        Color.clear
                    }
                }
                .frame(height: normalize(48))
            }

            // ZERO LAW — hero kelimeye düştüğünde alt başlık "DAY ONE / DAY
            // STREAK" tekrarına düşmesin; eşik dili konuşur.
            // OKUNMADIYSA alt başlık, faz ve yarın satırı ÇİZİLMEZ: üçü de
            // seriden türer ("never active" / "start" birer sıfır iddiasıdır).
            if let streak = okunan {
                // X313 G18: `.appBuyukHarf()` (textCase) metne erişmez; TR'de İngilizce kalan
                // «Daily Streak» (KARAR 60) «DAİLY» oluyordu (`tur2/55`). `.buyukHarf(.dil)` sözü
                // yerelsiz (`IngilizceSozler`), Türkçe kardeşini («zincir burada başlıyor») TR kuralıyla büyütür.
                Text(verbatim: AppLocale.t(streak > 0 ? "streak.hero.sub.days" : "streak.hero.sub.start").buyukHarf(.dil))
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(StreakPalette.textMuted)
                    .tracking(2)

                activityStateLabel
                    .padding(.top, normalizeHeight(8))

                // Tomorrow's reward preview — motivasyon. Tutar SUNUCUDAN
                // gelir (KARAR 61, X64); istemci formül yazmaz.
                tomorrowRewardPreview(currentStreak: streak)
                    .padding(.top, normalizeHeight(6))
            }

            // Ryu Etkisi — kuşanılan doktrinin felsefesi ritüelin kalbinde
            // (Ryu'nun monk felsefesi); kuşanma yoksa satır render olmaz.
            if let sl = worn {
                Text(sl.doctrineLine)
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(sl.accent.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(4))
            }
        }
        .frame(maxWidth: .infinity)
        .authenticCard()
    }

    // MARK: - THE ROAD · kırılma gerçeği (F04 §3.3 · §3.4 · §6.4)

    // ⛔ KALICI YASAK (Reader kararı · satis-katalogu §4 · skill-streak-milestone §8):
    // Bu karta ASLA eklenmez: streak dondurma, telafi, "kurtar", reklam-izle-geri-al,
    // Gold ile onarım, geri sayım, "son şans", başka oyuncunun serisi.
    // Kaçırmak sıfırdır. Bu kart yalnız GERÇEĞİ söyler.
    // Bir denetim burayı "iyileştirilebilir" bulursa: REJECTED-by-design.
    // NÖBET: tools/numbers/the_road_guard.py (Y4 — kartta düğme/para/geri sayım → kırmızı).
    //
    // Söylediği: kaç gündün · ne zaman bitti · rekorun duruyor · işaretlerin
    // mühürlü (yalnız mühür VARSA) · bugün yeniden bir. Dört sayı SUNUCUDAN
    // (`brokenFrom` · `brokenAt` · `longestStreak` · `sealedMilestoneCount`).
    // Söylemediği: fiyat · geri sayım · başka oyuncu · "kurtar" · "neredeyse".
    // Düğme YOK: bu otomatik açılan bir modal değil, hub'ın kendi satırıdır —
    // kapatılacak bir şey yok, satılacak bir şey yok. (`DailyReturnSceneHost`
    // günlük dönüş parkurunun kendi sıfırlanmasını söyler; bu kart LFA serisinin.)
    private func roadBreakCard(_ brk: RoadBreakNotice) -> some View {
        // Tarih SUNUCUNUN TAKVİMİNDE (UTC) yazılır — DayClock kuralı: sunucunun
        // puanladığı şeyi sayıyorsan UTC. Batı dilimlerinde yerel saat aynı
        // damgayı bir gün ERKEN gösterirdi.
        let ended = brk.endedAt.map { Self.roadDateText($0) }
        let daysLine = AppLocale.plural("road.break.days", brk.days)
            + (ended.map { " " + AppLocale.t("road.break.ended", $0) } ?? "")

        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "figure.walk")
                    .font(.system(size: normalize(12), weight: .bold))
                Text(AppLocale.t("road.break.title"))
                    .rdlYazi(.bolum)
            }
            .foregroundStyle(StreakPalette.flameRed)

            Text(daysLine)
                .font(.inter(normalize(13), weight: .semibold))
                .foregroundStyle(StreakPalette.textBright)
                .fixedSize(horizontal: false, vertical: true)

            Text(AppLocale.plural("road.break.longest", brk.longest))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(StreakPalette.textMuted)
                .fixedSize(horizontal: false, vertical: true)

            if brk.marks > 0 {
                Text(AppLocale.t("road.break.marks"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(StreakPalette.textMuted)
            }

            Text(AppLocale.t("road.break.dayOne"))
                .foregroundStyle(StreakPalette.laserCyan)
                .rdlYazi(.mantra)
                .padding(.top, normalizeHeight(2))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
        .accessibilityElement(children: .combine)
    }

    private static func roadDateText(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: AppLocale.code)
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateStyle = .medium
        f.timeStyle = .none
        return f.string(from: d)
    }

    // MARK: - Activity state label (today / yesterday / broken)

    @ViewBuilder
    private var activityStateLabel: some View {
        let phase = computeActivityPhase()
        HStack(spacing: normalizeWidth(6)) {
            Circle()
                .fill(phase.color)
                .frame(width: 8, height: 8)
            Text(LocalizedStringKey(phase.label))
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(phase.color)
        }
    }

    private struct ActivityPhase {
        /// Nokta-ANAHTAR (ham dize değil) — SE karne turunda görüldü: bu dört
        /// etiket tek kartta üç Türkçe cümlenin yanında İngilizce duruyordu.
        let label: String
        let color: Color
        // Authenticity D1 (yasa 1,4) — broken faz işareti: ödül önizlemesi
        // bu bayraktan dürüst hesap yapar (backend streak henüz resetlenmemiş
        // olabilir; broken'da gerçek yarınki ödül 1K'dır).
        var broken: Bool = false
    }

    @ViewBuilder
    private func tomorrowRewardPreview(currentStreak: Int) -> some View {
        // ÖDENMEYECEK PARA VAAT EDİLMEZ (2026-08-12, ADIM 5 — denetimin en
        // ağır güven bulgusu: eşik 2 vs 9).
        //
        // Bu satır her açılışta "Yarınki zincir: +NK P1X" yazıyordu — MİSAFİRE
        // ve BAĞLI-AMA-DOĞRULANMAMIŞ hesaba da. Oysa ödeme hattı o iki hâlde
        // `dailyP1xReward = '0'` bırakıyor (mission.progress.service.ts:187-196):
        // seri ilerler, para ÖDENMEZ. Yani ekran, sunucunun ödemeyeceği bir
        // parayı HER GÜN vaat ediyordu. Her gün tekrarlanan bir vaat, her gün
        // tekrarlanan bir kırılmadır.
        //
        // Karar istemcide TÜRETİLMEZ — sunucu `dailyRewardEligible` ile söyler.
        // Alan yoksa (eski sunucu) vaat BASILMAZ: susmak, yanlış vaatten iyidir.
        let eligible = signalVM.signalProgress?.dailyRewardEligible
        // X64 · KARAR 61 — tutar, gün ve "yeniden başlat" SUNUCUDAN okunur
        // (`nextDailyStreakReward`). Eskiden burada `(seri+1) × 1000` ve
        // "kırıksa 1" yazılıydı: kural iki yerde yaşıyordu, ayrıca dün aktif
        // olan oyuncuya "yarın" diyordu (sunucu: bugün). Alan gelmezse sayı
        // UYDURULMAZ, «—»; etiket o durumda yalnız fazdan seçilir.
        // Kısa biçim ("+$50", "+$1.5K") aynı yerde kalır.
        let sonraki = signalVM.signalProgress?.nextDailyStreakReward
        let odulP1x = sonraki.flatMap { Double($0.p1x) }
        let etiket: String = {
            if let s = sonraki {
                if s.restart { return "streak.reward.restart" }
                return s.when == "today" ? "streak.reward.today" : "streak.reward.tomorrow"
            }
            return computeActivityPhase().broken ? "streak.reward.restart" : "streak.reward.tomorrow"
        }()
        HStack(spacing: normalizeWidth(4)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(10), weight: .bold))
                .foregroundStyle(StreakPalette.laserCyan.opacity(0.7))
            if eligible == true {
                Text(LocalizedStringKey(etiket))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(StreakPalette.textMuted)
                Text(verbatim: odulP1x.map { "+" + P1XSymbol.kisaDolar($0, dil: AppLocale.paraDili) } ?? "—")
                    .font(.inter(normalize(11), weight: .bold))
                    .foregroundStyle(StreakPalette.laserCyan)
            } else {
                // Uygun DEĞİL ya da bilinmiyor: zincirin saydığı DOĞRU, ödemenin
                // beklediği DOĞRU — sayı yok, çünkü sayı bu hesaba ödenmeyecek.
                Text(LocalizedStringKey("streak.reward.pending"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(StreakPalette.textMuted)
            }
        }
    }

    private func computeActivityPhase() -> ActivityPhase {
        guard let dateString = signalVM.signalProgress?.lastActiveDate,
              let lastActive = Self.iso8601Formatter.date(from: dateString)
                  ?? Self.fallbackDateFormatter.date(from: dateString) else {
            // ZERO LAW — "Never active" bir yokluk damgasıdır ("hiç"), doktrin
            // dilinde vazgeçmenin akrabası. Eşik dili: henüz başlamadın.
            return ActivityPhase(label: "streak.phase.dayOne", color: StreakPalette.textMuted)
        }

        // K1 (2026-08-12) — GÜN FARKI SUNUCUNUN TAKVİMİNDEN OKUNUR.
        //
        // Eskiden `Self.gregorian` (CİHAZIN yerel saat dilimi) kesiyordu;
        // sunucu ise günü 00:00 UTC'de kesiyor. Türkiye'de 3 saatlik fark
        // iki yönde de yanlış cevap veriyordu ve biri SERİ KAYBETTİRİYORDU:
        // 02:00 TRT'de oynayan oyuncu (UTC'de DÜN) ertesi gün boyunca
        // "Active today" görüyor, güvenip oynamıyor, serisi kırılıyor.
        // Gerekçenin tamamı `DayClock.utcDayDifference` başlığında.
        let days = DayClock.utcDayDifference(from: lastActive)

        if days == 0 {
            return ActivityPhase(label: "streak.phase.activeToday", color: StreakPalette.laserCyan)
        } else if days == 1 {
            return ActivityPhase(label: "streak.phase.playToday", color: StreakPalette.focusHeat)
        } else {
            // Authenticity D1 (yasa 1) — broken bayrağı ödül önizlemesini besler.
            return ActivityPhase(label: "streak.phase.broken", color: StreakPalette.flameRed, broken: true)
        }
    }

    // Render-per-evaluation'da yeni DateFormatter/Calendar alloc'u yapmamak için cache.
    private static let gregorian = Calendar(identifier: .gregorian)
    private static let iso8601Formatter = ISO8601DateFormatter()
    private static let fallbackDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        return f
    }()

    // MARK: - Chains + Bonus Drop Rate row (aktif streak boyunca)

    private var chainsAndBonusRow: some View {
        // OKUNMADIYSA (ilerleme yok ya da sunucu alanı göndermedi) "—":
        // NOT YET / UNMARKED / UNMEASURED birer SIFIR sözüdür, yokluğun değil.
        let ilerleme = signalVM.signalProgress
        let chains = ilerleme?.currentChainCount
        let longestChains = ilerleme?.longestChainCount
        let bestPeakAps = ilerleme?.bestPeakAps

        // ZERO LAW (Doktrin 2. Kural) — chains 0 → "NOT YET", ölçüm alınmadıysa
        // "UNMEASURED", rekor işaretlenmediyse "UNMARKED". Eski "—" de bir
        // yokluk işaretiydi; kelime hem dürüst hem de vazgeçme glifi taşımıyor.
        return HStack(spacing: normalizeWidth(8)) {
            metricTile(
                label: AppLocale.t("streak.metric.chains"),
                value: chains.map { ZeroLaw.count($0) } ?? ZeroLaw.unknownTight,
                hint: longestChains.map { $0 > 0 ? String(format: AppLocale.t("streak.metric.best"), $0) : ZeroLaw.unmarked }
                    ?? ZeroLaw.unknownTight,
                voice: chains.map { ZeroLaw.countVoice($0, label: AppLocale.t("a11y.noun.chains")) }
                    ?? bilinmeyenSes(AppLocale.t("a11y.noun.chains"))
            )
            metricTile(
                label: AppLocale.t("streak.metric.effort"),
                value: bestPeakAps.map { formatPeakAps($0) } ?? ZeroLaw.unknownTight,
                hint: bestPeakAps.map { $0 > 0 ? "APS MR" : ZeroLaw.unmarked } ?? ZeroLaw.unknownTight,
                voice: bestPeakAps.map { ZeroLaw.measureVoice($0, label: AppLocale.t("a11y.noun.peakEffort")) }
                    ?? bilinmeyenSes(AppLocale.t("a11y.noun.peakEffort"))
            )
        }
    }

    /// Single mono-cyan metric tile — minimalist sci-fi.
    /// Tek renk paleti (cyan) — gökkuşağı gürültüsü yerine sessiz HUD görünümü.
    /// ZERO LAW: değer kelimeye düştüğünde punto küçülür + tracking açılır;
    /// sabit yükseklikli satır (34pt) kelime→rakam geçişinde sıçrama yapmaz.
    private func metricTile(label: String, value: String, hint: String, voice: String? = nil) -> some View {
        let isWord = ZeroLaw.isWord(value)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(label)
                .foregroundStyle(StreakPalette.textMuted)
                .rdlYazi(.satir)
            Text(value)
                .font(.monoOlcekli(normalize(isWord ? 15 : 28), relativeTo: isWord ? .footnote : .title2, weight: .black))
                .foregroundStyle(StreakPalette.textBright)
                .tracking(isWord ? 1.5 : 0)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: normalize(34), alignment: .leading)
                .contentTransition(.numericText())
            Text(hint)
                .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(StreakPalette.textMuted)
                .tracking(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(voice ?? "\(label) \(value)")
    }

    /// Peak APS formatı — int-stable display (örn. 47, 153). Anti-cheat cap = 35.
    /// ZERO LAW: ölçüm hiç alınmadıysa "—" değil UNMEASURED.
    private func formatPeakAps(_ value: Double) -> String {
        ZeroLaw.measure(value)
    }

    // MARK: - Stats Row (longest, total executions, level)

    /// GÜN NE ZAMAN BİTİYOR — 43-ekran analizinin en kritik bulgusunun cevabı.
    ///
    /// Sunucu günü 00:00 UTC'de kesiyor (`getToday()` → `Date.UTC`), yani
    /// Türkiye'de saat 03:00. Bu kural bugüne dek HİÇBİR EKRANDA yazmıyordu:
    /// oyuncu serisini kaybediyor ve neden kaybettiğini bilmiyordu. Kaybın
    /// kendisi doktrinin parçası; kaybın SEBEBİNİN gizli olması değil.
    ///
    /// TimelineView — `repeatForever` YOK. Saat oyuncunun KENDİ diliminde
    /// yazılır; sabit dize değildir.
    ///
    /// KADANS (PK-teknik-21): burası günün büyük kısmında reset'ten SAATLER
    /// uzakta duruyor ve Streak Hub uzun bakılan bir ekran — sabit 1Hz'in en
    /// pahalı sitesiydi. Kadans artık kalan süreden türer. Kritik incelik:
    /// `DayClock.isFinalHour` tam 3.600'de dönüyor ve adım bir sonraki eşiğe
    /// KIRPILDIĞI için (CountdownCadence.step) "son saat" amber vurgusu geç
    /// değil TAM zamanında yanar; son 5 dakikada tik yine saniyeliktir.
    private var dayBoundaryLine: some View {
        SKSayacTakvimi(.countdown(deadline: DayClock.nextResetUTC())) { context in
            let final = DayClock.isFinalHour(from: context.date)
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "clock")
                    .font(.system(size: normalize(9), weight: .bold))
                Text(
                    AppLocale.t("streak.dayBoundary", DayClock.localResetClock(now: context.date))
                )
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                Spacer(minLength: 0)
                Text(DayClock.countdownText(from: context.date))
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .skTekSatir()   // X347: «23 sa 59 dk» kırılmaz
                    .accessibilityLabel(DayClock.countdownSesli(from: context.date))   // X347: VoiceOver kısaltmasız süre
            }
            .foregroundStyle(final ? Color.brandAmber.opacity(0.95) : StreakPalette.textMuted)
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(8))
                    .fill(Color.rdlMetin.opacity(0.04))
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel(
                AppLocale.t("streak.dayBoundary.voice", DayClock.localResetClock(now: context.date))
            )
        }
    }

    private var statsRow: some View {
        // ZERO LAW (Doktrin 2. Kural) — LONGEST bir all-time rekordur
        // (UNMARKED), TOTAL PLAYS bir ilerleme sayacıdır (NOT YET).
        //
        // KAZANILMAMIŞ İŞARET SÖKÜLDÜ (2026-08-12, ADIM 5 · K-E): üçüncü kutu
        // "LEVEL" idi ve o sayı SATIN ALINABİLİR — `signalLevel` doğrudan
        // `paidTier`dan türüyor ve Ultimate abonesi ANINDA max seviye alıyor,
        // streak şartı YOK (mission.progress.service.ts:55-62).
        // Yani oyunun tek satın ALINAMAZ ekseninin sayfasında, iki kazanılmış
        // sayının yanında bir satın alınmış sayı duruyordu. Bu sayfada bir
        // sayının orada olması "bunu sen yaptın" demektir.
        //
        // Yerine gelen sayı da kazanılmıştır ve bu sayfanın işini yapar:
        // kendi rekorunu kırmana kaç gün kaldı.
        // OKUNMADIYSA üç karo da "—" (UNMARKED / NOT YET sıfır sözüdür).
        let longest = signalVM.signalProgress?.longestStreak
        let plays = signalVM.signalProgress?.totalExecutions
        // 🔴 KIRIK SERİDE "REKORDASIN" DEMEK (2026-09-13). Ham sayaç
        //    bayattır; `current >= longest` kırık seride de DOĞRU çıkıyor ve
        //    karo "RECORD" yazıyordu — aynı ekranın "Streak broken" cümlesinin
        //    yanında. Kırıkta doğru cevap `longest + 1`: rekoru kırmak için
        //    baştan o kadar gün gerekir.
        let current = okunanSeri
        let toRecord: String = {
            guard let longest, let current else { return ZeroLaw.unknownTight }  // okunmadı
            if longest <= 0 { return ZeroLaw.notYet }        // henüz rekor yok
            if current >= longest { return ZeroLaw.record(current) } // rekordasın
            return "\(longest - current + 1)"
        }()
        return HStack(spacing: normalizeWidth(8)) {
            compactStatTile(label: AppLocale.t("streak.stat.longest"),
                            value: longest.map { ZeroLaw.record($0) } ?? ZeroLaw.unknownTight,
                            voice: longest.map { ZeroLaw.recordVoice($0, label: AppLocale.t("a11y.noun.longestStreak")) }
                                ?? bilinmeyenSes(AppLocale.t("a11y.noun.longestStreak")))
            compactStatTile(label: AppLocale.t("streak.stat.totalPlays"),
                            value: plays.map { ZeroLaw.count($0) } ?? ZeroLaw.unknownTight,
                            voice: plays.map { ZeroLaw.countVoice($0, label: AppLocale.t("a11y.noun.plays")) }
                                ?? bilinmeyenSes(AppLocale.t("a11y.noun.plays")))
            compactStatTile(label: AppLocale.t("streak.stat.toRecord"), value: toRecord)
        }
    }

    /// Mono-cyan compact stat tile — eski multi-color (cyan/blue/purple)
    /// gökkuşağı yerine sessiz, tek-renk HUD strip.
    /// ZERO LAW: kelimeye düşen değer küçük puntoda basılır, satır yüksekliği
    /// sabit (28pt) → rakam geldiğinde layout sıçraması olmaz.
    private func compactStatTile(label: String, value: String, voice: String? = nil) -> some View {
        let isWord = ZeroLaw.isWord(value)
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(label)
                .foregroundStyle(StreakPalette.textMuted)
                .rdlYazi(.satir)
            Text(value)
                .font(.monoOlcekli(normalize(isWord ? 11 : 22), relativeTo: isWord ? .caption2 : .title2, weight: .black))
                .foregroundStyle(StreakPalette.textBright)
                .tracking(isWord ? 1 : 0)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: normalize(28), alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(voice ?? "\(label) \(value)")
    }

    // MARK: - Drop Rate Analysis (detaylı bonus drop tier breakdown)

    /// Backend'deki LFAWaterfallService.BASE_DROP_RATES ile birebir.
    /// Streak multiplier formula: 1 + currentStreak (her gün ×1 ek katkı, OmegatsuMaster pasif gibi).
    private struct DropTierInfo {
        let name: String
        let baseRate: Double      // % cinsinden (0.00009 → 0.00009%)
        let color: Color
        let order: Int
    }

    private static let dropTiers: [DropTierInfo] = [
        DropTierInfo(name: "Primal",  baseRate: 0.00009, color: Color.tierPrimal, order: 0),
        DropTierInfo(name: "Ancient", baseRate: 0.0009,  color: Color.dropAncientKor, order: 1),
        DropTierInfo(name: "Paragon", baseRate: 0.0099,  color: Color.brandGold, order: 2),
        DropTierInfo(name: "Normal",  baseRate: 0.0999,  color: Color.dropNormal, order: 3),
        DropTierInfo(name: "Basic",   baseRate: 1.00,    color: Color.dropBasicGri, order: 4),
    ]

    private var dropAnalysisCard: some View {
        // KAYNAKSIZ SAYI SÖKÜLDÜ (2026-08-12, ADIM 5 — planın adıyla andığı
        // TEK "sayı kalemi"). Kart her tier'ın oranını `baseRate × streak`
        // ile çarpıp SONUCU oyuncunun gerçek şansı olarak basıyordu.
        // Sunucuda böyle bir çarpım YOK:
        //
        //   drop  = base × combo × 0.0001 + base      [lfa.waterfall.ts:43-45]
        //   combo = phaseBaseMul × streakMul × itemMul  [lfa.redis.ts:112-115]
        //           (streakMul YALNIZ Omegatsu fazında, per-tap kazancına)
        //
        // Yani streak drop'u DOLAYLI etkiler — combo'yu hızlandırarak — ve
        // katsayısı 0.0001'dir. `base × streak` bambaşka bir sayıdır:
        // 30 günlük seride oyuncuya Ancient şansını 30 KAT gösteriyordu.
        //
        // Mekaniğe DOKUNULMADI ([[feedback-lfa-locked]]): tablo artık
        // sunucunun kendi taban oranlarını (`lfa.config.ts:16-22` ile birebir)
        // gösteriyor ve o oranı NEYİN oynattığını söylüyor.
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(LocalizedStringKey("streak.drop.title"))
                    .foregroundStyle(StreakPalette.laserCyan)
                    .rdlYazi(.bolum)
                Spacer()
                Text(LocalizedStringKey("streak.drop.badge.perTap"))
                    .foregroundStyle(StreakPalette.textMuted)
                    .rdlYazi(.satir)
            }

            VStack(spacing: normalizeHeight(8)) {
                ForEach(Self.dropTiers, id: \.order) { tier in
                    dropTierRow(tier: tier)
                }
            }

            // 🔴 HİÇBİRİ SATIRI (2026-09-09). Merdiven yalnız DÜŞENLERİ
            // sayıyordu; beş oranın toplamı %1,11079 ve geri kalan %98,88921
            // hiçbir yüzeyde yazmıyordu (kapsam ölçüldü: tüm .swift + EN/TR
            // tabloları + ContentPacks + AppStoreSubmission → 0 açıklama).
            // Söylenmeyen bir olasılık, oyuncunun SESSİZCE kaybettiği bilgidir
            // ve T10 gereği zorluk gizlenemez. Sayı AÇIK yazılır: "bazen
            // düşmeyebilir" gibi yumuşak bir dil kusuru kılık değiştirir.
            //
            // ⚠ Bu ekrandaki tier ORANLARINA DOKUNULMADI — `dropTiers` zaten
            // sunucuyla birebirdi (`Basic: 1.00`). Yanlış olan paywall ve el
            // kitabıydı; doğru olan ekran, ödeme kararının verildiği ekran
            // DEĞİLDİ. NÖBET: tools/numbers/drop_merdiveni_aynasi_guard.py
            Text(LocalizedStringKey("streak.drop.none"))
                .foregroundStyle(StreakPalette.textMuted.opacity(0.9))
                .rdlYazi(.mantra)
                .padding(.top, normalizeHeight(2))

            // Gerçek zincir, tek cümlede — çarpan vaadi yok, mekanizma var.
            Text(LocalizedStringKey("streak.drop.chain"))
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .medium))
                .foregroundStyle(StreakPalette.textMuted)
                .tracking(0.5)
                .padding(.top, normalizeHeight(2))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
    }

    private func dropTierRow(tier: DropTierInfo) -> some View {
        // Taban oran — sunucunun `BASE_DROP_RATES` tablosuyla birebir.
        // İstemci burada HİÇBİR hesap yapmaz (uydurma çarpım sökülmüştü).
        let effective = tier.baseRate
        let progress = min(effective / 100.0, 1.0)

        return HStack(spacing: normalizeWidth(8)) {
            // Tier dot — saturation düşürülmüş, "balon" hissi yerine sessiz nokta
            Circle()
                .fill(tier.color.opacity(0.85))
                .frame(width: normalize(6), height: normalize(6))

            // Kademe adı sunucu anahtarıdır (drop_merdiveni_aynasi Y4) ve [K]; `.bolum`
            // kasası TR'de PRİMAL yapardı → `.kod` (sk-tr-terim-buyuk).
            Text(tier.name.buyukHarf(.kod))
                .foregroundStyle(tier.color.opacity(0.95))
                .frame(width: normalizeWidth(60), alignment: .leading)
                .rdlYazi(.bolum)

            // Progress bar — GeometryReader cycle kaynağıydı; fixed-frame
            // ZStack ile fraction-width Capsule. Animasyon sadece Capsule
            // width transition (parent .animation(.snappy) zinciri yok).
            ZStack(alignment: .leading) {
                // X60-D (548 çapraz #8) · iz görünür tonda: `bgDeepStart` kart zemininde
                // kayboluyor, 2 pt kıymık başıboş tik gibi okunuyordu. Kıymık artık
                // çubuğun başıdır; değer 0 ise hiç çizilmez.
                Capsule()
                    .fill(Color.rdlMetin.opacity(0.08))
                    .frame(height: normalize(4))

                if progress > 0 {
                    GeometryReader { geo in
                        Capsule()
                            .fill(tier.color.opacity(0.85))
                            .frame(width: max(2, geo.size.width * progress), height: normalize(4))
                    }
                    .frame(height: normalize(4))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(KanonikYuzde.yerel(formatTierRate(effective)))   // kaynak EN kanonik (drop_merdiveni nöbeti), gösterim dile göre: TR %0,0999
                .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .bold))
                .foregroundStyle(StreakPalette.textBright)
                .frame(width: normalizeWidth(58), alignment: .trailing)
        }
    }

    /// Multiplier formatı: ×1, ×42, ×1.2K, ×3.4M, ×1.2B
    /// ÇAĞRISIZ (2026-08-12) — tek tüketicisi drop kartındaki `baseRate ×
    /// streak` çarpanıydı; o çarpım kaynaksız olduğu için söküldü. Biçim
    /// bilgisi burada mühürlü kalır (silinmez): streak çarpanı ileride
    /// SUNUCUDAN gelen bir alanla geri döndüğünde basılacağı yer burasıdır.
    private func formatMultiplier(_ value: Double) -> String {
        // SAYI POLİTİKASI §7b.5 (2026-08-20): mühür KORUNDU (silinmez), ama
        // gövde kanonik floor geçidine devredildi — diriltildiği gün HALF-UP
        // ile dirilmesin. Kusurlu biçimi mühürlemek, kusuru mühürlemektir.
        formatToShortNumber(value, dil: AppLocale.paraDili)
    }

    /// Tier rate formatı: 0.00009% → 1.5K% → 1M%
    /// Cap %1.000.000; 100 üstü değerler "guaranteed" anlamı taşır ama büyüklük gösterilir.
    ///
    /// 🔴 AYNI ORAN İKİ EKRANDA İKİ SAYI OLAMAZ (2026-09-14, simülatör turu).
    ///
    /// Eski bantlar YUKARIDAN AŞAĞI kontrol ediliyordu ve taban oranların
    /// ikisini bozuyordu:
    ///   · Normal 0.0999 → `>= 0.01` bandına düşüyor, `%.2f` ⇒ **"0.10%"**
    ///   · Primal 0.00009 → `>= 0.0001` eşiğinin ALTINDA ⇒ **"<0.0001%"**
    /// Oysa aynı sayılar paywall tablosunda TAM basılıyor (0.0999% · 0.00009%).
    /// Yani oyuncu, oyunun en kredibilite-hassas verisini iki yerde iki türlü
    /// okuyordu — ve "0.10%" gerçek oranı YUKARI yuvarlayarak oyunu olduğundan
    /// CÖMERT gösteriyordu.
    ///
    /// ⚠ `drop_merdiveni_aynasi_guard`ın kendi doktrini bu vakayı ADIYLA
    ///   yazmıştı — *"Tolerans YOK (1e-9): '%0,1' gibi bir yuvarlama da
    ///   ayrışmadır"* — ama aynı nöbet bu biçimlendiriciyi KAPSAM DIŞI
    ///   bırakmış ve "§7b.5'teki kendi mührü" demişti. §7b.5 ölçüldü: o madde
    ///   PARA sayılarını (bakiye · fiyat · PnL · maliyet) yönetiyor,
    ///   OLASILIK sayılarını değil. Yani kapsam dışılık, o vakayı kapsamayan
    ///   bir yetkiye dayanıyordu.
    ///
    /// ⇒ %1'in ALTINDA sayı TAM basılır (kanonik oranlar 5 ondalığa kadar
    ///   anlamlı: 0.00009), gereksiz sıfır yazılmaz. Üst bantlar combo ile
    ///   büyüyen değerler için AYNEN kalır — orada büyüklük okunur, hassasiyet
    ///   değil.
    private func formatTierRate(_ value: Double) -> String {
        if value >= 1_000_000 { return "1M%" }
        // §7b.5: floor geçidi + "%" — yerel "%.1fK%%" HALF-UP idi (2_950 → "3.0K%").
        if value >= 1_000 { return formatToShortNumber(value, dil: AppLocale.paraDili) + "%" }
        if value >= 100 { return String(format: "%.0f%%", value) }
        if value >= 1 { return String(format: "%.1f%%", value) }
        if value >= 0.00001 { return Self.tamOran(value) }
        return "<0.00001%"
    }

    /// %1 altındaki oranın TAM yazımı — sondaki gereksiz sıfırlar atılır.
    /// 0.0999 → "0.0999%" · 0.00009 → "0.00009%" · 0.0009 → "0.0009%"
    private static func tamOran(_ value: Double) -> String {
        var s = String(format: "%.5f", value)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s + "%"
    }

    // MARK: - Streak Frames Showcase

    /// Seri rozet merdiveni — oyuncu ilerlerken görsel kimlik kazanır.
    ///
    /// İÇ-A9 (2026-09-04) — 4 UYDURMA KART SÖKÜLDÜ, 7 GERÇEK ROZET GELDİ.
    /// Eskiden burada `StreakFrame` adlı yerel bir yapı ve dört SF Symbols
    /// kartı (yaprak/nişangâh/şimşek/parıltı) duruyordu; kanonik altı eşiğin
    /// yalnız üçü görünüyordu, diskteki yedi rozet varlığı hiç kullanılmıyordu
    /// ("1000" mirasının son kalıntısı). Artık kaynak TEK: `StreakTier`
    /// (allCases · assetName · milestones · forStreak). Eşik burada YAZILMAZ —
    /// `girisGunu` onu `milestones`ten `forStreak` ile türetir; hiçbir
    /// kilometre taşının düşmediği giriş rozeti Gün 1'dir.
    ///
    /// Sıfırda kazanılmış-görünüm YASAK — `streakHero`daki "SIFIRDA ROZET
    /// ÇİZİLMEZ" kararının ikizi: streak 0 → hiçbiri vurgulu, hepsi soluk.
    /// Halo yalnız mevcut kademede. Satılmaz: rozet açan/donduran ürün yok.
    /// Vaat yok: eşik yazılır, tarih/ödül vaat edilmez.
    private static func girisGunu(_ tier: StreakTier) -> Int {
        StreakTier.milestones.first(where: { StreakTier.forStreak($0) == tier }) ?? 1
    }

    private var streakFramesShowcase: some View {
        // 🔴 Bu bloğun kendi kuralı üstte yazılı: "streak 0 → hiçbiri
        //    vurgulu, hepsi soluk". Ham sayaç bayat olduğu için kural kırık
        //    seride UYGULANMIYORDU — oyuncu artık taşımadığı kademeyi halolu
        //    görüyordu.
        // ⚖ GEREKÇELİ İSTİSNA (okunamaz rolü): seri OKUNMADIYSA merdiven
        //   KİLİTLİ çizilir — kazanılmış görünüm yalnız kanıtla açılır ve
        //   karolar sayı/sıfır sözü basmaz (eşik etiketi "DAY 7+" oyuncunun
        //   sayısı değil, merdivenin). RN merdiven emsaliyle aynı hüküm.
        let streak = okunanSeri ?? 0
        let current = StreakTier.forStreak(streak)

        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "rectangle.3.group.fill")
                    .font(.system(size: normalize(12), weight: .semibold))
                    .foregroundStyle(StreakPalette.flowPurple)
                // X60: kart başlığı rolü — öteki Streak kartları gibi `.bolum` + kendi aksanı (Inter 14 beyazdı).
                Text(AppLocale.t("streak.badges.title"))
                    .foregroundStyle(StreakPalette.flowPurple)
                    .rdlYazi(.bolum)
            }

            // t7 (giriş) solda, t1 (efsane) sağda — merdiven soldan sağa tırmanır.
            HStack(alignment: .top, spacing: normalizeWidth(4)) {
                ForEach(StreakTier.allCases.reversed(), id: \.rawValue) { tier in
                    badgeRung(tier, streak: streak, current: current)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
    }

    private func badgeRung(_ tier: StreakTier, streak: Int, current: StreakTier) -> some View {
        // rawValue küçüldükçe kademe YÜKSELİR (t1 efsane, t7 giriş). Kazanılmış
        // = mevcut kademe ve altı; sıfır seride HİÇBİRİ (hero kararı).
        let earned = streak > 0 && tier.rawValue >= current.rawValue
        let isCurrent = streak > 0 && tier == current

        return VStack(spacing: normalizeHeight(4)) {
            ZStack {
                if isCurrent {
                    // Halo yalnız mevcut kademede — `StreakBadgeView(showHalo:)`
                    // ile aynı dil (accent radyal, dışa doğru sönen).
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [tier.accentColor.opacity(0.45), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(30)
                            )
                        )
                        .frame(width: normalize(56), height: normalize(56))
                }
                Image(tier.assetName)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: normalize(34), height: normalize(34))
                    // Kilitli: renksiz + soluk. Kazanılmamış rozet KAZANILMIŞ
                    // gibi durursa sonraki her rozet değersizleşir.
                    .saturation(earned ? 1 : 0)
                    .opacity(earned ? 1 : 0.35)
            }
            .frame(height: normalize(56))

            Text(String(format: AppLocale.t("streak.frame.dayPlus"), Self.girisGunu(tier)))
                .font(.inter(normalize(8), weight: .bold))
                .foregroundStyle(
                    isCurrent
                        ? tier.accentColor
                        : StreakPalette.textMuted.opacity(earned ? 0.9 : 0.5)
                )
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - How-to Card

    private var howToCard: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(12), weight: .semibold))
                    .foregroundStyle(StreakPalette.laserCyan)
                Text(LocalizedStringKey("streak.how.title"))
                    .foregroundStyle(StreakPalette.laserCyan)
                    .rdlYazi(.bolum)
            }

            // 2026-08-12 — bu paragraf DOĞRU ve olduğu gibi kalır: zinciri
            // "streak → daha büyük combo → daha iyi drop" diye anlatıyor ki
            // sunucudaki gerçek yol da budur (lfa.redis.ts:112-115 →
            // lfa.waterfall.ts:43-45). Yalan paragrafta değil, drop kartının
            // `baseRate × streak` çarpımındaydı; o söküldü.
            // (Eski yorum sökülen çarpımı tarif ediyordu — güncellendi.)
            Text(LocalizedStringKey("streak.how.body"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(StreakPalette.textMuted)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
    }

    // MARK: - Play Button → LFA

    private var playButton: some View {
        // 2026-08-11 — sıfırda "CONTINUE" demek, olmayan bir şeyin devamını
        // vaat etmektir. Aynı ekranın hero'su "DAY ONE / the chain starts
        // here" derken buton "seriyi SÜRDÜR" diyordu: tek ekranda iki farklı
        // gerçek. ZeroLaw'ın eşik dili butona da uygulanır.
        // 🔴 O KUSUR GERİ GELMİŞTİ (2026-09-13). Yukarıdaki 2026-08-11
        //    notu "hero DAY ONE derken buton SÜRDÜR diyordu" kusurunu
        //    kapatıyor — ama ham sayaç üzerinden. Hero artık `DurustSeri`den
        //    geçtiği için kırık seride hero "DAY ONE", buton yine
        //    "CONTINUE STREAK" diyordu: aynı kusur, başka kapıdan.
        // ⚖ GEREKÇELİ İSTİSNA (okunamaz rolü): bu bir EYLEM etiketidir, sayı
        //   değil — seri okunmadıysa "zinciri başlat" der (LFA'ya aynı kapı);
        //   olmayan bir zincirin "devamı" vaat edilmez.
        let hasChain = (okunanSeri ?? 0) > 0
        // X60 (547 B2): birincil eylem ORTAK tuşta — Terminal'in Buy tuşuyla aynı yazı, köşe ve 44 pt boy.
        // İkon (`scope`), renk (laserCyan), titreşim ve hedef (LFA) aynen.
        return NewActionButton(
            name: AppLocale.t(hasChain ? "streak.cta.continue" : "streak.cta.begin"),
            ikon: "scope",
            backgroundColor: StreakPalette.laserCyan,
            emitDefaultHaptic: false
        ) {
            hapticFeedback()
            router.pushLFA()
        }
    }
}

#Preview {
    StreakHubView()
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
        .environmentObject(RealTimeViewModel())
        .environmentObject(UserViewModel())
}
