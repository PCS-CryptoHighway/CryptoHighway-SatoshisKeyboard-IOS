//
//  HeaderView.swift — Top-Navigator (LEGACY WRAPPER)
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
//
//  ⚠️ Bu struct artık eski avatar/gold/p1x layout'unu RENDER ETMEZ.
//  29 callsite'de imza korunsun diye `HeaderView(avatarUrl:)` API'si kalıyor —
//  ama içeriği `TopNavigatorBar`'a delegate ediyor (transform, not delete).
//  avatarUrl parametresi backward-compat için kabul edilir, ignore edilir.
//

import SwiftUI

struct HeaderView: View {
    /// R0 MUTE (§7b.3) — performans SÜRERKEN online sayısı rakamla basılmaz.
    /// Varsayılan `true`: hiçbir mevcut çağıran değişmez, yalnız `LFAPlayView`
    /// `false` geçer. `TopNavigatorBar`a DOKUNULMAZ (belgenin kendi sınırı).
    var showsCounts: Bool = true
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    // ADIM-6 kapsül tetiği — chainSurface adlandırması (compactBody).
    @EnvironmentObject var coachmark: TutorialCoordinator
    @Environment(\.pageContext) private var activeContext
    @Environment(\.openSidebar) var openSidebar

    let avatarUrl: String
    /// 2026-05-02 (kullanıcı direktifi): Activity dışındaki tüm sayfalarda
    /// minimalist tek satır kompakt nav default. Activity'de eski büyük
    /// `TopNavigatorBar` (page title + sync + 4 metric) korunur — explicit
    /// `compact: false` geçilir.
    var compact: Bool = true
    /// X60 (Reader 2026-11-08 · 549 bulgusu B1) — ekranın tur tekrar ⓘ'si.
    /// Eskiden çağıranlar `.overlay(alignment: .trailing)` ile bindiriyordu:
    /// bindirme bandı DARALTMAZ, `ViewThatFits` tam genişliği görüp uzun
    /// satırı seçiyor ve ⓘ seri dilimiyle ve sağ chevron'la üst üste
    /// biniyordu (18 Pro'da «DAY ONE» ⓘ altında, SE'de hiç yok). 547d: satır
    /// içi yuva da seri dilimini düşürdü (402 pt'de bile); ⓘ artık kapının
    /// KENAR PAYINDA, süs ›'nin yerinde — merdivenden genişlik almaz, metne
    /// binmez (simge kenara yaslı, 44×44 kutu). Ayrıntı: `gate` bindirmesi.
    var replay: CoachmarkScreen? = nil

    // LFA-only launch flag'leri — legacy layout aktif değil; korunuyor (transform).
    private let showUPNL = false
    private let showStreakIndicator = false

    /// SK kabuğunun bayrağı (A8; M1-E · E-2 itilen ekranlara da yayıldı):
    /// SK'de bu başlık HİÇ çizilmez — üst çubuk (`SKUstBar`) avatar, ☰,
    /// bakiye, seri ve canlılık noktasını taşır; gezinme çubuğunu
    /// `SKKabuk`/`SKItilenKabuk` gizler. Classic bayrağı hiç yazmaz ⇒ aynen.
    @Environment(\.skKabukIcinde) private var skKabukIcinde

