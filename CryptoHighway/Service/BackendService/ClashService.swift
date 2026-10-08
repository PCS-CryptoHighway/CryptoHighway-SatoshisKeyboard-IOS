//
//  ClashService.swift
//  CryptoHighway
//
//  CLASH — rekabetçi kart maçı, iOS istemcisi (M4f, 2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 İSTEMCİ HİÇBİR KURAL TAŞIMAZ. Kart gücü, alan etkisi, tur enerjisi,
// kazanan — hepsi SUNUCUDAN gelir. Burada tek bir `power` sabiti yoktur ve
// olmayacaktır: havuz dengelendiği gün iki kaynak ayrışır, oyuncu GÖRDÜĞÜNE
// göre karar verir ve BAŞKA bir kuralla yargılanır
// ([[feedback-muhur-kapsami-tiptir]]).
//
// ⚠ VE BU BİR KOLAYLIK DEĞİL, MODUN TEZİ: legacy `completeFightArena` kazananı
// İSTEMCİDEN alıyordu ve denetim onu CRITICAL işaretledi. Bu istemci sunucuya
// yalnız NİYET gönderir.
//
// ⚠ AÇILMAMIŞ BİLGİ İSTENMEZ: rakibin oynamadığı tur, açılmamış alanın etkisi
// — ikisini de sunucu zaten sorgudan düşürüyor. İstemci onları "eksik veri"
// diye tamamlamaya ÇALIŞMAZ; eksiklik burada bir KURALDIR.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

// MARK: - Modeller

/// Kart — katalogdan gelir, istemcide sabit tablo YOK.
struct ClashCard: Decodable, Identifiable, Equatable {
    let key: String
    let cost: Int
    let power: Int
    let yetenek: Yetenek?

    var id: String { key }

    struct Yetenek: Decodable, Equatable {
        /// `yalniz` · `yigin` · `sonSoz` · `direnc`
        let tur: String
        let deger: Int
    }
}

struct ClashPlay: Decodable, Equatable {
    let turn: Int
    let cardKey: String
    let slot: Int
}

/// Alan — `effect` **`nil` ise henüz AÇILMAMIŞ**, "etkisiz" DEĞİL.
/// İki hâli aynı çizmek, sızıntı yasağını görsel olarak yalanlardı.
struct ClashField: Decodable, Equatable {
    let slot: Int
    let pair: String
    let effect: String?
}

struct ClashView: Decodable, Equatable {
    let id: String
    let status: String
    let turn: Int
    let stake: Int
    let youAre: String
    let yourHand: [String]
    let yourPlays: [ClashPlay]
    let opponentPlays: [ClashPlay]
    let fields: [ClashField]
    let youSubmitted: Bool
    let opponentSubmitted: Bool
    let canRaise: Bool
    /// Kendi sıralama puanın. ⚠ Rakibinki YOK ve bu kasıtlı: rakibin puanını
    /// bilmek, çekilmesinin ona neye mal olacağını — yani ne kadar baskı
    /// altında olduğunu — okumaktır.
    let yourRankPoints: Int
    /// 🔴 GERÇEK çekilme bedeli, SUNUCUDAN. Ekran bunu HESAPLAMAZ: transfer
    /// `min(bahis, puanın)` ve formülü istemcide tekrar yazsaydım iki kopya
    /// bir gün ayrışır, oyuncu bir sayı görüp başka bir sayı ödemeye başlardı.
    let yourRetreatCost: Int
    let winnerId: String?
    let stakeAwarded: Int?
}

/// `GET /clashes` satırı — Server `listClashes` `select`inin birebir aynası
/// (`id · status · turn · raises · playerAId · playerBId`).
///
/// 🔴 "YOUR MATCHES" HİÇ GÖRÜNMÜYORDU (A-20 ölçümü, 2026-10-01): liste
/// `[ClashView]` diye çözülüyordu ve o tip `stake · youAre · yourHand …`
/// ister; sunucu bunları listede YOLLAMAZ. Açık maçı olan her oyuncuda çözme
/// düşüyor, `sessizHata` yutuyor, blok hiç çizilmiyordu. "Sıra sende" listede
/// yok — maçın kendi görünümünden okunur (`ClashSiraSende`).
struct ClashOzet: Decodable, Identifiable, Equatable {
    let id: String
    let status: String
    let turn: Int
    let raises: Int
    let playerAId: String
    let playerBId: String
}

/// "SIRA SENDE" — yalnız o maçın görünümü OKUNDUYSA ve sunucu
/// `youSubmitted == false` diyorsa. Görünüm yoksa iddia da yok.
enum ClashSiraSende {
    static func goster(_ gorunum: ClashView?) -> Bool {
        guard let gorunum else { return false }
        return !gorunum.youSubmitted
    }
}

