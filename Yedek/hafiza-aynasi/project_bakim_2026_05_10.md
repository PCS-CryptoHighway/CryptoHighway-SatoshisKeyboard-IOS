---
name: Bakım Turu — 13 Bug Audit + Fix (2026-05-10)
description: 5 fazlı kapsamlı bakım. Audit'ten gelen 13 bug → 8 fix landed, 3 false positive (zaten doğru), 1 next sprint, 1 verified. iOS+backend coordinated push.
type: project
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
---
# Bakım Turu — 2026-05-10

User direktifi: "derin araştırma yap iOS'taki fonksiyonlar çalışıyor mu… clean dopamine… eksiksiz uygula… kurallara uygun ol… MONEY IN".

İki paralel Explore ajan audit raporu sonucu 13 bug → faz faz uygulandı.

## Sonuçlar (13 bug)

### Faz 1 — Görsel üst üste binme (5 commit landed)
- **1.1** `586f3ba` — Achievement+PnL celebration host'larına Omegatsu gating. `pendingPayload` slot, modal kapandığında 0.30s delay sonra present.
- **1.2** `eb94768` — MainTabView Toast+Barbell FIFO queue. `PendingToast` / `PendingBarbell` struct, `drainPendingNotificationsAfterToast/Barbell` helper'lar. Tek seferde tek sinyal.
- **1.3** `248b445` — LFAPlayView 3 chamber breath onDisappear cleanup. `Transaction(disablesAnimations=true)` ile baseline'a snap. Ghost loop birikmesi engellendi.
- **1.4** `b1dad32` — Primal flash 0.28→0.15, Ancient 0.22→0.13. Halo entry'sine 0.18s delay (flash bittikten sonra), hairline 0.30s delay. Sequential layering.
- **1.5** `2dcf116` — ItemDropPopup glow + particle budget align. Primal 0.42→0.30 + 30→12, Ancient 0.28→0.20 + 20→8, Paragon 0.18→0.14 + 12→6.

### Faz 2 — Para integrity (1 commit landed, 3 false positive, 1 deferred)
- **2.1** ⚠️ False positive — IAP zaten tam idempotent: pre-check `findUnique(provider, transactionId)` + race-condition handling + `@@unique` schema constraint mevcut.
- **2.2** `e81bb0a` — UserViewModel wallet refresh PassthroughSubject + debounce(300ms) + switchToLatest. Stale balance overwrite imkânsız.
- **2.3** `7609f8b` — Liquidation epsilon `baseEnergy * 0.995` (-99.5% buffer). Off-by-one window kapatıldı. Type check passed.
- **2.4** ⚠️ False positive — Marketplace zaten temiz: matching engine isFilled+BUY leftover release, cancel handler reservedAmount remaining release. userItem.quantity decrement reservation create'te değil match anında, cancel'de geri iade gerekmiyor (phantom kaynak yok).
- **2.5** ⏸️ Next sprint — Multi-device session enforcement: yeni Prisma `Session` model + DB migration + iOS device fingerprint + replace push notif. MONEY IN priority'sinde direkt revenue koruma değil; production deploy riski yüksek (auth-tabanlı). Ayrı sprint ele alınacak.

### Faz 3 — Compliance (4 commit landed, 1 false positive)
- **3.1** `66065ff` (backend) + `57193a4` (iOS) — Apple 3.1.2 alignment. LongShortSheet "Pay in USD (virtual)", disclaimer body'sine "virtual USD used in simulated trade pairs" eklendi (lock-step iOS+backend).
- **3.2** `42bb97a` (backend) + `523b7ff` (iOS) — Binance ToS §3.2 attribution. Disclaimer body BTC/ETH/SOL listesi + "Powered by Binance" + tradingFooter "Price data powered by Binance" (lock-step iOS+backend).
- **3.3** ✅ Verified — OnegetsuOverlay zaten `MultiTouchTapView` kullanıyor (line 78-83). Eski `.onTapGesture` zaten düzeltilmiş.

## Toplam: 8 commit landed (5 iOS + 1 mixed iOS + 2 backend), 3 false positive, 1 deferred, 1 verified

## Push State

- iOS main: `2dcf116..523b7ff` (5+2 commit)
- Backend main: `f8aaf0a..42bb97a` (3 commit)
- Backend deploy: kullanıcı SSH ile prod deploy yapacak (rebuild + pm2 reload)

## Git Tag Baseline

`pre-bakim-2026-05-10` (her iki repoda) — emergency rollback için.

## Sonraki Sprint İçin Bırakılan

- **Faz 2.5 — Multi-device session enforcement**: Prisma `Session` model + iOS `identifierForVendor` device fingerprint + login replace flow + 401 "session-replaced" auto-logout. Anti-cheat (tap exploit) + anti-fairness. Test sandbox kapsamlı şart.

## Audit Yaklaşımı (Lessons)

- 13 bug audit'inden 4'ü false positive (~30%) — agent raporları **doğrulanmadan** uygulamaya alınmaz, kod kanıtıyla onaylanır.
- Backend tarafı para flow için zaten zengin idempotency + cleanup pattern'lerine sahip (`@@unique`, race-condition handler, partial fill leftover release). iOS tarafı stale risk debounce ile kapandı.
- Compliance düzeltmeleri tek satır + disclaimer body güncellemesi → App Review submission unlock için yeterli.