    var body: some View {
        if !skKabukIcinde {
            Group {
                if compact {
                    compactBody
                } else {
                    TopNavigatorBar()
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Kompakt tek satır nav — page title + online + streak. 2026-05-03
    /// kullanıcı direktifi: CHAINS ve EFFORT metric'leri kaldırıldı,
    /// minimalist okunabilirlik için sadece üç bilgi kalır.
    /// Zincir satırının TEK varyantı. `ViewThatFits` merdiveninin basamağı.
    ///
    /// `live`/`streak` `nil` geçilirse o dilim ÇİZİLMEZ — küçültülmez,
    /// kırpılmaz. Merdivenin anlamı budur: sığmayan dilim KÜÇÜLMEZ, DÜŞER.
    ///
    /// ⚠ `minimumScaleFactor` YALNIZ en dar basamakta (`live == nil`) var.
    ///   Üst basamaklarda olsaydı SwiftUI "küçülerek sığdım" der ve merdiven
    ///   hiç çalışmazdı — tam olarak `settings` karesindeki kusur (bakiye
    ///   yarım puntoya düşüp yine kırpılmıştı).
    /// ⚠ `fixedSize(horizontal:)` basamağın ideal genişliğini otoriter kılar;
    ///   olmazsa `ViewThatFits` daralmış bir ölçüyle "sığdı" sanır.
    @ViewBuilder
    private func zincirSatiri(
        headline: String, live: String?, streak: String?, bagliMi: Bool = true, nokta: Bool = false
    ) -> some View {
        HStack(spacing: 0) {
            // Başlık hiçbir basamakta düşmez: zincirdeki yerin başka hiçbir
            // yüzeyde yazmaz (21.144 — iddia bu satırın kendisidir).
            Text(live == nil && streak == nil && !nokta ? headline : "\(headline) · ")
                // Büyük harf BURADA verilir — `.textCase` yerele duyarlıdır,
                // `.uppercased()` değildi (hüküm 21.179 · Türkçe i → İ).
                .appBuyukHarf()
            if let live, !nokta {
                Text(live)
                    .frame(minWidth: normalizeWidth(92))
            }
            if nokta {
                // 🔴 CANLILIK KELİMESİZ DE KONUŞUR — ve bu icat DEĞİL, bu
                //    dosyanın kendi reçetesi: `HeaderOnlineCount`ın R0 MUTE
                //    dalı zaten *"nokta ve renk 'dünya açık' demeye yeter"*
                //    diyor. Merdiven canlılık kelimelerini düşürdüğünde soket
                //    durumu SESSİZCE silinmesin diye o dal buraya çağrılır.
                // ⚠ Bir kusuru düzeltirken başka bir sinyali öldürmek de bir
                //   kusurdur: para hanesini kurtarıp "BAĞLANIYOR"u yok etmek,
                //   kaybı rastgelelikten çıkarıp KASITLI yapardı — ama yine
                //   kayıp olurdu.
                Circle()
                    .fill(bagliMi ? Color.brandCyan : Color.brandAmber)
                    .frame(width: normalize(5), height: normalize(5))
                    .accessibilityLabel(live ?? "")
            }
            if let streak {
                Text(" · \(streak)")
            }
        }
        .font(.system(size: 10, weight: .medium, design: .monospaced))
        .foregroundStyle(Color.rdlMetin.opacity(0.65))
        .tracking(0.5)
        .lineLimit(1)
        // Son çare küçültme YALNIZ en dar basamakta (başlık tek başına).
        // Üst basamaklarda olsaydı hepsi "küçülerek sığdım" der, merdiven
        // hiç çalışmazdı — `settings` karesindeki kusurun ta kendisi.
        .minimumScaleFactor(live == nil && !nokta ? 0.7 : 1.0)
        .fixedSize(horizontal: live != nil || nokta, vertical: false)
    }

    private var compactBody: some View {
        let p = signalVM.signalProgress
        // 🔴 KIRIK SERİ SAYI GÖSTERMEZ — kural tek yerde (`DurustSeri`).
        let streak = DurustSeri.gosterilecek(
            sayac: p?.currentStreak ?? 0, sonAktifISO: p?.lastActiveDate)
        let online = realTimeVM.onlineCount
        // 🔴 EŞLEŞME ANAHTARI ≠ GÖSTERİLEN METİN (2026-09-14)
        // `ChainNesting.surface` ASCII bir tabloya vurur (`case "TERMINAL"`),
        // o yüzden anahtar YERELDEN BAĞIMSIZ üretilmelidir. `.uppercased()`
        // burada DOĞRUDUR ve dokunulmaz: yerele duyarlı bir büyütme
        // Türkçe'de "Terminal" → "TERMİNAL" yapar ve dal DÜŞER.
        // 🔴 KARAR 122 Ö-1 (Blok 403) — `.uppercased()` YETMİYORDU: başlık
        //    `AppLocale.t("page.…")` ile ÇEVRİLMİŞ gelir; TR «LFA Teçhizatı»
        //    tabloda yok → TR'de 6 ekran sınıfında (10 başlık) zincir ve
        //    derinlik çizgisi DÜŞÜYORDU (EN'de vardı). Anahtar artık
        //    `ChainNesting.kod(for:)`: çevrilmiş başlık önce kendi dil
        //    anahtarına geri eşlenir, tanınmazsa eski büyütmeye düşer.
        let anahtar = router.pageTitle.isEmpty ? "TERMINAL" : ChainNesting.kod(for: router.pageTitle)
        // KAPSAMA OKUMASI (L3) — zincir yüzeylerinde başlık, doktrinin kendi
        // notasyonunu basar: LFA( ItemTerminal( CryptoMarket ) ). Zincir DIŞI
        // ekranlarda (Settings, Profile, Leaderboard, Update Password…) mevcut
        // tek başlık AYNEN korunur — kapsama beyanı banner'a dönüşmez.
        let chain = ChainNesting.surface(for: anahtar)
        // GÖSTERİLEN metin: zincir yüzeyinde ASCII notasyon (LFA(T(FORGE))),
        // zincir DIŞINDA başlığın KENDİSİ — büyük harfi `.textCase(.uppercase)`
        // verir ve o YERELE DUYARLIDIR. Eskiden burada `.uppercased()`in
        // çıktısı basılıyordu: Türkçe'de "Bildirimler" → "BILDIRIMLER"
        // (noktasız I), doğrusu "BİLDİRİMLER".
        let headline = chain == nil
            ? (router.pageTitle.isEmpty ? "TERMINAL" : router.pageTitle)
            : ChainNesting.headline(for: anahtar)
        // ZERO LAW (Doktrin 2. Kural) — oyunun HER ekranının tepesinde duran
        // satır yeni oyuncuya "STREAK 0d" diyordu; vazgeçmenin glifi chrome'a
        // kazınmıştı. Sayaç henüz başlamadıysa rakam değil KELİME basılır.
        // Sahte sayı YOK: streak 1 gösterilmez, "DAY ONE" denir.
        let streakSegment = streak > 0 ? "STREAK " + SureBirimi.gun(streak) : ZeroLaw.dayOne
        // DALGA 3 (DÜRÜST) — kompakt bar ~29 ekranda koşulsuz "N ONLINE"
        // basıyordu: socket kopukken sayı bayat/0'dır; kopukken sayı
        // UYDURULMAZ, çıkarılır (tam barın degraded sözleşmesiyle aynı).
        // C-02 — üçüncü durum: bağlı ama sayaç 0 = "LINKING" (bağlantı var,
        // varlık verisi henüz oturmadı; "0 ONLINE" basmak yalan, "RECONNECTING"
        // basmak da yalan — ikisi de değiliz).
        // 🔴 PK-dil-05 (2026-09-07) — BU ÜÇ LİTERAL HAM İNGİLİZCEYDİ ve
        // İKİZİ (`TopNavigatorBar`) anahtar kullanıyordu: aynı bağlantı
        // durumu iki kardeş yüzeyde İKİ DİLDE basılıyordu. Türk oyuncu üst
        // barda "ÇEVRİMDIŞI • BAĞLANIYOR" görürken hemen altında
        // "RECONNECTING" okuyordu ([[feedback_ikiz_ekran]] — tek yerde
        // kapatılan kusur ikizinde yaşar).
        //
        // ⚠ `LINKING` ile `RECONNECTING` TR'de AYNI KELİMEYE ÇÖKERTİLMEDİ.
        // Yukarıdaki C-02 yorumu ikisinin AYRI durumlar olduğunu yazıyor
        // (bağlı-ama-veri-oturmadı ≠ kopuk); ikisine de "BAĞLANIYOR" demek
        // o ayrımı silip yalanı geri getirirdi. `LINKING → EŞLENİYOR` ·
        // `RECONNECTING → BAĞLANIYOR` (ikincisi ikizin kaydıyla BİREBİR).
        //
        // ⚠ Genişlik: yuva `minWidth 92` + `lineLimit(1)`. En uzun TR değeri
        // 12 karakter ("%d ÇEVRİMİÇİ" · iki haneli sayıda), en uzun EN de 12
        // ("RECONNECTING") — kayma riski ARTMADI.
        let liveSegment = realTimeVM.isSocketConnected
            ? (online > 0
                ? String(format: AppLocale.t("activity.live.online"), online)
                : AppLocale.t("activity.live.linking"))
            : (realTimeVM.oturumDevredildi
                ? AppLocale.t("activity.live.elsewhere")   // X67 — oturum başka cihazda
                : AppLocale.t("activity.live.reconnecting"))

        // Çekmece kapısı bir DEĞER olarak tutuluyor: aşağıdaki HStack'te para
        // hücreleriyle KARDEŞ duracak (ebeveyn değil). Gövdesi ve modifier
        // zinciri birebir korunur — tek değişen, artık satırın tamamı değil
        // kalan genişlik olması.
        let gate = Button {
            hapticFeedback()
            // N-09 (2026-08-11): buraya dokunmak SESSİZCE bir Leaderboard
            // push'u da yığına itiyordu. Sonucu: çekmeceyi açıp KAPATAN
            // oyuncu, hiç istemediği bir ekrana düşüyordu — yani bir iptal
            // jesti bir onaya dönüşüyordu. Kodun kendi yorumu bunu itiraf
            // ediyordu ("arka planda, sessiz" + overlay'i bastırma yaması).
            // Kapının tek işi kapıyı açmaktır.
            // X67 — tek istisna: oturum başka cihazdayken dokunuş devralır.
            if realTimeVM.oturumDevredildi && !realTimeVM.isSocketConnected {
                RealTimeCenter.shared.connect(devral: true)
                return
            }
            openSidebar()
        } label: {
            VStack(spacing: normalizeHeight(2)) {
                // C-01 — canlılık dilimi SABİT-GENİŞLİK yuvada: "LINKING" ↔
                // "12 ONLINE" ↔ "RECONNECTING" geçişleri tek birleşik Text'te
                // komşu dilimleri sağa-sola KAYDIRIYORDU (üst barda genişlik
                // değişmez yasası; emsal TopNavigatorBar metricCol minWidth).
                // Üç dilim ayrı Text, orta dilim minWidth'li — font/renk aynı.
                // ══ SIĞMAYAN ŞERİTTE NE DÜŞECEĞİ BİR KARARDIR ══════════════
                // 🔴 KARE KANITI (2026-09-13, `karne/probe/serit-ustbar.png` —
                //    beş ekranın üst bandı tek karede üst üste yığıldı):
                //
                //      equip        · seri dilimi YOK (sağ kenardan taşmış)
                //      settings     · P1X bakiyesi PUNTOSU YARIYA DÜŞMÜŞ ve
                //                     üstüne KIRPIK: `4,067,990,958…`
                //      achievements · BAŞLIK kırpık: `ACHIEVEME…`
                //      inventory    · seri dilimi YOK
                //
                //    Aynı hesabın aynı satırı, dört ekranda dört ayrı kayıp.
                //    Yani şerit taşıyabileceğinden fazlasını taşıyor ve
                //    KİMİN ÖLECEĞİNİ düzen motoru seçiyor. Kaybın kendisi
                //    rastgele olunca hiçbir dilim güvende değil — bir ekranda
                //    para hanesi, ötekinde oyunun tezi ölüyor.
                //
                // ✅ ÇÖZÜM `minimumScaleFactor`I BÜYÜTMEK DEĞİL: küçülterek
                //    sığdırmak tam olarak `settings`teki kusurdur (okunamayan
                //    bir bakiye, gizlenmiş bir bakiyedir). Dilimler artık
                //    YAZILI BİR SIRAYLA DÜŞER — `ViewThatFits` sığan İLK
                //    varyantı seçer, seçim deterministiktir:
                //
                //      ① başlık · canlılık · seri     (hepsi)
                //      ② başlık · canlılık            (seri düşer)
                //      ③ başlık                       (canlılık da düşer)
                //
                //    ⚠ SIRANIN GEREKÇESİ: seri EN ÖNCE düşer çünkü başka
                //      yüzeylerde de okunur (Streak hub, görev şeridi, gün
                //      defteri). Canlılık ikinci düşer. Başlık hiç düşmez —
                //      zincirdeki yerin başka hiçbir yerde yazmaz.
                //    ⚠ `minimumScaleFactor` varyantların İÇİNDE YOK: olsaydı
                //      ① her zaman "sığdım" derdi (küçülerek) ve merdiven hiç
                //      çalışmazdı. Yalnız EN DAR varyantta, son çare olarak var.
                //    ⚠ Para hücreleri bu merdivenin DIŞINDADIR ve satırda
                //      `layoutPriority(2)` taşır (aşağıda): bakiye hiçbir
                //      varyantta daralmaz.
                ViewThatFits(in: .horizontal) {
                    zincirSatiri(headline: headline, live: liveSegment, streak: streakSegment)
                    // X60-547d (548 bulgusu · orkestra 11-08) — 393–402 pt yaygın telefonlarda seri
                    // dilimi ① sığmayınca HER başlıktan düşüyordu (Terminal'in uzun başlığı ⓘ'siz de).
                    // Ara basamak: canlılık KELİMESİ noktaya döner (bu dosyanın kelimesiz canlılık
                    // reçetesi, ③'ün aynısı), seri dilimi kalır. Yalnız ≥ 390 pt: 375'te yazılı
                    // düşme sırası aynen geçerli (orkestra şartı).
                    if Normalize.kullanilabilirGenislik >= 390 {
                        zincirSatiri(headline: headline, live: liveSegment, streak: streakSegment,
                                     bagliMi: realTimeVM.isSocketConnected, nokta: true)
                    }
                    zincirSatiri(headline: headline, live: liveSegment, streak: nil)
                    zincirSatiri(headline: headline, live: liveSegment, streak: nil,
                                 bagliMi: realTimeVM.isSocketConnected, nokta: true)
                    zincirSatiri(headline: headline, live: nil, streak: nil)
                }

                // X60 (550 bulgusu) — chevron sigil'in ALTINDA üçüncü bir satırdı: başlık
                // "PNL ANALYSIS · 2 ONLINE" iken "·"nin altına düşüp başlıktan kopuk duruyordu.
                // Silinmedi; sigil'le aynı satırda, sigil'e hizalı.
                HStack(spacing: normalizeWidth(4)) {
                    CompactTitleSigil(depth: chain?.ring.rawValue)

                    // ADIM-6 [27] — tıklanabilirlik affordance'ı: tam barın soluk
                    // chevron'unun compact eşleniği (TopNavigatorBar:102-104
                    // birebir; icat yok). Pulse yokken de "buraya basılır" okunur.
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(10), weight: .bold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.3))
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, normalizeHeight(6))
            .padding(.leading, normalizeWidth(12))
            // X60-547d · ⓘ kenar payında (bindirme, aşağıda): simge metne değmesin diye pay 20.
            .padding(.trailing, normalizeWidth(replay == nil ? 12 : 20))
        }
        .buttonStyle(LFAPressStyle())
        // ADIM-6 kapsül — İLK zincir-yüzeyi görünümünde notasyon bir kez
        // adlanır (YOU STAND INSIDE THE CHAIN). Anchor yalnız layout okur,
        // ADIM-6 kapsül — İLK zincir-yüzeyi görünümünde notasyon bir kez
        // adlanır (YOU STAND INSIDE THE CHAIN). Anchor yalnız layout okur,
        // gesture EKLEMEZ; zincir-dışı ekran (chain nil) tetiklemez.
        .coachmarkAnchor("chain.surface")
        .onAppear {
            if chain != nil, !CelebrationExclusion.firstLaunchDisclaimerBlocking {
                coachmark.startIfNeeded(.chainSurface)
            }
        }
        // SİNYAL AĞI adım 5 — KÖK NOKTA: kompakt header ~35 ekranda çekmecenin
        // kapısıdır ve bugüne dek "içeride bir şey var" demiyordu. Nokta SAYI
        // değil BOOLEAN; rengi semantik taşır (altın=ganimet, kırmızı=haber —
        // PulseMark kanonu). Zincir tamamlanır: kök noktası → çekmece lit
        // kategori açık → satır noktası → varış. Yeni gesture YOK — kapının
        // mevcut tap'i zaten çekmeceyi açıyor.
        .overlay(alignment: .leading) {
            PulseRootDot()
                .padding(.leading, normalizeWidth(8))
                .allowsHitTesting(false)
        }
        // ADIM-6 [15] — çekmece kapısının görünür kolu: tam barın soluk
        // chevron'unun (TopNavigatorBar:100-102) birebir paritesi. Yeni
        // desen değil; metin yok; hit-test kapalı (buton zaten tıklanır).
        // X60-547d (548 bulgusu) — ekranın tur tekrar ⓘ'si BU YUVADA, süs ›'nin yerinde. Satır içi
        // yuva (44 pt) 393–402 pt'de zincir merdivenini daraltıp seri dilimini («DAY ONE») düşürüyordu;
        // X60 öncesi seri dilimi ile kenar arasında yalnız ~8 pt pay vardı (ölçüldü). Bu bölge zincir
        // metninin girmediği kenar payıdır: ⓘ merdivenden genişlik almaz. Kutu 44×44, ekran içinde;
        // simge kenara yaslı. Çekmece affordance'ı sigil satırındaki ›'de sürer (eksilme yok).
        .overlay(alignment: .trailing) {
            if let replay {
                CoachmarkReplayButton(screen: replay, ikonHizasi: .trailing)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(10), weight: .bold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.3))
                    .padding(.trailing, normalizeWidth(8))
                    .allowsHitTesting(false)
            }
        }
        // N-08 (2026-08-11): etiket KOŞULSUZ "\(online) online" diyordu — göz
        // "RECONNECTING" görürken kulak "0 online" duyuyordu. Aynı ekranın iki
        // duyusu farklı şey söyleyemez; `liveSegment`in dürüst sözleşmesi
        // (`:66`) sese de uygulanır. VoiceOver okunabilirliği için sözcük
        // ayrılır: "RECONNECTING" → "reconnecting".
        //
        // 🔴 A11Y UYUMU (anayasa 'a11y etiketi ≠ görünen metin' kuralı, 2026-09-10) — N-08 İKİNCİ dalı kapatmış, ÜÇÜNCÜSÜNÜ
        // kaçırmıştı: göz üç hâl görüyor (LINKING · N ONLINE · RECONNECTING),
        // kulak iki dal duyuyordu — bağlıyken sayaç 0 iken (LINKING) VoiceOver
        // "0 online" diyordu; ekranın kendisi C-02'de "0 ONLINE basmak yalan"
        // demişti. Ses, `liveSegment` ile AYNI üç dalı okur. Nöbet:
        // tools/numbers/baslik_a11y_uyumu_guard.py (dal sayısı göz == kulak).
        .accessibilityLabel(
            "\(headline), \(realTimeVM.isSocketConnected ? (online > 0 ? AppLocale.t("a11y.header.online", "\(online)") : AppLocale.t("a11y.header.linking")) : (realTimeVM.oturumDevredildi ? AppLocale.t("a11y.header.elsewhere") : AppLocale.t("a11y.header.reconnecting"))), \(ZeroLaw.daysVoice(streak))"
        )

        // ══ PARA HÜCRELERİ (GOLD + P1X) — CANLANDIRMA, İCAT DEĞİL ═══════════
        // 🔴 KUSUR: `HeaderGoldCoin` ve `HeaderP1XCoin` YALNIZ `legacyContent`
        //    içinde çağrılıyordu ve `legacyContent`in tüm depodaki TEK isabeti
        //    kendi tanımıydı — hiçbir gövde onu çağırmıyordu. İki hücre
        //    derleniyor, tip denetiminden geçiyor, "var" görünüyor ama HİÇBİR
        //    ekranda çizilmiyordu. 37 çağrı yerinde mount olan kalıcı chrome,
        //    oyuncunun parasını hiç göstermiyordu.
        //    Aynı sessizlik "MONEY IN" çapasını da yutuyordu: `HeaderGoldCoin`
        //    gövdesindeki `low_gold_chip_view` / `low_gold_chip_tap` olayları ve
        //    `pushPurchase(tab: .gold)` çağrısı ateşlenemez durumdaydı — bu
        //    olayları okuyan pano SIFIR okuyor, "kimse tıklamadı" ile "kod hiç
        //    koşmadı" aynı şekle sahip oluyordu.
        // ✅ ÇÖZÜM: yeni hücre YAZILMADI, yeni kapı AÇILMADI. Side-Navigator'ın
        //    mevcut `pushPurchase()` kapısına dokunulmadı (ikinci bir kapı aynı
        //    ekrana iten çift chrome doğururdu); ölü olan CANLANDIRILDI.
        //    `showUPNL` / `showStreakIndicator` bayraklarına DOKUNULMADI —
        //    onlar LFA-only launch kararıdır, bu turun konusu değil.
        // ⚠ Hücreler `gate`in İÇİNDE değil KARDEŞİ: kendi tap kapıları
        //    (GOLD → Purchase, P1X → Wallet) barın `openSidebar()` jestinin
        //    içine gömülürse hangisinin kazandığı SwiftUI'ın jest çözümlemesine
        //    kalır. Bir para kapısı belirsizliğe bırakılmaz.
        // ⚠ `.top` hizası bir zevk değil ZORUNLULUK: düşük-Gold kapsülü kendi
        //    çerçevesinin ALTINA taşar (`.offset(y: +9)`). Hücre satırın
        //    ortasına hizalanırsa kapsül barın dışına sarkar ve altındaki
        //    ScrollView onu ÜSTTEN örter — görünmeyen çapa, olmayan çapayla
        //    aynı şeydir.
        // 🔴 PARA BLOĞU ÖNCELİKLİDİR — ve bu bir zevk değil bir YASA.
        //    `karne/probe/serit-ustbar.png`: `settings` karesinde P1X bakiyesi
        //    hem puntosu YARIYA düşmüş hem KIRPILMIŞTI (`4,067,990,958…`).
        //    `HeaderCoin`in kendi yorumu 2026-09-13'te bunu zaten yasaklamıştı
        //    (*"kırpma yalnız gizlemez, BÜYÜKLÜK HAKKINDA YANILTIR"*) ve
        //    `minWidth`+`fixedSize` eklemişti — ama o koruma HÜCRENİN İÇİNDE
        //    kalıyordu: SATIR bloğa daha az yer verdiğinde hücre yine eziliyordu.
        //    Koruma artık satır seviyesinde: `layoutPriority(2)` ile bakiye
        //    genişliğini ÖNCE alır, kalan yer zincir merdivenine gider.
        return HStack(alignment: .top, spacing: normalizeWidth(6)) {
            // X60 · üstten hizalı: GOLD hücresi kapsülle büyüyünce $ hücresi başlık satırında kalır.
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                HeaderGoldCoin()
                headerDivider
                HeaderP1XCoin()
            }
            .padding(.top, normalizeHeight(2))
            .layoutPriority(2)

            gate
                .layoutPriority(0)

        }
        .padding(.leading, normalizeWidth(8))
        .x60GenislikProbu()   // X60 · DEBUG genişlik ölçümü; argümansız dokunmaz
    }

