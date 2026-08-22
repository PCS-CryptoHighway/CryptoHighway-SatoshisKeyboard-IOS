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

    private var updates: Task<Void, Never>? = nil

    private init() {
        updates = newTransactionListenerTask()

        // App açılışında askıda kalan transaction'ları temizle — purchase sonrası
        // crash ya da network fail olduğunda burası retry başlatır.
        Task {
            await processUnfinishedTransactions()
        }
    }

    deinit {
        updates?.cancel()
    }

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
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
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

    /// App başlangıcında askıda kalan transaction'ları işler.
    /// Purchase sonrası crash/network-fail senaryolarının doğal retry noktası.
    func processUnfinishedTransactions() async {
        for await verification in StoreKit.Transaction.unfinished {
            await handleIncoming(verification)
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

        /// Copy TEK KAYNAKTA. Üç çağrı yeri var (PurchaseScreen ×2,
        /// LiveEventDetailView); metni her birine ayrı yazmak, dördüncüsü
        /// eklendiğinde sürüklenmenin garantisidir.
        var alertTitle: String {
            switch self {
            case .restored, .nothingToRestore: return AppLocale.t("purchase.restore.doneTitle")
            case .syncFailed:                  return AppLocale.t("purchase.restore.fault.syncTitle")
            case .ownedByAnotherAccount:       return AppLocale.t("purchase.restore.fault.ownedTitle")
            }
        }

        var alertBody: String {
            switch self {
            case .restored:              return AppLocale.t("purchase.restore.doneBody")
            case .nothingToRestore:      return AppLocale.t("purchase.restore.nothingBody")
            case .syncFailed:            return AppLocale.t("purchase.restore.fault.syncBody")
            case .ownedByAnotherAccount: return AppLocale.t("purchase.restore.fault.ownedBody")
            }
        }

        /// Alert sözleşmesi: taranamayan hâlin ilerleten aksiyonu YENİDEN
        /// DENEMEKTİR (bağlantı düzelince gerçekten çözer). Diğer üç hâlde
        /// tekrar denemek hiçbir şeyi değiştirmez — düğme boş vaat olurdu.
        var offersRetry: Bool {
            if case .syncFailed = self { return true }
            return false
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
        do {
            try await AppStore.sync()
        } catch {
            syncOK = false
            iapLog.error("AppStore.sync failed: \(error.localizedDescription)")
        }

        var teslimEdilen = 0
        var sahiplikCakismasi = false
        // Aynı işlem her iki taramada da çıkabilir (backend'e dispatch'i düşmüş
        // bir non-consumable). Çift dispatch ve çift SAYIM engellenir.
        var gorulen = Set<UInt64>()

        func tara(_ akis: StoreKit.Transaction.Transactions) async {
            for await verification in akis {
                if case .verified(let t) = verification {
                    if gorulen.contains(t.id) { continue }
                    gorulen.insert(t.id)
                }
                switch await handleIncoming(verification) {
                case .delivered: teslimEdilen += 1
                case .ownedByAnother: sahiplikCakismasi = true
                case .alreadyProcessed, .failed, .unverified: break
                }
            }
        }

        await tara(StoreKit.Transaction.unfinished)
        await tara(StoreKit.Transaction.currentEntitlements)

        // Sıra = oyuncunun eylem sırası. Sahiplik çakışması her şeyi yener
        // (tekrar denemek çözmez, hesap değiştirmek çözer). Sonra gerçekten
        // bir şey geldiyse o söylenir — sync düşmüş olsa bile, çünkü sorusunun
        // cevabı "evet, geldi". Hiçbiri yoksa sync durumu ayırt eder:
        // "tarayamadım" ile "taradım, yok" AYNI CÜMLE OLAMAZ.
        if sahiplikCakismasi { return .ownedByAnotherAccount }
        if teslimEdilen > 0 { return .restored(teslimEdilen) }
        return syncOK ? .nothingToRestore : .syncFailed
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
