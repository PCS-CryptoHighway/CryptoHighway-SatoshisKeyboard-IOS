//
//  LedgerService.swift
//  CryptoHighway
//
//  WHAT REMAINS — sıfırlanmayan defterin iOS kapısı (2026-09-11).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  Sunucuda `GET /ledger` ve `POST /ledger/claim` CANLI (mount: `app.ts` →
//  `app.use('/ledger', defterRouter)`), ödeme idempotent ve eşik SUNUCUDA
//  doğrulanıyor. iOS tarafında ÇAĞIRAN YOKTU: oyuncu ömür boyu biriken dört
//  sayacını göremiyor ve hak ettiği basamağı alamıyordu. Emek birikiyor,
//  karşılığı söylenmiyordu.
//
//  ═══ EŞİK VE ÖDÜL İSTEMCİDE YOK ══════════════════════════════════════════
//  Katalog (ad · satır · eşik · ödül) SUNUCUDAN gelir. İstemci hiçbir sayıyı
//  kendi tablosundan basmaz: iki yerde yazılan bir eşik bir gün ayrışır ve o
//  gün hangisinin yalan söylediği görünmez.
//
import Combine
import Foundation

/// Ömür boyu biriken bir sayaç. `deger` DİZEDİR — sunucu büyük sayıyı
/// taşmadan taşısın diye; ekranda olduğu gibi basılır, YUVARLANMAZ.
struct LedgerSayac: Decodable, Equatable, Identifiable {
    let kod: String
    let deger: String
    var id: String { kod }
}

/// Bir basamağın oyuncuya göre hâli.
struct LedgerBasamak: Decodable, Equatable, Identifiable {
    let kod: String
    /// O sayacın şu anki değeri (eşikle kıyas SUNUCUDA yapıldı).
    let ilerleme: Int
    /// Eşiğe ULAŞILDI mı — sunucunun hükmü.
    let ulasildi: Bool
    /// Daha önce TOPLANDI mı — ödeme idempotent.
    let toplandi: Bool
    var id: String { kod }
}

/// Katalog satırı — ad, cümle ve ödül SUNUCUNUNDUR.
struct LedgerKatalogBasamak: Decodable, Equatable, Identifiable {
    let kod: String
    let sayac: String
    let esik: Int
    let adEn: String
    let satirEn: String
    let satirTr: String
    let odulGold: Int
    let kanal: String
    var id: String { kod }
}

struct LedgerKatalogSayac: Decodable, Equatable, Identifiable {
    let kod: String
    let adEn: String
    let adTr: String
    let tur: String
    let kanal: String
    var id: String { kod }
}

struct LedgerKatalog: Decodable, Equatable {
    let ad: String
    let mantra: String
    let sayaclar: [LedgerKatalogSayac]
    let basamaklar: [LedgerKatalogBasamak]
}

struct LedgerDurum: Decodable, Equatable {
    let sayaclar: [LedgerSayac]
    let basamaklar: [LedgerBasamak]
    /// Ödül ALINABİLİR mi — misafir hesapta `false`. Sunucunun kararı;
    /// istemci `linkedAt` gibi bir alandan TÜRETMEZ.
    let odulUygun: Bool?
    let katalog: LedgerKatalog
}

private struct LedgerDurumZarfi: Decodable { let data: LedgerDurum }

/// Toplama sonucu — `tekrar` true ise ödeme zaten yapılmıştı (idempotent).
struct LedgerToplamaSonucu: Decodable, Equatable {
    let basamakKodu: String
    let toplandi: Bool
    let tekrar: Bool
    let odulGold: Int
}

private struct LedgerToplamaZarfi: Decodable { let data: LedgerToplamaSonucu }

private struct LedgerClaimBody: Encodable { let rung: String }

final class LedgerService {
    static let shared = LedgerService()
    private let client = APIClient()
    private init() {}

    /// GET /ledger — sayaçlar · basamaklar · katalog.
    func getLedger(bearerToken: String) -> AnyPublisher<LedgerDurum, APIError> {
        let endpoint = Endpoint(path: "/ledger", method: .GET)
        let publisher: AnyPublisher<LedgerDurumZarfi, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /ledger/claim — eşik SUNUCUDA doğrulanır, ödeme idempotenttir.
    func claim(rung: String, bearerToken: String) -> AnyPublisher<LedgerToplamaSonucu, APIError> {
        let endpoint = Endpoint(path: "/ledger/claim", method: .POST)
        let publisher: AnyPublisher<LedgerToplamaZarfi, APIError> = client.send(
            endpoint,
            body: LedgerClaimBody(rung: rung),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
