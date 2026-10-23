//
//  SeferService.swift
//  CryptoHighway
//
//  SEFER (THE OUTBOUND) — yolun iOS kapısı (2026-09-12).
//
//  ═══ NİYE VAR ═════════════════════════════════════════════════════════════
//  Sunucu yarısı bugün canlıya alındı (`/sefer/durum` · `/sefer/gonder` ·
//  `/sefer/topla`, `Sefer` tablosu, ödeme idempotent). iOS tarafında çağıran
//  yoktu: oyuncu kazandığı bir parçayı yollayamıyordu.
//
//  ═══ EŞİK, ORAN VE PENCERE SUNUCUNUN ═════════════════════════════════════
//  Katalog `durum` cevabında GELİR: pencereler, kalibrasyon basamakları,
//  slotlar, metinler. İstemci hiçbirini kendi tablosundan basmaz. İki yerde
//  yazılan bir oran bir gün ayrışır ve o gün hangisinin yalan söylediği
//  görünmez.
//
//  ═══ GERİ SAYIM YOK ═══════════════════════════════════════════════════════
//  Sunucu MUTLAK dönüş anını döndürür (`donus`), kalan süreyi değil. Ekran
//  "DÖNÜŞ 21:40" yazar, "kalan 03:12" değil: geri sayan bir sayaç hem
//  üretilmiş aciliyettir hem de ölçülmemiş bir kare maliyetidir.
//
import Combine
import Foundation

// ⚠ `SeferKirilimi` BURADA YENİDEN TANIMLANMAZ. Mühürlü çekirdek
//   (`Components/LFAGame/Sefer/SeferCekirdegi.swift`) onu zaten tanımlıyor ve
//   `CodingKeys` ile tel anahtarını (`saat` → `saatSayisi`) çiviliyor. İkinci
//   bir tanım, sunucunun sözleşmesini İKİ yerde yazmak olurdu; ayrıştıkları
//   gün hangisinin yalan söylediği görünmezdi.

struct SeferSatiri: Decodable, Equatable, Identifiable {
    let id: String
    let userItemId: String
    /// Tel: `saat` — sefer süresi, TAM saat (sunucu `Number.isInteger` kapısı).
    /// ⚠ Ad ayrıştırılır: depoda `saat` ADLI başka bir alan BÖLMEYLE üretiliyor
    ///   (season-chain) ve nöbet adı depo geneli eşler. Çekirdek de aynı
    ///   çözümü kullanıyor — iki farklı çözüm bir gün ayrışır.
    let saatSayisi: Int
    let baslangic: Date
    let donus: Date
    /// Sunucunun hükmü — istemci saat karşılaştırması YAPMAZ.
    let dondu: Bool
    let kirilim: SeferKirilimi

    enum CodingKeys: String, CodingKey {
        case id, userItemId, baslangic, donus, dondu, kirilim
        case saatSayisi = "saat"
    }
}

struct SeferPenceresi: Decodable, Equatable, Identifiable {
    /// Tel: `saat` — pencere uzunluğu, TAM saat (4 · 8 · 12).
    let saatSayisi: Int
    let acilisSeriGunu: Int
    var id: Int { saatSayisi }

    enum CodingKeys: String, CodingKey {
        case acilisSeriGunu
        case saatSayisi = "saat"
    }
}

/// Kalibrasyon basamağı — merdivenin bir kademesi.
///
/// ⚠ `en`/`tr` ALANLARI BİLEREK ÇÖZÜLMEZ. Sunucu iki dili de gönderiyor ama
///   ekran CİHAZIN dilinde yazar ve o karar `Sefer.strings` tablosundadır
///   (`sefer.calibration.<kod>.name` · `.lore`). Sunucudan gelen şey EŞİK ve
///   ORANDIR — sayı sunucunun, cümle tablonun. Aynı cümleyi iki yerden basmak
///   ayrışma üretir ve ayrışan gün hangisinin yalan söylediği görünmez.
struct SeferBasamagi: Decodable, Equatable, Identifiable {
    let kod: String
    let basamak: Int
    /// Bu basamakta saatlik temel oran.
    let saatlikP1x: Int
    /// Basamağı açmanın P1X bedeli — KAZANILMIŞ para, Gold değil.
    let bedelP1x: Int
    /// Basamağı açan zincir sayısı. Sayacı ilerleten TEK şey budur.
    let zincirHedefi: Int
    var id: Int { basamak }
}

/// Sefer slotu — aynı anda kaç parça yolda olabilir.
/// Satın alınabilen slot YOKTUR; üçü de kazanımla açılır.
struct SeferSlotu: Decodable, Equatable, Identifiable {
    let kod: String
    let sira: Int
    var id: Int { sira }
}

struct SeferKatalogu: Decodable, Equatable {
    let pencereler: [SeferPenceresi]
    let basamaklar: [SeferBasamagi]
    let slotlar: [SeferSlotu]
}

