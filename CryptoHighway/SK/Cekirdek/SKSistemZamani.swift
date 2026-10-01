//
//  SKSistemZamani.swift
//  CryptoHighway · SK çekirdeği (M5 · I6-b)
//
//  ÜRETİMİN ZAMAN KAYNAĞI — `SKSaat`in saflığı burada biter
//  ========================================================
//
//  `SKSaat` hiçbir saati kendi okumaz (başlığı › SAF); iki zamanı da bir
//  `SKZamanKaynagi`ndan alır. Ölçümde sabit sayılar verilir, üretimde BU
//  dosya. Sistem okuması uygulamada yalnız burada yaşar: bir gün kaynak
//  değişirse (ör. NTP) değişecek tek yer.
//
//  ═══ İKİ OKUMA ═══════════════════════════════════════════════════════════
//   · `cihazEpochMs` — `Date()`: cihazın duvar saati. Oyuncu değiştirebilir;
//     bu yüzden `SKSaat.hizala` sunucu farkını üstüne ekler.
//   · `monotonMs` — `ProcessInfo.systemUptime`: önyüklemeden beri geçen süre.
//     Geri gitmez, kullanıcının saat ayarından etkilenmez. `UITouch.timestamp`
//     ve `CACurrentMediaTime()` ile AYNI tabandır (mach mutlak zamanı) —
//     sunum panelinin gecikme ölçeri bu yüzden ikisini doğrudan çıkarabilir.
//
//  Yalnız Foundation: `sk_cekirdek_guard` bu klasörü harness'la birlikte
//  derler; UIKit/QuartzCore buraya girmez.
//

import Foundation

/// Sistemin iki saati — `SKSaat`in üretimdeki kaynağı.
public struct SKSistemZamani: SKZamanKaynagi {
    public init() {}

    public var cihazEpochMs: Int64 {
        Int64((Date().timeIntervalSince1970 * 1000).rounded())
    }

    public var monotonMs: Int64 {
        Int64((ProcessInfo.processInfo.systemUptime * 1000).rounded())
    }
}
