//
//  TraumaScale.swift
//  CryptoHighway
//
//  📳 SARSINTI MERDİVENİ — "hangi an daha ağır iner" sorusunun TEK cevabı
//  (2026-08-25)
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  Görsel vizyonun #16 kalemi ("Foundations of Feel") dört parça istiyor ve
//  üçü zaten inmişti: `trauma²` sönümü (`TraumaShakeEffect` decay karesi),
//  anticipation/overshoot yayları, ve rarity dili (`bb30d20`). Kalan dördüncü
//  parça birebir şuydu:
//
//      "a normalized trauma value with a DOCUMENTED VOCABULARY … so only
//       huge wins rock the screen"
//
//  Ölçüm (2026-08-25): **yedi çağrı yeri, yedi ÇIPLAK sabit**, hiçbiri
//  diğerini bilmiyor:
//
//      0.22→0.55  kaldıraçlı emir açılışı   CryptoView
//      0.40       satın alma (normal)       PurchaseAscensionHost
//      0.50       achievement               AchievementCelebrationOverlay
//      0.60       .massive kâr              PnLCelebrationOverlay
//      0.70       MUGETSU zirvesi           LFAOmegatsuResultHost
//      0.45→0.72  likidasyon (risk-ölçekli) PnLCelebrationOverlay
//      0.85       supernova                 PurchaseAscensionHost
//
//  🔬 **VE SÜRPRİZ: MERDİVEN ZATEN DOĞRUYDU.** Yedi değer sıralandığında
//  tutarlı bir hiyerarşi çıkıyor — kimse bozmamış. Yani buradaki kusur bir
//  YANLIŞ DEĞER değil, **görünmezlik**: hiyerarşi hiçbir yerde YAZILI değil.
//  Sekizinci olayı ekleyecek kişi yedi dosyayı açıp karşılaştırmak zorunda
//  kalacaktı — ve yapmayacaktı; bir sayı uyduracaktı. Merdiven ilk sapmada
//  sessizce ölürdü ve kimse fark etmezdi, çünkü *tek bir yanlış sarsıntı
//  hiçbir testi kırmaz.*
//
//  Bu, bu deponun kayıtlı dersinin birebir aynısı ([[feedback_muhur_kapsami_tiptir]]):
//  **sözlük elle yazılmaz, TEK KAYNAKTAN gelir.** Emsal `tools/ortak/muhur.py`
//  (7 lehçe, import'ta kendini sınar) ve `TierDisplayInfo.from(dropTier:)`
//  köprüsü — ikisi de ayrışmayı *yapısal olarak imkânsız* kıldı.
//
//  ═══ NE DEĞİŞTİ: HİÇBİR DEĞER ══════════════════════════════════════════
//  ⚠ Yedi sayının yedisi de **BİREBİR korundu**. Bugünkü his bit-birebir
//  aynıdır; bu dosya bir ayar değişikliği DEĞİL, bir *adlandırmadır*.
//  Tören zamanlamasına, yayına, sesine, ölçeğine dokunulmadı — bu depoda o
//  yasak altı ayrı yerde yazılı ve burada da geçerli.
//
//  ═══ YAZILI BOŞLUK (kapatılmadı, GÖRÜNÜR kılındı) ══════════════════════
//  Vizyon *"small trade 0.15"* diyor; merdivenin bugünkü en hafif basamağı
//  **0.22**. Yani alt uç eksik: sıradan bir işlem ekranı hiç sarsmıyor.
//  Bu bir HİS değişikliğidir ve ölçülmeden yapılmaz (cihazda önce/sonra
//  gerekir) ⇒ bu turda **yalnız yazılır**. Sözlük kurulunca boşluk artık
//  bir tahmin değil, merdivenin görünür bir basamağı.
//

import CoreGraphics

/// Ekran sarsıntısının olay sözlüğü — `.screenShake` post eden HER yer
/// buradan okur. Çıplak sayı yasaktır (`trauma_sozlugu_guard` çiviliyor).
///
/// Değerler `TraumaShakeEffect`e magnitude olarak gider ve orada
/// `mag × 24pt × intensity` ile piksele çevrilir; sönüm karelidir (trauma²).
enum TraumaScale {

    // MARK: - Basamaklar (küçükten büyüğe — SIRA ANLAMLIDIR)

    /// Kaldıraçlı emir açılışı — **tabanı**. Kaldıraçla büyür (bkz. `orderOpen(leverage:)`).
    /// Merdivenin en hafif ucu: bir işlem açmak bir kutlama değildir.
    static let orderOpenBase: CGFloat = 0.22

    /// Kaldıraçlı emir açılışının **tavanı** — 100x+ bile kutlamaların altında kalır.
    static let orderOpenCap: CGFloat = 0.55

    /// Satın alma töreni (normal) — para yüzeyi bilerek SAKİN.
    /// Ödemenin kendisi bir zafer değildir; kazanılan şey zaferdir.
    static let purchase: CGFloat = 0.40

