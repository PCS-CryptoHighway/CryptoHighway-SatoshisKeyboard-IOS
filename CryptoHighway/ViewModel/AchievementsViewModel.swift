//
//  AchievementsViewModel.swift
//  CryptoHighway
//
//  2026-08-16 — DİL: başarım kataloğunun TAMAMI ham İngilizceydi (22 başarım
//  × ad+açıklama = 44 dize) ve C8/C9 kapısı bunu HİÇ görmemişti — dizeler
//  `Text("...")` değil `title:`/`description:` parametrelerinde taşınıyordu.
//  C10 sınıfı tam olarak bunun üzerine doğdu.
//  [K]/[Ç] AYRIMI: başarım ADI KAZANILAN UNVANDIR → iki dilde de EN kalır
//  (F3.1 unvan kuralı; STILL HAND/STORMBORN/UNBROKEN ile aynı sınıf).
//  AÇIKLAMA anlatımdır → çevrilir. Anahtar `ach.<id>.title|desc` — id zaten
//  kararlı olduğu için anahtar da kararlı.
//
//  Computes achievements from existing UserViewModel + SignalViewModel
//  state. No backend round-trip — instant unlock detection. Pairs with
//  AchievementsView grid + first-unlock toast.
//

import Foundation
import Combine

/// Taban + tören kapısı (A-18 ölçümü, 2026-10-01). Eski kapı `ilerleme VEYA
/// envanter` idi ve cüzdanı hiç saymıyordu: ilerleme gelip envanter/cüzdan
/// gelmeden ilk hesap koşarsa taban YARIM veriyle mühürleniyor, sonra gelen
/// envanter/cüzdan oyuncunun aylardır taşıdığı rozetleri "yeni" diye
/// kutluyordu. Taban ancak üç kaynak birden okunmuşken kurulur.
enum AchievementVeriKapisi {
    static func hazir(ilerleme: Bool, envanter: Bool, cuzdan: Bool) -> Bool {
        ilerleme && envanter && cuzdan
    }
}

@MainActor
final class AchievementsViewModel: ObservableObject {
    @Published private(set) var achievements: [Achievement] = []
    /// X311 · G28 — sayacın sayısı okunmuş envanter + cüzdandan mı geliyor.
    /// Okunmadan sayaç «HENÜZ DEĞİL / NOT YET» (sıfır iddiası) değil
    /// `ZeroLaw.unknownTight` («—») basar. Tören kapısının üçüncü kaynağı
    /// (ilerleme) burada ŞART DEĞİL: `fetchSignalProgress` hatada sessiz kalır
    /// ve ölçüldü (x311-kare/sonra/g28-tr-basarilar-tire-*): ilerleme hiç
    /// gelmeyince sayaç sonsuza dek «—» kalıyordu; ilerlemeye bağlı başarımlar
    /// zaten kendi satırında ilerlemesiz («HEDEF N», `okunduysa`) görünür.
    @Published private(set) var veriHazir = false

    /// X311 · G28 — `recompute`un TÜKETTİĞİ her girdinin imzası. EN Achievements
    /// aynı hesapta «NOT YET / 22» gösterdi, TR «4 / 22» (`tur2/en-05`): tetikler
    /// yalnız `longestStreak` · `longestChainCount` · `userItems.count`'u izliyordu;
    /// envanterin tamamlanması, cüzdan, `bestPeakAps`, adet ve seviye değişimi
    /// sayacı yeniden hesaplatmıyordu. Görünüm bu imzayı izler.
    static func girdiImzasi(userVM: UserViewModel, signalVM: SignalViewModel) -> String {
        let p = signalVM.signalProgress
        let adet = userVM.userItems.reduce(0) { $0 + $1.availableQuantity }
        let seviye = userVM.userItems.reduce(0) { $0 + $1.level }
        return [p == nil ? "-" : "\(p?.longestStreak ?? 0).\(p?.longestChainCount ?? 0).\(p?.bestPeakAps ?? 0)",
                userVM.envanterTam ? "E" : "-",
                userVM.wallet?.p1xBalance ?? "-",
                "\(userVM.userItems.count).\(adet).\(seviye)"].joined(separator: "|")
    }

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

