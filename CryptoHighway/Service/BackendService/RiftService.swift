//
//  RiftService.swift
//  CryptoHighway
//
//  MINERIFT — co-op derinlik koşusu, iOS istemcisi (M5f, 2026-08-28)
//

// ─────────────────────────────────────────────────────────────────────────────
// 🔴 İSTEMCİ HİÇBİR RIFT KURALI TAŞIMAZ. Direnç, kalan, sonraki anahtar
// derinliği, madencilik bekleme süresi — hepsi `GET .../rift` ile SUNUCUDAN
// gelir. Burada `direnc()` diye bir fonksiyon yoktur ve olmayacaktır: denge
// ayarlandığı gün ekran bir sayı gösterir, sunucu başka bir sayıyla hüküm
// verirdi ([[feedback-muhur-kapsami-tiptir]]).
//
// 🔴 VE GİZLİ ANAHTAR TAŞIMAZ. `/photon` üçüncü-taraf entegrasyonlar için bir
// API anahtarı ister; native uygulamaya gömülen anahtar IPA'dan çıkarılabilir
// ve o anahtar **P1X BASAN** `mine` ucunu açar. Sunucu 2026-08-28'de
// BİRİNCİ-TARAF yolunu açtı: anahtar yoksa yetki KULLANICI KİMLİĞİDİR ve hız
// sınırı kullanıcı başına uygulanır. Bu yüzden burada yalnız `Authorization`
// başlığı var.
//
// ⚠ DERİNLİK KADRONUNDUR: havuz TÜM aktif katılımcıların madenciliğidir.
// Kişisel katkı ayrı alandır (`yourMined`) ve ikisi KARIŞTIRILMAZ.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

struct RiftState: Decodable, Equatable {
    let photonRoomId: String
    let status: String
    let tier: String?
    /// ⚠ `Int` — şemada `dimension Int` (aynı kusurun ikizi, aynı turda kapandı).
    let dimension: Int?
    /// Kadronun ORTAK derinliği.
    let depth: Int
    /// Bu derinliği geçmek için gereken toplam madencilik.
    let resistance: Int
    /// Bir sonraki derinliğe kalan.
    let remaining: Int
    /// Havuzun toplamı (kadro).
    let pooled: Int
    /// Bu oyuncunun kendi katkısı.
    let yourMined: Int
    let activePlayers: Int
    /// Sonraki anahtar hangi derinlikte — **yoksa `nil`**, 0 değil.
    let nextKeyDepth: Int?
    /// Madencilik bekleme süresi — istemci kendi sabitini TUTMAZ.
    let mineCooldownMs: Int
}

struct RiftRoom: Decodable, Equatable {
    let id: String
    let hostId: String
    let photonRoomId: String
    let maxPlayers: Int
    let status: String
    let visibility: String?
    let tier: String?
    /// 🔴 `Int`, `String` DEĞİL — VE BUNU ANCAK LOG SÖYLEDİ.
    ///
    /// Şemada `dimension Int @default(1)`. `String?` yazmıştım ve decode
    /// `typeMismatch` ile düşüyordu; hata SESSİZ yutulduğu için ekran
    /// *"odan yok"* diyordu — oyuncu var olan riftini kaybetmiş sanıyordu.
    /// Kusur tek satırdı, ama onu görünür kılan şey hatayı SESLİ yapmaktı
    /// ([[feedback_vakum_basari]]: sessiz bir düşüş, başarıyla aynı şekle sahip).
    let dimension: Int?
    let depth: Int?
}

struct RiftKey: Decodable, Equatable {
    let tier: String
    let earnedIn: String
    let earnedAt: String
}

struct RiftKeys: Decodable, Equatable {
    let keys: [RiftKey]
    let unlockedTiers: [String]
}

private struct RiftStateResponse: Decodable { let data: RiftState }
private struct RiftRoomResponse: Decodable { let data: RiftRoom }
/// ⚠ `data` OPSİYONEL: sunucu "odan yok" durumunda `null` döner ve bu bir
/// HATA değil. Zorunlu yazsaydım decode düşer, ekran hata gösterirdi.
private struct RiftMyRoomResponse: Decodable { let data: RiftRoom? }
private struct RiftKeysResponse: Decodable { let data: RiftKeys }
// ⚠ 204'ÜN KANONİK TİPİ `EmptyResponseBody` — VE BUNU KARE ÖĞRETTİ.
//
// 🔴 İlk yazımım `{ data: Bos? }` idi. `mine` ve `leave` **204 döndürüyor,
// yani GÖVDESİZ** — ve boş bir gövde hiçbir şeye decode edilemez. Ekran
// *"Decoding Error: Veriler doğru biçimde okunamadı"* gösterdi: uç çalışıyor,
// istemci sözleşmeyi yanlış yazmıştı. Testler bunu göremezdi (servis
// katmanını çağırıyorlar, HTTP'yi değil); **kare gördü.**
//
// ⚠ Ve mekanizma ZATEN VARDI: `APIClient` 204'te `ResponseBody`nin
// `EmptyResponseBody` olup olmadığına bakıyor. Kendi tipimi yazmak, var olan
// kanonu görmemekti ([[feedback_yokluk_iddiasi]]: "yok" demek kapsam ister).

