//
//  ActivityView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.01.2026.
//

import SwiftUI

struct ActivityView: View {
    @EnvironmentObject var router: MainFlowRouter
    /// ScrollView'un ilk çocuğu — gerçek tepe (A11).
    static let sayfaTepesi = "activity.sayfaTepesi"
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaVM: LFAViewModel
    /// Bağlamsal tutorial — ilk Activity girişinde coachmark turu + ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    // Plan §60 PASS 7 (2026-04-27) — Pro tab AKTİF (showProTab=true PASS 5).
    // Activity tab'ında PnL kartı + CryptoMarket nav section görünür. Mount
    // olunca positionsVM/signalVM/pnlStatsVM scoped observer'lar kurulur
    // (ActivityExtras leaf pattern korunur — body re-render impact minimal).
    private let showExtraModules = true
    /// Sade Classic (plan §0.3 KARAR 2026-09-20; M1-E · E-2, notu §2.4, §9 D2):
    /// Classic'te Activity yalnız altı çekirdek kartla açılır — Item Terminal ·
    /// Loadout · True Position · Daily Streak · Daily Ops · Market Ops — ve tek
    /// `MORE ›` satırı kalan kartları AÇAR (hiçbiri silinmez: çekmecede karşılığı
    /// olmayan kartlar — True Mind, Focus Loop, Signal — burada, satırın altında;
    /// "rayda olmayan her şey çekmecede"nin Classic'te tek karşılığı bu satırdır).
    /// SK'de Activity tam (bayrak `skKabukIcinde`).
    @Environment(\.skKabukIcinde) private var skKabukIcinde
    @State private var sadeAcik = false
    private var sadeClassic: Bool { !skKabukIcinde && !sadeAcik }
    #if DEBUG || SK_K4_ABLATION
    // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`): kimlik başına doğum/ölüm. Yayını yok;
    // anahtar yoksa kayıt yok. Release'te derlenmez.
    @StateObject private var k4Ornek = SKK4Ornek("activity")
    #endif

    /// Activity dünyasının coşku fazı — KAZANILMIŞLIKTAN türer, oyundan değil.
    ///
    /// Emsal: `CryptoView.heaterPhase` (açık pozisyon + uPNL işareti) ve
    /// `LFAPlayView.lfaPhase` (combo penceresi). İkisinin de ortak yasası:
    /// **faz COARSE state'ten türer, per-tap/per-frame değil.** Burada kaynak
    /// çok daha da durağan (5/5 set ve paragon nadiren değişir), yani
    /// `FocusChamberEnvironment`in faz-yükselişi flash'ı bir oturumda en fazla
    /// bir kez ateşlenir — spam riski yapısal olarak yok.
    ///
    /// Merdiven bilinçli olarak DAR:
    ///   · set tamam DEĞİL      → `.idle`      ← bugünkü hâl, DEĞİŞMEZ
    ///   · 5/5 set tamam        → `.active`
    ///   · 5/5 + paragon > 0    → `.ultimate`
    ///
    /// ⚠ Streak ekseni BİLEREK YOK: `signalVM` bu view'da enjekte değil ve onu
    /// eklemek yeni bir gözlemci demek. `StreakHubView` benzer bir bağı
    /// gerekçesiyle reddetmiş (WS güncellemesi → AttributeGraph cycle).
    /// `userVM` ve `lfaVM` ZATEN buradalar — yeni kaynak doğmuyor.

    static let marketKartiCipasi = "activity.marketKarti"

