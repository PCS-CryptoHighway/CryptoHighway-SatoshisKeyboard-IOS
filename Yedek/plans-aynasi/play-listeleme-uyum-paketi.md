# PLAY LİSTELEME UYUM PAKETİ — kopyala-yapıştır (2026-08-29)

> ✅ **YETKİ ALINDI (2026-08-29):** servis hesabı Play API'ye erişiyor
> (yoklama `403` → `404`). Listeleme metni API ile YAZILDI — ama commit
> **Data Safety** eksikliğinden reddedildi (aşağıda). Canlıda değişiklik YOK.
>
> **Bu, KUŞAK 0 brief'inin [0.5] konsol kalemidir.** Kodla kapatılamaz —
> Google Play Console'da elle yapılır. Konsola erişimim yok (Play
> Developer API için servis hesabı `.env`de YOK — ölçüldü), ama işin
> **metin ve karar yarısı burada bitmiş durumda**: aşağıdaki her kutu
> doğrudan yapıştırılabilir ve her sayı ölçüldü.
>
> **Kaynak (kanonik):** `CryptoHighwayIOS/AppStoreSubmission/app-store-metadata.md`
> — o dosya bir makine sözleşmesi taşır (`asc-metadata-drift.ts` onu canlı
> App Store sayfasıyla karşılaştırır), yani buradaki metinler App Store ile
> **aynı kaynaktan** gelir. İki mağaza ayrışmaz.

---

## NEDEN ACİL — üç ihlal, ikisi regülasyon

Rapor 10 §1.4 canlı Play listelemesini ölçtü ve üç kalem buldu:

| # | Bugün Play'de yazan | Neden ihlal |
|---|---|---|
| 1 | **"Experience leveraged trading"** | **Kaldıraç vaadi.** Ürünün kendi disclaimer'ı ve App Store metninin tamamı *"100% simulated, virtual currency only"* çerçevesinde. Kaldıraçlı ticaret vaadi hem o çerçeveyi çürütür hem finansal ürün iması taşır. |
| 2 | **"Learn crypto trading with a real-time, risk-free simulator"** | **Öğretme/beceri iddiası.** "Learn … trading" bir eğitim/finansal danışmanlık iması; ürün bir OYUN. |
| 3 | **Content rating: "Everyone"** | Ürün **17+**. Mağaza herkese uygun diyor — derecelendirme ile içerik ayrışıyor (IARC yeniden doldurulmalı). |

⚠ Ve listeleme **RN sürümüne** ait (son güncelleme 1 Nisan 2026, "10+
indirme"). Android canlandırması ayrı bir kuşağın işi; ama **uyum arızası
canlandırmayı beklemez** — bugün yayında duran metin bugün ihlal ediyor.

---

## ▸ İNGİLİZCE (en-US) — birincil

### 1. Uygulama adı — Play limiti 30

```
CryptoHighway: Trade Sim Game
```
**29 / 30**

### 2. Kısa açıklama — Play limiti 80

> ⚠ iOS'ta bu alanın karşılığı YOK (App Store'da "Subtitle" 30 karakter).
> Aşağıdaki satır Subtitle'ın konumlamasını (`Real prices. Real discipline.`) Play'in 80 karakterine
> taşır ve **bugünkü ihlalli satırın yerine geçer**.

```
Real prices. Fake money. Real discipline. A 100% simulated crypto trade game.
```
**77 / 80** — "learn/teach" yok · kaldıraç yok · gerçek para iması yok.

### 3. Tam açıklama — Play limiti 4000

