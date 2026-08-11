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
//  trade_submit, trade_filled, purchase_success, purchase_fail.
//  Yenileri eklerken backend zod regex'ine uy (/^[a-z][a-z0-9_]*$/).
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
    private let installId: String = {
        let key = "chw.analytics.installId"
        if let existing = UserDefaults.standard.string(forKey: key), !existing.isEmpty {
            return existing
        }
        let fresh = UUID().uuidString
        UserDefaults.standard.set(fresh, forKey: key)
        return fresh
    }()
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
                if case .failure = completion {
                    // Kaybetme: başarısız batch'i kuyruğun önüne geri koy.
                    self.buffer.insert(contentsOf: batch, at: 0)
                    // Taşmayı sınırla (offline uzarsa en eskiler düşer).
                    if self.buffer.count > 500 {
                        self.buffer.removeLast(self.buffer.count - 500)
                    }
                    // Çevrimdışı uzayabilir ve uygulama bu arada öldürülebilir.
                    self.persistPending()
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