    /// 🔴 KARE ARGÜMANI — `-ch_activity_market`, DEBUG-ONLY (emsal
    /// `-sk_terminal_kaydir`, `-sk_cekmece`: `xcrun simctl` kaydıramaz).
    /// sk-grafik-eksen (10-08): market rozetinin 402 pt karesi kart sayfanın
    /// dibinde, alt çubuğun altında kalıyordu; kapı GERÇEK `scrollTo` yolunu
    /// kullanır (TRUE MIND çıpasıyla aynı). Gecikme: ilk kurulum + kart verisi.
    private func marketKareProbu(_ proxy: ScrollViewProxy) {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-ch_activity_market") else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            proxy.scrollTo(Self.marketKartiCipasi, anchor: .center)
        }
        #endif
    }

    /// SK ray çipi TRUE MIND'ın varışı: kabuk durumundaki çıpa varsa oraya kay.
    private func trueMindCipasinaKay(_ proxy: ScrollViewProxy) {
        let durum = SKKabukDurumu.ortak
        guard let cipa = durum.activityCipasi else { return }
        durum.activityCipasi = nil
        DispatchQueue.main.async {
            withAnimation(RDLMotion.honest(RDLMotion.panel)) {
                proxy.scrollTo(cipa, anchor: .top)
            }
        }
    }

    private var activityChamberPhase: ChamberPhase {
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        guard let worn, worn.isComplete(in: userVM.userItems) else { return .idle }
        let paragon = lfaVM.badgeSlot(forSlot: 1)?.paragon ?? 0
        return paragon > 0 ? .ultimate : .active
    }

    /// X362 (TF 2017 öncesi) — sayfanın süreçteki İLK açılışı tek turda kuruluyordu: Release'te Hang 3 / 3
    /// (642 · 465 · 613 ms; `TF-2017-kanit/x361-activity-bosta/release-activity-ilk-acilis.txt`), Debug'da Microhang.
    /// Pay tek bir görünümde değil: bütün sayfanın ağacı (ilk kez görülen tipler: `swift_conformsToProtocol` +
    /// metadata), bütün sayfanın yerleşimi ve CA commit aynı turdaydı (`TF-2017-kanit/x362-activity-ilk-acilis/`).
    /// İçerik KADEMELİ kurulur (X256 `CryptoView` · X277 `Settings` · X333 emsali) ve kademeler arasında ana thread
    /// GERÇEKTEN boşa düşer (`SKBosta`):
    ///   0 zemin (dünya ortamı + tint + vinyet) + kaydırma kabı + başlık (SK'de üst çubuk + ray bunun içinde: chrome
    ///   kademelenmez — X333 dersi) + ⓘ satırı · 1 ekranın görünen ilk bloğu (SK: gömülü Signal · Classic sade: Item
    ///   Terminal rayı + hero) · 2 kıvrımın altı, ilk dilim (SK: selam şeridi · hero · TRUE MIND; Classic sade: kalan
    ///   kartlar) · 3 teçhizat · rozetler · anahtar şeridi · PnL kartı · 4 LFA kalbi (Instant Combo) · 5 alt bölüm + beyan.
    /// Ölçümle bölündü: 3 kademede kıvrımın altı tek turda 510 ms (Debug, yük ≈ 1 340); 5 kademeli sürümde Release'te
    /// hero + TRUE MIND + teçhizat aynı turda 445 ms (yük 1 465) → o dilim de ikiye bölündü.
    /// Görünüm ve hareket aynı; yalnız ilk ≈ 0,1 sn sayfa yukarıdan aşağı dolar. Sayaç bir kez ilerler, geri dönmez.
    /// Kademe bitmeden çıpaya kayma ve coachmark turu başlamaz (hedefleri 2 – 4. kademede).
    /// 🔒 Nöbet: tools/numbers/x362_activity_acilis_guard.py.
    @State private var kademe = 0
    @State private var kademeBasladi = false
    private static let sonKademe = 5
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            kademe += 1
            kademeIlerlet()
        }
    }

    /// Bağlamsal coachmark turu (ilk Activity girişi) — hedefleri 2 – 4. kademede doğar; kademe bitince başlar.
    private func turuBaslat() {
        guard kademe >= Self.sonKademe, !disclaimerVM.showFirstLaunchModal else { return }
        coachmark.startIfNeeded(.activity)
    }

    var body: some View {

        ZStack(alignment: .top) {
            // Activity artık KENDİ DÜNYAN (kullanıcı: bağ kurulan yer). Zemin,
            // kuşandığın doktrinin canlı ortamı (Still Dōjō / Storm / Forge, sakin
            // idle) — "kendi dünyama girdim". Kuşanılmamışsa nötr colorTabBar.
            // Tap/scroll'a temassız (allowsHitTesting false, içeride).
            // ⚠ 2026-09-15 — BU BLOĞU BİR KEZ SÖKTÜM, YANLIŞTI ve geri kondu.
            //   Reader *"main navigatörün ALTINDAKİNİ"* demişti (simulated-
            //   prices şeridi); ben oyuncunun KENDİ DÜNYASINI söktüm.
            //   Ders: "şu tarz şeyler" gibi bir sınıf cümlesi duyduğumda,
            //   sınıfı KENDİM genişletmeden önce HANGİ nesne olduğunu
            //   doğrulamalıyım — geniş okuma, yanlış yerde yıkımdır.
            FocusChamberEnvironment(
                worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""),
                // 🔴 FAZ BAĞLANDI (2026-08-24) — ölçüm: `phase:` HİÇ geçilmiyordu,
                // yani dünya sonsuza dek `.idle`de (energy tabanı 0,35) kalıyordu.
                // Ustalık, kendi dünyanda GÖRÜNMÜYORDU.
                //
                // ⚠ Üstteki "sakin idle" cümlesi KASITLIYDI ve KORUNUYOR:
                // taban hâl hâlâ `.idle`. Değişen tek şey, kazanılmışlığın bir
                // fark ÜRETMESİ — `PurchaseScreen` nötr kanonuyla aynı mantık
                // ("nötr daha sessiz, ama VAR"; burada tersi: usta daha canlı).
                //
                // Eşik YÜKSEK ve COARSE tutuldu (5/5 ve paragon nadiren değişir):
                // faz değişimi `FocusChamberEnvironment`te tek-atış flash tetikler,
                // kaynak oynak olsaydı flash spam'i olurdu.
                phase: activityChamberPhase,
                // Activity'de LFACore attack/skill (InstantComboView) → chamber logosu
                // ring 2&3 yön çevirir + tap-hızıyla içine girer (video animasyonu).
                driveEnabled: true
            )
            .ignoresSafeArea()

            // 2026-07-19 görsel sentez P8 — kimlik ambiyans tint'i (günlük homeguard).
            IdentityAmbientTint()

            // Elite materyal zemini — alt kenarda ölçülü derinlik vignette'i
            // (Arc/Linear zemin dili). Statik, tek katman, token deepNavy;
            // hero panelini yüzeye kaldırır, LFA çekirdeğine temassız.
            LinearGradient(
                colors: [.clear, Color.deepNavy.opacity(0.5)],
                startPoint: .center,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
//
                ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    // Gerçek tepe işareti — Classic'te `.main` sekmesine kökteyken
                    // tekrar basış (`terminalToggleTradeModeCounter`) buraya kayar
                    // (sk-gezinme 2026-09-26, DENETIM-GEZINME A11: önce hiçbir
                    // şey olmuyordu). 1 pt: 0 pt'lik işarete `scrollTo` oynamaz
                    // (CryptoView `sayfaTepesi` notu). SK bu sayacı yazmaz.
                    Color.clear.frame(height: 1).id(Self.sayfaTepesi)
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    /// Top-Navigator — Activity sayfasında eski büyük versiyon
                    /// (page title + sync strip + 4 metric). Diğer sayfalar
                    /// compact (single-line) HeaderView'ı kullanır.
                    HeaderView(
                        avatarUrl: authVM.user?.avatarUrl ?? "Unknown",
                        compact: false
                    )
                    // Coachmark ⓘ replay — Activity'nin header'ı büyük/dolu
                    // (compact:false) olduğu için ⓘ içerik üstüne sağa konur
                    // (header metrikleriyle çakışmaz).
                    // X60-F C17: sade Classic'te ⓘ kendi satırında duruyordu (durum kartı ile
                    // Dōjō başlığı arasında ~80 pt boş bant, ⓘ sahipsiz). Orada ⓘ Dōjō
                    // başlığının satırına iner (aşağıda, rayın üstüne); bu satır yalnız
                    // Signal'ın başta olduğu düzende kalır.
                    if !sadeClassic {
                        HStack {
                            Spacer()
                            CoachmarkReplayButton(screen: .activity)
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                    }

                    // 🔴 SIGNAL BURAYA MERGE EDİLDİ (2026-09-15 · Reader
                    //    talimatı): *"Signal sayfasını Activity sayfasının
                    //    içine merge et ve main navigatörün ortasına Activity
                    //    koy."* True Position kartı artık oyunun İNİŞ
                    //    sayfasının ilk bloğudur — ayrı bir sayfa değil.
                    //    Gömülü kip: zemin/yenileme/kenar boşluğu KAP sayfanın.
                    //    🔴 ÖLÜ KONTROL KAPANDI (2026-09-22, denetim #24): gömülü
                    //    Signal varsayılan `onOpenMarket: {}` alıyordu — pozisyon
                    //    satırına dokunmak SUSUYORDU. Router'ın `.signal` rotası
                    //    ile aynı varış: pozisyonun evi Terminal.
                    if sadeClassic {
                    if kademe >= 1 {   // X362 kademe 1 — Item Terminal rayı + hero (ekranın görünen ilk bloğu)
                        // Sade Classic — altı çekirdek kart, KARAR sırasıyla.
                        IdentityLinesRail(switchesToTerminal: true)          // Item Terminal
                            // X60-F C17: ⓘ Dōjō başlığıyla aynı satırda, sağda. Dikey hiza
                            // başlığın taban çizgisine bağlı (Dynamic Type'ta kaymaz):
                            // simge merkezi taban çizgisinin 5 pt üstünde = büyük harf ortası.
                            .overlay(alignment: Alignment(horizontal: .trailing, vertical: .firstTextBaseline)) {
                                CoachmarkReplayButton(screen: .activity)
                                    .alignmentGuide(.firstTextBaseline) { d in d[VerticalAlignment.center] + normalize(5) }
                                    .padding(.trailing, normalizeWidth(16))
                            }
                            .padding(.top, normalizeHeight(12))
                    }   // X362 kademe 1
                    } else {
                    if kademe >= 1 {   // X362 kademe 1 — gömülü Signal (ekranın görünen ilk bloğu)
                    Signal(pageName: "Activity", gomulu: true,
                           onOpenMarket: { router.navigateToTerminal(.signal) })
                        #if DEBUG || SK_K4_ABLATION
                        .k4Kart("signal")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                        #endif
                        .padding(.horizontal, normalizeWidth(16))


                    // Lobby Hail (WR rank-crest karşılaması) — seans-başına
                    // ilk girişte takılı doktrin unvanı tek-atış gleam'le
                    // selamlar. Hat yoksa SIFIR iz. Çevre chrome; LFA'ya,
                    // hero'ya, tap zone'a temassız.
                    }   // X362 kademe 1
                    if kademe >= 2 {   // X362 kademe 2 — kıvrımın altı
                    IdentityHailStrip()
                    }   // X362 kademe 2
                    }
                    // #471 — HERO TEK ÖRNEK: sade Classic ile bütün kartlar düzeni AYNI `CharacterHeroCard`ı
                    // paylaşır (aynı yapısal yer, aynı kimlik). Eskiden iki dalın her birinde ayrı bir hero
                    // vardı; «DAHASI ›» dalı değiştirince sade hero'nun `onDisappear`ı gelmedi, ikinci hero
                    // `activity.heroRing` sürücüsünü İKİNCİ kez kurdu (`[AG471]` ölçümü: 1 → 2, denetim 2) →
                    // Debug'da `AmbientGate` assert'i, Release'te iki canlı nabız. Sıra iki düzende de aynen:
                    // sade = ray → hero → …; bütün = Signal → selam şeridi → hero → TRUE MIND → …
                    // Activity KALBİ — bağ hero'su: karakterin (avatar+unvan) +
                    // Ryu-skin loadout'un + yolculuğun (streak/P1X), doktrin
                    // dünyanın üstünde. "Kendi karakterime baktım." (üçü bir arada)
                    if kademe >= (sadeClassic ? 1 : 2) {   // X362: sade düzende kademe 1, bütün düzende kademe 2
                        CharacterHeroCard()                                    // Loadout
                            #if DEBUG || SK_K4_ABLATION
                            .k4Kart("hero")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                            #endif
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(16))
                            .coachmarkAnchor("activity.hero")
                    }
                    if sadeClassic {
                    if kademe >= 2 {   // X362 kademe 2 — kıvrımın altı
                        if showExtraModules {
                            ActivityExtrasPnlCard()                            // True Position
                        }
                        DailyReturnActivityCard()                              // Daily Streak
                        QuestStripView()                                       // Daily Ops
                            .id(SKRayKoku.dailyQuestsCipasi)                   // SK ajan/çekmece DAILY QUESTS çıpası
                            #if DEBUG || SK_K4_ABLATION
                            .k4Kart("quest")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                            #endif
                            .padding(.top, normalizeHeight(12))
                        Button {                                               // Market Ops
                            hapticFeedback()
                            router.selectedBottomTab = .pro
                            router.activeTab = .pro
                        } label: {
                            CryptoMarketActivityCard()
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .id(Self.marketKartiCipasi)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                        Button {
                            hapticFeedback()
                            withAnimation(RDLMotion.honest(RDLMotion.panel)) { sadeAcik = true }
                        } label: {
                            HStack {
                                Text(AppLocale.t("activity.sade.more", value: "MORE"))
                                    .rdlYazi(.dugme)
                                    .skTekSatir()
                                Text(verbatim: "›")
                                    .rdlYazi(.dugme)
                            }
                            .foregroundStyle(Color.rdlVurgu)
                            .frame(maxWidth: .infinity, minHeight: RDLOlcu.dokunmaTabani)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                        .accessibilityLabel(AppLocale.t("activity.sade.more.a11y", value: "Show all cards"))
                    }   // X362 kademe 2
                    } else {
                    if kademe >= 2 {   // X362 kademe 2 — kıvrımın altı
                    // TRUE MIND — hero'nun HEMEN ALTINDA ve bu bir yer tercihi
                    // değil bir SIRA kararı: kart "kim olduğunu" değil "bugün
                    // ne kaldığını" söyler; kimliğin altında durması, ikisinin
                    // ilişkisini kurar (karakter kazanılır, gün ÖDENİR).
                    //
                    // ⚠ TME KARANLIKKEN HİÇ ÇİZİLMEZ — kartın kendi `available`
                    // kapısı var; burada ayrı bir flag kontrolü YOK (iki katmanda
                    // iki kapı, bir gün sessizce ayrışır).
                    TrueMindCard()
                        #if DEBUG || SK_K4_ABLATION
                        .k4Kart("truemind")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                        #endif
                        // TRUE MIND çipinin varışı (M1-E · E-2, notu §9 D8):
                        // çip ayrı ekran açmaz, buraya kayar (`SKRayKoku.trueMindCipasi`).
                        .id(SKRayKoku.trueMindCipasi)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))

                    }   // X362 kademe 2
                    if kademe >= 3 {   // X362 kademe 3 — teçhizat · rozetler · anahtar şeridi · PnL kartı
                    // Equipment slotları (LFA/Terminal/Pro navigasyonu).
                    ActivitySectionLabel(title: AppLocale.t("activity.section.equipment"))
                        .padding(.top, normalizeHeight(24))

                    LFAEquipmentSection()
                        #if DEBUG || SK_K4_ABLATION
                        .k4Kart("equip")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                        #endif
                        .padding(.top, normalizeHeight(12))

                    LFABadgeSection()
                        #if DEBUG || SK_K4_ABLATION
                        .k4Kart("badge")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                        #endif

                    // THE WAY IN — üçüncü yuva kapısı, rozet bölümünün HEMEN
                    // ALTINDA. Kilit bugün sessizdi: oyuncu üçüncü yuvanın
                    // neden kapalı olduğunu hiçbir yerde okuyamıyordu.
                    // Okunamayan kapı zorluk değil gürültüdür.
                    KeyNetworkSerit(kimlik: .ucuncuYuva)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))

                    if showExtraModules {
                        ActivityExtrasPnlCard()
                    }

                    }   // X362 kademe 3
                    if kademe >= 4 {   // X362 kademe 4 — LFA kalbi (Instant Combo)
                    // LFA KALBİNE varış çerçevesi — climax hissi (doktrin renginde).
                    ActivitySectionLabel(title: AppLocale.t("activity.section.lfa"))
                        .padding(.top, normalizeHeight(24))

                    InstantComboView()
                        #if DEBUG || SK_K4_ABLATION
                        .k4Kart("combo")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                        #endif
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                        .id("activity.core")
                        .coachmarkAnchor("activity.core")
                    }   // X362 kademe 4

                    }
                    if showExtraModules && !sadeClassic && kademe >= 5 {   // X362 kademe 5
                        ActivityExtrasNavSection()
                            .id("activity.nav")
                            .coachmarkAnchor("activity.nav")
                    }

                    // 🔴 BEYAN SAYFANIN SONUNDA — READER KARARI (2026-09-15):
                    //    *"kaldıramam dediğin şeyi SAYFANIN SONUNA yaz."* +
                    //    *"beyan ve beyanın yazıldığı kutu KÜTÜK GİBİ duruyor."*
                    //    Metin silinmedi/zayıflamadı; yalnız YERİ değişti.
                    if kademe >= 5 {   // X362 kademe 5 — beyan (sayfanın sonu)
                    TradingDisclaimerFooter()
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(16))
                    }   // X362 kademe 5
                }
                .onChange(of: router.terminalToggleTradeModeCounter) { _, _ in
                    // Classic `.main` kök tekrar basışı → tepeye (A11).
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.28))) {
                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)
                    }
                }
                .onChange(of: coachmark.scrollToken) { _, _ in
                    guard coachmark.activeScreen == .activity,
                          let sid = coachmark.currentStep?.scrollID else { return }
                    withAnimation(RDLMotion.honest(.easeInOut(duration: RDLMotion.settleSuresi))) {
                        proxy.scrollTo(sid, anchor: .center)
                    }
                }
                // TRUE MIND çipi (SK rayı, M1-E · E-2): Activity'nin kartına
                // kayar — ayrı ekran yok (notu §9 D8). Belirişte bir kez okur
                // ve siler; kart karanlıksa (`available` kapısı) çıpa yine
                // yerinde durur, sayfa oraya kayar.
                .onAppear {
                    // X362: çıpanın kartı kıvrımın altında doğar — kademe bitmişse (dönüş) hemen, değilse bitince kayar.
                    if kademe >= Self.sonKademe { trueMindCipasinaKay(proxy) }
                    marketKareProbu(proxy)
                }
                .onChange(of: kademe) { _, k in
                    guard k >= Self.sonKademe else { return }
                    trueMindCipasinaKay(proxy)
                    turuBaslat()
                }
                }

            }

            LFASlashOverlay()
        }
        // X111 — ROL: kök sekme ekranı da itilen ekranlar gibi kapsül altını yumuşatır (CryptoView emsali).
        .modifier(AltKenarSolmasi())
        // Blok 263 — ağ çağrıları `.task` ile sonraki turda (eski
        // `DispatchQueue.main.async` aynı niyetti; tek kalıp, nöbetli).
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik("activity")   // Blok 365 K4 (v) + Blok 371 `kimlik` etiketi; varsayılan kapalı
            #endif
            userVM.getUserItems()
            userVM.getUserWallet()
            lfaVM.fetchEquippedItems()
        }
        .onAppear {
            // Plan §59 PASS 2 — page title sol-üst Top-Navigator yukarısı
            // Sekme ADI (kanonik, çevrilmez: `sk.cip.activity` = "ACTIVITY" iki dilde).
            // Büyük harfle YAZILIR: başlık uygulama yereliyle büyütülür ve TR'de
            // "Activity" → "ACTİVİTY" oluyordu (sk-dil-2). Zincir anahtarı `.kod` ile aynı.
            router.pageTitle = "ACTIVITY"
            // X362 — kademeli kuruluş bir kez başlar (alt sayfadan her dönüşte değil); tur kademe bitince.
            if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }
            turuBaslat()
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { turuBaslat() }
        }
        .refreshable {
            // İŞLEV #4 — dürüst çek-yenile: ekranın gerçek içerikleri tazelenir
            // (quest/daily/badge/pulse dahil), force'lu cüzdan+item. Combine
            // VM'leri await edilemediğinden spinner'a minimum gerçek-iş vuruşu.
            await MainActor.run {
                userVM.getUserItems(forceRefresh: true)
                userVM.getUserWallet(forceRefresh: true)
                lfaVM.fetchEquippedItems()
                lfaVM.fetchBadgeStatus()
                lfaVM.fetchAllBadgeSlots()
                QuestHomeViewModel.shared.fetch()
                DailyReturnViewModel.shared.fetch()
                PulseLedger.shared.refresh()
            }
            try? await Task.sleep(nanoseconds: 600_000_000)
        }
        #if DEBUG || SK_K4_ABLATION
        .k4ActivityIsaret()   // Blok 365 Ö7-K8 ölçüm: yayın sayacı penceresi; varsayılan kapalı
        #endif
    }
}

