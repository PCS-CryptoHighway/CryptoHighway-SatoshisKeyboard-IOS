//
//  SKBaglantiDonusu.swift
//  CryptoHighway
//
//  sk-orkestra #461 · rol kuralı: sunucudan GET ile tazelenen ekranlar öne gelişte (`didBecomeActive`) tazeleniyordu
//  ama bağlantı geri geldiğinde değil — perde kapanınca oyuncu bayat çağrı/sefer durumuna dönüyordu. Tek yayıncı:
//  öne geliş VEYA bağlantı dönüşü (`.skBaglantiDondu`, gönderen `NetworkMonitor`). Ekran yalnız yayıncıyı değiştirir,
//  tazeleme gövdesi aynı kalır. Nöbet: `x461_cevrimdisi_donus_guard` (R1: öne gelişte tazeleyen her `.onReceive`
//  bu yayıncıyı okur).
//

import Combine
import UIKit

enum SKBaglantiDonusu {
    /// Öne geliş + bağlantı dönüşü — ikisi de "sunucuya yeniden sor" anıdır.
    static var oneGelisVeyaDonus: Publishers.Merge<NotificationCenter.Publisher, NotificationCenter.Publisher> {
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .merge(with: NotificationCenter.default.publisher(for: .skBaglantiDondu))
    }
}
