# VİTRİN — GİRİŞ ZİNCİRİ (THE THRESHOLD)

_Üç lensin (EŞİK · İLK DOPAMİN <60SN · MİKRO-ZANAAT) tek uygulanabilir spec'e
sentezi. Kaynak: `Doctrine/TRUE_MIND_EDUCATION.md`, `~/.claude/plans/giris-zinciri-scout.md`.
Her anchor bu belgeyi yazarken repo'daki GERÇEK dosyada Read ile birebir
doğrulandı (tarih: 2026-08-03). Baş mimar sentezi — tek geçerli plan budur._

---

## 0. Karar özeti

**İddia:** Giriş zinciri bugün 9 ekranda 3 farklı zemin dili, 2 farklı hata dili
ve **13 açık işlev deliği** taşıyor. Bu bir "cila" işi değil — zincirin yarısı
kullanıcıya **yalan söylüyor** (gönderilmemiş kod için "kodu yolladık", ağ
hatası için "bu isim alınmış", ilerlemeyen "Skip", başarılı kayıttan sonra hata
alert'i). Doktrinin dürüstlük yasası (§11 "metin öğretmez, yaşananı
isimlendirir") önce burada çiğneniyor.

**Beş karar:**

1. **Tek gökyüzü.** Zincirin 9 ekranı tek `ThresholdBackdrop` altına girer.
   `scaledToFill` kafesi (build 219→220 regresyonunun tek sebebi) **tek dosyada,
   bir kez** yazılır; zincirdeki başka hiçbir ekran bir daha `scaledToFill`
   yazmaz. CreateAccount'taki mevcut kafes elle sürülmez.
2. **Tek ses.** Kapı adları bir `ThresholdGate` enum'unda toplanır; mevcut iki
   çapa (`JOIN THE HIGHWAY`, `WELCOME TO CRYPTOHIGHWAY`) birebir korunur, aradaki
   boşluklar doldurulur. Sırayla okunduğunda bir tören metni çıkar.
3. **Tek hata dili.** VERIFY bulgusu kesin: `.showInAppToast` observer'ı **yalnız**
   `MainTabView.swift:602`'de; auth ağacı (`AppCoordinator.startAuthFlow()` →
   `RootView` → `NavigationStack`) toast host'suz. Auth'tan toast post etmek
   **garantili sessiz no-op**. Bu yüzden guard-toast *grameri* korunur,
   *taşıyıcısı* değişir: host gerektirmeyen satır-içi `AuthGuardLine`.
   MainTabView kökü ve `AchievementCTA` enum'u **temassız**.
4. **13 işlev deliği kapanır** (D-1, D-3…D-15 + kafessiz `scaledToFill`). Erteleme
   yok: yalan söyleyen her yüzey bu turda susturulur.
5. **İlk tat isimlendirilir.** Early-supporter hediyesi gri bir bildirimden
   kanonik `RealizePop`'a taşınır; sessizce takılan KEYBOARD ikinci bir pop ile
   duyurulur; klavyesiz Execute'un sessiz ölü tapı guard-toast alır. Doktrin:
   *pratik feedback'i hak ettirir* — ilk kazanç sessiz kalamaz.

**Faz bölümü (her ikisi de tek oturumda land edilebilir):**
`FAZ 1` = T1–T14 (auth zinciri, 2 yeni dosya + 10 ekran + 2 ortak bileşen).
`FAZ 1B` = T15–T17 (ilk-60-saniye, post-auth: 3 dosya).
`FAZ 2` = T18–T20 (akış mantığı gerektirenler; ayrı oturum).

---

## 1. Bugünkü giriş zinciri ve zayıf halkalar

```
SplashVideo(v3.mp4) → RootView
   ├─ hasSeenOnboarding=false → Onboarding (5 sf, GÜÇLÜ)
   └─ AuthOptions (3 anlatısız resim)
        ├─ SignIn ────────────┐ (düz zemin, atmosfer YOK)
        └─ CreateAccount ─────┤ (D1 atmosferli — zincirin TEK sağlam halkası)
             → VerifyEmail    │ (DoctrineAtmosphere; nötr kullanıcıda düz)
             → CreateName     │ (en boş ekran: tek çıplak TextField)
             → CreateUsername │ (düz zemin)
             → CreatePassword │ (düz zemin; min-8 kuralı SÖYLENMİYOR)
             → AvatarSelection│ (DoctrineAtmosphere)
             → StartView ─────┘ (startBG, KAFESSİZ)
                  → SessionManager.completeSignupFlow() → phase .signedIn
                  → MainTabView → (yeni kullanıcı .streak'e iner)
                     Disclaimer → WelcomeCarousel → lfaPlay coachmark
```

### Kanon notu — zincirin göğü neden `startBG` üstünden kurulur

`identityAmbienceLine` pre-auth'ta **boştur** (yeni kullanıcıda doktrin
kuşanılmamıştır). `DoctrineAtmosphere` bu durumda birebir `colorTabBar`'a düşer
(`DoctrineAtmosphere.swift:36-42`, `activeWorn == nil`). Yani VerifyEmail ve
AvatarSelection'ın "atmosferli" görünmesi bir yanılsama — yeni kullanıcıda o iki
ekran da **düz zemin**. Zincirin göğü bu yüzden CreateAccount'un dili (`startBG`
+ çift gradient perde) üstünden kurulur; kuşanılmış doktrini olan geri dönen
kullanıcıda ise dünya kendi rengine döner.

### Zayıf halkalar (kanıtlı)

| # | Halka | Kanıt |
|---|---|---|
| D-1 | SignIn unverified dalında kod **gönderilmiyor** | `SignIn.swift:70-75` — `pushVerifyEmail()` var, `sendVerificationCode` yok. Ekran "We've sent a 4-digit code" der; mail yoktur. |
| D-3 | Auth sonrası 0-8sn kör pencere | `vm.isLoading` Firebase dönünce false; navigasyonu `checkBackendUser` yapar. Buton yeniden aktif → çift `trySignIn`. |
| D-4 | CreateAccount çift-tap = 2 kod + 2 push | `CreateAccount.swift:121-130` — `.disabled(email.isEmpty)` var, `authVM.isLoading` **hiç okunmuyor**. |
| D-5 | VerifyEmail: kırmızı kutu **neden** kırmızı söylemiyor | `VerifyEmail.swift:148-152` — `onReceive` yalnız `otpStatus = .error` yazar. |
| D-6 | Resend hatası sessiz + 60sn boşuna kilit | `VerifyEmail.swift:159-172` — `sendVerificationCode` **onSuccess'siz** çağrılır, sayaç koşulsuz 60'a kilitlenir. |
| D-7 | Confirm in-flight göstergesi yok | `vm.isLoading` VerifyEmail'de hiç okunmuyor. |
| D-8 | CreateName geri oku ÖLÜ | `CreateName.swift:22` — `Arrow_Header(title:)` action'sız; default `{ }` (`Arrow+Header.swift:13`). |
| D-9 | Boş isimle hesap doğuyor | `CreateName.swift:41` — renk soluk, `.disabled` **yok**. |
| D-10 | Ağ hatası "Username already taken" yalanı | `AuthViewModel.swift:73-76` failure'da `isUsernameAvailable` **nil** kalır, `isCheckUsernameError` dolar; `CreateUsername.swift:73-75` hardcoded "taken" basar. |
| D-11 | username<6 → sessiz sonsuz signup | UI yalnız `isEmpty` ister; `SessionManager` `<6`'da `.incomplete` → phase `.signingUp`'ta kalır. |
| D-12 | "Skip" aslında "Geri" | `AvatarSelection.swift:33-35` — `router.pop()`. Avatarsız ilerlemek **imkânsız**. |
| D-13 | Boş avatar URL backend'e gidiyor | `AvatarSelection.swift:127-137` — `.disabled(authVM.isLoading)` var, `selectedAvatarUrl.isEmpty` yok. |
| D-14 | StartView çift-tap = **başarılı kayıttan sonra hata alert'i** | `StartView.swift:101` — kilit yok; 2× `signUp` → ikincisi "email already in use". |
| D-15 | Başarı sonrası sessiz takılma | `completeSignupFlow` → `checkBackendUser` (8sn) + izin dialogu + 1sn asyncAfter; ekranda **hiçbir** progress yok. |
| D-16 | StartView `scaledToFill` **kafessiz** | `StartView.swift:185-188` — `.background(alignment:.top)` içinde olduğu için bugün patlamıyor; kural gereği kafeslenir. |

---

## 2. Dokunuşlar

> Anchor'ların tamamı belirtilen dosyada **birebir + benzersiz** geçtiği
> doğrulanarak yazıldı. `[FAZ n]` etiketi land sırasını verir.

---

