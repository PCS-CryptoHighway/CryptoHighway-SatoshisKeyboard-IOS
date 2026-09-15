# KURTARILAN — Backend Bug: Progression Modülleri (reward/leaderboard/season/refinement/mission/daily-challenge/events/quest)

> Düşen Ajan 8'in ikinci alt-ajanının tamamladığı denetim. Session-limit çökmesinden ÖNCE üretildi, diske yazılamadan context'te kaldı; kurtarıldı. İncelenen dosya: 51, okunamayan yok.

## DOKTRİN İHLALİ — applyMutation BYPASS

- **[KRİTİK]** `reward/reward.service.ts:21-37` — `grantReward` fasadı tamamen atlıyor: `depositFunds`'a **meta bile geçmiyor** (memoryCore.service:394 `if (meta)` → `MemoryCoreTransaction` de yazılmıyor). Ne `idempotencyKey`, ne `EconomyMutation`, ne P1X-satılmaz invaryantı; leaderboard ödülü + FIRST_N kampanyası bu yoldan para basıyor ve denetim defterinde hiç görünmüyor.
- **[KRİTİK]** `reward/reward.service.ts:445-448` — `processRewardTask` günlük görev ödülünü `depositFunds(tx,{userId,amount})` ile doğrudan yatırıyor, meta yok → tx log yok, `EconomyMutation` yok. Çift-ödeme kapısı (updateMany claimedAt:null) doğru ama grant fasad dışı.
- **[KRİTİK]** `daily-challenge/daily-challenge.service.ts:298-374` — Claim idempotency **yalnız Redis SET NX**; DB'de hiçbir claim tablosu yok (`grep model DailyChallengeProgress` → 0) ve `applyMutation` kullanılmıyor. Redis flush/eviction/failover = aynı gün tekrar P1X. Kardeş DailyReturn `@@unique([userId,dayKeyUtc])` taşıyor (schema.prisma:2775-2793) — bu hat tek istisna.
- **[ORTA]** `daily-challenge/daily-challenge.service.ts:371-374` — Grant hatasında `redisClient.del(key)` claim'i serbest bırakıyor; commit sonrası ortaya çıkan bir hata (bağlantı kopması) fırlatırsa kilit silinir ve ikinci claim ödeme yapar (ŞÜPHELİ ama açık pencere).

## ÇİFT DAĞITIM / SETTLEMENT IDEMPOTENCY

- **[KRİTİK]** `leaderboard/reward/leaderboard.reward.service.ts:230-243, 384-396` — `LeaderboardRewardDistribution` unique kaydı döngünün **BAŞINDA okunup SONUNDA yazılıyor**; kullanıcı başına claim satırı yok. Cron + admin `/rewards/distribute-manual` eşzamanlı koşarsa ikisi de "kayıt yok" görür ve tüm tabloya ödül **iki kez** dağıtılır.
- **[KRİTİK]** `leaderboard/reward/leaderboard.reward.service.ts:400-404` — Dış `catch` her hatayı yutup `{status:'FAILED'}` dönüyor; 384'teki upsert patlarsa grant'ler yapılmış ama **hiç kayıt yazılmamış** olur → sonraki koşu herkese sıfırdan yeniden dağıtır.
- **[ORTA]** `leaderboard/reward/leaderboard.reward.service.ts:313-317` — `getExcludedRewardUserIds()` null dönerse (kalkan arızası) filtre **düşürülüp dağıtıma devam ediliyor**; bot ve misafirler gerçek ödül alır.
- **[ORTA]** `leaderboard/reward/leaderboard.reward.schema.ts:4-9` — `itemCode` type==='ITEM' iken bile `optional`; `amount` kesirli olabilir → `addUserItemByCode(tx,uid,undefined,…)` ya da `p1xTamsayiOlmali` reddi → kullanıcı sessizce failed listesine düşer.
- **[DÜŞÜK]** `leaderboard/reward/leaderboard.reward.service.ts:222-223` — `targetDate.setDate(now.getDate()-offsetDays)` YEREL tarih aritmetiği, `resolvePeriodDates` UTC; DST veya UTC gece yarısına yakın koşuda yanlış dönem (ŞÜPHELİ).

