//
//  AuthTelemetry.swift
//  CryptoHighway
//
//  AUTH HUNİSİ — İSTEMCİ TARAFI GÖRÜNÜRLÜK. HATA GÖNDERİM NOKTASI.
//
//  KARDEŞ HAT (2026-08-06): `FunnelTelemetry.swift` — aynı uç, aynı zarf,
//  aynı gizlilik kapısı, AYRI kuyruk. O hat İLERLEMEYİ taşır (app_launch,
//  auth_step enter/ok, reached_game, lfa_session_*, unclean_shutdown); bu
//  dosya BAŞARISIZLIĞI taşır. Ayrı kuyruk kasıtlıdır: huni trafiği bu
//  dosyanın nadir ve pahalı auth_fail kayıtlarını kuyruktan atamaz.
//
//  NEDEN VAR: 2026-08-05 canlı teşhisi — bir kullanıcı kayıt olmayı denedi ve
//  HATA aldı; sunucu loglarında (5000 satır) test IP'si dışında TEK BİR auth
//  isteği yoktu. Yani hata istemcide ya da bağlantıda öldü ve BİZ GÖREMEDİK.
//  Google/X çıtasında her başarısız kayıt denemesi ölçülür; bugüne dek bu
//  uygulamada auth hunisinden sunucuya raporlanan hata sayısı SIFIRDI.
//
//  NEDEN /analytics/events DEĞİL: o uç authenticator'ın ARKASINDA
//  (CryptoHighwayServer/src/app.ts:184; analytics.route.ts:52 → userId yoksa
//  401) ve AnalyticsManager buffer'ı yalnız BELLEKTE. Oturum açamamış — yani
//  tam da görmek istediğimiz — kullanıcıdan yapısal olarak hiç event gelmez.
//
//  KANAL: POST /logs/error — backend'de HAZIR ve PUBLIC. app.ts:141'de
//  mount ediliyor, `app.use(authenticator)` app.ts:174'te; yani token
//  İSTEMEZ. Şema `.strict()` (ui-log.schema.ts:3-16): yalnız
//  message / stack / url / userAgent / appVersion / locale / meta / userId
//  anahtarları kabul edilir, fazlası 400 döner.
//
//  ────────────────────────────────────────────────────────────────────────
//  GİZLİLİK SÖZLEŞMESİ — DEĞİŞMEZ
//
//  GÖNDERİLİR : olay adı, huni adımı, hata kodu/sınıfı, HTTP status,
//               sağlayıcı (password/google/apple), app sürümü + build,
//               iOS sürümü, dil, çevrimiçi/çevrimdışı, anonim kurulum kimliği,
//               ve ORTAM BAYRAKLARI: `sim` (simülatör mü) + `dbg` (Debug
//               derleme mi). İkisi de DERLEME ZAMANI sabitidir — cihazdan
//               ya da kullanıcıdan okunan hiçbir şey taşımazlar, kişiye
//               bağlanamazlar ve beyan kapsamını GENİŞLETMEZLER.
//               (2026-08-21'de listeye eklendi; alanlar daha önce yalnız
//                FunnelTelemetry'nin bir bloğunda vardı ve bu sözleşme
//                onları hiç anmıyordu — belge kodun gerisinde kalmıştı.)
//
//  GÖNDERİLMEZ: e-posta, şifre, kullanıcı adı, isim, doğum tarihi, avatar
//               URL'i, Firebase uid, ID token, OTP kodu, reset token, sunucu
//               ham gövdesi, hata mesajı metni (localizedDescription),
//               IDFA/IDFV, konum, kişiler, cihaz seri/model kimliği.
//
//  `userId` alanı BİLEREK hiç yazılmaz ve istek Authorization header'ı
//  TAŞIMAZ → sunucu tarafında da uid null kalır (ui-log.service.ts:19:
//  `finalUserId = requestUserId || userId || null`). Böylece kayıt tamamen
//  anonimdir; kişiye bağlanamaz.
//
//  Kurulum kimliği (install_id): UserDefaults'ta duran rastgele UUID.
//  Reklam kimliği DEĞİL, cihaz kimliği DEĞİL (IDFV/IDFA kullanılmaz);
//  uygulama silinince kaybolur. Amacı yalnız "aynı cihazda 5 kez denedi mi"
//  sorusunu cevaplamak. UserDefaults erişimi PrivacyInfo.xcprivacy'de
//  zaten beyanlı (CA92.1).
//
//  Beyan uyumu: PrivacyInfo.xcprivacy'ye NSPrivacyCollectedDataTypeOther-
//  DiagnosticData (Linked: false — bu kanal hiçbir kullanıcı kimliği
//  taşımaz) ve NSPrivacyCollectedDataTypeDeviceID eklendi. DeviceID tipi
//  Linked: TRUE beyan edilir; çünkü aynı tipin ikinci kullanımı olan push
//  jetonu hesaba bağlıdır — install_id'nin kendisi bağlı değildir, ama
//  tip düzeyinde sıkı olanı beyan etmek dürüst olandır. Tracking her ikisinde
//  de false. Gizlilik politikasının anonim tanı akışını AÇIKÇA anlatan
//  cümlesi de eklendi (privacy-policy.html + PrivacyPolicySheet EN/TR).
//  ────────────────────────────────────────────────────────────────────────
//
//  DAYANIKLILIK: hata çoğu zaman TAM DA ÇEVRİMDIŞIYKEN olur. Bu yüzden
//  rapor önce diske (UserDefaults, en fazla 20 kayıt) yazılır, sonra
//  gönderilmeye çalışılır; gönderilemezse kuyrukta kalır ve uygulama öne
//  geldiğinde tekrar denenir. Raporlamanın KENDİ hatası asla raporlanmaz
//  (özyineleme yasağı).
//

