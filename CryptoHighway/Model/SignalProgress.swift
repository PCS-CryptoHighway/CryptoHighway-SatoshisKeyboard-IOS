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
    /// Sıradaki günlük zincir ödülü — SUNUCU hesaplar (X64 · KARAR 61,
    /// Server 541 `nextDailyStreakReward`). İstemci `(seri+1) × 1000` ya da
    /// "kırıksa 1" türetmez; eski sunucu göndermezse `nil` → ekran «—» basar.
    var nextDailyStreakReward: NextDailyStreakReward? = nil

    // ═══ THE ROAD (F04 §3.2 · §5.5, 2026-09-10) — BEŞİ DE SUNUCUDAN ═══════
    // Eski sunucu göndermezse nil → yüzey SUSAR. İstemci ne kırılmayı
    // (`old != nil` çıkarımı) ne basamağı (`StreakTier.milestones`) ÇIKARMAZ.
    /// Kırılma gerçeği — TEK ATIŞ: sunucu bir kez söyler (`brokenNoticeSeenAt`
    /// yazılır), sonraki okumada susar. VM oturum boyunca tutar.
    var streakBroken: Bool? = nil
    /// Kırılan serinin uzunluğu (gün) — yalnız `streakBroken == true` iken dolu.
    var brokenFrom: Int? = nil
    /// Serinin bittiği gün — UTC gece yarısı, ISO-8601 (sunucunun takvimi).
    var brokenAt: String? = nil
    /// Mühürlenmiş ama seremonisi GÖSTERİLMEMİŞ basamaklar
    /// (`UserStreakMilestone.ceremonyShownAt IS NULL`). Ack DB'ye yazar.
    var pendingCeremony: [RoadCeremony]? = nil
    /// Oyuncunun mühürlü basamak sayısı — kırılma kartı "işaretlerin mühürlü
    /// kalır" cümlesini yalnız bu > 0 iken basar (mühür yoksa cümle yalan olur).
    var sealedMilestoneCount: Int? = nil
}

/// THE ROAD basamağı — sunucu `StreakMilestoneDef` satırının seremoni kesiti.
/// İstemci merdiveni BİLMEZ (§8.8): gün, ad ve rozet burada gelir.
/// `markAsset` = diskteki `StreakBadgeT{n}.imageset` adı (yeni sanat yok, §8.14).
struct RoadCeremony: Decodable, Equatable {
    let day: Int
    let code: String
    let markAsset: String
    let titleEn: String
    let titleTr: String
    /// Backfill ile tanınan basamak (kazanma tarihi bilinmez → "Recognized").
    let retro: Bool
}

/// `POST /intel/streak/ceremony-ack` cevabı — işaretlenen satır sayısı.
struct StreakCeremonyAckResponse: Decodable {
    struct Payload: Decodable { let acked: Int }
    let data: Payload
}

/// Server 541 `nextDailyStreakReward` — tutar, gün ve yeniden başlama
/// bilgisi sunucudan gelir (KARAR 61). `p1x` Decimal metnidir.
struct NextDailyStreakReward: Decodable, Equatable {
    let streak: Int
    let p1x: String
    /// "today" | "tomorrow"
    let when: String
    let restart: Bool
}
