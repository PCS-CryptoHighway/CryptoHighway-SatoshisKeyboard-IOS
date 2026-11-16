//
//  FounderOfferViewModel.swift
//  CryptoHighway
//
//  FAZ-1 — Genesis Founder teklifi istemci durumu.
//  Görünürlük TAMAMEN server kararı (dark-launch: flag kapalıyken
//  available:false gelir, kart hiç render olmaz). StoreKit ürünü kendi
//  içinde yüklenir — IAPManager.products paylaşımlı listesini KLOBBER ETMEZ
//  (PurchaseScreen/Topups kendi setlerini yönetiyor).
//  Satın alma atomik kuralı: finish YALNIZ backend doğrulaması sonrası
//  (CaravanTopupsViewModel ile aynı disiplin).
//

import Combine
import Foundation
import StoreKit

@MainActor
final class FounderOfferViewModel: ObservableObject {
    /// Paylaşımlı instance — CaravanSection rail'i ve RealizePopHost
    /// ilk-kâr dürtmesi aynı teklif durumunu okur (çift fetch yok).
    static let shared = FounderOfferViewModel()

    @Published private(set) var offer: FounderOfferData?
    @Published private(set) var storeProduct: Product?
    @Published var isPurchasing = false
    @Published var errorMessage: String?

    /// StoreKit'te ürün bulunamayan deneme sayısı. İlk kaçırma geçici olabilir
    /// (ağ, ilk yükleme); ikincisi kalıcı bir yapılandırma hatasıdır ve öyle
    /// söylenmelidir. Başarılı bir yüklemede sıfırlanır.
    private var storeMissCount = 0
    // NOT: Eski "justPurchased" makbuz makinesi (2.2s PurchaseSuccessBadge +
    // acknowledge timer'ları) KALDIRILDI — Founder satın alması artık global
    // rank-3 TAÇ TÖRENİ (PurchaseAscension) ile kutlanır. buy() success'i peak
    // card'ı dismiss edip coronation post eder; yerel success dalları silindi.

    /// Server saati − cihaz saati (fetch anında) — countdown server-authoritative,
    /// cihaz saati kaydırılarak hile yapılamaz.
    private var serverOffset: TimeInterval = 0
    private(set) var windowEnd: Date?

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    /// Denetim fix (MEDIUM) — kesirli-saniyeSİZ ISO fallback'i. Backend
    /// `2026-07-26T21:00:00Z` gönderdiğinde tek-formatlı parse nil dönüyordu →
    /// windowEnd nil → geri sayım hiç görünmüyordu (teklif penceresi sessizce
    /// kayboluyordu). İki formatı sırayla dene.
    private static let isoPlain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// Her iki ISO biçimini kabul eden tek giriş noktası.
    private static func parseISO(_ s: String) -> Date? {
        iso.date(from: s) ?? isoPlain.date(from: s)
    }

