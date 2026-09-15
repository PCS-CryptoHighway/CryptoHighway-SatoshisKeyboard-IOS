---
name: merchant-zone-overhaul-2026-07-16
description: "Marketplace cold-start + Merchant Zone tam elden geçirme: vendor likidite (caravan_trader), liste aggregate, sort/gameId/limit fix zinciri, item içerik cilası — hepsi canlı"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

**MARKETPLACE COLD-START ÇÖZÜMÜ (2026-07-16, prod'da CANLI):** Terminal order book P2P → oyuncu yokken Buy tarafı boştu. **`scripts/seed-vendor-liquidity.ts`**: sistem hesabı `system_caravan_trader` (username caravan_trader, isBot=true, provider SYSTEM) 24 ITEM/GOLD pair'ine kademeli LIMIT SELL koyar (12 adet/pair: 3@P, 4@P×1.06, 5@P×1.15). Fiyat haritası script içinde (FireMaster 35, Omegatsu 90, KEYBOARD 30, ITM'ler 6-25). **P1X-kote pair'ler BİLİNÇLİ atlanır** (vendor GOLD satmaz — IAP gold paketlerini baltalamamak, MONEY IN). Vendor YALNIZ satar → para basma riski yok. Script idempotent (önce TÜM açık emirleri iptal eder — dikkat: kullanıcı emirleri dahil!); stok bitince yeniden çalıştırılır: `npx tsx scripts/seed-vendor-liquidity.ts` (DRY_RUN=1 önizleme). Mayıs'tan kalma 2 price=NULL MARKET emri (matching'de `opposite.price!` çökme mayını) temizlendi. Kanıt: kullanıcı 3× OmegatsuMaster@90 satın aldı, stok 12→9 düştü.

**MERCHANT ZONE FIX ZİNCİRİ (5 backend commit, hepsi canlı — son: 0fea907):**
1. **Aggregate liste** (6871392): `listStoreItem` proxy'si emir-başına satır döndürüyordu (vendor 3 kademe = 3 tekrar satır) → item başına TEK satır (en ucuz ask + SUM remainingQty, PARTIAL dahil); response'a `itemCode` eklendi.
2. **sort+gameId parametreleri** (49b595d): proxy `req.query`'den hiç okumuyordu — sıralama okları ve oyun sekmeleri HİÇ çalışmamıştı.
3. **Tolerant şema** (8224c15 + route 6a75870): çekirdek `listItemRequestSchema` sort'u `alan:asc` formatına zorlar → iOS'un istekleri route-level validator'da 400'e düşüyordu. `listStoreItemsRequestSchema` (store.item.schema.ts): sort düz string + gameId optional. **Route validator'ı da değiştirmeyi unutma** — controller'daki parse yetmez.
4. **Sort format** (4e7fcf8): iOS `sort=price:asc|desc` gönderir (StoreItemsService.swift "price:\(sort)" sarar) — `endsWith('desc')` ile iki format da kabul.
5. **Tam liste** (a581bbf+0fea907): proxy cursor pagination desteklemez (cursor:null) + iOS limit=10 → 24 item'ın 10'u görünüyordu. take=100 sabit (katalog küçük).

**ITEM İÇERİK CİLASI (`scripts/polish-item-content.ts`, 22 item güncellendi):** placehold.co imageUrl'ler → '' (boş; iOS ItemIcon item-default pixel fallback gösterir); tüm taslak/şaka TR açıklamalar → profesyonel EN (mekanik metinleri birebir çeviri; ITM'lere isim-ruhunu koruyan lore). iOS tarafı (49238de, build 79'da): StoreItem modeline optional `itemCode`; ItemView + OpenMerchant ham KFImage → ItemIcon.

**DEPLOY NOTU:** nohup zincirindeki `pm2 restart` adımı 2 kez sessizce çalışmadı (build bitti, restart olmadı) — deploy sonrası `pm2 ls` uptime kontrol et, gerekirse elle `pm2 restart ecosystem.config.js`. Ayrıca tsc hata çıktısı `| grep | head` pipeline'ında exit code yutuluyor — commit ÖNCESİ `grep -cE "error TS"` ile doğrula (2 kez bozuk commit push'landı, follow-up'la düzeltildi).

**KALAN İŞLER:** GOLD/P1X + ITM_001/P1X pair'leri bilinçli boş (GOLD kaynağı: IAP + LFA drop). Vendor stok tazeleme manuel (post-launch: cron adayı). Eski `bootstrap-market.ts`/`setup-trading-bots.ts` scriptleri ESKİ model adlarıyla (marketOrder/tradePair) bayat — TradingBot şeması var ama motor yok (post-launch). Kullanıcı archive 1.2(79) → TestFlight bekliyor.

**FAZ-0 TAMAMLANDI (2026-07-17, backend 5715149 + iOS 33edfdb, CANLI DOĞRULANDI):** EconomyService.applyMutation fasadı (P1X-satılmaz 422 + EconomyMutation idempotency; testler tests/faz0 6/6) + FeatureFlag (Redis 60s, deterministik rollout, 6 faz flag'i seed'li-kapalı, GET /config/flags) + ilk-parti analytics (POST /analytics/events → BullMQ → AnalyticsWorker; smoke: 202 → DB insert OK) + Experiment A/B (deterministik hash atama) + UserSegment/KPI cron (04:00 UTC) + MineRift usdMultiplier .max(10). iOS: RemoteConfigManager/AnalyticsManager/ExperimentManager + olay kancaları. DİKKAT: tam jest suite'te 23 legacy kırmızı suite ÖN-VAR (stash-diff kanıtlı, benim değil) — hijyen borcu. .env.test DATABASE_URL lokal kullanıcıya patch'li tutulmalı. App Privacy: ilk-parti analytics eklendiği için submission'da "Usage Data (linked)" beyanı + privacy policy güncellemesi GEREKLİ.
