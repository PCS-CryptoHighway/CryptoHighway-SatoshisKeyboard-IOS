# 06 — iOS Perspektifinden Derin Fark Analizi (iOS ↔ Android RN ↔ Backend)

Tarih: 2026-08-27
Kapsam (salt-okunur incelendi):
- iOS native: `/Users/ustareader/Documents/CryptoHighwayIOS`
- Android RN: `/Users/ustareader/Documents/CryptoH1/CryptoHighwayRN`
- Backend: `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer`

> **ÖLÇÜM DAMGASI:** Bu rapordaki tüm sayılar ve `dosya:satır` çapaları üç deponun şu commit'lerinde ölçülmüştür:
> - `CryptoHighwayIOS` → **`5b48929e`** — çalışma ağacı temizdi.
> - `CryptoHighwayRN` → **`7314db0`** — ölçüm anında çalışma ağacında commit edilmemiş değişiklikler vardı (39 yol; ağırlıkla `src/components/LFA/*`, `MerchantContent/*`, `src/services/lfa|inventory/*`). O yollarda ölçüm çalışma ağacı üzerinden yapıldı.
> - `CryptoHighwayServer` → **`bc540cc`** — depo o tarihten sonra ilerledi (`7422024`, `91b0d74`).
>
> Sayıları doğrulamak için ilgili depoda `git show <commit>:<yol>` kullanın.

Durum: TAMAMLANDI. Hiçbir kaynak dosya değiştirilmedi; tek yazılan dosya bu rapor. Sır (anahtar/token değeri) içermez.

> 🔴 **ÜÇÜNCÜ TURUN EN KRİTİK BULGUSU — YAŞ KAPISI (17+):** Sunucu doğum tarihini **zorunlu** tutuyor (`assertAdult()`, `user.mapper.ts:44`, `MIN_SIGNUP_AGE = 17`; `user.controller.ts:117` — hem `POST /users` hem misafir ucu). iOS gönderiyor (`AuthViewModel.swift:450,480,496,508`); **RN deposunda `birthDate` için 0 eşleşme** → Android kaydı **400 `VALIDATION_ERROR`** ile kırılıyor. Bu, `02-android-bug-ux-analizi.md`'deki **K7'nin kök nedenidir** (canlı test + kod diff, aynı kırığın iki ucu) ve `10-pazarlama-oyuncu-bulma-plani.md`'deki **IARC "Everyone" ↔ 17+** uyumsuzluğunun kod dayanağıdır. Ayrıntı: **C39**, **D26**, rapor sonu §Üçüncü Tur. — **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]**

## Yöntem

