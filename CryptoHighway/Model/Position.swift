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
