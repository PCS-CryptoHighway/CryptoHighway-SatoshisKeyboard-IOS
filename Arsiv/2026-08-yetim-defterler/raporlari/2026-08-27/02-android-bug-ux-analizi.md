# CryptoHighway Android (React Native) — Derinlemesine Bug/UX Analizi

- **Tarih:** 2026-08-27
- **Kapsam:** `/Users/ustareader/Documents/CryptoH1/CryptoHighwayRN` (719 TS/TSX dosyası, ~86.861 satır)
- **Yöntem:** Bölüm 1 statik kod taraması (dosya dosya + desen taramaları) → Bölüm 2 emülatörde canlı oynama (AVD: Medium_Phone_API_36.1)
- **Backend tespiti:** `.env` → `API_URL=https://api.cryptohighway.app` (UZAK/PROD). Bu nedenle canlı testte prod'a YAZAN hiçbir adım atılmadı (hesap oluşturma, form gönderme, işlem açma). Sır değerleri bu rapora yazılmadı.
- **Not:** Bu rapor yalnızca TESPİT içerir; hiçbir dosya değiştirilmedi.
- **REVİZYON 2 (ikinci denetim turu):** İkinci bağımsız eleştirmen turunda 3 kalem işlendi. **2 bulgu EKLENDİ:** K9 (üçüncü WebView — `TerminalNavigator.tsx:131`, korumasız uzak site yüzeyi) ve O15 (`focusManager` tek yönlü kurulmuş → `refetchIntervalInBackground:false` fiilen çalışmıyor). **1 delil DÜZELTİLDİ:** D6'nın geri çekme gerekçesi uydurmaydı (`loggerRef` dosyada duruyor); gerçek koda dayanan gerekçeyle değiştirildi — sonuç (bug yok) değişmedi. **1 iddia ÇÜRÜTÜLDÜ:** K9 için önerilen "AsyncStorage kalıcılığı nedeniyle kullanıcı kalıcı kilitlenir" ağırlaştırıcısı, `terminalStore.ts:240-245` `partialize` listesinde `appViewMode` bulunmadığı için reddedildi. **1 şiddet YÜKSELTİLDİ:** O14, arka plan ihtiyatı O15 ile çürütüldüğü için Düşük-Orta → Orta.
- **REVİZYON 1 (ilk denetim turu):** Rapor bağımsız bir eleştirmen denetiminden geçirildi ve düzeltildi. **7 kaçan bulgu eklendi** (K8, O14, D14, D15, B8, Ö1'e 3 ölü ekran, Ö6'ya `google-services.json`), **9 yanlış alarm/abartı düzeltildi** (D1, D6, D7, D8, B1 geri çekildi; B2/B3/R2/O10 yeniden ölçüldü veya şiddeti düşürüldü; K5'in kanıtı koda dayandırıldı), **5 sayı düzeltildi**. Geri çekilen bulgular silinmedi, **~~üstü çizili~~ olarak gerekçesiyle bırakıldı** — hangi iddianın neden düştüğü izlenebilsin diye. Kanıt zincirindeki kök neden Ö8'de belgelendi.

---

## 1) KRİTİK BUGLAR

### K1. Prod'da `console.error` → sonsuz ağ isteği döngüsü (error-log fırtınası)
- **Kanıt:** `App.tsx:15-28` (console.error monkeypatch, `!__DEV__` iken aktif) + `src/services/log/log.service.ts:67` (`apiClient.post('/logs/error', payload)`) + `src/services/apiClient.ts:148` ve `apiClient.ts:206` (istek başarısız olunca `console.error` çağrısı).
- **Mekanizma:** Release build'de her `console.error`, `/logs/error` endpoint'ine POST atar. Bu POST'un kendisi başarısız olursa (backend down, ağ yok, 5xx), `ApiClient.request` içinde `console.error('[ApiClient] Request exception', ...)` çalışır → patch'li `console.error` yeniden `sendConsoleErrorLog` çağırır → yeniden POST → yeniden hata → **sonsuz zincir**. `log.service.ts:67`'deki `.catch(() => {})` yalnız promise rejection'ı yutar; `request()` içindeki `console.error` çağrılarını engellemez. `sendConsoleErrorLog` içinde `/logs/error` path'i için hiçbir rekürsyon koruması yok.
- **Etki:** Backend erişilemez olduğunda cihaz her ~30-60 sn'de bir yeni istek zinciri üretir (timeout 30 sn + `fetchWithRetry` ikinci deneme, `apiClient.ts:219-239`); birden çok eşzamanlı hata zinciri katlanarak pil/veri tüketir, backend ayağa kalktığında log seli yaratır.
- **Sınıf:** Kritik.

### K2. Auth dinleyicisi ilk olaydan sonra kendini kapatıyor — oturum durumu değişiklikleri yakalanmıyor
- **Kanıt:** `src/hook/useAuth.ts:56` — `onAuthStateChanged` callback'inin İÇİNDE `unsubscribe()` çağrılıyor (ilk auth olayından hemen sonra).
- **Mekanizma:** Firebase auth dinleyicisi yalnızca bootstrap'taki İLK olayı işler. Sonrasında: token iptali, uzaktan oturum kapatma, `signOut()` sonrası başka bir yerden gelen auth değişimi bu hook'a hiç ulaşmaz; `isLoggedIn`/store senkronu ekranların kendi elle yaptığı set'lere kalır. Ayrıca `useAuth.ts:19`'daki "Bootstrapping" logu guard'dan ÖNCE her mount'ta yazılıyor.
- **Etki:** Oturum dışı kalan kullanıcı uygulamada "girişli" görünmeye devam edebilir; API'ler 401 dönerken UI login ekranına düşmez (401 için global bir yakalayıcı da yok — bkz. E1).
- **Sınıf:** Kritik (oturum yönetimi omurgası).

### K3. Backend'e erişilemezse geçerli oturumlu kullanıcı Auth ekranına düşürülüyor
- **Kanıt:** `src/hook/useAuth.ts:35-47` — `decideNextStep(user)` hata dönerse (`step === 'ERROR'` dahil, `src/utils/handlers.ts:18-21`) `setAuthenticated(false)`.
- **Mekanizma:** Uygulama açılışında profil isteği (getProfile) ağ hatası/timeout/5xx alırsa kullanıcı `RootNavigator`'da (`src/navigations/RootNavigator.tsx:88-96`) Auth yığınına yönlendirilir; oysa Firebase oturumu geçerlidir. Yeniden deneme mekanizması yok; kullanıcı "atıldım" sanır.
- **Etki:** Geçici backend kesintisi = tüm kullanıcılar login ekranında. Offline açılışta da aynı.
- **Sınıf:** Kritik (dayanıklılık).

### K4. Push bildirimine dokunmak hiçbir yere götürmüyor (navigasyon implement edilmemiş)
- **Kanıt:** `src/hook/usePushNotification.ts:227-231` — bildirim banner'ının `onPress`'i yalnızca `console.log('Satış ekranına git')` / `console.log('Markete git')` çalıştırıyor; `navigation` değişkeni alınmış (`usePushNotification.ts:28-29`) ama hiç kullanılmamış. Ayrıca arka plandan/kapalıyken bildirime dokunma senaryosu için `onNotificationOpenedApp`/`getInitialNotification` işleyicisi depoda hiç yok (`grep` sonucu 0 eşleşme).
- **Etki:** Bildirimler kullanıcıyı ilgili ekrana taşımıyor; bildirim sisteminin temel UX değeri çalışmıyor.
- **Sınıf:** Kritik (özellik işlevsiz).

### K5. Abonelik ekranında sonsuz "restore" döngüsü (sürekli Play Store + backend çağrısı)
- **Kanıt:** `src/hook/subscription/useSubscriptionController.ts:132-176` (`restoreFromPlayStore`, `useCallback` bağımlılığı `[isRestoring]`) + `useSubscriptionController.ts:194-199` (effect bağımlılığı `[connected, activeSubscription, restoreFromPlayStore]`).
- **Mekanizma:** Kullanıcının aktif aboneliği yoksa: effect → `restoreFromPlayStore()` → `setIsRestoring(true)` … `setIsRestoring(false)` → her iki state değişimi `restoreFromPlayStore`'un kimliğini değiştirir → effect YENİDEN tetiklenir → abonelik hâlâ yoksa restore YENİDEN çalışır → süresiz döngü. Her turda `getAvailablePurchases()` (Play Store) + `getUserActiveSubscription()` (backend, `useSubscriptionController.ts:120-129`) çağrılır.
- **Etki:** Abonelik sheet'i açıkken aboneliği olmayan her kullanıcı cihazı sürekli ağ isteği atar; backend gereksiz yük alır.
- **Kanıt niteliği (DÜZELTME):** Bu bulgu **yalnızca kod okumasına** dayanır — `restoreFromPlayStore`'un `useCallback` deps'i `[isRestoring]` olduğu için `setIsRestoring` her çağrıldığında callback kimliği değişir, ve effect'in deps'i (`:194-199`) bu callback'i içerir. Raporun önceki sürümünde "bu döngü lint'te AYLARDIR görünür" denmişti; **bu yanlıştı**: güncel `npx eslint src` çıktısında `useSubscriptionController.ts` için **0 mesaj** var (ne error ne warning). O cümle, raporun kendi Ö6'da "başka makinenin bayat çıktısı" diye mahkûm ettiği commit'li `eslint_output.txt`'den alınmıştı — bkz. Ö8 metodoloji notu. Bug gerçek; delili lint değil, kod.
- **Sınıf:** Kritik (ekran kapsamlı sonsuz döngü).

### K6. Envanter ekranı yüklenme bitince ÇÖKEBİLİR — JSX içinde koşullu hook
- **Kanıt:** `src/screens/Profiles/InventoryScreen/index.tsx:127` — `ItemSeparatorComponent={useCallback(...)}` çağrısı, `isLoading && userItems.length === 0 ? ... : ...` ternary'sinin İKİNCİ dalının JSX'i içinde. ESLint `react-hooks/rules-of-hooks` ERROR olarak işaretliyor.
- **Mekanizma:** İlk render'da (yükleniyor) bu dal çalışmaz → hook sayısı N; veri gelince dal değişir → hook sayısı N+1 → React "Rendered more hooks than during the previous render" fırlatır. ErrorBoundary da olmadığı için (bkz. E2) sonuç kırmızı ekran/çökme.
- **Etki:** Envanteri boşken açıp verinin gelmesi = çökme riski; koşulun her iki yönde değişiminde tetiklenebilir.
- **Sınıf:** Kritik (çökme). Aynı kural ihlali `src/components/UnityGameLayer.tsx:39-41` erken `return null` sonrası 17 hook çağrısında da var (modül sabiti olduğu için pratikte sıra değişmez ama kural dışı ve kırılgan).

### K7. SignIn'deki "Sign Up" linki kayıt akışının 4. adımına ATLIYOR — e-posta/OTP adımları atlanıyor (CANLI TESTTE BULUNDU)
- **Kanıt:** `src/screens/SignInScreen/index.tsx:48-53` — `handleRegister` → `navigateTo('Registration', { screen: 'RegUsername' })`. Oysa `RegistrationNavigator.tsx:22` `initialRouteName="RegEmail"` ve akış sırası RegEmail → RegOtp → RegName → RegUsername → RegPassword → RegAvatar → RegFinal. **Atlanan üç adım: RegEmail, RegOtp VE RegName** — yani e-posta, OTP doğrulaması ve kullanıcının ad-soyadı hiç toplanmaz.
- **Canlı doğrulama:** Temiz açılışta Onboarding → Login → SignIn → "Sign Up" dokununca doğrudan **"Choose Username"** açıldı (`25-signup-taze.png`); logcat: `Route change { from: 'SignIn', to: 'RegUsername' }`. Username → Password → Avatar → RegFinal'e kadar akış e-postasız ilerliyor (`27b`, `28`, `32` görüntüleri). `RegFinal/hooks/useRegFinal.ts:38` `signUpWithPassword(email, password)`'ı registration store'daki e-postayla çağırır — bu yolda e-posta HİÇ set edilmediği için Start'a basan kullanıcının kaydı garantili başarısız olur (boş e-posta ile Firebase createUser). Welcome'daki "Register" ise doğru şekilde RegEmail'den başlıyor: iki giriş noktası iki farklı akış.
- **Etki:** SignIn üzerinden gelen yeni kullanıcı hunisi tamamen kırık; kullanıcı 4 ekran veri girdikten sonra son adımda açıklamasız hata alır.
- **Sınıf:** Kritik (dönüşüm hunisi).

### K8. Grafik WebView'ları JS'ini halka açık CDN'den çekiyor — tedarik zinciri riski + sonsuz spinner
- **Kanıt:** `src/screens/MarketScreen/LineChart/Chart.tsx:54` ve `src/screens/TerminalScreen/Contents/CryptoContent/components/Chart/index.tsx:54` — `<script src="https://unpkg.com/lightweight-charts@4.1.0/dist/lightweight-charts.standalone.production.js">`. Kütüphane bundle'a gömülmemiş, her grafik açılışında üçüncü taraf CDN'den indiriliyor. **SRI (`integrity`) hash YOK.** WebView konfigürasyonu (`Chart.tsx:388-392`): `javaScriptEnabled={true}` + `domStorageEnabled={true}` + `originWhitelist={['*']}`, ve `onMessage={handleMessage}` ile app'e `postMessage` köprüsü açık.
- **Mekanizma / iki ayrı etki:**
  - **(a) Kırık durum — sonsuz spinner:** `Chart.tsx:380` `const showLoading = !isWebViewReady || (isLoading && candles.length === 0);`. `isWebViewReady` YALNIZCA CDN scripti yüklenip WebView içinden `postMessage` gönderildiğinde true olur. Ağ yoksa / CDN erişilemiyorsa / unpkg 4.1.0'ı kaldırırsa hiçbir zaman true olmaz. WebView'da `onError`/`onHttpError` dalı YOK, timeout YOK, retry YOK, fallback grafik YOK → kullanıcı **süresiz dönen spinner** görür, hata mesajı almaz. Üstelik script yükleme hatası `catch {}` (D4, `:375`) ile de yutulur.
  - **(b) Tedarik zinciri:** unpkg'e (veya npm paketinin o sürümüne) enjekte edilen herhangi bir JS, köprülü ve `originWhitelist={['*']}` olan WebView içinde çalışır; `postMessage` üzerinden app tarafına veri gönderebilir. Sürüm pinlenmiş (`@4.1.0`) ama içerik pinlenmemiş (SRI yok) — CDN kompromizi veya DNS/MITM senaryosunda savunma yok.
- **Etki:** Uygulamanın iki ANA ekranı (Market grafiği + Terminal kripto grafiği) internet/CDN'e sıkı bağımlı; offline veya kısıtlı ağda ölü. Güvenlik tarafında ise dış kaynaklı kod, app köprüsüne erişimli bir çalışma ortamı buluyor.
- **Sınıf:** Kritik (tedarik zinciri + kırık durum). *Not: Bu iki dosya raporun önceki sürümünde yalnız D4'te "boş catch" olarak anılmıştı; asıl sorun burada.*

### K9. ÜÇÜNCÜ WebView: uzak siteyi tam yükleyen canlı yüzey — tek satır, sıfır koruma
- **Kanıt:** `src/navigations/TerminalNavigator.tsx:131` — `<WebView source={{ uri: 'https://cryptohighway.app' }} style={{ flex: 1, backgroundColor: 'transparent' }} />`. Bileşene verilen **tek prop `source` ve `style`**; başka hiçbir şey yok.
- **Eksik olanların tam listesi:** `originWhitelist` YOK (varsayılan `['http://*','https://*']` — uzak sitedeki herhangi bir link/redirect WebView içinde açılır), `onShouldStartLoadWithRequest` YOK (navigasyon filtresi yok; kullanıcı uygulama kabuğunun içinde herhangi bir dış siteye götürülebilir), `onError`/`onHttpError` YOK, `renderError` YOK, loading state / `startInLoadingState` YOK, `onMessage` yok (köprü yok — K8'e göre tek hafifletici fark bu).
- **CANLI ve kullanıcının bir dokunuşu kadar yakın:** `TerminalNavigator`, `MainNavigator.tsx:49-51`'de `TerminalTab` olarak kayıtlı. Panel `TerminalNavigator.tsx:119` `{appViewMode === 'web' && (...)}` ile açılıyor; `appViewMode`'u kullanıcı `HeaderToggle.tsx:28,35` `setAppViewMode('web')` ile değiştiriyor. HeaderToggle ölü değil: `ActivityHeader/index.tsx:201` → `GlobalHeader/index.tsx:31` zinciriyle **global başlıkta**, yani her ekranda görünen "bank-card" ikonu. Panel `StyleSheet.absoluteFill` + `zIndex: 10` ile tab içeriğinin ÜSTÜNÜ kaplıyor (`:120-129`).
- **Kırık durum:** Ağ yokken / site 5xx dönerken hiçbir hata dalı çalışmadığı için kullanıcı, tab içeriğini örten **boş bir panelde** kalır. Geri dönmenin tek yolu aynı toggle'a tekrar basmak; panelde ne hata metni ne "yeniden dene" ne de kapatma düğmesi var — ve toggle global başlıkta olduğu için panelin ARKASINDA değil ÜSTÜNDE kalır (kurtuluş mümkün, ama kullanıcıya söylenmiyor).
- **KALICILIK İDDİASI DOĞRULANDI VE ÇÜRÜTÜLDÜ (delil notu):** Denetimde bu bulgunun "`appViewMode` AsyncStorage'a yazıldığı için kullanıcı uygulamayı kapatıp açsa da boş panelde kilitli kalır" biçiminde, daha ağır bir sürümü önerilmişti. **Kod bunu desteklemiyor.** `useTerminalStore` gerçekten `persist` + `createJSONStorage(() => AsyncStorage)` kullanıyor (`src/screens/TerminalScreen/store/terminalStore.ts:99,238-239`, `name: 'terminal-storage'`), ancak `:240-245`'teki `partialize` yalnız **`selectedPair`, `tradeMode`, `orderMode`, `activeFilter`** alanlarını diske yazıyor — `appViewMode` bu listede **YOK**. Dolayısıyla uygulama yeniden başlatıldığında `appViewMode` `:101`'deki varsayılana (`'game'`) döner ve panel kapanır. Kalıcı kilitlenme **yoktur**; sorun oturum içiyle sınırlıdır. (Bu not, Ö8'deki kuralın uygulanmasıdır: "delil, kaynak dosyada açılıp doğrulanmadan rapora girmez" — önerilen ağırlaştırıcı `partialize` satırında düştü.)
- **Sınıf:** Orta. *(Numarası ve konumu Bölüm 1'de — WebView ailesini K8 ile bir arada okutmak için; sınıfı Kritik değil Orta'dır, çünkü kalıcılık ağırlaştırıcısı yukarıda çürütüldü ve köprü/`onMessage` yüzeyi yok.)* K8'in iki grafik WebView'ından ayrı tutuldu çünkü mekanizması farklı: orada CDN'den **script** çekiliyor ve `onMessage` köprüsü var; burada **tam bir uzak site** kabuk içinde host ediliyor, köprü yok ama navigasyon filtresi de yok. Ortak kök neden aynı: *WebView'lar hata/yükleme/navigasyon sözleşmesi olmadan kuruluyor* (K8, K9, D15, B8 aynı ailedendir — yerel olması gereken ya da savunulması gereken yüzeyler çıplak bırakılmış).

## 2) ORTA SEVİYE BUGLAR

### O1. WebSocket adresi hard-coded — `.env`'deki `API_URL` yok sayılıyor
- **Kanıt:** `src/providers/WebSocketProvider/WebSocketProvider.tsx:59` — URL sabit: `wss://api.cryptohighway.app?token=<idToken>`.
- Ortam değişse bile WS prod'a bağlanır; ayrıca Firebase ID token'ı query string'te taşınıyor (sunucu/proxy loglarına düşebilir).

### O2. WS yeniden bağlanmada backoff yok
- **Kanıt:** `WebSocketProvider.tsx:80-84` — kapanış kodu 1000/1008/4001/4003 dışıysa sabit 3 sn'de bir sonsuz `connect()`. Sunucu çöktüğünde tüm istemciler 3 sn aralıkla vurmaya devam eder; üstel geri çekilme ve deneme sınırı yok. (`binance.service.ts:167,252`'de de aynı sabit 3 sn desen var.)

### O3. Release build'de console susturma kapatılmış
- **Kanıt:** `App.tsx:23-27` — `console.log/debug/warn/info` susturma satırları YORUMDA. Tüm `createUILogger` çıktıları (ör. `apiClient` istek logları, `market.hook.ts:89` her feed yanıtı) release'te logcat'e akar: performans kaybı + kullanıcı verisi sızıntısı (uid, email `useAuth.ts:27-30`).

### O4. Çıkışta (logout) `user` store'dan temizlenmiyor
- **Kanıt:** `src/components/Sheet/LogoutSheet.tsx:28-36` — `signOut` + `setAuthenticated(false)` çağrılıyor ama `clearUser()` çağrılmıyor (`authStore.ts:19`'da mevcut). `apiClient.ts:305-311` token'ı `useAuthStore.getState().user` üzerinden aldığı için oturumu kapatılmış Firebase `user` nesnesiyle `getIdToken` denenir → sessiz hatalar; K2 ile birleşince eski kullanıcı verisi bellekte kalır.

### O5. Hesap silme onay akışında yanlış sheet id'si kapatılıyor
- **Kanıt:** `LogoutSheet.tsx:38-58` — onay dialogu `SheetAPI.open('dialog', ...)` ile YENİ id alır; onaydan sonra `SheetAPI.close(id)` ESKİ LogoutSheet id'siyle çağrılır (satır 54). Dialog kendini kapatmaz; hesap silinince Auth ekranının üstünde asılı kalma riski (SheetHost `AppNavigator.tsx:133`'te NavigationContainer DIŞINDA olduğundan ekran değişse de sheet yaşar).

### O6. Bildirim banner'ı yarışı: eski gizleme zamanlayıcısı yeni bildirimi siliyor
- **Kanıt:** `src/store/notificationStore.ts:42-44` — `hideNotification` içindeki 500 ms'lik `setTimeout` takip edilmiyor (timerRef'e yazılmıyor). Gizlenme animasyonu sırasında yeni `showNotification` gelirse bu eski zamanlayıcı 500 ms sonra `data: null` yapar → görünür durumdaki YENİ bildirimin içeriği aniden boşalır.

### O7. Ödüllü reklam dinleyicileri sızıyor
- **Kanıt:** `src/hook/ads/useRewardedAd.ts:77-85` — `CLOSED` olayında `createAd()` yeniden çağrılıyor ama dönen cleanup fonksiyonu SAKLANMIYOR; `useEffect` (satır 102-105) yalnızca İLK `createAd` çağrısının unsubscribe'larını tutar. Her reklam izleme döngüsünde 4 listener (LOADED/EARNED/CLOSED/ERROR) sızar; unmount'ta yalnız ilk set temizlenir.

### O8. Optimistic güncellemede rollback yok — hata anında pozisyonlar UI'dan kaybolur
- **Kanıt:** `src/hook/market/market.hook.ts:267-307` (`useCloseAllPositions`, yorumda "Previous Data yedeği almıyoruz" / "Rollback yapmıyoruz") ve aynı desen `useClosePosition` (189-201), `useCloseOrder` (226-238). İstek başarısız olursa refetch tamamlanana dek kullanıcı pozisyonlarını "kapandı" sanır (gerçek parayla algı riski).

### O9. Abonelik satın alma callback'inde bayat `plans` closure riski
- **Kanıt:** `useSubscriptionController.ts:35-56` — `onPurchaseSuccess` içinde `plans.find(...)` kullanılıyor; `useIAP({...})` konfigürasyonuna geçirilen callback kütüphane tarafından ilk kayıtla sabitlenirse `plans` hep `[]` kalır → gerçek satın alma sonrası "Plan not found" alert'i ve backend doğrulaması yapılmadan iade riski. (Aynı dosyada satın alma başarı/hata metinleri hard-coded Türkçe: satır 76, 79-82, 95-99; `useIAPController.ts:65,76,96` ise hard-coded İngilizce — i18n bypass + dil tutarsızlığı.)

### O10. Push cihaz kaydında sürüm sabit "1.0.0"
- **Kanıt:** `src/hook/usePushNotification.ts:78` — `appVersion: '1.0.0'` hard-coded; package.json sürümü 0.0.1, yani gönderilen değer hiçbir gerçek sürümle eşleşmiyor. Backend'deki cihaz/sürüm analizi yanlış beslenir.
- **Düzeltme (önceki sürümdeki yan iddia yanlıştı):** "DeviceInfo hiç kullanılmamış" ifadesi HATALI — `react-native-device-info` depoda kurulu ve `src/navigations/AppNavigator.tsx:19,59` `DeviceInfo.getVersion()` çağırıyor (zorunlu-güncelleme kontrolünde). Yani doğru API zaten projede kullanımda; push kaydı sadece onu kullanmayı atlamış. Bu, bulguyu ZAYIFLATMAZ, aksine güçlendirir: tek satırlık, bilinen bir çağrının yerine sabit yazılmış.

### O11. `AppNavigator` sürüm karşılaştırması korumasız
- **Kanıt:** `src/navigations/AppNavigator.tsx:59-77` — `appInfoData.minVersion` undefined/bozuk gelirse `minVersion.split('.')` TypeError üretir (yanıt şeması değişirse açılışta çökme). `compareVersions` sayısal olmayan segmentlerde `NaN` karşılaştırması yapar (her koşul false → 0 döner, güncelleme zorunluluğu atlanır).

### O12. Binance tam liste indirme ile arama/sayfalama
- **Kanıt:** `src/services/binance/binance.service.ts:275-300` (`getAllCoinsWithMetadata`) ve `:302-328` (`searchCoinsWithMetadata`) — her sayfa VE her arama sorgusunda `/ticker/24hr` uç noktasından TÜM semboller (binlerce kayıt, ~MB'larca JSON) indirilip istemcide filtreleniyor; önbellek yok. Arama kutusunda her tuş vuruşu debounce'suz tetiklenirse (ekran koduna bağlı) ciddi veri/CPU maliyeti.

### O13. Login yolu "kayıt" mesajıyla, PII ile ve içi boş hata nesnesiyle logluyor (CANLI TESTTE BULUNDU)
- **Kanıt:** `src/services/auth/auth.service.ts:113-124` — `signInWithPassword` içinde `console.debug('Kullanıcı kayıt yapıyor...', { email })` (GİRİŞ akışında "kayıt" metni + e-posta PII), başarıda `console.debug('Kullanıcı kayıt yapma tamamlandı', { user })` (tüm Firebase user nesnesi loglanıyor), hatada `console.error('Kullanıcı kayıt yaparken hata', { error })`.
- **Canlı doğrulama:** Sahte kimlikle giriş denemesinde ekranda doğru mesaj ("The provided credentials are invalid.") ama LogBox'ta `Kullanıcı kayıt yaparken hata {"error":{}}` belirdi (`18-signin-hata.png`, kaynak dosya LogBox'ta `auth.service.ts:124` olarak görüldü — `23-neredeyiz.png`). `Error` nesnesi `{ error }` şeklinde sarıldığı için JSON'da `{}`'e düşüyor: release'te K1 zinciriyle `/logs/error`'a İÇERİKSİZ hata + Türkçe metin gider; ayrıca TR log İngilizce kullanıcı oturumunda da Türkçe.
- **Sınıf:** Orta (yanlış teşhis bilgisi + PII + i18n).

### O14. Canlı rotada 2 saniyelik sabit backend polling
- **Kanıt:** `src/screens/TerminalProScreen/TradePairDetailScreen.tsx:48` — `refetchInterval: 2000`. Bu ekran ÖLÜ DEĞİL: `MainNavigator.tsx:18,100-101`'de `TradePairDetailScreen` adıyla kayıtlı, canlı rotada.
- **Mekanizma:** Ekran açık kaldığı sürece dakikada 30, on dakikada 300 backend isteği. Uygulamanın genel varsayılanı `QueryProvider.tsx:15` `1000*60*3` (3 dk); diğer polling'ler 30 sn (`profile.hook.ts:61`, `notification.hook.ts:112`) veya 5 sn (`marketplace.hook.ts:85`). 2 sn bu ölçeğin 90 katı agresif ve tek başına aykırı.
- **Etki:** Kullanıcı tarafında veri ve pil tüketimi (O12/U4 ile aynı tema: istemci maliyeti gözetilmemiş), backend tarafında ekranı açık bırakan her kullanıcı için kalıcı yük.
- **ARKA PLAN İHTİYATI KALDIRILDI (O15 ile birlikte okunmalı):** Raporun bu maddesinin önceki sürümünde "global `refetchIntervalInBackground:false` miras alınıyorsa arka plan kurtulur" yazıyordu. **Kurtarmıyor.** O15'te gösterildiği gibi `focusManager` hiçbir zaman "odaksız" durumuna geçirilmediği için react-query bu uygulamada odağı **kalıcı `true`** görür ve `refetchIntervalInBackground:false` fiilen devre dışı kalır. Yani 2 sn'lik polling, kullanıcı uygulamayı arka plana attıktan sonra da **aynı hızda devam eder** — telefon cebe girdiğinde durmayan, dakikada 30 istek atan bir hat. Gerçek maliyet, önceki ölçümün varsaydığından kat kat yüksek: ekranı açık bırakıp uygulamadan çıkan bir kullanıcı için bu, süresiz arka plan trafiğidir.
- **Sınıf:** Orta (kaynak tüketimi — arka plan gerçeği doğrulandıktan sonra "Düşük-Orta"dan yükseltildi).

### O15. `refetchIntervalInBackground:false` fiilen ÇALIŞMIYOR — tüm polling'ler arka planda da atıyor
- **Kanıt:** `src/providers/QueryProvider.tsx:31-36`:
  ```ts
  function onAppStateChange(status: AppStateStatus) {
    if (status === 'active') {
      focusManager.setFocused(true);
    }
  }
  AppState.addEventListener('change', onAppStateChange);
  ```
  `grep -rn 'focusManager' src/` → yalnız **2 eşleşme**, ikisi de bu dosyada (`:5` import, `:33` çağrı). Yani depoda `focusManager.setFocused(false)` veya `setFocused(undefined)` **hiç çağrılmıyor**.
- **Mekanizma:** react-query'de `refetchIntervalInBackground: false`, "sorgu odakta değilken zamanlayıcıyı durdur" demektir ve odak bilgisini `focusManager`'dan okur. React Native'de bu köprüyü uygulamanın kendisi kurmak zorundadır (RN'de tarayıcıdaki `visibilitychange` yoktur). Buradaki köprü **tek yönlü** kurulmuş: uygulama `'active'` olunca odak `true`'ya çekiliyor, ama `'background'`/`'inactive'` olduğunda geri alınmıyor. `focusManager` bir kez `true` yapıldıktan sonra bu değeri korur → her sorgu, uygulama arka plandayken de "odakta" sayılır → `refetchIntervalInBackground:false` hiçbir zaman tetiklenmez. (Doğru desen, `setFocused(status === 'active')` ya da odağı serbest bırakmak için `setFocused(undefined)`'dır.)
- **Etki — bu tek satır, uygulamadaki HER polling'i arka plana taşıyor:**

