---
name: project-doctrine-orders
description: Doctrine Orders — topluluk-aidiyet mekaniği (kuşanılan doktrin=Order; haftalık Convergence per-capita). Faz 1 LANDED prod karanlık + iOS; Faz 2/3 bekliyor
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-21T07:28:28.623Z
---

**Doctrine Orders — topluluk-aidiyet mekaniği, Faz 1 LANDED (2026-07-21)** — kullanıcı direktifi "insanların bağ kuracağı, winner-community hissi." Tasarım: kuşanılan doktrin (BUSHIDO/TEMPEST/TETSU) = ait olunan **Order**; Ryu etkisini SOSYAL kimliğe çevirir ("binlerce Stormborn tek nefes"). Backend `5a8a299` PROD karanlık (health 200, /orders/standings 401), iOS `8bdeecd` build exit 0. Flag: `ORDERS_ENABLED` (PHASE_FLAG_SEED'e eklendi).

**Çekirdek guardrail'ler:** Order **SERVER-AUTHORITATIVE** (sahip olunan identity item'larından türer: BUSHIDO_/TEMPEST_/TETSU_ prefix dominant, leaderboard identity deseni — client-trusted DEĞİL). Katkı yalnız **GAMEPLAY** (para değil → pay-to-win yok). **Chat/UGC YOK** (moderasyon-free, ban-proof — sosyal-kanıt sunucu-üretimli). LFA-freeze'e temas yok (yalnız metric event okur). Aidiyet **KAZANILIR** (item yoksa Order yok). Per-capita normalize (azınlık doktrin cezalanmaz).

**Backend (`src/features/orders/orders.service.ts`):**
- `resolveUserOrder` — dominant owned identity line (5dk in-memory cache; `__resetOrderCache` test helper).
- `tickOrderContribution(userId, metric, now)` — FIRE-AND-FORGET; flag gate; `ORDER_POINTS` (OMEGATSU 1/LFA_DROP 2/TRADE 2/BOUT 2); cap YOK (kolektif; ödül Faz 3 capped); upsert increment. Hook'lar: lfa.socket + market.deployment + fightarena (tickEventScore yanı).
- `getOrderStandings` — haftalık (weekKey=Pazartesi-UTC): groupBy order → toplam+üye+**perCapita**; sort perCapita desc (Convergence lideri); me{order,points,rank}.
- Şema `OrderContribution` (`@@unique[order,weekKey,userId]`; total/üye/rank tek tablodan türer; "order" SQL-reserved → migration'da tırnaklı `20260721050000_doctrine_orders`).
- Route GET /orders/standings. Tests `tests/community/orders.test.ts` 3/3; faz0-5+community **92/92**.

**iOS (`OrderHubView` + `OrdersService`/`OrdersViewModel`, router `.orderHub`, SideMenu Try-Train "Orders"):** "aidiyet salonu" — StarfieldBackdrop (senin doktrin accent'in) + "YOU ARE ONE OF THE STORMBORN" + doktrin sözü; **THE CONVERGENCE** (3 Order per-capita bar, kendi Order'ın glow+YOU rozeti); senin katkın+rank ("Every chain feeds the Stormborn. You are not alone."); Order yoksa "Earn a doctrine to join." `order.lowercased()→IdentitySet` accent/title/doctrineLine. Gated `ordersVM.available`.

**Faz 2 LANDED (2026-07-21)** — Order Feed + Vanguard. Backend `5e5b1f6` (prod karanlık) + iOS `36fd18f` (build exit 0).
- `OrderFeedEvent` şema (migration `20260721060000_order_feed`): sunucu-üretimli sosyal-kanıt (kullanıcı metni YOK → moderasyon-free); username denormalize; retention son 3 gün + limit 25. `recordOrderFeedEvent` fire-and-forget.
- Tetikleyiciler `lfa.socket`'te **LFA-freeze'e temas ETMEDEN** (yalnız zaten elde olan `omegatsuPayload` OKUNUR): büyük chain (`currentChainCount≥100`) + nadir drop (dropTier `Primal`/`Ancient`). dropTier değerleri: Primal/Ancient/Paragon/Normal/Basic/None.
- `getOrderStandings`'e `feed` (senin Order'ın son anları) + `vanguard` (bu hafta top-3 katkıcı, isMe) eklendi.
- iOS OrderHubView: VANGUARD bölümü (crown/shield, isMe) + "[STORMBORN] · LIVE" feed (yeşil canlı nokta + üye+label+relative time). Tests 4/4.