        // 🔴 KAZANILAN GERİ ALINMAZ — AYNI KUSURUN İKİNCİ ALANI (2026-09-13).
        //
        // Hemen aşağıdaki 2026-08-12 notu `currentChainCount` için tam bu
        // kusuru anlatıyor ve kalıcı alana (`longestChainCount`) geçiyor.
        // AMA BİR SATIR YUKARISI AYNI HATAYI YAPMAYA DEVAM EDİYORDU: seri
        // başarılarının BEŞİ de (`streak-3/7/30/100/365`) `currentStreak`
        // okuyordu ve sunucu o alanı seri kırılınca SIFIRLIYOR. Sonucu:
        // 30 günlük seriye ulaşmış oyuncu bir gün kaçırınca ızgarada BEŞ
        // rozetini birden yeniden KİLİTLİ görüyordu.
        //
        // Doğru alan sunucuda ZATEN monotonik:
        // `mission.progress.service.ts:203 newLongest = Math.max(progress.longestStreak, newStreak)`
        // ve basamak mührü de aynı ölçüyü kullanıyor
        // (`:312 reach = Math.max(newLongest, newStreak)` — "kırılma işareti
        // silmez, tekrar da açmaz"). Rozet ızgarası artık o ölçüyü okuyor.
        //
        // ⚠ `longestStreak ≥ currentStreak` sunucunun `max`'ı gereği DAİMA
        //   doğrudur; yani bu geçiş hiçbir rozeti KAPATAMAZ, yalnız
        //   kapanmasını engeller. Kutlama salınımının kaynağı da böylece
        //   kurur (kilitlen-açıl-kilitlen döngüsü).
        let streakPeak = signalVM.signalProgress?.longestStreak ?? 0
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
        // 🔴 AŞAĞI YUVARLA — GEREK-0864 (2026-08-23).
        //
        // `anayasa.json`: *"Sayı kaybedildiğinde daima AŞAĞI yuvarlanmalı"* →
        // ihlali birebir *"Oyuncu hak etmediği bir eşiği geçmiş görünür."*
        // Swift'in `.rounded()` varsayılanı `.toNearestOrAwayFromZero`, yani
        // yarımı YUKARI atar — ve bu değer aşağıda bir EŞİK karşılaştırmasına
        // besleniyor (`bestPeakAps >= 30`, `>= 50`). Gerçek zirve **29,5 APS**
        // iken rozet AÇILIYOR ve `detectAndFireUnlocks` kutlamayı ATEŞLİYOR.
        //
        // Kanonik biçimlendiriciler (`TrueScale`) kuralı zaten uyguluyor
        // (üç `NumberFormatter`ın üçünde de `roundingMode = .floor`); kural
        // yalnız o geçidin DIŞINDA çiğneniyordu.
        let bestPeakAps = Int((signalVM.signalProgress?.bestPeakAps ?? 0).rounded(.down))

        // 🔴 OKUNAMAYAN İLERLEME 0 SAYILMAZ (2026-10-08, okunamaz rolü):
        //   kaynak okunmadıysa `progress` nil → ızgara "—" basar, "TO 10 /
        //   Not started" (sıfır sözü) değil. `unlocked` hesabı bilinmeyende
        //   false kalır (kilit güvenli taraf; kutlama zaten hasData kapısında).
        let ilerlemeOkundu = signalVM.signalProgress != nil
        let envanterOkundu = userVM.envanterTam
        let cuzdanOkundu = userVM.wallet != nil

