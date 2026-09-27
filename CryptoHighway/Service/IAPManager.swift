//
//  IAPManager.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.01.2026.
//
//  Atomik purchase flow: transaction.finish() YALNIZ backend doğruladıktan sonra.
//  Transaction.updates (auto-renew, offline-pending) ve Transaction.unfinished
//  (app killed mid-purchase) backend'e dispatch eder, başarısız olursa unfinished
//  bırakır — Apple StoreKit otomatik retry yapar.
//
//  ═══ 🔴 BU DOSYA NÖBET ALTINDA (2026-08-22) ═══════════════════════════════
//  `tools/storekit/iap_contract_guard.py` — dört TAŞIYICI sözleşmeyi çiviler:
//    (1) misafir kapısı `product.purchase()`ten ÖNCE (SIRA ölçülür, varlık değil)
//    (2) `loadProducts` MERGE eder — `self.products`e her atama `merged`den gelir
//    (3) `purchase(_:)` finish ETMEZ · `finishTransaction(_:)` finish EDER
//    (4) teslim yolları (handleIncoming/notifyBackend/deliverForeignTransaction)
//        misafir kontrolü İÇERMEZ — parası alınmış işlem koşulsuz teslim edilir
//
//  NİYE YAZILDI: dördü de zaten DOĞRUYDU ama hiçbir nöbet BAKMIYORDU. iOS'ta
//  test target'ı yok; IAPManager'a bakan üç alet başka şey tutuyordu
//  (rail_product_guard → unknownProductIDs · misafir_odeme_koprusu_guard bu
//  dosyayı AÇIKÇA atlıyor · cta_sku_yukleme_guard → yalnız `.products` okuması).
//  `merged` / `.finish()` / `product.purchase()` sözcüklerinin tools/ ağacında
//  0 isabeti vardı: bu dördünü bozan bir refactor TÜM nöbetleri yeşil bırakırdı.
//  Yeşil "denetlendi" değil, "kimse bakmadı" demekti.
//
//  Aşağıdaki dört bölgeyi değiştirirken nöbeti koş: kırmızı yanıyorsa
//  düzeltmen değil, sözleşme kırılmıştır — para hattı orada duruyor.
//

import FirebaseAuth
import os
import StoreKit
import SwiftUI

private let iapLog = Logger(subsystem: Bundle.main.bundleIdentifier ?? "CryptoHighway", category: "IAP")

@MainActor
class IAPManager: ObservableObject {
    /// Apple bir alımı TAMAMLAMADAN döndüğü son an (`.userCancelled`).
    ///
    /// 🔴 NEDEN (2026-09-18 · Reader, TestFlight 393): *"şifreden sonra purchase
    ///   butonu gelmedi … insanları satın almaya ikna ettikten sonra bir de böyle
    ///   çalışmazsa tekrar nasıl ikna edicez."* Ölçüldü (alim-akisi-oku.js):
    ///   15 denemenin 7'sinde Apple, onay sayfasını hiç göstermeden 9–17 sn
    ///   sonra "userCancelled" döndürdü — oyuncu iptal ETMEMİŞTİ. Uygulama bu
    ///   dalda SESSİZDİ: oyuncu şifre girip bekliyor, hiçbir şey olmuyordu.
    ///   Apple "vazgeçti" ile "tamamlayamadım"ı aynı cevapla söylüyor; ayırt
    ///   EDEMEYİZ, ama sessiz de kalmayız: ekran dürüst bir cümle basar.
    @Published var tamamlanmayanAlimAni: Date? = nil
    static let shared = IAPManager()

    @Published private(set) var purchasedProductsID = Set<String>()

    @Published var products: [Product] = []

    @Published var isLoading = false

    /// 🔴 APPLE'IN **TANIMADIĞI** ÜRÜN KİMLİKLERİ — kesin bilgi, tahmin değil.
    ///
    /// `Product.products(for:)` bilmediği ID'yi **sessizce atlar**: hata
    /// fırlatmaz, `catch` çalışmaz, dönen dizide o ID yoktur. Yani aracın
    /// BAŞARISIZLIĞI başarısıyla aynı şekle sahiptir — bu deponun kayıtlı
    /// vakum sınıfı. Sonuç: "ürün henüz yüklenmedi" ile "ürün Apple'da YOK"
    /// bugüne dek ne ekranda ne logda ayırt edilebiliyordu; `products.first`
    /// ikisinde de `nil` dönüyordu.
    ///
    /// Bu küme yalnız **cevap geldiğinde** yazılır: sorduk, Apple döndü, o ID
    /// listede yoktu. Ağ hatası (`catch`) buraya HİÇBİR ŞEY yazmaz — orada
    /// cevap hiç gelmedi ve "bilinmiyor", "yok" demek değildir.
    @Published private(set) var unknownProductIDs = Set<String>()

    // MARK: - Giriş Teklifi (Intro Offer) — DENEMEYİ OKUYAN KATMAN
    //
    // ═══ KUSUR NEYDİ ═════════════════════════════════════════════════════
    // App Store Connect'te dört aboneliğin DÖRDÜNDE de 7 günlük FREE_TRIAL
    // (1×ONE_WEEK) 175 ülkede CANLI — Apple'ın kendi kaydıyla ölçüldü
    // (`scripts/asc-verify-free-trial.ts`, 2026-08-22) — ve her iki
    // `.storekit` dosyasında da tanımlı. Ama UYGULAMA ONU HİÇ OKUMUYORDU:
    // `introductoryOffer` · `isEligibleForIntroOffer` · `SubscriptionInfo`
    // sözcüklerinin 574 Swift dosyasında **sıfır kod isabeti** vardı. Tek
    // isabet `UpgradeBadge.swift`teki bir YORUMDU ("…trial dili StoreKit
    // isEligibleForIntroOffer kontrolüyle geri gelebilir"). Yani kuralı
    // ANLATAN satır vardı, UYGULAYAN satır yoktu.
    //
    // ═══ NASIL GÖRÜNÜYORDU ═══════════════════════════════════════════════
    // Hiçbir şekilde. Paywall açılıyor, ürünler geliyor, fiyat doğru — yalnız
    // oyuncunun HAK ETTİĞİ deneme hiç doğmuyordu. Yeşil bir ekranda EKSİK
    // olan şey görünmez; satın alınmayan abonelik "fiyat pahalı" ile "denemesi
    // olduğunu bilmiyordu" arasında hiçbir fark üretmiyordu.
    //
    // ═══ NEDEN BU ÇÖZÜM ══════════════════════════════════════════════════
    // Teklifi okumak TEK BAŞINA yetmez; üç ayrı yerde para hakkında yanlış
    // cümle üretir. Üçü de tek nesnede birlikte doğar ki çağıran birini alıp
    // diğerini unutamasın:
    //
    //  (1) TEKLİF ≠ DENEME. `introductoryOffer`ın VAR OLMASI onun ücretsiz
    //      olduğunu göstermez: `payAsYouGo` / `payUpFront` giriş dönemi
    //      PARALIDIR — indirimdir, deneme değil. Bir alanın dolu olması
    //      anlamlı bir değer taşıdığı anlamına gelmez.
    //  (2) TEKLİF ≠ HAK. Denemesini daha önce kullanmış Apple hesabı onu bir
    //      daha ALAMAZ. O hesaba "7 gün ücretsiz" göstermek KIRIK VAATtir —
    //      tam olarak 2026-07-18'de UpgradeBadge'den sökülen cümle. Teklif
    //      okunuyorsa uygunluk da okunmak ZORUNDADIR.
    //  (3) DENEME ≠ BEDAVA. Apple 3.1.1: fiyat + yenileme + iptal yolu AYNI
    //      ekranda olmalı. Bu yüzden teklifin yanında YENİLEME fiyatı ve
    //      periyodu da taşınır — "sonra ne olacağı" ikinci bir sorgu
    //      gerektirmesin, çünkü gerektirdiğinde biri onu sormayı unutur.
    //
    // ⚠ BİÇİMLENDİRME BURADA YAPILMAZ — bilerek. Bu katman YAPI taşır (mod,
    // periyot, sayı, fiyat); cümleyi ekran kurar. Para cümlesi tek bir dilde
    // doğamaz (EN+TR kilit adım) ve zahmetsizlik dili yasaktır.

