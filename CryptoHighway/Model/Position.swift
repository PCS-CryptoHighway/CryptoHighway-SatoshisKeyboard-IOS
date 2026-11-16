//
//  Positions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import Foundation

struct Position: Decodable, Identifiable {
    let id: String
    let orderId: String?
    let userId: String
    let symbol: String
    /// DONMUŞ tel kelimesi (ATTACK satırı için "LONG"). Doğrudan gösterilmez —
    /// `direction` yoksa yön bundan türetilir. Bkz. SideFormatter.swift.
    let side: String
    /// ADDITIVE, backend'in yeni alanı ("LONG"/"SHORT" — doğru semantik).
    /// Eski backend bu alanı göndermez → nil → `side` fallback'i devreye girer.
    /// (Swift `Decodable` bilmediği JSON anahtarlarını yok sayar, eksik
    /// opsiyonel anahtarı `decodeIfPresent` ile nil okur.)
    let direction: String?
    let leverage: Int?
    /// 2026-05-11 — Keyboard snapshot at position-creation time. Cap'lenmemiş
    /// gerçek internal level; UI tier/level'i bundan derive eder. Legacy
    /// pozisyonlarda null → caller fallback "Nx Long/Short".
    let keyboardLevel: Int?
    let fee: Int
    let entryPrice: String
    let sizeUsd: String
    let marginUsd: String
    var pnlUsd: String
    let status: String
    let liquidationPrice: String?
    let stopLossPrice: String?
    let takeProfitPrice: String?
    let closePrice: String?
    let closeReason: String?
    let openedAt: String
    let closedAt: String?
    let mode: String
    let source: String
    let signalLocked: Bool?
    let actioned: Bool
    /// Sunucudan gelen GEÇERLİ TP/SL bandı (additive). Eski backend göndermez →
    /// nil → sheet bandı göstermez; doğrulama HER HÂLDE sunucuda kalır.
    let tpSlBand: TpSlBand?
    /// Satırın kural sürümü (`SK_1` · `CH_13`; Blok 455-b, additive). `pnlUsd`'nin
    /// nasıl hesaplandığını söyler (`KlasikPnlKurali`). Eski sunucu göndermez → nil.
    var rulesVersion: String? = nil
    /// Harvest ile önceden ödenmiş kâr (P1X, Decimal metni; Blok 455-b, additive).
    /// CH_13 canlı tikinde düşülür (Server `payablePnl`). Eski sunucu → nil.
    var settledP1x: String? = nil
    /// X165 (KARAR 153): `pnlUsd`'nin fiyat anı (ISO, add-only). SK_1 açık satırda tik ≤ 5 sn ise
    /// Server yazar; CH_13 satırında ve eski sunucuda yok → sayı aynen, yaş satırı yok (K3).
    /// Canlı `pnlUpdate` (`applyPnL`) yayının `asOf`'unu buraya yazar.
    var pnlAsOf: String? = nil
    /// KARAR 162 (b): kapanışın DOLUMU (`/active-intel` Classic cevabına ekleme alanı; SK kapanış
    /// cevabındaki adla aynı, Server `satirdanKapanis`). `closePrice` mark tikidir ve anlamı değişmez.
    /// Çözümleme toleranslı (`KapanisDolumu`): metin ya da sayı okunur, eksik / null / bozuk = nil —
    /// alan yüzünden satır düşmez. Okuyucu doğrudan bunu değil `kapanisFiyati`nı okur.
    var exitPrice: KapanisDolumu? = nil

    /// KARAR 162 (a) + (c): «kapanış» rolündeki TEK sayı — dolum; alan yoksa (SK_1 olmayan eski satır,
    /// ya da alanı henüz taşımayan sunucu) `closePrice` (eski formül kaymasızdır, iki sayı eşittir).
    /// Classic «Entry / Close» · «Filled at» · ENGRAVE · Proving «closed at» · Reckoning bunu okur.
    /// RecordHall «THE TICK THAT CLOSED IT» bunu OKUMAZ: rolü seni alan tiktir, `closePrice` (karar d).
    var kapanisFiyati: String? { exitPrice?.metin ?? closePrice }
}

/// KARAR 162 (b) — `Position.exitPrice`'ın toleranslı çözücüsü. Sunucu dolumu metin (`"118000.5"`)
/// ya da sayı (`118000.5`) gönderebilir; ikisi de aynı metne iner (sayı `Decimal` olarak okunur:
/// `Double` kuruşu sessizce kırpar). Boş, sayı olmayan, sıfır / negatif ya da başka türde değer
/// `metin = nil` verir ve HİÇ hata atmaz: bir ekleme alanı yüzünden bütün liste düşmemeli
/// (ios_sozlesme_guard'ın kapattığı `keyNotFound` ailesi). null ya da eksik anahtar → `exitPrice == nil`.
struct KapanisDolumu: Decodable, Equatable {
    let metin: String?

    init(metin: String?) { self.metin = metin }

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let s = try? c.decode(String.self) {
            let t = s.trimmingCharacters(in: .whitespaces)
            if let d = Decimal(string: t, locale: Locale(identifier: "en_US_POSIX")), d > 0, Double(t) != nil {
                metin = t
            } else {
                metin = nil
            }
        } else if let d = try? c.decode(Decimal.self), d > 0, d.isFinite {
            metin = NSDecimalNumber(decimal: d).stringValue
        } else {
            metin = nil
        }
    }
}

/// TP/SL için sunucunun kabul ettiği aralık. Sayılar sunucudan gelir; istemci
/// hiçbir sınırı kendi hesaplamaz (aksi hâlde gösterilen ile kabul edilen
/// ayrışır — bandın tek kaynağı `tp-sl.band.ts`).
struct TpSlBand: Decodable, Equatable {
    /// **OTORİTE YÖN.** Donuk `Position.side` kelimesi matematiğin TERSİDİR
    /// (ATTACK satırı "LONG" taşır); yön sorusunun cevabı burasıdır.
    let direction: String?
    let entryPrice: String?
    let liquidationPrice: String?
    let stopLossMin: String?
    let stopLossMax: String?
    let stopLossAvailable: Bool?
    /// Stop odası yüzdesi = 100 / kaldıraç.
    let stopLossRoomPct: Double?
    let takeProfitMin: String?
    /// LONG'da üst sınır yoktur → nil.
    let takeProfitMax: String?
    /// Dolum, seviye DEĞİL tetikleyen tick fiyatıdır (§dolum dürüstlüğü).
    let fillIsTickPrice: Bool?

    private static func decimal(_ s: String?) -> Decimal? {
        guard let s, !s.isEmpty else { return nil }
        return Decimal(string: s, locale: Locale(identifier: "en_US_POSIX"))
    }

    var slMin: Decimal? { Self.decimal(stopLossMin) }
    var slMax: Decimal? { Self.decimal(stopLossMax) }
    var tpMin: Decimal? { Self.decimal(takeProfitMin) }
    var tpMax: Decimal? { Self.decimal(takeProfitMax) }
    var slAvailable: Bool { stopLossAvailable ?? true }
    /// Dar bant uyarısı eşiği — bant hâlâ KULLANILABİLİR ama tek tick atlayabilir.
    var isNarrow: Bool { (stopLossRoomPct ?? 100) < 0.5 }
}
