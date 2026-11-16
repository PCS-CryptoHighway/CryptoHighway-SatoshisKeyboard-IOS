//
//  SKYenidenDeneme.swift
//  CryptoHighway · X358 (denetim tur 13 § 8, 2026-11-17)
//
//  Fun › Piyasa'nın klavye yuvası isteği (`/v3/badges`) görünüş başına tek atıştı: düşerse ekran yeniden açılana dek
//  bilinmeyen hâl kalıyordu (tuşlar kapalı). Ekran görünürken düşen istek GERİ ÇEKİLEREK yeniden istenir: 2 → 4 → 8 …
//  en çok 60 sn arayla, uçan istek varken hiç; önbellek dolunca döngü biter. İstek fırtınası yok.
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x358_piyasa_kalan_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKYenidenDeneme {
    static let ilkSn: UInt64 = 2
    static let tavanSn: UInt64 = 60

    /// Bir sonraki bekleme: iki katı, tavanla sınırlı.
    static func sonraki(_ sn: UInt64) -> UInt64 { min(sn * 2, tavanSn) }

    /// Yeniden istenir mi: önbellek boş, son istek düştü (nedeni var), uçan istek yok.
    static func istenir(onbellekBos: Bool, hataVar: Bool, ucuyor: Bool) -> Bool { onbellekBos && hataVar && !ucuyor }
}