    /// Kök pulse — yaprak-izole gözlem (SyncPulseDot emsali): HeaderView
    /// LFAPlayView dahil tap-frekans ekranlarında render olur; defter
    /// aboneliği HeaderView'ın KENDİ gövdesine giremez (parent invalidation).
    /// Ledger 350ms debounce + yalnız değer-değişiminde publish eder —
    /// rawCombo'dan kat kat düşük frekans; leaf'te güvenli.
    private struct PulseRootDot: View {
        @ObservedObject private var pulse = PulseLedger.shared
        var body: some View {
            if let kind = pulse.rootKind {
                PulseMark(count: 1, kind: kind)
            }
        }
    }

    // MARK: - LEGACY layout (no longer rendered, kept as latent reference)
    //
    // 🔒 MÜHÜR (2026-08-22). Bu kabuk SİLİNMEZ (dönüştür-silme): içinde hâlâ
    // Reader'ın kapattığı iki gated yüzey (`showUPNL`, `showStreakIndicator`)
    // ve eski yerleşimin kaydı duruyor. Ama artık bir "referans"tan fazlası
    // olduğu sanılmasın:
    //
    //   • `HeaderGoldCoin` / `HeaderP1XCoin` buradan çağrılıyor diye CANLI
    //     DEĞİLDİ — `legacyContent`in kendisi hiçbir gövdeden çağrılmıyor.
    //     "Var olmak anlamlı olmak değildir": derlenen kod çizilen kod değil.
    //   • O iki hücre 2026-08-22'de `compactBody`ye ve `TopNavigatorBar`a
    //     TAŞINDI. Buradaki çağrılar TARİHÎ kayıttır, ikinci bir render DEĞİL.
    //   • Bu kabuk bir gün canlandırılırsa GOLD/P1X hücreleri BURADAN
    //     çıkarılmalı, yoksa aynı hücre ekranda iki kez doğar.
    //
    // `tools/numbers/chrome_para_hucresi_guard.py` bu ayrımı ölçer: buradaki
    // çağrılar "ölü kapsam" sayılır, canlı sayılmaz.

