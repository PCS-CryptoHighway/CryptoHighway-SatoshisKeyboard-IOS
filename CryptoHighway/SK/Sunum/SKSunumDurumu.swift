//
//  SKSunumDurumu.swift
//  CryptoHighway · Satoshi's Keyboard · sunum paneli (M5 · I6-b)
//
//  PANELİN DURUMU + SUNUCU KÖPRÜSÜ
//  ===============================
//
//  Sözleşme (Server `src/features/sk-sunum/sunum.route.ts`, S6-c):
//    GET  /sk/sunum/durum        → yetki (rol + bayrak yoksa 404)
//    POST /sk/sunum/saat {ofsetMs} → `/sk/time` ofseti (üretim dışı + kum havuzu)
//    POST /sk/sunum/zorla/:tur   → `relic` · `item` (üretim dışı + kum havuzu)
//  Kural tablosu `SKSunumKurali.swift`te (saf, nöbet fikstürü koşar).
//
//  ═══ PERF ═════════════════════════════════════════════════════════════════
//  Gecikme örnekleri `@ObservationIgnored`: her dokunuş bir gözlem yayını
//  DOĞURMAZ; panel kendi 0,5 sn'lik nabzıyla okur (web `setInterval(500)`).
//  Yetkisiz hesapta bu sınıfın hiçbir yolu koşmaz: kaydedici bağlanmaz,
//  yoklama bir kez sorar ve kapanır.
//

import Combine
import FirebaseAuth
import Foundation
import Observation

@MainActor
@Observable
final class SKSunumDurumu {
    static let ortak = SKSunumDurumu()

    private(set) var hal: SKSunumHali = .bilinmiyor
    /// Panel açıkken son yenileme ağa düştü (yerel güçler sürer).
    private(set) var sunucuKapali = false
    /// İlk yoklamanın ham sonucu — prob (DEBUG) panelinde dürüst satır.
    private(set) var sonYanit: SKSunumYaniti?
    /// ⓘ modu: ekrandaki her ⓘ nabız atar (`SKSunumBilgiNabzi`).
    private(set) var bilgiModu = false
    /// Son sunucu eyleminin satırı (saat/zorla sonucu ya da reddi).
    private(set) var islem: String?
    private(set) var bekliyor = false

    @ObservationIgnored private(set) var gecikme = SKGirdiGecikmesi()
    @ObservationIgnored private var soranUid: String?
    @ObservationIgnored private let client = APIClient()

    private init() {}

    var yetki: SKSunumYetkisi? {
        if case .acik(let y) = hal { return y }
        return nil
    }

    func cizilir(_ g: SKSunumGucu) -> Bool {
        SKSunumKurali.cizilir(g, hal, sunucuKapali: sunucuKapali, probe: SKSunumProbu.acik)
    }

    // MARK: - Yoklama

    /// Oturum açılınca bir kez (aynı hesap için yeniden sormaz; cevap hiç
    /// alınamadıysa sorar).
    func yokla() async {
        let uid = Auth.auth().currentUser?.uid
        if uid != nil, uid == soranUid, hal != .ulasilamadi, hal != .bilinmiyor { return }
        soranUid = uid
        let y = await durumSor()
        sonYanit = y
        hal = SKSunumKurali.hal(y)
        sunucuKapali = hal == .ulasilamadi
    }

    /// Panel açılırken: yetki hâlâ var mı, ofset ne.
    func yenile() async {
        let y = await durumSor()
        sonYanit = y
        let s = SKSunumKurali.yenile(hal, y)
        hal = s.hal
        sunucuKapali = s.sunucuKapali
    }

    /// Oturum kapandı: her şey sıfır (sonraki hesap kendi cevabını alır).
    func sifirla() {
        hal = .bilinmiyor
        sunucuKapali = false
        sonYanit = nil
        bilgiModu = false
        islem = nil
        soranUid = nil
        gecikme = SKGirdiGecikmesi()
    }

    // MARK: - Yerel güçler

    func bilgiModunuDegistir() { bilgiModu.toggle() }

    /// Kaydedicinin tek girişi (`SKGirdiDinleyici`).
    func gecikmeEkle(_ ms: Double) { gecikme.ekle(ms) }

    // MARK: - Sunucu güçleri (yalnız `cizilir` doğruysa çağrılır)

    /// `adimMs == nil` → ofset sıfır ("Real").
    func saatKaydir(_ adimMs: Int64?) async {
        guard cizilir(.saat), let y = yetki, !bekliyor else { return }
        let hedef = adimMs.map { SKSunumKurali.yeniOfset(y.saatOfsetMs, adim: $0) } ?? 0
        bekliyor = true
        defer { bekliyor = false }
        do {
            let c: SKSunumSaatCevabiDTO = try await istek(Endpoint(path: "/sk/sunum/saat", method: .POST),
                                                         govde: SKSunumSaatGovdesi(ofsetMs: hedef))
            islem = SKSunumBicim.saatSonucu(c.ofsetMs ?? hedef)
            await yenile()
            await SKOyunSaati.ortak.hizala()
        } catch let e as APIError {
            islem = SKSunumBicim.ret(e)
        } catch {
            islem = SKSunumMetni.hata
        }
    }

