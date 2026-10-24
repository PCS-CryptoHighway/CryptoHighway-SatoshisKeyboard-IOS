//
//  DisclaimerViewModel.swift
//  CryptoHighway
//
//  Apple review + Türkiye KVKK + EU GDPR uyumlu disclaimer metnini
//  backend'den çeker, first-launch modal'ını UserDefaults flag ile
//  bir kez gösterir. Backend fetch fail olursa aynı metnin hard-coded
//  fallback'i devreye girer — reviewer hiçbir senaryoda boş modal görmez.
//

import Combine
import Foundation

final class DisclaimerViewModel: ObservableObject {
    @Published var disclaimerData: DisclaimerData?
    /// İ-11 — modal açıkken gelen fetch sonucu; kapanışta uygulanır.
    private var pendingDisclaimerData: DisclaimerData?
    @Published var showFirstLaunchModal: Bool = false

    private var cancellables = Set<AnyCancellable>()
    private let hasSeenKey = "hasSeenFirstLaunchDisclaimer"

    // MARK: - First-launch fields (backend > fallback)

    // app_language (default cihaz dili/bölgesinden — LanguageManager) → first-launch
    // disclaimer dili. Compliance: kullanıcı şartları KENDİ dilinde okumalı.
    private var lang: String { UserDefaults.standard.string(forKey: "app_language") ?? "en" }

    /// ✅ BU DOSYANIN KENDİ TARİF ETTİĞİ DÖNÜŞÜM İNDİ (2026-08-17).
    ///
    /// Buradaki yorum aylarca şunu yazıyordu: *"Backend bilingual olunca burası
    /// dil-bilen fetch'e döner."* Sunucu yarısı indi (`disclaimer.config.ts`
    /// `DEFAULT_DISCLAIMERS_TR` + handler `req.locale` okuyor) — dönüşüm bu.
    ///
    /// ═══ KAPATILAN ŞEY BİR DİL KUSURU DEĞİL, KONTROL KUSURUYDU ══════════
    /// TR metni eksik DEĞİLDİ (aşağıda, `fallbackTR`). Kusur şuydu: TR dalı
    /// backend'i TAMAMEN yok sayıyordu → hukuken zorunlu metnin UZAKTAN
    /// GÜNCELLEME YOLU Türkçe için ÖLÜYDÜ. Apple bir düzeltme isterse ya da
    /// bir hüküm yanlış çıkarsa, `Configuration` satırı EN oyuncuya ulaşır,
    /// TR oyuncuya ULAŞMAZDI — yeni bir uygulama sürümü çıkmadan.
    ///
    /// ═══ NİYE `locale` ALANINA BAĞLI (tahmin değil BEYAN) ═══════════════
    /// Yalnız `disclaimerData != nil` diye backend'e güvenmek REGRESYON
    /// olurdu: TR bilmeyen ESKİ bir sunucu İngilizce döner, istemci onu basar
    /// ve Türk oyuncu compliance metnini İngilizce okur. Sunucu artık servis
    /// ettiği dili payload'da BEYAN EDİYOR; alan `"tr"` değilse yerel Türkçe
    /// yedek KAZANIR. İki yarı böylece birbirinden BAĞIMSIZ güvenlidir —
    /// hangisi önce deploy edilirse edilsin, oyuncu doğru dili görür.
    private var backendTR: DisclaimerData? {
        guard let d = disclaimerData, d.locale == "tr" else { return nil }
        return d
    }

    var firstLaunchTitle: String {
        if lang == "tr" { return backendTR?.firstLaunch.title ?? Self.fallbackTR.firstLaunch.title }
        return disclaimerData?.firstLaunch.title ?? Self.fallback.firstLaunch.title
    }

    var firstLaunchBody: String {
        if lang == "tr" { return backendTR?.firstLaunch.body ?? Self.fallbackTR.firstLaunch.body }
        return disclaimerData?.firstLaunch.body ?? Self.fallback.firstLaunch.body
    }

