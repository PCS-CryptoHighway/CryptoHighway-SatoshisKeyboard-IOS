//
//  ChatModerationService.swift
//  CryptoHighway
//
//  SOHBET MODERASYONU — App Store 1.2'nin ZORUNLU yarısı (2026-08-27).
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 BU DOSYA OPSİYONEL DEĞİL — ÖZELLİĞİN ÖN KOŞULU.
//
// App Store 1.2 (UGC): kullanıcı içeriği taşıyan bir uygulama **filtre +
// rapor + engelleme** üçünü BİRDEN taşımak zorundadır. Biri eksikse özellik
// reddedilir. Filtre sunucuda (`profane.ts`), rapor ve engelleme burada.
//
// ⚠ NEDEN HTTP, MESAJ WS'TEN GİDİYORKEN: rapor ve engelleme tam olarak
// bağlantının bozuk/kötü olduğu anda kullanılır. Soket düşükken
// engelleyemeyen bir oyuncu, korumasız oyuncudur.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

struct BlockUserBody: Encodable { let userId: String }
struct ReportMessageBody: Encodable { let messageId: String; let reason: String }

struct ModerationOkResponse: Decodable {
    let data: Sonuc
    struct Sonuc: Decodable {
        let blocked: Bool?
        let reported: Bool?
    }
}

final class ChatModerationService {
    static let shared = ChatModerationService()
    private let client = APIClient()
    private init() {}

    func block(userId: String, bearerToken: String)
        -> AnyPublisher<ModerationOkResponse, APIError>
    {
        client.send(
            Endpoint(path: "/chat/blocks", method: .POST),
            body: BlockUserBody(userId: userId),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func unblock(userId: String, bearerToken: String)
        -> AnyPublisher<ModerationOkResponse, APIError>
    {
        client.send(
            Endpoint(path: "/chat/blocks/\(userId)", method: .DELETE),
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    /// Rapor et.
    ///
    /// ⚠ Sunucu SEBEBİ ZORUNLU tutuyor: sebepsiz rapor moderasyona hiçbir şey
    /// söylemez ve yığında ayırt edilemez bir gürültü satırı olur.
    func report(messageId: String, reason: String, bearerToken: String)
        -> AnyPublisher<ModerationOkResponse, APIError>
    {
        client.send(
            Endpoint(path: "/chat/reports", method: .POST),
            body: ReportMessageBody(messageId: messageId, reason: reason),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