        achievements = [
            // Combat — chain count milestones
            Achievement(
                id: "combat-first-omegatsu",
                title: AppLocale.t("ach.combat_first_omegatsu.title"),
                description: AppLocale.t("ach.combat_first_omegatsu.desc"),
                category: .combat,
                icon: "scope",
                threshold: 1,
                progress: okunduysa(ilerlemeOkundu, chains > 0 ? 1 : 0),
                unlocked: chains > 0
            ),
            Achievement(
                id: "combat-chains-10",
                title: AppLocale.t("ach.combat_chains_10.title"),
                description: AppLocale.t("ach.combat_chains_10.desc"),
                category: .combat,
                icon: "scope",
                threshold: 10,
                progress: okunduysa(ilerlemeOkundu, chains),
                unlocked: chains >= 10
            ),
            Achievement(
                id: "combat-chains-100",
                title: AppLocale.t("ach.combat_chains_100.title"),
                description: AppLocale.t("ach.combat_chains_100.desc"),
                category: .combat,
                icon: "bolt.shield.fill",
                threshold: 100,
                progress: okunduysa(ilerlemeOkundu, chains),
                unlocked: chains >= 100
            ),
            // Plan §42.9 — lifetime master milestones. User felsefesi:
            // "617 gün her gün denerlerse bir seylerin baska bir boyuta
            // gectigini anlamalari gerekiyor". 500 + 1000 chain milestones
            // accumulating effort'un visceral karşılığı.
            Achievement(
                id: "combat-chains-500",
                title: AppLocale.t("ach.combat_chains_500.title"),
                description: AppLocale.t("ach.combat_chains_500.desc"),
                category: .combat,
                icon: "infinity",
                threshold: 500,
                progress: okunduysa(ilerlemeOkundu, chains),
                unlocked: chains >= 500
            ),
            Achievement(
                id: "combat-chains-1000",
                title: AppLocale.t("ach.combat_chains_1000.title"),
                description: AppLocale.t("ach.combat_chains_1000.desc"),
                category: .combat,
                icon: "crown.fill",
                threshold: 1000,
                progress: okunduysa(ilerlemeOkundu, chains),
                unlocked: chains >= 1000
            ),
            Achievement(
                id: "combat-aps-30",
                title: AppLocale.t("ach.combat_aps_30.title"),
                description: AppLocale.t("ach.combat_aps_30.desc"),
                category: .combat,
                icon: "bolt.fill",
                threshold: 30,
                progress: okunduysa(ilerlemeOkundu, bestPeakAps),
                unlocked: bestPeakAps >= 30
            ),
            Achievement(
                id: "combat-aps-50",
                title: AppLocale.t("ach.combat_aps_50.title"),
                description: AppLocale.t("ach.combat_aps_50.desc"),
                category: .combat,
                icon: "bolt.heart.fill",
                threshold: 50,
                progress: okunduysa(ilerlemeOkundu, bestPeakAps),
                unlocked: bestPeakAps >= 50
            ),

            // Streak
            Achievement(
                id: "streak-3",
                title: AppLocale.t("ach.streak_3.title"),
                description: AppLocale.t("ach.streak_3.desc"),
                category: .streak,
                icon: "flame.fill",
                threshold: 3,
                progress: okunduysa(ilerlemeOkundu, streakPeak),
                unlocked: streakPeak >= 3
            ),
            Achievement(
                id: "streak-7",
                title: AppLocale.t("ach.streak_7.title"),
                description: AppLocale.t("ach.streak_7.desc"),
                category: .streak,
                icon: "flame.fill",
                threshold: 7,
                progress: okunduysa(ilerlemeOkundu, streakPeak),
                unlocked: streakPeak >= 7
            ),
            Achievement(
                id: "streak-30",
                title: AppLocale.t("ach.streak_30.title"),
                description: AppLocale.t("ach.streak_30.desc"),
                category: .streak,
                icon: "flame.circle.fill",
                threshold: 30,
                progress: okunduysa(ilerlemeOkundu, streakPeak),
                unlocked: streakPeak >= 30
            ),
            Achievement(
                id: "streak-100",
                title: AppLocale.t("ach.streak_100.title"),
                description: AppLocale.t("ach.streak_100.desc"),
                category: .streak,
                icon: "crown.fill",
                threshold: 100,
                progress: okunduysa(ilerlemeOkundu, streakPeak),
                unlocked: streakPeak >= 100
            ),
            // Plan §42.9 — 365-day milestone. "617 gün her gün denerse
            // bir şeyler başka bir boyuta geçer" felsefesi → 1 yıl streak
            // = visible reality transformation.
            Achievement(
                id: "streak-365",
                title: AppLocale.t("ach.streak_365.title"),
                description: AppLocale.t("ach.streak_365.desc"),
                category: .streak,
                icon: "infinity",
                threshold: 365,
                progress: okunduysa(ilerlemeOkundu, streakPeak),
                unlocked: streakPeak >= 365
            ),

            // Forge
            Achievement(
                id: "forge-first",
                title: AppLocale.t("ach.forge_first.title"),
                description: AppLocale.t("ach.forge_first.desc"),
                category: .forge,
                icon: "sparkles",
                threshold: 1,
                progress: okunduysa(envanterOkundu, highestLevel > 0 ? 1 : 0),
                unlocked: highestLevel > 0
            ),
            Achievement(
                id: "forge-paragon",
                title: AppLocale.t("ach.forge_paragon.title"),
                description: AppLocale.t("ach.forge_paragon.desc"),
                category: .forge,
                icon: "shield.lefthalf.filled",
                threshold: 1,
                progress: okunduysa(envanterOkundu, hasAncient || hasPrimal || highestLevel >= TierConstants.standardMax ? 1 : 0),
                unlocked: highestLevel >= TierConstants.standardMax
            ),
            Achievement(
                id: "forge-ancient",
                title: AppLocale.t("ach.forge_ancient.title"),
                description: AppLocale.t("ach.forge_ancient.desc"),
                category: .forge,
                icon: "shield.fill",
                threshold: 1,
                progress: okunduysa(envanterOkundu, hasAncient || hasPrimal ? 1 : 0),
                unlocked: hasAncient || hasPrimal
            ),
            Achievement(
                id: "forge-primal",
                title: AppLocale.t("ach.forge_primal.title"),
                description: AppLocale.t("ach.forge_primal.desc"),
                category: .forge,
                icon: "crown.fill",
                threshold: 1,
                progress: okunduysa(envanterOkundu, hasPrimal ? 1 : 0),
                unlocked: hasPrimal
            ),

            // Wealth
            Achievement(
                id: "wealth-p1x-1m",
                title: AppLocale.t("ach.wealth_p1x_1m.title"),
                description: AppLocale.t("ach.wealth_p1x_1m.desc"),
                category: .wealth,
                icon: "diamond.fill",
                threshold: 1_000_000,
                progress: okunduysa(cuzdanOkundu, Int(min(p1xBalance, Double(Int.max)))),
                unlocked: p1xBalance >= 1_000_000
            ),
            Achievement(
                id: "wealth-p1x-1b",
                title: AppLocale.t("ach.wealth_p1x_1b.title"),
                description: AppLocale.t("ach.wealth_p1x_1b.desc"),
                category: .wealth,
                icon: "diamond.fill",
                threshold: 1_000_000_000,
                progress: okunduysa(cuzdanOkundu, Int(min(p1xBalance, Double(Int.max)))),
                unlocked: p1xBalance >= 1_000_000_000
            ),
            Achievement(
                id: "wealth-gold-1k",
                title: AppLocale.t("ach.wealth_gold_1k.title"),
                description: AppLocale.t("ach.wealth_gold_1k.desc"),
                category: .wealth,
                icon: "circle.grid.cross.fill",
                threshold: 1_000,
                progress: okunduysa(envanterOkundu, goldQty),
                unlocked: goldQty >= 1_000
            ),

            // Collector
            Achievement(
                id: "collector-master-1",
                title: AppLocale.t("ach.collector_master_1.title"),
                description: AppLocale.t("ach.collector_master_1.desc"),
                category: .collector,
                icon: "star.fill",
                threshold: 1,
                progress: okunduysa(envanterOkundu, masterCount),
                unlocked: masterCount >= 1
            ),
            Achievement(
                id: "collector-master-3",
                title: AppLocale.t("ach.collector_master_3.title"),
                description: AppLocale.t("ach.collector_master_3.desc"),
                category: .collector,
                icon: "star.circle.fill",
                threshold: 3,
                progress: okunduysa(envanterOkundu, masterCount),
                unlocked: masterCount >= 3
            ),
            Achievement(
                id: "collector-100",
                title: AppLocale.t("ach.collector_100.title"),
                description: AppLocale.t("ach.collector_100.desc"),
                category: .collector,
                icon: "shippingbox.fill",
                threshold: 100,
                progress: okunduysa(envanterOkundu, totalUserItems),
                unlocked: totalUserItems >= 100
            ),
        ]
        // Fire unlock celebrations for first-time crossings.
        // Denetim fix (build 206) — hasData: async fetch'ler dönmeden (soğuk
        // açılış) baseline BOŞ veriyle mühürlenirse, veri gelince tüm eski
        // achievement'lar "yeni unlock" gibi patlar (10+ overlay yığını —
        // baseline'ın önlemek istediği şeyin ta kendisi). Veri yokken mühürleme.
        let hasData = AchievementVeriKapisi.hazir(
            ilerleme: signalVM.signalProgress != nil,
            envanter: userVM.envanterTam,
            cuzdan: userVM.wallet != nil
        )
        veriHazir = envanterOkundu && cuzdanOkundu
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

    /// Kaynağı okunduysa ilerleme, okunmadıysa nil (okunamaz rolü).
    private func okunduysa(_ okundu: Bool, _ deger: Int) -> Int? {
        okundu ? deger : nil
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