// MARK: - Kimlik ambiyans tint'i (P8 — statik, equip-frekanslı)

/// Takılı kimlik hattının aksanını Activity zeminine %4 opacity radyal
/// tint olarak sızdırır. Hat yoksa hiç render olmaz. Tamamen statik —
/// animasyon yalnız hat DEĞİŞİMİNDE tek cross-fade.
private struct IdentityAmbientTint: View {
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    // Ryu Etkisi (Dōjō Homeguard) — seans başına İLK Activity açılışında
    // dōjō seni SEÇTİĞİN kimlik olarak selamlar (WR homeguard): ambient
    // tint tek derinleşen nabız atar. Günlük yeniden-bağlanma ritüeli.
    @AppStorage("dojoHomeguardDate") private var homeguardDate: String = ""
    @State private var greetOpacity: Double = 0.04

    private var todayKey: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: Date())
    }

    var body: some View {
        if let line = IdentitySet(rawValue: identityLineRaw) {
            RadialGradient(
                colors: [line.accent.opacity(greetOpacity), .clear],
                center: .top,
                startRadius: 0,
                endRadius: normalizeHeight(420)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeOut(duration: 0.6), value: identityLineRaw)
            .onAppear {
                // Günde bir, one-shot nabız (0.04→0.09→0.04). Töreni/modalı
                // ezmesin diye deneme anında sakinlik kontrolü.
                guard homeguardDate != todayKey,
                      CelebrationExclusion.quietForAutoPresent else { return }
                homeguardDate = todayKey
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { greetOpacity = 0.09 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.7))) { greetOpacity = 0.04 }
                }
            }
        }
    }
}

