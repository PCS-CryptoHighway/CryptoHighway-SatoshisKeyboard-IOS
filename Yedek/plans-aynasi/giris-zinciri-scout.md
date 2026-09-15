# GİRİŞ ZİNCİRİ — keşif çıktıları (wf_65b4f23a-b76, limit öncesi tamamlanan 2 ajan)

> ✅ **KAPANDI — 15/15 madde kodda (ölçüldü 2026-08-23).**
>
> Ana plan (§4.10.C.8 mutabakatı) bu dosya için *"YÜRÜTÜLMÜŞ: D-1…D-16'nın
> **16'sı da** kodda"* diyordu. Yeniden ölçüldü ve iki düzeltme çıktı:
>
> 1. **Madde sayısı 16 değil 15'tir** (D-1…D-15). "16" bir sayaç hatasıydı.
> 2. Kodda **15 benzersiz `D-n` etiketi** var ama küme birebir aynı değil:
>    kodda **D-16 VAR** (bu dosyada yok — başka bir kaynaktan gelmiş),
>    **D-2 YOK**. D-2'yi "uygulanmamış" sanmak yanlış olurdu: kanıtı yorum
>    etiketi değil **KOD** — `AuthViewModel.swift` `onEmailInUse` köprüsü,
>    dosyanın kendi yorumuyla *"Firebase 'email-already-in-use' artık ölü
>    uçlu değil"* (orada **T0-8c** diye numaralanmış, D-2 diye değil).
>
> ⇒ Bu dosyanın **15 maddesinin 15'i de inmiş**. Kalan iş YOK.
>
> 🪞 Ders: bir maddenin uygulandığını ETİKETİNDEN aramak yanıltır — iki ayrı
> numaralandırma (D-n ve T0-n) aynı işi anlatıyordu ([[feedback-yokluk-iddiasi]]).
> Bu dosya SİLİNMEZ: 15 maddenin gerekçeleri ve ekran ekran keşfi burada.


### 

GİRİŞ ZİNCİRİ HARİTASI — ham veri

## (1) DOSYA HARİTASI (yol + rol + satır)

**Pre-auth zincir (cold start):**
- `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Coordinators/AppCoordinator.swift` (309) — UIKit window orkestratörü. `start()` → SplashVideoView root; `SessionManager.$phase` sink: `.signedOut/.signingUp/.needsEmailVerify` → `startAuthFlow()` (RootView+AuthFlowRouter hosting, crossDissolve 0.35s), `.signedIn` → `startPrefetchingData()` (caravan+topups+authUser+storeItems+signal taskGroup) → `checkAndNavigate()` (isVideoFinished && isDataFetchFinished) → `startMainFlow()` (MainTabView + 26 environmentObject). Kritik fix satır 217-227: auth akışına geçince `isVideoFinished=true` zorlanır (video bitiş notification'ı ölür). Ağ kesilince MaintenanceView swap (126-171).
- `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/SplashVideoView/SplashVideoView.swift` — `v3.mp4` AVPlayer, resizeAspectFill, güvenli-unwrap (asset yoksa boş player, sessiz geçiş).
- `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/RootView.swift` (32) — `NavigationStack(path: $router.path)`; `hasSeenOnboarding` false → `Onboarding(onFinished:)` (bitişte `welcomeCarouselPending=true` yazar — satır 25), true → `AuthOptions()`.
- `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Onboarding/Onboarding.swift` (392) — pre-auth 5 sayfa vizyon karuseli (aşağıda envanter).
- `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Routing/AuthFlowRouter.swift` (108) — NavigationPath + 12 Screen enum + signup draft state (createName/Username/Email/birthDate/password/selectedAvatarUrl/isOAuthFlow). `onSignedIn`/`onSignupStarted` closure'ları (AppCoordinator startAuthFlow'da `onSignedIn = {}` boş — geçişi SessionManager phase yapar). `returnToSignIn()` animasyonsuz path reset.