    var firstLaunchAcceptLabel: String {
        if lang == "tr" {
            return backendTR?.firstLaunch.acceptLabel ?? Self.fallbackTR.firstLaunch.acceptLabel
        }
        return disclaimerData?.firstLaunch.acceptLabel ?? Self.fallback.firstLaunch.acceptLabel
    }

    // MARK: - Inline footer fields (every "simulated price" surface uses this)

    // 🔴 YARIM KARARIN İKİNCİ YARISI (2026-08-17).
    //
    // Yukarıdaki `firstLaunch` alanlarının ÜÇÜ de TR dalını taşıyor ve
    // gerekçesi bu dosyada yazılı: *"compliance: kullanıcı şartları KENDİ
    // dilinde okumalı"*. Ama SATIR-İÇİ bildirim alanları o dalı TAŞIMIYORDU
    // — aynı dosya, aynı karar, YARIM uygulanmış.
    //
    // KARNEYLE GÖRÜLDÜ (`karne/probe/pro.png`, 2026-08-17): Pro ekranının
    // altında "Simulated prices for gameplay only…" İngilizce basıyor ve
    // HEMEN ÜSTÜNDE "Açık pozisyon yok." Türkçe — yan yana iki satır, iki
    // dil. `TermsOfUseSheet:7-9` bunu App Review RİSK SINIFI ilan etmiş.
    //
    // Ve Türkçesi ZATEN REPODA: `fallbackTR.tradingFooter.text` +
    // `priceTag: "Simüle"`. Yeni metin YAZILMADI, var olan SEÇİLDİ.
    //
    // ✅ SINIR KALKTI (2026-08-17): yukarıdaki blok *"backend payload'ı hâlâ EN
    // ve locale desteği YOK … kalıcı çözüm sunucu locale'i (Y-09'un SUNUCU
    // yarısı)"* diyordu. O yarı İNDİ. Bu iki alan da artık `backendTR`
    // üzerinden geçiyor — yani sunucu metni değişirse Türk oyuncu ONU GÖRÜR,
    // yerel yedek yalnız sunucu TR beyan ETMEZSE devreye girer.
    var tradingFooterText: String {
        if lang == "tr" { return backendTR?.tradingFooter.text ?? Self.fallbackTR.tradingFooter.text }
        return disclaimerData?.tradingFooter.text ?? Self.fallback.tradingFooter.text
    }

    var priceTag: String {
        if lang == "tr" { return backendTR?.priceTag ?? Self.fallbackTR.priceTag }
        return disclaimerData?.priceTag ?? Self.fallback.priceTag
    }

    // ⚠ DÜRÜST MUHASEBE — AŞAĞIDAKİ ÜÇ DAL BUGÜN HİÇBİR ŞEYİ DEĞİŞTİRMİYOR
    // (ölçüldü 2026-08-17; "fix" diye raporlanmasınlar):
    //
    //  · `priceTag` → TÜKETİCİSİ SIFIR. Repo taraması: tek isabet kendi DTO
    //    tanımı (`DisclaimerService:26`). Backend bu alanı gönderiyor, VM
    //    açıyor, HİÇBİR yüzey okumuyor — ölü bir compliance kanalı.
    //    Grafikteki "SIMULATED" çipi/filigranı bu alandan DEĞİL, kanonik EN
    //    literalden geliyor ve öyle olması BİLİNÇLİ
    //    (`SimulatedChartWatermark:26`: "'SIMULATED' kanonik EN", F3.1 [K]).
    //    Silinmedi ([[feedback-transform-dont-delete]]): alan bir gün
    //    okunacaksa dilinin doğru gelmesi gerekir; ölü olduğu BURAYA yazıldı.
    //  · `currencySymbol`/`currencyName` → iki dilde de "P1X". Kanonik ad,
    //    F3.1 [K] gereği ÇEVRİLMEZ; dal yalnız iki fallback bir gün
    //    ayrışırsa davranışın tek yerde kalması için var.
    //
    // Bu turun GERÇEK düzeltmesi YALNIZ `tradingFooterText`tir ve karneyle
    // önce/sonra doğrulandı.
    // Bu ikisi iki dilde de "P1X" (F3.1 [K], kanonik ad — ÇEVRİLMEZ), yani
    // `backendTR`e geçiş DAVRANIŞI DEĞİŞTİRMEZ. Yine de geçiriliyor: "bazı
    // dallar backend okur, bazıları okumaz" asimetrisi tam olarak bu turda
    // kapattığım sınıf. Beş alanın beşi aynı yoldan geçer.
    var currencySymbol: String {
        if lang == "tr" { return backendTR?.currencySymbol ?? Self.fallbackTR.currencySymbol }
        return disclaimerData?.currencySymbol ?? Self.fallback.currencySymbol
    }

