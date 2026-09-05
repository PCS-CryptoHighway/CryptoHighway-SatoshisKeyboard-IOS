//
//  GuestSession.swift
//  CryptoHighway
//
//  MİSAFİR S5 (MISAFIR_GIRIS_TASARIM §1 Adım 3 + §3.2) — İSKELET.
//
//  Bu dosya S5'te HİÇBİR YERDEN ÇAĞRILMAZ: sunucu flag'i (GUEST_ENABLED)
//  kapalı ve UI girişi (AuthOptions üçüncü eylem) S6'da bağlanır. İskeletin
//  önceden inmesi, S6 diff'ini "yalnız bağlama" boyutunda tutar.
//
//  SIRA SÖZLEŞMEDİR (tasarım §1 Adım 3):
//   1. Auth.auth().signInAnonymously() → anonim Firebase oturumu (uid doğar).
//   2. POST /users/guest { platform, birthDate } → sunucu kod adını üretir,
//      satırı açar (201 = doğdu, 200 = idempotent tekrar — B7).
//   3. SessionManager.refresh() → .signedIn → AppCoordinator ana akışı açar.
//  Neden bu sıra: backend kaydı yokken evaluate .signingUp'a düşer ve
//  oyuncu AuthOptions'a fırlar; kayıt ANINDA açılmalı.
//

import Combine
import FirebaseAuth
import Foundation

// MARK: - Sözleşme tipleri

struct GuestBootstrapRequest: Encodable {
    let platform: String
    let birthDate: Date
}

struct GuestBootstrapResponse: Decodable {
    let data: GuestUserData?

    struct GuestUserData: Decodable {
        let id: String?
        let username: String?
        let isGuest: Bool?
    }
}

enum GuestSessionError: Error {
    /// Sunucu flag'i kapalı (403 GUEST_DISABLED) — istemci kayıt hunisine
    /// düşer; bu, iOS'un App Store'a sunucudan ÖNCE gitmesini güvenli kılar.
    case guestEntryDisabled
    /// Bootstrap zaten uçuşta — ikinci tetik sessizce yutulur.
    case alreadyInFlight
}

// MARK: - Servis

/// Anonim giriş + guest bootstrap + tek-uçuş kilidi + isGuest yayını.
@MainActor
final class GuestSession: ObservableObject {
    static let shared = GuestSession()

    /// UI'nin okuyacağı tek gerçek: bu oturum misafir mi. Kaynak backend
    /// satırı DEĞİL Firebase oturumudur (isAnonymous) — backend'in isGuest
    /// alanı bağlama (S7) akışında sunucudan tazelenir.
    @Published private(set) var isGuestSession: Bool = Auth.auth().currentUser?.isAnonymous == true

    /// Tek-uçuş kilidi: "Yola çık" butonuna çift dokunuş iki anonim oturum
    /// ya da iki bootstrap isteği ÜRETEMEZ.
    private var bootstrapInFlight = false

    private let client = APIClient()

    private init() {}

    // MARK: - Cihaz işaretleri (S6)

    private static let bootstrapMarkerKey = "guest.bootstrapCompleted"
    private static let birthDateKey = "guest.birthDate"

    /// Degraded açılış kararına YARDIMCI işaret (yetki kaynağı DEĞİL —
    /// tasarım §3.1): `.unreachable` anında bootstrap'ın daha önce
    /// tamamlandığını bilmek, misafiri sunucu kesintisinde kilitlememek için.
    ///
    /// BİLİNEN SINIR (2026-08-09, akış-tuzağı denetimi): işaret CİHAZ
    /// kapsamlı, gerçeği ise uid kapsamlı. clearDeviceMarkers yalnız hesap
    /// SİLME akışından çağrılır; linkAccount başarısında ve signOut'ta işaret
    /// kalır. Senaryo: misafir A tamamlar (işaret=true), bağlanır/çıkar; aynı
    /// cihazda YENİ misafir B'nin POST /users/guest'i düşer ve açılışta sunucu
    /// `.unreachable` ise A'nın bayat işareti B'yi satırsız `.signedIn`e alır
    /// (her istek 403). Çözüm (uid-anahtarlı işaret + link/signOut temizliği)
    /// degraded-açılış davranışını değiştirdiği için bilinçli ERTELENDİ —
    /// şimdilik yalnız belgelendi.
    nonisolated static var hasCompletedBootstrapMarker: Bool {
        UserDefaults.standard.bool(forKey: bootstrapMarkerKey)
    }