    @ViewBuilder
    private var legacyContent: some View {
        HStack(spacing: 6) {

            // 1. Profile-Icon
            Avatar(
                imageName: avatarUrl,
                frame: 32,
                showBadge: true
            )
            .onTapGesture {
                hapticFeedback()
                openSidebar()
            }
            .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun

            // 2. Gold-Count — scoped userVM observer
            HeaderGoldCoin()

            headerDivider

            // 3. P1X-Count — scoped userVM observer
            HeaderP1XCoin()

            Spacer()

            // 4. Online-Count (centered at 393/2) — scoped observation
            HeaderOnlineCount(showsCounts: showsCounts)
                .onTapGesture {
                    hapticFeedback()
                    router.pushLeaderBoard(context: activeContext)
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun

            Spacer()

            // 5. Streak(DailyQuest) — LFA-only launch: gizli (showStreakIndicator=false). Re-enable için HeaderStreakBadge scoped.
            if showStreakIndicator {
                HeaderStreakBadge()
                    .onTapGesture {
                        hapticFeedback()
                        router.navigateToTerminal(.signal)
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            }

            // 6. History
            CircularBlurButton(icon: "ClockClockwise", isTemplate: true, color: Color.rdlSolukIkincil) {
                hapticFeedback()
                router.pushHistoryView()
            }

            // 7. uPNL — LFA-only launch: gizli (showUPNL=false). Re-enable için HeaderUPNL scoped.
            if showUPNL {
                HeaderUPNL()
                    .onTapGesture {
                        hapticFeedback()
                        router.selectedBottomTab = .pro
                        router.activeTab = .pro
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        // Not: initial fetch'ler HeaderGoldCoin / HeaderP1XCoin leaf onAppear'larına taşındı.
    }

    // MARK: - Sub-Components

    @ViewBuilder
    private func CircularBlurButton(
        icon: String,
        isTemplate: Bool = false,
        color: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(icon)
                .resizable()
                .renderingMode(isTemplate ? .template : .original)
                .foregroundStyle(color ?? Color.rdlMetin)
                .frame(width: 16, height: 16)
                .frame(width: normalizeWidth(40), height: normalizeHeight(22))
                .background(
                    TransparentBlurView(removeAllFilters: true)
                        .blur(radius: 4, opaque: true)
                        .background(Color.rdlMetin.opacity(0.05))
                        .clipShape(Circle())
                )
                .clipShape(Circle())
        }
    }

    private var headerDivider: some View {
        Rectangle()
            .fill(Color.rdlSolukIkincil.opacity(0.3))
            .frame(width: 1, height: normalizeHeight(22))
    }
}

// MARK: - Gold Coin (scoped UserViewModel observer)
// HeaderView'in userVM publish'lerinde re-render olmasını engeller; sadece
// gold balance değiştiğinde bu leaf re-render olur.

struct HeaderGoldCoin: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    /// 🔴 BAKİYE OKUMASI SATIN-ALMA BUTONUNA DÖNÜŞEMEZ (2026-08-23).
    ///
    /// `anayasa.json` GEREK-0872 birebir bunu diyor ve ihlalin görünüşünü de
    /// yazıyor: *"Oyuncu bakiyesine bakmak isterken mağazaya atılır; satış
    /// baskısı olarak okur."*
    ///
    /// Kusur ASIL YERİNDE (`ScoreHeading`) 2026-08-13'te kapatılmıştı — orada
    /// GOLD çipi `showCurrencyPrimer` açıyor ve dosyanın kendi yorumu
    /// *"Gold'a giden yol KAPANMADI, bir adım dürüstleşti"* diyor. Ama bu
    /// hücre 2026-08-22'de ÖLÜ KODDAN CANLANDIRILDI ve tap'i
    /// `router.pushPurchase(tab: .gold)` olarak bırakıldı: kapatılan kusur
    /// İKİZİNDE geri doğdu ([[feedback-ikiz-ekran]]).
    ///
    /// Neden primer, "mağazayı kaldırmak" değil: primer'in kendisi Gold'a
    /// giden birincil kapıyı taşıyor. Değişen şey oyuncunun BAKİYESİNE
    /// dokunduğunda ne olduğu — önce iki paranın kuralı, sonra (isterse)
    /// mağaza. Yol kapanmıyor, bir adım uzuyor ve dürüstleşiyor.
    @State private var showCurrencyPrimer = false

    /// low_gold_chip_view eventi süreç başına bir kez (spam yok).
    private static var lowChipViewTracked = false

    /// 🔴 37-EKRAN / 37-FETCH KORUMASI (2026-08-22, hücre canlandırılırken).
    /// `HeaderView` kalıcı chrome'dur: bu yaprak canlandığı an `onAppear` HER
    /// ekran geçişinde koşar. `goldItem` bir kez dolarsa koşul kapanır — ama
    /// hesapta GOLD satırı hiç yoksa (yeni oyuncu, boş envanter) koşul HİÇ
    /// kapanmaz ve her mount yeni bir `getUserItems()` doğurur.
    /// `getUserWallet` 300ms debounce'lu (UserViewModel.init) — `fetchGoldItem`
    /// DEĞİL. O yüzden kapı burada, yaprakta kuruluyor: UserViewModel bu turun
    /// dosya kapsamı dışında ve düzeltme oraya ERTELENMEZ.
    /// Süreç-ömürlü tek-atış DEĞİL soğuma: satın alma sonrası tazeleme yolu
    /// kapanmasın.
    private static var lastGoldFetchAt: Date?
    private static let goldFetchCooldown: TimeInterval = 30

    /// MONEY IN — düşük-Gold çapası: forge maliyet formülü goldCost=targetLevel
    /// (ilk yükseltmeler ~10) → eşik <10. Gold bilinmiyorken ("—") chip YOK; Gold 0 BİLİNİYORSA chip var.
    private var isLowGold: Bool {
        guard let gold = userVM.goldBakiyesi else { return false }
        return gold < 10
    }

    var body: some View {
        // X60 (550 bulgusu + orkestra 11-08) — kapsül eskiden hücreye BİNDİRİLİYORDU (overlay +
        // sabit `offset(y: 9)`): SE ölçeğinde «0» değerini yarım, bir ara düzeltme denemesinde TAMAMEN
        // örttü — oyuncu bakiyesini göremiyordu. Artık yerleşimin İÇİNDE: başlık · değer · kapsül alt
        // alta, hiçbiri öbürüne binmez; hücre gerektiği kadar uzar ($ hücresiyle üstten hizalı,
        // çağrı yerindeki `HStack(alignment: .top)`). Hâlâ statik — animasyon yok (120 Hz).
        VStack(spacing: normalizeHeight(2)) {
            HeaderCoin(
                // i18n:[K] — GOLD kanonik para adıdır (TR'de de GOLD). Literal KALIR:
                // `para_ayrimi_guard` etiket↔kaynak bağını derleme anında literalden okur.
                label: "GOLD",
                value: userVM.goldMetni,
                valueColor: Color.rdlAmberCH
            )
            if isLowGold {
                Text(AppLocale.t("activity.header.getGold"))
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(Color.inkOnAccent)
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    // 🔴 ALTIN SÖKÜLDÜ (2026-08-22, hücre canlandırılırken).
                    // Bu kapsül `brandGold → brandAmber` gradyanıyla doluyordu.
                    // `brandGold` YALNIZ KAZANILANA ayrılmış aksandır ve bu
                    // kapsül kazanılmış hiçbir şey DEĞİL.
                    //
                    // ⚠ GEREKÇE 2026-08-23'te GÜNCELLENDİ: bu satır eskiden
                    // "…bir SATIN-ALMA CTA'sıdır (`router.pushPurchase`)"
                    // diyordu. Tap artık `CurrencyPrimerSheet` açıyor
                    // (GEREK-0872), yani hücre bir satın-alma CTA'sı değil bir
                    // BAKİYE OKUMASI. Altın yasağı yine de geçerli ve gerekçesi
                    // daha basit: bu kapsülün gösterdiği Gold, kapsülün kendisi
                    // tarafından kazanılmış bir şey değil — bir sayaç, bir ödül
                    // değil. Yorumun eskimiş yarısı düzeltildi; kararı
                    // değiştirmedi.
                    //
                    // Kusur bugüne dek GÖRÜNMÜYORDU çünkü `HeaderGoldCoin` hiç
                    // render edilmiyordu; `altin_yasasi_allow.txt` bu yüzden
                    // satırı `OLU-YUZEY` olarak mühürlemişti ve mührün kendi
                    // metni şunu söylüyor: "canlandırılırsa ... o gün
                    // SATIN-ALINDI olarak sınıflandırılmalıdır" — ki o sınıf
                    // altın yasasında doğrudan İHLALDİR. Hücreyi canlandırmak
                    // mührün ön kabulünü (yüzey ölü) geçersiz kılıyor, dolayısıyla
                    // altın burada KALAMAZ.
                    //
                    // Yerine İCAT edilmedi, EMSAL alındı: aynı kapıyı açan
                    // `CurrencyPrimerSheet` CTA'sı `Capsule().fill(Color.brandCyan)`,
                    // `CaravanSection` satın-alma kartı `[brandCyan, brandBlue]`
                    // gradyanı kullanıyor. Satın-alma aksanı bu depoda zaten
                    // CYAN→BLUE; altın değil.
                    // Kontrast korunur: her iki uç da açık (2DD4A8 / 60A5FA),
                    // `inkOnAccent` (020E14) üstünde okunur kalır.
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [Color.brandCyan, Color.brandBlue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    )
                    .fixedSize()
                    .onAppear {
                        guard !Self.lowChipViewTracked else { return }
                        Self.lowChipViewTracked = true
                        AnalyticsManager.shared.track("low_gold_chip_view")
                    }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            hapticFeedback()
            if isLowGold {
                AnalyticsManager.shared.track("low_gold_chip_tap")
            }
            // GEREK-0872 — `pushPurchase` DEĞİL primer (yukarıdaki gerekçe).
            // Emsal `ScoreHeading.swift`ten birebir alındı; yeni desen icat
            // edilmedi.
            showCurrencyPrimer = true
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        .sheet(isPresented: $showCurrencyPrimer) {
            CurrencyPrimerSheet()
        }
        .onAppear {
            guard userVM.goldBakiyesi == nil else { return }
            let simdi = Date()
            if let son = Self.lastGoldFetchAt,
               simdi.timeIntervalSince(son) < Self.goldFetchCooldown {
                return
            }
            Self.lastGoldFetchAt = simdi
            userVM.fetchGoldItem()
        }
        // Hücre artık gerçekten çiziliyor → VoiceOver'da da bir KAPI olmalı.
        // İki Text tek öğeye katlanır; kanonik ad `Gold` çevrilmez.
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - P1X Coin (scoped UserViewModel observer)

struct HeaderP1XCoin: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        // dalga-8 (h.34 + KARAR 52): P1X adı görünmez; kısa etiket "$" (R2),
        // bakiye ÷100 sanal $ (`$12,345.00` / `$12.345,00`).
        HeaderCoin(
            label: P1XSymbol.isaret,
            value: userVM.wallet.map { P1XSymbol.dolar($0.p1xBalance, dil: AppLocale.paraDili) } ?? "-",
            valueColor: Color.rdlMetin
        )
        // Hücre 24×40pt'lik dar bir VStack; şeffaf boşluk da tıklanabilir
        // olmalı, yoksa "bastım açılmadı" yaşanır (rakamın kendisine isabet
        // etmek şart olamaz). `getUserWallet` UserViewModel.init'te 300ms
        // debounce'lu — 37 ekranlık mount fırtınası orada zaten katlanıyor.
        .contentShape(Rectangle())
        .onTapGesture {
            hapticFeedback()
            router.pushWallet()
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        .onAppear {
            if userVM.wallet == nil {
                userVM.getUserWallet()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Online Count (scoped RealTimeViewModel observer)
// HeaderView'in 300ms equity tick'inde re-render olmasını engeller; sadece
// bu leaf görünür online sayısına duyarlıdır.

struct HeaderOnlineCount: View {
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    /// R0 MUTE anahtarı — varsayılan AÇIK; yalnız performans yüzeyi kapatır.
    var showsCounts: Bool = true

    var body: some View {
        HStack(spacing: 2) {
            Circle()
                .fill(Color.rdlVurgu)
                .frame(width: 6, height: 6)
            // ══ R0 MUTE (2026-08-21, §7b.3) ═══════════════════════════════
            // Performans SÜRERKEN (P1: LFA zinciri) rakam basılmaz — nokta
            // ve renk "dünya açık" demeye yeter. Sayının kendisi orada bir
            // KARAR üretmiyor, yalnız göz kırpıyor.
            // ⚠ Yalnız LFAPlayView `false` geçer; `TopNavigatorBar`a ve diğer
            // ekranlara DOKUNULMAZ (belgenin kendi sınırı).
            // ⚠ Gizlenmiyor: erişilebilirlik değeri tam sayıyı taşır.
            if showsCounts {
                Text(formatOnlineCount(realTimeVM.onlineCount))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .contentTransition(.numericText())
            }
        }
        .frame(width: normalizeWidth(40))
    }

    private func formatOnlineCount(_ count: Int) -> String {
        if count >= 1_000_000 { return "\(count / 1_000_000)M" }
        if count >= 1_000 { return "\(count / 1_000)K" }
        return "\(count)"
    }
}

// MARK: - Streak Badge (scoped SignalViewModel observer, re-enable hazır)

struct HeaderStreakBadge: View {
    @EnvironmentObject var signalVM: SignalViewModel

    var body: some View {
        StreakIndicator(progress: signalVM.signalProgress)
    }
}

// MARK: - uPNL Coin (scoped RealTimeViewModel observer, re-enable hazır)

struct HeaderUPNL: View {
    @EnvironmentObject var realTimeVM: RealTimeViewModel

    // X213 · DERSLER KARAR 157 (b): bu hücre TOPLAMDIR — Server `projectedP1x` (bakiye + Σ teminat + Σ PnL) AYNEN;
    // etiketi «EQUITY» (`header.coin.equity`, EN = TR, Onay 281), rengi NÖTR (GOLD · USD hücreleri gibi): kâr/zarar
    // rengi yalnız kâr/zarar sayısında (`renk_rolu`). «uPNL» etiketi yalnız gerçekleşmemiş PnL'i (`pendingCraftP1x`)
    // gösteren Pro / Wallet / Terminal hücrelerinde kalır. Hücre gizli (`showUPNL`), dokunulmadı.
    var body: some View {
        HeaderCoin(
            label: AppLocale.t("header.coin.equity"),
            value: realTimeVM.projectedUsd == "0"
                ? "-" : formatToShortNumber(realTimeVM.projectedUsd, dil: AppLocale.paraDili)
        )
        .monospacedDigit()
        .contentTransition(
            .numericText(countsDown: realTimeVM.unrealizedPnl < 0)
        )
        .animation(.default, value: realTimeVM.projectedUsd)
        // X165 K3: uPnL fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
        .skPnlYasi(an: realTimeVM.unrealizedPnlAn, hiza: .center)
    }
}

// MARK: - Header Coin (same layout as WalletCoin, game colors, transparent bg)

struct HeaderCoin: View {
    let label: String
    let value: String
    var valueColor: Color = Color.rdlMetin

    var body: some View {
        VStack(spacing: 0) {
            Text(label)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
            Text(value)
                .font(.inter(normalize(10), weight: .medium))
                // 🔴 FACT-BALANCE SIĞDIRMASI (2026-08-21). Bakiye artık TAM
                // gösteriliyor (`TrueScale`), yani dize uzayabilir. Kural
                // "asla kısaltılmaz" der — ama "asla taşmaz" da demek gerekir,
                // yoksa tam sayı okunamaz hâle gelir ve gizlenmiş olur.
                // Çözüm KISALTMA DEĞİL ÖLÇEK: her basamak ekranda kalır,
                // yalnız punto küçülür.
                // `monospacedDigit` üst barın kayıtlı kuralı: genişlik
                // rakam değiştikçe ZIPLAMAZ.
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(valueColor)
                .contentTransition(.numericText())
        }
        // 🔴 KIRPILAN SAYI, KISALTILAN SAYIDAN KÖTÜDÜR (2026-09-13).
        //
        // Çerçeve SABİT 40pt'ti ve `minimumScaleFactor(0.5)` 21 haneyi oraya
        // sığdıramıyordu: bakiye `4,067,990,958…` diye KIRPILIYORDU
        // (`karne/probe/activity.png`). Kırpma yalnız gizlemez, BÜYÜKLÜK
        // HAKKINDA YANILTIR — baştaki haneler durduğu için 4 katrilyon, 4
        // milyar gibi okunur. Kısaltma (`4.07q`) mertebeyi söyler, kırpma
        // siler.
        //
        // Ve kısaltma bu depoda MÜHÜRLÜ OLARAK YASAK: v5 §7b.2 / BLOKE-7
        // muafiyeti SİLDİ — *"bakiye — stat pill, HEADER ÇİPİ, her yer —
        // daima tam"*; `TrueScale.balance` hiç yazılmaz. Yani tek yasal
        // çözüm hücreyi SAYIYA GÖRE BÜYÜTMEK.
        //
        // ⚠ `minWidth`: kısa değerlerde bugünkü ritim birebir korunur
        //   (40pt), yalnız taşan sayı kendine yer açar. `monospacedDigit`
        //   genişliğin rakam değiştikçe ZIPLAMASINI hâlâ engelliyor.
        .frame(minWidth: normalizeWidth(40))
        .fixedSize(horizontal: true, vertical: false)
    }
}

// MARK: - Streak Indicator (minimalist circle graph)

struct StreakIndicator: View {
    let progress: SignalProgress?

    var body: some View {
        // 🔴 KIRIK SERİ SAYI GÖSTERMEZ — kural tek yerde (`DurustSeri`).
        let streak = DurustSeri.gosterilecek(
            sayac: progress?.currentStreak ?? 0, sonAktifISO: progress?.lastActiveDate)
        let fraction = streakFraction()

        ZStack {
            Circle()
                .stroke(Color.rdlMetin.opacity(0.1), lineWidth: 2)
                .frame(width: 20, height: 20)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.rdlVurgu, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 20, height: 20)
                .rotationEffect(.degrees(-90))
            // ZERO LAW (Doktrin 2. Kural) — 20pt halkanın içine kelime sığmaz;
            // "DAY ONE" mührünün sıkı biçimi basılır. Uydurma sayı DEĞİL:
            // streak yokken "1" yazılmaz, gün-bir mührü gösterilir.
            Text(streak > 0 ? "\(streak)" : ZeroLaw.dayOneTight)
                .font(.inter(streak > 0 ? 8 : 7, weight: .bold))
                .foregroundStyle(Color.rdlMetin.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(width: normalizeWidth(40), height: normalizeHeight(22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ZeroLaw.daysVoice(streak))
    }

    private func streakFraction() -> CGFloat {
        guard let progress else { return 0 }
        // 🔴 KIRIK SERİ SAYI GÖSTERMEZ — kural tek yerde (`DurustSeri`).
        let streak = DurustSeri.gosterilecek(
            sayac: progress.currentStreak, sonAktifISO: progress.lastActiveDate)
        if streak <= 0 { return 0 }
        // Normalize streak within current level (0-1 range)
        let levels = [0, 7, 30, 90, 365]
        var base = 0
        var cap = 7
        for i in 0..<levels.count - 1 {
            if streak >= levels[i + 1] {
                base = levels[i + 1]
                cap = i + 2 < levels.count ? levels[i + 2] : levels[i + 1] * 2
            }
        }
        let range = max(cap - base, 1)
        return min(CGFloat(streak - base) / CGFloat(range), 1.0)
    }
}

// MARK: - KAPSAMA OKUMASI — LFA( ItemTerminal( CryptoMarket ) )
//
// Doktrin (TRUE_MIND_EDUCATION.md §11 "ZİNCİRİN YAPISI") üç eğitimi bir LİSTE
// değil bir İÇ İÇE GEÇME olarak tanımlar. Bu tip o kapsamanın TEK okuma
// kapısıdır — hiçbir erişimi koşullamaz, hiçbir yüzeyi geri almaz; yalnız
// başlık satırının hangi halkanın içinde durduğunu SÖYLER.
//
// İKİ DEMİR SINIR:
//
//  1) YALNIZ ZİNCİR YÜZEYLERİ. `HeaderView` zincirle alakasız ~29 ekranda
//     (Settings, ChooseLanguage, UpdatePassword, Leaderboard, Profile,
//     Friends, Rewards…) mount ediliyor. "Update Password" tepesinde bir
//     kapsama beyanı bir beyan değil BANNER'dır ve banner okunmaz. Tablo bu
//     yüzden bir WHITELIST'tir: tanımadığı başlıkta `nil` döner ve mevcut tek
//     başlık aynen korunur (güvenli düşüş).
//
//  2) YÜRÜNMEMİŞ YOL İDDİA EDİLMEZ. Oyuncu Market'e yandan tek tap ile de
//     gelebilir; ona "Terminal'in İÇİNDEN geldin" demek yalandır (§5.1 N-1:
//     metin YAŞANANI isimlendirir). Bu yüzden ayıraç `›` (yürünmüş yol)
//     DEĞİL, doktrinin kendi parantez notasyonudur: `LFA(TERMINAL(MARKET))`
//     bir güzergâh değil bir KAPSAMA ifadesidir — oyuncunun rotası hakkında
//     hiçbir şey iddia etmez, yalnız nerede durduğunu gösterir.
enum ChainRing: Int {
    case hand = 1      // LFA          — dōjō, zihin eğitiminin kendisi
    case ledger = 2    // ItemTerminal — eşya ticareti
    case deep = 3      // CryptoMarket — en derin ve en çok acıtan test
}

enum ChainNesting {
    /// Uzun form segmentleri (dıştan içe).
    private static let long = ["LFA", "TERMINAL", "MARKET"]
    /// Dar ekran fallback'i — asla sarmaz, kısalır (R5).
    private static let short = ["LFA", "T", "M"]
    /// Uzun form bu eşiği aşarsa kısa forma düşer.
    ///
    /// 🔴 26 → 14, KAREYLE ÖLÇÜLDÜ (2026-09-15). Eski değer bir TAHMİNDİ
    ///    ("iPhone SE genişliği") ve hiçbir zaman ateşlenmiyordu: en uzun
    ///    gerçek form bile eşiğin altındaydı, o yüzden kısa forma düşüş
    ///    ÖLÜ BİR DALDI. Kare kanıtları:
    ///
    ///      LFA(TERMINAL)            13  ✓ sığıyor   (karne/probe/terminal.png)
    ///      LFA(EQUIPMENT)           14  ✓ sığıyor   (karne/probe/equip.png)
    ///      LFA(TERMINAL(FORGE))     20  ✗ KIRPILDI  (karne/probe/forge.png)
    ///
    ///    ⇒ Gerçek sınır 14 ile 20 ARASINDA. 15–19 ÖLÇÜLMEDİ, bu yüzden
    ///      eşik ölçülmüş en büyük SIĞAN değere çekildi: 14. Ölçmediğim
    ///      aralığı "sığar" saymak, bu kusuru baştan doğuran varsayımın
    ///      aynısı olurdu.
    ///
    ///    Yeni davranış (hepsi hesaplandı):
    ///      Terminal  13 ≤ 14 → uzun kalır
    ///      Equipment 14 ≤ 14 → uzun kalır
    ///      Forge     20 > 14 → kısa: LFA(T(FORGE))  = 13 ✓
    ///      Market    21 > 14 → kısa: LFA(T(M))      =  9 ✓
    ///
    ///    ⚠ `.layoutPriority(1)` (aynı gün) İDDİANIN KIRPILMAMASINI sağlar;
    ///      bu eşik ise iddianın satıra SIĞMASINI sağlar. İkisi ayrı iş:
    ///      biri olmadan öteki yetmiyor — Forge karesi tam bunu gösterdi.
    private static let widthBudget = 14

    /// Zincir yüzeyi mi? `router.pageTitle.uppercased()` → (halka, iç etiket).
    /// Tanınmayan başlık = zincir dışı ekran → `nil`.
    static func surface(for title: String) -> (ring: ChainRing, leaf: String?)? {
        switch title {
        // ── Halka I — THE HAND (LFA)
        case "LFA PLAY", "LFA":      return (.hand, nil)
        // Yapraklar cins isim (KARAR 122): ekranın her yerde kullandığı söz,
        // ikiz anahtardan — yeni bayt yok. Yaprak BURADA uygulama diliyle
        // büyütülür: `appBuyukHarf` yalnız çizimi büyütür, VoiceOver etiketi
        // ham dizeyi okur — EN etiketi eskisi gibi «KEYBOARD» kalsın.
        case "LFA EQUIPMENT":        return (.hand, AppLocale.t("activity.section.equipment").buyukHarf(.dil))
        // ── Halka II — ItemTerminal
        case "TERMINAL":             return (.ledger, nil)
        case "ITEM DETAIL":          return (.ledger, AppLocale.t("terminal.tab.item").buyukHarf(.dil))
        // Ö-5 (Blok 414, 57 f): ekranın adı tam yazılır — QUANTUM REFORGE,
        // iki dilde aynı; tek başına FORGE/REFORGE başka şeydir (LFK reroll).
        // 23 karakter bütçeyi aşar → kısa halka biçimi; dar aygıtta merdiven
        // önce seri, sonra canlılık dilimini düşürür — ad kısalmaz.
        case "QUANTUM REFORGE":        return (.ledger, AppLocale.t("page.quantumForge").buyukHarf(.dil))
        // ── Halka III — CryptoMarket
        case "CRYPTO MARKET":        return (.deep, nil)
        // C-06 — canlı sekme başlığı "Pro" (CryptoView.pageTitle); Halka III
        // tablosunda yoktu → Pro ekranı zincir DIŞI sayılıyordu. "CRYPTO
        // MARKET" dalı mühürle KALIR (eski rota başlıkları hâlâ üretebilir).
        case "PRO":                  return (.deep, nil)
        case "CRYPTO EQUIPMENT":     return (.deep, AppLocale.t("item.cins.keyboard").buyukHarf(.dil))
        case "BTC DETAIL":           return (.deep, "BTC")
        case "ETH DETAIL":           return (.deep, "ETH")
        case "SOL DETAIL":           return (.deep, "SOL")
        default:                     return nil
        }
    }

    /// Çevrilmiş sayfa başlığı → `surface` tablosunun ASCII anahtarı
    /// (KARAR 122 Ö-1). Başlıklar `.pageTitle(AppLocale.t("page.…"))` ile
    /// o anki dilde gelir; burada aynı anahtarın o anki dildeki değeriyle
    /// karşılaştırılır. Tanınmayan başlık eski yola düşer (kod yereliyle
    /// büyütme) — EN'de davranış birebir aynı kalır.
    private static let yerelBasliklar: [(dil: String, kod: String)] = [
        ("page.lfaEquipment", "LFA EQUIPMENT"),
        ("page.terminal", "TERMINAL"),
        ("page.item.detail", "ITEM DETAIL"),
        ("page.quantumForge", "QUANTUM REFORGE"),
        ("page.pro", "PRO"),
        ("page.cryptoEquipment", "CRYPTO EQUIPMENT"),
    ]
    /// `CoinDetailView` başlığı `String(format: page.symbol.detail, symbol)`.
    private static let detaySembolleri = ["BTC", "ETH", "SOL"]

    static func kod(for baslik: String) -> String {
        for b in yerelBasliklar where AppLocale.t(b.dil) == baslik { return b.kod }
        for s in detaySembolleri where String(format: AppLocale.t("page.symbol.detail"), s) == baslik {
            return "\(s) DETAIL"
        }
        return baslik.buyukHarf(.kod)
    }

    /// Zincir yüzeyinde kapsama ifadesi, dışında başlığın kendisi.
    static func headline(for title: String) -> String {
        guard let surface = surface(for: title) else { return title }
        let full = nest(segments(long, surface))
        guard full.count > widthBudget else { return full }
        return nest(segments(short, surface))
    }

    private static func segments(_ names: [String], _ surface: (ring: ChainRing, leaf: String?)) -> [String] {
        var parts = Array(names.prefix(surface.ring.rawValue))
        if let leaf = surface.leaf { parts.append(leaf) }
        return parts
    }

    /// ["LFA","TERMINAL","MARKET"] → "LFA(TERMINAL(MARKET))"
    private static func nest(_ parts: [String]) -> String {
        guard let first = parts.first else { return "" }
        guard parts.count > 1 else { return first }
        return first + "(" + nest(Array(parts.dropFirst())) + ")"
    }
}

/// Compact top-nav için sigil rule: merkez-anchor tek-atış sweep-in.
/// Kuşanılan doktrin accent'i yoksa nötr (görünmez).
///
/// `depth` verildiğinde (zincir yüzeyleri) tek kapsül ÜÇ EŞ segmente ayrılır:
/// dış = LFA, orta = Terminal, iç = Market. Bulunduğun halkaya kadar olan
/// segmentler yanar, altındakiler sönük durur. Hiçbir segmentte RAKAM yoktur
/// (6. Kural: performans sırasında sayma yok) ve dış segment HER ZAMAN yanar
/// (Taban 1 — istemek sıfırlanamaz). Ölçü bir GÜN İDDİASI değil, bulunduğun
/// yüzeyin derinliğidir: uydurulmuş bir sayaç yerine yaşanan konum.
/// Zincir dışı ekranlarda `depth == nil` → mevcut tek kapsül birebir korunur.
private struct CompactTitleSigil: View {
    var depth: Int? = nil
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var drawn = false
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    /// Kuşanılmamışta NÖTR chrome brandCyan (yapısal chrome = APP rengi,
    /// ActivitySectionLabel emsali) — sweep-in tek-atış HER oyuncuda görünür;
    /// doktrin yalnız rengi + glow'u devralır (kimlik iddiası earned kalır).
    private var accent: Color { worn?.accent ?? .brandCyan }
    private var litOpacity: Double { worn != nil ? 0.9 : 0.5 }

    var body: some View {
        Group {
            if let depth {
                // 7×3 + 1.5×2 = 24pt — tek kapsülle BİREBİR aynı ayak izi.
                HStack(spacing: normalizeWidth(2)) {
                    ForEach(1...3, id: \.self) { ring in
                        let lit = ring <= depth
                        Capsule(style: .continuous)
                            .fill(accent.opacity(lit ? litOpacity : 0.12))
                            .frame(width: normalizeWidth(7), height: normalizeHeight(1.5))
                            .shadow(
                                color: (lit && worn != nil) ? accent.glowShadow() : .clear,
                                radius: normalize(2)
                            )
                    }
                }
            } else {
                Capsule(style: .continuous)
                    .fill(accent.opacity(litOpacity))
                    .frame(width: normalizeWidth(24), height: normalizeHeight(1.5))
                    .shadow(color: worn != nil ? accent.glowShadow() : .clear, radius: normalize(2))
            }
        }
        .scaleEffect(x: drawn ? 1 : 0)      // .center anchor (default) → simetrik
        .opacity(drawn ? 1 : 0)
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.06)) { drawn = true }
        }
    }
}