    var currencyName: String {
        if lang == "tr" { return backendTR?.currencyName ?? Self.fallbackTR.currencyName }
        return disclaimerData?.currencyName ?? Self.fallback.currencyName
    }

    // MARK: - Lifecycle

    func checkFirstLaunch() {
        let hasSeen = UserDefaults.standard.bool(forKey: hasSeenKey)
        if !hasSeen {
            showFirstLaunchModal = true
        }
    }

    func fetchDisclaimer() {
        // First-launch modal fetch tamamlanmasını beklemez — fallback metinle açılır,
        // backend veri ulaşınca transparan olarak güncellenir.
        checkFirstLaunch()

        DisclaimerService.shared.getDisclaimer()
            .receive(on: DispatchQueue.main)
            .sink { _ in }
            receiveValue: { [weak self] response in
                guard let self else { return }
                // İ-11 — MODAL AÇIKKEN METİN TAKAS EDİLMEZ: fetch, oyuncu
                // fallback metni OKURKEN dönebiliyor ve compliance metni
                // gözünün önünde değişiyordu. Modal açıksa veri bekletilir,
                // kapanışta (ya da bir sonraki açılışta) uygulanır.
                if self.showFirstLaunchModal {
                    self.pendingDisclaimerData = response.data
                } else {
                    self.disclaimerData = response.data
                }
                // 🔴 POLİTİKA DEĞİŞTİYSE BİLDİR (2026-08-21, envanter [94]).
                self.politikaSurumunuDegerlendir(response.data.policyVersion)
            }
            .store(in: &cancellables)
    }

    func dismissFirstLaunch() {
        UserDefaults.standard.set(true, forKey: hasSeenKey)
        // Kabul edilen SÜRÜM damgalanır — bir sonraki materyal değişikliğe
        // kadar bir daha sorulmaz. Damga burada atılır çünkü oyuncu metni
        // GÖRÜP kapattığı an, taahhüdün karşılığı verilmiş olur.
        if let s = bekleyenPolitikaSurumu {
            UserDefaults.standard.set(s, forKey: Self.gorulenSurumAnahtari)
            bekleyenPolitikaSurumu = nil
        }
        showFirstLaunchModal = false
        if let pending = pendingDisclaimerData {
            disclaimerData = pending
            pendingDisclaimerData = nil
        }
    }

    /// Re-present the disclaimer at any time (Profile → Disclaimer entry,
    /// QuantumForge "See disclaimer" footer link, etc.). Does NOT clear
    /// the hasSeen flag — accepting this view does not re-prompt later.
    func presentDisclaimerAgain() {
        showFirstLaunchModal = true
    }

    // MARK: - [94] Politika sürümü

    /// Oyuncunun GÖRDÜĞÜ politika sürümü. 0 = hiç damgalanmamış.
    static let gorulenSurumAnahtari = "policy.seenVersion"

    /// Modal kapanınca damgalanacak sürüm (kabul anına kadar bekler).
    private var bekleyenPolitikaSurumu: Int?

