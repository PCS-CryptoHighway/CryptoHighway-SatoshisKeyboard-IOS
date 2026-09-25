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
//  Üç şart birden: sunucu adresi var (`APIConfig.adres`) · `/sk/bootstrap`
//  `SK_ONBOARDING_ENABLED` true · Firebase oturumu var (uçlar kimlikli).
//  Biri yoksa tuşlar kapalı ve NEDENİ yazılı (`SKUyanisStrikeTeklifi`).
//  Bayrak kullanıcı bazlı da açılabilir (`allowUserIds`); bootstrap yalnız
//  küresel değeri söyler — testçi hesabı küresel kapalıyken tuşu açık
//  görmez. Bu bilerek: istemci küresel kapalı bir modülü denemez.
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

struct SKBootstrapDTO: Decodable {
    let globalFlags: [String: Bool]
}

private struct SKStrikeAcGovdesi: Encodable {
    let side: String
}

/// Strike isteğinin dürüst hataları.
enum SKStrikeHatasi: Error, Equatable {
    case fiyatYok          // 409 PRICE_OFFLINE
    case acikStrikeVar     // 409 STRIKE_OPEN
    case modulKapali       // 404 (bayrak) · 401 · 409 ACCOUNT_REQUIRED
    case ulasilamadi       // ağ, çözümleme, bilinmeyen

    /// Oyuncuya tek satır (`SKUyanisMetin` anahtarı).
    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "uyanis.strike.hata.fiyat"
        case .acikStrikeVar: return "uyanis.strike.hata.acik"
        case .modulKapali: return "uyanis.strike.kapali"
        case .ulasilamadi: return "uyanis.strike.hata.ag"
        }
    }

    static func sinifla(_ e: Error) -> SKStrikeHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "STRIKE_OPEN"): return .acikStrikeVar
        case (404, _), (401, _), (409, "ACCOUNT_REQUIRED"): return .modulKapali
        default: return .ulasilamadi
        }
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKStrikeServisi {
    static let ortak = SKStrikeServisi()

    static let bayrak = "SK_ONBOARDING_ENABLED"
    /// Sunucu tik aralığı 500 ms (Server DURUM › strike); yoklama 250 ms'de
    /// bir: faz farkı yüzünden bir tik en çok 250 ms geç görünür.
    static let yoklamaMs = 250

    /// `nil` = henüz sorulmadı · `false` = kapalı (bayrak, adres ya da oturum yok).
    private(set) var acik: Bool?

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var soruluyor = false

    private init() {}

    /// Uyanış saati başlarken bir kez. Adres ya da oturum yoksa ağa çıkmaz.
    func yukle() async {
        guard acik == nil, !soruluyor else { return }
        guard APIConfig.adres != nil, Auth.auth().currentUser != nil else {
            acik = false
            #if DEBUG
            print("[skStrike] servis kapalı: adres=\(APIConfig.adres != nil) oturum=\(Auth.auth().currentUser != nil)")
            #endif
            return
        }
        soruluyor = true
        defer { soruluyor = false }
        // `try?` BİLEREK: bootstrap okunamazsa servis kapalıdır ve tuş bunu
        // söyler ("İlk strike henüz açık değil."); düşüş görünür bir hâldir.
        let b: SKBootstrapDTO? = try? await Self.ilkDeger(
            client.send(Endpoint(path: "/sk/bootstrap", method: .GET), body: Optional<EmptyRequestBody>.none))
        acik = b?.globalFlags[Self.bayrak] == true
        #if DEBUG
        print("[skStrike] servis=\(acik == true) bootstrap=\(b != nil)")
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
        throw URLError(.cannotParseResponse)
    }
}
