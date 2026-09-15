---
name: project-faz4-live-events
description: FAZ-4 Live Events (LiveOps turnuva/etkinlik) backend LANDED prod karanlık; state-machine + server-authoritative skor + rank settlement + reconciler cron; iOS calendar/detail/leaderboard ekranları bekliyor
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-21T05:05:00.115Z
---

**FAZ-4 Live Events — backend LANDED (2026-07-21)** — master plan [[selam-snug-tower]] §120-128, oturum-sıklığı zirvesi. Commit `5ae7945` PROD'DA (karanlık), health 200, `/events/calendar` 401 (route bağlı). Çift karanlık: `LiveEvent.active=false` + `EVENTS_ENABLED` flag (zaten seed'liydi).

**Şema (2 model, migration `20260721020000_live_events` — elle SQL, `db execute`):**
- `LiveEvent` (`type`: DOUBLE_YIELD/LFA_TOURNAMENT/TRADING_COMPETITION/SIGNAL_EVENT/COMMUNITY_GOAL; `scoreMetric`; `status` SCHEDULED→ACTIVE→SETTLING→ENDED; `rewardConfigJson` rank-based TAM görünür `[{rankStart,rankEnd,gold,items}]`; `goalTarget`; `settledAt`)
- `UserLiveEventEntry` (`score` + `enrolledAt`; `@@unique[userId,eventId]` çift-kayıt; `@@index[eventId,score]` leaderboard; `settledRank`/`mutationId` audit köprüsü)

**Servis (`src/features/events/events.service.ts`):**
- `getEventCalendar` → flag gate → `{available, now, soon, past}` (ACTIVE/SCHEDULED/ENDED-14gün) + user entry.
- `enrollEvent` → idempotent upsert; yalnız ACTIVE (SCHEDULED 409, kapalı 404).
- `tickEventScore` → FIRE-AND-FORGET; yalnız ENROLL edilmiş kullanıcıya + eşleşen `scoreMetric` ACTIVE event'e `score++`. Server-authoritative; **LFA'ya SIFIR temas** (yalnız okur).
- `getEventLeaderboard` → score desc (tie-break enrolledAt asc) top-N + user batch + `me{rank,score}`. **v1 POLLED** (WS canlı fanout sonraki dalga).
- `settleEvent` → deterministik rank-based; `applyMutation` (kind `EVENT_REWARD`, source GAMEPLAY → P1X-satılmaz invariant; yalnız Gold/item); idempotent `event:<id>:<uid>`; yalnız SETTLING → ENDED+settledAt.
- `reconcileEvents` → state machine tek pass (SCHEDULED→ACTIVE→SETTLING→settle→ENDED); idempotent.

**Skor hook'ları** (mevcut `tickSeasonXp` yanına `void tickEventScore`, flag kapalıyken no-op): `lfa.socket.ts` (OMEGATSU_COMPLETE/LFA_DROP), `market.deployment.service.ts` (TRADE_COMPLETE), `fightarena.service.ts` (FIGHTARENA_BOUT). SIGNAL_EVENT metric'siz (signal feature yok).

**Reconciler cron** (`scheduler.ts` `*/5 * * * *`) → jobs [13]. **Seed** (`scripts/seed-events.ts`): 3 event karanlık (lfa_tournament_launch / trading_cup_launch / double_yield_weekend). Prod'da seed'lendi.

**Economy**: `EconomyMutationKind`'a `EVENT_REWARD`. Routes: GET /events/calendar, GET /events/:code, POST /events/:code/enroll, GET /events/:code/leaderboard.

**Tests** `tests/faz4/events.test.ts` 6/6; faz0-4 **79/79**.