**Auth ekranları:**
- `View/Auth/AuthOptions.swift` (116) — giriş vitrini: 3-görselli drag karusel (`authoptions1/2/3` asset), gradient welcome başlık, Register/Sign in butonları.
- `View/Auth/SignIn/SignIn.swift` (253) + `SignInViewModel.swift` (23) — email+şifre, Google/Apple OAuth, forgot password ("fish" ikonu), identity-sting login sesi (satır 64-67: worn doctrine sting ?? ActionSound.login).
- `View/Auth/CreateAccount/CreateAccount.swift` (168) — email-first kayıt; **D1 dokunuşu MEVCUT**: startBG atmosfer + "JOIN THE HIGHWAY" mono eyebrow (58-62) + **scaledToFill kafes fix'i MEVCUT** (33-49: geo-frame + clipped, "REGRESYON FIX build 220" yorumu) + OAuth onError alert taşıması (92-95) + "Sign-Up Failed" alert (147-158).
- `View/Auth/VerifyEmail.swift` (173) — 4-hane OTP, 60s resend sayacı, `DoctrineAtmosphere` zemin (21), başarıda `.success` SFX + successPop haptic (142-146), createEmail görüntüleme fix'i (58-63).
- `View/Auth/CreateAccount/CreateName.swift` (54) — tek TextField, ortalanmış 28pt bold, düz `colorTabBar` zemin.
- `View/Auth/CreateAccount/CreateUsername.swift` (134) — @ filtreli input, Available/Taken feedback (pop transition'lı yeşil / kırmızı bant), OAuth ise → AvatarSelection, değilse → CreatePassword.
- `View/Auth/CreateAccount/CreatePassword.swift` (141) — 2 password input + min-8 kuralı + "Suggestions" kutusu, düz zemin.
- `View/Auth/CreateAccount/AvatarSelection.swift` (179) — `DoctrineAtmosphere` zemin, Robotic/Human/Animal segmented + grid, Skip butonu, seçimde `.select` SFX.
- `View/Auth/CreateAccount/StartView.swift` (274) — **karusel DEĞİL; signup'ın SON onay ekranı**: avatar + "WELCOME TO CRYPTOHIGHWAY" mono eyebrow (53-58) + `welcome_user` kişisel başlık + Age Gate (17+ DatePicker, 72-99) + Start butonu (createAuthUser/signUp zinciri) + terms/privacy linkli footer + startBG çift-gradient perde (184-197) + hesap doğuşunda `.success` + heavy haptic (251-264).
- `View/Auth/ForgotPassword/` — ForgotPassword (76, DoctrineAtmosphere), ForgotPasswordVerify (189), ResetPassword (144), ResetPasswordSuccess (59).

**İlk-60-saniye (post-login):**
- `View/MainTabView.swift` (1007) — TabView 3 tab (LFA/.streak sol, Terminal/.main orta+default, Pro sağ). İlk-oturum landing hook satır 675-680: `welcomeCarouselPending && !firstSessionLanded` → selectedTab=.streak (LFAPlayView'a iner, exactly-once). onAppear (665-718): RemoteConfig+Experiment refresh, `app_open` track, ambience transition, notification permission, earlySupporter toast check, PulseLedger.activate. ~20 overlay host katmanı; sıra önemlileri: GlobalLoadingOverlayHost (412), WelcomeCarouselHost (526), DisclaimerModal (750-753), CoachmarkOverlayView (763-765, en üst katman, async onPreferenceChange — cihaz AG-döngü fix'i 755-762).
- `Components/Welcome/WelcomeCarouselHost.swift` (276) — post-auth 3 panel MONEY-IN karuseli (aşağıda envanter). Öncelik zinciri: disclaimer > carousel > coachmark; retry bütçesi 15×2s + disclaimer-dismiss event tetiği (56-62).
- `View/Disclaimer/DisclaimerModal.swift` — first-launch non-dismissible; deep navy gradient, mono brand mark, `.login` sting + light haptic.
- `Components/Tutorial/CoachmarkEngine.swift` (632) — 4 tip: `CoachmarkAnchorKey` (async preference), `.coachmarkAnchor(_)`, `TutorialCoordinator` (state machine + `coach_<screen>_done` UserDefaults), `CoachmarkOverlayView` (dim scrim 0.9 + destinationOut spotlight + pulse halka + edge-pinned kart + Skip/Next/Got it, TR sözlük `CoachmarkText.tr`). `startIfNeeded`: 0.45s gecikme + `welcomeCarouselBlocking` 180s bekleme döngüsü (393-411). 9 ekran tanımlı: lfaPlay(5 adım), terminal(5), pro(6), streak(3), forge(2), activity(3), profile(2), wallet(2), cryptoEquip(2).
- **İlk coachmark tetiği**: `View/Main/Game/LFAPlayView.swift:483-500` — onAppear +1.0s "ask. how?" coach prompt; disclaimer kapalı + omegatsu yok ise `startIfNeeded(.lfaPlay)`; disclaimer kapanış onChange yedeği. (Yeni kullanıcı .streak'e indiği için ilk tur = lfaPlay.)
- `NewComponents/Common/ReaderLoadingView.swift` (300) — navigation loading perdesi: siyah + MatrixRainView ("THE READER ON THE KEYBOARD" akan harfler) + Canvas Reader silüeti (nefes + head-bob + typing wave klavye) + "The Reader on The Keyboard" yazısı + worn doctrine title fısıltısı (61-67); accent = worn?.accent ?? brandCyan. `Components/Common/GlobalLoadingOverlayHost.swift` (23) — `router.isLoadingDestination` scoped observer, zIndex 1000.
- **Keyboard-early-reward yüzeyi**: `NewComponents/Terminal/LongShortSheet/LongShortSheet.swift` — `keyboardMissing` gate (79-80, badgeSlots dolu + keyboard yok) → `keyboardRequiredCard` (341-397): "Keyboard required to trade" + "THE ROAD OF THE KEYBOARD" tat merdiveni (1x→11x→1011x→11011x, tier renkli, brandGold yok) + "Equip Keyboard" CTA → CryptoEquipmentView; 403 KEYBOARD_REQUIRED alert'inde de "Equip Keyboard" butonu (315-330). `View/Main/Game/CryptoEquipmentView.swift:84` → `startIfNeeded(.cryptoEquip)` ("Equip Your Keyboard" + "Leverage" 2 adım). İkincil yüzey: `Components/CryptoMarket/LeverageLimitMarket.swift` keyboardStatusRow.

## (2) GÖRSEL DURUM ENVANTERİ

| Ekran | His seviyesi | Detay |
|---|---|---|
| SplashVideo | Atmosferli | v3.mp4 fullscreen; kontrol yok |
| Onboarding (pre-auth, 5 sf) | Atmosferli/güçlü | S1: logo + "SIMULATED FOCUS TRAINING" eyebrow + "Train your focus. Build your streak."; S2 LFA (scope glyph + 3 bullet); S3 Streak (flame + discipline); S4 Quantum Forge; S5 "The Oath" — 3 doktrin bandı (BUSHIDO/TEMPEST/TETSU) sıralı spring reveal + lock "EARN" kapsülü. GradientButton Next/Get Started, step SFX, bitişte `.login` + successPop |
| AuthOptions | Orta — yarı jenerik | 3 statik görsel drag-karuseli (metin YOK, sadece resim: `authoptions1/2/3`), gradient "Welcome to CryptoHighway" başlık, kapsül dot'lar; içerik anlatısı taşımıyor |
| SignIn | Jenerik form | Düz `colorTabBar` zemin, Arrow_Header, 2 input + OAuth daireleri + FooterButton; atmosfer öğesi YOK; hata = sistem Alert |
| CreateAccount | **D1 atmosferli** | startBG + çift gradient perde (kafeslenmiş scaledToFill), "JOIN THE HIGHWAY" cyan mono eyebrow (10pt black, tracking 2.5), OAuth hataları alert'e akar |
| VerifyEmail | Yarı atmosferli | DoctrineAtmosphere zemin, OTP + timer; başarı SFX'li; metinler düz dmSans |
| CreateName | Jenerik/boş | Düz zemin, tek ortalanmış TextField; en zayıf ekran |
| CreateUsername | Jenerik form | Düz zemin; Available yeşil pop / Taken kırmızı — tek mikro-canlılık |
| CreatePassword | Jenerik form | Düz zemin + "Suggestions" stroke kutusu |
| AvatarSelection | Yarı atmosferli | DoctrineAtmosphere + segmented + grid; loading = çıplak ProgressView |
| StartView (final) | Atmosferli | startBG perde + mono eyebrow + kişisel welcome + Age Gate; Start → signup zinciri; hata = Alert; loading state'i YOK (buton spinner'sız) |
| ForgotPassword zinciri | Yarı atmosferli | DoctrineAtmosphere var, kalanı düz form |
| MainTabView ilk açılış | Atmosferli | Yeni kullanıcı → LFAPlayView'a sessiz landing; Disclaimer (non-dismissible, Apple-onboarding hissi) → WelcomeCarousel → lfaPlay coachmark sıralaması deterministik |
| WelcomeCarousel (post-auth) | Atmosferli/güçlü | DoctrineAtmosphere + StarfieldBackdrop; 3 panel: "P1X is never sold." (cyan/lock.shield) → "Focus is the skill." (purple/scope) → "Skip the grind" (amber/crown + SEE PLANS); eyebrow formatı `◇  ...  ◇` mono; START PLAYING CTA |
| ReaderLoadingView | Atmosferli imza | Matrix rain kahraman + Reader silüet + worn-doctrine title; yalnız `isLoadingDestination` push'larında |

**Boş/loading/hata dilleri**: Auth zincirinde loading = düz `ProgressView` (SignIn 151-155, Avatar 108-110, StartView'da hiç yok); hata = sistem `Alert` (SignIn "Login Failed", CreateAccount "Sign-Up Failed", StartView "Error"); VerifyEmail hata = OTP kırmızı status animasyonu. Buton dili: `CustomButton` — aktif `.brandTunes500` bg + `.brandTunes950` metin, pasif `.brand.opacity(0.1)` + `.colorTextDark.opacity(0.4)`; AuthOptions'ta Sign in = clear bg ikincil. Onboarding/Carousel'de `GradientButton` (cyan→blue).

**Karusel içerik farkı**: pre-auth Onboarding = oyun öğretimi + Oath; AuthOptions = 3 anlatısız resim; post-auth WelcomeCarousel = güven/kalp/tempo (MONEY IN).

## (3) VİTRİN-1/2/3 DNA REFERANSI (yeniden kullanılabilir motifler)

- **TierFrameView `.display`** (`Components/Common/TierFrameView.swift`): `TierFrameStaging.display` = dövülmüş-metal bevel (üst beyaz 0.35 → alt siyah 0.45 hairline stroke, satır 106-120) + oturma gölgesi elipsi (76-83, siyah 0.55 blur); statik, animasyonsuz. `TierFrameMotif` bushido (ensō trim 0.06-0.96 + kırmızı mühür `A32C2C`), tempest (kırık bolt `35E0FF` + mor kıvılcım), tetsu (demir çubuk `6B7280` + kor `E0562B`). Boylar: small 40 → stage 148 (Vitrin-1 sahne).
- **RelicLore tonu** (`Components/Inventory/RelicLore.swift`): itemCode → tek cümle kazınmış lore, aforizma grameri ("It does not burn brighter. It burns longer." / "Every fortune here was typed, not wished."); bilinmeyen kodda **dürüst sessizlik** (nil → satır çizilmez); RelicTime = createdAt gerçeğinden "12 MAY 2026" damga + 48h taze-dövme ▲ (sahte kıtlık yasak).
- **Guard-toast grameri** (`NewTerminalViewModel.swift:178-193` + LFAStore:155): sessiz no-op yasak; hafif `HapticManager.fire(.warning)` + `.showInAppToast` (ikon `scalemass.fill`, renk `FFB86C` amber); dil = azar değil yol gösterme: "Set an amount first" / "The ledger records nothing at zero — name a quantity." Toast host MainTabView'de (swipe-up dismiss + FIFO barbell kuyruğu).
- **Mono eyebrow dili**: kanonik format `.system(size: normalize(10), weight: .black, design: .monospaced)` + `.tracking(2.5)` + `Color.brandCyan.opacity(0.85)`. Mevcut kullanımlar: StartView "WELCOME TO CRYPTOHIGHWAY", CreateAccount "JOIN THE HIGHWAY", Onboarding "SIMULATED FOCUS TRAINING"/"THE HEART OF THE GAME"/"DISCIPLINE PROTOCOL"/"THE LADDER"/"THREE PATHS · EARN ONE" (tracking 3), WelcomeCarousel `◇`-sarmalı varyant (11pt, tracking 3), LongShortSheet "THE ROAD OF THE KEYBOARD" (9pt, tracking 1.5, muted).
- **Doctrine-thread deseni**: `IdentitySet(rawValue: UserDefaults "identityAmbienceLine")` → accent/sting her chrome'a sızar — ReaderLoadingView (silüet+klavye+title), CoachmarkOverlay (halka+dot+CTA), SignIn login sesi, DoctrineAtmosphere zeminleri (VerifyEmail/Avatar/ForgotPassword'da parametreli, WelcomeCarousel'de nötr).
- **Seremonik imza anları**: hesap doğuşu `.success + .heavy` (StartView 251-264, "büyük olay = tam şölen" yorumlu); login `worn.sting ?? .login + .successPop`; OTP başarı `.success + .successPop`; username onayı `.select + .selectionChange`; onboarding bitişi `.login + .successPop`.
- **Age Gate**: StartView 72-99 — 17+ DatePicker compact dark, ihlalde kırmızı 11pt uyarı, Start butonu gri.

**Not edilen tutarsızlıklar (ham gözlem, fix değil)**: SignIn/CreateName/CreateUsername/CreatePassword'da startBG/DoctrineAtmosphere yok (zincir atmosferi kesintili); AuthOptions karuseli metinsiz statik resim (Onboarding/WelcomeCarousel DNA'sından kopuk); `welcome_user` EN string'i garip ("**Welcome to** CryptoHighway **%@**" — bold kapanışı username'i başlığa yapıştırıyor); StartView signup sırasında loading göstergesi yok (çift-tap riski); AuthOptions'taki gradient renkleri (`00F5A0`/`00D9F5`) token dışı hardcoded hex.

