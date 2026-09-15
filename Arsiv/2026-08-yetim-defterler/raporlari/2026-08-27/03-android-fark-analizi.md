# CryptoHighway — Android (RN) Perspektifinden Derin Fark Analizi

Tarih: 2026-08-27
Analiz kapsamı (salt-okunur incelendi):

- **Android RN**: `/Users/ustareader/Documents/CryptoH1/CryptoHighwayRN` (React Native CLI, TypeScript, Zustand + React Query)
- **iOS native**: `/Users/ustareader/Documents/CryptoHighwayIOS` (SwiftUI + UIKit koordinatör, MVVM)
- **Backend**: `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer` (Express + Prisma, feature-first)

> **ÖLÇÜM DAMGASI:** Bu rapordaki tüm sayılar ve `dosya:satır` çapaları üç deponun şu commit'lerinde ölçülmüştür:
> - `CryptoHighwayRN` → **`7314db0`** — ölçüm anında çalışma ağacında commit edilmemiş değişiklikler vardı (39 yol; ağırlıkla `src/components/LFA/*`, `MerchantContent/*`, `src/services/lfa|inventory/*`). O yollarda ölçüm çalışma ağacı üzerinden yapıldı.
> - `CryptoHighwayIOS` → **`5b48929e`** — çalışma ağacı temizdi.
> - `CryptoHighwayServer` → **`bc540cc`** — depo o tarihten sonra ilerledi (`7422024`, `91b0d74`).
>
> Sayıları doğrulamak için ilgili depoda `git show <commit>:<yol>` kullanın.

Yöntem: Ekran/akış envanteri (navigator ↔ router karşılaştırması), API uç taraması (RN `apiClient.*` çağrıları ↔ `src/app.ts` mount'ları ↔ iOS `Service/BackendService/*`), veri modeli karşılaştırması (RN `*.types.ts` ↔ `prisma/schema.prisma` ↔ iOS `Model/*.swift`), içerik ve tema karşılaştırması. Her satırda iki tarafın da dosya kanıtı verilmiştir.

> Not: Rapor ilerledikçe dolduruldu; bölümler aşağıda.

---

## 0. YÖNETİCİ ÖZETİ (en kritik bulgular)

(rapor sonunda E bölümünde sayısal özet var)

0. 🔴 **YAŞ KAPISI ANDROID'DE HİÇ YOK — ve sunucu onsuz kayıt kabul etmiyor.** Sunucu 17 yaş sınırını zorunlu tutuyor (`assertAdult()`, `user.mapper.ts:44`, `MIN_SIGNUP_AGE = 17`; çağrı `user.controller.ts:117` — hem `POST /users` hem misafir ucunda): `birthDate` yoksa **400 VALIDATION_ERROR**, 17 altıysa **403 AGE_REQUIREMENT_NOT_MET**. iOS gönderiyor (`AuthViewModel.swift:450,480,496,508`); **RN deposunda `birthDate` için 0 eşleşme.** Bu, `02-android-bug-ux-analizi.md`'deki **K7'nin ("kayıt akışı sonda garantili patlıyor") kök nedenidir** — canlı emülatör testi ve kod karşılaştırması, iki bağımsız yöntemle aynı kırığın iki ucunu buldu. Aynı zamanda `10` numaralı plandaki **IARC "Everyone" ↔ ürün 17+** uyumsuzluğunun kod dayanağı. Ayrıntı: §7.3, B2, D.24.
1. **Android, sunucunun ESKİ uç adlarını çağırıyor.** Sunucu ticaret uçlarını yeniden adlandırmış: `/positions → /active-intel`, `/signals → /intel`, `/wallets → /memory-cores`, `/marketplace/orders → /marketplace/deployments`. RN hâlâ eski adları çağırıyor (404 riski). Kanıtlar aşağıda B.1'de tek tek.
2. **iOS'un canlı-ops katmanının tamamı Android'de yok:** Daily Challenge, Daily Return, Quests, Season/Highway Pass, Live Events, VIP, Fight Arena (DŌJŌ), World Chat, Gift/Barter, TrueMind, Reforge Trial, Store Offers/Founder Pack, Guest girişi, Identity Claim, Cosmetics, Games Hub.
3. **Android'e özgü büyük fazlalık:** tam kapsamlı Admin paneli (11 modül), Unity tabanlı MergeFall, Solana cüzdan bağlama (kapalı), AdMob rewarded ads.
4. **Aynı ekran farklı davranış:** LFA oyunu (iOS SpriteKit ve ayrıntılı ekonomi ↔ RN native ekran), MergeFall (iOS SwiftUI yerel ↔ RN Unity köprüsü), tab yapısı (RN 5 sekme ↔ iOS 3 görünür sekme + Side-Navigator).
5. **Android'de fiilen ölü iki kanal + bir daraltılmış kanal (kod var, tam çalışmaz):** Pro sekmesi daima `ProLockedScreen` basar (`ProScreen/index.tsx:4,11`); push cihaz kaydı hook'u hiç çağrılmıyor (`hook/usePushNotification.ts`, çağıran 0). **WS canlı akışı ise ÖLÜ DEĞİL:** sunucu bağlantıda varsayılan seti veriyor — `ws.subscriptions = new Set(['pcs','activeMissions','presence'])` (`wssOnline.ts:294`) — ve `pnlUpdate` (`:694-708`), `equityUpdate` (`:732-735`), `positionsDirty` (`:629`), `positionsReady` (`:451`) hepsi bu **bellek-içi** sete bakar, Redis'e değil → RN bu akışları ALIR. RN'in gerçek kaybı dar: (a) `ws:subs:pcs` Redis kaydı yalnız literal `'pcs'` topic'iyle tetiklenir (`:426-427`), (b) `watchPositions` daraltması hiç kurulmaz (`:437`, boş kalır → `:699-701` guard'ı `size>0` istediği için tüm pozisyonlar geçer, filtre YOK), (c) RN kendi subscribe/unsubscribe yaşam döngüsünü yönetemez (`unsubscribe` sonrası akış geri açılamaz). Ayrıntı: D.3, D.5, D.11.

---

## 1. EKRAN / AKIŞ MATRİSİ

### 1.1 Sekme / gezinme mimarisi

| Konu | Android RN | iOS | Fark |
|---|---|---|---|
| Ana sekmeler | 5 sekme: Activity, Terminal, Pro, LFA, Profile — `src/navigations/TerminalNavigator.tsx:155-220` (`Tab.Screen name="Activity"/"ModuleMain"/"ModulePro"/"LFA"/"Profile"`) | 3 görünür sekme: Streak(LFA), Terminal(main), Pro — `View/MainTabView.swift:11-16` enum + `:218-233` bayraklar (`showProTab=true, showLfaTab=false, showActivityTab=false, showStreakTab=true`) | iOS Activity ve LFA sekmelerini bayrakla gizleyip Side-Navigator push'a taşımış; RN eski 5-sekme düzeninde |
| Yönlendirici | React Navigation v7 stack'leri: `RootNavigator.tsx` → Auth / Main / Admin / UpdateRequired | `Routing/MainFlowRouter.swift` `Screen` enum'u (97-147. satırlar, ~45 hedef) + `AuthFlowRouter.swift` | iOS'ta tek enum'dan 45+ push hedefi; RN'de 14 navigator dosyası |
| Modül seçimi | `src/store/gameStore.ts` `SelectedGame = 'Game'|'Market'|'MineRift'|'MergeFall'|'PVPArena'|'LFA'` | `MainTabView.swift:20-25` modül enum: `terminal, signal, cryptoMarket, lfa, rift, fall` | İsimler farklı; iOS'ta signal/cryptoMarket modülleri var, RN'de PVPArena/Market adları |

### 1.2 Ekran eşleme tablosu (RN ↔ iOS)

**İki tarafta da olanlar:**

| Ekran | RN kanıtı | iOS kanıtı |
|---|---|---|
| Onboarding | `src/screens/OnboardingScreen/` | `View/Onboarding/Onboarding.swift` |
| Splash | `src/screens/SplashScreen/` | `View/SplashVideoView/SplashVideoView.swift` |
| Giriş (SignIn) | `src/screens/SignInScreen/` | `View/Auth/SignIn/SignIn.swift` |
| Kayıt akışı (avatar/kullanıcı adı/şifre) | `src/screens/Registration/` (22 dosya) + `RegistrationNavigator.tsx` | `View/Auth/CreateAccount/` (AvatarSelection, CreateUsername, CreatePassword, CreateName, StartView) |
| Şifremi unuttum + OTP + sıfırlama | `src/screens/ForgotPassword/`, `VerifyOtpScreen/`, `ResetPasswordScreen/`, `CreatePasswordScreen/` | `View/Auth/ForgotPassword/` (ForgotPassword, ForgotPasswordVerify, ResetPassword, ResetPasswordSuccess) + `VerifyEmail.swift` |
| Activity (hub) | `src/screens/ActivityScreen/` (PnlStats, SignalCard, LfaCard, CryptoMarketCard) | `View/Main/Activity/ActivityView.swift` + `NewComponents/Activity/*` |
| Terminal (item ticareti/kervan) | `src/screens/TerminalScreen/` + `Contents/{CaravanContent, CryptoContent, MerchantContent, SignalContent}` | `View/Main/Terminal/NewTerminalView.swift`, `TerminalCaravanView.swift`, `TerminalItemView.swift`, `NewComponents/Terminal/*` (CaravanSection, TerminalMerchantsCard) |
| Pro (canlı piyasa) | `src/screens/ProScreen/` (41 dosya) | `View/Main/Pro/ProView.swift`, `CoinDetailView.swift`, `LiveFeedView.swift`, `ProSearchView.swift` |
| Trade/Market (kaldıraçlı işlem) | `src/screens/MarketScreen/` (Action, LineChart, Trades, CoinSheet) | `View/Main/Market/Market.swift` + `View/Main/Profile/ProfileSubViews/Trade.swift` |
| LFA tap oyunu | `src/screens/LFAScreen/index.tsx` (514 satır) | `View/Main/Game/LFAPlayView.swift` (2274 satır) + `LFAGame.swift` |
| LFA Laser (pasif gelir) | `src/screens/LFALaserScreen/` | `View/Main/Game/LFALaserView.swift` |
| LFA ekipman | `src/screens/LfaEquipmentScreen/` | `View/Main/Game/CryptoEquipmentView.swift` + `NewComponents/Activity/LFAEquipmentSection.swift` |
| Sinyal ekranı | `src/screens/SignalScreen/`, `SignalApplyScreen/` | `View/Main/Signal/Signal.swift` + `NewComponents/Sheets/ApplySignalSheet.swift` |
| Refinement (item rafine) | `src/screens/RefinementScreen/` | `View/Main/Forge/QuantumForgeView.swift` (+ `RefinementViewModel.swift`) |
| Lider tablosu | `src/screens/LeaderboardScreen/` | `View/Main/LeaderBoard/LeaderBoard.swift` |
| PnL analizi | `src/screens/PnlAnalysis/` | `View/Main/Activity/PnlAnalysisView.swift` |
| Profil | `src/screens/Profiles/ProfileScreen/` | `View/Main/Profile/Profile.swift` |
| Hesap bilgisi | `Profiles/AccountInfoScreen/` | `ProfileSubViews/AccountInfo.swift` |
| Cüzdan | `Profiles/WalletScreen/` | `ProfileSubViews/Wallet.swift` |
| Envanter | `Profiles/InventoryScreen/` | `ProfileSubViews/Inventory.swift` |
| Arkadaşlar | `Profiles/FriendsScreen/` | `ProfileSubViews/Friends.swift` |
| Bildirimler | `Profiles/NotificationsScreen/` | `ProfileSubViews/Notifications.swift` |
| Ayarlar + dil seçimi | `Profiles/SettingsScreen/`, `Profiles/LanguageSelectScreen/` | `View/Main/Settings/Settings.swift`, `NewComponents/Settings/ChooseLanguageView.swift` |
| Satış geçmişi / işlem geçmişi | `Profiles/SalesHistoryScreen/`, `LastTransactionScreen/` | `View/Main/History/HistoryView.swift`, `HistoryDetailView.swift` |
| Limit emir | `src/screens/LimitOrderScreen/` (12 dosya) | `NewComponents/Terminal/LongShortSheet/LongShortSheet.swift` + `Market.swift` içi paneller |
| Marketplace emri oluşturma | `src/screens/CreateOrderScreen/` | `NewComponents/Sheets/StoreItemMarketBuyModal.swift` + `MarketPlaceViewModel.swift` |
| Trade pair detay | `src/screens/TerminalProScreen/TradePairDetailScreen` | `View/Main/Pro/CoinDetailView.swift` (pairId parametreli `Screen.coinDetail`) |
| Hukuki metinler | `src/screens/Legal/` (TermsOfUse, PrivacyPolicy — `RootNavigator.tsx:100-101`) | `NewComponents/Sheets/PrivacyPolicySheet.swift`, `TermsOfUseSheet.swift` |
| Güncelleme zorunlu ekranı | `RootNavigator.tsx:70-71` `UpdateRequiredScreen` | `MainFlowRouter.swift:385` `showForceUpdateGate()` |
| MergeFall / MineRift (ekran olarak) | `MergeFallScreen/index.tsx`, `MineRiftScreen/index.tsx` (Unity sahnesi yükler) | `View/Main/Game/MergeFall.swift`, `MineRift.swift` (İKİSİ DE ÖLÜ STUB — bkz. D.4) |

**Yalnız iOS'ta olan ekranlar (RN'de navigator + ekran taraması yapıldı, karşılık YOK):**

| iOS ekranı | iOS kanıtı | RN'de arama sonucu |
|---|---|---|
| Guest girişi | `View/Auth/GuestEntryView.swift`, `Service/GuestSession.swift` (`POST /users/guest`) | `grep -r "guest" src/` yalnız yorumlarda; `users/guest` çağrısı 0 |
| Hesap bağlama (guest→kalıcı) | `View/Auth/LinkAccountSheet.swift` (`/users/me/link`) | RN'de `me/link` çağrısı 0 |
| Yaş kapısı | `View/Auth/AgeGateField.swift` | RN Registration'da yaş alanı yok (`src/screens/Registration/` taraması) |
| Disclaimer modal | `View/Disclaimer/DisclaimerModal.swift` (`/app-disclaimer`) | RN'de `app-disclaimer` çağrısı 0 |
| World Chat | `View/Main/Chat/WorldChatView.swift` + `ChatViewModel.swift` (`/chat/*` + WS `chat:*`) | RN'de `/chat` çağrısı 0 |
| Daily Challenge | `View/Main/DailyChallenge/DailyChallengeView.swift` (`/daily-challenge/*`) | RN'de 0 |
| Daily Return (günlük dönüş ödülü) | `NewComponents/Activity/DailyReturnActivityCard.swift` + `DailyReturnViewModel.swift` (`/daily-return/home|claim`) | RN'de 0 |
| Quest sistemi | `ViewModel/QuestHomeViewModel.swift`, `NewComponents/Activity/QuestStripView.swift` (`/quests/home|claim`) | RN'de 0 |
| Highway Pass (sezon/battle pass) | `View/Main/HighwayPassView.swift` (`/season/home|claim|claim-all`) | RN'de `season` çağrısı 0 |
| Live Events takvim + detay | `View/Main/LiveEventCalendarView.swift`, `LiveEventDetailView.swift` (`/events/calendar`) | RN'de 0 |
| VIP durumu | `View/Main/VIP/VIPStatusView.swift` (`/vip/status`, `/vip/cosmetics`) | RN'de 0 |
| Fight Arena / DŌJŌ (kata oyunu) | `View/Main/Games/FightArena/` (DojoGateView, FightBoutView, StanceChamberView, FightStance) (`/fight-arena/home`, `run/start`, `run/finish`) | RN'de yalnız boş `PVPArenaScreen` (bkz. C) |
| Games Hub | `View/Main/Games/GamesHubView.swift` | RN'de oyun vitrini ekranı yok (gameStore var ama hub ekranı yok) |
| Achievements | `View/Main/Achievements/AchievementsView.swift` | RN'de 0 |
| Streak Hub + öğretici | `View/Main/Streak/StreakHubView.swift`, `StreakTutorialSheet.swift` | RN'de streak ekranı 0 |
| Tutorial Hub (4 öğretici) | `View/Main/Tutorials/` (TutorialHub, ForgeTutorial, SubscriptionTutorial, TierSystemTutorial) + `LFATutorialView.swift` | RN'de öğretici ekranı 0 |
| Satın alma ekranı (IAP vitrin) | `View/Main/Purchase/PurchaseScreen.swift` (`/purchases/packs/catalog`, `/store-offers/*`) | RN'de vitrin ekranı yok; IAP yalnız kervan satın alımında (`hook/iap/useIAPController.ts`) |
| ~~Abonelik durumu~~ (DÜZELTİLDİ — iki tarafta da VAR) | `ProfileSubViews/SubscriptionStatus.swift` (`/subscriptions/active`) | RN'de kullanıcı yüzü VAR: `services/subscription/subscription.service.ts:19,42,90,117` (`plans/active/purchase/restore`) → tüketiciler `components/Sheet/SubscriptionBody/`, `hook/subscription/useSubscriptionCheck.ts`, `useSubscriptionController.ts`. Bkz. A10 |
| Showcase yönetimi | `ProfileSubViews/ShowcaseManagement.swift` (+ `/users/me/cosmetics/showcase-slot`) | RN `/showcase` GET/POST var (`ActivityScreen/services/showcase.service.ts`) ama yönetim ekranı yok |
| İsim rengi kozmetiği | `ProfileSubViews/NameColorSheet.swift` (`/users/me/cosmetics/name-color`) | RN'de 0 |
| Kullanıcı istatistikleri | `ProfileSubViews/UserStats.swift` | RN'de ayrı ekran yok |
| Rewards ekranı | `ProfileSubViews/RewardsView.swift` (`/rewards/campaigns/active`) | RN yalnız admin reward campaign CRUD'u (`services/admin/…`); kullanıcı yüzü 0 |
| Item aşama görünümü | `ProfileSubViews/ItemStageView.swift` | RN'de 0 |
| Dojo Home (kimlik) + Identity Claim | `View/Main/Identity/DojoHomeView.swift`, `ViewModel/IdentityClaimViewModel.swift` (`/users/me/identity-claim`) | RN'de 0 |
| Order Hub / My Orders (topluluk doktrin emirleri) | `View/Main/OrderHubView.swift`, `MyOrdersView.swift` (`/orders/standings`) | RN'deki `/orders` farklı şey (limit emir); topluluk Orders ekranı 0 |
| CryptoMarket (aktivite modülü) | `View/Main/CryptoHighway/CryptoMarket.swift`, `CryptoHighwayHome.swift` | RN `ActivityScreen/components/CryptoMarketCard` kart düzeyinde var, ayrı modül ekranı yok |
| Bakım ekranı | `View/Main/MaintenanceView/MaintenanceView.swift` | RN'de bakım ekranı 0 (yalnız `UpdateRequired`) |
| LFA mod seçimi | `View/Main/Game/LFAModeSelectionView.swift` | RN'de 0 (LFAScreen tek mod) |
| Pasif hasat sheet'i | `View/Main/Game/PassiveHarvestSheet.swift` (`/v3/tycoon/overload`) | RN'de tycoon çağrısı 0; RN hasadı `/positions/harvest-profits` (farklı özellik, bkz. 3) |