    /// Bir aboneliğin giriş teklifi **ve** BU Apple hesabının ona hak kazanıp
    /// kazanmadığı — ikisi ayrılmaz, çünkü ayrı okunduklarında biri unutulur.
    struct IntroOffer {
        let productID: String
        /// Apple'ın ödeme modu. `.freeTrial` DIŞINDAKİ her değer PARALI giriş
        /// dönemi demektir; bu yüzden "deneme mi" ayrıca sorulur.
        let paymentMode: Product.SubscriptionOffer.PaymentMode
        /// Teklif dönemi (ASC'deki ONE_WEEK burada `.week` × 1 olarak gelir).
        let period: Product.SubscriptionPeriod
        /// Kaç periyot sürdüğü. ×1 ile ×3 aynı cümleyi kurmaz.
        let periodCount: Int
        /// Giriş döneminin fiyatı, oyuncunun para biriminde ("₺0,00" / "$0.00").
        let displayPrice: String
        /// 🔴 3.1.1 — teklif BİTİNCE ödenecek fiyat, AYNI nesnede taşınır.
        let renewalDisplayPrice: String
        /// Yenileme periyodu (aylık/yıllık) — "sonra ne olacağı"nın diğer yarısı.
        let renewalPeriod: Product.SubscriptionPeriod
        /// BU hesap teklife hak kazanıyor mu. `false` ise ekran deneme dilini
        /// KURAMAZ; teklif üründe durur ama bu oyuncuya ait değildir.
        let isEligible: Bool

        /// Giriş dönemi gerçekten ÜCRETSİZ mi — teklifin var olması yetmez.
        var isFreeTrial: Bool { paymentMode == .freeTrial }

        /// Ekranın deneme cümlesini kurmaya hakkı var mı — **TEK KAPI**.
        /// Üç yüzey (paywall · upgrade rozeti · offers rail) bu soruyu ayrı
        /// ayrı kurarsa biri eksik kurar ve kırık vaat oradan sızar: tek
        /// yerde kapatılan kusur ikizinde yaşamaya devam eder.
        var canPromiseTrial: Bool { isEligible && isFreeTrial }
    }

    /// productID → giriş teklifi. `loadProducts` her koşumunda tazelenir.
    /// Teklifi OLMAYAN ürün burada HİÇ bulunmaz — yokluk `nil`dir, `false`
    /// taşıyan bir kayıt değil.
    @Published private(set) var introOffers: [String: IntroOffer] = [:]

    /// TEK ÜRÜN OKUMASI — teklif + uygunluk, StoreKit'e sorularak.
    ///
    /// Abonelik olmayan üründe ve teklifi olmayan abonelikte `nil` döner.
    /// İkisi de ekranda aynı şeyi yapar (deneme satırı çizilmez) ama sessizce
    /// "uygun değil" saymak yerine yokluk açıkça yokluktur.
    func introOffer(for product: Product) async -> IntroOffer? {
        guard let subscription = product.subscription,
              let offer = subscription.introductoryOffer else { return nil }
        // Uygunluk ürünle BİRLİKTE okunur — ayrı bir çağrıya bırakılırsa
        // çağıranlardan biri onu sormaz ve deneme vaadi hak etmeyene gider.
        let uygun = await subscription.isEligibleForIntroOffer
        return IntroOffer(
            productID: product.id,
            paymentMode: offer.paymentMode,
            period: offer.period,
            periodCount: offer.periodCount,
            displayPrice: offer.displayPrice,
            // Yenileme fiyatı ürünün KENDİ fiyatıdır: teklif bittiğinde
            // oyuncunun ödeyeceği rakam budur (3.1.1'in "sonra ne olacak"ı).
            renewalDisplayPrice: product.displayPrice,
            renewalPeriod: subscription.subscriptionPeriod,
            isEligible: uygun
        )
    }

    /// Uygunluk TEK BAŞINA — çağıran teklifin ayrıntısını istemiyorsa.
    ///
    /// ⚠ Abonelik olmayan ürün `false` döner: "bu üründe deneme kavramı YOK"
    /// ile "hakkın bitmiş" ekran için aynı sonuçtur (deneme dili kurulmaz),
    /// ve ikisinde de `true` dönmek kırık vaat üretirdi.
    func isEligibleForIntroOffer(_ product: Product) async -> Bool {
        guard let subscription = product.subscription else { return false }
        return await subscription.isEligibleForIntroOffer
    }

    /// Verilen ürünlerin tekliflerini tazeler ve `introOffers`e **MERGE** eder.
    ///
    /// ⚠ MERGE, replace DEĞİL — `loadProducts` gibi burası da 3 AYRIK ID
    /// setinden besleniyor. Düz atama, başka sekmenin okuduğu teklifi silerdi:
    /// `products` alanında tam bu kusur yaşandı ve rayı fiyatsız bıraktı.
    /// İkizini burada doğurmuyoruz.
    /// ⚠ Parametre `urunler` — `products` DEĞİL. Aynı adı taşısaydı yayınlanan
    /// `self.products` dizisini GÖLGELERDİ ve bu gövdeyi sonradan düzenleyen
    /// biri "zaten tüm ürünler" sanıp parametreyi yok sayabilirdi.
    func refreshIntroOffers(for urunler: [Product]) async {
        var guncel = introOffers
        for p in urunler where p.subscription != nil {
            if let teklif = await introOffer(for: p) {
                guncel[p.id] = teklif
            } else {
                // Teklif ASC'den KALDIRILDIYSA eski kayıt silinmeli. Yoksa
                // ekran, artık var olmayan bir denemeyi vaat etmeye devam
                // eder — sessiz kırık vaat, ilk hâlinden daha kötüsü.
                guncel.removeValue(forKey: p.id)
            }
        }
        introOffers = guncel
    }

    private var updates: Task<Void, Never>? = nil