| Polling | Konum | Periyot | Arka planda |
|---|---|---|---|
| Trade pair detay (O14) | `TradePairDetailScreen.tsx:48` | **2 sn** | devam eder |
| Marketplace | `marketplace.hook.ts:85` | 5 sn | devam eder |
| Profil | `profile.hook.ts:61` | 30 sn | devam eder |
| Bildirimler | `notification.hook.ts:112` | 30 sn | devam eder |
| Global varsayılan (tüm sorgular) | `QueryProvider.tsx:16` | 3 dk | devam eder |

- **Neden önemli:** `QueryProvider.tsx:16`'daki `refetchIntervalInBackground:false` satırı, kodu okuyan herkese "arka plan maliyeti düşünülmüş" izlenimi veriyor — ekip bu koruma varmış gibi davranıp yeni polling'ler eklemeye devam edebilir (nitekim O14'ün 2 sn'si tam olarak böyle eklenmiş görünüyor). Yani bu, sessizce yanlış güvence veren bir ayar: yanlış olmasından çok, **yanlış olduğunun bilinmemesi** zararlı. O2'deki (WS backoff yok) ve O12'deki (tam liste indirme) istemci-maliyeti körlüğüyle aynı aile.
- **Ek not:** `onlineManager` köprüsü (`QueryProvider.tsx:24-28`, NetInfo ile) **doğru** kurulmuş — iki yönlü çalışıyor. Yani ekip bu desenin nasıl kurulacağını biliyor; eksik olan yalnızca `focusManager`'ın geri dönüş yolu.
- **Sınıf:** Orta (pil/veri, sessiz yanlış güvence).

