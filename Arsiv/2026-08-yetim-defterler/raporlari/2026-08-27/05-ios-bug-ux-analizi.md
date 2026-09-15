# CryptoHighway iOS — Derinlemesine Bug/UX Analizi
**Tarih:** 2026-08-27 · **Kapsam:** /Users/ustareader/Documents/CryptoHighwayIOS (598 Swift dosyası, ~124.954 satır) · **Yöntem:** Statik tarama + iOS Simulator canlı tur (iPhone Air, iOS 26.3, Xcode 26.6)

> Not: Dosya yolları depo köküne görelidir (CryptoHighway/… = /Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/…). Ekran kareleri: /Users/ustareader/.claude/jobs/706cca3b/tmp/ios-shots/

**Özet sayım:** 1 Kritik · 11 Orta (O-9 ikiye ayrıldı; **O-8'in yarısı 3. turda geri çekildi → Düşük-Orta**) · 17 Düşük · Renk bozukluğu: 8 başlık · Authentic olmayan tuş: 5 başlık (**B-1: 424 Button / 201 buttonStyle / ~223 stilsiz**) · Diğer UX: 5 · Eksik: 4 · Bozuk yapı: 5 · **Canlı tur: build BAŞARILI, 38 kare, 27 yüzey gözle doğrulandı.** · **`Doctrine/` 25 dosya okundu: 1 mühürlü karar (O-8 ilk yarısı) geri çekildi, 3 bulgu (O-5, K-1, D-14) doğrulandı/güçlendi.**

> **DENETİM DÜZELTMESİ (2026-08-27, ÜÇÜNCÜ tur — `Doctrine/` OKUNDU):** 2. turun kapsam muhasebesinde 🔴 ile işaretlenen boşluk kapatıldı: **`Doctrine/` altındaki 25 markdown karar dosyası (13.750 satır) tarandı** ve raporun MEVCUT bulguları bunlara karşı sınandı. Sonuç: **1 bulgunun yarısı mühürlü karar çıktı ve geri çekildi** — O-8'in "A/R eski sözlük harfleri = kusur" yarısı (`LONG_SHORT_INVERSION.md:635` + `:514`); O-8'in "tek butonda iki dil" yarısı geçerli kaldı. **Başka mühürlü karar çıkmadı** — aksine Doctrine üç bulguyu DOĞRULADI/GÜÇLENDİRDİ (O-5, K-1, D-14; detay §10'da). Ayrıca B-1 sayıları yorum filtresi iki tarafa da uygulanarak yeniden ölçüldü: `Button` 426 → **424**, `.buttonStyle` 204 → **201**, stilsiz ~222 → **~223**.
>
> **DENETİM DÜZELTMESİ (2026-08-27, ikinci tur):** Bu rapor bir eleştirmen turundan geçti. Değişenler: (a) **O-9'un kök nedeni TERS teşhis edilmişti** — yeniden yazıldı ve O-9a/O-9b olarak ikiye ayrıldı; (b) O-9 içindeki **"RANK · USERNAME · SCORE"** ve **"NOT YET"** kalemleri **YANLIŞ ALARM** çıktı (ikisi de kodda gerekçesi yazılı mühürlü karar) — kusur listesinden çıkarıldı; (c) D-15 "depo genelindeki tek `!`" iddiası **yanlıştı** — tam envanter çıkarıldı; (d) yeni bulgular: **O-9b** (anahtarı var ama TR değeri çevrilmemiş — ayrı kök neden), **O-11** (32 `ObservableObject` `@MainActor`sız — risk sınıfı, teyitli çökme YOK), **D-16** (`RealTimeService.session` IUO) ve D-4'e eklenen ikiz force-unwrap (`RealTimeService.swift:738`); (e) sayı düzeltmeleri: `hapticFeedback()` 228→**220**, `onTapGesture` 90→**93**, `brandCyan` 348→**394**, colorset 26→**27**, `Button` ~368→**426** (ve B-1'in "~165 stilsiz buton"u aslında **~222**). Her düzeltilen sayı bu turda yeniden ölçüldü.

## Depo künyesi
- Mimari: UIKit host (AppDelegate/SceneDelegate) + SwiftUI (RootView/MainTabView), MVVM (57 ViewModel), AppCoordinator faz makinesi.
- Backend: **tek ortam, PROD** — `https://api.cryptohighway.app` (Service/Core/APIClient.swift:89). DEBUG/staging ayrımı yok; canlı test bu yüzden salt-okunur yürütüldü (hesap açma / işlem / claim YAPILMADI).
- Firebase Auth + FCM + StoreKit 2 + WebSocket (RealTimeService) + Lottie/Kingfisher/LightweightCharts.
- Genel sağlık: `try!` yok, `as!` yok, TODO/FIXME yok; `fatalError` yalnız 2 `required init?(coder:)` şablonunda. *(Ancak `!` postfix force-unwrap 8 dosyada 17 kez var — bkz. D-15; ilk tur bunu "tek örnek" sanmıştı.)* Kod içi karar dokümantasyonu istisnai derecede iyi. Buna rağmen aşağıdaki gerçek bulgular mevcut.

## (1) KRİTİK BULGULAR

### K-1 · Haptic ayarı 220 çağrı yerinde yok sayılıyor (ayar fiilen çalışmıyor)
- **Yer:** Utils/ScaleButtonStyle.swift:34-36 (global `hapticFeedback()` tanımı) · Service/SFXManager.swift:95-96 (`hapticEnabled` anahtarı)
- **Ölçüm (2. tur):** `grep -rn "hapticFeedback()" --include=*.swift CryptoHighway/ | grep -v "func hapticFeedback" | wc -l` → **220** (ilk turdaki 228, `build/` çıktısındaki kopya kaynakları da saydığı için şişikti).
- Global `hapticFeedback()` fonksiyonu `UIImpactFeedbackGenerator`ı doğrudan ateşler; `SFXManager.shared.hapticEnabled` guard'ı YOK. Korumalı yol (`HapticManager.fire`, SFXManager.swift:427-428) yalnız 55 çağrı yerinde; korumasız global fonksiyon **220 çağrı yerinde** (tab bar dahil — MainTabView.swift:271, :498, :793, :1130). Sonuç: kullanıcı Ayarlar'dan haptic'i kapatsa bile uygulamanın büyük çoğunluğu titremeye devam ediyor. HapticManager.swift:44-45'teki yorum aynı sınıf hatanın SFXManager yolunda daha önce yaşandığını ve kapatıldığını söylüyor — global fonksiyon unutulmuş.
- **Şiddet: Kritik** (kullanıcıya vaat edilen ayar çalışmıyor; erişilebilirlik/duyusal hassasiyet boyutu var).
- **DOCTRINE TEYİDİ + BİR İDDİANIN DÜZELTİLMESİ (3. tur):** `Doctrine/TRUE_POWER_CHAIN_NESTING.md:982` bu tespiti bağımsız olarak doğruluyor: *"`hapticFeedback()` şu an `set`'in en başında **koşulsuz**"*. Ancak aynı cümle bulgunun kapanışını da düzeltiyor: doktrin bunu *"**davranış değişikliği, tek satır değil**"* diye niteliyor. Bu yüzden raporun önceki sürümündeki **"Düzeltme tek satır guard"** ifadesi geri çekiliyor — teknik olarak eklenecek guard tek satır olsa da, 220 çağrı yerinin hissini aynı anda değiştirdiği için ekip bunu tek satırlık bir yama değil, **doğrulanması gereken bir davranış değişikliği** olarak sınıflandırmış (doktrin ayrıca yön-ölçekli haptik tasarımını da bu maddeye bağlamış). Düzeltme sınıfı: guard + cihazda his doğrulaması.

## (2) ORTA BULGULAR

### O-1 · Toast'ta çift `.onTapGesture` — ikincisi ölü, deep-link dokunuşu FIFO kuyruğunu boşaltmıyor
- **Yer:** View/MainTabView.swift:696-701 (1. onTapGesture: deep-link + kapat) ve :717-723 (2. onTapGesture: haptic + kapat + `drainPendingNotificationsAfterToast()`)
- Aynı view'a iki ayrı `.onTapGesture` eklenmiş. SwiftUI'da içteki (önce eklenen, :696) kazanır; :717'deki handler fiilen ölü koddur. Sonuç: (a) toast'a dokunarak kapatmada haptic çalmaz, (b) bekleyen `pendingBarbell` drain edilmez — kuyruktaki barbell bildirimi bir sonraki toast döngüsüne kadar (ya da süresiz) askıda kalır. 3 sn otomatik kapanış yolunda (:709-715) drain var; dokunma yolunda yok.

### O-2 · Chat moderasyon HATALARI "başarı" renginde gösteriliyor
- **Yer:** ViewModel/ChatViewModel.swift:124 ve :148 (hata `moderasyonSonucu`na yazılıyor) · View/Main/Chat/WorldChatView.swift:143-147 (`moderasyonSonucu` daima `.colorPrimary2` — turuncu/altın vurgu — ile basılıyor)
- Engelleme/raporlama BAŞARISIZ olduğunda `ErrorMapper` mesajı `moderasyonSonucu`na yazılıyor ve view onu başarı stilinde gösteriyor; `gonderimHatasi` (kırmızı) yolu yalnız mesaj gönderimi için. Kullanıcı "engellendi mi engellenmedi mi" ayrımını renkten yapamaz. Ek: `moderasyonSonucu` hiçbir zaman otomatik temizlenmiyor — bir kez "Engellendi" yazınca ekranda kalıcı.

### O-3 · Chat moderasyon sheet'i sabit 300pt — uzun mesajda Engelle butonu erişilemez olabilir
- **Yer:** View/Main/Chat/WorldChatView.swift:105-109 (`presentationDetents([.height(normalizeHeight(300))])`) + :188-224 (sheet içi: mesaj gövdesi `fixedSize(vertical: true)` + 2 CustomButton + not; ScrollView YOK)
- Mesaj sınırı 300 karakter (ChatViewModel.swift:33). 300 karakterlik bir mesaj ~10+ satıra sarar; sabit 300pt detent içinde mesaj + 2 buton + moderasyon notu sığmaz ve alttaki **Engelle** butonu ile not ekran dışında kalır (sheet büyütülemez, içerik kaydırılamaz). App Store 1.2 (UGC) açısından da riskli: engelleme yolu uzun mesajlarda fiilen kapanıyor.

### O-4 · Dünya Sohbeti aboneliği reconnect'te ve erken açılışta sessizce kayboluyor
- **Yer:** Service/RealTime/RealTimeService.swift:589-597 (`chatSubscribe` — bağlı değilse isteği DÜŞÜRÜR), :632-639 (`chatRequestHistory` aynı), :747-762 (`subscribeDesired()` — reconnect'te yalnız presence/equity/pnl'i geri kurar, chat kanalları "desired" olarak TUTULMUYOR) · ViewModel/ChatViewModel.swift:96-99 (`baglan()` yalnız onAppear'da)
- Senaryolar: (a) Chat ekranı WS bağlanmadan önce açılırsa subscribe+history sessizce düşer; bağlantı kurulunca kimse yeniden denemez → ekran boş kalır. (b) Ekran açıkken bağlantı kopup geri gelirse (`autoReconnect` var) presence/pnl geri kurulur ama chat kanalı kurulMAZ → `bagli=true` görünür, kullanıcı mesaj yazabilir, ama yayın akışı ölüdür; kendi gönderdiği mesaj bile ekrana düşmeyebilir (yayın yalnız abonelere gider). Kullanıcının tek kurtuluşu ekrandan çıkıp geri girmek.

### O-5 · Auth akışında yerelleştirilmemiş İngilizce kullanıcı metinleri
- **Yer:** ViewModel/AuthViewModel.swift:101 ("Username already taken"), :112 ve :176 ("Please enter a valid email and at least 6-char password."), :248 ("Please enter an email."), :646, :753/:758/:761/:775 ve :1048/:1052/:1055/:1067 (OAuth hata cümleleri) — tümü `AppLocale.t` DEĞİL, gömülü İngilizce.
- Aynı dosyada onlarca yol düzgünce `AppLocale.t`/`funnelMessage` kullanırken bu yollar TR kullanıcıya İngilizce hata basıyor. AppDelegate N-06 düzeltmesinin (sabit dil = kusur) tersine kalan artıklar.

### O-6 · CANLI: Caravan listesi üst safe-area'yı yok sayıyor — ilk satır status bar'ın altında
- **Kanıt:** ios-shots/19-caravan.png — "Coin Lifter" satırı saat/pil göstergeleriyle üst üste; ekranda başlık/üst boşluk yok, içerik y=0'dan başlıyor. `-uiProbe caravan` rotası (router.pushTerminalCaravan) ile ulaşıldı; kaynak: View/Main/ altındaki Caravan/TerminalCaravan yüzeyi (safe-area inset eksik ya da `.ignoresSafeArea` yanlış kapsamda).

### O-7 · CANLI: FPS Sayacı (kullanıcıya açık ayar) başlık içerikleriyle çakışıyor
- **Kanıt:** 01-terminal.png (ticker "CANLI ETKİNLİK" metninin üstünde), 05-activity.png (P1X bakiyesi + "9" rozetinin üstünde), 06-chat.png (moderasyon notunun üstünde), 12-settings.png (upsell banner'ının üstünde), 15-events.png (sayfa başlığının üstünde).
- FPS Sayacı DEBUG aracı değil — Grafik & Performans ekranında kullanıcıya açık toggle (13-graphics.png "FPS Sayacı"; Components/Settings/FPSCounterHUD.swift, ayrı UIWindow). Açan her kullanıcıda HUD, sağ üst köşedeki gerçek içerikleri (bakiye, rozet, bildirim notu) örtüyor. Konumu safe boş bölgeye alınmalı ya da içerik kaydırılmalı.

### O-8 · CANLI: Pro aksiyon çubuğu — tek butonda iki dil *(A/R harfleri kısmı GERİ ÇEKİLDİ)*

- **Kanıt:** 02-pro.png — üç bölmeli bar "A/SHORT · Action/KAPAT · R/LONG". Kaynak: NewComponents/Crypto/ProActionPanel.swift.

#### ❌ GERİ ÇEKİLEN YARI: "A/R eski sözlük harfleri = kusur" — MÜHÜRLÜ KARAR

> ~~Büyük harfler A ve R eski ATTACK/REINFORCE sözlüğünden (MainTabView.swift:211-217 yorumu legacy'yi anlatıyor); alt etiketler SHORT/LONG. Kullanıcı "A=SHORT, R=LONG" eşlemesini kuramaz (baş harfler uyuşmuyor: S/L beklenir).~~

**Neden geri çekildi:** `Doctrine/LONG_SHORT_INVERSION.md` bu şikâyeti **aynen öngörüp cevaplamış** ve kararı mühürlemiş. Belge, ATTACK/REINFORCE sözlüğünün metinden çıkarılıp LONG/SHORT'a geçilmesini emrederken kimliğin nereye gideceğini ayrıca hükme bağlıyor — başlığı **"Kimlik nereye gider (silinmez, dönüştürülür)"**:

> `:635` — *"ATTACK/REINFORCE karakteri **metinden çıkar, histe kalır** — `ProActionPanel`'in A/R glif kimliği, sesleri (`ActionSound.attack`), `MarketAttackOverlay` bull/bear patlaması, haptikler **aynen korunur**; butonların altına ikincil, küçük punto kimlik satırı bırakılabilir: `LONG` (birincil) · *reinforce* (ikincil, **opsiyonel**)."*
>
> `:514` — *"`171-176` ProActionPanel yorumu ('Sol A → Short', 'Sağ R → Long'): **kod değişmez**"*

Yani ekranda gördüğüm A/R glifleri "temizlenmemiş legacy artığı" değil, **korunması açıkça emredilmiş kimlik katmanı**; birincil kelime zaten SHORT/LONG'a çevrilmiş (alt etiketler), harfler bilinçli olarak his/karakter taşıyıcısı olarak bırakılmış. İkincil kimlik satırının **opsiyonel** işaretlenmiş olması da, "harf ile kelime eşleşmiyor" itirazının belgede tartışılıp reddedildiğini gösteriyor.

**Sınıf olarak nereye ait:** Bu kalem, bu raporun 2. turunda geri çekilen **"RANK · USERNAME · SCORE"** ve **"NOT YET"** kalemleriyle **AYNI SINIFTA** — üçü de "kod/belge içinde gerekçesi yazılı mühürlü karar"ı kusur sanma hatası. Üçünün de kaynağı aynı: karar yazısını okumadan desen eşleştirmek. **Kusur listesinden çıkarıldı; mühürlü karar olarak kayda geçirildi.**

#### ✅ GEÇERLİ KALAN YARI: tek butonda iki dil

Orta bölmede İngilizce **"Action"** + Türkçe **"KAPAT"** AYNI butonun üstünde alt alta duruyor. Bu, yukarıdaki mühürlü kararın kapsamı DIŞINDA: `LONG_SHORT_INVERSION.md`'nin koruduğu şey A/R **glif kimliği**, sesler, patlama ve haptikler — bir butonun **birincil eylem etiketinin dili** değil. Doktrin metnin kanonikleşmesini (tek kelime = tek hakikat, `:3. Tek kelime = tek hakikat`) savunuyor; tek yüzeyde iki dilin yan yana durması bu ilkeye **aykırı**, uygun değil. O-9a'daki çağrı-yeri atlaması sınıfının Pro ekranındaki örneğidir (`Text("Action")` ham literal, "KAPAT" yerelleştirmeden geliyor).

- **Şiddet:** Orta → **Düşük-Orta** (bulgunun yarısı düştüğü için).

### O-9a · CANLI: TR/EN dil karışımı — kök neden ÇEVİRİ EKSİĞİ DEĞİL, ÇAĞRI YERİ ATLAMASI

> ⚠ **BU BAŞLIK YENİDEN YAZILDI.** İlk turda kök neden "çevrilmemiş anahtarlar / sunucu içerik yerelleştirmesi eksik" diye teşhis edilmişti. **Bu teşhis TERSTİ.** Ölçüldü ve çürütüldü.

**Ölçüm (2. tur, `CryptoHighway/Localization/*.lproj/Localizable.strings`):**

| Metrik | Değer |
|---|---|
| `tr.lproj` benzersiz anahtar | **2656** |
| `en.lproj` benzersiz anahtar | **2656** |
| EN'de olup TR'de olmayan | **0** |
| TR'de olup EN'de olmayan | **0** |

Anahtar paritesi **TAM**. Yani sorun "çeviri yazılmamış" değil — **çeviri VAR, çağrı yeri onu ATLIYOR.** Ekranlar `AppLocale.t(...)` yerine ham `Text("…")` literali basıyor; SwiftUI o literali `LocalizedStringKey`e düşürse tabloyu bulurdu, ama `Text(verbatim:)` / interpolasyonlu / parametre olarak geçen kullanımlarda tablo hiç sorgulanmıyor.

**Kanıt — tr tablosunda karşılığı OLAN anahtarlar, ekranda EN basılıyor:**

| tr.lproj satırı | Çeviri mevcut | Ham literal basan çağrı yeri |
|---|---|---|
| `"SCORE" = "PUAN";` (:686) | ✅ | `View/Main/Game/LFAPlayView.swift:1074` → `Text("SCORE")` |
| `"RANK" = "SIRA";` (:675) | ✅ | `View/Main/Profile/ProfileSubViews/UserStats.swift:147` → `Text("RANK")` |
| `"SCORE" = "PUAN";` (:686) | ✅ | `View/Main/Profile/ProfileSubViews/UserStats.swift:170` → `Text("SCORE")` |
| `"Daily" = "Günlük";` (:142) | ✅ | `Components/LeaderBoard/ExpandablePicker.swift:140` → `title: "Daily"` |
| `"Daily" = "Günlük";` (:142) | ✅ | `Components/MainTab/SideMenuView.swift:248` → `CollapsibleMenuSection(title: "Daily", …)` |
| `"Settings" = "Ayarlar";` (:203) | ✅ | yan menü satırı (04-sidemenu.png'de "Settings" EN görünüyor) |

Son iki satırdaki kalıp özellikle önemli: metin `Text(...)` içinde değil, bir **bileşen parametresi** (`title:`) olarak `String` geçiyor. `String` parametresi hiçbir zaman `LocalizedStringKey`e düşmez — bu yüzden çeviri sessizce devre dışı kalıyor. Aynı kalıp yan menü ve sıralama filtrelerinin tamamını kapsıyor.

- **Düzeltme reçetesi (değişti):** "40 metin çevir" DEĞİL → **"N çağrı yerini `AppLocale.t`ye bağla"**. Çeviri işi zaten yapılmış; yapılmamış olan, çağrı yerlerinin tabloya bağlanması. Bu, sözlük çalışması değil bir refactor kalemidir ve `title:`/`label:` gibi `String` parametresi alan ortak bileşenlerin imzasını `LocalizedStringKey`e çevirmekle (ya da çağrı yerlerinde `AppLocale.t` sarmalamakla) toplu kapatılabilir.
- **Geri çekilen iddia:** "sunucu içerik yerelleştirmesi eksik" — 08-packs.png / 11-inventory.png / 19-caravan.png item açıklamaları gerçekten sunucu payload'ından geliyor, ancak sunucu tarafı **bu turda ölçülmedi** (kapsam dışı `../CryptoH1` deposuna girilmedi). Bu yüzden ilk turdaki kesin teşhis geri çekiliyor: gözlem doğru (karışık TR/EN item açıklaması), **nedeni doğrulanmamıştır**. Ölçülen ve kanıtlanan kök neden yukarıdaki çağrı-yeri atlamasıdır.

**Canlı turda gözlenen yüzeyler (gözlem geçerli, teşhis yukarıda düzeltildi):**
- 30-onboarding.png: "Atla" (TR) üstte, CTA "**Next**" (EN) altta — aynı ekran.
- 04-sidemenu.png: "Geçmiş/Envanter/Dünya Sohbeti/Bildirimler/Cüzdan" TR iken "Activity", "Store", "Settings" EN.
- 37-avatar.png: sekmeler "Robotic / İnsan / Hayvan" (1/3 EN); alt bilgi "You can change your avatar anytime." tamamen EN.
- 18-leaderboard.png: filtre çipi "Daily" EN; boş durum metni TR. *(Kolon başlıkları bu listeden ÇIKARILDI — bkz. aşağıdaki yanlış alarm notu.)*
- 15-events.png: başlıklar TR ("ŞİMDİ CANLI/YAKINDA BAŞLIYOR"), kart altları "Ends in 3d 13h / Starts in 1d 7h" EN.
- 05-activity.png: "EŞİTLENDİ just now" — tek satırda TR fiil + EN zaman.
- 20-daily.png: bölüm çipleri "OP-FIRE/PROGRESS/TIMER" EN, "KURALLAR" TR.
- 23-orderhub.png: "CLOSES IN 3d 12h", "Leading by 458 / member. Hold the line.", "The Reader is 686 ahead — close the gap." EN — aralarda TR cümleler.

#### ❌ O-9 içinde YANLIŞ ALARM çıkan iki kalem (kusur listesinden çıkarıldı)

**(1) "RANK · USERNAME · SCORE" sıralama kolon başlıkları — MÜHÜRLÜ KARAR, kusur değil.**
`Components/LeaderBoard/LeaderBoardListView.swift:104-107` bunu `Text(verbatim:)` ile **bilinçli** yapıyor ve gerekçesi kodun içine yazılmış:
```
// Görsel tur 2026-08 — mono eyebrow konvansiyonu EN-kanonik;
// Text("RANK")/("SCORE") LocalizedStringKey'e düşüp TR cihazda
// "SIRA · USERNAME · PUAN" karışımı basıyordu → verbatim EN.
Text(verbatim: "RANK")
```
Yani: `USERNAME` anahtarının TR karşılığı yok (özel isim kolonu), bu yüzden otomatik yerelleştirme üç kolonun ikisini çevirip birini bırakıyordu — **daha kötü** bir karışım. Ekip bunu görüp üçünü birden EN'e mühürlemiş. İlk tur bu yorumu okumadan kalemi kusur saymıştı. **Kaldırıldı; mühürlü karar olarak kayda geçirildi.**

**(2) "NOT YET" — doktrin glifi, çevrilmemiş anahtar değil.** (İlk turda 3 ayrı yüzeyde 3 kez sayılmıştı: 05-activity, 21-vip, 20-daily.)
- `Extensions&Enums/ZeroLaw.swift:70` — `static let notYet = "NOT YET"`, "MÜHÜR SÖZLÜĞÜ — ÜÇ KOVA, YAZIYA GEÇTİ (2026-08-21)" başlıklı belgeli sözlüğün üyesi; kardeşi `dayOne = "DAY ONE"`.
- `View/Main/Profile/ProfileSubViews/Inventory.swift:91` — *"ZeroLaw glifi ("NOT YET") korunan EN — kalıba parametre girer."*
- **Raporun kendi çelişkisi:** O-9'un son notu zaten *"RDL doktrin sesi bazı İngilizce kalıpları bilinçli kullanıyor (mantralar, 'DAY ONE')"* muafiyetini yazmıştı — ama aynı sözlüğün kardeş sabitini kusur saymıştı. Çelişki giderildi: `DAY ONE` muafsa `NOT YET` de muaf. **Kaldırıldı.**

- Not: RDL "doktrin sesi" bazı İngilizce kalıpları bilinçli kullanıyor (`ZeroLaw` mühür sözlüğü: `DAY ONE`, `NOT YET`, `UNSEALED`, `UNMARKED`, `UNMEASURED`; mono eyebrow kolon başlıkları); yukarıdaki kalemler bunun **dışında** kalan düz UI metinleridir.

### O-9b · Anahtarı VAR ama TR değeri çevrilmemiş bırakılmış kalemler (ayrı kök neden)

O-9a'dan **farklı** bir hata sınıfı: burada çağrı yeri doğru çalışıyor, tabloya ulaşıyor — ama tablodaki TR değeri İngilizce bırakılmış.
- **`tr.lproj/Localizable.strings:1971` → `"Leaderboards" = "Leaderboards";`** — anahtar mevcut, parite ölçümünde "eksik" görünmüyor (bu yüzden anahtar sayımı 2656=2656 çıkarken ekran hâlâ EN basıyor), ama değer çevrilmemiş. 04-sidemenu.png'deki "Leaderboards" bundan doğuyor.
- Bu sınıf, anahtar-paritesi ölçümüyle **yakalanamaz**; `değer == anahtar` (ya da `tr değeri == en değeri`) taraması gerekir. Depoda böyle bir guard yok — `tools/` altındaki ~40 nöbet script'ine eklenecek en ucuz kalem budur.
- **Düzeltme reçetesi:** O-9a bir refactor kalemi, O-9b bir sözlük kalemi. İkisi tek başlık altında toplandığı için ilk tur ikisini de yanlış kovaya koymuştu.

### O-11 · Risk sınıfı: 32 `ObservableObject` sınıfı `@MainActor` işaretsiz (sistematik ihlal DOĞRULANMADI)

- **Ölçüm:** 79 `class … : ObservableObject` bildiriminin **32'sinde** `@MainActor` yok. Aralarında: `GiftViewModel`, `ChatViewModel`, `LFAViewModel`, `MarketPlaceViewModel`, `AuthViewModel`, `SessionManager`, `CryptoMarketViewModel`, `TradeViewModel`, `LeaderBoardViewModel`, `NetworkMonitor`, `ProfileViewModel`, `SignalViewModel` (tam liste 32).
- **Risk:** `@Published` yazımı ana iş parçacığı dışından gelirse SwiftUI'ın "Publishing changes from background threads is not allowed" uyarısı/çökmesi doğar. Bu sınıfların çoğu `async` ağ çağrısı yapıp doğrudan `@Published` yazıyor.
- **DÜRÜSTLÜK NOTU:** Bu bir **açık risk sınıfıdır, teyitli bir çökme DEĞİL.** Canlı turda (38 kare, 27 yüzey, `log show --last 30m`) bu sınıftan tek bir çökme/exception gözlenmedi; Swift Concurrency uyarısı da loglara düşmedi. Ayrıca çağrı yerlerinin bir kısmı `await MainActor.run { }` ya da `Task { @MainActor in }` ile elle korunuyor olabilir — **32 sınıfın çağrı yerleri tek tek denetlenMEDİ.** Bu yüzden şiddet "Orta bulgu" değil, **risk sınıfı** olarak kayda geçiriliyor: sistematik ihlal doğrulanmadı, kapsam da doğrulamaya yetmedi.
- **Doğrulama reçetesi:** `SWIFT_STRICT_CONCURRENCY=complete` ile derleme, ya da `-com.apple.CoreData.ConcurrencyDebug`/Main Thread Checker altında canlı tur. İkisi de bu turda yapılmadı.

### O-10 · CANLI: Sayı biçimi ekranlar arası tutarsız (locale)
- 10-wallet.png: "4,356,442,057,112,467.00" (US biçimi: virgül binlik, nokta ondalık) — TR cihazda.
- 11-inventory.png: "17.003 toplam" ve 19-caravan.png "x3.638" (TR biçimi: nokta binlik).
- Aynı uygulamada iki farklı sayı dili; büyük bakiyelerde "3.638" TR kullanıcıya 3,638 mi 3638 mi belirsiz.

## (3) DÜŞÜK BULGULAR

### D-1 · Tab değiştirme: kaydırma (swipe) yolu, dokunma yolundan farklı davranıyor
- **Yer:** View/MainTabView.swift:453-499 (DragGesture) vs :267-310 (`tabBinding.set`)
- Swipe ile sekme geçişinde `SFXManager.playEnhanced(.tab)` çalmıyor, `screen_view` analytics atılmıyor, `router.popToRoot()` çağrılmıyor; dokunmada üçü de var. Ek: en sağ sekmede sola swipe Profil push'luyor (:485), en solda sağa swipe sidebar açıyor (:495) — keşfedilebilirliği düşük, tutarsız jest haritası.

### D-2 · Barbell bildirimi üst üste gelmede yarışıyor
- **Yer:** View/MainTabView.swift:777-810
- Barbell gösterimdeyken ikinci `.barbellToggled` gelirse kuyruklama yalnız `showToast` için var (:789); ikinci barbell metni anında ezer ve İLK gösterimin 2.0 sn'lik `asyncAfter`'ı (:800) ikinciyi erken kapatır.

### D-3 · İlk açılış `defaults.synchronize()` — gereksiz/deprecated çağrı
- **Yer:** AppDelegate.swift:243

### D-4 · `Endpoint.url` zorla açma (+ RealTimeService'teki İKİZİ)
- **Yer:** Service/Core/APIClient.swift:89 (`URL(string:)!`), :104 (`URLComponents(...)!`), :106 (`comps.url!`). Path'ler bugün sabit olduğu için pratik risk düşük; yine de geçersiz karakterli bir path ileride derleme-sonrası çökme üretir.
- **YENİ (2. tur) — bu kalıbın ikizi:** `Service/RealTime/RealTimeService.swift:738` — `var comps = URLComponents(url: APIConfig.baseURL, resolvingAgainstBaseURL: false)!`. Buradaki kusur APIClient'takinden **daha ağır**, çünkü çelişkili: fonksiyon imzası `URL?` döndürüyor — yani **başarısızlığı bir dönüş değeri olarak kabul ediyor** — ama daha ilk satırda force-unwrap ile çöküyor. Yani `nil` dönme yolu hiç çalışmıyor; `URL?` sözleşmesi yalan. WS bağlantı kurulumu yolunda olduğu için bir konfigürasyon hatası "bağlanamadı" yerine **çökme** üretir.
- İlk tur D-4'ü "tek örnek" sanmıştı; değil (tam envanter için bkz. D-15).

### D-5 · `OrganicButtonStyle` bayat dokümantasyon
- **Yer:** Utils/ScaleButtonStyle.swift:14-15 ve Components/Common/LFAPressStyle.swift:12 — yorumlar "DEPRECATED, dosya pbxproj membership için tutuluyor" diyor; depoda `OrganicButtonStyle` tanımı YOK (yalnız 2 yorum referansı). Yorum, var olmayan bir dosyayı yaşatıyor.

### D-6 · Toast süre yorumu bayat
- **Yer:** View/MainTabView.swift:708 — "3.0s yerine 3.0s, eski 4.0s'den kısa".

### D-7 · WorldChat `DoctrineAtmosphere` reaktif değil
- **Yer:** View/Main/Chat/WorldChatView.swift:44-48 — `UserDefaults.standard.string(forKey: "identityAmbienceLine")` doğrudan body içinde okunuyor (diğer ekranlar `@AppStorage` kullanıyor). Ekran açıkken doktrin değişirse atmosfer güncellenmez; ayrıca her body değerlendirmesinde UserDefaults okuması.

### D-8 · Chat: çift gönderim kilidi yok
- **Yer:** ViewModel/ChatViewModel.swift:105-110 — `gonder()` uçuş kilidi yok; Send'e hızlı çift dokunuş aynı metni iki kez yollar (id dedup yalnız AYNI mesajın tekrarını engeller). Rate-limit sunucuda ama kullanıcı kendi mükerrer mesajını görür.

### D-9 · CANLI: Bir kerelik satın alma sekmelerinde abonelik yenileme dipnotu
- 08-packs.png ve 09-gold.png: "TEK SEFERLİK" paketler ve Gold (consumable) altında sabit dipnot "**Aylık otomatik yenilenir. Ayarlar'dan iptal edilir.**" — abonelik metni tek seferlik ürünlerin altında yanıltıcı (paylaşılan footer tüm Purchase sekmelerine basılıyor; PurchaseScreen ortak alt bileşeni).

### D-10 · CANLI: Avatar seçim ekranında devre dışı CTA'nın etiketi görünmüyor
- 37-avatar.png: alttaki devam butonu devre dışıyken içi boş gri bir bar gibi görünüyor — etiket kontrastı okunamaz düzeyde. Ayrıca boş avatar placeholder'ı (gri daire + siyah SF person) temaya aykırı yüksek-kontrast sistem görünümünde.

### D-11 · CANLI: OAuth ikonlarının kedi kulaklarıyla çakışması + bordo ayraç
- 33-createaccount.png / 32-signin.png: Google/Apple daire butonları arka plan karakterinin kulaklarıyla üst üste biniyor (ikonlar "kulaklı" görünüyor); "veya" ayracının çizgisi bordo/koyu kırmızı — mint temadan kopuk, hata çizgisi gibi okunabiliyor.

### D-12 · CANLI: Sohbet yerçekimi ters
- 06-chat.png: 2 mesaj ekranın en üstünde, giriş alanı en altta, arada boşluk. Sohbet konvansiyonu: az mesajda içerik girişe yakın (alta) demirlenir. WorldChatView.swift:74-97 ScrollView üstten akıyor.

### D-13 · CANLI kopya/yazım notları
- 21-vip.png: "KAZINDI · ÖMÜR BOYU" — kastedilen "KAZANILDI" ise yazım hatası ("kazınmak" farklı anlam taşır).
- 31-authoptions.png: "Hoşgeldiniz" — TDK yazımı "Hoş geldiniz".
- 13-graphics.png: kalite ön ayar adları "Düşük Güç" / "PERFORMANS" / "Dengeli" — büyük/küçük harf düzeni tutarsız.

### D-14 · Boştayken 30 saniyede bir `POST /logs/error`
- Konsol gözlemi (canlı tur): uygulama ekranda hiçbir hata yokken ~30 sn aralıkla `https://api.cryptohighway.app/logs/error` uçuna POST atıyor ve 201 alıyor (13:41:48→13:42:18→13:42:48…). Kaynak muhtemelen telemetri flush döngüsü (Service/AnalyticsManager.swift:158 `flushTimer`, 30 sn). "Hata" uç adına sürekli akış: ya boşta sürekli hata üretiliyor (incelenmeli) ya da uç adı yanıltıcı; pil/veri maliyeti düşük ama sürekli.

### D-15 · Force-unwrap envanteri — "depo genelindeki tek `!`" İDDİASI YANLIŞTI

> ⚠ **DÜZELTME.** İlk tur `SearchAndFavoritesSheet.swift:148`'i *"depo genelindeki tek `!` kullanımı"* diye yazmıştı. **Yanlış.** Yeniden ölçüldü: string literalleri çıkarıp taradığımda **8 dosyada 17 `!` kullanımı** var. D-4'te zaten sayılan APIClient üçlüsü ve aynı ternary'nin devam satırları düşülünce **12 ayrı yeni force-unwrap sahası** kalıyor.

**Yöntem:** `grep -rnE '.' --include="*.swift" . | sed 's/"[^"]*"/""/g' | grep -E '[A-Za-z0-9_)\]]!' | grep -vE '!=|as!|try!'` (string literalleri önce boşaltılır, yoksa `Text("Laser Focus!")` gibi ünlemli metinler sayıma karışıyor — ilk turun eksik ölçümünün nedeni büyük olasılıkla bu).

| # | Yer | İfade | Not |
|---|---|---|---|
| 1 | `Service/RealTime/RealTimeService.swift:453` | `private var session: URLSession!` | **implicitly-unwrapped optional** — atanmadan erişilirse çökme (bkz. D-16) |
| 2 | `Service/RealTime/RealTimeService.swift:738` | `URLComponents(url:…)!` | `URL?` döndüren fonksiyonda ilk satır (bkz. D-4) |
| 3 | `Utils/DayClock.swift:62` | `TimeZone(identifier: "UTC")!` | sabit, pratikte güvenli |
| 4 | `Utils/DayClock.swift:119` | `TimeZone(identifier: "UTC")!` | aynısı |
| 5 | `Components/Silkroad/DeleteItemSheet.swift:56` | `buttonColors!.indices.contains(0)` | `nil` kontrolü ternary'nin sol tarafında; devam satırı `:57` `buttonColors![0]` |
| 6 | `Components/Silkroad/DeleteItemSheet.swift:79` | `buttonColors!.indices.contains(1)` | devam satırı `:80` `buttonColors![1]` |
| 7 | `Components/MainTab/SideMenuView.swift:978` | `AnyShapeStyle(gradient!)` | ternary'nin `nil` dalı ayrı |
| 8 | `Components/MainTab/SideMenuView.swift:997` | `AnyShapeStyle(gradient!)` | aynısı |
| 9 | `Components/MainTab/SideMenuView.swift:1009` | `AnyShapeStyle(gradient!)` | aynısı |
| 10 | `Components/CryptoMarket/CandleStickGraph.swift:306` | `geo[proxy.plotFrame!]` | Swift Charts `plotFrame` **gerçekten `nil` olabilir** (layout öncesi) — bu listedeki en gerçek çökme adayı |
| 11 | `View/Main/VIP/VIPStatusView.swift:474` | `AppLocale.t("…", tierName!)` | guard aynı satırda (`tierName?.isEmpty == false`) — güvenli |
| 12 | `Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift:148` | `data != nil ? formattedPnl(data!.…)` | ilk turun bulduğu tek örnek |
| — | `Service/Core/APIClient.swift:89, :104, :106` | 3 adet | D-4'te ayrıca sayıldı |

**Toplam:** 17 ham `!` kullanımı / 8 dosya. Bunların 3'ü D-4'te (APIClient), 2'si aynı ternary'nin devam satırı (`DeleteItemSheet:57`, `:80`) → **12 ayrı saha**.

**Şiddet dağılımı (dürüst ayrım):** 10 ve 1 numaralı sahalar gerçek çökme adayı; 3-4 ve 11 pratikte güvenli; 5-9 ve 12 aynı ifadede yazılı bir `nil` kontrolüne yaslanıyor (güvenli ama `guard let`/`if let` disiplininden sapma). Depo künyesindeki "`try!` yok, `as!` yok" tespiti **doğru kalıyor** — bu 17 kalem `!` postfix operatörü ve IUO bildirimi.

### D-16 · `RealTimeService.session` implicitly-unwrapped optional
- **Yer:** `Service/RealTime/RealTimeService.swift:453` — `private var session: URLSession!`
- Tip düzeyinde `nil` olabilirliğini kabul edip her erişimde derleyici kontrolünü kapatan bir bildirim. `session` atanmadan (ör. kurulum sırası değişirse, ya da `invalidate` sonrası yeniden atanmadan) herhangi bir metottan erişilirse **çökme**; derleyici uyarmaz. IUO, bir başlatma sırası varsayımını tip sistemine yalan söyleyerek kodluyor. Aynı sınıfın kendisi `URL?`/optional disiplinini başka yerlerde uyguluyor (D-4'teki çelişkinin ikinci yüzü).
- Düzeltme sınıfı: `private var session: URLSession?` + erişim yerlerinde `guard let`, ya da `let` olarak `init` içinde kesin atama.

## (4) RENK BOZUKLUKLARI

Tasarım sistemi İKİ paralel kaynak üzerinde: Asset Catalog (**27 colorset** — 2. turda yeniden sayıldı, ilk turdaki 26 eksikti; **hiçbirinde dark/light variant yok — uygulama tek temalı**) + `Extensions&Enums/Color.swift` "RDL kanonik palet". Kanonun kendisi (`Color.swift:11,53`) "hardcoded Color(hex:) YASAK" derken depoda **223 kaçak `Color(hex:)`** (67 dosya) + ~80 ham hex string tablosu var. Deponun kendi guard'ı (`tools/numbers/rdl_benimseme_guard.py:8-16`) teşhisi yazmış: *"Tasarım dili KURULDU ve BENİMSENMEDİ"*.

### R-1 · 🔴 Kâr/zarar için ÜÇ paralel renk sistemi (en görünür tutarsızlık)
| Sistem | Pozitif | Negatif | Örnek |
|---|---|---|---|
| Asset | `.colorPrimary1` #32D77E | `.colorError` #FF3B30 | View/Main/Terminal/CryptoView.swift:632,677 · Wallet.swift:728,857 · NewComponents/Crypto/CoinValue.swift:19,27 · Pro/CoinStatsCard.swift:96,110,139 |
| RDL token | `.brandGreen` #10B981 | `.brandRed` #EF4444 | NewComponents/Terminal/TerminalActionPanel.swift:32,41 · MainTabView.swift:253 |
| iOS sistem | `Color.green` | `Color.red` | **View/Main/Pro/CryptoTickerRow.swift:38** |
Aynı Pro ekranında komşu bileşen `CoinValue` #32D77E çizerken `CryptoTickerRow` iOS sistem yeşili çiziyor — yan yana iki farklı "yükseliş yeşili". Doctrine/LONG_SHORT_INVERSION.md:376 tek kural olarak `colorPrimary1/colorError` diyor; TerminalActionPanel bu kuralla çelişiyor.

### R-2 · 🔴 `.brand` (asset) ≡ `.brandCyan` (token) ≡ `tierBasicHex` — aynı #2DD4A8, üç mekanizma, 567+ çağrı
- Extensions&Enums/Color.swift:73 (`.brandCyan`, **394 kullanım** — 2. turda yeniden sayıldı, ilk turdaki 348 eksikti) vs Assets `brand` colorset (173 kullanım) + 20+ ham "2DD4A8" string kopyası (Model/Achievement.swift:42, Model/BadgeSlot.swift:47, View/Main/Game/LFATutorialView.swift:39,72,93…, View/Onboarding/Onboarding.swift:224,269,316, PurchaseScreen.swift:2752). Biri değişirse arayüzün yarısı ayrışır.

### R-3 · Dört ayrı "yeşil", beş ayrı "kırmızı"
- Yeşiller: #32D77E (asset) · #10B981 (brandGreen) · #34D399 (statusOk) · **#22C55E (View/Main/Forge/QuantumForgeView.swift:791 — tokensiz dördüncü yeşil; teyit edildi)**; ayrıca #6FBF8F (FightArena/DojoGateView.swift:328), #1A7142 (Silkroad/CaravanCardBase.swift:46), #00ED97+#7EFFD8 (Settings/UpgradeBadge.swift:139).
- Kırmızılar: #FF3B30 (colorError) · #EF4444 (brandRed; Color.swift:133'te aynı hex `tierPrimal` adıyla İKİNCİ kez, 0 kullanım/ölü) · #F87171 (statusAlarm VE ItemTier.swift:132'de farklı anlamla) · **#FB2C36 (Components/Common/CustomTextInput.swift:71, CustomPasswordInput.swift:87, Profile/Notifications.swift:108 — form hata rengi tokensiz)** · #FF0033 (tierUltimate) + #FF0000 (StreakHubView.swift:682, PurchaseScreen.swift:2882) + #FF6467 (ItemStageView.swift:430) + #DC2626 (LFAPlayView.swift:2185).

### R-4 · Token varken ham hex yeniden yazılmış (case farkıyla gizlenmiş kopyalar)
- `.tierAncient` #F97316 → View/Main/Game/LFAGame.swift:400 `"f97316"` (küçük harf)
- `.brandAmberBright` #FBBF24 → LFAGame.swift:419 `"fbbf24"`
- `.brandPurple` #8B5CF6 → Components/Profile/AchievementsTeaserCard.swift:51-52, Profile/RewardsView.swift:176
- `.brandMuted` #94A3B8 → RewardsView.swift:176, LeaderBoard/RankUserScore.swift:66,72
- `.tierProHex` #A78BFA → NewComponents/Common/StreakBadge.swift:41, Activity/InstantComboView.swift:453, Signal/LFAButton.swift:91, LFAPlayView.swift:2124, ViewModel/CaravanTopupsViewModel.swift:209
- Asset `new-primary-disabled` #0E7471 → NewComponents/Common/NewActionButton.swift:12 hex olarak; **asset'in kendisi (`new-primary`, `new-primary-disabled`) 0 kullanım = ölü colorset**.

### R-5 · "İsimsiz token" adayları (tekrar eden tokensiz renkler)
- **#FACC15 sarısı 9 çağrı** (CaravanSection.swift:133,154,232,589,627 · FounderPeakCardHost.swift:128,171 · PurchaseScreen.swift:2409,2513) — üstelik CaravanSection.swift:589 ve FounderPeakCardHost.swift:128'de `.brandAmber` ile AYNI gradyanda: iki farklı "altın" yan yana.
- #E8E0CD parşömen 8 çağrı (RankUserScore.swift:215, FocusChamberEnvironment.swift:382,386, TierFrameView.swift:143, IdentityShowcaseCard.swift:163,168, PurchaseAscensionHost.swift:215, LFAPlayView.swift:539).
- Madalya metalleri #C0C0C0/#CD7F32 dört dosyada bağımsız tekrar (RankUserScore.swift:69-70 · SignalStreakBar.swift:22-23 · StreakHubView.swift:685,836-837 · UserStats.swift:262-263 · PurchaseScreen.swift:2879).
- **13 farklı "gri"** (#787D8F, #8FA3AD, #6D7E82, #B9C7C7, #6B7280, #64748B, #8C8C8C, #5A6B75, #8E8E93, #CBD5E1 + asset #BEBEBE/#8E8E8E + token #94A3B8) ve **12 farklı "siyaha yakın" zemin** (#000000, #020610, #020617, #000304, #031822, #0A1128, #0F1A2E, #0F1D3A, #121212, #1A2345, #1C1C1E, #1E1E1E) — koyuluk merdiveni tanımsız.

### R-6 · `Color(hex:)` sessizce siyaha düşüyor
- **Yer:** Extensions&Enums/Color.swift:25-37 — `scanHexInt64` başarısız olursa rgb=0 kalır → renk sessizce SİYAH. Alpha/8-hane desteği ve doğrulama yok. ~64 çağrı sunucu verisinden renk alıyor (`Color(hex: payload.categoryColor)` vb.); Components/Animations/AchievementCelebrationOverlay.swift'in 18 çağrısının tamamı bu yolda — bozuk string gelirse koyu zeminde GÖRÜNMEZ kutlama.

### R-7 · Diğer
- Sistem renkleri: 13 kullanım/10 dosya; 11'i `.red` ve tümü "hata/silme" anlamında `.colorError` olmalıydı (Friends.swift:87,141,234 · WorldChatView.swift:141 · AgeGateField.swift:46 · ProfileItem.swift:85 · GiftSheet.swift:171 · BarterSheet.swift:202 · ForgeAnimationOverlay.swift:291 · OAuthReauthSheet.swift:36 · CryptoTickerRow.swift:38).
- Opacity türetmesi: 1936 literal `.opacity(0.x)`, 25+ farklı basamak; kanonik `accentBorder()` 0.18 değeri 35 yerde elle yazılmış (helper atlanmış). "0.3" ile "0.30" ayrı ayrı mevcut.
- `Color.swift:118-133`: `ItemTier.nameColor` ile `tier*` token'ları bilinçli farklı tutulmuş (paragon 60A5FA vs 3B82F6; ancient FB923C vs F97316) — mühürlü karar ama oyuncu aynı ekranda iki farklı "ancient turuncusu" görüyor (ItemTier.swift:131 vs :143→.tierAncient).
- SetCompletionHost.swift:66-68 + :76-78 — aynı 3 renk hem Color hem String olarak elle çift yazılmış; dosyanın kendi yorumu "senkron tutulmalı" diye itiraf ediyor.

### R-8 · CANLI turda gözlenen renk tutarsızlıkları
- 22-pnl.png: Gerçekleşmiş PnL tutarı KIRMIZI, hemen altındaki yüzdesi (-79.46%) GRİ; Total PnL'de ise tutar+yüzde birlikte YEŞİL — aynı karttaki değer/yüzde renk eşleşmesi tutarsız.
- 12-settings.png: "Temponu kur" upsell banner'ı doygun mint→mavi→mor gradyan — uygulamanın koyu RDL dilinin tamamen dışında bir renk ailesi; 17-forge.png "Eşya Seç" (teal→mavi gradyan) ve 30-onboarding.png "Next" (aynı gradyan) ile birlikte ikinci bir "gradyan CTA" ailesi oluşmuş durumda; Terminal "Al" (düz mint), VIP "Üyelikle Etkinleştir" (düz mor), Gold fiyat hapları (düz sarı) ile yan yana dört ayrı CTA renk dili.
- 32-signin.png: "veya" ayraç çizgisi bordo (tema dışı; hata rengi çağrışımı).
- 16-friends.png: aktif sekme altı çizgisi ve "İSTEK GÖNDER" amber — kimlik (doktrin) aksanı olarak meşru; ama devre dışı buton zemini gri + amber metin kombinasyonu düşük kontrastta.

## (5) AUTHENTIC OLMAYAN TUŞLAR

**Resmî merdiven (RDL):** `LFAPressStyle` birincil (scale 0.92 + opacity 0.82; LFAPressStyle.swift:32) · `ScaleButtonStyle` ikincil (scale 0.95; ScaleButtonStyle.swift:25) · `PrimaryCTAStyle` para-CTA (sheen; LFAPressStyle.swift:56). Kullanım: LFAPress 137 · Scale 41 · PrimaryCTA 13 · `.plain` 10 = 201 stil atanmış çağrı.

### B-1 · ~223 Button hiç stil almamış (basılma geri bildirimi merdiven dışı)

> ⚠ **İKİ KEZ DÜZELTİLDİ.** İlk tur `Button` kurulumunu ~368 sayıp "~165 stilsiz" demişti (trailing-closure formunu eksik sayarak). 2. tur bunu 426 / 204 / ~222 diye düzeltti. **3. turda ikisi de yeniden ölçüldü ve yorum filtresi her iki sayıda da tutarlı uygulandı:**
>
> | Ölçüm | Yorum satırları HARİÇ | Yorum satırları dahil |
> |---|---|---|
> | `Button` kurulumu | **424** (`Button(` 86 + `Button {` 338) | 429 |
> | `.buttonStyle(...)` | **201** | 204 |
>
> Komut: `grep -rnE '(^|[^A-Za-z_])Button[[:space:]]*[({]' --include='*.swift' CryptoHighway/` (yorum satırları `grep -vE '^[^:]*:[0-9]+:[[:space:]]*(//|\*|/\*)'` ile düşülmüş). 2. turun **426**'sı ile bu turun **424**'ü arasındaki fark, yorum filtresinin uygulanma biçiminden geliyor (±2). 2. turun asıl tutarsızlığı ise filtreyi `Button` sayımına uygulayıp `.buttonStyle` sayımına **uygulamamış** olması: 204 değeri yorumları içeriyordu. **İki tarafı da aynı filtreyle ölçünce stilsiz buton = 424 − 201 = 223.**

- Depoda **424** `Button` kurulumuna karşılık **201** `.buttonStyle(...)` çağrısı var; kalan **~223** buton iOS varsayılan görünümünde (yalnız hafif opacity söner) — merdivenin "birincil sıkışır, ikincil hafif sıkışır" sözleşmesinin dışında. Aynı ekranda stillenmiş ve stillenmemiş butonlar farklı "his" veriyor.
- Somut örnek: **Components/CryptoMarket/ActionButton.swift:23-45** — Short/Action/Long üç butonu stilsiz VE haptic'siz; komşu Terminal aksiyon paneli LFAPress+heavy haptic. Ayrıca metinleri ("Short"/"Action"/"Long") yerelleştirilmemiş.

### B-2 · 93 `.onTapGesture` — buton gibi davranan ama buton olmayan yüzeyler
*(2. tur ölçümü: **93** occurrence — ilk turdaki 90, aynı satırda birden çok `onTapGesture` taşıyan satırları tek saydığı için eksikti.)*
- Basılma animasyonu yok, çoğunda haptic yok, VoiceOver'da "düğme" olarak tanıtılmaz. En yoğun: **NewComponents/Activity/HeaderView.swift (6 adet — :245, :262, :272, :287, :447, :494)**: uygulamanın en çok görünen üst bar'ındaki avatar/bakiye/rozet dokunuşlarının tamamı gesture; Components/Animations/ItemDropPopup.swift (7 — :120-:179 dismiss + :416 envanter köprüsü), Components/Silkroad/ScoreHeading.swift (3), View/Main/Chat/WorldChatView.swift:128 (mesaj satırı → moderasyon; görünür ipucu yok, yalnız haptic).
- MainTabView.swift:696/:717'deki çift onTapGesture (O-1) bu sınıfın en somut zararı.

### B-3 · Ortak buton bileşenleri arasında tutarsızlık
- **CustomButton** (Components/Common/CustomButton.swift:54-80; 36 çağrı, auth zincirinin birincil CTA'sı): `hapticFeedback()` (korumasız — K-1) + LFAPress + `.inter(normalize(16))` + dikey padding normalize(16) + corner normalize(12).
- **NewActionButton** (NewComponents/Common/NewActionButton.swift:10-51; 3 çağrı): haptic'i `UIImpactFeedbackGenerator(style:.medium)` ile DOĞRUDAN üretir (K-1 sınıfı — ayar bypass, üstelik farklı şiddet), font `.inter(16)` **normalize'sız**, corner radius 12 **normalize'sız**, dikey padding normalize(14), varsayılan zemini ölü asset'in hex kopyası `Color(hex:"0E7471")`. Aynı işlev (birincil aksiyon CTA'sı), iki farklı fizik + iki farklı ölçekleme.
- **CustomBorderButton** (CustomButton.swift:90-123): 0 çağrı — bilinçli mühürlenmiş ölü bileşen (belgeli).
- Haptic dili tutarsız: merdiven "anlamı call-site seçer, stil haptic taşımaz" derken (LFAPressStyle.swift:23-24) CustomButton/NewActionButton haptic'i BİLEŞENE gömüyor; **220** korumasız `hapticFeedback()` + 55 `HapticManager.fire` iki ayrı dil.

### B-4 · Sekme çubuğu ve toast etkileşimleri
- Tab bar dokunması korumasız `hapticFeedback()` (MainTabView.swift:271) + SFX; swipe geçişi ise SFX'siz/analytics'siz (D-1). Toast'un dokunuşu O-1 nedeniyle haptic'siz. Aynı jest ailesi üç farklı geri bildirim veriyor.

### B-5 · CANLI turda gözlenen buton bulguları
- 02-pro.png: Pro aksiyon barı (A/Action/R) — bkz. O-8; ayrıca bu bar gradyan zemin üstünde stilsiz `Button`lar (Components/CryptoMarket/ActionButton.swift emsali) — basılma geri bildirimi yok.
- 37-avatar.png: devre dışı CTA etiketi görünmez (D-10) — "buton var mı yok mu" belirsiz.
- 14-highwaypass.png (ve genel): push edilen ekranlarda görünür GERİ butonu yok — Highway Pass ekranında üstte hiçbir başlık/geri ok yok; çıkış yalnız kenardan kaydırma jesti (Components/Common/FullSwipeBack). Jesti bilmeyen kullanıcı için çıkmaz görünümü. Wallet/Inventory gibi ekranlarda üst şerit var ama geri oku orada da yok.
- 04-sidemenu.png: avatar rozeti "18" ile Bildirimler satırı rozeti "9" aynı anda farklı sayılar gösteriyor — iki rozet farklı kaynaktan besleniyorsa bile kullanıcı için tek "okunmamış" gerçeği olmalı.
- 28-deeplink-signals.png: sistemin "Open in CryptoHighway?" onayı — deeplink UX'inin gerçek yolunda ekstra sistem adımı var (Universal Link kullanılmadığı için özel şema onayı; ürün kararı olabilir, not edildi).

## (6) DİĞER UX

### U-1 · Spacing/tipografi disiplini: yüksek benimseme, sayılabilir kaçak
- Normalize ölçekleme çok iyi benimsenmiş: padding'de 2243 normalize'lı vs 49 ham sayı; gövde fontunda 1181 normalize'lı vs **54 ham boyut** (`.inter(14)` vb.). Ham kalanlar: NewComponents/Sheets/SelectPairSheet.swift (:139, :148, :161, :167, :177), NewComponents/Crypto/ProActionPanel.swift:72, NewComponents/Terminal/TerminalMerchantsCard.swift (:136, :148), NewComponents/Common/NewActionButton.swift:36 — bu ekranlarda yazı, küçük/büyük cihazlarda komşularından farklı oranda kalıyor.
- `.font(.system(...))` 1023 çağrının 655'i monospaced (Font.swift başlığına göre bilinçli ayrı HUD/rakam katmanı — meşru); kalan ~368'in çoğu SF Symbol boyutlandırması. Gövde metninde Inter dışı sistem fontu kullanan az sayıda gerçek kaçak var (örn. MainTabView.swift:832 ikon için meşru).
- Tek gövde fontu kuralı: `dmSans()` artık Inter'e delege (Font.swift:10-12) — 348 eski `dmSans` çağrısı görünürde farklı fontmuş yanılsaması veriyor; kod okunabilirliği borcu, piksel etkisi yok.

### U-2 · "Al" butonu "AI" gibi okunuyor (canlı turda gözlendi)
- Terminal satın alma CTA'sı Türkçede "Al" — Inter'de büyük A + küçük l, koyu zeminde "AI" olarak okunuyor (ekran görüntüsü: 00-oturum-kurulum.png). İngilizce "Buy"/"AL" tam genişlik büyük harf gibi bir çözüm değerlendirilebilir. Düşük ama ilk bakışta yanıltıcı.

### U-3 · Chat moderasyon keşfedilebilirliği
- Rapor/engelleme yolu "mesaja dokun" (WorldChatView.swift:128) — görsel ipucu yok (chevron/uzun-bas menüsü yok). Moderasyon notu metni var ama dokunulabilirliği söylemiyor. App Store 1.2 "iki dokunuş ötede" hedefi karşılanıyor ama keşfedilebilirlik zayıf.

### U-4 · `moderasyonSonucu` ve `gonderimHatasi` kalıcı
- ChatViewModel.swift:124-132/:148-153 — durum metinleri zamanla/temizlenmiyor; ekranda süresiz kalıyor.

### U-5 · Erişilebilirlik kapsamı dar
- 598 dosyada yalnız 56 `accessibility*` anotasyonu (~15 dosya). **93** onTapGesture yüzeyi VoiceOver'a "düğme" olarak tanıtılmıyor (B-2). `reduceMotion` desteği 10 yerde (iyi başlangıç: FrameRatePump/efekt katmanı) ama tören/parçacık yüzeylerinin çoğunda yok. Dynamic Type: özel fontlar sabit punto (normalize cihaz-genişliği ölçekler, kullanıcı yazı boyutu tercihini DEĞİL); `@ScaledMetric` 0 kullanım.

## (7) EKSİKLER

### E-1 · Test hedefi YOK (0 birim test, 0 UI testi)
- CryptoHighway.xcodeproj/project.pbxproj: `.xctest` hedefi yok; depoda `*Tests*` dosyası yok. 125K satır, para akışı (IAPManager), auth faz makinesi (SessionManager) dahil hiçbir yol XCTest ile korunmuyor. Depo bunu kısmen `tools/` altındaki ~40 Python "guard" script'iyle telafi ediyor (statik sözleşme nöbetleri — IAPManager.swift:12-29 başlığı bunu açıkça söylüyor: "iOS'ta test target'ı yok") — ama davranışsal regresyon koruması sıfır.
- Ek: SessionManager'daki 8sn tek-atış yarış zamanlayıcıları, IAP 409 ayrımı, DayClock UTC sınırı gibi geçmişte canlı bug çıkarmış mantıkların hepsi test edilebilir ve test yok.

### E-2 · Dark/Light variant yok; tema tercihi yanıltıcı olabilir
- Assets.xcassets **27** colorset'in hiçbirinde `appearances` yok (tek temalı koyu tasarım). Buna rağmen MainTabView.swift:96/:182-188 `userThemePreference` ("dark"/"light"/nil) okuyup `preferredColorScheme` set ediyor — light seçilirse renkler değişmez (tümü sabit), yalnız sistem bileşenleri (alert, klavye, sheet zeminleri) aydınlanır → yarı-aydınlık melez görünüm riski. Ya ayar kaldırılmalı ya paletlere light variant eklenmeli.

### E-3 · `AccentColor` boş
- Assets.xcassets/AccentColor.colorset bileşensiz — sistem varsayılanı (mavi) devrede; `.tint` çoğu yerde elle veriliyor ama unutulan sistem kontrolü mavi görünür.

### E-4 · `new-primary` / `new-primary-disabled` colorset'leri ölü (0 kullanım); `.tierPrimal`, `.tierBasic/HexBasic` token'ları ölü — palet bakım borcu (bkz. R-4).

## (8) BOZUK YAPILAR

### Y-1 · Çift kaynaklı tasarım sistemi (asset catalog + Color.swift) — R-2'nin kökü
- Aynı kavram iki mekanizmada (`.brand` asset / `.brandCyan` token). Yeni yüzeyler hangisini kullanacağını seçerken bölünüyor; guard'lar (tools/numbers/rdl_token_guard.py) tavanı tutuyor ama birleşme yönü tanımsız.

### Y-2 · İki paralel haptic API'si (K-1'in kökü)
- `hapticFeedback()` (ScaleButtonStyle.swift:34) + `HapticManager.fire` (HapticManager.swift:44) + `SFXManager.haptic` — üç giriş noktası, yalnız ikisi ayar-duyarlı.

### Y-3 · MainTabView type-check bütçesi mimariyi şekillendiriyor
- Kök zincire tek modifier eklemek derleyiciyi taşırıyor (MainTabView.swift:1842-1852 belgeli); köprü-modifier zinciri (AccountLinkBridge→StreakGuardBridge→DropInventoryBridge) bu yüzden iç içe. Bilinçli ve belgeli, ama kırılgan: bir sonraki overlay'in nereye ekleneceği kabile bilgisi.

### Y-4 · `-uiProbe`/`-authProbe`/`-fbCustomToken` DEBUG altyapısı
- Doğru şekilde `#if DEBUG` ile sınırlanmış (Release'e derlenmez — AppCoordinator.swift:95-113, :414-450; MainTabView.swift:1229-1534; SessionManager.swift:110-124). Bozukluk değil; kayda geçirildi çünkü canlı test bu kapılarla yapıldı.

### Y-5 · GuestSession cihaz-kapsamlı işaret sınırı (belgeli, ertelenmiş)
- GuestSession.swift:80-86 — bootstrap işareti cihaz kapsamlı, uid kapsamlı değil; belgelenmiş bilinçli erteleme. Senaryo gerçekleşirse misafir B, A'nın işaretiyle satırsız `.signedIn`e düşer (her istek 403). İzlenmeli.

## (9) CANLI TEST SONUÇLARI

**Ortam:** Xcode 26.6 (17F113) · `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` ile (xcode-select CLT'ye bakıyordu, değiştirilmedi) · Sim 1: iPhone Air (iOS 26.3, oturumlu tur) · Sim 2: iPhone 17e (taze kurulum, auth zinciri turu; ikinci ekran boyu da böylece görüldü).

**Build:** `xcodebuild -scheme CryptoHighway -project CryptoHighway.xcodeproj -destination 'platform=iOS Simulator,name=iPhone Air' -derivedDataPath build/klt-dd -configuration Debug build` → **BAŞARILI (exit 0)**, tek scheme: CryptoHighway. Taze build her iki sim'e `simctl install` ile kuruldu.

**Oturum:** Repo'nun kendi güvenli probe reçetesi (scripts/sim-probe.sh + ProbeDefaultsSeed.swift) izlendi: `-fbCustomToken "$(cat .sim-token)" -seedProbeDefaults -noPushPrompt -noAutoDailyReturn -noAchievementPop`. Token DEĞERİ hiçbir çıktıya/rapora yazılmadı; kapsam dışı depodaki mint script'i ÇALIŞTIRILMADI (mevcut, 39 dk yaşında `.sim-token` süresi dolmadan oturum kuruldu; Firebase oturumu keychain'de kalıcı olduğundan sonraki launch'lar tokensız yapıldı).

**PROD güvenliği:** Backend tek ortam (prod). Tur boyunca hesap açma, satın alma, claim, mesaj gönderme, işlem — hiçbir YAZMA eylemi yapılmadı; yalnız uygulamanın kendi açılış GET'leri/WS abonelikleri ve DEBUG probe rotaları (yalnız sahne kuran, grant tetiklemeyen rotalar). Auth ekranlarında hiçbir form GÖNDERİLMEDİ.

**Gezilen ekranlar (38 kare · /Users/ustareader/.claude/jobs/706cca3b/tmp/ios-shots/):**
| Kare | Ekran | Kare | Ekran |
|---|---|---|---|
| 00-oturum-kurulum | Terminal (oturum kanıtı) | 19-caravan | Caravan mağaza listesi (O-6 bulgusu) |
| 01-terminal | Terminal (Al/numpad) | 20-daily | Günlük Operasyon |
| 02-pro | Pro/CryptoMarket + grafik | 21-vip | VIP durum |
| 03-lfa | LFA Play (dōjō) | 22-pnl | PnL analizi |
| 04-sidemenu | Yan menü | 23-orderhub | Order Hub (Convergence) |
| 05-activity | Activity/karakter kartı | 24-streak | Streak Hub (LFA Hub) |
| 06-chat | Dünya Sohbeti (canlı mesajlar) | 25-foundernow | LFA + mantra (tören yakalanamadı) |
| 07-store | Abonelikler | 26-packreveal | Terminal (tören yakalanamadı) |
| 08-packs | Paketler | 27-dropnow | LFA (drop popup yakalanamadı) |
| 09-gold | Gold mağaza | 28/29-deeplink | Sistem onay diyaloğu (aşılamadı) |
| 10-wallet | P1X Cüzdan | 30-onboarding | Onboarding 1. sayfa |
| 11-inventory | Envanter/Koleksiyon | 31-authoptions | Giriş seçenekleri |
| 12-settings | Ayarlar | 32-signin | E-posta girişi |
| 13-graphics | Grafik & Performans | 33-createaccount | Hesap oluştur |
| 14-highwaypass | Highway Pass (boş sezon) | 34-guestentry | Misafir girişi |
| 15-events | Canlı Etkinlikler | 35-forgotpassword | Şifremi unuttum |
| 16-friends | Arkadaşlar | 36-createusername | Kullanıcı adı |
| 17-forge | Quantum Forge | 37-avatar | Avatar seçimi |
| 18-leaderboard | LFA sıralaması | | |

**Gezilemeyenler ve nedenleri (dürüst liste):**
- **Dokunma otomasyonu sınırı:** `simctl` tap desteklemiyor; repo araçları da sentetik dokunuş içermiyor (MainTabView.swift:1480-1489 aynı sınırı belgeliyor: "idb kurulu değil · System Events −25204"). Bu yüzden: form doldurma, sheet içleri (LongShortSheet, SelectPairSheet, satın alma onayları), coachmark turlarının ilerletilmesi, chat moderasyon sheet'i, pull-to-refresh davranışı canlıda doğrulanamadı.
- **Tören kareleri (foundernow/packreveal/dropnow):** rotalar koştu ama kareler sahneyi yakalayamadı — animasyonlar saniyeler içinde bitiyor ve `simctl` ile kare anı hassas senkronlanamıyor; 25/27'de dōjō mantra kartının `quietForAutoPresent`i bloklaması da (MainTabView.swift:1430-1437'de belgeli davranış) etken.
- **Deeplink'ler (`cryptohighway://signals`, `/market/deployments`):** `simctl openurl` SpringBoard'un "Open in CryptoHighway?" onayını tetikliyor; onay dokunuşsuz geçilemedi (28/29 kareleri diyaloğu gösteriyor). Statikte hat sağlam (DeepLinkRouter.swift:60-68 + SceneDelegate iki kancası).
- **Prod-yazma gerektirenler (bilerek atlanmış):** kayıt/giriş formu gönderimi, misafir "Yola Çık", satın alma/restore, chat mesajı gönderme, claim'ler. Kural: prod'a yazan adım atılmaz.
- **Sekme kök ekranlarından Terminal/Pro/LFA dışındaki derin dokunuş akışları** (ör. CoinDetail'e giriş, pozisyon açma paneli) — dokunma sınırının sonucu.
- E-posta doğrulama/parola sıfırlama zincirinin sunucu-bağımlı adımları (verifyEmail, resetPassword ekranları probe ile açılabilirdi ama oturumsuz sim'de içerik boş kalacaktı; forgotPassword örnek olarak alındı).

**Konsol:** `log show --last 30m --predicate 'process == \"CryptoHighway\"'` — çökme/exception YOK; 171K satır ağ-ağırlıklı log; dikkat çeken tek örüntü D-14 (`/logs/error`e 30 sn'de bir POST).

**Temizlik:** Her iki uygulamada terminate + her iki sim `shutdown` yapıldı.

## (10) KAPSAM MUHASEBESİ

> **ÖLÇÜM DAMGASI:** Bu rapordaki tüm sayılar ve `dosya:satır` çapaları `CryptoHighwayIOS` deposunun `5b48929e` commit'inde (`chore(ios): build 264`) ölçülmüştür; ölçüm anında çalışma ağacı **temizdi** (commit edilmemiş değişiklik yoktu). Sayıları doğrulamak için `git show 5b48929e:<yol>` kullanın.

**Hedef: %100 — gerçekleşen kapsam ve yöntem şeffaflığı:**
- **Statik / dosya envanteri:** 598 Swift dosyası (~125K satır). Satır satır TAM okunanlar (~7.400 satır): AppDelegate, SceneDelegate, ViewController, RootView, AppCoordinator, SessionManager, GuestSession, APIClient, MainTabView (1883), AuthViewModel (1156), IAPManager (714), ChatViewModel, WorldChatView, RealTimeService'in servis katmanı (~600/1394), CustomButton, NewActionButton, ActionButton, LFAPressStyle, ScaleButtonStyle, HapticManager, Font, Normalize, ProbeDefaultsSeed, DeepLinkRouter(80), ErrorMapper(60), Color.swift + AnalyticsManager/Market kritik bölümleri.
- **Desen taramasıyla (grep) %100 dosya kapsamı:** force unwrap (`try!`/`as!`/`.first!`/URL zorlaması), fatalError, TODO/FIXME, Timer/weak-self/asyncAfter/NotificationCenter/Task.detached, buttonStyle/onTapGesture envanteri, haptic çağrıları, normalize'sız font/padding, accessibility/reduceMotion/ScaledMetric, hard-coded renk desenleri — bu taramalar 598 dosyanın tamamına dokundu. Renk envanteri ayrıca tüm .colorset'leri ve Doctrine/ kural dosyalarını kapsadı.
- **Tek tek okunMAyanlar:** ~520 view/component dosyasının gövdesi satır-satır okunmadı (ekonomik olarak imkânsız); bunlar desen taramaları + 38 ekran karesiyle (görsel doğrulama) kapsandı. Bu yüzden bileşen-içi mantık hataları (ör. tek bir ekranın state akışı) bu raporda ancak desen/ekran izine düştüyse yakalanmıştır.
- ✅ **`Doctrine/` KAPATILDI (3. tur) — 25 dosya / 13.750 satır tarandı, mevcut bulgular bunlara karşı sınandı.**

  **Sonuç: 1 mühürlü karar çıktı (geri çekildi).**
  | Bulgu | Doctrine kaynağı | Karar |
  |---|---|---|
  | **O-8'in ilk yarısı** — "A/R glif harfleri eski sözlük artığı, kusur" | `LONG_SHORT_INVERSION.md:635` ("A/R glif kimliği … **aynen korunur**", ikincil kimlik satırı **opsiyonel**) + `:514` ("ProActionPanel yorumu … **kod değişmez**") | 🔴 **MÜHÜRLÜ KARAR — geri çekildi.** "RANK·USERNAME·SCORE" ve "NOT YET" ile aynı sınıf. O-8'in ikinci yarısı (tek butonda EN "Action" + TR "KAPAT") kapsam dışı, **geçerli kaldı** |

  **Beklenenin tersi: Doctrine üç bulguyu ÇÜRÜTMEDİ, DOĞRULADI.** Tarama yalnız yanlış alarm avlamadı; mevcut bulgulara belge dayanağı da kazandırdı:
  | Bulgu | Doctrine kaynağı | Etki |
  |---|---|---|
  | **O-5** (auth akışında yerelleştirilmemiş EN metinler) | `VITRIN_GIRIS_ZINCIRI_VERDICTS.md:33` — *"TR/EN LOCK-STEP İHLALİ — planın kendi R10 standardına aykırı"*; açıkça *"mevcut zincir de büyük ölçüde hardcoded EN"* diyor ve düzeltmeyi şarta bağlıyor: *"ya iki .strings dosyasına anahtar ekle, ya da 'auth zinciri bilinçli EN-only' kararını **belgeye yaz**"* | **GÜÇLENDİ.** Bu, O-8'in tersi durum: kararın "mühürlü" olmadığı, aksine **henüz yazılmadığı** belgeyle sabit. O-5 bir yanlış alarm değil, doktrinin kendi açık kalemi |
  | **K-1** (haptic ayarı 220 çağrıda baypas) | `TRUE_POWER_CHAIN_NESTING.md:982` — *"`hapticFeedback()` şu an `set`'in en başında koşulsuz → **davranış değişikliği, tek satır değil**"* | **DOĞRULANDI + BİR İDDİAM DÜZELTİLDİ.** Koşulsuzluk tespiti belgeyle teyitli; ama K-1'in kapanışındaki *"Düzeltme tek satır guard"* cümlesi **fazla iyimser** — doktrin en azından MainTabView yolu için bunun tek satır olmadığını, davranış değişikliği sayıldığını yazmış |
  | **D-14** (30 sn'de bir `POST /logs/error`) | `ILK_OTURUM_CITA.md:292` — *"`/logs/error`'ın **uç-bazlı kendi limiti yok**"* (karşılaştırma: `analytics.route.ts:39-45` kullanıcı anahtarlı) | **BAĞLAM KAZANDI.** İstemci tarafındaki sürekli akış gözlemi, sunucu tarafında sınırsız bir uçla buluşuyor |

  Ayrıca `VITRIN_GIRIS_ZINCIRI.md:84-95` giriş zincirinde 12 ayrı kusuru (ölü geri oku, boş isimle hesap, "Skip" aslında "Geri", boş avatar URL'i vb.) **zaten kusur olarak** listeliyor — yani bu depoda `Doctrine/` yalnız mühür değil, **açık bug defteri** olarak da kullanılıyor. Bu, "Doctrine'de geçen her şey mühürlü karardır" varsayımının yanlış olduğunu gösteriyor: her kalem tek tek okunmalı (O-8 mühür, O-5 açık kalem — ikisi de aynı klasörde).

- **Hâlâ açılmayan dizinler (dürüst kalan boşluk):**
  | Dizin | İçerik | Durum |
  |---|---|---|
  | `karne/` | 37 alt klasör / **113 dosyanın 107'si `.png`** (tur karneleri: `a11y`, `dil-basarim`, `c9-d*`, `2026-08-09-sim` …) | **Bilerek atlandı.** İçerik ezici çoğunlukla ekran karesi; metinsel karar yükü düşük, bedeli düşük sayıldı. `dil-basarim` klasörü O-9'un konusunda önceki bir turu işaret ediyor — bir sonraki tur için en yüksek öncelikli kalan kalem budur |
  | `ContentPacks/` | `bushido-content-pack.md` + `gen-bushido-tiers.py` | Hiç açılmadı (içerik/tier üretimi; bu raporun bulgu sınıflarıyla kesişimi düşük) |
- **2. turdaki boşluğun bedeli somut ve ölçüldü:** O turda kaldırılan **iki yanlış alarmın ikisi de** (O-9'daki "RANK · USERNAME · SCORE" ve "NOT YET") tam olarak bu okunmamış karar yazılarından doğdu; 3. turda **üçüncüsü** (O-8'in ilk yarısı) aynı kaynaktan çıktı. Yani bu klasörün okunmaması toplamda **3 yanlış alarma** mal oldu — ve üçü de ancak klasör açıldıktan sonra kapandı. Kararlar aslında koda da yorum olarak düşülmüştü (`LeaderBoardListView.swift:104-106`, `ZeroLaw.swift:42-70`, `Inventory.swift:91`) — yani ilk tur, kusur saydığı satırın hemen üstündeki gerekçeyi okumadan rapora yazmış. `karne/dil-basarim` klasörünün adı, O-9'un konusunda daha önce bir tur yapıldığını da işaret ediyor; o karne okunmadı.
- **Ders (yönteme yazıldı):** Bu depoda kod içi karar dokümantasyonu istisnai derecede iyi (künyede zaten yazılmıştı) — bu, bir "kusur" bulunduğunda **önce çevresindeki 10 satır yorumun okunmasını** zorunlu kılar. Statik desen taraması tek başına bu depoda yanlış alarm üretir.
- **Canlı tur:** 27 farklı yüzey görsel olarak doğrulandı (yukarıdaki tablo); 6 kalem dürüstçe "gezilemedi" listesinde.
- **Çalıştırılmayanlar (kural gereği):** scripts/device-deploy.sh, testflight.sh, push-verify.sh, asc-upload-appstore-screens.py (yalnız isim/amaç düzeyinde bakıldı, İÇERİKLERİ dahi çalıştırılmadı); kapsam dışı `../CryptoH1` deposuna girilmedi; mint script çalıştırılmadı.
- **Değiştirilen dosya: 0** — yalnız bu rapor + ios-shots/ karneleri + build/klt-dd derleme çıktısı (build klasörü .gitignore kapsamında) üretildi.