    private init() {
        updates = newTransactionListenerTask()

        // App açılışında askıda kalan transaction'ları temizle — purchase sonrası
        // crash ya da network fail olduğunda burası retry başlatır.
        Task {
            await processUnfinishedTransactions(tetik: .acilis)
        }

        // 🔴 ÖNE GELİŞTE DE TARANIR (DERSLER KARAR 19c, 2026-09-27).
        // Eskiden yalnız init'te taranıyordu: oyuncu ödedi, sunucu o an
        // düştü, uygulama arka plana gitti ve geri geldi — teslim bir sonraki
        // SOĞUK açılışa kalıyordu. StoreKit `Transaction.updates` bizde
        // unfinished kalan işlem için yeni bir "update" doğurmaz; öne geliş,
        // ödenmiş ama teslim edilmemiş işlemin doğal ikinci şansıdır.
        oneGelisGozlemcisi = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.processUnfinishedTransactions(tetik: .oneGelis)
            }
        }
    }

    deinit {
        updates?.cancel()
        if let g = oneGelisGozlemcisi { NotificationCenter.default.removeObserver(g) }
    }

    private var oneGelisGozlemcisi: NSObjectProtocol?
    /// Aynı anda iki tarama koşmasın (açılış + hemen ardından öne geliş).
    private var bitmemisTaramaSuruyor = false

    // MARK: - 1. Ürünleri Getir (Fetch Products)
    /// Backend'den veya ViewModel'den gelen Product ID listesini parametre olarak alır.
    func loadProducts(ids: [String]) async {
        isLoading = true
        do {
            // App Store'a soruyoruz: "Bu ID'lere sahip ürünler var mı?"
            let storeProducts = try await Product.products(for: ids)

            // MERGE (replace DEĞİL) — loadProducts 3 AYRIK ID setinden çağrılıyor
            // (abonelik+starter / GOLD-USD topup / caravan item). Düz atama önceki
            // set'in Product'larını SİLİYORDU → o sekmede satın-alma "product not
            // found" ile başarısız. id'ye göre upsert + fiyata göre sırala.
            var merged = Dictionary(self.products.map { ($0.id, $0) }, uniquingKeysWith: { _, new in new })
            for p in storeProducts { merged[p.id] = p }
            self.products = merged.values.sorted(by: { $0.price < $1.price })

            // 🔴 SORDUK ↔ DÖNDÜ FARKI — sessiz eksiği KAYDA GEÇİR.
            // Bu satırlar olmadan `Product.products` eksik ürünü hiç bildirmez
            // ve "Loaded 3 products" logu 5 sorulduğunu söylemez. Fark burada
            // hesaplanır ki ekran, ölü bir ürüne işaret eden kartı çizmesin.
            let donen = Set(storeProducts.map(\.id))
            let tanimayan = Set(ids).subtracting(donen)
            if !tanimayan.isEmpty {
                unknownProductIDs.formUnion(tanimayan)
                iapLog.error(
                    "StoreKit \(tanimayan.count)/\(ids.count) ürünü TANIMADI: \(tanimayan.sorted().joined(separator: ", "))"
                )
            }
            // Sonradan gelen ürün kümeden ÇIKAR — ASC'de yeni yayına alınan bir
            // SKU kalıcı olarak "yok" damgası taşımamalı.
            if !unknownProductIDs.isDisjoint(with: donen) { unknownProductIDs.subtract(donen) }

            // 🔴 DENEME FİYATLA AYNI KAREDE DOĞAR. Bu satır olmadan okuma
            // katmanı yazılmış ama HİÇ ÇAĞRILMAMIŞ olurdu — var olan ama
            // kimsenin okumadığı bir alan, olmayan alanla aynı ekranı üretir.
            //
            // NİYE `isLoading = false`DAN ÖNCE: fiyat listesi yayınlanıp deneme
            // satırı bir kare SONRA gelseydi, paywall bir an "aylık $1.99" der,
            // sonra "7 gün ücretsiz, sonra $1.99"a dönerdi — para hakkında
            // yanlış bir cümlenin görünür hâli. Uygunluk sorgusu StoreKit'in
            // yerel işlem geçmişinden karşılanır; bedeli bu doğruluğa değer.
            await refreshIntroOffers(for: self.products)

            iapLog.info("Loaded \(storeProducts.count) products (merged total \(self.products.count))")

        } catch {
            // ⚠ `unknownProductIDs`e BURADA YAZILMAZ. Ağ düştüğünde Apple'ın o
            // ürünü tanıyıp tanımadığını BİLMİYORUZ; bilinmeyeni "yok" saymak
            // sağlam bir ürünü raydan siler. Yalnız kesin bilgi konuşur.
            iapLog.error("Failed to load products: \(error.localizedDescription)")
        }
        isLoading = false
    }

    //MARK: -2. Satın Alma
    /// Apple StoreKit ile ödeme alır. Transaction'ı finish ETMEZ — caller
    /// backend'i doğruladıktan sonra `finishTransaction(_:)` çağırmalıdır.
    /// Bu kural paranın alınıp ürünün teslim edilememesi riskini ortadan kaldırır.
    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        // MİSAFİR S7/B1 — KAPI TAM BURADA, StoreKit akışı BAŞLAMADAN: misafir
        // oturum parayla temas edemez; "önce hesabını bağla" çağırana tipli
        // hatayla söylenir. `nil` DEĞİL `throw` (nil = "iptal", sessizce
        // yutulur). Teslim/restore yolları (handleIncoming → notifyBackend)
        // bu kapıdan GEÇMEZ — parası alınmış ürün daima teslim edilir.
        if Auth.auth().currentUser?.isAnonymous == true {
            throw StoreError.accountLinkRequired
        }
        // 21.301 — ÖDEYEN HESABIN İMZALI KANITI. Apple aboneliği Apple
        // kimliğine bağlar; aynı kimlikle başka bir oyun hesabında abone
        // olunmuşsa sunucu yalnız bu jetonla ödemeyi yapan hesabı tanır ve
        // aboneliği ona devreder. Jetonsuz alım oradan geri döner (409).
        var secenekler: Set<Product.PurchaseOption> = []
        if let uid = Auth.auth().currentUser?.uid {
            secenekler.insert(.appAccountToken(HesapJetonu.uret(uid)))
        }
        let result = try await product.purchase(options: secenekler)

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            // 21.302 — BİLİNÇLİ eylem: Apple'ın imzalı belgesi saklanır; abonelik
            // aynı Apple kimliğiyle başka oyun hesabında kayıtlıysa sunucu bunu
            // devrin kanıtı olarak doğrular.
            sahiplikBelgeleri[transaction.id] = verification.jwsRepresentation
            iapLog.info("Purchase succeeded (unfinished), transaction ID: \(transaction.id)")
            // finish YOK — caller backend doğrulaması sonrası finishTransaction çağırır.
            return transaction

        case .userCancelled:
            // ═══ 🔴 İPTAL ARTIK ÖLÇÜLÜYOR (2026-08-22) ═══════════════════════
            // KUSUR NEYDİ: bu dal çıplak `return nil`di. Oyuncu Apple'ın ödeme
            // sayfasını AÇIP vazgeçtiğinde hiçbir olay doğmuyordu.
            // NASIL GÖRÜNÜYORDU: $0 gelirde "kimse butona basmadı" ile "herkes
            // Apple sayfasında vazgeçti" AYNI şekle sahipti — `purchase_start`
            // ile `purchase_success` arasındaki uçurumun sebebi okunamıyordu.
            // Fiyat direnci mi, ödeme sürtünmesi mi, ürün yüklenmiyor mu:
            // üçü de aynı sessizliği üretiyordu.
            //
            // NİYE BURADA (kaynakta), çağıranda değil: `purchase(_:)`in 7 çağrı
            // yeri var ve nil dönüşü YALNIZ 3'ü (PurchaseScreen) ölçüyordu.
            // LiveEventDetailView `else { return } // iptal` ile, Caravan /
            // CaravanTopups / FounderOffer ise `if let` ile SESSİZCE düşüyor —
            // İKİZ EKRAN KURALI: tek yüzeyde kapatılan kusur diğer 4'ünde
            // yaşardı. Kaynağa yazılınca yedi yüzey tek hamlede ölçüye girer.
            //
            // ⚠ DÖNÜŞ SÖZLEŞMESİ DEĞİŞMEDİ — `.pending`in `throw`u ÖRNEK
            // ALINMAZ. `nil` = "iptal" sözleşmesi 7 çağrı yerinin tamamının
            // dayandığı davranıştır; `throw`a çevirmek hepsini kırardı.
            AnalyticsManager.shared.trackPurchase(
                "purchase_cancel",
                productID: product.id,
                kind: Self.storeKitKind(product),
                // Fiyat/para birimi İPTALDE de yazılır: hangi fiyat noktasında
                // vazgeçildiği, fiyat direncinin TEK doğrudan ölçüsüdür.
                price: "\(product.price)",
                currency: product.priceFormatStyle.currencyCode
            )
            tamamlanmayanAlimAni = Date()
            return nil

        case .pending:
            // KALKAN §6-4 — .pending ≠ iptal: Ask-to-Buy/SCA onayı bekleyen
            // işlem sessizce yutuluyordu (çocuk hesabı "hiçbir şey olmadı"
            // sanıyordu). Haber tipli fırlatılır; teslim onay gelince
            // Transaction.updates'ten kendiliğinden akar.
            throw StoreError.purchasePending

        @unknown default:
            // 🔴 İPTAL DEĞİL, BİLİNMEYEN. Apple bu enum'a yeni bir sonuç
            // eklediğinde eski binary buraya düşer ve `nil` döner — yani
            // çağıran onu İPTAL sanar. Bu dal `purchase_cancel`den AYRI bir ad
            // taşır ki "vazgeçti" sayısı, aslında hiç anlamadığımız bir StoreKit
            // sonucuyla kirlenmesin (ölçüm ancak ayırdığı kadar ölçüdür).
            // Bu olayın prod'da GÖRÜLMESİ tek başına bir alarmdır: SDK sözleşmesi
            // altımızdan değişmiş demektir.
            iapLog.error("StoreKit BİLİNMEYEN purchase sonucu: \(String(describing: result))")
            AnalyticsManager.shared.trackPurchase(
                "purchase_unknown_result",
                productID: product.id,
                kind: Self.storeKitKind(product)
            )
            return nil
        }
    }

    /// StoreKit'in KENDİ ürün tipini olay etiketine çevirir.
    ///
    /// ⚠ NİYE `sk.` ÖNEKİ VAR: ekranlar `kind`i oyun sözlüğüyle yazıyor
    /// ("sub" · "pack" · "gold" · "event"). `IAPManager` o sözlüğü BİLMEZ —
    /// eline yalnız bir `Product` geçer. Oyun etiketini burada uydurmak
    /// (ör. abonelik olmayan bir ürüne "pack" demek) ölçüye sahte bir kesinlik
    /// katardı. Bunun yerine Apple'ın söylediği tip, kaynağını açık eden bir
    /// önekle yazılır: analizde iki sözlük kazara aynı kovaya düşmez.
    private static func storeKitKind(_ product: Product) -> String {
        switch product.type {
        case .consumable: return "sk.consumable"
        case .nonConsumable: return "sk.nonConsumable"
        case .nonRenewable: return "sk.nonRenewable"
        case .autoRenewable: return "sk.autoRenewable"
        // `ProductType` bir enum DEĞİL (RawRepresentable struct) — Apple yeni
        // tip eklerse burada patlamak yerine adlandırılmış bir kovaya düşer.
        default: return "sk.other"
        }
    }

    /// Backend doğrulaması başarılı olduktan sonra çağrılır — Apple'a "teslim edildi" der.
    func finishTransaction(_ transaction: StoreKit.Transaction) async {
        await transaction.finish()
        purchasedProductsID.insert(transaction.productID)
        iapLog.info("Transaction finished after backend confirm: \(transaction.id)")
    }

    // MARK: - 3. Transaction Doğrulama
    func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        // Apple'ın imzasını kontrol et (JWS)
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - 4. Transaction Listener (Dinleyici)
    // Auto-renewal, ask-to-buy onayı, offline-pending onayı → buradan gelir.
    // Backend başarısız olursa finish etmiyoruz; StoreKit tekrar dener.
    private func newTransactionListenerTask() -> Task<Void, Never> {
        Task.detached(priority: .background) {
            for await verification in StoreKit.Transaction.updates {
                await self.handleIncoming(verification)
            }
        }
    }

    /// Bitmemiş taramanın TETİĞİ — kayıt ve ölçü bunu taşır: "hangi anda
    /// teslim edildi" sorusu ancak böyle cevaplanır.
    enum BitmemisTetik: String {
        case acilis = "launch"
        case oneGelis = "foreground"
    }

    /// Bir bitmemiş taramanın sayımı — beş akıbet AYRI sayılır; "0 teslim"
    /// ile "hiç işlem yoktu" aynı şekle sahip olamaz (KARAR 19a).
    struct BitmemisOzet {
        var teslimEdilen = 0
        var zatenIslenmis = 0
        var dusen = 0
        var dogrulanamayan = 0
        var sahiplikCakismasi = 0
        var toplam: Int { teslimEdilen + zatenIslenmis + dusen + dogrulanamayan + sahiplikCakismasi }
        var teslimEdilemeyen: Int { dusen + dogrulanamayan + sahiplikCakismasi }
    }

    /// Kalıcı yerel teslim defteri — son 30 arka plan teslimi. Asıl kayıt
    /// sunucudaki `Purchase` satırıdır; bu defter oyuncunun cihazında "ne
    /// zaman, hangi tetikle geldi" sorusunun cevabıdır (KARAR 19c: kısa
    /// bildirim + kalıcı kayıt BİRLİKTE).
    /// ⚠ BİLEREK `Codable` DEĞİL: bu bir AĞ YANITI değil, yerel defter satırı.
    /// `Service/` altındaki Codable tipler sunucu sözleşmesi sayılır
    /// (`ios_sozlesme_guard`); mühür de muafiyet tabanı büyütür. Satır
    /// UserDefaults'a plist sözlüğü olarak yazılır — tel yok, sözleşme yok.
    struct TeslimKaydi {
        let transactionID: String
        let productID: String
        let at: Date
        let tetik: String

        var sozluk: [String: String] {
            ["tx": transactionID, "product": productID,
             "at": String(at.timeIntervalSince1970), "tetik": tetik]
        }

        init(transactionID: String, productID: String, at: Date, tetik: String) {
            self.transactionID = transactionID
            self.productID = productID
            self.at = at
            self.tetik = tetik
        }

        init?(sozluk: [String: String]) {
            guard let tx = sozluk["tx"], let product = sozluk["product"],
                  let atStr = sozluk["at"], let at = TimeInterval(atStr),
                  let tetik = sozluk["tetik"] else { return nil }
            self.init(transactionID: tx, productID: product,
                      at: Date(timeIntervalSince1970: at), tetik: tetik)
        }
    }
    static let teslimDefteriKey = "iap.teslimDefteri.v1"
    static let teslimDefteriTavan = 30

    static func teslimDefteri() -> [TeslimKaydi] {
        let ham = UserDefaults.standard.array(forKey: teslimDefteriKey) as? [[String: String]] ?? []
        return ham.compactMap(TeslimKaydi.init(sozluk:))
    }

    private static func teslimDefterineYaz(_ yeni: [TeslimKaydi]) {
        guard !yeni.isEmpty else { return }
        var liste = teslimDefteri() + yeni
        if liste.count > teslimDefteriTavan { liste = Array(liste.suffix(teslimDefteriTavan)) }
        UserDefaults.standard.set(liste.map(\.sozluk), forKey: teslimDefteriKey)
    }

    /// "Teslim hâlâ bekliyor" tostu süreç başına BİR kez: aynı işlem her öne
    /// gelişte yeniden düşerse oyuncu aynı cümleyi tekrar tekrar okumaz.
    /// Ölçü ise her seferinde gider (sayım susmaz).
    private var bekleyenTostuGosterildi = false

    /// Askıda kalan transaction'ları işler — açılışta ve öne gelişte.
    /// Purchase sonrası crash/network-fail senaryolarının doğal retry noktası.
    ///
    /// 🔴 SESSİZ DEĞİL (DERSLER KARAR 19c): teslim gerçekleştiyse oyuncuya kısa
    /// bildirim + yerel kalıcı kayıt + `/logs/error` ölçüsü; teslim DÜŞTÜYSE de
    /// ölçü gider ve oyuncu bir kez "hâlâ bekliyor" cümlesini görür.
    @discardableResult
    func processUnfinishedTransactions(tetik: BitmemisTetik) async -> BitmemisOzet {
        var ozet = BitmemisOzet()
        guard !bitmemisTaramaSuruyor else { return ozet }
        bitmemisTaramaSuruyor = true
        defer { bitmemisTaramaSuruyor = false }

        var teslimler: [TeslimKaydi] = []
        for await verification in StoreKit.Transaction.unfinished {
            switch await handleIncoming(verification) {
            case .delivered:
                ozet.teslimEdilen += 1
                if case .verified(let t) = verification {
                    teslimler.append(TeslimKaydi(
                        transactionID: String(t.id), productID: t.productID,
                        at: Date(), tetik: tetik.rawValue))
                }
            case .alreadyProcessed: ozet.zatenIslenmis += 1
            case .ownedByAnother: ozet.sahiplikCakismasi += 1
            case .failed: ozet.dusen += 1
            case .unverified: ozet.dogrulanamayan += 1
            }
        }
        bitmemisSonucunuBildir(ozet, teslimler: teslimler, tetik: tetik)
        return ozet
    }

    private func bitmemisSonucunuBildir(_ ozet: BitmemisOzet, teslimler: [TeslimKaydi], tetik: BitmemisTetik) {
        // 🔴 F6 (DENETİM IAP-RESTORE 2026-09-28): tarama ölçüsü `toplam == 0`
        // korumasından ÖNCE, her seferinde. Eskiden boş tarama hiçbir iz
        // bırakmıyordu; "açılışta yerel depo boştu" tahmin kalıyordu.
        // Tost ve defter aşağıdaki koruma ardında kalır (0'da oyuncuya söz yok).
        FunnelTelemetry.shared.emit(.unfinishedScan, props: [
            "trigger": tetik.rawValue,
            "n": String(ozet.toplam),
            "delivered": String(ozet.teslimEdilen),
            "already": String(ozet.zatenIslenmis),
            "failed": String(ozet.dusen),
            "unverified": String(ozet.dogrulanamayan),
            "owned_elsewhere": String(ozet.sahiplikCakismasi),
        ])
        iapLog.info("Unfinished scan (\(tetik.rawValue)): seen \(ozet.toplam) · delivered \(ozet.teslimEdilen) · already \(ozet.zatenIslenmis) · failed \(ozet.dusen) · unverified \(ozet.dogrulanamayan) · owned-elsewhere \(ozet.sahiplikCakismasi)")
        guard ozet.toplam > 0 else { return }
        if ozet.teslimEdilen > 0 {
            Self.teslimDefterineYaz(teslimler)
            NotificationCenter.default.post(
                name: .showInAppToast, object: nil,
                userInfo: [
                    "title": AppLocale.t("iap.delivery.doneTitle"),
                    "message": AppLocale.t("iap.delivery.doneBody", ozet.teslimEdilen),
                    "icon": "checkmark.seal.fill",
                ])
            FunnelTelemetry.shared.emit(.unfinishedDelivered, props: [
                "trigger": tetik.rawValue,
                "count": String(ozet.teslimEdilen),
            ])
        }
        if ozet.teslimEdilemeyen > 0 {
            FunnelTelemetry.shared.emit(.unfinishedNotDelivered, props: [
                "trigger": tetik.rawValue,
                "failed": String(ozet.dusen),
                "unverified": String(ozet.dogrulanamayan),
                "owned_elsewhere": String(ozet.sahiplikCakismasi),
            ])
            if !bekleyenTostuGosterildi {
                bekleyenTostuGosterildi = true
                NotificationCenter.default.post(
                    name: .showInAppToast, object: nil,
                    userInfo: [
                        "title": AppLocale.t("iap.delivery.pendingTitle"),
                        "message": AppLocale.t("iap.delivery.pendingBody", ozet.teslimEdilemeyen),
                        "icon": "clock.badge.exclamationmark",
                    ])
            }
        }
    }

    /// Restore'un GERÇEKTE ne olduğu — çağıran buna göre konuşur.
    ///
    /// Bu tip 2026-08-17'de doğdu çünkü `restorePurchases()` `Void` dönüyordu:
    /// `AppStore.sync()` düşse bile hata yalnız loglanıyor, çağıran koşulsuz
    /// "Restore tamamlandı · teslim bekleyenler yeniden işleme alındı" yazıyordu.
    /// Yani taramanın HİÇ yapılamadığı durumda bile başarı ilan ediliyordu — ve
    /// bu cümle, paranın alınıp teslimin düştüğü, oyuncunun doğruya en muhtaç
    /// olduğu anda çıkıyor.
    enum RestoreOutcome {
        /// n teslim backend'e yeniden dispatch edildi (gerçekten bir şey oldu).
        case restored(Int)
        /// Tarama BAŞARILI, geri yüklenecek bir şey yok. Bu bir hata değil.
        case nothingToRestore
        /// `AppStore.sync()` düştü — tarama yapılamadı. "Bir şey yok" DEMEK DEĞİL.
        case syncFailed
        /// En az bir işlem BAŞKA bir hesaba ait. Tek çözüm doğru hesaba girmek;
        /// tekrar denemek bunu asla çözmez, o yüzden ayrı hâl.
        case ownedByAnotherAccount
        /// 🔴 KARAR 19a (2026-09-27): en az bir işlem BULUNDU ama sunucu
        /// teslimi ONAYLAMADI (ağ / 5xx / 503) — işlem kuyrukta kaldı, StoreKit
        /// ve öne geliş taraması yeniden dener. "Bekleyen bir şey yoktu"
        /// DEĞİLDİR: bekleyen var, teslim edilemedi. Eskiden bu hâl sessizce
        /// `nothingToRestore`a düşüyordu (`.failed` dalı `break`ti).
        case deliveryFailed(delivered: Int, failed: Int)
        /// En az bir işlem Apple imza doğrulamasından GEÇMEDİ. Tekrar denemek
        /// çözmez, ağ sorunu da değildir. Hiçbir şey teslim ve finish
        /// edilmedi — ama oyuncu bunu "yok" diye duymaz.
        case unverified(delivered: Int, unverified: Int)

        /// `/logs/error` özetindeki kısa ad (kapalı sözlük; serbest metin değil).
        var olcuAdi: String {
            switch self {
            case .restored:              return "restored"
            case .nothingToRestore:      return "nothing"
            case .syncFailed:            return "sync_failed"
            case .ownedByAnotherAccount: return "owned_elsewhere"
            case .deliveryFailed:        return "delivery_failed"
            case .unverified:            return "unverified"
            }
        }

        /// Copy TEK KAYNAKTA. Üç çağrı yeri var (PurchaseScreen ×2,
        /// LiveEventDetailView); metni her birine ayrı yazmak, dördüncüsü
        /// eklendiğinde sürüklenmenin garantisidir.
        var alertTitle: String {
            switch self {
            case .restored, .nothingToRestore: return AppLocale.t("purchase.restore.doneTitle")
            case .syncFailed:                  return AppLocale.t("purchase.restore.fault.syncTitle")
            case .ownedByAnotherAccount:       return AppLocale.t("purchase.restore.fault.ownedTitle")
            case .deliveryFailed:              return AppLocale.t("purchase.restore.fault.deliveryTitle")
            case .unverified:                  return AppLocale.t("purchase.restore.fault.unverifiedTitle")
            }
        }

        var alertBody: String {
            switch self {
            case .restored:              return AppLocale.t("purchase.restore.doneBody")
            case .nothingToRestore:      return AppLocale.t("purchase.restore.nothingBody")
            case .syncFailed:            return AppLocale.t("purchase.restore.fault.syncBody")
            case .ownedByAnotherAccount: return AppLocale.t("purchase.restore.fault.ownedBody")
            case .deliveryFailed(let teslim, let dusen):
                return AppLocale.t("purchase.restore.fault.deliveryBody", teslim, dusen)
            case .unverified(let teslim, let dogrulanamayan):
                return AppLocale.t("purchase.restore.fault.unverifiedBody", teslim, dogrulanamayan)
            }
        }

        /// Alert sözleşmesi: yeniden denemenin GERÇEKTEN çözebildiği iki hâl
        /// retry taşır — tarama yapılamadı (bağlantı) ve sunucu teslimi
        /// onaylamadı (geçici). Öteki dört hâlde tekrar denemek hiçbir şeyi
        /// değiştirmez — düğme boş vaat olurdu.
        var offersRetry: Bool {
            switch self {
            case .syncFailed, .deliveryFailed: return true
            default: return false
            }
        }
    }

    /// Restore Purchases — oyuncunun kastettiği şey: *"ödediğim şeyi bana ver."*
    ///
    /// 🔴 EKSİK OLAN YARI (2026-08-17): burası yalnız `currentEntitlements`
    /// tarıyordu. Ama tüketilebilir satın almalar (Gold, starter/event pack)
    /// entitlement'ta **GÖRÜNMEZ** — para alınıp teslim düşen işlem
    /// `Transaction.unfinished`'da yaşar ve onu `processUnfinishedTransactions()`
    /// kurtarır. Yani "ödemen alındı, teslimat kuyrukta" alert'indeki Restore
    /// düğmesi, tam olarak tarif ettiği arızayı çalıştırmıyordu.
    /// Restore artık İKİSİNİ birden tarar; sıra bilinçli: önce PARA
    /// (bitmemiş teslim), sonra hak (abonelik/non-consumable).
    @discardableResult
    func restorePurchases() async -> RestoreOutcome {
        var syncOK = true
        // 🔴 F5 (DENETİM IAP-RESTORE 2026-09-28): hata yalnız cihaz loguna
        // gidiyordu; TF 2008'de `sync_failed` 5/5 düştü ve SEBEBİ (ağ mı,
        // hesap mı, iptal mi) ölçülemedi. Hata nesnesi saklanır, telemetriye
        // KAPALI sözlükten sınıfı + kodu + alanı gider (`RestoreOlcu`);
        // metin yine yalnız cihaz logunda.
        var syncHatasi: Error?
        do {
            try await AppStore.sync()
        } catch {
            syncOK = false
            syncHatasi = error
            iapLog.error("AppStore.sync failed: \(error.localizedDescription)")
        }

        var teslimEdilen = 0
        var sahiplikCakismasi = false
        var dusen = 0
        var dogrulanamayan = 0
        // F5: iki akışın KAÇ işlem gösterdiği — "taranan 0" bir daha eleme ile
        // çıkarılmaz, ölçülür (çift sayım `gorulen`den bağımsız; akışın ham
        // sayısı). Abonelik alınmış cihazda `n_entitlements = 0` ise yerel
        // StoreKit deposu boştur (H1); sync hatasıyla birlikte H2'yi ayırır.
        var akisSayisi: [Int] = []
        // Aynı işlem her iki taramada da çıkabilir (backend'e dispatch'i düşmüş
        // bir non-consumable). Çift dispatch ve çift SAYIM engellenir.
        var gorulen = Set<UInt64>()

        func tara(_ akis: StoreKit.Transaction.Transactions) async {
            var gorulenBuAkista = 0
            defer { akisSayisi.append(gorulenBuAkista) }
            for await verification in akis {
                gorulenBuAkista += 1
                if case .verified(let t) = verification {
                    if gorulen.contains(t.id) { continue }
                    gorulen.insert(t.id)
                    // 21.302 — geri yükleme BİLİNÇLİ bir eylemdir: Apple
                    // kimliğindeki abonelik bu hesaba devredilebilsin diye
                    // imzalı belge sunucuya gider. (Arka plan dinleyicisi
                    // belge GÖNDERMEZ — hesaplar arası gidip gelme olmasın.)
                    sahiplikBelgeleri[t.id] = verification.jwsRepresentation
                } else if case .unverified(let t, _) = verification {
                    if gorulen.contains(t.id) { continue }
                    gorulen.insert(t.id)
                }
                switch await handleIncoming(verification) {
                case .delivered: teslimEdilen += 1
                case .ownedByAnother: sahiplikCakismasi = true
                case .alreadyProcessed: break
                // 🔴 AKIBETLER AYRI SAYILIR (DERSLER KARAR 19a, 2026-09-27).
                // Eskiden bu iki dal `break`ti: sunucu 500 dönüp işlem kuyrukta
                // kalsa ya da imza doğrulanamasa sayaç 0'da kalıyor ve oyuncu
                // "Bekleyen bir şey yoktu" okuyordu — bozuk hâl başarı gibi.
                case .failed: dusen += 1
                case .unverified: dogrulanamayan += 1
                }
            }
        }

        await tara(StoreKit.Transaction.unfinished)
        await tara(StoreKit.Transaction.currentEntitlements)

        // Sıra = oyuncunun eylem sırası. Sahiplik çakışması her şeyi yener
        // (tekrar denemek çözmez, hesap değiştirmek çözer). Sonra BOZUK hâller:
        // doğrulanamayan (retry çözmez) ve teslimi düşen (retry çözer) — ikisi
        // de "geldi" cümlesini yener, çünkü kısmî teslim başarı değildir; sayı
        // gövdede söylenir. Sonra gerçekten bir şey geldiyse o söylenir — sync
        // düşmüş olsa bile. Hiçbiri yoksa sync durumu ayırt eder:
        // "tarayamadım" ile "taradım, yok" AYNI CÜMLE OLAMAZ.
        let sonuc: RestoreOutcome
        if sahiplikCakismasi {
            sonuc = .ownedByAnotherAccount
        } else if dogrulanamayan > 0 {
            sonuc = .unverified(delivered: teslimEdilen, unverified: dogrulanamayan)
        } else if dusen > 0 {
            sonuc = .deliveryFailed(delivered: teslimEdilen, failed: dusen)
        } else if teslimEdilen > 0 {
            sonuc = .restored(teslimEdilen)
        } else {
            sonuc = syncOK ? .nothingToRestore : .syncFailed
        }
        // Özet `/logs/error`a (KARAR 19a): akıbetler AYRI alanlarda gider; bir
        // "restore çalıştı" satırı değil, "ne oldu"nun sayımı. Misafirde de
        // gider (FunnelTelemetry token istemez).
        FunnelTelemetry.shared.emit(.restoreOutcome, props: [
            "outcome": sonuc.olcuAdi,
            "delivered": String(teslimEdilen),
            "failed": String(dusen),
            "unverified": String(dogrulanamayan),
            "owned_elsewhere": sahiplikCakismasi ? "1" : "0",
            "sync_ok": syncOK ? "1" : "0",
            // F5: sync hatasının sınıfı/kodu/alanı (kapalı sözlük, metin yok)
            // ve iki akışın ham sayısı. `sync_ok=0 · sync_err=network` ile
            // `sync_ok=0 · sync_err=system · sync_code=509` artık ayrı okunur.
            "sync_err": RestoreOlcu.syncHatasi(syncHatasi),
            "sync_code": RestoreOlcu.syncKodu(syncHatasi),
            "sync_dom": RestoreOlcu.syncAlani(syncHatasi),
            "n_unfinished": String(akisSayisi.count > 0 ? akisSayisi[0] : 0),
            "n_entitlements": String(akisSayisi.count > 1 ? akisSayisi[1] : 0),
        ])
        return sonuc
    }

    /// 21.302 — oyuncunun BİLİNÇLİ eylemiyle (satın al · geri yükle) gelen
    /// işlemlerin Apple imzalı belgeleri. Abonelik aynı Apple kimliğiyle başka
    /// bir oyun hesabında kayıtlıysa sunucu devri YALNIZ bu belgeyle yapar.
    /// Önceki çözüm oyuncuya "Ayarlar'dan iptal et" diyordu — çözüm değildi.
    private var sahiplikBelgeleri: [UInt64: String] = [:]

    func sahiplikBelgesi(_ transactionID: UInt64) -> String? {
        sahiplikBelgeleri[transactionID]
    }

    /// Tek işlemin akıbeti — `restorePurchases()` bunları toplayıp oyuncuya
    /// ne söyleyeceğine karar verir. (Dinleyici yolları sonucu kullanmaz.)
    enum IncomingOutcome {
        case delivered          // backend kabul etti + finish edildi
        case alreadyProcessed   // 409 idempotent — zaten teslim edilmişti
        case ownedByAnother     // 409 sahiplik — BİLEREK finish EDİLMEDİ
        case failed             // transient — unfinished bırakıldı, StoreKit retry eder
        case unverified
    }

    /// Tek bir verification'ı işler: doğrula → backend'e gönder → finish.
    /// Backend fail → finish ETMEZ, Apple otomatik retry yapar.
    @discardableResult
    private func handleIncoming(_ verification: VerificationResult<StoreKit.Transaction>) async -> IncomingOutcome {
        let transaction: StoreKit.Transaction
        do {
            transaction = try checkVerified(verification)
        } catch {
            iapLog.error("Unverified transaction — ignored")
            return .unverified
        }
        do {
            try await notifyBackend(transaction)
            await transaction.finish()
            purchasedProductsID.insert(transaction.productID)
            iapLog.info("Transaction processed + finished: \(transaction.id) productID: \(transaction.productID)")
            return .delivered
        } catch {
            // 409 = backend'de bu transaction ZATEN işlenmiş (abonelik zaten var /
            // TRANSACTION_ALREADY_CLAIMED). Consumable /purchases idempotent-200 döner
            // (buraya düşmez); abonelik endpoint'i existing'de 409 fırlatır + renewal
            // grant'ı webhook'la yapılır → retry ÇÖZMEZ. Finish et; yoksa StoreKit her
            // açılışta yeniden teslim eder (sonsuz loop + log spam). Yalnız 409'da —
            // transient hata (network/500) unfinished kalır, StoreKit doğru retry yapar.
            if let apiError = error as? APIError, case .server(let status, _) = apiError, status == 409 {
                // Denetim fix (CRITICAL, build 207) — 409 iki farklı şeydi:
                // "zaten işlendi" (finish doğru) vs "abonelik BAŞKA hesapta"
                // (SUBSCRIPTION_OWNED_BY_OTHER_ACCOUNT — finish YANLIŞ: kullanıcı
                // doğru hesaba girince Apple yeniden teslim etmeli). Backend artık
                // upgrade/replay'i 200 idempotent dönüyor; kalan 409'lar finish
                // edilir, YALNIZ owned-by-other unfinished bırakılır.
                //
                // DİZE → KOD (2026-08-10): burada `msg.contains("another account")`
                // aranıyordu. Backend aynı durumu ÜÇ ayrı cümleyle yazıyor
                // ("different account" / "another account" / "a different account")
                // ve üçü de sahiplik çakışması. İki tanesi bu eşleşmeyi kaçırıp
                // else dalına düşüyor, transaction FINISH ediliyordu → işlemin
                // gerçek sahibi doğru hesaba girse bile Apple bir daha teslim
                // etmiyor, hak kalıcı olarak kayboluyordu. Artık makine-okunur
                // koda bakılıyor (PurchaseOwnershipConflict).
                if PurchaseOwnershipConflict.matches(apiError) {
                    iapLog.error("Purchase owned by another account (409) → left unfinished: \(transaction.id)")
                    return .ownedByAnother
                } else {
                    await transaction.finish()
                    purchasedProductsID.insert(transaction.productID)
                    iapLog.info("Transaction already processed (409) → finished to stop redelivery: \(transaction.id)")
                    return .alreadyProcessed
                }
            } else {
                iapLog.error("Transaction dispatch failed: \(error.localizedDescription) — left unfinished for retry")
                return .failed
            }
        }
    }

    // MARK: - Grant Route (recovery/pending yolu = direct ile AYNI kanonik istek)
    //
    // notifyBackend consumable (ITEM/TOPUP) için Apple productID → (backend UUID,
    // type) haritasına ihtiyaç duyar: recovery yolu (Transaction.updates /
    // .unfinished / currentEntitlements) TESTED direct yolun AYNI isteğini
    // göndersin. Aksi halde Apple ID yanlış identifier + TOPUP branch eksik →
    // grant fail → "kullanıcı ödedi, ürün almadı" + sonsuz retry. VM'ler
    // satın-alma başlatılırken rememberRoute çağırır. (Sub/pack prefix'le netleşir
    // + backend appleProductId çözer → route gerekmez.)
    struct GrantRoute: Codable { let type: String; let backendId: String }
    private static let grantRoutesKey = "iap.grantRoutes.v1"

    static func rememberRoute(appleProductId: String, type: String, backendId: String) {
        var map = grantRoutes()
        map[appleProductId] = GrantRoute(type: type, backendId: backendId)
        if let data = try? JSONEncoder().encode(map) {
            UserDefaults.standard.set(data, forKey: grantRoutesKey)
        }
    }

    static func grantRoutes() -> [String: GrantRoute] {
        guard let data = UserDefaults.standard.data(forKey: grantRoutesKey),
              let map = try? JSONDecoder().decode([String: GrantRoute].self, from: data)
        else { return [:] }
        return map
    }

    /// ProductID prefix'i + persist edilen route ile doğru backend endpoint'ine
    /// yönlendirir. Backend (provider, transactionId) üzerinden idempotent — aynı
    /// transaction birden fazla kez POST edilirse ENTITY_ALREADY_EXISTS, sorun yok.
    /// AKIŞ AVI (2026-08-09) — kuyruktan dönen YABANCI işlemi kendi kimliğiyle
    /// teslim eder (verify + finish). 2026-08-06 zehirli-kuyruk sınıfının
    /// Gold-topup/Caravan yollarındaki ikizini kapatmak için: purchase()
    /// dokunulan ürünün işlemini DEĞİL kuyruktakini döndürdüyse, verify
    /// dokunulan kimlikle değil işlemin kendi kimliğiyle yapılmalı.
    func deliverForeignTransaction(_ transaction: StoreKit.Transaction) async throws {
        try await notifyBackend(transaction)
        await transaction.finish()
    }

    private func notifyBackend(_ transaction: StoreKit.Transaction) async throws {
        let productID = transaction.productID
        let transactionId = String(transaction.id)

        if productID.hasPrefix("com.cryptohighway.sub.") {
            try await PurchaseService.shared.purchaseSubscriptionAsync(
                storeProductId: productID,
                transactionId: transactionId
            )
        } else if productID.hasPrefix("com.cryptohighway.pack.") {
            // FAZ-1 — çok-içerikli paketler; backend appleProductId ile çözer.
            try await PurchaseService.shared.purchasePackAsync(
                packProductId: productID,
                transactionId: transactionId
            )
        } else if let route = Self.grantRoutes()[productID] {
            // Consumable (ITEM/TOPUP) — direct ile AYNI istek: backend UUID + type.
            switch route.type {
            case "TOPUP":
                try await PurchaseService.shared.purchaseTopupAsync(
                    topupId: route.backendId,
                    transactionId: transactionId
                )
            default: // "ITEM"
                try await PurchaseService.shared.purchaseItemAsync(
                    caravanItemId: route.backendId,
                    transactionId: transactionId
                )
            }
        } else {
            // Route bilinmiyor (route persist edilmeden önceki eski tx / edge) —
            // eski davranış korunur (en azından eskisi kadar; regresyon yok).
            try await PurchaseService.shared.purchaseItemAsync(
                caravanItemId: productID,
                transactionId: transactionId
            )
        }
    }
}