## SEZON GEÇİŞİ / ÖDÜL KAYBI

- **[ORTA]** `season/season.service.ts:441-467` — Devir penceresinde (takvim "sezon içinde" ama `status` henüz ACTIVE değil) kazanılan HXP **kaydedilmeden atılıyor**, yalnız `logger.warn`.
- **[ORTA]** `season/season.service.ts:473-492` — Günlük cap `count()` ile check-then-write; `dedupeKey` sayacın kendisinden (`:${used}`) türetiliyor. Bir `SeasonXpEvent` satırı silinirse anahtar tekrar eder ve cap delinir; eşzamanlı tick'te unique çakışması dış `catch`te sessizce yutulur.
- **[DÜŞÜK]** `season/season.service.ts:584-616` — Eşzamanlı claim'de kaybeden taraf P2002'yi yakalamıyor → istemciye `alreadyClaimed` yerine 500. Para güvende, sözleşme değil.
- **[DÜŞÜK]** `season/season.route.ts:32-33` — Zod yok; `tier` yalnız `typeof === 'number'` (kesirli/negatif geçer) → Prisma Int'e düşüp 500.
- **[ORTA]** `season/season.service.ts:106-117` — Kodun kendi yorumu `processSeasonRollover`'ın iki LİMİTSİZ `updateMany` koştuğunu ve birden çok sezonun ACTIVE olabileceğini yazıyor; `getActiveSeason` deterministik seçimle kurtarıyor ama diğer aktif sezonun oyuncuları HXP kazanamaz (ŞÜPHELİ).

## REFINEMENT — malzeme/bakiye

- **[KRİTİK]** `refinement/refinement.service.ts:106-116` — `burnItem` klasik check-then-write: `findUnique` ile miktar okunup sonra koşulsuz `decrement`. Eşzamanlı iki refine (`quantity=5`, `boostCount=3`) ikisi de kapıyı geçer, ikisi de 3 düşer → **quantity=-1**. Aynı fonksiyon GOLD için de (satır 405-413) → negatif Gold / bedava scroll. Doğrusu: `updateMany({where:{id,quantity:{gte:qty}}})` + `count===0` kapısı.
- **[ORTA]** `refinement/refinement.service.ts:387-413` — P1X satır kilidiyle (`lockMemoryCoreByUserId`) çekiliyor ama GOLD kilitsiz okunup yakılıyor: iki para birimi farklı garanti alıyor.
- **[ORTA]** `refinement/refinement.service.ts:421` — Ücretli zar `Math.random()` (CSPRNG değil) ve `refineItem`'ın **hiç idempotency anahtarı yok**: istemci retry / çift POST malzeme + P1X + Gold'u ikinci kez yakar.
- **[DÜŞÜK]** `refinement/refinement.types.ts:14-17` — `costPaid.p1xAmount` JS `number` (11010 seviyede 1.1e13); defter Decimal. MAX_SAFE_INTEGER altında ama tip sınırı yazılı değil.

## MISSION / STREAK

- **[ORTA]** `mission/mission.service.ts:210-306` — `reconcileSignalPositions` açık pozisyonları **transaction DIŞINDA** okuyup emir açıyor; `/intel/execute` eşzamanlı iki kez → aynı sembol iki pozisyon, P1X iki kez çekilir. Uçta idempotency/kilit yok.
- **[ORTA]** `mission/mission.cycle.service.ts:109-160` — `findFirst(status:OPEN)` → `create`: OPEN cycle üzerinde kısmi unique yok, iki eşzamanlı çağrı **iki OPEN cycle** doğurur.
- **[ORTA]** `mission/mission.controller.ts:174,189` — `limit = Number(req.query.limit)` sınırsız ve doğrulanmamış → Prisma `take` (`?limit=1e9`/`abc`→NaN).
- **[ORTA]** `mission/mission.leaderboard.service.ts:87-113,146-158` — `getExecutionLeaderboard` ve `getUserExecutionRank` bot/misafir dışlaması **hiç uygulamıyor**; streak tahtası uyguluyor. Aynı ekranda iki farklı kural.
- **[ORTA]** `mission/mission.service.ts:388-433` — `updateCurrentSignal` varlıkları tx içinde değiştiriyor ama `ensureSignalCycleForSignal`+`addSnapshot` commit SONRASI; ikincisi patlarsa sinyal yeni varlıklarla, cycle eski hash'le kalır.
- **[DÜŞÜK]** `mission/mission.progress.service.ts:225-268` — `applyMutationTx` `replayed:true` dönse bile `dailyP1xReward` sıfırlanmıyor; istemciye ödenmemiş ödül bildirilir.
- **[DÜŞÜK]** `mission/mission.progress.service.ts:345` — `dailyStreakFiredCache` sınırsız `Map`, hiç boşaltılmıyor (userId başına kalıcı satır).