## 3) DÜŞÜK SEVİYE BUGLAR

### ~~D1. Sosyal giriş butonunun YÜKSEKLİĞİ yatay ölçekle hesaplanıyor~~ — **GERİ ÇEKİLDİ (yanlış alarm)**
- Önceki iddia: `SocialButtonV2.tsx:45` `height: horizontalScale(52)` yükseklik için yanlış eksen kullanıyor.
- **Neden yanlış:** Dosyanın tamamı okunduğunda (`SocialButtonV2.tsx:45-47`) stil şu: `height: horizontalScale(52)` **VE** `width: horizontalScale(52)` **VE** `borderRadius: 100`; içerik yalnızca `<Icon size={20} />`. Bu bir dikdörtgen buton değil, **DAİRESEL İKON BUTONU**. Bir daireyi dairesel tutmanın tek yolu iki ekseni de AYNI ölçek fonksiyonuyla hesaplamaktır; `height` için `verticalScale`, `width` için `horizontalScale` kullanmak cihazdan cihaza değişen bir **elips** üretirdi. Yani mevcut kod bilinçli ve DOĞRU bir tercihtir.
- **Ders:** Tek satıra bakıp (`height: horizontalScale(...)`) desen eşleştirmek, komşu satırdaki `width`'i görmeden kusur üretiyor. Aynı hata B1'de de tekrarlanmıştı (bkz. Bölüm 5).