/// Açık kalibrasyon penceresi (KARAR 128) — Server `KalibrasyonPenceresi` ile birebir.
/// İlerleme bir SAYAÇTIR, zamanlayıcı değil: `atilan` = pencerede atılan temiz LFA zinciri.
struct SeferKalibrasyonPenceresi: Decodable, Equatable {
    let hedefBasamak: Int
    let atilan: Int
    let hedef: Int
}

/// Server `KalibrasyonDurumu` ile birebir. Dolmuş pencereyi SUNUCU mühürler
/// (okuma anında); istemci basamağı kendisi ilerletmez.
struct SeferKalibrasyonDurumu: Decodable, Equatable {
    let basamak: Int
    let pencere: SeferKalibrasyonPenceresi?
}

struct SeferDurumu: Decodable, Equatable {
    let acik: [SeferSatiri]
    let slotTavani: Int
    let seriGun: Int
    let kalibrasyonBasamagi: Int
    let temelSaatlikP1x: Int
    /// KARAR 128 — yalnız `SK_SEFER_KALIBRASYON_ENABLED` açıkken gövdede.
    /// Alan YOKSA «YATIR» düğmesi doğmaz; istemci bayrağı kendisi tahmin etmez.
    let kalibrasyon: SeferKalibrasyonDurumu?
    let katalog: SeferKatalogu
}

private struct SeferDurumZarfi: Decodable { let data: SeferDurumu }

struct SeferGonderSonucu: Decodable, Equatable {
    let seferId: String
    let donus: Date
    let kirilim: SeferKirilimi
}

private struct SeferGonderZarfi: Decodable { let data: SeferGonderSonucu }

struct SeferToplamaSonucu: Decodable, Equatable {
    let seferId: String
    let toplandi: Bool
    /// `true` ise ödeme ZATEN yapılmıştı — tören YOK.
    let tekrar: Bool
    let odenenP1x: Int
}

private struct SeferToplamaZarfi: Decodable { let data: SeferToplamaSonucu }

/// Server `KalibrasyonYatirSonucu` ile birebir. Bedel KAZANILMIŞ P1X'tir ve iade edilmez.
struct SeferKalibrasyonSonucu: Decodable, Equatable {
    let hedefBasamak: Int
    let bedelP1x: Int
    let durum: SeferKalibrasyonDurumu
}

private struct SeferKalibrasyonZarfi: Decodable { let data: SeferKalibrasyonSonucu }

private struct SeferGonderGovdesi: Encodable {
    let userItemId: String
    /// Tel: `saat` — gidiş yönünde de aynı ad ayrımı korunur.
    let saatSayisi: Int

    enum CodingKeys: String, CodingKey {
        case userItemId
        case saatSayisi = "saat"
    }
}

private struct SeferToplaGovdesi: Encodable { let seferId: String }

final class SeferService {
    static let shared = SeferService()
    private let client = APIClient()
    private init() {}

    /// GET /sefer/durum — açık seferler + slot tavanı + katalog.
    func getDurum(bearerToken: String) -> AnyPublisher<SeferDurumu, APIError> {
        let endpoint = Endpoint(path: "/sefer/durum", method: .GET)
        let publisher: AnyPublisher<SeferDurumZarfi, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /sefer/gonder — kırılım GÖNDERİM anında yazılır ve bir daha değişmez.
    func gonder(userItemId: String, saat: Int, bearerToken: String)
        -> AnyPublisher<SeferGonderSonucu, APIError> {
        let endpoint = Endpoint(path: "/sefer/gonder", method: .POST)
        let publisher: AnyPublisher<SeferGonderZarfi, APIError> = client.send(
            endpoint,
            body: SeferGonderGovdesi(userItemId: userItemId, saatSayisi: saat),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /sefer/topla — erken toplama sunucuda reddedilir, ödeme idempotent.
    func topla(seferId: String, bearerToken: String)
        -> AnyPublisher<SeferToplamaSonucu, APIError> {
        let endpoint = Endpoint(path: "/sefer/topla", method: .POST)
        let publisher: AnyPublisher<SeferToplamaZarfi, APIError> = client.send(
            endpoint,
            body: SeferToplaGovdesi(seferId: seferId),
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }

    /// POST /sefer/kalibrasyon — sıradaki basamağın penceresini açar (KARAR 128).
    /// Gövde YOK: hedef her zaman `basamak + 1`, bedel katalogdan; ikisi de sunucunun.
    func kalibrasyonYatir(bearerToken: String) -> AnyPublisher<SeferKalibrasyonSonucu, APIError> {
        let endpoint = Endpoint(path: "/sefer/kalibrasyon", method: .POST)
        let publisher: AnyPublisher<SeferKalibrasyonZarfi, APIError> = client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"],
        )
        return publisher.map(\.data).eraseToAnyPublisher()
    }
}
