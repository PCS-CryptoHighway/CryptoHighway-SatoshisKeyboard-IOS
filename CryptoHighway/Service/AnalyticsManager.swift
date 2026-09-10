//
//  AnalyticsManager.swift
//  CryptoHighway
//
//  FAZ-0 — İLK-PARTİ analytics. Üçüncü-parti SDK YOK (gizlilik sayfası
//  taahhüdü: "no third-party advertising or tracking SDKs" — korunur;
//  veri yalnız kendi backend'imize gider, kendi DB'mizde kalır).
//
//  Tasarım: track() ana thread'i BLOKLAMAZ — event bellek buffer'ına düşer;
//  20 event birikince YA DA 30 sn'de bir batch olarak POST edilir.
//  Background'a geçişte flush. Auth yoksa buffer bekler (login sonrası gider).
//  Ağ hatasında batch buffer'a geri konur (kayıp yok, sıra bozulabilir).
//
//  KAPSAM SINIRI (2026-08-06). Bu hat AUTH SONRASI, hesaba BAĞLI olayları
//  taşır: flush() Firebase token'ı zorunlu koşar, dolayısıyla oturum açamamış
//  bir kullanıcıdan yapısal olarak hiç veri gelmez. İlk oturum görünürlüğü
//  (app_launch, auth_step, onboarding/disclaimer/coachmark adımları,
//  reached_game, lfa_session_*, first_core_action, unclean_shutdown) bu
//  yüzden BU DOSYADA DEĞİL, `FunnelTelemetry.swift`'tedir: anonim, token'sız,
//  disk kuyruklu. Buraya yeni bir ilk-oturum olayı EKLENMEZ — görünmez olur.
//
//  Taksonomi (snake_case): app_open, screen_view(tab), login, signup,
//  trade_submit, trade_filled, paywall_view, purchase_start,
//  purchase_success, purchase_fail, purchase_fail_post.
//  Yenileri eklerken backend zod regex'ine uy (/^[a-z][a-z0-9_]*$/).
//
//  🔴 OLAY ADI = AN. SÖZLEŞME BURADA YAŞAR (2026-08-17).
//  Bir olayın ADI yetmez; HANGİ ANI saydığı da tek olmak zorunda. 2026-08-17'de
//  ölçüldü: `trade_submit` İKİ YÜZEYDE İKİ FARKLI ANI sayıyordu —
//    terminal → DOKUNMA anı (doğrulama koşmadan; miktar-0 ve bayat-snapshot
//               ile REDDEDİLEN her tap "gönderim" sayılıyordu)
//    pro      → BAŞARI anı (`createOrder` success closure'ının içinde)
//  ve `trade_filled` YALNIZ terminal'de vardı. Sonuç: `trade_filled /
//  trade_submit` oranı üç şeyi birden karıştırıyor ve Pro'nun doluluğu
//  YAPISAL OLARAK cevapsız kalıyordu. Depo bunu kendi diliyle yasaklıyor:
//  *"eksik-iddia da bir yanlış beyandır — FAZLA İDDİA KADAR."*
//
//  KANONİK ANLAR (ihlal edilirse huni sessizce yalan söyler):
//    `trade_submit`  = TÜM kapılar geçti, istek AĞA çıktı. Reddedilen tap
//                      gönderim DEĞİLDİR. `props.surface` + `props.kind`
//                      (market|limit) taşır.
//    `trade_filled`  = işlem DOLDU (success closure). Her `submit`in bir
//                      `filled`i olmak zorunda değil — aradaki fark ZATEN
//                      ölçmek istediğimiz şeydir.
//  Yeni bir trade yüzeyi eklenirse İKİ olayı da bağlar; yalnız birini
//  bağlamak, o yüzeyi huniden görünmez kılar (Pro'nun başına gelen buydu).
//
//  ────────────────────────────────────────────────────────────────────────
//  props KAPISI (2026-08-06). Sunucu şeması `props`'u SERBEST bırakıyor
//  (analytics.route.ts: `z.record(z.unknown())`); olay ADI sıkı doğrulanıyor
//  ama değerler değil. Yani yeni bir çağrı noktası kazara kullanıcı adı veya
//  e-posta yazsaydı doğrudan DB'ye düşerdi. Kalkan `AuthTelemetry.acceptToken`
//  ile ORTAK: TEK gerçek kaynak, iki hat için iki farklı kapı yok.
//  Kapı TEMİZLEMEZ, KABUL EDER ya da REDDEDER — bir e-postayı temizlemek onu
//  hâlâ okunabilir bırakır, bu yüzden uymayan çift SESSİZCE DÜŞÜRÜLÜR.
//  ────────────────────────────────────────────────────────────────────────
//
//  DAYANIKLILIK (2026-08-06). Buffer eskiden YALNIZ bellekteydi: uygulama
//  öldürülürse gönderilmemiş her olay buharlaşırdı. Artık ACK ALINMAMIŞ
//  olaylar (uçuştakiler + bekleyenler) arka plana geçişte ve her başarısız
//  gönderimde diske yazılır, açılışta geri yüklenir. Anlık görüntü her
//  gönderim sonucunda YENİDEN yazılır — böylece gönderilmiş bir olay diskte
//  kalıp bir sonraki açılışta MÜKERRER sayılmaz.
//
//  DÜRÜST SINIR: arka plana geçiş ile o batch'in ACK'i arasındaki dar
//  pencerede uygulama ÖLDÜRÜLÜRSE, teslim edilmiş olaylar bir sonraki
//  açılışta yeniden gönderilir (at-least-once). Bilinçli tercih: bu hattın
//  taşıdığı olaylar (satın alma, trade, quest) için KAYIP, mükerrerlikten
//  daha pahalıdır. İlk-oturum huni ORANLARI bu hattan hesaplanmaz —
//  onlar `FunnelTelemetry`'nin tek-tek ACK'lenen kuyruğundan gelir.
//

