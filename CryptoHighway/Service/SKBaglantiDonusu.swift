//
//  SKBaglantiDonusu.swift
//  CryptoHighway
//
//  sk-orkestra #461 · rol kuralı: sunucudan GET ile tazelenen ekranlar öne gelişte (`didBecomeActive`) tazeleniyordu
//  ama bağlantı geri geldiğinde değil — perde kapanınca oyuncu bayat çağrı/sefer durumuna dönüyordu. Her böyle ekran
//  öne geliş bloğunun yanına AYNI gövdeli ikinci bir `.onReceive(SKBaglantiDonusu.donus)` taşır (öne geliş bloğu
//  harfiyen kalır: ön plan nöbetleri onu okur). Gönderen yalnız `NetworkMonitor` (`.skBaglantiDondu`, yalnız öndeyken).
//  Nöbet: `x461_cevrimdisi_donus_guard` D8 (ikiz yok ya da gövde ayrıştı → 🔴).
//

import Combine
import Foundation

enum SKBaglantiDonusu {
    /// Bağlantı dönüşü — öne geliş gibi "sunucuya yeniden sor" anıdır.
    static var donus: NotificationCenter.Publisher {
        NotificationCenter.default.publisher(for: .skBaglantiDondu)
    }
}