    /// Yetim-misafir kurtarması (§3.4) yeniden-bootstrap için doğum tarihine
    /// muhtaç: Firebase oturumu doğmuş ama sunucu satırı açılamamış olabilir.
    nonisolated static var storedBirthDate: Date? {
        UserDefaults.standard.object(forKey: birthDateKey) as? Date
    }

    /// B6 — silme çıkmazı: hesap silindikten sonra "anonim oturum + backend
    /// yok" koşulu kurtarma dalını tetikleyip hesabı taze P1X ile
    /// DİRİLTİYORDU. Silme akışı bunu true yapar; o AÇILIŞ boyunca otomatik
    /// misafir yaratımı bastırılır (in-memory: yeniden başlatma sıfırlar).
    nonisolated(unsafe) static var isAutoRecoverySuppressed = false

    /// Publisher'dan İLK değeri async bekler (PurchaseService.firstValue
    /// deseni birebir — AnyCancellable-deinit askıda-kalma sınıfına karşı).
    private static func firstValue<P: Publisher>(_ publisher: P) async throws -> P.Output {
        for try await value in publisher.values {
            return value
        }
        throw URLError(.cannotParseResponse)
    }

    /// Misafir doğuşu — S6'da GuestEntryView'dan çağrılacak. Başarıda
    /// SessionManager.refresh() çağıranın işidir (sıra sözleşmesi adım 3).
    func bootstrap(birthDate: Date) async throws {
        guard !bootstrapInFlight else { throw GuestSessionError.alreadyInFlight }
        bootstrapInFlight = true
        defer { bootstrapInFlight = false }
        // Misafir yolunun PAYDASI — kapıya gelen oyuncu.
        FunnelTelemetry.shared.authStep(.guestBootstrap, .enter)

        // 1. Anonim Firebase oturumu. Mevcut anonim oturum varsa AYNI uid
        //    döner (Firebase semantiği) — uç idempotent olduğu için (B7)
        //    tekrar bootstrap zararsızdır.
        if Auth.auth().currentUser == nil {
            _ = try await Auth.auth().signInAnonymously()
        }
        isGuestSession = Auth.auth().currentUser?.isAnonymous == true

        // Doğum tarihi SUNUCU ÇAĞRISINDAN ÖNCE saklanır: Firebase oturumu
        // doğup sunucu satırı açılamazsa (yetim-misafir) kurtarma dalı bu
        // tarihle yeniden dener (§3.4).
        UserDefaults.standard.set(birthDate, forKey: Self.birthDateKey)

        // 2. Sunucu satırı: kod adı SUNUCUDAN gelir (K4) — istemci isim
        //    üretmez, istemci yalnız platform + doğum tarihi taşır.
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let body = GuestBootstrapRequest(platform: "IOS", birthDate: birthDate)
        let endpoint = Endpoint(path: "/users/guest", method: .POST)
        do {
            let _: GuestBootstrapResponse = try await Self.firstValue(
                client.send(
                    endpoint,
                    body: body,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
            )
        } catch {
            // 403 GUEST_DISABLED → tipli hata: çağıran kayıt hunisine düşer.
            if let apiError = error as? APIError,
               case .server(let status, let message) = apiError,
               status == 403, message?.contains("GUEST_DISABLED") == true {
                // Kapı SUNUCUDAN kapalı — bu bir hata değil, POLİTİKA.
                // Ayrı kovada durur ki "misafir çalışmıyor" ile karışmasın.
                FunnelTelemetry.shared.authStep(.guestBootstrap, .blocked)
                throw GuestSessionError.guestEntryDisabled
            }
            // 2026-09-05 (HAT ⑮): 403 dışındaki HER misafir doğuşu hatası
            // TELEMETRİSİZDİ — 4 install `enter`da kaldı, sunucuda anonim kullanıcı
            // doğmadı ve neden olduğu okunamadı. Sessiz kayıp sınıfı: misafir yolu
            // oyuna girişin tek kapısı; düşerse oyuncu hiç oynamaz. Kod sınıflanır
            // (AuthTelemetry sabit sözlük), metin gitmez.
            AuthTelemetry.shared.report(.guestBootstrap, error: error, provider: "guest")
            throw error
        }

        // Bootstrap TAMAMLANDI işareti — degraded açılış kararı buna bakar.
        UserDefaults.standard.set(true, forKey: Self.bootstrapMarkerKey)
        // PAY — misafir GERÇEKTEN içeri girdi. `t` alanı sayesinde bu olayla
        // `first_core_action` arasındaki fark, misafir yolunun GERÇEK
        // maliyetini verir (kayıt yolunun ~50 sn'siyle karşılaştırılabilir).
        FunnelTelemetry.shared.authStep(.guestBootstrap, .ok)
    }

    // MARK: - Bağlama (S7)

    private struct LinkRequestBody: Encodable {}

    struct LinkResponse: Decodable {
        let data: LinkData?
        struct LinkData: Decodable {
            let linked: Bool?
            let alreadyLinked: Bool?
        }
    }

    // ÖZ-ONARIM (akış avı, 2026-08-09): linkWithCredential başarılı ama
    // POST /me/link düşmüşse kullanıcı YARIM-BAĞLI kalır (Firebase non-anon,
    // DB isGuest=true — marketplace/tören kapalı). Sheet kapatılırsa bu
    // durumun tek çıkışı yoktu. İşaret: adım 3 başarısında yazılır, adım 4
    // başarısında silinir; açılışta tek-atış onarım denenir (pre-verify
    // işareti TTL içindeyse sessizce tamamlar; 403'te işaret KALIR — OTP
    // yolu bir sonraki fırsatta aynı bayrağı çevirir).
    nonisolated static let linkPendingKey = "guest.linkPendingRepair"

    nonisolated static func markLinkPending() {
        UserDefaults.standard.set(true, forKey: linkPendingKey)
    }

    func attemptPendingLinkRepair() async {
        guard UserDefaults.standard.bool(forKey: Self.linkPendingKey),
              let u = Auth.auth().currentUser, !u.isAnonymous
        else { return }
        do {
            _ = try await linkAccount()
            AnalyticsManager.shared.track("guest_link_self_repaired")
        } catch {
            // 403 EMAIL_PROOF_REQUIRED dahil: işaret kalır, sessiz log.
            #if DEBUG
            print("[GuestSession] pending link repair failed: " + error.localizedDescription)
            #endif
        }
    }

    /// POST /users/me/link — her şey TOKEN'dan; gövde boş. Çağıran sırayı
    /// LinkAccountSheet yürütür (OTP+işaret ÖNCE, linkWithCredential SONRA,
    /// bu çağrı EN SON — güvenli sıra, T0-8d yetim onarımıyla çakışmaz).
    func linkAccount() async throws -> LinkResponse {
        let token = try await Self.firstValue(FirebaseAuthService.shared.getTokenAsync())
        let endpoint = Endpoint(path: "/users/me/link", method: .POST)
        let response: LinkResponse = try await Self.firstValue(
            client.send(
                endpoint,
                body: LinkRequestBody(),
                additionalHeaders: ["Authorization": "Bearer \(token)"]
            )
        )
        // Bağlanan oturum artık misafir değil — yayın tazelenir; yarım-bağlanma
        // işareti (varsa) kapanır.
        UserDefaults.standard.removeObject(forKey: Self.linkPendingKey)
        refreshGuestFlag()
        return response
    }

    /// Firebase oturum durumundan isGuest yayınını tazeler (link sonrası
    /// isAnonymous false'a düşer — linkWithCredential uid'i korur).
    func refreshGuestFlag() {
        isGuestSession = Auth.auth().currentUser?.isAnonymous == true
    }

    /// B6 — "silmek silmektir": hesap silme akışı cihaz işaretlerini de
    /// temizler; bayat işaret bir SONRAKİ meşru misafirde yanlış degraded
    /// karar üretmesin.
    nonisolated static func clearDeviceMarkers() {
        UserDefaults.standard.removeObject(forKey: bootstrapMarkerKey)
        UserDefaults.standard.removeObject(forKey: birthDateKey)
        UserDefaults.standard.removeObject(forKey: linkPendingKey)
    }
}