    /// 🔴 MATERYAL DEĞİŞİKLİK BİLDİRİMİ — §11/§14'ün karşılığı.
    ///
    /// Politika metni değişip sürüm arttığında oyuncuya YENİDEN gösterilir.
    /// Yeni bir yüzey icat edilmedi: gösterilecek şey zaten disclaimer
    /// metninin kendisi ve politikanın kendi cümlesi *"continued use after
    /// an update means you accept the revised policy"* diyor — yani doğru
    /// eylem yeniden onaydır, bir bilgi çubuğu değil.
    ///
    /// ⚠ ÜÇ HÂL AYRI TUTULUR:
    ///  · Sunucu sürüm GÖNDERMEDİ (`nil`) → eski sunucu; hiçbir şey yapma.
    ///    `?? 0` yazmak burada sahte bir "artış" üretirdi.
    ///  · Oyuncuda damga YOK (0) → bu mekanizmadan ÖNCEKİ kullanıcı ya da
    ///    ilk kurulum. Sessizce benimse — geçmiş sürümler numaralanmamıştı,
    ///    "değişti" demek YALAN olurdu.
    ///  · Damga var ve gelen sürüm BÜYÜK → gerçek materyal değişiklik: bildir.
    func politikaSurumunuDegerlendir(_ gelen: Int?) {
        guard let gelen else { return }
        let gorulen = UserDefaults.standard.integer(forKey: Self.gorulenSurumAnahtari)
        if gorulen == 0 {
            // Sessiz benimseme — bildirim YOK.
            UserDefaults.standard.set(gelen, forKey: Self.gorulenSurumAnahtari)
            return
        }
        guard gelen > gorulen else { return }
        bekleyenPolitikaSurumu = gelen
        showFirstLaunchModal = true
    }

    // MARK: - Fallback (backend unreachable / legal-grade metin aynı)
    //
    // Mirrors backend `src/features/app/disclaimer.config.ts`
    // DEFAULT_DISCLAIMERS body. Update both in lock-step when polishing
    // the compliance language so the fallback never drifts.

