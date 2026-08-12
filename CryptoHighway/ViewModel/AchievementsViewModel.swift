//
//  AchievementsViewModel.swift
//  CryptoHighway
//
//  Computes achievements from existing UserViewModel + SignalViewModel
//  state. No backend round-trip — instant unlock detection. Pairs with
//  AchievementsView grid + first-unlock toast.
//

import Foundation
import Combine

@MainActor
final class AchievementsViewModel: ObservableObject {
    @Published private(set) var achievements: [Achievement] = []

    /// @AppStorage-backed flag prefix tracking which achievements have
    /// already fired their unlock celebration. Prevents repeated dopamine
    /// spam every time the view re-computes.
    private static let storageKeyPrefix = "achievement.unlocked."

    /// One-shot baseline flag — first ever recompute on this device
    /// silently stamps any already-crossed achievements as "seen" so
    /// reviewer demo (or any heavy state user) doesn't get 15+ overlays
    /// stacked on launch. Genuine future unlocks fire normally.
    private static let baselineKey = "achievement.baseline.v1"

    /// Recompute from latest VM state. Call onAppear of AchievementsView
    /// + after any inventory/streak/wallet update.
    func recompute(userVM: UserViewModel, signalVM: SignalViewModel) {
        let p1xBalance = parseP1xBalance(userVM.wallet?.p1xBalance ?? "0")
        let goldQty = userVM.userItems.first { $0.itemCode == "GOLD" }?.availableQuantity ?? 0

        let totalUserItems = userVM.userItems.reduce(0) { $0 + $1.availableQuantity }
        let masterCount = userVM.userItems.filter { $0.itemCode.hasSuffix("_MASTER") }.count
        let highestLevel = userVM.userItems.map { $0.level }.max() ?? 0
        let hasAncient = userVM.userItems.contains { $0.level >= TierConstants.paragonMax && $0.level < TierConstants.ancientMax }
        let hasPrimal = userVM.userItems.contains { $0.level >= TierConstants.ancientMax }

        let currentStreak = signalVM.signalProgress?.currentStreak ?? 0
        // 🔴 KAZANILAN GERİ ALINMAZ (2026-08-12).
        //
        // Burası `currentChainCount` okuyordu — ve sunucu o alanı seri
        // kırılınca 1'e SIFIRLIYOR (`mission.progress.service.ts:144-147`:
        // `if (streakBroken) { newChainCount = 1; }`). Bu tek alan BEŞ combat
        // başarısının hem `progress` hem `unlocked` hesabını besliyor
        // (first-omegatsu, chains-10/100/500/1000).
        //
        // Sonucu: bir gün kaçıran oyuncunun KAZANDIĞI rozetler ızgarada
        // yeniden KİLİTLİ görünüyor ve ilerlemesi 120'den 1'e düşüyordu.
        // "500 zincir" hedefi de kümülatif bir sayaç olmadığı için pratikte
        // ulaşılamazdı.
        //
        // Doğru alan sunucuda ZATEN var ve monotonik:
        // `:153 const newLongestChain = Math.max(progress.longestChainCount, newChainCount)`.
        // İstemci modelinde de var (`SignalProgress.swift:23`) ve iki yerde
        // zaten böyle kullanılıyor — emsal `CharacterHeroCard.swift:154`
        // (CHRONICLE) ve `FounderPeakCardHost.swift:315`.
        let chains = signalVM.signalProgress?.longestChainCount ?? 0
        let bestPeakAps = Int((signalVM.signalProgress?.bestPeakAps ?? 0).rounded())

        achievements = [
            // Combat — chain count milestones
            Achievement(
                id: "combat-first-omegatsu",
                title: "First Omegatsu",
                description: "Complete your first Omegatsu boss phase.",
                category: .combat,
                icon: "scope",
                threshold: 1,
                progress: chains > 0 ? 1 : 0,
                unlocked: chains > 0
            ),
            Achievement(
                id: "combat-chains-10",
                title: "Operator",
                description: "Complete 10 Omegatsu chains.",
                category: .combat,
                icon: "scope",
                threshold: 10,
                progress: chains,
                unlocked: chains >= 10
            ),
            Achievement(
                id: "combat-chains-100",
                title: "Veteran Operator",
                description: "Complete 100 Omegatsu chains.",
                category: .combat,
                icon: "bolt.shield.fill",
                threshold: 100,
                progress: chains,
                unlocked: chains >= 100
            ),
            // Plan §42.9 — lifetime master milestones. User felsefesi:
            // "617 gün her gün denerlerse bir seylerin baska bir boyuta
            // gectigini anlamalari gerekiyor". 500 + 1000 chain milestones
            // accumulating effort'un visceral karşılığı.
            Achievement(
                id: "combat-chains-500",
                title: "Repetition Master",
                description: "Complete 500 Omegatsu chains. The chain remembers.",
                category: .combat,
                icon: "infinity",
                threshold: 500,
                progress: chains,
                unlocked: chains >= 500
            ),
            Achievement(
                id: "combat-chains-1000",
                title: "Mind Set",
                description: "Complete 1,000 Omegatsu chains. Reality transformed.",
                category: .combat,
                icon: "crown.fill",
                threshold: 1000,
                progress: chains,
                unlocked: chains >= 1000
            ),
            Achievement(
                id: "combat-aps-30",
                title: "Quick Hands",
                description: "Hit 30 APS peak.",
                category: .combat,
                icon: "bolt.fill",
                threshold: 30,
                progress: bestPeakAps,
                unlocked: bestPeakAps >= 30
            ),
            Achievement(
                id: "combat-aps-50",
                title: "Lightning",
                description: "Hit 50 APS peak.",
                category: .combat,
                icon: "bolt.heart.fill",
                threshold: 50,
                progress: bestPeakAps,
                unlocked: bestPeakAps >= 50
            ),

            // Streak
            Achievement(
                id: "streak-3",
                title: "Spark",
                description: "Maintain a 3-day streak.",
                category: .streak,
                icon: "flame.fill",
                threshold: 3,
                progress: currentStreak,
                unlocked: currentStreak >= 3
            ),
            Achievement(
                id: "streak-7",
                title: "Combustion",
                description: "Maintain a 7-day streak.",
                category: .streak,
                icon: "flame.fill",
                threshold: 7,
                progress: currentStreak,
                unlocked: currentStreak >= 7
            ),
            Achievement(
                id: "streak-30",
                title: "Inferno",
                description: "Maintain a 30-day streak.",
                category: .streak,
                icon: "flame.circle.fill",
                threshold: 30,
                progress: currentStreak,
                unlocked: currentStreak >= 30
            ),
            Achievement(
                id: "streak-100",
                title: "Eternal Flame",
                description: "Maintain a 100-day streak.",
                category: .streak,
                icon: "crown.fill",
                threshold: 100,
                progress: currentStreak,
                unlocked: currentStreak >= 100
            ),
            // Plan §42.9 — 365-day milestone. "617 gün her gün denerse
            // bir şeyler başka bir boyuta geçer" felsefesi → 1 yıl streak
            // = visible reality transformation.
            Achievement(
                id: "streak-365",
                title: "One Year of Showing Up",
                description: "365 consecutive days. The chain knows.",
                category: .streak,
                icon: "infinity",
                threshold: 365,
                progress: currentStreak,
                unlocked: currentStreak >= 365
            ),

            // Forge
            Achievement(
                id: "forge-first",
                title: "First Spark",
                description: "Forge any item for the first time.",
                category: .forge,
                icon: "sparkles",
                threshold: 1,
                progress: highestLevel > 0 ? 1 : 0,
                unlocked: highestLevel > 0
            ),
            Achievement(
                id: "forge-paragon",
                title: "Paragon Reached",
                description: "Forge an item to Paragon tier.",
                category: .forge,
                icon: "shield.lefthalf.filled",
                threshold: 1,
                progress: hasAncient || hasPrimal || highestLevel >= TierConstants.standardMax ? 1 : 0,
                unlocked: highestLevel >= TierConstants.standardMax
            ),
            Achievement(
                id: "forge-ancient",
                title: "Ancient Wielder",
                description: "Forge an item to Ancient tier.",
                category: .forge,
                icon: "shield.fill",
                threshold: 1,
                progress: hasAncient || hasPrimal ? 1 : 0,
                unlocked: hasAncient || hasPrimal
            ),
            Achievement(
                id: "forge-primal",
                title: "Primal Crown",
                description: "Forge an item to Primal Ancient (MAX).",
                category: .forge,
                icon: "crown.fill",
                threshold: 1,
                progress: hasPrimal ? 1 : 0,
                unlocked: hasPrimal
            ),

            // Wealth
            Achievement(
                id: "wealth-p1x-1m",
                title: "Millionaire",
                description: "Accumulate 1,000,000 P1X.",
                category: .wealth,
                icon: "diamond.fill",
                threshold: 1_000_000,
                progress: Int(min(p1xBalance, Double(Int.max))),
                unlocked: p1xBalance >= 1_000_000
            ),
            Achievement(
                id: "wealth-p1x-1b",
                title: "Billionaire",
                description: "Accumulate 1,000,000,000 P1X.",
                category: .wealth,
                icon: "diamond.fill",
                threshold: 1_000_000_000,
                progress: Int(min(p1xBalance, Double(Int.max))),
                unlocked: p1xBalance >= 1_000_000_000
            ),
            Achievement(
                id: "wealth-gold-1k",
                title: "Caravan Master",
                description: "Hold 1,000 Gold.",
                category: .wealth,
                icon: "circle.grid.cross.fill",
                threshold: 1_000,
                progress: goldQty,
                unlocked: goldQty >= 1_000
            ),

            // Collector
            Achievement(
                id: "collector-master-1",
                title: "Apprentice",
                description: "Equip 1 Master item.",
                category: .collector,
                icon: "star.fill",
                threshold: 1,
                progress: masterCount,
                unlocked: masterCount >= 1
            ),
            Achievement(
                id: "collector-master-3",
                title: "Master Collector",
                description: "Hold all 3 core Masters (APS / Omegatsu / Fire).",
                category: .collector,
                icon: "star.circle.fill",
                threshold: 3,
                progress: masterCount,
                unlocked: masterCount >= 3
            ),
            Achievement(
                id: "collector-100",
                title: "Hoarder",
                description: "Accumulate 100 total items in inventory.",
                category: .collector,
                icon: "shippingbox.fill",
                threshold: 100,
                progress: totalUserItems,
                unlocked: totalUserItems >= 100
            ),
        ]
        // Fire unlock celebrations for first-time crossings.
        // Denetim fix (build 206) — hasData: async fetch'ler dönmeden (soğuk
        // açılış) baseline BOŞ veriyle mühürlenirse, veri gelince tüm eski
        // achievement'lar "yeni unlock" gibi patlar (10+ overlay yığını —
        // baseline'ın önlemek istediği şeyin ta kendisi). Veri yokken mühürleme.
        let hasData = signalVM.signalProgress != nil || !userVM.userItems.isEmpty
        let achievementFired = detectAndFireUnlocks(achievements, hasData: hasData) > 0

        // FIRST MARKS — Brawl Stars Masteries→Records erken-rekor katmanı.
        // Mevcut debounce'lu recompute kuyruğu (yeni watcher YOK — MainTabView'e
        // reaktif kaynak eklenmez, build 214 dersi). Salt-okuma türetme:
        // lfaPeakCombo (Sensei Memory) + signalProgress; LFA-freeze korunur.
        RecordsLedger.evaluate(
            comboPeak: UserDefaults.standard.integer(forKey: "lfaPeakCombo"),
            chains: chains,
            aps: bestPeakAps,
            plays: signalVM.signalProgress?.totalExecutions ?? 0,
            watch: signalVM.signalProgress?.longestStreak ?? 0,
            hasData: hasData,
            achievementJustFired: achievementFired
        )
    }