// Basit hata yönetimi için
/// MİSAFİR DUVARI KÖPRÜSÜ — TEK YER.
///
/// 🔴 NEDEN VAR (2026-08-22): misafir Satın Al'a bastığında `IAPManager`
/// StoreKit akışı BAŞLAMADAN `accountLinkRequired` fırlatıyor. Yedi para
/// noktasının her biri bu hatayı KENDİ yoluyla gösteriyordu:
///     PurchaseScreen ×3 → purchaseFaultAlert
///     CaravanTopupsViewModel / CaravanViewModel → errorMessage
///     FounderOfferViewModel → errorMessage
/// ve hiçbiri `.presentAccountLink` POST ETMİYORDU. Köprü kuruluydu
/// (`MainTabView` → `AccountLinkBridge` → `LinkAccountSheet`) ama yalnız
/// BEDAVA ödül yollarından (DailyReturn · QuestHome) çağrılıyordu.
///
/// Sonuç ölçüldü: misafir→kalıcı dönüşüm **0/14**, ve misafir ÖDEYEMEZ.
///
/// ⚠ DAĞITIK DÜZELTME YAPILMADI: yedi yere yedi ayrı yama, sekizincisi
/// eklendiğinde yine unutulurdu (ikiz ekran kuralı). Kapı TEK yerde:
/// çağıran yalnız "bu hata duvar mı" diye sorar.
///
/// Dönüş `true` ise duvar açılmıştır — çağıran hata METNİ göstermez;
/// oyuncunun önünde artık bir mesaj değil bir YOL vardır.
/// `source` — duvarı açan RAYIN adı; olayın `source` propuna gider
/// (PK-surec-09). Kusur şuydu: bu kapı `object: nil` post ediyordu, yani
/// Caravan · Founder · Topup raylarının ÜÇÜ DE tek bir isimsiz sayıya
/// düşüyordu ve "hangi ray tıkandı" sorusu sorulamıyordu.
///
/// Varsayılan DEĞER taşır (`iap_manager`): üç çağıran bu turda BAŞKA
/// ellerde (çakışma kuralı) ve imza değişikliği onları kırmamalı. Ray
/// kendi adını söylemeye hazır olduğunda tek argüman geçer — kapı zaten
/// bekliyor. Etiketsiz kalan çağrı da ölçüyü SUSTURMAZ, yalnız daha kaba
/// bir isim taşır.
@discardableResult
func misafirDuvariniAc(_ error: Error, source: String = "iap_manager") -> Bool {
    guard let se = error as? StoreError, se == .accountLinkRequired else { return false }
    NotificationCenter.default.post(name: .presentAccountLink, object: source)
    return true
}