// MARK: - Kimlik selamı (Lobby Hail — WR rank-crest karşılaması)

/// Takılı doktrin unvanını Activity'nin en üstünde tek satır olarak selamlar
/// (WR lobisinde rank crest present). Seans başına İLK girişte hat aksanında
/// soldan gleam + hafif düşüş; sonraki dönüşlerde anında dinlenme halinde.
/// Hat yoksa hiç render olmaz (self-gating — layout'ta sıfır iz). Tamamen
/// statik chrome, ses yok, repeatForever yok. LFA/InstantComboView'e temassız.
private struct IdentityHailStrip: View {
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    // ADIM-6 [25] — dönüş varyantı: 72h+ aradan sonra şerit unvan yerine
    // aidiyeti İSİMLENDİRİR ("DŌJŌ YERİNİN TUTTU" değil vaat — sadece yer).
    // Sinyal yerel son-chain damgası; DailyReturn karanlıkken de doğru.
    @AppStorage("lfaLastChainTs") private var lastChainTs: Double = 0
    private var returnedAfterBreak: Bool {
        lastChainTs > 0 && Date().timeIntervalSince1970 - lastChainTs > 72 * 3600
    }
    // HeaderGoldCoin emsali seans-ömrü bayrağı: gleam süreç başına bir kez.
    private static var hailedThisSession = false
    @State private var appear = false