import Foundation
import UIKit

/// Auth hunisinin adımları. Sunucuda `meta.step` olarak görünür.
enum AuthStep: String {
    case sendVerificationCode = "send_verification_code"
    case confirmVerificationCode = "confirm_verification_code"
    case checkUsername = "check_username"
    case firebaseSignUp = "firebase_signup"
    case firebaseSignIn = "firebase_signin"
    case createUser = "create_user"
    case getAuthUser = "get_auth_user"
    case oauth = "oauth"
    case resetPassword = "reset_password"
    case avatarList = "avatar_list"
    case idToken = "id_token"
    case gateWatchdog = "gate_watchdog"
    case notificationPermission = "notification_permission"
    case signOut = "sign_out"
    case apnsRegister = "apns_register"
    /// 🔴 MİSAFİR YOLU (2026-08-17) — külliyatın 21-dokunuşluk duvara verdiği
    /// KENDİ cevabı hunide GÖRÜNMÜYORDU: `GuestEntryView` ve `GuestSession`
    /// içinde tek bir telemetri çağrısı yoktu.
    ///
    /// Bedeli ölçüldü: ilk-60sn raporu *"%15 çekirdeğe ulaşıyor, hedefin
    /// ~50 sn'si onboarding+auth'ta"* diyor — ama misafir yolu auth'un
    /// ÇOĞUNU atlıyor. İki tamamen farklı yol AYNI kovaya düşüyordu, yani
    /// "misafir gerçekten hızlı mı" sorusu (duvarın en pahalı kararı)
    /// CEVAPLANAMIYORDU. Prod: 36 kullanıcının 7'si `anonymous`, son 12
    /// kaydın 6'sı — yol canlı ve KULLANILIYOR, ama ölçüsüz.
    case guestBootstrap = "guest_bootstrap"
    /// SIWA grant iptali hesap silmede (2026-09-05, HAT ⑯ · 18.9) — taze kod +
    /// `revokeToken`; `enter`/`ok` huniye, düşüş `auth_fail` (asama=yetki|revoke).
    case siwaRevoke = "siwa_revoke"
    /// Hesap silme (2026-09-05, HAT ⑯): prod'da silinen hesap sayısı ÖLÇÜLEMİYORDU
    /// (huni 20 olay adının hiçbiri silme değildi) — `enter` tuşta, `ok` Firebase
    /// hesabı gittiğinde.
    case accountDelete = "account_delete"
}