    /// Detects achievements unlocked AT FIRST CROSSING and fires
    /// celebration notifications. Each id has a one-shot @AppStorage
    /// flag so re-computes don't replay celebrations.
    ///
    /// Notifications are dispatched on the next runloop tick — calling
    /// from inside `.onChange` (AchievementWatcher) was triggering
    /// SwiftUI AttributeGraph cycle warnings because the celebration
    /// host re-rendered during the parent's update pass.
    @discardableResult
    private func detectAndFireUnlocks(_ list: [Achievement], hasData: Bool) -> Int {
        let defaults = UserDefaults.standard
        let baselineDone = defaults.bool(forKey: Self.baselineKey)

        // Veri henüz yüklenmediyse (soğuk açılış ilk recompute) NE mühürle NE
        // ateşle — yanlış-boş baseline da yanlış kutlama da üretme; veri gelince
        // onChange recompute'u doğru yoldan geçer.
        guard hasData || baselineDone else { return 0 }

        if !baselineDone {
            // First recompute on this device — silently stamp every
            // already-crossed achievement as "seen". Avoids 10+ overlay
            // pile-up on reviewer demo / heavy returning user. Set
            // baseline flag so subsequent recomputes fire normally.
            for ach in list where ach.unlocked {
                defaults.set(true, forKey: Self.storageKeyPrefix + ach.id)
            }
            defaults.set(true, forKey: Self.baselineKey)
            return 0
        }

        // Ryu/altın-standart — kilometre taşları (zirve başarılar) 'Spark'la
        // aynı hissetmez: şiddet-ölçekli şölen alır (host'ta heavy + ikinci
        // katman + uzun dwell + MILESTONE eyebrow). 'Başka boyuta geçiş' anları.
        let milestoneIds: Set<String> = [
            // İlk Omegatsu = kalbin İLK-apex anı (session-1 hook). Grind-peak
            // değil ama onboarding zirvesi — 'First Spark'la aynı hissetmemeli:
            // milestone-grade seremoni (heavy haptik + worn.sting + MILESTONE
            // eyebrow + uzun dwell + shockwave). Server-truth: achievement
            // chains>0'da açılır (chain==1 = ilk-ever); baseline app-launch'ta
            // chains==0'la mühürlendiği için YALNIZ gerçek ilk tamamlamada
            // ateşlenir — returning user'a sahte 'ilk' yok. Chain Complete modal
            // kapandıktan sonra pending kuyruğuyla sıralı sunulur (çift full-screen yok).
            "combat-first-omegatsu",
            "combat-chains-500", "combat-chains-1000",
            "streak-100", "streak-365",
            "forge-primal", "wealth-p1x-1b", "collector-master-3",
        ]

        var payloads: [AchievementUnlockPayload] = []
        for ach in list where ach.unlocked {
            let key = Self.storageKeyPrefix + ach.id
            if defaults.bool(forKey: key) { continue }
            defaults.set(true, forKey: key)
            payloads.append(
                AchievementUnlockPayload(
                    id: ach.id,
                    title: ach.title,
                    description: ach.description,
                    categoryColor: ach.category.color,
                    icon: ach.icon,
                    isMilestone: milestoneIds.contains(ach.id),
                ),
            )
        }
        guard !payloads.isEmpty else { return 0 }
        DispatchQueue.main.async {
            // Stagger multi-unlock posts so the celebration host can
            // play them in sequence (3.5s auto-dismiss each).
            for (i, payload) in payloads.enumerated() {
                DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 4.0) {
                    NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
                }
            }
        }
        return payloads.count
    }

    /// Counts unlocked achievements per category.
    func unlockedCount(for category: AchievementCategory) -> Int {
        achievements.filter { $0.category == category && $0.unlocked }.count
    }

    func totalCount(for category: AchievementCategory) -> Int {
        achievements.filter { $0.category == category }.count
    }

    var totalUnlocked: Int { achievements.filter { $0.unlocked }.count }
    var totalCount: Int { achievements.count }

    private func parseP1xBalance(_ str: String) -> Double {
        return Double(str) ?? 0
    }
}