    // i18n:[K-BLOK] — ÇEVRİLMEZ, ÇÜNKÜ BURASI BİR ÇEVİRİ YERİ DEĞİL: bu blok
    // backend `disclaimer.config.ts`in AYNASIDIR ve yalnız fetch DÜŞERSE
    // okunur. Yalnız burayı Türkçeleştirmek, çevrimdışı oyuncuya Türkçe /
    // çevrimiçi oyuncuya İngilizce compliance metni göstermek olurdu —
    // uyumluluk metninde iki farklı gerçek. GERÇEK İŞ BACKEND'DE:
    // §4.12.D (içerik i18n sıfır altyapı) + Y-09 `Accept-Language` +
    // `ContentTranslation` tablosu. O indiğinde burası da onunla iner.
    private static let fallback = DisclaimerData(
        firstLaunch: DisclaimerData.FirstLaunch(
            title: "Live Data · Virtual $",
            body: [
                // 2.0 METNİ (policyVersion 5, Reader "olur" 2026-09-25) — Server
                // `disclaimer.config.ts` `DEFAULT_DISCLAIMERS` ile BAYT BAYT aynı;
                // `disclaimer_ayna_guard` ölçer. Yalnız fetch düşerse okunur.
                "This is a practice environment. All positions and balances are virtual.",
                "Prices are live and update in real time, and trades and PnL follow the real market — with virtual money only. Nothing here pays out real-world value.",
                "Real prices. Virtual money. The decisions are yours.",
                "— Full notice —",
                "• All balances — virtual dollars (virtual $) and Gold — and all items are virtual. They have no real-world monetary value, cannot be exchanged for real money, cryptocurrency or any real-world asset, and cannot be transferred outside this app.",
                "• Virtual $ is never sold and is not part of any subscription or in-app purchase. You receive it only free of charge: a one-time starter amount when you connect your account with Apple or Google, rewards for playing, and rewarded ads where offered.",
                "• Gold can be earned in play or bought as virtual content. It is used only inside the game (Quantum Reforge upgrades and the player marketplace).",
                "• BTC, ETH, SOL, JUP and PAXG prices come from Binance's public market data stream, relayed live by our servers. If the connection drops, the app shows OFFLINE until the live price returns. No real trading, transfer, custody or mining takes place.",
                "• Binance is a trademark of its owner. CryptoHighway is not affiliated with, endorsed by, sponsored by or licensed by Binance. We only read its public market data.",
                "• BTC, ETH, SOL, JUP and PAXG appear only as live price references for gameplay. CryptoHighway is not affiliated with Jupiter or any other crypto project, and it does not sell, hold or transfer any crypto asset.",
                "• Trades, PnL, fees and liquidations follow the game's published rules, modeled on real exchange rules; each real-world number carries its source code (Source Trace). The discipline you practice is real; the money is not. There are no deposits, withdrawals or real orders.",
                "• The Quantum Reforge upgrade system shows the exact success probability before every attempt. Committing maximum resources (equal-level sacrifice + 5 Boost Scrolls) yields a deterministic 100% guaranteed upgrade — there is always a non-random path forward.",
                "• Subscriptions unlock in-game content — Gold, equipment and items — some of which carry ongoing in-game effects. Virtual $ is never included. Subscriptions auto-renew at the price and interval shown in the App Store unless cancelled at least 24 hours before the end of the current period. You can cancel anytime in Settings → Apple Account → Subscriptions. On Android, payment is charged to your Google Play account; you can cancel anytime in the Google Play Store app → Profile → Payments & subscriptions → Subscriptions.",
                "• This app is for entertainment and discipline training only. Nothing here is financial advice, an investment recommendation or a guarantee of real-world trading results.",
                "• By continuing, you confirm that you understand this is a game with no real-world monetary value and accept these terms.",
            ].joined(separator: "\n\n"),
            acceptLabel: "I Understand"
        ),
        tradingFooter: DisclaimerData.TradingFooter(
            text: "Live prices, virtual money — for gameplay only. No real transactions are executed. Price data via public market data feeds (e.g. Binance)."
        ),
        priceTag: "Live Data · Virtual $",
        currencySymbol: "P1X",
        currencyName: "P1X",
        // Yerel yedek kendi dilini BEYAN EDER. `backendTR` yalnız AĞDAN gelen
        // `disclaimerData`ya bakar, yani bu değer bugün karar vermiyor — ama
        // "hangi dil?" sorusunun cevabı her `DisclaimerData` örneğinde
        // taşınır. Boş bırakmak, alanın sözleşmesini yarım uygulamak olurdu.
        locale: "en",
        // Yerel yedek SUNUCUDAN gelmez → politika sürümü BİLİNMİYOR.
        // `0` yazmak sahte bir "politika değişti" bildirimi üretirdi;
        // `nil` "bilinmiyor"dur ve hiçbir karar tetiklemez.
        policyVersion: nil,
        policyLastUpdated: nil
    )

