//
//  SKM3Istemci.swift
//  CryptoHighway · Satoshi's Keyboard · M3 ekran servislerinin ORTAK köprüsü (I4-A)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `/sk/*` uçlarına kimlikli istek: Firebase bearer + `APIClient`. Şablon
//  `SKUyanisArcadeServisi` (M1-C5d); orada özel olan üç parça burada
//  paylaşılır ki Arcade ve Events (ve I4-B/C/D) aynı köprüyü çağırsın:
//   · `istek` — token + gönderim + ilk değer;
//   · `baglanti`   — servisin ÜÇ hâli: bilinmiyor · offline · hazır;
//   · ISO çözümü ve süre biçimi.
//
//  ═══ NEDEN ÜÇ HÂL ═════════════════════════════════════════════════════════
//  Plan §0.3: *"bağlantı yoksa OFFLINE"*. Adres yok · ağ yok · 5xx — hepsi
//  OFFLINE'dır ve dürüstçe öyle yazılır. Adres varken yerel oturum yoksa
//  (KARAR 93, Blok 240) oyuncu kanıtsızdır: hesap cümlesi, OFFLINE değil. 404 (bayrak
//  kapalı) bağlantı VARKEN gelir: ekran "NOT OPEN ON THIS SERVER" yazar
//  (`sk.m3.durum.kapali`, Blok 208), OFFLINE değil. 401 · 409
//  `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED` de bağlantı VARKEN
//  gelir: ekran onaylı hesap cümlesini yazar (`sk.paket.hata.hesap`,
//  Blok 210), ne OFFLINE ne "açık değil". Sunucu cevap verdi ama kayıt yoksa ekran KENDİ boş hâlini
//  yazar (`sk.m3.durum.bos`); iki hâl aynı şekle sahip olamaz.
//

import Combine
import FirebaseAuth
import Foundation

/// Bir M3 ekran servisinin hâli.
enum SKM3ServisHali: Equatable {
    /// Henüz sorulmadı.
    case bilinmiyor
    /// Adres · ağ yok — ekran OFFLINE yazar. Yerel oturum yoksa `hesap`
    /// işareti hesap cümlesini yazdırır (KARAR 93, Blok 240). Bayrak kapalıysa (404)
    /// sunucu cevap vermiştir: hâl yine `.offline` ama servisin `kapali`
    /// işareti ekrana "NOT OPEN ON THIS SERVER" yazdırır (Blok 208). Sunucu
    /// hesap istediyse (401 · 409/403 hesap kodu) `hesap` işareti onaylı
    /// hesap cümlesini yazdırır (Blok 210).
    case offline
    /// Sunucu cevap verdi; veri (boş da olabilir) ekranda.
    case hazir
}

enum SKM3Istemci {
    /// İstek atılabilir mi: adres VE yerel oturum (Firebase kullanıcısı) var.
    static var istenebilir: Bool {
        APIConfig.adres != nil && Auth.auth().currentUser != nil
    }

    /// İstek atılamıyorsa sebep oturum mu (KARAR 93, Blok 240): adres var ama
    /// yerel oturum (token) yok ⇒ oyuncu kanıtsız ⇒ onaylı hesap cümlesi
    /// (`sk.paket.hata.hesap`), OFFLINE DEĞİL. Yalnız adres yoksa OFFLINE.
    /// Terminal emsali (`SKTerminalServisi.yenile`).
    static var oturumsuz: Bool {
        APIConfig.adres != nil && Auth.auth().currentUser == nil
    }

    /// Kimlikli istek. Şablon `SKUyanisArcadeServisi.istek` birebir.
    static func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?, client: APIClient) async throws -> C {
        let token = try await ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        return try await ilkDeger(client.send(e, body: govde,
                                              additionalHeaders: ["Authorization": "Bearer \(token)"]))
    }

    static func al<C: Decodable>(_ yol: String, sorgu: [URLQueryItem] = [], client: APIClient) async throws -> C {
        var e = Endpoint(path: yol, method: .GET)
        e.queryItems = sorgu
        return try await istek(e, govde: Optional<EmptyRequestBody>.none, client: client)
    }

    static func gonder<B: Encodable, C: Decodable>(_ yol: String, govde: B, client: APIClient) async throws -> C {
        try await istek(Endpoint(path: yol, method: .POST), govde: govde, client: client)
    }

    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }

    // ── Zaman ────────────────────────────────────────────────────────────

    private static let isoKesirli: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let isoDuz: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// Sunucunun ISO anı (kesirli saniyeli ya da düz).
    static func an(_ s: String?) -> Date? {
        guard let s else { return nil }
        return isoKesirli.date(from: s) ?? isoDuz.date(from: s)
    }

    private static let utcSaat: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "HH:mm"
        return f
    }()

    /// "21:00" (UTC) — çözüm anı için.
    static func utc(_ d: Date) -> String { utcSaat.string(from: d) }
}

