# CryptoHighway — App Store Listing Metadata

App: **CryptoHighway** — a crypto-trading-THEMED iOS **game** (simulated, virtual currency only).
Bundle id: `com.pcs.cryptohighway`
Developer: **PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ** — Istanbul, Turkiye
Age rating: **17+** (simulated trading / gambling-like theme)
Version: **1.0**

> **MAKİNE SÖZLEŞMESİ (2026-08-22) — bu dosyanın başlıkları artık ÇAPADIR.**
> `CryptoHighwayServer/scripts/asc-metadata-drift.ts` bu dosyayı okuyup CANLI App
> Store sayfasıyla karşılaştırır (nöbet: `tests/app/asc-metadata-drift.test.ts`).
> Ayrıştırıcı satır numarasına değil ŞU SEMBOLLERE bağlıdır — biçim değişirse
> nöbet **sessizce boş geçmez, KIRILIR** (`SPEC EKSİK ALAN`):
> - yerel başlığı: tek `#` ile `LOCALE:` ve parantez içinde kod — ör. `(en-US)`, `(tr)`
> - alan başlığı: üç `#` ile `App Name` · `Subtitle` · `Keywords` · `Promotional Text`,
>   ardından `(limit N…)` ve hemen altında ``` çitli değer
> Değeri değiştirmek serbesttir (metin zaten değişsin diye var); **başlığı yeniden
> adlandıran, ayrıştırıcıyı da güncellemelidir.** Çitin altındaki gerekçe satırları
> değere DAHİL DEĞİLDİR.
>
> Compliance note: every field below frames the app as a **game / simulator** played with **virtual in-game currency**. Nothing implies real money, real crypto, real-stakes gambling, deposits/withdrawals, cash-out, or financial returns. Live BTC/ETH/SOL ticker prices (via public market data) appear only as aesthetic context for simulated gameplay. A mandatory first-launch disclaimer (EN + TR) must be accepted before playing — copy is grounded in `DisclaimerViewModel.swift`.

---

## URLs & Categories (shared, all locales)

| Field | Value |
|---|---|
| **Support URL** | https://cryptohighway.app |
| **Marketing URL** | https://cryptohighway.app |
| **Privacy Policy URL** | https://api.cryptohighway.app/privacy |
| **Terms of Use (EULA) URL** | https://api.cryptohighway.app/terms |
| **Primary Category** | **Games → Simulation** |
| **Secondary Category** | **Games → Casual** |

**Category rationale:** The product is a *simulated* trading world built on the tap/combo LFA loop — **Simulation** is the most accurate primary genre and reinforces the "this is a sim, not a real exchange" framing that keeps the listing review-safe; **Casual** is the right secondary for the short-session, combo-tapping, leaderboard-chasing core loop. (Avoid Finance — it is not a finance app and that category would misrepresent it and risk rejection.)

---

# LOCALE: English (en-US) — PRIMARY

### App Name (limit 30)
```
CryptoHighway: Trade Sim Game
```
**29 / 30** — includes "CryptoHighway"; "Sim Game" signals simulated + game (compliance-safe).

### Subtitle (limit 30)
```
Real prices. Real discipline.
```
**29 / 30** — Aşama-5 karşı-konumlama (skill koşusu, 2026-08-09): 16 rakibin
hepsi zahmetsizlik satarken tek farklı ses; "Sim Game" çerçevesi başlıkta
korunur, fark alt başlıkta yaşar. Eski: "Virtual trades, real focus" (savunmacı).

### Promotional Text (limit 170)
```
Live BTC/ETH/SOL prices, 100% simulated trades. Master the LFA focus game, build combos, climb the leaderboard. Virtual currency only - never real money.
```
**153 / 170**

### Description (limit 4000)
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
**2765 / 4000**

### Keywords (limit 100, comma-separated, no wasted spaces)
```
crypto,bitcoin,paper trading,simulator,focus,tap,combo,idle,clicker,tycoon,btc,eth,sol,leaderboard
```
**98 / 100** — "trade sim"+"game" başlıkta zaten indeksli (dupe silindi);
"bitcoin" tam kelime hacmi "btc"den büyük; "paper trading" = yüksek-niyetli
arama + konumun compliance-safe adı. Misleading finans terimleri yine yok.

### What's New — v1.2 (limit 4000) — AKTİF SÜRÜM (Build 80)
```
A massive audio-visual overhaul - the game now feels alive.

- 21 hand-picked action sounds + 4 ambient soundscapes: every button, trade, forge and LFA strike has its own authentic voice
- Equip ceremonies that scale with item tier - Paragon, Ancient and Primal each land harder
- New matrix-rain loading transitions and pixel-art item icons across the whole game
- Merchant Zone fully stocked: 24 trading pairs with live orders from day one
- Clearer subscription plans: side-by-side tier comparison and honest benefit breakdowns
- Smoother LFA gameplay, faster screens, dozens of fixes and performance improvements

Everything remains simulated and played with virtual currency - no real money, no real trading. Thanks for playing!
```

### What's New — v1.0 (limit 4000)
```
Welcome to CryptoHighway 1.0 - our first release.