**Yalnız RN'de olan ekranlar (iOS `View/` + `MainFlowRouter` taraması yapıldı, karşılık YOK):**

| RN ekranı | RN kanıtı | iOS'ta arama sonucu |
|---|---|---|
| Admin paneli (11 modül) | `src/screens/Admin/` (AppVersion, Caravan, Dashboard, Games, Items, LeaderboardRewards, Notifications, RewardCampaigns, Signals, Subscriptions, Users) + `AdminNavigator.tsx:29-65` | iOS'ta `Admin` ekranı 0 (`grep -ril admin View/` boş) |
| Welcome ekranı | `src/screens/WelcomeScreen/` (`AuthNavigator.tsx:26-27`) | iOS akışı StartView'dan başlıyor; ayrı Welcome yok |
| Storyboard (kayıt sonrası hikâye) | `src/screens/StoryboardScreen/` (7 dosya, `AuthNavigator.tsx:66-67`) | iOS'ta karşılık yok (Onboarding farklı içerik) |
| LFAMiniScreen | `src/screens/LFAMiniScreen/` (`MainNavigator.tsx:114-116`) | iOS'ta mini LFA ekranı yok (LFAGame/LFAPlayView tek) |
| SwapDetailScreen | `src/screens/SwapDetailScreen/` (`MainNavigator.tsx:79-81`) | iOS'ta swap detay ekranı 0 |
| LinkSolanaWalletScreen | `src/screens/LinkSolanaWalletScreen/` (MainNavigator'da YORUMDA — `MainNavigator.tsx:58-63` "İleriki update'de") | iOS'ta `solana` yalnız coin adı (`CryptoView.swift:857`); cüzdan bağlama 0 |
| LockScreen | `src/screens/LockScreen/` (`MainNavigator.tsx:53-55`) | iOS'ta kilit ekranı 0 |
| TestScreen | `src/screens/TestScreen/` | iOS'ta yok |
| ProPlaceholderScreen | `src/screens/ProPlaceholderScreen.tsx` | iOS Pro gerçek (`ProView.swift`); placeholder yok |
| CraftBrowserScreen | `src/screens/CraftBrowserScreen/` | iOS'ta craft browser 0 (Forge farklı ekran) |
| TerminalScreenV2 | `src/screens/TerminalScreenV2/` (9 dosya, paralel ikinci terminal) | iOS'ta tek terminal (`NewTerminalView.swift`) |
| CryptoHighway (TimeMachine) ekranı | `src/screens/CryptoHighway/index.tsx` — içerik tamamen YORUMDA (satır 12-14: `<TimeMachine /> <HighwayStore />`) | iOS'ta `TimeMachine.json` yalnız Lottie animasyonu; ekran yok |

## 2. OYUN MEKANİKLERİ

### 2.1 Çekirdek döngü — LFA tap oyunu (iki tarafta da var, protokol AYNI, kabuk FARKLI)

| Boyut | Android RN | iOS | Server |
|---|---|---|---|
| Aksiyon sözlüğü | `Normal, Dash, Onegetsu, Ultimate, Omegatsu, Passive` — `src/providers/WebSocketProvider/types.ts:10` | Aynı aksiyonlar — `Model/LFAStore.swift:193-283` (`sendNormal/sendDash/sendUltimate/sendOnegetsu/sendOmegatsu`) | `features/lfa/lfa.socket.ts` (`lfa:state_update`, `lfa:action_rejected`, `lfa:omegatsu_result`) |
| Boss fazı | RN metni: "3.7 saniyelik pencere" — `LFAScreen/index.tsx:481-488` | `LFAPlayView.swift:447` "OMEGATSU_PHASE_MS = 3700 server-config" | `features/lfa/lfa.config.ts:3` `OMEGATSU_PHASE_MS: 3700` |
| Combo çürümesi | RN metni: "son tap'ten 1.9 sn sonra -1, backend hesaplar" — `LFAScreen/index.tsx:495` | Combo sunucuda kalıcı; "resetGame() KALDIRILDI — LFA 7/24" — `LFAPlayView.swift:719-731` | Redis'te combo state (`lfa.redis.ts`) |
| Ultimate maliyeti | RN'de maliyet SABİTİ YOK (yalnız `LFAInfoModal.tsx` tek P1X metni) | `Utils/LFACost.swift` — "ONEGETSU_P1X_COST = 1_000_000, lfa.service.ts:23'ten" | `lfa.service.ts` (1M P1X) |
| Sunum farkı | 514 satırlık düz RN ekranı + `LFAStats.tsx` | 2274 satırlık SwiftUI sahne: combo tier pulse, Floating Combat Text, Reader mantraları, dojo ritüeli, SFX/haptic (`SFXManager`), 120Hz FrameRatePump | — |
| Mod seçimi / öğretici | YOK (tek ekran) | `LFAModeSelectionView.swift`, `LFATutorialView.swift` | — |

**Davranış farkı:** iOS optimistik +10/+30 combo uygular ve stale-guard bypass'ı yönetir (`LFAStore.swift:105,154`); RN yalnız sunucu `state_update`'ini basar (`hook/LFA/useLFAWebSocket.ts`). iOS'ta swipe=Dash jesti var (`LFAStore.swift:331`), RN'de dash butonu/jesti `WebSocketProvider.tsx:159` üzerinden aynı mesajı yollar.

### 2.2 Ekonomi — para birimi UYUŞMAZLIĞI (kritik)

| Konu | Android RN | iOS | Server |
|---|---|---|---|
| Ana para birimi | **USD**: `IWallet.usdBalance/usdReserved` — `src/services/profile/profile.types.ts:56-70`; click +1 USD — `src/hook/click.hook.ts:22-24` | **P1X**: `UserWallet.p1xBalance/p1xReserved` — `Model/UserWallet.swift:20-21` | **P1X**: `prisma/schema.prisma:198-199` `MemoryCore.p1xBalance/p1xReserved`; `enum GameCurrency { P1X, GOLD }` (`schema.prisma:2100`) |
| İkincil para | `ITEM_CODES.GOLD` — `src/constants/items.ts:7` | `gold_icon.imageset`, Gold sink kozmetikler | `GameCurrency.GOLD`; kozmetik Gold sink (`user.route.ts:256-258`) |
| Havuzlar | `WalletPool = MAIN/ACTIVITY/TERMINAL/MARKET` — `profile.types.ts:32` | `PoolWallet` — `UserWallet.swift:18` | `enum MemoryCorePool` aynı 4 havuz (`schema.prisma:2105-2110`) |
| Strateji modu | `'BARBELL' \| 'SIGNAL_FOLLOW'` — `profile.types.ts:54` | `isBarbellActive` (`UserWallet.swift:38-40`), sunucu adlarıyla | `enum StrategyMode { BARBELL, MISSION_FOLLOW }` (`schema.prisma:2112`) — RN'in `SIGNAL_FOLLOW` değeri sunucuda YOK |
| Market riski tavanı | RN modelinde alan yok | `marketAvailableP1x` — `UserWallet.swift:36` (sunucunun uyguladığı %10 tavanı) | `memoryCore.strategy.ts#getAvailableMarketMargin` (UserWallet.swift yorumunda referans) |
| Tap-to-earn ucu | `POST /click` — `src/services/click/click.service.ts` üzerinden | iOS'ta /click YOK; kazanç LFA WS + `/v3/tycoon/overload` pasif hasadı | `/click` mount'u `src/app.ts`'te YOK (176-324 arası tüm mount'lar tarandı) → RN çağrısı 404 |

### 2.3 Kaldıraçlı işlem döngüsü (Terminal/Market)

Üç tarafta da aynı kavramlar: emir → pozisyon → TP/SL → likidasyon → kâr hasadı; ama RN eski uç adlarını kullanıyor (bkz. 3.2).

- Ortak kurallar: `takeProfit/stopLoss` fiyat SEVİYESİ ve stop, likidasyonun içinde olmalı — `prisma/schema.prisma:975-983` (ActiveMission yorumları); iOS `Model/Position.swift:47` `tpSlBand` ile bandı çizer; RN `LimitOrderScreen/` TP/SL girdisi var ama band alanı tipte yok (`market.types.ts:11-12`).
- Kâr hasadı (harvest): RN `POST /positions/harvest-profits` + `GET .../preview` (`market.service.ts` + endpoint listesi); iOS `POST /active-intel/harvest-profits` (+preview) (`PositionsService.swift:145-152`); server `activeMission.route.ts:123-165` (`/active-intel/...` + `settledP1x` çifte ödeme koruması `schema.prisma:985-989`).
- Close-all: RN `DELETE /positions/close-all` (`market.service.ts:187`); iOS `DELETE /active-intel/close-all` (`PositionsService.swift:139`); server `activeMission.route.ts:123` — ayrıca `features/leverage/sanitize-side.ts:20-28` "eski iOS + yeni backend" uyum katmanı side sözlüğünü toleranslı kabul eder.
- Kaldıraç/keyboard: server pozisyona `keyboardLevel` snapshot'ı yazar (`schema.prisma:960-966`); iOS gösterir (`Position.swift:27`); RN tipinde YOK (`market.types.ts` tam okundu, alan yok) → RN keyboard-tier rozetini çizemez.
- Piyasa verisi: RN grafik/ticker'ı DOĞRUDAN Binance'ten çeker (`src/services/binance/binance.service.ts:5-6` `api.binance.com` + `wss://stream.binance.com:9443/ws`); iOS sunucu proxy'sini kullanır (`MarketService.swift` → `/market/chart|prices|tickers`; server `features/market/market.route.ts:12-21`). Server yalnız BTC/ETH/SOL yayınlar (`binance.service.ts:13-17` SYMBOL_MAP); RN 9 coin listeler (`src/constants/coins.ts` POPULAR_COINS).

### 2.4 İlerleme ve ödül sistemleri

| Sistem | Android RN | iOS | Server |
|---|---|---|---|
| Sinyal/Mission döngüsü | `/signals/current|apply|execute|progress|cards|history|leaderboard` — `TerminalScreen/Contents/SignalContent/services/signal.service.ts` (13 çağrı) | `/intel/current|apply|execute|progress|cards|can-execute|positions|leaderboard/{executions,streak}` — ViewModel taraması | `features/mission/mission.route.ts:40-166` yalnız `/intel` mount'u (`app.ts:320`) → RN uçları ESKİ |
| Rafine (Refinement/Forge) | `/refinement/blueprints|preview/:id|refine` — `hook/refinement/useRefinement.ts` + endpoint listesi | `/refinement/refinable-items|scrolls|refine` + `QuantumForgeView` | `refinement.route.ts:35-151` — 8 uç; RN 3'ünü, iOS 3'ünü kullanıyor (kesişim: `/refine`) |
| Item seviye/tier | RN WS tiplerinde tier adları: `Basic/Paragon/Ancient/Primal` (`WebSocketProvider/types.ts`) | `Color.swift:127-133` tierParagon/tierAncient/tierPrimal + `ItemTier.swift` | `UserItem.level` (`schema.prisma:374`) |
| Veteran yaldız (mastery) | Tipte YOK (`inventory.types.ts:31-42`) | `UserItem.swift:25-26` `masteryCount/gildedAt` + `isGilded` | `schema.prisma:377-382` `masteryCount/gildedAt` |
| Günlük sistemler | YOK (0 çağrı, negatif tarama bölüm 3.4) | Daily Return + Daily Challenge + Quest + Season XP + Live Events + VIP puanı | `daily-return` (`app.ts:237`), `daily-challenge` (`app.ts:352`), `quests` (`app.ts:235`), `season` (`app.ts:238`), `events` (`app.ts:239`), `vip` (`app.ts:240`) — **gün anahtarı YALNIZ UTC**, bkz. D.20 |
| Rozetler | `/lfa/badge` GET — `services/lfa/lfa.service.ts:26` | `/lfa/badge` + `/v3/badges` (+ slot passive) — `LFAService.swift:99-112` | `lfa/badge` (`lfa.route.ts:23`) + `v3-badge` feature (`app.ts:339`) |
| Başarılar (Achievements) | YOK | `AchievementsView.swift` (client-side hesap, `MainFlowRouter.swift:131` yorumu) | — (istemci tarafı) |
| Leaderboard | `GET /leaderboards/:title` — `services/leaderboard/leaderboard.service.ts:42-45` | Aynı uç — `LeaderBoardsService.swift:47` | `leaderboard.route.ts:243` `GET /:title` |

### 2.5 Sosyal / topluluk mekanikleri

| Sistem | Android RN | iOS | Server |
|---|---|---|---|
| Arkadaşlık | `/friends`, `/friends/requests`, `accept/reject` — `services/friend/friend.service.ts` | `/friends`, `/friends/requests` — `FriendsService.swift` | `friend` feature (`app.ts:286`) — ÜÇÜ AYNI |
| P2P item mağazası (bid/satış) | `/store/items` + `bid/purchase` + `/users/:id/store/*` — endpoint listesi | `/store/items`, `/store/items/market-buy`, `BidStoreItem.swift` | `store/item/store.item.route.ts:72-202` + `user/store/user.store.route.ts:36-232` — ÜÇÜ AYNI (RN market-buy hariç) |
| Dünya sohbeti | YOK (0 çağrı) | `WorldChatView.swift` + WS `chat:*` + `/chat/blocks|reports` | `chat` feature (`app.ts:291`) + WS `chat:history/sendResult/subscribed` (`wssOnline.ts`) |
| Hediye (Gift) | YOK | `GiftViewModel.swift` → `/gifts` | `gift` feature (`app.ts:293`) |
| Takas (Barter) | YOK | `BarterViewModel.swift` → `/barters` | `barter` feature (`app.ts:296`) |
| Clash (düello) | YOK | iOS'ta da çağrı görülmedi (yalnız model katmanında yok) | `clash` feature (`app.ts:301`) — İKİ İSTEMCİDE DE KULLANILMIYOR |
| Topluluk "Orders" (doktrin loncaları) | YOK (RN `/orders` = limit emir) | `OrderHubView.swift`, `MyOrdersView.swift` → `/orders/standings` | `orders/orders.route.ts:15` `GET /standings` |

## 3. API KULLANIMI

Tarama yöntemi: RN — tüm `apiClient.get/post/put/patch/delete` çağrıları (çok satırlı dâhil) + ham `fetch` (`src/services/**`); iOS — `Service/BackendService/*` + ViewModel'lerdeki `Endpoint(path:)` ve yol dizeleri; Server — `src/app.ts:176-352` mount listesi + feature route dosyaları. RN istemcisi hiçbir yol yeniden-yazımı yapmaz (`src/services/apiClient.ts:93-95` baseURL+path birleştirme).

### 3.1 ÜÇ tarafta da örtüşen uçlar (çekirdek — çalışan yüzey)

| Uç | RN kanıtı | iOS kanıtı | Server kanıtı |
|---|---|---|---|
| `POST /auth/check-email`, `/check-username`, `/check-user-existence` | `services/auth/auth.service.ts:52,69,91` | `AuthService.swift` ("/auth/check-username") | `auth.route.ts:198,240,275` |
| `POST /auth/verifications`, `/verifications/confirm`, `/reset-password` | `auth.service.ts:160,173,214,231` | AuthService ("/auth/verifications", "/auth/reset-password") | `auth.route.ts:67,119,160` |
| `POST /users`, `GET/PUT /users/:id` | `services/profile/*` + endpoint listesi | `UserService.swift` ("/users") | `user.route.ts:116,328-334` |
| `GET /avatars` | `avatar.service.ts` (`/avatars?kind=`) | `AvatarService.swift` ("/avatars") | `avatar.route.ts:33` |
| `GET /app-info/:platform` (RN: ANDROID, iOS: IOS) + admin `POST /app-info` | `services/app/app.service.ts:11` + `/app-info/ANDROID` | `AppInfoService.swift` ("/app-info/IOS") | `app.route.ts:45-49 (GET /:platform), 90 (POST), 137 (PUT)` |
| `GET/POST/DELETE /favorites(/:coin)` | endpoint listesi (`hook/favorite`) | `FavoritesService.swift` ("/favorites") | `app.ts:318` favoriteRouter |
| `GET /items`, `GET /items/:id` (+admin POST/PUT/DELETE) | `services/item` + admin ekranları | `ItemsService.swift` ("/items") | `item.route.ts:83,153,159,165,166` |
| `GET /games` (+admin CRUD) | `services/game` | `GamesService.swift` ("/games") | `game.route.ts:76-165` |
| `GET /users/:userId/items`, `game/:slug`, `equipped/:slug`, `POST equip`, `DELETE equip/:slug/:slot` | endpoint listesi (equip/lfa) | `LFAService.swift:49-94` (lfa + crypto slotları) | `user/item/user.item.route.ts:41-188` |
| `GET /caravan/items/current`, `GET /caravan/topups` | `services/caravan/caravan.service.ts` | `CaravanService.swift:52` ("/caravan/items/current"), `CaravanTopupsService.swift` | `caravan.route.ts:16-17` (item+topup alt router) |
| `POST /purchases` (IAP makbuz doğrulama; RN=GOOGLE, iOS=APPLE) | `caravan.service.ts:127` | `PurchaseService.swift` ("/purchases") | `purchase.route.ts:58` + `store-provider/google.adapter.ts` + `PaymentProvider{APPLE,GOOGLE}` (`schema.prisma:2019-2022`) |
| `GET/POST /store/items`, `POST /store/items/:id/bid`, `/:id/purchase` | endpoint listesi | `StoreItemsService.swift` ("/store/items") | `store.item.route.ts:72-202,131` |
| `GET /users/:id/store/{sales,purchases,items,items/bids,bids}` + bid aksiyonları | endpoint listesi | `MarketPlace/` servisleri | `user.store.route.ts:36-232` |
| `GET /marketplace/pairs`, `GET /marketplace/snapshot/:id`, `GET /marketplace/trades/me`, `POST /marketplace/market/{buy,sell}`, `GET /marketplace/market/quote` | `services/marketplace/marketplace.service.ts:51-273` | iOS yol listesi ("/marketplace/pairs", "/market/buy|sell|quote", "/marketplace/trades/me") | `market.deployment.route.ts:118-225`, `trade.pair.route.ts:75`, `marketplace.route.ts:13` |
| `GET /leaderboards/:title` | `leaderboard.service.ts:42-45` | `LeaderBoardsService.swift:47` | `leaderboard.route.ts:243` |
| `GET/POST /showcase` | `ActivityScreen/services/showcase.service.ts` | `ShowcaseService.swift` ("/showcase") | `showcase.route.ts:48-49` |
| `GET /pnl/stats`, `GET /pnl/analysis` | endpoint listesi (`/pnl/stats`, `/pnl/analysis?period=`) | `PnlStatsService.swift` ("/pnl/stats", "/pnl/analysis") | `p1xelScore.route.ts:25,41` + `app.ts:334` `/pnl` alias ("iOS compatibility alias") |
| `/friends`, `/friends/requests` (+accept/reject) | `friend.service.ts` | `FriendsService.swift` | `app.ts:286` |
| `/notifications/devices/register`, `/preferences`, `/deliveries` | `notification.service.ts:52-120` | `Notifications/` servisleri | `notification.route.ts:11-17` |
| `POST /logs/error` | `services/log/log.service.ts` | iOS yol listesi ("/logs/error") | `app.ts:184,223` uiLog router'ları |
| `GET /stats/user-count` (public) | `services/stats/stats.service.ts:16` (ham fetch) | — (iOS'ta yok; onlineCount WS'ten) | `statistics.public.route.ts:41` |
| `GET /statistics/:userId/:title` | `hook/useSymbolStats` vb. | `StatisticsService.swift` | `statistics.route.ts:32` |
| `/subscriptions/plans` (+users) | endpoint listesi (admin) | `SubscriptionStatusViewModel` → `/subscriptions/active` | `subscription.route.ts:16-17,34` |
| `POST /refinement/refine` (+RN: blueprints, preview) | `hook/refinement/useRefinement.ts` | `RefinementService.swift` | `refinement.route.ts:35,70,105` |
| `GET /lfa/badge` | `lfa.service.ts:26` | `LFAService.swift:99` | `lfa.route.ts:23` |
| WS `wss://api.cryptohighway.app` — `onlineCount`, `pnlUpdate`, `equityUpdate`, `positionsDirty/Ready`, `presence`, `lfa:*`, `subscribe/refreshAuth` | `WebSocketProvider.tsx:59,95` + `types.ts` | ViewModel'lerde aynı sözlük (grep sonuç tablosu: pnlUpdate/presence/onlineCount/lfa:*) | `sockets/wssOnline.ts` type listesi |

