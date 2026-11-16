//
//  SKPnlAbonelikSahibi.swift
//  CryptoHighway · X359 (denetim tur 13 § 2, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Satır PnL aboneliği tek bir istek listesidir (`RealTimeService.desiredPnlPositionIds`); Piyasa ve Pro ayrı
//  `PositionsList`ler kurar. Çıkan ekranın boşaltması (`[]`) gelen ekranın aboneliğinden SONRA uygulanırsa gelenin satır
//  PnL'i durur. Sıra garanti değildi: boşaltma iki kuyruk sıçramasıyla, abonelik tek sıçramayla giriyordu; çıkan ekranın
//  `onDisappear`ı gelen ekranın `Task`ından sonraki turda da gelebilir (geçiş animasyonu).
//
//  ═══ KURAL ═══════════════════════════════════════════════════════════════════
//  Aboneliği yazan sahibidir (her `PositionsList` örneği kendi adıyla); sahipsiz yazım (ör. Sinyal listesi) sahipliği
//  bırakır. Boşaltma YALNIZ son yazanın kendisinden gelirse uygulanır — sıra ne olursa olsun gelen ekranın aboneliği
//  boşaltılamaz. Saf blok: Foundation dışında bağımlılık yok (nöbet `x358_piyasa_kalan_guard` swiftc altında KOŞAR).
//

import Foundation

struct SKPnlAbonelikSahibi: Equatable {
    private(set) var sahip: String?

    /// Abonelik yazıldı: yazan sahip olur (`nil` = sahipsiz yazım, sahiplik bırakılır).
    mutating func abone(_ yazan: String?) { sahip = yazan }

    /// Boşaltma isteği: yalnız son yazanınsa `true` (sahiplik de bırakılır).
    mutating func birakabilir(_ isteyen: String) -> Bool {
        guard sahip == isteyen else { return false }
        sahip = nil
        return true
    }
}
