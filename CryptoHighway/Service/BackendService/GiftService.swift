//
//  GiftService.swift
//  CryptoHighway
//
//  HEDİYE — `POST /gifts` istemcisi (M3, 2026-08-27).
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ ÜÇ KISIT SUNUCUDA, BURADA TEKRARLANMAZ.
//
// Sunucu üç şeyi birden denetliyor ve üçü de EKONOMİ kararı:
//   1. YALNIZ ARKADAŞA — rastgele hesaplara hediye, çoklu-hesap üzerinden
//      değer aklamanın en kolay yolu. Arkadaşlık karşılıklı onay ister ve
//      o sürtünme kasıtlı.
//   2. ENGELLİ İLİŞKİDE YOK — engelleme bir KORUMADIR; hediye onu delen bir
//      bildirim kanalı olamaz.
//   3. PARA HEDİYE EDİLEMEZ — yalnız item. Para hediyesi iki hesabın
//      bakiyesini serbestçe birleştirir ve tüm günlük sınırlar anlamını
//      yitirir.
//
// 🔴 VE EN AĞIRI BURADA DA DEĞİL: gerçek parayla alınmış bir kopya
// (`origin: PURCHASE`) hediye EDİLEMEZ. O kapı `transferUserItem`in
// İÇİNDEDİR (GEREK-1353) — nakit→Gold aklama rayının kapandığı yer. Hediye
// onu MİRAS ALIR. İstemci bu kuralı ne bilir ne tekrarlar; yalnız sunucunun
// hata kodunu oyuncuya doğru cümleyle söyler.
//
// ⚠ İstemci tarafında bir "hediye edilebilir mi" ön-denetimi YAZILMADI ve bu
// bilinçli: iki yerde iki kural bir gün ayrışır ve o gün istemci yanlış
// olanı gösterir. Tek gerçek sunucudadır.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

struct SendGiftBody: Encodable {
    let toUserId: String
    let userItemId: String
    let quantity: Int
}

struct SendGiftResponse: Decodable {
    let data: Sent

    struct Sent: Decodable {
        let userItemId: String
        let toUserId: String
        let quantity: Int
    }
}

final class GiftService {
    static let shared = GiftService()
    private let client = APIClient()
    private init() {}

    /// Bir arkadaşa item hediye et.
    ///
    /// - `toUserId`: `GET /friends` satırının `id` alanı (kullanıcı adı DEĞİL —
    ///   arkadaş listesi zaten kimliği taşıyor, isim çözümüne gerek yok).
    /// - `userItemId`: envanter satırının kimliği; item kodu değil, çünkü
    ///   aynı item farklı seviyelerde ayrı satırlarda durur.
    func sendGift(toUserId: String, userItemId: String, quantity: Int, bearerToken: String)
        -> AnyPublisher<SendGiftResponse, APIError>
    {
        let endpoint = Endpoint(path: "/gifts", method: .POST)
        return client.send(
            endpoint,
            body: SendGiftBody(
                toUserId: toUserId,
                userItemId: userItemId,
                quantity: quantity
            ),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
