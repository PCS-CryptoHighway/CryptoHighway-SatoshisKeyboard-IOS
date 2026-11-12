//
//  SKUyanisStrikeServisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C4d)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  İlk strike'ın sunucu köprüsü. Sözleşme: DURUM.md › C4c + Server
//  `sk-onboarding/strike.service.ts` (Server `sk` @ 6bc0dcce). Ekonomi sayısı
//  istemcide YOK: pozisyonu sunucu açar, işaretler, kapatır; gold'u sunucu
//  yazar. İstemci yalnız çizer.
//
//    POST /sk/onboarding/strike {side}      → açılış (201)
//    GET  /sk/onboarding/strike/:id         → OPEN: canlı işaret · değilse sonuç
//    POST /sk/onboarding/strike/:id/close   → sonuç
//
//  ═══ SERVİS VAR MI ════════════════════════════════════════════════════════
//  Üç şart birden: sunucu adresi var (`APIConfig.adres`) · Firebase oturumu
//  var · kimlikli `GET /sk/onboarding` 200 döner (modül bu HESAP için açık).
//  Biri yoksa tuşlar kapalı ve NEDENİ yazılı (`SKUyanisStrikeTeklifi`).
//  ⚠ `/sk/bootstrap` DEĞİL (ölçüldü 2026-09-25): bayrak kullanıcı bazlıdır
//    (`allowUserIds`, küresel kapalıyken de testçiye açık); bootstrap yalnız
//    küresel değeri söyler. Modülün kapısını hesap adına soran tek uç bu.
//
//  ═══ HATA = DÜRÜST DURUM ══════════════════════════════════════════════════
//  409 `PRICE_OFFLINE` → fiyat yok (SIM yok) · 409 `STRIKE_OPEN` → açık
//  strike var · 404 → modül kapalı · ağ → sunucuya ulaşılamadı. Hiçbiri
//  sonuç uydurmaz.
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme (Server `strike.service.ts` arayüzleri, alan alan)

struct SKStrikeAcilisiDTO: Decodable, Equatable {
    let strikeId: String
    let side: String
    let openedAt: String
    let endsAt: String
    let entryPrice: Double
    let markAtOpen: Double
    let margin: Double
    let leverage: Double
    let size: Double
    let openFee: Double
    let feeBps: Int
}

/// Maliyet dökümü (`perps.rules.ts` `CostBreakdown`).
struct SKStrikeMaliyetDTO: Decodable, Equatable {
    let open: Double
    let impact: Double
    let slippage: Double
    let borrow: Double
    let close: Double
    let total: Double
}

struct SKStrikeAlanSatiriDTO: Decodable, Equatable {
    let handle: String
    let pnlPct: Double
}

/// Alan (field): öteki GERÇEK oyuncuların penceredeki sonuçları; kimse yoksa
/// `strikers == 0`, `percentile == nil`, `top == []` (dürüst boş).
struct SKStrikeAlanDTO: Decodable, Equatable {
    let strikers: Int
    let windowHours: Double
    let percentile: Int?
    let rankAfter: Int
    let rankAtZero: Int
    let top: [SKStrikeAlanSatiriDTO]
    /// Şu an bağlı oyuncu sayısı (WS çevrimiçi kümesi); ölçülemezse `nil`.
    let playersLive: Int?
}

struct SKStrikeSonucuDTO: Decodable, Equatable {
    let strikeId: String
    /// `SETTLED` ya da `VOID` (kapanış anında fiyat ölçülemedi: sonuç yok, gold yok).
    let status: String
    let side: String
    let entryPrice: Double
    let exitPrice: Double?
    let pnlNet: Double?
    let pnlPct: Double?
    let won: Bool?
    let gold: Int
    let gross: Double?
    let costs: SKStrikeMaliyetDTO?
    let movePct: Double?
    let breakEvenMovePct: Double?
    let field: SKStrikeAlanDTO?

    var sonuclandi: Bool { status == "SETTLED" && pnlNet != nil }
}

/// `GET /sk/onboarding/strike/:id` — OPEN ise canlı işaret, değilse sonuç.
enum SKStrikeDurumuDTO: Decodable, Equatable {
    case acik(SKStrikeCanliDTO)
    case bitti(SKStrikeSonucuDTO)

    private enum K: String, CodingKey { case status }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: K.self)
        if try c.decode(String.self, forKey: .status) == "OPEN" {
            self = .acik(try SKStrikeCanliDTO(from: decoder))
        } else {
            self = .bitti(try SKStrikeSonucuDTO(from: decoder))
        }
    }
}

struct SKStrikeCanliDTO: Decodable, Equatable {
    let strikeId: String
    let side: String
    let endsAt: String
    let remainingMs: Int
    /// `false` = şu an taze fiyat yok (OFFLINE); sayılar `nil`, uydurulmaz.
    let live: Bool
    let price: Double?
    let pnlNet: Double?
    let pnlPct: Double?
}

private struct SKStrikeAcGovdesi: Encodable {
    let side: String
}

/// Strike isteğinin dürüst hataları.
enum SKStrikeHatasi: Error, Equatable {
    case fiyatYok          // 409 PRICE_OFFLINE
    case acikStrikeVar     // 409 STRIKE_OPEN
    case modulKapali       // 404 (bayrak)
    case hesapGerekli      // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 210)
    case ulasilamadi       // ağ, çözümleme, bilinmeyen
    case sinirli           // 429 — sunucu sınırladı (`SKIstekReddiSatiri`)
    case istekReddi        // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97)

