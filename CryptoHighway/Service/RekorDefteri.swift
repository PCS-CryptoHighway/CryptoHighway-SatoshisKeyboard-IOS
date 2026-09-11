//
//  RekorDefteri.swift
//  CryptoHighway
//
//  TÜM-ZAMANLAR REKORU TAŞINIR — 20.46 (2026-09-06)
//  ================================================
//  20.33 rekoru HESABA bağladı (cihazda hesap değişince yerel izler silinir)
//  ama TAŞINABİLİR yapmadı: rekor hâlâ `UserDefaults`ta yaşıyordu. Telefon
//  değişince, uygulama silinip kurulunca ya da ikinci cihazdan girilince
//  oyuncunun tüm-zamanlar zinciri GELMİYORDU. Zorluk mülkiyet kanıtıdır
//  (TME öğretisi) — mülk taşınabilmelidir.
//
//  ═══ NE YAPAR ════════════════════════════════════════════════════════════
//  Girişten sonra BİR KEZ:
//    1. `GET /users/me/records` — hesabın sunucudaki rekorları.
//    2. Yerel değerle KARŞILAŞTIR: `max(yerel, sunucu)` yerele yazılır
//       (yeni cihazda rekor GELİR).
//    3. Yerel DAHA BÜYÜKSE (20.46 öncesi kazanılmış rekor) `POST
//       /users/me/records/seed` ile bir kez taşınır. Sunucu yalnız YÜKSELTİR
//       (`GREATEST`) ve `client` damgalar.
//
//  ⚠ REKOR DÜŞMEZ: hiçbir dalda yerel değer küçültülmez. Sunucu boş dönerse
//    (yeni hesap, ağ yok) yerel değer OLDUĞU GİBİ kalır — "sunucu boş" ile
//    "rekor yok" aynı şey değildir ([[feedback_vakum_basari]]).
//
//  ⚠ EKONOMİYE DOKUNMAZ: bu sayı ödül/fiyat/sıralama üretmez. Sıralama
//    sunucunun kendi çiğ APS'sidir ve DEĞİŞMEDİ. Rekor satılmaz.
//
//  ⚠ LFA MEKANİĞİ DONUK: `lfaPeakCombo` yazıcı sayısı (2) DEĞİŞMEZ — bu
//    dosya bir TOHUMLAYICIdır, oyun içi yazıcı değildir
//    (`combo_merdiveni_sicili_guard` + `lfa_oturum_zirvesi_guard` yerinde).
//
import Combine
import Foundation

enum RekorDefteri {

    /// Sunucu anahtarı → cihaz anahtarı. Kapalı küme; sunucudaki
    /// `REKOR_ANAHTARLARI` ile birebir.
    static let esleme: [String: String] = [
        "lfa.peakCombo": "lfaPeakCombo",
        "lfa.bestScore": "lfaAllTimeBestScore",
        // 20.48 — TÖREN ÇAPALARI. Oyuncuya açık bir "İLK" beyanı yapan iki
        // tören ("THE FIRST FALL" / "THE FIRST EDGE") cihaz-yerel işaretleniyordu:
        // sil/yeniden kur ya da ikinci cihaz → aynı cümle İKİNCİ KEZ. Bir "ilk"
        // iki kez söylenirse yalan olur. Değer 0→1 ve geri dönmez.
        // ⚠ Tören YEREL bayrağı okumaya DEVAM eder (çevrimdışı ilk likidasyonda
        // susmasın — sunucu yalnız TOHUMLAR; şema mührünün kendi uyarısı).
        "ceremony.firstFall": "hasSeenFirstLiquidation",
        "ceremony.firstEdge": "hasSeenFirstTriumph",
    ]

    /// 🔴 TEK YÖNLÜ ANAHTARLAR — sunucudan İNER, cihazdan ÇIKMAZ.
    ///
    /// `esleme`deki her anahtar İKİ yönlüdür: yerel değer sunucudakinden
    /// büyükse `seed` ucuyla YUKARI taşınır. O yol 20.46'da bilerek açıldı ve
    /// gerekçesi ÖLÇÜLEN rekorlar içindi (zirve combo, en iyi skor) — aksi
    /// hâlde mevcut her oyuncunun geçmişi silinirdi.
    ///
    /// `vow.bareChain` bir ölçüm değil bir YEMİNDİR: tek kanıtı sunucunun koşu
    /// boyunca gördüğüdür ("Nothing to declare"). `esleme`ye konsaydı çentik
    /// bir `UserDefaults` satırı yazılarak alınabilirdi — zorluk yaşanarak
    /// değil BEYAN EDİLEREK kazanılmış olurdu.
    ///
    /// ⚠ ASIL KAPI SUNUCUDA: `user-record.service.ts` → `SUNUCU_MUHURLU`,
    ///   `source='client'` yazımını ATIYOR. Buradaki ayrım o kapının aynası;
    ///   istemci tarafı tek başına bir güvenlik sınırı değildir.
    static let sadeceInen: [String: String] = [
        "vow.bareChain": "vowBareChain",
    ]