- Laser Focus Again (LFA): the core focus-and-combo skill game
- Simulated trading Terminal with live BTC / ETH / SOL prices
- Quantum Forge upgrade system with a guaranteed-upgrade path
- Daily streaks, challenges, achievements and global leaderboards
- Virtual Gold, a Starter Pack and Basic / Premium / Pro / Ultimate subscriptions (in-game benefits only)
- In-app account deletion and a clear first-launch disclaimer

Everything is simulated and played with virtual currency - no real money, no real trading. Thanks for playing!
```
**583 / 4000**

---

# LOCALE: Turkish (tr) — full diacritics

### App Name (limit 30)
```
CryptoHighway: Borsa Oyunu
```
**26 / 30** — "Oyunu" (game) makes the game framing explicit; includes "CryptoHighway".

### Subtitle (limit 30)
```
Gerçek fiyat, gerçek disiplin
```
**29 / 30** — EN karşı-konumlamanın aynası. Eski: "Sanal işlem, gerçek odak".

### Promotional Text (limit 170)
```
Canlı BTC/ETH/SOL fiyatları, %100 simülasyon işlemler. LFA odak oyununu keşfet, combo yap, lider tablosuna tırman. Yalnızca sanal para - asla gerçek para.
```
**154 / 170**

### Description (limit 4000)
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
**2834 / 4000**

### Keywords (limit 100, comma-separated, no wasted spaces)
```
kripto,bitcoin,simülasyon,sanal,odak,sabır,combo,lider tablosu,tap,idle,tycoon,btc,eth,sol,para
```
**95 / 100** — "oyun/borsa" dupe'ları silindi (başlıkta indeksli); "sabır"
farklılaşma; misleading finans terimleri yine yok.

### What's New — v1.2 (limit 4000) — AKTİF SÜRÜM (Build 80)
```
Devasa bir görsel-işitsel yenileme - oyun artık capcanlı.

- 21 özenle seçilmiş aksiyon sesi + 4 ortam atmosferi: her buton, işlem, forge ve LFA vuruşunun kendine özgü sesi var
- Item tier'ına göre yükselen kuşanma seremonileri - Paragon, Ancient ve Primal her biri daha sert vuruyor
- Oyun genelinde yeni matrix-yağmuru geçişleri ve pixel-art item ikonları
- Merchant Zone tamamen dolu: ilk günden 24 paritede canlı emirler
- Daha net abonelik planları: yan yana tier karşılaştırması ve dürüst fayda dökümü
- Daha akıcı LFA, daha hızlı ekranlar, onlarca düzeltme ve performans iyileştirmesi

Her şey simülasyondur ve sanal para ile oynanır - gerçek para yok, gerçek ticaret yok. İyi oyunlar!
```

### What's New — v1.0 (limit 4000)
```
CryptoHighway 1.0'a hoş geldin - ilk sürümümüz.

- Laser Focus Again (LFA): odak-ve-combo temelli beceri oyunu
- Canlı BTC / ETH / SOL fiyatlarıyla simüle ticaret Terminal'i
- Garantili yükseltme yolu olan Quantum Forge sistemi
- Günlük seriler, görevler, başarımlar ve küresel lider tabloları
- Sanal Gold, Başlangıç Paketi ve Basic / Premium / Pro / Ultimate abonelikleri (yalnızca oyun-içi fayda)
- Uygulama-içi hesap silme ve net bir ilk-açılış bildirimi

Her şey simülasyondur ve sanal para ile oynanır - gerçek para yok, gerçek ticaret yok. İyi oyunlar!
```
**559 / 4000**

---

## App Review Notes

> **Do NOT paste this section into App Store Connect.** App Review notes are maintained in `AppStoreSubmission/review-notes.md` (canonical). Paste that file into App Store Connect → App Review Information → Notes, and enter the demo email/password into the Sign-In Information fields on the same screen. `review-notes.md` is the single source of truth and additionally covers: the **demo account** (email + password required to sign in — without it the app is locked out and auto-rejected under Guideline 2.1), **sandbox-IAP test steps**, the **export-compliance answer** (`ITSAppUsesNonExemptEncryption = NO`), and **how to reach the LFA game, Paywall, and account-deletion surfaces**. The corrected in-app-purchase product ids are listed in the "In-App Purchases — quick reference" table below.

## In-App Purchases — quick reference

| Product id | Type | Grants |
|---|---|---|
| `com.cryptohighway.gold_tier_1` / `com.cryptohighway.gold_tier2` / `com.cryptohighway.gold_tier3` | Consumable | Virtual Gold (in-game) |
| `com.cryptohighway.pack.starter` | Non-consumable (one-time) | Virtual Starter Pack (in-game) |
| `com.cryptohighway.sub.basic` / `.premium` / `.pro` / `.ultimate` | Auto-renewable subscription | In-game Gold, equipment, items + ongoing passive bonuses |

All IAPs grant **in-game virtual benefits only** — never real money or real crypto.
