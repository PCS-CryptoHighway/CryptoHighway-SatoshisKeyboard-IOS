---
name: project-faz2-rewarded-ads
description: FAZ-2 rewarded ads backend LANDED (prod karanlık) — placement-aware SSV; iOS skeleton + kullanıcının AdMob SDK/hesap/consent adımı bekliyor
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-20T20:49:17.660Z
---

**FAZ-2 rewarded ads — backend LANDED (2026-07-20)** — master plan [[selam-snug-tower]] §97-106. Commit `146d494` PROD'DA (karanlık), health 200 doğrulandı.

**Backend (`src/features/caravan/ad-reward/caravan.ad-reward.service.ts`):** Mevcut AdMob SSV altyapısı (imza doğrulama + idempotency + reward cap) tek generic P1X ödülüydü → placement sistemi eklendi.
- `AD_PLACEMENTS` **kod-sabit config, ŞEMA DEĞİŞİKLİĞİ YOK**: `daily_wheel` (200 Gold, cap 1) + `reward_double` (100 Gold, cap 5, subscriberSuppressed) currency; `forge_boost`/`lfa_revive`/`energy_refill` gameplay-only (rewardGold 0).
- **custom_data sözleşmesi**: `userId:placement`. Kolonsuz = eski generic P1X yolu (geriye-uyum korunur). Placement sözdizimi VAR ama kod tanınmıyor → **no-op** (generic P1X mint'e DÜŞMEZ — güvenlik).
- Ödül `applyMutation` (kind AD_REWARD / source AD_SSV): idempotent (`ad:<tx>`) + P1X-satılmaz invariant otomatik. Currency → Gold basar (P1X ASLA). Gameplay-only → 0 Gold ama cap/idempotency kaydı (oyun-içi etki client SDK callback'inde, server-grant değil).
- Günlük cap = EconomyMutation UTC-gün sayımı (source AD_SSV + refId placement). Abone-suppress = ACTIVE UserSubscription (expiresAt null|future).
- Tests `tests/faz2/ad-reward-placement.test.ts` 9/9; faz0+faz1+faz2 62/62.

**KARANLIK**: placement'lar yalnız iOS `userId:placement` gönderince aktif; şu an hiçbir iOS client göndermiyor → generic yol da dormant (kimse bare-userId göndermiyorsa).

**KULLANICI el kararı / adımı (aktivasyon):**
1. Gerçek AdMob hesabı + ad unit ID'leri + SSV callback URL kaydı (AdMob console).
2. iOS'a GoogleMobileAds SDK (SPM) + ATT/UMP consent akışı — Claude Code bunu bağlayamaz (hesap/governance adımı).
3. iOS RewardedAdManager `userId:placement` custom_data'yı ad request'e yazar; SDK reward callback'i gameplay-only placement'ların oyun-içi etkisini uygular.

**iOS skeleton LANDED (2026-07-20)** — commit `3351753` (`feat/simulated-framing-compliance`), iPhone Air simülatör build exit 0. **GoogleMobileAds SDK PROJEDE YOK** → mimari protokol+stub (SDK olmadan derlenir). `CryptoHighway/Service/Ads/`:
- `RewardedPlacement.swift` — backend AD_PLACEMENTS aynası; SSV custom_data `userId:<rawValue>`; RDL accent token; sahte-değer/kıtlık YOK.
- `RewardedAdLoader.swift` — SDK-agnostik protokol + `RewardedAdOutcome` + `StubRewardedAdLoader` (hep .unavailable). Gerçek SDK adaptörü doküman başlığında (`customRewardString = custom_data`).
- `RewardedAdManager.swift` (`@MainActor .shared`) — flag+loader'a göre `readyShopPlacements`; `present()` userId'yi Firebase'den alır, custom_data kurar; `.rewarded` → `playEnhanced(.win)`+haptic + onReward (`userVM.refreshAfterAction()` bakiye tazeleme). Ödül SUNUCU-otoriter, istemci Gold basmaz.
- `RewardedAdsRail.swift` — OFFERS rayının RDL dilinde opt-in "FREE GOLD" kartları; hazır placement yoksa hiçbir şey render etmez.
- `CaravanSection.swift` — offersMiniRail altına `RewardedAdsRail()` tek satır.

**iOS aktivasyonu (kullanıcı adımı):** GoogleMobileAds SPM + `GADRewardedAd` adaptörü (`RewardedAdManager.shared.loader`'a tak) + ATT/UMP consent + `REWARDED_ADS_ENABLED` flag açılışı. Karanlık: flag kapalı + stub → sıfır iz.

**iOS DİKKAT:** `RemoteConfigManager` ve `AnalyticsManager` `@MainActor` — bunları çağıran yeni sınıflar da `@MainActor` olmalı, loader completion'ı `Task { @MainActor in }` ile taşınır. `RemoteConfigManager.shared.isEnabled("FLAG")` client-gate infra HAZIR (bilinmeyen flag=false) ama codebase precedent'i server-gated (boş response=gizle).

Sonraki FAZ: FAZ-3 Highway Pass (master plan sırası).