### D2. Ölçekleme modül yüklenirken donduruluyor — rotasyon/split-screen'de bozulur
- `src/utils/metrics.ts:3` — `Dimensions.get('window')` modül scope'unda bir kez okunuyor; listener yok. Ekran boyutu değişince (döndürme, katlanabilir cihaz, split-screen) tüm `horizontalScale/verticalScale` değerleri bayat kalır.

### D3. Listelerde `key={index}` (20 kullanım)
- Örnekler: `src/screens/PnlAnalysis/components/Filter.tsx:26`, `src/screens/ActivityScreen/components/AccountInfo/index.tsx:60`, `src/screens/Registration/RegFinal/index.tsx:51`, `src/screens/Admin/Users/UserListScreen.tsx:123`, `src/screens/Profiles/SalesHistoryScreen/UnderlineSegmentedPicker.tsx:26`. Sıralı/filtreli listelerde eleman ekleme-çıkarmada yanlış satır güncellenir, animasyon/state karışır.

### D4. Boş catch blokları — hatalar iz bırakmadan yutuluyor (5 nokta)
- `src/screens/MarketScreen/LineChart/Chart.tsx:375`, `src/screens/TerminalScreen/Contents/CryptoContent/components/Chart/index.tsx:351`, `src/hook/useAuth.ts:62`, `src/hook/iap/useIAPController.ts:97`, `src/services/binance/binance.service.ts:157` — `catch {}`. Özellikle IAP (satın alma) ve auth yollarında sessiz yutma teşhisi imkânsızlaştırır.

### D5. 51 adet çıplak `console.log` (logger dışı)
- `grep console.log` → 51 eşleşme (ör. `usePushNotification.ts:227-231`). `createUILogger` altyapısı varken doğrudan log; release'te de akar (O3 ile birleşik).

### ~~D6. `usePresence` cleanup'ında bayat ref~~ — **GERİ ÇEKİLDİ (kod zaten doğru deseni kullanıyor)**
- Önceki iddia: `usePresence.ts:23` cleanup'ta `loggerRef.current` okuyor, ESLint error.
- **GERİ ÇEKME GEREKÇESİ (denetimde DÜZELTİLDİ):** Raporun bir önceki sürümü bu bulguyu "dosyada `loggerRef` diye bir tanım artık yok, 23. satır modül seviyesinde sıradan bir `logger.info`" diyerek geri çekmişti. **Bu gerekçe uydurmaydı** — sonuç doğru, delil yanlıştı. Dosyanın gerçek hâli:
  - `usePresence.ts:9` — `const loggerRef = useRef(createUILogger('Hook:Presence'));` → `loggerRef` **VAR**, silinmemiş.
  - `usePresence.ts:12` — `useEffect(() => { const logger = loggerRef.current; ...` → ref, **effect'in ilk satırında yerel bir değişkene yakalanıyor**.
  - `usePresence.ts:23` — cleanup içindeki `logger.info('Unsubscribing presence topic')` çağrısı, modül seviyesindeki bir logger'ı değil, **effect başında yakalanan o yerel `logger`'ı** kullanıyor.
