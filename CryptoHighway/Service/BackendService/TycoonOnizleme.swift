//
//  TycoonOnizleme.swift
//  CryptoHighway
//
//  LFA Laser — pasif hasat ÖNİZLEMESİ (iOS Blok 348 · KARAR 112 D-2 · 54 · 53).
//
//  ═══ NİYE VAR ══════════════════════════════════════════════════════════════
//  Server `GET /v3/tycoon/overload/preview` ucunu "ekran soğuk açılışta boş
//  kalmasın" diye kurdu (`tycoon.service.ts` `previewPassiveHarvest`); iOS onu
//  hiç çağırmıyordu (çağıran 0): birikim, oran ve tavan ancak parayı TAHSİL
//  ETTİKTEN sonra görünüyordu. RN 340 (`LaserYieldCard`) önizlemeyle doğdu;
//  bu dosya iOS'un aynı durumlarını tek yerde, arayüzsüz tutar.
//
//  ═══ SÖZLEŞME ══════════════════════════════════════════════════════════════
//  `{ data: { pendingAmount, offlineHours, capped, baselineAt, calculatedAt,
//             canClaim, ratePerHour, maxHours } }` — sekiz alanın hepsi
//  ZORUNLU. Eksik alan, yanlış tip ya da rakam olmayan tutar dizesi yanıtın
//  tamamını OKUNAMADI yapar (RN `tycoonOnizlemeCoz` ile aynı kural): ekran
//  OFFLINE yazar, sıfırla doldurulmuş bir sayı UYDURMAZ.
//
//  ⚠ Bu dosyada oran, tavan ya da eşik SABİTİ yok ve olamaz: sayıların tek
//    kaynağı Server `hesaplaBirikim`dir (nöbet `laser_onizleme_guard`).
//

import Foundation

/// `GET /v3/tycoon/overload/preview` → `data`. Salt okur; claim ile aynı saf
/// fonksiyondan (Server `hesaplaBirikim`) gelir.
struct TycoonOnizleme: Decodable, Equatable {
    /// Şu an toplansa ödenecek P1X — Server dizesi (claim ile birebir).
    let pendingAmount: String
    let offlineHours: Double
    /// Ham süre Server tavanına ulaştı mı — olgu, aciliyet dili değil.
    let capped: Bool
    let baselineAt: String
    let calculatedAt: String
    /// KARAR 54 (b): `false` → birikim görünür, "Topla" yerine bağlama yolu.
    let canClaim: Bool
    /// Saat başına P1X — Server `RATE_META`.
    let ratePerHour: String
    /// Birikim tavanı (saat) — Server `RATE_META`.
    let maxHours: Double

    private enum CodingKeys: String, CodingKey {
        case pendingAmount, offlineHours, capped, baselineAt, calculatedAt, canClaim, ratePerHour, maxHours
    }

    init(pendingAmount: String, offlineHours: Double, capped: Bool, baselineAt: String,
         calculatedAt: String, canClaim: Bool, ratePerHour: String, maxHours: Double) {
        self.pendingAmount = pendingAmount
        self.offlineHours = offlineHours
        self.capped = capped
        self.baselineAt = baselineAt
        self.calculatedAt = calculatedAt
        self.canClaim = canClaim
        self.ratePerHour = ratePerHour
        self.maxHours = maxHours
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        pendingAmount = try c.decode(String.self, forKey: .pendingAmount)
        offlineHours = try c.decode(Double.self, forKey: .offlineHours)
        capped = try c.decode(Bool.self, forKey: .capped)
        baselineAt = try c.decode(String.self, forKey: .baselineAt)
        calculatedAt = try c.decode(String.self, forKey: .calculatedAt)
        canClaim = try c.decode(Bool.self, forKey: .canClaim)
        ratePerHour = try c.decode(String.self, forKey: .ratePerHour)
        maxHours = try c.decode(Double.self, forKey: .maxHours)
        // P1X tutarı: yalnız rakam (Server `amount.toString()`). Biçimsiz dize
        // okunamadı sayılır — `Double("abc") ?? 0` ile sıfır UYDURULMAZ.
        guard Self.tutarMi(pendingAmount), Self.tutarMi(ratePerHour),
              offlineHours.isFinite, maxHours.isFinite else {
            throw DecodingError.dataCorrupted(.init(
                codingPath: c.codingPath,
                debugDescription: "tycoon preview: tutar/oran rakam değil ya da süre sonlu değil"))
        }
    }

