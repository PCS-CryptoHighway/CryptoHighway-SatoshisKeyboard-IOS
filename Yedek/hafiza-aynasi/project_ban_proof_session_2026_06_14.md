---
name: ban-proof-launch-session-2026-06-14
description: "Seçenek 2 (Pro tab kalır + SIMULATED kurşungeçirmez çerçeve) seçildi. Landed iOS/backend değişiklikleri + canlı-kod ile doğrulanmış gerçek durum + kalan user-task'lar."
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

# Ban-Proof Launch — 2026-06-14

Kullanıcı direktifi: "ban yememeye karar verdim, kurallara uygun gerçek bir oyun, bir şey geçiştirme, temelden uca." 3 paralel Explore audit + ~30 hedefli canlı-kod doğrulaması yapıldı. Plan: `~/.claude/plans/continue-nifty-pnueli.md`.

## Stratejik karar: SEÇENEK 2
Pro tab (CryptoView — TradingView chart + LONG/SHORT + leverage + liquidation + USD pair) launch'ta **aynen kalır**; ban riski ubiquitous "SIMULATED/virtual" çerçeveleme ile düşürülür. (Seçenek 1 "oyunlaştır" + Seçenek 3 "LFA-only v1.0" sunuldu, kullanıcı reddetti.)

## LANDED + COMMITTED — 2 branch, push YOK
- Backend branch `fix/ban-proof-leak-hygiene` (`3fa7d0c`): close/editOrder HTTP sanitize + `sanitize-side.ts` `remapSideForClient` → 8 WS publish (deployment.service ×4 + activeMission.service ×4) + `trade_position_opened` notification side remap. **WS field-shape korundu** (sadece side; worker pattern'i). tsc 0 hata.
- iOS branch `feat/simulated-framing-compliance` (`400dbef`, 9 dosya): paywall Terms/Privacy + Pro tab watermark/interstitial/hero-rozet + LongShort/Leverage/TpSl footer + PositionsCard "SIM" + Terminal sanal-pazar disclaimer + SelectPairSheet debug text kaldırıldı. swiftc-parse + brace OK (tam Xcode build = user Cmd+B).
- **SIWA kararı:** custom button (Apple logolu, Google ile eşit prominans) 4.8'i karşılıyor → değiştirilmedi; reddedilirse native'e çevir.
- **Exhaustive tarama false-positive'leri elendi:** addOrderHandler sadece `{positionId}` dönüyor (leak yok); PrivacyInfo.xcprivacy var; kamera/foto kullanımı yok.

### Round 3 (2. exhaustive sweep — kullanıcı "atladın mı?" baskısı 3. kez haklı çıktı)
- Backend `274c8f2`: `mission.controller` getSignalPositions strip internal + ATTACK/REINFORCE→LONG/SHORT (/intel HER ZAMAN açık, gerçek leak'ti); `schema.prisma` ExchangeOrder `seller onDelete:Cascade` + `buyer onDelete:SetNull`.
- iOS `72fd9b1`: OrdersCard/TradesCard "SIM" rozeti + CryptoView uPNL "· sim" + TerminalValueCard "SIMULATED".
- **ExchangeOrder = şemadaki TEK eksik onDelete** (50+ ilişki kontrol edildi). Account deletion (5.1.1v) FK-fail riski; ama exchange `!LFA_ONLY_LAUNCH` gated → LFA_ONLY=true ise launch'ta latent. **Migration ŞART** (aşağıda).
- Agent abartısı düzeltildi: orphan $199.99 item IAP'ları .storekit'te (ASC-synced, lokal test config) → hard blocker değil, ASC-side temizlik. PnL kartları "container footer kapsıyor" varsayımım eksikti → kartlara da SIM eklendi.

### Round 4-5 (iOS sim-framing %100 + MONEY-IN para yolu correctness)
- iOS sim-framing tamamlandı: OrdersCard/TradesCard/uPNL/TerminalValueCard/TerminalCashCardInfo/Wallet realize sheet/ApplySignalSheet işaretli (Market.swift + PnlAnalysisView zaten footer'lı). iOS branch commit'leri: `72fd9b1`, `549a268`, `6bf4762`.
- **MONEY-IN fraud fix (`6e9e7c8`):** `purchase.service` + `subscription-purchase.service` artık `validationResult.productId` ↔ `providerProductId` eşleştiriyor → ucuz gerçek makbuzla pahalı tier/topup grant'i ENGELLENDİ. (Doğrulandı: önceden hiç kontrol yoktu.)
- **iOS IAP (`6bf4762`):** gold-topup `finishTransaction` backend ACK sonrası çağrılıyor (consumable next-launch'a kadar unfinished kalıyordu).
- **GOLD refund (`b4025e5`):** GOLD topup refund'u UserItem'dan düşüyor (memoryCore değil) — admin/Google-void path.
- **Agent over-claim'leri elendi (kodda doğrulandı):** refund self-exploit YOK (`ensurePermission ADMIN/SERVICE`); subscription userId "race" YOK (`if existing throw`); restore-no-grant muhtemelen kasıtlı (double-grant önler); JWS imza + (provider,txnId) idempotency + bundle-id sağlam.
- **Flagged (launch-kritik DEĞİL, config/rare — kör fix yapmadım):** grace-period `DID_FAIL_TO_RENEW→EXPIRED` (`.storekit` grace OFF; grace açılırsa subtype→PAST_DUE handling gerekir, PAST_DUE altyapısı VAR); `RESCIND_CONSENT` unhandled (default log).

### Bu oturum toplam: 20 commit (backend `fix/ban-proof-leak-hygiene` 7: ...+`14e9493` Mona Lisa + iOS `feat/simulated-framing-compliance` 13: ...+`62708d3` build 64→65 bump +`e3a88f0` coachmark tutorial Faz 1) — hepsi push YOK, main'e merge YOK. Backend self-review TEMİZ, tsc 0; iOS swiftc-parse temiz (full Xcode build = user Cmd+B).
- **build no 65 ayarlı** (pbxproj CURRENT_PROJECT_VERSION, MARKETING_VERSION 1.0). build 64 yeni-user'da KIRIK (first-run) → build 65 TestFlight şart.
- **Coachmark tutorial Faz 1 LANDED** (`e3a88f0`): bağlamsal spotlight engine + LFA Play. Mimari + Faz 2-3 reçetesi ayrı memory: [[project_coachmark_tutorial_system]]. (Kullanıcı "her yere uygun tutorial" isteği; "geçiştirme" uyarısı sonrası plan→onay→Faz 1.)
- **`96fe3ed` OTP brute-force hardening:** verification kodu TTL'i `setCache(..., 60*1000)` = 60000 SANIYE (~16.7 SAAT) idi (setCache setEx=saniye; ms/sn karışıklığı) → 5 dk. 4 haneli kod (9000 kombinasyon) + sadece global rate-limit = brute-force'a açık → confirm'e per-email 5-deneme lockout + OTP'leri log'dan maskeleme eklendi. reset-password da aynı confirm endpoint'i kullandığı için korundu.
- TTL bug-sınıfı (`setCache(...,*1000)`) tüm src'de tarandı: OTP tek örnekti; heartbeat setEx'leri `HEARTBEAT_TTL_SEC` (temiz).

### B-sweep (max coverage — economy/grant/marketplace, 3 agent + her bulgu kodda doğrulandı)
- **`1753ae8` daily-challenge race:** claim flag get→grant→set idi → 2 eşzamanlı istek 2x P1X (gameplay) alabiliyordu (DB idempotency yok). Atomic Redis **SET NX** (claim-önce) + grant-fail'de flag release. Launch-reachable, gameplay-currency.
- **Agent over-claim'leri elendi (DB unique korumalı):** earlyUserReward `userId @unique`; UserRewardCampaign `@@unique([userId,campaignId])`; subscription `grant_idempotency`; caravan ad-reward unique refId; leaderboard reward unique distribution; leaderboard + p1xelScore **server-computed** (güvenli).
- **POST-LAUNCH flagged (launch'ta gated/latent — ilgili özellik açılmadan ÖNCE düzelt):**
  1. **v3-exchange** (`exchange.service.ts` buyObject/listObject): balance-check tx-DIŞI + listing delete version'sız → double-spend / item-dup. `/v3/exchange` LFA_ONLY ile **gated** → post-launch blocker.
  2. **memoryCore** reserve/release/forceWithdraw/transfer: denormalize `p1xBalance` dual-write eksik + `distributePoolBalances` `.floor()` rounding loss. Default **CROSS+MANUAL** (distribute çalışmaz) + ana deposit/withdraw dual-write + `getMemoryCoreByUserId` recompute → **launch'ta etkisiz**; ISOLATED+AUTOMATIC mod açılınca düzelt.
  3. **marketplace LIMIT** (`market.deployment.service.ts`): server-side fiyat-bound validation yok → gameplay-economy manipülasyon / fon-kilitleme. MEDIUM.

### CANLI BUG HOTFIX'leri (2026-06-17 — arkadaş build 64 TestFlight'ta yeni kayıt oldu, runtime test)
- **`5813c42` CRITICAL first-run blocker:** YENİ kullanıcı signup'ı bitiriyor ama oyun "sonda başlamıyordu". Kök neden: `AppCoordinator.startMainFlow` `isVideoFinished && isDataFetchFinished` istiyor; yeni user `.signedOut` → `startAuthFlow` splash'ı video bitmeden değiştirdiği için `SplashVideoView.onFinished` (yalnız `AVPlayerItemDidPlayToEndTime`) hiç tetiklenmiyor → `isVideoFinished=false` kalıyor → `.signedIn` sonrası navigate ASLA olmuyor. **TÜM yeni kayıtları bloke ediyordu** (mevcut user splash'ı tam izlediği için çalışıyordu). Fix: `startAuthFlow`'da `isVideoFinished=true`. **build 64 yeni-user için kırık; build 65 şart.**
- **`1501951` i18n region default:** dil default'u sadece cihaz DİLİNE bakıyordu → İngilizce-telefonlu Türk (İstanbul) İngilizce başlıyordu. Fix: cihaz dili `tr` VEYA bölge `TR` → Türkçe; AppCoordinator.start()'ta erken init.
- Runtime testi, statik analizin işaret ettiği (functional-QA: prefetch/splash/routing) ama doğrulayamadığı CRITICAL'i anında ortaya çıkardı.
- **`13f6def` audio:** uygulama hiç AVAudioSession kategori set etmiyordu → default `.soloAmbient` kullanıcının arka-plan müziğini durduruyordu (splash AVPlayer + SFX). Fix: launch'ta `.ambient` + `.mixWithOthers` → müzik devam eder, oyun sesleri karışır.
- **`750fe1a` LFA Core combo regression:** `LFAStore` stale-guard süreyi son KABUL EDİLEN SERVER güncellemesinden ölçüyordu; sunucu aynı combo'yu tekrar gönderince sayaç eskiyor, gecikmiş düşük frame 0.75s sonra kabul edilip combo geri düşüyordu (425→300). Fix: süre son TIKLAMADAN (`lastLocalComboTime`, sendRaw'da) + 2.0s pencere → combo monotonik, organik birikir. Ultimate'te `forceAcceptNextServer` (consume düşüşü kabul). Mekanik/matematik DEĞİŞMEDİ — sadece client reconciliation bug.
- **`06a7636` toast swipe-dismiss:** üstten "Action Rejected" vb. sadece tap/3sn ile kapanıyordu → highPriorityGesture swipe-up dismiss.
- **YENİ FEATURE (planlandı, kodlanmadı):** bağlamsal tutorial (coachmark/spotlight) — her sayfada fade+her tuşu açıkla. Plan: `~/.claude/plans/continue-nifty-pnueli.md` (Faz 1 engine → Faz 2 içerik → Faz 3). Mevcut coachmark sistemi YOK; fade (`OmegatsuTransparencyModifier`) + `@AppStorage` first-visit + static tutorial copy reuse edilecek.

### Görsel bug raporu (arkadaş WhatsApp, 2026-06-17) — HEPSİ kapandı
- **`cc8b8c3`** Robotik avatar kategorisi HAYVAN gösteriyordu (`AvatarSelection.onAppear` "animal"→"ai", default sekme index 0=Robotik ile eşleş) + **"@@öz" çift-@** (CreateUsername filter'ı "@" temizliyor + AvatarSelection/UserCard/FriendsItem display strip).
- **`e30c354`** TR first-launch **disclaimer Türkçe** (kullanıcı şartları kendi dilinde, başlamadan önce). Backend `disclaimer.config.ts` hâlâ EN-only → bilingual follow-up.
- **`14e9493` Mona Lisa kaldırıldı (backend):** `avatar.service.ts` `getAvatars` her fetch'te `kind==='ai'` (Robotik) listesine Wikimedia'dan HARDCODED Mona Lisa push ediyordu (`mona_lisa_custom`). Robotik-kategori bug'ıyla birleşince Robotik sekmesinde yersiz kadın avatarı çıkıyordu. Blok silindi → external hotlink bağımlılığı da gitti, sadece Firebase Storage avatarları kaldı. `mona_lisa_custom` başka yerde referans YOK. tsc 0.
- **Müzik kesme (`13f6def`) + ilk-giriş blocker (`5813c42`) zaten düzeltilmişti.**
- **Popup denetimi (06a7636 follow-up):** "diğer pop-up'ları da kontrol et" için 14 bildirim yüzeyi tarandı. TÜM `.showInAppToast` toast'ları (Action Rejected dahil; LFAStore/LFAViewModel/SignalVM/RefinementVM/BalanceDeltaWatcher/RealTimeService post ediyor) TEK renderer'dan geçiyor → `MainTabView.swift:459` subscriber → `showToast` overlay (timeout 3s + tap + swipe-up). `ToastMessageView.swift` salt görsel bileşen (dismiss yok). Diğer overlay'ler (Achievement/PnL/ItemDrop/DropMultiplier/Omegatsu/Onegetsu/MarketAttack/Barbell) timeout ve/veya tap ile kapanıyor; DisclaimerModal kasıtlı button-only (legal). **Hiçbir popup kapatılamaz değil → tam kapandı.**

## (Round 1 detay — referans)
- **Backend** `deployment.controller.ts`: `closeOrderHandler` + `editOrderHandler` artık `sanitizeDeployment()` ile sarılı (HTTP response leak fix). `tsc --noEmit` = 0 hata.
- **iOS `PurchaseScreen.swift`**: paywall footer'a Terms of Use + Privacy Policy linki (sheet present) — Apple 3.1.2. Mevcut `TermsOfUseSheet`/`PrivacyPolicySheet` (argümansız, self-dismiss, EN/TR) reuse edildi.
- **iOS `CoinValue.swift`**: hero fiyatın yanına "SIMULATED" rozeti.
- **iOS `CryptoView.swift`**: TradingChart'a kalıcı "SIMULATED" watermark (merkez diagonal + topLeading "SIMULATED · NO REAL TRADING" pill) + Pro-tab ilk-giriş `SimulationNoticeSheet` interstitial (`@AppStorage("proSimNoticeShown")`, tek sefer).
- Doğrulama: `swiftc -parse` + brace dengesi OK (tam Xcode build ortamda yok → CommandLineTools).

## Canlı kodda DOĞRULANMIŞ (eski memory/audit YANLIŞ çıktı)
- `.env` git'te **hiç track edilmemiş** ("committed secrets BLOCKER" yanlış).
- Apple JWS **gerçekten doğrulanıyor**: `apple.jws-verifier.ts` SignedDataVerifier + Apple Root CA G2/G3 ("base64 only" stale).
- Webhook/grant idempotency var: `schema.prisma` `@@unique([subscriptionId, reason, monthIndex])`.
- Quantum Forge: odds shipping UI'da açık + deterministik %100 yolu → 3.1.1 izinli, kumar BLOCKER değil.
- Tutorial'lar var + reachable (LFATutorial/ForgeTutorial/TutorialHub; first-launch = DisclaimerModal). "Onboarding yok" yanlış.
- ATT gerekmez: Firebase yalnız Auth/Messaging/Core, **Analytics yok**.
- `aps-environment=production` ✓, Sign in with Apple ✓, ATS strict ✓, `ITSAppUsesNonExemptEncryption=false` (tweetnacl Swift'te 0 kullanım → geçerli).

## Açık findings
- **Legal URL:** `cryptohighway.app/privacy` + `/terms` → **404**; `api.cryptohighway.app/privacy` + `/terms` → **200 canlı**. ASC form alanına `api.` URL gir (veya apex'i nginx ile route et).
- **WS leak (deferred, raporlandı):** `deployment.service.ts` createOrder/closeOrder/editOrder publish'leri `orders:change`/`activeMissions:change`'e HAM `side` (ATTACK/REINFORCE) + internal field yayıyor (worker sanitize ediyor ama servis etmiyor). Kullanıcıya görünmez (client SideFormatter LONG/SHORT'a map'liyor) — canlı trading riski yüzünden ertelendi.
- **Ölü kod:** `PositionInfoCard.swift` hiçbir yerde kullanılmıyor, hardcoded `$23,09`/`$0,00` mock.

## Kalan USER-TASK'lar (prod DB / Apple hesabı / env gerekli)
1. iOS Xcode build (Cmd+B) + Archive → TestFlight.
2. ASC: Privacy/Terms URL = `https://api.cryptohighway.app/privacy` + `/terms`; kategori **Games** (Finance değil); Review Notes: "All trading is simulated with virtual currency. No real cryptocurrency, no real money, no deposits or withdrawals. Prices are display-only (Binance public data)."
3. `reviewer-setup.ts` gerçek seed hesapta çalıştır → credential'ları Review Notes'a.
4. `fix-storeproduct-alignment.ts --apply` prod'da koşturuldu mu doğrula; iOS product ID'leri (`com.cryptohighway.sub.basic/premium/pro/ultimate` + `.pack.starter` + 3 gold) ASC ile birebir. (iOS enum ↔ script CANONICAL eşleşiyor.)
5. Credential rotation: SMTP_PASS + MINERIFT_API_KEY (.env git'te temiz ama hijyen).
6. **Prisma migration (R3 cascade):** `npx prisma migrate dev --name exchange_order_ondelete` (dev) → `prisma migrate deploy` (prod). Schema değişti, migration olmadan DB'de cascade yok. Manuel SQL: `ALTER TABLE "ExchangeOrder" DROP CONSTRAINT "ExchangeOrder_sellerId_fkey"; ADD ... ON DELETE CASCADE;` + buyerId `ON DELETE SET NULL`.
7. **ASC orphan item IAP:** `com.cryptohighway.item.fire/fire_master/onegetsu/speed_master` ($199.99) ASC'de var mı kontrol; varsa kaldır veya submit etme (backend/Swift desteği yok).
8. **`LFA_ONLY_LAUNCH=true` prod'da doğrula** — exchange/P2P gated mi (cascade severity + ban yüzeyi buna bağlı).
9. Android/RN ayrı faz (Google Play; aynı trading yüzeyi, sim-framing yok; backend fix'leri ona da yaradı).
