---
name: project-offers-rail-depth
description: "Offers Rail derinliği (FAZ-1 offer-engine tam sürüm) landed — segment kişiselleştirme + anchor-pricing; backend prod'da karanlık, iOS telefonda"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-20T20:12:49.133Z
---

**Offers Rail derinliği LANDED (2026-07-20)** — master plan [[selam-snug-tower]] FAZ-1 offer-engine tam sürümü (v1'de `requiresNoPurchase` tekildi). Backend `186ee01` PROD'DA (karanlık), iOS `2659235` telefonda.

**Şema değişikliği YOK** — mevcut `OfferTemplate.segmentJson`/`payloadJson` JSON alanları kullanıldı (migration yok → güvenli deploy, dist rsync).

**Backend (`src/features/offer-engine/offer-engine.service.ts`):**
- Segment kuralları (hepsi AND, `passesSegment()`): `requiresNoPurchase` (first-purchase) + `requiresPurchase` (payer cross-sell) + `minLifetimeSpendUsd` (spend-tier, UserSegment.lifetimeSpendUsd) + `minAccountAgeDays` (User.createdAt olgunluk gate). Sinyaller rail başında TEK toplama (Promise.all purchase+user).
- **GUARDRAIL #6 üstte kalır:** `spendVelocityFlag` suppress segment kurallarını EZER (savunmasız asla hedeflenmez — test'li).
- Anchor: `payloadJson.anchorGold`/`anchorLabel` servis üzerinden birebir taşınır (servis payload'a dokunmaz).
- Tests `tests/faz1/offer-rail.test.ts`: 13/13 (segment ×4 + anchor + suppress-ezer). faz0+faz1 29/29. DİKKAT: Purchase.transactionId @unique DEĞİL → test'te upsert değil create+catch.

**iOS (`StoreOffersService` + `CaravanSection`):** RailOfferPayloadDTO'ya anchorGold/anchorLabel; offerCard opsiyonel anchor değer satırı (title/line altı, accent 0.6 mono "Content value: 12K Gold"); serverOfferCard payload.anchorGold>0 ise render.

**Seed (`scripts/seed-offer-templates.ts`):** starter_pack/starter_099'a anchor + yeni `gold_loyalty` (requiresPurchase+minAccountAgeDays payer cross-sell); hepsi active:false (karanlık). **anchor değerleri TEMSİLİ** — açılıştan önce gerçek à-la-carte SKU toplamı + Omnibus 30-gün ile DOĞRULANMALI (sahte değer = §1.5 aldatıcı pazarlama). Prod'da seed'lendi (karanlık).

**AÇILIŞ el kararı (kullanıcı):** OFFERS_ENABLED flag + template.active=true + `redis-cli del feature-flags:all` + anchor değerlerini gerçekle güncelle. Sonraki FAZ: FAZ-2 rewarded ads ya da FAZ-3 Highway Pass (master plan sırası).
