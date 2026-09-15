---
name: project-faz3-highway-pass
description: FAZ-3 Highway Pass (Season/Battle Pass) backend LANDED prod karanlık; server-authoritative HXP + 50×2 tier + idempotent claim + premium IAP köprüsü + rollover cron; iOS otoban ekranı bekliyor
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-20T21:46:53.755Z
---

**FAZ-3 Highway Pass — backend LANDED (2026-07-21)** — master plan [[selam-snug-tower]] §108-118, tekrar-satın-alma direği. Commit `6caa9c7` PROD'DA (karanlık), health 200, `/season/home` 401 (route bağlı). Çift karanlık: `SeasonDefinition.active=false` + `SEASON_ENABLED` flag (zaten seed'liydi).

**Şema (5 model, migration `20260721010000_season_engine` — elle SQL, prod'a `db execute` ile):**
- `SeasonDefinition` (SCHEDULED→ACTIVE→ENDED, `xpPerTier`/`maxTier`, `premiumPackKey`)
- `SeasonRewardTier` (50×2 FREE/PREMIUM, `itemsJson` data-driven, TAM görünür)
- `UserSeasonProgress` (`xp` + `premium` + `premiumTxId` idempotent, `@@unique[userId,seasonId]`)
- `UserSeasonRewardClaim` (`@@unique[userId,seasonId,tier,track]` idempotent claim, `mutationId` audit köprüsü, composite FK → UserSeasonProgress)
- `SeasonXpEvent` (`dedupeKey @unique` + `dayKeyUtc` günlük cap — Quest ile çift-tüketim yok)

**Servis (`src/features/season/season.service.ts`):**
- `getSeasonHome(userId)`: flag+active gate → season + progress(tier=floor(xp/xpPerTier) capped) + 50×2 tier (claimed/claimable).
- `tickSeasonXp(userId, metric, amount?, now?)`: FIRE-AND-FORGET HXP; server-authoritative; `XP_CONFIG` metric→(xp, günlük cap); dedupeKey race-safe. HXP bakiye DEĞİL (sezon-scoped → enflasyon-immün).
- `claimReward`: idempotent; kazanılmamış tier 409; premium şerit 403; `applyMutationTx` (kind `SEASON_REWARD`, source `GAMEPLAY` → P1X-satılmaz invariant; premium şerit P1X ASLA, yalnız Gold/item).
- `claimAll`: retro-unlock kaskadı (sıralı, idempotent — iOS node parlatma verisi).
- `grantSeasonPremiumByPackKey(tx,...)`: doğrulanmış IAP → premium aç; `purchase.service.ts` PACK grant dalı köprüsü (paket key `<seasonCode>__premium_pass` sezonun premiumPackKey'iyle eşleşirse; değilse no-op).

**XP hook'ları** (mevcut `tickQuest` yanına `void tickSeasonXp`, flag kapalıyken no-op): `lfa.socket.ts` (OMEGATSU_COMPLETE/LFA_DROP), `market.deployment.service.ts` (TRADE_COMPLETE), `fightarena.service.ts` (FIGHTARENA_BOUT), `auth.ts` login (LOGIN).

**Rollover cron** (`scheduler.ts` saat başı `0 * * * *` → `season-rollover.job.ts`): status-only SCHEDULED→ACTIVE→ENDED, idempotent; dark-launch `active` bayrağına DOKUNMAZ (jobs [12]).

**Economy fasadı**: `EconomyMutationKind`'a `SEASON_REWARD` + `SEASON_PASS_GRANT` eklendi.

**Seed** (`scripts/seed-season.ts`): `season_launch_1` SCHEDULED active:false + 100 tier (Gold-only tam-görünür eğri: FREE 120/300, PREMIUM 250/600, tier50 2000; item'lar `itemsJson`'la eklenebilir). Prod'da seed'lendi (karanlık).

**Tests** `tests/faz3/season.test.ts` 11/11; faz0+1+2+3 **73/73**. DİKKAT: test DB baseline'sız (P3005) → migration `db execute` ile test DB'ye de uygulandı.

**AÇILIŞ el kararı (kullanıcı):** (1) `SEASON_ENABLED` flag + `SeasonDefinition.active=true` (+ redis `feature-flags:all` del), (2) premium pack ASC ürünü (`season_launch_1__premium_pass` PackDefinition) + StoreKit + anchor/Omnibus doğrulaması, (3) tier itemsJson kozmetik zenginleştirme.

**iOS LANDED (2026-07-21)** — commit `8c9b3f8` (`feat/simulated-framing-compliance`), iPhone Air build exit 0. Otoban metaforu §147:
- `Service/BackendService/SeasonService.swift` — GET /season/home + POST claim + claim-all (QuestService deseni, `{data:}` envelope, Bearer). DTO'lar backend şemasının aynası.
- `ViewModel/HighwayPassViewModel.swift` (`@MainActor .shared`) — fetchIfStale + claim + claimAll; başarıda `playEnhanced(.win)` + `AchievementCelebrationHost` (.achievementUnlocked) + justClaimedKey morph. Bakiye tazeleme VIEW'da (`userVM.refreshAfterAction` → BalanceDeltaWatcher +N GOLD toast'ı bedava).
- `View/Main/HighwayPassView.swift` — StarfieldBackdrop header + HXP bar (SpacedLinearProgressStyle) + dürüst geri sayım (server endsAt) + iki-şerit LazyHStack node rayı. Node durumları: claimable (accent glow, tap→claim) / claimed (checkmark, dim) / premiumLocked (lock, tap→premium pack) / locked (.ghost). Premium CTA + Claim All (retro-unlock). **repeatForever YOK** (statik glow — animation-lifecycle kuralı).
- Router `.highwayPass` (case + pushHighwayPass + destinationView); SideMenu Daily kategorisi + Profile girişi (ProfileItem `check-badge` asset) — **yalnız `seasonVM.available` iken görünür** (server available:false → çift karanlık, sıfır iz).

**iOS DİKKAT**: ProfileItem `Image(itemImageName)` ASSET kullanır (SF Symbol değil) → yeni row için mevcut asset gerekir (Highway Pass = `check-badge`). onChange iOS 17.6 iki-param form `{ _, new in }`. Celebration host'ları MainTabView'de ZATEN mount'lu (yeni host ekleme). RewardsView `.pageTitle(...)` + StarfieldBackdrop shell = tam-ekran şablonu.

**Görsel doğrulama açılışta**: karanlıkken ekran boş + girişler gizli → cihazda görünecek bir şey yok; SEASON_ENABLED+active açılınca otoban render olur (o an simülatör screenshot ile göz denetimi önerilir).