final class AuthTelemetry {
    static let shared = AuthTelemetry()

    // MARK: - Sabitler

    private static let path = "/logs/error"
    private static let queueKey = "chw.authTelemetry.pending"
    private static let installIdKey = "chw.installId"
    private static let maxQueued = 20
    /// 🔴 DENETİM IAP-RESTORE F2+F3 (2026-09-28): süreç-ömrü sayacı
    /// (`maxPerSession = 30`) gitti — uzun açık süreç bu hattı da susturuyordu.
    /// Kayan pencere: 10 dakikada en çok 30, ardışık gönderim arası ≥ 6 sn
    /// (dakikada ≤ 10; Funnel'ın 20'siyle toplam 30 = sunucu cihaz kovası).
    private static let gonderimPencere: TimeInterval = 600
    private static let gonderimTavan = 30
    private static let gonderimAralik: TimeInterval = 6
    /// `/logs/error` cihaz kovasının başlığı — sunucu `UI_LOG_INSTALL_HEADER`
    /// (ui-log.route.ts) ile aynı ad; iki telemetri hattı da bunu yazar.
    static let installIdBasligi = "X-Install-Id"

    // MARK: - Durum (hepsi `worker` üzerinde)

    private let worker = DispatchQueue(label: "app.cryptohighway.authTelemetry", qos: .utility)
    private let defaults = UserDefaults.standard
    private var gonderimKurali = TelemetriGonderimKurali(
        pencere: AuthTelemetry.gonderimPencere,
        tavan: AuthTelemetry.gonderimTavan,
        aralik: AuthTelemetry.gonderimAralik)
    private var bosaltmaKuruldu = false
    private var isFlushing = false

