# 09 — Backend Perspektifinden Derin Fark Analizi

Tarih: 2026-08-27 · Analiz ekseni: **endpoint–tüketim eşleşmesi** (server sunumu ↔ istemci çağrısı)

## Kapsam ve Yöntem

> **ÖLÇÜM DAMGASI:** Bu rapordaki tüm sayılar ve `dosya:satır` çapaları üç deponun şu commit'lerinde ölçülmüştür:
> - `CryptoHighwayServer` → **`bc540cc`** — depo o tarihten sonra ilerledi (`7422024`, `91b0d74`).
> - `CryptoHighwayRN` → **`7314db0`** — ölçüm anında çalışma ağacında commit edilmemiş değişiklikler vardı (39 yol; ağırlıkla `src/components/LFA/*`, `MerchantContent/*`, `src/services/lfa|inventory/*`). O yollarda ölçüm çalışma ağacı üzerinden yapıldı.
> - `CryptoHighwayIOS` → **`5b48929e`** — çalışma ağacı temizdi.
>
> Sayıları doğrulamak için ilgili depoda `git show <commit>:<yol>` kullanın.

| Bileşen | Kök | API katmanı (kanıt kaynağı) |
|---|---|---|
| Backend (S) | `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer` | `src/app.ts` mount'ları + `src/features/**/[*.]route.ts` |
| iOS native | `/Users/ustareader/Documents/CryptoHighwayIOS` | `CryptoHighway/Service/BackendService/*.swift` (`Endpoint(path:)` çağrıları), `Service/RealTime/RealTimeService.swift` (WS) |
| Android RN | `/Users/ustareader/Documents/CryptoH1/CryptoHighwayRN` | `src/services/**/*.service.ts` (`apiClient.*`), ekran-içi servisler (`src/screens/**/services`), `src/providers/WebSocketProvider` |

Yöntem: (1) Server'daki her route `app.ts` mount prefix'i + route dosyasındaki `router.<method>(path)` birleşimiyle çıkarıldı. (2) iOS'ta tüm `Endpoint(path: "...")` literal'leri, RN'de tüm `apiClient.get/post/put/patch/delete(...)` ve `fetch(...)` path literal'leri tarandı. (3) Her satır iki taraflı dosya kanıtına dayanır. iOS taban URL: `https://api.cryptohighway.app` (`Service/Core/APIClient.swift:89`); RN taban URL: `@env API_URL` (`src/services/apiClient.ts:1`); RN WS: `wss://api.cryptohighway.app` (`src/providers/WebSocketProvider/WebSocketProvider.tsx:59`). Kimlik doğrulama her iki istemcide Firebase ID token, server `admin.auth().verifyIdToken` (`src/core/middlewares/auth.ts:58`).

Kısaltmalar: S=server route dosyası, iOS=BackendService altındaki Swift servisi, RN=src/services altındaki servis. ✓=çağırıyor, —=çağırmıyor. Tüm server yolları `src/features/` köküne görelidir.

---

## A) AYNI OLANLAR — sözleşmesi iki uçta da tutarlı endpoint'ler

### A.1 Auth / Kullanıcı / Envanter

| Method + Path | Server kanıtı | iOS | RN |
|---|---|---|---|
| POST /auth/verifications | auth/auth.route.ts:66 | ✓ AuthService.swift | ✓ services/auth |
| POST /auth/verifications/confirm | auth/auth.route.ts:118 | ✓ AuthService.swift | ✓ services/auth |
| POST /auth/reset-password | auth/auth.route.ts:159 | ✓ AuthService.swift | ✓ services/auth |
| POST /auth/check-username | auth/auth.route.ts:240 | ✓ AuthService.swift | ✓ services/auth |
| POST /auth/check-email | auth/auth.route.ts:198 | — | ✓ services/auth |
| POST /auth/check-user-existence | auth/auth.route.ts:274 | — | ✓ services/auth |
| POST /users | user/user.route.ts:116 | ✓ UserService.swift | ✓ services/profile |
| POST /users/guest | user/user.route.ts:162 | ✓ UserService.swift | — |
| POST /users/me/link | user/user.route.ts:188 | ✓ UserService.swift | — |
| GET+POST /users/me/identity-claim | user/user.route.ts:249-250 | ✓ IdentityClaimService.swift | — |
| GET /users/me/cosmetics (+showcase-slot, name-color POST) | user/user.route.ts:256-258 | ✓ CosmeticService.swift | — |
| GET /users/:id | user/user.route.ts:328 | ✓ UserService.swift | ✓ services/profile |
| PUT /users/:id | user/user.route.ts:329 | — | ✓ services/profile |
| DELETE /users/:id | user/user.route.ts:335 | — | ✓ services/profile |
| GET /users (liste, admin) | user/user.route.ts:417 | — | ✓ services/admin |
| GET /users/:id/memory-core | user/user.route.ts:357 | ✓ WalletService.swift | — |
| PATCH /memory-cores/strategy-mode | memoryCore/memoryCore.route.ts:132 | ✓ WalletService.swift | — |
| GET /users/:id/items | user/item/user.item.route.ts:41 | ✓ ItemsService.swift | ✓ services/inventory |
| GET /users/:id/items/game/:gameSlug | user.item.route.ts:68 | ✓ (crypto+lfa) | ✓ (lfa) services/lfa |
| GET /users/:id/items/equipped/:gameSlug | user.item.route.ts:95 | ✓ (crypto+lfa) | ✓ (lfa) |
| POST /users/:id/items/equip | user.item.route.ts:133 | ✓ ItemsService.swift | ✓ services/inventory |
| DELETE /users/:id/items/equip/:gameSlug/:slot | user.item.route.ts:161 | ✓ | ✓ |
| GET /users/:id/items/:itemId | user.item.route.ts:188 | ✓ ItemsService.swift | — |
| GET /users/:id/notifications (+ /:id/read, /read, /unread-count) | user/notification/user.notification.route.ts:38-116 | ✓ (4/4) | ✓ (4/4) services/notification |

### A.2 Kullanıcı Mağazası (P2P item satışı) ve Global Store

| Method + Path | Server kanıtı | iOS | RN |
|---|---|---|---|
| GET /users/:id/store/sales | user/store/user.store.route.ts:36 | — | ✓ services/store-item |
| GET /users/:id/store/purchases | user.store.route.ts:58 | — | ✓ |
| GET /users/:id/store/items | user.store.route.ts:80 | ✓ StoreItemsService.swift | ✓ |
| GET /users/:id/store/items/bids | user.store.route.ts:102 | ✓ | ✓ |
| POST /users/:id/store/items/bids/:bidId/accept·reject·pending | user.store.route.ts:129-183 | ✓ (accept, reject) | ✓ (şablonlu `${action}`) |
| GET /users/:id/store/bids | user.store.route.ts:205 | ✓ | ✓ |
| POST /users/:id/store/bids/:bidId/cancel | user.store.route.ts:232 | ✓ | ✓ |
| POST /store/items (listeleme/satışa koyma) | store/item/store.item.route.ts:72 | ✓ StoreItemsService.swift | ✓ services/store-item |
| GET /store/items | store.item.route.ts:109 | ✓ | ✓ |
| DELETE /store/items/:id | store.item.route.ts:107 | ✓ (method .DELETE) | ✓ |
| POST /store/items/:id/purchase | store.item.route.ts:131 | ✓ | ✓ |
| POST /store/items/:id/bid | store.item.route.ts:202 | ✓ | ✓ |
| POST /store/items/market-buy | store.item.route.ts:170 | ✓ | — |

### A.3 Oyun-içi Ekonomi Çekirdeği (leverage, marketplace, sinyal — iOS yolları)

