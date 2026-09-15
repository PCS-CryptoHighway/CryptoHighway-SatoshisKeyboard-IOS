---
name: project-faz5-vip
description: "FAZ-5 VIP depth (ARPPU, pay-to-win DEĞİL) backend LANDED prod karanlık; lifetime rank + idempotent VipPoints + aylık stipend + score-safe kozmetik; iOS VIPStatusView + leaderboard kozmetiği bekliyor"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-20T23:03:48.490Z
---

**FAZ-5 VIP / Abonelik Derinliği — backend LANDED (2026-07-21)** — master plan [[selam-snug-tower]] §131-141, para-kazanma planının SON fazı (ARPPU/whale ladder, **pay-to-win DEĞİL**). Commit `ebedc4d` PROD'DA (karanlık), health 200, `/vip/status` 401. Çift karanlık: `VipTierConfig.active=false` + `VIP_ENABLED` flag (zaten seed'liydi).

**GUARDRAIL (yapısal + test'li — pay-to-win yasağı):**
- **Lifetime VIP Rank** (`lifetimePoints`/`tier` ASLA düşmez) vs **Active Perks** (stipend/kozmetik — yalnız aktif abonelikte konfor). `getVipStatus.activePerksEnabled` = aktif sub.
- Perk taksonomisi `VIP_PERK_KINDS = [COSMETIC, CONVENIENCE, STIPEND]` — **POWER YOK** (şemada power alanı yok → yapısal imkânsız; otomatik test).
- **LEADERBOARD PUANI VIP'ten ETKİLENMEZ**: `getVipCosmetics` yalnız `{tier, frameMotif, color}` döner (skor/puan alanı YOK — invariant test).
- VipPoints bakiye DEĞİL: prestij akümülatörü, sink yok, harcanamaz/satılamaz (enflasyon-immün).

**Şema (4 model, migration `20260721030000_vip_depth`):**
- `VipTierConfig` (tier merdiveni, minPoints, frameMotif/color kozmetik, monthlyStipendGold)
- `UserVipStatus` (lifetimePoints + tier — yalnız yükselir; `@@unique userId`)
- `VipPointsLedger` (`@@unique[source,refId]` idempotent birikim)
- `VipPerkGrantLog` (`@@unique[userId,perkType,periodKey]` aylık çift-grant koruması)

**Servis (`src/features/vip/vip.service.ts`):**
- `accrueVipPoints` — purchase'tan **TX DIŞI fire-and-forget** (atomikliğe risk yok; idempotent pre-check + ledger unique). tier lifetime yükselir.
- `getVipStatus` — flag gate → tier/lifetimePoints/nextTier + activePerksEnabled.
- `getVipCosmetics(requesterId, userIds)` — leaderboard satır kozmetiği (score-safe; flag-dark → {}).
- `grantMonthlyStipend` — cron; `applyMutation` (kind `VIP_STIPEND`, source SUBSCRIPTION); aylık periodKey idempotent; yalnız aktif sub.

**Hook**: `purchase.service` grant sonrası (TX dışı) `void accrueVipPoints` (PACK gold / TOPUP amount ≈ harcama proxy, refId `<provider>:<txId>`). **Stipend cron** (`scheduler.ts` `30 3 * * *`) → jobs [14]. **Seed** (`scripts/seed-vip-tiers.ts`): 5 tier karanlık (Standard→Quantum VIP; minPoints 0/5K/20K/60K/150K; stipend 0/200/500/1200/3000). Prod'da seed'lendi. Economy: `EconomyMutationKind` `VIP_STIPEND`.

**Tests** `tests/faz5/vip.test.ts` 9/9; faz0-5 **88/88**.

**AÇILIŞ el kararı (kullanıcı):** `VIP_ENABLED` flag + `VipTierConfig.active=true` (+ redis del) + tier eşik/stipend değerlerini ekonomi-dengesiyle doğrula.

**iOS LANDED (2026-07-21)** — commit `da7e1f6` (`feat/simulated-framing-compliance`), iPhone Air build exit 0. Backend'e `pointsIntoTier`/`pointsForNextTier` eklendi (ladder bar; commit `8882f6b`, prod'da).
- `Service/BackendService/VipService.swift` — GET /vip/status + POST /vip/cosmetics (SeasonService deseni). DTO'lar backend aynası.
- `ViewModel/VIPViewModel.swift` (`@MainActor .shared`) — status + available (gate) + fetchIfStale; **rank-up tespiti** (`@AppStorage vip.lastKnownTier`) → "VIP RANK UP" celebration (`playEnhanced(.equipPrimal)` + AchievementCelebrationHost); ilk okuma sessiz.
- `View/Main/VIP/VIPStatusView.swift` — StarfieldBackdrop + **TierFrameView frame'li avatar** (motif→ItemTier: paragon/ancient/primalAncient) + LIFETIME POINTS + tier ladder bar (SpacedLinearProgressStyle) + **Active Perks kartı** (stipend/kozmetik; inaktifse "Activate with Membership" → subscriptions tab) + **GUARDRAIL copy** ("cosmetic & comfort — never pay-to-win"). repeatForever YOK.
- Router `.vipStatus` + pushVipStatus + destinationView; SideMenu Marketplace kategorisi "VIP/Membership" — **yalnız `vipVM.available` iken görünür**.