// MARK: - Biçim

enum SKM3Bicim {
    /// Prototip `fmtDuration`: "0:12" · "4:01" · "1:48:58". Negatif = 0. Yukarı yuvarlar — GERİ SAYIM biçimi
    /// (kalan 0,4 sn → "0:01", sıfır görünmeden biter; Train P02 pilotu `mmss` `Math.ceil`, P02-T022:252).
    static func sure(_ saniye: TimeInterval) -> String {
        let s = max(0, Int(saniye.rounded(.up)))
        if s >= 3600 {
            return "\(s / 3600):" + String(format: "%02d:%02d", (s % 3600) / 60, s % 60)
        }
        return "\(s / 60):" + String(format: "%02d", s % 60)
    }

    /// GEÇEN süre (Blok 534-d4 R2) — Train pilotu `mmss` aşağı yuvarlar (P05-T030:355 · P01-T024:396 `Math.floor`):
    /// 12,3 sn → "0:12" (`sure` "0:13" yazardı). Gecikme · tur süresi · ortalama gecikme · ders sabiti süresi bunu okur.
    static func gecen(_ saniye: TimeInterval) -> String {
        sure(saniye.rounded(.down))
    }

    /// Ödeme katı (KARAR 62 c): sonda ASCII `x`, iki hane — EN `1.47x` · TR
    /// `1,47x`. Tek biçimleyici `SKSayi.carpan` (K6 · I-K6-5). Kat yoksa "—".
    static func kat(_ x: Double?, dil: SKParaDili) -> String {
        guard let x, x > 0 else { return "—" }
        return SKSayi.carpan(x, dil: dil, hane: 2...2)
    }

    /// Tur süresi etiketi: 60 000 → "1", 300 000 → "5", 900 000 → "15".
    static func dakika(_ ms: Int) -> String { "\(max(1, Int((Double(ms) / 60_000).rounded())))" }
}

// MARK: - Canlı geri sayım metni (X341)

/// `SKM3Bicim` gövdesinin dışında: gövde nöbet sınavlarına tek başına kesilir (Foundation); bu iki işlev kadans
/// takvimini (`CountdownCadence`) ve uzak pencere biçimini (`TimeWindow.ledger`) okur.
extension SKM3Bicim {
    /// CANLI geri sayım metni — kadansın çözünürlüğünde, TEK KAPIDAN (`TimeWindow.sayac`). Takvim saniyelikken
    /// (kalan ≤ 5 dk) `sure` ("4:01"); öncesinde dakika çözünürlüklü `TimeWindow.uzak` ("1 sa 48 dk"): 10 ya da
    /// 60 sn'de bir tazelenen satırda saniye hanesi basılmaz. Yuvarlama `sure` ile aynı (yukarı).
    static func geriSayim(_ saniye: TimeInterval) -> String {
        let tam = Int(max(0, saniye).rounded(.up))
        return TimeWindow.sayac(tam) { _ in sure(saniye) }
    }

    /// `geriSayim`in VoiceOver karşılığı (X347): aynı tam saniye (yukarı), kısaltmasız («7 saat 3 dakika»).
    static func geriSayimSesli(_ saniye: TimeInterval) -> String {
        TimeWindow.sesli(Int(max(0, saniye).rounded(.up)))
    }

    /// Kalan süre — bitiş anı yoksa "—" (bilinmeyen sayı uydurulmaz). Canlı geri sayım: `geriSayim`.
    static func kalan(_ bitis: Date?, simdi: Date) -> String {
        guard let bitis else { return "—" }
        return geriSayim(bitis.timeIntervalSince(simdi))
    }

    /// `kalan`ın VoiceOver karşılığı (X347). Bitiş anı yoksa görünen «—» (okunacak süre yok).
    static func kalanSesli(_ bitis: Date?, simdi: Date) -> String {
        guard let bitis else { return "—" }
        return geriSayimSesli(bitis.timeIntervalSince(simdi))
    }
}