import Combine
import Foundation
import StoreKit
import SwiftUI
import UIKit

@MainActor
final class AnalyticsManager: ObservableObject {
    static let shared = AnalyticsManager()

    /// `Codable` — yalnız Encodable değil: disk yedeği geri OKUNABİLMELİ.
    private struct PendingEvent: Codable {
        let name: String
        let props: [String: String]?
        let sessionId: String
        /// N-17 (2026-08-11) — KURULUM kimliği. Opsiyonel: diskteki ESKİ
        /// yedekler bu alansız yazılmıştı, `Codable` onları hâlâ okuyabilmeli
        /// (aksi hâlde çözümleme patlar ve birikmiş huni olayları çöpe gider).
        let installId: String?
        let clientTs: Int
    }

    private struct BatchBody: Encodable {
        let platform = "ios"
        let appVersion: String?
        let events: [PendingEvent]
    }

    private struct AcceptedResponse: Decodable { let accepted: Int }

    private let client = APIClient()
    private var cancellables = Set<AnyCancellable>()
    private var buffer: [PendingEvent] = []
    /// Gönderilmiş ama HENÜZ ACK ALINMAMIŞ batch. Disk anlık görüntüsü
    /// `inFlight + buffer`'dır: uçuşta olan bir batch uygulama öldüğünde
    /// kaybolmasın diye.
    private var inFlight: [PendingEvent] = []
    private var flushTimer: Timer?
    private var isSending = false
    private let sessionId = UUID().uuidString
    /// N-17 — CİHAZDA KALICI kurulum kimliği.
    ///
    /// Neden şart: `sessionId` süreç ömrüyle sınırlı. Onunla olay SAYILIR ama
    /// ORAN hesaplanamaz — "kaç kurulumun kaçı oyuna ulaştı", "kaçı satın
    /// aldı" soruları cevapsız kalır, çünkü dönen oyuncu her açılışta yeni
    /// bir kimlik taşır. Planın BÜTÜN ölçüm turları buna bağlı.
    ///
    /// PII DEĞİL: rastgele UUID, hesaba/cihaza/reklam kimliğine bağlı değil,
    /// uygulama silinince kaybolur. `identifierForVendor` BİLEREK
    /// kullanılmadı — o, aynı satıcının diğer uygulamalarıyla ortak ve
    /// kurulumlar arası hayatta kalabilir; burada istenen tam tersi.
    /// 🔴 2026-08-12 — TEK KİMLİK. Burası eskiden `"chw.analytics.installId"`
    /// anahtarıyla KENDİ UUID'sini üretiyordu. Sonuç ölçülebilirliğin tamamını
    /// öldürüyordu: huninin üst yarısı (`app_launch` → `first_core_action`,
    /// `FunnelTelemetry` → `UiErrorLog`) `chw.installId` kimliğiyle, alt yarısı
    /// (`purchase_success`, burası → `AnalyticsEvent`) BAŞKA bir UUID'yle
    /// yazılıyordu. İkisini eşleyen tek satır kod yoktu → "kaç kurulumun kaçı
    /// ödedi" sorusunun payı ve paydası farklı kimliklerde duruyordu ve oran
    /// MATEMATİKSEL OLARAK üretilemiyordu.
    ///
    /// `AuthTelemetry.installId`'nin kendi yorumu bu birleşmeyi zaten
    /// öngörmüştü (*"ikinci bir hat olarak aynı kimliği okuyor"*) ve o yüzden
    /// `NSLock` ile korunuyor — ilk açılışta iki hattın yarışıp iki ayrı UUID
    /// üretmesi orada imkânsız kılınmış. Eksik olan tek şey bu bağlantıydı.
    ///
    /// Göç etkisi: mevcut kurulumlarda analytics kimliği bir kez değişir
    /// (eski `chw.analytics.installId` terk edilir). Kabul edildi — o kimliğin
    /// ürettiği geçmiş zaten huniyle eşleşmiyordu, yani kaybedilen bir oran yok.
    private var installId: String { AuthTelemetry.installId }
    private let appVersion =
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String

