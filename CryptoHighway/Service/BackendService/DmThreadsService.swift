//
//  DmThreadsService.swift
//  CryptoHighway
//
//  DM GELEN KUTUSU — M2c (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 NEDEN VAR: DM bir tur önce indi (build 265) ama bir mesaj geldiğinde
// oyuncunun bunu ÖĞRENME YOLU YOKTU — bildirim yok, sayaç yok, gelen kutusu
// yok. Tek yol Profil → Arkadaşlar → o kişiyi bulup açmaktı. Yani özellik
// VARDI ve YARISI EKSİKTİ: yazabiliyordun, sana yazıldığını göremiyordun.
//
// ⚠ HAM KANAL GÖNDERİLMEZ: `peerId` verilir, anahtarı SUNUCU kurar. DM
// anahtarı sıralıdır (`dm:a|b`) ve o kural TEK YERDE yaşamalı — Swift'in
// sıralaması JS'inkiyle aynı olmayabilir.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

struct DmThread: Decodable, Identifiable {
    let channel: String
    let peerId: String
    let peerUsername: String?
    let sonMesaj: String
    let sonMesajAt: String
    let okunmamis: Int

    var id: String { channel }
    /// ⚠ Ad SUNUCUDAN gelir; gelmiyorsa kimliğin ilk 8 hanesi. Uydurma takma
    /// ad ÜRETİLMEZ — olmayan bir kişi gösterirdi.
    var displayName: String { peerUsername ?? String(peerId.prefix(8)) }
}

struct DmThreadsResponse: Decodable { let data: [DmThread] }
struct MarkReadBody: Encodable { let peerId: String }
struct MarkReadResponse: Decodable { let data: Sonuc; struct Sonuc: Decodable { let lastReadAt: String? } }

final class DmThreadsService {
    static let shared = DmThreadsService()
    private let client = APIClient()
    private init() {}

    func list(bearerToken: String) -> AnyPublisher<DmThreadsResponse, APIError> {
        client.send(
            Endpoint(path: "/chat/threads", method: .GET),
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    func markRead(peerId: String, bearerToken: String) -> AnyPublisher<MarkReadResponse, APIError> {
        client.send(
            Endpoint(path: "/chat/read", method: .POST),
            body: MarkReadBody(peerId: peerId),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
