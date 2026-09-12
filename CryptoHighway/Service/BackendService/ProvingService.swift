//
//  ProvingService.swift
//  CryptoHighway
//
//  SINANMA DEFTERİ (THE PROVING) — defterin iOS kapısı (2026-09-12).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  Quantum Reforge oyuncuya bir sayı gösteriyor ("bu denemede şansın %25"),
//  zar atılıyor, sonuç dönüyor ve o sayı ATILIYORDU. Sunucu yarısı bugün
//  indi (`UserReforgeAttempt` + `GET /refinement/proving`) ama iOS'ta çağıran
//  YOKTU: defter yazıyordu, kimse okuyamıyordu.
//
//  ═══ HESAP SUNUCUNUN — İSTEMCİ YENİDEN HESAPLAMAZ ═════════════════════════
//  `gosterilen` · `senin` · `bantPuan` · `kademe` üçü de cevapta GELİR.
//  İstemci bunları kendi tablosundan türetmez; iki yerde yazılan bir sayı bir
//  gün ayrışır ve o gün hangisinin yalan söylediği GÖRÜNMEZ. Merdivenin
//  eşikleri sunucudaki bildirimde yaşıyor (`SAYIM_MERDIVENI`).
//
//  ═══ NULL BİR HÂLDİR, SIFIR DEĞİL ═════════════════════════════════════════
//  Defter boşken `gosterilen`/`senin`/`bantPuan` `null` gelir — `0` DEĞİL.
//  `0` "%0 gösterildi" diye okunurdu ve bu bir YALANDIR. Tipler bu yüzden
//  `Double?`; istemci `?? 0` YAPMAZ, boş hâli AYRI çizer.
//
import Combine
import Foundation

/// Sunucunun `defteriOku` çıktısının birebir aynası.
struct ProvingOkumasi: Decodable, Equatable {
    let deneme: Int
    let karsilik: Int
    /// İLAN EDİLEN oranların ortalaması (0-100). Defter boşken `nil`.
    let gosterilen: Double?
    /// YAŞANAN oran (0-100). Defter boşken `nil`.
    let senin: Double?
    /// %95 iki yönlü yarım genişlik (puan). Defter boşken `nil`.
    let bantPuan: Double?
    /// Bu sayıda yüzde BASILIR mı — kararı sunucu verir.
    let yuzdeGoster: Bool
    /// "kanıt" dili açıldı mı.
    let kanitDili: Bool
    let kademe: ProvingKademesi
    /// Defterin İLK satırının tarihi. `nil` ise defter hiç açılmamıştır.
    let acilisTarihi: Date?
    /// Okumanın tavanı ve kırpılıp kırpılmadığı — sessiz kırpma sayıyı yalan yapar.
    let tavan: Int
    let kirpildi: Bool
    /// Defterin SATIRLARI — en yeni üstte. Alt toplam bir ÖZETTİR; "%25 dendi"
    /// cümlesi ancak satır görülünce sınanabilir.
    let satirlar: [ProvingSatiri]
}

struct ProvingSatiri: Decodable, Equatable, Identifiable {
    let tarih: Date
    let itemCode: String
    let seviye: Int
    /// 🔴 DİZE — sunucu `Decimal(7,4)` kolonunu OLDUĞU GİBİ gönderir.
    ///   `Double`a çevirip yeniden biçimlemek, defterin tek işini (sayıyı
    ///   DEĞİŞTİRMEDEN taşımak) riske atardı.
    let gosterilenOran: String
    let parsomen: Int
    let esitSeviyeKurbani: Bool
    let tuttu: Bool

    var id: String { "\(tarih.timeIntervalSince1970)-\(itemCode)-\(seviye)" }
}

struct ProvingKademesi: Decodable, Equatable {
    let kimlik: String
    let enAzDeneme: Int
    let bantPuan: Int
    let yuzdeGoster: Bool
    let kanitDili: Bool
    let token: String
}

private struct ProvingZarfi: Decodable { let data: ProvingOkumasi }

final class ProvingService {
    static let shared = ProvingService()
    private let client = APIClient()
    private init() {}

    /// GET /refinement/proving — TOKEN SAHİBİNİN KENDİ defteri.
    ///
    /// ⚠ Kullanıcı kimliği gövdeden/sorgudan GEÇMEZ. Defter bir kanıt
    ///   belgesidir; başkasının defterini okutan bir parametre onu
    ///   kopyalanabilir yapardı.
    func getDefter(bearerToken: String) -> AnyPublisher<ProvingOkumasi, APIError> {
        let endpoint = Endpoint(path: "/refinement/proving", method: .GET)
        let publisher: AnyPublisher<ProvingZarfi, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
