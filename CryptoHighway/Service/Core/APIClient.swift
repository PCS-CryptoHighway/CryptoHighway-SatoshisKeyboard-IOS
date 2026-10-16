//
//  APIClient.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.09.2025.
//

import Combine
import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case network(URLError)
    case server(status: Int, message: String?)
    case decoding(DecodingError)
    case unknown(Error)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        // K6 (I-K6-9) DİL ROLÜ: oyuncuya giden hata satırı UYGULAMA dilinde.
        // `URLError.localizedDescription` CİHAZ dilinde gelir — EN ekranda
        // "Network Error: Sunucuya bağlanılamadı." basıyordu (Pro grafiği,
        // `ChartErrorView`). Sabit EN önekler de TR ekranda EN kalıyordu.
        // Anahtarlar `ErrorMapper.fromAPIError` ile aynı (tek dil kaynağı).
        case .invalidURL: return AppLocale.t("errors.api.invalidURL")
        case .network: return AppLocale.t("errors.auth.network")
        case .server(let status, let message):
            if let message,
                let data = message.data(using: .utf8),
                let json = try? JSONSerialization.jsonObject(with: data)
                    as? [String: Any]
            {

                // Öncelik: doğrudan "message"
                if let msg = json["message"] as? String, !msg.isEmpty {
                    return msg
                }

                // Alternatif: details.errors.message
                if let details = json["details"] as? [String: Any],
                    let errors = details["errors"] as? [[String: Any]],
                    let firstMessage = errors.first?["message"] as? String
                {
                    return firstMessage
                }
            }

            // fallback
            return String(format: AppLocale.t("errors.serverStatus"), status, message ?? AppLocale.t("errors.noMessage"))
        case .decoding:
            return AppLocale.t("errors.api.decoding")
        case .unknown(let e):
            // URLError'ı sarmalayan yol da cihaz dilinde konuşur → ağ satırı.
            return e is URLError ? AppLocale.t("errors.auth.network") : e.localizedDescription
        case .emptyResponse: return AppLocale.t("errors.api.emptyResponse")
        }
    }

    /// Backend'in makine-okunur hata kodu (`{ "code": "..." }`).
    ///
    /// NEDEN VAR (2026-08-10 denetimi): çağrı yerleri hatayı MESAJ DİZESİ
    /// arayarak tanıyordu. Backend aynı durumu üç ayrı cümleyle yazıyor
    /// ("different account" / "another account" / "a different account");
    /// istemci yalnız birini tutuyordu ve diğer ikisi sessizce yanlış dala
    /// düşüyordu. Dize çevrilebilir, kod çevrilmez — eşleşme koda bağlanır.
    var backendCode: String? {
        guard case .server(_, let message) = self,
              let message,
              let data = message.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return json["code"] as? String
    }

    /// Gövdenin `details` nesnesi. DERSLER KARAR 85: Server merkez katmanı
    /// `details`ı yalnız `istemciyeAcik` işaretli hatada yazar (Blok 125); iç
    /// bilgi buraya gelmez.
    var backendDetails: [String: Any]? {
        guard case .server(_, let message) = self,
              let message,
              let data = message.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }
        return json["details"] as? [String: Any]
    }

    /// Sunucunun iki dilli oyuncu cümlesi (`oyuncuHatasi` → `details: {…bağlam,
    /// en, tr}`), uygulama dilinde; TR yoksa EN. Varsa yerel kataloğun ÖNÜNDE
    /// çizilir (`AppError.localizedMessage`, forge `SKOrsEngelMetni`).
    var sunucuSozu: String? {
        guard let d = backendDetails else { return nil }
        let tr = (d["tr"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let en = (d["en"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        return AppLocale.code == "tr" ? (tr ?? en) : en
    }
}

/// Satın alma işleminin BAŞKA bir oyun hesabına ait olduğunu söyleyen 409'lar.
///
/// Üçü de aynı gerçeği bildirir: bu Apple işlemi başka bir hesapta işlenmiş.
/// Ortak sonuç: transaction FINISH EDİLMEZ — kullanıcı doğru hesaba girdiğinde
/// Apple'ın yeniden teslim etmesi gerekir. Finish edilirse hak kalıcı kaybolur.
enum PurchaseOwnershipConflict {
    static let codes: Set<String> = [
        "SUBSCRIPTION_OWNED_BY_OTHER_ACCOUNT", // subscription-purchase.service.ts
        "RESTORE_OWNERSHIP_MISMATCH",          // subscription-restore.service.ts
        "TRANSACTION_ALREADY_CLAIMED",         // purchase.service.ts (userId uyuşmazlığı)
    ]

    static func matches(_ error: Error) -> Bool {
        guard let apiError = error as? APIError, let code = apiError.backendCode else { return false }
        return codes.contains(code)
    }

    /// 21.301 — ödeme ALINDIKTAN sonra düşen teslimin oyuncuya söylenen gövdesi.
    ///
    /// "Kuyruğa alındı, bir sonraki açılışta kendiliğinden tamamlanır" yalnız
    /// GEÇİCİ arızada doğrudur. Sahiplik çakışmasında işlem her açılışta AYNI
    /// 409'u alır — o cümle bir yalana döner. TestFlight 395'te (2026-09-18)
    /// Premium ve Ultimate tam böyle "yüklenecek" dedi ve hiç yüklenmedi.
    static func odemeSonrasiGovde(_ error: Error) -> String {
        matches(error)
            ? AppLocale.t("purchase.fault.ownedElsewhere")
            : AppLocale.t("purchase.fault.paidQueued")
    }
}

struct APIConfig {
    /// 2.0 · M1-A4 — API tabanı DERLEME YAPILANDIRMASINDAN gelir.
    ///
    /// ═══ NEDEN ═════════════════════════════════════════════════════════════
    /// Koruma kuralı 4: inşaat boyunca üretim sunucusuna YAZILMAZ. Sabit
    /// yazılmış üretim adresi bu kuralı bir kaza mesafesine indiriyordu:
    /// simülatörde koşan her Debug derlemesi canlı veritabanına bakıyordu.
    ///
    /// Adres `SK_API_BASE` derleme ayarından Info.plist üzerinden okunur:
    ///   Debug   → http://localhost:3000 (yerel sunucu; M1-A5)
    ///   TestFlight → `scripts/testflight.sh` özel ağ IP'sini verir (bu Mac)
    ///   staging → aynı ayar staging adresiyle ezilir (VPS gelince)
    ///   Release → ayar BOŞ ⇒ `adres == nil` ⇒ uygulama OFFLINE açılır.
    ///
    /// ═══ KODDA ÜRETİM ADRESİ YOK (2026-09-23, denetim #1 kalıntısı) ════════
    /// Eski Release yedeği ÜRETİMDİ ve onu yalnız `testflight.sh`in kapısı
    /// tutuyordu: Xcode Organizer'dan alınan arşiv kapıdan geçmez, üretime
    /// bağlanırdı. Artık yedek YOK — adres verilmediyse hiçbir istek ağa
    /// çıkmaz, gerçek çevrimdışının aynı hatasıyla düşer (`.notConnectedToInternet`)
    /// ve ekranlar dürüst OFFLINE hâllerini gösterir. Üretim adresi M9'da
    /// build-config'ten gelir. Nöbet: `api_uretim_adresi_guard`.
    ///
    /// ═══ KEŞİF ÖNCE, GÖMÜLÜ ADRES YEDEK (2026-09-28, sk-bonjour) ════════════
    /// TF'nin gömülü IP'si modem adresi değiştirince bayatlıyordu (OFFLINE).
    /// Artık etkin taban `SKSunucuKesfiKurali.etkin`: bu oturumda Bonjour ile
    /// bulunan yerel sunucu (`SKSunucuKesfi`), yoksa gömülü adres, o da yoksa
    /// `nil` (OFFLINE). Her okuma günceldir — adres oturum ortasında bulunursa
    /// sonraki istek oraya gider. Nöbet: `sunucu_kesfi_guard`.
    static var adres: URL? {
        SKSunucuKesfiKurali.etkin(kesif: SKSunucuKesfi.shared.bulunan, gomulu: gomuluAdres)
    }

    /// Derlemeye gömülü taban (`SK_API_BASE` → Info.plist `SKAPIBase`). IP'nin
    /// ikilideki TEK kaynağı; Swift'te başka hiçbir yer `SKAPIBase` okumaz.
    static let gomuluAdres: URL? = {
        let ham = ((Bundle.main.object(forInfoDictionaryKey: "SKAPIBase") as? String) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !ham.isEmpty, let u = URL(string: ham), u.host != nil else { return nil }
        return u
    }()

    /// Adres yoksa istek kurulmaz; çağıran bu hatayı gerçek çevrimdışı gibi işler.
    static let cevrimdisiHatasi = URLError(.notConnectedToInternet)

    static let timeout: TimeInterval = 15
}

enum HTTPMethod: String { case GET, POST, PUT, PATCH, DELETE }

struct Endpoint {
    let path: String
    let method: HTTPMethod
    var queryItems: [URLQueryItem] = []

    /// `nil` = API adresi yok (OFFLINE derleme, bkz. `APIConfig.adres`).
    var url: URL? {
        guard let taban = APIConfig.adres else { return nil }
        var comps = URLComponents(
            url: taban.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        )!
        if !queryItems.isEmpty { comps.queryItems = queryItems }
        return comps.url!
    }
}

final class APIClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)

            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime, .withFractionalSeconds,
            ]

            if let date = formatter.date(from: str) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid date: \(str)"
            )
        }
        return d
    }()

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .custom { date, encoder in
            var container = encoder.singleValueContainer()
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime, .withFractionalSeconds,
            ]
            let str = formatter.string(from: date)
            try container.encode(str)
        }
        return e
    }()

    func send<RequestBody: Encodable, ResponseBody: Decodable>(
        _ endpoint: Endpoint,
        body: RequestBody? = nil,
        additionalHeaders: [String: String] = [:]
    ) -> AnyPublisher<ResponseBody, APIError> {
        guard let url = endpoint.url else {
            return Fail(error: APIError.network(APIConfig.cevrimdisiHatasi))
                .eraseToAnyPublisher()
        }
        #if DEBUG || SK_ISITMA_OLCUM
        // Blok 356 ölçüm yuvası: ısıtma penceresinde ağ isteği sayımı (Release'te yok).
        SKIsitmaSayaci.ortak.say(.ag, "\(endpoint.method.rawValue) \(endpoint.path)")
        #endif
        var req = URLRequest(
            url: url,
            timeoutInterval: APIConfig.timeout
        )
        req.httpMethod = endpoint.method.rawValue
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("application/json", forHTTPHeaderField: "Accept")
        // Y-09 — sunucu içerik dili: uygulama dili her istekte beyan edilir.
        // pushLocale app_language okur (cihaz dili DEĞİL) — region=TR + dil=EN
        // telefonda içerik yanlış dilde gelmesin diye (Y-08 ile aynı kaynak).
        req.setValue(AppLocale.pushLocale(), forHTTPHeaderField: "Accept-Language")
        additionalHeaders.forEach { req.setValue($1, forHTTPHeaderField: $0) }

        if let body = body {
            do { req.httpBody = try APIClient.encoder.encode(body) } catch {
                return Fail(error: APIError.unknown(error))
                    .eraseToAnyPublisher()
            }
        }

        // Plan §40 — Backend hıçkırığı (transient timeout / 5xx) durumunda
        // tek defa otomatik retry. Sadece GET için (idempotent); mutating
        // method'lar (POST/PUT/PATCH/DELETE) double-action yapmasın diye
        // retry edilmez. 800ms gecikmeyle 1 retry — kullanıcı bekleme
        // hissi kabul edilebilir, transient %5-10 timeout'u absorbe eder.
        let isIdempotent = endpoint.method == .GET
        let basePublisher = APIClient.execute(
            session: self.session,
            request: req,
            responseType: ResponseBody.self,
        )

        let pipeline: AnyPublisher<ResponseBody, APIError> = isIdempotent
            ? basePublisher
                .catch { error -> AnyPublisher<ResponseBody, APIError> in
                    guard APIClient.isRetriableTransient(error) else {
                        return Fail(error: error).eraseToAnyPublisher()
                    }
                    return Just(())
                        .setFailureType(to: APIError.self)
                        .delay(for: .milliseconds(800), scheduler: DispatchQueue.global())
                        .flatMap { _ in
                            APIClient.execute(
                                session: self.session,
                                request: req,
                                responseType: ResponseBody.self,
                            )
                        }
                        .eraseToAnyPublisher()
                }
                .eraseToAnyPublisher()
            : basePublisher

        return pipeline
    }

    /// Tek bir HTTP request → response → decode pipeline. send() içinden
    /// hem ilk attempt hem retry attempt için reuse edilir.
    private static func execute<ResponseBody: Decodable>(
        session: URLSession,
        request: URLRequest,
        responseType: ResponseBody.Type,
    ) -> AnyPublisher<ResponseBody, APIError> {
        session.dataTaskPublisher(for: request)
            .mapError { APIError.network($0) }
            .tryMap { output -> Data in
                guard let http = output.response as? HTTPURLResponse else {
                    throw APIError.emptyResponse
                }
                guard (200..<300).contains(http.statusCode) else {
                    let msg = String(data: output.data, encoding: .utf8)
                    #if DEBUG
                    print("🚨 BACKEND API ERROR 🚨 Status: \(http.statusCode)")
                    #endif
                    #if DEBUG
                    print("🚨 URL: \(http.url?.absoluteString ?? "Unknown URL")")
                    #endif
                    #if DEBUG
                    print("🚨 PAYLOAD: \(msg ?? "No payload")")
                    #endif
                    throw APIError.server(status: http.statusCode, message: msg)
                }
                if http.statusCode == 204 || output.data.isEmpty {
                    if ResponseBody.self == EmptyResponseBody.self {
                        return Data("{}".utf8)
                    }
                }
                return output.data
            }
            .mapError { $0 as? APIError ?? APIError.unknown($0) }
            .decode(type: ResponseBody.self, decoder: APIClient.decoder)
            .mapError { error in
                if let api = error as? APIError { return api }
                if let dec = error as? DecodingError {
                    return .decoding(dec)
                }
                return .unknown(error)
            }
            .eraseToAnyPublisher()
    }

    /// Retriable transient: yalnız network timeout veya 5xx server hatası.
    /// 4xx (auth, validation, not-found) retry edilmez — semantik hatadır.
    /// Decoding hatası retry edilmez — payload deterministically bozuk.
    private static func isRetriableTransient(_ error: APIError) -> Bool {
        switch error {
        case .network(let urlErr):
            return urlErr.code == .timedOut
                || urlErr.code == .networkConnectionLost
                || urlErr.code == .cannotConnectToHost
        case .server(let status, _):
            return (500..<600).contains(status)
        default:
            return false
        }
    }
}