    private static let client = APIClient()
    private static var cancellables = Set<AnyCancellable>()
    /// Oturum başına tek atış — `evaluate` her token yenilemesinde koşar.
    private static var esitlenenUid: String?

    struct RekorYaniti: Decodable { let records: [String: String] }

    /// Girişten sonra çağrılır. Aynı uid için ikinci kez koşmaz.
    static func esitle(uid: String) {
        guard esitlenenUid != uid else { return }
        esitlenenUid = uid

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<RekorYaniti, Error> in
                let endpoint = Endpoint(path: "/users/me/records", method: .GET)
                return client.send(
                    endpoint,
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { sonuc in
                if case .failure = sonuc {
                    // Sessiz düş AMA yerel rekor BOZULMAZ: bir sonraki girişte
                    // yeniden denenir (tek-atış bayrağı uid başına).
                    esitlenenUid = nil
                }
            } receiveValue: { yanit in
                tohumla(sunucudan: yanit.records)
            }
            .store(in: &cancellables)
    }

    /// `max(yerel, sunucu)` — iki yönlü, ikisi de yalnız YÜKSELTİR.
    private static func tohumla(sunucudan: [String: String]) {
        let d = UserDefaults.standard
        var tasinacak: [String: String] = [:]

        // ⚠ YERELE YAZIM TEK YERDE. İlk yazımda tek yönlü anahtarlar için
        //   İKİNCİ bir döngü açılmıştı ve `rekor_defteri_guard` onu yakaladı:
        //   iki yazım yeri iki kural demektir ve biri bir gün diğerinden
        //   ayrışır. Tek yönlülük bir YAZIM farkı değil bir TAŞIMA farkıdır —
        //   ayrım `tasinacak` dalında yaşar, `d.set` dalında değil.
        let tumEsleme = esleme.merging(sadeceInen, uniquingKeysWith: { a, _ in a })
        for (sunucuAnahtari, cihazAnahtari) in tumEsleme {
            let yerel = d.integer(forKey: cihazAnahtari)
            let sunucu = Int(sunucudan[sunucuAnahtari] ?? "") ?? 0
            if sunucu > yerel {
                d.set(sunucu, forKey: cihazAnahtari)   // yeni cihaz: rekor GELDİ
            } else if yerel > sunucu, yerel > 0, sadeceInen[sunucuAnahtari] == nil {
                tasinacak[sunucuAnahtari] = String(yerel)  // eski rekor: TAŞINIR
            }
        }

        guard !tasinacak.isEmpty else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<RekorYaniti, Error> in
                let endpoint = Endpoint(path: "/users/me/records/seed", method: .POST)
                return client.send(
                    endpoint,
                    body: tasinacak,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    /// Bir çapa YEREL olarak yazıldığı ANDA sunucuya taşır (20.48).
    /// Girişteki tohumlamayı beklemek, aynı gün ikinci cihazdan girildiğinde
    /// töreni yine ikinci kez oynatırdı. Sunucu yalnız YÜKSELTİR; ağ yoksa
    /// sessizce düşer ve bir sonraki girişin tohumlaması TAŞIR (kayıp yok).
    static func bildir(cihazAnahtari: String) {
        // Tek yönlü anahtar YUKARI gönderilmez — `esleme`de zaten yok, ama
        // kapı ADIYLA yazılı dursun: sessiz bir yokluk bir kural değildir.
        guard !sadeceInen.values.contains(cihazAnahtari) else { return }
        guard let sunucuAnahtari = esleme.first(where: { $0.value == cihazAnahtari })?.key else {
            return  // kapalı küme dışı → gönderilmez
        }
        let deger = UserDefaults.standard.integer(forKey: cihazAnahtari)
        guard deger > 0 else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<RekorYaniti, Error> in
                let endpoint = Endpoint(path: "/users/me/records/seed", method: .POST)
                return client.send(
                    endpoint,
                    body: [sunucuAnahtari: String(deger)],
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    /// Hesap değiştiğinde tek-atış bayrağı sıfırlanır (20.33 ile birlikte
    /// çalışır: yeni hesap KENDİ rekorunu çeker, öncekininkini değil).
    static func sifirla() {
        esitlenenUid = nil
    }
}