enum StoreError: Error, LocalizedError {
    case failedVerification
    /// MİSAFİR S5/B1 — satın alma kapısı İSTEMCİDE durur: misafir oturumda
    /// `purchase(_:)` StoreKit akışını BAŞLATMADAN bu hatayı fırlatır (S7'de
    /// bağlanır; S5'te henüz hiç fırlatılmıyor). `nil` dönmek YASAK: nil
    /// "kullanıcı iptal etti" demek ve çağıranlar onu sessizce yutuyor —
    /// oyuncu Satın Al'a basar, hiçbir şey olmaz. Teslim/restore yolları
    /// (handleIncoming → notifyBackend) ASLA gate'lenmez: parası alınmış
    /// ürün kimin adına geldiyse ona teslim edilir.
    case accountLinkRequired
    /// KALKAN §6-4 — Ask-to-Buy/SCA onayı bekliyor: iptal DEĞİL, haber.
    case purchasePending

    // Altı çağıranın beşi hatayı localizedDescription ile ekrana basıyor —
    // conformance sayesinde kapı mesajı her yüzeyde bedavaya görünür (R4).
    var errorDescription: String? {
        switch self {
        case .failedVerification:
            return AppLocale.t("store.error.failedVerification")
        case .accountLinkRequired:
            return AppLocale.t("store.error.accountLinkRequired")
        case .purchasePending:
            return AppLocale.t("store.error.purchasePending")
        }
    }
}