### 

# GİRİŞ ZİNCİRİ — İşlev Deliği Envanteri (ham)

Zincir sırası: `AppCoordinator.startAuthFlow()` → `RootView` (NavigationStack) → `Onboarding` (ilk açılış) / `AuthOptions` → `CreateAccount` veya `SignIn` → `VerifyEmail` → `CreateName` → `CreateUsername` → `CreatePassword` (email yolu) → `AvatarSelection` → `StartView` → `SessionManager.completeSignupFlow()` → phase `.signedIn` → main.

Kritik mimari gerçek: `AppCoordinator.startAuthFlow()` içinde `router.onSignedIn = {}` (AppCoordinator.swift:229) — **onSignedIn ÖLÜ CLOSURE**. Tüm "giriş başarılı" navigasyonu aslında SessionManager phase değişimiyle olur; `router.onSignedIn()` çağrıları no-op. Çalışıyor ama tesadüfen: SignIn şifre yolunda Firebase auth-state listener → `evaluate` → `checkBackendUser` (8sn yarış) → `.signedIn`. Bu ara pencerede (vm.isLoading=false olduktan sonra, phase dönene kadar ~0-8sn) SignIn butonu tekrar aktif — çift submit mümkün, loading yüzeyi yok.

---

## 1) RootView + Onboarding (ilk-60sn)
Dosya: `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/RootView.swift`, `View/Onboarding/Onboarding.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| Skip (sağ üst) | onboarding'i atla | ÇALIŞIR — `onFinished()` → hasSeenOnboarding=true |
| Next / Get Started | sayfa ilerlet / bitir | ÇALIŞIR; son sayfada login sting + `onFinished()` |
| TabView swipe + dots | sayfa gezme | ÇALIŞIR (dots sadece gösterge, tıklanamaz) |

Delik yok. Not: `welcomeCarouselPending` sadece Onboarding yolunda set edilir (tasarım gereği).

## 2) AuthOptions
Dosya: `View/Auth/AuthOptions.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| Carousel (3 görsel) | drag ile sayfa | ÇALIŞIR (manuel DragGesture; otomatik ilerleme yok) |
| Register | CreateAccount push | ÇALIŞIR |
| Sign in | SignIn push | ÇALIŞIR |