    /// Ekran görünümlerinde çağrılır — 60sn içinde tekrar sormaz.
    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<FounderOfferResponse, Error> in
                StoreOffersService.shared.getFounderOffer(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — teklif kritik yol değil; kart görünmez kalır.
            } receiveValue: { [weak self] response in
                self?.apply(response.data)
            }
            .store(in: &cancellables)
    }

    private func apply(_ data: FounderOfferData) {
        offer = data
        if let serverNow = Self.parseISO(data.serverNow) {
            serverOffset = serverNow.timeIntervalSinceNow
        }
        windowEnd = data.windowEndsAt.flatMap { Self.parseISO($0) }
        guard data.available, let pack = data.pack else { return }
        AnalyticsManager.shared.track("founder_offer_view", props: ["pack": pack.key])
        Task { await loadProduct(id: pack.appleProductId) }
    }

    private func loadProduct(id: String) async {
        guard storeProduct?.id != id else { return }
        storeProduct = (try? await Product.products(for: [id]))?.first
    }

    /// Kalan süre (sn) — server penceresine göre; kapandıysa <= 0.
    func remainingSeconds(now: Date = Date()) -> TimeInterval? {
        guard let windowEnd else { return nil }
        return windowEnd.timeIntervalSince(now.addingTimeInterval(serverOffset))
    }

    /// StoreKit yerelleştirilmiş fiyat. SUBMISSION DENETİMİ (2026-08-09):
    /// backend USD fallback'i yanlış storefront'ta yanlış fiyat basıyordu
    /// (gördüğün ≠ ödediğin) — StoreKit yüklenene dek placeholder (IAP
    /// denetimi build 179 fiyat-placeholder deseni).
    var displayPrice: String {
        if let product = storeProduct { return product.displayPrice }
        return "—"
    }

    // MARK: - Paylaşılan sunum helper'ları (Caravan rail + Peak Card)

    /// "5,000 Gold + Fire Master + 5× Boost Scroll" içerik satırı.
    static func contentsLine(_ pack: FounderPackDTO) -> String {
        var parts: [String] = []
        if pack.gold > 0 {
            // X340: ayraç uygulama dilinden; yerelsiz biçimleyici cihaz yerelini izliyordu.
            let goldText = formattedQuantity(pack.gold, dil: AppLocale.paraDili)
            parts.append("\(goldText) Gold")
        }
        for item in pack.items {
            // KARAR 105 (Blok 296): ad sunucudan (`name ?? itemCode`); koddan
            // `split("_").capitalized` ile ad üretilmez.
            let ad = item.esyaAdi
            parts.append(item.quantity > 1 ? "\(item.quantity)x \(ad)" : ad)
        }
        return parts.joined(separator: " + ")
    }

    /// Kalan pencere — kadansın çözünürlüğünde (X341, `TimeWindow.sayac`): son 5
    /// dakikada 00:04:59 (saniyelik tik), öncesinde dakika çözünürlüklü `.ledger`.
    static func countdownText(_ remaining: TimeInterval) -> String {
        TimeWindow.sayac(Int(remaining))
    }

    /// `countdownText`in VoiceOver karşılığı (X347): aynı saniye, kısaltmasız («23 saat 59 dakika»).
    static func countdownSesli(_ remaining: TimeInterval) -> String {
        TimeWindow.sesli(Int(remaining))
    }

    /// Apple purchase → backend PACK doğrulaması → finish → cüzdan tazele.
    func buy(onSuccess: (() -> Void)? = nil) {
        guard let pack = offer?.pack, !isPurchasing else { return }
        guard let product = storeProduct, product.id == pack.appleProductId else {
            // KALICI HATAYI GEÇİCİ GİBİ GÖSTERME (denetim bulgusu 2026-08-06).
            //
            // Buradaki tek mesaj "birazdan tekrar dene" idi. Ama ürün App Store
            // Connect'te KAYITLI DEĞİLSE `Product.products(for:)` hep boş döner
            // ve "birazdan" ASLA gelmez: kullanıcı fiyatı görür (displayPrice
            // backend'den geliyor), butona basar, sonsuza kadar aynı cümleyi
            // okur. Üstelik telemetri olmadığı için BİZ BUNU HİÇ GÖRMEYİZ.
            //
            // Üretimde bugün gerçekten bu risk var: `starter_099` ve sezon
            // premium paketi AKTİF ama karşılıkları ürün tablosunda YOK.
            //
            // Artık ikinci denemeden sonra dil değişiyor ve olay raporlanıyor.
            storeMissCount += 1
            if storeMissCount >= 2 {
                errorMessage = AppLocale.t("offer.fault.productUnavailable")
                AuthTelemetry.shared.report(
                    .createUser,
                    code: "iap.product_missing",
                    extra: ["pack": AuthTelemetry.acceptToken(pack.key) ?? "unknown"]
                )
            } else {
                errorMessage = AppLocale.t("offer.fault.storeNotReady")
                Task { await loadProduct(id: pack.appleProductId) }
            }
            return
        }
        storeMissCount = 0
        isPurchasing = true
        errorMessage = nil
        // ⚠ AÇIK HALKA (PK-teknik-17, 2026-08-22). Bu satır KANONİK `purchase_start`
        // ANIdır — yeniden-giriş kilidi geçildi, ürün doğrulandı, StoreKit çağrısı
        // henüz yapılmadı — ama `purchase_start` ADIYLA yazılmıyor. Aşağıdaki başarı
        // olayı artık `purchase_success` bastığı için `AnalyticsManager`in sözleşmesi
        // ("`purchase_success` basan HER RAY `purchase_start` da basar") bu rayı da
        // bağlıyor. KAPATILAMADI çünkü `trackPurchaseStart` bir `PaywallSurface`
        // ister ve bu rayın yüzeyi enum'da YOK (teklif üç yerde çizilir: Caravan
        // rail · FounderPeakCardHost · PurchaseScreen) — uyduracak tek dürüst case
        // yok, yeni case ise `AnalyticsManager.swift`e yazmayı gerektirir ve o dosya
        // bu turun sınırının dışında. Ölçüm KAYBOLMADI: bu ad hâlâ aynı anı sayıyor;
        // eksik olan tek şey `start`ın ortak adıdır. `PaywallSurface.founderRail`
        // eklendiğinde burası `trackPurchaseStart`a çevrilir.
        AnalyticsManager.shared.track("founder_offer_purchase_tap", props: ["pack": pack.key])

        Task {
            do {
                if let transaction = try await IAPManager.shared.purchase(product) {
                    // GERÇEĞİ APPLE SÖYLER (abonelikteki aynı canlı bug).
                    // `product.id` ekranda seçilen üründür; kuyrukta
                    // bitirilmemiş eski bir işlem varsa `purchase()` ONU
                    // döndürür ve etiket yanlış olur → sunucu bütünlük
                    // kontrolü reddeder, işlem asla bitirilemez, kilit
                    // kendini besler.
                    let outcome = try await PurchaseService.shared.purchasePackAsync(
                        packProductId: transaction.productID,
                        transactionId: String(transaction.id)
                    )
                    // Backend grant tamam — Apple'a "teslim edildi" de.
                    await IAPManager.shared.finishTransaction(transaction)

                    // SAHTE TÖREN YASAĞI (2026-08-12) — PurchaseScreen'deki
                    // paket yolunun ikizi. Sunucu bu çağrıda hiçbir şey
                    // vermediyse (replay) GENESIS tacı hak edilmemiştir.
                    // `fetch()` yine koşar: rail'in gerçek durumu tazelenmeli.
                    // 🔴 O-4 İKİZİ (2026-08-29) — PurchaseScreen'deki dalın
                    // aynısı. Tek yerde kapatılan kusur ikizinde yaşar
                    // ([[feedback_ikiz_ekran]]); GENESIS yolu da `delivered ==
                    // false`ı sahiplik sayıyordu.
                    // ⚠ `onSuccess?()` BURADA ÇAĞRILMAZ: geri alınmış bir
                    // satın alma bir başarı değildir. `fetch()` yine koşar —
                    // rail'in gerçek durumu tazelenmeli.
                    if outcome == .reversed {
                        FounderPeakViewModel.shared.dismiss(reason: "reversed")
                        fetch()
                        return
                    }

                    if outcome == .alreadyOwned {
                        FounderPeakViewModel.shared.dismiss(reason: "purchased")
                        fetch()
                        onSuccess?()
                        return
                    }

                    // 🔴 KUSUR NEYDİ (PK-teknik-17, 2026-08-22) — TEK AN, ÜÇ AD.
                    //
                    // Burası `track("founder_offer_purchase_success")` yazıyordu.
                    // Aynı AN (gerçek parayla satın alma BAŞARILI oldu) oyunda üç
                    // farklı adla kaydediliyordu: `purchase_success` (Purchase-
                    // Screen ×4) · `founder_offer_purchase_success` (burası) ·
                    // `event_pack_purchase` (LiveEventDetailView). Sonuç:
                    // `purchase_success` üzerinden kurulan HER huni sorgusu —
                    // `funnel.service.ts`in `payerRate`'i dahil — oyunun EN PAHALI
                    // satın almasını HİÇ saymıyordu. Gelir vardı, ölçüde yoktu.
                    //
                    // NEDEN BU ÇÖZÜM. `AnalyticsManager`in mühürlü kuralı
                    // **OLAY ADI = AN**'dır. Üç ad üç AN değildi, tek ANın üç
                    // lehçesiydi; kural birleştirmeyi YASAKLAMAZ, EMREDER.
                    // Ayrım kaybolmuyor: kanonik yazıcı `kind` propsunu zaten
                    // taşıyor (`sub`/`gold`/`pack` yanına `founder`), `pack.key`
                    // de `extra` ile aynı olayda duruyor — olay İKİYE BÖLÜNMEDİ.
                    // Yan kazanç: `track()` düz çağrısı `product`/`price`/`cur`
                    // props'larını HİÇ taşımıyordu; kanonik yazıcı taşır.
                    //
                    // ⚠ SESSİZ DEĞİL: eski ad sunucudaki `ALLOWED_EVENTS`
                    // defterinde LEGACY olarak duruyor (sahadaki eski build'ler
                    // 400 yemez) ve `scripts/report-founder-funnel.ts`in
                    // `buyers` sorgusu `purchase_success` + `props.kind='founder'`
                    // olarak güncellenmelidir — aksi hâlde o rapor SESSİZ SIFIR
                    // basar. (O dosya bu turun dosya sınırının dışında.)
                    //
                    // Kimlik EKRANDAN değil Apple'ın imzalı transaction'ından
                    // okunur — yukarıdaki zehirli-kuyruk kuralının aynısı.
                    AnalyticsManager.shared.trackPurchase(
                        "purchase_success",
                        productID: transaction.productID,
                        kind: "founder",
                        price: "\(product.price)",
                        currency: product.priceFormatStyle.currencyCode,
                        extra: ["pack": pack.key]
                    )
                    // MONEY IN — Ryu: oyunun en pahalı satın alması artık 2.2s'lik
                    // makbuz onayı yerine rank-3 SUPERNOVA TAÇ TÖRENİ ateşler.
                    // Önce peak card'ı kapat (founderPeakActive temizlenir → overlay
                    // çakışması yok), SONRA coronation post et. PurchaseAscensionHost
                    // ses/haptik sahibi (worn.sting + heavy) — yerel .win kaldırıldı
                    // (çift ses yok). justPurchased ARTIK set edilmez → Caravan/
                    // PurchaseScreen yerel success rozetleri inert (çift kutlama yok).
                    FounderPeakViewModel.shared.dismiss(reason: "purchased")
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    // accentHex worn doktrin / amber — kuşanmasız FACC15 nötr korunur
                    // (DailyReturn/HighwayPass money-in seremonileriyle aynı desen).
                    let ascHex = PackRevealPayload.currentAccentHex()
                    NotificationCenter.default.post(
                        name: .purchaseAscension,
                        object: PurchaseAscensionPayload(
                            title: "GENESIS",
                            subtitle: AppLocale.t("founder.firstWave"),
                            accentHex: ascHex,
                            rank: 3,
                            isSpend: true  // gerçek harcama — Order-witness
                        )
                    )
                    // MONEY IN — TESLİM TÖRENİ (Ryu): taç töreninin ARDINDAN
                    // (PurchaseAscensionHost .purchaseAscensionEnded post edince)
                    // paketin BİLİNEN içeriği onurla iner — önce satın alınan Gold
                    // amber count-up, sonra her item kendi tier çerçevesinde stagger
                    // pop. Mystery-box DEĞİL (içerik satın almadan önce kartta yazılı);
                    // yeni ürün/StoreKit/grant YOK — yalnız grant edilmiş içeriğin reveal'i.
                    // Payload artık TEK kaynaktan (PackRevealPayload.forPack) — Starter
                    // Pack yolu da aynı fabrikayı kullanır, iki tören ayrışamaz.
                    NotificationCenter.default.post(
                        name: .packReveal,
                        object: PackRevealPayload.forPack(pack, accentHex: ascHex)
                    )
                    // available:false döner → rail kendiliğinden kapanır.
                    fetch()
                    onSuccess?()
                }
            } catch {
                // Misafir duvarıysa MESAJ değil YOL göster (tek köprü).
                if misafirDuvariniAc(error) { return }
                errorMessage = ErrorMapper.toAppError(error).localizedDescription
            }
            isPurchasing = false
        }
    }
}