private struct CreateRoomBody: Encodable {
    let photonRoomId: String
    let items: [String]
    let actorNumber: Int
    let visibility: String
    let tier: String?
}
private struct JoinRoomBody: Encodable { let actorNumber: Int }

final class RiftService {
    static let shared = RiftService()
    private let client = APIClient()
    private init() {}

    private let kok = "/photon/minerift/rooms"
    private func auth(_ t: String) -> [String: String] { ["Authorization": "Bearer \(t)"] }

    func createRoom(photonRoomId: String, actorNumber: Int, visibility: String,
                    tier: String?, bearerToken: String) -> AnyPublisher<RiftRoom, APIError> {
        client
            .send(
                Endpoint(path: kok, method: .POST),
                body: CreateRoomBody(photonRoomId: photonRoomId, items: [],
                                     actorNumber: actorNumber, visibility: visibility, tier: tier),
                additionalHeaders: auth(bearerToken)
            )
            .map { (r: RiftRoomResponse) in r.data }
            .eraseToAnyPublisher()
    }

    /// Çağıranın aktif odası — **yoksa `nil`, hata DEĞİL.**
    ///
    /// 🔴 BU UÇ BİR ÇIKMAZI KAPATIYOR: oyuncu rift açıp ekrandan çıkınca geri
    /// döndüğünde ekran yine "RIFT AÇ" diyordu ve basınca sunucu haklı olarak
    /// **409 "zaten aktif odan var"** dönüyordu. Kural doğruydu, ÇIKIŞ yoktu.
    func myRoom(bearerToken: String) -> AnyPublisher<RiftRoom?, APIError> {
        client
            .send(Endpoint(path: "\(kok)/mine", method: .GET),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (r: RiftMyRoomResponse) in r.data }
            .eraseToAnyPublisher()
    }

    func room(photonRoomId: String, bearerToken: String) -> AnyPublisher<RiftRoom, APIError> {
        client
            .send(Endpoint(path: "\(kok)/\(photonRoomId)", method: .GET),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (r: RiftRoomResponse) in r.data }
            .eraseToAnyPublisher()
    }

    /// 🔴 Ekranın gösterdiği HER sayı buradan gelir.
    func state(photonRoomId: String, bearerToken: String) -> AnyPublisher<RiftState, APIError> {
        client
            .send(Endpoint(path: "\(kok)/\(photonRoomId)/rift", method: .GET),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (r: RiftStateResponse) in r.data }
            .eraseToAnyPublisher()
    }

    func join(photonRoomId: String, actorNumber: Int, bearerToken: String)
        -> AnyPublisher<Bool, APIError> {
        client
            .send(Endpoint(path: "\(kok)/\(photonRoomId)/join", method: .POST),
                  body: JoinRoomBody(actorNumber: actorNumber), additionalHeaders: auth(bearerToken))
            .map { (_: EmptyResponseBody) in true }
            .eraseToAnyPublisher()
    }

    func start(photonRoomId: String, bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(Endpoint(path: "\(kok)/\(photonRoomId)/start-game", method: .POST),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (_: EmptyResponseBody) in true }
            .eraseToAnyPublisher()
    }

    func mine(photonRoomId: String, bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(Endpoint(path: "\(kok)/\(photonRoomId)/mine", method: .POST),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (_: EmptyResponseBody) in true }
            .eraseToAnyPublisher()
    }

    func leave(photonRoomId: String, bearerToken: String) -> AnyPublisher<Bool, APIError> {
        client
            .send(Endpoint(path: "\(kok)/\(photonRoomId)/leave", method: .POST),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (_: EmptyResponseBody) in true }
            .eraseToAnyPublisher()
    }

    func keys(bearerToken: String) -> AnyPublisher<RiftKeys, APIError> {
        client
            .send(Endpoint(path: "\(kok)/keys", method: .GET),
                  body: Optional<EmptyRequestBody>.none, additionalHeaders: auth(bearerToken))
            .map { (r: RiftKeysResponse) in r.data }
            .eraseToAnyPublisher()
    }
}