    /// Oyuncuya tek satır (`SKUyanisMetin` anahtarı).
    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "uyanis.strike.hata.fiyat"
        case .acikStrikeVar: return "uyanis.strike.hata.acik"
        case .modulKapali: return "uyanis.strike.kapali"
        case .hesapGerekli: return "sk.paket.hata.hesap"
        case .ulasilamadi: return "uyanis.strike.hata.ag"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        }
    }

    /// Oyuncunun okuduğu satır. Hesap duvarı onaylı hesap cümlesidir
    /// (`sk.paket.hata.hesap`, Localizable — SKUyanis tablosunda değil; Blok 210).
    var metin: String {
        switch self {
        case .hesapGerekli: return SKM3KokDurumu.hesap.metin
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin      // Localizable (SKUyanis tablosunda değil)
        case .istekReddi: return SKIstekReddiSatiri.metin
        default: return SKUyanisMetin.t(metinAnahtari)
        }
    }

    static func sinifla(_ e: Error) -> SKStrikeHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "STRIKE_OPEN"): return .acikStrikeVar
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - Yoklama takvimi

/// Canlı strike yoklamasının TEK sabiti + bitişe hizalı son uyanış
/// (nöbet `sk_strike_yoklama_guard`; DURUM › "Strike yoklaması 1/sn").
///
/// Eski hız 250 ms idi (istek + 250 ms uyku ⇒ yerelde saniyede ~4). Sunucunun
/// fiyatı ≈ 500 ms'de bir değişir (`market:ticks:BTC:1s`), yani isteklerin
/// yarısı aynı sayıyı getiriyordu. Şimdi saniyede 1; son uyanış sunucunun
/// `remainingMs`ine hizalı, sonuç gecikmesine yoklama aralığı EKLENMEZ.
/// KARAR 16 (dersler): WS itmesi değil — yeni kanal + onarımdaki soket
/// istemcisi yeni kırılma noktası olurdu.
/// ⚠ Bu blok bağımlılıksız kalır: nöbet onu söküp tek başına derler.
enum SKStrikeYoklama {
    static let aralikMs = 1000

    /// Bir sonraki GET'e kadar uyku. `kalanMs` son cevabın `remainingMs`i;
    /// bilinmiyorsa (ağ hatası) ya da ≤ 0 ise (sunucu henüz kapatmadı) aralık
    /// — sıkı döngü yok.
    static func sonrakiBeklemeMs(kalanMs: Int?) -> Int {
        guard let k = kalanMs, k > 0 else { return aralikMs }
        return min(aralikMs, k)
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKStrikeServisi {
    static let ortak = SKStrikeServisi()

    /// `nil` = henüz sorulmadı · `false` = kapalı (bayrak, adres ya da oturum yok).
    private(set) var acik: Bool?
    /// `acik == false` iken: sunucu 404 dedi (uç/bayrak kapalı) ⇒ "henüz açık değil".
    private(set) var kapali = false
    /// `acik == false` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED` ·
    /// 403 `ACCOUNT_LINK_REQUIRED`) ⇒ onaylı hesap cümlesi. İkisi de değilse
    /// (ağ · 5xx · adres yok) OFFLINE (Blok 211, Uyanış Arcade emsali). Yerel
    /// oturum yoksa da hesap (KARAR 93, Blok 240).
    private(set) var hesap = false

    private struct OnboardingKapisiDTO: Decodable { let completed: Bool }

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var soruluyor = false

    private init() {}

    /// Uyanış saati başlarken bir kez. Adres ya da oturum yoksa ağa çıkmaz.
    func yukle() async {
        guard acik == nil, !soruluyor else { return }
        guard APIConfig.adres != nil, Auth.auth().currentUser != nil else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            acik = false
            #if DEBUG
            print("[skStrike] servis kapalı: adres=\(APIConfig.adres != nil) oturum=\(Auth.auth().currentUser != nil)")
            #endif
            return
        }
        soruluyor = true
        defer { soruluyor = false }
        // Düşüş yutulmaz (Blok 211; eskiden `try?` ağı ve 401'i de "İlk strike
        // henüz açık değil." sayıyordu): 404 kapalı · hesap isteyen cevap hesap
        // cümlesi · ağ/5xx OFFLINE.
        do {
            let _: OnboardingKapisiDTO = try await istek(Endpoint(path: "/sk/onboarding", method: .GET),
                                                         govde: Optional<EmptyRequestBody>.none)
            kapali = false
            hesap = false
            acik = true
        } catch {
            let h = SKStrikeHatasi.sinifla(error)
            kapali = h == .modulKapali
            hesap = h == .hesapGerekli
            acik = false
        }
        #if DEBUG
        print("[skStrike] servis=\(acik == true) (GET /sk/onboarding)")
        #endif
    }

    func ac(_ taraf: SKStrikeTarafi) async throws -> SKStrikeAcilisiDTO {
        try await istek(Endpoint(path: "/sk/onboarding/strike", method: .POST),
                        govde: SKStrikeAcGovdesi(side: taraf.rawValue))
    }

    func durum(_ id: String) async throws -> SKStrikeDurumuDTO {
        try await istek(Endpoint(path: "/sk/onboarding/strike/\(id)", method: .GET),
                        govde: Optional<EmptyRequestBody>.none)
    }

    func kapat(_ id: String) async throws -> SKStrikeSonucuDTO {
        try await istek(Endpoint(path: "/sk/onboarding/strike/\(id)/close", method: .POST),
                        govde: EmptyRequestBody())
    }

    // MARK: - HTTP (SKUyanisHesapKaydi deseni)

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