### 3.2 ANDROID'İN ÇAĞIRDIĞI ama SUNUCUDA OLMAYAN uçlar (bayat — 404 riski)

Her satır: RN çağrı kanıtı → sunucuda arama sonucu → sunucudaki YENİ karşılık (iOS'un kullandığı).

| # | RN çağrısı | RN kanıtı | Sunucu durumu | Yeni karşılık (iOS kanıtı) |
|---|---|---|---|---|
| 1 | `/signals/current`, `apply`, `apply-orders`, `execute`, `can-execute`, `progress`, `cards`, `history`, `leaderboard/:type`, `:id/react(+ions)` (13 çağrı) | `TerminalScreen/Contents/SignalContent/services/signal.service.ts:25-289` | `app.ts`'te `/signals` mount'u YOK (grep: 0) | `/intel/*` — `mission.route.ts:40-166`, `app.ts:320`; iOS `SignalService.swift` ("/intel/current" vb.) |
| 2 | `GET/POST /positions`, `PUT /positions/:id`, `POST /positions/:id/close`, `DELETE /positions/close-all` | `services/market/market.service.ts:104-206` | `/positions` mount'u YOK | `/active-intel/*` — `activeMission.route.ts:111-165`, `app.ts:317`; iOS `PositionsService.swift:111-139` |
| 3 | `POST /positions/harvest-profits` (+`/preview`) | endpoint listesi + `market.service.ts` | YOK | `/active-intel/harvest-profits(+/preview)` — `activeMission.route.ts:139,165`; iOS `PositionsService.swift:145-152` |
| 4 | `GET/POST /orders`, `PUT /orders/:id`, `POST /orders/:id/close` (limit emirler) | `market.service.ts:33-78` | `/orders` artık Topluluk Doktrin Orders'ı; tek uç `GET /orders/standings` (`orders.route.ts:15`) → RN'in GET/POST'u 404 | `/processing-queue` — `deployment.route.ts:87-140`, `app.ts:316`; iOS `OrderService.swift:99-169` |
| 5 | `PATCH /wallets/strategy-mode` | `Profiles/WalletScreen/services/walletScreen.service.ts:8` (+ endpoint listesi `/wallets/strategy-mode`) | `/wallets` mount'u YOK | `PATCH /memory-cores/strategy-mode` — `memoryCore.route.ts:132`, `app.ts:225`; iOS `WalletService.swift:32` |
| 6 | `GET /users/:id/wallet` (+`PUT /users/:userId/wallet`) | `services/profile/profile.service.ts:86` | `user.route.ts`'te `/:id/wallet` YOK (yalnız `/:id/memory-core` — satır 357-360) | `GET /users/:id/memory-core`; iOS `UserService.swift:69` |
| 7 | `GET/POST /marketplace/orders`, `DELETE /marketplace/orders/:orderId` | `services/marketplace/marketplace.service.ts:115-168` + endpoint listesi | `marketplace.route.ts:12` yorumu: rotalar `/marketplace/deployments` | `POST/GET /deployments`, `DELETE /deployments/:id` — `market.deployment.route.ts:70-89`; iOS yol listesi ("/marketplace/deployments") |
| ~~8~~ | ~~`GET /marketplace/pairs/for-item/:baseItemId`~~ **SAHTE BULGU — İPTAL** | `marketplace.service.ts:72` | **Sunucuda VAR**: `trade.pair.route.ts:148` `router.get('/for-item/:itemId', …)` → RN çağrısı GEÇERLİ, 404 değil | iOS bu ucu kullanmıyor (yalnız `/marketplace/pairs`) — bu bir RN "fazlası", kırık değil |
| 9 | `GET /lfa/stats` | `services/lfa/lfa.service.ts:13` | `lfa.route.ts`'te yalnız `/badge` ve `/debug` (23,39) | iOS eşdeğeri yok; istatistik `/pnl/stats` + `/statistics` üzerinden |
| 10 | `POST /click` (+1 USD optimistik) | `src/services/click/click.service.ts` + `hook/click.hook.ts:14-45` | `/click` mount'u YOK (app.ts tam tarandı) | iOS'ta tap-to-earn LFA WS aksiyonlarıyla; ayrıca `/v3/tycoon/overload` pasif hasadı |
| 11 | `GET /roles` | `admin/subscriptionManagement/subscriptionManagement.service.ts:116` | **DOĞRULANDI (2026-08-27):** `src/features/role/role.route.ts` dosyası VAR (9 route) ama `app.ts`'te **mount edilmemiş** — `grep -rn "role.route\|roleRouter" src` → **0**. Aynı durum `permission.route.ts` (5 route) için de geçerli. Bu bir "yeniden adlandırma" değil, **erişilemez yüzey**: dosya derleniyor, HTTP'den ulaşılamıyor | iOS admin yok |
| 12 | `PUT /users/:userId` gövdesinde Solana alanları (`solanaPublicKey`, `solanaLinkStatus`) | `profile.types.ts:35,66-67` + `LinkSolanaWalletScreen/` | `schema.prisma`'da `solana` alanı YOK (grep: 0 satır User/MemoryCore) | iOS'ta Solana yok (`grep -ri solana` yalnız coin adı) |

### 3.3 SUNUCUDA OLUP Android'in HİÇ ÇAĞIRMADIĞI uçlar

> **ÇAPRAZ DENETİM NOTU — İKİNCİ TUR (2026-08-27):** Bu tablo **iki kez** bayatladı. İlk turda ~11 satırlık kayma düzeltilmişti; ikinci tur ölçümünde dosya **yeniden +15 satır** kaymış durumda (`src/app.ts` şu an 357 satır; `friends` 271→286'dan itibaren tüm mount'lar kaydı). Aşağıdaki tablo `grep -n "^app.use('/" src/app.ts` ile **2026-08-27 ikinci tur** ölçümüdür:
> `market` 180 · `app-disclaimer` 186 · `users` 224 · `memory-cores` 225 · `config` 231 · `analytics` 232 · `experiments` 233 · `store-offers` 234 · `quests` 235 · `fight-arena` 236 · `daily-return` 237 · `season` 238 · `events` 239 · `vip` 240 · `orders` 241 · `trial` 242 · `tme` 243 · `caravan` 244 · `offers` 248 (koşullu) · `trades` 249 (koşullu) · `store` 251 · `friends` **286** · `chat` **291** · `gifts` **293** · `barters` **296** · `clashes` **301** · `marketplace` **308** · `processing-queue` **316** · `active-intel` **317** · `favorites` **318** · `leaderboards` **319** · `intel` **320** · `store-products` **321** · `purchases` **322** · `notifications` **323** · `subscriptions` **324** · `rewards` **325** · `lfa` **326** · `statistics` **327** · `app-info` **328** · `refinement` **330** · `showcase` **331** · `pcs` **333** · `pnl` **334** · `v3/tycoon` **338** · `v3/badges` **339** · `v3/exchange` **341** (koşullu) · `photon` **284** (koşullu) · `daily-challenge` **352**. Kapı: `LFA_ONLY_LAUNCH` `app.ts:101`; `resolveLocale` `app.ts:132` (bu ikisi kaymadı).
>
> **DERS (üç rapora ortak):** `app.ts` mount satırları **aynı gün içinde iki kez kaydı**. Satır-numarası atıfları bu dosyada dayanıksızdır; kalıcı kanıt olarak mount *satırı* değil mount *ifadesi* (`app.use('/favorites', …)`) alıntılanmalıdır.

**iOS'un aktif kullandıkları (Android işlevsel olarak geride):**

| Uç ailesi | Server kanıtı | iOS kanıtı | RN negatif kanıt |
|---|---|---|---|
| `/users/guest`, `/users/me/link` (misafir girişi + hesap bağlama) | `user.route.ts:162,188` | `GuestSession.swift`, `LinkAccountSheet.swift` | grep `users/guest`: 0 |
| `/users/me/identity-claim` | `user.route.ts:249-250` | `IdentityClaimViewModel.swift` | grep: 0 |
| `/users/me/cosmetics(+/showcase-slot,+/name-color)` | `user.route.ts:256-258` | `CosmeticService.swift`, `NameColorSheet.swift` | grep `cosmetics`: 0 |
| `/daily-challenge/{today,status,claim}` | `app.ts:352` + daily-challenge feature | `DailyChallengeService.swift` | grep: 0 |
| `/daily-return/{home,claim}` | `app.ts:237` | `DailyReturnService.swift` | grep: 0 |
| `/quests/{home,claim}` | `app.ts:235` | `QuestService.swift` | grep: 0 |
| `/season/{home,claim,claim-all}` (Highway Pass) | `app.ts:238` | `SeasonService.swift`, `HighwayPassViewModel` | grep `season`: 0 |
| `/events/calendar` (Live Events) | `app.ts:239` | `EventsService.swift`, `LiveEventsViewModel` | grep: 0 |
| `/vip/{status,cosmetics}` | `app.ts:240` | `VipService.swift`, `VIPStatusView` | grep: 0 |
| `/fight-arena/{home,run/start,run/finish}` | `app.ts:236` | `FightArenaService.swift` | grep: 0 |
| `/orders/standings` (topluluk) | `orders.route.ts:15` (mount `app.ts:241`) | `OrdersService.swift:73` | RN'in `/orders` çağrısı farklı anlamda (bkz. 3.2/4) |
| `/chat/{blocks,reports}` + WS chat | `app.ts:291` + `wssOnline.ts` chat tipleri | `ChatViewModel.swift`, `ChatModerationService.swift` | grep: 0 |
| `/gifts` | `app.ts:293` | `GiftViewModel.swift` | grep: 0 |
| `/barters` | `app.ts:296` | `BarterViewModel.swift` | grep: 0 |
| `/trial/reforge/{start,status}` | `app.ts:242` | `ReforgeTrialService.swift` | grep: 0 |
| `/tme/home` (True Mind) | `app.ts:243` | `TrueMindService.swift` | grep: 0 |
| `/store-offers/{rail,founder,event}` | `app.ts:234` | `StoreOffersService.swift`, `OffersRailViewModel`, `FounderOfferViewModel` | grep: 0 |
| `/purchases/packs/catalog` | `purchase.route.ts:57` | `PackCatalogService.swift` | RN yalnız `POST /purchases` |
| ~~`/subscriptions/{active,purchase,restore}`~~ **SAHTE EKSİK — İPTAL** | `subscription.route.ts:34,81,110` | `SubscriptionStatusService.swift`, `IAPManager.swift` | **RN'de VAR**: `subscription.service.ts:19,42,90,117` → `SubscriptionBody`, `useSubscriptionCheck`, `useSubscriptionController`. Bkz. A10 |
| `/v3/tycoon/overload`, `/v3/badges(+/:slot/passive)`, `/v3/exchange/list` | `app.ts:338,339,341` (`/v3/exchange` **koşullu**: yalnız `LFA_ONLY_LAUNCH=false`) | `TycoonService.swift`, `LFAService.swift:105-112`, `ExchangeService.swift` | grep `v3/`: 0 |
| `/analytics/events`, `/experiments/assignments`, `/config/flags` | `app.ts:232,233,231` | `AnalyticsManager.swift`, `ExperimentManager.swift`, `RemoteConfigManager.swift` | grep: 0 (RN'de feature flag/deney/analitik istemcisi yok) |
| `/app-disclaimer` | `app.ts:186` | `DisclaimerService.swift`, `DisclaimerModal` | grep: 0 |
| `/notifications/consent/marketing` | `notification.route.ts:17` | `ConsentService.swift`, `MarketingConsentViewModel` | grep `consent`: 0 |
| `/market/{prices,chart,tickers,coins/:symbol}` | `market.route.ts:12-21` | `MarketService.swift` | RN sunucu yerine DOĞRUDAN Binance (bkz. 2.3, D.2) |
| `/refinement/{refinable-items,scrolls,sacrifice-candidates,refine-master-check}` | `refinement.route.ts:114-151` | `RefinementService.swift` (refinable-items, scrolls) | RN yalnız blueprints/preview/refine |
| `/marketplace/pairs/items/tradeable`, `/marketplace/trades/ohlc/:pairId` | `trade.pair.route.ts:123`, `marketplace.route.ts:13` | kısmen (trades) | RN'de yok |
| `/caravan/ad-reward/status` (+public SSV callback) | `caravan.route.ts:24`, `caravan.public.route.ts:10` | `CaravanSection.swift` (ad-reward) | RN AdMob SDK'sı var (`hook/ads/useRewardedAd.ts`) ama status ucunu çağırmıyor (grep `ad-reward`: 0) |

**Hiçbir istemcinin kullanmadığı sunucu uçları (ölü/gelecek):** `/clashes` (`app.ts:301`; iOS+RN grep 0), `/photon` (`app.ts:284`, koşullu; iki istemcide 0 — ama RN `constants/items.ts:24-28`'de Photon power-up sabitleri duruyor), `/v3/prompts` (`app.ts:347`, LFA_ONLY_LAUNCH kapalı + stub), `/memory-cores/{mode,distribution,pool-transfer}` (`memoryCore.route.ts:44-101`; iki istemci de yalnız strategy-mode'a dokunuyor — RN yanlış yoldan), `/pre-registrations` (`app.ts:182`), **mount edilmemiş `role.route.ts` (9 uç) + `permission.route.ts` (5 uç)** — dosya var, `app.use` yok (grep: 0) → erişilemez yüzey, `/barters|/gifts` RN tarafı (yukarıda), `/lfa/debug` (`lfa.route.ts:39`), `/intel/leaderboard/streak` RN tarafı.

### 3.4 Negatif tarama özeti (RN kaynak ağacında 0 geçen yol önekleri)

`daily-challenge, daily-return, quests, season, events, vip, fight-arena, chat, gifts, barters, analytics, experiments, config/flags, store-offers, trial, tme, users/guest, identity-claim, cosmetics, v3/, intel, active-intel, processing-queue, memory-cores` — hepsi 0 eşleşme (grep, `src/**/*.ts(x)`); tek istisna `purchases` (1 dosya: `caravan.service.ts:127`).

## 4. VERİ MODELLERİ (RN tipleri ↔ Prisma ↔ Swift)

### 4.1 Cüzdan / MemoryCore — EN BÜYÜK model kayması

| Alan | RN `IWallet` (`services/profile/profile.types.ts:56-70`) | Prisma `MemoryCore` (`schema.prisma:185-210`) | iOS `UserWallet` (`Model/UserWallet.swift:10-36`) |
|---|---|---|---|
| Bakiye | `usdBalance`, `usdReserved` (string) | `p1xBalance`, `p1xReserved` (Decimal 36,0) | `p1xBalance`, `p1xReserved` (String) |
| Strateji | `'BARBELL' \| 'SIGNAL_FOLLOW'` | `BARBELL \| MISSION_FOLLOW` | String (`isBarbellActive`) |
| Market tavanı | — | (hesaplanır: `memoryCore.strategy.ts`) | `marketAvailableP1x: String?` |
| Solana | `solanaPublicKey`, `solanaLinkStatus` | YOK (grep `solana`: 0 model alanı) | YOK |
| Havuzlar | `poolBalances[].pool: MAIN/ACTIVITY/TERMINAL/MARKET`, `usdBalance` | `MemoryCorePoolBalance` + `enum MemoryCorePool` aynı 4 değer (`schema.prisma:2105`) | `poolBalances: [PoolWallet]` |
| Tycoon | — | `lastTycoonClaimAt` (`schema.prisma:202`) | (tycoon akışı `/v3/tycoon` üzerinden) |

Sonuç: RN cüzdan modeli USD+Solana neslinde kalmış; sunucu yanıtı `p1xBalance` döndürdüğünde RN'in `usdBalance` alanı `undefined` kalır (RN `parseFloat(oldData.usdBalance || '0')` — `hook/click.hook.ts:22`).

### 4.2 Pozisyon / ActiveMission

| Alan | RN `IPosition` (`services/market/market.types.ts:1-31`) | Prisma `ActiveMission` (`schema.prisma:952-1006`) | iOS `Position` (`Model/Position.swift:11-47`) |
|---|---|---|---|
| Ortak | id, symbol, side(LONG/SHORT), leverage, entryPrice, sizeUsd, marginUsd, liquidationPrice, pnlUsd, stopLossPrice, takeProfitPrice, openedAt, fee, actioned; ITrades: closedAt/closePrice/closeReason | DB adları farklı (deploymentIndex/energyP1x/baseEnergy) ama API mapper'ı istemci adlarına çevirir | Aynı ortak alanlar |
| RN'de OLMAYAN | — | `keyboardLevel` (`:960-966`), `settledP1x` (`:985-989`), `missionLocked`, `mode`, `source` | `keyboardLevel:27`, `direction:22`, `mode:41`, `source:42`, `signalLocked:43`, `tpSlBand:47` |
| CloseReason | `LIQUIDATION/STOP_LOSS/TAKE_PROFIT/MANUAL` (`market.types.ts:30`) | `ActiveMissionCloseReason` enum (`:1965`) | String |

### 4.3 Kullanıcı

| Alan | RN `IProfile` (`profile.types.ts:14-23`) | Prisma `User` (`schema.prisma:68-184`) | iOS `AppUser` (`Model/AppUser.swift:4-24`) |
|---|---|---|---|
| Ortak | id, name, username, email, avatarUrl, createdAt, isVerified | aynı çekirdek | aynı çekirdek + identities/provider/platform/status/lastLoginAt |
| RN'de OLMAYAN | — | `isGuest`, `linkedAt`, `identityNamedAt`, `renameCount` (`:100-111`), `showcaseSlotBonus`, `nameColor` (`:85-93`), `birthDate`, `isSuspended`, `isBot` | iOS misafir/kozmetik akışları bu alanları kullanır (GuestSession, NameColorSheet) |

### 4.4 Item / UserItem

| Alan | RN `IUserItem` (`services/inventory/inventory.types.ts:31-42`) | Prisma `UserItem` (`schema.prisma:362-386`) | iOS `UserItem` (`Model/UserItem.swift:11-45`) |
|---|---|---|---|
| Ortak | id, itemId, itemCode, quantity, availableQuantity, level, consumable, name, description, imageUrl, createdAt | quantity, level + Item ilişkisi | aynı ortak küme |
| RN'de OLMAYAN | — | `origin` ("PURCHASE"/"EARNED", `:368-373` nakit→Gold aklama koruması), `masteryCount`, `gildedAt` (`:377-382` veteran yaldız) | `origin:45` (+`giftable` türevi `:59`), `masteryCount:25`, `gildedAt:26`, `isGilded:47` |

### 4.5 Sinyal / Mission

| Alan | RN `ICurrentSignal` (`SignalContent/services/signal.types.ts:13-27`) | Prisma `Mission` (`schema.prisma:1019-1051`) | iOS `SignalData` (`Model/SignalData.swift:11-34`) |
|---|---|---|---|
| Ortak | truePositionLabel, currentMarket, marketTrend, trendValue, mediumTermProbability, mtpiValue, longTermProbability, ltpiValue, description, assets | aynı çekirdek | aynı çekirdek (asset'te `missionId` alanı — yeni adlandırmanın izi) |
| RN'de OLMAYAN | — | `warningLabel`, `reasoning`, `executeAllowed`, `executeRules`, `executeCount`, `reactionCount` | `warningLabel:13`, `reasoning:14`, `executeAllowed:23`, `executeCount:24`, `reactionCount:25` |
| Kart tarafı | `ISignalCard` (`signal.types.ts:34-45`): status, entryAt/exitAt, officialEntryAt/ExitAt, officialPnlPercent, playerPnlPercent, cycleId, assets — iOS `SignalCard.swift:15-19` ile birebir | `MissionCycle`/`UserMissionSession` | birebir |

### 4.6 Sunucuda olup RN'de HİÇ tip karşılığı olmayan model aileleri

`SeasonDefinition/UserSeasonProgress` (schema:2975-3087), `LiveEvent/UserLiveEventEntry` (3089-3150), `VipTierConfig/UserVipStatus` (3151-3221), `QuestDefinition/UserQuestAssignment` (2873-2918), `DailyReturnClaim/Slot` (2776-2813), `FightArenaRun/FightKataProgress` (2919-2974), `TmeState/TmeDay/TmeSealGrant` (3305-3392), `OrderContribution/OrderMembership/…` (3222-3304), `ChatMessage/UserBlock/ChatReport` (3489-3551), `Barter/BarterItem` (3552-3605), `Clash/ClashPlay/ClashRank` (3606-3669), `PackDefinition` (2753), `OfferTemplate/UserOfferState` (2814-2872), `MarketingConsent` (3460), `Experiment*/FeatureFlag/AnalyticsEvent` (2611-2691), `UserTrialGrant` (2727). Karşı kanıt: RN `src/services/*/**.types.ts` dosya listesi (admin, app, auth, avatar, binance, caravan, click, favorite, friend, game, inventory, item, leaderboard, lfa, log, market, marketplace, minerift, notification, pnl, profile, refinement, signal, stats, store-item, subscription, unity) — bu ailelerin hiçbirine ait tip yok; iOS tarafında hepsi için ViewModel/Model mevcut (bölüm 3.3 kanıtları).

---

## 5. İÇERİK PAKETLERİ / SEED KARŞILAŞTIRMASI

| İçerik | Android RN | iOS | Server |
|---|---|---|---|
| Item kod evreni | `src/constants/items.ts:5-29` — `ITM_101..ITM_104` (SPEED_MASTER, FIRE_MASTER, ONEGETSU, FIRE), `CPS_MASTER`, `MUGETSU_MASTER`, GOLD, 2 scroll, 4 Photon power-up | Swift kaynaklarında `ITM_001..ITM_015`, `APS_MASTER`, `ATACK_MASTER`, `OMEGATSU_MASTER`, `ULTIMATE_MASTER`, `FIRE_MASTER`, `REFINE_MASTER` (repo grep sayımı) | `seed/item.seed.json`: `ITM_001..ITM_011, ITM_013, ITM_015`; `seed/master-items.seed.ts`: `APS_MASTER, ATACK_MASTER, GOLD, OMEGATSU_MASTER, ULTIMATE_MASTER, +2 scroll`; `lfa.service.ts:177-191` ATACK/APS/OMEGATSU efektleri |
| → Fark | RN'in `ITM_101-104`, `CPS_MASTER`, `MUGETSU_MASTER` kodları sunucu seed'inde YOK (grep: 0) → RN statik LFA item tanımları bayat; `SPEED→APS(?), MUGETSU→OMEGATSU` yeniden adlandırması RN'e yansımamış | iOS sunucuyla uyumlu | — |
| Kozmetik içerik hatları | YOK (RN'de içerik paketi kavramı yok) | `ContentPacks/bushido-content-pack.md` (Bushidō hattı: B1-B8 maddeleri, vitrin kuralları) + `gen-bushido-tiers.py` | `scripts/seed-bushido-line.ts`, `seed-tetsu-line.ts`, `seed-tempest-line.ts`, `scripts/polish-item-content.ts`, `seed/content-translation.seed.ts` |
| IAP paketleri | RN'de paket kataloğu yok (yalnız kervan item IAP'i — `useIAPController.ts:43` `googleProductId` eşleşmesi) | `PackCatalogService.swift` → `/purchases/packs/catalog`; Founder/Starter offer'ları (`FounderOfferViewModel`) | `seed/packdefinition.seed.json`, `scripts/seed-founder-pack.ts`, `seed-starter-pack.ts`, `seed-starter-pack-499.ts`, `seed-offer-templates.ts` |
| Sezon içerikleri | YOK | Highway Pass ekranı | `scripts/seed-season.ts`, `seed-season-2.ts`, `seed-season-3.ts`, `enrich-season*-items.ts` |
| Günlük ödül/quest/etkinlik | YOK | DailyReturn/Quest/Events ekranları | `scripts/seed-daily-rewards.ts`, `seed-quests.ts`, `seed-events.ts`, `seed-vip-tiers.ts` |
| Coin listesi | 9 coin — `src/constants/coins.ts` | 3 coin (SOL/ETH/BTC) — `NewComponents/Crypto/Coins.swift:12` + `CryptoView.swift:857` | 3 sembol — `features/market/binance.service.ts:13-17` SYMBOL_MAP |
| Yerelleştirme | `src/localization/locales/en.json` + `tr.json` (1157'şer satır, i18next) | `Localization/en.lproj/Localizable.strings` + `tr.lproj` (+ `LanguageManager.swift`) | `resolveLocale` middleware + `ContentTranslation` modeli (`schema.prisma:3393`) + şablon locale çözümü |
| Statik görsel sabitleri | `src/constants/images.ts`, `icons.ts` (Firebase Storage URL'leri — ör. `items.ts:53` onegetsu.png) | `Assets.xcassets` (StreakBadge T1-T7 imageset'leri, gold_icon, coin ikonları) | görseller `Item.imageUrl` alanından |
| → Fark | RN item görselleri Firebase Storage URL'sine gömülü | iOS streak rozetleri YERELDE (StreakBadgeT1-T7) — RN'de streak rozeti yok | — |

---

## 6. GÖRSEL / TASARIM

| Boyut | Android RN | iOS | Fark |
|---|---|---|---|
| Font | Inter (Bold/Medium/Regular) — `src/theme/typography.ts` (`Inter-Bold`, `moderateScale`) + CLAUDE.md "Fonts: Inter family" | Inter (18pt ailesi; `dmSans()` çağrıları Inter'e delege) — `Extensions&Enums/Font.swift:3-31` | AYNI aile; iOS tek-dil konsolidasyonunu not düşmüş |
| Ana marka rengi | Teal: `primary #0E7471`, `primaryActive #00E6CF` — `src/theme/colors.ts:2-3` | `brandCyan #2DD4A8` — `Color.swift:73` | FARKLI yeşil-cam göbeği; iki ayrı marka tonu |
| Zemin | `black #121212`, `black2 #031822`, `cardBg #001E2B`, `surface2 #020E14` — `colors.ts:17-30` | `deepNavy #0A1128`, `bgDeepEnd #1A2345` — `Color.swift:79-82` | RN koyu-teal zemin, iOS lacivert zemin |
| Kâr/zarar | `pnlPositive #00B37A`, `pnlNegative #FF4F58` (+`tradeBuy #00CD87`, `tradeSell #FF4F58`) — `colors.ts:60-70` | `brandGreen #10B981`, `brandRed #EF4444` — `Color.swift:85-86` | Farklı yeşil/kırmızı tonları |
| Ortak DNA | `surface2: '#020E14'` — `colors.ts:29` | `inkOnAccent = #020E14` — `Color.swift:95` | Aynı hex — ortak köken izi |
| Tier renkleri | WS tiplerinde tier adları var, renk sabiti yok | `tierParagon #3B82F6`, `tierAncient #F97316`, `tierPrimal #EF4444` — `Color.swift:127-133`; abonelik tier'ları `:237-245` | iOS'ta tier görselleştirme sistemi; RN'de yok |
| Coin renkleri | `CoinIcon.tsx` bileşeni | `coinBTC #F7931A, coinETH #627EEA, coinSOL #9945FF` — `Color.swift:136-138` | iOS sabit palet |
| Tema modu | Açık/koyu tema: `providers/ThemeProvider` (`CryptoHighway/index.tsx` `theme.colors.background` kullanımı) | Koyu odaklı tek dil; `MainTabView.swift:184-185` "dark"/"light" case'leri mevcut | RN çalışma zamanı tema nesnesi; iOS statik token disiplini ("hardcoded hex YASAK" — `Color.swift:11`) |
| Hareket/efekt dili | Reanimated v4 + `ConfettiOverlay.tsx`, `DynamicIslandNotification.tsx` | `RDLMotion.swift`, `AmbientBreath.swift`, `StarfieldBackdrop.swift`, `HoloFrame.swift`, `LFASlashFX.swift`, `MatrixRainView.swift`, `FrameRatePump.swift` (120Hz bütçesi), SFX+haptic (`SFXManager`, `HapticManager`) | iOS'ta çok daha derin "juice" katmanı; RN'de temel animasyonlar |
| Ölçekleme | `horizontalScale/verticalScale/moderateScale` — `src/utils/metrics.ts` | SwiftUI yerleşik + `TrueScale.swift` | Farklı yaklaşımlar |

---

## 7. ÇAPRAZ DENETİMDE EKLENEN EKSENLER (ilk sürümde hiç bakılmamıştı)

### 7.1 IAP ürün kimliği (SKU) eşleşmesi — İKİNCİ TUR'DA BÜYÜK ÖLÇÜDE DÜZELTİLDİ

> **🔴 GERİ ÇEKME NOTU (ikinci tur çapraz denetim, 2026-08-27).** Bu bölümün ilk sürümü **PARA KARARI doğuracak desteksiz iddialar** içeriyordu; dördü geri çekildi/düzeltildi.
> **Kök neden:** kimlik evrenini üreten grep (`grep -rhoE "'com\.cryptohighway\..." prisma scripts src`) **`src/logs/` dizinini de tarıyordu**; negatif-test koşusunun log çıktısı kimlik evrenine karıştı. Komut `prisma scripts src/seed` ile daraltılıp yeniden ölçüldü.

Ödeme akışının sessiz kırılma noktası burasıdır: SKU kayması **hata mesajı üretmez**. Ama bu bölümün ilk sürümündeki kaymaların çoğu **gerçek değildi** — aşağıdaki tablo yalnız depo kanıtıyla ayakta kalanları taşır.

**Şema zorlaması:** `StoreProduct.googleProductId @unique` + `appleProductId @unique` (`schema.prisma:432-433`), `PackDefinition.appleProductId @unique` + `googleProductId @unique` (`:2820-2821`) → aynı kimlik iki satırda duramaz; **lehçe çoğalması doğrudan katalog bölünmesi demektir.**

| Taraf | Kimlik kaynağı | Kanıt |
|---|---|---|
| iOS | **Derleme-zamanı gömülü**: `com.cryptohighway.sub.{basic,premium,pro,ultimate}`, `com.cryptohighway.pack.{founder,starter,hpremium}` | Swift kaynak grep'i (`com.cryptohighway.*` literalleri) |
| RN | **Gömülü SKU YOK** — sunucudan `googleProductId` okur | `hook/iap/useIAPController.ts:43`; `grep "com.cryptohighway" src` → 0 |
| Server | Tek otorite; iki **seed tablosu** (`StoreProduct` + `PackDefinition`) aynı ürünü ayrı ayrı tanımlar | `src/seed/*.seed.json` grep'i |

**Sunucu katalogundaki tam kimlik evreni — DARALTILMIŞ grep (`prisma scripts src/seed`, 2026-08-27):**

`sub.basic` · `sub.premium` · `sub.pro` · `sub.ultimate` · `pack.founder` · `pack.starter` · `pack.starter.google` · `pack.starter099` · `pack.hpremium.s1/s2/s3` · `gold_tier_1` · **`gold_tier2`** · **`gold_tier3`** · `starter_pack` *(yalnız ölü-SKU temizlik script'inde, Apple kimliği)* — artı 4 Android placeholder: `hpremium_s1/s2/s3_android_placeholder` · `season1_premium_pass_android_placeholder`.

**GERİ ÇEKİLEN iddialar (ilk sürümde 5 kayma denmişti; 3'ü yanlıştı):**

| ❌ İlk sürümdeki iddia | Ölçüm | Hüküm |
|---|---|---|
| "`test.*` (7 kimlik) + `yok.boyle.*` tuzakları üretim kataloğunda; `@unique` slot işgal eder, admin ekranında karışır" | `grep -rn "yok\.boyle\|test\.sub\|test\.pack\|test\.item\|test\.topup" src/seed prisma scripts` → **0** | **TAMAMEN YANLIŞ — KALDIRILDI.** Bu kimlikler yalnız `tests/purchase/*.test.ts` ve `src/logs/application-2026-08-14.log` içinde, negatif test koşusu çıktısı olarak var. Katalogda hiç yok. "@unique slot işgali / admin karışması" hükmü **mesnetsizdi** |
| "`sub.pro` **ve** `sub_pro` katalogda yan yana; ölü abonelik planı üretir" | Alt çizgili biçimler **hiçbir seed'de yok**. Tek geçtikleri yer `src/scripts/fix-storeproduct-alignment.ts:29-31`, orada `OLD` sabitleri olarak **silinmek üzere** duruyorlar (`:189-190` DELETE dalı). `storeproduct.seed.json:28-53` yalnız nokta lehçesini taşır | **YANLIŞ — DÜZELTİLDİ.** "Prod-DB'de iki lehçe yaşıyor" varsayımı **depo kanıtı değildir**; depoda görünen tam tersi: lehçe temizliği için yazılmış bir migrasyon script'i |
| "Starter Pack Android'de satın alınamaz (Play Console'da karşılığı yok)" | `com.cryptohighway.pack.starter.google` placeholder değil, **geçerli formatta bir Play SKU'su**. "Play Console'da karşılığı yok" iddiasının depoda hiçbir kanıtı yok | **DESTEKSİZ — DÜZELTİLDİ.** Gerçek kusur farklı ve aşağıda madde 2'de |
| "`starter_pack` ölü bir Google SKU'su" | `scripts/seed-offer-templates.ts:19`'daki `starter_pack` bir **OfferTemplate `code`'u**, SKU değil. `com.cryptohighway.starter_pack` ise `deactivate-dead-starter-sku.ts:40`'ta `DEAD_APPLE_ID` — yani **Apple** kimliği | **YANLIŞ SINIFLANDIRMA — DÜZELTİLDİ** |

**Ayakta kalan + yeni bulunan kaymalar (3):**

1. **✅ hpremium Android kimlikleri placeholder — DOĞRULANDI, ama çerçeve düzeltildi.** `packdefinition.seed.json:74,86,98` + `storeproduct.seed.json:76,84,92` gerçekten `*_android_placeholder` taşıyor. **KRİTİK ATLAMA (ilk sürümde gözden kaçtı):** üç hpremium paketinin **hepsi `"active": false`** (`packdefinition.seed.json:68,80,92`) → Highway Pass premium **bugün iOS'ta da satılmıyor**. Dolayısıyla "Android'de satın alınamaz" çerçevesi YANLIŞ öncelik yaratıyordu. Doğru hüküm: **ürün henüz yayında değil; ama yayına alınırsa Android kimliği placeholder olduğu için Android'de listelenmez.** Bu bir *bugünkü gelir kaybı* değil, *yayın öncesi kapatılması gereken borç*.
2. **🔴 İki seed tablosu `pack.starter` için FARKLI googleProductId tutuyor — GERÇEK ve CANLI.** `StoreProduct` (`storeproduct.seed.json:60`) = `com.cryptohighway.pack.starter` ↔ `PackDefinition` (`packdefinition.seed.json:23`) = `com.cryptohighway.pack.starter.google`. Aynı ürün, iki tabloda iki farklı Google kimliği. Üstelik `starter_499` **tek `active:true` pakettir** (`packdefinition.seed.json:45`; diğer 5'i false) → bu uyuşmazlık **gerçekten canlı olan tek ürünü** etkiliyor. Android tarafında hangi tablonun okunduğuna göre satın alma doğrulaması eşleşmeyebilir.
3. **🔴 Aynı sınıf kusur `s1` için de var — YENİ.** `storeproduct.seed.json:76` = `season1_premium_pass_android_placeholder` ↔ `packdefinition.seed.json:74` = `hpremium_s1_android_placeholder`. Aynı ürün, iki tabloda **iki farklı kimlik** — üstelik ikisi de farklı placeholder adlandırma şeması kullanıyor. (s2/s3'te iki tablo hemfikir; kayma yalnız s1'de.)

**Yan not (kayma değil, tutarsızlık):** `gold_tier_1` ↔ `gold_tier2`/`gold_tier3` — alt çizgi konumu tutarsız, ama üçü de tek tabloda ve çakışma üretmiyor.

**Düzeltilmiş risk hükmü:** İlk sürümün "Android'de ürünler satın alınamaz, doğrudan gelir kaybı" hükmü **abartılıydı**. Depo kanıtıyla ayakta kalan gerçek risk: **`StoreProduct` ile `PackDefinition` aynı ürün için ayrı `googleProductId` tutabiliyor ve şema bunu engellemiyor** (her tablo kendi içinde `@unique`, tablolar arası tutarlılık kısıtı YOK — `schema.prisma:432-433`, `:2820-2821`). Bu, bugün tek canlı paketi (`starter_499`) ve yarın açılacak s1 pass'ini etkiliyor. Öncelik: (a) iki seed tablosunu tek kaynaktan üret ya da tutarlılık testi ekle, (b) hpremium placeholder'larını **yayın öncesi** gerçek Play ürünleriyle değiştir, (c) `fix-storeproduct-alignment.ts`'i prod'da çalıştırıp lehçe temizliğini kapat.

### 7.2 Yetki + oran-sınırı matrisi (güvenlik ekseni — üç raporda da SIFIRDI)

| Öğe | Server | iOS | Android RN |
|---|---|---|---|
| Adlandırılmış limiter | **10 örnek + 1 fabrika**: `registrationLimiter`, `loginLimiter`, `guestBirthLimiter`, `identityClaimLimiter`, `verificationCodeLimiter`, `authenticatedUserLimiter`, `ingestLimiter`, `networkShieldLimiter`, `uiLogDeviceLimiter`, `uiLogNetworkLimiter`, `createRateLimiter` (grep `[a-zA-Z]+Limiter` src) | 5xx/timeout'ta tek transient retry (`APIClient.swift:178-182,259-269`) | 429 için özel dal YOK; retry yalnız abort/`network request failed` (`apiClient.ts:219-236`) → limit yiyen kullanıcı jenerik hata görür |
| `requirePermission` | Route dosyalarında **98 kullanım** | Admin yüzeyi yok → hiç tetiklemez | **Tek admin istemcisi** — 98 ucun büyük kısmını yalnız RN çağırır, ama 403'ü D.19 gereği ayırt edemez |
| Rol/izin okuma yüzeyi | `role.route.ts` (9 uç) + `permission.route.ts` (5 uç) **mount EDİLMEMİŞ** (`grep -rn "role.route\|roleRouter\|permission.route\|permissionRouter" src` → 0) | — | `GET /roles` çağrılır → 404 (C16) |
| Misafir doğum-tarihi kapısı | `guestBirthLimiter` (`user.route.ts:122`) | `AgeGateField.swift` | Yaş kapısı yok (B2) → limiter hiç devreye girmez |

**Hüküm:** Sunucu, yetki ve oran-sınırını istemciden bağımsız uygular; ama **hiçbir istemci bu sözleşmenin farkında değil**. En somut açık: rol/izin yönetim yüzeyi HTTP'den erişilemez olduğu hâlde tek admin istemcisi (RN) onu çağırmaya çalışıyor.

---

### 7.3 🔴 YAŞ KAPISI (17+) — sunucu ZORUNLU tutuyor, Android'de HİÇ YOK *(üçüncü turda eklendi — raporun en yüksek etkili tek bulgusu)*

| Taraf | Kanıt | Davranış |
|---|---|---|
| **Server** | `assertAdult()` — `src/features/user/user.mapper.ts:44`, sabit `MIN_SIGNUP_AGE = 17`; çağrı noktası `user.controller.ts:117` — hem `POST /users` (normal kayıt) hem misafir ucunda | `birthDate` **yoksa → 400 `VALIDATION_ERROR`**; 17 yaş altıysa → **403 `AGE_REQUIREMENT_NOT_MET`**. Kayıt sözleşmesinin **zorunlu** alanı |
| **iOS** | `AuthViewModel.swift:450,480,496,508` doğum tarihini gövdede gönderiyor; UI tarafı `View/Auth/AgeGateField.swift`; misafir tarafında `guestBirthLimiter` (`user.route.ts:122`) | Kapı tam kurulu — kullanıcı yaşını girer, sunucu doğrular |
| **Android RN** | `grep -rn "birthDate" src` → **0 eşleşme** (tüm RN deposu). `src/screens/Registration/` içinde yaş/doğum alanı yok | **Kayıt gövdesi `birthDate` taşımıyor → sunucu 400 döndürür → kayıt akışı SONDA patlar** |

**🔴 KÖK NEDEN BAĞLANTISI (iki bağımsız yöntem aynı kırığın iki ucunu buldu):** `02-android-bug-ux-analizi.md`'deki **K7** bulgusu — canlı emülatör testinde "kayıt akışı sonda garantili patlıyor" — davranışsal uçtu, nedeni görünmüyordu. Bu rapor kod karşılaştırmasıyla nedeni veriyor: **Android hiç doğum tarihi göndermiyor, sunucu onsuz kayıt kabul etmiyor.** Canlı test (02) semptomu, kod diff'i (03) mekanizmayı belgeledi; ikisi tek bulgudur. Düzeltme tek yerde: RN Registration'a doğum tarihi alanı + gövdeye `birthDate` eklemek.

**Regülasyon boyutu:** Ürün sözleşmesi **17+**'dır. `10-pazarlama-oyuncu-bulma-plani.md`'deki **IARC "Everyone" ↔ ürün 17+ uyumsuzluğu** uyarısının dayandığı kod-düzeyi kanıt budur: sunucu 17 altını reddediyorsa mağaza derecelendirmesi de 17+ olmak zorundadır. Ayrıca yaş kapısı olmayan bir istemci, çocuk-veri rejimlerinde (COPPA/KVKK küçük rızası) kapıyı **istemci tarafında** hiç kurmamış sayılır.

**Kategori yerleşimi:** **B2** (Android'de EKSİK — yeniden derecelendirildi 🔴) + **D.24** (davranış farkı: kayıt gövdesi sözleşmesi) + regülasyon riski işareti.

### 7.4 🟠 Abonelik iptal / yönetim akışı — asimetrik *(üçüncü turda eklendi)*

| Taraf | Kanıt | Davranış |
|---|---|---|
| **Android RN** | `hook/useSubscriptionController.ts:180` — Play Store abonelik yönetimine **deep-link** atıyor | Kullanıcı uygulama içinden iptal yoluna ulaşabiliyor |
| **iOS** | `showManageSubscriptions` (StoreKit 2 API) **hiç geçmiyor**; yalnız düz metin bilgilendirme (`DisclaimerViewModel.swift:291`). `AccountInfo.swift:504` kullanıcıya *"aktif abonelikler hesap silmeyle iptal olmaz"* diyor — **ama iptal yolu VERMİYOR** | Kullanıcı uyarılıyor, ama uyarının gereğini yapacak düğme yok → Ayarlar'a manuel gitmesi gerekiyor |

**Hüküm:** Bu, nadir bir ters-yön asimetridir — **Android burada iOS'tan ileride.** iOS'ta risk çift katmanlı: (a) UX çıkmazı (uyar ama yol verme), (b) Apple inceleme yüzeyi — abonelik yönetimine erişilebilir bir yol beklenir. `AccountInfo.swift:504`'ün metni, eksikliğin **bilindiğini** gösteriyor.

### 7.5 Veri dışa aktarma (GDPR m.20 — taşınabilirlik): ÜÇ PLATFORMDA DA YOK *(üçüncü turda eklendi)*

Sunucuda kullanıcı verisini dışa aktaran **hiçbir uç yok** (`export`/`data-portability`/`download-my-data` taramaları → **0 eşleşme**). Bu bir asimetri **değil**, üç tarafta birden ortak boşluktur — bu yüzden A/B/C/D kategorilerine değil, **D.23 hesap silme ekseninin yanına regülasyon notu** olarak düşülüyor. Silme (m.17) ile taşınabilirlik (m.20) aynı denetim başlığı altında sorulur; biri kapatılırken diğeri de planlanmalıdır.

---

## A) AYNI OLANLAR (iki/üç tarafta birebir örtüşen — 31 kalem)

> **Çapraz denetim düzeltmesi:** A10 (AdMob) ve A22 (push kaydı) bu listeden ÇIKARILDI — ikisi de "kod var" ile "kod çalışır"ı karıştırıyordu. A10 slotu, sahte-eksik olarak B17'de duran **abonelik kullanıcı yüzü** ile dolduruldu; eski A10 → C22 (Android fazlası), eski A22 → D.17 (davranış farkı). A29 daraltıldı (bkz. D.18/B44). Numaralar sabit tutuldu; A22 satırı boştur → **31 kalem**.

| # | Kalem | RN kanıtı | iOS kanıtı | Server kanıtı |
|---|---|---|---|---|
| A1 | Firebase Auth + Bearer ID token | `apiClient.ts:307-310` (`getIdToken`), `auth.service.ts:111-143` (email+Google) | `SessionManager.swift:102-135` (`Auth.auth()`), `Service/Firebase/FirebaseAuth.swift` | `authenticator` middleware (`app.ts:218`) |
| A2 | E-posta/kullanıcı adı kontrol uçları | `auth.service.ts:52,69,91` | AuthService ("/auth/check-username") | `auth.route.ts:198,240,275` |
| A3 | OTP doğrulama + şifre sıfırlama | `auth.service.ts:160-231` | "/auth/verifications(+/confirm)", "/auth/reset-password" | `auth.route.ts:67,119,160` |
| A4 | Kayıt akışı: avatar seç → kullanıcı adı → şifre | `src/screens/Registration/` + `useAvatarSelect.tsx` | `View/Auth/CreateAccount/*` | `POST /users` (`user.route.ts:116`), `GET /avatars` (`avatar.route.ts:33`) |
| A5 | Onboarding + Splash | `OnboardingScreen/`, `SplashScreen/` | `Onboarding.swift`, `SplashVideoView.swift` | — |
| A6 | Activity hub (PnL kartları + modül kartları) | `ActivityScreen/` | `ActivityView.swift` + `NewComponents/Activity/*` | `/pnl/stats` (`p1xelScore.route.ts:25`) |
| A7 | Terminal: kervan rotasyonu + topups | `TerminalScreen/Contents/CaravanContent` + `caravan.service.ts` | `TerminalCaravanView.swift`, `CaravanService.swift:52` | `caravan.route.ts:16-17` |
| A8 | Terminal: esnaf/merchant bölümü | `TerminalScreen/Contents/MerchantContent` | `TerminalMerchantsCard.swift` | `marketplace/vendor/` klasörü |
| A9 | IAP makbuz doğrulama `POST /purchases` | `caravan.service.ts:127` (GOOGLE) | `PurchaseService.swift` (APPLE) | `purchase.route.ts:58` + `google.adapter.ts` + `PaymentProvider` enum |
| A10 | **Abonelik kullanıcı yüzü** (plans/active/purchase/restore) — *eski B17'den taşındı, sahte eksikti* | `services/subscription/subscription.service.ts:19,42,90,117` + `components/Sheet/SubscriptionBody/`, `hook/subscription/useSubscriptionCheck.ts`, `useSubscriptionController.ts` | `ProfileSubViews/SubscriptionStatus.swift`, `IAPManager.swift` | `subscription.route.ts:34,81,110` + `subscription.plan.route.ts:62` |
| A11 | LFA tap oyunu WS protokolü (aksiyonlar + state_update/action_rejected/omegatsu_result) | `WebSocketProvider/types.ts:10,82` | `LFAStore.swift:182-283` | `lfa.socket.ts:59-324` |
| A12 | Omegatsu 3.7 sn boss fazı | `LFAScreen/index.tsx:481-488` | `LFAPlayView.swift:447` | `lfa.config.ts:3` |
| A13 | LFA Laser pasif gelir ekranı | `LFALaserScreen/` | `LFALaserView.swift` | — |
| A14 | LFA ekipman + equip/unequip API'si | `LfaEquipmentScreen/` + `/users/:id/items/equip*` çağrıları | `CryptoEquipmentView.swift` + `LFAService.swift:49-94` | `user.item.route.ts:41-188` |
| A15 | Sinyal kartı veri şekli (cycle/official vs player PnL) | `signal.types.ts:34-45` | `SignalCard.swift:15-19` | `MissionCycle/UserMissionSession` (`schema.prisma:1064-1130`) |
| A16 | Refinement `POST /refine` | `useRefinement.ts` | `RefinementService.swift` | `refinement.route.ts:105` |
| A17 | Lider tablosu `GET /leaderboards/:title` | `leaderboard.service.ts:42-45` | `LeaderBoardsService.swift:47` | `leaderboard.route.ts:243` |
| A18 | PnL istatistik + analiz uçları | `/pnl/stats`, `/pnl/analysis?period=` çağrıları | `PnlStatsService.swift` | `p1xelScore.route.ts:25,41` + `/pnl` alias (`app.ts:334`) |
| A19 | Arkadaşlık (istek/kabul/ret) | `friend.service.ts:10-102` | `FriendsService.swift` | `app.ts:286` |
| A20 | P2P item mağazası (listele/bid/satın al/satış geçmişi) | `/store/items*`, `/users/:id/store/*` çağrıları | `StoreItemsService.swift`, `BidStoreItem.swift` | `store.item.route.ts:72-202`, `user.store.route.ts:36-232` |
| A21 | Marketplace: pairs, snapshot, market buy/sell/quote, trades/me | `marketplace.service.ts:51-273` | iOS yol listesi (3.1) | `market.deployment.route.ts:118-225`, `trade.pair.route.ts:75` |
| ~~A22~~ | ~~Push bildirim: FCM + cihaz kaydı~~ → **D.17'ye taşındı**. "Kod var" ≠ "kod çalışır": RN'de hook YAZILMIŞ ama **çağıranı 0** (`grep -rn "usePushNotification" src index.js App.tsx` → yalnız kendi tanım dosyası) → cihaz kaydı fiilen yapılmaz | — | — | — |
| A23 | Bildirim tercihleri + gelen kutusu | `notification.service.ts:52-120` + `Profiles/NotificationsScreen` | `Notifications.swift` + `NotificationsPreferencesViewModel` | `notification.route.ts:11-17`, `user.notification.route.ts:38-116` |
| A24 | WS canlı besleme: onlineCount/pnlUpdate/equityUpdate/positionsDirty-Ready/presence — **fiilen iki tarafta da AKAR** (RN'e sunucunun bağlantı-anı varsayılan seti sayesinde: `wssOnline.ts:294`) | `WebSocketProvider.tsx:59-95` + `types.ts` | ViewModel grep tablosu (3.1 son satır) | `wssOnline.ts:294,451,629,694-708,732-735` — hepsi bellek-içi `ws.subscriptions` setine bakar |
| A25 | Sürüm kapısı: `/app-info/:platform` + zorunlu güncelleme ekranı | `app.service.ts:11` + `RootNavigator.tsx:70-71` | `AppInfoService.swift` + `MainFlowRouter.swift:385` | `app.route.ts:45-49` |
| A26 | UI hata logu `POST /logs/error` | `log.service.ts` | iOS yol listesi | `app.ts:184,223` |
| A27 | Profil alt ekran seti (hesap/cüzdan/envanter/arkadaş/bildirim/ayarlar/dil) | `Profiles/*` 9 ekran | `ProfileSubViews/*` + `Settings.swift` | ilgili uçlar |
| A28 | Hukuki metinler (ToU + Privacy) | `src/screens/Legal/` | `PrivacyPolicySheet.swift`, `TermsOfUseSheet.swift` | `legal.route.ts:689,715` |
| A29 | EN + TR **dil seti** aynı (yalnız dil kümesi — kapsam DEĞİL) | `locales/en.json`+`tr.json` (1157'şer satır, **685 yaprak anahtar**; en↔tr farkı 0) | `en.lproj`+`tr.lproj` (**2656 anahtar**, iki dilde birebir) | `resolveLocale` (`app.ts:132`) — **UYARI:** kapsam 685 ↔ 2656 (≈3,9×) ve RN `Accept-Language` göndermiyor → bkz. B44 + D.18. Bu satır artık YALNIZ "iki platform da EN+TR destekler" iddiasını taşır |
| A30 | Inter tipografi ailesi | `theme/typography.ts` | `Font.swift:3-31` | — |
| A31 | Showcase (vitrin) GET/POST | `ActivityScreen/services/showcase.service.ts` | `ShowcaseService.swift` | `showcase.route.ts:48-49` |
| A32 | Kullanıcı istatistik ucu `GET /statistics/:userId/:title` | sembol istatistik hook'ları | `StatisticsService.swift` | `statistics.route.ts:32` |

## B) ANDROID'DE EKSİK OLANLAR (iOS ve/veya Server'da var, RN'de YOK — 43 kalem)

> **Çapraz denetim düzeltmesi:** B17 (abonelik kullanıcı yüzü) **sahte eksikti** → A10'a taşındı (41 → 40). Yeni eksenlerden B42-B44 eklendi (40 → **43**).

RN negatif tarama yöntemi: `grep -r "<anahtar>" src` (CryptoHighwayRN kökünde, tüm dosyalar; bölüm 3.4'teki toplu tarama + kalem başına ek tarama). Sunucu mount satırları 2026-08-27'de `src/app.ts`'ten yeniden doğrulandı.

**B-Ekran/akış ve servis yüzeyi (B1-B30):**

| # | Kalem | Karşı taraf kanıtı (iOS ↔ Server) | RN'de arandı (negatif kanıt) |
|---|---|---|---|
| B1 | Misafir girişi + hesap bağlama | `View/Auth/GuestEntryView.swift`, `LinkAccountSheet.swift` ↔ `user.route.ts:162` (`POST /guest`), `:188` (`POST /me/link`) | grep `users/guest`, `me/link`: 0 dosya |
| B2 | 🔴 **Yaş kapısı (doğum tarihi) — 17+ ZORUNLU, kaydı KIRIYOR** *(üçüncü turda 🔴'ye yükseltildi — §7.3)* | `View/Auth/AgeGateField.swift` + `AuthViewModel.swift:450,480,496,508` (iOS gönderiyor) ↔ **sunucu zorunlu tutuyor**: `assertAdult()` `user.mapper.ts:44` (`MIN_SIGNUP_AGE = 17`), çağrı `user.controller.ts:117` — hem `POST /users` hem misafir ucunda | `grep -rn "birthDate" src` → **0**; `src/screens/Registration/` içinde yaş/doğum alanı yok → gövde `birthDate` taşımıyor → **400 `VALIDATION_ERROR`** (17 altı olsaydı 403 `AGE_REQUIREMENT_NOT_MET`). **`02` raporundaki K7'nin ("kayıt sonda garantili patlıyor") KÖK NEDENİ.** Regülasyon: IARC 17+ uyumu (bkz. 10 numaralı rapor) |
| B3 | Disclaimer modalı | `View/Disclaimer/DisclaimerModal.swift` ↔ `app.ts:186` `/app-disclaimer` | grep `app-disclaimer`: 0 |
| B4 | World Chat (+moderasyon) | `View/Main/Chat/WorldChatView.swift` ↔ `app.ts:291` `/chat` + WS `chat:*` (`wssOnline.ts`) | grep `'/chat`: 0 |
| B5 | Daily Challenge | `View/Main/DailyChallenge/DailyChallengeView.swift` ↔ `app.ts:352` `/daily-challenge` | grep `daily-challenge`: 0 |
| B6 | Daily Return (günlük dönüş ödülü) | `ViewModel/DailyReturnViewModel.swift` ↔ `app.ts:237` `/daily-return` | grep `daily-return`: 0 |
| B7 | Quest sistemi | `ViewModel/QuestHomeViewModel.swift` ↔ `app.ts:235` `/quests` | grep `/quests`: 0 |
| B8 | Highway Pass / Sezon | `View/Main/HighwayPassView.swift` ↔ `app.ts:238` `/season` + `scripts/seed-season*.ts` | grep `/season`: 0 |
| B9 | Live Events takvimi | `View/Main/LiveEventCalendarView.swift` ↔ `app.ts:239` `/events` | grep `events/calendar`: 0 |
| B10 | VIP durumu | `View/Main/VIP/VIPStatusView.swift` ↔ `app.ts:240` `/vip` | grep `/vip`: 0 |
| B11 | Fight Arena / DŌJŌ | `View/Main/Games/FightArena/DojoGateView.swift` ↔ `app.ts:236` `/fight-arena` | grep `fight-arena`: 0; `PVPArenaScreen/index.tsx` 18 satır, fight-arena çağrısı 0 (boş kabuk) |
| B12 | Games Hub vitrini | `View/Main/Games/GamesHubView.swift` (IN FORGING kartları `:133`) | `src/screens/` listesinde oyun vitrini ekranı yok |
| B13 | Achievements | `View/Main/Achievements/AchievementsView.swift` | grep `achievement`: ekran/servis 0 |
| B14 | Streak Hub + rozet varlıkları | `View/Main/Streak/StreakHubView.swift` + `Assets.xcassets` StreakBadgeT1-T7 | RN'de streak ekranı/rozeti 0 |
| B15 | Öğretici katman (TutorialHub + LFA öğretici + mod seçimi) | `View/Main/Tutorials/TutorialHubView.swift`, `View/Main/Game/LFAModeSelectionView.swift` | RN'de öğretici ekranı 0 (bölüm 1.2) |
| B16 | IAP vitrini + Founder/Starter offer rayı | `View/Main/Purchase/PurchaseScreen.swift` ↔ `purchase.route.ts:57` `/packs/catalog`, `app.ts:234` `/store-offers` | grep `store-offers`, `packs/catalog`: 0 |
| ~~B17~~ | ~~Abonelik kullanıcı yüzü~~ **SAHTE EKSİK — İPTAL, A10'a taşındı** | `ProfileSubViews/SubscriptionStatus.swift` ↔ `subscription.route.ts:34,81,110` | **YANLIŞTI**: RN'de kullanıcı yüzü VAR — `services/subscription/subscription.service.ts:19` (`/subscriptions/plans`), `:42` (`/active`), `:90` (`/purchase`), `:117` (`/restore`); tüketiciler `components/Sheet/SubscriptionBody/SubscriptionBody.tsx`, `hook/subscription/useSubscriptionCheck.ts`, `hook/subscription/useSubscriptionController.ts` |
| B18 | Kozmetik sistemi (showcase-slot + isim rengi) | `ProfileSubViews/ShowcaseManagement.swift`, `NameColorSheet.swift` ↔ `user.route.ts:256-258` | grep `cosmetics`: 0 |
| B19 | Identity Claim / Dojo Home | `View/Main/Identity/DojoHomeView.swift` ↔ `user.route.ts:249-250` | grep `identity-claim`: 0 |
| B20 | Topluluk Orders (doktrin standings) | `View/Main/OrderHubView.swift` ↔ `orders.route.ts:15` `GET /standings` (`app.ts:241`) | RN'in `/orders`'ı limit emir anlamında (bkz. 3.2 #4) |
| B21 | Rewards kullanıcı ekranı | `ProfileSubViews/RewardsView.swift` ↔ `app.ts:325` `/rewards` | RN'de yalnız admin reward-campaign CRUD'u |
| B22 | Hediye (Gift) | `ViewModel/GiftViewModel.swift` ↔ `app.ts:293` `/gifts` | grep `/gifts`: 0 |
| B23 | Takas (Barter) | `ViewModel/BarterViewModel.swift` ↔ `app.ts:296` `/barters` | grep `/barters`: 0 |
| B24 | TrueMind | `Service/BackendService/TrueMindService.swift` ↔ `app.ts:243` `/tme` | grep `tme`: 0 |
| B25 | Reforge Trial | `Service/BackendService/ReforgeTrialService.swift` ↔ `app.ts:242` `/trial` | grep `trial/reforge`: 0 |
| B26 | V3 katmanı (Tycoon pasif hasat + badge slotları + exchange) | `TycoonService.swift`, `View/Main/Game/PassiveHarvestSheet.swift` ↔ `app.ts:338,339,341` | grep `v3/` (ts/tsx): 0 (yalnız SVG base64 gürültüsü) |
| B27 | Analitik + deney + feature-flag istemcisi | `Service/AnalyticsManager.swift`, `ExperimentManager.swift`, `RemoteConfigManager.swift` ↔ `app.ts:231-233` | grep `analytics`, `experiments`, `config/flags`: 0 |
| B28 | Pazarlama izni (consent) | `Service/BackendService/ConsentService.swift` ↔ `notification.route.ts:17` | grep `consent`: 0 |
| B29 | Bakım (maintenance) ekranı | `View/Main/MaintenanceView/MaintenanceView.swift` | RN'de yalnız `UpdateRequiredScreen` (`RootNavigator.tsx:70-71`) |
| B30 | Sunucu piyasa proxy'si tüketimi (`/market/*`) | `Service/BackendService/MarketService.swift` ↔ `market.route.ts:12-21` (`app.ts:180`) | RN sunucu `/market`'ini hiç çağırmıyor — doğrudan Binance (bkz. D.2) |

**B-Mekanik / veri modeli / içerik / tasarım (B31-B41):**

| # | Kalem | Karşı taraf kanıtı | RN'de negatif kanıt |
|---|---|---|---|
| B31 | Pozisyon zengin alanları (keyboardLevel, settledP1x, mode, source, tpSlBand) | `schema.prisma:960-989` ↔ `Model/Position.swift:27,41-47` | `services/market/market.types.ts:1-31` tam okundu — alanlar yok |
| B32 | Item ustalık/yaldız + origin koruması | `schema.prisma:368-382` ↔ `Model/UserItem.swift:25-26,45` | `inventory.types.ts:31-42`'de yok |
| B33 | Kullanıcı misafir/kozmetik alanları (isGuest, linkedAt, nameColor, birthDate, renameCount) | `schema.prisma:85-111` ↔ `GuestSession.swift`, `NameColorSheet.swift` | `profile.types.ts:14-23`'te yok |
| B34 | P1X cüzdan modeli + marketAvailableP1x tavanı | `schema.prisma:198-199` ↔ `Model/UserWallet.swift:20-21,36` | RN `IWallet` USD neslinde (`profile.types.ts:63`; bkz. 4.1) |
| B35 | 16 sunucu model ailesinin istemci tipi (Season, LiveEvent, Vip, Quest, DailyReturn, FightArena, Tme, OrderContribution, Chat, Barter, Clash, Pack, OfferTemplate, Experiment/FeatureFlag, MarketingConsent, UserTrialGrant) | `schema.prisma:2611-3669` ↔ iOS ViewModel/Servisleri (bölüm 3.3) | RN `src/services/**/*.types.ts` dosya listesi — hiçbirinin tipi yok (bölüm 4.6) |
| B36 | Kozmetik içerik hatları (Bushidō/Tetsu/Tempest) | iOS `ContentPacks/bushido-content-pack.md` ↔ `scripts/seed-bushido-line.ts`, `seed-tetsu-line.ts`, `seed-tempest-line.ts` | RN'de içerik paketi kavramı 0 (bölüm 5) |
| B37 | Sezon/quest/daily/VIP seed içerikleri | `scripts/seed-season.ts`, `seed-quests.ts`, `seed-daily-rewards.ts`, `seed-vip-tiers.ts` ↔ iOS tüketen ekranlar (B5-B10) | RN'de tüketen yüzey 0 (bölüm 3.4) |
| B38 | Refinement gelişmiş uçları (refinable-items, scrolls, sacrifice-candidates, refine-master-check) | `refinement.route.ts:114,128,137` ↔ `RefinementService.swift` | RN yalnız blueprints/preview/refine (`hook/refinement/useRefinement.ts`) |
| B39 | Reklam ödül durumu `GET /caravan/ad-reward/status` | `caravan.route.ts:24` ↔ iOS `CaravanSection.swift` | grep `ad-reward/status`: 0 (RN'in POST'u için bkz. D.12) |
| B40 | Tier renk sistemi + coin renk paleti | `Color.swift:127-138` (tierParagon/Ancient/Primal + coinBTC/ETH/SOL) | `src/theme/colors.ts`'te tier/coin sabiti yok |
| B41 | Duyusal katman (SFX + haptik + 120Hz kare bütçesi) | `SFXManager`, `HapticManager`, `FrameRatePump.swift` (bölüm 6) | RN'de ses/haptik yöneticisi 0 (yalnız Reanimated animasyonları) |

**B-Çapraz denetimde eklenen eksenler (B42-B44) — ilk sürümde hiç bakılmamıştı:**

| # | Kalem | Karşı taraf kanıtı | RN'de negatif kanıt |
|---|---|---|---|
| B42 | **Deeplink alma yeteneği (`linking` yapılandırması)** — sunucu bildirim şablonları `deepLink` alanı TAŞIYOR (`notification/template/template.schema.ts:11,23,34,46`); iOS bunu `Utils/DeepLinkRouter.swift` (7 rota) + `Components/MainTab/PushDeepLinkHost.swift` + `AppDelegate/SceneDelegate` zinciriyle tüketir | `template.schema.ts:11,23,34,46` ↔ iOS `PushDeepLinkRouter`/`PushDeepLinkHost` | `grep -rn "linking" src/navigations/*.tsx` → **0**; `NavigationContainer`'a `linking` prop'u verilmemiş; manifest'te intent-filter yok → **`deepLink` taşıyan HER kampanya Android'de ölü**: bildirim açılır, kullanıcı ana ekrana düşer. Pazarlama tarafının en sessiz kaybı |
| B43 | **Analytics olay taksonomisi** — iOS'ta 27 adlandırılmış snake_case olay (`app_open, login, paywall_view, purchase_success, founder_offer_view/tap/purchase_success, offers_rail_view/tap, low_gold_chip_view/tap, push_preprompt_accept, onboarding_carousel_view, guest_link_self_repaired, identity_set_complete, doctrine_invested, mantra_unlocked, daily_return_scene_open` …) batch'li `POST /analytics/events` ile gider | `AnalyticsManager.swift` + `analytics.route.ts:168`; sunucu şeması `platform: z.enum(['ios','rn','server'])` (`analytics.route.ts:156`) — **`'rn'` platformu şemada BEKLENİYOR ama hiç veri göndermiyor**; sunucuda olay allow-list'i YOK (`analytics.events.ts:7`) → taksonomi tek-taraflı istemci kanonudur | RN'de analitik istemcisi 0 → **her huni/dönüşüm ölçümü yalnız iOS'u temsil eder**. Android KPI'ları (`/admin/kpi`) sistematik olarak eksik doğar; A/B kararları iOS popülasyonuyla alınır |
| B44 | **i18n anahtar kapsamı (anahtar-düzeyi diff)** | iOS `en.lproj/Localizable.strings` + `tr.lproj` = **2656 anahtar**, iki dilde birebir | RN `locales/en.json`/`tr.json` = **685 yaprak anahtar** (en↔tr farkı 0, iç tutarlılık iyi) → **~1971 anahtarlık kapsam açığı**. Fark yalnız "eksik ekran"dan gelmiyor; A29 bunu "AYNI" saymıştı — DÜZELTİLDİ |

## C) ANDROID'DE FAZLA OLANLAR (yalnız RN'de var — 22 kalem)

iOS negatif tarama yöntemi: `grep -ri <anahtar>` (CryptoHighwayIOS kökü, Pods hariç) + `View/` ve `MainFlowRouter.swift` hedef listesi (bölüm 1.2); sunucu tarafı `app.ts` mount listesi + route grep'leri.

| # | Kalem | RN kanıtı | Karşı tarafta negatif kanıt |
|---|---|---|---|
| C1 | Admin paneli — 11 modül + 8 admin alt-navigator + admin servis katmanı | `src/screens/Admin/{AppVersion,Caravan,Dashboard,Games,Items,LeaderboardRewards,Notifications,RewardCampaigns,Signals,Subscriptions,Users}` + `AdminNavigator.tsx:29-65` + `src/navigations/*ManagementNavigator.tsx` (6 dosya) + `src/services/admin/` | iOS `grep -ril admin View/`: 0 — tek admin istemcisi RN |
| C2 | Unity oyun köprüsü (MergeFall/MineRift gerçek oynanış) | `MergeFallScreen/index.tsx:4,15` + `MineRiftScreen/index.tsx:4,13` (`useUnityScene`; render `UnityGameLayer`/MainNavigator) | iOS aynı ekranlar ölü stub: `MergeFall.swift` 43 satır (`:30` `Text("MergeFall")`), `MineRift.swift` 143 satır — bkz. D.4 |
| C3 | Doğrudan Binance istemcisi (REST + WSS) | `src/services/binance/binance.service.ts:5-6` | iOS'ta doğrudan borsa çağrısı 0 — sunucu proxy'si (`MarketService.swift`; bkz. D.2) |
| C4 | 9 sembollük coin listesi | `src/constants/coins.ts:2-10` (BTC,ETH,SOL,XRP,DOGE,ADA,BNB,AVAX,DOT) | iOS 3 sembol (`NewComponents/Crypto/Coins.swift:12`); server 3 sembol (`features/market/binance.service.ts:13-17`) |
| C5 | Solana cüzdan bağlama akışı (devre dışı) | `src/screens/LinkSolanaWalletScreen/` + `MainNavigator.tsx:58-63` (yorumda) + `profile.types.ts:66-67` | iOS grep `solana`: yalnız coin adı (`CryptoView.swift:857`); `schema.prisma` grep `solana`: 0 alan |
| C6 | TerminalScreenV2 (paralel ikinci terminal) | `src/screens/TerminalScreenV2/` (9 dosya) | iOS tek terminal (`NewTerminalView.swift`) |
| C7 | Storyboard (kayıt sonrası hikâye adımı) | `src/screens/StoryboardScreen/` (7 dosya) + `AuthNavigator.tsx:66-67` | iOS'ta ayrı adım yok — kayıt sihirbazının içinde (`View/Auth/CreateAccount/*`) |
| C8 | Welcome ekranı | `src/screens/WelcomeScreen/` + `AuthNavigator.tsx:26-27` | iOS akışı `StartView`'dan başlar; Welcome yok |
| C9 | LFAMiniScreen | `src/screens/LFAMiniScreen/` + `MainNavigator.tsx:114-116` | iOS'ta mini LFA yok (`LFAPlayView.swift` tek sahne) |
| C10 | SwapDetailScreen | `src/screens/SwapDetailScreen/` + `MainNavigator.tsx:79-81` | iOS grep `swap`: ekran 0 |
| C11 | LockScreen (kilitli özellik için ayrı ekran) | `src/screens/LockScreen/` + `MainNavigator.tsx:53-55` | iOS'ta ekran değil satır-içi "IN FORGING" kartı (`GamesHubView.swift:133`) — bkz. D.16 |
| C12 | CraftBrowserScreen | `src/screens/CraftBrowserScreen/` | iOS'ta craft browser 0 (Forge = `QuantumForgeView.swift`, farklı ekran) |
| C13 | Geliştirme artıkları: TestScreen + ProPlaceholderScreen | `src/screens/TestScreen/`, `src/screens/ProPlaceholderScreen.tsx` | iOS'ta karşılıkları 0 |
| C14 | CryptoHighway/TimeMachine ekranı (içeriği tamamen yorumda) | `src/screens/CryptoHighway/index.tsx:12-14` (`<TimeMachine /> <HighwayStore />` yorumda) | iOS'ta yalnız `TimeMachine.json` Lottie varlığı; ekran 0 |
| C15 | `/click` tap-to-earn çağrısı (+1 USD optimistik) | `src/services/click/click.service.ts:6` + `hook/click.hook.ts:21-22` | server `app.ts`'te `/click` mount'u 0; iOS'ta `/click` 0 — bkz. D.1 |
| C16 | Yalnız-RN ölü uç çağrıları: `GET /lfa/stats`, `GET /roles`, `POST /caravan/ad-reward` (**3 kalem — `for-item` bu listeden ÇIKARILDI**) | `lfa.service.ts:13`; `admin/subscriptionManagement/subscriptionManagement.service.ts:116`; `caravan.service.ts:106` | server: `lfa.route.ts` yalnız `/badge,:23`+`/debug,:39`; `/roles` route dosyası VAR ama **mount edilmemiş** (`grep -rn "role.route\|roleRouter" src` → 0); caravan'da POST 0 (yalnız `GET /ad-reward/status:24`). **DÜZELTME:** `GET /marketplace/pairs/for-item/:id` ölü DEĞİL — `trade.pair.route.ts:148`'de mevcut, RN çağrısı geçerli; yalnız iOS kullanmıyor → aşağıda C22'nin altında "iOS'un bilmediği geçerli uç" olarak yer alır |
| C17 | Eski ticaret uç adı aileleri (signals/positions/wallets/orders/marketplace-orders) | bölüm 3.2 #1-7 satır kanıtları (`signal.service.ts:47-290`, `market.service.ts:104-265`, `walletScreen.service.ts:9`, `marketplace.service.ts:116-208`) | server mount'ları yeni adlarda (`app.ts:316,317,320,225`); iOS yeni adları kullanır |
| C18 | Bayat LFA item kodları (ITM_101-104, CPS_MASTER, MUGETSU_MASTER) | `src/constants/items.ts:10-18,67,76` | server `seed/`'de bu kodlar 0 (bölüm 5); iOS sözlüğü APS/ATACK/OMEGATSU |
| C19 | Photon power-up sabitleri | `src/constants/items.ts:24-28` | server `/photon` mount'u `LFA_ONLY_LAUNCH` kapısında kapalı (`app.ts:284`); iOS grep `photon`: 0 |
| C20 | Çalışma zamanı açık/koyu tema anahtarı | `src/providers/ThemeProvider/` (+`CryptoHighway/index.tsx` `theme.colors.background`) | iOS statik koyu token disiplini (`Color.swift:11` "hardcoded hex YASAK") |
| C21 | USD + SIGNAL_FOLLOW + Solana tip sözlüğü (eski nesil sözleşme) | `profile.types.ts:41,54,63,66-67` | server sözlüğü P1X + MISSION_FOLLOW (`schema.prisma:198-199,2112`); iOS P1X (`UserWallet.swift:20-21`) — bkz. D.1/D.9 |
| C22 | **GERÇEK AdMob rewarded SDK** — *eski A10'dan taşındı; "iki tarafta da var" iddiası YANLIŞTI ve raporun kendi öz.3'üyle çelişiyordu* | `react-native-google-mobile-ads` (`package.json:45`), `hook/ads/useRewardedAd.ts` (SSV `customData=userId`), manifest'te `APPLICATION_ID` + AD_ID izni; tek tüketici `WatchAdSection` (Caravan) | **iOS'ta derleme-zamanı STUB**: `Service/Ads/RewardedAdLoader.swift:27` ("SDK bağlı DEĞİLKEN proje `StubRewardedAdLoader` ile derlenir"), `:50` `final class StubRewardedAdLoader` (her zaman `.unavailable`); `grep -c GoogleMobileAds CryptoHighway.xcodeproj/project.pbxproj` → **0** (SPM paketi bağlı değil), Swift import'u da yok. Çifte karanlık: stub + `ADS_ENABLED` bayrağı. Sunucu SSV callback'i (`caravan.public.route.ts:10`) bugün **yalnız Android trafiği** görebilir |
| C22b | Yalnız-RN kullanılan **geçerli** sunucu ucu: `GET /marketplace/pairs/for-item/:itemId` | `marketplace.service.ts:72` | `trade.pair.route.ts:148` (VAR); iOS `grep for-item` → 0 → bu bir RN üstünlüğü, kırık değil |

## D) DAVRANIŞ FARKLARI (iki tarafta da var ama farklı çalışıyor — 25 kalem)

| # | Konu | Android RN davranışı | iOS / Server davranışı |
|---|---|---|---|
| D.1 | Cüzdan para birimi | USD sözlüğüyle okur; `/click` ile +1 USD optimistik yazar (`hook/click.hook.ts:21-22`, `profile.types.ts:63`) → sunucu `p1xBalance` döndürünce `usdBalance` undefined kalır, bakiye `'0'`a düşer | Server P1X (`schema.prisma:198-199`); iOS P1X okur (`UserWallet.swift:20-21`) |
| D.2 | Piyasa verisi kaynağı | DOĞRUDAN Binance REST+WSS (`binance.service.ts:5-6`), 9 sembol (`coins.ts:2-10`), grafik WebView + unpkg CDN lightweight-charts (`MarketScreen/LineChart/Chart.tsx`, `TerminalScreen/Contents/CryptoContent/components/Chart/index.tsx`) → fiyat kaynağı sunucunun likidasyon/PnL motorundan bağımsız | iOS sunucu proxy'si `/market/*` (`MarketService.swift` ↔ `market.route.ts:12-21`), 3 sembol (`features/market/binance.service.ts:13-17`) |
| D.3 | WS canlı veri aboneliği **(ÇAPRAZ DENETİMDE YENİDEN YAZILDI — eski hüküm "akış hiç gelmez" YANLIŞTI)** | Topic sözlüğü `presence \| pnl \| positions` (`WebSocketProvider/types.ts:1`); `pnl`/`positions` sunucu kabul listesinde yok (`wssOnline.ts:416-418`) ve sessizce elenir. **AMA akış yine de gelir:** sunucu bağlantı anında `ws.subscriptions = new Set(['pcs','activeMissions','presence'])` atar (`:294`) ve `positionsReady` (`:451`), `positionsDirty` (`:629`), `pnlUpdate` (`:694-708`), `equityUpdate` (`:732-735`) **bu bellek-içi sete** bakar — Redis'e değil. → RN pnl/equity/positions akışlarını ALIR. **RN'in gerçek kaybı 3 dar kalem:** (1) `ws:subs:pcs` Redis kaydı yalnız literal `'pcs'`de yazılır (`:426-427`) → RN bu sette hiç görünmez (sunucu-tarafı "kimler PCS izliyor" sayımı Android'i saymaz); (2) `watchPositions` daraltması kurulmaz (`:437`) → set boş kalır, `:699-701` guard'ı `size>0` istediği için **filtre uygulanmaz**: RN her pozisyonun tick'ini alır (fazla trafik, seçici izleme yok); (3) kendi subscribe/unsubscribe yaşam döngüsü yok — `unsubscribe` gönderirse (`:484-494`) topic'i geri açamaz, akış kalıcı kapanır. **Ek sapma:** equity alan adları eski (`balanceUsd` ↔ server `balanceP1x`) → veri gelir, ekranda `undefined` olur (D.1 ile aynı kök) | Server kabul listesi `presence \| pcs \| activeMissions \| notifications \| liveEvents` (`wssOnline.ts:34,416-420`); iOS açıkça `pcs`+`activeMissions` gönderir → Redis kaydı + `watchPositions` daraltması + yaşam döngüsü hepsi çalışır (09 raporu D.1 ile tutarlı) |
| D.4 | MergeFall / MineRift | Unity sahnesi yükler — gerçek oynanış köprüsü (`MergeFallScreen/index.tsx:4,15`, `MineRiftScreen/index.tsx:4,13`, `useUnityScene`) | iOS aynı ekranlar ÖLÜ STUB (`MergeFall.swift` 43 satır, `:30` `Text("MergeFall")`; `MineRift.swift` 143 satır) |
| D.5 | Pro sekmesi | HER ZAMAN kilitli — `ProScreen/index.tsx:4,11` odaklanınca `ProLockedScreen` basar (41 dosyalık Pro içeriği kodda ama bağlı değil) | iOS canlı trading sandbox (`ProView.swift`; server notu `app.ts:294-301` "Pro tab AKTİF") |
| D.6 | Sekme mimarisi | 5 sekme (`TerminalNavigator.tsx:156-219`: Activity/ModuleMain/ModulePro/LFA/Profile) | 3 görünür sekme + bayrakla gizleme (`MainTabView.swift:218-233`) + Side-Navigator push hedefleri (`MainFlowRouter.swift:97-147`) |
| D.7 | Giriş akışı | Kayıt/oturum ZORUNLU (`AuthNavigator.tsx`; misafir yolu yok — grep `users/guest`: 0) | iOS misafir-önce: `GuestEntryView.swift` → sonra `LinkAccountSheet.swift` ile kalıcılaştırma (`user.route.ts:162,188`) |
| D.8 | Ticaret uç sözlüğü | Eski adlar: `/signals` (`signal.service.ts:47-290`), `/positions` (`market.service.ts:104-265`), `/wallets` (`walletScreen.service.ts:9`), `/marketplace/orders` (`marketplace.service.ts:116-208`) → mount yok, sinyal/pozisyon/limit-emir/strateji akışları 404 | Yeni adlar: `/intel` (`app.ts:320`), `/active-intel` (`:302`), `/processing-queue` (`:301`), `/memory-cores` (`:225`), `/marketplace/deployments` (`market.deployment.route.ts:70-89`, mount `app.ts:308`) |
| D.9 | Strateji modu değiştirme | Değer `SIGNAL_FOLLOW` (`profile.types.ts:54`) + yol `PATCH /wallets/strategy-mode` (`walletScreen.service.ts:9`) — değer VE yol çifte kırık | Server enum `MISSION_FOLLOW` (`schema.prisma:2112`) + `PATCH /memory-cores/strategy-mode` (`memoryCore.route.ts:132`); iOS `WalletService.swift:32` |
| D.10 | IAP kapsamı | Yalnız kervan item makbuzu, GOOGLE (`hook/iap/useIAPController.ts:43`, `caravan.service.ts:127`) | iOS tam mağaza: pack kataloğu (`purchase.route.ts:57`) + offer rayı (`app.ts:234`) + abonelik satın alma/geri yükleme (`subscription.route.ts:81,110`; `PurchaseScreen.swift`) |
| D.11 | Push cihaz kaydı | `hook/usePushNotification.ts` yazılmış ama ÇAĞIRANI 0 (grep: yalnız kendi dosyası) → kayıt fiilen çalışmaz | iOS aktif kayıt: `AppDelegate.swift` (Messaging) + `/notifications/devices/register` (`notification.route.ts:14`) |
| D.12 | Reklam ödül teslimi | Sunucudan kaldırılmış `POST /caravan/ad-reward`u hâlâ çağırır (`caravan.service.ts:106`); status ucunu bilmez | Server yalnız `GET /caravan/ad-reward/status` (`caravan.route.ts:24`) + public SSV callback (`caravan.public.route.ts:10`); iOS status sözleşmesini kullanır (`CaravanSection.swift`) |
| D.13 | LFA girdi hissi | Sunucu `state_update`'ini bekleyip basar (`hook/LFA/useLFAWebSocket.ts`; aksiyonlar `WebSocketProvider/types.ts:10`), buton bazlı | iOS optimistik +10/+30 combo + stale-guard bypass (`LFAStore.swift:103-156`), swipe=Dash (`:329-333`), 120Hz/SFX/haptik (`FrameRatePump.swift`) |
| D.14 | Refinement nesli | Blueprint akışı: `/refinement/blueprints`+`preview` (`hook/refinement/useRefinement.ts`), eski alan adları (bkz. 06 raporu D7) | iOS scroll/feda akışı: `/refinement/refinable-items,scrolls,sacrifice-candidates` (`refinement.route.ts:114,128,137`); ortak kesişim yalnız `POST /refine` (`:105`) |
| D.15 | Sinyal akışı genişliği | 13 uçlu zengin akış ama eski kökte (`signal.service.ts:47-290`); `react/history/apply-orders` uçları yalnız RN sözlüğünde | iOS `/intel` üzerinde `can-execute`, `positions`, `leaderboard/{executions,streak}` (`mission.route.ts:40-166`, `app.ts:320`) |
| D.16 | Kilitli özellik sunumu | Ayrı `LockScreen`'e navigasyon (`src/screens/LockScreen/` + `MainNavigator.tsx:53-55`) | iOS satır-içi sessiz "IN FORGING" kartı — tıklanamaz placeholder (`GamesHubView.swift:133`) |
| D.17 | **Push cihaz kaydı** *(eski A22'den taşındı — "kod var" ≠ "kod çalışır")* | `hook/usePushNotification.ts` yazılmış: Android 13 izni, FCM token kaydı, topic tercihleri, foreground → query invalidation. **Çağıranı 0** — `grep -rn "usePushNotification" src index.js App.tsx` yalnız kendi tanım dosyasını döndürür → `POST /notifications/devices/register` HİÇ atılmaz; arka plan handler `index.js`'te izole. Bildirim LİSTESİ API'si (`notification.hook.ts`) çalışır, PUSH teslimi çalışmaz | iOS aktif: `AppDelegate.swift` (Messaging+APNs) + bağlamsal izin ön-kartı (`MainTabView.swift:817-827`) + `notification.route.ts:14` kaydı. **Sonuç: sunucudaki her push kampanyası Android cihazlara hiç ulaşmaz** — B42 (deeplink yok) ile birleşince Android bildirim kanalı tümden sessiz |
| D.18 | **`Accept-Language` + sunucu-tarafı yerelleştirme** | RN **hiç göndermiyor** (`grep -rn "Accept-Language" src` → 0) → `resolveLocale` middleware'i başlık yokken **`'en'`e düşer** (`middlewares/resolveLocale.ts:29-36`, mount `app.ts:132`) → item adları, mağaza metinleri, disclaimer ve bildirim şablonu metinleri Türk kullanıcıda **daima İngilizce**. Uygulama kabuğu Türkçe, sunucu içeriği İngilizce → karışık dil | iOS her isteğe `Accept-Language` koyar (`Service/Core/APIClient.swift:168`) → `req.locale` doğru çözülür; tüketiciler `item.controller`, `user.item.controller`, `store.item.controller`, `disclaimer.controller`. Bu kalem A29'un "yerelleştirme AYNI" hükmünü geçersiz kılar |
| D.19 | **Hata kodu sözlüğü / hata UX'i** | `services/apiClient.ts:142-143` — payload'dan yalnız `code` okunur ve **tek özel dal `'UNKNOWN_ERROR'`** (özel loglama). `details.errors[]` alan-düzeyi doğrulama hataları HİÇ ayrıştırılmaz; `INVALID_CREDENTIAL`/`ENTITY_NOT_FOUND` ayrımı yapılmaz → 401, 403 ve 404 aynı jenerik mesaja düşer | Server `{status:'error', message, code}` + 401/403→`INVALID_CREDENTIAL`, 404→`ENTITY_NOT_FOUND` eşlemesi (`core/middlewares/error.ts:90-103`). iOS `code`'u `backendCode` olarak taşır ve `details.errors[].message` alternatifini de ayrıştırır (`APIClient.swift:14-45,82-83`) → **aynı 403 iki platformda farklı UX üretir**: iOS "aboneliğin yetmiyor" der, RN "bir hata oluştu" der |
| D.20 | **Gün sınırı / saat dilimi semantiği** | RN'de günlük sistem tüketen yüzey 0 (B5-B10) → bugün etkisi yok, **ama göç anında doğrudan hataya dönüşür**: RN'de gün hesabı yapan hiçbir katman yok, yerel hatırlatıcı zamanlayıcı yok | Sunucu gün anahtarı **YALNIZ UTC**: `daily-return.service.ts:7-12` ("Gün sınırı YALNIZ server UTC 00:00 — hiçbir fonksiyon istemciden tarih/tz almaz; tz-shopping imkânsız"), `:65` `toUtcMidnight(now)`, DB unique `[userId, dayKeyUtc]`; `daily-challenge.controller.ts:13` "current UTC day". iOS hatırlatıcıları ise **yerel takvim** kullanır: `Service/DailyReturnReminderScheduler.swift:32` `Calendar.current` → TR (UTC+3) kullanıcısında sunucu günü **03:00'te** döner, hatırlatıcı yerel gece yarısına göre kurulur → streak/daily/quest'in TAMAMINDA "dün claim ettim ama seri kırıldı" penceresi. Android'e taşınırken bu semantik açıkça UTC'ye sabitlenmeli |
| D.21 | **IAP ürün kimliği (SKU) çözümü** | RN'de **gömülü SKU YOK** — ürün kimliğini sunucudan okur (`hook/iap/useIAPController.ts:43` `googleProductId` eşleşmesi). Bu doğru mimari. **İKİNCİ TUR DÜZELTMESİ:** ilk sürümdeki "Android'de sezon premium + starter paketi satın alınamaz" hükmü **desteksizdi ve geri çekildi** (bkz. §7.1 geri çekme tablosu). Ayakta kalan gerçek kusur: **`StoreProduct` ↔ `PackDefinition` aynı ürün için farklı `googleProductId` tutuyor** — `pack.starter` (`storeproduct.seed.json:60`) ↔ `pack.starter.google` (`packdefinition.seed.json:23`), ve `season1_premium_pass_android_placeholder` (`:76`) ↔ `hpremium_s1_android_placeholder` (`:74`). hpremium placeholder'ları gerçek, ama üç paket de `active:false` → bugün **hiçbir platformda** satılmıyor | iOS SKU'ları **derleme-zamanı gömülü**: `com.cryptohighway.sub.{basic,premium,pro,ultimate}`, `com.cryptohighway.pack.{founder,starter,hpremium}`. Ayrıntılı üç-taraflı SKU matrisi ve lehçe çakışması için bkz. **§7.1** |
| D.22 | **Yetki + oran-sınırı (rate-limit) davranışı** | RN'de 429 için özel işleme YOK (`apiClient.ts` retry'ı yalnız abort/`network request failed`'e bakar, `:219-236`) → limitlenen kullanıcı jenerik hata görür ve **anında yeniden dener**; `requirePermission` reddi de D.19 gereği "bir hata oluştu"ya düşer. Admin paneli 98 `requirePermission`'lı ucu çağıran TEK istemci olduğu hâlde rol/izin okuma yüzeyi yok (`/roles` mount edilmemiş) | Sunucuda **10 adlandırılmış limiter + 1 fabrika**: `registrationLimiter`, `loginLimiter`, `guestBirthLimiter`, `identityClaimLimiter`, `verificationCodeLimiter`, `authenticatedUserLimiter`, `ingestLimiter`, `networkShieldLimiter`, `uiLogDeviceLimiter`, `uiLogNetworkLimiter` (+`createRateLimiter`); `requirePermission` route dosyalarında **98 yerde**. iOS 5xx'te retry eder (`APIClient.swift:178-182,259-269`), RN etmez → aynı hıçkırıkta iOS toparlar, RN hata gösterir. Ayrıntı: **§7.2** |
| D.23 | 🔴 **HESAP SİLME — iki platform FARKLI ŞEY siliyor** *(ikinci turda eklendi; tek gerçek kapsam boşluğu + REGÜLASYON RİSKİ)* | **RN sunucu satırını siler:** `profile.service.ts:107` → `DELETE /users/${id}` → sunucu `user.route.ts:335`. **AMA** bu uç `requirePermission('user/DELETE', ['USER'])` arkasında — yani silme, kullanıcıya özel bir "kendi hesabımı sil" akışı değil, **genel kullanıcı-yönetimi izni** üzerinden yapılıyor | **iOS sunucu satırını SİLMİYOR:** `Settings.swift:222` → `AccountInfo.swift:407` → `UserViewModel.swift:474` `FirebaseAuthService.shared.deleteAccount()` (`FirebaseAuth.swift:124`) — **yalnız Firebase auth kaydını** siler. Sunucudaki `User` satırı, cüzdan, pozisyon ve satın alma geçmişi **KALIR** → **yetim veri**. iOS kodu Apple 5.1.1(v)'i açıkça referans ediyor (`AccountInfo.swift:35`, `UserViewModel.swift:435`) → **risk biliniyor ama kapatılmamış**. Sunucuda ayrıca **kullanıcı-kendi-hesabını-silme akışı YOK** (yalnız izin kapılı `DELETE /users/:id`) |
| D.24 | 🔴 **YAŞ KAPISI — kayıt gövdesi sözleşmesi** *(üçüncü turda eklendi; ayrıntı §7.3, en yüksek etkili tek bulgu)* | Kayıt gövdesinde **`birthDate` YOK** (`grep -rn "birthDate" src` → 0) → sunucu `assertAdult()` (`user.mapper.ts:44`) kapısında **400 `VALIDATION_ERROR`** üretir → **kayıt akışı sonda patlar**. Kullanıcı hiçbir yaş sorusu görmez, hata da anlaşılmaz gelir (D.19 hata-kodu sözlüğü eksikliği bunu büyütüyor) | iOS doğum tarihini toplar ve gönderir (`AgeGateField.swift`, `AuthViewModel.swift:450,480,496,508`); sunucu `MIN_SIGNUP_AGE = 17` uygular, 17 altı → **403 `AGE_REQUIREMENT_NOT_MET`**, misafir ucunda da aynı kapı (`user.controller.ts:117`) + `guestBirthLimiter` (`user.route.ts:122`). **Bu bulgu `02` raporundaki K7'nin kök nedenidir**; canlı test + kod diff aynı kırığın iki ucu |
| D.25 | 🟠 **Abonelik iptal / yönetim yolu — TERS YÖN (Android ileride)** *(üçüncü turda eklendi; ayrıntı §7.4)* | Play Store abonelik yönetimine **deep-link** atıyor (`hook/useSubscriptionController.ts:180`) → kullanıcı uygulama içinden iptale ulaşıyor | iOS'ta `showManageSubscriptions` **hiç yok**; yalnız düz metin (`DisclaimerViewModel.swift:291`). `AccountInfo.swift:504` "aktif abonelikler silmeyle iptal olmaz" **diyor ama iptal yolu vermiyor** → UX çıkmazı + Apple inceleme yüzeyi |

**⚖️ D.23 yanına regülasyon notu (üçüncü tur, §7.5):** Hesap silme (GDPR m.17) tartışılırken **veri dışa aktarma (GDPR m.20)** de sorulur — sunucuda taşınabilirlik ucu **hiç yok** (0 eşleşme). Asimetri değil, **üç platformda ortak boşluk**; silme akışı kapatılırken aynı iş kaleminde planlanmalı.

## E) ÖZET İSTATİSTİK

### E.1 Kategori başına kalem sayıları

**Çapraz denetim SONRASI (2026-08-27 revizyonu):**

| Kategori | Kalem | Değişim | Not |
|---|---|---|---|
| **A) Aynı olanlar** | **31** | 32 → 31 (−A10 AdMob, −A22 push, +A10 abonelik; A29 daraltıldı) | Çekirdek yüzey sağlam: auth + kayıt, kervan/IAP makbuzu, P2P mağaza, marketplace buy/sell, LFA WS protokolü, arkadaşlık, bildirim tercihleri, lider tablosu, PnL uçları, **abonelik kullanıcı yüzü** |
| **B) Android'de eksik** | **43** | 41 → 40 (−B17 sahte eksik) → 43 (+B42 deeplink, +B43 analitik, +B44 i18n kapsamı) | B1-B30 ekran/servis yüzeyi, B31-B41 model/içerik/tasarım, **B42-B44 çapraz denetim eksenleri** |
| **C) Android'de fazla** | **22** | 21 → 22 (+C22 gerçek AdMob; C16 daraltıldı, C22b eklendi) | En ağır 3'ü gerçek değer (C1 Admin paneli, C2 Unity köprüsü, **C22 tek gerçek reklam SDK'sı**); 7'si bayat/ölü kalıntı |
| **D) Davranış farkı** | **25** | 16 → 22 → 23 → **25** (+D.17 push, +D.18 Accept-Language, +D.19 hata kodu, +D.20 gün sınırı/TZ, +D.21 IAP SKU, +D.22 yetki/rate-limit, +D.23 hesap silme, **+D.24 yaş kapısı, +D.25 abonelik iptali**; D.3 ve D.21 yeniden yazıldı) | En kritikleri: 🔴 **D.24 yaş kapısı (kaydı kırıyor + regülasyon)**, **D.23 hesap silme (regülasyon)**, D.1 USD↔P1X, D.8-D.9 404 uç sözlüğü, D.5 Pro daima kilitli, D.17 push kaydı çağrılmıyor. **D.25 ters yönde** (Android ileride). **D.21'in önceliği DÜŞTÜ** (§7.1) |
| **TOPLAM** | **121** | 110 → 118 → 119 → **121** | B2 kalem sayısı değişmedi, **derecesi 🔴'ye yükseldi** (§7.3) |

### E.2 Eksen bazında sayım (bu raporun kendi tablolarından)

| Eksen | Ortak | Yalnız iOS(+Server) | Yalnız RN | Kaynak |
|---|---|---|---|---|
| Ekranlar | 30 | 29 | 12 | bölüm 1.2'nin üç tablosunun satır sayıları |
| API uç aileleri | 26 (üç taraf örtüşür) | 26 (RN hiç çağırmıyor; abonelik satırı düzeltildi) + 6 ölü uç + 2 mount'suz (roles/permissions) | **10 kırık path ailesi = 31 kırık çağrı** (ORTAK TANIM, aşağı) + 1 yalnız-RN GEÇERLİ uç (for-item) | 3.1 / 3.3 / 3.2 + C16/C22b |

> **🔑 ORTAK TANIM — "kırık" ne demek? (ikinci turda üç rapora ortaklaştırıldı.)** Üç rapor üç farklı birim kullanıp üç farklı sayı veriyordu: 03 §3.2 "**11** bayat aile" · 06 §E "**8** path ailesi KIRIK" · 09 §B "**28** kırık çağrı". Bunlar çelişki değil **birim karışıklığıydı**; artık üç kademe ayrı ayrı adlandırılıyor:
> - **Kırık çağrı** = RN kaynağında yazılı, bugünkü sunucuda 404 dönen tekil *(metod, path)* imzası → **31**
> - **Kırık path ailesi** = bu çağrıların toplandığı, sunucuda o adla hiç karşılığı olmayan path kökü → **10**
> - **Şema-alanı uyuşmazlığı** = path değil, gövde alanı (Solana alanları) → **aile sayılmaz, ayrı tutulur**
>
> | # | Kırık path ailesi | Çağrı | Kanıt |
> |---|---|---|---|
> | 1 | `/signals/*` | 13 | 09 §B.1 |
> | 2 | `/positions/*` (harvest+preview dahil) | 6 | 09 §B.2 |
> | 3 | `/orders` (GET/POST/PUT/close) | 4 | 09 §B.2 |
> | 4 | `/marketplace/orders` | 2 | 09 §B.3 |
> | 5 | `/wallets/strategy-mode` | 1 | 09 §B.4 |
> | 6 | `/users/:id/wallet` | 1 | 09 §B.4 |
> | 7 | `/lfa/stats` | 1 | 09 §B.4 |
> | 8 | `POST /caravan/ad-reward` | 1 | 09 §B.4 |
> | 9 | `/click` | 1 | 09 §B.4 |
> | 10 | `/roles` (route var, mount yok) | 1 | 09 §C.3 |
> | | **TOPLAM** | **31** | |
>
> **Eski sayıların kaderi:** 03'ün "11 bayat aile"si Solana satırını aile sayıyordu → **10** olmalı. 06'nın "8"i `/users/:id/wallet` ve `/roles`'u atlıyordu → **10** olmalı. 09'un "28 kırık çağrı"sı **aritmetik hataydı** — kendi B.1-B.4 tablolarının satır toplamı 13+6+4+2+5 = 30, artı `/roles` = **31**.
| Veri modelleri | 5 çekirdek model ortak çekirdekle | 16 model ailesi RN'de tümden tipsiz + 4 modelde alan kaybı | Solana/USD/SIGNAL_FOLLOW alanları yalnız RN tipinde | 4.1-4.6 |
| İçerik | EN+TR yerelleştirme, Inter | Kozmetik hatları + sezon/quest/daily/VIP seed evreni; 3 sembol | 9 sembol; 6 bayat item kodu; Photon sabitleri | bölüm 5 |
| Tasarım | Inter ailesi + `#020E14` ortak köken | Tier/coin paleti, duyusal katman, statik koyu disiplin | Çalışma zamanı tema anahtarı, teal marka tonu | bölüm 6 |

### E.3 Çapraz tutarlılık (06 ve 09 raporlarıyla) — **ÇELİŞKİLER TESPİT EDİLDİ VE KAPATILDI**

İlk sürümün "**Çelişen bulgu: yok**" hükmü **YANLIŞTI ve kaldırıldı**. Üç rapor bağımsız taramayla yazıldığı için kalem kümeleri farklı; ayrıca üç somut çelişki vardı:

| Çelişki | Nerede | Karar |
|---|---|---|
| WS canlı akışı | 03 öz.5+D.3 ve 06 D4 "akış hiç gelmez" ↔ 09 D.1 "varsayılan set sayesinde veri alır" | **09 doğru** — 03 ve 06 gerçeğe göre yeniden yazıldı (kanıt: `wssOnline.ts:294` bellek-içi set) |
| Push kaydı | 03 A22 "AYNI" ↔ 03 D.11 "çağıranı 0" ↔ 09 A.4 "✓" | Tek gerçek: **hook var, çağıranı 0** → 03'te D.17, 09'da A.4 satırı şerhli |
| AdMob | 03 A10 "iki tarafta da var" ↔ 03 öz.3 "Android'e özgü fazlalık" ↔ 06 B2 "iOS'ta stub" | **06 doğru** — 03 A10 kaldırıldı, C22 oldu |

**Uç sayıları — "çağrı yeri" ile "benzersiz uç" ayrımı (üç raporda artık ortak tanım):**

| Ölçüm | Tanım | Değer | Sayım komutu |
|---|---|---|---|
| iOS **benzersiz `Endpoint(path:)` literali** | Kanonik ölçü | **123** | `grep -rhoE 'Endpoint\(path: *"[^"]+"' --include='*.swift' \| sort -u \| wc -l` |
| iOS toplam `Endpoint(path:)` **çağrı yeri** | Aynı uç birden çok yerde | **134** | aynı grep, `sort -u` olmadan |
| iOS tüm `path:` literali (Endpoint dışı dâhil) | 09'un "149"unun kaynağı | **149** | `grep -rhoE 'path: *"[^"]+"'` |
| iOS benzersiz (metod, path) çifti | 06'nın "163"ünün kaynağı | **163** | metod ayrımıyla |
| RN **benzersiz uç şablonu** | Kanonik ölçü | **56** | `apiClient/caravanClient/purhaseClient.<metod>` literalleri, `${…}`→`:p` normalize, `sort -u` |
| RN toplam **çağrı imzası** | 09'un "176"sının kaynağı | **176** | normalize etmeden |

Yani **"163 / 149 / 123" aynı iOS'un üç farklı ölçüsüdür**, çelişki değil ama üç raporda üç farklı sayı olarak sunulması yanıltıcıydı; benzer şekilde RN'in "~160 benzersiz" iddiası **hatalıydı** — gerçek benzersiz uç **56**, 176 ise çağrı yeri sayısıdır. Üç rapor artık aynı tanım setini kullanır.

Kategori kümeleri karşılaştırması (kalem kümeleri farklı olduğu için sayılar birebir eşleşmez, bu beklenen): 03 B (43) ↔ 06 C (38) — 03 sunucu-yalnız kalemleri de sayar; 03 C (22) ↔ 06 B (20) — 03 bayat uç/kod kalıntılarını ayrı kalemler; 03 D (22) ↔ 06 D (24).

### E.4 Sonuç (Android perspektifi)

Android RN, sunucunun **bir önceki API neslinde** donmuş durumda: çekirdek uç aileleri hâlâ örtüşüyor ama ticaretin bel kemiği (sinyal, pozisyon, cüzdan, limit emir, marketplace emri) eski adlarla 404'e düşüyor; Pro sekmesi (D.5) ve push kaydı (D.17) fiilen ölü. **Canlı veri aboneliği ise ölü DEĞİL** — sunucunun bağlantı-anı varsayılan seti sayesinde akış gelir; kayıp dar ve teknik (D.3). iOS+Server ekseninde inşa edilen retention katmanının (günlük sistemler, sezon, VIP, chat, kozmetik — 43 kalem) hiçbiri Android'de yok. Android'in gerçek fazlası üç başlık: tüm ekosistemin tek Admin istemcisi, Unity mini-oyun köprüsü ve **tek çalışan reklam SDK'sı** (C22).

Android'i güncel yüzeye taşımanın kritik yolu, çapraz denetim sonrası **yeniden önceliklendirildi**:
1. **Uç sözlüğü göçü** (3.2 tablosu birebir eşleme veriyor) — hâlâ 1 numara.
2. **IAP SKU temizliği** (§7.1 / D.21) — **ÖNCELİĞİ DÜŞÜRÜLDÜ (ikinci tur).** İlk sürümde "yeni 2 numara: Android'de satın alınamaz, doğrudan gelir kaybı" denmişti; bu hüküm **desteksiz iddialara dayanıyordu ve geri çekildi**. Düzeltilmiş gerçeklerle: hpremium'un üç paketi de `active:false` (henüz yayında değil, kayıp gelir yok); `test.*`/`yok.boyle.*` ve alt-çizgi lehçesi katalogda hiç yok. Ayakta kalan kusur — `StoreProduct` ↔ `PackDefinition` `googleProductId` uyuşmazlığı — **gerçek ve tek canlı paketi etkiliyor**, ama "sessiz gelir kaybı" değil, "yayın öncesi kapatılması gereken katalog borcu". **Dürüst sıralama: 2 değil, 4-5 bandı** — RN'in kırık uç sözlüğü (madde 1) ve push kaydının hiç çağrılmaması gibi *bugün fiilen bozuk* kalemlerin ardında.
3. **P1X cüzdan modeli** (4.1).
4. **Push kaydı + deeplink** (D.17 + B42) — ikisi birlikte "Android'e hiç bildirim ulaşmıyor, ulaşsa da hiçbir yere götürmüyor" demek.
5. **Retention yüzeyleri** (B5-B10) — göçte **gün sınırını UTC'ye sabitle** (D.20).
6. WS topic göçü (D.3) — önceliği DÜŞÜRÜLDÜ: akış zaten geliyor, kazanç `watchPositions` daraltması ve yaşam döngüsü kontrolü.

---

## ÇAPRAZ DENETİM DÜZELTMELERİ (2026-08-27)

Bu rapor bağımsız bir çapraz eleştirmen tarafından 06 ve 09 raporlarına karşı sınandı. Düzeltilen **9 kalem**:

| # | Ne düzeltildi | Neden |
|---|---|---|
| 1 | **öz.5 + D.3 — WS akışı "ölü" iddiası** | YANLIŞTI. `wssOnline.ts:294` bağlantıda `Set(['pcs','activeMissions','presence'])` veriyor; `pnlUpdate/equityUpdate/positionsDirty/positionsReady` bu **bellek-içi** sete bakıyor → RN akışı ALIYOR. Gerçek kayıp dar (Redis `ws:subs:pcs` kaydı + `watchPositions` daraltması + yaşam döngüsü). Yanlış öncelik yaratıyordu |
| 2 | **B17 + §3.3 — "abonelik kullanıcı yüzü yok"** | SAHTE EKSİK. `subscription.service.ts:19,42,90,117` + `SubscriptionBody`, `useSubscriptionCheck`, `useSubscriptionController` mevcut → B'den çıkarıldı, A10 oldu |
| 3 | **§3.2#8 + C16 — `for-item` "sunucuda yok"** | SAHTE EKSİK. `trade.pair.route.ts:148`'de VAR; RN çağrısı geçerli → 404 listesinden çıkarıldı, C22b oldu |
| 4 | **A10 — AdMob "iki tarafta da var"** | YANLIŞ + raporun kendi öz.3'üyle çelişiyordu. iOS'ta derleme-zamanı stub (`RewardedAdLoader.swift:27,50`; pbxproj'da GoogleMobileAds **0**) → C22 (Android fazlası) oldu |
| 5 | **A22 / D.11 — push kaydı çelişkisi** | "Kod var" ≠ "kod çalışır". A22 kaldırıldı, tek gerçek D.17'de: hook var, **çağıranı 0** |
| 6 | **§3.3 bayat satır atıfları (~11 satır kayma)** | `app.ts` mount tablosu yeniden doğrulandı: chat **276**, gifts **278**, barters **281**, clashes **286**, intel **305**, pnl **319**, daily-challenge **337**, v3/exchange **326**, photon **269**. §B zaten doğruydu → tek doğruya indirildi |
| 7 | **§3.2#11 — `/roles`** | Kanıt güçlendirildi: route dosyası VAR ama **mount edilmemiş** (`grep -rn "role.route\|roleRouter" src` → 0); `permission.route.ts` de aynı durumda → "erişilemez yüzey" sınıfı |
| 8 | **A29 — yerelleştirme "AYNI"** | YANLIŞ. Dil seti aynı ama kapsam **685 ↔ 2656** ve RN `Accept-Language` göndermiyor → A29 daraltıldı, B44 + D.18 eklendi |
| 9 | **E.3 — "Çelişen bulgu: yok"** | YANLIŞ hüküm kaldırıldı; 3 çelişki tablolandı ve uç sayısı tanımları ("çağrı yeri" ↔ "benzersiz uç") üç raporda ortaklaştırıldı (iOS **123** benzersiz, RN **56** benzersiz) |

**Eklenen 8 eksen:** §7.1 IAP SKU eşleşmesi (D.21, *ikinci turda büyük ölçüde geri çekildi*) · B42 push deeplink zinciri · D.20 gün sınırı/saat dilimi semantiği · §7.2 yetki + oran-sınırı matrisi (D.22) · D.19 hata kodu sözlüğü · B43 analytics olay taksonomisi · B44 i18n anahtar kapsamı + D.18 `Accept-Language` · 🔴 **D.23 HESAP SİLME (ikinci tur — tek gerçek kapsam boşluğu, KVKK/GDPR + Apple 5.1.1(v))**.

**İKİNCİ TUR ÇAPRAZ DENETİM ÖZETİ (2026-08-27):** (1) §7.1'in **5 kaymasından 3'ü desteksiz çıktı ve geri çekildi** — kök neden tek bir grep hatası (`src/logs/` taranıyordu); D.21'in "2 numara öncelik" hükmü **4-5 bandına indirildi**. (2) `app.ts` mount satırları **aynı gün ikinci kez kaydı** (+15) — tüm atıflar yeniden ölçüldü, §3.3'e kalıcı uyarı eklendi. (3) "Kırık" için **ortak tanım** yapıldı (§E.3): 10 aile / 31 çağrı. (4) **Yeni eksen: D.23 hesap silme** — raporun en yüksek hukuki maruziyeti.

**ÜÇÜNCÜ TUR ÇAPRAZ DENETİM ÖZETİ (2026-08-27, mühür):** (1) 🔴 **YENİ EKSEN — YAŞ KAPISI (§7.3, B2 🔴'ye yükseltildi, D.24):** sunucu 17+'yi zorunlu tutuyor, RN'de `birthDate` **0 eşleşme** → kayıt kırık. **`02` raporundaki K7'nin kök nedeni**; canlı test + kod diff aynı kırığın iki ucunu buldu. `10` numaralı plandaki IARC 17+ uyumsuzluğunun kod dayanağı. Bu, raporun **en yüksek etkili tek bulgusudur** ve önceki turlarda B2 olarak sıradan bir "eksik ekran alanı" sanılmıştı. (2) 🟠 **YENİ EKSEN — abonelik iptal/yönetim yolu (§7.4, D.25):** nadir **ters yön** asimetri; Android Play'e deep-link atıyor (`useSubscriptionController.ts:180`), iOS'ta `showManageSubscriptions` yok. (3) **YENİ NOT — veri dışa aktarma (GDPR m.20, §7.5):** üç platformda ortak boşluk, D.23'ün yanına eklendi. (4) **Atıf düzeltmesi:** `schema.prisma` StoreProduct `:430-431` → **`:432-433`**, PackDefinition `:2764-2765` → **`:2820-2821`** (iddia doğruydu, atıf kaymıştı — `app.ts` kaymasıyla aynı sınıf). **Toplam 119 → 121 kalem.**
