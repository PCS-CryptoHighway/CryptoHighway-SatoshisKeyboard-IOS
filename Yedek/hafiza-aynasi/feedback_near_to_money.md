---
name: Near to Money — Öncelik Prensibi
description: "You want to get rich, go near to money." Her iş için: paraya yakınlık testi. Paywall/IAP/StoreKit/purchase > compliance > polish.
type: feedback
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı (The Reader) 2026-04-23'te prensip verdi: **"You want to get rich, go near to money."**

**Yakınlık haritası (öncelik sırası):**

**Tier 1 — Para tam orada (directly handles $):**
- StoreKit ürün tanımları (`.storekit` dosyaları, ASC ürünler)
- Purchase/Paywall screen (user "buy" tuşuna basar)
- IAPManager.swift (client-side satın alma flow)
- Apple adapter + JWS verification (backend money gate, fraud koruması)
- App Store Server Notifications V2 webhook (subscription recurring revenue)
- Refund service (money flowing out — kontrol et)

**Tier 2 — Paranın gate'i (money blocker):**
- Compliance (Apple onayı yoksa revenue yok): Privacy policy URL, ATT, age rating, account deletion
- Terminology leaks that block review (Blocker 1-11)
- Non-LFA UI hide (review surface küçült)

**Tier 3 — Paranın ekonomisini besleyen (conversion-driving):**
- Onegetsu 1M P1X gate → yetmediğinde Purchase yönlendirme
- Daily reward UX (retention → LTV)
- Leaderboard drop rewards (engagement → session length)
- First-purchase onboarding (conversion rate)

**Tier 4 — Uzak (nice-to-have):**
- Password log fix (security hygiene, paraya uzak)
- Sair polish, animasyon, tutorial redesign
- Tooling/debugging/refactor

**How to apply:**
- Bir iş önerirken **tier'ını belirt**: "Bu Tier 2 — compliance gate, para-yakın."
- Öncelik sorgulandığında Tier 1 hep önce.
- Tier 4 Tier 1 biterken girmez.
- Her hafta review: "Bu hafta Tier 1 dokundum mu?"

**Why:** Asistan kolay (küçük, temiz, risk-az) işlere kaçabilir — hide tab, password log, comment update. Kullanıcı büyük risk alıyor (para geliyor veya gelmiyor), asistan da büyük leverage işe odaklanmalı. Yakınlık prensibi = revenue-first discipline.

---

## Ek (2026-04-23): Flow + Middle Position

Kullanıcı prensibi derinleştirdi: **"Identify ways which money is MOVING. Put yourself in the middle."**

Sadece paraya yakın olmak yetmez — paranın **aktığı path**'te olmak lazım. Static "nerede para" yerine dinamik "para NASIL hareket ediyor, ben hangi node'dayım?"

**Bu app'te para akış haritası:**
- Flow 1: User bank → Apple → apple.adapter.ts (JWS) → purchase.service.ts → memoryCore P1X credit
- Flow 2: Apple billing (recurring) → v3-apple/webhook → subscription.service.ts → user grant
- Flow 3: Onegetsu 1M P1X withdraw → Purchase screen → Flow 1 tetikleme (demand gen)
- Flow 4: Refund/chargeback → refund.service.ts → balance / suspension

**Middleman node'lar = Tier 0 (Tier 1'den de üstün):**
Asistan'ın pozisyonu bu node'larda OLMALI. Bu node'lardan biri broken ise, üzerinde başka Tier 1 iş yapmak anlamsız çünkü para kayıpla/fraud'la akar.

**Uygulama:**
- Her ticket için sor: "Bu hangi Flow'u etkiliyor, hangi middleman node'da?"
- Broken middleman = FAZ 0 (her şeyin öncesi).
- Refactor/polish bile bir middleman node'u güçlendiriyor mu diye sorulur.
