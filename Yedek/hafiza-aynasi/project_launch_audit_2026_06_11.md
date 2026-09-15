---
name: Launch Readiness Audit (2026-06-11)
description: 3 paralel Explore audit'i (iOS + Backend + MONEY IN). 9 BLOCKER landed. User task'lar deploy öncesi gerekli.
type: project
originSessionId: cce36ec3-e060-4143-ac57-4a307ccc4444
---
# Launch Readiness Audit — 2026-06-11

LFA UX polish landed (commit `0826575`). User direktifi: "derin araştırma yap eksigimiz varsa tamamlayalim kurallara uygun yayinlayalim artik odaklan MONEY IN" → 3 paralel Explore agent başlatıldı.

## Audit Sonuçları

### iOS — 5 BLOCKER + 6 WARNING (hepsi landed)
- BLOCKER 1: `aps-environment` development→**production** (entitlements)
- BLOCKER 2: `NSUserNotificationsUsageDescription` Info.plist'ten kaldırıldı (deprecated, runtime UNUserNotificationCenter zaten kullanılıyor)
- BLOCKER 3: `AppleSignInDelegate.presentationAnchor()` fatalError → graceful fallback
- BLOCKER 4: `AuthViewModel.signInWithGoogle()` fatalError → friendly error + return false
- BLOCKER 5: `randomNonceString()` SecRandomCopyBytes fatalError → `UInt8.random` fallback
- WARNING (covered): `OrderViewModel.createOrder` 5 print → `#if DEBUG` guard

Commit: `d386c8a` "fix(launch): App Review blocker'larını gider"
Build: BUILD SUCCEEDED

### Backend — 4 BLOCKER + 10 WARNING (BLOCKER'lar landed)
- BLOCKER 1: Helmet middleware + `app.disable('x-powered-by')` eklendi
- BLOCKER 2: `SWAGGER_PASSWORD` production'da boot-fail throw (default 'changeme' artık prod'da kullanılamaz)
- BLOCKER 3: `ADMIN_API_SECRET` env unset → generic 401 'Unauthorized' (internal config expose temizlendi)
- BLOCKER 4: `.env.example` create + `.gitignore` exception (`!.env.example`)

Commit: `a63e227` "fix(security): launch BLOCKER'larını gider"
Type-check: tsc --noEmit clean

### MONEY IN — Health 79%, Apple compliance CONDITIONAL PASS
- Tier 1 (StoreKit/IAP): 85% — atomic flow, idempotency, unfinished retry robust
- Tier 2 (Compliance gate): 95% — disclaimer Apple 3.1.5 compliant
- Tier 3 (Conversion): 70% — signup→purchase 4-5 ekran friction
- Tier 6 (Pricing): 100% — 8 product (4 sub + 3 gold + 1 starter)
- Tier 7 (Apple 3.1): 100% — restore, auto-renew disclosure, no real money/trading

## Bakım Audit Sonuçları (Madde 4, 2 paralel Explore)

13 bug 2026-05-10 bakım:
- Faz 1 (görsel): 5/5 LANDED (1.4 PARTIAL = sadece kod hijyeni, functional değil)
- Faz 2 (para): 2.1/2.2/2.3 LANDED, 2.4 PARTIAL (runtime test öneriliyor), 2.5 DEFERRED (audit "düşük risk")
- Faz 3 (compliance): 3/3 LANDED

## Memory Düzeltmeleri (Eski yanlış kayıtlar)

1. **Subscription tier grant ÇÖZÜLDÜ:** `project_launch_decisions_2026_04_23.md` "subscription tier grant tablosu user dolduracak blocker" → ARTIK YANLIŞ. `src/features/subscription/grant/tier-grant.config.ts` 4 tier + Starter Pack tam dolu.
2. **LFA_ONLY_LAUNCH gerçek davranışı:** `project_launch_decisions_2026_04_23.md` "P2P silinecek" → kod SILMEDİ, gate edildi. `src/app.ts:138` `if (!LFA_ONLY_LAUNCH)` gate'i ile `/offers`, `/trades`, `/v3/exchange` mount edilmiyor. Marketplace ve processing-queue ALWAYS-ON (Plan §60 PASS 15, Pro tab aktif).
3. **Privacy Policy iOS sheet VAR:** `PrivacyPolicySheet.swift` (PCS YAZILIM ORGANIZASYON LTD. ŞTİ.) — ama App Store Connect form'una **public URL** girilmesi şart, `cryptohighway.app/privacy` 404 döner.

## User Task'lar (BLOCKER — code'da çözülemez)

| Task | Neden | Aksiyon |
|---|---|---|
| `.env` credential rotation | SMTP_PASS + MINERIFT_API_KEY repo geçmişinde exposed | Yeni şifreler üret + `.env`'i ssh ile prod'a kopyala + git history audit |
| Privacy Policy URL hosting | App Store Connect form field zorunlu | `https://cryptohighway.app/privacy` static page host et (iOS sheet metnini export edebilirsin) |
| Push notification production cert | `aps-environment=production` artık ASC'de prod cert + APN keys gerektirir | Apple Dev Portal → Certificates → APNs Production Key |
| TestFlight build upload | Xcode Archive | Xcode → Product → Archive → Distribute → App Store Connect |
| Apple Review demo account | Reviewer login için pre-seeded account (Basic tier + 3K Gold) | dev seed script ile create + ASC submission form'una credentials |
| MONEY IN integration test | Gold tier `caravanTopupsVM.buyItem()` ↔ StoreKit product ID mapping | Sandbox StoreKit ile her tier satın al, backend log'la verify |

## Yayın Durumu

iOS: 2 commit ahead of origin/main (`0826575` LFA polish, `d386c8a` App Review fixes)
Server: 1 commit ahead of origin/main (`a63e227` security launch fixes)
Push gerekmiyor henüz — deploy + TestFlight upload öncesi user kararı.

## Deferred (Post-launch)

- Faz 2.5 multi-device session enforcement (Prisma Session model + iOS device fingerprint)
- Backend: endpoint-specific rate limit (login, IAP, marketplace) — şu an global 300 req/min
- Backend: server.ts SIGTERM graceful shutdown handler
- console.log → logger migration (162 call site)
- LaunchScreen branding (storyboard minimal)
- StoreKit subscription localizations (4 tier × 2 locale)
