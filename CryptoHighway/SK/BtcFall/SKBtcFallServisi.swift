//
//  SKBtcFallServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL sunucu köprüsü (I5-e)
//
//  ═══ SÖZLEŞME (Server `photon/mergefall/v2.route.ts`, S5-d, birebir) ═════
//    POST /photon/mergefall/v2/start        → 201 { data: { id, seed, rulesVersion:
//                                              "SK_2", startedAt, stock:{4 güç} } }
//                                              (yarım SK_2 koşusu ABANDONED olur)
//    POST /photon/mergefall/v2/:id/finish   { events } → 200 { data: { id, status,
//                                              rulesVersion, valid, serverScore,
//                                              voidReason, payoutP1x, powersUsed,
//                                              summary, finishedAt } }
//                                              400 biçim bozuk (koşu ACTIVE kalır)
//                                              409 MERGEFALL_RACE (zaten bitti)
//  `PHOTON_ENABLED` şemsiyesi + `SK_BTC_FALL_ENABLED` kapalı doğar → 404 =
//  modül bu sunucuda açık değil. Başlıksız istek birinci taraftır (API anahtarı
//  yok; `validateApiKey`). Köprü `SKM3Istemci`, ikinci köprü yok.
//
//  BTC Fall canlı fiyat İSTEMEZ (notu §4.5): `start` için sunucu gerekir,
//  koşu başladıktan sonra ağ olmadan oynanır; `finish` bağlantı gelince —
//  son hamleden 10 dk içinde (sonra sunucu `LATE_FINISH` ile VOID yazar).
//

import Foundation

struct SKBtcFallBaslangicDTO: Decodable, Equatable {
    let id: String
    let seed: String
    let rulesVersion: String
    let startedAt: String
    /// Kullanılabilir stok (sunucu `UserItem`, rezervler düşülmüş).
    let stock: [String: Int]

    func stok(_ g: SKBtcFallGucu) -> Int { stock[g.rawValue] ?? 0 }
}

struct SKBtcFallOzetDTO: Codable, Equatable {
    let drops: Int
    let merges: Int
    let powers: Int
    let tierMax: Int
}

struct SKBtcFallSonucDTO: Codable, Equatable {
    let id: String
    let status: String
    let rulesVersion: String
    let valid: Bool
    let serverScore: Int?
    /// `<KOD>#<olay sırası>` (ör. `CONSERVATION#41`, `LATE_FINISH#-`).
    let voidReason: String?
    let payoutP1x: Int
    let powersUsed: [String: Int]
    let summary: SKBtcFallOzetDTO
    let finishedAt: String

    /// VOID kodu (`#` öncesi).
    var voidKodu: String? { voidReason.map { String($0.split(separator: "#").first ?? "") } }
}

private struct SKBtcFallZarf<T: Decodable>: Decodable { let data: T }

private struct SKBtcFallBitisGovdesi: Encodable { let events: [SKBtcFallOlay] }

/// Başlatma/bitirme düşüşünün oyuncuya söylenen adı.
enum SKBtcFallHata: Equatable {
    /// 404 bayrak · öteki 403/409 — modül bu sunucuda yok.
    case modulKapali
    /// 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED — sunucu cevap
    /// verdi, önce hesap bağlanmalı (Blok 210).
    case hesapGerekli
    /// 409 MERGEFALL_RACE — koşu sunucuda zaten bitmiş (önceki gönderim geçti).
    case zatenBitti
    /// 400 — defterin biçimi bozuk; koşu sunucuda ACTIVE kaldı.
    case bicim
    /// Ağ · 5xx · adres yok.
    case ulasilamadi
    /// 429 — sunucu sınırladı; bitiş aynı koşu kimliğiyle yeniden gönderilir (SEND AGAIN).
    case sinirli
    /// Öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97: «OFFLINE» yalan olur); satır `SKIstekReddiSatiri`.
    case istekReddi

    static func sinifla(_ e: Error) -> SKBtcFallHata {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "MERGEFALL_RACE"): return .zatenBitti
        case (400, _): return .bicim
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (404, _), (403, _), (409, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - Köprü

@MainActor
enum SKBtcFallServisi {
    private static let client = APIClient()

    static func basla() async throws -> SKBtcFallBaslangicDTO {
        let z: SKBtcFallZarf<SKBtcFallBaslangicDTO> =
            try await SKM3Istemci.gonder("/photon/mergefall/v2/start", govde: EmptyRequestBody(), client: client)
        return z.data
    }

    static func bitir(_ defter: SKBtcFallDefter) async throws -> SKBtcFallSonucDTO {
        let z: SKBtcFallZarf<SKBtcFallSonucDTO> =
            try await SKM3Istemci.gonder("/photon/mergefall/v2/\(defter.oyunId)/finish",
                                         govde: SKBtcFallBitisGovdesi(events: defter.olaylar), client: client)
        return z.data
    }
}