    var body: some View {
        if let line = IdentitySet(rawValue: identityLineRaw) {
            HStack(spacing: normalizeWidth(8)) {
                // Crest tick — hat aksanında kısa hairline; girişte soldan gleam.
                Rectangle()
                    .fill(line.accent)
                    .frame(width: normalize(14), height: 1)
                    .scaleEffect(x: appear ? 1 : 0, anchor: .leading)

                Text(returnedAfterBreak ? AppLocale.t("identity.hail.held") : line.title)
                    .foregroundStyle(line.accent)
                    .rdlYazi(.bolum)

                // Dinlenme hairline — banner hissi; kalan genişliği doldurur.
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [line.accent.opacity(0.22), .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1)
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .opacity(appear ? 1 : 0)
            .offset(y: appear ? 0 : normalizeHeight(-4))
            .allowsHitTesting(false)
            .onAppear {
                if Self.hailedThisSession {
                    appear = true                       // dinlenme hali, animasyon yok
                } else if CelebrationExclusion.quietForAutoPresent {
                    Self.hailedThisSession = true
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.6).delay(0.15))) { appear = true }
                    // SAHNE GİRİŞ TÖRENİ (homecoming) — Activity dünyası da hail ile
                    // senkron IGNITE olur; FocusChamberEnvironment dinler.
                    NotificationCenter.default.post(name: .doctrineArenaIgnite, object: nil)
                } else {
                    appear = true                       // modal üstte — sessizce göster, gleam'i harcama
                }
            }
        }
    }
}