Altı eksende özellik matrisi çıkarıldı: (1) ekranlar/akışlar, (2) oyun mekanikleri, (3) API kullanımı (iOS çağrıları ↔ server route'ları ↔ RN çağrıları), (4) veri modelleri (Swift ↔ Prisma ↔ RN tipleri), (5) içerik (ContentPacks ↔ RN sabitleri ↔ server seed), (6) görsel/tasarım + platform özellikleri. Her bulgu iki tarafın dosya referansıyla kanıtlandı; "iOS'ta eksik" maddelerinde iOS tarafında nerede arandığı not edildi.

## 0. Üst Düzey Mimari Karşılaştırma

| Eksen | iOS native | Android RN | Kanıt |
|---|---|---|---|
| UI çatısı | SwiftUI + MVVM + Router (Coordinator) | React Native CLI + React Navigation v7 + Zustand + React Query | iOS: `CryptoHighwayIOS/CryptoHighway/Coordinators/AppCoordinator.swift`, `Routing/MainFlowRouter.swift` · RN: `CryptoHighwayRN/CLAUDE.md`, `src/navigations/RootNavigator.tsx` |
| Ana tab yapısı | 3 görünür tab: **LFA (sol) · Terminal (orta) · Pro (sağ)**; Activity tab bar'dan kaldırılmış (çift-tık/side-menu ile) | 3 görünür tab: **Activity (sol) · Terminal (orta) · Pro (sağ)**; LFA ve Profile gizli tab (`tabBarButton: null`) | iOS: `View/MainTabView.swift` (`showStreakTab=true`, `showActivityTab=false`, `showProTab=true`, satır 199-233, 360-449) · RN: `src/navigations/TerminalNavigator.tsx` (satır 155-226) |
| Varsayılan açılış tab'ı | Terminal (`selectedTab = .main`); yeni kullanıcıda bir defalık LFA'ya iner (`welcomeCarouselPending`) | Terminal (`initialRouteName="ModuleMain"`) | iOS: `View/MainTabView.swift:194-199` · RN: `src/navigations/TerminalNavigator.tsx:135` |
| Backend erişimi | Servis sınıfları (`Service/BackendService/*` — 48 dosya) | `apiClient` (fetch + Firebase Bearer) + domain servisleri (`src/services/*`) | iOS: `Service/BackendService/` · RN: `src/services/apiClient.ts` |

## 1. Ekranlar / Akışlar (iOS View ↔ RN ekran eşlemesi)

### 1.1 Side-menu (çekmece) yüzeyi — en net kapsam farkı

iOS side-menu 20+ varış noktası sunar; RN sidebar 10 civarı.

- **iOS** `Components/MainTab/SideMenuView.swift` push hedefleri (satır 127-315): Activity, History, Inventory, LeaderBoard, WorldChat, Notifications, Wallet, LFA (Equipment), LFACoreSettings, LFALaser, StreakHub, **OrderHub**, **QuantumForge**, **DailyChallenge**, **Achievements**, **HighwayPass**, **LiveEvents**, **VIPStatus**, **Tutorials**, Profile, Purchase, Settings.
- **RN** `src/components/Sidebar/index.tsx` (satır 223-349): Wallet, Signals, Activity, Crypto (Market modülü), Merchant (Terminal modülü), LFA, Rift, Fall, Items (Inventory), Refinement, Settings.
- RN sidebar'da OLMAYIP iOS'ta olanlar: OrderHub, QuantumForge/Refinement ayrımı (RN'de Refinement var ama Forge yok — bkz. §2), DailyChallenge, Achievements, HighwayPass, LiveEvents, VIP, Tutorials, WorldChat, History, LeaderBoard (RN'de Leaderboard ayrı stack ekranı: `src/navigations/MainNavigator.tsx:90-93`).

### 1.2 Boş/placeholder yüzeyler

- RN `src/screens/CryptoHighway/index.tsx`: gövdesi tamamen yorum satırı (`<TimeMachine />` ve `<HighwayStore />` kapalı) — **ölü ekran**. iOS'ta karşılık gelen ayrı bir "TimeMachine" ekranı yok; `CryptoHighwayIOS/CryptoHighway/TimeMachine.json` bir **Lottie animasyonu** (`"nm":"Timing Lottie"`), oyun verisi değil.
- RN `src/screens/CryptoHighway/TimeMachine/index.tsx`: boş dosya (0 içerik döndü).
- RN `src/screens/ProPlaceholderScreen.tsx`: adı üzerinde placeholder.

### 1.3 Yalnız RN'de olan gezinme yüzeyleri (iOS'ta arandı, yok)

- **Admin paneli**: `src/navigations/AdminNavigator.tsx` + `src/screens/Admin/*` (Dashboard, Users, Items, Games, Caravan, Signals, Subscriptions, Notifications, LeaderboardRewards, RewardCampaigns, AppVersion). iOS'ta arama: `grep -rli "admin" CryptoHighway --include="*.swift"` yalnız FeatureGate/servis içi izin sözcükleri döndürüyor; Admin ekranı/navigator YOK.
- **WebView modu**: `src/navigations/TerminalNavigator.tsx:119-133` — `appViewMode === 'web'` iken tüm gövdeye `https://cryptohighway.app` WebView'i biner. iOS'ta `WebView` yalnız TradingChart içinde (`NewComponents/Crypto/TradingChart.swift`); site-modu yok.
- **Unity katmanı**: `src/components/UnityGameLayer.tsx`, `UnityView.tsx`, `src/hooks/useUnityScene.ts` — iOS'ta Unity entegrasyonu YOK (`grep -rli "Unity"` yalnız "community/opportunity" kelime eşleşmeleri döndürüyor).
- **LockScreen** (`src/screens/LockScreen/index.tsx`): kilitli modül mesaj ekranı; iOS'ta yok (`grep "LockScreen\|LockView"` boş) — iOS mühürlü menü satırını "SEALED" rozetiyle çözer (`SideMenuView.swift:885`).
- **LinkSolanaWalletScreen** (`src/screens/LinkSolanaWalletScreen/`): MainNavigator'da yorum satırında — kayıtsız/devre dışı (`src/navigations/MainNavigator.tsx:58-63`). iOS'ta Solana yalnız SOL coin adı/rengi (`View/Main/Terminal/CryptoView.swift:61,857`).
- **PVPArenaScreen**, **StoryboardScreen**, **TestScreen**, **MarketScreen (modül)**, **TerminalProScreen (orderbook/pair detayı)**, **CreateOrderScreen/LimitOrderScreen/SwapDetailScreen/LastTransactionScreen** — ayrıntı ve iOS karşılıkları §B tablosunda.

### 1.4 Yalnız iOS'ta olan gezinme yüzeyleri (RN'de arandı, yok)

RN kaynak ağacında (`src/**`, node_modules hariç) şu anahtar kelimeler taranıp sonuç çıkmadı: `fight-arena`, `dojo`, `daily-return`, `daily-challenge`, `tme`, `vip`, `trial`, `barter`, `gift`, `guest`, `clash`, `achievement`, `founder`, `tycoon`, `memory-core`, `WorldChat/ChatScreen`. Buna karşılık iOS'ta bu yüzeylerin her biri View + ViewModel + Service üçlüsüyle var (ayrıntı §B).

### 1.5 Auth / giriş akışı karşılaştırması

| Konu | iOS | RN | Kanıt |
|---|---|---|---|
| Kimlik sağlayıcı | Firebase (ID token Bearer) | Firebase (ID token Bearer) — AYNI | iOS: `Service/Firebase/FirebaseAuth.swift` · RN: `src/services/apiClient.ts:1-3` (`getIdToken @react-native-firebase/auth`) |
| API host | `https://api.cryptohighway.app` (derleme sabiti) | `https://api.cryptohighway.app` (`.env` `API_URL`) — AYNI host | iOS: `Service/Core/APIClient.swift:89` · RN: `CryptoHighwayRN/.env:1` |
| Apple Sign-In | GERÇEK implementasyon (`ASAuthorization`) | Buton var ama `onPress={() => {}}` — **işlevsiz süs** (yalnız iOS platformunda görünür) | iOS: `Utils/AppleSignInDelegate.swift`, `ViewModel/AuthViewModel.swift` · RN: `src/components/Auth/SocialSection.tsx:46-52` |
| Google Sign-In | Var (`GIDSignIn`) | Var (`signInWithGoogle`) — AYNI | iOS: `ViewModel/AuthViewModel.swift`, `View/Auth/SignIn/SignIn.swift` · RN: `src/components/Auth/SocialSection.tsx:7,23`, `src/hooks/useSocialAuth.ts:38` |
| Misafir (guest) girişi | VAR: `GuestSession.swift` → `POST /users/guest`, hesap bağlama `POST /users/me/link`, `LinkAccountSheet.swift`, `GuestEntryView.swift` | YOK — `grep -rn "anonymous\|guest" src/store/authStore.ts src/hook/useAuth.ts` boş; ekran da yok | iOS: `Service/GuestSession.swift:138,213`, `View/Auth/GuestEntryView.swift` · Server: `GUEST_ENABLED` flag (`src/features/configuration/feature-flag.service.ts:44`) |
| Kayıt akışı | StartView→CreateName→CreateUsername→CreatePassword→AvatarSelection + VerifyEmail | Registration navigator: RegEmail→RegOtp→RegName→RegUsername→RegPassword→RegAvatar→RegFinal + Storyboard (profil tamamlama) | iOS: `View/Auth/CreateAccount/*` · RN: `src/screens/Registration/*`, `src/navigations/RegistrationNavigator.tsx` |
| Yaş kapısı | VAR: `View/Auth/AgeGateField.swift` | RN Registration'da ayrı AgeGate bileşeni bulunamadı (`grep -ri "agegate\|birthdate" src` ile arandı) | iOS: `View/Auth/AgeGateField.swift` |

## 2. Oyun Mekanikleri (döngü, ekonomi, ilerleme, ödüller)

### 2.1 LFA çekirdek döngüsü — protokol AYNI, sunum çok farklı

| Konu | iOS | RN | Server (hakem) |
|---|---|---|---|
| Aksiyon seti | `Normal/Dash/Onegetsu/Ultimate/Omegatsu/Passive` — WS `lfa:action` (`Model/LFAStore.swift`, `Service/RealTime/RealTimeService.swift`) | AYNI altı aksiyon (`src/providers/WebSocketProvider/types.ts:82`, `src/components/LFA/ClickerButton.tsx`) | `src/features/lfa/lfa.types.ts:3-10` + `lfa.socket.ts` (timestamp'li replay koruması) |
| Onegetsu bedeli | **1.000.000 P1X** (`Utils/LFACost.swift` — "sunucu sabitlerinin aynası", kaynak adresi `lfa.service.ts:23`) | AYNI: "right tap + 1M P1X" (`src/components/LFA/LFAInfoModal.tsx`) | `lfa.service.ts` / `lfa.config.ts` |
| Omegatsu (boss) fazı | **3.700 ms** (`LFACost.swift: omegatsuPhaseMs`) | AYNI: `OVERLAY_DURATION = 3700` (`src/components/LFA/OnegetsuIndicator.tsx`) | `lfa.config.ts:3` |
| Combo düşüşü/pencere | Ultimate/Omegatsu penceresi 1.9s (`LFAStore.swift openUltimateWindow`) | 1.9s'de damage yoksa combo −1 (`LFAInfoModal.tsx`) | tek kaynak sunucu state'i (`lfa:state_update`) |
| Ödül (drop) | `lfa:omegatsu_result` → dropTier + item + P1X; tören tier'a ölçekli (`Components/LFAGame/LFAOmegatsuResultHost.swift`) | AYNI mesaj tüketimi + `OmegatsuResultModal` (drop oranları UI'da yazılı: Primal %0.00009 … Basic %1, combo başına +%0.0001) (`src/components/LFA/OmegatsuResultModal.tsx`, `LFAInfoModal.tsx`) | `lfa.drop.ts`, `lfa.waterfall.ts` |
| Sunum | Tam ekran ana tab (`LFAPlayView` 2274 satır: multi-touch yüzey, APS HUD, coach/mantra, dojo ritüeli, sensei-peak) | Küçük "pod" (130×55 kapsül `src/components/LFA/LFA.tsx`) Activity + gizli LFAScreen'de; 3 deneyim butonu (Mini/Classic/Laser) — **Laser DEPRECATED stub** (`src/screens/LFALaserScreen/index.tsx`: "LFA Core WebSocket entegrasyonuna geçildi") | — |
| Streak bağı | Streak = günde 1 Omegatsu; milestone merdiveni `[7,30,90,365,730,1280]` (`NewComponents/Common/StreakBadge.swift`), boss combo çarpanı `max(1, streak)`; hatırlatıcı 22s/72s (`Service/LFAStreakReminderScheduler.swift`) | LFA streak kavramı YOK (yalnız Signal streak bar'ı: `src/screens/TerminalScreen/Contents/SignalContent/components/StreakBar.tsx`) | streak alanları `lfa:omegatsu_result.currentStreak` |

### 2.2 LFA ekipman / badge — kod sözlüğü ayrışmış

- Slotlar: iki tarafta da 3 slot, `gameSlug:'lfa'` (`iOS ViewModel/LFAViewModel.swift` ↔ RN `src/hook/LFA/lfa.hook.ts` slot 0-2) — server `user.item.route.ts` equip uçları ortak.
- Item kodları: Server kanonik kodları `FIRE_MASTER, APS_MASTER, OMEGATSU_MASTER, ATACK_MASTER, ULTIMATE_MASTER` (`src/features/lfa/lfa.service.ts:177-189`). iOS `ItemBlueprint` birebir bu kodlar + stat formülü `base + min(l,10)×std + max(0,l-10)×paragon` (`Model/LFAEquipment.swift:130`). **RN'in statik kataloğundaki `ITM_101-104`, `CPS_MASTER`, `MUGETSU_MASTER` kodları server kaynak kodunda HİÇ geçmiyor** (`grep -rn "CPS_MASTER|MUGETSU|ITM_101|ITM_104" server/src server/scripts` → 0) — `src/constants/items.ts:5-29` eski bir katalog.
- Badge seti: server `/lfa/badge` blueprint'i **3 çekirdek item** ister, ödül ULTIMATE_MASTER pasifi (`src/features/lfa/badge/badge.blueprint.ts:35-41`). RN 3 item'lık set gösterir ama kendi yerel kod adlarıyla (`src/screens/LfaEquipmentScreen/index.tsx`). iOS bunun üstüne **`/v3/badges` slot sistemi** kullanır (slot başına paragon + seçilebilir pasif — `Model/BadgeSlot.swift`, server `src/features/v3-badge/badge.route.ts`); RN'de v3/badges çağrısı yok.
- Kaldıraç kaynağı: iOS'ta trade kaldıracı ekipmandan gelir — `keyboardLeverage = keyboardLevel + 1`, klavye takılı değilse trade KAPALI (`ViewModel/LFAViewModel.swift:600`, `keyboardRequired` hatası). RN'de kaldıraç serbest slider (`src/screens/CreateOrderScreen/index.tsx` leverage slider) — klavye kapısı YOK (`grep -ri "keyboard" src/screens/CreateOrderScreen` → 0); ayrıca RN `leverageWarningStorage.ts` sadece uyarı diyaloğu saklar.

### 2.3 Trade döngüsü ve ekonomi

| Konu | iOS | RN | Kanıt |
|---|---|---|---|
| Emir/pozisyon ömrü | `/processing-queue` + `/active-intel`; side `ATTACK/REINFORCE`; TP/SL alanları var ama `orderTpSlEnabled=false` (backend Deployment'ta kolon yok) | `/orders` + `/positions` (KIRIK, §3.2); side `LONG/SHORT`; TP/SL UI limit akışında | iOS: `Utils/FeatureGate.swift`, `Service/BackendService/OrderService.swift` · RN: `src/services/market/market.service.ts` |
| Kâr hasadı (harvest) | `GET/POST /active-intel/harvest-profits(+preview)` — ücret **GOLD + PCS** (`Model/HarvestProfitsPreviewData.swift`) | Aynı kavram, eski path `/positions/harvest-profits` (KIRIK) | Server: `activeMission.route.ts` |
| Strateji modu | Barbell: `PATCH /memory-cores/strategy-mode`, `barbellToggled` bildirimi + tüm pozisyonları kapatma (`View/MainTabView.swift:777-810`) | Barbell toggle var (`src/screens/Profiles/WalletScreen`), eski path `/wallets/strategy-mode` (KIRIK) + literal `SIGNAL_FOLLOW` (server: `MISSION_FOLLOW`) | Server: `memoryCore.route.ts`, prisma `StrategyMode` 2112-2115 |
| Fiyat verisi | Kendi backend'i: `GET /market/prices|chart|tickers` + WS `market:price_update` + `SimulatedChartWatermark` (simülasyon beyanı) | **Doğrudan Binance** REST+WS (`src/services/binance/binance.service.ts`) + WebView chart (unpkg lightweight-charts) | iOS: `Service/BackendService/MarketService.swift` · Server: `market.route.ts` |
| Grafik | LightweightCharts **native SPM** + `TradingChart.swift` WebView köprüsü | lightweight-charts **WebView** (`Contents/CryptoContent/components/Chart/index.tsx:54`) | iki taraf aynı kütüphane ailesi, farklı taşıyıcı |
| Merchant/item borsası | `TerminalCaravanView` — pazar listesi 8sn tazeleme; deployments/market-buy/sell/quote/snapshot | `MerchantContent` — aynı market-buy/sell/quote/snapshot uçları (ÇALIŞIR) ama limit emirleri `/marketplace/orders` (KIRIK) | iOS: `View/Main/Terminal/TerminalCaravanView.swift` · RN: `src/services/marketplace/marketplace.service.ts` |

### 2.4 Retention / ilerleme döngüleri — iOS'ta 12 sistem, RN'de 0

iOS'taki şu döngülerin RN'de hiçbir karşılığı yok (RN grep kanıtı §1.4; server route kanıtı §3.1): DailyChallenge (günlük modifier+chain hedefi+claim), DailyReturn (28 günlük takvim, 7/14/21/28 milestone), Quest board (metric/target/rewardGold), Season/HighwayPass (FREE+PREMIUM şerit, retro-unlock, `pack.hpremium.s1-s3` $4.99), LiveEvents (takvim+enroll+leaderboard), VIP (lifetime points→tier, aylık Gold maaşı), TME/TrueMind (mindScore/lig/borç — salt-okunur `GET /tme/home`), ReforgeTrial (süreli yüksek-tier klavye denemesi, `usesRemaining`), Doctrine Orders (3 lonca, haftalık Convergence, `GET /orders/standings`), Achievements (5 kategori, istemci-yerel), Tycoon pasif hasat (`POST /v3/tycoon/overload`, `ratePerHour×min(offline,maxHours)`), IdentityClaim (isim töreni + ücretli rename). Dosya referansları: bkz. §B tablosu.

### 2.5 Mini oyunlar — iki tarafta da ölü, farklı mekanizmayla

| Oyun | iOS durumu | RN durumu | Server |
|---|---|---|---|
| MergeFall | Stub `Text("MergeFall")`, "i18n:[ÖLÜ]" mührü; GamesHub'da "IN FORGING" tıklanamaz kart (`View/Main/Game/MergeFall.swift`, `Games/GamesHubView.swift`) | Unity sahnesi `useUnityScene('MergeFall')` AMA Android Unity native tarafı stub (`android/settings.gradle -PuseUnity`, `unityLibrary` klasörü yok, `UnityModule.java` no-op) → siyah ekran; sidebar'da kilitli | `Mergefall` modeli (prisma 1586-1602) + `/photon/mergefall` (LFA_ONLY_LAUNCH arkasında kapalı) |
| MineRift | TabView iskeleti, oyun döngüsü yok, ÖLÜ mührü (`View/Main/Game/MineRift.swift`) | Aynı Unity stub durumu (`src/screens/MineRiftScreen/index.tsx` — eski RN implementasyonu silinmiş, components/hooks klasörleri boş) | `MineriftLeaderboard` + `/photon/minerift/rooms` (kapalı) |
| FightArena | **CANLI dikey dilim** (flag arkasında): DojoGate (günlük ödül slotları, kata merdiveni, S/A/B/C band→gold), FightBout (3 pad, hitWindow 150ms/perfect 60ms, sunucu re-sim) (`View/Main/Games/FightArena/*`) | `PVPArenaScreen` = tek `Text` placeholder, navigator'a kayıtsız (`src/screens/PVPArenaScreen/index.tsx`) | `/fight-arena/home|run/start|run/finish` (`fightarena.route.ts`) + `FightArenaRun/FightKataProgress` (prisma 2919-2963) |

### 2.6 Refinement/Forge — aynı çekirdek, iki farklı nesil istemci

- Formül istemcilerde aynı: `Base + min(level,10)×std + max(0,level-10)×paragon` (iOS `Model/LFAEquipment.swift:130` ↔ RN `src/constants/items.ts calcLFAItemStats` + `src/utils/refinementUtils.ts`).
- Maliyet/şans: iOS, server ile aynı dili konuşur — hedef L → L GOLD + L×1e9 P1X; şans %100 (L<10) → 99.0−(dist−1)×0.0748, taban %25; eşit-seviye feda +%50; boost scroll +%5 (`ViewModel/RefinementViewModel.swift` ↔ server `src/features/refinement/refinement.service.ts:63-87`, `PARAGON_MAX=1010, ANCIENT_MAX=11010`).
- RN eski nesil: `usdCost/isParagon/requiresMaterial/useCopyItem` alan adları (`src/services/refinement/refinement.types.ts`) — endpoint'i (`/refinement/preview|refine|blueprints`) VAR ama yanıt alanları (`p1xCost/tier/requiresSacrifice`) RN tipleriyle örtüşmüyor; iOS'un kullandığı `sacrifice-candidates`, `scrolls`, `refine-master-check` uçlarını RN hiç çağırmıyor (`src/hook/refinement/useRefinement.ts`).
- Ters yönde: RN `GET /refinement/blueprints` çağırır (server'da VAR); iOS blueprint'leri lokal sabitten okur (`ItemBlueprint` enum) — iOS'un çağırMAdığı canlı bir uç.

## 3. API Kullanımı (iOS çağrıları ↔ Server route'ları ↔ RN çağrıları)

**Sayım tanımları (çapraz denetimde ortaklaştırıldı — 03/06/09 aynı tanımı kullanır):** "çağrı yeri" ile "benzersiz uç" iki AYRI ölçüdür ve ilk sürümde karıştırılmıştı.

| Ölçü | Tanım | iOS | RN | Sayım komutu |
|---|---|---|---|---|
| **Benzersiz uç şablonu** (kanonik) | normalize edilmiş, tekilleştirilmiş path | **123** | **56** | iOS: `grep -rhoE 'Endpoint\(path: *"[^"]+"' --include='*.swift' \| sort -u \| wc -l` · RN: `apiClient/caravanClient/purhaseClient.<metod>` literalleri, `${…}`→`:p`, `sort -u` |
| Toplam çağrı yeri | aynı uç birden çok dosyada | 134 | **176** | aynı grep, `sort -u` olmadan |
| Tüm `path:` literali (Endpoint dışı dâhil) | 09 raporunun "149"u | 149 | — | `grep -rhoE 'path: *"[^"]+"'` |
| Benzersiz (metod, path) çifti | bu raporun eski "163"ü | 163 | — | metod ayrımıyla |

Yani **123 / 134 / 149 / 163 aynı iOS'un dört farklı ölçüsüdür** — çelişki değil, ama üç raporda üç farklı sayı olarak sunulması yanıltıcıydı. RN için ilk sürümdeki "**~160 benzersiz path**" iddiası **HATALIYDI**: gerçek benzersiz uç **56**'dır; 176 ise çağrı imzası sayısıdır (64'ü admin). Server: **334 efektif HTTP yolu** (89 route dosyası; varsayılan `LFA_ONLY_LAUNCH=true` ile 292 canlı) — **ayrıca 14 route HTTP'den erişilemez**: `role.route.ts` (9) + `permission.route.ts` (5) `app.ts`'te hiç mount edilmemiş (`grep -rn "role.route\|roleRouter\|permission.route\|permissionRouter" src` → 0).

### 3.1 iOS ↔ Server: neredeyse birebir hizalı

iOS'un çağırdığı path aileleri server mount'larıyla birebir örtüşüyor (`src/app.ts:176-352`; mount satırları **ikinci turda yeniden ölçüldü** — dosya ilk tur ölçümünden sonra **+15 satır daha kaydı**: `chat` **291**, `gifts` **293**, `barters` **296**, `clashes` **301**, `intel` **320**, `pnl` **334**, `daily-challenge` **352**, `v3/exchange` **341**. Tam tablo: 03 §3.3. ⚠ Bu dosyada satır-numarası atıfları dayanıksızdır — aynı gün iki kez kaydı): `/auth`, `/users` (guest/link/identity-claim/cosmetics dahil), `/memory-cores`, `/items`, `/games`, `/market`, `/marketplace/deployments|market|snapshot|pairs|trades/me`, `/processing-queue`, `/active-intel`, `/intel`, `/store`, `/store-offers`, `/purchases`, `/subscriptions`, `/notifications` (devices/preferences/consent/deliveries), `/chat` (blocks/reports), `/friends`, `/gifts`, `/barters`, `/favorites`, `/showcase`, `/statistics`, `/leaderboards`, `/avatars`, `/rewards/campaigns/active`, `/vip`, `/tme`, `/lfa/badge`, `/v3/badges`, `/v3/tycoon`, `/trial`, `/fight-arena`, `/daily-challenge`, `/daily-return`, `/season`, `/quests`, `/events`, `/caravan`, `/refinement`, `/pnl` (server'da `/pcs`'in **"iOS compatibility alias"** olarak çift mount'u — `app.ts:333-334`), `/config/flags`, `/experiments`, `/analytics`, `/logs`, `/app-info`, `/app-disclaimer`.

**Ters yönde tek kırık iOS çağrısı:** `ExchangeService.swift` → `POST /v3/exchange/list` ve `POST /v3/exchange/buy/\(orderId)`. Server'da `/v3/exchange` yalnız `LFA_ONLY_LAUNCH=false` iken mount edilir (**`app.ts:341`**; kapı `app.ts:101`); varsayılan **true** → bu iki çağrı 404 döner. (Aynı gate `/photon` (`app.ts:284`), `/offers` (`:248`), `/trades` (`:249`), `/v3/prompts` mount'larını da kapatır — iOS bunları zaten çağırmıyor.)

**Server'da olup iOS'un çağırmadığı (kullanıcıya dönük) uçlar — iOS tarafında arandı (`Service/BackendService` + tüm swift grep), yok:**
| Server ucu | Kanıt (server) | RN kullanıyor mu? |
|---|---|---|
| `GET /users/:id/store/sales`, `GET /users/:id/store/purchases` | `src/features/user/store/user.store.route.ts` | EVET — `src/services/profile/profile.service.ts` (SalesHistoryScreen) |
| `POST /subscriptions/restore` | `src/features/subscription/subscription.route.ts` | EVET — `src/services/subscription/subscription.service.ts` (iOS restore'u StoreKit `notifyBackend` → `POST /subscriptions/purchase` üzerinden yapar: `Service/IAPManager.swift:611-622`) |
| `GET /subscriptions/plans` | `subscription/plan/subscription.plan.route.ts` | EVET (iOS plan metnini IAP StoreKit ürünlerinden alır) |
| `GET /chat/history` (HTTP) | `src/features/chat/chat.route.ts` | HAYIR (iOS geçmişi WS `chat:history` ile alır: `Service/RealTime/RealTimeService.swift`) |
| `GET /marketplace/pairs/for-item/:itemId`, `GET /marketplace/trades/ohlc/:id`, `GET /marketplace/pairs/items/tradeable` | **`trade.pair.route.ts:148`** (for-item — sunucuda KESİN VAR), `market.trade.route.ts:93` (ohlc), `trade.pair.route.ts:123` (tradeable) | for-item: EVET, geçerli çağrı (`marketplace.service.ts:72`) — 03 raporunun "sunucuda yok" bulgusu SAHTEYDİ, düzeltildi; ohlc/tradeable: hayır |
| `POST /memory-cores/pool-transfer`, `PATCH /memory-cores/mode`, `PUT /memory-cores/distribution` | `src/features/memoryCore/memoryCore.route.ts` | HAYIR (iOS yalnız `PATCH /memory-cores/strategy-mode` çağırır: `Service/BackendService/WalletService.swift`) |
| `GET /caravan/ad-reward/status` | `src/features/caravan/caravan.route.ts` | HAYIR (iOS reklam ödülünü AdMob **SSV callback**'iyle alır: `Service/Ads/RewardedPlacement.swift:4` "caravan.ad-reward.service.ts iOS AYNASI"; server public `GET /caravan/ad-reward/callback`) |
| `GET /clashes` ailesi (8 uç) | `src/features/clash/clash.route.ts` | HAYIR — iki istemcide de yok; `CLASH_ENABLED` kapalı doğar (feature-flag.service.ts:57) |
| `POST /users/:id/store/items/bids/:bidId/pending` | `user.store.route.ts` | RN generic `{action}` parametresiyle erişebilir (`profile.service.ts`) — iOS yalnız accept/reject |
| `GET /intel/history` | `src/features/mission/mission.route.ts` | RN eski `/signals/history` adını çağırır (kırık, bkz. §3.2) |
| `POST /auth/check-email`, `POST /auth/check-user-existence`, `POST /auth/login` | `src/features/auth/auth.route.ts` | check-email + check-user-existence: EVET; login: hiçbir istemci |
| Admin yüzeyi: `/notifications/campaigns|templates`, `/leaderboards/rewards/*`, `/subscriptions/users|plans POST`, `/store-products` CRUD, `/caravan/items|topups` CRUD, `/app-info` POST/PUT, `/rewards/campaigns` CRUD, `GET /users?search` | ilgili route dosyaları (requirePermission ADMIN) | EVET — RN Admin paneli (`src/services/admin/*`) tam bu yüzeyi kullanır; iOS'ta admin istemcisi yok |

### 3.2 RN ↔ Server: KIRIK path aileleri (server yeniden adlandırmış, RN eski isimde)

RN'in çağırdığı şu path'ler bugünkü server'da **mevcut değil** (mount listesi `app.ts:176-352` + route dosyaları tarandı):

| RN çağrısı (dosya) | Server'daki bugünkü karşılık | Durum |
|---|---|---|
| `POST/GET /orders`, `PUT /orders/:id`, `POST /orders/:id/close` (`src/services/market/market.service.ts`) | `/processing-queue` (leverage/deployment — `deployment.route.ts`); server'ın `/orders`'ı ARTIK guild "Doctrine Orders" (`orders.route.ts`, tek uç: `GET /orders/standings`) | **404** — trade emri atılamaz |
| `GET/PUT /positions`, `POST /positions/:id/close`, `DELETE /positions/close-all`, `POST /positions/harvest-profits(+/preview)` (`market.service.ts`) | `/active-intel` (`activeMission.route.ts`) | **404** — pozisyon listesi/kapatma/harvest çalışmaz |
| 14 uçluk `/signals/*` ailesi (`src/screens/TerminalScreen/Contents/SignalContent/services/signal.service.ts`) | `/intel/*` (`mission.route.ts`) | **404** — sinyal modülü tamamen kopuk |
| `PATCH /wallets/strategy-mode` (`src/screens/Profiles/WalletScreen/services/walletScreen.service.ts`), `GET /users/:id/wallet` (`profile.service.ts`) | `PATCH /memory-cores/strategy-mode`, `GET /users/:id/memory-core` | **404** — cüzdan/strateji kopuk |
| `POST/GET/DELETE /marketplace/orders` (`marketplace.service.ts`) | `/marketplace/deployments` (`market.deployment.route.ts`) | **404** — item-borsası limit emirleri kopuk |
| `POST /click` (`src/services/click/click.service.ts`) | karşılık yok (LFA artık WS `lfa:action`) | **404** — eski clicker ucu |
| `GET /lfa/stats` (`src/services/lfa/lfa.service.ts`) | `/lfa` router'ında yalnız `GET /lfa/badge` + `GET /lfa/debug` (`lfa.route.ts`) | **404** |
| `POST /caravan/ad-reward` (`src/services/caravan/caravan.service.ts`) | Yalnız `GET /caravan/ad-reward/callback` (public SSV) + `GET /caravan/ad-reward/status` | **404** — RN istemci-beyanlı reklam ödülü yolu kaldırılmış (server SSV'ye geçmiş) |

Yorum: Server, iOS ile birlikte evrilmiş (ör. `sideSemantics`, `/pnl` alias'ı, `ATTACK/REINFORCE` çevirisi); RN eski sözlükte kalmış. iOS perspektifinden bu bir "eksik" değil — ama ürün bütünlüğü açısından RN'in trade/sinyal/cüzdan çekirdeği bugünkü backend'e karşı çalışmaz durumda.

### 3.3 WebSocket karşılaştırması

| Konu | iOS | Server | RN |
|---|---|---|---|
| Bağlantı | `wss://api.cryptohighway.app/?token=` ham `URLSessionWebSocketTask` (`Service/RealTime/RealTimeService.swift:737`) | `WebSocketServer({server})`, auth connection'da (`src/server.ts:42-47`, `src/sockets/wssOnline.ts:278`) | `wss://api.cryptohighway.app?token=` hard-coded (`src/providers/WebSocketProvider/WebSocketProvider.tsx:59`) |
| Abone olunan topic'ler | `presence, pcs, activeMissions, liveEvents` | Kabul edilenler: **`presence, pcs, activeMissions, notifications, liveEvents`** (`wssOnline.ts:416-420` — başka topic SESSİZCE ELENİR). **Kritik ayrıntı:** bağlantıda varsayılan set atanır — `ws.subscriptions = new Set(['pcs','activeMissions','presence'])` (`:294`) | `presence, pnl, positions` — `pnl`/`positions` tanınmaz ve elenir, **ama varsayılan set sayesinde RN `pnlUpdate/equityUpdate/positionsDirty/positionsReady` fanout'unu YİNE DE ALIR** (`PnLFeedHandler.tsx:20`, `PositionsFeedHandler.tsx:20` çalışır). Kaybı dar: Redis `ws:subs:pcs` kaydı yok, `watchPositions` daraltması yok, yaşam döngüsü yok → bkz. D4 |
| LFA oyun kanalı | `lfa:action` (Normal/Dash/Onegetsu/Ultimate/Omegatsu/Passive) + `lfa:state_update`, `lfa:omegatsu_result`, `lfa:action_rejected` | Aynı sözleşme (`src/features/lfa/lfa.socket.ts`, `lfa.types.ts:3-10`) | Aynı `lfa:action` + state_update/omegatsu_result tüketimi (`src/hook/LFA/useLFAWebSocket.ts`) — **`lfa:action_rejected` handler'ı RN'de yok** |
| Chat | `chat:subscribe/send/history` — tek kanal `world` (`ViewModel/ChatViewModel.swift:21`); protokol `party:<roomId>` ve `dm:<peerId>` destekler ama iOS çağırmaz | `chat.socket.ts` + `chat.service.ts:35-47` (world/party/dm) | Chat YOK (grep `chat` → 0 tüketici) |
| Market fiyat akışı | `market:price_update` tüketir; sessizse `GET /market/tickers` 5sn polling fallback (`Service/RealTime/PriceTickService.swift`) | Redis `market:price_update` fanout (`wssOnline.ts:808`) | Tüketmez — fiyatları **doğrudan Binance**'ten alır (`src/services/binance/binance.service.ts`: REST `api.binance.com/api/v3/*` + WS `stream.binance.com:9443`) |
| Bildirim push'u (WS) | `notificationReceived` tüketir | `notification-event.worker.ts` → `notificationReceived` | Tüketmez |
| Canlı etkinlik | `liveEvent:leaderboard` tüketir | `wssOnline.ts:831` | Tüketmez |
| Oturum yönetimi | `sessionReplaced`, `reauthRequired`→`refreshAuth` | `wssOnline.ts:320,131` | `refreshAuth` gönderir; `sessionReplaced` handler'ı yok |

## 4. Veri Modelleri (Swift ↔ Prisma ↔ RN tipleri)

Sayılar: Prisma **138 model + 61 enum** (`CryptoHighwayServer/prisma/schema.prisma`, 3681 satır) · iOS **44 model dosyası** (`CryptoHighwayIOS/CryptoHighway/Model/`) · RN tipleri `src/services/<alan>/<alan>.types.ts` dosyalarında (~40 dosya; domain `User` tipi YOK — authStore Firebase `User` tutar).

### 4.1 Sözlük çevirisi — üç tarafın aynı kavrama farklı ad vermesi

| Kavram | Prisma (server) | iOS | RN | Durum |
|---|---|---|---|---|
| Trade emri | `Deployment` (schema.prisma:918-950) | `Order` (`Model/Order.swift`) | `IOrder` (`src/services/market/market.types.ts:20`) | Server yeniden adlandırdı; iOS route'u da yeni adla çağırıyor (`/processing-queue`), RN ESKİ `/orders`'ı çağırıyor (bkz. §3) |
| Pozisyon | `ActiveMission` (952-1006) | `Position` (`Model/Position.swift`) | `IPosition` (market.types.ts:1-16) | iOS `/active-intel`, RN eski `/positions` |
| Sinyal | `Mission*` ailesi (1019-1215) | `Signal*` (`Model/SignalData.swift` vb.) | `ISignal*` (`src/screens/TerminalScreen/Contents/SignalContent/services/signal.types.ts`) | iOS `/intel`, RN eski `/signals` |
| Cüzdan | `MemoryCore` (185-210, `p1xBalance/p1xReserved`) | `UserWallet` (`Model/UserWallet.swift`, `p1xBalance` + `usdBalance` geri-uyum alias) | `IWallet` (`profile.types.ts:56-74`, **`usdBalance/usdReserved`**) | RN eski para birimi adında |
| Trade yönü | `DeploymentSide = ATTACK\|REINFORCE` (1955-1958) | `side:String`+`direction:String?` (uyumlu) | **`'LONG'\|'SHORT'`** (market.types.ts:18) | RN, server'ın ATTACK/REINFORCE dönüşümünden habersiz |
| Strateji modu | `StrategyMode = BARBELL\|MISSION_FOLLOW` (2112-2115) | serbest `String?` | **`'BARBELL'\|'SIGNAL_FOLLOW'`** (profile.types.ts) | RN literal'i (`SIGNAL_FOLLOW`) sunucuda yok |
| Forge maliyeti | Decimal (`RefinementConfig` 24-49) | `p1xCost/p1xAmount` (`Model/RefinementModels.swift`) | **`usdCost/usdAmount`** (`src/services/refinement/refinement.types.ts`) | RN sapmış |
| Forge kademe | `tier` (String) | `currentTier/nextTier` + `ItemTier` enum | **`isParagon: boolean`** (eski ikili model) | RN eski model |

### 4.2 Prisma'da olup iOS modelinde olmayan alanlar (aynı modelin içinde)

- `User` (schema.prisma:68-183) ↔ `AppUser` (`Model/AppUser.swift`, 14 alan): iOS'ta YOK → `showcase`, `showcaseSlotBonus`, `nameColor`, `isSuspended`, `isBot`, `birthDate`, **`isGuest`**, `linkedAt`, `identityNamedAt`, `renameCount`. (iOS showcase/nameColor'ı ayrı endpoint'lerden okur: `CosmeticService.swift`, `ShowcaseService.swift` — model alanı olarak taşımaz.)
- `Item` (317-349) ↔ `Item.swift`: iOS'ta `metadata(Json)`, `totalSupply/circulatingSupply` YOK.
- `CaravanItem` (457-479) ↔ `CaravanItem.swift`: iOS'ta `status`, `liveEventId` YOK.
- `TmeState` (3305-3333) ↔ `TrueMind.swift TmeState`: iOS'ta `debt/league/leagueSlipping` ayrı yapılarda (`TmeDebt`, `TmeLeague`) — kablo uyumlu ama alan düzeni farklı.
- Yazım farkı: Prisma `canceledAt` (tek l, Deployment:918-950) ↔ iOS `cancelledAt` (çift l, `Order.swift`).
- Risk notu: `Game.slug` Prisma'da `String?` (nullable, 410-425), iOS `GameModel.swift`'te **non-optional `let slug: String`** — null gelirse decode kırılır. RN `IGame`'de alan hiç yok (`src/services/game/game.types.ts:1-7`).

### 4.3 RN tiplerinde olup diğer iki tarafta olmayanlar

- **`solanaPublicKey` + `SolanaLinkStatus`** (`profile.types.ts:35,66-67`): Prisma `MemoryCore`'da Solana alanı yok, iOS `UserWallet`'ta yok → **hayalet alan** (LinkSolanaWalletScreen ile birlikte rafa kalkmış).
- **Admin tip ailesi** (`src/services/admin/*/*.types.ts`): iOS'ta admin yüzeyi olmadığından karşılıksız.
- `ItemMetadata` (typed: baseCps/triggers/effects — `src/services/inventory/inventory.types.ts:2-29`): Prisma'da untyped `Json?`, iOS `Item`'da alan yok.
- RN `IUserItem`'da YOK olan Prisma/iOS alanları: `origin`, `masteryCount`, `gildedAt` (iOS `UserItem.swift`'te üçü de var; gilding/mastery mekaniği RN'e hiç gelmemiş).

### 4.4 Yalnız iOS'ta olan istemci-yerel modeller (server tablosu bilinçli yok)

`Achievement.swift` (başlıkta "No backend migration required"), `PulseLedger.swift` (rozet ekonomisi, @AppStorage), `RecordsLedger.swift` (kişisel rekor izleme), `ItemTier.swift` (tier görsel dili), `LFAStore` (oyun anlık durumu), `TpSlBand` (sunucu hesaplı yanıt şekli). RN'de bu kavramların hiçbiri yok (grep: achievement/pulse/records → 0 eşleşme, bkz. §1.4).

### 4.5 Prisma'da olup HİÇBİR istemcide modeli olmayan katman

Sunucuda şema + route var, iki istemciden yalnız iOS endpoint ile tüketiyor (model karşılığı §B'de): Quest/Season/LiveEvent/VIP/DailyReturn/Offer/Trial/TME/Guild-Order/Barter/Clash/FightArena ailesi. Yalnız sunucu-içi kalanlar: `TradingBot` (2428-2451, bot oyuncular), `EconomyMutation`, `UserSegment`, `ApiKey`, `PreRegistration*`, `ContentTranslation`, `Prompt/ActivePrompt` (v3-prompt flag arkası), `Room/Participant` (eski parti sistemi — iOS chat'i tek "world" kanalı kullanıyor: `ViewModel/ChatViewModel.swift:21`).

## 5. İçerik (iOS ContentPacks ↔ Server seed ↔ RN içeriği)

### 5.1 Kimlik hatları (kozmetik koleksiyonlar) — iOS+Server ekseni, RN'de sıfır iz

- iOS `ContentPacks/bushido-content-pack.md` (438 satır): "Ryu Etkisi" doktrini — 7 mekanizma kanunu, elenenler (gacha/loot-box/sahte kıtlık/whale-avı yasak), BUSHIDŌ hattı iş kalemleri. Yanında `gen-bushido-tiers.py` — 15 base kod (5 BUSHIDO + 5 TEMPEST + 5 TETSU) için paragon/ancient/primal SVG tier jeneratörü.
- Server seed'leri bu kanona açık atıf yapar: `scripts/seed-bushido-line.ts` başlığı **"Kanon: ContentPacks/bushido-content-pack.md (iOS repo)"** — 5 kozmetik item (`BUSHIDO_ENSO_BRUSH` 25.000 Gold vb.), vendor `system_caravan_trader`, stat'sız (P2W-imkânsız). Kardeşleri: `seed-tempest-line.ts`, `seed-tetsu-line.ts`.
- iOS asset kataloğu üç hattı 4 tier varyantıyla taşır: `Assets.xcassets/Images/items/` — bushido (zanshin-blade, enso-brush, mushin-keys, fudo-ember, ikken-taiko), tempest (raiko-fang, arashi-keys, kaminari-drum, denko-coil, susanoo-banner), tetsu (anvil, hammer, chain, brand, core) × base/paragon/ancient/primal (88 imageset).
- **RN**: `grep -rin "bushido|tempest|tetsu|enso|zanshin" src` → **0 sonuç**. RN item görselleri Firebase Storage URL'lerinden gelir (`src/constants/items.ts:53-80`) ve yalnız 8 temel LFA/refinement item kodu tanımlıdır (`ITEM_CODES`: ITM_101-104, ULTIMATE/CPS/MUGETSU_MASTER, scroll'lar + 4 "Photon Crypto Battlefield" power-up'ı — bu son dördü server'ın `LFA_ONLY_LAUNCH` gate'i arkasındaki ölü `/photon` düzeninin kalıntısı).

### 5.2 Tier merdiveni — üç tarafta iki farklı model

- Server: `PARAGON_MAX = 1010`, `ANCIENT_MAX = 11010` — Standard 0-9 / Paragon 10-1009 / Ancient 1010-11009 / Primal 11010 (`src/features/refinement/refinement.service.ts:14-15`).
- iOS: birebir aynı merdiven (`Model/ItemTier.swift` — Standard 0-9, Paragon 10-1009, Ancient 1010-11009, Primal Ancient 11010).
- RN: **eski ikili model** — `isParagon: boolean` (`src/services/refinement/refinement.types.ts`), Ancient/Primal kavramı yok; maliyet alanı `usdCost` (server `p1xCost` gönderir).

### 5.3 Server seed kataloğu ↔ istemci farkındalığı

| Seed (server `scripts/`) | iOS tüketimi | RN tüketimi |
|---|---|---|
| `seed-season.ts` + `seed-season-2/3.ts` (+ bind-premium, enrich) | `SeasonService.swift` + `HighwayPassView.swift` (SKU `pack.hpremium.s1/s2/s3`) | YOK (`grep "season"` → yalnız alakasız eşleşmeler) |
| `seed-quests.ts` | `QuestService.swift` + `QuestStripView` | YOK |
| `seed-daily-rewards.ts` | `DailyReturnService.swift` + 28 günlük takvim (`DailyReturnCalendarGrid.swift`) | YOK |
| `seed-events.ts` | `EventsService.swift` + `LiveEventCalendarView.swift` | YOK |
| `seed-vip-tiers.ts` | `VipService.swift` + `VIPStatusView.swift` | YOK |
| `seed-founder-pack.ts`, `seed-starter-pack(-499).ts` | `StoreOffersService.swift` (founder/rail) + `PackCatalogService.swift` + StoreKit SKU'ları | YOK (RN'de pack catalog çağrısı yok) |
| `seed-offer-templates.ts` | `OffersRailViewModel.swift` | YOK |
| `seed-bushido/tempest/tetsu-line.ts` | asset + `FightStance.swift` duruşları + `syncWornDoctrine` | YOK |
| `seed-bots.ts` (BOTS_ENABLED — dünyayı canlı gösterir) | dolaylı (leaderboard/market yüzeylerinde bot ayrımı yok) | dolaylı |
| `seed-vendor-liquidity.ts`, `seed-marketplace-notification-templates.ts` | Marketplace/bildirim yüzeyleri iOS'ta canlı | RN marketplace kısmen (kırık `/marketplace/orders` path'i ile) |

### 5.4 Lokalizasyon

**ÇAPRAZ DENETİMDE ANAHTAR-DÜZEYİ DİFF YAPILDI** (ilk sürümde yalnız "kapsam iOS'ta daha geniş" deniyordu; A26 ise yerelleştirmeyi "AYNI" sayıyordu — ikisi de düzeltildi):

| Taraf | Anahtar sayısı | en↔tr iç tutarlılık | Kanıt |
|---|---|---|---|
| iOS | **2656** | 0 fark (iki dilde birebir) | `grep -c '^"' en.lproj/Localizable.strings` = `tr.lproj` = 2656 |
| RN | **685 yaprak anahtar** (1157'şer satır JSON) | 0 fark (en-only 0, tr-only 0) | `en.json`/`tr.json` özyinelemeli yaprak sayımı |
| **Açık** | **≈1971 anahtar** (iOS ≈3,9× RN) | — | — |

Her iki istemci de kendi içinde tutarlı (eksik çeviri yok); fark **kapsam** farkıdır ve yalnız "eksik ekran"dan gelmez.

- **Server-tarafı yerelleştirme — asıl kırık nokta:** `resolveLocale` middleware'i her istekte `Accept-Language` → `req.locale: 'tr'|'en'` çözer, **başlık yoksa `'en'`e düşer** (`middlewares/resolveLocale.ts:29-36`, mount `app.ts:132`); tüketiciler `item.controller`, `user.item.controller`, `store.item.controller`, `disclaimer.controller`. iOS her isteğe başlığı koyar (`Service/Core/APIClient.swift:168`). **RN HİÇ göndermiyor** (`grep -rn "Accept-Language" src` → **0**) → Türk Android kullanıcısı item adlarını, mağaza metinlerini ve disclaimer'ı **daima İngilizce** görür: uygulama kabuğu Türkçe, sunucu içeriği İngilizce. Bu, A26'nın "lokalizasyon AYNI" hükmünü geçersiz kılar (bkz. D24).

## 6. Görsel/Tasarım + Platform Özellikleri

### 6.1 Ödeme (IAP)

| Konu | iOS | RN |
|---|---|---|
| SDK | StoreKit 2 (`Service/IAPManager.swift`: merge'li ürün yükleme, intro-offer uygunluğu, transaction listener, `restorePurchases`, grant-route persist `iap.grantRoutes.v1`, yabancı transaction teslimi, misafir duvarı köprüsü) | `react-native-iap` v14 (`src/hook/iap/useIAPController.ts`, `src/hook/subscription/useSubscriptionController.ts`); **`IAPProvider` hiçbir yerde mount edilmemiş** (`src/providers/IAPProvider.tsx`) |
| Katalog | StoreKit dosyasında tam: gold_tier_1/2/3 ($0.99/4.99/9.99), pack.starter099/starter/founder/hpremium.s1-3 ($0.99-4.99), abonelik "LFA Tiers": basic $0.99 / premium $1.99 / pro $8.99 / **ultimate $44.99** (`CryptoHighway.storekit`) | Ürün ID'leri backend'den (`googleProductId`); pack/founder/season kataloğu YOK — yalnız caravan item + topup + abonelik (`useCaravanController.ts`, `SubscriptionBody`) |
| Doğrulama | `POST /purchases` + `POST /subscriptions/purchase` (APPLE) — server `store-provider/apple-jws` bütünlüğü + `/v3/apple/webhook` S2S | `POST /purchases` (GOOGLE, `purchaseToken`) + `/subscriptions/purchase|restore`; server `POST /subscriptions/google` + `/refund/webhook/google` |
| Satın alma töreni | PurchaseAscension + PackReveal + DojoHandoff overlay zinciri (`View/MainTabView.swift:582-599`) | Yok (başarı alert/refetch) |

### 6.2 Reklam

- iOS: 5 placement tanımlı (`daily_wheel, reward_double, forge_boost, lfa_revive, energy_refill` — `Service/Ads/RewardedPlacement.swift`, server aynası `caravan.ad-reward.service.ts`), SSV `custom_data = uid:placement`; ama **SDK bağlı değil** — `StubRewardedAdLoader` her zaman `.unavailable` (`Service/Ads/RewardedAdLoader.swift:15-60`), çifte karanlık: stub + `ADS_ENABLED` flag'i.
- RN: **GERÇEK AdMob** (`react-native-google-mobile-ads`, `src/hook/ads/useRewardedAd.ts`, SSV customData=userId, manifest'te APPLICATION_ID + AD_ID izni); tek tüketici `WatchAdSection` (Caravan içi).
- Server: SSV callback public `GET /caravan/ad-reward/callback` + `GET /caravan/ad-reward/status`; RN'in ayrıca çağırdığı `POST /caravan/ad-reward` artık yok (§3.2).

### 6.3 Push / bildirim

- iOS: FCM + APNs tam entegre (`AppDelegate.swift:11-160`), cihaz kaydı `POST /notifications/devices/register`, tercih/consent uçları, **PushDeepLinkRouter** + `PushDeepLinkHost` (tek routing otoritesi), yerel hatırlatıcılar (`DailyReturnReminderScheduler`, `LFAStreakReminderScheduler` — 22s/72s), WS `notificationReceived` + in-app toast FIFO'su.
- RN: FCM hook'u yazılmış (`src/hook/usePushNotification.ts`: Android 13 izni, token kaydı, topic tercihleri, foreground mesaj → query invalidation) ama **hiçbir bileşen çağırmıyor** → cihaz kaydı fiilen çalışmaz; arka plan handler `index.js`'te. Bildirim listesi/okundu API'leri kullanılıyor (`notification.hook.ts`).
- İki taraf da aynı topic sözlüğünü bilir: `MARKETPLACE/TRADE/SOCIAL/SYSTEM/MARKETING` (iOS `Extensions&Enums/NotificationType.swift` ↔ RN `usePushNotification.ts` ↔ server prisma `NotificationTopic` 2225-2232).

### 6.4 Deeplink / evrensel link

- iOS: `cryptohighway://` şeması, 7 rota (`/terminal,/pro,/lfa,/activity,/store,/signals,/market/deployments`), normalize + outcome telemetrisi (`Utils/DeepLinkRouter.swift`); server AASA servisi `GET /.well-known/apple-app-site-association` (`src/features/app/well-known.route.ts` — bilinçli anonim mount).
- RN: **deeplink YOK** — manifest'te yalnız MAIN/LAUNCHER, `NavigationContainer`'a `linking` prop'u verilmemiş; `Linking` yalnız dışa açış (Play Store).

### 6.5 Gerçek zamanlılık, konfig, telemetri

- Feature flag: iOS `GET /config/flags` + disk cache, bilinmeyen flag=kapalı (`Service/RemoteConfigManager.swift` — Firebase RC değil, kendi backend'i). RN'de `/config/flags` çağrısı YOK (`grep "config/flags" src` → 0) — RN modül kilitleri tamamen istemci-yerel `MODULE_REGISTRY` (`src/store/moduleStore.ts`).
- A/B deney: iOS `GET /experiments/assignments` (`Service/ExperimentManager.swift`); RN'de yok.
- Analitik: iOS birinci parti batch `POST /analytics/events` (20 event/30sn, snake_case taksonomi) + pre-auth `FunnelTelemetry` (`/logs/error` üstünden anonim huni); RN yalnız hata logu `POST /logs/error` (`src/services/log/log.service.ts`) + prod `console.error` yakalama (`App.tsx`).
- Sürüm kapısı: iOS `checkMinVersionGate` (`Coordinators/AppCoordinator.swift`) ↔ RN `useAppInfo` semantic karşılaştırma → `UpdateRequired` (`src/navigations/AppNavigator.tsx`, `RootNavigator.tsx`) — AYNI mekanizma, iki platform kaydı server'da `GET /app-info/IOS|ANDROID` (`src/features/app/app.route.ts`).

### 6.6 Duyusal katman (görsel/işitsel kimlik)

- iOS: 41 `ActionSound` + 15 doktrin stinger'ı + 6 sistem SFX (`Service/SFXManager.swift`), 7 ambiyans loop'u + doktrin temaları (`Service/AmbienceManager.swift`, crossfade 1.2s), 8 haptik olayı (`Utils/HapticManager.swift`), trauma-shake/celebration host zinciri (~15 overlay, `View/MainTabView.swift:511-908`), `ReviewPrompt` (kazanılmış-an bütçesi), tema tercihi dark/light (`userThemePreference`), tab tint'i veri/kimlik renginde.
- RN: `react-native-haptic-feedback` (LFA fazında 800ms'de bir impact), confetti (`ConfettiOverlay` count 80), `DynamicIslandNotification`, Matrix yağmuru ProLockedScreen'de; ambiyans/SFX yöneticisi YOK (`grep -ri "sound|sfx|ambience" src` yalnız haptic/video eşleşmeleri), StoreReview istemi YOK.
- Ortak görsel dil: Inter + DMSans font aileleri iki tarafta da (`iOS Info.plist fontları` ↔ RN `src/assets/fonts/` 36 ttf), koyu tema varsayılan, aynı coin ikonu CDN'i (`spothq/cryptocurrency-icons` — iOS `Service/CoinIcon/CoinIconService.swift` ↔ RN `src/components/CoinIcon.tsx:25`).

### 6.7 Tek tarafta olan platform yetenekleri (özet)

- Yalnız iOS: Guest oturumu + hesap bağlama, Apple Sign-In (gerçek), AASA/universal link zemini, StoreKit intro offer + restore akışı, deeplink şeması, in-app review, yerel bildirim zamanlayıcıları, A/B deneyleri, birinci parti analitik, celebration/tören motoru, ambiyans/SFX, coachmark/tutorial motoru (`Components/Tutorial/CoachmarkEngine.swift`), widget/watch/appclip YOK (tek hedef — `project.pbxproj`).
- Yalnız RN: Admin paneli (rol tabanlı `FloatingAdminSwitch`), gerçek AdMob, Unity köprü altyapısı (stub native), WebView site modu, NetworkBarrier (offline blokaj + RNRestart), Binance doğrudan piyasa verisi, Solana bağlama iskeleti (devre dışı), `react-native-restart`.

---

## A) AYNI OLANLAR (üç tarafta uyumlu / iki istemcide eşdeğer)

| # | Kalem | iOS kanıtı | RN kanıtı | Server kanıtı |
|---|---|---|---|---|
| A1 | Firebase Auth + ID token Bearer | `Service/Firebase/FirebaseAuth.swift` | `src/services/apiClient.ts` | `app.ts:218 authenticator` |
| A2 | API host `api.cryptohighway.app` | `Service/Core/APIClient.swift:89` | `.env:1` | prod host |
| A3 | Google Sign-In | `ViewModel/AuthViewModel.swift` | `src/hooks/useSocialAuth.ts` | Firebase identities (`prisma User.identities`) |
| A4 | E-posta OTP doğrulama + şifre sıfırlama | `AuthService.swift` (`/auth/verifications(+confirm)`, `/auth/reset-password`) | `src/services/auth/auth.service.ts` aynı uçlar | `auth.route.ts` |
| A5 | Kullanıcı adı uygunluk kontrolü | `AuthService.swift` `/auth/check-username` | `RegUsername/hooks/useCheckUsername` | `auth.route.ts` |
| A6 | LFA WS protokolü: 6 aksiyon + state_update + omegatsu_result | `Service/RealTime/RealTimeService.swift:926-983` | `src/hook/LFA/useLFAWebSocket.ts` | `lfa.socket.ts`, `lfa.types.ts:3-10` |
| A7 | LFA sabitleri: Onegetsu 1M P1X, Omegatsu fazı 3.7s | `Utils/LFACost.swift` | `LFAInfoModal.tsx`, `OnegetsuIndicator.tsx:OVERLAY_DURATION` | `lfa.config.ts:3` |
| A8 | LFA ekipman: 3 slot, equip/unequip uçları | `ViewModel/LFAViewModel.swift`, `LFAService.swift` | `src/hook/LFA/lfa.hook.ts` (slot 0-2) | `user.item.route.ts` |
| A9 | Ekipman stat formülü (base+std+paragon scaling) | `Model/LFAEquipment.swift:130` | `src/constants/items.ts calcLFAItemStats` | `lfa.service.ts:74-189` |
| A10 | Presence/online sayacı (WS `presence` topic) | `RealTimeService.swift` | `src/hook/usePresence.ts` | `wssOnline.ts:415,448` |
| A11 | Marketplace anlık alım-satım: pairs/snapshot/quote/market-buy/sell/trades-me | `MarketPlace/MarketPlaceService.swift` | `src/services/marketplace/marketplace.service.ts` (bu altı uç ÇALIŞIR) | `market.deployment.route.ts`, `market.trade.route.ts` |
| A12 | Store (item satışı): list/purchase/bid/create/delete | `StoreItemsService.swift` | `src/services/store-item/storeItem.service.ts` | `store.item.route.ts` |
| A13 | Envanter: `/users/:id/items` ailesi | `UserService.swift`, `LFAService.swift` | `src/services/inventory/inventory.service.ts` | `user.item.route.ts` |
| A14 | Arkadaşlık: request/accept/reject/list | `FriendsService.swift` | `src/services/friend/friend.service.ts` | `friend.route.ts` |
| A15 | Favori coin CRUD | `FavoritesService.swift` | `src/services/favorite/favorite.service.ts` | `leverage/favorite/favorite.route.ts` |
| A16 | Avatar kataloğu `GET /avatars?kind=` | `AvatarService.swift` | `src/services/avatar/avatar.service.ts` | `avatar.route.ts` (public) |
| A17 | Bildirim listesi/okundu/unread-count + tercihler + cihaz kaydı uçları | `UserService.swift`, `Notifications/*` | `src/services/notification/notification.service.ts` | `user.notification.route.ts`, `notification/*` |
| A18 | Bildirim topic sözlüğü (MARKETPLACE/TRADE/SOCIAL/SYSTEM/MARKETING) | `Extensions&Enums/NotificationType.swift` | `usePushNotification.ts`, `NotificationsScreen` | prisma `NotificationTopic:2225-2232` |
| A19 | Liderlik tablosu `GET /leaderboards/:title` | `LeaderBoardsService.swift` | `src/services/leaderboard/leaderboard.service.ts` | `leaderboard.route.ts` |
| A20 | Showcase (profil vitrini) GET/POST | `ShowcaseService.swift` | `src/screens/ActivityScreen/services/showcase.service.ts` | `showcase.route.ts` |
| A21 | Caravan mağaza + topup listeleri ve IAP doğrulaması `POST /purchases` | `CaravanService.swift`, `CaravanTopupsService.swift` | `src/services/caravan/caravan.service.ts` | `caravan.item/topup.route.ts`, `purchase.route.ts` |
| A22 | Abonelik satın alma `POST /subscriptions/purchase` + aktif abonelik sorgusu | `PurchaseService.swift`, `SubscriptionStatusService.swift` | `src/services/subscription/subscription.service.ts` | `subscription.route.ts` |
| A23 | PnL istatistik/analiz `GET /pnl/stats|analysis` | `PnlStatsService.swift` | `src/services/pnl/pnl.service.ts` | `p1xelScore` çift mount `/pcs`+`/pnl` (`app.ts:333-334`) |
| A24 | Hata logu `POST /logs/error` | `AuthTelemetry.swift:115`, `FunnelTelemetry.swift:287` | `src/services/log/log.service.ts` | `ui-log.route.ts` |
| A25 | Zorunlu güncelleme kapısı (min sürüm) | `AppCoordinator.swift checkMinVersionGate` + `GET /app-info/IOS` | `useAppInfo` + `UpdateRequired` (`AppNavigator.tsx`) + `GET /app-info/ANDROID` | `app.route.ts` publicRouter |
| A26 | Lokalizasyon: **yalnız dil SETİ** (EN+TR) + cihaz dili/kalıcı seçim mekanizması — *kapsam ve sunucu-tarafı çözüm AYNI DEĞİL, bkz. §5.4 + D24* | `Localization/en|tr.lproj` (**2656** anahtar), `LanguageManager.swift`, her isteğe `Accept-Language` (`APIClient.swift:168`) | `locales/en|tr.json` (**685** yaprak anahtar), `i18n.ts`; **`Accept-Language` göndermiyor** | `resolveLocale` middleware (`app.ts:132`) — başlık yoksa `'en'` |
| A27 | 3 görünür tab + Terminal merkez/varsayılan | `MainTabView.swift` | `TerminalNavigator.tsx` | — |
| A28 | Koyu tema varsayılan + Inter/DMSans font aileleri | `Assets Colors`, Info.plist fontları | `src/theme/colors.ts`, `src/assets/fonts/` | — |
| A29 | Coin ikon CDN'i (spothq/cryptocurrency-icons) | `Service/CoinIcon/CoinIconService.swift` | `src/components/CoinIcon.tsx:25` | — |
| A30 | Refinement preview/refine uçlarının varlığı | `RefinementService.swift` | `src/hook/refinement/useRefinement.ts` | `refinement.route.ts` (alan adları farkı için bkz. D7) |
| A31 | Sinyal kavramı ve akış şekli (current/apply/execute/reactions/leaderboard) | `SignalService.swift` (`/intel/*`) | `SignalContent/services/signal.service.ts` (`/signals/*` — path'i kırık, bkz. B/D) | `mission.route.ts` |
| A32 | Splash video → auth → ana ekran açılış düzeni | `SplashVideoView.swift`, `AppCoordinator.swift` | `SplashScreen/index.tsx` (`splash-screen-video.mp4`), `App.tsx` | — |

## B) iOS'TA EKSİK OLANLAR (RN'de veya Server'da var, iOS'ta YOK)

Her satırda iOS'ta NEREDE arandığı not edildi.

| # | Kalem | Nerede var (kanıt) | iOS'ta arama kanıtı (yok) |
|---|---|---|---|
| B1 | **Admin paneli** (dashboard, kullanıcı/item/oyun/caravan/sinyal/abonelik/bildirim/ödül/sürüm yönetimi) | RN: `src/navigations/AdminNavigator.tsx`, `src/screens/Admin/*`, `src/services/admin/*` (64 çağrı) · Server: requirePermission(ADMIN) uçları (`campaign.route.ts`, `template.route.ts`, `leaderboard.route.ts`, `subscription.plan.route.ts`, `store-product.route.ts`, `caravan.*.route.ts`, `item/game/category` CRUD) | `grep -rli "admin" CryptoHighway --include="*.swift"` → yalnız FeatureGate/izin sözcükleri; Admin View/Navigator dosyası yok |
| B2 | **Gerçek reklam SDK'sı** (AdMob rewarded) | RN: `react-native-google-mobile-ads` (`package.json:45`), `src/hook/ads/useRewardedAd.ts`, `WatchAdSection.tsx` · Server: SSV callback (`caravan.public.route.ts:10`) | iOS `Service/Ads/RewardedAdLoader.swift:15-60` — protokol + `StubRewardedAdLoader` (her zaman `.unavailable`); GoogleMobileAds SPM paketi bağlı değil (dosya başlığında "KULLANICI adımıdır" notu) |
| B3 | **Unity oyun motoru katmanı** | RN: `UnityGameLayer.tsx`, `UnityView.tsx`, `useUnityScene.ts`, `services/unity/unityBridge.ts` (native tarafı stub olsa da köprü yazılı) | `grep -rli "Unity" CryptoHighway --include="*.swift"` → yalnız "community/opportunity" kelime içi eşleşmeler |
| B4 | **Store satış/alış geçmişi ekranı** (`/users/:id/store/sales`, `/store/purchases`) | RN: `Profiles/SalesHistoryScreen` + `profile.service.ts` · Server: `user.store.route.ts` | iOS `StoreItemsService.swift` yalnız items/bids uçları; `grep -rn "store/sales\|store/purchases" CryptoHighway` → 0 (iOS History ekranı trade geçmişi gösterir: `MarketPlace/TradeService.swift /marketplace/trades/me`) |
| B5 | **Abonelik planlarını backend'den okuma** (`GET /subscriptions/plans`) | RN: `subscription.service.ts` · Server: `subscription.plan.route.ts` | `grep -rn "subscriptions/plans" CryptoHighway` → 0 — iOS plan meta'sını StoreKit ürünlerinden alır (`IAPManager.swift`) |
| B6 | **`POST /subscriptions/restore` ucu** | RN: `subscription.service.ts restoreSubscription` · Server: `subscription.route.ts` | `grep -rn "/restore" CryptoHighway --include="*.swift"` → 0 endpoint çağrısı; iOS restore'u StoreKit `restorePurchases()` + `notifyBackend` (`IAPManager.swift:611-622`) ile çözer |
| B7 | **Blueprint kataloğunu sunucudan okuma** (`GET /refinement/blueprints`) | RN: `useRefinementBlueprints` (`src/hook/refinement/useRefinement.ts`) · Server: `refinement.route.ts` | `grep -rn "blueprints" CryptoHighway` → yalnız lokal `ItemBlueprint` enum (`Model/LFAEquipment.swift:130`) — stat sabitleri derlenmiş, sunucu değişikliği iOS'a yansımaz |
| B8 | **Public kullanıcı sayacı** (`GET /stats/user-count`) | RN: `src/services/stats/stats.service.ts` · Server: `statistics.public.route.ts` | `grep -rn "user-count\|/stats" CryptoHighway` → 0 — iOS canlı sayacı WS `onlineCount`'tan alır |
| B9 | **HTTP chat geçmişi** (`GET /chat/history`) | Server: `chat.route.ts` | iOS geçmişi WS `chat:history` ile alır (`RealTimeService.swift:856`); HTTP çağrısı yok |
| B10 | **Bid "pending" aksiyonu** (`POST .../bids/:bidId/pending`) | RN: generic `{action}` parametresi (`profile.service.ts`) · Server: `user.store.route.ts` | iOS `StoreItemsService.swift` yalnız accept/reject/cancel |
| B11 | **Cüzdan modu/dağılım/pool-transfer uçları** (`PATCH /memory-cores/mode`, `PUT /memory-cores/distribution`, `POST /memory-cores/pool-transfer`) | Server: `memoryCore.route.ts` (RN'de de yok — eski `/wallets` path'inde kalmış) | iOS `WalletService.swift` yalnız `strategy-mode`; `grep -rn "pool-transfer\|memory-cores/mode" CryptoHighway` → 0 |
| B12 | **Sinyal geçmişi ucu** (`GET /intel/history`) | Server: `mission.route.ts` (RN eski `/signals/history` adıyla ister) | `grep -rn "intel/history" CryptoHighway` → 0 — iOS `intel/cards` ile benzer ihtiyacı karşılar |
| B13 | **Kayıtta e-posta ön kontrolü** (`POST /auth/check-email`, `/auth/check-user-existence`) | RN: `auth.service.ts` · Server: `auth.route.ts` | `grep -rn "check-email\|check-user-existence" CryptoHighway` → 0 (iOS yalnız check-username) |
| B14 | **Clash (rekabetçi kart maçı) istemcisi** — 8 uçlu route + 3 prisma modeli | Server: `clash.route.ts`, prisma `Clash/ClashPlay/ClashRank:3606-3681`, `CLASH_ENABLED` flag (kapalı doğar) | `grep -ri "clash" CryptoHighway --include="*.swift"` → 0 (RN'de de yok — henüz hiçbir istemci bağlanmamış) |
| B15 | **Marketplace OHLC + tradeable uçları** (`GET /marketplace/trades/ohlc/:id`, `/pairs/items/tradeable`, `/pairs/for-item/:itemId`) | Server: `market.trade.route.ts`, `trade.pair.route.ts` · RN for-item'ı kullanır (`marketplace.service.ts`) | `grep -rn "ohlc\|for-item\|tradeable" CryptoHighway` → 0 |
| B16 | **Offline blokaj bariyeri + uygulama restart'ı** | RN: `src/components/NetworkBarrier.tsx` (NetInfo + bloklayan sheet + `RNRestart`) | iOS `Service/NetworkMonitor.swift` yalnız pasif izleme; bloklayan bariyer/restart yok (`grep -rn "restart" CryptoHighway --include="*.swift"` → 0 uygulama-restart'ı) |
| B17 | **WebView site modu** (uygulama içinde cryptohighway.app) | RN: `TerminalNavigator.tsx:119-133` | iOS'ta site WebView'i yok — WebView yalnız `TradingChart.swift` grafik köprüsü |
| B18 | **Solana cüzdan bağlama iskeleti** (UI + tip alanları) | RN: `LinkSolanaWalletScreen/`, `profile.types.ts:35,66` (devre dışı/route yorumda) | `grep -rn "Solana" CryptoHighway` → yalnız SOL coin adı/rengi (`CryptoView.swift:61,857`); server'da da alan yok — hayalet özellik |
| B19 | **Sinyal toplu emir ucu** (`POST /signals/apply-orders` benzeri çoklu-varlık uygulama UI'ı) | RN: `SignalApplyScreen` (varlık başına aç/kapa + margin, toplu gönderim) | iOS `ApplySignalSheet` tek istekle `POST /intel/apply` kullanır; varlık-başına seçim UI'ı yok (`View/Main/Signal/Signal.swift`) |
| B20 | **Sunucu-kaynaklı ürün kimliği (SKU) çözümü** — *çapraz denetimde eklendi* | RN SKU'yu **sunucudan okur** (`hook/iap/useIAPController.ts:43` `googleProductId` eşleşmesi); `grep "com.cryptohighway" src` → 0 gömülü SKU · Server tek otorite: `StoreProduct.appleProductId/googleProductId @unique` (`schema.prisma:432-433`), `PackDefinition` aynı (`:2820-2821`) | iOS SKU'ları **derleme-zamanı gömülü** (`com.cryptohighway.sub.{basic,premium,pro,ultimate}`, `pack.{founder,starter,hpremium}`) → sunucu kataloğu değişince iOS'a yansımaz, yalnız yeni sürümle düzelir. `seed-starter-pack-499.ts:26-33` bu kaymayı belgeliyordu: "iOS `pack.starter` satıyor, backend `pack.starter099` tanımlıyor … asla satılamaz" — **ama ikinci tur ölçümü bu kaymanın KAPATILDIĞINI gösteriyor**: `packdefinition.seed.json:21-22` `starter_499` anahtarı `appleProductId: com.cryptohighway.pack.starter` taşıyor ve **tek `active:true` pakettir** (`:45`); `starter_099` ise `active:false` (`:17`). Yani script işini görmüş. **Bu, B7 (blueprint'leri lokalden okuma) ile aynı desendir**, ama ilk sürümde sanıldığından **daha küçüktür**. Ayrıntılı üç-taraflı SKU matrisi ve geri çekilen iddialar: D21 + 03 §7.1 |
| B21 | 🟠 **Abonelik iptal / yönetim yolu (uygulama içinden)** — *üçüncü turda eklendi* | RN Play Store abonelik yönetim ekranına **deep-link** atıyor: `hook/useSubscriptionController.ts:180` → kullanıcı uygulamadan çıkmadan iptale ulaşıyor | iOS'ta `showManageSubscriptions` (StoreKit 2) **hiç geçmiyor**; yalnız düz metin bilgilendirme (`DisclaimerViewModel.swift:291`). Daha keskini: `AccountInfo.swift:504` kullanıcıya *"aktif abonelikler hesap silmeyle iptal olmaz"* **diyor ama iptal yolu VERMİYOR** → eksiklik **biliniyor**, kullanıcı uyarılıyor, ama uyarının gereğini yapacak düğme yok. **Nadir ters-yön asimetri: Android burada iOS'tan ileride.** İkinci risk katmanı Apple inceleme yüzeyidir (abonelik yönetimine erişilebilir yol beklenir). Bkz. D27 |

## C) iOS'TA FAZLA OLANLAR (yalnız iOS istemcisinde var; RN'de yok)

RN arama yöntemi: `grep -rli "<anahtar>" CryptoHighwayRN/src --include="*.ts" --include="*.tsx"` (her satırda anahtar kelime verildi; §1.4'teki toplu tarama + kalem başına ek tarama). "Server" sütunu backend desteğini gösterir — çoğu kalem server+iOS ikilisi olarak yaşıyor.

| # | Kalem | iOS kanıtı | Server kanıtı | RN arama (0 sonuç) |
|---|---|---|---|---|
| C1 | FightArena / DŌJŌ (kata merdiveni, günlük ödül slotları, sunucu re-sim) | `View/Main/Games/FightArena/*` (DojoGate/FightBout/FightStance/StanceChamber), `FightArenaService.swift` | `fightarena.route.ts`, prisma `FightArenaRun:2919` | `fight-arena`, `dojo` |
| C2 | DailyChallenge (günlük modifier + zincir hedefi + claim) | `View/Main/DailyChallenge/DailyChallengeView.swift`, `DailyChallengeService.swift` | `daily-challenge.route.ts` (always-on) | `daily-challenge` |
| C3 | DailyReturn (28 günlük giriş takvimi, 7/14/21/28 milestone) | `Components/DailyReturn/DailyReturnCalendarGrid.swift`, `DailyReturnService.swift`, `DailyReturnSceneHost` | `daily-return.route.ts`, prisma `DailyReturnClaim:2776` | `daily-return` |
| C4 | Quest board (günlük görevler + claim) | `QuestService.swift`, `NewComponents/Activity/QuestStripView.swift` | `quest.route.ts`, prisma `QuestDefinition:2873` | `quests/home` (`grep "quests"` → 0; "quest" eşleşmeleri "request" kelime içi) |
| C5 | Season / HighwayPass (battle pass, FREE+PREMIUM, retro-unlock, s1-s3 SKU'ları) | `View/Main/HighwayPassView.swift`, `SeasonService.swift`, `HighwayPassViewModel.swift` | `season.route.ts`, prisma `SeasonDefinition:2975`, seed `seed-season*.ts` | `season`, `highway pass` |
| C6 | LiveEvents (takvim + enroll + event leaderboard + WS fanout) | `View/Main/LiveEventCalendarView.swift`, `LiveEventDetailView.swift`, `EventsService.swift` | `events.route.ts`, prisma `LiveEvent:3089`, WS `liveEvent:leaderboard` | `events/` uçları (`grep "events/"` → 0; "events" eşleşmeleri DOM/analytics) |
| C7 | VIP (lifetime puan → tier, aylık Gold maaşı, çerçeve motifi) | `View/Main/VIP/VIPStatusView.swift`, `VipService.swift` | `vip.route.ts`, prisma `VipTierConfig:3151` | `vip` |
| C8 | TME / TrueMind (mindScore, lig, borç — meditasyon defteri) | `Model/TrueMind.swift`, `TrueMindService.swift`, `Components/TrueMind/TrueMindCard.swift` | `tme.route.ts`, prisma `TmeState:3305` | `tme`, `truemind` |
| C9 | ReforgeTrial (süreli yüksek-tier klavye tadımı, kaldıraca etkir) | `ReforgeTrialService.swift`, `ReforgeTrialViewModel.swift`, `ReforgeTrialBridge.swift` | `trial.route.ts`, prisma `UserTrialGrant:2727` | `trial`, `reforge` |
| C10 | Doctrine Orders / OrderHub (3 lonca, haftalık Convergence, vanguard) | `View/Main/OrderHubView.swift`, `OrdersService.swift`, `OrderContributionToastHost` | `orders.route.ts` (`GET /orders/standings`), prisma `OrderMembership:3286` | `standings`, `convergence`, `order hub` |
| C11 | Barter (P2P item takası, çift kilit) | `BarterService.swift`, `Components/Friends/BarterSheet.swift` | `barter.route.ts`, prisma `Barter:3552` | `barter` |
| C12 | Gift (arkadaşa item hediyesi) | `GiftService.swift`, `Components/Friends/GiftSheet.swift` | `gift.route.ts` (`POST /gifts`) | `gift` |
| C13 | WorldChat (WS sohbet + moderasyon: block/report) | `View/Main/Chat/WorldChatView.swift`, `ChatViewModel.swift`, `ChatModerationService.swift` | `chat.route.ts`, `chat.socket.ts` (world/party/dm) | `chat` (`grep "chat"` → 0 tüketici) |
| C14 | Kozmetik dükkânı: isim rengi + showcase slotu satın alma | `CosmeticService.swift` (`/users/me/cosmetics/*`), `NameColorSheet.swift` | `user.route.ts` cosmetics uçları | `cosmetics`, `name-color` |
| C15 | IdentityClaim (isim töreni + ücretli rename) | `IdentityClaimService.swift`, `IdentityClaimSheet/CeremonyHost` | `user.route.ts` identity-claim, flag `IDENTITY_CLAIM_ENABLED` | `identity-claim` |
| C16 | Misafir modu + hesap bağlama köprüsü | `GuestSession.swift`, `GuestEntryView.swift`, `LinkAccountSheet.swift`, `AccountLinkBridge` | `POST /users/guest`, `/users/me/link`, prisma `User.isGuest` | `guest`, `anonymous` |
| C17 | Founder teklifi + FounderPeak kartı + OffersRail + PackCatalog | `StoreOffersService.swift`, `FounderOfferViewModel.swift`, `FounderPeakCardHost.swift`, `PackCatalogService.swift` | `store-offer.route.ts`, `purchase.route.ts /purchases/packs/catalog`, seed `seed-founder-pack.ts` | `founder`, `store-offers`, `packs/catalog` |
| C18 | Tycoon pasif hasat (offline P1X, ratePerHour×maxHours) | `TycoonService.swift`, `LFALaserView.swift` | `tycoon.route.ts` (`POST /v3/tycoon/overload`), prisma `MemoryCore.lastTycoonClaimAt` | `tycoon`, `overload` |
| C19 | v3 Badge slotları (slot başına paragon + seçilebilir pasif) | `Model/BadgeSlot.swift`, `LFAService.swift /v3/badges` | `v3-badge/badge.route.ts`, prisma `UserBadge:2504` | `v3/badges` |
| C20 | Achievements (5 kategori, istemci-yerel eşikler + kutlama) | `Model/Achievement.swift`, `AchievementsView.swift`, `AchievementWatcher` | — (bilinçli istemci-yerel; "No backend migration required") | `achievement` |
| C21 | PulseLedger (rozet ekonomisi) + RecordsLedger (kişisel rekorlar) | `Model/PulseLedger.swift`, `Model/RecordsLedger.swift` | — (istemci-yerel @AppStorage) | `pulse`, `records ledger` |
| C22 | Streak hub + streak rozet merdiveni + yerel hatırlatıcılar | `StreakHubView.swift`, `StreakBadge.swift` (7/30/90/365/730/1280), `LFAStreakReminderScheduler.swift`, `DailyReturnReminderScheduler.swift` | streak verisi `lfa:omegatsu_result.currentStreak` | `streak` (RN'de yalnız Signal streak bar'ı — LFA streak yüzeyi yok) |
| C23 | Tutorial/Coachmark motoru + TutorialHub (Forge/Subscription/TierSystem eğitimleri) | `Components/Tutorial/CoachmarkEngine.swift`, `View/Main/Tutorials/*` | — | `coachmark`, `tutorial` |
| C24 | Apple Sign-In (çalışan) | `Utils/AppleSignInDelegate.swift` | Firebase identities | RN'de buton no-op (`SocialSection.tsx:46-52`) |
| C25 | Deeplink şeması + push deeplink + AASA | `Utils/DeepLinkRouter.swift` (7 rota), `PushDeepLinkRouter.swift` | `well-known.route.ts` (AASA) | manifest'te intent-filter yok, `linking` prop'u yok |
| C26 | Birinci parti analitik + pre-auth huni telemetrisi + A/B deneyleri | `AnalyticsManager.swift`, `FunnelTelemetry.swift`, `ExperimentManager.swift` | `analytics.route.ts`, `experiment.route.ts` | `analytics/events`, `experiments` |
| C27 | Uzak feature-flag tüketimi (`GET /config/flags`) | `RemoteConfigManager.swift` | `feature-flag.route.ts` + 15 flag'lik `PHASE_FLAG_SEED` | `config/flags` |
| C28 | Tören/kutlama motoru (PurchaseAscension, PackReveal, DojoReturn, IdentityReveal, SetCompletion, DoctrineInvestiture, trauma-shake) | `View/MainTabView.swift:511-908` overlay zinciri | — | `ascension`, `ceremony` (RN'de yalnız confetti) |
| C29 | SFX/Ambiyans/Haptik kimlik katmanı (41 ses + 15 doktrin stinger + 7 ambiyans) | `SFXManager.swift`, `AmbienceManager.swift`, `HapticManager.swift` | — | `sfx`, `ambience` (RN yalnız haptic-feedback) |
| C30 | In-app review istemi (kazanılmış-an bütçesi) | `Utils/ReviewPrompt.swift` | — | `InAppReview`, `StoreReview` |
| C31 | Kimlik hatları içerik üretimi (ContentPacks + tier jeneratörü + 88 item asset'i) | `ContentPacks/bushido-content-pack.md`, `gen-bushido-tiers.py`, `Assets/Images/items` | seed `seed-bushido|tempest|tetsu-line.ts` ("Kanon: iOS repo") | `bushido`, `tempest`, `tetsu` |
| C32 | Doktrin kuşanma sistemi (equip'ten baskın kimlik → ambiyans/tint/duruş) | `LFAViewModel.syncWornDoctrine`, `IdentitySet`, `FightStance.swift` | item metadata | `doctrine`, `worn` |
| C33 | v3 Exchange istemcisi (list/buy) — **varsayılanda ölü uca çağrı** | `ExchangeService.swift` | `/v3/exchange` yalnız `LFA_ONLY_LAUNCH=false` iken mount (**`app.ts:341`** — ilk sürümdeki `314-316` atfı bayattı, 2026-08-27'de yeniden doğrulandı) | `v3/exchange` |
| C34 | Pazarlama rızası (consent) yönetimi | `ConsentService.swift`, `MarketingConsentViewModel.swift` | `marketing-consent.route.ts`, prisma `MarketingConsent:3460` | `consent/marketing` |
| C35 | Reklam placement mimarisi (5 yerleşim + SSV custom_data sözleşmesi) | `Service/Ads/RewardedPlacement.swift` (server aynası olduğu başlıkta yazılı) | `caravan/ad-reward/*.service.ts` | RN tek generic rewarded hook (placement kavramı yok) |
| C36 | App Store operasyon katmanı (metadata, screenshot, review-notes) + Doctrine/karne tasarım-ölçüm arşivi | `AppStoreSubmission/*`, `Doctrine/*.md` (20 dosya), `karne/*`, `STRATEGIC_BRIEF.md` | server `scripts/asc-*.ts` (18 App Store Connect otomasyonu) | RN'de karşılık yok (yalnız `CLAUDE.md`) |
| C37 | **Push deeplink zinciri (uçtan uca)** — *çapraz denetimde eklendi* | `Utils/DeepLinkRouter.swift` (`cryptohighway://`, 7 rota: `/terminal,/pro,/lfa,/activity,/store,/signals,/market/deployments`) + `PushDeepLinkRouter`/`PushDeepLinkHost.swift` (tek routing otoritesi) + `AppDelegate.swift`/`SceneDelegate.swift` girişleri | Sunucu bildirim şablonları `deepLink` alanı **taşıyor**: `notification/template/template.schema.ts:11,23,34,46` (4 varyant düzeyinde); AASA servisi `well-known.route.ts:163-165` | `grep -rn "linking" src/navigations/*.tsx` → **0**; `NavigationContainer`'a `linking` prop'u YOK; manifest'te intent-filter yok → **`deepLink` taşıyan HER kampanya Android'de ölü** (bildirim açılır, kullanıcı ana ekrana düşer). D11 (push kaydı hiç çağrılmıyor) ile birleşince Android bildirim kanalı tümden sessiz |
| C38 | **i18n anahtar derinliği** — *A26'dan ayrıştırıldı* | **2656** anahtar, en↔tr birebir (`en.lproj`/`tr.lproj`) + her isteğe `Accept-Language` (`APIClient.swift:168`) → sunucu-tarafı item/mağaza/disclaimer metni doğru dilde | `resolveLocale` (`app.ts:132`) | RN **685** yaprak anahtar (≈1971 açık) + `Accept-Language` **hiç yok** (`grep` → 0) → sunucu içeriği Android'de daima İngilizce. Bkz. §5.4, D24 |
| C39 | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **YAŞ KAPISI (17+) — sunucu ZORUNLU tutuyor, yalnız iOS uyuyor** — *üçüncü turda eklendi; bu raporun en yüksek etkili tek bulgusu* | UI kapısı `View/Auth/AgeGateField.swift`; gövdeye doğum tarihi **konuyor**: `AuthViewModel.swift:450,480,496,508` (normal kayıt + misafir yollarının dördü de) | **Sunucu bunu zorunlu tutuyor:** `assertAdult()` — `src/features/user/user.mapper.ts:44`, sabit `MIN_SIGNUP_AGE = 17`; çağrı noktası `user.controller.ts:117`, hem `POST /users` hem misafir ucunda. `birthDate` yoksa → **400 `VALIDATION_ERROR`**, 17 altıysa → **403 `AGE_REQUIREMENT_NOT_MET`**. Misafir tarafında ayrıca `guestBirthLimiter` (`user.route.ts:122`) | **RN'de `grep -rn "birthDate" src` → 0 eşleşme** (tüm depo). Yani Android kayıt gövdesi zorunlu alanı taşımıyor → **kayıt akışı sunucu kapısında patlıyor.** Bu, `02-android-bug-ux-analizi.md`'deki **K7'nin ("kayıt akışı sonda garantili patlıyor") kök nedenidir** — canlı emülatör testi semptomu, kod karşılaştırması mekanizmayı verdi; **iki bağımsız yöntem aynı kırığın iki ucunu buldu**. ⚖️ Regülasyon: ürün sözleşmesi 17+'dır; `10-pazarlama-oyuncu-bulma-plani.md`'deki **IARC "Everyone" ↔ 17+ uyumsuzluğu** uyarısının kod dayanağı budur. Bkz. D26 |

## D) DAVRANIŞ FARKLARI (iki tarafta da var ama farklı çalışıyor)

| # | Konu | iOS davranışı | RN davranışı | Kanıt |
|---|---|---|---|---|
| D1 | Sol tab | LFA oyunu (oyunun kalbi; Activity çift-tıkla) | Activity dashboard'u (LFA gizli tab + pod) | `MainTabView.swift:360-398` ↔ `TerminalNavigator.tsx:155-217` |
| D2 | Pro tab | CANLI trading sandbox (BTC/ETH/SOL, coin-cycle çift-tık) | **Her zaman kilitli** — `ProLockedScreen` Matrix yağmuru; 4 Pro içeriği kodda ama bağlanmamış | `MainTabView.swift:433-449` ↔ `src/screens/ProScreen/index.tsx` |
| D3 | Terminal varsayılan içeriği | Tek-akış trade terminali (BUY/SELL toggle çift-tık) | Modül seçicili (`caravan` persist varsayılan; signal/crypto/item) | `NewTerminalView.swift` ↔ `TerminalScreen/index.tsx` + `terminalStore` |
| D4 | WS canlı veri aboneliği **(ÇAPRAZ DENETİMDE DÜZELTİLDİ — "akış hiç gelmez" YANLIŞTI)** | `pcs`+`activeMissions` açıkça gönderilir → Redis `ws:subs:pcs` kaydı + `watchPositions` daraltması + subscribe/unsubscribe yaşam döngüsü hepsi ÇALIŞIR | `pnl`+`positions` topic'leri sunucuda tanınmaz ve sessizce elenir (`wssOnline.ts:416-420`) — **ama akış yine de gelir**: sunucu bağlantı anında `ws.subscriptions = new Set(['pcs','activeMissions','presence'])` atar (`:294`) ve `positionsReady` (`:451`), `positionsDirty` (`:629`), `pnlUpdate` (`:694-708`), `equityUpdate` (`:732-735`) bu **bellek-içi** sete bakar, Redis'e değil. RN'in gerçek kaybı 3 dar kalem: (1) `ws:subs:pcs` Redis kaydı yazılmaz (`:426-427`, yalnız literal `'pcs'`de) → sunucu-tarafı PCS izleyici sayımı Android'i saymaz; (2) `watchPositions` boş kalır (`:437`) → `:699-701` guard'ı `size>0` istediği için **filtre uygulanmaz**, RN her pozisyonun tick'ini alır; (3) kendi subscribe/unsubscribe döngüsünü yönetemez. Ayrıca equity alan adları eski (`balanceUsd` ↔ server `balanceP1x`) → veri gelir, ekranda `undefined` olur | `RealTimeService.swift` ↔ `wssOnline.ts:294,416-420,451,629,694-708,732-735` ↔ `PnLFeedHandler.tsx`, `WebSocketProvider/types.ts:54-61` · 09 raporu D.1 ile hizalandı |
| D5 | Trade yön sözlüğü | `ATTACK/REINFORCE` (server enum'uyla aynı; legacy çeviri server'da) | `LONG/SHORT` literal | `MainTabView.swift:209-217` ↔ `market.types.ts:18` ↔ prisma `DeploymentSide:1955` |
| D6 | Kaldıraç kaynağı | Ekipman türevi: `keyboardLevel+1`, klavyesiz trade kapalı | Serbest slider, klavye kapısı yok | `LFAViewModel.swift:600` ↔ `CreateOrderScreen/index.tsx` |
| D7 | Refinement sözleşmesi | Güncel alanlar (`p1xCost/tier/requiresSacrifice` + scroll/feda/refine-master akışı) | Eski alanlar (`usdCost/isParagon/requiresMaterial`) — uçlar var ama yanıt şekli örtüşmüyor | `RefinementModels.swift` ↔ `refinement.types.ts` ↔ `refinement.service.ts:63-87` |
| D8 | Piyasa verisi | Kendi backend + `SimulatedChartWatermark` ("simülasyon" beyanı) + WS fiyat | Doğrudan Binance REST/WS + WebView chart | `MarketService.swift`, `SimulatedChartWatermark.swift` ↔ `binance.service.ts` |
| D9 | Reklam ödül teslimi | Placement-bazlı SSV; istemci miktar vaat etmez; abonelikte suppress | SSV customData=userId (placement yok) + kaldırılmış `POST /caravan/ad-reward` çağrısı da duruyor | `RewardedAdManager.swift` ↔ `useRewardedAd.ts` + `caravan.service.ts` |
| D10 | Satın alma restore | StoreKit transaction sync + `notifyBackend` | `getAvailablePurchases` + `POST /subscriptions/restore` | `IAPManager.swift:611` ↔ `useSubscriptionController.ts` |
| D11 | Push kaydı | Aktif: bağlamsal izin ön-kartı (GUARD THE STREAK) + disclaimer sırası korunur | Hook yazılmış ama hiç çağrılmıyor → cihaz kaydı fiilen yok | `MainTabView.swift:817-827` ↔ `usePushNotification.ts` (0 çağıran) |
| D12 | LFA badge seti | `/lfa/badge` + `/v3/badges` slot sistemi; 5 item'lık set modeli | Yalnız `/lfa/badge`; 3 item'lık set, yerel (sunucuda olmayan) item kodlarıyla | `LFABadge.swift`, `BadgeSlot.swift` ↔ `LfaEquipmentScreen`, `constants/items.ts` ↔ `badge.blueprint.ts:35` |
| D13 | Kilitli özellik sunumu | Menüde "SEALED" rozeti / GamesHub "IN FORGING" kartı (tıklanamaz) | Ayrı `LockScreen`'e navigasyon (başlık+mesaj+Play Store butonu) | `SideMenuView.swift:885`, `GamesHubView.swift` ↔ `LockScreen/index.tsx` |
| D14 | Çevrimdışı durum | Pasif izleme (`NetworkMonitor`) + bağlantı probe'u | Bloklayan bariyer + gerekirse uygulama restart'ı | `NetworkMonitor.swift`, `AppCoordinator.swift:328` ↔ `NetworkBarrier.tsx` |
| D15 | Profil tamamlama | Kayıt sihirbazının içinde (CreateName→Avatar) | Ayrı `Storyboard` adımı (username %10 → avatar %50 → story %100) | `View/Auth/CreateAccount/*` ↔ `StoryboardScreen/index.tsx` |
| D16 | Sinyal uygulama | Tek dokunuş `POST /intel/apply` + execute akışı | Varlık başına margin seçimli toplu ekran (eski `/signals` path'iyle) | `Signal.swift` ↔ `SignalApplyScreen` |
| D17 | Bakiye para birimi görünümü | P1X (usd alias'ı geri-uyum) | USD alan adları | `UserWallet.swift` ↔ `profile.types.ts:56-74` |
| D18 | Item geçmişi zenginliği | `origin/masteryCount/gildedAt` görünür (hediye kapısı, gilding) | Bu alanlar tipte yok → UI göremez | `Model/UserItem.swift` ↔ `inventory.types.ts:31-43` |
| D19 | Hata/log telemetrisi | Auth-öncesi anonim huni + yapılandırılmış analitik | Yalnız console.error yakalama + `/logs/error` | `FunnelTelemetry.swift` ↔ `App.tsx` |
| D20 | Grafik teknolojisi | LightweightCharts native SPM | lightweight-charts WebView (unpkg CDN) | SPM listesi (proje) ↔ `Chart/index.tsx:54` |
| D21 | **IAP ürün kimliği (SKU) eşleşmesi** — 🔴 *ikinci turda BÜYÜK ÖLÇÜDE GERİ ÇEKİLDİ; ayrıntı: 03 §7.1* | SKU'lar **derleme-zamanı gömülü**: `com.cryptohighway.sub.{basic,premium,pro,ultimate}`, `com.cryptohighway.pack.{founder,starter,hpremium}`. StoreKit kataloğu tek doğru kabul edilir | SKU **yok**, sunucudan `googleProductId` okunur (`useIAPController.ts:43`) — doğru mimari. **İlk sürümdeki "Android'de Highway Pass premium + Starter Pack satın alınamaz" hükmü DESTEKSİZDİ ve geri çekildi:** `pack.starter.google` placeholder değil geçerli formatta bir Play SKU'sudur ve "Play Console'da karşılığı yok" iddiasının depoda kanıtı yoktur | **GERİ ÇEKİLENLER:** (a) "`sub.pro`/`sub_pro` çift lehçesi katalogda yan yana" — **YANLIŞ**: alt çizgili biçimler hiçbir seed'de yok; tek geçtikleri yer `src/scripts/fix-storeproduct-alignment.ts:29-31`, orada `OLD` sabitleri olarak **silinmek üzere** duruyorlar (`:189-190` DELETE dalı). `storeproduct.seed.json:28-53` yalnız nokta lehçesini taşır. (b) "`test.*` + `yok.boyle.*` üretim kataloğunda" — **YANLIŞ**: `grep -rn "yok\.boyle\|test\.sub\|test\.pack\|test\.item\|test\.topup" src/seed prisma scripts` → **0**; bu kimlikler yalnız `tests/purchase/*.test.ts` ve `src/logs/`'ta. (c) "`starter_pack` ölü Google SKU'su" — **yanlış sınıflandırma**: `seed-offer-templates.ts:19`'da bir OfferTemplate **code**'u; `com.cryptohighway.starter_pack` ise `deactivate-dead-starter-sku.ts:40`'ta `DEAD_APPLE_ID` (**Apple**, Google değil). **AYAKTA KALANLAR:** (1) hpremium Android kimlikleri gerçekten placeholder (`packdefinition.seed.json:74,86,98` + `storeproduct.seed.json:76,84,92`) — **ama üç paket de `active:false`** → ürün bugün **iOS'ta da satılmıyor**; doğru çerçeve "yayın öncesi borç", "gelir kaybı" değil. (2) 🔴 **`StoreProduct` ↔ `PackDefinition` aynı ürün için farklı `googleProductId` tutuyor**: `pack.starter` (`storeproduct.seed.json:60`) ↔ `pack.starter.google` (`packdefinition.seed.json:23`) — ve `starter_499` **tek `active:true` pakettir** (`:45`) → canlı ürünü etkiliyor. (3) 🔴 Aynı kusur s1'de: `season1_premium_pass_android_placeholder` (`storeproduct.seed.json:76`) ↔ `hpremium_s1_android_placeholder` (`packdefinition.seed.json:74`). Şema tablolar-arası tutarlılığı **zorlamıyor** (`schema.prisma:432-433`, `:2820-2821` — her tablo kendi içinde `@unique`) |
| D25 | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **HESAP SİLME — iki platform FARKLI ŞEY siliyor** *(ikinci turda eklendi; tek gerçek kapsam boşluğu + REGÜLASYON RİSKİ)* | **Sunucu satırını SİLMİYOR:** `Settings.swift:222` → `AccountInfo.swift:407` → `UserViewModel.swift:474` `FirebaseAuthService.shared.deleteAccount()` (`FirebaseAuth.swift:124`) — yalnız **Firebase auth kaydı** silinir; sunucudaki `User` satırı, cüzdan, pozisyon ve satın alma geçmişi **KALIR** → **yetim veri (KVKK/GDPR açığı)**. iOS kodu Apple **5.1.1(v)**'i açıkça referans ediyor (`AccountInfo.swift:35`, `UserViewModel.swift:435`) → risk **biliniyor ama kapatılmamış** | **Sunucu satırını siler:** `profile.service.ts:107` → `DELETE /users/${id}` → `user.route.ts:335`; ama uç `requirePermission('user/DELETE', ['USER'])` arkasında — kullanıcıya özel "kendi hesabımı sil" akışı değil, genel kullanıcı-yönetimi izni | Sunucuda **kullanıcı-kendi-hesabını-silme akışı AYRICA YOK** — tek silme yolu izin kapılı `DELETE /users/:id` (`user.route.ts:335`). Yani iki istemci aynı düğmeye basıyor, **iki farklı veri sonucu** doğuyor: iOS'ta yetim satır, RN'de tam silme |
| D22 | **Gün sınırı / saat dilimi semantiği** — *çapraz denetimde eklendi* | Yerel hatırlatıcılar **`Calendar.current`** kullanır (`Service/DailyReturnReminderScheduler.swift:32`) → TR (UTC+3) kullanıcısında hatırlatıcı yerel gece yarısına kurulur, **sunucu günü ise 03:00'te döner** → "dün claim ettim ama seri kırıldı" penceresi. Streak/daily/quest/season'ın TAMAMINI etkiler | RN'de günlük sistem tüketen yüzey 0 → bugün etkisi yok, göç anında doğrudan hataya dönüşür (gün hesabı yapan katman yok) | Sunucu gün anahtarı **YALNIZ UTC**, istemciden tarih/tz ALMAZ: `daily-return.service.ts:7-12` ("Gün sınırı YALNIZ server UTC 00:00 … tz-shopping imkânsız"), `:65` `toUtcMidnight(now)`, DB unique `[userId, dayKeyUtc]`; `daily-challenge.controller.ts:13` "current UTC day". Sunucu tarafı doğru; **uyumsuzluk istemci hatırlatıcılarında** |
| D23 | **Hata kodu sözlüğü / hata UX'i** — *çapraz denetimde eklendi* | `code`'u `backendCode` olarak taşır **ve** `details.errors[].message` alan-düzeyi alternatifini ayrıştırır (`Service/Core/APIClient.swift:14-45,82-83`) → 401/403/404 ayrı ayrı ele alınabilir, alan hatası ilgili input'un altına basılabilir | `apiClient.ts:142-143` — yalnız `code` okunur, **tek özel dal `'UNKNOWN_ERROR'`**; `details.errors[]` HİÇ ayrıştırılmaz → 401, 403 ve 404 aynı jenerik mesaja düşer | Server `{status:'error', message, code}` + 401/403→`INVALID_CREDENTIAL`, 404→`ENTITY_NOT_FOUND` (`core/middlewares/error.ts:90-103`). **Sonuç: aynı 403 iki platformda farklı UX** — iOS "yetkin/aboneliğin yetmiyor" diyebilir, RN "bir hata oluştu" der. Dayanıklılık da farklı: iOS 5xx'te retry eder (`APIClient.swift:178-182,259-269`), RN etmez (`apiClient.ts:219-236`) |
| D24 | **`Accept-Language` + sunucu-tarafı yerelleştirme** — *çapraz denetimde eklendi; A26'yı düzeltir* | Her isteğe `Accept-Language` konur (`APIClient.swift:168`) → `req.locale` doğru çözülür | **Hiç göndermiyor** (`grep -rn "Accept-Language" src` → 0) → middleware `'en'`e düşer | `resolveLocale.ts:29-36` (mount `app.ts:132`); tüketiciler `item.controller`, `user.item.controller`, `store.item.controller`, `disclaimer.controller` → **Türk Android kullanıcısı item/mağaza/disclaimer metnini daima İngilizce görür** (kabuk Türkçe, içerik İngilizce) |
| D26 | **[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** 🔴 **YAŞ KAPISI — kayıt gövdesi sözleşmesi** *(üçüncü turda eklendi; ayrıntı C39)* | Doğum tarihini toplar (`AgeGateField.swift`) ve **gönderir** (`AuthViewModel.swift:450,480,496,508`) → sunucu `assertAdult()` kapısını geçer; 17 altı kullanıcı **403 `AGE_REQUIREMENT_NOT_MET`** ile doğru şekilde reddedilir | Yaş alanı **hiç yok**, `birthDate` deposunda **0 eşleşme** → gövde zorunlu alanı taşımıyor → **400 `VALIDATION_ERROR`**, kayıt akışı sonda kırılıyor. Üstelik D23 (hata kodu sözlüğü) nedeniyle kullanıcı jenerik "bir hata oluştu" görüyor → **teşhis edilemez kırık** | Sunucu: `assertAdult()` `user.mapper.ts:44`, `MIN_SIGNUP_AGE = 17`, çağrı `user.controller.ts:117` (normal + misafir), limiter `user.route.ts:122`. **`02` raporundaki K7'nin kök nedeni.** ⚖️ IARC 17+ uyumu (`10` numaralı plan) bu kod kapısına dayanır |
| D27 | 🟠 **Abonelik iptal / yönetim yolu — TERS YÖN (Android ileride)** *(üçüncü turda eklendi; ayrıntı B21)* | `showManageSubscriptions` **hiç yok**; yalnız düz metin (`DisclaimerViewModel.swift:291`). `AccountInfo.swift:504` "aktif abonelikler silmeyle iptal olmaz" **diyor ama iptal yolu vermiyor** → kullanıcı uyarılıp yalnız bırakılıyor | Play Store abonelik yönetimine **deep-link** atıyor (`hook/useSubscriptionController.ts:180`) → uygulama içinden iptal yoluna ulaşılıyor | D25 (hesap silme) ile birleşince iOS'ta çift açık: kullanıcı hesabını "sildiğini" sanıyor, sunucu satırı da aboneliği de duruyor. Apple inceleme yüzeyi |

**[BAYAT — 2026-09-04 damgası (F18): hesap silme iOS'ta 2025-12-08'den beri BACKEND-ÖNCE (`DELETE /users/{uid}`), sunucu `deleteUser` 08-22'den beri Firebase + Redis izini de siler; `DELETE /users/me` + `GET /users/me/export` 08-29'da doğdu; yaş kapısı iOS+sunucuda tamam, RN'de hâlâ yok (T9: Android sonra) — kanıt `fazlar/kanit/18-1-18-2-yas-kapisi-hesap-silme-2026-09-04.txt`]** **⚖️ D25 yanına regülasyon notu (üçüncü tur):** Hesap silme (**GDPR m.17**) denetlenirken **veri dışa aktarma / taşınabilirlik (GDPR m.20)** de sorulur — sunucuda taşınabilirlik ucu **hiç yok** (`export`/`data-portability`/`download-my-data` taramaları → **0 eşleşme**). Bu bir asimetri **değildir**: **üç platformda birden boşluktur**, bu yüzden A/B/C/D kategorilerine değil D25'in yanına not olarak düşüldü. Silme akışı kapatılırken aynı iş kaleminde planlanmalı.

## E) ÖZET İSTATİSTİK

| Metrik | iOS | RN | Server |
|---|---|---|---|
| Ekran/rota yüzeyi | 96 View dosyası (+328 bileşen dosyası); MainFlowRouter ~50 hedef; 3 tab + ~22 girişli side-menu | ~40 ekran klasörü (11'i ölü/boş/devre dışı) + 20+ Admin ekranı; 3 tab + 11 girişli sidebar | — |
| HTTP endpoint kullanımı | **123 benzersiz uç** (134 çağrı yeri · 149 `path:` literali · 163 metod+path çifti — bkz. §3 sayım tablosu); tamamı bugünkü route'larla uyumlu, 1 istisna: `/v3/exchange` default-kapalı (`app.ts:341`) | **56 benzersiz uç** (176 çağrı imzası, 64'ü admin) — *ilk sürümdeki "~160 benzersiz" HATALIYDI*; **10 kırık path ailesi = 31 kırık çağrı** (ORTAK TANIM — bkz. 03 §E.3; ilk sürümdeki "**8** path ailesi" `/users/:id/wallet` ile `/roles`'u atlıyordu). `for-item` **kırık DEĞİL** (`trade.pair.route.ts:148`) | **334 efektif yol** (default'ta 292 canlı; 42'si `LFA_ONLY_LAUNCH` arkasında) + **14 route hiç mount edilmemiş** (roles 9, permissions 5) |
| WS sözleşmesi | 4 topic, 7 giden, 19 gelen tip | 3 topic (2'si sunucuda tanınmaz **ama varsayılan set akışı yine de veriyor** — `wssOnline.ts:294`), 4 giden, 9 gelen tip | 10 gelen, 25 giden tip; 7 Redis fanout kanalı; bağlantıda varsayılan abonelik `['pcs','activeMissions','presence']` |
| Veri modeli | 44 model dosyası (6'sı bilinçli istemci-yerel) | ~40 tip dosyası; domain User tipi yok | 138 Prisma modeli + 61 enum |
| Feature flag farkındalığı | `GET /config/flags` tüketicisi + 3 istemci kapısı (`FeatureGate.swift`) | Flag tüketimi yok; kilitler statik `MODULE_REGISTRY` | 15 faz flag'i (`PHASE_FLAG_SEED`) + `LFA_ONLY_LAUNCH` mount kapısı |
| Kategori sayıları (çapraz denetim SONRASI) | Değer | Değişim | |
| **A) Aynı** | **32 kalem** | değişmedi (A26 daraltıldı: yalnız dil seti) | |
| **B) iOS'ta eksik** | **21 kalem** | 19 → 20 → **21** (+B20 sunucu-kaynaklı SKU çözümü, **+B21 abonelik iptal/yönetim yolu**) | 2'si ağır (Admin paneli, gerçek reklam SDK'sı); çoğu bilinçli mimari tercih — **B20 ve B21 para tarafında görünür**; B21 nadir bir **ters-yön** asimetridir |
| **C) iOS'ta fazla** | **39 kalem** | 36 → 38 → **39** (+C37 push deeplink zinciri, +C38 i18n anahtar derinliği, 🔴 **+C39 yaş kapısı 17+**) | 12 retention/ilerleme sistemi + platform/tören katmanları. **C39 "fazlalık" değil, sunucunun ZORUNLU tuttuğu bir sözleşmedir** — Android'de yokluğu kaydı kırıyor |
| **D) Davranış farkı** | **27 kalem** | 20 → 24 → 25 → **27** (+D21 IAP SKU, +D22 gün sınırı/TZ, +D23 hata kodu sözlüğü, +D24 `Accept-Language`, +D25 hesap silme, 🔴 **+D26 yaş kapısı, +D27 abonelik iptali**; **D4 ve D21 yeniden yazıldı**) | En kritikleri: 🔴 **D26 yaş kapısı (Android kaydını kırıyor + IARC/regülasyon)**, **D25 hesap silme (regülasyon — iOS'ta yetim veri)**, D2 Pro kilidi, D5-D7 sözlük sapmaları, D22 TZ semantiği. **D27 ters yönde** (Android ileride). **D21'in önceliği DÜŞTÜ**; D4'ün de düşmüştü (akış aslında geliyor) |
| **TOPLAM** | **119 kalem** | 107 → 114 → 115 → **119** | |

## Sonuç (iOS perspektifi)

1. **Server, iOS ile birlikte evrilmiş**: route yeniden adlandırmaları (`/pcs`+`/pnl` "iOS compatibility alias", `Deployment/ActiveMission/Mission` sözlüğü), seed'lerin iOS ContentPacks'i kanon sayması ve `FIGHTARENA_ENABLED` yorumundaki "iOS'u bağlı dikey dilim" ifadesi bunun açık kanıtları (`app.ts:334`, `seed-bushido-line.ts`, `feature-flag.service.ts:48-54`).
2. **iOS'un gerçek eksikleri az ve çoğu bilinçli**: Admin paneli (RN'e devredilmiş), gerçek reklam SDK'sı (stub + çifte karanlık), plan/blueprint gibi meta'ları sunucudan okumamak (StoreKit/lokal sabit tercihi). Kırık iOS çağrısı tek: `/v3/exchange` (default mount-dışı).
3. **RN, eski bir API sözlüğünde donmuş**: trade/sinyal/cüzdan çekirdeği bugünkü server'a karşı çalışmaz; iOS'taki 12 retention sisteminin hiçbiri RN'e taşınmamış. **Düzeltme:** "gerçek zamanlı akışlar da çalışmaz" ifadesi YANLIŞTI — WS akışı sunucunun varsayılan abonelik seti sayesinde RN'e geliyor (D4). iOS'tan RN'e bakıldığında fark "özellik eksikliği", RN'den server'a bakıldığında fark "sözleşme kopması"dır.
4. **Çapraz denetimin ortaya çıkardığı yeni tez:** iOS'un asıl kırılganlığı eksik özellik değil, **derleme-zamanı sabitlenmiş sözleşmeler**. B7 (blueprint'ler lokal sabit), B5 (plan meta'sı StoreKit'ten) ve yeni B20/D21 (SKU'lar gömülü) aynı desendir: sunucu kataloğu değişince iOS sessizce eskir ve düzeltme ancak yeni sürümle gelir. **İKİNCİ TUR DÜZELTMESİ:** bu desenin "en pahalı örneği IAP SKU lehçe çakışması (D21)" denmişti — **yanlış**: lehçe çakışması katalogda yok, D21'in çoğu geri çekildi. Desenin ayakta kalan örneği daha küçük: `StoreProduct` ↔ `PackDefinition` `googleProductId` uyuşmazlığı.
5. 🔴 **İkinci turun bulduğu asıl kapsam boşluğu hesap silmedir (D25)** — özellik farkı değil, **regülasyon riski**: iOS "hesabımı sil" düğmesi sunucu satırına dokunmuyor, yalnız Firebase auth kaydını siliyor (`UserViewModel.swift:474`). Kullanıcı verisi sunucuda **yetim** kalıyor (KVKK/GDPR). Kod Apple 5.1.1(v)'i referans ediyor → risk biliniyor, kapatılmamış. Bu, raporun tamamındaki en yüksek *hukuki* maruziyettir ve SKU ekseninin bıraktığı "1 numara" boşluğunu dolduran kalem budur.

---

## ÇAPRAZ DENETİM DÜZELTMELERİ (2026-08-27)

Bu rapor bağımsız bir çapraz eleştirmen tarafından 03 ve 09 raporlarına karşı sınandı. Düzeltilen **6 kalem**:

| # | Ne düzeltildi | Neden |
|---|---|---|
| 1 | **D4 + §3.3 — RN'de "WS akışı hiç gelmez"** | YANLIŞTI. `wssOnline.ts:294` bağlantıda `Set(['pcs','activeMissions','presence'])` atıyor; `pnlUpdate` (`:694-708`), `equityUpdate` (`:732-735`), `positionsDirty` (`:629`), `positionsReady` (`:451`) bu **bellek-içi** sete bakıyor (Redis'e değil) → RN akışı ALIYOR. Gerçek kayıp dar: `ws:subs:pcs` Redis kaydı (`:426-427`) + `watchPositions` daraltması (`:437`, boş kalınca `:699-701` guard'ı filtre uygulamıyor) + yaşam döngüsü. 09 raporu D.1 zaten doğruydu; bu rapor ona hizalandı |
| 2 | **C33 + §3.1 — `/v3/exchange` satır atfı** | `app.ts:314-316` bayattı → gerçek mount **`app.ts:341`**. Tüm `app.ts` atıfları `grep -n "^app.use('/"` ile yeniden doğrulandı (chat 276, gifts 278, barters 281, clashes 286, intel 305, pnl 319, daily-challenge 337) |
| 3 | **§3.1 — `for-item` satırı** | Sunucu kanıtı netleştirildi: `trade.pair.route.ts:148` — 03 raporunun "sunucuda yok" bulgusu SAHTEYDİ; RN çağrısı geçerli |
| 4 | **§3 + E — uç sayıları** | "iOS 163 benzersiz" ve "RN ~160 benzersiz" iddiaları tanım karışıklığıydı. Ortak tanım getirildi: iOS **123 benzersiz uç** (134 çağrı yeri / 149 `path:` literali / 163 metod+path çifti), RN **56 benzersiz uç** (176 çağrı imzası). Üç rapor artık aynı tanımı kullanıyor |
| 5 | **A26 + §5.4 — yerelleştirme "AYNI"** | YANLIŞ. Anahtar-düzeyi diff yapıldı: iOS **2656** ↔ RN **685** (≈1971 açık); ayrıca RN `Accept-Language` **hiç göndermiyor** → sunucu içeriği Android'de daima İngilizce. A26 yalnız "dil seti" iddiasına daraltıldı; C38 + D24 eklendi |
| 6 | **E — mount edilmemiş route'lar** | `role.route.ts` (9 uç) + `permission.route.ts` (5 uç) `app.ts`'te hiç mount edilmemiş (grep: 0) → "334 efektif yol" sayısının yanına **14 erişilemez route** notu eklendi |

**Eklenen 7 eksen:** D21 IAP SKU eşleşmesi (+B20) · C37 push deeplink zinciri · D22 gün sınırı/saat dilimi semantiği · §7 yetki + oran-sınırı matrisi (aşağıda) · D23 hata kodu sözlüğü · analytics olay taksonomisi (mevcut C26 genişletildi: iOS 27 snake_case olay; sunucu şeması `platform: z.enum(['ios','rn','server'])` — `'rn'` bekleniyor ama hiç veri gelmiyor; sunucuda olay allow-list'i yok → taksonomi tek-taraflı iOS kanonu) · C38 i18n anahtar kapsamı + D24 `Accept-Language` · 🔴 **D25 HESAP SİLME (ikinci tur — tek gerçek kapsam boşluğu, KVKK/GDPR + Apple 5.1.1(v))**.

**İKİNCİ TUR ÇAPRAZ DENETİM ÖZETİ (2026-08-27):** (1) **D21'in çoğu geri çekildi** — "Android'de satın alınamaz", "çift lehçe katalogda", "`test.*` üretimde" iddialarının hiçbirinin depo kanıtı yok (ayrıntı: 03 §7.1); hpremium'un üç paketi de `active:false` → ürün **iOS'ta da satılmıyor**. D21 artık "en riskli eksen" değil. (2) `app.ts` atıfları **ikinci kez** yeniden ölçüldü (+15 kayma; tam tablo 03 §3.3). (3) "Kırık path ailesi" için **ortak tanım**: 06'nın "8"i eksikti → **10 aile / 31 çağrı**. (4) **Yeni eksen: D25 hesap silme** — iOS sunucu satırını silmiyor, yetim veri bırakıyor.

### §7 — Yetki + oran-sınırı matrisi (güvenlik ekseni; üç raporda da SIFIRDI)

| Öğe | Server | iOS | RN |
|---|---|---|---|
| Adlandırılmış limiter | **10 örnek + 1 fabrika**: `registrationLimiter`, `loginLimiter`, `guestBirthLimiter`, `identityClaimLimiter`, `verificationCodeLimiter`, `authenticatedUserLimiter`, `ingestLimiter`, `networkShieldLimiter`, `uiLogDeviceLimiter`, `uiLogNetworkLimiter` (+`createRateLimiter`) | 429 için özel dal yok; 5xx/timeout'ta tek transient retry (`APIClient.swift:178-182,259-269`) | 429 dalı yok; retry yalnız abort/`network request failed` (`apiClient.ts:219-236`) → limitli kullanıcı jenerik hata görür ve anında yeniden dener |
| `requirePermission` | Route dosyalarında **98 kullanım** | Admin yüzeyi yok → hiç tetiklemez | Tek admin istemcisi; 403'ü D23 gereği ayırt edemez |
| Rol/izin yönetim yüzeyi | `role.route.ts` (9) + `permission.route.ts` (5) **mount EDİLMEMİŞ** (grep: 0) | — | `GET /roles` çağırıyor → 404 |
| Misafir yaş kapısı | `guestBirthLimiter` (`user.route.ts:122`) | `AgeGateField.swift` VAR | Yaş kapısı yok → limiter hiç devreye girmez |

**Hüküm:** Sunucu yetki ve oran-sınırını istemciden bağımsız uygular, ama **hiçbir istemci bu sözleşmenin farkında değil**; en somut açık, rol/izin yönetim yüzeyinin HTTP'den erişilemez olması.

---

### ÜÇÜNCÜ TUR ÇAPRAZ DENETİM (2026-08-27, mühür)

1. 🔴 **YENİ EKSEN — YAŞ KAPISI 17+ (C39, D26):** Sunucu `assertAdult()` ile 17 yaş sınırını **zorunlu** tutuyor (`user.mapper.ts:44`, `MIN_SIGNUP_AGE = 17`; çağrı `user.controller.ts:117` — hem `POST /users` hem misafir ucunda). iOS uyuyor (`AgeGateField.swift`, `AuthViewModel.swift:450,480,496,508`); **RN'de `birthDate` için 0 eşleşme** → Android kaydı 400 ile kırılıyor. **`02` raporundaki K7'nin kök nedeni** — canlı test ve kod diff iki bağımsız yöntemle aynı kırığın iki ucunu buldu. ⚖️ `10` numaralı plandaki **IARC "Everyone" ↔ 17+** uyumsuzluğunun kod dayanağı.
2. 🟠 **YENİ EKSEN — abonelik iptal/yönetim yolu (B21, D27):** `showManageSubscriptions` iOS'ta **yok**, RN Play'e deep-link atıyor (`useSubscriptionController.ts:180`). `AccountInfo.swift:504` eksikliği kabul eden metni taşıyor ama yol vermiyor. **Ters-yön asimetri.**
3. **YENİ NOT — veri dışa aktarma (GDPR m.20):** sunucuda uç yok (0 eşleşme); asimetri değil **üç platformda ortak boşluk**, D25'in yanına düşüldü.
4. **Atıf düzeltmesi:** `schema.prisma` StoreProduct `:430-431` → **`:432-433`**, PackDefinition `:2764-2765` → **`:2820-2821`** (B20 ve D21'de; iddia doğruydu, atıf kaymıştı — `app.ts` kaymasıyla aynı sınıf).
5. **Toplam 115 → 119 kalem** (B 20→21, C 38→39, D 25→27).

— Rapor sonu. Tüm yollar salt-okunur incelendi; tek yazılan dosya bu rapordur.

