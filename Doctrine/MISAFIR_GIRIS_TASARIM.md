# MİSAFİR GİRİŞİ — UYGULAMA TASARIMI

**Tarih:** 2026-08-05
**Durum:** Karar verildi (The Reader), uygulama bekliyor.
**Kapsam:** Kayıtsız giriş + otomatik kod adı + isim töreni + e-posta bağlama + satın alma kapısı + ödül kapısı.
**Depolar:** iOS `/Users/ustareader/Documents/CryptoHighwayIOS` · Backend `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer`

Bu belge üç bağımsız keşfin bulgularının hakem kararıdır. Her iddia `DOSYA:SATIR` ile bağlıdır.
Kanıtlanmamış her şey **[doğrulanamadı]** etiketiyle işaretlenmiştir; o maddeler uygulama öncesi
tek tek doğrulanmadan koda dönüşmez.

---

## 0. HAKEM KARARLARI (tartışma kapandı)

Üç keşif birbiriyle çelişmedi; ama üç yerde **seçenek** bıraktı. Hakem kararları:

| # | Konu | Seçenekler | KARAR | Gerekçe (kanıt) |
|---|---|---|---|---|
| K1 | Misafirin e-postası | (a) `email` nullable migration (b) `guest+uid@...` placeholder | **(a) nullable** | Placeholder seçilirse `tryGrantEarlyUserReward` tek koruması olan `if (!user?.email) return` (early-user-reward.service.ts:53-56) delinir ve 10.000 GENERAL kontenjanı misafirlerce yakılır (early-user-reward.service.ts:34, 101-104). Nullable'da misafir bu satırda kendiliğinden elenir. |
| K2 | Misafir tespiti | (a) `provider === 'anonymous'` (b) `email === null` (c) yeni `isGuest` kolonu | **(c) `isGuest`** | `provider` token'daki `firebase.sign_in_provider`'dan geliyor (user.mapper.ts:39); anonim token'ın bu alandaki tam değeri kodla kanıtlanamadı **[doğrulanamadı]**. `email === null` ise gelecekte "e-postasız Apple bağlama" senaryosunda yanlış cevap verir. Tek, açık, index'lenebilir bir bayrak kapıların tek okuma noktası olur. |
| K3 | Misafir kaydı hangi uçtan | (a) mevcut `POST /users` genişletilir (b) yeni `POST /users/guest` | **(b) yeni uç** | `POST /users` bugün `createUserSchema` ile validate ediliyor (user.route.ts:76) ve `username` zorunlu; mevcut kayıt hunisi bu sözleşmeye dayanıyor. Ayrı uç = mevcut kullanıcı akışında **sıfır** değişiklik (bkz. §4). |

Ek olarak üç sabit karar:

- **K4 — Kod adını SUNUCU üretir.** Benzersizliğin tek gerçek garantisi `username @unique`
  (schema.prisma:70) + P2002 → 409 zinciri (problems.ts:53-55). İstemci üretirse çakışmada
  kullanıcıya hata gösterilir; "sıfır sürtünme" kararı çöker.
- **K5 — iOS'ta yeni `Phase` case AÇILMAZ.** Ayırt edici zaten `.signedIn(user:)` payload'ının
  içinde: `User.isAnonymous`. Yeni case eklenirse derleyici yalnız AppCoordinator.swift:80-119
  switch'ini kırar; StartView.swift:320'deki `if case .signedIn` **sessizce false** döner ve
  misafir 15 sn sonra sahte `auth.fault.accountCreatedNotOpened` hatası görür (StartView.swift:324).
- **K6 — "Doğrulanmış e-posta" kapısı Faz 1'de `isVerified` alanına DAYANDIRILMAZ.** Bugün bu alan
  yanlış yazılıyor: `createUserHandler` önce Firebase'i günceller (user.controller.ts:34), sonra
  mapper **zaten çözülmüş eski** token'ı okur (user.mapper.ts:44) → kayıtlı kullanıcılarda bile
  `isVerified=false`. OTP onayında da DB'ye yazılmıyor (auth.controller.ts:116-132; satır 74'teki
  yorum gerçeği anlatmıyor). Faz 1 kapısı `isGuest === false`; `isVerified` kapısı ancak link ucu
  bu alanı doğru yazmaya başladıktan ve mevcut kullanıcılar backfill edildikten SONRA açılabilir.

---

## 1. UÇTAN UCA AKIŞ

### Adım 1 — İlk açılış
Bugün: `RootView.swift:17` → `hasSeenOnboarding` true ise `AuthOptions()`, değilse `Onboarding`.
**Değişiklik: YOK.** Misafir eylemi Onboarding'i atlamaz; zincir korunur.

> Not: `welcomeCarouselPending` YALNIZ Onboarding'in `onFinished` dalında yazılıyor
> (RootView.swift:25). Misafir bu daldan geçtiği için karşılama karuseli ve ilk-oturum LFA inişi
> (MainTabView.swift:675-676) misafirde de tetiklenir. İleride Onboarding atlanırsa bu iki şey
> yapısal olarak kaybolur — atlamayın.

### Adım 2 — Yaş onayı (girişten ÖNCE)
Bugün 17+ kapısı huninin **son** adımında: `StartView.swift:83-108` (`isOldEnough = age >= 17`,
depolama `AuthFlowRouter.swift:11`). Misafirde ondan sonra ekran yok; kapı öne alınmalı.
Sunucu bunu zaten bağımsız zorluyor: birthDate yoksa 400, 17'den küçükse 403
(user.mapper.ts:22-33). Yani `birthDate`, misafir kaydının oluşturulduğu ANDA elde olmalı.

**Değişen dosyalar:**
- **YENİ** `CryptoHighway/View/Auth/AgeGateField.swift` — `StartView.swift:83-108` bloğunun
  birebir taşınmış hâli (DatePicker + `age >= 17` + hata metni).
- `CryptoHighway/View/Auth/CreateAccount/StartView.swift` — kendi bloğu yerine `AgeGateField`
  kullanır. Davranış aynı kalır. (Kopyala-yapıştır YASAK: iki ayrı 17 eşiği sessiz uyum hatasıdır;
  bugün kod tabanında `age >= 17` tek geçiş — StartView.swift:97-100.)