**iOS DİKKAT**: server `color` hex → `Color(hex:)` (dinamik server değeri, hardcoded literal değil — RDL istisnası). frameMotif "primal" → `.primalAncient` (ItemTier). SideMenu artık 3 monetizasyon VM gate'i: seasonVM/eventsVM/vipVM (onChange isShowing fetchIfStale).

**Leaderboard VIP kozmetiği LANDED (2026-07-21)** — backend `12ffe0d` (prod) + iOS `ea4f5db` (build exit 0). **Server-embedded** (client ekstra çağrı yok): `leaderboard.service.ts` LFA enrichment bloğunda (identityBadges'in BİREBİR deseni) `_userId` eşlemesiyle `vipTier/vipFrameMotif/vipColor` eklendi — **GLOBAL VIP_ENABLED gate** (rollout değil; kozmetik herkese aynı), tier 0 → süs yok, `delete r._userId` (privacy). `LeaderboardListView` type + iOS `LeaderBoardData` opsiyonel alanlar. `RankUserScore`: avatar DIŞ halka (tier renginde, doktrin halkasının dışında) + isim rengi (vipAccent) + crown badge; param'lar default nil (non-breaking). **SKORA/SIRALAMAYA SIFIR ETKİ** (ayrı sorgu; ordering skor sortundan). Yalnız LFA leaderboard'da (identity ile aynı scope). Karanlıkken backend VIP alanı yok → hiçbir süs.

**PurchaseScreen VIP status card LANDED (2026-07-21)** — iOS `8addc83` (build exit 0, backend değişmedi — mevcut `/vip/status`). `PurchaseScreen.swift` PREMIUM şeridinin altına kompakt kart: crown accent + tierName + ACTIVE rozeti + next-tier ladder bar (veya MAX) + chevron; tap → `pushVipStatus()`. Bir-kerelik appear animasyonu (spring scale+opacity, **repeatForever YOK**); yalnız `vipVM.available` iken render; fetch PREMIUM şeridi onAppear'da.

**✅ FAZ-5 iOS TAM**: VIP Hub ekranı + leaderboard satır kozmetiği + PurchaseScreen kartı — hepsi karanlık, build temiz. **Kalan tüm-plan sonraki-dalga (sadece dış-bağımlılık):** FAZ-2 gerçek AdMob SDK (SPM+hesap+consent); FAZ-4 WS canlı leaderboard fanout (real-time; v1 polled çalışıyor).

**🎯 Para-kazanma master planı TAMAM (FAZ-1→FAZ-5)**: tüm backend prod karanlık + tüm ana iOS yüzeyleri. Açılış flag'leri + ASC ürünleri kullanıcı el kararı.