// MARK: - Section label (destekleyici katman başlığı — authentic app rengi)

/// Section başlığı (WR/Linear hiyerarşi dili): ince tick + monospace başlık +
/// sönümlenen hairline. Renk AUTHENTIC brandCyan (Terminal/Pro tutarlı — kullanıcı:
/// yapısal chrome doktrin değil app rengi olmalı). Girişte tek-atış (repeatForever YOK).
private struct ActivitySectionLabel: View {
    let title: String
    @State private var appear = false
    private let accent: Color = .brandCyan

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            RoundedRectangle(cornerRadius: 2)
                .fill(accent.opacity(0.75))
                .frame(width: normalize(3), height: normalize(12))
            Text(title)
                .foregroundStyle(Color.rdlMetin.opacity(0.85))
                .rdlYazi(.bolum)
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.18), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
        }
        .padding(.horizontal, normalizeWidth(16))
        .opacity(appear ? 1 : 0)
        .offset(x: appear ? 0 : normalizeWidth(-6))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.1)) { appear = true }
        }
    }
}

// MARK: - Activity Extras (re-enable için scoped observer host'ları)
// showExtraModules=false iken mount olmaz; positionsVM/signalVM/pnlStatsVM subscription'ları
// LFA-only launch'ta hiç kurulmaz.