- **Bulgu neden yine de geçersiz:** "Cleanup'ta bayat ref" uyarısının varlık sebebi, cleanup çalıştığı anda `ref.current`'ın effect'in kurulduğu andakinden farklı olabilmesidir. Burada cleanup `ref.current`'ı **okumuyor**; effect başında yakalanmış değeri closure'dan kullanıyor. Bu tam olarak `react-hooks/exhaustive-deps` kuralının kendi uyarı metninde **önerdiği düzeltmedir** ("copy `ref.current` to a variable inside the effect"). Yani kod, kuralın istediği deseni zaten uygulamış durumda — bug değil, doğru uygulanmış bir kalıp.
- **Teyit:** Güncel `npx eslint src` bu dosya için **SIFIR mesaj** üretiyor (D14'teki gerçek 10 `exhaustive-deps` ERROR listesinde `usePresence.ts` yok).
- **İkinci dereceden ders (Ö8'e ek):** Ö8'de "bayat araç çıktısından kopyalanan iddia" hatası belgelenmişti. Bu madde bir üst katmanı gösteriyor: **geri çekme gerekçesinin kendisi de doğrulanmamış olabilir.** Bir iddiayı çürütürken üretilen delil, iddiayı kurarken üretilen delille aynı standarda tabidir; "bulgu düştü" sonucu doğru çıktığı için gerekçe kontrol edilmeden bırakılmış. Sonuç doğru olduğunda gerekçenin denetlenmemesi, denetimin kör noktasıdır.

### ~~D7. `NetworkBarrier` ve `ThemedCoinPrice` eksik effect bağımlılıkları~~ — **GERİ ÇEKİLDİ (yanlış alarm ×2)**
- `ThemedCoinPrice.tsx:73`: deps dizisi **tam** — `[price, direction, showFlash, flashOpacity]`. "Eksik" denen `flashOpacity` dizide zaten VAR.
- `NetworkBarrier.tsx:34`: o satır `}, [t]);` — `showBlockingSheet` fonksiyonunun kapanışı. İddia edilen `handleRecovery` effect'i orada değil. Dosyanın güncel lint çıktısı yalnız 2× `no-inline-styles` (satır 24, 45) uyarısı; hiçbir `exhaustive-deps` mesajı yok.
- Her iki alt iddia da "ESLint'te ERROR seviyesinde" diye sunulmuştu; güncel lint'te ikisi de yok.

### ~~D8. Admin ekranlarında bayat fetch closure'ları~~ — **GERİ ÇEKİLDİ (yanlış alarm ×3)**
- Üç alt iddianın **üçü de** kod okumasıyla çürüdü:
  - `UserListScreen.tsx:79` → o satır `fetchUsers` useCallback'inin deps'i: `[cursor, search]`. Effect değil, eksiklik değil.
  - `UserDetailScreen.tsx:84` → `}, [userId, fetchUserStart]);` — "eksik" denen `fetchUserStart` dizide VAR.
  - `SalesHistoryScreen/index.tsx:95` → deps dizisi `fetchNextListings`, `fetchNextIncoming`, `fetchNextOutgoing`'ün **üçünü de** içeriyor.
- Üç dosyanın hiçbirinde güncel lint `exhaustive-deps` mesajı üretmiyor. Bölümün tamamı geçersiz.

### D9. iOS'a özgü `Menlo` fontu Android'de sessizce düşer
- `src/screens/ProScreen/components/ProLockedScreen/index.tsx:62` ve `MatrixColumn.tsx:138` — `fontFamily: 'Menlo'` Android'de yok; sistem varsayılanına düşer, "matrix" monospace efekti Android'de bozuk (platform kontrolü/`monospace` alternatifi yok).

### D10. `useAuth` bootstrap logu guard'dan önce
- `src/hook/useAuth.ts:19` — "Bootstrapping" logu `bootstrapped` kontrolünden önce; her mount'ta yazılır (K2'nin yan bulgusu; log gürültüsü + kullanıcı email/uid içeriği `useAuth.ts:27-30`).

### D11. RegFinal'deki yasal bağlantılar çeviri METNİYLE eşleştiriliyor
- `src/screens/Registration/RegFinal/index.tsx:36-48` — `handlers` sözlüğü `'Terms of Use'`, `'Kullanım Koşulları'` gibi GÖRÜNEN metin anahtarlarıyla kurulmuş; çeviri metni değişirse linkler sessizce ölür (onPress undefined). Canlıda bugün çalışıyor (`33-terms.png`) ama kırılgan.

### D12. Manifest'te `attributionTag` bildirilmemiş
- Canlı logcat: `E AppOps: attributionTag not declared in manifest of com.pcs.cryptohighway` (tekrarlı). `android/app/src/main/AndroidManifest.xml`'de kullanılan attribution tag'i tanımlı değil; AppOps istatistikleri yanlış hesaba yazılır.

### D13. i18n kaynak paketi açılışta komple logcat'e dökülüyor (CANLI TESTTE BULUNDU)
- Boot logcat'inde tüm `en`/`tr` çeviri ağacı satır satır loglandı ("[TOO BIG formatValueCalls 25X exceeded limit]" satırlarıyla yüzlerce satır) ve `'API_URL -> https://api.cryptohighway.app'` config değeri loglandı. Kaynak: i18n init logu (`src/localization/` init'i, O3'teki susturulmamış console ile birleşiyor). Açılışı yavaşlatır, logları kirletir.

### D14. GERÇEK eksik effect bağımlılıkları — 10 adet, hepsi ESLint ERROR (D6/D7/D8'in yerine geçer)
- Bu oturumda koşulan `npx eslint src` çıktısında **tam olarak 10 adet `react-hooks/exhaustive-deps` ERROR'u** var. Raporun önceki sürümünde bunların **hiçbiri** yoktu; onun yerine kodda karşılığı olmayan 6 iddia (D6/D7/D8) listelenmişti. Gerçek liste:

| # | Dosya:satır |
|---|---|
| 1-3 | `src/components/LFA/OnegetsuIndicator.tsx:203`, `:224`, `:249` |
| 4 | `src/components/Sheet/SubscriptionBody/icons.tsx:43` |
| 5 | `src/screens/Admin/Notifications/CampaignDetailScreen.tsx:84` |
| 6 | `src/screens/LastTransactionScreen/index.tsx:63` |
| 7 | `src/screens/TerminalScreen/Contents/CryptoContent/components/TradeList/index.tsx:145` |
| 8 | `src/screens/TerminalScreen/Contents/MerchantContent/components/Action/index.tsx:164` |
| 9 | `src/screens/TerminalScreen/Contents/SignalContent/components/RingChart.tsx:143` |
| 10 | `src/screens/TerminalScreen/Contents/SignalContent/components/SignalLeaderboardSheet.tsx:38` |

- **Yoğunlaşma anlamlı:** 3'ü tek bir bileşende (`OnegetsuIndicator`, LFA oyun katmanı), 4'ü Terminal ekranının canlı veri bileşenlerinde (`TradeList`, `MerchantContent/Action`, `RingChart`, `SignalLeaderboardSheet`) — yani **canlı fiyat/işlem verisi gösteren yerlerde bayat closure riski**, ki bu sınıfta bir hata kullanıcıya donmuş/yanlış sayı gösterir.
- **Sınıf:** Düşük-Orta (tek tek düşük, dağılımı riskli).

### D15. Coin ikonları sürüm pinlenmemiş CDN dalından çekiliyor
- **Kanıt:** `src/components/CoinIcon.tsx:25` — `https://cdn.jsdelivr.net/gh/spothq/cryptocurrency-icons@master/32/color/${base}.png`. Ref olarak **`@master`** (hareketli dal) kullanılmış; sabit bir tag/commit SHA değil.
- **Mekanizma:** Upstream repo dosya yolunu, adlandırmayı veya dizin yapısını değiştirdiğinde — ya da dal silindiğinde/yeniden adlandırıldığında — uygulama sürüm çıkmadan, hiçbir kod değişmeden ikonları kaybeder. jsDelivr `@master` isteklerini kısa TTL ile önbelleklediği için kırılma yayılır. Ayrıca K8'deki gibi: offline'da ikon yok, fallback görünürlüğü ilgili bileşene bağlı.
- **Düzeltme yönü:** ya sabit bir tag'e pinle (`@1.0.0`), ya ikonları bundle'a al.
- **Sınıf:** Orta (sessiz, uzaktan tetiklenen kırılma).

## 4) RENK BOZUKLUKLARI (Tema Dışı Hard-Coded Renkler)

**Genel tablo:** `src/theme/colors.ts` (92 satır palet) + `ThemeProvider` (dark/light) mevcut; buna rağmen **tema dışında 429 hard-coded hex** kullanımı, **117 dosyaya** yayılmış durumda (`grep -rnoE '#[0-9a-fA-F]{3,8}' src`, `theme/` hariç). **261 dosya** `COLORS`'ı doğrudan import ederken yalnız **204 dosya** `useTheme()` kullanıyor — tema sistemi yarıya bölünmüş durumda. *(Sayılar bu düzeltme turunda yeniden ölçüldü; önceki sürümdeki 394 / 240 değerleri düşük kalıyordu.)*

### R1. Palet değerlerinin "elle kopyalanmış" duplikatları (tek kaynak ilkesi kırık)
En sık tekrarlanan tema dışı hex'ler ve palet karşılıkları:
- `#FFD700` ×29 → palet zaten `lfaGold` (`colors.ts:88`) — ör. `src/components/Sheet/SubscriptionBody/SubscriptionBody.tsx:162` gradyanı. (Önceki sürümde ×20 yazılmıştı.)
- `#121212` ×9 → `COLORS.black`; `#031822` ×9 → `COLORS.black2`; `#00B37A` ×8 → `COLORS.pnlPositive`; `#FB2C36` ×7 → `COLORS.error`; `#20FFEA` ×6 → `COLORS.cyan`.
- Palet değişse bu kopyalar değişmez → ekranlar arasında ton kayması garantili.

### R2. `TerminalProScreen` kendi ayrık paletini tanımlıyor — **LATENT (kullanıcıya bugün yansımıyor)**
- `src/screens/TerminalProScreen/styles.ts:20-24` — `bgPrimary '#0A0A0C'`, `bgSecondary '#101014'`, `bgTertiary '#16161A'`, `bgCard '#1C1C22'`, `bgHover '#222228'` (dosyada toplam 26 hard-coded hex). Uygulamanın geri kalanı `#031822` (black2) mavi-siyah zemin kullanırken burada nötr-siyah bir palet tanımlanmış.
- **ŞİDDET DÜŞÜRÜLDÜ — önceki "ekran geçişinde zemin rengi atlar" ifadesi yanlıştı:** Bu paleti TÜKETEN ekran `TerminalProScreen/index.tsx` **rotasız/ölü** (bkz. Ö1); hiçbir navigatörde kayıtlı değil, kullanıcı oraya gidemiyor. Klasörün canlı tek üyesi `TradePairDetailScreen` (`MainNavigator.tsx:100`) ve o da zeminini `theme.colors.background2` ile boyuyor (`TradePairDetailScreen.tsx:69`) — yani tema uyumlu. Sonuç: **bugün hiçbir kullanıcı "zemin rengi atlaması" yaşamıyor.**
- **Neden hâlâ raporda:** Latent borç. Ölü ekran bir gün rotaya bağlanırsa ya da bu `styles.ts` başka ekranlarca import edilirse tutarsızlık anında görünür hale gelir. Şu anki sınıfı: **kod sağlığı sorunu, kullanıcı etkisi YOK.**

### R3. Abonelik sheet'i tamamen tema dışı
- `src/components/Sheet/SubscriptionBody/SubscriptionBody.tsx` (20 hex) + `styles.ts` (10 hex): `:204-205` seçili plan gradyanı `['#1A5D3A','#0D3D25',...]` (palette olmayan yeşiller), `:238,244` metin `#A0A0A0` (palet muted'ları `#BEBEBE/#8E8E8E` — üçüncü bir gri türetilmiş). Para istenen ekranın renkleri marka paletinden kopuk.

### R4. Sinyal bileşenlerinde PnL renkleri elle
- `src/screens/TerminalScreen/Contents/SignalContent/components/RingChart.tsx:164,167` — pozitif `#00B37A`, negatif `#FB2C36` hard-coded (tema `trade.buy/sell` ve `pnlPositive/pnlNegative` tanımlıyken). `CurrentMarket.tsx` (8), `SignalLeaderboardSheet.tsx` (11), `executeToast.ts` (8) aynı desende. PnL yeşili uygulama genelinde 4 farklı ton: `#32D77E` (success), `#29C78A` (pnlGreen), `#00B37A` (pnlPositive), `#00CD87` (tradeBuy) — bu bileşenler bunlara 5.'yi ekliyor.

### R5. Palet dışı "yabancı" renkler
- `#2DD4A8` ×11, `#00FFFF` ×12, `#8B5CF6` ×6, `#FF4500` ×5 — hiçbiri palet üyesi değil (LFA/oyun bileşenleri: `src/components/LFA/*`, `LFAScreen/styles.ts` 18 hex, `LFAInfoModal.tsx` 18 hex). LFA ekran ailesi görsel olarak ayrı bir uygulama gibi.

### R6. Light tema ölü — ama yarım bırakılmış riskli altyapı duruyor
- `src/providers/ThemeProvider/theme.tsx:81` `lightTheme` tanımlı, `ThemeProvider.tsx:55` `toggleTheme` export ediyor; ancak `toggleTheme`'i çağıran TEK BİR UI yok (grep: 0). 261 dosyanın `COLORS`'ı (koyu değerler) doğrudan import ettiği düşünülürse light tema bir gün açılırsa ekranların çoğu koyu kalır, yalnız `useTheme` kullanan yarısı beyazlar → yamalı bohça. Ya light tema tamamlanmalı ya kaldırılmalı.

## 5) AUTHENTIC OLMAYAN TUŞLAR VE ÖĞELER

**Referans bileşen:** `src/components/Button.tsx` — yükseklik `verticalScale(60)`, `borderRadius: moderateScale(8)`, `Inter-Bold 16`, `activeOpacity 0.8`, loading state'li (56 dosya kullanıyor). Sorun: uygulamada bu standardın YANINDA en az 5 ayrı buton dili yaşıyor.

### ~~B1. Auth yığınında iki farklı buton dili aynı ekranda~~ — **GERİ ÇEKİLDİ (yanlış okuma)**
- Önceki iddia: SignIn ekranında `SocialButtonV2` (h52, radius 100) ile `Button` (h60, radius 8) yan yana durup "iki farklı buton dili" oluşturuyor.
- **Neden yanlış:** `SocialButtonV2` 52×52 **dairesel ikon butonu** (D1'de ayrıntılı) — dikdörtgen bir CTA değil. "İkon butonları satırı + altında tam genişlikte ana CTA" düzeni, mobil auth ekranlarının **standart ve kasıtlı** desenidir; bir daireyle bir dikdörtgen CTA'yı "aynı rol, farklı dil" diye karşılaştırmak kategori hatası. `borderRadius: 100` da hap değil, daireyi kapatan değer.
- **Ne kalıyor:** SignIn ekranındaki asıl yükseklik tutarsızlığı sosyal butonlarda değil: ana CTA'lar `SignInScreen/index.tsx:114` ve tüm Registration akışı `verticalScale(52)` ezmesi kullanırken (`Registration/shared/styles.ts:23`, Reg{Email,Name,Otp,Username,Password,Avatar,Final}, `OnboardingScreen/index.tsx:143,155`, `LoginForm.tsx:155`), `Button.tsx`'in kendi varsayılanı `verticalScale(60)`. Yani **standart bileşen, en çok kullanıldığı akışta neredeyse her seferinde ezilerek kullanılıyor** — gerçek kusur bu, aşağıda B3'te ölçüldü.

### B2. Köşe yarıçapı anarşisi — **64 ayrık değer** (önceki "15+" ifadesi ciddi eksik sayımdı)
- `borderRadius` atamaları sayıldığında **64 farklı ayrık değer** kullanılıyor (`grep -rhoE 'borderRadius: *[A-Za-z]*\(?[0-9]+\)?' src | sort -u | wc -l` → 64). Önceki sürümdeki "15+ değer", yalnızca en sık 13 değeri listeleyip geri kalanını görmemekten kaynaklanan bir eksik ifadeydi; gerçek dağılımın uzun kuyruğu tam 64'e uzanıyor.
- En sık olanlar: `moderateScale(16)` ×60, `moderateScale(12)` ×60, `(8)` ×56, `(4)` ×34, `(18)` ×32, `999` ×30, `100` ×22, `(6)` ×20, `(14)` ×18, `(10)` ×18, `(24)` ×15, `(22)` ×12, `(20)` ×11 — ve bunların ardından çıplak `4`, `2`, `moderateScale(2)`, `horizontalScale(16)`, `horizontalScale(12)`, `moderateScale(28)`, `moderateScale(32)` gibi **51 değerlik bir kuyruk daha**. Üstelik aynı görsel sonuç için üç ayrı ölçek fonksiyonu (`moderateScale` / `horizontalScale` / çıplak sayı) karışık kullanılıyor.
- 2-3 radius token'ı olması gereken yerde 64 serbest değer: butonlar ve kartlar ekrandan ekrana farklı "markaya" ait görünüyor.

### B3. Buton yüksekliği standardı yok — **yeniden sayıldı, önceki sayım şişkindi**
- **Önceki sürümün hatası:** "`verticalScale(40)` ×15 buton" sayımı `grep` sonucunu filtrelemeden buton saymıştı. Gerçekte o 15 eşleşmenin ezici çoğunluğu **buton değil**: `paddingBottom: verticalScale(40)` (liste dipliği — `CoinListBody.tsx:152`, `OnboardingScreen/styles.ts:42`, `LFALaserScreen/styles.ts:16,36`, 8 ayrı Admin ekranı), `<Spacer height={verticalScale(40)} />` (`VerifyOtpScreen:146`, `RegOtp:43`, `FPOtp:68`), saf boşluk elemanı `<View style={{height: verticalScale(40)}} />` (`LFA/LFAInfoModal.tsx:138`) ve `paddingTop` hesabı (`LFALaserScreen/index.tsx:22`). **Gerçek 40 yüksekliğinde dokunulabilir eleman sayısı: 2** — ve ikisi de ölü `TerminalProScreen/index.tsx:355,368-369` içinde. Yani **"40'lık butonlar 48dp erişilebilirlik sınırının altında" sonucu bu veriden ÇIKMIYOR**; canlı akışta 40'lık buton pratikte yok.
- **Gerçek bulgu (temizlenmiş sayımla):** Asıl tutarsızlık 40'ta değil, **52 ile 60 arasında**. `verticalScale(52)` gerçekten CTA yüksekliği olarak kullanılıyor (Registration'ın 7 ekranı + `shared/styles.ts:23`, `SignInScreen:114`, `Onboarding:143,155`, `LoginForm.tsx:155`, `ForgotPassword/shared/styles.ts:11`, `FPResult/styles.ts:48`, `SignalApplyScreen:167,240`, `CreateOrderScreen/styles.ts:19,39`) — yani **auth/registration evreninin fiili standardı 52**, oysa ortak `Button.tsx` bileşeninin varsayılanı **60**. İki standart aynı anda yürürlükte; her ekran birini inline style ile eziyor.
- **Sonuç:** Sorun "dokunma hedefi çok küçük" değil, "**tek bir buton yüksekliği token'ı yok, bileşenin varsayılanı düzenli olarak ezilliyor**". Erişilebilirlik iddiası bu bölümden çekildi (dayanağı yoktu); tutarlılık iddiası ölçümle korunuyor.

### B8. Varsayılan avatar üçüncü taraf "rastgele yüz" servisinden geliyor (`i.pravatar.cc`)
- **Kanıt:** `src/components/TabHeader.tsx:12` ve `src/navigations/components/ProfileHeader.tsx:17` — `const DEFAULT_AVATAR = 'https://i.pravatar.cc/100?img=3';`, kullanım `TabHeader.tsx:56` ve `ProfileHeader.tsx:54`.
- **Neden burada:** Bu, tanımı gereği "authentic olmayan öğe" — kullanıcının kimliğini temsil eden yerde **tanımadığı, gerçek bir yabancıya ait bir stok fotoğraf** duruyor. Avatarı olmayan HER kullanıcı, uygulamanın en görünür iki yerinde (tab başlığı ve profil başlığı) kendi yerine bu yüzü görüyor.
- **Üç ayrı sorun:**
  1. **Gizlilik/IP sızıntısı:** Avatarsız her kullanıcının cihazı, uygulama her açıldığında `pravatar.cc`'ye istek atar — IP adresi ve istek zamanlaması, uygulamayla hiçbir sözleşmesi olmayan bir üçüncü tarafa gider. Prod bir finans uygulaması için savunulamaz.
  2. **Offline'da kırık başlık:** Ağ yokken varsayılan avatar hiç yüklenmez; yerel bir placeholder asset olmadığı için başlık boş/kırık kalır (K8 ve D15 ile aynı desen: yerel olması gereken varlıklar uzaktan çekiliyor).
  3. **Marka/UX:** `pravatar.cc` bir geliştirme/mock aracıdır. Prod kodunda bulunması, bu satırların prototipten temizlenmeden çıktığını gösteriyor.
- **Düzeltme yönü:** paketlenmiş yerel bir varsayılan avatar (ya da baş harflerden üretilen yerel bir placeholder).

### B4. Geri butonu üç ayrı gerçeklik
- Ana desen: `SubHeader` bileşeni ile ikonlu geri. Ama `src/screens/LFALaserScreen/index.tsx:29` kendi butonunu kurup içine hard-coded `"← Geri Dön"` METNİ yazıyor (i18n yok, ikon yerine unicode ok). Onboarding/registration akışı ise kendi başlık düzenini kullanıyor. Aynı eylem üç farklı görsel dil.

### B5. Ölü/ikiz buton bileşenleri karışıklığı
- `src/components/GradientButton.tsx` ve `src/components/AddItemButton.tsx` — hiçbir yerden import edilmiyor (ölü). `src/components/Auth/SocialButton.tsx` (v1, içinde Android'e yabancı `fontFamily: 'Roboto'`, satır 63) da kullanılmamış; yerini `SocialButtonV2` almış ama v1 silinmemiş. Yeni geliştirici hangisinin "authentic" olduğunu bilemez — tutarsızlık böyle ürüyor.

### B6. Satın alma CTA'ları ayrı evren
- `SubscriptionBody.tsx:313,317` — "Plan Seçilemiyor"/"Premium'a Geç" butonları hard-coded Türkçe (EN kullanıcıya da TR görünür) + R3'teki tema dışı renkler + kendi stil tanımı; ortak `Button` kullanılmamış. En kritik dönüşüm butonu, uygulamanın en az standart butonu.

### B7. Devre dışı CTA'lar "buton" gibi görünmüyor + neden pasif olduğu söylenmiyor (CANLI TESTTE DOĞRULANDI)
- `14-reg-1.png` / `20-fp-temiz.png` / `28-regavatar.png`: "Continue" / "Send Code" / "Select Avatar" pasifken koyu zemin üstünde koyu turkuaz metin — kontrast o kadar düşük ki buton ölü alan sanılıyor; aktif "Register"/"Start" ise parlak cam göbeği (`10-tekrar-acilis.png`, `32-regfinal.png`). Geçersiz e-posta yazıldığında buton pasif kalıyor ama NEDEN bilgisi verilmiyor (`15-reg-gecersiz.png`); `useRegEmail.ts:15,21-24`'teki "invalid" hata metni, buton `isFilled` olmadan tıklanamadığı için fiilen ERİŞİLMEZ — kullanıcıya hiç gösterilemeyen ölü doğrulama mesajı.

## 6) DİĞER UX SORUNLARI

### U1. Dil karması: İngilizce arayüzde Türkçe metin adacıkları
- Hard-coded TR metinler: `src/screens/LfaEquipmentScreen/index.tsx:130` ("Yükleniyor..."), `src/screens/Profiles/WalletScreen/index.tsx:247,274,282` ("Açık Pozisyonlar", "Sahip Olduğunuz Item'ler", "Henüz item yok"), `src/screens/LFAScreen/index.tsx:462-493` (tüm yardım içeriği), `src/screens/LFALaserScreen/index.tsx:29` ("← Geri Dön"), `src/components/Sheet/SubscriptionBody/SubscriptionBody.tsx:125,214,262,313,317` ("Plan bulunamadı", "AKTİF", "/yıl", "Plan Seçilemiyor", "Premium'a Geç"). i18next altyapısı (EN+TR) varken EN kullanıcı ödeme ekranında Türkçe görür. Ters yönde `useIAPController.ts:65,76,96` hard-coded İngilizce.

### U2. Erişilebilirlik fiilen yok
- Tüm src'de yalnız 2 `accessibilityLabel/accessibilityRole` kullanımı var (719 dosyada). İkon-butonlar (geri, kapat, tab'lar) ekran okuyucuda isimsiz. *(Not: önceki sürümdeki "B3'teki 40px butonlar dokunma hedefinin altında" eki geri çekildi — B3 yeniden sayıldığında canlı akışta 40 yüksekliğinde buton bulunmadığı görüldü. Erişilebilirlik boşluğu etiketsizlikten kaynaklanıyor, boyuttan değil.)*

### U3. Çökme sonrası kullanıcı deneyimi: doğrudan kapanış
- Depoda hiçbir ErrorBoundary yok (`componentDidCatch`/`getDerivedStateFromError` grep: 0) ve Crashlytics/Sentry benzeri bir crash raporlayıcı da yok (grep: 0). K6 gibi bir render hatasında kullanıcı açıklamasız kapanma yaşar, ekip hatayı hiç görmez.

### U4. Arama/sayfalamada ağır veri maliyeti hissi
- O12'deki tam-liste indirme (`binance.service.ts:275-328`) kullanıcı tarafında yavaş arama, geç dolan listeler ve yüksek veri tüketimi olarak hissedilir; önbellek/debounce görülmedi.

### U5. Klavye yönetimi ekran ekran farklı
- 17 dosyada `KeyboardAvoidingView` var; kalan form ekranları (ör. bazı Admin formları) korumasız. Davranış tutarlılığı yok.

### U6. Bildirim banner'ının içeriği yarışta silinebiliyor (O6) + dokununca hiçbir şey olmaması (K4) birleşince bildirim sistemi kullanıcı gözünde "süs".

### U7. Avatar seçim ekranı ~10 sn boş daireler gösteriyor — yükleme göstergesi yok (CANLI TESTTE BULUNDU)
- İlk açılışta "Robotic" sekmesinin 9 avatarı ve üstteki önizleme dairesi tamamen BOŞ gri daireler olarak kaldı (`28-regavatar.png`, `29-avatar-bekleme.png`); spinner/skeleton/hata mesajı yok. Görseller (AI üretimi büyük resimler) ancak ikinci ziyarette göründü (`31-avatar-robotic2.png`). "Humans" sekmesi daha hızlı yüklendi (`30-avatar-humans.png`). `src/screens/Registration/RegAvatar/` görselleri için loading state eksik; resim boyutları optimize edilmemiş.

### U8. Başarısız girişten sonra sistem "şifreyi kaydet?" diyor (CANLI TESTTE BULUNDU)
- Sahte kimlikle giriş REDDEDİLDİKTEN sonra Google Password Manager "Save password?" sheet'i açıldı ve GEÇERSİZ kimlik bilgisini kaydetmeyi önerdi (`19-fp-email.png` üzerinde görülüyor). Giriş formu autofill oturumunu hatada iptal etmiyor (`LoginForm.tsx` input'larında autofill yönetimi yok); kullanıcı yanlış şifreyi kaydedip kilitlenebilir.

### U9. Sözcük dağarcığı tutarsız + yazım hataları (CANLI TESTTE DOĞRULANDI)
- Aynı akışta üç terim: Onboarding'de "Login" (`13-onboarding-alt.png`), ekran başlığı "Sign in", footer "Sign Up"/"Sign In". CTA'lar da tutarsız: "Continue" (RegEmail/RegUsername) vs "Create Password" (RegPassword) vs "Select Avatar" vs "Send Code". Yazım hatası: `src/localization/locales/en.json:39,65` — "acoount" ("Don't have an acoount ? " canlıda görüldü, `18-signin-hata.png` altı); soru işaretinden önce fazla boşluk. RegEmail footer'ı ise doğru "account" yazıyor (`14-reg-1.png`) — aynı cümle iki farklı kaynaktan geliyor.

### U10. Onboarding 3. sayfa: başka ürünün ekran görüntüsü + sağdan kesik içerik (CANLI TESTTE BULUNDU)
- Sayfa görseli Jupiter (Solana) uygulamasının arayüzü: "JUPITER TRIGGER — New Proposal: DAO Resolution", JUP/JupSOL/Fartcoin/PENGU listesi (`12-onboarding-3.png`). Kendi ürünü tanıtması gereken onboarding'de rakip/yabancı ürün ekranı; ayrıca tablo sağ kenardan kesiliyor ("Vo…", "$4…", "$83…"). 2. sayfada donut+balta+boş hap görseli bağlamsız (`11-onboarding-2.png`); 1. sayfada Stake/Perps/DRiP çiplerinin ÜÇÜ de aynı uçak ikonunu kullanıyor (`10-tekrar-acilis.png`).

### U11. i18n eksik anahtar: sidebar "Refinement" her iki dilde de yok (CANLI LOGCAT'TE BULUNDU)
- Logcat her açılışta `i18next::translator: missingKey 'sidebar.sections.inventory.refinement'` basıyor; anahtar `en.json`'da da `tr.json`'da da YOK (grep 0). `src/components/Sidebar/index.tsx:313` hard-coded `'Refinement'` fallback'ine düşüyor → TR kullanıcı da İngilizce görür.

### U12. RegFinal görsel kompozisyonu: seçilen avatar, arka plan illüstrasyonundaki karakterin yüzünün ÜSTÜNE biniyor (`32-regfinal.png`) — turuncu insan avatarı, uzaylı-kedi karakterinin kafasını kapatan yapışkan çıkartma gibi duruyor; "Forgot password?" satırındaki ikon bir BALIK (`LoginForm.tsx:141`, `name="fish"`) — bağlamla ilgisiz ikon seçimi.

## 7) EKSİKLER

### E1. Global 401/oturum düşmesi yakalayıcısı yok
- `src/services/apiClient.ts` içinde 401/Unauthorized'a özel hiçbir dal yok (grep: 0). Token geçersizleşince her ekran kendi başına hata alır; otomatik yeniden-login/çıkış akışı yok (K2 ile birleşince kullanıcı limbo'da kalır).