```
Real prices. Fake money. Real discipline.
Live BTC/ETH/SOL charts, 100% simulated trades - virtual currency only, never real money.
The heart is LFA, a focus-and-patience skill game. P1X is never sold — earned in play. First 10,000 founders: 3,000 Gold + gear. It is going to hurt more.

CryptoHighway is a crypto-trading-THEMED arcade GAME - not a real exchange, and not real money. Every chart, every trade and every coin you "own" is 100% simulated and played with in-game virtual currency. Live BTC, ETH and SOL prices (via public market data) flow through the app for an authentic feel - but nothing here is real: no real trades, no deposits, no withdrawals, no cash-out.

THE HEART: LASER FOCUS AGAIN (LFA)
At its core, CryptoHighway is a focus-and-patience skill game. Drop into the LFA loop, build precise combos, chase the Omegatsu reward windows, and earn P1X - the in-game reward currency that is never sold — earned in play. It is a game about attention, timing and discipline, wrapped in a neon crypto-trading world.

A SIMULATED TRADING WORLD
Open the Terminal and trade simulated long/short positions on real ticker symbols with live, real-time prices. The mechanics mirror a real exchange, so the decision-making and skills you practice are genuine - but the money is always virtual.

QUANTUM FORGE
Upgrade and fuse your gear in the Quantum Forge. Every attempt shows its exact success probability up front, and a full-resource commit gives a guaranteed 100% upgrade - there is always a fair, non-random path forward.

PROGRESS & COMPETE
- Daily streaks: keep your focus chain alive
- Daily challenges and achievements to unlock
- Global leaderboards for LFA, streaks and simulated market performance
- Collect and equip virtual items with passive effects

VIRTUAL CURRENCY & PURCHASES
- P1X: earned only by playing - never for sale
- Gold: a virtual currency you can earn in-game or buy, used in the Quantum Forge
- Optional in-app purchases include consumable virtual Gold, a one-time Starter Pack, and Basic / Premium / Pro / Ultimate subscriptions that grant in-game Gold, equipment, and items plus ongoing passive in-game bonuses
- Every purchase grants in-game virtual benefits ONLY - never real money, real crypto, or anything redeemable for cash

Subscriptions auto-renew at the price and period shown in the App Store unless cancelled at least 24 hours before the current period ends. Manage or cancel anytime in Settings > Apple ID > Subscriptions.

IMPORTANT
This app is for entertainment and focus-training only. It is NOT a real exchange and offers NO financial advice, investment recommendations, or guarantees of real-world performance. All currencies and items are virtual, have no real-world value, and cannot be transferred out of the app. You will review and accept a clear disclaimer before you play.

Price data via public market data feeds (e.g. Binance). Crypto names and prices are shown only as aesthetic context for simulated gameplay.

Privacy Policy: https://api.cryptohighway.app/privacy
Terms of Use: https://api.cryptohighway.app/terms
Age rating: 17+
```
**3098 / 4000**

---

## ▸ TÜRKÇE (tr-TR)

### 1. Uygulama adı — Play limiti 30

```
CryptoHighway: Borsa Oyunu
```
**26 / 30**

### 2. Kısa açıklama — Play limiti 80

> ⚠ iOS'ta bu alanın karşılığı YOK (App Store'da "Subtitle" 30 karakter).
> Aşağıdaki satır Subtitle'ın konumlamasını (`Gerçek fiyat, gerçek disiplin`) Play'in 80 karakterine
> taşır ve **bugünkü ihlalli satırın yerine geçer**.

```
Gerçek fiyatlar. Sahte para. Gerçek disiplin. %100 simüle kripto oyunu.
```
**71 / 80** — "learn/teach" yok · kaldıraç yok · gerçek para iması yok.

### 3. Tam açıklama — Play limiti 4000