**Faz 3 LANDED (2026-07-21)** — Convergence settlement + zafer seremonisi. Backend `787e2dc` (prod karanlık, health 200) + iOS `5994c6f` (build exit 0).
- `OrderConvergenceResult` şema (migration `20260721070000`; `weekKey @unique` → hafta bir kez settle, atomik rezervasyon).
- `settleConvergence` — kazanan PER-CAPITA lideri; katkı yapan üyelere **capped Gold** (`WINNING_MEMBER_GOLD=250`, applyMutation kind `ORDER_REWARD` source GAMEPLAY, idempotencyKey `order:settle:<weekKey>:<userId>`). Katkı yoksa NONE. **Prestij/seremoni asıl ödül, Gold küçük token → faucet bounded.**
- `settleDueConvergences` cron (`15 2 * * *`, jobs [15]) — tamamlanmış+settle-edilmemiş haftalar.
- `getOrderStandings.lastWin` (Order'ın en son kazandığı hafta) → client tetiği. `computeOrderTotals` helper (standings+settlement paylaşır). Economy kind `ORDER_REWARD`.
- iOS `OrdersViewModel.checkVictory`: lastWin + `@AppStorage orderWinCelebrated`!=weekKey → achievement host milestone seremonisi (**kendi doktrin davulun** worn.sting + heavy + 5s), doktrin renginde, "◇ THE STORMBORN RISE ◇", "You carried the collective — you were never alone."
- Tests 5/5 (settlement idempotent + per-capita kazanan + lastWin); faz0-5+community **94/94**.

**Activity presence card LANDED (2026-07-21)** — iOS `bda1918` (build exit 0, backend değişmedi). `NewComponents/Activity/OrderPresenceCard.swift` — ActivityView'de QuestStrip altı kompakt kart: "YOU · THE STORMBORN" + Convergence pozisyonu (#N) + katkın + canlı feed teaser'ı; tap → Order Hub. **Self-gating** (available:false/Order yok → sıfır iz; belonger'lara özel). Aidiyetin HER GÜN görünürlüğü ("presence" bağı).

**Katkı momentum chip'i LANDED (2026-07-21)** — iOS `9e88cb4` (build exit 0, backend değişmedi). `Components/Animations/OrderContributionToastHost.swift` (MainTabView leaf host, .bottom overlay). **LFA'ya SIFIR temas**: client'ın zaten aldığı `RealTimeCenter.shared.service.lfaOmegatsuResults` WS event'i gözlemlenir, katkı client-side hesaplanır (server ORDER_POINTS aynası: omegatsu +1, `result.drop != nil` → +2). **DEBOUNCE'lu** ("ORDER +N" birikim, 2s sessizlikte fade → per-action spam DEĞİL). Kendi doktrin accent'i, tab bar üstü, non-blocking, self-gating (Order yoksa sıfır iz). repeatForever YOK.

**Order Crest LANDED (2026-07-21)** — kazanılan zafer onuru. Backend `4353a8e` (prod, migration `20260721080000_user_order_crest`) + iOS `0b1b0f2` (build exit 0). `UserOrderCrest` (`@@unique[userId,weekKey]` idempotent); settlement kazanan üyeye Gold ile birlikte upsert (satılmaz; brandGold-kazanılan). `getOrderStandings.crests` (toplam). iOS OrderHubView hero'da "N CREST(S) WON" prestij rozeti (shield, doktrin accent); zafer seremonisi "a Crest is yours" anar. Tests 5/5.

**✅ Doctrine Orders TAM (Faz 1+2+3 + presence + katkı chip + Crest)** — aidiyet çekirdeği + canlı his + duygusal zirve + günlük görünürlük + anlık momentum + kazanılan prestij. Hepsi karanlık, server-authoritative, gameplay-only, chat'siz, LFA-freeze korundu; P1X yok, Gold capped, Crest satılmaz. **AÇILIŞ: `ORDERS_ENABLED` flag.**

**"joined the Order" feed LANDED (2026-07-21)** — backend `ea70beb` + iOS `b6d8066`. `OrderMembership` (`@unique userId`, migration `20260721090000`) ilk katkıda oluşur → JOIN feed'i BİR kez ("Aya · joined the Stormborn"; spam/switch-farm yok). `resolveUserOrderState` order+joined cache'ler (membership sorgusu cache-miss'te bir kez, per-tick sorgu yok). `orderPeople` helper. iOS feed/presence JOIN ikonu `person.badge.plus`. Tests 6/6; faz0-5+community 95/95.

**🎉 Doctrine Orders TAMAMEN BİTTİ** — hiçbir opsiyonel madde kalmadı. Aidiyet motoru: Order türetme + Convergence + Feed/Vanguard + katkı chip + presence card + settlement/zafer/Gold/Crest + leaderboard crest badge + takvim entegrasyonu + joined karşılama. Her temas noktasında, chat'siz (ban-proof), gameplay-only (pay-to-win yok), server-authoritative, LFA-freeze korundu, P1X yok. 9 migration, 95/95 test, hepsi prod karanlık.

**Convergence takvim entegrasyonu LANDED (2026-07-21)** — backend `9ea9824` + iOS `24f6c8e`. `getEventCalendar` ORDERS+EVENTS birlikte açıksa **sentetik "THE CONVERGENCE"** ACTIVE COMMUNITY_GOAL girişi enjekte eder (LiveEvent satırı YÖNETMEZ; startsAt=hafta Pazartesi-UTC, endsAt=+7gün → hafta-sonu geri sayımı; `code='convergence'`). iOS LiveEventCalendarView tap: `convergence` → `pushOrderHub` (event detay değil). Bayrak eşleşmesi doğal (takvim=EVENTS gate, giriş=ORDERS gate). `utcWeekKey` orders.service'ten (tek yön import, circular yok). faz4 6/6.

**Leaderboard Crest badge LANDED (2026-07-21)** — backend `04768be` + iOS `81e9891`. LFA leaderboard enrichment'ına `orderCrests` (identity/VIP badge'leriyle AYNI sayfa-boyutlu desen; GLOBAL ORDERS_ENABLED gate; **SKORA SIFIR ETKİ**; `delete r._userId` privacy). iOS RankUserScore isim yanında shield+sayı (doktrin accent/brandGold). Kolektif zaferlerin sosyal-kanıtı liderlik tablosunda görünür.

**AÇILIŞ el kararı:** `ORDERS_ENABLED` flag (identity item'ı olan oyuncular büyüdükçe Order'lar dolar — aspirational; erken az). Bkz [[project-faz4-live-events]] (COMMUNITY_GOAL), [[glossary_lfa]], identity lines.