private struct ActivityExtrasPnlCard: View {
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel

    // Dalga 4 P5d — soğuk kart katlaması: hiç pozisyon geçmişi olmayan
    // yeni hesapta (veri nil / tümü sıfır) kart hiç render olmaz;
    // LFACore ilk screenful'a yaklaşır. Daily Return self-gating deseni.
    private var hasSignal: Bool {
        guard let data = pnlStatsVM.pnlStats?.data else { return false }
        return data.pnl24h.percentage != 0 || data.pnl7d.percentage != 0
    }

    var body: some View {
        // Blok 373 — SIFIR-YÜKSEKLİKLİ ÇAPA (`LFABadgeSection` / `TrueMindCard`
        // ile aynı rol): `pnlStats` nil ve `isLoading` false iken eski `Group`
        // boştu → `.task` koşmadı → `getPnlStats` yalnız bir oyun eyleminden
        // sonra (`gameActionPerformed`) gidiyordu. Çapa hep var, ölçüsü 0.
        VStack(spacing: 0) {
            Color.clear.frame(height: 0)
            if hasSignal || pnlStatsVM.isLoading {
                // dalga-8 (2026-10-03): çip PARA basar ama `percentage` (yüzde)
                // geçiyordu — %12,5 "X⃒12.50" diye okunuyordu. Para alanı
                // `value` (P1X, `p1xelScore.service.ts` calcPnL); ÷100 çipte.
                ActivityPnl(
                    pnl24h: pnlStatsVM.pnlStats?.data.pnl24h.value ?? 0,
                    pnl7d: pnlStatsVM.pnlStats?.data.pnl7d.value ?? 0,
                    isLoading: pnlStatsVM.isLoading
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(32))
            }
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`); davranış aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            pnlStatsVM.getPnlStats()
        }
    }
}

private struct ActivityExtrasNavSection: View {
    @EnvironmentObject var router: MainFlowRouter
    // W8 (F4.2/6) — hairline'ın komşu-koşulu: DailyChallenge kartı self-gating
    // (challenge nil → kart yok); ayıraç da aynı kaynağa bakar ki kart yokken
    // yan yana anlamsız çizgi kalmasın. Kartın KENDİSİ sarılmaz — fetch
    // tetikleyicisi kartın görünmez leaf'inde yaşıyor, kart mount olmalı.
    @ObservedObject private var dailyChallengeVM = DailyChallengeViewModel.shared

    var body: some View {
        Group {
            // 2026-05-03 — Sıralama: Daily Challenge → Crypto Market → LFA.
            // Üçü de aynı HUD anatomisinde (HoloFrame + hero glyph + monospace
            // tracker + gradient CTA), accent'ler farklı:
            //   • Daily Challenge — .orange (DAILY OP)
            //   • Crypto Market   — .cyan   (MARKET OPS, GAMEPLAY ONLY chip)
            //   • LFA             — .purple (FOCUS LOOP, ultimate flow)
            // ANA EKRAN VİTRİNİ — üç doktrin hattının ilk-bakış sergisi
            // (herkese görünür; Merchant'a inen canlı yol).
            IdentityLinesRail(switchesToTerminal: true)
                .padding(.top, normalizeHeight(16))

            // FAZ-2 — Daily Return kartı (self-gating: server available:false
            // iken EmptyView, layout'ta sıfır iz — dark-launch). Üst padding
            // kartın İÇİNDE (available dalı) — karanlıkta hayalet boşluk kalmaz.
            DailyReturnActivityCard()

            // Dalga 12 (FAZ-2 quest) — günlük görev şeridi (self-gating,
            // QUESTS_ENABLED kapalıyken sıfır iz).
            QuestStripView()
                .id(SKRayKoku.dailyQuestsCipasi)   // SK ajan/çekmece DAILY QUESTS çıpası (D-a)
                #if DEBUG || SK_K4_ABLATION
                .k4Kart("quest")   // Blok 365 K4 (iv) ölçüm anahtarı; varsayılan kapalı
                #endif
                .padding(.top, normalizeHeight(12))

            // Community — Order presence (self-gating: Order yoksa/kapalıysa
            // sıfır iz). Aidiyetin her gün görünürlüğü — "yalnız değilsin."
            OrderPresenceCard()
                .padding(.top, normalizeHeight(12))

            DailyChallengeActivityCard()
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))
                .onTapGesture {
                    SFXManager.shared.playEnhanced(.tab, haptic: .light)
                    router.pushDailyChallenge()
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun

            // W8 — ayıraç yalnız üst komşusu (DailyChallenge kartı) gerçekten
            // çizildiyse var; kart self-gating olduğu için koşul aynı kaynaktan.
            if dailyChallengeVM.challenge != nil {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.05))
                    .padding(.top, normalizeHeight(12))
                    .padding(.horizontal, normalizeWidth(16))
            }

            CryptoMarketActivityCard()
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .onTapGesture {
                    hapticFeedback()
                    router.selectedBottomTab = .pro
                    router.activeTab = .pro
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
                .padding(.top, normalizeHeight(12))
                .padding(.horizontal, normalizeWidth(16))

            // Dalga 3 kademelendirme — LFA nav kartı kompakt satır (LFA
            // zaten ekranın üstünde LFACore olarak yaşıyor; üçüz kart
            // tekrarı kırıldı). Daily tam kart, Market dokunulmadı.
            LFAActivityCard(
                onEnter: { router.pushLFA() },
                compact: true
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))

            // Faz A — GAME MODULES girişi (self-gating: hiçbir modül
            // available değilken SIFIR iz). LFA kalp — kart LFA'nın ALTINDA.
            GameModulesCard()
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(24))
        }
        // X217 — buradaki `.task` (hedefsiz `refreshPositions`) doğduğundan beri ölüydü:
        // çağrı `guard let status = targetStatus` ile hiçbir şey yüklemiyordu. Kartın
        // «N OPEN» sayısı ekrandan bağımsız beslenir: WS aboneliği → Server `positionsReady` /
        // `positionsDirty` → `PositionsViewModel` OPEN + CLOSED (x189 K yasası). Nöbet: x217_hedefsiz_cagri_guard.
    }
}

#Preview {
    ActivityView()
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAViewModel())
        .environmentObject(LFAStore())
        .environmentObject(PositionsViewModel())
        .environmentObject(PnlStatsViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(MainFlowRouter())
}