**WS canlı leaderboard fanout LANDED (2026-07-21)** — backend `428b8a4` (prod; log `WS: subscribed liveEvent:leaderboard` doğrulandı) + iOS `dd6cab6` (build exit 0). Polled leaderboard'a real-time katman:
- **Backend**: `tickEventScore` skor değişince (`res.count>0`) event top-20'yi `liveEvent:leaderboard` Redis kanalına yayımlar; `wssOnline` `liveEvents` topic'ine abone client'lara fanout (market:price broadcast deseni). **LEADING-EDGE THROTTLE** `publisher.set(liveEvent:lb:pub:<id>, {NX,EX:2})` → 2sn'de bir. `getEventLeaderboard` + fanout paylaşımlı `fetchLeaderboardEntries`. Sıralama server-authoritative (pay-to-win yok).
- **iOS**: `RealTimeService` (gerçek sınıf; `RealTimeCenter` facade `.shared`) — `liveEvents` topic + `liveEventLeaderboardUpdates` subject (internal — `EventLeaderboardEntryDTO` internal, aynı modül) + `"liveEvent:leaderboard"` handleText decode (isMe client-side uid eşleşmesi) + `subscribeLiveEvents`. `LiveEventDetailViewModel.load` → subscribeLiveEvents + tek observer (kendi code'unu filtreler) → leaderboard canlı. **Polled FALLBACK kalır**.
- **iOS DİKKAT**: RealTimeCenter facade metodları forward eder (`service.X`); yeni subject/subscribe hem `RealTimeService`'e HEM facade forward'ına eklenir. Public property internal tip sızdıramaz → subject internal.

Karanlık: EVENTS_ENABLED kapalı → ACTIVE event yok → fanout hiç ateşlemez.

**Event-tagged Caravan packs LANDED (2026-07-21)** — backend `0282fdc` (prod, migration `20260721040000_caravan_event_tag`) + iOS `3d52c5c` (build exit 0).
- **Şema**: `CaravanItem.liveEventId String?` + FK LiveEvent (SetNull) + index; `LiveEvent.caravanItems` relation. null → normal item (etkilenmez). `caravan.item.service` runRules Omit'ine `liveEventId` eklendi (tsc fix).
- **Backend**: `getEventDetail.packs[]` — event'e etiketli + ŞU AN pencerede (gerçek startsAt/endsAt) caravan item'ları (`caravanItemId`+`name`+`imageUrl`+`appleProductId`+`priceUsd`).
- **iOS**: `EventDetailData.packs` + `EventPackDTO`; `LiveEventDetailView` "EVENT PACK" bölümü → pack kartı (ItemIcon + StoreKit displayPrice) → buy = **kanonik ITEM IAP deseni** (starter pack): `products.first(appleProductId)` → `iapManager.purchase` → `purchaseItemAsync(caravanItemId=appleProductId)` → `finishTransaction` → `refreshAfterAction` + win. Etiketli pack yoksa bölüm gizli (dark-safe).
- **Etiketleme = admin/content adımı**: bir CaravanItem'a `liveEventId` yaz (henüz etiketli yok → packs boş → karanlık).

**DOUBLE_YIELD güvenli hedefi LANDED (2026-07-21)** — backend `e842936` (prod, kod-only). Hedef = **Season HXP 2×** (tek güvenli seçenek: LFA-freeze + P1X-satılmaz + enflasyon-riski üçlüsünü karşılar).
- `tickSeasonXp`: AKTİF DOUBLE_YIELD event varsa `grantedXp = cfg.xp * 2` (`isDoubleYieldActive`, 30sn wall-clock cache; `__resetDoubleYieldCache` test helper).
- **Neden güvenli**: LFA'ya temas yok (season pipeline ayrı); P1X yok; **ENFLASYON YOK** — toplam sezon ödül havuzu SABİT + idempotent (50 tier, her biri bir kez): 2× yalnız ilerlemeyi HIZLANDIRIR, toplam Gold ödemesini ARTIRMAZ. HXP sezon-sonu sıfırlanır. Günlük cap KEZ sınırı → maks HXP/gün bounded.
- Seed başlığı **"2X HIGHWAY PASS XP"** (dürüst — 2× Gold değil, HXP; §1.5). Yalnız SEASON aktifken anlamlı (season-synergy). iOS gerekmez (event takvimi başlığı gösterir).
- Test faz3 12/12 (DOUBLE_YIELD 2×). **DİKKAT**: faz2 ad-reward "cap ertesi gün" testi zaman-robust yapıldı (EconomyMutation.createdAt DB-now; gerçek takvim ilerleyince mock-now penceresiyle çakışıyordu — prod'da now==gerçek-zaman, mantık doğru). faz0-5 **89/89**.

**✅ Para-kazanma planı KOD TARAFI %100** — kalan yalnız FAZ-2 gerçek AdMob SDK (dış governance/hesap; skeleton hazır).

**AÇILIŞ el kararı (kullanıcı):** `EVENTS_ENABLED` flag + `LiveEvent.active=true` (+ redis `feature-flags:all` del) + rank ödül değerlerini doğrula.

**iOS LANDED (2026-07-21)** — commit `7659156` (`feat/simulated-framing-compliance`), iPhone Air build exit 0.
- `Service/BackendService/EventsService.swift` — GET calendar/:code + POST enroll + GET leaderboard (SeasonService deseni, `{data:}` envelope). DTO'lar backend aynası.
- `ViewModel/LiveEventsViewModel.swift` — `LiveEventsViewModel(.shared)` takvim+available (gate'ler) + `LiveEventDetailViewModel` (per-screen) detay+leaderboard+enroll; enroll'da `playEnhanced(.login)` + `userVM.refreshAfterAction`.
- `View/Main/LiveEventCalendarView.swift` — StarfieldBackdrop + LIVE NOW/STARTING SOON/RECENT bölümleri; tema-afişli event kartları (`EventVisual` tip→accent/ikon eşlemesi), dürüst geri sayım, status pill + ENTERED rozeti.
- `View/Main/LiveEventDetailView.swift` — Enter Event (enroll) + YOUR RANK/SCORE + tam-görünür rank ödül tablosu + canlı leaderboard (`KFImage` avatar, me highlight, refresh). repeatForever YOK.
- Router `.liveEvents` + `.liveEventDetail(code:)` (param'lı route, coinDetail deseni); SideMenu Daily kategorisi "Live-Events" — **yalnız `eventsVM.available` iken görünür**.

**iOS DİKKAT**: avatar = `KFImage(URL(string:)).placeholder{}.cacheMemoryOnly().resizable().scaledToFill().clipShape(Circle())` (import Kingfisher). `EventVisual` enum tip→accent/ikon tek kaynak (LiveEventCalendarView'de, detail de kullanır).

**Görsel doğrulama açılışta**: karanlıkken boş + girişler gizli; EVENTS_ENABLED+active açılınca render (simülatör screenshot ile göz denetimi önerilir).
