//
//  SKMergeFallServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL sunucu köprüsü (I5-c)
//
//  ═══ SÖZLEŞME (Server `sk-merge-fall/merge-fall.route.ts`, S5-b, birebir) ══
//    POST /sk/merge-fall/start       → 201 { id, seed, startedAt, cols, rows,
//                                        market, price:{price,at}, abandoned,
//                                        volSamples:[{t,price}] }
//                                      (volSamples = sunucunun oyun öncesi 60 sn
//                                      BTC örnekleri, `volSamplesJson`ın aynısı)
//                                      409 MARKET_OFFLINE (taze BTC tiki yok)
//    POST /sk/merge-fall/:id/finish  { moves:[{i,col}] } → sonuç (DONE|VOID)
//    GET  /sk/merge-fall/games       → { games:[…] } (kendi son oyunların)
//    GET  /sk/merge-fall/board       → { rows, you, total, dayStart } (bot yok)
//  Bayrak `SK_MERGE_FALL_ENABLED` kapalı doğar → 404 = modül bu sunucuda açık
//  değil. Köprü `SKM3Istemci` (Firebase bearer + `APIClient`), ikinci köprü yok.
//
//  ═══ SKOR SUNUCUNUN (notu §4.6 · §9 D2) ═══════════════════════════════════
//  İstemci YALNIZ hamle defterini yollar. Skor, zincir, gold, drop sunucunun
//  replay'inden gelir; ekranın saydığı sayı önizlemedir ve bununla
//  karşılaştırılır. Bozuk defter 400 değil `VOID`dur (ödül yok, kayıt kalır).
//

import Foundation

// MARK: - Sözleşme

struct SKMfFiyatDTO: Decodable, Equatable {
    let price: Double
    let at: String
}

/// Sunucunun BTC örneği (Server `MfSample`): `t` ms, saniyede bir.
struct SKMfOrnekDTO: Decodable, Equatable {
    let t: Double
    let price: Double
}

struct SKMfBaslangicDTO: Decodable, Equatable {
    let id: String
    let seed: Double
    let startedAt: String
    let cols: Int
    let rows: Int
    let market: String
    let price: SKMfFiyatDTO
    let abandoned: [String]
    /// Oyun öncesi 60 sn — istemcinin hızı bununla ısınır (tek kaynak; bulgu I5-c).
    let volSamples: [SKMfOrnekDTO]

    /// Sunucu 32 bit üretir (`randomInt(0, 2 ** 32)`); taşarsa oyun başlamaz.
    var tohum: UInt32? { UInt32(exactly: seed) }
}

struct SKMfDropDTO: Decodable, Equatable {
    let index: Int
    let tier: Int
    let rarity: String
    let pickBps: Int
}

struct SKMfHizDTO: Decodable, Equatable {
    let volPctMax: Double?
    let fallMsMin: Int?
    let fallMsMax: Int?
    let offlineMs: Int
    let samples: Int
}

struct SKMfSonucDTO: Decodable, Equatable {
    let id: String
    /// `DONE` · `VOID`
    let status: String
    let startedAt: String
    let finishedAt: String
    /// `ABANDONED` · `TOO_SLOW` · `MOVE_OUT_OF_ORDER` · `MOVE_OUT_OF_COLUMNS` · `MOVE_AFTER_OVERFLOW`
    let voidReason: String?
    let score: Int?
    let merges: Int?
    let chainMax: Int?
    let tierMax: Int?
    let pals: Int?
    let keycaps: Int
    let overflow: Bool?
    let gold: Int
    let drops: [SKMfDropDTO]
    let dropsGrant: String?
    let speed: SKMfHizDTO

    var sayildi: Bool { status == "DONE" }
}

struct SKMfOyunOzetiDTO: Decodable, Equatable, Identifiable {
    let id: String
    /// `OPEN` · `DONE` · `VOID`
    let status: String
    let startedAt: String
    let finishedAt: String?
    let score: Int?
    let chainMax: Int?
    let tierMax: Int?
    let gold: Int?
    let dropTier: Int?
    let voidReason: String?
}

struct SKMfOyunlarDTO: Decodable, Equatable {
    let games: [SKMfOyunOzetiDTO]
}

struct SKMfKurulSatiriDTO: Decodable, Equatable, Identifiable {
    let rank: Int
    let userId: String
    let handle: String
    let tier: String?
    let plus: Int?
    let score: Int
    let games: Int
    let you: Bool

    var id: String { userId }
}

struct SKMfKurulDTO: Decodable, Equatable {
    let rows: [SKMfKurulSatiriDTO]
    let you: SKMfKurulSatiriDTO?
    let total: Int
    let dayStart: String
}

private struct SKMfBitisGovdesi: Encodable {
    let moves: [SKMfHamle]
}

/// Başlatma/bitirme düşüşünün oyuncuya söylenen adı.
enum SKMfHata: Equatable {
    /// 409 MARKET_OFFLINE — sunucunun taze BTC tiki yok (D5: oyun başlamaz).
    case piyasaYok
    /// 404 bayrak — modül bu sunucuda yok.
    case modulKapali
    /// 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED — sunucu cevap
    /// verdi, önce hesap bağlanmalı (Blok 210).
    case hesapGerekli
    /// Ağ · 5xx · adres yok.
    case ulasilamadi
    /// 429 — sunucu sınırladı; bitiş aynı oyun kimliğiyle yeniden gönderilir (SEND AGAIN).
    case sinirli
    /// Öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97: «OFFLINE» yalan olur); satır `SKIstekReddiSatiri`.
    case istekReddi

    static func sinifla(_ e: Error) -> SKMfHata {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "MARKET_OFFLINE"): return .piyasaYok
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - Köprü

@MainActor
enum SKMergeFallServisi {
    private static let client = APIClient()

    static func basla() async throws -> SKMfBaslangicDTO {
        try await SKM3Istemci.gonder("/sk/merge-fall/start", govde: EmptyRequestBody(), client: client)
    }

    static func bitir(oyunId: String, hamleler: [SKMfHamle]) async throws -> SKMfSonucDTO {
        try await SKM3Istemci.gonder("/sk/merge-fall/\(oyunId)/finish",
                                     govde: SKMfBitisGovdesi(moves: hamleler), client: client)
    }

    static func oyunlar(limit: Int = 6) async throws -> SKMfOyunlarDTO {
        try await SKM3Istemci.al("/sk/merge-fall/games",
                                 sorgu: [URLQueryItem(name: "limit", value: "\(limit)")], client: client)
    }

    static func kurul() async throws -> SKMfKurulDTO {
        try await SKM3Istemci.al("/sk/merge-fall/board", client: client)
    }
}