| Method + Path | Server kanıtı | iOS | RN |
|---|---|---|---|
| POST+GET /processing-queue, POST /:id/close, PUT /:id | leverage/deployment/deployment.route.ts:87-140 | ✓ OrderService.swift:99-169 (4/4) | — (RN `/orders`a atıyor → B) |
| PUT /active-intel/:id | leverage/activeMission/activeMission.route.ts:64 | ✓ PositionsService.swift | — (RN `/positions`a atıyor → B) |
| POST /active-intel/:id/close | activeMission.route.ts:86 | ✓ | — |
| GET /active-intel | activeMission.route.ts:107 | ✓ | — |
| DELETE /active-intel/close-all | activeMission.route.ts:123 | ✓ (.DELETE) | — (RN DELETE `/positions/close-all` → B) |
| POST /active-intel/harvest-profits (+GET /preview) | activeMission.route.ts:139-165 | ✓ | — |
| POST /marketplace/deployments · GET · DELETE /:id | marketplace/deployment/market.deployment.route.ts:70-89 | ✓ MarketPlaceService.swift | — (RN `/marketplace/orders` → B) |
| POST /marketplace/market/buy · /sell · GET /quote | market.deployment.route.ts:118-189 | ✓ | ✓ services/marketplace |
| GET /marketplace/snapshot/:id | market.deployment.route.ts:225 | ✓ | ✓ |
| GET /marketplace/pairs | marketplace/pair/trade.pair.route.ts:75 | ✓ | ✓ |
| GET /marketplace/pairs/for-item/:itemId | **trade.pair.route.ts:148** (KESİN VAR — 03 raporunun "sunucuda yok" bulgusu sahteydi, düzeltildi) | — | ✓ `marketplace.service.ts:72` (geçerli çağrı) |
| GET /marketplace/trades/me | marketplace/trade/market.trade.route.ts:52 | ✓ TradeService.swift | ✓ |
| GET /intel/current · /cards · /progress · /positions · /can-execute | mission/mission.route.ts:57-148 | ✓ SignalService.swift | — (RN `/signals/*` → B) |
| POST /intel/execute · /apply · /:id/react · GET /:id/reactions | mission.route.ts:112-233 | ✓ | — |
| GET /intel/leaderboard/streak · /executions | mission.route.ts:166-184 | ✓ | — |
| GET+POST+DELETE /favorites, /favorites/:coin | leverage/favorite/favorite.route.ts:48-67 | ✓ FavoritesService.swift | ✓ services/favorite |
| GET /market/prices · /chart · /tickers · /coins/:symbol | market/market.route.ts:12-21 | ✓ MarketService.swift | — (RN doğrudan Binance → D) |
| GET /pnl/stats · /analysis (pcsRouter alias'ı) | app.ts:333-334 (`/pcs` + `/pnl`) + p1xelScore/p1xelScore.route.ts:25-41 | ✓ PnlStatsService.swift | ✓ services/pnl |

### A.4 Meta-oyun / LiveOps (ağırlıkla iOS tüketimi)

| Method + Path | Server kanıtı | iOS | RN |
|---|---|---|---|
| GET /quests/home · POST /quests/claim | quest/quest.route.ts:18,28 | ✓ QuestService.swift | — |
| GET /fight-arena/home · POST /run/start · POST /run/finish | fightarena/fightarena.route.ts:24-46 | ✓ FightArenaService.swift | — |
| GET /daily-return/home · POST /claim | daily-return/daily-return.route.ts:13-14 | ✓ DailyReturnService.swift | — |
| GET /season/home · POST /claim · POST /claim-all | season/season.route.ts:18-40 | ✓ SeasonService.swift | — |
| GET /events/calendar · GET /:code · GET /:code/leaderboard · POST /:code/enroll | events/events.route.ts:24-54 | ✓ EventsService.swift | — |
| GET /vip/status · POST /vip/cosmetics | vip/vip.route.ts:16-26 | ✓ VipService.swift | — |
| GET /orders/standings | orders/orders.route.ts:15 | ✓ OrdersService.swift:73 | — |
| GET /trial/reforge/status · POST /reforge/start | trial/trial.route.ts:18-28 | ✓ ReforgeTrialService.swift | — |
| GET /tme/home | tme/tme.route.ts:22 | ✓ TrueMindService.swift | — |
| GET /daily-challenge/today · /status · POST /claim | daily-challenge/daily-challenge.route.ts:39-57 | ✓ DailyChallengeService.swift | — |
| GET /store-offers/founder · /rail · POST /event | store-offer/store-offer.route.ts:19-43 | ✓ StoreOffersService.swift | — |
| GET /config/flags | configuration/feature-flag.route.ts:24 | ✓ RemoteConfigManager.swift | — (RN hiç çağırmıyor → D.3) |
| GET /experiments/assignments | experiment/experiment.route.ts:30 | ✓ ExperimentManager.swift | — |
| POST /analytics/events | analytics/analytics.route.ts:168 | ✓ AnalyticsManager/FunnelTelemetry/AuthTelemetry.swift | — |
| GET /lfa/badge | lfa/lfa.route.ts:23 | ✓ LFAService.swift | ✓ services/lfa/lfa.service.ts |
| GET /v3/badges · POST /v3/badges/:slot/passive | v3-badge/badge.route.ts:11,17 | ✓ LFAService.swift | — |
| POST /v3/tycoon/overload | v3-tycoon/tycoon.route.ts:6 | ✓ TycoonService.swift | — |
| POST /v3/exchange/list · POST /v3/exchange/buy/:orderId | v3-exchange/exchange.route.ts:6-7 (mount ŞARTLI: **app.ts:341** `!LFA_ONLY_LAUNCH`; ilk sürümdeki `325-327` atfı bayattı) | ✓ ExchangeService.swift | — (koşul riski → D.5) |
| GET /statistics/:userId/:title | statistics/statistics.route.ts:32 | ✓ StatisticsService.swift | — |
| GET /leaderboards/:title | leaderboard/leaderboard.route.ts:243 | ✓ LeaderBoardsService.swift | ✓ services/leaderboard |
| GET+POST /showcase | showcase/showcase.route.ts:48-49 | ✓ ShowcaseService.swift | ✓ screens (apiClient `/showcase`) |
| GET /avatars | avatar/avatar.route.ts:33 | ✓ AvatarService.swift | ✓ services/avatar |
| GET /app-info/:platform (public) | app/app.route.ts:45 | ✓ AppInfoService.swift (`/app-info/IOS`) | ✓ services/app (`/app-info/ANDROID`) |
| GET /app-disclaimer | app/disclaimer.route.ts:55 | ✓ DisclaimerService.swift | — |
| POST /purchases (IAP makbuz) | purchase/purchase.route.ts:58 | ✓ PurchaseService.swift | ✓ services/caravan (purhaseClient) |
| GET /purchases/packs/catalog | purchase.route.ts:57 | ✓ PackCatalogService.swift | — |
| GET /caravan/items/current · GET /caravan/topups | caravan/item/caravan.item.route.ts:86, topup/caravan.topup.route.ts:137 | ✓ CaravanService/CaravanTopupsService.swift | ✓ services/caravan (caravanClient baseURL `/caravan`) |
| GET /subscriptions/active · POST /subscriptions/purchase | subscription/subscription.route.ts:34,81 | ✓ SubscriptionStatusService.swift | ✓ services/subscription |
| POST /subscriptions/restore · GET /subscriptions · GET /subscriptions/plans | subscription.route.ts:110,50; plan/subscription.plan.route.ts:62 | — | ✓ services/subscription |
| POST /notifications/devices/register | notification/device/device.route.ts:40 | ✓ NotificationsDevicesService.swift (aktif, `AppDelegate.swift` zinciri) | ⚠ **KOD VAR, ÇAĞRILMIYOR** — `hook/usePushNotification.ts` yazılmış ama **çağıranı 0** (`grep -rn "usePushNotification" src index.js App.tsx` → yalnız kendi tanım dosyası) → istek fiilen hiç atılmaz. "Sözleşme uyumlu" ama "tüketici yok": bkz. D.6 |
| DELETE /notifications/devices/:id | device.route.ts:83 | ✓ | — |
| GET+POST /notifications/preferences | preference/preference.route.ts:47-54 | ✓ NotificationsPreferencesService.swift | ✓ services/notification |
| GET /notifications/deliveries | delivery/delivery.route.ts:21 | ✓ NotificationDeliveryService.swift | ✓ admin/notificationManagement |
| GET+POST+DELETE /notifications/consent/marketing | consent/marketing-consent.route.ts:17-19 | ✓ ConsentService.swift | — |
| POST /gifts | gift/gift.route.ts:40 | ✓ GiftService.swift | — |
| POST+GET /friends/requests · POST /:id/accept · POST /:id/reject · GET /friends | friend/friend.route.ts:52-112 | ✓ FriendsService.swift (5/5) | ✓ services/friend (5/5) |
| POST /chat/blocks · DELETE /chat/blocks/:id · POST /chat/reports | chat/chat.route.ts:29-62 | ✓ ChatModerationService.swift | — |
| POST /barters · GET /barters · PUT /:id/items · POST /:id/lock · DELETE /:id | barter/barter.route.ts:37-98 | ✓ BarterService.swift (5/5) | — |
| GET /refinement/preview/:userItemId · POST /refinement/refine | refinement/refinement.route.ts:70,105 | ✓ RefinementService.swift | ✓ services/refinement |
| GET /refinement/blueprints | refinement.route.ts:35 | — | ✓ services/refinement |
| GET /refinement/refinable-items · /sacrifice-candidates/:id · /scrolls · /refine-master-check/:id | refinement.route.ts:114-151 | ✓ RefinementService.swift | — |
| POST /logs/error (public) | ui-log/ui-log.route.ts:210 | — | ✓ services/log |
| GET /stats/user-count (public) | statistics/statistics.public.route.ts:41 | — | ✓ services/stats/stats.service.ts:16 (fetch) |
| POST /users/:id/store/items/bids/:bidId/pending | user/store/user.store.route.ts:183 | — | ✓ store-item (şablonlu `${action}`) |

### A.5 Admin yüzeyi (yalnız RN Admin ekranları tüketiyor)

| Method + Path | Server kanıtı | iOS | RN |
|---|---|---|---|
| /categories CRUD (POST, PUT /:id, DELETE /:id, GET /:id, GET /) | category/category.route.ts:77-144 | — | ✓ admin/catalogManagement |
| /games CRUD (POST, PUT /:id, DELETE /:id, GET /:id) — GET / her iki istemcide | game/game.route.ts:76-166 | ✓ GamesService.swift (GET /games) | ✓ services/game + admin |
| /items CRUD (POST, PUT /:id, DELETE /:id) — GET / + GET /:id okuma | item/item.route.ts:83-166 | ✓ ItemsService.swift (GET) | ✓ services/item + admin |
| /caravan/items CRUD + /caravan/topups CRUD | caravan/item/caravan.item.route.ts:67-152, topup:71-137 | — | ✓ admin/caravanManagement |
| /leaderboards/rewards/config (POST+GET) · /configs · PUT /config/:id · /distribute-manual · /distributions | leaderboard.route.ts:63-213 | — | ✓ admin/leaderboardManagement (6/6) |
| /notifications/campaigns (POST, GET /runs, GET /:id, GET /, PUT /:id, POST /:id/execute) | campaign/campaign.route.ts:60-173 | — | ✓ admin/notificationManagement (6/6) |
| /notifications/templates (POST, POST /:id/variants, GET /, GET /:id, GET /:id/variants) | template/template.route.ts:62-158 | — | ✓ admin/notificationManagement (5/5) |
| /rewards/campaigns (POST, PUT /:id, GET /:id, GET /) — GET /active iOS'ta | reward/campaign/reward.campaign.route.ts:60-139 | ✓ RewardService.swift (yalnız /active) | ✓ admin/rewardCampaignManagement |
| /store-products CRUD (POST, GET /, GET /:id, PUT /:id, DELETE /:id) | store-product/store-product.route.ts:59-124 | — | ✓ admin/catalogManagement |
| POST /subscriptions/plans | subscription/plan/subscription.plan.route.ts:55 | — | ✓ admin/subscriptionManagement |
| /subscriptions/users (GET, POST, PUT /:id, POST /:id/cancel) | user-subscription/user-subscription.route.ts:38-146 | — | ✓ admin/subscriptionManagement |
| ~~GET /roles~~ **SAHTE "ÇALIŞIYOR" — A'DAN ÇIKARILDI** | `role/role.route.ts:153` dosyada var, **ama `app.ts`'te MOUNT EDİLMEMİŞ**: `grep -rn "role.route\|roleRouter" src` → **0** | — | RN çağırıyor ama **404 alır** → bu bir eşleşme değil, kırık çağrı. Bkz. C.3 |
| POST /app-info · PUT /app-info/:platform | app/app.route.ts:90,137 | — | ✓ admin/appVersionManagement.service.ts:49,64 |
| GET /users (liste) · PUT /users/:id | user/user.route.ts:417,329 | — | ✓ screens/Admin/Users/UserListScreen.tsx:51, UserDetailScreen.tssx:98 |

### A.6 WebSocket (wss — `src/sockets/wssOnline.ts`)

| Sözleşme öğesi | Server kanıtı | iOS | RN |
|---|---|---|---|
| `subscribe` topic `presence` | wssOnline.ts:416 | ✓ RealTimeService.swift Topic.presence | ✓ WebSocketProvider/types.ts:1 |
| `subscribe` topic `pcs` (PNL+equity) | wssOnline.ts:417 | ✓ Topic.pcs ("backend expects pcs") | ✗ RN `'pnl'` gönderiyor → D.1 |
| `subscribe` topic `activeMissions` | wssOnline.ts:418 | ✓ Topic.activeMissions | ✗ RN `'positions'` gönderiyor → D.1 |
| `subscribe` topic `liveEvents` | wssOnline.ts:420 | ✓ Topic.liveEvents | — |
| mesaj tipi `lfa:action` | wssOnline.ts:10 (lfa.socket.handleLFAAction) | ✓ RealTimeService.swift:154 | ✓ types.ts:40 |
| dönüş: `lfa:state_update`, `lfa:action_rejected`, `pnlUpdate`, `equityUpdate`, `market:price_update` | wssOnline.ts yayınları | ✓ RealTimeService.swift:837 | ✓ (LFAStateUpdatePayload, types.ts) |

---

## B) BACKEND'DE EKSİK OLANLAR — istemcinin çağırdığı, server'da OLMAYAN endpoint'ler

Doğrulama yöntemi: her path server'da hem `src/app.ts` mount listesinde hem de `grep -rn "<path>" src/` ile arandı; eşleşen route tanımı YOK. iOS tarafında kırık çağrı bulunamadı — bu kategorinin tamamı RN kaynaklı. RN'in kırık path'lerinin çoğunun server'da farklı isimle birebir karşılığı var (→ sağ sütun).

### B.1 RN Sinyal katmanı — TAMAMI kırık (server `/intel/*` sunuyor, RN `/signals/*` çağırıyor)

Kanıt dosyası (tümü): `src/screens/TerminalScreen/Contents/SignalContent/services/signal.service.ts` (RN); server karşılığı: `src/features/mission/mission.route.ts` (`app.ts:320` → mount `/intel`). Server'da `/signals` mount'u yok (`grep "'/signals" src/` → yalnız seed deep-link metinleri ve AASA path listesi).

| RN çağrısı | RN kanıt satırı | Server'daki gerçek karşılık |
|---|---|---|
| POST /signals | signal.service.ts:26 | POST /intel (mission.route.ts:40) |
| GET /signals/current | :47 | GET /intel/current (:57) |
| PATCH /signals/current | :67 | PATCH /intel/current (:69) |
| POST /signals/apply | :88 | POST /intel/apply (:233) |
| POST /signals/execute | :106 | POST /intel/execute (:112) |
| GET /signals/can-execute | :125 | GET /intel/can-execute (:124) |
| GET /signals/progress | :140 | GET /intel/progress (:136) |
| GET /signals/:id/reactions | :155 | GET /intel/:id/reactions (:220) |
| POST /signals/:id/react | :170 | POST /intel/:id/react (:202) |
| GET /signals/leaderboard/:type | :189 | /intel/leaderboard/streak (:166) ve /intel/leaderboard/executions (:184) — şablon bile farklı |
| GET /signals/history | :230 | GET /intel/history (:86) |
| GET /signals/cards | :259 | GET /intel/cards (:98) |
| POST /signals/apply-orders | :290 | **`/intel` altında da yok** — hiçbir karşılığı olmayan tek sinyal ucu |

### B.2 RN Leverage/terminal katmanı — kırık (server `/processing-queue` + `/active-intel`, RN `/orders` + `/positions`)

Kanıt: `src/services/market/market.service.ts` (RN) ↔ `src/features/leverage/deployment/deployment.route.ts` (mount `/processing-queue`, app.ts:316) ve `leverage/activeMission/activeMission.route.ts` (mount `/active-intel`, app.ts:317). Server'daki `/orders` mount'u (app.ts:241) FARKLI bir özellik: Community Doctrine Orders, tek route'u GET /standings — RN'in POST/PUT çağrıları buraya düşüp 404 alır.

| RN çağrısı | RN kanıt satırı | Server'daki gerçek karşılık |
|---|---|---|
| POST /orders | market.service.ts:33 | POST /processing-queue (deployment.route.ts:87) |
| PUT /orders/:id | :46, :225 | PUT /processing-queue/:id (:140) |
| POST /orders/:id/close | :59 | POST /processing-queue/:id/close (:110) |
| GET /orders | :78 | GET /processing-queue (:88) |
| GET /positions | :104, :165; ayrıca signal.service.ts:208 | GET /active-intel (activeMission.route.ts:107) |
| PUT /positions/:id | :131, :206 | PUT /active-intel/:id (:64) |
| POST /positions/:id/close | :146 | POST /active-intel/:id/close (:86) |
| DELETE /positions/close-all | :187 | DELETE /active-intel/close-all (:123) |
| POST /positions/harvest-profits | :241 | POST /active-intel/harvest-profits (:139) |
| GET /positions/harvest-profits/preview | :265 | GET /active-intel/harvest-profits/preview (:165) |

### B.3 RN Marketplace emirleri — kırık (server `/marketplace/deployments`, RN `/marketplace/orders`)

Kanıt: `src/services/marketplace/marketplace.service.ts` ↔ `market.deployment.route.ts:70-89`. `grep "orders" market.deployment.route.ts` → sonuç yok.

| RN çağrısı | RN kanıt satırı | Server'daki gerçek karşılık |
|---|---|---|
| POST /marketplace/orders (limit emir) | marketplace.service.ts:116,137,169 | POST /marketplace/deployments |
| DELETE /marketplace/orders/:orderId | :208 | DELETE /marketplace/deployments/:id |

### B.4 RN tekil kırık uçlar

| RN çağrısı | RN kanıtı | Server durumu |
|---|---|---|
| PATCH /wallets/strategy-mode | screens/Profiles/WalletScreen/services/walletScreen.service.ts:9 | Yok — karşılık: PATCH /memory-cores/strategy-mode (memoryCore.route.ts:132; iOS doğru yolu kullanıyor) |
| GET /users/:id/wallet | services/profile/profile.service.ts:86 + screens/Admin/Users/UserDetailScreen.tsx:43 | Yok — karşılık: GET /users/:id/memory-core (user.route.ts:357) |
| GET /lfa/stats | services/lfa/lfa.service.ts:13 | Yok — lfa.route.ts yalnız /badge (:23) ve /debug (:39) sunuyor |
| POST /caravan/ad-reward | services/caravan/caravan.service.ts:106 (caravanClient baseURL `/caravan`) | Yok — server yalnız GET /caravan/ad-reward/status (caravan.route.ts:24) + public GET /caravan/ad-reward/callback (SSV, caravan.public.route.ts:10). Ödül sunucuya SSV callback'iyle Google'dan gelir; RN'in POST'u 404 |
| POST /click | services/click/click.service.ts:6 | Yok — `grep "'/click" src/` → 0 sonuç |
| WS `subscribe` topic `pnl` ve `positions` | providers/WebSocketProvider/types.ts:1 | wssOnline.ts:416-420 yalnız `presence\|pcs\|activeMissions\|notifications\|liveEvents` kabul eder; bilinmeyen topic sessizce atlanır. **DÜZELTME (çapraz denetim):** buradaki eski "RN PNL/pozisyon güncellemesi ALAMAZ" ifadesi bu raporun kendi D.1'iyle çelişiyordu ve YANLIŞTI — sunucu bağlantıda varsayılan set atadığı için (`:294`) RN akışı ALIR. Kırık olan **abonelik komutu**dur, akış değil → ayrıntı D.1 |

**B toplamı: 31 kırık HTTP çağrısı, 10 kırık path ailesi + 2 tanınmayan WS topic — tamamı RN.**

> **🔑 ORTAK TANIM + ARİTMETİK DÜZELTMESİ (ikinci tur).** Üç rapor üç farklı birim kullanıp üç farklı sayı veriyordu (03 "11 bayat aile" · 06 "8 path ailesi" · 09 "28 kırık çağrı"). Artık üç kademe ayrı: **kırık çağrı** = 404 dönen tekil *(metod, path)* imzası → **31** · **kırık path ailesi** = sunucuda o adla hiç karşılığı olmayan path kökü → **10** · **şema-alanı uyuşmazlığı** (Solana) = aile sayılmaz.
> Bu raporun "**28**"i **aritmetik hataydı**: kendi tablolarının satır toplamı B.1 13 + B.2 10 + B.3 2 + B.4 5 (HTTP) = **30**, artı `/roles` = **31**. Aile dökümü: `/signals` 13 · `/positions` 6 · `/orders` 4 · `/marketplace/orders` 2 · `/wallets/strategy-mode` 1 · `/users/:id/wallet` 1 · `/lfa/stats` 1 · `POST /caravan/ad-reward` 1 · `/click` 1 · `/roles` 1 = **10 aile / 31 çağrı**. Tam tablo: 03 §E.3. RN'in terminal (kaldıraç emri), pozisyon, sinyal, marketplace-limit-emir, cüzdan-modu, LFA-istatistik, reklam-ödülü ve tıklama-telemetri akışları mevcut server'a karşı ÇALIŞMAZ (404). **Düzeltmeler (çapraz denetim):** (a) `GET /roles` de kırıklar listesine EKLENDİ (route dosyası var, mount yok → 27+1=28; ilk sürümde yanlışlıkla A.5'te "çalışıyor" sayılmıştı); (b) `GET /marketplace/pairs/for-item/:itemId` kırık DEĞİL (`trade.pair.route.ts:148`) — 03 raporunun sahte bulgusu buraya sızmamıştı, doğru sınıflandırılmıştı; (c) WS tarafında **"canlı PNL/pozisyon beslemesi hiç açılmaz" ifadesi YANLIŞTI** — besleme sunucunun varsayılan abonelik seti sayesinde akar; kırık olan RN'in abonelik komutu ve yaşam döngüsüdür (D.1).

---

## C) BACKEND'DE FAZLA OLANLAR — server'ın sunduğu, HİÇBİR istemcinin kullanmadığı

Doğrulama: her satır iOS `Endpoint(path:)` külliyatında (**123 benzersiz uç**; 149 = tüm `path:` literali — tanımlar E.1'de) ve RN `apiClient`/`fetch` külliyatında (**56 benzersiz uç**) arandı; eşleşme yok. İki alt sınıf: **C.1** istemciye dönük olup tüketicisi olmayan oyun API'leri (ölü/atıl yüzey), **C.2** bilinçli istemcisiz yüzeyler (web, ops, webhook, OS).

### C.1 Tüketicisi olmayan oyun/istemci API'leri

| Method + Path | Server kanıtı | Not |
|---|---|---|
| POST /auth/login (e-posta+şifre) | auth/auth.route.ts:326 | Her iki istemci Firebase ID token ile geliyor (iOS RealTimeService `FirebaseAuth`; RN `getIdToken`); şifreli login'i kimse çağırmıyor |
| /clashes — POST /, GET /, GET /ladder, GET /:id, POST /:id/accept, /:id/turn, /:id/raise, /:id/retreat (8 route) | clash/clash.route.ts:43-141 (mount app.ts:301) | "Clash" düello sistemi iki istemcide de hiç yok (`grep clashes` iOS+RN → 0) |
| GET /chat/history | chat/chat.route.ts:86 | iOS yalnız blocks/reports kullanıyor; RN'de chat hiç yok |
| P2P: POST+GET+DELETE /offers, POST+GET /trades (5 route) | p2p/offer/offer.route.ts:60-84, p2p/trade/trade.route.ts:43-49 | Zaten `LFA_ONLY_LAUNCH` (varsayılan AÇIK, app.ts:101) altında mount DEĞİL; istemcilerde sıfır referans |
| /photon/* — key POST; minerift rooms (create/join/leave/cancel/submit-score/start-game/mine…); fightarena 9 route; mergefall 3+rooms (~25 route) | photon/photon.route.ts:10-34 + room/room.route.ts:64-269 | API-key kapılı (validateApiKey) Unity-dönemi yüzey; app.ts:252-253 yorumu "native iOS launch app /photon'u ÇAĞIRMIYOR" diyor — RN'de ve unityBridge.ts'te de sıfır çağrı; `LFA_ONLY_LAUNCH` altında mount değil (app.ts:268-270) |
| GET /v3/prompts/radar · POST /v3/prompts/execute | v3-prompt/prompt.route.ts:6-7 | app.ts:328-333 yorumuna göre stub/mock, gate'li (mount yalnız `!LFA_ONLY_LAUNCH`); istemci referansı yok |
| GET /v3/badges/:slot (tekil) | v3-badge/badge.route.ts:14 | iOS yalnız GET / ve POST /:slot/passive kullanıyor |
| PATCH /memory-cores/mode · PUT /memory-cores/distribution · POST /memory-cores/pool-transfer | memoryCore/memoryCore.route.ts:44,71,101 | iOS yalnız /strategy-mode; RN kırık `/wallets/strategy-mode` atıyor |
| /configurations — POST, PUT /:id, DELETE /:id, GET /:id, GET / (5 route) | configuration/configuration.route.ts:75-151 | Hiçbir istemcide `/configurations` referansı yok |
| /permissions — POST, PUT /:id, DELETE /:id, GET /:id, GET / (5 route) | permission/permission.route.ts:60-126 | **MOUNT EDİLMEMİŞ** (grep: 0) → "fazla" değil, **erişilemez**; C.3'e taşındı |
| /roles tüm yüzey — GET /, POST /, PUT /:id, DELETE /:id, GET /:id, POST /assign, POST /remove, POST+DELETE /:id/permissions (9 route) | role/role.route.ts:70-294 | **MOUNT EDİLMEMİŞ** (grep: 0) → "fazla" değil, **erişilemez**; C.3'e taşındı. RN'in `GET /roles` çağrısı 404 alır |
| POST /intel · PATCH /intel/current · GET /intel/history | mission/mission.route.ts:40,69,86 | Çalışan tüketici yok — RN bunları `/signals/*` yanlış yolundan hedefliyor (B.1), iOS admin sinyal yazmıyor ve history yerine /cards kullanıyor |
| GET /users/:id/subscriptions · GET /users/:id/subscriptions/active | user/user.route.ts:384,411 | İstemciler /subscriptions/active ve admin /subscriptions/users yüzeyini kullanıyor |
| GET /store/items/:id (tekil okuma) | store/item/store.item.route.ts:106 | İki istemci de tekil GET yapmıyor (listeden çalışıyor); :id yalnız DELETE/bid/purchase için kullanılıyor |
| GET /purchases (satın alım listesi) | purchase/purchase.route.ts:59 | iOS PurchaseService yalnız POST (3 çağrı, tümü .POST); RN yalnız POST |
| GET /notifications/devices (cihaz listesi) | notification/device/device.route.ts:61 | iOS register+DELETE /:id; RN yalnız register |
| DELETE /notifications/deliveries | notification/delivery/delivery.route.ts:41 | Kimse çağırmıyor |
| GET /caravan/ad-reward/status | caravan/caravan.route.ts:24 | iOS ödülü AdMob SSV üzerinden alıyor (Service/Ads/RewardedPlacement.swift SSV custom_data aynası); RN kırık POST atıyor (B.4) |
| GET /categories/:id/items | category/category.route.ts:166 | RN admin yalnız temel CRUD |
| GET /marketplace/trades (global akış) · GET /marketplace/trades/ohlc/:id | marketplace/trade/market.trade.route.ts:32,93 | İki istemci de yalnız /trades/me; OHLC grafiğini RN Binance'ten, iOS /market/chart'tan alıyor |
| GET /marketplace/pairs/:id · POST /marketplace/pairs · GET /marketplace/pairs/items/tradeable | marketplace/pair/trade.pair.route.ts:98,101,123 | Kimse çağırmıyor |
| GET /lfa/debug | lfa/lfa.route.ts:39 | Debug ucu, istemcisiz |
| POST /pcs/snapshot (+ /pcs/* alias'ının doğrudan kullanımı) | p1xelScore/p1xelScore.route.ts:57; app.ts:318 | İki istemci de /pnl alias'ından yalnız stats+analysis okuyor; snapshot yazma ucunu kimse çağırmıyor |
| GET /config/flags/admin · PUT /config/flags/admin | configuration/feature-flag.route.ts:35,43 | RN admin dahil kimse çağırmıyor |
| PUT /experiments/admin · POST /experiments/admin/:key/status | experiment/experiment.route.ts:40,48 | Deney yönetim UI'ı hiçbir istemcide yok |
| GET /logs/error (özel, listeleme) | ui-log/ui-log.private.route.ts:33 | Yazma ucu (POST /logs/error) RN'de var; okuma ucunu kimse kullanmıyor |
| GET /pre-registrations (auth'lu liste) | pre-registration/pre-registration.route.ts:99 | Ön kayıt listesini istemciler çekmiyor |
| WS topic `notifications` | sockets/wssOnline.ts:419 | iOS Topic enum'unda yok (RealTimeService.swift:16-21), RN topic tipinde yok (types.ts:1) |

### C.2 Bilinçli istemcisiz yüzeyler (web / ops / webhook / OS) — "fazla" değil, farklı tüketici

| Yüzey | Server kanıtı | Gerçek tüketici |
|---|---|---|
| Web sitesi: GET /, /how, /honest, /founders, /robots.txt, /sitemap.xml, /privacy, /terms, landing | app/site.route.ts, landing.route.ts, legal.route.ts | Tarayıcı |
| GET /.well-known/apple-app-site-association (+kök alias) | app/well-known.route.ts:163-165 | iOS işletim sistemi (Universal Links; AASA path listesi well-known.route.ts:92 `/signals` gibi app yollarını içerir) |
| POST /pre-registrations/request · GET /verify | pre-registration.route.ts:45,70 | Web funnel + e-posta linki |
| POST /subscriptions/apple · /google (webhook) | subscription/subscription.webhook.route.ts:17-18 | Apple/Google sunucuları |
| POST /v3/apple/webhook | v3-apple/apple.route.ts:6 | Apple App Store Server Notifications v2 |
| POST /refund/webhook/google + /refund/process, /list, /:id | refund/refund.route.ts:39-115 | Google RTDN + operasyon |
| GET /caravan/ad-reward/callback | caravan.public.route.ts:10 | AdMob SSV (Google sunucusu) |
| POST /admin/daily-market-offer · GET /admin/kpi | daily-challenge.admin.route.ts:17, analytics/kpi.admin.route.ts:24 | X-Admin-Secret'lı operasyon araçları |
| GET /health | health/health.routes.ts:53 | İzleme/deploy |

### C.3 MOUNT EDİLMEMİŞ route'lar — "fazla" değil, **ERİŞİLEMEZ** (çapraz denetimde eklendi)

Bu yeni alt sınıf, C.1'den ayrıldı. C.1'deki kalemler mount EDİLMİŞ ama tüketicisiz; buradakiler ise **HTTP'den hiç ulaşılamaz**: route dosyası yazılmış, derleniyor, `app.ts`'te `app.use` satırı YOK. Doğrulama: `grep -rn "role.route\|roleRouter\|permission.route\|permissionRouter" src` → **0 sonuç**.

| Yüzey | Route sayısı | Server kanıtı | Sonuç |
|---|---|---|---|
| `/roles` — GET /, POST /, PUT /:id, DELETE /:id, GET /:id, POST /assign, POST /remove, POST+DELETE /:id/permissions | **9** | `role/role.route.ts:70-294` (GET / :153) | **RN admin `GET /roles` çağırıyor → 404.** İlk sürümde A.5'te ✓ eşleşme sayılmıştı — **yanlıştı**, düzeltildi |
| `/permissions` — POST /, PUT /:id, DELETE /:id, GET /:id, GET / | **5** | `permission/permission.route.ts:60-126` | İstemci referansı yok; yine de erişilemez |

**Ağırlığı:** Sunucu 98 yerde `requirePermission` uyguluyor (route dosyaları grep'i) ama **rol/izin yönetim yüzeyi HTTP'den kapalı** → izinler yalnız seed/migration ile değiştirilebilir; tek admin istemcisi (RN) rol atama UI'ı yapamaz. Bu, "fazla endpoint" değil **operasyonel boşluk**tur.

**C toplamı: C.1'de ~61 mount'lu ama tüketicisiz route (en büyük bloklar: photon ~25, clashes 8, P2P 5, configurations 5), C.2'de ~20 bilinçli istemcisiz yüzey, C.3'te 14 MOUNT EDİLMEMİŞ route (roles 9 + permissions 5).**
*(İlk sürümdeki "~75" sayısı roles 8 + permissions 5'i içeriyordu; bunlar C.3'e taşındı ve roles 8 → 9 olarak düzeltildi.)*

---

## D) SÖZLEŞME UYUŞMAZLIKLARI — iki uçta da var ama farklı

Kesişen desen: **RN, sunucunun YENİDEN ADLANDIRMA ÖNCESİ lehçesini konuşuyor** (signals/orders/positions/wallets/usd/SIGNAL_FOLLOW), server + iOS ise yeniden adlandırma sonrası lehçeyi (intel/processing-queue/active-intel/memory-cores/p1x/MISSION_FOLLOW). B'deki 31 kırık çağrının kökü de bu.

### D.1 WebSocket abonelik sözlüğü

| Öğe | Server | iOS | RN |
|---|---|---|---|
| PNL/equity topic | `pcs` (wssOnline.ts:417) | `pcs` — "backend expects pcs" (RealTimeService.swift:19) | `pnl` (types.ts:1) → sunucu tanımıyor, sessizce atlanıyor |
| Pozisyon topic | `activeMissions` (wssOnline.ts:418) | `activeMissions` (RealTimeService.swift:20) | `positions` (types.ts:1) → atlanıyor |
| Sonuç | Bağlantıda varsayılan set `['pcs','activeMissions','presence']` veriliyor (wssOnline.ts:294) — RN ancak bu varsayılan sayesinde veri alabilir; kendi subscribe/unsubscribe döngüsü sunucuyla anlaşamaz | tutarlı | tutarsız |
| **Fanout guard'ları (çapraz denetimde güçlendirilen kanıt)** | `positionsReady` (`:451`), `positionsDirty` (`:629`), `pnlUpdate` (`:694-708`), `equityUpdate` (`:732-735`) **hepsi bellek-içi `ws.subscriptions` setine bakar, Redis'e DEĞİL** → varsayılan set bunların dördünü de açar. RN'in dar kayıpları: (1) Redis kaydı `ws:subs:pcs` yalnız literal `'pcs'`de yazılır (`:426-427`) → sunucu-tarafı PCS izleyici sayımı Android'i saymaz; (2) `watchPositions` daraltması kurulmaz (`:437`) → boş kalır, `:699-701` guard'ı `size>0` istediği için **filtre uygulanmaz**, RN tüm pozisyon tick'lerini alır (gereksiz fanout yükü); (3) `unsubscribe` gönderirse (`:484-494`) topic'i geri açamaz → akış kalıcı kapanır | `pcs`+`activeMissions` açıkça gönderildiği için üç mekanizma da çalışır | üçü de kayıp |

> **NOT (çapraz denetim):** Bu bölüm ilk sürümde ZATEN DOĞRUYDU ve olduğu gibi korundu. 03 raporunun öz.5/D.3'ü ve 06 raporunun D4'ü ise "akış hiç gelmez" diyordu — **ikisi de bu bölüme göre düzeltildi.** Bu, üç rapor arasındaki en kritik çelişkiydi ve yanlış öncelik yaratıyordu (WS göçü aslında 1. öncelik değil).

### D.2 Veri modelleri — prisma şeması ↔ istemci modelleri

| Alan/kavram | Prisma (schema.prisma) | iOS | RN | Uyuşmazlık |
|---|---|---|---|---|
| Cüzdan varlığı | `MemoryCore` — `p1xBalance`, `p1xReserved` Decimal(36,0) (satır 198-200) | WalletService.swift:16 "raw Wallet … (no poolBalances/usdBalance)" — şemaya uygun | `IWallet` `usdBalance`, `usdReserved`, `walletId` bekliyor (profile.types.ts:63-64) | RN'in beklediği alan adları şemada YOK (p1x↔usd, memoryCore↔wallet) |
| Solana bağlama | Şemada `solana` geçmiyor (`grep -i solana schema.prisma` → 0) | yok | `solanaPublicKey`, `solanaLinkStatus: 'NONE'\|'LINKED'\|'REVOKED'` (profile.types.ts:66-67,35) | İstemcinin beklediği ama şemada hiç olmayan alanlar |
| StrategyMode enum | `BARBELL \| MISSION_FOLLOW` (schema.prisma:2112-2115) | `"MISSION_FOLLOW"` gönderiyor (Components/Signal/BarbellToggleCard.swift:113 → PATCH /memory-cores/strategy-mode) | `'BARBELL' \| 'SIGNAL_FOLLOW'` (profile.types.ts:54) + PATCH `/wallets/strategy-mode` | RN'in `SIGNAL_FOLLOW` değeri şemada yok; endpoint'i de yok (B.4) |
| Havuz enum'u | `MemoryCorePool: MAIN/ACTIVITY/TERMINAL/MARKET` (schema.prisma:2105-2110) | — | `WalletPool` aynı 4 değer (profile.types.ts:32) | Tutarlı (isim hariç) |
| Tier eşikleri | `PARAGON_MAX=1010`, `ANCIENT_MAX=11010`, sınırlar 10/1010/11010 (refinement/refinement.service.ts:14-15) | `standardMax=10, paragonMax=1010, ancientMax=11010` (Model/ItemTier.swift:11-13) | statik LFA item tanımları var ama tier eşiği tanımı ayrı tutulmuyor | iOS birebir ayna; RN'de karşılık yok |
| Kullanıcı modeli | `User` (schema.prisma:68-184): `email String?`, `isGuest`, `showcaseSlotBonus`, `nameColor`, `renameCount`… | AppUser.swift: id/username/email?/identities/provider/platform/status/isVerified… (uyumlu alt küme) | `IUser`: `email: string` ZORUNLU (profile.types.ts:18) | Şemada e-posta misafir için nullable (satır 76); RN tipi null'u modellemiyor — misafir kavramı RN'de yok |
| Sinyal modeli | `Mission`, `MissionCycle`, `UserMissionSession`… (schema.prisma:1019-1216) | SignalData/SignalCard/SignalProgress.swift (`/intel` cevabına göre) | `ICurrentSignal` vb. `/signals` cevabına göre (signal.service.ts) | RN modeli eski API'nin gövdesine yazılmış; doğrulanamaz çünkü endpoint yok |

### D.3 Oyun kuralları — ekonomi/ilerleme nerede işliyor?

| Kural alanı | Otorite | Kanıt | İstemciler arası fark |
|---|---|---|---|
| LFA skor/combo/drop | SERVER (WS üzerinden state) | lfa.socket: APS>35 anti-cheat, ±30sn timestamp reddi (wssOnline.ts:172-178 yorumu); durum `lfa:state_update` ile iner | İkisi de tutarlı: iOS RealTimeService.swift:154, RN useLFAWebSocket.ts — istemci yalnız aksiyon yollar |
| Kaldıraç/likidasyon/hasat | SERVER | leverage/activeMission + deployment servisleri; istemciler yalnız uç çağırıyor | iOS çalışır yolda; RN'in tüm uçları kırık (B.2) → RN'de bu ekonomi fiilen YOK |
| Feature görünürlüğü | SERVER | Her özellik `*_ENABLED` DB flag'i (feature-flag.service.ts:32-57) + uçlar `available:false` dönüyor (ör. QuestService.swift:6-9 yorumu) | iOS: GET /config/flags (RemoteConfigManager.swift:50) + available alanları. RN: /config/flags'ı HİÇ çağırmıyor → server'ın kill-switch'leri RN'e işlemez |
| Rewarded-ads ödülü | SERVER (Google SSV imza doğrulaması) | caravan.public.route.ts:10 GET /caravan/ad-reward/callback; iOS SSV custom_data aynası (Service/Ads/RewardedPlacement.swift:4) | iOS: ödül SSV ile Google'dan sunucuya. RN: ödülü kendisi POST /caravan/ad-reward ile talep ediyor (B.4) — sunucu iki istemciye tek kuralla davranamaz; RN yolu zaten 404 |
| Piyasa fiyatı | SERVER proxy (Binance) | market/binance.service.ts; uçlar /market/* | iOS sunucu proxy'sinden okur (MarketService.swift). RN Binance'e DOĞRUDAN gider (services/binance/binance.service.ts:5 `https://api.binance.com`) — gösterilen fiyat ile sunucunun işlem yürüttüğü besleme ayrışabilir; sunucu taraflı sembol filtresi/önbellek/oran sınırı baypas edilir |
| Mini-oyun ödülü (minerift) | İSTEMCİ-GÜVENLİ skorlamada kalıntı (gate'li) | app.ts:255-267 denetim notu (2026-08-27): "usdMultiplier üst-sınırsız" iddiası KAPANMIŞ — çarpan istemci gövdesinden çıkarıldı (room.schema.ts:115-119); ApiKey rate-limit bugün kapatıldı (photon.ratelimit.ts:5,81); KALAN açık: `submit-score`/`mine` istemcinin bildirdiği skoru alıyor (app.ts:280-282) | Hiçbir istemci çağırmıyor; `LFA_ONLY_LAUNCH` varsayılanı mount'u kapalı tutuyor (app.ts:101, 268-270) |
| Misafir/kimlik ilerlemesi | SERVER | users/guest + me/link + me/identity-claim; `isGuest` tek okuma noktası (schema.prisma:104) | Yalnız iOS'ta akış var; RN'de misafir kavramı yok → aynı hesap iki platformda farklı yaşam döngüsü yaşar |
| IAP doğrulama | SERVER | purchase.route POST /purchases + Apple/Google webhook'ları | İki istemci de makbuzu sunucuya veriyor (iOS PurchaseService .POST ×3; RN caravan.service purhaseClient) — tutarlı |

### D.4 Taşıma katmanı sözleşmesi — zarf, hata biçimi, yerelleştirme, zaman aşımı

| Öğe | Server | iOS | RN | Durum |
|---|---|---|---|---|
| Başarı zarfı | `res.json({ data, limit?, cursor?, count?, meta? })` (ör. user.controller.ts:147,162,177) | Her cevap `let data` alanlı Decodable struct (AuthService.swift:61-62; UserService.swift:15-16) | `'data' in payload` ise aç (apiClient.ts:171), `limit/cursor/count/meta` taşınır | Tutarlı |
| Zarfsız istisna | PUT /users/:id güncellemesi ÇIPLAK gövde + **201 Created** döner (user.controller.ts:246 `res.status(201).json(user)`) | Bu ucu çağırmıyor (bkz. A.1) | Fallback: "Backend data sarmalamadıysa payload'ı direkt data yap" (apiClient.ts:197-198) → çalışır | Update'e 201 dönmesi + zarf kırılması yalnız RN fallback'i sayesinde görünmez |
| Hata zarfı | `{ status:'error', message, code }` (core/middlewares/error.ts:90-94); 401/403→INVALID_CREDENTIAL, 404→ENTITY_NOT_FOUND eşlemesi (error.ts:97-103) | `code`'u `backendCode` olarak okur, `details.errors[].message` alternatifini de parse eder (Service/Core/APIClient.swift:14-45, 82-83) | `!res.ok` → payload'ı `ApiError{message,code,status}` içine yayar (apiClient.ts:133-145); `code==='UNKNOWN_ERROR'` özel loglanır | Tutarlı |
| 204 / boş gövde | `res.status(204).send()` (ör. user.controller.ts:257) | 204 veya boş data → EmptyResponse yolu (APIClient.swift:240) | `res.status === 204` → `data: undefined` (apiClient.ts:128-130) | Tutarlı |
| Yerelleştirme | Her istekte `Accept-Language` → `req.locale: 'tr'\|'en'`, başlık yoksa **'en'** (middleware/resolveLocale.ts:29-36; mount app.ts:132); tüketiciler: item.controller, user.item.controller, store.item.controller, disclaimer.controller (grep `req.locale`) | Her isteğe `Accept-Language` koyuyor (APIClient.swift:168) | **Hiç göndermiyor** (`grep -rn "Accept-Language" src/` → 0) | UYUŞMAZ: Türkçe RN kullanıcısı item/mağaza/disclaimer içeriğini daima İngilizce alır |
| Zaman aşımı + retry | — | 15 sn timeout (APIClient.swift:90); yalnız transient (network timeout / **5xx**) tekrar denenir (APIClient.swift:178-182 Plan §40 yorumu, 259-269) | 30 sn timeout (apiClient.ts:74); yalnız abort/`network request failed` → 350 ms sonra 1 tekrar (apiClient.ts:219-236); **5xx'te retry YOK** | Farklı dayanıklılık profili: aynı backend hıçkırığında iOS toparlar, RN kullanıcıya hata gösterir |
| Kimlik | `admin.auth().verifyIdToken` Bearer (core/middlewares/auth.ts:58) | Firebase ID token Bearer | Firebase `getIdToken` Bearer (apiClient.ts:3, 103-109) | Tutarlı |

### D.5 Koşullu mount riski — `LFA_ONLY_LAUNCH` kapısı altındaki yüzeye istemci bağımlılığı

Kapı varsayılanı AÇIK: `process.env.LFA_ONLY_LAUNCH !== 'false'` (app.ts:101) — env hiç set edilmemişse trading yüzeyleri mount EDİLMEZ (app.ts:104 boot logu).

| Kapılı mount | Server kanıtı | İstemci bağımlılığı | Risk |
|---|---|---|---|
| `/v3/exchange` | **app.ts:341** (kapı `app.ts:101`) | **iOS ÇAĞIRIYOR**: POST /v3/exchange/list (ExchangeService.swift:46), POST /v3/exchange/buy/:orderId (ExchangeService.swift:60) | 🔴 TEK GERÇEK ÇAKIŞMA: iOS tarafında `EXCHANGE_ENABLED` benzeri istemci bayrağı YOK (`grep -rn "EXCHANGE_ENABLED\|exchangeEnabled"` iOS → 0) → varsayılan üretim ortamında bu iki çağrı 404 |
| `/offers` + `/trades` (P2P) | app.ts:248-249 | Hiçbir istemcide referans yok (C.1) | Risksiz |
| `/photon` | app.ts:284 | Hiçbir istemcide referans yok (C.1) | Risksiz; re-enable ön koşulu sunucu-otoriter skorlama (app.ts:280-282) |
| `/v3/prompts` | app.ts:347 | Hiçbir istemcide referans yok (C.1) | Risksiz (stub/mock, app.ts:328-330) |

Emsal: `/processing-queue` eskiden aynı kapının arkasındaydı ve iOS Pro tab "404 Cannot POST /processing-queue" yedi; bu yüzden kalıcı mount'a alındı (app.ts:294-301 yorumu). `/v3/exchange`, aynı hatanın henüz düzeltilmemiş tekrarı — çözüm ya kalıcı mount + `EXCHANGE_ENABLED` DB bayrağı, ya iOS'ta istemci bayrağı.

### D.6 IAP ÜRÜN KİMLİĞİ (SKU) MATRİSİ — ~~backend'in en riskli sözleşmesi~~ **İKİNCİ TURDA BÜYÜK ÖLÇÜDE GERİ ÇEKİLDİ**

Bu eksen üç raporda da yoktu. Backend perspektifinden kritik, çünkü **ürün kimliği tek otoritesi burasıdır** ve şema `@unique` ile lehçe çoğalmasını doğrudan katalog bölünmesine çevirir: `StoreProduct.googleProductId @unique` + `appleProductId @unique` (`schema.prisma:432-433`); `PackDefinition.appleProductId @unique` + `googleProductId @unique` (`:2820-2821`).

| Taraf | Kimlik kaynağı | Kanıt |
|---|---|---|
| iOS | **Derleme-zamanı gömülü**: `com.cryptohighway.sub.{basic,premium,pro,ultimate}`, `com.cryptohighway.pack.{founder,starter,hpremium}` | Swift kaynak grep'i |
| RN | **Gömülü SKU YOK** — sunucudan `googleProductId` okur | `hook/iap/useIAPController.ts:43`; `grep "com.cryptohighway" src` → 0 |
| Server | Tek otorite; katalogda **iki lehçe yan yana** | aşağıdaki grep |

**Sunucu kimlik evreni** (`grep -rhoE "'com\.cryptohighway\.[a-zA-Z0-9._]+'" prisma scripts src \| sort -u`, 2026-08-27):
> 🔴 **KÖK NEDEN DÜZELTMESİ (ikinci tur).** Bu bölümün ilk sürümündeki kimlik evrenini üreten grep şuydu:
> `grep -rhoE "'com\.cryptohighway\..." prisma scripts src`
> Son argüman `src` olduğu için komut **`src/logs/` dizinini de tarıyordu** ve `src/logs/application-2026-08-14.log` içindeki **negatif test koşusu çıktısı** kimlik evrenine karıştı. Komut `prisma scripts src/seed` ile **daraltılıp yeniden ölçüldü**; aşağıdaki liste düzeltilmiş sonuçtur. Bu tek hata, aşağıdaki 5 kaymanın **3'ünü** üretmişti.

`sub.basic` · `sub.premium` · `sub.pro` · `sub.ultimate` · `pack.founder` · `pack.starter` · `pack.starter.google` · `pack.starter099` · `pack.hpremium.s1/s2/s3` · `gold_tier_1` · **`gold_tier2`** · **`gold_tier3`** · `starter_pack` *(yalnız `deactivate-dead-starter-sku.ts:40`'ta `DEAD_APPLE_ID` — **Apple** kimliği)* — artı seed'deki 4 Android placeholder: `hpremium_s1/s2/s3_android_placeholder` · `season1_premium_pass_android_placeholder`.
> **Evrende OLMAYANLAR (ilk sürümde yanlışlıkla listelenmişti):** `sub_premium`/`sub_pro`/`sub_ultimate` (yalnız `fix-storeproduct-alignment.ts:29-31`'de **silinecek `OLD` sabitleri**, `:189-190` DELETE dalı) · `test.*` 7 kimlik · `yok.boyle.bir.urun`/`yok.boyle.paket` (yalnız `tests/purchase/*.test.ts` + `src/logs/`).

| # | Kayma | Kanıt | Etki |
|---|---|---|---|
| ~~1~~ | ~~**Nokta ↔ alt çizgi lehçesi**: `sub.pro` **ve** `sub_pro`~~ **GERİ ÇEKİLDİ** | Alt çizgili biçimler **hiçbir seed'de yok**; tek geçtikleri yer `src/scripts/fix-storeproduct-alignment.ts:29-31`, orada `OLD` sabitleri olarak **silinmek üzere** duruyorlar (`:189-190` DELETE dalı). `storeproduct.seed.json:28-53` yalnız nokta lehçesini taşır | **YANLIŞ.** "Prod-DB'de iki lehçe yan yana yaşıyor" varsayımı **depo kanıtı değildir**; depoda görünen tam tersi — lehçe temizliği için yazılmış bir migrasyon script'i. "Ölü abonelik planları" hükmü kaldırıldı |
| ~~2~~ | ~~**`pack.starter` ↔ `starter_pack`**~~ **YANLIŞ SINIFLANDIRMA — DÜZELTİLDİ** | `starter_pack` (`scripts/seed-offer-templates.ts:19`) bir **OfferTemplate `code`'u**, SKU değil. `com.cryptohighway.starter_pack` ise `deactivate-dead-starter-sku.ts:40`'ta `DEAD_APPLE_ID` — yani **Apple** kimliği, Google değil | İki ayrı şey tek kayma sanılmıştı. Ölü Apple SKU'su için temizlik script'i zaten var |
| ~~3~~ | ~~**`pack.starter` ↔ `pack.starter099`**~~ **KAPANMIŞ** | `packdefinition.seed.json`: `starter_499` (`:21`) `appleProductId: com.cryptohighway.pack.starter` (`:22`) ve **tek `active:true` paket** (`:45`); `starter_099` `active:false` (`:17`) | `seed-starter-pack-499.ts` işini görmüş — iOS'un gömülü SKU'su ile canlı seed **artık aynı ürünü** işaret ediyor |
| **1** | 🔴 **`StoreProduct` ↔ `PackDefinition` aynı ürün için FARKLI `googleProductId`** *(gerçek kusur — madde 4'ün yerine geçti)* | `storeproduct.seed.json:60` = `com.cryptohighway.pack.starter` ↔ `packdefinition.seed.json:23` = `com.cryptohighway.pack.starter.google` | Şema tablolar-arası tutarlılığı **zorlamıyor**: her tablo kendi içinde `@unique` (`schema.prisma:432-433`, `:2820-2821`), aralarında kısıt yok. Üstelik `starter_499` **tek canlı pakettir** → uyuşmazlık **gerçekten satılan ürünü** etkiliyor |
| **2** | 🔴 **Aynı sınıf kusur `s1`'de — YENİ** | `storeproduct.seed.json:76` = `season1_premium_pass_android_placeholder` ↔ `packdefinition.seed.json:74` = `hpremium_s1_android_placeholder` | Aynı ürün, iki tabloda **iki farklı kimlik** ve iki farklı placeholder adlandırma şeması. (s2/s3'te tablolar hemfikir — kayma yalnız s1'de) |
| **3** | ✅ **hpremium Android kimlikleri placeholder — DOĞRULANDI, çerçeve düzeltildi** | `packdefinition.seed.json:74,86,98` + `storeproduct.seed.json:76,84,92` | **KRİTİK ATLAMA (ilk sürümde kaçtı):** üç hpremium paketinin **hepsi `"active": false`** (`packdefinition.seed.json:80,92,104`) → Highway Pass premium **bugün iOS'ta da satılmıyor**. "Android'de satın alınamaz → doğrudan gelir kaybı" çerçevesi **yanlış öncelik üretiyordu**. Doğru hüküm: *ürün henüz yayında değil; yayına alınırsa Android kimliği placeholder olduğu için listelenmez* — yani **yayın öncesi kapatılacak borç**, bugünkü kayıp değil |
| ~~5~~ | ~~**Test + tuzak kimlikleri üretim kataloğunda**~~ **TAMAMEN YANLIŞ — KALDIRILDI** | `grep -rn "yok\.boyle\|test\.sub\|test\.pack\|test\.item\|test\.topup" src/seed prisma scripts` → **0** | Bu kimlikler **yalnız** `tests/purchase/pack-purchase.test.ts` / `subscription-purchase.test.ts` ve `src/logs/application-2026-08-14.log` (negatif test koşusu çıktısı) içinde. Üretim kataloğunda hiç yok. **"`@unique` slot işgali + admin ekranında karışma" hükmü tamamen mesnetsizdi** |
| **4** | **`gold_tier_1` ↔ `gold_tier2`/`gold_tier3`** *(kayma değil, tutarsızlık)* | seed grep'i | Alt çizgi konumu tutarsız; üçü de tek tabloda ve çakışma üretmiyor. Kozmetik |
| 6 | Adlandırma tutarsızlığı | `gold_tier_1` ↔ `gold_tier2`/`gold_tier3` (biri alt çizgili, ikisi değil) | ASC otomasyon script'lerinde elle haritalama zorunluluğu (`asc-upload-iap-screenshots.ts:50-53`) |

**Backend eylem sırası — İKİNCİ TURDA YENİDEN YAZILDI:** (a) 🔴 **`StoreProduct` ile `PackDefinition`'ı tek kaynaktan üret** ya da iki tablonun `appleProductId`/`googleProductId` alanlarını karşılaştıran bir tutarlılık testi ekle — bugünkü tek canlı paketi (`starter_499`) ve s1 pass'ini etkileyen gerçek kusur budur; (b) hpremium placeholder'larını **yayına almadan önce** gerçek Play ürünleriyle değiştir (paketler `active:false` olduğu için acil değil); (c) `fix-storeproduct-alignment.ts`'i prod'da çalıştırıp alt-çizgi lehçesi temizliğini kapat (depoda script hazır, DB durumu bu rapordan görünmüyor).
**Geri çekilen eylemler:** ~~`test.*`/`yok.boyle.*` kimliklerini üretim kataloğundan ayır~~ (katalogda yoklar) · ~~`starter_pack`/`starter099` ölü satırlarını kapat~~ (`starter099` zaten `active:false`; `starter_pack` bir OfferTemplate code'u).

**Düzeltilmiş risk hükmü:** İlk sürümün "backend'in en riskli sözleşmesi + doğrudan gelir kaybı" hükmü **abartılıydı ve tek bir grep hatasından besleniyordu**. Ayakta kalan gerçek risk daha dar ama gerçek: **şema, aynı ürünü tanımlayan iki tablo arasında kimlik tutarlılığını zorlamıyor.**

### D.7 GÜN SINIRI / SAAT DİLİMİ SEMANTİĞİ — çapraz denetimde eklendi

| Öğe | Server | iOS | RN |
|---|---|---|---|
| Gün anahtarı | **YALNIZ UTC**, istemciden tarih/tz ALINMAZ: `daily-return.service.ts:7-12` ("Gün sınırı YALNIZ server UTC 00:00 — hiçbir fonksiyon istemciden tarih/tz almaz; tz-shopping imkânsız"), `:65` `toUtcMidnight(now)`; DB unique `[userId, dayKeyUtc]` çifte-claim'i keser; `daily-challenge.controller.ts:13` "current UTC day" | Ekranlar sunucu gününü doğru okur | Tüketen yüzey 0 |
| Yerel hatırlatıcı | — | **`Calendar.current` (YEREL)**: `Service/DailyReturnReminderScheduler.swift:32` | Yerel bildirim zamanlayıcı yok |
| **Uyumsuzluk** | Sunucu tarafı **doğru ve savunmacı** (tz-shopping'e kapalı) | TR (UTC+3) kullanıcısında sunucu günü **03:00'te** döner, hatırlatıcı yerel gece yarısına kurulur → "dün claim ettim ama seri kırıldı" penceresi; streak/daily/quest/season'ın TAMAMINI etkiler | Göç anında doğrudan hataya dönüşür |

**Backend notu:** Sunucu değiştirilmemeli (UTC sabitliği bilinçli bir güvenlik kararı); düzeltme istemci hatırlatıcılarında ve **UI'da "sıfırlanma saati 03:00" beyanında**dır. `available:false` dönen uçlar bu saati yanıtta açıkça bildirebilirse istemciler tahmin yürütmez.

### D.8 YETKİ + ORAN-SINIRI MATRİSİ — çapraz denetimde eklendi (E.5'te "ayrı denetim konusu" denip atlanmıştı)

| Öğe | Server | iOS | RN |
|---|---|---|---|
| Adlandırılmış limiter | **10 örnek + 1 fabrika** (`grep -rhoE "[a-zA-Z]+Limiter" src`): `registrationLimiter`, `loginLimiter`, `guestBirthLimiter` (`user.route.ts:122`), `identityClaimLimiter`, `verificationCodeLimiter`, `authenticatedUserLimiter`, `ingestLimiter`, `networkShieldLimiter`, `uiLogDeviceLimiter`, `uiLogNetworkLimiter`, `createRateLimiter` | 429 için özel dal yok; 5xx/timeout'ta tek transient retry (`APIClient.swift:178-182,259-269`) | **429 dalı yok**; retry yalnız abort/`network request failed` (`apiClient.ts:219-236`) → limitlenen kullanıcı jenerik hata görür ve anında yeniden dener (limiti besler) |
| `requirePermission` | Route dosyalarında **98 kullanım** | Admin yüzeyi yok → hiç tetiklemez | **Tek admin istemcisi**; 403'ü D.4'teki hata sözlüğü kısıtı yüzünden ayırt edemez |
| Rol/izin yönetim yüzeyi | `role.route.ts` (9) + `permission.route.ts` (5) — **mount EDİLMEMİŞ** (C.3) | — | `GET /roles` → 404 |
| Yaş kapısı | `guestBirthLimiter` misafir doğum-tarihi ucunu koruyor | `AgeGateField.swift` VAR | Yaş kapısı YOK → limiter hiç devreye girmez |

**Hüküm:** Sunucu yetki ve oran-sınırını istemciden bağımsız ve doğru uyguluyor; **kırık olan istemcilerin bu sözleşmeden habersizliği**. En somut operasyonel açık: 98 `requirePermission` çağrısını yöneten rol/izin yüzeyi HTTP'den erişilemez → izin değişikliği yalnız seed/migration ile mümkün.

---

### D.10 🔴 HESAP SİLME — İKİ PLATFORM FARKLI ŞEY SİLİYOR *(ikinci turda eklendi; üç raporun TEK gerçek kapsam boşluğu + BİRİNCİ regülasyon riski — ikincisi D.11 yaş kapısıdır)* — **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]**

Bu, üç raporun diğer bulgularından **cinsi farklı** bir kalem: "özellik eksik" ya da "path bayat" değil — **aynı kullanıcı eylemi iki platformda iki farklı veri sonucu üretiyor** ve sonuçlardan biri hukuken savunulamaz.

| Taraf | Ne yapıyor | Zincir (kanıt) | Sunucu DB satırına ne oluyor |
|---|---|---|---|
| **iOS** | Yalnız **Firebase auth kaydını** siler | `Settings.swift:222` → `AccountInfo.swift:407` (`aktifSheet = .deleteAccount`) → `UserViewModel.swift:474` `FirebaseAuthService.shared.deleteAccount()` → `FirebaseAuth.swift:124` | 🔴 **KALIR.** `User` satırı, cüzdan, pozisyonlar, satın alma geçmişi sunucuda duruyor → **yetim veri**. Kullanıcı bir daha erişemez, ama veri silinmez |
| **RN** | Sunucu satırını **siler** | `profile.service.ts:107` → `DELETE /users/${id}` | ✅ Silinir — ama uç `requirePermission('user/DELETE', ['USER'])` arkasında (`user.route.ts:335`), yani "kendi hesabımı sil" için tasarlanmış özel bir akış değil, **genel kullanıcı-yönetimi izni** yeniden kullanılıyor |
| **Sunucu** | Kullanıcı-kendi-hesabını-silme akışı **AYRICA YOK** | `user.route.ts`'te tek silme yolu `router.delete('/:id', requirePermission('user/DELETE', ['USER']), deleteUserHandler)` (`:335`) | Silme semantiği (hard delete mi, anonimleştirme mi, saklama süresi, ilişkili satırların akıbeti) **tanımlı bir sözleşme değil** |

**Kategorilere yerleşim (üç kategorinin ÜÇÜNE birden dokunuyor — bu yüzden ayrı küme):**
- **AYNI:** Her iki istemcide de "hesabımı sil" **kullanıcı arayüzü var** — yüzey olarak eşleşiyorlar.
- **EKSİK (sunucu tarafı):** Kimlik-doğrulanmış kullanıcının kendi hesabını silmesi için **amaca özel bir uç yok**; RN genel yönetim ucunu ödünç alıyor, iOS hiç kullanmıyor.
- **DAVRANIŞ FARKI:** Aynı düğme iOS'ta *auth kaydı siler*, RN'de *DB satırı siler*. **Bu, üç raporda tespit edilen en büyük davranış sapmasıdır** — çünkü sonucu geri alınamaz ve denetlenebilir.

**🔴 REGÜLASYON RİSKİ:** iOS tarafındaki yetim veri **KVKK (m.7 silme yükümlülüğü) ve GDPR (Art. 17 "right to erasure")** açısından açık bir uyumsuzluktur: kullanıcı silme talebini uygulama içinde vermiştir, veri sorumlusu ise veriyi silmemiştir. Ayrıca **Apple Guideline 5.1.1(v)** uygulama içi hesap silmenin **hesabı gerçekten silmesini** şart koşar — ve **iOS kodu bu maddeyi zaten açıkça referans ediyor** (`AccountInfo.swift:35` yorumu "`deleteAccount` dalı Apple 5.1.1(v)…", `UserViewModel.swift:435` SIWA revocation notu, `tools/numbers/hesap_silme_kapanis_guard.py` adında bir guard script'i bile var). **Yani risk biliniyor, izleniyor, ama kapatılmamış.**

**Backend eylemi:** amaca özel `DELETE /users/me` (ya da `POST /users/me/delete`) ucu — kimlik doğrulaması + reauth şartı, ilişkili satırlar için tanımlı kaskad/anonimleştirme politikası, ve silme kaydının denetim izi. İki istemci de bu tek uca bağlanmalı.

### D.9 ANALYTICS OLAY TAKSONOMİSİ + PUSH DEEPLINK ZİNCİRİ — çapraz denetimde eklendi

| Öğe | Server | iOS | RN |
|---|---|---|---|
| Olay taksonomisi | `POST /analytics/events` (`analytics.route.ts:168`); şema `platform: z.enum(['ios','rn','server'])` (`:156`) — **`'rn'` platformu BEKLENİYOR ama hiç veri gelmiyor**. Sunucuda olay **allow-list'i YOK** (`analytics.events.ts:7`: "`ALLOWED_EVENTS\|allowedEvents\|EVENT_WHITELIST` grep'i SIFIR isabetti") | **27 adlandırılmış snake_case olay** (`app_open, login, paywall_view, purchase_success, founder_offer_view/tap/purchase_success, offers_rail_view/tap, low_gold_chip_view/tap, push_preprompt_accept, onboarding_carousel_view, guest_link_self_repaired, identity_set_complete, doctrine_invested, mantra_unlocked, daily_return_scene_open`…) batch'li gider | Analitik istemcisi **0** |
| **Sonuç** | Allow-list olmadığı için taksonomi **tek-taraflı istemci kanonu**: bugün fiilen "iOS taksonomisi = ürün taksonomisi". `/admin/kpi` (`kpi.admin.route.ts:24`) panosu **sistematik olarak Android'siz** doğar; A/B kararları (`experiment.route.ts`) iOS popülasyonuyla alınır | kanon | görünmez |
| Push deeplink | Bildirim şablonları `deepLink` alanı TAŞIYOR: `notification/template/template.schema.ts:11,23,34,46` (4 varyant düzeyinde); AASA `well-known.route.ts:163-165` | `Utils/DeepLinkRouter.swift` (7 rota) + `PushDeepLinkRouter`/`PushDeepLinkHost.swift` → uçtan uca çalışır | `grep -rn "linking" src/navigations/*.tsx` → **0**; manifest'te intent-filter yok → **`deepLink` taşıyan HER kampanya Android'de ölü**; üstelik cihaz kaydı da hiç yapılmıyor (A.4 şerhi) → **Android'e push hiç ulaşmıyor, ulaşsa da hiçbir yere götürmüyor** |

**Backend eylem:** (a) `analytics.events.ts`'e bir olay allow-list'i ekle ki taksonomi sunucu-otoriter olsun ve `'rn'` platformunun boş kalması gözle görülür bir metrik hâline gelsin; (b) `deepLink` alanlı şablonlar için platform-farkındalıklı bir uyarı (Android hedef kitlesine deeplink gönderiliyorsa kampanya kurulumunda bayrak).

---
### D.11 🔴 YAŞ KAPISI (17+) — SUNUCU ZORUNLU TUTUYOR, YALNIZ BİR İSTEMCİ UYUYOR *(üçüncü turda eklendi — bu raporun en yüksek etkili tek bulgusu)* — **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]**

Backend perspektifinden bu, D bölümünün **en saf örneğidir**: sunucu bir sözleşme dayatıyor, istemcilerden biri sözleşmeyi hiç bilmiyor ve bu yüzden **kayıt akışı tümüyle çalışmıyor**.

| Taraf | Kanıt | Sonuç |
|---|---|---|
| **Server (dayatan)** | `assertAdult()` — `src/features/user/user.mapper.ts:44`, sabit **`MIN_SIGNUP_AGE = 17`**. Çağrı noktası `user.controller.ts:117` — **hem `POST /users` (normal kayıt) hem misafir ucunda**. Misafir tarafında ayrıca `guestBirthLimiter` (`user.route.ts:122`) | `birthDate` **yoksa → 400 `VALIDATION_ERROR`**; 17 yaş altıysa → **403 `AGE_REQUIREMENT_NOT_MET`**. `birthDate` şemada da var (`schema.prisma` User alanları) — **kayıt sözleşmesinin zorunlu parçası** |
| **iOS (uyan)** | `AuthViewModel.swift:450,480,496,508` gövdeye doğum tarihini koyuyor (dört yol da); UI kapısı `View/Auth/AgeGateField.swift` | Kapıyı geçiyor; 17 altı kullanıcı 403 ile doğru şekilde reddediliyor |
| **Android RN (bilmeyen)** | `grep -rn "birthDate" src` → **0 eşleşme** (tüm depo). `src/screens/Registration/` içinde yaş/doğum alanı yok | Gövde zorunlu alanı taşımıyor → **her kayıt denemesi 400 ile sonlanıyor**. D.4'teki hata-kodu sözlüğü eksikliği nedeniyle kullanıcı jenerik "bir hata oluştu" görüyor → **teşhis edilemez kırık** |

**🔴 KÖK NEDEN BAĞLANTISI:** `02-android-bug-ux-analizi.md`'nin **K7** bulgusu — canlı emülatör testinde *"kayıt akışı sonda garantili patlıyor"* — semptomu belgelemişti, nedeni değil. Bu rapor nedeni veriyor. **İki bağımsız yöntem (canlı cihaz testi + üç-depo kod karşılaştırması) aynı kırığın iki ucunu buldu**; birleştiklerinde bulgu artık hipotez değil, kapalı bir zincirdir. Düzeltme tek noktada: RN Registration'a doğum tarihi alanı + kayıt gövdesine `birthDate`.

**⚖️ Regülasyon boyutu:** Ürün sözleşmesi **17+**'dır ve bunu belirleyen sunucu kodudur. `10-pazarlama-oyuncu-bulma-plani.md`'deki **IARC "Everyone" ↔ ürün 17+ uyumsuzluğu** uyarısının dayandığı regülasyon kontrolü budur: sunucu 17 altını reddediyorsa mağaza derecelendirmesi de 17+ olmalıdır. Ayrıca istemci tarafında hiç yaş kapısı olmayan bir dağıtım, çocuk-veri rejimlerinde (COPPA / KVKK küçük rızası) kapıyı **hiç kurmamış** sayılır — bu, D.10 (hesap silme) ile birlikte raporun **ikinci hukuki maruziyetidir**.

**Kategori yerleşimi:** 03 → **B2 (🔴'ye yükseltildi) + D.24**; 06 → **C39 + D26**; burada **D.11**.

### D.12 🟠 ABONELİK İPTAL / YÖNETİM AKIŞI — ASİMETRİK *(üçüncü turda eklendi)*

| Taraf | Kanıt | Davranış |
|---|---|---|
| **Android RN** | `hook/useSubscriptionController.ts:180` — Play Store abonelik yönetimine **deep-link** | Kullanıcı uygulama içinden iptale ulaşıyor |
| **iOS** | `showManageSubscriptions` (StoreKit 2) **hiç geçmiyor**; yalnız düz metin (`DisclaimerViewModel.swift:291`). `AccountInfo.swift:504` kullanıcıya *"aktif abonelikler hesap silmeyle iptal olmaz"* diyor — **iptal yolu vermiyor** | Uyarı var, yol yok |

**Backend hükmü:** Sunucu bu akışın **hiçbir ucunda değil** — iptal mağaza tarafında olur, backend yalnız makbuz/durum senkronizasyonu görür. Bu yüzden kalem bir *sunucu kusuru* değil, **sunucunun göremediği bir istemci asimetrisidir** ve tam da bu nedenle backend metriklerinde görünmez: iOS'ta iptal edemeyen kullanıcı "aktif abone" olarak kalır, ama gerçekte terk etmiştir. D.10 ile birleşince iOS'ta çift açık: kullanıcı hesabını "sildiğini" sanıyor; sunucu satırı da aboneliği de duruyor.

**⚖️ D.10 YANINA REGÜLASYON NOTU — VERİ DIŞA AKTARMA (GDPR m.20) ÜÇ PLATFORMDA DA YOK** *(üçüncü tur)*

**[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** Silme (m.17) denetlenirken **taşınabilirlik (m.20)** de sorulur. Sunucuda kullanıcı verisini dışa aktaran **hiçbir uç yok** (`export` / `data-portability` / `download-my-data` taramaları → **0 eşleşme**). Bu bir asimetri **değildir** — D bölümünün diğer kalemlerinden farklı olarak **üç platformda birden boşluktur**, bu yüzden ayrı bir D kümesi açılmadı, D.10'un yanına not olarak düşüldü. Silme akışı (kullanıcı-kendi-hesabını-silme ucu) yazılırken aynı iş kaleminde planlanmalıdır; ikisi aynı denetim başlığı altında sorulur.

## E) ÖZET İSTATİSTİK

### E.1 Yüzey sayıları

**ÖNEMLİ — sayım tanımları (çapraz denetimde ortaklaştırıldı):** "çağrı yeri" ile "benzersiz uç" iki AYRI ölçüdür. Üç rapor farklı sayılar veriyordu (iOS için 163/149/123, RN için ~160/176/56) ve bu bir çelişki gibi görünüyordu — aslında **aynı depoların farklı ölçüleriydi**. Artık üç rapor da aşağıdaki tanımı kullanır.

| Metrik | Değer | Sayım yöntemi/kanıt |
|---|---|---|
| Server HTTP route tanımı | **333** | `grep -rc "router.<get\|post\|put\|patch\|delete>("` src/features (2026-08-27) |
| → bunlardan **erişilemez** | **14** | `role.route.ts` (9) + `permission.route.ts` (5) — `app.ts`'te mount YOK (`grep -rn "role.route\|roleRouter\|permission.route\|permissionRouter" src` → 0). Bkz. C.3 |
| Server WS sözleşmesi | 1 uç · 5 geçerli topic · **bağlantıda varsayılan abonelik** | `wssOnline.ts:34` (`presence\|pcs\|activeMissions\|notifications\|liveEvents`) + `:294` `new Set(['pcs','activeMissions','presence'])` |
| **iOS benzersiz uç** (kanonik) | **123** | `grep -rhoE 'Endpoint\(path: *"[^"]+"' --include='*.swift' \| sort -u \| wc -l` |
| iOS toplam çağrı yeri | 134 | aynı grep, `sort -u` olmadan |
| iOS tüm `path:` literali | **149** | `grep -rhoE 'path: *"[^"]+"'` — *bu raporun ilk sürümündeki "149" bu ölçüdür, "benzersiz uç" değil* |
| iOS benzersiz (metod, path) çifti | 163 | 06 raporunun ölçüsü |
| **RN benzersiz uç** (kanonik) | **56** | `apiClient/caravanClient/purhaseClient.<metod>` literalleri, `${…}`→`:p` normalize, `sort -u`. *06'nın "~160 benzersiz" iddiası HATALIYDI; bu raporun "~60 şablon" tahmini de yaklaşıktı* |
| RN toplam çağrı imzası | **176** | normalize etmeden (64'ü admin) |

### E.2 Kategori dağılımı (bu raporun tabloları)

**Çapraz denetim SONRASI (2026-08-27 revizyonu):**

| Kategori | Sayı | Değişim | Not |
|---|---|---|---|
| A — AYNI (iki uçta tutarlı) | **118 eşleşme satırı** (A.1:24 · A.2:13 · A.3:18 · A.4:44 · A.5:**13** · A.6:6) | 119 → 118 | `GET /roles` A.5'ten ÇIKARILDI (mount edilmemiş → kırık, C.3). Ayrıca `POST /notifications/devices/register` satırı ⚠ şerhli: sözleşme uyumlu ama RN'de **çağıran yok**. iOS'un 123 benzersiz ucunun tamamı çalışan eşleşme (kırık iOS çağrısı 0, tek koşullu risk D.5) |
| B — BACKEND'DE EKSİK | **31 kırık HTTP çağrısı / 10 kırık path ailesi + 2 tanınmayan WS topic — tamamı RN** | 27 → 28 → **31** (aritmetik düzeltmesi) | 13'ü sinyal (B.1), 10'u terminal/pozisyon (B.2), 2'si marketplace emri (B.3), 5'i tekil (B.4), **+1 `GET /roles`** (A.5'ten geldi); 30/31'inin server'da karşılığı VAR — tek gerçek boşluk `POST /signals/apply-orders`. **"28" kendi tablolarının toplamıyla uyuşmuyordu** (13+10+2+5+1=31). **WS topic'leri "kırık" değil "tanınmayan"**: akış varsayılan setle geliyor (D.1). ORTAK TANIM: §B toplamı notu |
| C — BACKEND'DE FAZLA | **~61 mount'lu tüketicisiz uç (C.1) + ~20 bilinçli istemcisiz yüzey (C.2) + 14 MOUNT EDİLMEMİŞ route (C.3)** | ~75+~20 → ~61+~20+**14** | C.1'in en büyük blokları: photon ~25, clashes 8, P2P 5, configurations 5. roles (9) + permissions (5) C.3'e taşındı — bunlar "fazla" değil **erişilemez** |
| D — SÖZLEŞME UYUŞMAZLIĞI | **12 küme** | 5 → 9 → 10 → **12** | Mevcut 5: WS sözlüğü (D.1, **düzeltilmedi — zaten doğruydu**), veri modeli (D.2), oyun kuralı otoritesi (D.3), taşıma katmanı (D.4), koşullu mount (D.5). **İkinci tur 5: D.6 IAP SKU matrisi (6 kayma → 4'e indi, 3'ü geri çekildi), D.7 gün sınırı/TZ semantiği, D.8 yetki+oran-sınırı matrisi, D.9 analytics taksonomisi + push deeplink zinciri, 🔴 D.10 HESAP SİLME kapsam boşluğu (regülasyon).** **Üçüncü tur 2: 🔴 D.11 YAŞ KAPISI 17+ (sunucu zorunlu tutuyor, RN'de `birthDate` 0 eşleşme → kayıt kırık; `02` K7'sinin kök nedeni + IARC/regülasyon), 🟠 D.12 abonelik iptal/yönetim asimetrisi.** Ayrıca D.10 yanına GDPR m.20 (veri dışa aktarma — üç platformda ortak boşluk) notu |

### E.3 Backend perspektifinden okuma

- Server'ın istemciye dönük yüzeyinin fiili tüketicisi büyük oranda **iOS** (123/123 benzersiz uç çalışıyor); RN'in ÇALIŞAN yüzeyi ağırlıkla admin paneli (A.5), LFA, store/item, sosyal ve abonelik uçları.
- RN'in **oyun-ekonomisi katmanı mevcut server'a karşı fiilen ölü**: sinyal + kaldıraç + pozisyon + limit-emir + cüzdan-modu çağrılarının tamamı 404'e düşer (B.1–B.4); canlı PNL/pozisyon WS beslemesini de yalnız sunucunun bağlantı anındaki varsayılan abonelik seti (wssOnline.ts:294) kısmen kurtarır (D.1).
- Kök neden tek desen: **RN, yeniden adlandırma ÖNCESİ API lehçesini konuşuyor** (signals/orders/positions/wallets/usd/SIGNAL_FOLLOW ↔ intel/processing-queue/active-intel/memory-cores/p1x/MISSION_FOLLOW) — D girişindeki tez, B'nin 27 kırığının 26'sını tek başına açıklıyor.
- Server'daki ~75 tüketicisiz oyun ucu (C.1) çoğunlukla bilinçli gate'li miras (photon, P2P, clash, v3-prompts); asıl temizlik adayları gate'siz olup kimsenin çağırmadığı uçlar: /auth/login, /chat/history, memory-core yazma üçlüsü, /configurations + /permissions + /roles yazma yüzeyi, marketplace pair/trade okumaları.

### E.4 En kritik 5 kırık sözleşme

1. **RN sinyal katmanı komple kırık** — 13 uç `/signals/*`, server `/intel/*` sunuyor (signal.service.ts:26-290 ↔ mission.route.ts; B.1); `apply-orders` içinse karşılık hiç yok.
2. **RN kaldıraç/pozisyon katmanı komple kırık** — 10 uç `/orders`+`/positions`, server `/processing-queue`+`/active-intel` (market.service.ts:33-265 ↔ deployment.route.ts, activeMission.route.ts; B.2); üstelik `/orders` server'da BAŞKA özelliğe mount'lu (app.ts:241) — sessiz karışma riski.
3. **RN WS abonelik sözlüğü uyumsuz** — `pnl`/`positions` topic'leri sunucuda tanımsız, sessizce atlanır (types.ts:1 ↔ wssOnline.ts:416-418; D.1): RN kendi subscribe/unsubscribe yaşam döngüsünü yönetemez.
4. **iOS /v3/exchange, varsayılan üretimde mount değil** — ExchangeService.swift:46,60 ↔ app.ts:101+326; istemcide bayrak yok (D.5) — `/processing-queue` 404 vakasının birebir tekrarı.
5. **RN cüzdan sözleşmesi şemayla uyumsuz** — PATCH `/wallets/strategy-mode` yok (walletScreen.service.ts:9; doğrusu /memory-cores/strategy-mode), `SIGNAL_FOLLOW` enum'u ve `usdBalance/solana*` alanları şemada yok (profile.types.ts:54,63-67 ↔ schema.prisma:198-200,2112-2115; B.4+D.2) — RN'de mod değişimi ve cüzdan görünümü çalışamaz.

### E.4b En kritik 5 kırık sözleşme — **çapraz denetim sonrası yeniden sıralandı**

Yukarıdaki E.4 listesi geçerliliğini korur, ama **öncelik sırası değişti**:

**ÜÇÜNCÜ TUR SIRALAMA DÜZELTMESİ:** Aşağıdaki liste bir kalem kaydırıldı. **Yeni 1. sıra: YAŞ KAPISI (D.11)** — çünkü diğer tüm kalemler *uygulama içinde* bir yüzeyi bozuyor, bu kalem **kapıyı** bozuyor: Android'de hiç kimse kayıt olamıyor. Kırık uç sayısı düşük ama **etkisi çarpan değil, kesici**: arkasındaki 23 kırık uç zaten hiç denenmiyor. `02` raporunun K7 canlı-test bulgusuyla kapanan tek zincir de budur.

0. 🔴 **YENİ 1. SIRA — YAŞ KAPISI 17+ (D.11)**: Sunucu doğum tarihini **zorunlu** tutuyor (`assertAdult()`, `user.mapper.ts:44`, `MIN_SIGNUP_AGE = 17`; `user.controller.ts:117` — normal + misafir). iOS gönderiyor (`AuthViewModel.swift:450,480,496,508`); **RN'de `birthDate` için 0 eşleşme** → **her Android kaydı 400 `VALIDATION_ERROR` ile ölüyor** (17 altı olsaydı 403 `AGE_REQUIREMENT_NOT_MET`). `02-android-bug-ux-analizi.md` **K7'sinin kök nedeni** — canlı test + kod diff, iki bağımsız yöntem, aynı kırığın iki ucu. ⚖️ Ayrıca **IARC "Everyone" ↔ ürün 17+** uyumsuzluğunun (rapor 10) kod dayanağı ve raporun **ikinci regülasyon maruziyeti**. Düzeltme maliyeti tek dosya; getirisi Android kayıt hunisinin tamamı.
1. **RN sinyal + kaldıraç/pozisyon katmanı komple kırık** (eski 1+2 birleşik) — 23 uç, tek kök: adlandırma nesli. *(Not: D.11 kapatılmadan bu 23 ucun hiçbiri gerçek kullanıcıyla test edilemez.)*
2. 🔴 **HESAP SİLME KAPSAM BOŞLUĞU (D.10)**: iOS "hesabımı sil" akışı **sunucu DB satırına hiç dokunmuyor** (`UserViewModel.swift:474` yalnız Firebase auth kaydını siler) → kullanıcı verisi sunucuda **yetim kalıyor**. Sunucuda kullanıcı-kendi-hesabını-silme akışı **ayrıca yok**; tek silme yolu izin kapılı `DELETE /users/:id` (`user.route.ts:335`). **KVKK/GDPR maruziyeti + Apple 5.1.1(v)** — üstelik iOS kodu bu maddeyi açıkça referans ediyor, yani risk biliniyor ama kapatılmamış. Bu, üç raporun **tek gerçek kapsam boşluğu**dur ve **birinci** hukuki riskidir *(ikincisi: D.11 yaş kapısı — üçüncü turda eklendi)*.
3. **IAP SKU kayması (D.6)** — **ÖNCELİĞİ DÜŞÜRÜLDÜ (ikinci tur).** İlk sürümde "yeni 2. sıra, doğrudan gelir etkisi" denmişti; bu hüküm **tek bir grep hatasından doğan üç desteksiz iddiaya** dayanıyordu (bkz. D.6 geri çekme tablosu). Düzeltilmiş gerçeklerle: hpremium'un üçü de `active:false` (kayıp gelir yok), lehçe çakışması ve `test.*` kimlikleri katalogda hiç yok, `starter099` çakışması kapanmış. Ayakta kalan kusur — `StoreProduct` ↔ `PackDefinition` `googleProductId` uyuşmazlığı — gerçek ve tek canlı paketi etkiliyor, ama "sessiz gelir kaybı" değil **katalog bütünlüğü borcu**. Dürüst sıralama: **2 değil, 4-5 bandı**.
3. **RN cüzdan sözleşmesi şemayla uyumsuz** (eski 5).
4. **iOS `/v3/exchange` varsayılan üretimde mount değil** (eski 4; `app.ts:341`).
5. **Android bildirim kanalı tümden sessiz (D.9 + A.4 şerhi)**: cihaz kaydı hiç yapılmıyor (hook'un çağıranı 0) **ve** `linking` yapılandırması yok → `deepLink` taşıyan her kampanya ölü.

**Listeden DÜŞEN:** "RN WS abonelik sözlüğü uyumsuz" (eski 3). Hâlâ gerçek bir sözleşme sapması, ama **veri kaybına yol açmıyor** (D.1) — etkisi `watchPositions` daraltmasının yokluğu (fazla fanout) ve yaşam döngüsü kontrolsüzlüğüyle sınırlı.

### E.5 Kapsam notu

- Sayımlar 2026-08-27 çalışma kopyalarına aittir; `app.ts` satır atıfları, aynı gün eklenen photon denetim notunun (app.ts:255-263) yarattığı ~11 satırlık kaymaya karşı **çapraz denetimde `grep -n "^app.use('/" src/app.ts` ile bir kez daha** doğrulanıp düzeltildi (kalan bayat atıflar: `/v3/exchange` 325-327→**326**, `/photon` 268-270→**269**, `/v3/prompts` 331-333→**332**). Kanonik mount tablosu: chat 276 · gifts 278 · barters 281 · clashes 286 · marketplace 293 · processing-queue 301 · active-intel 302 · intel 305 · purchases 307 · notifications 308 · subscriptions 309 · pcs 318 · pnl 319 · v3/tycoon 323 · v3/badges 324 · v3/exchange 326 · daily-challenge 337.
- Tarama statiktir: şablon-literal path'ler normalize edilerek eşlendi; çalışma zamanında string birleştirmeyle üretilen path kalmadığı iki depoda da `fetch(`/`URLSession` taramasıyla çapraz kontrol edildi, ancak sıfır garanti statik analizde verilemez.
- Kapsam dışı: server'ın web/SEO şablon içerikleri, seed/migration script'leri, test dosyaları; iOS Unity köprüsü (photon'a sıfır çağrı doğrulandı) ve RN'in doğrudan Binance trafiği (D.3'te ayrıca ele alındı).
- ~~Rapor sözleşme UYUMUNU ölçer; yetki ve oran-sınırı matrisi ayrı bir denetim konusudur.~~ **Bu kapsam dışı bırakma KALDIRILDI** — yetki + oran-sınırı matrisi çapraz denetimde **D.8**'e eklendi (10 adlandırılmış limiter + 98 `requirePermission` + mount edilmemiş rol/izin yüzeyi).

---

## ÇAPRAZ DENETİM DÜZELTMELERİ (2026-08-27)

Bu rapor bağımsız bir çapraz eleştirmen tarafından 03 ve 06 raporlarına karşı sınandı. Düzeltilen **5 kalem**:

| # | Ne düzeltildi | Neden |
|---|---|---|
| 1 | **A.5 `GET /roles` — sahte "ÇALIŞIYOR"** | ✓ eşleşme sayılmıştı ama route **MOUNT EDİLMEMİŞ**: `grep -rn "role.route\|roleRouter" src` → **0**. RN çağrısı 404 alır → A'dan çıkarıldı, yeni **C.3 (erişilemez yüzey)** sınıfına ve B toplamına taşındı. Aynı durum `/permissions` (5 uç) için de geçerli; ikisi C.1'den C.3'e alındı (roles 8 → **9** olarak da düzeltildi) |
| 2 | **B.4 WS satırı — kendi D.1'iyle çelişiyordu** | B.4 "RN PNL/pozisyon güncellemesi ALAMAZ" diyordu, D.1 ise "varsayılan set sayesinde veri alabilir". **D.1 doğru**; B.4 ve B toplamı düzeltildi. D.1 kanıtı güçlendirildi (`:451,:629,:694-708,:732-735` hepsi bellek-içi sete bakar) ve 03/06 raporları buna hizalandı |
| 3 | **A.4 push kaydı — "kod var" ≠ "kod çalışır"** | `POST /notifications/devices/register` RN'de ✓ sayılmıştı; hook yazılmış ama **çağıranı 0** → satır ⚠ şerhli hâle getirildi ve D.9'a bağlandı |
| 4 | **`app.ts` satır atıfları** | `/v3/exchange` `325-327` → **326**; `/photon` `268-270` → **269**; `/v3/prompts` `331-333` → **332**; `/offers`+`/trades` `247-250` → **248-249**. `for-item` kanıtı `trade.pair.route.ts:147` → **148** |
| 5 | **E.1 uç sayıları** | "iOS 149 benzersiz path" ve "RN 176 çağrı imzası / ~60 şablon" tanım karışıklığıydı. Ortak tanım getirildi: iOS **123 benzersiz uç** (134 çağrı yeri / 149 `path:` literali / 163 metod+path çifti), RN **56 benzersiz uç** (176 çağrı imzası). "Çağrı yeri" ↔ "benzersiz uç" ayrımı üç raporda ortaklaştırıldı |

**Eklenen 7 eksen:** **D.6** IAP ürün kimliği (SKU) matrisi — 6 kayma, en riskli · **D.9** push deeplink zinciri (`template.schema.ts:11,23,34,46`) · **D.7** gün sınırı / saat dilimi semantiği (UTC ↔ `Calendar.current`) · **D.8** yetki + oran-sınırı matrisi (E.5'in kapsam-dışı notunu kapatır) · **D.4** hata kodu sözlüğü (bu raporda zaten DOĞRU ölçülmüştü — 03/06'ya taşındı) · **D.9** analytics olay taksonomisi (allow-list yok; `platform:'rn'` bekleniyor ama boş) · **D.4** `Accept-Language` (bu raporda zaten DOĞRU ölçülmüştü — 03 A29 ve 06 A26'nın "yerelleştirme AYNI" hükümleri buna göre düzeltildi; anahtar-düzeyi diff eklendi: iOS **2656** ↔ RN **685**) · 🔴 **D.10 HESAP SİLME (ikinci tur — tek gerçek kapsam boşluğu, KVKK/GDPR + Apple 5.1.1(v))**.

**İKİNCİ TUR ÇAPRAZ DENETİM ÖZETİ (2026-08-27):** (1) 🔴 **D.6'nın 5 kaymasından 3'ü geri çekildi.** Kök neden bu raporda: kimlik evrenini üreten grep'in son argümanı `src` idi ve **`src/logs/`'u da tarıyordu** → negatif test koşusu çıktısı kataloğa karıştı. Komut `prisma scripts src/seed` ile daraltıldı. D.6'nın E.4b'deki **"yeni 2. sıra"** hükmü **4-5 bandına indirildi**. (2) **B toplamı aritmetik düzeltmesi:** 28 → **31 kırık çağrı / 10 kırık path ailesi** (ortak tanım). (3) `app.ts` mount atıfları yeniden ölçüldü (+15 kayma). (4) **Yeni eksen D.10 hesap silme** — E.4b'nin yeni 2. sırası; üç raporun birinci hukuki riski (ikincisi üçüncü turda eklenen D.11 yaş kapısıdır).

> Not: Hata kodu sözlüğü ve `Accept-Language` eksenleri **yalnız bu raporda** doğru ölçülmüştü (D.4); çapraz denetimde 03 ve 06'ya taşındılar. Buna karşılık WS akışı eksenini **yalnız bu rapor doğru okumuştu** (D.1) ve diğer iki rapor buna göre düzeltildi.

---

**ÜÇÜNCÜ TUR ÇAPRAZ DENETİM ÖZETİ (2026-08-27, mühür):**

1. 🔴 **YENİ EKSEN D.11 — YAŞ KAPISI 17+, E.4b'nin yeni 1. sırası.** Sunucu `assertAdult()` ile zorunlu tutuyor (`user.mapper.ts:44`, `MIN_SIGNUP_AGE = 17`; `user.controller.ts:117`, normal + misafir); iOS uyuyor, **RN'de `birthDate` 0 eşleşme** → Android kaydı 400 ile ölüyor. **`02` raporundaki K7'nin kök nedeni**; canlı test ve kod karşılaştırması iki bağımsız yöntemle aynı kırığın iki ucunu buldu. ⚖️ `10` numaralı plandaki IARC 17+ uyumsuzluğunun kod dayanağı; D.10'dan sonra ikinci hukuki maruziyet.
2. 🟠 **YENİ EKSEN D.12 — abonelik iptal/yönetim asimetrisi.** RN Play'e deep-link atıyor (`useSubscriptionController.ts:180`), iOS'ta `showManageSubscriptions` yok (`DisclaimerViewModel.swift:291` düz metin; `AccountInfo.swift:504` eksikliği kabul ediyor ama yol vermiyor). Sunucu bu akışın hiçbir ucunda değil → **backend metriklerinde görünmeyen terk**.
3. **YENİ NOT — veri dışa aktarma (GDPR m.20):** sunucuda uç yok (0 eşleşme); asimetri değil **üç platformda ortak boşluk**, D.10'un yanına düşüldü.
4. **Atıf düzeltmeleri (iddialar doğruydu, atıflar kaymıştı — `app.ts` kaymasıyla aynı sınıf):** (a) `schema.prisma` StoreProduct `:430-431` → **`:432-433`**, PackDefinition `:2764-2765` → **`:2820-2821`** (D.6 ve §D.6 giriş paragrafı); (b) hpremium `active:false` satırları `packdefinition.seed.json:68,80,92` → **`:80,92,104`** — satır 68 `genesis_founder`'a aitti, hüküm ("üçü de `active:false`") değişmedi.
5. **D kümesi 10 → 12.**
