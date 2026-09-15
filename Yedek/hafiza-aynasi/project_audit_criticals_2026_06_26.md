---
name: tam-kod-denetimi-fix-ler-2026-06-26
description: 922-dosya denetim (518 bulgu). 13 kritik + tüm compliance HIGH + tüm güvenlik HIGH + 2 ekonomi HIGH FIX+CANLI (prod 27f1e56). Kalan tail audit dokümanında.
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

**Denetim:** backend+iOS (45 birim, 914 dosya) → **518 bulgu** (13 critical, 71 high, 127 medium,
218 low, 89 info). Doküman: `/Users/ustareader/.claude/plans/cryptohighway-full-audit-2026-06-26.md`.

## PROD'DA CANLI (sırayla deploy + /health + smoke doğrulandı)
- **13 KRİTİK** (`95dd84b`): IDOR, yetki-yükseltme, ölü gelir-webhook (Apple/Google/v3-apple
  auth'tan öne), çift-ödül, photon-gate + tycoon-mint(migration lastTycoonClaimAt), marketplace
  fon-kilidi finalize, p2p cancel release, store→marketplace convergence.
- **Compliance HIGH** (`0e6e491`): LFA_ONLY_LAUNCH default-gated, /v3/prompts gate, drop-rate copy
  (multiplicative), StoreGuide abonelik copy. + iOS: P2PService/PromptService silindi.
- **Güvenlik HIGH** (`dbb9255`): #22 VIP→role-user, #15 ui-log ADMIN, #1 device-token IDOR,
  #10 lfa-debug dev-gate, #9 caravan reward cap, #12 item-route ADMIN, #7 restore-ownership,
  #2 photon log-secret, #18/#19 auth double-response, #6/#16 Google webhook shared-secret gate
  (env GOOGLE_PUBSUB_SECRET, fail-closed).
- **Ekonomi HIGH** (`27f1e56`): reward ITEM payload itemId→itemCode, forceWithDraw dual-write.

## iOS (commit'li `feat/simulated-framing-compliance`, sonraki TestFlight build — DEPLOY DEĞİL)
#13 paywall CTA, watermark/sim-notice/disclaimer (TR+EN), 26 item pixel-ikon, coachmark,
store bid-tolerant decode, manuel-bid UI kaldırma (Profile→Trade girişi), Terms/P2P copy + ölü-kod.

## FALSE-POSITIVE (doğrulandı, dokunulmadı)
#10 mission-sanitization (kanonik ile aynı, Pro tab gerektirir), #17 statistics (leaderboard public),
#4 getUserItemByIdHandler (route'suz/ölü), #22-LongShortSheet ATTACK/REINFORCE (payload-only, çalışıyor).

## EK TUR (2026-06-26 devamı) — prod `5fe5987`
- Ekonomi HIGH: reward ITEM payload (itemId→itemCode), forceWithDraw dual-write, SubscriptionPlan→
  StoreProduct onDelete Cascade→SetNull (migration, abonelik veri-kaybı önlendi), LfaLeaderboard/
  Mergefall bestScore Int4 overflow → handler clamp.
- iOS bug HIGH (commit'li feat/simulated-framing-compliance): SplashVideo force-unwrap crash,
  LeaderBoard Monthly 'periodT' typo, FirebaseAuth token force-refresh→cached, CreatePassword/
  ResetPassword min-8, BuyItemSheet Türkçe debug copy, Onboarding gizli Activity-tab→LFA,
  ImageGridView per-cell isFailed.

## KALAN HIGH (band-aid YAPILMADI — gerçek gerekçe)
- #11 LFA action imzasız = anti-cheat protokolü PROJESİ (LOCKED core + iOS imza).
- Marketplace maker-leftover rezerv (matching.engine:104-115, kodun kendi 'dedicated cleanup' notu) =
  money-matching, e2e test gerektirir.
- Decimal precision drift / dual-position (Prompt gated/ölü) = migration/mimari, düşük etki.
- store level≠0 = muhtemelen by-design (yalnız base item trade).

## MEDIUM TURU (2026-06-27) — ~41 fix + ~12 flag
**Backend MEDIUM (DEPLOY EDİLDİ — prod `edecfa4`, code-only/migration YOK, /health ok):**
commit'ler cb71d53, cfe0bc4, 6f88d25, 7061550, edecfa4 (batch-4: GET lastLoginAt side-effect,
friend cursor, legal CoinGecko→Binance attribution).
- config.middleware (value→data), user.updateUser (id-leak+shadow), permission runAs sil,
  ui-log ölü route validator, leaderboard.reward enum GOLD dup, push errorCode/errorMessage
  kolonları, store.item 11 ölü import, lfa.socket TEMP tap log sil, activeMission.worker log
  spam→debug, p1xelScore USD→P1X compliance, item null-FK guard, getPreRegistrationHtml ölü sil,
  error.ts log redaction (şifre/token), validator non-Zod hang→next(e), filter-parser '!='→'not'.
**iOS MEDIUM (feat/simulated-framing-compliance):** commit'ler 560a5df, 0591123, 9f4f043, 1965f80.
- LFADamageBurst $ sil, FloatingPlusButton ölü FireButton/Wave, 13 ölü dosya (CustomEmailSheet,
  ItemsBuyCard, CenteredHScroll, MerchantSearch, TimeMachine[+gerçek-para+Timer leak], CryptoCard,
  AccountInfoItem, ConnectButton, TradeAskItem, WalletItem, TypewriterTextView, LFAStats,
  eski TerminalViewModel), CandleStick items.isEmpty, PositionsListCore ölü mode, Probabilities
  ölü let, addPosition→updateTpSl, MineRift global scroll leak revert, SimulationNotice copy
  çelişki, UserCard sahte verified rozet + ölü '+' buton.
**MEDIUM FLAG (kör YAPILMADI — gerçek gerekçe):** #1 campaign placeholder (feature+per-user data),
#5 createOrUpdateSubscription ölü (MONEY-IN akış-doğrulaması), #6 isAutoRenewing (8-caller plumbing+test),
#9 caravan/ad-reward gate (ürün kararı; ad-reward exploit zaten caplı), #11 listMarketTrades PII
(API-shape+iOS koord.), #71 ActivityCard isPremium streak-paywall (LFA-core+ürün kararı), #66/#75
ambiguous (aktif feature, tracing gerek). reward.admin.service ölü dosya (feature-şekilli → silmedim).
**KALAN MEDIUM (~74):** careful-money 40 (matching/Decimal/cascade/cap/tx), correctness (#62 VerifyEmail,
#65 getUserStoreBids overload, #19 friend cursor, #3 GET side-effect, #57 USDT/USD), compliance copy
(#15 attribution), dup (#8 withBackoff, #69 SessionManager, #70 OrdersRepo). + **218 LOW dokunulmadı.**

## CAREFUL-MONEY TURU (2026-06-27)
- **CLEAN FIX:** #40 CaravanViewModel.buyItem StoreKit transaction backend-verify sonrası
  `IAPManager.shared.finishTransaction` ile bitirilmiyordu (Apple unfinished'ı reddeder +
  re-prompt) → commit 5e81bbd (iOS). #9 updateTopUp id-leak → commit 38c2564 (main, PUSH'lu,
  DEPLOY EDİLMEDİ — bir sonraki backend deploy'a bundle).
- **iOS correctness:** #62 VerifyEmail görünen-email (createEmail), #64 OAuth sessiz hata →
  vm.errorMessage (commit b33023e).
- **FLAG (kör YAPILMADI — money/migration/test/by-design):** #12/#13/#14/#15 marketplace
  matching-engine (Math.ceil over-charge, reservedAmount P1X/ITEM tutarsız, MARKET slippage
  unwired, cross-tx maker rezerv) = money-matching e2e test; #16 leaderboard reward sort
  (5-board config doğrulaması, minerift'te kodun kendi 'check config' uncertainty'si); #24
  refund voided refundType filtresiz (Google enum semantiği); #10 TopUp Decimal(20,0) truncation
  (schema); #5 webhook subscription Purchase.type=ITEM zinciri kırılgan; #19 grantReward amount=
  quantity (by-design, schema'da quantity yok); #34 Currency enum fiat isimleri (compliance ama
  migration); #32/#36 schema onDelete/nullable (migration); #3 claimDeliveries SKIP LOCKED;
  #26 exchange delete (gated v3); #39 LFAStore dead state (LFA LOCKED).

## LOW TURU (2026-06-27) — yüksek-değer alt-küme yapıldı
- **CLEAN FIX (main, commit b1cb8ce — PUSH'lu):** #36 avatar.getAvatars kind allowlist
  (güvenlik/prefix-traversal), #15 distributePoolBalances floor P1X-leak (son havuz remainder),
  #38 firebase init fail-fast (bozuk cred ile boot etme), #41 grant-test-items prod-guard
  (migrate-items kasıtlı prod-sync, dokunulmadı). iOS: #50 NoAvaliableData ölü-view sil (0b75ef2).
- **FLAG:** #31 purchase consume hata yutma (Google acknowledge retry infra; Apple-primary'de
  düşük, client finish #40'ta yapıldı), #5 subscription LIFETIME expiry, #6 manual sub role/tier,
  #57 FriendsItem static avatar (avatarUrl plumbing), #56 SwitchAccountSheet dismiss (nav-reset
  zaten hallediyor). #28 unused-import vb. saf hijyen atlandı.
- **EK CLEAN FIX (2026-06-27 devamı):** iOS #57 FriendsItem gerçek avatar, #56 SwitchAccountSheet
  dismiss, #58 notification placeholder→"", #52 ActionButton 'R'/'A'→'Short'/'Long' (commit'ler
  ba51fb0, 36bd433). Backend #25 dead schema + #26 item.display.ts orphan sil (commit eb6c0ff,
  PUSH'lu, DEPLOY BEKLİYOR — dead-code-only, sonraki functional batch'e bundle).
- **#5 LIFETIME expiry=null = FALSE-POSITIVE** (enum yalnız MONTHLY+LIFETIME; null doğru).
- **COSMETIC LOW BİTTİ (2026-06-27):** 4 backend + 3 iOS paralel cosmetic-only subagent (sıkı
  guardrail: money/LFA/schema YASAK, dead-code grep-verify, tsc/swiftc-parse) → unused import,
  dead code/export/file, OpenAPI doc fix (koda hizalı), copy/i18n, comment temizliği.
  Backend commit'ler: 3d17848 (memoryCore), b4579f0 (26 dosya) — **DEPLOY EDİLDİ prod `b4579f0`
  CANLI** (pm2 reload doğrulandı, /health ok; build sunucu bellek darlığında [911MB/~35MB boş, 4GB
  heap] çok yavaş ama keepalive ile tamamlandı). iOS commit be84ce3 (22 dosya, LeverageSheet+
  RulerPicker sil + StoreGuide '4 tier' compliance + i18n + dead code) — sonraki TestFlight build.
- **#6 Starter Pack product-id-as-caravanItemId = FALSE-POSITIVE** (backend purchase.service:57-63
  appleProductId/googleProductId fallback'i var).
- **KALAN LOW = LFA-LOCKED cosmetic (kasıtlı atlandı, lock'a saygı) + functional/money/security
  flag'leri** (sort→orderBy allowlist yok [config/role/permission], category items perm, money-display
  formatting locale, dedup-refactor'lar, behavioral timers/stubs). Hiçbiri launch blocker değil.
  **Substantive denetim (518) + tüm güvenle-düzeltilebilir LOW ÇÖZÜLDÜ. Gerçek launch gate = iOS build + Apple IAP.**
- **DEPLOY EDİLDİ — prod `b1cb8ce` CANLI** (38c2564 + b1cb8ce, /health ok). NOT: ilk deneme SSH
  idle-timeout'la build sırasında koptu (Broken pipe, dist yarım kaldı ama eski process bellekte
  serving kaldı=outage yok); `-o ServerAliveInterval=30` keepalive ile retry başarılı. Deploy'larda
  uzun sessiz tsc derlemesi için keepalive flag'i kullan.

## FLAG ÇÖZÜM TURU (2026-06-27) — tek tek ele alındı
**ÇÖZÜLDÜ + commit (main, deploy bekliyor):** e41b737 sort→orderBy allowlist (config/role/permission
injection), 08d197b trade-tape PII (buyerId/sellerId public'ten kaldırıldı) + refund refundType
partial-filtre, 9cbb8f5 admin user-subscription rol lifecycle (create ata / cancel+update kaldır),
6d14f6e leaderboard reward tie-breaker'lar (rank live ile aynı) + partial-distribution görünürlüğü,
85f919c TopUp tam-sayı (Decimal(20,0) sessiz truncation), b93b983 #35 getChart unknown-interval warn.
**FALSE-POSITIVE (kanıtla doğrulandı, kod doğru):** #6 isAutoRenewing (dedicated updateAutoRenewStatus
var), #12 ceil (buyer-debit=seller-credit, korunur), #13 cancel ITEM (soft-lock, CANCELLED yeterli),
#35 case-sensitivity (m/M minute-vs-month ZORUNLU, normalize edilemez).
**GERÇEK PROJE/MIGRATION (kör-fix YOK, gerekçeli — e1b2435/ce08ce1 NOTE'lu):**
- #14 MARKET slippage: maxPrice schema'da strip + double-validation + async-match drift → order'a
  kolon (migration) + worker fill-enforcement gerek.
- marketplace opposite-order leftover (matching.engine:104-115, kodun kendi notu) = money-matching e2e.
- #34 Currency enum (USD/USDT/PIX): DB kolonu YOK (data risk yok) ama Postgres-enum migration + gated
  exchange config; user-facing değil, legal text doğru → düşük compliance riski.
- #36 onDelete 4 relation + #32 DeviceToken nullable = schema migration (davranış implikasyonu, careful).
- dual-position (Prompt gated/ölü) = mimari; #11 LFA action imzasız = anti-cheat protokolü (LOCKED + iOS imza).

## 5 PROJE ÇÖZÜM TURU (2026-06-27) — tek tek ele alındı
1. **#14 MARKET slippage — TAM IMPLEMENT (commit e30727f, MIGRATION):** MarketDeployment'a
   maxPrice/minPrice nullable kolon (additive migration 20260627214356) + createMarketOrderCommandSchema
   kabul + persist + matchOrder priceFilter (MARKET BUY price≤maxPrice / SELL price≥minPrice,
   CONSERVATIVE — over-spend imkansız). **DEPLOY GEREKİR (migration).**
2. **marketplace opposite-order leftover (#2) — FALSE-POSITIVE (commit f6e372c):** trade maker
   fiyatından (opposite.price) → maker reserved tam tüketilir, leftover yok; taker change'i post-loop
   isFilled+BUY release'inde + partial-MARKET finalizeMarketOrder'da iade edilir. Yaşam-döngüsü tam.
3. **Schema cluster (#32/#36/#34) (commit 7847d3d):** #32 DeviceToken user User?→User (empty migration,
   pure type fix). #36 required-relation NO ACTION zaten delete-reddediyor (doğru, bug yok) → migration
   gereksiz. #34 Currency enum gated/internal/non-displayed, legal-text doğru → enum-migration ertelendi.
4. **dual-position — KASITLI (bug değil):** Deployment+ActiveMission aktif; Prompt+ActivePrompt gated
   (/v3/prompts kapalı) → "gate & transform" gereği silinmez. Runtime maliyeti yok (gated).
5. **#11 anti-cheat — SERVER ZATEN AUTHORITATIVE:** LFAService.handleAction combo/drop'u server'da
   hesaplıyor (lfa.socket:43); client yalnız action gönderir → **sonuç-forgery imkansız** (en kötü
   vektör kapalı) + replay koruması (±30s) var. Kalan: anti-automation HMAC-signing = iki-taraflı
   hardening projesi (extractable-secret zayıf + iOS+rollout; rate-limit fast-tap gameplay'e aykırı).
   Kritik delik DEĞİL; hardening LFA-LOCKED + iOS koordinasyonu gerektirir.

## KALAN TAIL (audit dokümanında — gelecek oturum)
- **Ekonomi (migration/money-matching):** StoreProduct→UserSubscription cascade (veri kaybı,
  schema onDelete + migration), lfaLeaderboard.bestScore Int→BigInt (migration), marketplace
  opposite-order leftover rezerv + MARKET cleanup, Decimal precision drift, dual position system (mimari).
- **#11 LFA action imzasız** = anti-cheat protokolü PROJESİ (LOCKED LFA core + iOS imza), band-aid YAPILMADI.
- **iOS bug HIGH (~10):** SplashVideo force-unwrap crash, şifre güç politikası yok, leaderboard Monthly
  typo (periodT==), onboarding gizli Activity-tab yönlendirmesi, FirebaseAuth token force-refresh, vb.
- **127 MEDIUM + 218 LOW** — dokunulmadı.

İlişkili: [[Ban-Proof Set Prod'a Deploy Edildi 2026-06-21]], [[Production Deploy Access — SSH]],
[[LFA Mechanics LOCKED]], [[Near to Money Prensibi]].
