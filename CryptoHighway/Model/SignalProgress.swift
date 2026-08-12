//
//  SignalProgress.swift
//  CryptoHighway
//

import Foundation

struct SignalProgressResponse: Decodable {
    let data: SignalProgress
}

struct SignalProgress: Decodable {
    let currentStreak: Int
    let longestStreak: Int
    let totalExecutions: Int
    let signalLevel: Int
    let signalXp: Int
    let paidTier: Int
    let lastActiveDate: String?
    // Chain Complete counter — aktif streak boyunca biriken Omegatsu sayısı.
    // Streak bozulduğunda 1'e reset (yeni streak'in ilk chain'i).
    var currentChainCount: Int? = nil
    var longestChainCount: Int? = nil
    // OmegatsuMaster-style: streak günü = Omegatsu fazı per-tap combo çarpanı (max(1, streak)).
    // Drop rate'e direkt etkisi yok; combo amplification yoluyla dolaylı yoldan tier şansı yükselir.
    var omegatsuComboMultiplier: Int? = nil
    // Effort metriği — kullanıcının tüm zamanların en yüksek peak APS değeri.
    // Streak page'de "EFFORT" tile'ında APS MR olarak gösterilir.
    var bestPeakAps: Double? = nil
    /// Günlük streak P1X'i BU hesaba ödenir mi — kararı SUNUCU verir
    /// (`mission.progress.service.ts` `isDailyStreakRewardEligible`).
    ///
    /// İstemci bunu türetemez: `linkedAt` burada yok, olsaydı bile kural iki
    /// yerde yazılmış olur ve biri değişince ekran yalan söylerdi. Eski
    /// sunucudan gelmezse `nil` → vaat BASILMAZ (susmak, yanlış vaatten
    /// iyidir).
    var dailyRewardEligible: Bool? = nil
}