Not: `authVM` StateObject oluşturulmuş ama hiç kullanılmıyor (ölü ağırlık).

## 3) SignIn
Dosya: `View/Auth/SignIn/SignIn.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| Geri (Arrow_Header) | pop | ÇALIŞIR |
| Email input | email gir | ÇALIŞIR; **klavye tipi default** (`.keyboardType(.emailAddress)` yok), submitLabel/done yok, autocapitalization kapalı ✓ |
| Password input + göz | gizle/göster | ÇALIŞIR |
| Forgot Password? | ForgotPassword push | ÇALIŞIR (`confirmType="reset-password"`) |
| Google/Apple daire buton | OAuth | ÇALIŞIR; `.disabled(vm.isLoading)` ✓; hata → `vm.errorMessage` → "Login Failed" alert ✓ |
| Sign In | giriş | KISMEN — aşağıda |
| Footer "Sign Up" | CreateAccount | ÇALIŞIR ama **push** (pop değil) → SignIn↔CreateAccount footer'larıyla sonsuz stack birikir |
| Boş alan tap | klavye kapat | ÇALIŞIR (`onTapGesture → hideKeyboard`) |

Delikler:
- **D-1 (yüksek): Unverified kullanıcı yolunda kod GÖNDERİLMEDEN VerifyEmail'e itiliyor.** `trySignIn` else-dalı (SignIn.swift:70-75): `router.pushVerifyEmail()` çağrılır ama `sendVerificationCode` ÇAĞRILMAZ. Ekran "We've sent a 4-digit code" der, gerçekte mail yok; kullanıcı 60sn sayaç bitene kadar Resend'e basamaz.
- **D-2 (yüksek): Unverified→verify→CreateName→…→StartView yolu çıkmaz sokak.** Firebase hesabı zaten var olduğundan StartView'daki `authVM.signUp` her zaman "email already in use" ile patlar (email/password dalı signUp'a girer, mevcut-hesap dalı yok).
- **D-3 (orta):** Şifre girişi başarısında buton/loading: `vm.isLoading` Firebase dönünce false olur; asıl navigasyon `checkBackendUser` (8sn'e kadar) beklerken buton yeniden aktif → çift `trySignIn` mümkün; ekranda hiçbir loading göstergesi kalmaz ("takıldı" hissi).
- OAuth iptal: Google/Apple cancel → `errorMessage = "The user canceled..."` → **hata alert'i olarak gösterilir** (sessiz yutulmaz ama iptal-özel sessizleştirme yok; kozmetik).
- OAuth timeout/5xx/401 ayrımı VAR ve doğru (handleGoogleSignIn/handleAppleSignIn `classifyAuthError`).

## 4) CreateAccount
Dosya: `View/Auth/CreateAccount/CreateAccount.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| Geri | pop | ÇALIŞIR |
| Email input | email | ÇALIŞIR; placeholder "Email or phone" ama backend yalnız email — **yanıltıcı copy**; format validasyonu YOK (yalnız `isEmpty`) |
| Google/Apple | OAuth signup | ÇALIŞIR; hata → alert ✓; **AMA `.disabled(authVM.isLoading)` YOK** (SignIn'de var) → OAuth in-flight iken tekrar tap mümkün |
| Register (Create Your Account) | kod gönder + VerifyEmail push | KISMEN — aşağıda |
| Footer "Sign In" | SignIn push | ÇALIŞIR (yine push, stack birikimi) |
| Boş alan tap | klavye kapat | ÇALIŞIR |

Delikler:
- **D-4 (yüksek): Register butonunda loading/çift-tap kilidi YOK.** `sendVerificationCode` in-flight iken buton aktif; hızlı çift tap → 2 kod isteği + onSuccess 2 kez → **VerifyEmail üste üste 2 kez push**. `authVM.isLoading` set ediliyor ama UI hiç okumuyor.
- `sendVerificationCode` hatası (mail servisi düşük, rate-limit) → `errorMessage` → alert ✓ görünür. Ama "email zaten kayıtlı" bu aşamada tespit EDİLMEZ (Firebase signUp en sonda, StartView'da) — kullanıcı tüm zinciri yürüyüp son adımda öğrenir.
- İsim/şifre state'leri (`name`, `password`, `confirmPassword`) burada tanımlı ama kullanılmıyor (ölü state).

## 5) VerifyEmail
Dosya: `View/Auth/VerifyEmail.swift` + `Components/Common/OTPInput.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| Geri (dismiss) | pop | ÇALIŞIR (`dismiss()`; diğer ekranlar `router.pop()` — tutarsız ama işlevsel) |
| OTP 4 hane | otomatik confirm | ÇALIŞIR — 4. hanede `confirmVerificationCode(type:"pre-verify", email: router.createEmail)`; klavye otomatik kapanır ✓; numberPad + `.oneTimeCode` (autofill) ✓; hücre tap → focus ✓ |
| Resend | kodu yeniden gönder | KISMEN — aşağıda |
| Create your account (success sonrası) | CreateName push | ÇALIŞIR; çift-tap koruması yok ama sadece push tekrarı riski |

Delikler:
- **D-5 (yüksek): Yanlış kod / ağ hatasında METİN YOK.** Ekranda hiçbir alert/hata metni yüzeyi yok; `vm.$errorMessage` sadece `otpStatus = .error` yapar → kutular kırmızı olur, NEDEN kırmızı olduğu (yanlış kod mu, ağ mı, kod süresi mi doldu) asla yazmaz.
- **D-6 (orta): Resend hatası tamamen sessiz + sayaç yine 60'a kilitlenir.** `resendCode()` → `vm.sendVerificationCode` başarısız olsa bile `canResend=false, remainingSec=60` anında set edilir; mail gitmediyse kullanıcı 60sn daha boş bekler; hata görüntüsü yok (errorMessage → sadece kırmızı kutu, üstelik kod alanı boşken).
- **D-7 (orta): Confirm in-flight göstergesi yok.** `vm.isLoading` UI'da hiç kullanılmıyor; yavaş ağda 4 hane girildi → hiçbir şey olmuyor hissi. (Çift istek riski düşük: `code` değişmeden onChange tekrar tetiklenmez.)
- İlk sayaç, CreateAccount'taki gönderim başarısından bağımsız 60'tan başlar (D-1 yoluyla gelindiyse hiç kod yokken sayaç işler).
- `OTPInput` `onComplete` closure'ı boş `{ _ in }` — ölü closure (iş `onChange`'de; kozmetik).
- Success → `markEmailAsVerified` + sting ✓; timer success'te durur ✓.

## 6) CreateName
Dosya: `View/Auth/CreateAccount/CreateName.swift`

Delikler:
- **D-8 (orta): Geri butonu ÖLÜ.** `Arrow_Header(title:)` action verilmemiş → default `{ }`; ok görünür, tıklanır, hiçbir şey yapmaz.
- **D-9 (orta): Register butonu boş isimle de ÇALIŞIR.** Renk soluk ama `.disabled(name.isEmpty)` YOK → boş `createName` ile CreateUsername'e geçilir (StartView'da boş isimle user yaratılır).
- `isFocused` FocusState tanımlı, hiç bağlanmamış; klavye-dismiss tap'i YOK; TextField'da submitLabel yok.

## 7) CreateUsername
Dosya: `View/Auth/CreateAccount/CreateUsername.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| Geri | pop | ÇALIŞIR |
| Username input | filtre + reset | ÇALIŞIR — 20 char kes, whitespace/@ filtre, yazınca eski feedback reset ✓ |
| Continue | check → yönlendir | ÇALIŞIR — "Checking..." + disabled ✓, guard ✓; available → OAuth ise AvatarSelection, değilse CreatePassword ✓ |
| Available / taken feedback | yeşil/kırmızı bant | KISMEN |

Delikler:
- **D-10 (orta): Ağ hatası "Username already taken" olarak gösterilir.** `checkUsername` failure → `isCheckUsernameError = appError.localizedDescription`, ama UI bu string'i basmaz; `isCheckUsernameError != nil` olduğunda **hardcoded** "Username already taken" label'ı gösterir. Sunucu down = kullanıcıya "bu isim alınmış" yalanı.
- **D-11 (yüksek, sınır-durum): min-uzunluk uyumsuzluğu → sonsuz signup.** UI yalnız `!isEmpty` ister; `SessionManager.checkBackendUser` `username.count < 6` → `.incomplete` → phase `.signingUp`'ta KALIR. Backend <6 username'i kabul ederse kullanıcı StartView'dan sonra hiçbir hata görmeden asla oyuna giremez (AppCoordinator `.signingUp`'ta break). Tek sigorta backend'in checkUsername/create'te reddetmesi.
- Klavye-dismiss tap'i YOK; submitLabel yok.
- Taken durumunda Continue'nun `onSuccess` else-dalı boş yorum `// Username taken` — feedback `isCheckUsernameError` üzerinden geliyor (çalışır).

## 8) CreatePassword (yalnız email yolu)
Dosya: `View/Auth/CreateAccount/CreatePassword.swift`

- Geri ✓, göz toggle ✓, eşleşmezlik hatası yalnız confirm yazılınca ✓, min 8 char disabled ✓, klavye-dismiss tap ✓.
- Delik yok denecek düzeyde; not: `vm`, `showAlert`, sheet state'leri ölü; hata metni yalnız "Passwords do not match" (min-8 kuralı kullanıcıya hiçbir yerde SÖYLENMEZ — buton neden ölü anlaşılmaz).

## 9) AvatarSelection
Dosya: `View/Auth/CreateAccount/AvatarSelection.swift`

Delikler:
- **D-12 (yüksek): "Skip" butonu YANLIŞ KABLOLU.** `router.pop()` çağırır — yani Skip = Geri. Beklenen "avatarsız devam → StartView"; gerçekte kullanıcıyı bir önceki ekrana atar. Skip ile ilerlemek imkânsız.
- **D-13 (düşük):** "Choose Avatar" boş seçimle de basılır (`selectedAvatarUrl=""` → StartView'da KFImage fail → fallback görsel; akış kırılmaz ama boş avatar URL backend'e gider).
- Kategori segmented ✓ (Robotik default fix'li), grid loading ProgressView ✓.

## 10) StartView (zincirin finali)
Dosya: `View/Auth/CreateAccount/StartView.swift`

| Öğe | Beklenen | Durum |
|---|---|---|
| DatePicker (yaş kapısı) | 17+ kontrol | ÇALIŞIR; <17 → kırmızı metin + buton gri + guard ✓ |
| Terms / Privacy linkleri | sheet aç | ÇALIŞIR (`app://terms`, `app://privacy` → fullScreenCover) |
| Start | signUp + createAuthUser + tamamla | KISMEN — aşağıda |
| Hata alert'i | görünür | ✓ (email-already-in-use dahil `onError` → alert) |

Delikler:
- **D-14 (yüksek): Start butonunda loading/çift-tap kilidi YOK.** `authVM.isLoading` hiçbir yerde okunmuyor; buton in-flight'ta aktif. Çift tap (email yolu) → 2× Firebase `signUp` → ikincisi "email already in use" hatası → kullanıcıya İLKİ BAŞARILIYKEN hata alert'i. OAuth yolunda 2× `createAuthUser` (backend idempotency'e emanet). Ağır ağda "hiçbir şey olmuyor" hissi + tekrar basma davranışını bizzat davet ediyor.
- **D-15 (orta): Başarı sonrası sessiz bekleme.** `completeSignupFlow` → `checkBackendUser` (8sn'e kadar) + bildirim izni dialogu + 1sn asyncAfter zinciri; bu sürede ekranda hiçbir progress yok, buton hâlâ aktif. `checkBackendUser` `.unreachable/.incomplete` dönerse phase `.signingUp`'ta kalır → **kullanıcı user yaratılmış halde StartView'da hatasız takılır** (tek kurtuluş yeniden Start basması — o da signUp yolunda email-already-in-use'a çarpar).
- `requestNotificationPermissionThenRegisterDevice` içinde permission error yorumla yutuluyor (akış devam ettiği için zararsız); `router.onSignedIn()` no-op (bkz. mimari not).
- `notificationsDevicesVM.registerCurrentDevice()` yalnız izin verilirse çağrılır; izin yoksa cihaz kaydı atlanır (bilinçli).

## 11) Ortak bileşen notları
- `CustomButton`: içsel disabled/debounce yok; kilit tamamen çağırana bırakılmış (yukarıdaki deliklerin kökü). Haptic her tap'te (disabled görünümlü ama gerçek `.disabled` olmayan butonlarda bile).
- `CustomTextInput`: `.id("singleStableTextField")` sabit — aynı ekranda 2. instance olursa çakışır (şu an ekran başına 1); `textContentType(.emailAddress)` var, `keyboardType(.emailAddress)` YOK; submitLabel/done YOK (numberPad'li OTP hariç return tuşu default, hiçbir alanda onSubmit zinciri yok).
- `hideKeyboard` tap'i: SignIn ✓, CreateAccount ✓, CreatePassword ✓; CreateName ✗, CreateUsername ✗, VerifyEmail ✗ (OTP kendi kendini kapatıyor, sorun düşük).
- `AnimatedStoryPages.swift`: hiçbir yerden referans yok — ölü dosya.
- Her ekran kendi `@StateObject AuthViewModel()`'ını yaratır (8+ ayrı instance); `isLoading/errorMessage` ekranlar arası taşınmaz — loading kilidi deliklerinin yapısal nedeni.

---

## AuthViewModel imzaları
`/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/ViewModel/AuthViewModel.swift`

```swift
@Published: email, password, rememberMe, isLoading, errorMessage, verificationSucceeded,
  resetToken, isResetPasswordLoading, isResetPasswordError, getAuthUserError,
  isGetAuthUserLoading, user: AppUser?, updateAuthUserLoading, updateAuthUserError,
  isCheckUsernameLoading, isCheckUsernameError, isUsernameAvailable: Bool?

init(auth: FirebaseAuthService = .shared)
func checkUsername(username: String, onSuccess: (() -> Void)? = nil)
func signIn(onSuccess: @escaping () -> Void)                       // input: self.email/self.password
func signUp(email: String, password: String, onSuccess: @escaping () -> Void, onError: ((String) -> Void)? = nil)
func sendVerificationCode(email: String, onSuccess: (() -> Void)? = nil)
func confirmVerificationCode(code: String, type: String, email: String? = nil)   // sonuç: verificationSucceeded / errorMessage
func resetPassword(password: String, email: String? = nil, resetToken: String, onSuccess: (() -> Void)? = nil)
func getIDToken(completion: @escaping (Result<String, Error>) -> Void)
func createAuthUser(platform: String, avatarUrl: String, username: String, name: String, birthDate: Date,
                    onSuccess: @escaping () -> Void, onError: ((String) -> Void)? = nil)
enum AuthErrorKind { notFound, timeout, server, unauthorized, other }
static func classifyAuthError(_ error: Error) -> AuthErrorKind
func getAuthUser(forceRefresh: Bool = false, onSuccess: (() -> Void)? = nil,
                 onError: ((String) -> Void)? = nil, onErrorKind: ((AuthErrorKind, String) -> Void)? = nil)
@MainActor func signInWithGoogle() async -> Bool
func handleGoogleSignIn(onSuccess: @escaping () -> Void, onNewUser: @escaping (String, String) -> Void, onError: @escaping (String) -> Void)
@MainActor func signInWithApple() async -> Bool
func handleAppleSignIn(onSuccess:onNewUser:onError:)               // Google ile aynı imza
@MainActor func getAppleCredential() async throws -> OAuthCredential
@MainActor func getGoogleCredential() async throws -> AuthCredential
func sha256(_ input: String) -> String
func randomNonceString(length: Int = 32) -> String
func updateAuthUser(avatarUrl: String, onSuccess: (() -> Void)? = nil)
func updatePassword(current: String, new: String, completion: @escaping (Result<Void, Error>) -> Void)
```

## AuthService imzaları
`/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Service/BackendService/AuthService.swift` (singleton `AuthService.shared`, Combine `AnyPublisher<_, APIError>`)

```swift
func sendVerificationCode(email: String) -> AnyPublisher<SendVerificationCodeResponse, APIError>          // POST /auth/verifications
func confirmVerificationCode(code: String, type: String, email: String) -> AnyPublisher<ConfirmVerificationCodeResponse, APIError>  // POST /auth/verifications/confirm
func createAuthUser(platform:avatarUrl:username:name:birthDate:bearerToken:) -> AnyPublisher<CreateAuthUserResponse, APIError>      // POST /users (Bearer)
func getAuthUser(userId: String, bearerToken: String) -> AnyPublisher<GetAuthUserResponse, APIError>       // GET /users/{id} (Bearer)
func resetPassword(password: String, email: String, resetToken: String) -> AnyPublisher<EmptyResponseBody, APIError>  // POST /auth/reset-password
func updateAuthUser(avatarUrl: String, userId: String, bearerToken: String) -> AnyPublisher<GetAuthUserResponse, APIError>  // PUT /users/{id} (Bearer)
func checkUsername(username: String) -> AnyPublisher<CheckUsernameResponse, APIError>                      // POST /auth/check-username  (data.exists)
```

## Delik özeti (önem sırası)
1. **D-1** SignIn→VerifyEmail yolunda kod gönderilmiyor (60sn kör bekleme) — SignIn.swift:70-75
2. **D-2** Unverified-mevcut-kullanıcı zinciri StartView'da signUp'a çarpıp her zaman patlar — StartView.swift:121
3. **D-14** StartView Start: loading kilidi yok, çift tap = sahte hata alert'i — StartView.swift:101
4. **D-4** CreateAccount Register: çift tap = çift kod + çift push — CreateAccount.swift:121
5. **D-12** AvatarSelection Skip = Geri (yanlış kablolu) — AvatarSelection.swift:33-39
6. **D-5** VerifyEmail: yanlış kod/ağ hatası için metin yok, sadece kırmızı kutu — VerifyEmail.swift:148-152
7. **D-11** username<6 → SessionManager `.incomplete` → sessiz sonsuz signup riski — SessionManager.swift:310 vs CreateUsername.swift:15
8. **D-15** completeSignupFlow `.incomplete/.unreachable` → StartView'da hatasız takılma — SessionManager.swift:103-124
9. **D-10** checkUsername ağ hatası "Username already taken" diye gösterilir — CreateUsername.swift:73-75
10. **D-6** Resend hatası sessiz + sayaç boşuna 60'a kilitlenir — VerifyEmail.swift:159-172
11. **D-8** CreateName geri oku ölü — CreateName.swift:22
12. **D-9** CreateName boş isimle ilerler (görsel-disabled, gerçek disabled yok) — CreateName.swift:41
13. **D-3** SignIn: auth sonrası 0-8sn navigasyon boşluğunda buton aktif/loading yok — SignIn.swift:149-171 + SessionManager.checkBackendUser
14. **D-7** VerifyEmail confirm in-flight göstergesi yok — VerifyEmail.swift:73-82
15. Mimari: `router.onSignedIn = {}` ölü closure (tüm çağrılar no-op) — AppCoordinator.swift:229; SignIn↔CreateAccount footer'ları push-push stack birikimi; `AnimatedStoryPages.swift` ölü dosya; email alanlarında keyboardType/submitLabel eksik; CreateName/CreateUsername'de klavye-dismiss yok.