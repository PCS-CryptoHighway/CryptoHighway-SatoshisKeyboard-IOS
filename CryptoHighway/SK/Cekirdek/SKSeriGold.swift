//
//  SKSeriGold.swift
//  CryptoHighway · SK çekirdeği
//
//  GÜNLÜK SERİ — günde bir pozisyon seriyi sürdürür
//  ===============================================
//
//  Günlük gold seriyle büyür ve bir tavanda durur. Kazanmak gerekmez:
//  ölçülen şey DEVAM, başarı değil.
//
//  Kaynak: `sk-prototype/src/sim/growth.ts` (`streakGold`, kilometre taşları)
//  ve `DEMO.streak` (10 / 2 / 60).
//
import Foundation

public struct SKSeriTasi: Equatable, Sendable {
    public let gun: Int
    public let kozmetikId: String
    public let rozetId: String
}

public enum SKSeriGold {

    public static let tabanGold: Int = 10
    public static let adimGold: Int = 2
    public static let tavanGold: Int = 60

    /// Serinin `gun`üncü gününde verilen gold. Seri yoksa 0.
    public static func gold(gun: Int) -> Int {
        guard gun > 0 else { return 0 }
        return min(tavanGold, tabanGold + adimGold * (gun - 1))
    }

    public static let kilometreTaslari: [SKSeriTasi] = [
        SKSeriTasi(gun: 7, kozmetikId: "caps-pilot-light", rozetId: "badge-streak-7"),
        SKSeriTasi(gun: 30, kozmetikId: "anim-steady-flame", rozetId: "badge-streak-30"),
        SKSeriTasi(gun: 100, kozmetikId: "frame-eternal-flame", rozetId: "badge-streak-100"),
    ]

    public static func sonrakiTas(gun: Int) -> SKSeriTasi? {
        kilometreTaslari.first { $0.gun > gun }
    }
}