    private static let batchSize = 20
    private static let flushInterval: TimeInterval = 30
    private static let diskKey = "chw.analytics.pending"
    /// Diskte tutulan üst sınır. Bellekteki 500'lük tavandan küçük: uzun bir
    /// çevrimdışı dönemde UserDefaults'u şişirmek pahalıdır ve en YENİ olaylar
    /// (huninin son adımları) en değerlileridir.
    private static let diskCap = 200
    /// Tek olayda taşınabilecek props sayısı. Kaçak bir çağrı noktası bir
    /// sözlüğün tamamını olaya iliştiremesin.
    private static let maxProps = 8

    private init() {
        restorePending()
        flushTimer = Timer.scheduledTimer(withTimeInterval: Self.flushInterval, repeats: true) { _ in
            Task { @MainActor in AnalyticsManager.shared.flush() }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil, queue: .main
        ) { _ in
            Task { @MainActor in
                // Sıra ÖNEMLİ: flush() batch'i buffer'dan `inFlight`'a taşır,
                // persist() ondan SONRA ikisini birden yazar. Ters sırada
                // uçuştaki batch anlık görüntünün dışında kalırdı.
                AnalyticsManager.shared.flush()
                AnalyticsManager.shared.persistPending()
            }
        }
    }

    /// Ana API — her yerden güvenle çağrılır; props değerleri String'e indirgenir
    /// (backend Json kabul eder; istemci tarafında sade tutuyoruz).
    ///
    /// props `AuthTelemetry.acceptToken` kapısından geçer (ortak PII kalkanı).
    /// Kapıya uymayan çift SESSİZCE DÜŞER — kırpılıp gönderilmez.
    func track(_ name: String, props: [String: String]? = nil) {
        buffer.append(
            PendingEvent(
                name: name,
                props: Self.gate(props),
                sessionId: sessionId,
                installId: installId,
                clientTs: Int(Date().timeIntervalSince1970 * 1000)
            )
        )
        if buffer.count >= Self.batchSize { flush() }
    }

    /// props KAPISI. `AuthTelemetry.acceptToken` ile ortak — tek gerçek kaynak.
    /// Temizlemez: kabul eder ya da reddeder.
    private static func gate(_ props: [String: String]?) -> [String: String]? {
        guard let props, !props.isEmpty else { return nil }
        var safe: [String: String] = [:]
        for (key, value) in props {
            guard safe.count < maxProps else { break }
            guard let k = AuthTelemetry.acceptToken(key),
                let v = AuthTelemetry.acceptToken(value)
            else { continue }
            safe[k] = v
        }
        return safe.isEmpty ? nil : safe
    }

    // MARK: - Para olayları (MONEY IN — huninin alt yarısı)