    func zorla(_ tur: String) async {
        guard cizilir(.zorla), yetki?.zorlaTurleri.contains(tur) == true, !bekliyor else { return }
        bekliyor = true
        defer { bekliyor = false }
        do {
            let c: SKSunumZorlaCevabiDTO = try await istek(Endpoint(path: "/sk/sunum/zorla/\(tur)", method: .POST),
                                                          govde: EmptyRequestBody())
            islem = SKSunumBicim.zorla(c)
        } catch let e as APIError {
            islem = SKSunumBicim.ret(e)
        } catch {
            islem = SKSunumMetni.hata
        }
    }

    // MARK: - HTTP (SKStrikeServisi deseni)

    private func durumSor() async -> SKSunumYaniti {
        guard APIConfig.adres != nil else { return .ulasilamadi }
        guard Auth.auth().currentUser != nil else { return .oturumYok }
        do {
            let d: SKSunumDurumuDTO = try await istek(Endpoint(path: "/sk/sunum/durum", method: .GET),
                                                     govde: Optional<EmptyRequestBody>.none)
            return .cevap(d)
        } catch let e as APIError {
            if case .server(let kod, _) = e { return .durum(kod) }
            return .ulasilamadi
        } catch {
            return .ulasilamadi
        }
    }

    private func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?) async throws -> C {
        let token = try await Self.ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        return try await Self.ilkDeger(client.send(e, body: govde,
                                                   additionalHeaders: ["Authorization": "Bearer \(token)"]))
    }

    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}

private struct SKSunumSaatGovdesi: Encodable {
    let ofsetMs: Int64
}

/// Panel satırlarının biçimi — metin EN (KARAR 24), sayı sunucudan.
// i18n:[K-BLOK] — sunum paneli satırları İngilizce (DERSLER KARAR 24 presenter istisnası).
enum SKSunumBicim {
    static func saatSonucu(_ ms: Int64) -> String { "clock offset " + ofset(ms) }
    static func saatOzeti(_ ms: Int64) -> String { "clock " + ofset(ms) }
    static func adim(_ ms: Int64) -> String { ms >= 3_600_000 ? "+\(ms / 3_600_000)h" : "+\(ms / 60_000)m" }

    static func gecikme(_ o: SKGirdiGecikmesi.Ozet) -> String {
        "input → next frame p50 " + SKSayi.sayi(o.p50, hane: 1, dil: .en) + " ms · p95 "
            + SKSayi.sayi(o.p95, hane: 1, dil: .en) + " ms (\(o.sayi))"
    }

    static func oyunSaati(_ epochMs: Int64, rttMs: Int64?) -> String {
        "game " + saat(epochMs) + " UTC" + (rttMs.map { " · rtt \($0) ms" } ?? "")
    }

    static func ofset(_ ms: Int64) -> String {
        guard ms != 0 else { return "0" }
        let isaret = ms > 0 ? "+" : "-"
        let dk = abs(ms) / 60_000
        let sn = (abs(ms) % 60_000) / 1000
        return dk >= 60 ? "\(isaret)\(dk / 60)h \(dk % 60)m" : "\(isaret)\(dk)m \(sn)s"
    }

    static func ret(_ e: APIError) -> String {
        if case .server(let kod, _) = e {
            return "\(SKSunumMetni.hata) (\(kod)\(e.backendCode.map { " \($0)" } ?? ""))"
        }
        return SKSunumMetni.sunucuKapali
    }

    static func zorla(_ c: SKSunumZorlaCevabiDTO) -> String {
        let tohum = c.seed.map { " · seed \($0.prefix(8))" } ?? ""
        guard let s = c.sonuc else { return "\(c.tur ?? "?") · no result\(tohum)" }
        switch s.kind {
        case "item": return "\(c.tur ?? "?") → \(s.rarity ?? "?") \(s.baseId ?? "?")\(tohum)"
        case "gold": return "\(c.tur ?? "?") → \(s.gold ?? 0) gold\(tohum)"
        default: return "\(c.tur ?? "?") → no drop\(tohum)"
        }
    }

    /// Epoch ms → "HH:mm:ss" UTC.
    static func saat(_ epochMs: Int64) -> String {
        let s = Int((epochMs / 1000) % 86_400 + 86_400) % 86_400
        return String(format: "%02d:%02d:%02d", s / 3600, (s / 60) % 60, s % 60)
    }
}