struct ClashQueueState: Decodable, Equatable {
    let inQueue: Bool
    let waitedSeconds: Int?
    let points: Int?
    let windowPoints: Int?
}

struct ClashLadderRow: Decodable, Identifiable, Equatable {
    let userId: String
    let points: Int
    let wins: Int
    let losses: Int
    var id: String { userId }
}

struct ClashMove: Encodable { let cardKey: String; let slot: Int }

private struct ClashCardsResponse: Decodable { let data: [ClashCard] }
private struct ClashViewResponse: Decodable { let data: ClashView }
private struct ClashQueueResponse: Decodable { let data: ClashQueueState }
private struct ClashLadderResponse: Decodable { let data: [ClashLadderRow] }
private struct ClashListResponse: Decodable { let data: [ClashOzet] }
private struct ClashTurnBody: Encodable { let moves: [ClashMove] }
/// ⚠ `private` DEĞİL: `submitTurn` bu tipin içindeki `Sonuc`u DÖNDÜRÜYOR ve
/// Swift, dönüş tipi gizli olan bir metoda `internal` demiyor. İlk yazımım
/// private'tı ve derleyici haklı olarak reddetti — dar erişim iyidir ama
/// sözleşmenin kendisi görünür olmak zorunda.
struct ClashTurnResult: Decodable {
    let data: Sonuc
    struct Sonuc: Decodable { let turn: Int?; let revealed: Bool?; let status: String? }
}
private struct ClashQueueJoinResponse: Decodable { let data: Sonuc
    struct Sonuc: Decodable { let queued: Bool; let points: Int } }

// MARK: - Servis

final class ClashService {
    static let shared = ClashService()
    private let client = APIClient()
    private init() {}

    private func auth(_ t: String) -> [String: String] { ["Authorization": "Bearer \(t)"] }

    func cards(bearerToken: String) -> AnyPublisher<[ClashCard], APIError> {
        client
            .send(
                Endpoint(path: "/clashes/cards", method: .GET),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashCardsResponse) in r.data }
            .eraseToAnyPublisher()
    }

    func list(bearerToken: String) -> AnyPublisher<[ClashOzet], APIError> {
        client
            .send(
                Endpoint(path: "/clashes", method: .GET),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashListResponse) in r.data }
            .eraseToAnyPublisher()
    }

    func view(id: String, bearerToken: String) -> AnyPublisher<ClashView, APIError> {
        client
            .send(
                Endpoint(path: "/clashes/\(id)", method: .GET),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashViewResponse) in r.data }
            .eraseToAnyPublisher()
    }

    /// ⚠ `matchmakeOnce` sunucuda BU UCUN İÇİNDE koşuyor — istemci ayrıca bir
    /// "eşleştir" çağrısı yapmaz. İkinci bir tetikleyici, kuyruğu iki farklı
    /// ritimde işleten iki kaynak üretirdi.
    func queueState(bearerToken: String) -> AnyPublisher<ClashQueueState, APIError> {
        client
            .send(
                Endpoint(path: "/clashes/queue", method: .GET),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashQueueResponse) in r.data }
            .eraseToAnyPublisher()
    }

    func joinQueue(bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(
                Endpoint(path: "/clashes/queue", method: .POST),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashQueueJoinResponse) in r.data.queued }
            .eraseToAnyPublisher()
    }

    func leaveQueue(bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(
                Endpoint(path: "/clashes/queue", method: .DELETE),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (_: ClashTurnResult) in true }
            .eraseToAnyPublisher()
    }

    func ladder(bearerToken: String) -> AnyPublisher<[ClashLadderRow], APIError> {
        client
            .send(
                Endpoint(path: "/clashes/ladder", method: .GET),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashLadderResponse) in r.data }
            .eraseToAnyPublisher()
    }

    func submitTurn(id: String, moves: [ClashMove], bearerToken: String)
        -> AnyPublisher<ClashTurnResult.Sonuc, APIError>
    {
        client
            .send(
                Endpoint(path: "/clashes/\(id)/turn", method: .POST),
                body: ClashTurnBody(moves: moves),
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: ClashTurnResult) in r.data }
            .eraseToAnyPublisher()
    }

    func raise(id: String, bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(
                Endpoint(path: "/clashes/\(id)/raise", method: .POST),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (_: ClashTurnResult) in true }
            .eraseToAnyPublisher()
    }

    func retreat(id: String, bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(
                Endpoint(path: "/clashes/\(id)/retreat", method: .POST),
                body: Optional<EmptyRequestBody>.none,
                additionalHeaders: auth(bearerToken)
            )
            .map { (_: ClashTurnResult) in true }
            .eraseToAnyPublisher()
    }
}