### T1 — `ThresholdBackdrop` + `ThresholdGate` (YENİ DOSYA) `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/ThresholdBackdrop.swift`
(yeni; proje `PBXFileSystemSynchronizedRootGroup` → target'a otomatik girer)

**Change:** Zincirin göğü ve sesi tek dosyada toplanır. `scaledToFill` kafesi
**burada bir kez** yazılır; zincirdeki hiçbir ekran bir daha `scaledToFill`
yazmaz (D-16'nın kalıcı çözümü). Kuşanılmış doktrin varsa dünya kendi rengine
döner, yoksa CreateAccount'un birebir dili.

```swift
import SwiftUI

/// Giriş zincirinin TEK gökyüzü. Kuşanılmış doktrin varsa dünya kendi rengine
/// döner (DoctrineAtmosphere); yoksa CreateAccount'un birebir startBG dili.
///
/// DEMİR KURAL — scaledToFill DAİMA geo-frame + clipped ile kafeslenir.
/// (build 219→220 regresyonu: kafessiz scaledToFill ideal genişliğiyle ZStack'i
/// itiyor, TÜM içerik sağa taşıyordu.) Kafes bu dosyada BİR KEZ yazılır.
struct ThresholdBackdrop: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorTabBar

                if worn != nil {
                    DoctrineAtmosphere(intensity: 0.85)
                } else {
                    Image("startBG")
                        .resizable()
                        .scaledToFill()
                        // KAFES — DEMİR KURAL, tek geçit.
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .overlay(alignment: .top) {
                            LinearGradient(
                                colors: [Color(hex: "#031822"), .clear],
                                startPoint: .bottom, endPoint: .top
                            )
                        }
                        .overlay(alignment: .bottom) {
                            LinearGradient(
                                colors: [Color(hex: "#031822").opacity(0.6), .clear],
                                startPoint: .top, endPoint: .bottom
                            )
                        }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)   // içerik/scroll/klavye-dismiss'e temassız
    }
}

/// Zincirin kapı adları — tek kaynak. Sırayla okunduğunda tören metni çıkar.
/// `join` ve `welcome` MEVCUT ÇAPALAR: metinleri aynen korunur.
enum ThresholdGate: String {
    case arrive  = "THE THRESHOLD"              // AuthOptions
    case ret     = "THE HIGHWAY REMEMBERS YOU"  // SignIn
    case join    = "JOIN THE HIGHWAY"           // CreateAccount (mevcut çapa)
    case proof   = "THE FIRST PROOF"            // VerifyEmail
    case name    = "THE NAME YOU CARRY"         // CreateName
    case handle  = "THE NAME THEY WILL SAY"     // CreateUsername
    case key     = "THE KEY IS YOURS ALONE"     // CreatePassword
    case face    = "THE FACE YOU WEAR"          // AvatarSelection
    case welcome = "WELCOME TO CRYPTOHIGHWAY"   // StartView (mevcut çapa)
}

/// Kanonik RDL mono eyebrow — StartView/CreateAccount/Onboarding ile birebir
/// aynı format (10pt black monospaced, tracking 2.5, brandCyan 0.85).
struct ThresholdEyebrow: View {
    let gate: ThresholdGate
    init(_ gate: ThresholdGate) { self.gate = gate }

    var body: some View {
        Text(gate.rawValue)
            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
            .foregroundStyle(Color.brandCyan.opacity(0.85))
            .tracking(2.5)
    }
}
```

**Neden bağ kurdurur:** Zincirin 9 ekranı tek gökyüzünün altına girince
"form dolduruyorum" hissi "bir yerin içindeyim"e döner. Statik: `repeatForever`
yok, particle yok, 120Hz bütçesine sıfır maliyet (`DoctrineAtmosphere` zaten
statik — `DoctrineAtmosphere.swift:11-14`).

---

### T2 — `AuthGuardLine`: host'suz guard grameri (YENİ DOSYA) `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Components/Common/AuthGuardLine.swift`

**Change:** Auth ağacında toast host YOK (VERIFY, §0.3). Guard-toast grameri
(`NewTerminalViewModel.swift:178-193`) satır-içi bir view'e taşınır: amber
`FFB86C` = yol gösterme, `colorError` = arıza. View **saf** tutulur; haptic
çağıran tarafta ateşlenir (render döngüsünde haptic yasak).

```swift
import SwiftUI

/// Auth ağacının guard dili. Toast host'u YOKTUR (MainTabView'de kalır) —
/// bu yüzden gramer aynı, taşıyıcı satır-içi. Kutlama dili DEĞİL (o RealizePop);
/// bu yalnız "sessiz no-op yasak" dilidir.
struct AuthGuardLine: View {
    enum Kind {
        case guidance   // yol gösterme — azar değil (amber)
        case fault      // arıza / reddedilen giriş (error)

        var color: Color {
            switch self {
            case .guidance: return Color(hex: "FFB86C")
            case .fault:    return Color.colorError
            }
        }
        var icon: String {
            switch self {
            case .guidance: return "scalemass.fill"
            case .fault:    return "exclamationmark.triangle.fill"
            }
        }
    }

    let kind: Kind
    let text: String

    init(_ kind: Kind, _ text: String) { self.kind = kind; self.text = text }

    var body: some View {
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            Image(systemName: kind.icon)
                .font(.system(size: normalize(11)))
            Text(text)
                .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                .tracking(0.4)
                .fixedSize(horizontal: false, vertical: true)   // 2 satıra sarılan hata kırpılmaz
        }
        .foregroundStyle(kind.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
```

Çağrı yerinde: `.animation(.easeOut(duration: 0.18), value: <mesaj state>)` +
`HapticManager.fire(.warning)` (`HapticManager.swift:43`, `.warning` case
doğrulandı). `repeatForever` yok → `.onDisappear` cleanup gerekmez.

---

### T3 — `CustomTextInput`: doktrin ipliği + klavye sözleşmesi `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Components/Common/CustomTextInput.swift`

**Anchor (a):** `.stroke(error ? Color.colorError : (!isFocused ? .clear : Color.colorTextDark), lineWidth: 1)`
_(bu dosyada tek geçiş)_

**Change (a):** Odak stroke'u jenerik beyaz yerine kuşanılan doktrinin rengi;
error **daima** kazanır. Yeni kullanıcıda sessizce `brandCyan` → regresyon yok.

```swift
// struct gövdesine:
@AppStorage("identityAmbienceLine") private var wornRaw: String = ""
private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

// background(...) içinde:
RoundedRectangle(cornerRadius: normalize(16))
    .stroke(error ? Color.colorError : (!isFocused ? .clear : accent),
            lineWidth: isFocused && !error ? 1.5 : 1)
    .fill(error ? Color(hex: "#FB2C36").opacity(0.1)
                : (isFocused ? accent.opacity(0.06) : .colorTextDark.opacity(0.05)))
```
+ ZStack'e `.animation(.easeOut(duration: 0.16), value: isFocused)`.

**Anchor (b):** `var error: Bool = false` _(bu dosyada tek geçiş)_

**Change (b):** Varsayılanlı yeni parametreler — mevcut 6 çağrı yeri kırılmaz,
servis imzası değil:
```swift
var keyboard: UIKeyboardType = .default
var contentType: UITextContentType? = .emailAddress   // mevcut hardcoded davranış korunur
var submit: SubmitLabel = .return
var onSubmit: (() -> Void)? = nil
```
**Anchor (c):** `.textContentType(.emailAddress)` _(tek geçiş)_ →
```swift
.textContentType(contentType)
.keyboardType(keyboard)
.submitLabel(submit)
.onSubmit { onSubmit?() }
```

**Kapanan delik:** e-posta alanında `@`/nokta tuşu olmayan default klavye;
hiçbir alanda return-tuşu zinciri yok.

**Kayıt (dokunuş değil):** `.id("singleStableTextField")` sabittir
(`CustomTextInput.swift:44`). Bugün ekran başına 1 instance var (SignIn'in
ikinci alanı `CustomPasswordInput`), T3 sonrası da güvenli. Bu bölgeye **ikinci**
bir `CustomTextInput` eklenirse **önce bu id kaldırılmalı**.

---

### T4 — `CustomPasswordInput`: aynı form, aynı köşe `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Components/Common/CustomPasswordInput.swift`

**Anchor:** `RoundedRectangle(cornerRadius: normalize(12))` _(bu dosyada tek geçiş)_

**Change:** SignIn bu iki alanı üst üste diziyor (`SignIn.swift:98-110`) ve
köşeler farklı (16 vs 12) → alanlar iki ayrı aileden gibi duruyor.
`normalize(12)` → `normalize(16)`; stroke T3'teki accent deseniyle birebir
hizalanır; ikon opacity `0.4` → `0.6` (T3'teki değerle aynı, iki `.opacity(0.4)`
geçişi de `leftIconName` ikonu ve göz ikonu — ikisi de 0.6'ya çekilir).

**Neden:** Bağ kurma iddiasının ilk sınavı hizadır; iki milimlik uyumsuzluk
"özensiz ürün" sinyali verir.

---

### T5 — AuthOptions: sessiz 3 resim → adlandırılmış eşik `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/AuthOptions.swift`

**Anchor (a):** `Text(LocalizedStringKey("welcome_message"))` _(satır 63, tek geçiş)_

**Change (a):** Başlığın ÜSTÜNE `ThresholdEyebrow(.arrive)`, ALTINA sayfa-türevli
tek satır. Satır `currentPage`'ten **saf türetilir** — `@State` yok, `onAppear`
yok (Canvas-stateless kuralının aynısı):

```swift
private static let gateLines = [
    "Focus is the only currency here.",
    "It is going to hurt more. That is the point.",
    "Nothing is bought that isn't earned."
]

// welcome_message'in ÜSTÜNE:
ThresholdEyebrow(.arrive)
    .padding(.top, normalizeHeight(20))

// welcome_message'in ALTINA:
Text(Self.gateLines[min(max(currentPage, 0), 2)])
    .font(.inter(normalize(13), weight: .medium))
    .foregroundStyle(.colorTextDark.opacity(0.6))
    .multilineTextAlignment(.center)
    .padding(.top, normalizeHeight(10))
    .padding(.horizontal, normalizeWidth(28))
    .animation(.easeInOut(duration: 0.25), value: currentPage)
```

**Anchor (b):** `LinearGradient(colors: [Color(hex: "00F5A0"), Color(hex: "00D9F5")], startPoint: .topTrailing, endPoint: .bottomLeading)`
→ `LinearGradient(colors: [Color.brandTunes500, Color.brandCyan], startPoint: .topTrailing, endPoint: .bottomLeading)` (token dışı hex temizliği, RDL).

**Anchor (c):** `@StateObject private var authVM = AuthViewModel()` _(satır 12)_
→ **silinir**. Hiç kullanılmıyor; her açılışta bir VM + Combine store yaratıyor.

**Kafes:** `.frame(width: geo.size.width, height: imageHeight + safeTop)` +
`.clipped()` (satır 35-36) **aynen kalır, dokunulmaz**.

**Neden:** Vitrinin ilk sözü. Üçüncü panelde SIMULATED çerçevesi
**kendiliğinden** kuruluyor (Apple review'a da hizmet eder), 1. ve 2. panel
doktrinin iki kuralını (§10 laser focus, §4 IT IS GOING TO HURT MORE) oyuncuya
öğretmeden **isimlendiriyor**.

---

### T6 — SignIn: atmosfer kesintisi + D-1 + D-3 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/SignIn/SignIn.swift`

**Anchor (a):** `Color.colorTabBar` _(satır 17, bu dosyada tek geçiş)_ →
`ThresholdBackdrop()` (`.ignoresSafeArea()` satırı da düşer; backdrop kendi
içinde yapıyor). `.onTapGesture { hideKeyboard() }` etkilenmez —
backdrop `allowsHitTesting(false)`.

**Anchor (b):** `Text(LocalizedStringKey("Sign in to your CryptoHighway account."))`
_(satır 88)_ — ÜSTÜNE `ThresholdEyebrow(.ret)` + `.padding(.top, normalizeHeight(16))`.

**Anchor (c) — D-1 (YÜKSEK):** `router.verifyEmail = email` _(satır 72, tek geçiş)_

```swift
router.verifyEmail = email
router.createEmail = email
// D-1 FIX — ekran "We've sent a 4-digit code" diyor; kod GERÇEKTEN gönderilsin.
// İmza aynen (email:onSuccess:); hata yolunda vm.errorMessage zaten
// "Login Failed" alert'ini tetikliyor (satır 42-54) → başarısızlık sessiz değil.
vm.sendVerificationCode(email: email) {
    router.pushVerifyEmail()
}
```
Firebase/OAuth imzaları ve akış sırası **değişmiyor** — yalnız email-verify
dalına eksik çağrı ekleniyor.

**Anchor (d) — D-3:** `if vm.isLoading {` _(satır 151, tek geçiş)_

```swift
@State private var isOpeningGate = false   // struct gövdesine

// trySignIn() başına: isOpeningGate = true
// unverified dalına (pushVerifyEmail closure'ı içine): isOpeningGate = false
// vm.errorMessage geldiğinde (mevcut .onChange, satır 42-46): isOpeningGate = false

if vm.isLoading || isOpeningGate {
    VStack(spacing: normalizeHeight(8)) {
        ProgressView().tint(.brandCyan)
        Text("THE GATE IS OPENING")
            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
            .foregroundStyle(Color.brandCyan.opacity(0.7))
            .tracking(2.5)
    }
    .frame(width: normalizeWidth(350), height: normalizeHeight(60))
    .padding(.top, normalizeHeight(42))
} else { /* mevcut CustomButton bloğu aynen */ }
```
**SessionManager'a dokunulmaz** — phase makinesi kararı verir, view yalnız kendi
butonunu kilitler; phase `.signedIn` olunca view zaten yıkılır, reset gerekmez.

**Anchor (e):** `placeholder: signInVM.emailPlaceholder,` _(satır 100)_ — çağrıya
`keyboard: .emailAddress, submit: .continue` eklenir (T3).

---

### T7 — CreateAccount: kapı adı korunur, altındaki cümle doktrine döner + D-4 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/CreateAccount/CreateAccount.swift`

> **Kafes (satır 33-49) ve alert bloğu (149-158) ELLE SÜRÜLMEZ.**
> `Text("JOIN THE HIGHWAY")` eyebrow'u (satır 58-62) **aynen kalır**.

**Anchor (a):** `Text(LocalizedStringKey("Create your CryptoHighway account."))`
→ `Text("Every name here was typed, not wished.")` (RelicLore aforizma grameri —
`RelicLore.swift` "Every fortune here was typed, not wished." ile aynı damar).

**Anchor (b):** `var emailPlaceHolder: String = "Email or phone"` →
`var emailPlaceHolder: String = "Email address"`.
Backend yalnız email kabul ediyor; telefon vaadi yalan. `"Email address"` anahtarı
`en.lproj/Localizable.strings:89` ve `tr.lproj:89`'da **zaten var** →
`CustomTextInput`'un `Text(LocalizedStringKey(placeholder))` yolu iki dilde de çözer.

**Anchor (c) — D-4:** `CustomButton(title: createYourAccount, bgColor: email.isEmpty ? .brand.opacity(0.1) : .brandTunes500, textColor: email.isEmpty ? .colorTextDark.opacity(0.4) : .brandTunes950) {`

```swift
// struct gövdesine:
@State private var didPush = false
private var canSubmit: Bool {
    !email.trimmingCharacters(in: .whitespaces).isEmpty
        && email.contains("@") && email.contains(".")
        && !authVM.isLoading
}

CustomButton(
    title: authVM.isLoading ? "Sending code…" : createYourAccount,
    bgColor: canSubmit ? .brandTunes500 : .brand.opacity(0.1),
    textColor: canSubmit ? .brandTunes950 : .colorTextDark.opacity(0.4)
) {
    guard canSubmit, !didPush else { return }
    router.verifyEmail = email
    router.createEmail = email
    authVM.sendVerificationCode(email: router.verifyEmail) {
        guard !didPush else { return }      // onSuccess yarışına ikinci kilit
        didPush = true
        router.pushVerifyEmail()
    }
}
.padding(.top, normalizeHeight(66))
.disabled(!canSubmit)
.opacity(canSubmit ? 1 : 0.5)   // mevcut satır: `email.isEmpty ? 0.5 : 1`

`didPush` ekran geri gelince sıfırlanmalı: `.onAppear { didPush = false }`.

**Anchor (d):** `SignInWithCircleButton(iconName: "google") {` ve
`SignInWithCircleButton(iconName: "apple-light") {` → her ikisinin sonuna
`.disabled(authVM.isLoading)` (SignIn'de var, burada yok).

**Anchor (e):** `@State private var name: String = ""` / `password` /
`confirmPassword` (satır 14, 16, 17) — ölü state, **silinir**
(`namePlaceHolder` sabiti de kullanılmıyorsa birlikte gider).

**Neden:** `authVM.isLoading` zaten set ediliyordu, UI hiç okumuyordu — sıfır
yeni state ile hızlı çift tap'in doğurduğu 2 kod isteği + 2 push kapanır.

---

### T8 — VerifyEmail: 60 saniyeyi DURUŞ yapmak + D-5/D-6/D-7 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/VerifyEmail.swift`

**Anchor (a):** `DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))`
_(satır 21, bu dosyada tek geçiş)_ → `ThresholdBackdrop()`.
_(Kanon notu: bu satır nötr kullanıcıda zaten düz `colorTabBar`'a düşüyordu.)_

**Anchor (b):** `Text("Enter your verification code")` → ÜSTÜNE
`ThresholdEyebrow(.proof)` + `.padding(.top, normalizeHeight(40))`
_(mevcut `.padding(.top, normalizeHeight(40))` eyebrow'a taşınır, başlığın
padding'i 6'ya iner)_.

**Anchor (c) — D-5 + D-7:** `.onReceive(vm.$errorMessage.compactMap{$0}){ _ in`

```swift
// struct gövdesine:
@State private var faultText: String? = nil

// onReceive kapanışı (mevcut otpStatus = .error KORUNUR):
.onReceive(vm.$errorMessage.compactMap{$0}){ msg in
    withAnimation(.easeIn(duration: 0.2)){
        otpStatus = .error
        faultText = msg
    }
    HapticManager.fire(.warning)     // azar değil yol gösterme
}

// OTP satırının HEMEN ALTINA (mevcut .padding(.top, normalizeHeight(60)) bloğundan sonra):
if vm.isLoading {
    AuthGuardLine(.guidance, "Checking the code…")
        .padding(.top, normalizeHeight(12))
} else if let faultText {
    AuthGuardLine(.fault, faultText)
        .padding(.top, normalizeHeight(12))
}
```
+ `.animation(.easeOut(duration: 0.18), value: faultText)`
+ OTP bloğuna `.opacity(vm.isLoading ? 0.65 : 1)` ve `.allowsHitTesting(!vm.isLoading)`.

**Anchor (d):** `if newValue.count == 4 && otpStatus != .success {` — bu bloğun
içinde `otpStatus = .none` yanına `faultText = nil` (kullanıcı yazmaya başlayınca
eski hata kalkar).

**Anchor (e) — D-6:** `vm.sendVerificationCode(email: router.createEmail)`
_(`resendCode()` içinde, satır 163, tek geçiş)_

```swift
// Sayaç kilidi artık BAŞARIYA bağlı (mevcut onSuccess closure'ı kullanılır).
// Hata yolunda sayaç kilitlenmez → kullanıcı hemen tekrar deneyebilir;
// sebebi faultText bandı (D-5) yazar.
vm.sendVerificationCode(email: router.createEmail) {
    withAnimation {
        canResend = false
        remainingSec = 60
        code = ""
        otpStatus = .none
        faultText = nil
    }
}
```
_(Mevcut `withAnimation { canResend = false; remainingSec = 60; code = ""; otpStatus = .none }`
bloğu closure'ın İÇİNE taşınır, dışarıda kalan kopyası silinir.)_

**Anchor (f) — ZERO LAW + duruş:** `Text("Send code again")`

```swift
VStack(spacing: normalizeHeight(6)) {
    Text("THE FIRST POSITION")
        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
        .foregroundStyle(Color.brandCyan.opacity(0.85))
        .tracking(2.5)

    HStack(spacing: normalizeWidth(8)) {
        Text("Send code again")
            .font(.dmSans(14, weight: .semibold))
            .foregroundStyle(.colorTextDark)
            .opacity(0.6)

        Text(timeString(max(1, remainingSec)))   // ZERO LAW — 00:00 asla basılmaz
            .font(.dmSans(14))
            .monospacedDigit()
            .foregroundStyle(.colorTextDark)
    }

    Text("Waiting is not nothing. Hold the position.")
        .font(.inter(normalize(12), weight: .medium))
        .foregroundStyle(.colorTextDark.opacity(0.55))
}
.transition(.opacity)
```

**ZERO LAW gerekçesi (kanıt):** ticker `remainingSec > 1` iken azaltır, değilse
`remainingSec = 0` + `canResend = true` **aynı tick'te** set edilir
(`VerifyEmail.swift:131-139`) → crossfade sırasında ekranda `00:00` yanabiliyor.
`max(1, …)` tek geçit; para yüzeyi değil.

**Neden:** Zincirin tam ortasındaki 60 saniye bugün mutlak boşluk — yeni
oyuncunun ilk 60 saniyesinin tamamı burada yanabiliyor. Doktrin §5b: *"çabasız
bir bekleyiş yok"*, *"beklemek vazgeçmemektir"*. Beklemeyi **ödüllendirmiyoruz**,
adını koyuyoruz. Metin öğretmiyor; oyuncu zaten bekliyor.

---

### T9 — CreateName: zincirin en zayıf halkası + D-8/D-9 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/CreateAccount/CreateName.swift`

**Anchor (a) — D-8:** `Arrow_Header(title: "Create new account")` →
`Arrow_Header(title: "Create new account") { router.pop() }`
_(Kanıt: `Arrow+Header.swift:13` — `var action: () -> Void = { }` default; ok
görünüyor, basılıyor, hiçbir şey yapmıyor.)_

**Anchor (b) — D-9:** `CustomButton(title: "Register", bgColor: name.isEmpty ? .brand.opacity(0.1) : .brandTunes500, textColor: name.isEmpty ? .colorTextDark.opacity(0.4) : .brandTunes950) {`

```swift
private var trimmedName: String {
    name.trimmingCharacters(in: .whitespacesAndNewlines)
}

CustomButton(
    title: "Register",
    bgColor: trimmedName.isEmpty ? .brand.opacity(0.1) : .brandTunes500,
    textColor: trimmedName.isEmpty ? .colorTextDark.opacity(0.4) : .brandTunes950
) {
    guard !trimmedName.isEmpty else { return }
    router.createName = trimmedName
    router.pushCreateUsername()
}
.disabled(trimmedName.isEmpty)
```

**Anchor (c):** `Color.colorTabBar` _(satır 17, tek geçiş)_ → `ThresholdBackdrop()`.

**Anchor (d):** `.padding(.top, normalizeHeight(150))` _(tek geçiş)_ — TextField'ın
üstüne kapı adı ve alan bloğu yeniden dizilir:
```swift
ThresholdEyebrow(.name)
    .padding(.top, normalizeHeight(110))

TextField(...)                       // mevcut TextField aynen
    .padding(.top, normalizeHeight(24))
    .submitLabel(.continue)
    .onSubmit {
        guard !trimmedName.isEmpty else { return }
        router.createName = trimmedName
        router.pushCreateUsername()
    }
```
+ ZStack'e `.onTapGesture { hideKeyboard() }` (bu ekranda klavye-dismiss **hiç yok**)
+ `.onAppear { DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { isFocused = true } }`
— 0.35s = AppCoordinator crossDissolve süresi; push animasyonuyla klavye
çakışmaz. `@FocusState private var isFocused` (satır 14) tanımlıydı ama hiç
açılmıyordu; nihayet iş görür.

**Neden:** Zincirin en boş ekranı — ve oyuncunun ilk kez "ben" diyeceği yer.
Ekran açılınca imleç hazır: dünya soruyu sormuş, cevap bekliyor.

---

### T10 — CreateUsername: isim-DÖVME anı + D-10/D-11 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/CreateAccount/CreateUsername.swift`

**Anchor (a) — D-11:** `username.isEmpty || authVM.isCheckUsernameLoading`
_(satır 16, tek geçiş)_ → `username.count < 6 || authVM.isCheckUsernameLoading`

**Kanıt:** `SessionManager` `username.count < 6` → `.incomplete` → phase
`.signingUp`'ta kalır → **hatasız sonsuz signup**. UI kapısı, SessionManager'a
**dokunmadan** kapanıyor.

**Anchor (b) — D-10:** `Text("Username already taken")` _(satır 75, tek geçiş)_

`AuthViewModel.checkUsername` gerçeği (satır 61-90, doğrulandı):
- taken → `isUsernameAvailable = false` **ve** `isCheckUsernameError = "Username already taken"`
- ağ hatası → `isUsernameAvailable` **nil kalır**, `isCheckUsernameError = appError.localizedDescription`

Bugün UI yalnız `isCheckUsernameError != nil` bakıp hardcoded "taken" basıyor →
**sunucu çökünce kullanıcıya "bu isim alınmış" yalanı söyleniyor.** Ayrım:

```swift
} else if authVM.isUsernameAvailable == false {
    AuthGuardLine(.fault, "Username already taken")
        .padding(.top, normalizeHeight(16))
} else if authVM.isCheckUsernameError != nil {
    AuthGuardLine(.guidance, "Couldn't reach the registry. Try again.")
        .padding(.top, normalizeHeight(16))
} else if !username.isEmpty && username.count < 6 {
    AuthGuardLine(.guidance, "Six characters or more.")
        .padding(.top, normalizeHeight(16))
}
```
_(Sayaç değil, cümle — "0/6" tipi efor sayacı ZERO LAW ile çakışırdı.)_
`.animation(.spring(response: 0.32, dampingFraction: 0.7), value: authVM.isUsernameAvailable)`
konteynere eklenir: mevcut `.transition(.opacity.combined(with: .scale(scale: 0.9)))`
(satır 72) bugün onu sürecek animasyon olmadığı için **hiç görünmüyor**.

**Anchor (c):** `Color.colorTabBar` _(satır 21)_ → `ThresholdBackdrop()`.

**Anchor (d):** `Arrow_Header(title: "Choose your username") {` — bloğun ALTINA:
```swift
ThresholdEyebrow(.handle)
    .padding(.top, normalizeHeight(18))

Text("This is the name the leaderboard will carry.")
    .font(.inter(normalize(13), weight: .medium))
    .foregroundStyle(.colorTextDark.opacity(0.6))
    .padding(.top, normalizeHeight(6))
    .frame(maxWidth: .infinity, alignment: .leading)
```
(RelicLore aforizma grameri: tek cümle, öğüt yok, kazınmış.)

**Anchor (e):** `.padding(.horizontal, normalizeWidth(16))` **değil** — ZStack'e
`.onTapGesture { hideKeyboard() }` eklenir (bu ekranda yok). Ayrıca
`CustomTextInput` çağrısına `keyboard: .asciiCapable, contentType: .username, submit: .continue`.

**Korunur:** `SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)`
(satır 111) — username onayının kanonik imzası, aynen kalır. Bu, oyuncunun ilk
60 saniyede **kazandığı ilk şeydir**: adı.

---

### T11 — CreatePassword: sessiz kuralın sesi `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/CreateAccount/CreatePassword.swift`

**Anchor (a):** `Color.colorTabBar` _(satır 44, tek geçiş)_ → `ThresholdBackdrop()`.

**Anchor (b):** `Arrow_Header(title: NSLocalizedString("Set your password", comment: "")) {`
— bloğun ALTINA `ThresholdEyebrow(.key)` + `.padding(.top, normalizeHeight(16))`.

**Anchor (c):** `Text("Suggestions")` _(satır 81, tek geçiş)_ →
```swift
Text("FORGE YOUR KEY")
    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
    .foregroundStyle(Color.brandCyan.opacity(0.85))
    .tracking(2.5)
```
Bloğun İLK maddesi olarak **canlı kural** eklenir (mevcut iki öneri satırı
korunur — metin duvarı büyütülmez, sadece söylenmeyen kural söylenir):
```swift
Text("At least 8 characters.")
    .foregroundStyle(password.count >= 8
        ? Color.brandTunes500
        : Color.colorTextDark.opacity(0.6))
    .animation(.easeOut(duration: 0.2), value: password.count >= 8)
```

**Anchor (d):** `.stroke(.colorTextDark.opacity(0.02), lineWidth: 2)` →
`.stroke(.colorTextDark.opacity(0.08), lineWidth: 2)` (bugün pratikte görünmez).

**Anchor (e):** `@State private var showAlert = false` — bu ve
`showPrivacySheet` / `showTermsSheet` (satır 23-25) + `@StateObject private var vm = AuthViewModel()`
(satır 14) **ölü ağırlık**, silinir.

**Neden:** `isButtonDisabled` min-8 istiyor (satır 39) ama bu kural kullanıcıya
**hiçbir yerde söylenmiyor** — buton ölü, sebep yok. Kural yeşile dönerken
oyuncu kendi ilerlemesini görüyor: metin öğretmiyor, olanı isimlendiriyor.

---

### T12 — AvatarSelection: "Skip" gerçekten atlar + D-12/D-13 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/CreateAccount/AvatarSelection.swift`

**Anchor (a) — D-12 (YÜKSEK):** `Text("Skip")` _(satır 36, tek geçiş)_ —
üstündeki `Button { router.pop() }` gövdesi (satır 33-35):

```swift
Button {
    router.selectedAvatarUrl = ""    // StartView fallback'i (human_1) zaten hazır
    router.pushStart()
} label: {
    Text("Later")                     // çıkış değil erteleme — alttaki
                                      // "You can change your avatar anytime."
                                      // ile aynı sözü söyler
        .font(.inter(normalize(13), weight: .regular))
        .foregroundStyle(.colorTextDark.opacity(0.6))
}
```

**Anchor (b) — D-13:** `.disabled(authVM.isLoading)` _(satır 137, tek geçiş)_ →
`.disabled(selectedAvatarUrl.isEmpty || authVM.isLoading)` + `CustomButton`
`bgColor: selectedAvatarUrl.isEmpty ? .brand.opacity(0.1) : .brand`.
Böylece iki uç netleşir: **seç → onayla**, **seçme → Later**.

**Anchor (c):** `DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))`
_(satır 25, tek geçiş)_ → `ThresholdBackdrop()`.

**Anchor (d):** `Arrow_Header(title: "Pick an avatar") {` — HStack'in altına
`ThresholdEyebrow(.face)` + `.padding(.top, normalizeHeight(12))`.

**Anchor (e):** `if avatarVM.isLoading {` — çıplak `ProgressView()` yerine eşik dili:
```swift
VStack(spacing: normalizeHeight(8)) {
    ProgressView().tint(.brandCyan)
    Text("SUMMONING FACES")
        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
        .foregroundStyle(Color.brandCyan.opacity(0.7))
        .tracking(2)
}
.padding(.top, normalizeHeight(50))
```

**Neden:** Skip ile ilerlemek **bugün imkânsız** — "atla" diyen buton kullanıcıyı
bir önceki ekrana atıyor. Zincirin en utandırıcı kablosu; his meselesi değil,
güven meselesi.

---

### T13 — StartView: hesabın doğuş töreni + kafes + D-14/D-15 `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/Auth/CreateAccount/StartView.swift`

> `Text("WELCOME TO CRYPTOHIGHWAY")` eyebrow'u (satır 54) ve
> `SFXManager.shared.play(.success, haptic: .heavy)` doğuş imzası (satır 253/262)
> **AYNEN KORUNUR** — zincirin finali zaten altın standartta.

**Anchor (a) — D-16 (kafes, DEMİR KURAL):** `Image("startBG")` _(satır 185, tek geçiş)_
`.background(alignment: .top)` içinde olduğu için bugün patlamıyor, ama kural
gereği kafeslenir:
```swift
.background(alignment: .top) {
    GeometryReader { geo in
        Image("startBG")
            .resizable()
            .scaledToFill()
            .frame(width: geo.size.width, height: geo.size.height)   // KAFES
            .clipped()
            .overlay(alignment: .top) { /* mevcut gradient aynen */ }
            .overlay(alignment: .bottom) { /* mevcut gradient aynen */ }
    }
    .ignoresSafeArea()
}
```

**Anchor (b) — D-14 + D-15:** `CustomButton(title: "Start", bgColor: isOldEnough ? .brand : .gray, textColor: .brandTunes950) {`

```swift
// struct gövdesine:
@State private var isSubmitting = false
@State private var didSettle = false

CustomButton(
    title: isSubmitting ? "Opening the gate…" : "Start",
    bgColor: (isOldEnough && !isSubmitting) ? .brand : .gray,
    textColor: .brandTunes950
) {
    guard isOldEnough, !isSubmitting else { return }
    isSubmitting = true
    didSettle = false
    armGateWatchdog()
    // ... mevcut if router.isOAuthFlow { createAuthUser } else { signUp { createAuthUser } }
    //     zinciri BİREBİR AYNEN. Yalnız HER onError dalına eklenir:
    //         isSubmitting = false; didSettle = true
}
.padding(.top, normalizeHeight(40))
.disabled(!isOldEnough || isSubmitting)
```

**Perde — markanın ilk imzası** (ZStack'in en üstüne, `.alert` modifier'ından önce):
```swift
if isSubmitting {
    ReaderLoadingView(note: "FORGING YOUR RECORD")
        .transition(.opacity)
        .zIndex(999)
}
```
Başarı dalında perde **kapatılmaz** — `AppCoordinator` phase `.signedIn`'de
pencereyi swap edene kadar durur (StartView o anda yıkılır, `TimelineView` durur).

**Watchdog (D-15) — sessiz takılmanın kırılması:**
```swift
private func armGateWatchdog() {
    // SessionManager'ın kendi 8sn completeOnce deseninin aynısı; tek-atış guard.
    DispatchQueue.main.asyncAfter(deadline: .now() + 12.0) {
        guard isSubmitting, !didSettle else { return }
        didSettle = true
        isSubmitting = false
        errorMessage = "Your account was created but the session didn't open. Tap Start again."
    }
}
```
_(Mevcut `errorMessage` state'i + `.alert` bloğu aynen kullanılır — yeni sunum
yüzeyi icat edilmiyor.)_ **SessionManager'a dokunulmaz**: phase makinesi,
`reload`/`signOut` kararları, `checkBackendUser` **temassız**.

**Anchor (c) — copy:** `Text("start_description")` (satır 66) + string dosyaları
- `en.lproj/Localizable.strings:86`
  `"start_description" = "Now it's time to\n start having fun and winning!";`
  → `"start_description" = "Nothing here is real money.\nEverything here is earned.";`
- `tr.lproj/Localizable.strings:86`
  `"start_description" = "Şimdi eğlenmeye ve kazanmaya\nbaşlama zamanı!";`
  → `"start_description" = "Burada gerçek para yok.\nBuradaki her şey kazanılır.";`

"winning" kelimesi para yüzeyine yakın duruyor ve SIMULATED çerçevesini
zayıflatıyor; yeni satır hem compliance hem doktrin (§11 "biriktirdiğin para
değil").

**Anchor (d) — copy:** `en.lproj/Localizable.strings:85`
`"welcome_user" = "**Welcome to** CryptoHighway **%@**";`
→ `"welcome_user" = "**Welcome to CryptoHighway**\n%@";`
Bold kapanışı bugün username'i başlığa yapıştırıyor. TR satırı (`:85`) **zaten
doğru desende** — dokunulmaz. Aynı key, aynı `%@`, aynı markdown parse yolu →
`welcomeText` (satır 226-230) **temassız**.

---

### T14 — `ReaderLoadingView`: nötr oyuncuda ince kalan perde `[FAZ 1]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/NewComponents/Common/ReaderLoadingView.swift`

**Anchor:** `if let worn {` _(tek geçiş; `Text(worn.title)` bloğu)_

**Change:** İmzaya `var note: String? = nil` eklenir. **Default nil** →
`GlobalLoadingOverlayHost`'taki `ReaderLoadingView()` çağrısı bit-for-bit aynı
kalır, sıfır regresyon. `if let worn` bloğuna `else if` dalı:

```swift
struct ReaderLoadingView: View {
    var note: String? = nil          // ← YENİ, default nil
    ...
    if let worn {
        Text(worn.title)             // mevcut blok aynen
            ...
    } else if let note {
        Text(note)
            .font(.system(size: normalize(9), weight: .heavy, design: .monospaced))
            .tracking(3)
            .foregroundStyle(Color.brandCyan.opacity(0.7))
            .shadow(color: .black.opacity(0.85), radius: 3)
    }
}
```

**Neden:** Perdenin üçüncü satırı kuşanılan doktrinin **unvanıdır**; yeni
oyuncuda `worn == nil` olduğu için hiç çizilmiyor — yani markanın imza perdesi,
ilk kez görüldüğü an en zayıf halinde. `note` o boşluğu doldurur ve unvan
kazanılınca yerini unvana bırakır: perde bir ilerleme göstergesine dönüşür.
Statik `Text`; yeni animasyon, yeni `repeatForever` yok.

---

### T15 — İlk gerçek TAT: early-supporter → kanonik RealizePop `[FAZ 1B]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/View/MainTabView.swift`

**Anchor:** `"message": "Basic subscription is yours. Open the Streak tab to begin.",`
_(satır 857, tek geçiş)_

**Change:** `checkEarlySupporterWelcome()`'ın `receiveValue` bloğu chrome
toast'unu bırakıp kanonik dile geçer. **Kanıtlar:** `RealizePopHost()`
MainTabView kökünde zaten monteli (`MainTabView.swift:465`); `.realizePop`
notification adı `PnLCelebrationOverlay.swift:33`; `RealizePayload` alanları
`:188-198`; `RealizeSound` case'leri `:184` = `silent/confirm/reward/pnlGain/pnlLoss`
(**`.triumph` YOKTUR** — `.reward` kullanılır).

```swift
receiveValue: { response in
    guard let sub = response.data, sub.isActive, sub.isEarlyAdopterGrant
    else { return }
    presentEarlySupporterPop(attempt: 0)
}

// Ayrı imperatif helper — MainTabView köküne HİÇBİR reaktif kaynak eklenmez.
private func presentEarlySupporterPop(attempt: Int) {
    guard !earlySupporterToastShown else { return }
    // Sakin değilse flag YAKILMAZ (WelcomeCarouselHost'un retry bütçesi deseni).
    guard CelebrationExclusion.quietForAutoPresent else {
        guard attempt < 10 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            presentEarlySupporterPop(attempt: attempt + 1)
        }
        return
    }
    earlySupporterToastShown = true
    NotificationCenter.default.post(
        name: .realizePop,
        object: RealizePayload(
            heroText: "EARLY SUPPORTER",
            subtitle: "BASIC — YOURS FOR LIFE",
            header: "◇  THE FIRST TEN THOUSAND  ◇",
            magnitude: .massive,
            tone: .gain,
            sound: .reward
        )
    )
    // İKİNCİ VURUŞ — sessizce kuşanılan KEYBOARD (T16 ile aynı sözlük).
    DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
        NotificationCenter.default.post(
            name: .realizePop,
            object: RealizePayload(
                heroText: "1x",
                subtitle: "KEYBOARD EQUIPPED",
                header: "THE ROAD OF THE KEYBOARD",
                magnitude: .medium,
                tone: .gain,
                sound: .silent
            )
        )
    }
}
```

**Neden:** Bu oyuncunun aldığı **ilk gerçek tat** — ömür boyu bir hediye — bugün
disclaimer + carousel + coachmark trafiğinin altında kaybolan gri bir bildirim.
Üstelik copy yalan söylüyor: "Open the Streak tab to begin" diyor ama
`MainTabView` first-session landing hook'u oyuncuyu **zaten** `.streak`'e
indirmiş (satır 675-680). İkinci pop backend'in sessizce taktığı KEYBOARD'u
(`early-user-reward.service.ts`) duyurur ve `1x` merdiveninin **ilk basamağını**
oyuncunun eline verir — CryptoMarket'in kapısı. `magnitude: .medium` bilinçli:
ilk pop'u gölgelemez, devam cümlesidir. "6. Kural — para yüzeylerinde rakam
DAİMA tam": `1x` gerçek çarpandır, yuvarlanmaz.

---

### T16 — Klavyesiz Execute: sessiz ölü tap + basamak cümlesi `[FAZ 1B]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift`

**Anchor (a):** `.disabled(usdAmountInput == "0" || keyboardMissing)` _(satır 249, tek geçiş)_
→ `.disabled(usdAmountInput == "0")`.
`.opacity((usdAmountInput == "0" || keyboardMissing) ? 0.5 : 1)` (satır 250)
**aynen kalır** — buton hâlâ soluk görünür, ama artık konuşur.

**Anchor (b):** `guard !orderVM.isLoadingCreate else {` _(satır 201, tek geçiş)_ —
bu guard'ın **HEMEN ÜSTÜNE**:
```swift
guard !keyboardMissing else {
    HapticManager.fire(.warning)
    NotificationCenter.default.post(name: .showInAppToast, object: nil, userInfo: [
        "title": "The road starts at 1x",
        "message": "Equip a Keyboard to the Crypto slot to open a position.",
        "icon": "keyboard",
        "color": "FFB86C"
    ])
    return
}
```
_(Burada toast **çalışır**: host `MainTabView.swift:602`'de ve bu yüzey post-auth.)_

**Anchor (c):** `Text("Keyboard required to trade")` _(satır 351, tek geçiş)_ →
`Text("The road starts at 1x")`.
Alt satır (leverage mekaniğini eksiksiz anlatan cümle) **aynen kalır** —
compliance ve netlik korunur. Kartın altındaki `THE ROAD OF THE KEYBOARD`
merdiveni (satır 367) zaten yolu çiziyordu; bürokratik başlık o yolu inkâr
ediyordu. Oyuncu "engellendim" değil "başlangıçtayım" hissiyle çıkar.
Keyboard-early-reward akışının **mantığı temassız**: gate, `goToEquipScreen()`,
403 alert'i, tier renkleri aynen.

---

### T17 — Coachmark: sayma, isimlendir `[FAZ 1B]`

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Components/Tutorial/CoachmarkEngine.swift`

**Anchor (a):** `body: "Tap anywhere to attack (+1 combo). Swipe to dash (+3). Build your combo as high as you can."`
→ `body: "Tap anywhere. Swipe to dash. Don't count — the chamber counts for you. Ask how, then ask again."`

**Anchor (b):** `body: "Your combo, actions and timing build your score — and higher combos drop rarer items."`
→ `body: "The score reads itself after the run. Deeper combos pull rarer drops."`

**Anchor (c) — TR lock-step:** `"lfa.game": ("Odak Odası", "Saldırmak için ekranda herhangi bir yere dokun (+1 combo). Kaydırarak dash yap (+3). Combo'nu olabildiğince yükselt.")`
→ `"lfa.game": ("Odak Odası", "Ekranda herhangi bir yere dokun. Kaydırarak dash yap. Sayma — oda senin yerine sayar. Nasıl diye sor, sonra tekrar sor.")`

**Anchor (d) — TR lock-step:** `"lfa.score": ("Skor & Drop", "Combo, aksiyon ve zamanlama skorunu büyütür — yüksek combo daha nadir item düşürür.")`
→ `"lfa.score": ("Skor & Drop", "Skor koşudan SONRA kendini okur. Derin combo daha nadir drop çeker.")`

**Anchor (e):** `Text("\(coachmark.stepIndex + 1)/\(coachmark.steps.count)")` _(satır 554, tek geçiş)_
```swift
Text("\(coachmark.stepIndex + 1)/\(coachmark.steps.count)")
    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
    .tracking(2)
    .monospacedDigit()
    .foregroundStyle(coachAccent.opacity(0.7))
```
+ solundaki dot `ForEach` konteynerine `.animation(.easeOut(duration: 0.18), value: coachmark.stepIndex)`.

**Neden:** Bugünkü metin oyuncuya **performans başlamadan sayı veriyor** (+1, +3)
— 6. Kural'ın doğrudan tersi: *"sayarak limitleri aşamazsın… performansı
tamamladıktan sonra analiz yapılmalı, feedback alınmalı."* Ve "ask how, then ask
again" ürünün adının kendisidir (§10: LASER FOCUS AGAIN = tekrar sor) —
`LFAPlayView`'ın +1.0s'te bastığı `"ask. how?"` prompt'uyla aynı ses. Adım sayacı
`stepIndex + 1` zaten 1'den başlıyor → ZERO LAW uyumlu, ek geçit gerekmiyor.

**Sınır:** LFA mekaniği DONUK. `combo`/`drop`/`tier`/`startIfNeeded` akışı,
`welcomeCarouselBlocking` bekleme döngüsü, 0.45s gecikme, adım sayısı, anchorID
sırası — **hiçbirine dokunulmuyor**. Salt `String` sabitleri + salt stil.

---

### T18 — D-2: unverified-mevcut-hesap çıkmaz sokağı `[FAZ 2]`

**Dosyalar:** `Routing/AuthFlowRouter.swift` · `View/Auth/SignIn/SignIn.swift` ·
`View/Auth/CreateAccount/StartView.swift`

**Sorun:** SignIn'den unverified dalıyla gelen kullanıcının Firebase hesabı
**zaten var**; StartView email dalında `authVM.signUp` çağırdığı için her zaman
"email already in use" ile patlar. Üstelik `router.password` bu yolda hiç set
edilmiyor → boş şifreyle signUp. Zincir çıkmaz sokak.

**Change:** `AuthFlowRouter`'a `@Published var isExistingAccount: Bool = false`
(signup draft state'i — `isOAuthFlow` ile aynı sınıf, SessionManager değil).
SignIn'in unverified dalında `router.isExistingAccount = true`. StartView'da
branch: `if router.isOAuthFlow || router.isExistingAccount { createAuthUser(...) }`
— kullanıcı `vm.signIn` sonrası Firebase'de **zaten authenticated** olduğu için
Bearer token hazır; `signUp` adımı gereksiz.

**Neden FAZ 2:** Bu, akış **sırasına** dokunan tek dokunuş (hangi mevcut çağrının
yapılacağını değiştiriyor). İmzalar değişmiyor, `SessionManager` temassız — ama
FAZ 1'in regresyon yüzeyiyle karıştırılmaması için ayrı oturumda, ayrı
doğrulamayla land edilir. `router.isExistingAccount` her `returnToSignIn()` ve
`pushCreateAccount()` yolunda **false'a reset edilmeli**.

---

### T19 — Footer push-push stack birikimi `[FAZ 2]`

`SignIn.swift:239-245` ve `CreateAccount.swift:135-141` — iki footer birbirini
**push** ediyor; kullanıcı gidip gelirse NavigationPath sınırsız büyüyor.
Doğru davranış: karşı ekran stack'te varsa `pop`, yoksa `push`
(`AuthFlowRouter` path denetimi). Görünmez bellek/animasyon borcu.

### T20 — Ölü kod temizliği `[FAZ 2]`

- `AppCoordinator.swift:229` `router.onSignedIn = {}` — **ölü closure**; tüm
  `router.onSignedIn()` çağrıları no-op (geçişi `SessionManager` phase yapıyor).
  Ya kaldırılır ya da yorumla kalıcı olarak "kasıtlı no-op" diye mühürlenir.
- `View/Auth/AnimatedStoryPages.swift` — hiçbir yerden referans yok, ölü dosya.
- `OTPInput` `onComplete` closure'ı boş `{ _ in }` (VerifyEmail.swift:73-75).

---

## 3. Riskler

| # | Risk | Önlem |
|---|---|---|
| R1 | **`scaledToFill` regresyonunun tekrarı** (build 219→220) | Kafes tek dosyada (T1). Zincir ekranlarında `scaledToFill` **grep ile sıfır** olmalı; StartView'ınki T13(a) ile kafeslenir. CreateAccount'un mevcut kafesi elle sürülmez. |
| R2 | 4 forma `startBG` gelince **okunabilirlik** düşebilir | Çift gradient perde CreateAccount'ta kanıtlı çalışıyor; input `fill` 0.05 → T3 ile focus'ta 0.06 accent. §5'te her ekran için ayrı screenshot adımı var. |
| R3 | T13'te ReaderLoadingView perdesi **hiç kapanmazsa** kullanıcı kilitlenir | 12sn watchdog + `didSettle` tek-atış guard + mevcut `errorMessage` alert'i. Başarı yolunda perdeyi `AppCoordinator` window swap'i kaldırır. |
| R4 | T6(d) `isOpeningGate` **hiç false'a dönmezse** SignIn butonu kalıcı kilitlenir | İki reset noktası: unverified dalı (pushVerifyEmail closure'ı) + mevcut `vm.errorMessage` `.onChange` bloğu. Başarı yolunda view zaten yıkılır. |
| R5 | T7(c) `didPush` geri gelindiğinde takılı kalırsa Register **ölür** | `.onAppear { didPush = false }` zorunlu; §5'te açık test adımı var. |
| R6 | T10(a) `count < 6` kuralı **backend'den katı**ysa geçerli isimler reddedilir | `SessionManager` eşiği (`<6` → `.incomplete`) ile birebir aynı sayı; katı değil, **eşdeğer**. |
| R7 | T15 `CelebrationExclusion` hiç sakinleşmezse hediye **hiç gösterilmez** | 10 deneme × 1.5s bütçe; bütçe dolarsa flag **yakılmaz** → sonraki açılışta tekrar denenir. |
| R8 | T15 iki pop art arda **RealizePopHost tek-slot**una çarpar | 2.2s aralık = ilk pop `duration` 1.4 + nefes payı; ikinci `.medium` (kısa). Simülatörde göz doğrulaması zorunlu. |
| R9 | T3'ün yeni parametreleri **mevcut 6 çağrı yerini** kırar | Hepsi varsayılanlı; `contentType` default `.emailAddress` = bugünkü hardcoded davranış. `tsc` yok — Xcode build exit 0 tek kanıt. |
| R10 | T17 copy değişimi **TR/EN lock-step** kaçarsa sözlük EN'e düşer | Dört anchor (a,b,c,d) **aynı commit'te**; `CoachmarkText.tr` eksik anahtarda EN'e düşer (sessiz bozulma). |
| R11 | T13(c/d) string değişimi **`%@` / `\n` kaçışını** bozarsa welcome başlığı patlar | `welcome_user` aynı key + aynı `%@`; `welcomeText` markdown parse yolu temassız. TR satırı zaten doğru desende, dokunulmuyor. |
| R12 | 120Hz bütçesi | Eklenen her animasyon **value-driven ve tek atımlık**; yeni `repeatForever` YOK; `ThresholdBackdrop`/`DoctrineAtmosphere` statik; `ReaderLoadingView` yalnız transient perde. |

---

## 4. Doğrulama

**Kod-seviyesi (land öncesi zorunlu):**

1. `Image("startBG")` grep → zincirde 3 geçiş kalmalı: `ThresholdBackdrop.swift`
   (kafesli), `CreateAccount.swift` (kafesli, dokunulmadı), `StartView.swift`
   (T13a ile kafeslendi). **Kafessiz `scaledToFill` sıfır.**
2. `Color.colorTabBar` grep → SignIn / CreateName / CreateUsername /
   CreatePassword'da **kalmamalı** (hepsi `ThresholdBackdrop`).
3. `SessionManager.swift` **diff'te görünmemeli** (phase / reload / signOut /
   `checkBackendUser` temassız).
4. `AuthViewModel.swift` + `AuthService.swift` **diff'te görünmemeli** (imzalar
   dokunulmadı).
5. `handleGoogleSignIn` / `handleAppleSignIn` çağrı blokları diff'te yalnız
   `.disabled(...)` satırı kazanmalı; üçlü closure gövdeleri **birebir aynı**.
6. `-fbCustomToken` / `-uiProbe` grep → hook'lar yerinde.
7. `MainTabView.swift` diff'i yalnız `checkEarlySupporterWelcome` gövdesi +
   yeni private helper. Kök `body` / overlay hiyerarşisi / `AchievementCTA`
   **temassız**.
8. `grep -c "repeatForever"` diff'te **0**.
9. `ZeroLaw` / `max(1, remainingSec)` → VerifyEmail sayacı asla `00:00` basmaz.
10. Xcode build **exit 0** (yeni dosyalar auto-sync target'a girer; "Cannot find
    in scope" görülürse clean build — index lag).

**Anchor benzersizliği (bu belgeyi yazarken Read ile doğrulandı):**
her §2 anchor'ı kendi dosyasında **tek geçiş**. Land sırasında `grep -c` ile
tekrar teyit edilir (dosya bu belgeden sonra değişmiş olabilir).

---

## 5. Sim test adımları

**A — Yeni kullanıcı, email yolu (zincirin tamamı):**
1. Uygulamayı sil, kur. Onboarding'i bitir → **AuthOptions**: eyebrow `THE THRESHOLD`
   görünür; 3 panel kaydır → alt satır her panelde **değişir** (fade), 3. panelde
   "Nothing is bought that isn't earned."
2. Register → **CreateAccount**: `JOIN THE HIGHWAY` aynen; alt cümle "Every name
   here was typed, not wished."; placeholder **"Email address"**.
   Geçersiz email ("abc") gir → buton **soluk ve basılmaz**.
3. Geçerli email + **hızlı çift tap** → başlık "Sending code…", VerifyEmail'e
   **yalnız bir kez** push edilir (stack'te tek kopya).
4. **VerifyEmail**: `THE FIRST PROOF` + `THE FIRST POSITION` bandı + "Waiting is
   not nothing." Sayaç `00:59 → 00:01` (asla `00:00`).
5. **Yanlış kod** (0000) gir → kutular kırmızı **ve** altta amber/error
   `AuthGuardLine` mesajı; warning haptic. Bir hane sil → bant **kaybolur**.
6. Sayaç bitince Resend → **uçak modu** aç, Resend → sayaç **kilitlenmez**, bant
   sebebi yazar. Uçak modu kapat, Resend → sayaç 60'a döner.
7. Doğru kod → success SFX + "Create your account" → **CreateName**:
   `THE NAME YOU CARRY`, klavye 0.35s sonra **kendiliğinden** açılır, geri oku
   **çalışır** (pop). Yalnız boşluk (`"   "`) yaz → buton **basılmaz**.
8. **CreateUsername**: `THE NAME THEY WILL SAY` + "This is the name the
   leaderboard will carry." 3 harf yaz → "Six characters or more." (amber),
   Continue kapalı. Var olan bir username yaz → **fault** "Username already taken".
   Uçak modu + Continue → **guidance** "Couldn't reach the registry." (yalan yok).
   Uygun username → yeşil "Available" **spring pop ile belirir** + `.select` sesi.
9. **CreatePassword**: `THE KEY IS YOURS ALONE` + `FORGE YOUR KEY`; 7 karakter
   yaz → "At least 8 characters." **gri**; 8. karakterde **yeşile döner**.
10. **AvatarSelection**: `THE FACE YOU WEAR`; grid yüklenirken `SUMMONING FACES`.
    Hiçbir şey seçmeden "Choose Avatar" → **basılmaz**. **"Later"** → StartView'a
    **ilerler** (geri gitmez), avatar fallback `human_1`.
11. **StartView**: `WELCOME TO CRYPTOHIGHWAY` + başlık iki satır (username alt
    satırda) + "Nothing here is real money. / Everything here is earned."
    Doğum tarihi 16 yaş → buton gri. 18 yaş → **çift tap** → `ReaderLoadingView`
    perdesi + `FORGING YOUR RECORD`; ikinci tap **hiçbir şey yapmaz**; tek hesap,
    **hata alert'i YOK**; `.success + .heavy` doğuş imzası duyulur.

**B — Watchdog (D-15):** Adım 11'de Start'a basar basmaz **uçak modu**. 12 saniye
sonra perde iner + "Your account was created but the session didn't open." alert'i.
_(Kilitli kalmaz — bu testin tek amacı budur.)_

**C — Geri dönen kullanıcı (SignIn + D-1 + D-3):**
1. AuthOptions → Sign in: zemin **artık düz değil** (`THE HIGHWAY REMEMBERS YOU`).
   Email alanına dokun → klavyede `@` **var**.
2. **Doğrulanmamış** bir hesapla giriş → VerifyEmail'e geçer **ve mail gerçekten
   gelir** (D-1). Sayaç boş kutuya bakmıyor.
3. Doğrulanmış hesapla giriş → buton yerinde `THE GATE IS OPENING`; bu pencerede
   tekrar tap **imkânsız** (D-3).
4. Doktrin kuşanmış hesapla giriş → **input focus stroke'u doktrin rengiyle
   yanar** (BUSHIDO altın / TEMPEST cyan / TETSU turuncu), zemin
   `DoctrineAtmosphere`'e döner.

**D — İlk 60 saniye (FAZ 1B):**
1. Early-supporter hesabıyla ilk giriş → Disclaimer kapanınca **EARLY SUPPORTER**
   massive pop; 2.2s sonra **1x / KEYBOARD EQUIPPED** medium pop. İki pop
   **üst üste binmez**. Uygulamayı yeniden aç → pop **tekrar etmez**.
2. Terminal → CryptoMarket → klavyesiz bir pair'de LONG'a bas →
   **guard-toast** "The road starts at 1x" + warning haptic (sessiz ölü tap yok).
   Kart başlığı da "The road starts at 1x", altındaki leverage cümlesi aynen.
3. LFA coachmark 1. adım → metinde `+1`/`+3` **yok**; "Ask how, then ask again."
   Adım sayacı mono/tracked, doktrin accent'inde; noktalar adım değişiminde kayar.
   Cihaz dilini TR yap → aynı metinlerin Türkçesi (EN'e düşmüyor).

---

## 6. Kapsam dışı

**Dokunulmayanlar (doğrulandı, bilinçli):**
- `SessionManager` — phase machine, `reload`/`signOut` kararları,
  `checkBackendUser`, `completeSignupFlow` gövdesi. (2026-07-31 oturum-koruma
  fix'i korunur.)
- `AuthViewModel` / `AuthService` **tüm imzalar**; `handleGoogleSignIn` /
  `handleAppleSignIn` üçlü closure sözleşmesi ve **akış sırası**.
- `CreateAccount` kafesi (satır 33-49), alert bloğu (149-158),
  `JOIN THE HIGHWAY` eyebrow'u.
- `StartView` `WELCOME TO CRYPTOHIGHWAY` eyebrow'u + `.success/.heavy` doğuş
  imzası + `welcomeText` / `termsAndPrivacyText` parse yolları.
- `-fbCustomToken` / `-uiProbe` DEBUG launch-arg hook'ları.
- MainTabView kök/overlay hiyerarşisi; `AchievementCTA` enum'u.
- `GlobalLoadingOverlayHost` / `router.isLoadingDestination` deseni
  (navigation race fix'i) — T13 perdesi **yerel** `@State` + `ZStack`.
- LFA sayısal mekanikleri (combo/drop/tier/quantum/pasif) — LOCKED.
  `startIfNeeded` akışı, `welcomeCarouselBlocking` döngüsü, adım/anchor sırası.
- Onboarding (5 sayfa) ve WelcomeCarousel — bugün zaten güçlü; bu turda temassız.
- ForgotPassword zinciri (4 ekran) — aynı `ThresholdBackdrop`/`AuthGuardLine`
  reçetesi uygulanabilir ama **bu turda kapsam dışı**; giriş zincirinin ana
  gövdesi önce oturur.

**Bilinçli olarak YAPILMAYANLAR:**
- Yeni pop/kutlama sistemi icat edilmedi — `RealizePop` kanonik, `AuthGuardLine`
  guard dilidir (ikisi ayrı ve ikisi de mevcut gramerdir).
- Efor sayacı olarak "0/6" tipi rakam kullanılmadı (ZERO LAW).
- Auth ağacından `.showInAppToast` post edilmedi (garantili no-op).
- Didaktik metin duvarı eklenmedi: her ekrana **en fazla tek** cümle, ve o cümle
  öğretmiyor — yaşananı isimlendiriyor.

---

## 7. The Reader'a sorulacaklar

1. **Coachmark'tan sayıların kalkması (T17).** 6. Kural performans **sırasında**
   sayı yasaklıyor; coachmark performanstan hemen önce görünüyor. `+1 combo` /
   `+3` mekanik bilgisi tamamen kalksın mı (önerilen), yoksa "Skor & Drop"
   adımına (koşu **sonrası** okunan yüzey) mı taşınsın?
2. **Erken destekçi hediyesinin ağırlığı (T15).** `EARLY SUPPORTER` `.massive`
   seviyesinde mi kutlanmalı, yoksa `.strong` mu? Massive, worn'lu oyuncuda
   finisher + unvan damgası çiziyor; ilk 60 saniyede oyuncunun henüz kuşanmış
   doktrini olmadığı için nötr kalıyor — ama ileride tekrar-gösterim olursa
   ölçek büyüyor.
3. **"Skip" → "Later" (T12).** Erteleme dili doktrinle uyumlu mu, yoksa
   "vazgeçme yok" ilkesi gereği başka bir kelime mi olmalı ("Not yet" ZERO LAW
   sözlüğünde zaten var)?
4. **`start_description` (T13c).** "Nothing here is real money. / Everything here
   is earned." — hesabın doğduğu ekranın son sözü bu mu olsun, yoksa doğuş anı
   compliance yerine **doktrin** cümlesi mi taşımalı ("It is going to hurt
   more.")? Compliance cümlesi AuthOptions 3. panelde zaten var.
5. **D-2'nin fazı (T18).** Unverified-mevcut-hesap çıkmaz sokağı bugün canlı bir
   kayıp; FAZ 2'ye bırakıldı çünkü akış sırasına dokunan tek dokunuş o. FAZ 1 ile
   **aynı oturumda** land edilsin mi?
6. **ForgotPassword zinciri.** 4 ekran daha aynı reçeteyi bekliyor (bu turda
   kapsam dışı). Sıradaki tur o mu, yoksa Onboarding→AuthOptions arası
   anlatı köprüsü mü?