    /// SKU'yu props kapısından GEÇEBİLECEK kısa jetona indirger.
    ///
    /// 🔴 Neden gerekli: `acceptToken` nokta içeren 24+ karakterli değerleri
    /// e-posta/alan-adı sanıp REDDEDER (`AuthTelemetry.swift:404`). Ham Apple
    /// SKU'ları tam bu tuzağa düşüyor — `com.cryptohighway.sub.premium` 29
    /// karakter ve noktalı → **sessizce düşerdi.** Yani props eklemek tek
    /// başına yetmez; jetonu kısaltmadan olay yine boş giderdi.
    ///
    /// `com.cryptohighway.` öneki atılır: `sub.premium` · `gold_tier2` ·
    /// `pack.starter` · `pack.hpremium.s1` — hepsi ≤24 ve kapıdan geçer.
    /// Önek zaten sabit; bilgi kaybı yok.
    static func skuToken(_ productID: String) -> String {
        let short = productID.hasPrefix("com.cryptohighway.")
            ? String(productID.dropFirst("com.cryptohighway.".count))
            : productID
        // Emniyet: beklenmedik uzun bir SKU gelirse kapıda düşmek yerine
        // kırpılır — "hangi ürün" bilgisi eksik olsa da olay kaybolmaz.
        return short.count <= 24 ? short : String(short.suffix(24))
    }

    /// Satın alma olayının KANONİK yazıcısı — 8 çağrı yeri de buradan geçer.
    ///
    /// Eskiden `track("purchase_success")` props'suz atılıyordu: hangi ürünün
    /// satıldığı bile bu olaydan bilinemiyordu. `Purchase` tablosunda tutar
    /// kolonu da olmadığı için "ne kazandık" sorusunun İKİ kaynağı da sessizdi.
    ///
    /// `price`/`cur` StoreKit'in oyuncudan GERÇEKTEN tahsil ettiği yerel
    /// tutardır — USD değildir ve öyleymiş gibi kullanılmaz. Gelirin otoritesi
    /// backend'deki `Purchase.priceUsd`'dir; buradaki alan onun çapraz kontrolü.
    /// Satın alma hatasını SABİT bir koda indirger.
    ///
    /// 🔴 NEDEN VAR (2026-08-16, prod ölçümü): `purchase_fail` prod'da 26 kez
    /// atılmış ve HİÇBİRİ sebep taşımıyor — hangi ürün biliniyor, NEDEN
    /// düştüğü bilinmiyor. Planın §ÖLÇÜM'ü bunu açık kalem olarak taşıyordu
    /// ("purchase_fail sebep alanı") ve ilk kohorttan ÖNCE inmesi gerekiyor:
    /// ilk gerçek trafik bir kez gelir, sebepsiz kaydedilen ilk başarısızlık
    /// dalgası geri getirilemez.
    ///
    /// ⚠ `localizedDescription` HİÇBİR DALDA OKUNMAZ — AuthTelemetry'nin
    /// mühürlü kuralı: serbest metin / sunucu gövdesi / kullanıcı verisi
    /// telemetriye GEÇMEZ. Kod daima kapalı bir sözlükten gelir; bilinmeyen
    /// hata bile `sk.<sayı>` / `ns.<alan>.<kod>` gibi SABİT biçim taşır.
    static func purchaseFailCode(_ error: Error) -> String {
        // StoreKit 2 — Product.PurchaseError (ürün/teklif düzeyi ret)
        if let pe = error as? Product.PurchaseError {
            switch pe {
            case .productUnavailable:            return "sk2.product_unavailable"
            case .purchaseNotAllowed:            return "sk2.not_allowed"
            case .ineligibleForOffer:            return "sk2.ineligible_offer"
            case .invalidOfferIdentifier:        return "sk2.invalid_offer_id"
            case .invalidOfferPrice:             return "sk2.invalid_offer_price"
            case .invalidOfferSignature:         return "sk2.invalid_offer_sig"
            case .missingOfferParameters:        return "sk2.missing_offer_params"
            @unknown default:                    return "sk2.unknown"
            }
        }
        // StoreKit 2 — StoreKitError (ağ/sistem düzeyi)
        if let se = error as? StoreKitError {
            switch se {
            case .userCancelled:                 return "sk.cancelled"
            case .networkError:                  return "sk.network"
            case .systemError:                   return "sk.system"
            case .notAvailableInStorefront:      return "sk.not_in_storefront"
            case .notEntitled:                   return "sk.not_entitled"
            case .unsupported:                   return "sk.unsupported"
            case .unknown:                       return "sk.unknown"
            @unknown default:                    return "sk.unknown"
            }
        }
        // Bizim yolumuz (doğrulama/teslim) — APIError zaten sabit sözlüklü.
        let ns = error as NSError
        return "ns.\(ns.domain).\(ns.code)"
    }