    // Türkçe first-launch fallback (TR cihaz/bölge). EN fallback ile lock-step güncellenir.
    private static let fallbackTR = DisclaimerData(
        firstLaunch: DisclaimerData.FirstLaunch(
            title: "Canlı veri · Sanal $",
            body: [
                // 2.0 METNİ — Server `DEFAULT_DISCLAIMERS_TR` ile bayt bayt aynı (aynı nöbet).
                "Burası bir antrenman ortamı. Tüm pozisyonlar ve bakiyeler sanaldır.",
                "Fiyatlar canlıdır ve gerçek zamanlı güncellenir; işlemler ve PnL gerçek piyasayı izler — yalnızca sanal parayla. Burada hiçbir şey gerçek dünya değeri ödemez.",
                "Gerçek fiyatlar. Sanal para. Kararlar senin.",
                "— Tam bildirim —",
                "• Tüm bakiyeler — sanal dolar (sanal $) ve Gold — ve tüm eşyalar sanaldır. Gerçek dünyada parasal değerleri yoktur; gerçek paraya, kripto paraya ya da herhangi bir gerçek varlığa dönüştürülemez ve bu uygulamanın dışına aktarılamaz.",
                "• Sanal $ asla satılmaz; hiçbir aboneliğe ya da uygulama içi satın almaya dahil değildir. Yalnızca ücretsiz edinilir: Apple ya da Google ile hesabını bağladığında bir kerelik başlangıç tutarı, oynama ödülleri ve sunulduğu yerde ödüllü reklamlar.",
                "• Gold oynayarak kazanılabilir ya da sanal içerik olarak satın alınabilir. Yalnızca oyunun içinde kullanılır (Quantum Reforge yükseltmeleri ve oyuncu pazarı).",
                "• BTC, ETH, SOL, JUP ve PAXG fiyatları Binance'in herkese açık piyasa veri akışından gelir ve sunucularımızca canlı iletilir. Bağlantı koparsa uygulama canlı fiyat dönene dek ÇEVRİMDIŞI gösterir. Gerçek ticaret, transfer, saklama ya da madencilik yapılmaz.",
                "• Binance, sahibinin ticari markasıdır. CryptoHighway, Binance ile bağlantılı değildir; Binance tarafından onaylanmamış, desteklenmemiş ya da lisanslanmamıştır. Yalnızca herkese açık piyasa verisini okuruz.",
                "• BTC, ETH, SOL, JUP ve PAXG yalnızca oynanış için canlı fiyat referansı olarak görünür. CryptoHighway'in Jupiter ya da başka bir kripto projesiyle bağı yoktur; hiçbir kripto varlığı satmaz, tutmaz ya da aktarmaz.",
                "• İşlemler, PnL, ücretler ve likidasyonlar oyunun yayımlanmış kurallarını izler; kurallar gerçek borsa kurallarından alınmıştır ve gerçek dünyadan gelen her sayı kaynak kodunu taşır (Kaynak İzi). Çalıştığın disiplin gerçektir; para değildir. Para yatırma, çekme ya da gerçek emir yoktur.",
                "• Quantum Reforge yükseltme sistemi her denemeden önce kesin başarı olasılığını gösterir. Maksimum kaynak (aynı seviye feda + 5 Boost Scroll) deterministik %100 garantili yükseltme verir — her zaman rastlantısal olmayan bir yol vardır.",
                "• Abonelikler oyun içi içeriğin kilidini açar — Gold, teçhizat ve eşyalar; bir kısmı süregelen oyun içi etkiler taşır. Sanal $ asla dahil değildir. Mevcut dönem bitmeden en az 24 saat önce iptal edilmezse App Store'da gösterilen fiyat ve aralıkta otomatik yenilenir. İstediğin zaman Ayarlar → Apple Hesabı → Abonelikler'den iptal edebilirsin. Android'de ödeme Google Play hesabına tahsil edilir; istediğin zaman Google Play Store uygulamasında Profil → Ödemeler ve abonelikler → Abonelikler'den iptal edebilirsin.",
                "• Bu uygulama yalnızca eğlence ve disiplin antrenmanı içindir. Burada gösterilen hiçbir şey finansal tavsiye, yatırım önerisi ya da gerçek dünya ticaret sonucu garantisi değildir.",
                "• Devam ederek, bunun gerçek dünya parasal değeri olmayan bir oyun olduğunu anladığını ve bu şartları kabul ettiğini onaylarsın.",
            ].joined(separator: "\n\n"),
            acceptLabel: "Anladım"
        ),
        tradingFooter: DisclaimerData.TradingFooter(
            // "Binance ile sağlanır" TEDARİK/İŞ BİRLİĞİ gibi okunuyordu ve
            // İngilizce muadilinden ("via public market data feeds") sapıyordu.
            // Böyle bir ilişki yok: yalnız herkese açık veriyi okuyoruz.
            text: "Canlı fiyatlar, sanal para — yalnızca oynanış için. Gerçek işlem yapılmaz. Fiyat verisi kamuya açık piyasa veri akışlarından alınır (ör. Binance)."
        ),
        priceTag: "Canlı veri · Sanal $",
        currencySymbol: "P1X",
        currencyName: "P1X",
        locale: "tr",
        // Yerel yedek SUNUCUDAN gelmez → politika sürümü BİLİNMİYOR.
        // `0` yazmak sahte bir "politika değişti" bildirimi üretirdi;
        // `nil` "bilinmiyor"dur ve hiçbir karar tetiklemez.
        policyVersion: nil,
        policyLastUpdated: nil
    )
}