```
Gerçek fiyatlar. Sahte para. Gerçek disiplin.
Canlı BTC/ETH/SOL grafikleri, %100 simülasyon işlemler - yalnızca sanal para, asla gerçek para.
Kalbi LFA: odak-ve-sabır beceri oyunu. P1X asla satılmaz, yalnız kazanılır. İlk 10.000 kurucuya: 3.000 Gold + teçhizat. It is going to hurt more.

CryptoHighway, kripto-ticaret TEMALI bir arcade OYUNDUR - gerçek bir borsa değildir ve gerçek para içermez. Her grafik, her işlem ve "sahip olduğun" her coin %100 simülasyondur ve oyun-içi sanal para ile oynanır. Canlı BTC, ETH ve SOL fiyatları (kamuya açık piyasa verisiyle) otantik bir his için uygulamada akar - ama buradaki hiçbir şey gerçek değildir: gerçek işlem yok, para yatırma yok, para çekme yok, nakite çevirme yok.

KALBİ: LASER FOCUS AGAIN (LFA)
Özünde CryptoHighway bir odak-ve-sabır beceri oyunudur. LFA döngüsüne dal, hassas combolar kur, Omegatsu ödül pencerelerini kovala ve P1X kazan - yalnızca oynayarak kazanabileceğin oyun-içi ödül para birimi (asla satın alınmaz, asla satılmaz). Bu; dikkat, zamanlama ve disiplin üzerine kurulu, neon bir kripto-ticaret dünyasına sarılmış bir oyundur.

SİMÜLE BİR TİCARET DÜNYASI
Terminal'i aç ve gerçek sembol fiyatlarıyla, canlı ve gerçek zamanlı olarak simüle long/short pozisyonlar aç. Mekanikler gerçek bir borsanınkilerle aynı çalışır; yani geliştirdiğin karar verme ve beceriler otantiktir - ama para her zaman sanaldır.

QUANTUM FORGE
Eşyalarını Quantum Forge'da yükselt ve birleştir. Her deneme, kesin başarı olasılığını önceden gösterir; tam kaynak yatırımı ise garantili %100 yükseltme verir - her zaman adil, rastlantısal olmayan bir yol vardır.

İLERLE & YARIŞ
- Günlük seriler: odak zincirini canlı tut
- Açılacak günlük görevler ve başarımlar
- LFA, seri ve simüle piyasa performansı için küresel lider tabloları
- Pasif etkili sanal eşyalar topla ve kuşan

SANAL PARA & SATIN ALMALAR
- P1X: yalnızca oynayarak kazanılır - asla satılmaz
- Gold: oyun-içi kazanabileceğin veya satın alabileceğin, Quantum Forge'da kullanılan sanal para
- İsteğe bağlı uygulama-içi satın almalar: tüketilebilir sanal Gold, tek seferlik Başlangıç Paketi ve oyun-içi Gold, ekipman, eşya ve sürekli pasif oyun-içi bonuslar sağlayan Basic / Premium / Pro / Ultimate abonelikleri
- Her satın alma YALNIZCA oyun-içi sanal fayda sağlar - asla gerçek para, gerçek kripto veya nakite çevrilebilir bir şey değildir

Abonelikler, mevcut dönem bitmeden en az 24 saat önce iptal edilmezse App Store'da gösterilen fiyat ve dönemde otomatik yenilenir. Ayarlar > Apple Kimliği > Abonelikler'den istediğin zaman yönet veya iptal et.

ÖNEMLİ
Bu uygulama yalnızca eğlence ve odak-antrenman amaçlıdır. Gerçek bir borsa DEĞİLDİR; hiçbir finansal tavsiye, yatırım önerisi veya gerçek dünya performans garantisi sunmaz. Tüm para birimleri ve eşyalar sanaldır, gerçek dünya değeri yoktur ve uygulama dışına aktarılamaz. Oynamadan önce net bir bildirimi inceleyip kabul edeceksin.

Fiyat verisi kamuya açık piyasa veri akışlarıyla sağlanır (ör. Binance). Kripto isimleri ve fiyatları yalnızca simüle oynanış için estetik bağlam olarak gösterilir.

Gizlilik Politikası: https://api.cryptohighway.app/privacy
Kullanım Koşulları: https://api.cryptohighway.app/terms
Yaş sınırı: 17+
```
**3195 / 4000**

---

## 🔴 ▸ ÖN KOŞUL — DATA SAFETY (bu olmadan HİÇBİR güncelleme girmiyor)

**2026-08-29'da ölçüldü, raporda YOKTU.** Listeleme metni API ile yazıldı
(iki dil de `HTTP 200`) ama commit reddedildi:

```
COMMIT → HTTP 400 · This app has no data safety declaration.
```

⇒ Play, Data Safety formu doldurulmadan **hiçbir** listeleme değişikliğini
kabul etmiyor. Yani ihlalli metin (`Learn` · `risk-free` · `leverage`) o
form dolana kadar **canlı kalıyor**. Bu bir sıra meselesi değil, bir KAPI.

**Nerede:** Play Console → **Policy → App content → Data safety** → *Start*

### Cevap taslağı — ŞEMADAN türetildi, uydurulmadı

Aşağıdaki her satır `prisma/schema.prisma`da ölçülen alanlara dayanır.
⚠ Son karar senin: form bir BEYANDIR, yanlış beyan politika ihlalidir.

| Play kategorisi | Veri tipi | Kaynak (ölçüldü) | Toplanıyor | Paylaşılıyor |
|---|---|---|---|---|
| Personal info | **Email address** | `User.email` | Evet | Hayır |
| Personal info | **Name** | `User.name`, `User.username` | Evet | Hayır |
| Personal info | **User IDs** | `User.id`, `AnalyticsEvent.installId` | Evet | Hayır |
| Financial info | **Purchase history** | `Purchase` (provider · transactionId · priceUsd) | Evet | Hayır |
| Messages | **Other in-app messages** | `ChatMessage.body` | Evet | Hayır |
| App activity | **In-app actions** | `AnalyticsEvent.name/props` | Evet | Hayır |
| App info & performance | **Crash logs / Diagnostics** | `UiErrorLog.stack/message` | Evet | Hayır |
| Device or other IDs | **Device or other IDs** | `DeviceToken.token` (push) | Evet | Hayır |