    func trackPurchase(
        _ name: String,
        productID: String,
        kind: String,
        price: String? = nil,
        currency: String? = nil,
        extra: [String: String] = [:]
    ) {
        var props: [String: String] = [
            "product": Self.skuToken(productID),
            "kind": kind,
        ]
        if let price { props["price"] = price }
        if let currency { props["cur"] = currency }
        // `extra` bağlam taşır (ör. etkinlik kodu). Olayı İKİYE BÖLMEK yerine
        // buraya konur — iki olay aynı satın almayı iki kez saydırırdı.
        for (k, v) in extra where props[k] == nil { props[k] = v }
        track(name, props: props)
    }

    // MARK: - ÖDEYEN%'in PAYDASI (2026-08-22)

    /// 🔴 KUSUR NEYDİ. Bu hat `purchase_success` · `purchase_fail` ·
    /// `purchase_fail_post`'u sebep koduyla birlikte taşıyordu — huninin PAYI
    /// eksiksizdi. PAYDASI ise tek yüzeyden geliyordu: `store_view`, yalnız
    /// `PurchaseScreen`de. Oyunun diğer üç gelir yüzeyi (Highway Pass premium
    /// CTA'sı · Live Event pack rafı · Caravan'ın yetersiz-bakiye duvarı)
    /// GÖRÜLDÜĞÜ hâlde ölçüye hiç girmiyordu; satın almanın BAŞLADIĞI an ise
    /// hiçbir yerde yazılmıyordu. Sonuç: "kaç kişi ödeme yüzeyini gördü, kaçı
    /// başlattı, kaçı ödedi" zincirinin ilk iki halkası YAPISAL olarak
    /// cevapsızdı — pay vardı, payda yoktu.
    ///
    /// ⚠ `store_view` YERİNDE DURUYOR, ANLAMI DEĞİŞMEDİ. Onu "her gelir
    /// yüzeyi" demeye zorlamak daha ucuzdu ama bu dosyanın mühürlü kuralını
    /// çiğnerdi: **OLAY ADI = AN**. `store_view = 23` bugün "Store ekranı 23
    /// kişide açıldı" demektir; kapsamı genişletmek geçmiş seriyi SESSİZCE
    /// başka bir şeye çevirirdi. Yeni soru → yeni ad.
    ///
    /// ⚠ İki olay da `FunnelTelemetry`ye DEĞİL buraya kondu (bilinçli karar).
    /// `paywall_view`in yanında durması gereken `purchase_success` bu
    /// tablodadır (`AnalyticsEvent`); iki halkayı iki kanala bölmek ikinci bir
    /// lehçe doğurur ve oranın payı ile paydası yine farklı yerlerde dururdu —
    /// N-17'nin kapattığı yaranın aynısı. (`FunnelTelemetry.FunnelEvent`
    /// enum'u okundu: `appLaunch`…`dojoReturn` arası hiçbir case satın almaya
    /// değmiyor; o kanal AUTH ÖNCESİ ilk oturumun kanalı.)
    enum PaywallSurface: String {
        /// `PurchaseScreen` — abonelik/Gold/paket vitrininin tamamı.
        case store = "store"
        /// Highway Pass premium CTA'sı. Ekranın kendisi DEĞİL: CTA yalnız
        /// `premiumPurchasable && !progress.premium` iken çizilir. Ekrana
        /// bağlansaydı premium'u ZATEN olan oyuncu da paydaya girer ve ÖDEYEN%
        /// olduğundan düşük çıkardı.
        case highwayPass = "highway_pass"
        /// Live Event pack rafı — yalnız etkinlikte satılacak pack VARSA çizilir.
        case liveEvent = "live_event"
        /// Caravan yetersiz-bakiye duvarı. Caravan EKRANI bir paywall değildir
        /// (oyun-içi para ile alışveriş); paywall ANI, oyuncunun duvara çarpıp
        /// GERÇEK PARAYLA Gold teklifini gördüğü sheet'tir.
        case caravanWall = "caravan_wall"
    }