    /// Likidasyonun **tabanı** — risk büyüklüğüyle ölçekli (bkz. `liquidation(riskUsd:)`).
    static let liquidationBase: CGFloat = 0.45

    /// Achievement kutlaması.
    static let achievement: CGFloat = 0.50

    /// `.massive` kâr — dünya sarsılır, tören sabit kalır.
    static let massiveGain: CGFloat = 0.60

    /// MUGETSU zirvesi (skor ≥ 100) — beceriye bağlı, kimliğe değil.
    static let mugetsuPeak: CGFloat = 0.70

    /// Likidasyonun **tavanı** — büyük pozisyon daha ağır iner.
    /// ⚠ Dürüst-eğitici ağırlık, dark-pattern DEĞİL: yalnız likidasyon sarsar,
    /// disiplinli/manuel kayıp sarsmaz.
    static let liquidationCap: CGFloat = 0.72

    /// Supernova — merdivenin TAVANI. Bundan ağır bir an yoktur.
    static let supernova: CGFloat = 0.85

    // MARK: - Ölçekli olaylar (formül de tek yerde yaşar)

    /// Emir açılışı: kaldıraç arttıkça ağırlaşır, ama kutlamaların altında kalır.
    /// Formül `CryptoView`den BİREBİR taşındı (5x→~5.6px · 50x→~8.3px · 100x+→~11px).
    static func orderOpen(leverage: Int) -> CGFloat {
        min(orderOpenCap, orderOpenBase + CGFloat(leverage) / 400.0)
    }

    /// Likidasyon: yüzde DEĞİL, risk edilen BÜYÜKLÜK ekseninde ölçekli.
    /// (Likidasyonda `pnlPercent` daima ~%100 wipe olduğu için gradyan veremez.)
    /// Formül `PnLCelebrationOverlay`den BİREBİR taşındı.
    static func liquidation(riskUsd: Double) -> CGFloat {
        min(liquidationCap, liquidationBase + min(liquidationCap - liquidationBase,
                                                  CGFloat(abs(riskUsd)) / 4000.0))
    }

    // MARK: - Merdivenin kendisi (nöbetin ve okuyucunun tek kaynağı)

    /// Sıralı basamaklar — yeni bir olay buraya girmeden sözlüğe giremez.
    /// `dogrula()` bu dizinin **monoton artan** olduğunu sınar: merdiven
    /// bozulursa bu bir yorum değil, ölçülebilir bir kusurdur.
    static let merdiven: [(ad: String, deger: CGFloat)] = [
        ("orderOpenBase", orderOpenBase),
        ("purchase", purchase),
        ("liquidationBase", liquidationBase),
        ("achievement", achievement),
        ("orderOpenCap", orderOpenCap),
        ("massiveGain", massiveGain),
        ("mugetsuPeak", mugetsuPeak),
        ("liquidationCap", liquidationCap),
        ("supernova", supernova),
    ]

    #if DEBUG
    /// Tek-atış bayrağı — sınama her sarsıntıda değil, ilkinde koşar.
    nonisolated(unsafe) static var merdivenSinandi = false
    #endif

    /// Merdivenin kusur şekli — **yapısal, cümle DEĞİL**.
    ///
    /// 🔴 İLK YAZIM `String` döndürüyordu ve iki nöbet birden yakaladı
    /// (`strings_doctor` C12 "döndürülen ham cümle" · `rdl_glif_guard` ham
    /// piktograf). İkisi de haklıydı: bir tanı metni bugün yalnız `print`e
    /// gidiyor olabilir, ama **döndürülen bir String bir gün ekrana basılır** —
    /// ve o gün çevrilmemiş, emoji taşıyan bir cümle oyuncuya görünür.
    /// Nöbetler gevşetilmedi; **tip düzeltildi.**
    enum MerdivenKusuru {
        /// `i`. basamak kendinden öncekinden HAFİF — sıra bozulmuş.
        case sirasiz(Int)
        /// `i`. basamak motorun `min(1.0, …)` clamp'inin üstünde — sessizce kırpılır.
        case tavanKirpilir(Int)
    }

    /// Merdivenin kendini sınaması — `muhur.py`nin "import'ta kendini sınar"
    /// deseninin Swift karşılığı. DEBUG'ta ilk sarsıntıda koşar.
    ///
    /// ⚠ Bu bir süs değil: bu dosyanın TEK işi hiyerarşiyi görünür tutmak, ve
    /// hiyerarşisi bozuk bir sözlük, sözlük olmamasından **daha kötüdür** —
    /// yanlış bir düzeni doğruymuş gibi gösterir.
    static func dogrula() -> MerdivenKusuru? {
        for i in 1..<merdiven.count where merdiven[i].deger < merdiven[i - 1].deger {
            return .sirasiz(i)
        }
        if let son = merdiven.indices.last, merdiven[son].deger > 1.0 {
            return .tavanKirpilir(son)
        }
        return nil
    }
}