    static func tutarMi(_ s: String) -> Bool {
        !s.isEmpty && s.allSatisfy { $0.isASCII && $0.isNumber }
    }

    /// Toplanacak bir şey var mı — RN `veri.pendingAmount !== '0'`.
    var bekleyenVar: Bool { pendingAmount.contains { $0 != "0" } }
}

/// `{ data: … }` sarmalı. `data` ZORUNLU: yoksa yanıt okunamadı (OFFLINE).
struct TycoonOnizlemeYaniti: Decodable {
    let data: TycoonOnizleme
}

/// Önizleme okumasının üç hâli. "Okunamadı" ile "boş" AYRI şeylerdir.
enum LaserOnizlemeDurumu: Equatable {
    case yukleniyor
    /// Ağ/HTTP hatası ya da sözleşmeye uymayan gövde — ekran sayı göstermez.
    case cevrimdisi
    case okundu(TycoonOnizleme)
}

/// Kartın arayüzsüz hâli — `LFALaserView` yalnız bunu çizer (RN
/// `LaserYieldCard` durumlarıyla aynı: ready · none · OFFLINE · canClaim:false).
struct LaserHasatGorunumu: Equatable {
    enum Dugme: Equatable {
        case acik
        case kapali
        /// KARAR 53 (d/e): reddedilecek "Topla" çizilmez; ödül duvarı + bağlama.
        case odulDuvari
    }

    enum Durum: Equatable {
        case hazir
        case bos
        /// Tavan doldu — saat Server `maxHours`.
        case tavanDolu(saat: Double)
    }

    let yukleniyor: Bool
    let cevrimdisi: Bool
    /// Bekleyen birikim (P1X dizesi, Server). `nil` = sayı gösterilmez.
    let bekleyenP1X: String?
    /// Saat başına P1X (Server). `nil` = oran satırı yok.
    let oranP1X: String?
    /// Tavan saati (Server). `nil` = tavan yazılmaz.
    let tavanSaat: Double?
    let durum: Durum?
    let dugme: Dugme

    /// - Parameter sonucClaimed: son hasat yanıtının `claimed` alanı (yoksa `nil`).
    static func hesapla(_ onizleme: LaserOnizlemeDurumu, sonucClaimed: Bool?) -> LaserHasatGorunumu {
        switch onizleme {
        case .yukleniyor:
            return .init(yukleniyor: true, cevrimdisi: false, bekleyenP1X: nil, oranP1X: nil,
                         tavanSaat: nil, durum: nil, dugme: .kapali)
        case .cevrimdisi:
            return .init(yukleniyor: false, cevrimdisi: true, bekleyenP1X: nil, oranP1X: nil,
                         tavanSaat: nil, durum: nil, dugme: .kapali)
        case .okundu(let o):
            let durum: Durum
            if sonucClaimed == false {
                durum = .bos
            } else if o.capped {
                durum = .tavanDolu(saat: o.maxHours)
            } else {
                durum = o.bekleyenVar ? .hazir : .bos
            }
            let dugme: Dugme = !o.canClaim ? .odulDuvari : (o.bekleyenVar ? .acik : .kapali)
            return .init(yukleniyor: false, cevrimdisi: false, bekleyenP1X: o.pendingAmount,
                         oranP1X: o.ratePerHour, tavanSaat: o.maxHours, durum: durum, dugme: dugme)
        }
    }
}