    /// `paywall_view{surface}` — ÖDEYEN%'in paydası.
    ///
    /// ⚠ ÇAĞIRAN DEĞİL, GÖRÜNÜRLÜK sayılır ve TEK SEFER sayılır: doğrudan
    /// çağırmak yerine `.paywallView(_:)` modifier'ını kullan (aşağıda) —
    /// `.onAppear` aynı sunumda birden çok kez ateşlenebilir ve payda şişerse
    /// ÖDEYEN% olduğundan DÜŞÜK çıkar, yani "gelir yok" teşhisi ölçüm
    /// hatasından doğar.
    func trackPaywallView(_ surface: PaywallSurface) {
        track("paywall_view", props: ["surface": surface.rawValue])
    }

    /// `purchase_start{product,kind,surface}` — `purchase_fail`in paydası.
    ///
    /// KANONİK AN: oyuncu SATIN ALMAYA BAŞLADI — yeniden-giriş kilidi geçildi,
    /// niyet gerçek. StoreKit çağrısından ÖNCE basılır; SONRA basılsaydı
    /// iptaller ve "ürün katalogda yok" dalı paydaya hiç girmez, `fail/start`
    /// oranı da yalan söylerdi.
    ///
    /// ⚠ SÖZLEŞME: `purchase_success` basan HER RAY bunu da basmak zorundadır.
    /// Yalnız birini bağlamak `success > start` gibi imkânsız bir oran üretir
    /// — `trade_submit`/`trade_filled`in Pro'da başına gelen tam olarak buydu.
    func trackPurchaseStart(productID: String, kind: String, surface: PaywallSurface) {
        trackPurchase(
            "purchase_start",
            productID: productID,
            kind: kind,
            extra: ["surface": surface.rawValue]
        )
    }

    /// Kalıcı retle düşürülen olay adedi (teşhis sayacı; DEBUG'da basılır).
    private(set) var kaliciDusenOlay = 0

    /// KALICI ret: sunucu isteği ANLADI ve reddetti (4xx) — yeniden denemek aynı
    /// cevabı üretir. 408 (zaman aşımı) ve 429 (oran sınırı) GEÇİCİDİR; ağ
    /// hatası ve 5xx de geçicidir (kuyruk korunur).
    static func kaliciRet(_ err: Error) -> Bool {
        guard let api = err as? APIError, case .server(let status, _) = api else { return false }
        return (400..<500).contains(status) && status != 408 && status != 429
    }

