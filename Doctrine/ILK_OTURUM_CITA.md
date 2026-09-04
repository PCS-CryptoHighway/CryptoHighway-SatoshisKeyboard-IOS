# İLK OTURUM ÇITASI — Hakem Kararı

**Tarih:** 2026-08-06
**Bağlam:** Build 1.2 (228) TestFlight'a yüklendi. Testçiler yakında giriyor.
**Kapsam:** Üç ayrı araştırmanın (FTUE koridoru / ölçüm altyapısı / para yolu)
tek bir uygulanabilir öncelik listesine indirgenmesi.

**KANIT KURALI:** Bu belgedeki her kesin ifade ya `DOSYA:SATIR` ile ya da adı
verilen bir dış kaynakla desteklenir. Doğrulayamadığım araştırma iddiaları
`[DOĞRULANMADI]` etiketiyle işaretlidir ve kesin dille yazılmamıştır.

---

## 0. TEK ÖLÇÜT

Bu belgedeki sıralama **tek bir soruya** göre yapıldı:

> **"Bu eksik, testçinin YAŞADIĞINI GÖREMEMEMİZ anlamına mı geliyor?"**

Evet → üstte. Hayır → alta.

Bunun doğrudan bir sonucu var ve baştan yazılıyor: **koridor ameliyatı
(Araştırma 1'in önerdiği FTUE kısaltması) KADEME 2'dedir.** Sebep ideolojik
değil, mühendislik: bugün 5 sayfalık onboarding'in hangi sayfasında kimin
düştüğünü göremiyoruz (Onboarding.swift'te tek bir `AnalyticsManager` çağrısı
yok — `grep -rIl 'AnalyticsManager' CryptoHighway/View/Onboarding/` boş döner).
Ölçmeden kesmek, körlüğü hızla yer değiştirmekten ibarettir. Önce göz, sonra
neşter.

---

## 1. ÇITA TABLOSU

| # | Alan | Sektör çıtası (kaynak) | Bizde bugün | Fark | Kanıt (DOSYA:SATIR) |
|---|------|------------------------|-------------|------|---------------------|
| 1 | Çekirdek oynanışa süre | ≤60 sn (Playio 2026 FTUE playbook) | Splash videosu bitene kadar bekleme → 5 sayfa metin → e-posta OTP'li 7 ekran kayıt → disclaimer → 3 panel carousel → 5 adım coachmark → ilk tap | Yapısal olarak dakikalar. **Süre ölçülmüyor**, bu yüzden fark sayı olarak bilinmiyor | `SplashVideoView/SplashVideoView.swift:12-17` (v3.mp4), `:28-40` (video bitene kadar bekler); `Onboarding/Onboarding.swift:21` (`totalPages = 5`); `Routing/AuthFlowRouter.swift`; `Components/Welcome/WelcomeCarouselHost.swift:113` (`totalPages = 3`); `Components/Tutorial/CoachmarkEngine.swift:152-185` (5 adım); ilk tap `View/Main/Game/LFAPlayView.swift:931-935` |
| 2 | "Aha" anına süre | ≤90 sn (Playio) | TAP → ULTI = **2 dokunuş** = ilk P1X | **ÇITANIN ÇOK ALTINDA — KORUNACAK** | `Model/LFAStore.swift:180-184` (`sendNormal`), `:219-229` (`sendUltimate`), `:289-296` (1.9 sn pencere) |
| 3 | İlk açılış turu | ≤2 adım, atlanabilir (Playio) | Coachmark 5 adım; Skip = tur **kalıcı** kapanır ("sonra göster" yok) | 5 vs 2; skip semantiği tek yönlü | `Components/Tutorial/CoachmarkEngine.swift:152-185`, `:437` (`func skip() { complete() }`), `:439-441` (`setDone`) |
| 4 | Crash-free sessions | ≥%99.5 taban, %99.9 üst kademe (MWM / Bugnet) | **Sıfır altyapı** *(2026-08-06; 08-06/08-16'da üç katman indi — damga 2026-09-04)* | Oran **hesaplanamaz** *(2026-09-04: hesaplanıyor — sunucu `scripts/crash-karnesi.ts`; gerçek cihaz 08-16→09-04 ≈264 açılış / 43 kirli = **%84 temiz-kapanış**, çıtanın altında; 13 Swift-trap çöküşü tek cihazda)* | `grep -rIE 'NSSetUncaughtExceptionHandler\|MetricKit\|MXMetricManager\|Crashlytics\|sigaction' CryptoHighway/` → **0 eşleşme** |
| 5 | Donma (hang/ANR) | Google Play eşiği %0.47; iOS karşılığı `MXAppResponsivenessMetric` | Ölçüm yok *(2026-09-04: MetricKit `hang` tanısı akıyor — 21 donma 1.0-3.1 sn, karnede `donma` sütunu)* | Build 71-78 donmasını **kullanıcı şikâyetiyle** bulmuştuk; aynı sınıf regresyon bugün de sayıyla görünmez | aynı grep, 0 eşleşme |
| 6 | Soğuk açılış ilk kare | 400 ms (Apple: 100 ms sistem + 300 ms uygulama) | Ölçüm yok | 120 Hz / 8.33 ms disiplinimizin **açılış** karşılığı sıfır | `AppDelegate.swift:20-37` — `FirebaseApp.configure()` + `configureAudioSession()` + `handleFirstLaunchSignOut()` + `registerForRemoteNotifications()` zincirinde hiçbir zaman işareti yok |
| 7 | FTUE'nin 5 zorunlu metriği | çekirdeğe süre / adım-drop-off / tutorial tamamlanma / ilk oturum uzunluğu / oturum 1→2 (Playio) | **0/5** | Beşi de yok | aşağıdaki 8-12 satırları |
| 8 | Oyunun kalbinin ölçümü | Çekirdek döngü ilk günden ölçülür (GameAnalytics starter taksonomi) | `lfa_session_start/end` ve `tutorial_step` **taksonomide yazıyor, kodda yok** | Kalp ölçülmüyor | `Service/AnalyticsManager.swift:14-16` (taksonomi yorumu) vs. `grep -rIn 'lfa_session\|tutorial_step' CryptoHighway/` → **yalnız o iki yorum satırı**. Toplam 48 `AnalyticsManager.shared.track` çağrısı var, hiçbiri bu üçü değil |
| 9 | Huninin girişi | `app_launch` anonim, auth'tan önce | `app_open` **auth'tan SONRA**, `MainTabView.onAppear` içinde | "Kaç kişi açtı" ölçülmüyor; ölçülen "kaç kişi oyuna ULAŞTI" | `View/MainTabView.swift:708` (`track("app_open")`), `:665` (`.onAppear` başlangıcı) |
| 10 | Ölçüm kanalının dayanıklılığı | Disk kuyruğu + token'sız anonim uç | `AnalyticsManager` buffer'ı **yalnız bellekte**; `flush()` Firebase token'ı **zorunlu** koşar | Auth'a ulaşamamış kullanıcıdan **yapısal olarak** hiç veri gelmez; uygulama öldürülürse buffer buharlaşır | `Service/AnalyticsManager.swift:44` (`private var buffer: [PendingEvent] = []`), `:86-97` (`getTokenAsync()` → `Bearer`), sunucu tarafı `analytics.route.ts:51-52` (`if (!userId) throw new HttpError(401)`) |
| 11 | İki zaman damgası | cihaz + sunucu ayrı (Snowplow kanonik model) | **Tek damga, o da cihazın** | Saati yanlış tek cihaz DAU/retention kovalarını sessizce kirletir | `CryptoHighwayServer/src/workers/analytics.worker.ts:50` — `createdAt: e.clientTs ? new Date(e.clientTs) : undefined` |
| 12 | Adım başına drop-off | "%70 tamamlandı" değil, "%12 üçüncü adımda düştü" (Playio) | Disclaimer, onboarding ve coachmark'ta **sıfır** telemetri | En uzun okuma yükünde tek sinyal yok | `View/Disclaimer/DisclaimerModal.swift` → `grep 'AnalyticsManager'` **boş**; `View/Onboarding/` → boş; `Components/Tutorial/CoachmarkEngine.swift` → boş |
| 13 | Retention hesabı | D1 tanımı seçilir, yazılır, değişmez (devtodev) | Hesaplayan **kod yok**; günlük KPI **tek satırın üzerine yazılıyor** | Zaman serisi yok → trend yok, kohort yok, huni yok | `CryptoHighwayServer/src/features/analytics/segment.service.ts:105-132`, özellikle `:126-129` (`upsert` `where: { key: 'kpi:daily' }`) |
| 14 | Toplanan veriye erişim | Tarih + olay + kırılım döndüren okuma ucu | `AnalyticsEvent`'i okuyan **hiçbir API ucu yok** | Her soru elle prod SQL demek | `grep -rn 'analyticsEvent' src/` → yalnız 3 satır: `workers/analytics.worker.ts:42` (yazma), `segment.service.ts:111` ve `:116` (rollup). Karşılaştır: `UiErrorLog`'un okuma ucu **var** (`app.ts:185`) |
| 15 | props hijyeni | Anahtar/değer kapısı + boyut sınırı | Olay ADI sıkı doğrulanıyor, `props` **tamamen serbest** | Yeni bir çağrı noktası kazara kullanıcı adı/e-posta yazarsa DB'ye düşer | `analytics.route.ts:24-28` (isim regex + max 64) vs `:29` (`props: z.record(z.unknown()).optional()`); istemci `Service/AnalyticsManager.swift:66-78` (filtre yok). Karşılaştır: `Service/AuthTelemetry.swift:371-382` (`acceptToken` kapısı) |
| 16 | İlk oturumda satış baskısı | YOK; baskısız ilk oturum sonraki oturumlarda daha yüksek dönüşüm (GameRefinery / Udonis) | Carousel'in 3. paneli "SEE PLANS" → doğrudan abonelik paywall'u, **ilk tap'ten ÖNCE** | Çıtaya aykırı; ama ton dürüst (Skip her an açık, dark pattern yok) | `Components/Welcome/WelcomeCarouselHost.swift:180-192` (SEE PLANS butonu), `:36-41` (`onSeePlans` → `router.pushPurchase(tab: .subscriptions)`) |
| 17 | Starter pack mekaniği | Tek seferlik, kişisel dürüst pencere 3-7 gün (PocketGamer) | **Motor sektör standardında** — pencere ilk görüşte bir kez yazılır, asla uzatılmaz | Mekanizma doğru | `CryptoHighwayServer/src/features/offer-engine/offer-engine.service.ts:161-180` [Araştırma 3 okuması; bu belgede satır satır doğrulanmadı] |
| 18 | Teklifin satın alınabilirliği | Vaat edilen ürün = iniş ekranındaki ürün | **KIRIK**: `starter_099` / `com.cryptohighway.pack.starter099` iOS'ta **hiç geçmiyor** | Ray "$0.99 FIRST STEP" vaat ediyor, iniş ekranı $4.99'luk **başka** paketi satıyor | `grep -rIn 'starter099\|starter_099' CryptoHighway/` → **0 eşleşme**; `View/Main/Purchase/PurchaseScreen.swift:51` (`starterPackProductID = "com.cryptohighway.pack.starter"`), `:53` (`allPurchaseProductIDs`), `:1648-1651` (satın alınan ürün); ray kartı `NewComponents/Terminal/CaravanSection.swift:274-276` (fiyat StoreKit'ten gelmezse `"VIEW"`), `:308-309` (`pushPurchase(tab: .packs)`) |
| 19 | Highway Pass premium | Satılabilir olmalı (aktif sezon var) | "Unlock Premium Pass" → aynı `.packs` sekmesi → aynı `com.cryptohighway.pack.starter` | Aktif sezonun premium yolu **satın alınamıyor** | `View/Main/HighwayPassView.swift:161`, `:250` (ikisi de `router.pushPurchase(tab: .packs)`) |
| 20 | `purchase_fail` teşhisi | Sebep taşınır | "Ürün yüklenemedi" ile StoreKit hatası **aynı** olaya düşüyor | 18. satırdaki kopukluk tam bu yoldan geçiyor ve ayırt edilemiyor | `View/Main/Purchase/PurchaseScreen.swift:1663-1666` (ürün yok → `track("purchase_fail")`), `:1701-1704` (catch → aynı olay) |

**Not (prod DB iddiaları):** Araştırma 3'ün prod veritabanı okumaları
(`starter_099` 18 görüntülenme / 0 tıklama, 7 flag'in açık olması,
`LAUNCH_FLAGS_RUNBOOK.md`'nin bayat olması) bu belgede **doğrulanmadı** — SSH
gerektirir. `[DOĞRULANMADI]` sayılmalı; iOS tarafındaki kopukluk (18-19)
kod düzeyinde doğrulanmıştır ve ondan bağımsızdır.

---

## 2. ÖNCELİK SIRASI

### KADEME 0 — KÖRLÜK (testçi girmeden kapanmalı)

Bu kademedeki her madde şu cümleyi karşılıyor: *bu olmadan testçinin ne
yaşadığını göremeyiz.*

---

#### **P0-1 — Anonim, dayanıklı ölçüm kanalı (diğer her şeyin ÖN KOŞULU)**

**Neden en üstte:** Bu düzeltilmeden eklenecek **her** olay kaybolur.
`AnalyticsManager` iki bağımsız kilitle sağır: buffer yalnız bellekte
(`AnalyticsManager.swift:44`) ve `flush()` Firebase token'ı zorunlu koşuyor
(`:86-97`). Yani auth'a ulaşamayan bir testçiden **yapısal olarak** hiç veri
gelmez, ve uygulama öldürülürse ilk oturumun tamamı buharlaşır.

**Doğru desen zaten evde:** `AuthTelemetry` bunu çözmüş — UserDefaults kuyruğu
(`AuthTelemetry.swift:203-211`, en fazla 20 kayıt), foreground'da tekrar deneme
(`:196-199`), Authorization taşımayan ham `URLSession` (`:234-256`), 4xx'te
kuyruktan düş / 5xx'te tekrar dene (`:255`). Tek eksiği: yalnız `auth_fail`
taşıyor (`:159` — `"event": "auth_fail"` sabiti).

**Ne yapılacak:**
1. `AuthTelemetry.report(...)`'ın yanına ikinci bir giriş noktası aç:
   `AuthTelemetry.emit(event:meta:)` — aynı zarf, aynı kuyruk, aynı `acceptToken`
   kapısı, tek fark `meta["event"]` sabitinin parametreleşmesi.
   Sunucu şeması **değişmez** (`ui-log.schema.ts` `meta: z.record(z.any())`).
2. `AnalyticsManager.track()`'e `AuthTelemetry.acceptToken` muadili props
   kapısı tak (`AnalyticsManager.swift:66-78`) — LFA ölçümü inmeden **ÖNCE**.
3. `AnalyticsManager` buffer'ına disk yedeği ekle: `didEnterBackground`'da
   (`:57-63`) flush başarısızsa buffer'ı UserDefaults'a yaz, açılışta geri yükle.

**Dosyalar:** `CryptoHighway/Service/AuthTelemetry.swift`,
`CryptoHighway/Service/AnalyticsManager.swift`

**Risk: DÜŞÜK.** Yeni uç yok, yeni bağımlılık yok, UI'ya temas yok, LFA'ya
temas yok. En büyük risk kuyruk taşması — mevcut `maxQueued = 20` /
`maxPerSession = 30` sınırları (`AuthTelemetry.swift:94-95`) korunmalı,
gerekirse yeni olay türü için ayrı bir tavan konmalı.

**Nasıl doğrulanır:**
- Simülatörde uçak modunda uygulamayı aç → olay üret → uygulamayı öldür →
  ağı aç → tekrar aç. Olay sunucuya düşmeli.
- Sunucu tarafı: `GET /logs` (private uç, `app.ts:185`) ile kaydın geldiğini
  ve `userId`'nin **null** olduğunu doğrula.

---

#### **P0-2 — Huninin İKİ UCU: "kaç kişi açtı" → "kaç kişi oyuna ulaştı"**

**Neden:** Sorulan dört sorudan ikisi doğrudan bu. Bugün `app_open` yalnız
`MainTabView.swift:708`'de, yani auth'tan **sonra** — ölçtüğümüz şey "açtı"
değil, "ulaştı". Girişi hiç ölçmüyoruz, dolayısıyla oran hesaplanamıyor.

Ayrıca `.onAppear` tek seferlik değildir; view yeniden göründüğünde tekrar
çalışır ve `sessionId` süreç ömrü boyunca sabittir
(`AnalyticsManager.swift:47`) → aynı oturumda mükerrer `app_open` mümkün.

**Ne yapılacak:**
1. `app_launch` — `AppDelegate.didFinishLaunchingWithOptions` içinde, **anonim
   kanaldan** (P0-1), `install_id` ile, token'sız. Huninin girişi budur.
2. `reached_game` — `MainTabView.onAppear`'da, `app_open`'ın yanına, **bir-kez
   bayrağıyla** korunmuş. "Ulaşma" ayrı olay olur.
3. `app_open`'ı bir-kez bayrağına al (mükerrerliği kes).
4. `auth_step` + `outcome: enter|ok|fail` — `AuthTelemetry`'nin 15 adımlık
   `AuthStep` enum'u (`AuthTelemetry.swift:68-84`) zaten mükemmel bir huni
   iskeleti; bugün yalnız **düşenler** kaydediliyor. Payda eklenmeden
   "send_verification_code'da 12 hata" sayısı anlamsızdır.

**Dosyalar:** `CryptoHighway/AppDelegate.swift`,
`CryptoHighway/View/MainTabView.swift` (**yalnız `.onAppear` içine imperatif
çağrı** — kök seviyede reaktif kaynak/`overlayPreferenceValue` **YASAK**,
build 71-78 dersi), `CryptoHighway/Service/AuthTelemetry.swift`, auth adım
çağrı noktaları.

**Risk: DÜŞÜK-ORTA.** `AppDelegate` açılış yolundadır; oradaki çağrı **senkron
ağ yapmamalı** — yalnız kuyruğa yaz, gönderimi ilk `didBecomeActive`'e bırak.
Aksi halde 400 ms açılış bütçesini kendimiz yeriz.

**Nasıl doğrulanır:** Temiz kurulum → uygulamayı aç → kayıt ekranında **bırak**
→ uygulamayı öldür. Sunucuda `app_launch` + `auth_step(enter)` görünmeli,
`reached_game` görünmemeli. Oran testinin ilk gerçek satırı bu olur.

---

#### **P0-3 — Çöküş ve donma: üç katman, sıfırdan**

> **DURUM (2026-09-04, F20.4): ÜÇ KATMAN İNMİŞ ve OKUNUYOR.** (a) temiz-kapanış bayrağı + (b) `NSSetUncaughtExceptionHandler` → `Service/FunnelTelemetry.swift` (bu belgeyle aynı commit, `79027b56` 08-06); (c) MetricKit → `Service/CrashDiagnostics.swift` (`55606576` 08-16; stack gönderilmez). Sunucu `/logs/error` → `UiErrorLog`; okuma aleti sunucuda `scripts/crash-karnesi.ts` (K1: manşet yalnız `dbg=0 sim=0` — ham 910/1237 "%74" simülatör+geliştirme kirliliğiydi). Prod 08-16→09-04: gerçek cihaz ≈264 açılış / 43 kirli (%84 temiz), 13 crash (hepsi sig 5/exc 6 Swift trap, tek cihaz), 21 hang, `memory_warning` 0, `uncaught_exception` 0. Kusur düzeltildi (`3d881a47`): çöküş satırı `build`'i pazarlama sürümüyle ("1.2") eziyordu → `applicationBuildVersion`; nöbet `tools/numbers/cokus_build_guard.py`. Açık: sunucu indeksi 20.17 (çöküşün yeri) · 20.18 (A53891BC %37 kirli kapanış teşhisi). Aşağıdaki metin 2026-08-06 tasarımıdır, değiştirilmedi.

**Neden:** "Uygulama çöktü mü" sorusunun bugün cevabı yok — grep 0 eşleşme.
Linkli Firebase ürünleri yalnız Auth/Core/Storage/Messaging
(`CryptoHighway.xcodeproj/project.pbxproj:14-17, 69-77`); **FirebaseAnalytics
linkli değil** — gizlilik duruşu kodda tutulmuş, bu korunacak.

**Ne yapılacak — ucuzdan pahalıya, üçü birden:**

**(a) Temiz-kapanış bayrağı (en ucuz, en geniş kapsam, en güvenli).**
Açılışta `session_open = true` yaz; `didEnterBackground` + `willTerminate`'te
temizle. Bir sonraki açılışta bayrak hâlâ duruyorsa → **oturum temiz
kapanmadı**. Swift trap'ini, OOM'u, watchdog kill'ini ve donma sonrası zorla
kapatmayı **hepsini birden** yakalar; hiçbir sinyal-güvenliği sorunu yoktur.
Testçi turu için tek başına bile büyük değer üretir.

**(b) `NSSetUncaughtExceptionHandler`.** ObjC istisnalarının adı + sebebi
(sanitize edilmiş, `AuthTelemetry.sanitize` `:357-365`) kuyruğa yazılır.
**Dürüst sınır:** Bu handler Swift `fatalError`/force-unwrap çöküşlerini
yakalamaz (onlar sinyaldir), ve sinyal handler'ından `UserDefaults`'a yazmak
async-signal-safe **değildir** — bu yüzden sinyal handler'ı **önermiyorum**.
Kapsamı (a) ve (c) tamamlar.

**(c) MetricKit (`MXMetricManager` subscriber).** `MXCrashDiagnostic`,
`MXHangDiagnostic`, `MXAppLaunchMetric`, `MXAppResponsivenessMetric`.
Apple'ın kendi sistem framework'üdür — **üçüncü taraf SDK değildir**, kural
ihlali yoktur.
**Üç dürüst uyarı:** (1) stack'ler sembollenmemiş gelir, sunucuda dSYM ile
sembollemek gerekir; (2) teslimat en fazla günde bir ve **bir sonraki
açılışta** olur — "bu gece çöktü mü" sorusuna anlık cevap vermez, bu yüzden
(a) şart; (3) `payload.jsonRepresentation()` **ham gönderilmemeli** —
`app.ts:109`'da `express.json()` sınırsız çağrılmış, yani Express varsayılanı
**100 kb**'dir ve MetricKit payload'ı bunu aşabilir. İstemcide **özetle**:
metrik sayaçları + crash tipi + ilk N stack karesi.

**Dosyalar:** `CryptoHighway/AppDelegate.swift` (subscriber + bayrak),
yeni `CryptoHighway/Service/DiagnosticsTelemetry.swift` (P0-1 kanalını kullanır),
`CryptoHighwayServer/src/app.ts` (`/logs` için gövde boyutu sınırı).

**Risk: ORTA.** MetricKit teslimat hatası iOS 17.2-17.5'te bildirilmiş
[Araştırma 2 kaynağı, Apple Developer Forums]; **tek kaynak sayılmamalı** —
(a) katmanı bu yüzden var. Sembolleme işi bugün yapılmayabilir; ham payload
saklanır, sembolleme sonra eklenir.

**Nasıl doğrulanır:** DEBUG build'de kasıtlı bir `fatalError` tetikle → yeniden
aç → sunucuda `unclean_shutdown` kaydı görünmeli. MetricKit için Xcode'un
"Simulate MetricKit Payloads" menüsü kullanılır.

---

#### **P0-4 — LFA ölçümü: oyunun kalbi sıfır olay yayınlıyor**

**Neden:** "İlk oturumda nerede bıraktı" sorusunun cevabı büyük olasılıkla tam
burası ve tam burası kör. Taksonomi `lfa_session_start/end`'i **ilan ediyor**
(`AnalyticsManager.swift:15`), kodda **tek çağrı yok**.

**LFA-FREEZE UYUMU — açıkça:** Olay yayınlamak sayı, oran, formül, eşik veya
süre **değiştirmez**. `sendNormal` (`LFAStore.swift:180-184`),
`sendUltimate` (`:219-229`), 1.9 sn pencere (`:289-296`) ve combo formatlaması
(`:204-216`) **hiç dokunulmaz**.

**Ne yapılacak:**
1. `lfa_session_start` — `LFAPlayView.onAppear` (leaf view, imperatif tek çağrı).
2. `lfa_session_end` — `.onDisappear`, **toplu** props ile: tap sayısı, en
   yüksek combo, süre. **Tap başına olay YASAK** — 120 Hz / 8.33 ms bütçesi.
3. `first_core_action` — **ömür boyu bir kez**, ilk `sendNormal`'da.
   Uygulama deseni: `UserDefaults` okuması tap yolunda olmaz; açılışta bir kez
   belleğe alınan `static var` bayrağı kontrol edilir, tek `Bool` karşılaştırma.
   Bu olay "aha anına süre" metriğinin paydasıdır.

**Dosyalar:** `CryptoHighway/View/Main/Game/LFAPlayView.swift` (yalnız
`onAppear`/`onDisappear`), `CryptoHighway/Model/LFAStore.swift` (yalnız
`sendNormal` içinde tek `if` + tek çağrı).

**Risk: ORTA — ve bilinçli olarak dikkatli.** Hafızadaki iki kural burada
geçerli: (a) *LFA Tap Zone — gesture stack + rapid-tap animation yasağı*: yeni
gesture veya tap-frekansına bağlı state **eklenmeyecek**; (b) *Animation
lifecycle*: `onDisappear` zaten cleanup taşıyorsa oraya eklenen çağrı
imperatif ve yan etkisiz olmalı.

**Nasıl doğrulanır:** Simülatörde LFA'ya gir, 10 tap at, çık. Sunucuda **tek**
`lfa_session_start` + **tek** `lfa_session_end` (`taps: 10`) görünmeli.
Ayrıca FPS sayacı (`FPSCounterWindow`, `MainTabView.swift:682`) ile 120 fps'in
bozulmadığı gözle doğrulanmalı.

---

#### **P0-5 — Adım başına drop-off: disclaimer, onboarding, coachmark**

**Neden:** Playio'nun "adım başına drop-off" ilkesinin en çok gerektiği yer,
ilk oturumun en uzun okuma yükü olan disclaimer'dır — ve orada **tek satır
telemetri yok** (`DisclaimerModal.swift` → `grep 'AnalyticsManager'` boş).
Kaç kişi açtı, kaç kişi kabul etti, kaç kişi orada uygulamayı kapattı:
bilinmiyor.

**Ne yapılacak:** Üç yüzeye **adım indeksli** olay:
- `onboarding_page_view` + `props["page"]` → `Onboarding.swift` (5 sayfa, `:21`)
- `disclaimer_view` / `disclaimer_accept` → `DisclaimerModal.swift`
- `coachmark_step` + `props["screen"]`, `props["index"]` → `CoachmarkEngine.swift`
  `next()` (`:427`) ve `complete()`/`skip()` (`:437-441`)

**Kanal seçimi kritik:** Onboarding ve disclaimer **auth'tan önce** görülüyor →
`AnalyticsManager` bunları **göremez** (P0-1). Bu üçü **anonim kanaldan**
gitmeli.

**İsimlendirme:** Yeni ad üretme, parametre kullan — backend regex'i
`/^[a-z][a-z0-9_]*$/` (`analytics.route.ts:26`); `coachmark_step_3` değil,
`coachmark_step` + `{index: 3}`.

**Dosyalar:** `CryptoHighway/View/Onboarding/Onboarding.swift`,
`CryptoHighway/View/Disclaimer/DisclaimerModal.swift`,
`CryptoHighway/Components/Tutorial/CoachmarkEngine.swift`

**Risk: DÜŞÜK.** Saf gözlem; hiçbir akış değişmiyor. Disclaimer'ın
kapatılamaz oluşu **compliance gereği korunur** — ölçüyoruz, dokunmuyoruz.

**Nasıl doğrulanır:** Temiz kurulumla akışı yürü, her adımda tam bir olay düşsün;
2. sayfada bırakıp uygulamayı öldür → sunucuda `page: 0,1` görünsün, `2` görünmesin.

---

#### **P0-6 — Backend: zaman ekseni, okuma ucu, sınırlar**

**Neden:** Yukarıdaki beş madde veriyi **üretir**; bu madde onu **güvenilir ve
sorulabilir** yapar. Bu olmadan testçi turunun ertesi sabahı elimizde `ssh` +
`psql`'den başka araç olmaz.

**Ne yapılacak:**
1. **İki zaman damgası.** `createdAt` = **sunucu** `now()` (birincil eksen),
   `clientTs` ayrı sütun. Bugün istemci saati doğrudan birincil indekse
   yazılıyor: `workers/analytics.worker.ts:50`. Prisma şemasına yeni alan +
   migration gerekir. Bu, saati yanlış tek bir testçi cihazının tüm kohortu
   sessizce bozmasını engeller.
2. **Okuma ucu.** `GET /analytics/query?from&to&name` — tarih aralığı + olay
   adı + kırılım. `UiErrorLog`'un zaten bir okuma ucu var (`app.ts:185`);
   `AnalyticsEvent`'in yok. Aynı admin/secret deseni kullanılabilir.
3. **`kpi:daily` tarihli anahtar.** `segment.service.ts:126-129`
   tek `'kpi:daily'` anahtarına upsert ediyor → dünün değeri bugün siliniyor.
   `'kpi:daily:2026-08-06'` biçimine geç (tek satır değişiklik, zaman serisi
   kazanılır).
4. **`/logs` için sınır.** `app.ts:140`'taki `networkShieldLimiter` paylaşımlı
   IP kalkanıdır; `/logs/error`'ın **uç-bazlı kendi limiti yok**
   (karşılaştır: `analytics.route.ts:39-45`, kullanıcı anahtarlı). Ölçüm hacmi
   buradan akacaksa: `install_id` anahtarlı limitleyici + bu uca özel gövde
   boyutu sınırı (`express.json({ limit: ... })`).
5. **`props` kapısı.** `analytics.route.ts:29` `z.record(z.unknown())` —
   anahtar sayısı, değer uzunluğu ve toplam boyut sınırı ekle.

**Dosyalar:** `CryptoHighwayServer/src/workers/analytics.worker.ts`,
`prisma/schema.prisma` + migration,
`src/features/analytics/analytics.route.ts`,
`src/features/analytics/segment.service.ts`, `src/app.ts`

**Risk: ORTA (migration içerir).** Deploy disiplini geçerli:
`rm -rf dist` → `npm run build` (kesilmez) → boot smoke-test.
`git add -A` yasak.

**Nasıl doğrulanır:** Cihaz saati kasten 2 gün ileri alınmış bir simülatörden
olay gönder; DB'de `createdAt` **bugün**, `clientTs` **2 gün ileri** olmalı.

---

### KADEME 1 — TESTÇİNİN ÇARPACAĞI GÖRÜNÜR KIRIK

Bunlar ölçüm değil; testçinin **yanlış bir şey göreceği** yerler. Ölçüm
inerken paralel yürütülebilir.

---

#### **P1-1 — Teklif rayı vaadi ile iniş ekranı ürünü uyuşmuyor**

Ray "$0.99 FIRST STEP" tipi bir server teklifini çiziyor
(`CaravanSection.swift:269-311`), tıklama `pushPurchase(tab: .packs)` yapıyor
(`:308-309`), iniş ekranı ise **sabit kodlu başka bir ürünü** satıyor:
`starterPackProductID = "com.cryptohighway.pack.starter"`
(`PurchaseScreen.swift:51`, satın alma `:1648-1651`, içerik `:1647-1652`).
`starter_099` / `pack.starter099` iOS'ta **hiç geçmiyor** (grep 0 eşleşme),
dolayısıyla StoreKit'e de yüklenmiyor (`allPurchaseProductIDs`, `:53`) ve
fiyat çipi `"VIEW"` yazıyor (`CaravanSection.swift:274-276`).

Bu **etik bir mesele değil, teknik bir kopukluk** — ama dışarıdan
yanıltıcı pazarlama olarak okunabilir ve App Review'da 3.1.1 tarafına düşer.

**Ne yapılacak — iki seçenek, biri seçilmeli:**
- **(A) Hızlı ve güvenli:** `starter_099` teklifini prod'da **kapat**. Ray
  yalnız satın alınabilir ürünleri gösterir. Testçi turu için önerdiğim budur.
- **(B) Tam:** `com.cryptohighway.pack.starter099`'u ASC'de oluştur,
  `allPurchaseProductIDs`'e ekle, `PacksContent`'i sabit kodlu tek üründen
  **teklif-güdümlü** hâle getir, `StoreProduct` tablosuna ekle.

**Ek kural (yeni):** Ray, `payload.appleProductId` StoreKit kataloğunda
**bulunamıyorsa kartı çizmemeli**. Bu, aynı sınıf kopukluğun tekrarını
yapısal olarak engeller.

**Risk:** (A) düşük — sunucu tarafı flag/içerik değişikliği, iOS build
gerektirmez. (B) orta — yeni ASC ürünü + build.

**Nasıl doğrulanır:** Terminal → ray → karta bas → iniş ekranındaki ürün adı,
içerik ve fiyat kartla **birebir** aynı olmalı.

---

#### **P1-2 — Highway Pass premium satın alınamıyor**

`View/Main/HighwayPassView.swift:161` ve `:250` — ikisi de
`router.pushPurchase(tab: .packs)`, yani yine `com.cryptohighway.pack.starter`.
Aktif bir sezon varken premium yolu ekranda duruyor, tıklanıyor ve
satılamıyor. [Sezonun aktif olduğu ve `19 Ağustos`'ta bittiği Araştırma 3'ün
prod DB okumasıdır — **DOĞRULANMADI**.]

**Ne yapılacak:** P1-1(A) ile aynı mantık — premium ürün ASC'de canlı değilse
"Unlock Premium Pass" CTA'sı **çizilmemeli** (flag/katalog kontrolü), ya da
ürün canlıya alınmalı.

**Risk: DÜŞÜK** (CTA'yı katalog kontrolüne bağlamak).

**Nasıl doğrulanır:** Katalogda ürün yokken ekranda CTA görünmemeli.

---

#### **P1-3 — `purchase_fail` sebebi taşımıyor**

`PurchaseScreen.swift:1663-1666` ("Product not available.") ile `:1701-1704`
(StoreKit hatası) **aynı** olayı yayınlıyor. P1-1'deki kopukluk tam bu yoldan
geçiyor ve veriden ayırt edilemiyor.

**Ne yapılacak:** `props["reason"] = "product_unavailable" | "storekit_error" |
"backend_grant_failed"` + `props["product"]`. Ayrıca StoreKit **iptali**
(`purchase` `nil` dönüşü, `:1671-1673`) bugün hiçbir olay üretmiyor —
`purchase_cancel` eklenmeli; iptal ile hata aynı şey değildir.

**Risk: DÜŞÜK.** Yeni ad yok, parametre eklemesi (isimlendirme kuralına uygun).

**Nasıl doğrulanır:** StoreKit test ortamında satın almayı iptal et →
`purchase_cancel`; katalogda olmayan ürünü zorla → `reason=product_unavailable`.

---

### KADEME 2 — KORİDOR (veri geldikten SONRA)

Araştırma 1'in bulguları güçlü ve büyük ihtimalle haklı. Ama **hiçbiri testçi
turundan önce yapılmamalı**: koridoru ölçmeden değiştirirsek, elimizdeki tek
karşılaştırma noktasını da kaybederiz. P0-5 indikten sonra bir hafta veri
biriktirilir, sonra bu maddeler **veriye göre** sıralanır.

| # | İş | Dosya | Not |
|---|-----|-------|-----|
| K2-1 | Carousel'in 3. panelindeki "SEE PLANS" CTA'sını ilk oturumdan **sonraya** ertele | `WelcomeCarouselHost.swift:180-192` | Tek satırlık değişiklik. **Ama ölçüm zaten var**: `onboarding_carousel_complete` `props["method"]` = `"plans"` (`:36-40, 98-103`) → kaç kişinin bastığını **bugün sorabiliriz**. Önce sayıyı gör |
| K2-2 | Coachmark: 5 adım → 2 adım + gerçek "sonra göster" | `CoachmarkEngine.swift:152-185`, `:437` | `skip()` bugün turu **kalıcı** kapatıyor (`:437` → `:439-441`). P0-5'in adım-drop-off verisi hangi adımın kesileceğini söyleyecek |
| K2-3 | Öğretimi metinden **kısıtlamaya** çevir (ilk tap garantili kazandırır) | `CoachmarkEngine.swift`, `LFAPlayView.swift` | "Each press adds +1 to your combo" (`:167`) cümlesi tek tapla kendini gösterir. **LFA mekaniği donuk** — yalnız sunum katmanı |
| K2-4 | Erken destekçi ödülünün **görünmesini** garanti et | `MainTabView.swift:830-877`, `:886+` | Sunucu ödülü gerçekten yazıyor; iOS sunumu 10 deneme × 1.5 sn sonra **sessizce vazgeçiyor** [Araştırma 1 okuması, satır aralığı doğrulanmadı]. Kutlama **achievement host'una route edilmeli**, izole host açılmaz |
| K2-5 | İki yollu ayrım (deneyimli / yeni) | `MainTabView.swift:79-80`, `:675-680` | Gereken sinyal **zaten var**: `welcomeCarouselPending` brand-new kohortu kesin ayırıyor |
| K2-6 | İlk başarısızlığı isimlendir ("az kaldı" + tekrar daveti) | `LFAPlayView.swift` koç metinleri | **Dikkat:** koç metni bugün rastgele tetikleniyor; bunu bağlama bağlamak **tap-frekansına bağlı state** üretmemeli — *LFA Tap Zone* yasağı |
| K2-7 | Bildirim iznini ilk oyundan **sonraya** ertele | `View/Auth/CreateAccount/StartView.swift:329-340` | D1 kancasının tamamı buna bağlı; ret oranı bugün ölçülmüyor |
| K2-8 | Gold "köprü" teklifi (Forge'da eksik kalan miktarın tam üstü) | `offer-engine` + Forge yüzeyi | **Guardrail:** yeni her teklif yüzeyi `getOfferRail`'in savunmasız-kullanıcı korumasının (`offer-engine.service.ts:98-103`) **arkasından** geçmeli [DOĞRULANMADI] |

---

### KADEME 3 — ERTELENEN (bilinçli)

- **D1/D7 hesabının otomasyonu.** Önce tanım seçilmeli (takvim günü mü, 24
  saatlik yuvarlanan pencere mi — aynı kohortta ciddi fark üretiyor, devtodev).
  **Karar:** testçi turu için **takvim günü** (24 saatte sonuç verir).
  Yazılsın, bir daha değişmesin. Kod P0-6'nın okuma ucu üstüne kurulur.
- **dSYM sembolleme hattı.** Ham MetricKit payload'ı önce saklanır.
- **Dashboard.** Okuma ucu (P0-6) yeterlidir; arayüz gelirden sonra.
- **`LAUNCH_FLAGS_RUNBOOK.md` güncellemesi.** Araştırma 3 belgenin bayat
  olduğunu söylüyor [DOĞRULANMADI — SSH ile prod `FeatureFlag` tablosu
  okunmadan güncellenmemeli]. **Yapılacak ilk iş: doğrula, sonra yaz.**

---

## 3. YAPILMAYACAKLAR VE NEDENİ

| Yapılmayacak | Neden |
|---|---|
| **Crashlytics / Firebase Analytics / Amplitude / AppsFlyer / herhangi bir üçüncü taraf SDK** | Gizlilik politikamızda **yazılı**: "no third-party analytics, advertising, or tracking SDKs". Pazarlıksız. Bugünkü hâl doğru: linkli Firebase ürünleri yalnız Auth/Core/Storage/Messaging (`project.pbxproj:14-17, 69-77`) — Analytics **linkli değil**. MetricKit bu kuralı **ihlal etmez**: Apple sistem framework'üdür, SDK değildir, veri kendi sunucumuza gider |
| **Sinyal handler (`sigaction` / `signal(SIGSEGV…)`)** | Sinyal handler içinden `UserDefaults`/`Foundation` çağırmak async-signal-safe değildir; yanlış yazılmış bir crash reporter, çöküşü **derinleştirir**. Kapsamı temiz-kapanış bayrağı (P0-3a) + MetricKit (P0-3c) karşılıyor |
| **Ham `MXMetricPayload.jsonRepresentation()` göndermek** | (1) `app.ts:109` `express.json()` sınırsız çağrılmış → Express varsayılanı 100 kb, payload aşabilir; (2) payload beyan kapsamımızın dışına çıkabilecek alanlar taşır. İstemcide **özetlenecek** |
| **LFA mekaniğine herhangi bir dokunuş** | Sayı/oran/formül/eşik/süre **donuk**. Ölçüm yalnız gözlemdir: `sendNormal` (`LFAStore.swift:180-184`), `sendUltimate` (`:219-229`), 1.9 sn pencere (`:289-296`) değişmez. Tap yoluna **gesture veya tap-frekans state'i eklenmez** |
| **`MainTabView` kökünde reaktif ölçüm kaynağı** | Build 71-78'de cihazda AttributeGraph döngüsü → Terminal body kalıcı donmuştu. Kökte `overlayPreferenceValue` + `Anchor` **yasak**; ölçüm çağrıları `.onAppear` içinde **imperatif tek satır** olur (`MainTabView.swift:665-720` mevcut deseni) |
| **Sahte aciliyet / karartılmış ucuz plan / loot box** | Bugün doğru taraftayız ve bilinçli yazılmış: sayaç yalnız sunucu gerçek pencere yazdıysa çizilir (`CaravanSection.swift:296-299`), paywall altında Terms + Privacy + otomatik yenileme ibaresi var (`PurchaseScreen.swift:165-175` [Araştırma 3 okuması]). Bu duruş korunur |
| **Cihaz kimliği (IDFA/IDFV), konum, kişiler, e-posta, kullanıcı adı, OTP, token** | `AuthTelemetry.swift:31-35` sözleşmesi; `acceptToken` kapısı (`:371-382`) **temizlemez, reddeder** — bir e-postayı temizlemek onu hâlâ okunabilir bırakır. Aynı kapı `AnalyticsManager.track`'e de takılacak (P0-1) |
| **Testçi turundan önce koridor ameliyatı** | Ölçmeden kesmek körlüğü yer değiştirir. KADEME 2 |

---

## 4. GİZLİLİK ETKİSİ — SOMUT

### 4.1 Mevcut beyan (`CryptoHighway/PrivacyInfo.xcprivacy`)

Bugün beyanlı olanlar:

| Tip | Linked | Tracking | Amaç |
|---|---|---|---|
| `NSPrivacyCollectedDataTypeEmailAddress` | true | false | AppFunctionality |
| `NSPrivacyCollectedDataTypeUserID` | true | false | AppFunctionality + **Analytics** |
| `NSPrivacyCollectedDataTypeProductInteraction` | true | false | **Analytics** + AppFunctionality |
| `NSPrivacyCollectedDataTypeName` | true | false | AppFunctionality |
| `NSPrivacyCollectedDataTypePurchaseHistory` | true | false | AppFunctionality |
| `NSPrivacyCollectedDataTypeOtherDiagnosticData` | **false** | false | AppFunctionality |
| `NSPrivacyCollectedDataTypeDeviceID` | true | false | AppFunctionality |

Erişilen API'ler: `NSPrivacyAccessedAPICategoryUserDefaults` (**CA92.1**) ve
`NSPrivacyAccessedAPICategorySystemBootTime` (**35F9.1**).

### 4.2 Hangi yeni ölçüm YENİ BEYAN GEREKTİRMEZ

| Yeni ölçüm | Kapsayan mevcut beyan |
|---|---|
| `app_launch`, `reached_game`, `auth_step` (anonim, `install_id`) | `OtherDiagnosticData` (Linked:false) + `DeviceID` (`install_id` zaten beyanlı) |
| Temiz-kapanış bayrağı, çöküş adı/sebebi, donma süresi | `OtherDiagnosticData` |
| Soğuk açılış süresi (`ProcessInfo.systemUptime` / `mach_absolute_time` farkı) | `OtherDiagnosticData` + **`SystemBootTime` / 35F9.1 zaten beyanlı** — 35F9.1'in tanımı "uygulama içinde gerçekleşen olaylar arasında geçen süreyi ölçmek"tir, tam olarak bu kullanım |
| `lfa_session_start/end`, `first_core_action`, `coachmark_step`, `disclaimer_view/accept`, `onboarding_page_view` (auth'lu kanal) | `ProductInteraction` (Analytics amacı **zaten** işaretli) + `UserID` (Analytics amacı zaten işaretli) |
| Disk kuyruğu (UserDefaults) | `CA92.1` zaten beyanlı |

**Sonuç:** P0-1'den P0-6'ya kadar önerilen ölçümlerin **hiçbiri** yeni bir
`NSPrivacyCollectedDataType` gerektirmez — **tek bir istisna dışında**.

### 4.3 TEK KARAR NOKTASI: cihaz modeli

Bugün cihaz modeli **bilerek** toplanmıyor:
`AuthTelemetry.swift:350-353` — `userAgent` yalnız uygulama + iOS sürümü
taşıyor ve yorumda "Cihaz kimliği DEĞİL" yazıyor; `:35`'teki GÖNDERİLMEZ
listesinde "cihaz seri/model kimliği" açıkça sayılıyor.

**Karşı argüman:** Google Play'in cihaz-modeli bazlı çökme eşiği (%8) tam da
bu kırılımı gerektiriyor; genel oran temiz görünürken **tek bir model**
çöküyor olabilir. Bizim geçmişimizde bunun somut örneği var: build 71-78
donması cihazda oluyordu, simülatörde değil. Ayrıca MetricKit'in
`MXMetaData`'sı `deviceType` alanını **kendiliğinden** taşır.

**İki yol — The Reader kararı:**

**YOL A — Toplama (önerilen, ama bilinçli bir adım):**
1. `AuthTelemetry.swift:26-35` sözleşme yorumundan "cihaz seri/model kimliği"
   ifadesini **model** kısmıyla sınırlı olarak revize et; GÖNDERİLİR listesine
   "cihaz modeli (ör. `iPhone17,1`)" ekle. **Seri numarası asla.**
2. `privacy-policy.html` (EN + TR) ve `PrivacyPolicySheet` (EN + TR) anonim
   tanı akışını anlatan cümlesine "device model" ekle. **EN + TR lock-step.**
3. `PrivacyInfo.xcprivacy`: Apple'ın veri tipi taksonomisinde cihaz
   **modeli** ayrı bir tip değildir ve `DeviceID`'ye (IDFA/IDFV) karşılık
   gelmez; en yakın tip **`OtherDiagnosticData`**'dır ve **zaten beyanlıdır**.
   Yeni tip eklemek gerekmiyor — **ama** bu yorum, kesinlik iddiası değil
   değerlendirmedir; submission öncesi ASC gizlilik formuyla karşılaştırılmalı.

**YOL B — Toplamama:**
MetricKit payload'ı istemcide özetlenirken `metaData.deviceType` **düşürülür**.
Mevcut sözleşme ve politika metinleri **hiç değişmez**. Bedeli: "sadece şu
modelde donuyor" teşhisi yapılamaz.

### 4.4 Değişecek dosyalar (YOL A seçilirse) — tam liste

1. `CryptoHighway/PrivacyInfo.xcprivacy` — **değişiklik gerekmeyebilir**
   (4.3/3 maddesindeki değerlendirme); değişirse yalnız yorum satırı
2. `CryptoHighway/Service/AuthTelemetry.swift:26-35` — sözleşme yorumu
3. `CryptoHighwayServer/…/privacy-policy.html` — **EN + TR**
4. `CryptoHighway/…/PrivacyPolicySheet` — **EN + TR**
5. App Store Connect → App Privacy formu (Diagnostics bölümü)

**Kural:** Bu beş yer **aynı commit'te** güncellenir. Ölçüm koduyla politika
metni ayrı commit'lere bölünmez — bugün tam da bu tür bir açık bulunup
kapatılmıştı (`AuthTelemetry.swift:47-54` bunun kaydını taşıyor).

---

## 5. TESTÇİ TURUNUN ERTESİ SABAHI CEVAP VEREBİLECEĞİMİZ SORULAR

KADEME 0 tamamlanırsa:

| Soru | Kaynak |
|---|---|
| Kaç kişi uygulamayı açtı | `app_launch` (anonim) |
| Kaç kişi oyuna ulaştı | `reached_game` / `app_launch` |
| Auth hunisinin hangi adımında kaç kişi düştü | `auth_step` `outcome=enter\|ok\|fail` |
| Onboarding'in kaçıncı sayfasında bıraktı | `onboarding_page_view` `props["page"]` |
| Disclaimer'ı kaç kişi kabul etti | `disclaimer_view` / `disclaimer_accept` |
| Coachmark'ın kaçıncı adımında bıraktı | `coachmark_step` `props["index"]` |
| Oyunu bir kez oynadı mı | `first_core_action` |
| İlk LFA oturumu ne kadar sürdü, kaç tap attı | `lfa_session_end` props |
| Uygulama çöktü mü / temiz kapandı mı | temiz-kapanış bayrağı + MetricKit |
| Dondu mu, ne kadar | `MXAppResponsivenessMetric` |
| Soğuk açılış ne kadar sürdü | `MXAppLaunchMetric` + kendi zaman işaretimiz |

Bugün bu on bir sorunun **hiçbirinin** cevabı yok.