**Amaçlar** (her satır için): *App functionality* · *Analytics* ·
*Account management*. Reklam/pazarlama amacı **YOK** (rewarded ads hattı
`ADS_ENABLED` ile KAPALI — açılırsa bu form güncellenmelidir).

**Güvenlik soruları:**

| Soru | Cevap | Dayanak |
|---|---|---|
| Aktarımda şifreleniyor mu? | **Evet** | HTTPS/TLS — Gizlilik Politikası §9 |
| Kullanıcı silme talep edebilir mi? | **Evet** | `DELETE /users/me` (2026-08-29) + uygulama içi silme |
| Veri toplamak zorunlu mu? | Kısmen isteğe bağlı | Sohbet ve push isteğe bağlı |
| Bağımsız güvenlik denetimi | **Hayır** | Yapılmadı — "evet" demek beyan ihlali olur |

⚠ **Firebase (Google) bir İŞLEYİCİDİR, "paylaşım" değildir** — kimlik
doğrulama ve bildirim bizim adımıza işler. Play'in tanımında *sharing* =
başka bir ŞİRKETE aktarım; hizmet sağlayıcı işleme bunun dışındadır.

**Gizlilik Politikası URL'si** (form ister): `https://api.cryptohighway.app/privacy`

⇒ Form gönderilince bana **"data safety tamam"** de; listeleme metnini
tekrar yazıp commit ederim (metin hazır, iki dil de ön kontrolden geçti).

---

## ▸ IARC YENİDEN DEĞERLENDİRME → 17+

Play Console → **Policy → App content → Content ratings → Start new questionnaire**.
Kategori: **Game**. Kanonik cevaplar (App Store 17+ gerekçesiyle birebir):

| Soru ailesi | Cevap | Gerekçe |
|---|---|---|
| Şiddet · cinsellik · küfür · uyuşturucu | **Hayır** | Yok. |
| **Simüle kumar / kumar teması** | **EVET** | Ürün simüle ticaret + bahis benzeri risk temposu taşıyor; App Store derecesi de bu yüzden **17+**. Bu kutuyu işaretlememek, iki mağazayı ayrıştırır. |
| **Gerçek parayla kumar** | **Hayır** | Nakde çevirme YOK, para yatırma YOK, çekim YOK. |
| Uygulama içi satın alma | **EVET** | IAP var (`starter_099`, Gold, abonelik). |
| Kullanıcı etkileşimi / paylaşım | **EVET** | Dünya sohbeti + DM + arkadaş (sunucuda canlı). Moderasyon: küfür filtresi + rapor + engelleme mevcut. |
| Konum paylaşımı | **Hayır** | Yok. |

⚠ **"Simüle kumar" kutusu işaretlenmezse anket 17+ ÜRETMEZ** — kalem 3 o
yüzden bir "derece seç" işi değil, bir **anket** işidir.

---

## ▸ GÖRSELLER — kaldıraç gösteren kareler KALDIRILIR

Play Console → **Grow → Store presence → Main store listing → Graphics**.

Kaldırma ölçütü (metinden BAĞIMSIZ, karenin KENDİSİNE bakılır):

- Kare üzerinde **`10x` · `25x` · `50x` · `100x`** gibi çarpan rozeti var mı?
- **"Leverage" / "Kaldıraç"** kelimesi geçiyor mu?
- **Long/Short pozisyon paneli** kaldıraç seçici (slider/segment) ile mi görünüyor?

Üçünden birine **evet** ise kare iner. Yerine konulacaklar App Store seti
ile aynı olmalı — iki mağaza aynı ürünü göstermeli.

⚠ **Ekran görüntüsü setinin kendisi ayrı bir açık kalemdir** (App Store
tarafında da 6 karenin caption'ları yazılı, görselleri Reader'ın çekim
oturumuna bağlı). Bu paket yalnız **ihlalli olanın inmesini** kapsar;
yerine yeni kare üretmek o oturumun işi.

---

## ▸ DOĞRULAMA — iş bitince

1. `play.google.com/store/apps/details?id=com.pcs.cryptohighway` açılır.
2. Açıklamada **"leveraged"** ve **"Learn"** kelimeleri **0 kez** geçmeli.
3. **Content rating** satırı **17+** (ya da bölgesel karşılığı) göstermeli.
4. Görsellerde çarpan rozeti / kaldıraç seçici **kalmamalı**.

> Dördü de gözle doğrulanır; API'siz ölçülebilir tek yol budur ve
> **"yayınladım" bir kanıt değildir** — mağaza sayfası kanıttır.