### E2. ErrorBoundary yok — tek render hatası tüm uygulamayı indirir (kanıt U3'te; `App.tsx` seviyesinde dahi yok).

### E3. Crash/hata raporlama servisi yok — prod'daki tek "telemetri", K1'deki riskli `console.error → /logs/error` köprüsü.

### E4. Test altyapısı fiilen sıfır VE kırık
- Tek test dosyası `__tests__/App.test.tsx` (RN şablon smoke testi). `yarn test` ÇALIŞMIYOR: "SyntaxError: Cannot use import statement outside a module" (jest transformIgnorePatterns ESM bağımlılıkları için ayarlanmamış) → **1 suite failed, 0 test koştu**. 719 kaynak dosya / 0 çalışan test; K1-K6 sınıfı regresyonları yakalayacak hiçbir ağ yok.

### E5. Deep linking yapılandırılmamış
- `NavigationContainer`'da `linking` prop'u yok (grep: 0). Bildirimden/harici linkten içeriğe gitme (K4) için zemin de hazır değil.

### E6. Açılışta başarısız profil isteği için retry/backoff yok (K3'ün eksik-yapı yüzü); `spacing.ts` token dosyası BOŞ (0 satır, 0 import) — boşluk değerleri 719 dosyada serbest.

### E7. Push bildirimlerinde arka plan/kapalı-uygulama açılış işleyicileri yok (`onNotificationOpenedApp`/`getInitialNotification` grep: 0; K4'ün eksik yüzü).

