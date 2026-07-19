//
//  CelebrationExclusion.swift
//  CryptoHighway
//
//  Yüksek-frekans store'ları OBSERVE ETMEDEN "şu an tam-ekran sahne
//  açılabilir mi?" sorusuna imperatif cevap veren statik ayna.
//
//  Neden var (2026-07-18 denetim bulguları #2/#12): DailyReturnSceneHost
//  önce lfaStore/coachmark'ı @EnvironmentObject ile observe ediyordu →
//  LFA'da tap başına invalidation (kasma). Observation kaldırılınca
//  omegatsu + coachmark gate'leri de düşmüştü → sahne Chain Complete
//  modalının / tutorial spotlight'ının üstüne açılabiliyordu. Bu köprü
//  iki dünyanın en iyisi: kaynak store'lar durumu didSet ile buraya
//  yazar (yayın maliyeti sıfır), host'lar deneme ANINDA okur.
//
//  Yalnız main thread'den yazılır/okunur (her iki kaynak da main-actor).
//

import Foundation

enum CelebrationExclusion {
    /// LFAStore.omegatsuResult != nil aynası (Chain Complete modalı görünür).
    static var omegatsuActive = false
    /// TutorialCoordinator.activeScreen != nil aynası (spotlight aktif).
    static var coachmarkActive = false
    /// Welcome Carousel bekliyor/görünüyor — SUNUMDAN ÖNCE set edilir ki
    /// coachmark/daily-return yarışı deterministik kapansın (MONEY IN hunisi).
    static var welcomeCarouselBlocking = false
    /// Founder Peak Card görünür (ilk-kâr zirve kartı).
    static var founderPeakActive = false
    /// Set-tamamlama seremonisi görünür (kimlik hattı 5/5 kabul töreni).
    static var setCeremonyActive = false
    /// Celebration-anchored reveal kartı görünür (yeni hat tanıtımı).
    static var identityRevealActive = false

    /// Auto-present için ortam sakin mi? (altı sahnenin de negatifi)
    static var quietForAutoPresent: Bool {
        !omegatsuActive && !coachmarkActive && !welcomeCarouselBlocking
            && !founderPeakActive && !setCeremonyActive && !identityRevealActive
    }
}