## LEADERBOARD YAZIM HATTI

- **[ORTA]** `leaderboard/leaderboard.handler.ts:87,142-145,255-257,320` — Tüm handler'lar read-modify-write: `playCount:existing.playCount+1`, `wins/matches/winRate`, `sumPnlPercent.plus(...)` bellekte hesaplanıp yazılıyor. BullMQ eşzamanlı iş çalıştırıyorsa güncelleme kaybı — ve bu alanlar ödül sıralamasını besliyor. `increment` kullanılmalı.

## REWARD KAMPANYA

- **[ORTA]** `reward/reward.service.ts:53-114` — `currentParticipants` **duplicate kontrolünden ÖNCE** artırılıyor ve `existing` bulununca geri alınmıyor. `handleUserCreated`/`handleGuestLinked` aynı kullanıcı için tekrar çağrılırsa ilk-N kontenjanı yanar.
- **[ORTA]** `reward/early-user-reward.service.ts:69-348` — Global advisory kilidi tutan `$transaction` içinde `sendNotificationEvent` (satır 337, BullMQ/Redis) çağrılıyor; kuyruk yavaşlarsa tüm 10.000 slot tahsisi bloklanır, kuyruk hatası başarılı grant'i geri alır.

## EVENTS / EXPERIMENT / QUEST

- **[DÜŞÜK]** `events/events.service.ts:444-447` — `ACTIVE→SETTLING` geçişinde `active:true` filtresi yok (üstteki `SCHEDULED→ACTIVE`'de var); kapatılmış etkinlik yine uzlaşır ve ödül dağıtır.
- **[DÜŞÜK]** `events/events.service.ts:388-401` — `applyMutation` kendi tx'ini açıyor, `settledRank` yazımı ayrı; arada çökerse grant yapılmış ama işaretlenmemiş satır kalır (grant idempotent, para güvende, denetim izi değil).
- **[DÜŞÜK]** `experiment/experiment.service.ts:97-100` — Varyant `deleteMany`+`createMany` transaction dışında; `createMany` patlarsa deney varyantsız kalır ve `getAssignmentsForUser` sessizce atlar (satır 44).
- **[DÜŞÜK]** `quest/quest.route.ts:32-33` — Zod yok, `code` ham string (risk düşük, findUnique; kardeş uçlarla tutarsız).

## DOĞRU BULUNANLAR (kayıt için)
`quest.claimQuest` (updateMany claimedAt:null → applyMutationTx, anahtar `quest:<uid>:<code>:<dayKey>`), `season.claimReward` (@@unique + `season:<uid>:<seasonId>:<tier>:<track>`), `events.settleEvent` (`event:<eventId>:<uid>`), `reward.processRewardTask` claim kapısı, `mission.recordActivity` (Serializable + `streak-daily:<uid>:<date>`), `early-user-reward` global advisory kilidi — doktrine uygun.

## KAPSAM
İncelenen dosya: **51** (mission 7, season 4, leaderboard 10, reward 14, quest 2, daily-challenge 5, refinement 5, events 2, experiment 2). Bağlam: `memoryCore/economy.service.ts`, `memoryCore.service.ts` (kısmi), `prisma/schema.prisma`, `app.ts`, `utils/time.ts`, `permission.service.ts`, `account-link.guard.ts`. Okunamayan: yok.