## 8) BOZUK YAPILAR / ÖLÜ KOD

### Ö1. Navigatöre bağlı olmayan **en az 9 ölü ekran (~1.900 satır)**
*(Önceki sürüm "6 ekran / ~1.032 satır" diyordu; sayım eksikti — aşağıdaki üç ekran atlanmıştı.)*
- **Önceden tespit edilen 6 (~1.032 satır):** `src/screens/TestScreen/`, `src/screens/ProPlaceholderScreen.tsx`, `src/screens/TerminalScreenV2/`, `src/screens/ForgotPasswordScreen/` (aktif akış `src/screens/ForgotPassword/` — isim ikizi kafa karıştırıcı), `src/screens/CraftBrowserScreen/`, `src/screens/PVPArenaScreen/` — dışarıdan 0 referans.
- **EKLENEN — `src/screens/Admin/RewardCampaigns/` (446 satır):** `RewardCampaignHomeScreen.tsx` (130 satır) + `RewardCampaignListScreen.tsx` (316 satır). Hiçbir navigatörde kayıtlı değil, hiçbir yerden import edilmiyor. **En dikkat çekici yanı:** arkalarında eksiksiz bir servis katmanı duruyor — `src/services/admin/rewardCampaignManagement/rewardCampaignManagement.service.ts` (get/getById/create/update fonksiyonları) + `.types.ts`. Yani backend sözleşmesi, tip tanımları ve iki ekran yazılmış, ama özellik hiç bağlanmamış. Bu, "unutulmuş dosya" değil, **yarım kalmış bir özellik dikeyi**; servis fonksiyonları da ekranlarla birlikte ölü.
- **EKLENEN — `src/screens/TerminalProScreen/index.tsx` (415 satır):** Rotasız. Klasördeki 15 dosyadan yalnızca `TradePairDetailScreen` canlı rotada (`MainNavigator.tsx:18,100-101`); ana `index.tsx` hiçbir navigatörde yok. R2'deki `#0A0A0C` paletini tanımlayan ve tüketen ekran budur — R2'nin "latent" sınıflandırması buradan geliyor.
- **Toplam:** 6 + 3 = **9 ekran, ~1.893 satır** ölü ekran kodu, artı ölü servis katmanı. Bu, kod tabanının %2'sinden fazlası.

### Ö2. Kayıtlı ama ulaşılamayan ekran
- `LinkSolanaWalletScreen` `MainNavigator.tsx:60-61`'de kayıtlı, üstünde `:58` TODO ("ileriki update"); uygulama içinden `navigate('LinkSolanaWallet')` çağrısı 0. Ekran gemide ama kapısı yok.

### Ö3. Çift hook klasörü: `src/hook/` (≈30 modül) ve `src/hooks/` (4 modül)
- Aynı repo iki convention taşıyor; `src/contexts/` ise tamamen BOŞ klasör. Yeni kod nereye yazılacağı belirsiz.

### Ö4. Ölü bileşenler
- `src/components/GradientButton.tsx`, `src/components/AddItemButton.tsx`, `src/components/Auth/SocialButton.tsx` (v1) — 0 referans (B5). `lightTheme` + `toggleTheme` çağrılmayan API (R6).