    private init() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.flush()
        }
    }

    // MARK: - Gövde

    /// `.strict()` şemasıyla BİREBİR: fazladan anahtar 400 döndürür.
    /// Optional alanlar nil ise Swift `encodeIfPresent` üretir → anahtar
    /// gövdeye hiç girmez. `stack`, `url` ve `userId` BİLEREK yok.
    private struct Envelope: Codable {
        let message: String
        let appVersion: String?
        let locale: String?
        let userAgent: String?
        let meta: [String: String]
    }

    // MARK: - Genel API

    /// Bir `Error`'ı sınıflandırıp raporlar. Kullanıcı iptali (OAuth sheet'ini
    /// kapatmak) HATA DEĞİLDİR — sessizce atlanır.
    func report(
        _ step: AuthStep,
        error: Error,
        provider: String? = nil,
        extra: [String: String] = [:]
    ) {
        guard !AuthTelemetry.isUserCancellation(error) else {
            // İPTAL DE BİR SONUÇTUR. Buraya kadar `auth_fail` yazılmıyordu
            // (doğru: iptal arıza değil) ama huniye de HİÇBİR ŞEY yazılmıyordu
            // ve adım `enter`de asılı kalıyordu. Vazgeçen oyuncu ile düşen
            // giriş aynı sessizliğe düşerse ikisi de görünmez olur.
            FunnelTelemetry.shared.authStep(step, .cancel, provider: provider)
            return
        }
        let classified = AuthTelemetry.classify(error)
        report(
            step,
            code: classified.code,
            status: classified.status,
            provider: provider,
            extra: extra
        )
    }

    /// Sınıflandırılmış kodla raporlar. `code` DAİMA sabit bir sözlükten
    /// gelir; serbest metin / sunucu gövdesi / kullanıcı verisi GEÇMEZ.
    func report(
        _ step: AuthStep,
        code: String,
        status: Int? = nil,
        provider: String? = nil,
        extra: [String: String] = [:]
    ) {
        let safeCode = AuthTelemetry.sanitize(code)
        // HUNİYİ KAPAT. Her gerçek hata bu fonksiyondan geçer (sekiz giriş
        // fonksiyonunun sekizinde de çağrılıyor — ölçüldü), bu yüzden sonuç
        // BURAYA yazılır: dağınık `catch` bloklarına serpiştirilen emisyon
        // unutulabilir, boğaz noktası unutulamaz.
        FunnelTelemetry.shared.authStep(step, .fail, provider: provider)
        var meta: [String: String] = [
            "event": "auth_fail",
            "step": step.rawValue,
            "code": safeCode,
            "platform": "ios",
            "os": AuthTelemetry.osVersion,
            "online": NetworkMonitor.shared.isConnected ? "1" : "0",
            "build": AuthTelemetry.appBuild ?? "?",
        ]
        // Ortam bayrakları TEK KAYNAKTAN — bu blok onları hiç koymuyordu ve
        // auth olayları (auth_step/auth_fail) sınıflandırılamıyordu.
        meta.merge(AuthTelemetry.ortamBayraklari) { mevcut, _ in mevcut }
        // 2026-09-05 (HAT ⑮): `sid` + `t` — 296 auth_fail satırının 0'ı oturum
        // zaman eksenine oturuyordu; hata hangi denemeden sonra geldi okunamıyordu.
        meta.merge(FunnelTelemetry.shared.oturumEki()) { mevcut, _ in mevcut }
        if let status { meta["http_status"] = String(status) }
        if let provider { meta["provider"] = AuthTelemetry.sanitize(provider) }
        // `extra` DIŞARIDAN gelir; burada karakter değiştirme YAPILMAZ.
        // Değiştirseydik "ad@ornek.com" → "ad_ornek.com" olur, yani tam
        // tanımlanabilir bir e-posta tele çıkardı. Kural: güvenli sözlüğe
        // uymayan çift SESSİZCE DÜŞÜRÜLÜR, kırpılıp gönderilmez.
        for (key, value) in extra {
            guard let safeKey = AuthTelemetry.acceptToken(key),
                let safeValue = AuthTelemetry.acceptToken(value)
            else { continue }
            meta[safeKey] = safeValue
        }

        worker.async { [weak self] in
            guard let self else { return }
            meta["install_id"] = self.installId

            let envelope = Envelope(
                message: "auth_fail step=\(step.rawValue) code=\(safeCode)",
                appVersion: AuthTelemetry.appVersion,
                locale: Locale.current.identifier,
                userAgent: AuthTelemetry.userAgent,
                meta: meta
            )
            self.enqueue(envelope)
            self.drain()
        }
    }

    /// Uygulama öne geldiğinde bekleyen raporları tekrar dener.
    func flush() {
        worker.async { [weak self] in self?.drain() }
    }

    // MARK: - Kuyruk (worker üzerinde)

    private func enqueue(_ envelope: Envelope) {
        guard let data = try? JSONEncoder().encode(envelope) else { return }
        var pending = defaults.array(forKey: Self.queueKey) as? [Data] ?? []
        pending.append(data)
        if pending.count > Self.maxQueued {
            pending.removeFirst(pending.count - Self.maxQueued)
        }
        defaults.set(pending, forKey: Self.queueKey)
    }

    private func drain() {
        guard !isFlushing else { return }
        // F2+F3: kayan pencere + aralık; bekleme gerekiyorsa boşaltma kendini
        // o süre sonra yeniden kurar (yeni bir olayı beklemez).
        let bekle = gonderimKurali.bekleme(simdi: ProcessInfo.processInfo.systemUptime)
        if bekle > 0 {
            guard !bosaltmaKuruldu else { return }
            bosaltmaKuruldu = true
            worker.asyncAfter(deadline: .now() + bekle) { [weak self] in
                self?.bosaltmaKuruldu = false
                self?.drain()
            }
            return
        }
        let pending = defaults.array(forKey: Self.queueKey) as? [Data] ?? []
        guard let next = pending.first else { return }

        isFlushing = true
        send(next) { [weak self] ok in
            guard let self else { return }
            self.worker.async {
                self.isFlushing = false
                guard ok else { return }  // ağ yok → kuyrukta kalsın, sonra denenir
                self.gonderimKurali.kaydet(simdi: ProcessInfo.processInfo.systemUptime)
                var current = self.defaults.array(forKey: Self.queueKey) as? [Data] ?? []
                if !current.isEmpty { current.removeFirst() }
                self.defaults.set(current, forKey: Self.queueKey)
                if !current.isEmpty { self.drain() }
            }
        }
    }

    /// Ham `URLSession` — BİLEREK `APIClient` değil: bu yol asla Authorization
    /// header'ı taşımamalı ve raporlamanın kendi hatası hiçbir yere akmamalı
    /// (özyineleme yasağı). `APIConfig` tek base-URL kaynağı olarak korunur.
    private func send(_ body: Data, completion: @escaping (Bool) -> Void) {
        // API adresi yok (OFFLINE derleme): gönderilmedi = kuyrukta kalır.
        guard let taban = APIConfig.adres else { return completion(false) }
        var request = URLRequest(
            url: taban.appendingPathComponent(Self.path),
            timeoutInterval: APIConfig.timeout
        )
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        // F1 (2026-09-28): cihaz kovası başlığı — yoksa sunucu IP'ye düşer ve
        // aynı ağdaki her cihaz tek 30/dk kovayı paylaşır (TF 2008 429'u).
        request.setValue(Self.installId, forHTTPHeaderField: Self.installIdBasligi)
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { _, response, error in
            if error != nil { return completion(false) }
            guard let http = response as? HTTPURLResponse else {
                return completion(false)
            }
            // 4xx = gövde/şema hatası; tekrar denemek sonsuza kadar takılır.
            // Kuyruktan düşür (başarı sayılır), 5xx'te tekrar dene.
            // 429 İSTİSNADIR (2026-08-06 düzeltmesi): "şu an fazlasın" demek
            // "bu kaydı at" demek değildir. Paylaşımlı IP kalkanı
            // (app.ts networkShieldLimiter) aynı NAT'taki başka bir kullanıcı
            // yüzünden 429 döndürebilir; o an raporu düşürmek tam da görmek
            // istediğimiz auth hatasını sessizce yok ederdi.
            completion(http.statusCode < 500 && http.statusCode != 429)
        }.resume()
    }

    /// Kurulum kimliğinin TEK üretim noktası. 2026-08-06 — `FunnelTelemetry`
    /// ikinci bir hat olarak aynı kimliği okuyor; iki hat ayrı thread'lerde
    /// "yoksa üret" yapsaydı ilk açılışta İKİ farklı UUID doğabilir ve aynı
    /// kurulumun olayları iki kimliğe bölünürdü. Kilit bunu imkânsız kılar.
    private static let installIdLock = NSLock()

    static var installId: String {
        installIdLock.lock()
        defer { installIdLock.unlock() }
        let defaults = UserDefaults.standard
        if let existing = defaults.string(forKey: installIdKey), !existing.isEmpty {
            return existing
        }
        let fresh = UUID().uuidString
        defaults.set(fresh, forKey: installIdKey)
        return fresh
    }

    private var installId: String { AuthTelemetry.installId }

    // MARK: - Sınıflandırma

    /// Hatayı SABİT bir kod dizesine indirger. Buradan asla serbest metin
    /// çıkmaz: `localizedDescription` hiçbir dalda okunmaz (sunucu mesajı
    /// kullanıcı e-postasını yankılayabilir).
    static func classify(_ error: Error) -> (code: String, status: Int?) {
        if let api = error as? APIError {
            switch api {
            case .invalidURL:
                return ("client.invalid_url", nil)
            case .network(let urlError):
                return ("urlerror.\(urlError.errorCode)", nil)
            case .server(let status, let message):
                if let backendCode = backendCode(from: message) {
                    return ("backend.\(backendCode)", status)
                }
                return ("http.\(status)", status)
            case .decoding:
                return ("client.decoding", nil)
            case .emptyResponse:
                return ("client.empty_response", nil)
            case .unknown(let inner):
                return classify(inner)
            }
        }

        let ns = error as NSError
        switch ns.domain {
        case "FIRAuthErrorDomain":
            return ("firebase.\(ns.code)", nil)
        case NSURLErrorDomain:
            return ("urlerror.\(ns.code)", nil)
        case googleSignInDomain:
            return ("gid.\(ns.code)", nil)
        case appleAuthDomain:
            return ("apple.\(ns.code)", nil)
        case webAuthDomain:
            return ("webauth.\(ns.code)", nil)
        default:
            return (sanitize("\(ns.domain).\(ns.code)"), nil)
        }
    }

    /// Sunucu gövdesinden YALNIZ `code` alanı okunur (VALIDATION_ERROR gibi
    /// sabit bir enum). Mesaj metni okunmaz.
    private static func backendCode(from message: String?) -> String? {
        guard let message,
            let data = message.data(using: .utf8),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let code = json["code"] as? String
        else { return nil }
        return sanitize(code)
    }

    // MARK: - Kullanıcı iptali

    private static let googleSignInDomain = "com.google.GIDSignIn"
    private static let appleAuthDomain = "com.apple.AuthenticationServices.AuthorizationError"
    private static let webAuthDomain = "com.apple.AuthenticationServices.WebAuthenticationSession"

    /// OAuth sheet'ini kapatmak HATA DEĞİLDİR. Bugün kullanıcı iptal edince
    /// "Sign-Up Failed / The user canceled the sign-in flow." alert'i
    /// görüyordu — kendi kararı ona arıza gibi gösteriliyordu.
    static func isUserCancellation(_ error: Error) -> Bool {
        let ns = error as NSError
        if ns.domain == googleSignInDomain, ns.code == -5 { return true }
        if ns.domain == appleAuthDomain, ns.code == 1001 { return true }
        if ns.domain == webAuthDomain, ns.code == 1 { return true }
        if ns.domain == NSURLErrorDomain, ns.code == NSURLErrorCancelled { return true }
        return false
    }

    // MARK: - Ortam

    static let appVersion =
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    static let appBuild = Bundle.main.infoDictionary?["CFBundleVersion"] as? String

    static let osVersion: String = {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        return "\(v.majorVersion).\(v.minorVersion).\(v.patchVersion)"
    }()

    /// Cihaz kimliği DEĞİL — yalnız uygulama + platform sürümü.
    static let userAgent: String = {
        "CryptoHighway/\(appVersion ?? "?") (\(appBuild ?? "?"); iOS \(osVersion))"
    }()

    static let isSimulator: Bool = {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }()

    static let isDebugBuild: Bool = {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }()

    /// ORTAM BAYRAKLARI — her telemetri gönderiminde AYNI, tek kaynaktan.
    ///
    /// 🔴 NEDEN TEK KAYNAK (2026-08-21, prod ölçümü): bu iki bayrak
    /// `FunnelTelemetry`nin **yalnız bir** meta bloğunda vardı; diğer iki
    /// gönderim yolu (`enqueueSynchronously` = ÇÖKME yolu, ve `AuthTelemetry`
    /// = auth olayları) onları hiç koymuyordu. Sonucu ölçüldü:
    /// bayrak build 246'da doğduğu hâlde **build 246-250'de 340 satır
    /// bayraksız** gitti — ve aynı olay hem bayraklı hem bayraksız görünüyordu
    /// (`app_launch`: 130 bayraklı / 15 bayraksız).
    ///
    /// Sunucu tarafında bedeli somut: aktivasyon oranının paydasının **%83'ü**
    /// "simülatör mü gerçek cihaz mı" sorusuna cevap veremiyordu
    /// (`funnel.service.ts` → `unclassified.paydaKirliligiYuzde`).
    ///
    /// ⚠ İRONİ KAYDA GEÇER: `FunnelTelemetry`nin kendi yorumu tam da
    /// simülatörün `unclean_shutdown` kirliliğini anlatıyor — ama ÇÖKME
    /// yolunda bayrak yoktu. Kural yazılmış, tek yerde uygulanmıştı.
    static var ortamBayraklari: [String: String] {
        ["sim": isSimulator ? "1" : "0", "dbg": isDebugBuild ? "1" : "0", "dev": isDevKurulum ? "1" : "0"]
    }

    /// 🔴 `dev` — GELİŞTİRME KURULUMU, derleme yapılandırmasından BAĞIMSIZ (2026-09-05, 20.18).
    ///
    /// Ölçüldü: `dbg` derleme zamanında sabitlenir; `device-deploy.sh --release`
    /// Release derleyip geliştirme telefonuna kurunca `dbg=0` gider ve karne o
    /// telefonu "gerçek kullanıcı" sayar. Sonra `devicectl process terminate`
    /// uygulamayı ÖN PLANDA öldürür → temiz-kapanış bayrağı açık kalır → her
    /// deploy bir `unclean_shutdown` üretir. 30 günlük "gerçek cihaz %84
    /// temiz" manşetinin 43 kirlisinin 43'ü iki geliştirme telefonundandı;
    /// dış oyuncu 85 açılış / 1 kirli. Sayı doğruydu, ORTAM yanlıştı.
    ///
    /// İki kaynak, ikisi de kullanıcı verisi değil:
    ///  · Bu konteynerde BİR KEZ Debug build koştuysa `chw.devTouched` kalıcı
    ///    yazılır — sonraki Release deploy'lar da işaretli kalır (aynı install_id).
    ///  · `embedded.mobileprovision` varsa kurulum geliştirme/ad-hoc imzalıdır
    ///    (App Store / TestFlight paketlerinde bu dosya bulunmaz).
    /// Sunucu karnesi (K1') `dev=1`i geliştirme sayar; ayrıca pencerede bir
    /// kez bile dbg=1 yazan install'ın tüm satırlarını geliştirmeye alır.
    static let devTouchedKey = "chw.devTouched"
    static var isDevKurulum: Bool {
        let d = UserDefaults.standard
        if isDebugBuild && !d.bool(forKey: devTouchedKey) { d.set(true, forKey: devTouchedKey) }
        return d.bool(forKey: devTouchedKey) || isDevImzali
    }
    static let isDevImzali: Bool = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision") != nil

    /// BİZİM ürettiğimiz kod dizeleri için (hata alanları, sağlayıcı adı).
    /// Girdi zaten sabit sözlükten gelir; bu yalnız kaza güvenliğidir.
    static func sanitize(_ raw: String) -> String {
        let filtered = raw.unicodeScalars.map { scalar -> Character in
            let ok =
                CharacterSet.alphanumerics.contains(scalar)
                || scalar == "." || scalar == "_" || scalar == "-" || scalar == ":"
            return ok ? Character(scalar) : "_"
        }
        return String(filtered.prefix(64))
    }

    /// ÇAĞIRAN TARAFTAN gelen serbest anahtar/değerler için KAPI.
    /// (2026-08-06 — `FunnelTelemetry` de bu kapıdan geçer; PII kalkanı tek
    /// gerçek kaynak olarak burada kalır, iki hat için iki farklı kapı yok.)
    /// Temizlemez — KABUL EDER ya da REDDEDER. Karakter değiştirmek bir PII
    /// kalkanı değildir: bir e-posta "temizlendiğinde" hâlâ okunabilir kalır.
    /// Yalnız kısa, sözlüğe benzeyen jetonlar geçer; gerisi düşer.
    static func acceptToken(_ raw: String) -> String? {
        guard !raw.isEmpty, raw.count <= 32 else { return nil }
        let allowed = CharacterSet.alphanumerics
            .union(CharacterSet(charactersIn: "._-:"))
        guard raw.unicodeScalars.allSatisfy({ allowed.contains($0) }) else {
            return nil
        }
        // Nokta içeren uzun jetonlar alan adı/e-posta olabilir — sabit
        // kodlarımız (ör. "urlerror.-1009") kısa kalır.
        guard !(raw.contains(".") && raw.count > 24) else { return nil }
        return raw
    }
}
