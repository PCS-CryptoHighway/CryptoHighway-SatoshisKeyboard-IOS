//
//  HuntService.swift
//  CryptoHighway
//
//  AV DEFTERİ (THE HUNT) — defterin iOS kapısı (2026-09-12).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  Sunucu yarısı bugün canlıya alındı (`UserHunt` tablosu + üç uç). iOS'ta
//  çağıran yoktu: oyuncu ulaşamadığı şeyi işaretleyemiyordu.
//
//  ═══ EŞİK VE HAK SUNUCUNUN ════════════════════════════════════════════════
//  `slotTavani` · `bugunZincirVar` · `bugunHarcandi` üçü de `durum` cevabında
//  GELİR. İstemci hiçbirini kendi tablosundan hesaplamaz — iki yerde yazılan
//  bir kural bir gün ayrışır ve o gün hangisinin yalan söylediği görünmez.
//
//  ═══ MESAFE DİZE GELİR ════════════════════════════════════════════════════
//  P1X ölçeği JSON `number`ın güvenli tamsayı sınırını (2^53) aşabilir ve
//  orada SESSİZCE yuvarlanırdı. Hem gidiş hem dönüş yönünde dize taşınır.
//
import Combine
import Foundation

struct HuntSatiri: Decodable, Equatable, Identifiable {
    let slot: Int
    let hedefTuru: String?
    let hedefKodu: String?
    let categoryId: String?
    /// Bildirim ANINDAKİ mesafe — menzil bunun %10'u. Sonradan hesaplanmaz.
    let ilkMesafe: String?
    let ilanTarihi: Date?
    let menzilBildirildi: Bool
    /// Slot DAHA ÖNCE kullanıldı mı — ilk bildirimin bedelsizliğini belirler.
    let kullanildi: Bool

    var id: Int { slot }
    /// Slotta CANLI bir hedef var mı. Bırakılmış slot satırı KALIR, boşalır.
    var doluMu: Bool { hedefKodu != nil }
}

struct HuntDurumu: Decodable, Equatable {
    let slotlar: [HuntSatiri]
    let slotTavani: Int
    let seriGun: Int
    let muhurluTahta: Bool
    /// Bugün en az bir zincir kapandı mı — hakkın doğduğu yer.
    let bugunZincirVar: Bool
    let bugunHarcandi: Bool
}

private struct HuntDurumZarfi: Decodable { let data: HuntDurumu }

struct HuntBildirimSonucu: Decodable, Equatable {
    let slot: Int
    /// `BEDELSIZ` · `HAK_VAR` — sunucunun hükmü, istemci yeniden karar vermez.
    let hukum: String
    let hakHarcandi: Bool
}

private struct HuntBildirimZarfi: Decodable { let data: HuntBildirimSonucu }

private struct HuntBirakmaSonucu: Decodable { let slot: Int }
private struct HuntBirakmaZarfi: Decodable { let data: HuntBirakmaSonucu }

private struct HuntBildirimGovdesi: Encodable {
    let slot: Int
    let hedefTuru: String
    let hedefKodu: String
    let categoryId: String?
    /// ⚠ DİZE — sayı olarak gönderilseydi büyük P1X sessizce yuvarlanırdı.
    let ilkMesafe: String
}

final class HuntService {
    static let shared = HuntService()
    private let client = APIClient()
    private init() {}

    /// GET /hunt/durum — slotlar + tavan + hak durumu.
    func getDurum(bearerToken: String) -> AnyPublisher<HuntDurumu, APIError> {
        let endpoint = Endpoint(path: "/hunt/durum", method: .GET)
        let publisher: AnyPublisher<HuntDurumZarfi, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /hunt/bildir — boş slota ilk bildirim BEDELSİZ, değiştirmek hak ister.
    func bildir(
        slot: Int,
        hedefTuru: String,
        hedefKodu: String,
        categoryId: String?,
        ilkMesafe: String,
        bearerToken: String,
    ) -> AnyPublisher<HuntBildirimSonucu, APIError> {
        let endpoint = Endpoint(path: "/hunt/bildir", method: .POST)
        let publisher: AnyPublisher<HuntBildirimZarfi, APIError> = client.send(
            endpoint,
            body: HuntBildirimGovdesi(
                slot: slot, hedefTuru: hedefTuru, hedefKodu: hedefKodu,
                categoryId: categoryId, ilkMesafe: ilkMesafe,
            ),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// DELETE /hunt/:slot — hedefi bırak. HAK İSTEMEZ.
    func birak(slot: Int, bearerToken: String) -> AnyPublisher<Int, APIError> {
        let endpoint = Endpoint(path: "/hunt/\(slot)", method: .DELETE)
        let publisher: AnyPublisher<HuntBirakmaZarfi, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data.slot).eraseToAnyPublisher()
    }
}