### Ö5. Font varlık şişkinliği ve karışımı
- `android/app/src/main/assets/fonts/` içinde 18 DMSans + 18 Inter TTF gömülü. Kod 8 yerde DMSans kullanıyor (ForgotPassword akışı, eslint çıktısındaki inline-style'lar), 2 yerde iOS-only `Menlo` (D9), 1 yerde `Roboto`. Marka fontu Inter'ken ikinci aile hem APK şişiriyor hem tipografi tutarlılığını bozuyor.

### Ö6. Depoya commit edilmiş geliştirici artıkları
- Kökte `eslint-errors-unstable.txt`, `eslint_output.txt`, `eslint_terminal.json`, `eslint_terminal_utf8.json`, `venv/`, `diagnostics/`, `fix_adb_wsl.sh`, `dev.sh`, `figma-export.png`. ESLint çıktıları Windows yolundan (`C:\CryptoHighwayRN`) üretilmiş — başka makinenin bayat çıktısı repoda duruyor.
- **EKLENDİ — `android/app/google-services.json` git'te İZLENİYOR:** `git ls-files --error-unmatch android/app/google-services.json` → dosya versiyon kontrolünde. İçinde Firebase proje kimliği, `project_number`, `mobilesdk_app_id` ve **Android API anahtarı** bulunur. Bu dosyanın istemci tarafı olduğu ve tek başına yetki vermediği doğrudur, ancak repoya erişen herkese prod Firebase projesinin tam adresini verir; anahtar kısıtlaması (SHA-1 / paket adı) doğru yapılandırılmamışsa kötüye kullanılabilir ve anahtar rotasyonu gerektiğinde git geçmişinden temizlenmesi gerekir.
- **Asıl mesele tutarsızlık:** `.env` DOĞRU şekilde ignore edilmiş (`.gitignore:78`). Yani ekip sır yönetimini biliyor, ama kuralı Firebase yapılandırmasına uygulamamış. **Metodoloji notu:** Raporun önceki sürümü "sır taraması yapıldı" iddiasında bulunurken hiçbir dosyanın **VCS durumuna** bakmamıştı — sır taraması, dosyanın içeriği kadar dosyanın izlenip izlenmediğini de kontrol etmeyi gerektirir. Bu bulgu o boşluğun ürünü.

### Ö7. ESLint çıktılarının değerlendirmesi (commit edilmiş vs güncel)
- Commit edilmiş `eslint_output.txt`: **281 problem (8 error, 273 warning)**. Bu taramada çalıştırılan güncel `npx eslint src`: **320 problem (71 error, 249 warning)** — hata sayısı 8'den 71'e çıkmış, dosyadaki tablo gerçeği yansıtmıyor.
- **Güncel 71 error'un TAM dağılımı (`-f json` ile sayıldı):**
  - `@typescript-eslint/no-unused-vars` — **43**
  - `react-hooks/rules-of-hooks` — **18** (17'si `UnityGameLayer.tsx`, 1'i `InventoryScreen/index.tsx:127` → K6)
  - `react-hooks/exhaustive-deps` — **10** (tam listesi D14'te; `useSubscriptionController.ts` bu listede **YOK**)
- Uyarıların gövdesi `react-native/no-inline-styles` + `no-color-literals` (Bölüm 4'ün lint karşılığı). Sonuç: lint sinyali üretiliyor ama tüketilmiyor; CI kapısı yok.
- **DÜZELTME:** Önceki sürümde bu maddede "K5'teki `useSubscriptionController.ts:199` dahil — döngünün lint'te AYLARDIR görünür olduğunu gösteriyor" yazıyordu. **Bu ifade yanlıştı.** `useSubscriptionController.ts` güncel lint çıktısında **hiçbir mesaj almıyor** (0 error, 0 warning). Ayrıntısı Ö8'de.

### Ö8. METODOLOJİ HATASI — bu raporun kendi kanıt zinciri kirlenmişti (dürüstlük notu)
- **Ne oldu:** Raporun önceki sürümündeki D6, D7 (×2), D8 (×3) bulguları ve Ö7'deki `useSubscriptionController.ts:199` cümlesi — toplam **7 iddia** — "güncel `npx eslint src` ERROR'u" diye sunulmuştu. Gerçekte bunlar, raporun **kendi Ö6 maddesinde** "başka makinenin (Windows, `C:\CryptoHighwayRN`) bayat çıktısı" diye mahkûm ettiği commit'li `eslint_output.txt` dosyasından alınmıştı.
- **Sonuç:** Yedisi de doğrulanamadı. İlgili satırlar ya artık o kodu içermiyor (`usePresence.ts`'te `loggerRef` diye bir şey kalmamış), ya deps dizileri zaten tam (`ThemedCoinPrice`, `UserDetailScreen`, `SalesHistoryScreen`), ya da gösterilen satır bambaşka bir ifade (`NetworkBarrier.tsx:34` → `}, [t]);`, `UserListScreen.tsx:79` → `[cursor, search]`). Aynı anda, **gerçekten var olan 10 `exhaustive-deps` ERROR'unun hiçbiri** rapora girmemişti (şimdi D14'te).
- **Kök neden:** Bayat bir araç çıktısı bulgu kaynağı olarak kullanıldı ve çıktıdaki satır numaraları kodla **karşılaştırılmadan** rapora taşındı. Rapor, aynı dosyanın güvenilmez olduğunu bir bölümde tespit edip diğer bölümde ondan alıntı yaptı — yani tespit, kendi pratiğine uygulanmadı.
- **Etkilenmeyen bulgular:** K5 bug'ı **gerçek** — ama delili lint değil, kod (`useCallback` deps `[isRestoring]` + effect deps'inde o callback). K6 lint kaydı güncel çıktıyla **teyit edildi**. 320/71/249 sayıları ve jest sonucu bu oturumda yeniden koşuldu.
- **Kural (bundan sonrası için):** Depoda commit edilmiş araç çıktıları **kanıt değildir, ipucudur**; her satır kaynak dosyada açılıp doğrulanmadan rapora girmez. Araç çıktısı bu oturumda yeniden üretilmediyse, bulgunun yanında bu açıkça belirtilir.

## 9) CANLI TEST SONUÇLARI

- **Ortam:** AVD `Medium_Phone_API_36.1` (emulator-5554), Metro 8081, debug build `com.pcs.cryptohighway`. Önceki oturumdan emülatör+Metro ayakta bulundu; uygulama launcher'a düşmüştü (`08-reg-email.png` aslında launcher; öncesinde logcat'te `W ReactNativeJS: Error: undefined` — 11:42:56). Bu oturumda uygulama `am start` ile yeniden açıldı, tüm Auth yığını gezildi; bitişte uygulama durduruldu, `adb emu kill` + Metro kapatıldı.
- **Prod güvenliği:** `.env` → `API_URL=https://api.cryptohighway.app` (canlı logcat'te de doğrulandı). Prod'a YAZAN hiçbir adım atılmadı: kayıt tamamlanmadı (RegFinal "Start"a basılmadı), OTP gönderimi yapılmadı (RegOtp mount'ta otomatik `sendVerificationCode` çağırdığı için — `useRegOtp.ts:45-47` — o ekrana hiç girilmedi), şifre sıfırlama gönderilmedi. Yapılan tek ağ etkileşimleri okuma sınıfı: earlyBird sayacı, `checkUsername`, `getAvatars` ve 1 adet başarısız Firebase giriş denemesi (kayıt üretmez).

**Gezilen ekranlar (ekran görüntüleri `/Users/ustareader/.claude/jobs/706cca3b/tmp/android-shots/`):**

| Ekran | Görüntü |
|---|---|
| Onboarding 1-3 (+alt linkler) | `10-tekrar-acilis.png`, `11-onboarding-2.png`, `12-onboarding-3.png`, `13-onboarding-alt.png` (önceki oturum: `01`-`05b`) |
| SignIn (boş/dolu/hatalı) | `16-signin-gecis.png`, `17-signin-dolu.png`, `18-signin-hata.png` (önceki: `06`, `06b`) |
| LogBox hata detayı | `23-neredeyiz.png` (auth.service.ts:124 canlı görüldü) |
| Forgot Password (FPEmail) | `19-fp-email.png`, `20-fp-temiz.png` (önceki: `07`, `07b`) |
| Create Account (RegEmail, boş/geçersiz girdili) | `14-reg-1.png`, `15-reg-gecersiz.png` |
| Choose Username (SignIn'den atlanmış giriş) | `25-signup-taze.png`, `26-username-dolu.png` |
| Set Password | `27-regpassword.png`, `27b-regpass-dolu.png` |
| Choose Avatar (3 sekme) | `28-regavatar.png`, `29-avatar-bekleme.png`, `30-avatar-humans.png`, `31-avatar-robotic2.png` |
| RegFinal (Start'a BASILMADI) | `32-regfinal.png` |
| Terms of Use | `33-terms.png` |
| Geri-yığın testleri | `21-geri-signin.png`, `22-geri-welcome.png`, `24-signup-atlama.png` |

**Canlı testte bulunan bulgular:** K7 (SignIn→RegUsername huni atlaması; logcat `Route change {from:'SignIn', to:'RegUsername'}`), O13 (yanlış bağlamlı TR log + boş `{"error":{}}`), U7 (avatar yükleme göstergesi yok), U8 (başarısız girişte "şifreyi kaydet" önerisi), U9 ("acoount" yazımı canlıda; Login/Sign In karması), U10 (onboarding'de Jupiter ekran görüntüsü + kesik tablo), U11 (missingKey `sidebar.sections.inventory.refinement`), U12 (RegFinal avatar-illüstrasyon çakışması), B7 (pasif CTA kontrastı — B1'in "buton dili farkı" iddiası denetimde geri çekildi), D13 (i18n paketinin komple loglanması), D12 (attributionTag).

**Canlı davranış notları:**
- Geri-yığın: FP → geri → SignIn (form durumu korunmuş) → geri → **Create Account** (bayat "gecersiz-eposta" girdisiyle) → geri → Onboarding. Footer linkleri `navigate` (push) kullandığından SignIn↔SignUp arasında gidip gelen kullanıcının yığını sürekli büyür (`RegEmail/index.tsx:101`, `22-geri-welcome.png`).
- Registration yığını mount'luyken SignIn'den "Sign Up" dokunuşu RegUsername'e değil, yığındaki ESKİ RegEmail durumuna dönüyor (`24-signup-atlama.png`) — aynı linkin iki farklı davranışı.
- LogBox toast'u (dev build) Onboarding'deki "Login" linkini tamamen örtüyordu (`12` vs `13` karşılaştırması) — dev-build artefaktı ama altta yatan uyarı seli gerçek (O3/D5/D13).
- Crash buffer boş (`adb logcat -b crash`): tur boyunca native crash olmadı.

**Gezilemeyenler (nedenleriyle):** RegOtp ve RegName (mount'ta prod'a OTP maili yazardı), FP'nin OTP/şifre/sonuç adımları (reset maili gönderirdi), VerifyOtp/CreatePassword/ResetPassword/Storyboard (geçerli oturum/sosyal giriş gerektirir), Google ile giriş (emülatörde Google hesabı eklemek gerekirdi), **Main yığınının tamamı** (Terminal, Market, LFA oyunları, Profil, Cüzdan, Abonelik sheet'i, Admin) — depoda test hesabı kimliği yok ve prod'da hesap açmak/giriş sonrası cihaz push kaydı (`usePushNotification.ts:60-80`) prod'a yazma olurdu. Bu ekranlar Bölüm 1'de statik olarak incelendi (K1, K4-K6, O4-O12, R2-R5).

## 10) KAPSAM MUHASEBESİ

> **ÖLÇÜM DAMGASI:** Bu rapordaki tüm sayılar ve `dosya:satır` çapaları `CryptoHighwayRN` deposunun `7314db0` commit'inde ölçülmüştür; **ölçüm anında çalışma ağacında commit edilmemiş değişiklikler vardı** (39 yol — ağırlıkla `src/components/LFA/*`, `src/screens/TerminalScreen/…MerchantContent/*`, `src/services/lfa|inventory/*`). Sayıları doğrulamak için `git show 7314db0:<yol>` kullanın; o yollarda ölçüm **çalışma ağacı** üzerinden yapılmıştır.

- **Statik:** 719 TS/TSX dosyası (~86.9k satır). Dosya dosya okunanlar: `App.tsx`, `apiClient.ts`, `log.service.ts`, `auth.service.ts`, `binance.service.ts`, `useAuth.ts`, `usePushNotification.ts`, `useSubscriptionController.ts`, `useIAPController.ts`, `useRewardedAd.ts`, `market.hook.ts`, `WebSocketProvider.tsx`, `RootNavigator/AppNavigator/AuthNavigator/MainNavigator/RegistrationNavigator/ForgotPasswordNavigator`, `notificationStore.ts`, `LogoutSheet.tsx`, `SubscriptionBody.tsx`, `Button.tsx`, `SocialButtonV2.tsx`, `UnityGameLayer.tsx`, `InventoryScreen`, Registration akışının 7 ekranı+hook'ları, `SignInScreen`+`LoginForm`, FP akışı, `theme/*`, `metrics.ts`, `useAppNavigation.ts`, `useUnityScene.ts`, `Sidebar/index.tsx` (ilgili satırlar), `RegFinal`. Kalanlar desen taramasıyla kapsandı (renk/font/radius/yükseklik/`key={index}`/boş catch/interval/console/a11y/i18n grep'leri tüm src'de koştu).
- **KAPSAM BOŞLUKLARI (dürüst muhasebe):** Aşağıdaki alanlar "desen taramasıyla kapsandı" sayılmıştı ama fiilen incelenmemişti:
  - `src/screens/TerminalProScreen/` ailesi — **15 dosya**, rapora yalnızca `styles.ts:20-24` renk satırıyla girmişti. Klasörün ölü ana ekranı (415 satır, Ö1) ve canlı `TradePairDetailScreen`'in 2 sn polling'i (O14) bu yüzden atlanmıştı.
  - `src/screens/Admin/RewardCampaigns/` — **hiç incelenmemişti**; 446 satır ölü ekran + arkasındaki ölü servis katmanı (Ö1).
  - `src/services/favorite/` (`favorite.service.ts`, `favorite.types.ts`) — **hiç incelenmemişti**, raporda adı geçmiyor.
  - Genel olarak Admin ekran ailesi ve `src/services/` altındaki servis katmanı, tek tek okuma değil yalnızca grep kapsamındaydı. Bölüm 1'deki bulguların Admin/servis tarafında eksik olması muhtemel.
- **Araç çıktıları:** commit'li eslint dosyaları değerlendirildi (Ö7) + `npx eslint src` bu oturumda `-f json` ile yeniden koşuldu (320 problem / 71 error / 249 warning; error kırılımı Ö7'de); `yarn test` koşuldu (suite yüklenemiyor — E4). Renk/radius sayımları bu turda yeniden ölçüldü (429 hex / 117 dosya / 261 COLORS / 64 radius).
- **Canlı:** Auth yığınının erişilebilir 12+ ekranı gezildi (yukarıdaki tablo), 24 ekran görüntüsü alındı ve gözle incelendi; logcat (ana + crash buffer) tarandı. Main yığını prod-güvenliği ve hesap yokluğu nedeniyle canlıda gezilemedi (statik kapsandı; gerekçe Bölüm 9'da).
- **Sonuç sayıları (2. denetim turu sonrası güncel):** **8 Kritik** (K1-K8), **16 Orta** (O1-O15 + K9 — K9 WebView ailesi bütünlüğü için Bölüm 1'de listelendi ama sınıfı Orta; O14 arka plan gerçeği doğrulandıktan sonra Düşük-Orta'dan Orta'ya yükseltildi), **12 geçerli Düşük** (D2-D5, D9-D15; D1/D6/D7/D8 geri çekildi), 6 Renk (R1-R6, **429** hard-coded hex / 117 dosya; R2 latent'e düşürüldü), **7 Buton/Öğe** (B2-B8 geçerli; B1 geri çekildi), 12 UX (U1-U12), 7 Eksik (E1-E7), **8 Bozuk yapı/Ölü kod** (Ö1-Ö8; Ö1 artık 9 ekran / ~1.893 satır). Canlı test etiketli bulgu: 11.
- **Denetim turu özeti:** 7 bulgu EKLENDİ (K8 CDN WebView, D14 10× exhaustive-deps, D15 coin ikon `@master`, O14 2 sn polling, B8 pravatar, Ö1'e 3 ölü ekran, Ö6'ya `google-services.json`); 9 yanlış alarm/abartı DÜZELTİLDİ (D1, D6, D7×2, D8×3 geri çekildi; B1 geri çekildi; B2 15+ → 64; B3 yeniden sayıldı; R2 latent'e düşürüldü; O10 yan iddiası düzeltildi; K5 kanıtı koda dayandırıldı); 5 sayı düzeltildi (hex 394→429, `#FFD700` 20→29, COLORS 240→261, radius "15+"→64, ölü ekran 6/1.032→9/~1.893). Metodoloji hatası Ö8'de açıkça belgelendi.
- **DOĞRULANANLAR (değişmedi):** 719 dosya / ~86.861 satır, ESLint 320 problem / 71 error / 249 warning (kırılımı da teyit edildi), `yarn test` → 1 suite failed / 0 test, ve tüm canlı test kanıtları (K7 — RegEmail+RegOtp+RegName üçü de atlanıyor, O13, U7, U8, U9, U10, U11, U12, B7, D12, D13).
- **Güven düzeyi:** Auth yığını hem statik hem canlı doğrulandı (yüksek). Main yığını yalnız statik (orta) — oradaki K1/K5/K6/K8 sınıfı bulgular kod kanıtına dayanıyor, canlı repro için güvenli (staging) ortam veya test hesabı gerekiyor. Admin ekranları ve `src/services/` katmanı **düşük kapsama** (yukarıdaki kapsam boşlukları) — bu alanlarda ek bulgu çıkması beklenmelidir.
