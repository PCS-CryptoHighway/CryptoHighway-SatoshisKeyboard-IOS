//
//  SKUyanisArcadeServisi.swift
//  CryptoHighway · Satoshi's Keyboard uyanışı (M1-C5d)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Uyanışın arcade turunun (BTC · 1 dakika · UP/DOWN) sunucu köprüsü.
//  Prototipte tur, kalabalık havuzu ve uzlaşma İSTEMCİDEYDİ ve kalabalık
//  TOHUMDAN üretiliyordu (`sim/arcade.ts` `crowdPools`). Plan §0.3: kurgusal
//  piyasa yapıcı YOK · istemcide para matematiği YOK ⇒ tur, havuz (yalnız
//  gerçek girişler), kilit/kapanış fiyatı ve uzlaşma SUNUCUDAN gelir.
//
//  ═══ SÖZLEŞME (Server'a yazıldı — DURUM.md › C5d; uç HENÜZ YOK) ═══════════
//    GET  /sk/onboarding/arcade/round
//         → { id, market:"BTC", openAt, lockAt, closeAt, roundMs,
//             callLeadMs, entryGold, stakes:[…], defaultStake,
//             pools:{up,down} (yalnız gerçek girişler), entries, live,
//             myEntryId|null }                              · 404 modül kapalı
//    POST /sk/onboarding/arcade/entry { roundId, side:"up"|"down", stake }
//         → 201 { id, round, side, stake, lockAt, closeAt }
//         · 409 ROUND_LOCKED · ALREADY_IN · NO_GOLD · NO_FUNDS · PRICE_OFFLINE
//    GET  /sk/onboarding/arcade/entry/:id
//         → { status: OPEN|LOCKED|SETTLED|VOID, side, stake, lockAt, closeAt,
//             remainingMs, live, lockPrice?, price?, finalPools?, multiple?,
//             outcome?: win|loss|refund, winningSide?, payout?, profit?,
//             jackpot?, closePrice?, streakDays? }
//
//  ═══ UÇ YOKKEN (bugün) ════════════════════════════════════════════════════
//  `GET …/round` 404 ⇒ `acik = false` ⇒ arcade-call sahnesi DÜRÜST kapalı
//  kart: "Arcade turları bu sunucuda henüz açık değil" + "Open the terminal".
//  Sahte tur, sahte havuz, istemci uzlaşması YOK (AI Automation S9 · L208:
//  ödeme sistemi yokken üyelik önerisi gösterilmez; L244: çalışmayan şey
//  "henüz çalışmıyor" diye işaretlenir). Uç gelince aynı kod açılır.
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme

struct SKArcadeHavuzDTO: Decodable, Equatable {
    let up: Double
    let down: Double
}

struct SKArcadeTurDTO: Decodable, Equatable {
    let id: String
    let market: String
    let openAt: String
    let lockAt: String
    let closeAt: String
    let roundMs: Int
    let callLeadMs: Int
    let entryGold: Int
    let stakes: [Double]
    let defaultStake: Double
    let pools: SKArcadeHavuzDTO
    let entries: Int
    let live: Bool
    let myEntryId: String?
}

struct SKArcadeGirisDTO: Decodable, Equatable {
    let id: String
    let round: String
    let side: String
    let stake: Double
    let lockAt: String
    let closeAt: String
}

struct SKArcadeDurumDTO: Decodable, Equatable {
    let status: String
    let side: String
    let stake: Double
    let lockAt: String
    let closeAt: String
    let remainingMs: Int
    let live: Bool
    let lockPrice: Double?
    let price: Double?
    let finalPools: SKArcadeHavuzDTO?
    let multiple: Double?
    let outcome: String?
    let winningSide: String?
    let payout: Double?
    let profit: Double?
    let jackpot: Bool?
    let closePrice: Double?
    let streakDays: Int?

    var kilitli: Bool { status == "LOCKED" }
    var bitti: Bool { status == "SETTLED" || status == "VOID" }
}

private struct SKArcadeGirisGovdesi: Encodable {
    let roundId: String
    let side: String
    let stake: Double
}

enum SKArcadeHatasi: Error, Equatable {
    case turKilitli        // 409 ROUND_LOCKED
    case zatenIcinde       // 409 ALREADY_IN
    case goldYok           // 409 NO_GOLD
    case bakiyeYok         // 409 NO_FUNDS
    case fiyatYok          // 409 PRICE_OFFLINE
    case modulKapali       // 404 · 401 · 409 ACCOUNT_REQUIRED
    case ulasilamadi

    var metinAnahtari: String {
        switch self {
        case .turKilitli: return "uyanis.arcade.hata.kilit"
        case .zatenIcinde: return "uyanis.arcade.hata.icinde"
        case .goldYok: return "uyanis.arcade.hata.gold"
        case .bakiyeYok: return "uyanis.arcade.hata.bakiye"
        case .fiyatYok: return "uyanis.strike.hata.fiyat"
        case .modulKapali: return "uyanis.arcade.kapali"
        case .ulasilamadi: return "uyanis.strike.hata.ag"
        }
    }

    static func sinifla(_ e: Error) -> SKArcadeHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "ROUND_LOCKED"): return .turKilitli
        case (409, "ALREADY_IN"): return .zatenIcinde
        case (409, "NO_GOLD"): return .goldYok
        case (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "PRICE_OFFLINE"): return .fiyatYok
        case (404, _), (401, _), (409, "ACCOUNT_REQUIRED"): return .modulKapali
        default: return .ulasilamadi
        }
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKArcadeServisi {
    static let ortak = SKArcadeServisi()

    /// Tur ve giriş yoklaması (prototip `useClockNow(100)` sayacı, ağ için 500 ms yeter).
    static let yoklamaMs = 500

    /// `nil` = henüz sorulmadı · `false` = kapalı (uç yok, bayrak, adres ya da oturum yok).
    private(set) var acik: Bool?

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var soruluyor = false

    private init() {}

    func yukle() async {
        guard acik == nil, !soruluyor else { return }
        guard APIConfig.adres != nil, Auth.auth().currentUser != nil else {
            acik = false
            return
        }
        soruluyor = true
        defer { soruluyor = false }
        // `try?` BİLEREK: uç yoksa (404) servis kapalıdır ve sahne bunu söyler.
        let t: SKArcadeTurDTO? = try? await istek(Endpoint(path: "/sk/onboarding/arcade/round", method: .GET),
                                                  govde: Optional<EmptyRequestBody>.none)
        acik = t != nil
        #if DEBUG
        print("[skArcade] servis=\(acik == true) (GET /sk/onboarding/arcade/round)")
        #endif
    }

    func tur() async throws -> SKArcadeTurDTO {
        try await istek(Endpoint(path: "/sk/onboarding/arcade/round", method: .GET),
                        govde: Optional<EmptyRequestBody>.none)
    }

    func gir(tur: String, taraf: SKArcadeTaraf, miktar: Double) async throws -> SKArcadeGirisDTO {
        try await istek(Endpoint(path: "/sk/onboarding/arcade/entry", method: .POST),
                        govde: SKArcadeGirisGovdesi(roundId: tur, side: taraf.rawValue, stake: miktar))
    }

    func durum(_ id: String) async throws -> SKArcadeDurumDTO {
        try await istek(Endpoint(path: "/sk/onboarding/arcade/entry/\(id)", method: .GET),
                        govde: Optional<EmptyRequestBody>.none)
    }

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