- **YENİ** `CryptoHighway/View/Auth/GuestEntryView.swift` — hesapsız tek ekran: doktrin cümlesi +
  `AgeGateField` + "Yola çık" butonu + "Misafir ilerlemesi bu cihaza bağlıdır" dürüst uyarısı
  (kanıt: AppDelegate.swift:29 + 156-168 ilk-açılış signOut'u, bkz. §6-R7).

### Adım 3 — Misafir girişi
Sıra **sözleşmedir**:
1. `Auth.auth().signInAnonymously()` → anonim Firebase oturumu (uid doğar).
2. `POST /users/guest` (`{ platform: "IOS", birthDate }`) → sunucu kod adını üretir, satırı açar.
3. Cevap 201 → `SessionManager.refresh()` → `evaluate` → `.signedIn(user:)` → `AppCoordinator`
   `startPrefetchingData()` (AppCoordinator.swift:116-118) → `startMainFlow()`.

Neden bu sıra: `checkBackendUser` backend kaydı yoksa `.notFound` döndürür ve faz `.signingUp`'a
düşer (SessionManager.swift:246, 392-399) → AppCoordinator kullanıcıyı AuthOptions'a atar. Kayıt
ANINDA açılmalı. Ayrıca prefetch (`AppCoordinator.swift:206 authVM.getAuthUser`) backend kaydı
hazır değilken koşarsa 403 alır.

**Değişen dosyalar:**
- iOS: **YENİ** `CryptoHighway/Service/GuestSession.swift` (anonim giriş + guest bootstrap çağrısı
  + tek-uçuş kilidi), `CryptoHighway/View/Auth/AuthOptions.swift:162-183` (üçüncü eylem),
  `CryptoHighway/Service/SessionManager.swift:227-265` (anonim dal), yeni endpoint için
  repository/servis katmanı (mevcut `APIClient` deseni).
- Backend: **YENİ** `POST /users/guest` (§2.1).

### Adım 4 — Oyun
Misafir tam oyuncudur: `createUser` içinde `assignRole({roleName:'USER'})` (user.service.ts:33) ve
`createMemoryCore` (user.service.ts:34) misafir yolunda da çalışır. LFA, Terminal, Caravan vitrini
— hepsi açık. **LFA mekaniklerine tek satır dokunulmaz.**

Kapalı olan yalnız iki şey (§2.4, §2.5): **gerçek para satın alma** ve **ödül talebi/dağıtımı**.

### Adım 5 — İlk gerçek zincir
Sunucu iki tanıktan birini kabul eder:

- **(a) İlk Omegatsu.** Tamamlanma `lfa.socket.ts:80-108` gecikmeli dalında kesinleşir; kalıcı
  tanık ALL_TIME `LfaLeaderboard` satırıdır (lfa.socket.ts:130-143 → leaderboard.handler.ts:283-296).
  Uyarı: BullMQ ile **asenkron** yazılır; tören anında henüz yazılmamış olabilir.
  Ek uyarı: anti-cheat flag'li kullanıcıda bu yol HİÇ doğmaz (lfa.socket.ts:114-131) — bu yüzden
  (b) yedek değil, **eşdeğer** yoldur.
- **(b) İlk MANUEL kapatılan pozisyon.** `closeActiveMission` tek transaction'da `status: CLOSED`
  yazar (activeMission.service.ts:270-352). Ölçüt `isMovementCloseReason(closeReason)` = MANUAL
  (activeMission.service.ts:417-425) olmalı; aksi hâlde likidasyonla açılan bir tören
  "bir tane yaptın" cümlesini yalanlar (aynı fonksiyonu watcher ve worker da çağırıyor:
  liquidation.watcher.ts:244, workers/activeMission.worker.ts:416).

**KULLANILMAYACAK sayaçlar:** `totalExecutions` / `currentChainCount`. `ensureDailyStreak` her
authlı REST isteğinde (auth.ts:86) ve her WS bağlantısında (wssOnline.ts:109)
`recordActivity(userId,'EXECUTE',0)` çağırıyor (mission.progress.service.ts:143-152, 175) → yeni
kullanıcı hiç Omegatsu yapmadan `currentChainCount=1` olur. Bu alanlarla kurulan tören oyuna girer
girmez patlar.

### Adım 6 — İsim töreni
- **Uygunluk** sunucudan okunur: `GET /users/me/identity-claim` (§2.3). İstemci hesaplamaz.
  Desen birebir Daily Return'den: flag kapalıyken `{ available:false }`, talep uygun değilse 403
  `NOT_AVAILABLE` (daily-return.service.ts:55-60, 105, 128-130; daily-return.route.ts:13-14).
- **İlan** mevcut kutlama host'una route edilir: `AchievementCelebrationHost`
  (AchievementCelebrationOverlay.swift:87-135) — Omegatsu erteleme, `lfaStore.omegatsuResult`
  gating, ses ve `worn.sting` orada hazır. Yeni host açmak bu üç ekseni sıfırdan yazmaktır (kural
  ihlali).
- **Metin girişi ilan host'una KONULAMAZ:** payload 3.5 sn (milestone 5 sn) sonra kendini kapatır
  ve hem backdrop hem içerik VStack'i `onTapGesture { onDismiss() }` taşır
  (AchievementCelebrationOverlay.swift:179-186, 254-263, 437-441) → klavye açılınca ilk dokunuş
  töreni kapatır. Ayrıca kök overlay katmanı `MainTabView.swift:405` `.ignoresSafeArea(.keyboard)`
  ile işaretli; oradaki bir TextField klavyenin altında kalır.
- **Doğru desen:** CONTINUE → `AchievementCTA` (AchievementCelebrationOverlay.swift:23-29, 397-412)
  → `MainTabView.swift:426-447` route → **ayrı `.sheet(item:)`**. Sheet deseni NewTerminalView'den
  kopyalanır (NewTerminalView.swift:325-400, özellikle 361 ve 394-395: zincirlenmiş
  `.sheet(isPresented:)` gerçek cihazda sessizce sunumu iptal ediyor) ve
  `CelebrationExclusion.modalSheetActive` yazılır.
- **Sheet içeriği sıfırdan yazılmaz:** canlı filtre + Available/Taken/ağ-hatası üç durumu
  `CreateUsername.swift:51-88, 91-122`; focus zamanlaması ve tap-to-hide `CreateName.swift:95-112`;
  detent/drag-indicator `TpSlSheet.swift:29-31, 187-188`.
- **Yarıda kalırsa:** `FounderPeakCardHost.swift:40-90` deseni — retryBudget + `quietForAutoPresent`
  bekleme + LFA tabındayken sunum yok + tek-atım bayrağı YALNIZ fiilen sunulunca yakılır (satır 82).
- **Hak nerede tutulur:** SUNUCUDA (`identityNamedAt`). AppStorage tek-atım bayrakları bu iş için
  yanlış saklama yeridir (WelcomeCarouselHost.swift:27-28, FounderPeakCardHost.swift:43, 82):
  misafir → bağlama → yeni cihaz yolunda sıfırlanır, oyuncu ya hakkını kaybeder ya ikinci kez
  bedava isim alır.

### Adım 7 — E-posta / Apple ile bağlama
**Sıra sözleşmedir — bozulursa oyuncu oyunun ortasında AuthOptions'a fırlar:**

1. iOS: `SessionManager.isLinking = true` (yeni, `private`; `evaluate` başında erken dönüş —
   mevcut `.signingUp` erken dönüşünün aynısı, SessionManager.swift:215-218).
2. `linkWithCredential` → Firebase uid **korunur** (bu yüzden `AuthRepository.userCache`
   uid-anahtarlı önbelleği ve tüm bearer-token yolu bozulmaz — AuthRepository.swift:25, 34-38;
   `invalidateAll()` gerekmez, `forceRefresh: true` yeterli).
3. OTP gönder → onayla. Sunucu `type: 'signup'` dalında Firebase bayrağını çevirir
   (auth.controller.ts:116-120).
4. `POST /users/me/link` (§2.2) → DB satırına `email`, `identities`, `provider`, `isVerified`,
   `isGuest=false`, `linkedAt` yazılır.
5. `SessionManager.isLinking = false` → `refresh()`.

**Neden:** `finish` satır 238 HEM Firebase `u.isEmailVerified` HEM yerel `VerificationStore`
istiyor; `linkWithCredential` anında bayrak hâlâ false. Araya giren herhangi bir `evaluate`
(auth listener, arka plandan dönüş) `.needsEmailVerify` üretir → AppCoordinator.swift:112-115
`startAuthFlow()` → pencere takası (AppCoordinator.swift:296-304).

**Değişen dosyalar:** **YENİ** `CryptoHighway/View/Auth/LinkAccountSheet.swift`,
`SessionManager.swift` (isLinking kilidi), `AuthViewModel` (link çağrıları),
`AccountInfo.swift:28-45` (bağlama girişi; bugün username salt-okunur `Text`, yanındaki avatar
sheet'i birebir örnek desen — AvatarUpdateView.swift:153).

### Adım 8 — Satın alma
Kapı **tek noktada**: `IAPManager.purchase(_:)` — altı gerçek-para yolunun hepsi buradan geçiyor
(IAPManager.swift:73; çağıranlar: PurchaseScreen.swift:411, PurchaseScreen.swift:1669,
CaravanViewModel.swift:138, CaravanTopupsViewModel.swift:150, FounderOfferViewModel.swift:154,
LiveEventDetailView.swift:320).

- Kapı `product.purchase()` çağrısından (IAPManager.swift:74) **ÖNCE** ve **`throw` ile** kurulur:
  `StoreError`'a yeni case (IAPManager.swift:259-261). **`nil` dönmek YASAK** — nil "kullanıcı
  iptal etti" demek (IAPManager.swift:83-85) ve çağıranlar onu sessizce yutuyor
  (PurchaseScreen.swift:412-413) → oyuncu Satın Al'a basar, hiçbir şey olmaz.
- **Kurtarma yolu ASLA gate'lenmez:** `newTransactionListenerTask` (IAPManager.swift:116-122),
  `processUnfinishedTransactions` (126-130), `restorePurchases` (134-144) → `handleIncoming` (148)
  → `notifyBackend` (218). Bunlar parası ALINMIŞ ürünü teslim ediyor.
- **Navigasyon katmanında gate YASAK:** `pushPurchase(tab:)`'ın 16 çağıranı var
  (MainFlowRouter.swift:320-323) ve Caravan/Founder/Event yolları PurchaseScreen'den hiç geçmiyor.
  Misafir vitrini GÖRMELİ (dönüşüm), yalnız ödeme anında bağlanmalı.
- Sunucu ikinci savunmadır (§2.4), birinci değil: sunucu kapısı tek başına kalırsa StoreKit parayı
  alır, backend 403 döner → "para alındı, ürün verilmedi".

---

## 2. SUNUCU DEĞİŞİKLİKLERİ

### 2.0 Şema + migration (tek migration)

```prisma
model User {
  ...
  email           String?   @unique   // DEĞİŞTİ: NOT NULL → nullable
  isGuest         Boolean   @default(false)   // YENİ
  linkedAt        DateTime?                    // YENİ (huni ölçümü)
  identityNamedAt DateTime?                    // YENİ (isim hakkı — cihazdan bağımsız)
  renameCount     Int       @default(0)        // YENİ (bedel basamağı)
  ...
  @@index([isGuest])                           // YENİ (kapı + budama sorguları)
}
```

**Neden nullable email:** K1. Postgres'te unique index birden çok NULL'a izin verir, yani misafirler
çakışmaz.

**Backfill (aynı migration içinde, ZORUNLU):**
```sql
UPDATE "User" SET "identityNamedAt" = "createdAt" WHERE "identityNamedAt" IS NULL;
```
Gerekçe: mevcut kullanıcılar ismini kayıt hunisinde zaten seçti (CreateUsername.swift). Bu satır
olmazsa bugünkü tüm kullanıcılara ikinci bir "bedava isim" hakkı doğar.

`isGuest` default `false` → mevcut herkes "bağlı" sayılır → §2.4/§2.5 kapıları onlara kapanmaz.

**Derleyici etkisi (`email: string | null`):** `tsc` tüm noktaları gösterir. Bilinen okuma yerleri:
user.mapper.ts:38, user.service.ts:168 (log), user.service.ts:269-275 (`existsByEmail`),
early-user-reward.service.ts:51-57 (zaten `if (!user?.email) return` ile korumalı),
refund.service.ts:364, 390 (select), user-subscription.service.ts:24, 38 (arama filtresi — NULL
satır `contains` ile eşleşmez, doğru davranış), seed/start.ts:171, 187 ve
seed/grant-multiplier.seed.ts:21-26 (gerçek e-postalar, etkilenmez).

### 2.1 `POST /users/guest` (YENİ)

Mount: `user.route.ts`, `authenticator` arkasında (app.ts:174 → 176). `requirePermission` YOK —
mevcut `POST /` de taşımıyor (user.route.ts:76). Rota `/:id` kalıplarından ÖNCE kaydedilmeli.

Girdi: `{ platform: 'IOS'|'ANDROID'|'WEB', birthDate }` (yeni `createGuestUserSchema`;
`createUserSchema`'ya DOKUNULMAZ).

Akış:
1. `GUEST_ENABLED` flag'i kapalıysa → 403 `GUEST_DISABLED` (§5).
2. Token'da `email` VARSA → 400 (`bu uç yalnız anonim oturum içindir`). Anonim değilse misafir
   satırı açılmaz.
3. Yaş kapısı: `user.mapper.ts:22-33`'teki blok paylaşılan `assertAdult(birthDate)` yardımcısına
   çıkarılır ve **her iki uç** onu çağırır (tek eşik kuralı).
4. Kod adı üretimi (§2.6) + `username @unique` P2002 → yeniden dene (max N, örn. 5).
5. `createGuestUser` — `createUser` (user.service.ts:22-40) gövdesinin aynısı:
   `assignRole('USER')` + `createMemoryCore`, ek olarak:
   `email: null`, `isGuest: true`, `identities: { anonymous: [uid] }` (anonim token'da
   `firebase.identities` boş nesnedir → bugünkü fallback `{ email: [email] }` — user.mapper.ts:15-19 —
   misafirde anlamsız olurdu), `isVerified: false`, `provider: user.firebase.sign_in_provider`.
6. **Reward kapısı:** `sendRewardEvent({type:'USER_CREATED'})` misafirde de atılır, ama
   `handleUserCreated` (reward.service.ts:260-265) başında `isGuest` okunur:
   - `createUserRewardCampaignForUser` → **çalışır** (kontenjan tüketmez **[doğrulanamadı:
     campaign/reward.campaign.service.ts içeriği okunmadı — land öncesi doğrula]**)
   - `checkAndGrantFirstNUsersReward` → **ATLANIR** (reward.service.ts:38-73; e-postaya hiç bakmaz,
     slot'u atomik tüketir ve **geri almaz** — satır 86-89'daki yorum bunu açıkça söylüyor)
   - `tryGrantEarlyUserReward` → **ATLANIR** (email null olduğu için zaten satır 53'te dönerdi;
     açık atlama niyeti belgeler)

> Not: `createUserCommandSchema` runtime'da **hiç çağrılmıyor** (user.service.ts:5, 22-31 —
> yalnız `updateUserCommandSchema` import edilip satır 141'de kullanılıyor). Misafir alanlarında
> tek gerçek koruma DB constraint'leri ve mapper'dır; şemaya güvenilmez.

### 2.2 `POST /users/me/link` (YENİ)

**Bugün bu alanları yazan TEK BİR SATIR YOK.** `prisma.user.update`'in dört çağrı yeri:
user.service.ts:95 (lastLoginAt), user.service.ts:151 (avatarUrl/name/roles),
showcase.service.ts:81, refund.service.ts:477 (isSuspended). `email`/`isVerified`/`provider`/
`identities` yalnız yaratılışta yazılıyor.

Akış (gövdesiz; her şey **token'dan** okunur):
1. Token'da `email` yoksa → 400 (`link için doğrulanmış oturum gerekir`).
2. **Atomik geçiş** — çift ödül ve çift huni-olayını yapısal olarak imkânsız kılar:
   ```ts
   const res = await tx.user.updateMany({
     where: { id: uid, isGuest: true },
     data: { email, identities, provider, isVerified: token.email_verified === true,
             isGuest: false, linkedAt: new Date() },
   });
   // res.count === 1 → ilk ve tek geçiş; ancak burada reward event atılır
   ```
3. `res.count === 1` ise `handleGuestLinked(userId)` → yaratılışta atlanan iki kontenjan yolu
   (`checkAndGrantFirstNUsersReward` + `tryGrantEarlyUserReward`) **tam burada** çağrılır.
   `tryGrantEarlyUserReward` idempotent (early-user-reward.service.ts:66-94 self-heal yolu);
   `checkAndGrantFirstNUsersReward` ikinci çağrıda ödülü tekrarlamaz ama **slot'u yakar**
   (reward.service.ts:74-90) → bu yüzden `updateMany` sayacı tek geçiş garantisi vermeli.
4. E-posta başka satırda ise: `email @unique` (schema.prisma:71) P2002 → `prismaProblems`
   → 409 `entityAlreadyExists` (problems.ts:53-55). **Ürün kararı: 409 + net mesaj.** Misafir
   ilerlemesini eski hesaba birleştirme (merge) kodu YOKTUR ve ekonomi ledger'ı düşünüldüğünde ayrı
   bir iştir; Faz 1'de yapılmaz. `existsByEmail` (user.service.ts:269-275) ile ön-kontrol yapılıp
   kullanıcıya erken ve anlaşılır mesaj verilir.
5. Aynı uç `isVerified`'i **canlı token claim'inden** yazar → K6'daki bozukluğun onarımı bu uçtan
   başlar.

### 2.3 İsim töreni uçları (YENİ)

`GET /users/me/identity-claim` →
```json
{ "enabled": true, "eligible": true, "reason": "OMEGATSU|POSITION|null",
  "hasNamed": false, "renameCount": 0, "renameCost": { "currency": "GOLD", "amount": 0 } }
```
Flag kapalıyken `{ enabled: false }` (daily-return.service.ts:55-60 deseni; sıfır bilgi sızıntısı).

`POST /users/me/identity-claim` `{ username }` →
1. `IDENTITY_CLAIM_ENABLED` kapalı → 403 `NOT_AVAILABLE`.
2. `identityNamedAt === null` ise: uygunluk (§1 Adım 5) sunucuda doğrulanır, aksi hâlde 403.
   Bedel **0** (ilk isim bedava ama kazanılmış).
3. `identityNamedAt !== null` ise: bedel alınır (§2.7).
4. Doğrulama: **ortak** `USERNAME_RULE` sabiti — bugün regex iki yerde kopyalı
   (user.schema.ts:6-13 ve 32-39). Tören kendi kuralını uydurmaz.
5. **`isProfane` burada devreye alınır.** Bugün `profane.ts:9-11` tanımlı ama `grep -rn 'isProfane' src`
   yalnız tanım satırını döndürüyor — **ölü kod**. Global leaderboard `username` döndürdüğü için
   (leaderboard.service.ts:142) bu bir App Store UGC riskidir. Sözlük yalnız `'en'` yüklü
   (profane.ts:4) → Türkçe liste eklenmeli.
6. Rezerve önek reddi: `BOT_ID_PREFIX` (bot.identity.ts:31).
7. Yazma: `prisma.user.update({ username, identityNamedAt, renameCount: { increment } })`;
   P2002 → 409 (yarışın asıl savunması ön-kontrol değil, DB kısıtıdır).
8. **Rate limit:** global limit dakikada 300 (app.ts:134) — bir kullanıcı dakikada yüzlerce isim
   deneyip kullanıcı-adı uzayını tarayabilir. `analytics.route.ts:41-45`'teki uid-anahtarlı
   `ingestLimiter` deseni kopyalanır (örn. 10/saat). "İlk bedava isim" tekliği rate limit'le değil,
   `identityNamedAt` ile kilitlenir.

**Ayrıca:** `POST /auth/check-username` bugün yaratılıştan DAHA GEVŞEK — `min(3).max(32)`, regex YOK
(auth.schema.ts:29-33) ve authenticator'dan önce mount edildiği için public (app.ts:138 < 174).
Yaratılış ise `^[a-zA-Z][a-zA-Z0-9_.]*$` + max 30 dayatıyor (user.schema.ts:6-13). Bu uyumsuzluğun
yol açtığı kalıcı hesap kilidi CreateUsername.swift:52-64'te belgeli. **Karar: check-username aynı
`USERNAME_RULE` sabitine bağlanır.** Bu, tören ucunu ve kayıt hunisini aynı anda onarır.

### 2.4 Satın alma kapısı (sunucu — ikinci savunma)

`assertLinkedAccount(userId)` (403, `ACCOUNT_LINK_REQUIRED`) üç boğaz noktasının **hemen ardına**:
- `purchase.service.ts:68` — `ensurePermission('purchase/CREATE', ...)` sonrası
- `subscription-purchase.service.ts:22-28` — `ensurePermission` + `ctx.userId` sonrası
- `subscription-restore.service.ts:47` civarı — restore yolu da kapanmalı

**Route'a KONMAZ:** iş mantığı serviste; controller yalnız `req.user?.uid`'i gövdeye enjekte ediyor
(purchase.controller.ts:11).
**Rol tabanlı KURULAMAZ:** misafir de `USER` rolü alıyor (user.service.ts:33) → izin sisteminde
kayıtlı kullanıcıdan ayırt edilemez.
**Apple S2S / webhook yollarına KONMAZ** (app.ts:155-161 public router'lar): oraya konursa parası
alınmış ürünün teslimi engellenir.

### 2.5 Ödül kapısı — iki ayrı uygulama

**(A) ÇEKEN yollar** (kullanıcı isteğiyle): kapı servis fonksiyonunun İLK satırına, flag
kontrolünün yanına:
- `daily-return.service.ts:128` (`isDailyEnabled` yanına)
- `season.service.ts:265` ve `:337`
- quest claim (`quest.route.ts:28` → `claimQuest`)

**(B) İTEN yollar** (sunucu dağıtımı): kapı **dağıtım listesinin filtresine**. Üç yerde de aynı
desen zaten var — bot kümesi alınıp `withoutBots(...)` ile süzülüyor ve **rank'ler yeniden
hesaplanıyor** ("bot sıra da işgal etmemeli" — leaderboard.reward.service.ts:274-276):
- `events.service.ts:330-346` (`userId: { notIn: ... }` filtresi `take: maxRank`'ten ÖNCE, satır 339-344)
- `leaderboard.reward.service.ts:273-288`
- `workers/lfa-leaderboard-reward.worker.ts:112-127`

**Üçü de ayrı ayrı değişmeli** — ortak yardımcı yok. Bu işte ortak yardımcı **yazılmalı**:
`getExcludedRewardUserIds()` = bot kümesi (bot.identity.ts:47) ∪ `isGuest: true` kümesi. Biri
unutulursa o leaderboard'da misafir ödül alır ve gerçek oyuncunun rank'ini aşağı iter.

### 2.6 Kod adı üreteci (YENİ, sunucu)

Repoda ne backend'de ne iOS'ta rastgele isim üreteci / kelime havuzu VAR (bot.identity.ts:31
yalnız `BOT_ID_PREFIX`). Sıfırdan kurulacak; tonun tek meşru kaynağı mevcut kimlik sözlüğüdür:
BUSHIDO/TEMPEST/TETSU setleri ve unvanlar ("STILL HAND", "STORMBORN", "UNBROKEN")
(SetCompletionHost.swift:20-60).

**Üç kuralın kesişimi zorunlu** (en dar olan kazanır):
| Kural | Kaynak |
|---|---|
| harfle başlar, yalnız `[a-zA-Z0-9_.]` | user.schema.ts:11-13, 36-39 |
| min 3 (sunucu) / faz makinesi `< 3` → `.incomplete` | SessionManager.swift:355-375 |
| istemci UI eşiği 6, kesim 20 | CreateUsername.swift:19, 65-76 |

→ **Hedef: 6-20 karakter, harfle başlar, ASCII.** Aksi hâlde misafir doğduğu anda kilitlenir
(bugün onarılan "ekranda Available, sunucuda 400" kilidinin misafir versiyonu).
Çakışmada P2002 yakala → yeni ad → yeniden dene (kullanıcı hiçbir hata görmez).

### 2.7 Bedel (ikinci ve sonraki isimler)

- **Gold ile `applyMutation` KULLANILAMAZ:** `economy.service.ts:133-135` negatif Gold'u 422 ile
  reddediyor.
- **Kanıtlanmış yol = trade fee deseni:** `consumeUserItemByCode(tx, userId, 'GOLD', cost)`
  (user.item.service.ts:542-566; kullanım: activeMission.service.ts:50, 184), yetersizse 400
  `INSUFFICIENT_GOLD`.
- **Audit satırı** aynı transaction'da: yeni `EconomyMutationKind = 'IDENTITY_RENAME'`
  (economy.service.ts:28-47) — `kind` ve `source` DB'de düz String kolon (schema.prisma:2385-2399),
  **migration gerekmez**, yalnız TypeScript union'ı genişler.
- P1X alternatifi mümkün ama seçilmedi: negatif `deltaP1x` `withDrawFunds`'a delege ediliyor ve
  `idempotencyKey @unique` replay'i kesiyor (economy.service.ts:105-107, 151-168) — ancak bugüne
  kadar hiçbir çağıran negatif deltaP1x geçmiyor; ilk harcama kullanımını isim töreniyle açmak
  gereksiz risktir.

### 2.8 Budama (Faz 2 — Faz 1'de YALNIZ araç yazılır, koşturulmaz)

Kriter: `isGuest = true` **VE** `lastLoginAt < now - N gün` **VE** Purchase yok **VE**
UserSubscription yok **VE** EarlyUserReward yok **VE** gerçek aktivite yok.

Üç tuzak:
1. **`lastLoginAt` yalnız `GET /users/:id`'de ve yalnız `isSelf` iken yazılıyor**
   (user.service.ts:82, 94-99). İstemci açılışta bu ucu çağırmıyorsa aktif bir misafir "sessiz"
   görünüp yanlışlıkla silinir. **[doğrulanamadı: `AppCoordinator.swift:206 authVM.getAuthUser`
   → `AuthViewModel.swift:499` zincirinin GET /users/:id'ye gittiği okunmadı]** → kritere gerçek
   aktivite tablosu da eklenmeli.
2. **22 model `userId` taşıyıp FK TAŞIMIYOR** → `prisma.user.delete` onları temizlemez, kalıcı
   yetim satır bırakır: EconomyMutation (schema.prisma:2385-2399), UserSeasonProgress (2692-2707),
   UserLiveEventEntry (2790-2802), VipPointsLedger (2850-2859) ve aynı şekilde UiErrorLog,
   AnalyticsEvent, UserExperiment, UserSegment, UserTrialGrant, UserOfferState, OfferEvent,
   UserQuestAssignment, FightArenaRun, FightKataProgress, UserSeasonRewardClaim, SeasonXpEvent,
   UserVipStatus, VipPerkGrantLog, OrderContribution, OrderFeedEvent, UserOrderCrest,
   OrderMembership. (events.service.ts:331-332 bunu açıkça yazıyor.)
   Denetim aracı da bu tabloları BİLMİYOR (`check-user-cascade.ts:46-89` listesinde hiçbiri yok) →
   "✅ Cascade clean" raporu kendi kör noktasını onaylar. **Liste güncellenmeden budama açılmaz.**
   Aynı boşluk bugünkü `DELETE /users/:id` (Apple 5.1.1(v)) yolunda da var.
3. **DB satırı silmek Firebase hesabını SİLMEZ** — `deleteUser` yalnız `prisma.user.delete` yapıyor
   (user.service.ts:176-189); authenticator DB satırı olmayan token'ı reddetmiyor (auth.ts:61-64) →
   hayalet UID `POST /users/guest`'ten hesabı yeniden açar. Budama mutlaka
   `admin.auth().deleteUser` ile eşleşmeli (kanıtlanmış kullanım: scripts/verify-signup.ts:207-210).
   LFA leaderboard'ları Redis ZSET'lerinde (lfa-leaderboard-reward.worker.ts:142) — DB silme orayı
   temizlemez.

---

## 3. iOS DEĞİŞİKLİKLERİ

### 3.1 Faz makinesi (SessionManager.swift)

**Enum'a DOKUNULMAZ** (K5). Değişen tek yer `finish` closure'ı (satır 227-265):

```
finish(u):
  if u.isAnonymous {                       // YENİ dal — 229 ile 238 arasına
      checkBackendUser(uid: u.uid) { ... } // e-posta kapısı ATLANIR
  } else if requiresEmailVerification {    // MEVCUT davranış, birebir korunur
      ...
  }
```

Bugün anonim kullanıcı: `u.email` nil → `email = ""`, `u.isEmailVerified` her zaman false →
satır 238 koşulu düşer → satır 260 `phase = .needsEmailVerify(email: "")` → AppCoordinator.swift:112
→ `startAuthFlow()`. Yani misafir `checkBackendUser`'a **hiç ulaşamıyor**. Kırılacak tek nokta budur.

**`requiresEmailVerification` bayrağı ASLA kapatılmaz** (SessionManager.swift:40-42, 262-264):
false olduğunda kapı TÜM kullanıcılar için atlanır ve ödül sömürüsü kapısı sonuna kadar açılır
(karar 5 ile doğrudan çelişir).

Ek üç nokta:
- **`isLinking` kilidi** (yeni `private var`, `evaluate` başında erken dönüş): §1 Adım 7'deki
  pencere takası riskini kapatır. Enum genişletmeye **gerek yok** — mevcut `.signingUp` erken
  dönüşü (satır 215-218) aynı sınıf koruma.
- **`.unreachable` dalı** (satır 253): backend kaydı hiç oluşmamış bir misafiri degraded modda
  içeri alırsa her istek 403 alır. Misafirde `.unreachable` → yalnızca cihazda "guest bootstrap
  tamamlandı" işareti varsa `.signedIn`; yoksa hata + yeniden dene. (Bu işaret yetki kaynağı
  değildir, sadece degraded açılış kararına yardımcıdır.)
- **`signOut` misafirde geri dönüşsüzdür** (SessionManager.swift:92-101). Yedi çağıran:
  AccountInfo.swift:162, 194, 215; SwitchAccountSheet.swift:21; CreateName.swift:43;
  AuthViewModel.swift:665 ve 921. Özellikle son ikisi (`unauthorized` → signOut) tehlikeli: geçici
  bir 401 misafirin ilerlemesini siler. **Misafirde 401 dalında otomatik signOut YAPILMAZ**
  (token yenileme denenir); kullanıcı-tetikli signOut'ta onay diyaloğu + "önce bağlan" teklifi.

### 3.2 Yeni ekranlar / bileşenler

| Dosya | Rol |
|---|---|
| `View/Auth/AgeGateField.swift` | StartView.swift:83-108'den çıkarılan tek 17+ eşiği |
| `View/Auth/GuestEntryView.swift` | Hesapsız tek ekran: yaş + "Yola çık" + dürüst kırılganlık uyarısı |
| `Service/GuestSession.swift` | `signInAnonymously` + `POST /users/guest` + tek-uçuş kilidi + `isGuest` yayını |
| `View/Auth/LinkAccountSheet.swift` | Bağlama akışı (link → OTP → `/users/me/link` → refresh) |
| `Components/Identity/IdentityClaimSheet.swift` | İsim töreni girişi (`.sheet(item:)`, NewTerminalView.swift:325-400 deseni) |

### 3.3 Mevcut ekranlarda değişiklik

- `View/Auth/AuthOptions.swift:162-183` — üçüncü eylem `safeAreaInset` VStack'ine, Sign in'in
  ALTINA. Uyarı: `bgColor: .clear` slotu Sign in tarafından kullanılıyor; üçüncü bir `.clear`
  CustomButton görsel hiyerarşiyi düzler → düz metin-eylem tercih edilir. AuthOptions'ın bugün
  `currentPage`/`dragOffset` dışında state'i YOK; misafir girişi asenkron olduğu için en az bir
  in-flight `@State` + disable gerekir (SignIn.swift:18 `isOpeningGate` deseni).
- `Service/IAPManager.swift:73` — kapı (throw), `:259-261` — yeni `StoreError` case.
- `View/MainTabView.swift:426-447` — yeni `AchievementCTA` case route'u.
- `Components/Animations/AchievementCelebrationOverlay.swift:23-29` — `AchievementCTA` enum'una
  yeni case (bugün yalnız `.orderHub`).
- `View/Main/Profile/ProfileSubViews/AccountInfo.swift:28-45` — töreni erteleyen/kaçıran oyuncu
  için kalıcı giriş: isim değiştir + bağlan. (Bugün username salt-okunur `Text`.)
- `Service/RealTime/RealTimeService.swift:716-740` / `Components/LFAGame/LFAOmegatsuResultHost.swift:344-384`
  — tören adayı sinyali `completeDismiss` sonunda ikinci bir Notification olarak post edilir.
  **LFA tap gesture'ına / animasyonuna hiçbir şey eklenmez.**

### 3.4 Yetim-hesap kurtarma yolu

`isPendingProfileRecovery` üç şart istiyor: `lastBackendUserStatus == .notFound` (AppCoordinator.swift:247),
`user.isEmailVerified` (:248), `!(user.email ?? "").isEmpty` (:251) → anonim kullanıcı son ikisinde
her zaman düşer. Şart sağlanmazsa `startAuthFlow()` (:111) → AuthOptions → oyuncu "Register"a
basarsa `Auth.auth().createUser` (FirebaseAuth.swift:32) anonim oturumun yerine YENİ bir uid koyar
ve misafirin ilerlemesi yetim kalır. **Misafir için ayrı kurtarma dalı şart:** `isAnonymous` +
`.notFound` → AuthOptions değil, guest bootstrap'ı yeniden dene.

---

## 4. VAR OLAN KULLANICILAR — ADIM ADIM KORUMA

1. **`POST /users` hiç değişmez.** Misafir ayrı uçtan geçer (K3). `createUserSchema` (user.schema.ts:4-21)
   ve `updateUserSchema` `.strict()` (user.schema.ts:48-56) sözleşmeleri korunur; PUT /users/:id'ye
   `username` eklenmez, rol-yükseltme koruması (user.service.ts:145-150) genişlemez.
2. **Migration geriye dönük nötr:** `email` NOT NULL → nullable **gevşetmedir**; mevcut satırların
   hepsi dolu kalır. `isGuest` default `false` → **bugünkü her kullanıcı "bağlı"** sayılır →
   satın alma (§2.4) ve ödül (§2.5) kapıları onlara **kapanmaz**.
3. **`identityNamedAt = createdAt` backfill'i** mevcut kullanıcıya ikinci bedava isim vermez;
   ama isterse bedelli değiştirebilir (yeni yetenek, kayıp yok).
4. **iOS faz makinesi:** yeni dal yalnız `u.isAnonymous == true` iken çalışır. Kayıtlı kullanıcı
   için `finish` akışı satır satır aynıdır; `requiresEmailVerification` (SessionManager.swift:42)
   `true` kalır.
5. **`StartView` davranışı aynı:** yaş bloğu ayrı bileşene taşınır, eşik ve metin değişmez.
6. **IAP kapısı** kayıtlı kullanıcıda `isGuest == false` olduğu için **no-op**; `purchase(_:)` gövdesi
   dışında hiçbir çağıran değişmez.
7. **check-username sıkılaştırması** yalnız "Available deyip sunucuda 400 alma" tuzağını kapatır;
   mevcut istemci zaten aynı filtreyi uyguluyor (CreateUsername.swift:65-76) → görünür davranış
   değişmez, kilitlenme ihtimali azalır.
8. **Ödül dağıtımı:** iten yollara eklenen filtre `isGuest: true` kümesini eler; mevcut kullanıcı
   bu kümede olmadığı için rank'i ve ödülü değişmez.
9. **Doğrulama:** `npm run verify:signup` (uçtan uca üretim kanıtı) her land'den sonra koşar;
   ayrıca migration sonrası tek bir kayıtlı kullanıcıyla huni elle bir kez yürütülür.

---

## 5. GERİ ALMA

İki flag, ikisi de `PHASE_FLAG_SEED`'e eklenir ve **kapalı doğar**
(feature-flag.service.ts:31-44; okuma `evaluateFlagsForUser` satır 103; cache Redis 60 sn, upsert
`invalidateCache` ile temizliyor — satır 120-155).

| Flag | Kapatınca ne olur |
|---|---|
| `GUEST_ENABLED` | `POST /users/guest` 403 `GUEST_DISABLED` döner → **yeni** misafir akmaz. Mevcut misafirler etkilenmez: kapı yalnız yaratılıştadır, satırları ve ilerlemeleri durur. iOS bu 403'ü görünce misafir eylemini o oturum için gizler ve kayıt hunisine yönlendirir. |
| `IDENTITY_CLAIM_ENABLED` | `GET /users/me/identity-claim` `{ enabled:false }`, `POST` 403 `NOT_AVAILABLE` (daily-return deseni). Tören ilanı hiç post edilmez; verilmiş isimler durur. |

**Kill-switch sırası:** önce `GUEST_ENABLED` (akış durur), sonra gerekirse `IDENTITY_CLAIM_ENABLED`.

**Kapı istemcide okunamaz** — `/config/flags` authenticator arkasında (app.ts:174 → 183) ve
AuthOptions'ta henüz token yok. Bu yüzden **yeni public yüzey açılmaz**; kill-switch sunucudadır ve
istemci 403 `GUEST_DISABLED` cevabına göre davranır. (Anonim token authenticator'ı geçtiği için —
auth.ts:58 — bootstrap'tan SONRA `RemoteConfigManager.refresh()` misafirde de çalışır ve set
UserDefaults'a cache'lenir: RemoteConfigManager.swift:33-36.)

**Dark-launch iç test:** `payload.allowUserIds` allowlist'i (feature-flag.service.ts:76-89) misafir
için işe yaramaz — anonim uid önceden bilinmez. Kademeli açılış `rolloutPercent` ile yapılır
(`rolloutBucket(anonUid, 'GUEST_ENABLED')`, satır 76-79); %100 altındaki her değerde kalan
misafirler 403 alacağı için istemcinin fallback'i (kayıt hunisi) **şart**.

**Kod geri alma:** iOS tarafında tek satırlık geri dönüş noktası `finish`'teki `u.isAnonymous`
dalıdır (SessionManager.swift:229 civarı) — kaldırılınca sistem bugünkü davranışa döner.
Migration geri alınmaz (nullable → NOT NULL geri dönüşü misafir satırları varken imkânsızdır);
zaten geriye dönük nötr olduğu için gerekmez.

---

## 6. AÇIK RİSKLER

| # | Risk | Etiket |
|---|---|---|
| R1 | Firebase anonim token'ın `firebase.sign_in_provider` değerinin tam olarak `'anonymous'` olduğu kodla kanıtlanmadı. Bu yüzden tespit `isGuest` kolonundan yapılır, `provider`'dan değil. | **[doğrulanamadı]** |
| R2 | `createUserRewardCampaignForUser` (reward.campaign.service.ts) içeriği okunmadı — misafirde çalıştırılmasının kontenjan/ödül tüketmediği doğrulanmalı. | **[doğrulanamadı]** |
| R3 | `POST /purchases` gövdesi `type:'PACK'` ile geldiğinde validator 400 atıyor olabilir: `createPurchaseRequestSchema` yalnız ITEM+TOPUP discriminated union'ı içeriyor (purchase.schema.ts:21-23) ama servis PACK'i tam işliyor (purchase.service.ts:110-130) ve `PurchaseType` enum'unda PACK var (schema.prisma:1746-1750). **Gelir yolu** — misafir işinden ÖNCE elle doğrulanmalı. | kanıt var, **etki doğrulanamadı** |
| R4 | Altı IAP çağıranının `catch` bloklarının yeni `StoreError` case'ini kullanıcıya **görünür** hataya çevirdiği tek tek okunmadı (yalnız PurchaseScreen.swift:411-414 ve LiveEventDetailView.swift:320 okundu). | **[doğrulanamadı]** |
| R5 | `AppCoordinator.swift:206 authVM.getAuthUser` zincirinin `GET /users/:id`'ye gittiği (dolayısıyla `lastLoginAt`'i tazelediği) doğrulanmadı → budama kriteri buna dayanamaz. | **[doğrulanamadı]** |
| R6 | Tören uygunluğu için "gerçek aktivite" tablolarının adları (`MemoryCoreLedger`, `LFAScoreEntry` vb.) şemadan tek tek doğrulanmadı. | **[doğrulanamadı]** |
| R7 | `handleFirstLaunchSignOut` (AppDelegate.swift:29, 156-168) uygulama silinip yeniden kurulduğunda anonim kimliği yok eder; kurtarma yolu YOKTUR. Bu, kararın 4. ve 5. maddesinin kod seviyesindeki gerekçesidir ve oyuncuya **söylenmelidir**. | kanıtlı, ürün riski |
| R8 | Omegatsu tanığı BullMQ ile asenkron yazılıyor (lfa.socket.ts:130-143) → tören uygunluğu ilk sorguda henüz `false` dönebilir; istemci "yeniden dene" toleransı taşımalı (FounderPeakCardHost.swift:40-90 retryBudget deseni). | kanıtlı, zamanlama riski |
| R9 | `OrderFeedEvent.username` denormalize kopya (schema.prisma:2904-2919, ~3 gün retention) → isim değişince feed'de en fazla 3 gün eski ad görünür, kendiliğinden düzelir. Geriye dönük güncelleme yapılmaz, **bilerek kabul edilir**. | kanıtlı, kabul |
| R10 | `profane.ts:4` yalnız `'en'` sözlüğünü yüklüyor; Türkçe liste eklenmeden filtre yarım korur. | kanıtlı |
| R11 | Anonim oturumun `Auth.auth().currentUser?.delete()` ile temizlenmesinin her durumda çalışacağı doğrulanmadı (recent-login gereksinimi). Bootstrap yarıda kalırsa `signOut` yeterlidir; hayalet anonim UID sunucuda kaydı olmadığı için zararsızdır. | **[doğrulanamadı]** |
| R12 | E-posta çakışmasında (link → 409) misafir ilerlemesi **ölür**. Merge kodu YOK ve ekonomi ledger'ı nedeniyle ayrı bir iştir. Faz 1 kararı: 409 + net mesaj + "önce bağlan" teşviki. | kanıtlı, ürün kararı |

---

## 7. UYGULAMA SIRASI (ara durumda kimse kilitlenmez)

Her adım tek başına deploy edilebilir ve kendinden öncekini bozmaz.

**S1 — Şema + tip uyumu (davranış değişikliği YOK).**
Migration (§2.0) + backfill + `tsc` düzeltmeleri. Misafir yok, kapı yok. `npm run verify:signup`
yeşil olmalı. → Deploy, doğrula.

**S2 — Kapılar (henüz misafir yok → tamamen no-op).**
`assertLinkedAccount` üç boğaz noktasına (§2.4), çeken ödüllere (§2.5-A),
`getExcludedRewardUserIds()` + üç iten yol (§2.5-B). `isGuest` hiçbir satırda true olmadığı için
davranış değişmez. → Deploy, doğrula. **Bu sıra kritiktir: kapılar misafirden ÖNCE canlı olmalı.**

**S3 — Misafir yaratılışı, karanlık.**
`GUEST_ENABLED` (kapalı) + `POST /users/guest` + kod adı üreteci + `handleUserCreated` kontenjan
kapısı + `POST /users/me/link` + `handleGuestLinked`. Flag kapalı olduğu için üretimde etkisi yok.

**S4 — Tören sunucusu, karanlık.**
`IDENTITY_CLAIM_ENABLED` (kapalı) + iki uç + `USERNAME_RULE` ortak sabiti + `isProfane` devreye +
check-username sıkılaştırma + uid-anahtarlı rate limit + `IDENTITY_RENAME` mutasyon türü.

**S5 — iOS nötr hazırlık.**
`AgeGateField` ekstraksiyonu (davranış aynı) + `GuestSession` iskeleti + `StoreError` yeni case
(henüz hiç fırlatılmıyor). Build alınır, mevcut huni elle doğrulanır.

**S6 — iOS misafir yolu.**
`SessionManager` anonim dalı + `isLinking` kilidi + `.unreachable` misafir davranışı + yetim-misafir
kurtarma dalı + `AuthOptions` üçüncü eylemi + `GuestEntryView`. **iOS bu build'de bile misafir
açamaz** çünkü sunucu flag'i kapalı (403 `GUEST_DISABLED` → fallback kayıt hunisi). Bu, iOS'un
App Store'a önce gitmesini güvenli kılar.

**S7 — iOS satın alma kapısı + bağlama sheet'i.**
`IAPManager.purchase` throw kapısı + `LinkAccountSheet` + `AccountInfo` girişleri.
`isGuest` false olduğu sürece kayıtlı kullanıcıda no-op.

**S8 — iOS tören.**
`AchievementCTA` yeni case + `MainTabView` route + `IdentityClaimSheet` + LFA/pozisyon aday
sinyalleri + retry deseni.

**S9 — Açılış.**
`GUEST_ENABLED` %5 → %25 → %100 (rolloutPercent), her basamakta huni ölçümü (AuthTelemetry).
Sonra `IDENTITY_CLAIM_ENABLED`.

**S10 — Budama (ayrı iş).**
`check-user-cascade.ts:46-89` listesinin 22 FK'sız tabloyla güncellenmesi → açık silme scripti →
`admin.auth().deleteUser` eşlemesi → Redis ZSET temizliği. Faz 1'de **koşturulmaz**.

---

## 8. DOKUNULMAZLAR (bu işte tek satır değişmez)

- LFA mekanikleri: sayı/oran/formül. Yalnız mevcut giriş noktaları çağrılır
  (`lfa.socket.ts`, `LFAOmegatsuResultHost.completeDismiss`). LFA tap zone'a gesture veya
  tap-frequency animasyonu **eklenmez**.
- `MainTabView` kökünde sürekli-tepkili kaynak, `overlayPreferenceValue` + `Anchor`.
- Kutlamalar `AchievementCelebrationHost`'a route edilir; izole ses/efekt açılmaz.
- `SessionManager.Phase` enum'u ve `evaluate` switch'i — genişletilmez (K5'te gerekçe).
- `scaledToFill` daima `.frame` + `.clipped` kafesinde.

---

# REVİZYON — DENETİM SONRASI KARARLAR (2026-08-05)

İki adversaryal denetçi de "düzeltmeyle onay" verdi. Yönü doğru, ama **yedi
bloker** çıktı. Aşağıdaki kararlar bağlayıcıdır; hiçbir kod bunlar
uygulanmadan land etmez.

## B1 — SATIN ALMA KAPISI TESLİM YOLUNU KESİYOR · PARA KAYBI

**Bulgu.** Kapı `purchase.service.ts:68` ve `subscription-purchase.service.ts:22`
üzerine kondu. Bu iki fonksiyon AYNI ZAMANDA **teslim** yoludur:
`IAPManager.restorePurchases` → `notifyBackend` → aynı uçlar. Parası alınmış bir
kullanıcı uygulamayı silip misafir olarak girerse **restore 403 alır ve ürününü
asla teslim alamaz**. Üstelik `PurchaseScreen.swift:664-681` restore hatasını hiç
göstermiyor — ekranda spinner döner, hiçbir şey olmaz.

**KARAR.** Kapı YALNIZCA **satın alma başlatma** yolundadır ve İSTEMCİDE durur:
StoreKit akışı başlamadan önce "devam etmek için bağlan" denir. **Sunucudaki
teslim yolu geçerli bir Apple işlemini ASLA 403'lemez** — kimin adına geldiyse
ona teslim eder. Ayrıca restore hatası kullanıcıya görünür hâle getirilir
(bugün fire-and-forget).

Gerekçe: parasını ödemiş insanın ürününü alamaması, kaçınılabilir tek hata
sınıfıdır. Kapı satın almayı ÖNLEMEK içindir, teslimi engellemek için değil.

## B2 — "DOĞRULANMIŞ E-POSTA" KAPISI DOĞRULAMA İSTEMİYOR · KARAR 5 İHLALİ

**Bulgu.** Ödül kapısı `isGuest === false` okuyor. Firebase e-posta/parola
`linkWithCredential`'ı `email_verified=false` token üretir; link ucu yalnız
"token'da e-posta var mı" bakıyor. Yani **uydurma bir e-posta dizesi yeterli**,
posta kutusuna erişim gerekmiyor.

**KARAR.** Bağlama, The Reader'ın baştan tarif ettiği akışa döner:
**e-posta gir → koda bak → kodu oyunda gir.** `POST /users/me/link` ya
`token.email_verified === true` ister (Apple/Google), ya da bizim kendi
`pre-verified:<email>` işaretimizi. Ödül kapıları `isGuest` değil **`isVerified`**
okur. Doğrulanmamış e-posta hiçbir kapıyı açmaz.

## B3 — ERKEN KULLANICI ÖDÜLÜ TEKRARLANABİLİYOR · GELİR KAYBI

**Bulgu.** Idempotency çapası `userId`; `EarlyUserReward` satırı
`onDelete: Cascade`. Kullanıcı silinince çapa da siliniyor, e-posta serbest
kalıyor, ödül **yeniden alınabiliyor**: 3000 GOLD + 3 master item + ücretsiz
Basic abonelik + 10.000 kontenjandan bir slot (slot geri de alınmıyor).

**KARAR.** Çapa, kullanıcı silinmesinden **SAĞ ÇIKAN** ayrı bir tabloya taşınır:
normalleştirilmiş e-postanın **hash**'i (düz metin saklanmaz). Cascade YOK.
Ödül, hesap değil **kimlik** başına bir kezdir.

## B4 — HESAPLAR ARASI DEĞER TRANSFERİ MİSAFİRE AÇIK · EKONOMİ

**Bulgu.** Marketplace iki kullanıcı arasında item transfer ediyor ve uçlarda
authenticator dışında kapı yok; her yeni kullanıcı 3000 P1X ile doğuyor. Anonim
kimlik e-postasız, OTP'siz, sınırsız ve scriptlenebilir olduğu için
"çiftlik hesap → item → ana hesap" hattındaki tek sürtünme kalkıyor. Bu doğrudan
caravan item ve pack satışını yer.

**KARAR.** Misafir marketplace emri **açamaz** ve karşı taraf **olamaz**;
misafirken kazanılan item'lar bağlanana kadar **transfer kilitlidir**.
`POST /users/guest` için IP başına ayrı limiter (global 300/dk yetmez).

## B5 — KAMPANYA MUSLUĞU KAPI LİSTESİNDE YOK

**Bulgu.** `handleUserCreated` kampanya + ilerleme satırlarını açıyor;
`processRewardTask` kullanıcı TALEBİ OLMADAN `depositFunds` ile P1X basıyor.
Misafir bu musluğu her yeni kimlikte yeniden açar.

**KARAR.** Kampanya yaratımı misafirde **atlanır**, bağlama anında açılır.

## B6 — HESAP SİLME ÇIKMAZI VE KENDİLİĞİNDEN DİRİLME · 5.1.1(v)

**Bulgu.** Silme önce backend'i siliyor, sonra Firebase'i. Anonim kullanıcıda
`providerData` BOŞ olduğu için `requiresRecentLogin` dalı boş bir reauth sheet
açıyor → Firebase hesabı silinemiyor, backend satırı ZATEN silinmiş. Sonraki
değerlendirmede "anonim oturum + backend yok" koşulu kurtarma dalını tetikliyor
ve **silinen hesap taze 3000 P1X ile diriliyor**.

**KARAR.** Anonim dalda reauth sheet **açılmaz**. Backend silme başarılıysa
signOut edilir ve o açılış boyunca otomatik misafir yaratımı **bastırılır**.
Silmek silmektir.

## B7 — `POST /users/guest` İDEMPOTENT DEĞİL

**Bulgu.** `signInAnonymously()` mevcut oturumda AYNI uid'i döndürür; uç ikinci
çağrıda benzersizlik çakışmasıyla patlar.

**KARAR.** Uç idempotenttir: uid için satır varsa **200 ile mevcut kaydı döner**.
(Bugün `POST /users`'ın idempotent olmaması gerçek kullanıcıları kilitliyordu —
aynı hatayı yeni uçta tekrarlamıyoruz.)

## B8 — `AchievementCTA`'YA CASE EKLENMEZ

`MainTabView`'de bu enum üzerinde **default'suz İKİ switch** var; yeni case
derlemeyi kırar. Tören sinyali mevcut desenle taşınır (`NotificationCenter`,
`LFAOmegatsuResultHost` içindeki `.identityRevealCandidate` eşleniği).

---

## LAND SIRASI (değişmedi, kritik kural korunur)

**Kapılar misafirden ÖNCE canlı.** Önce B1-B5 kapıları ve B3 çapası land eder,
misafir girişi EN SON açılır. Ters sıra, kapısız bir pencere bırakır.