    func flush() {
        guard !isSending, !buffer.isEmpty else { return }
        let batch = Array(buffer.prefix(50))
        buffer.removeFirst(min(50, buffer.count))
        inFlight = batch
        isSending = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<AcceptedResponse, Error> in
                let endpoint = Endpoint(path: "/analytics/events", method: .POST)
                return self.client.send(
                    endpoint,
                    body: BatchBody(appVersion: self.appVersion, events: batch),
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSending = false
                self.inFlight = []
                if case .failure(let err) = completion {
                    // 🔴 ZEHİRLİ HAP KAPANDI (PK-surec-19 · 2026-09-10). Eskiden HER
                    // başarısızlık batch'i kuyruğun önüne geri koyuyordu — 400 gibi
                    // KALICI bir ret de. Sunucu beyaz listesi 50'lik gövdeyi tek
                    // kaçak adla 400'e düşürür; batch diske yazılır, her flush aynı
                    // batch'i yeniden dener, aynı 400 → oyuncunun TÜM telemetrisi
                    // (purchase_success dahil) uygulama yeniden başlasa da sonsuza
                    // dek ölürdü. Kalıcı ret (4xx, 408/429 hariç) DÜŞÜRÜLÜR ve
                    // sayılır; yalnız GEÇİCİ hata (ağ · 5xx · 408 · 429) geri konur.
                    // Nöbet: tools/numbers/analytics_zehir_guard.py
                    if Self.kaliciRet(err) {
                        self.kaliciDusenOlay += batch.count
                        #if DEBUG
                        print("[analytics] kalıcı ret — \(batch.count) olay düşürüldü (toplam \(self.kaliciDusenOlay)); kuyruk zehirlenmedi")
                        #endif
                        self.persistPendingIfSnapshotExists()
                    } else {
                        // Geçici: kaybetme, batch'i kuyruğun önüne geri koy.
                        self.buffer.insert(contentsOf: batch, at: 0)
                        // Taşmayı sınırla (offline uzarsa en eskiler düşer).
                        if self.buffer.count > 500 {
                            self.buffer.removeLast(self.buffer.count - 500)
                        }
                        // Çevrimdışı uzayabilir ve uygulama bu arada öldürülebilir.
                        self.persistPending()
                    }
                } else {
                    // BAŞARILI: anlık görüntüyü YENİDEN yaz. Yazmasaydık
                    // gönderilmiş olaylar diskte kalır ve bir sonraki açılışta
                    // MÜKERRER sayılırdı — huni oranlarını sessizce şişirirdi.
                    self.persistPendingIfSnapshotExists()
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    // MARK: - Disk yedeği (ACK alınmamış olaylar)

    /// Yalnız ACK ALINMAMIŞ olayları yazar (`inFlight + buffer`). Hiçbir şey
    /// kalmadıysa anahtarı SİLER — bayat bir anlık görüntü mükerrer üretir.
    private func persistPending() {
        let pending = inFlight + buffer
        guard !pending.isEmpty else {
            UserDefaults.standard.removeObject(forKey: Self.diskKey)
            return
        }
        let capped = Array(pending.suffix(Self.diskCap))
        guard let data = try? JSONEncoder().encode(capped) else { return }
        UserDefaults.standard.set(data, forKey: Self.diskKey)
    }

    /// Başarı yolunda YALNIZ bir anlık görüntü zaten varsa yazar. Normal
    /// (çevrimiçi, ön planda) akışta hiç disk yazımı olmaz.
    private func persistPendingIfSnapshotExists() {
        guard UserDefaults.standard.object(forKey: Self.diskKey) != nil else { return }
        persistPending()
    }

    /// Açılışta bir kez. Anahtar OKUNUR OKUNMAZ silinir: geri yükleme yarıda
    /// kalırsa (çöküş) aynı olaylar ikinci kez yüklenmesin.
    private func restorePending() {
        let defaults = UserDefaults.standard
        guard let data = defaults.data(forKey: Self.diskKey) else { return }
        defaults.removeObject(forKey: Self.diskKey)
        guard let events = try? JSONDecoder().decode([PendingEvent].self, from: data)
        else { return }
        buffer.insert(contentsOf: events, at: 0)
    }
}

// MARK: - paywall_view'in TEK KURULUM YERİ (2026-08-22)

/// `paywall_view`i SUNUM BAŞINA BİR KEZ yazar.
///
/// 🔴 NEDEN BİR MODIFIER — dört çağrı yerine kopyalanmış dört `if !logged`
/// bloğundan daha fazlası: `.onAppear` bir SUNUMDA birden çok kez ateşlenir
/// (sekme geri dönüşü, üstteki sheet kapanması, gövdenin yeniden çizimi).
/// Payda, olay sayısıyla değil KİŞİ kümesiyle hesaplandığı için tekrar eden
/// yazım oranı bozmaz — ama batch'i ve `Json` sütununu şişirir, ve dört yerde
/// dört ayrı kural yazılırsa biri er geç yanlış katmana bağlanır. Sözleşme
/// TEK yerde durur: *bir sunum = bir görünürlük.*
///
/// `@State` görünüm KİMLİĞİNE bağlıdır: aynı sunumda ikinci `.onAppear`
/// bayrağı hâlâ `true` bulur (çift sayım yok); ekrandan çıkılıp YENİDEN
/// girildiğinde görünüm yeni kimlikle doğar, bayrak sıfırlanır ve ikinci
/// görünürlük GERÇEKTEN sayılır (iki giriş = 2, 4 değil).
struct PaywallViewOnce: ViewModifier {
    let surface: AnalyticsManager.PaywallSurface
    /// Yüzey gerçekten GERÇEK PARA teklif ediyor mu. `false` iken hiç yazılmaz
    /// (Caravan duvarının P1X dalı gibi: orası oyuncuyu LFA'ya yollar, mağazaya
    /// değil — onu paydaya koymak paydayı şişirir ve ÖDEYEN%'i düşürürdü).
    let when: Bool
    @State private var fired = false

    func body(content: Content) -> some View {
        content.onAppear {
            guard when, !fired else { return }
            fired = true
            AnalyticsManager.shared.trackPaywallView(surface)
        }
    }
}

extension View {
    /// Bu görünüm bir ÖDEME yüzeyidir — görüldüğü an ÖDEYEN%'in paydasına
    /// girer. Ekranın köküne değil, SATIŞI YAPAN bloğa bağlanır.
    func paywallView(
        _ surface: AnalyticsManager.PaywallSurface,
        when: Bool = true
    ) -> some View {
        modifier(PaywallViewOnce(surface: surface, when: when))
    }
}
