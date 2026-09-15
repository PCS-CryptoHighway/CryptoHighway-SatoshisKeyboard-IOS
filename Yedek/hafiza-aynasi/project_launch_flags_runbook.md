---
name: project-launch-flags-runbook
description: "Para-kazanma FAZ-1→5 açılış flag runbook'u — flip mekanizması, faz-faz ön-koşul/içerik-active adımları, önerilen sıra, guardrail; prod'da her şey karanlık"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-21T07:36:33.214Z
---

**Açılış Flag Runbook LANDED (2026-07-21)** — `LAUNCH_FLAGS_RUNBOOK.md` (backend repo kökü, commit'lenmedi — planning deliverable). Para-kazanma [[selam-snug-tower]] FAZ-1→5 açılış rehberi.

**Prod gerçek durumu (doğrulandı):** 6 faz flag'i (`OFFERS/DAILY/ADS/SEASON/EVENTS/VIP_ENABLED`) hepsi `enabled=false`, `rolloutPercent=100`; tüm içerik `active:false` (offers/season/events/vip = 0 aktif). `QUESTS_ENABLED`/`FIGHTARENA_ENABLED` satırları DB'de YOK (upsertFlag açarken oluşturur).

**Flip mekanizması (çift anahtar):** (A) flag `enabled=true` + (B) içerik `active=true`.
- **API (tercih):** `PUT /config/flags/admin` (ADMIN Firebase token) `{key, enabled, rolloutPercent}` → `upsertFlag` `invalidateCache()` çağırır (redis otomatik düşer).
- **DB-direct:** `UPDATE "FeatureFlag" SET enabled=true...` + **mutlaka** `redis-cli del feature-flags:all`.
- **Kademeli:** `rolloutPercent` deterministik (`hash(userId+key)%100`); canary %10 → guardrail → %25/50/100.

**İçerik-active tablosu:** OFFERS→`OfferTemplate.active`; SEASON→`SeasonDefinition.active` (+reconciler status ACTIVE); EVENTS→`LiveEvent.active` (+reconciler); VIP→`VipTierConfig.active`; ADS→yok (kod-sabit placement); DAILY/QUESTS→içerik seed'li.

**Önerilen sıra (risk-artan):** 1) DAILY+QUESTS (güvenli, IAP yok) 2) OFFERS (anchor/Omnibus + ASC packs) 3) VIP (yeni ürün yok; VipPoints flag'den bağımsız KARANLIKTA birikiyor → retroaktif) 4) SEASON (premium pass ASC) 5) EVENTS (ödül doğrulama) 6) ADS (AdMob SDK+hesap — flag tek başına ölü, EN SON).

**Kullanıcı governance ön-koşulları:** ASC ürünleri (packs/gold/season premium pass/subs), anchor Omnibus-doğrulama, AdMob SDK+hesap+SSV URL+ATT/UMP, season/event/vip değer doğrulama, ADMIN hesap veya SSH. **Rollback:** flag `enabled=false` (anında). Grant'ler idempotent → tekrar açılışta çift-ödül yok.

---

## AÇILIŞ İLERLEMESİ (canlı)

**Adım 1 — DAILY + QUESTS LANDED (2026-07-21, %25 canary):** İlk gerçek prod flag flip'i. DB-direct (SSH node prisma upsert) + redis del (key zaten boştu → cache TTL temiz).
- **İçerik (B)**: 6 QuestDefinition aktive edildi (`daily_omegatsu_1/3/5`, `daily_drop_1`, `daily_trade_1/3`; Gold 150-800). DailyReturnSlot 28-gün track ZATEN seed'liydi (milestone 7/14/21/28).
- **Flag (A)**: `DAILY_ENABLED` + `QUESTS_ENABLED` → `enabled=true, rolloutPercent=25` (QUESTS_ENABLED satırı upsert ile OLUŞTU — PHASE_FLAG_SEED'de yoktu).
- **Uçtan uca doğrulandı** (dist servis çağrısı, gerçek kullanıcı): QUESTS cohort ~%25 (5/20 deterministik), `getQuestHome` available:true + 3 rotasyon görevi; `getDailyHome` available:true + 28-gün track + streak. pm2 hata YOK. App redis = localhost:6379 (redis-cli aynı).
- **RAMP komutu** (SSH): `node` prisma `featureFlag.update rolloutPercent` + `redis-cli del feature-flags:all`. **ROLLBACK**: `enabled=false` aynı yolla.
- **%100 RAMP (2026-07-21)**: `rolloutPercent 25→100` her iki flag; cohort 20/20=%100 doğrulandı. **DAILY+QUESTS tüm kullanıcılara CANLI.**
- **Sıradaki runbook adımı**: 2) OFFERS (anchor/Omnibus + ASC packs ön-koşulu — kullanıcı governance).

**Adım 2 — SEASON Free-first LANDED (2026-07-21, %25 canary):** Premium (MONEY IN zirvesi) ASC ürünü kullanıcı governance'ı olduğu için **FREE-FIRST** açıldı. Backend kuralı `6b4f92b`: `getSeasonHome` `premiumPackKey==null` iken PREMIUM tier'ları filtreler + hasPremium false → dead-end "Unlock Premium" CTA yok, orphan premium tier yok.
- **Flip**: `season_launch_1` → `active=true` + `premiumPackKey=null` (premium gizle); `SEASON_ENABLED enabled=true rolloutPercent=25`; redis del.
- **Ekonomi doğrulandı**: FREE 7800 Gold / PREMIUM 17400 Gold / 30 gün — bounded (günlük quest 150-800/gün'e göre enflasyonist değil).
- **Uçtan uca doğrulandı**: getSeasonHome cohort → available:true, 50 FREE tier, hasPremium:false, allFree:true. HXP hook'ları canlı (gameplay'den akar).
- **PREMIUM açmak için (MONEY IN zirvesi, kullanıcı adımı)**: (1) ASC premium pass ürünü (`~$4.99-9.99`, Omnibus-doğrulanmış) + StoreProduct; (2) `PackDefinition` key `season_launch_1__premium_pass` + o appleProductId; (3) `season_launch_1.premiumPackKey='season_launch_1__premium_pass'` geri set (→ premium tier + CTA görünür); (4) opsiyonel PREMIUM tier itemsJson kozmetik.
- **%100 RAMP (2026-07-21)**: `SEASON_ENABLED rolloutPercent 25→100`; cohort 20/20=%100 doğrulandı. **SEASON Free track tüm kullanıcılara CANLI.** **ROLLBACK**: `enabled=false`.

**Adım 3 — VIP LANDED (2026-07-21, %100):** Yeni ürün gerektirmedi (mevcut sub+harcama üstüne biner). VipTierConfig 5 tier active=true; VIP_ENABLED enabled %25→%100 (cohort doğrulandı). Birikim henüz 0 (qualifying pack/topup satın alması olmamış) → VIP aspirational açıldı (Standard tier + ladder = spend→VIP conversion driver); birikim akınca tier'lar dolar, stipend cron + leaderboard kozmetiği tier>0'da devreye girer. Değerler tunable (VipTierConfig data). getVipStatus doğrulandı: available:true, tier 0, nextTier VIP Bronze. Rollback: enabled=false.
