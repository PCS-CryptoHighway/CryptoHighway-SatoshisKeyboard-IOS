# CryptoHighway — App Store Listing Metadata

App: **CryptoHighway** — a crypto-trading-THEMED iOS **game** (Live Data · Virtual $ — live market data, virtual currency only).
Bundle id: `com.pcs.cryptohighway`
Developer: **PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ** — Istanbul, Turkiye
Age rating: **17+** (virtual-money trading / gambling-like theme)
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
> Compliance note: every field below frames the app as a **game** played on **live market data** with **virtual in-game currency** (Live Data · Virtual $). Nothing implies real money, real crypto, real-stakes gambling, deposits/withdrawals, cash-out, or financial returns. Live BTC/ETH/SOL ticker prices (via public market data) appear only as live context for in-game play with virtual money. A mandatory first-launch disclaimer (EN + TR) must be accepted before playing — copy is grounded in `DisclaimerViewModel.swift`.

---

## URLs & Categories (shared, all locales)

| Field | Value |
|---|---|
| **Support URL** | https://cryptohighway.app |
| **Marketing URL** | https://cryptohighway.app |
| **Privacy Policy URL** | https://api.cryptohighway.app/privacy |
| **Terms of Use (EULA) URL** | https://api.cryptohighway.app/terms |
| **Primary Category** | **Games → Strategy** |
| **Secondary Category** | **Education** |

**Category rationale (DERSLER KARAR 70, 2026-10-08):** 2.0 ships under one true genre — **Games → Strategy** (single subgenre; the Simulation subgenre is dropped) — with **Education** as secondary (Train lessons). Name, subtitle and keywords follow MAGAZA-2.0 K-m, EN = TR. Written to ASC together with the 2.0 version record (Reader); until then the live 1.3 page differs and `asc-metadata-drift` reports it. (Avoid Finance — it is not a finance app and that category would misrepresent it and risk rejection.)

---

# LOCALE: English (en-US) — PRIMARY

### App Name (limit 30)
```
CryptoHighway
```
**13 / 30** — KARAR 70 + MAGAZA-2.0 K-m (plan §0.3); EN = TR. Eski (1.3): "CryptoHighway: Trade Sim Game".

### Subtitle (limit 30)
```
Satoshi's Keyboard
```
**18 / 30** — KARAR 70 + K-m (plan §0.3); EN = TR. Eski (1.3): "Real prices. Real discipline.".

1.3 notu — Aşama-5 karşı-konumlama (skill koşusu, 2026-08-09): 16 rakibin
hepsi zahmetsizlik satarken tek farklı ses; "Sim Game" çerçevesi başlıkta
korunur, fark alt başlıkta yaşar. Eski: "Virtual trades, real focus" (savunmacı).

### Promotional Text (limit 170)
```
Live BTC/ETH/SOL prices, trades with virtual money. Master the LFA focus game, build combos, climb the leaderboard. Live Data · Virtual Money · Real Discipline.
```
**160 / 170**

### Description (limit 4000)
```
Live Data · Virtual Money · Real Discipline.
Live BTC/ETH/SOL charts, every trade with virtual money.
The heart is LFA, a focus-and-patience skill game. Virtual $ is never sold — earned in play. First 10,000 founders: 3,000 Gold + gear. It is going to hurt more.

CryptoHighway is a crypto-trading-THEMED arcade GAME - not a real exchange, and not real money. Every trade and every coin you "own" is played with in-game virtual currency on live market data. Live BTC, ETH and SOL prices (via public market data) flow through the app in real time; the money is virtual: no real trades, no deposits, no withdrawals, no cash-out.

THE HEART: LASER FOCUS AGAIN (LFA)
At its core, CryptoHighway is a focus-and-patience skill game. Drop into the LFA loop, build precise combos, chase the Omegatsu reward windows, and earn virtual $ - the in-game reward currency that is never sold — earned in play. It is a game about attention, timing and discipline, wrapped in a neon crypto-trading world.

LIVE DATA · VIRTUAL $
Open the Terminal and open long/short positions with virtual money on real ticker symbols with live, real-time prices. The mechanics mirror a real exchange, so the decision-making and skills you practice are genuine - but the money is always virtual.

QUANTUM REFORGE
Upgrade and fuse your gear in the Quantum Reforge. Every attempt shows its exact success probability up front, and a full-resource commit gives a guaranteed 100% upgrade - there is always a fair, non-random path forward.

PROGRESS & COMPETE
- Daily streaks: keep your focus chain alive
- Daily challenges and achievements to unlock
- Global leaderboards for LFA, streaks and in-game market performance
- Collect and equip virtual items with passive effects

VIRTUAL CURRENCY & PURCHASES
- Virtual $: earned only by playing - never for sale
- Gold: a virtual currency you can earn in-game or buy, used in the Quantum Reforge
- Optional in-app purchases include consumable virtual Gold, a one-time Starter Pack, and Basic / Premium / Pro / Ultimate subscriptions that grant in-game Gold, equipment, and items plus ongoing passive in-game bonuses
- Every purchase grants in-game virtual benefits ONLY - never real money, real crypto, or anything redeemable for cash

Subscriptions auto-renew at the price and period shown in the App Store unless cancelled at least 24 hours before the current period ends. Manage or cancel anytime in Settings > Apple ID > Subscriptions.

IMPORTANT
This app is for entertainment and focus-training only. It is NOT a real exchange and offers NO financial advice, investment recommendations, or guarantees of real-world performance. All currencies and items are virtual, have no real-world value, and cannot be transferred out of the app. You will review and accept a clear disclaimer before you play.

Price data via public market data feeds (e.g. Binance). Crypto names and prices are shown only as live context for in-game play with virtual money.

Privacy Policy: https://api.cryptohighway.app/privacy
Terms of Use: https://api.cryptohighway.app/terms
Age rating: 17+
```
**3076 / 4000**

### Keywords (limit 100, comma-separated, no wasted spaces)
```
crypto,bitcoin,btc,eth,sol,jup,trading game,virtual money,live prices,leaderboard,strategy,focus
```
**96 / 100 bayt** — KARAR 70 + K-m (MAGAZA-2.0 §14.4). 1.3 notu: "trade sim"+"game" başlıkta zaten indeksli (dupe silindi);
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
CryptoHighway
```
**13 / 30** — KARAR 70 + K-m (plan §0.3); EN = TR. Eski (1.3): "CryptoHighway: Borsa Oyunu".

### Subtitle (limit 30)
```
Satoshi's Keyboard
```
**18 / 30** — KARAR 70 + K-m; EN = TR. Eski (1.3): "Gerçek fiyat, gerçek disiplin". 1.3 notu: EN karşı-konumlamanın aynası. Eski: "Sanal işlem, gerçek odak".

### Promotional Text (limit 170)
```
Canlı BTC/ETH/SOL fiyatları, sanal parayla işlemler. LFA odak oyununu keşfet, kombo yap, lider tablosuna tırman. Canlı Veri · Sanal Para · Gerçek Disiplin.
```
**155 / 170**

### Description (limit 4000)
```
Canlı Veri · Sanal Para · Gerçek Disiplin.
Canlı BTC/ETH/SOL grafikleri, her işlem sanal parayla.
Kalbi LFA: odak ve sabır isteyen bir beceri oyunu. Sanal $ asla satılmaz, yalnız kazanılır. İlk 10.000 kurucuya: 3.000 Gold + teçhizat. Daha çok acıyacak.

CryptoHighway, kripto ticaret TEMALI bir arcade OYUNDUR - gerçek bir borsa değildir ve gerçek para içermez. Her işlem ve "sahip olduğun" her coin, canlı piyasa verisi üzerinde oyun içi sanal parayla oynanır. Canlı BTC, ETH ve SOL fiyatları (kamuya açık piyasa verisiyle) uygulamada gerçek zamanlı akar; para sanaldır: gerçek işlem yok, para yatırma yok, para çekme yok, nakite çevirme yok.

KALBİ: LASER FOCUS AGAIN (LFA)
Özünde CryptoHighway, odak ve sabır isteyen bir beceri oyunudur. LFA döngüsüne dal, hassas kombolar kur, Omegatsu ödül pencerelerini kovala ve sanal $ kazan - yalnızca oynayarak kazanabileceğin oyun içi ödül para birimi (asla satın alınmaz, asla satılmaz). Bu; dikkat, zamanlama ve disiplin üzerine kurulu, neon bir kripto ticaret dünyasına sarılmış bir oyundur.

CANLI VERİ · SANAL $
Terminal'i aç ve gerçek sembol fiyatlarıyla, canlı ve gerçek zamanlı olarak sanal parayla long/short pozisyonlar aç. Mekanikler gerçek bir borsanınkilerle aynı çalışır; yani geliştirdiğin karar verme ve beceriler otantiktir - ama para her zaman sanaldır.

QUANTUM REFORGE
Teçhizatını Quantum Reforge'da yükselt ve birleştir. Her deneme, kesin başarı olasılığını önceden gösterir; tam kaynak yatırımı ise garantili %100 yükseltme verir - her zaman adil, rastlantısal olmayan bir yol vardır.

İLERLE & YARIŞ
- Günlük seriler: odak zincirini canlı tut
- Açılacak günlük görevler ve başarımlar
- LFA, seri ve oyun içi piyasa performansı için küresel lider tabloları
- Pasif etkili sanal eşyalar topla ve kuşan

SANAL PARA & SATIN ALMALAR
- Sanal $: yalnızca oynayarak kazanılır - asla satılmaz
- Gold: oyun içinde kazanabileceğin veya satın alabileceğin, Quantum Reforge'da kullanılan sanal para
- İsteğe bağlı uygulama içi satın almalar: tüketilebilir sanal Gold, tek seferlik Başlangıç Paketi ve oyun içi Gold, teçhizat, eşya ve sürekli pasif oyun içi bonuslar sağlayan Basic / Premium / Pro / Ultimate abonelikleri
- Her satın alma YALNIZCA oyun içi sanal fayda sağlar - asla gerçek para, gerçek kripto veya nakite çevrilebilir bir şey değildir

Abonelikler, mevcut dönem bitmeden en az 24 saat önce iptal edilmezse App Store'da gösterilen fiyat ve dönemde otomatik yenilenir. Ayarlar > Apple Kimliği > Abonelikler'den istediğin zaman yönet veya iptal et.

ÖNEMLİ
Bu uygulama yalnızca eğlence ve odak-antrenman amaçlıdır. Gerçek bir borsa DEĞİLDİR; hiçbir finansal tavsiye, yatırım önerisi veya gerçek dünya performans garantisi sunmaz. Tüm para birimleri ve eşyalar sanaldır, gerçek dünya değeri yoktur ve uygulama dışına aktarılamaz. Oynamadan önce net bir bildirimi inceleyip kabul edeceksin.

Fiyat verisi kamuya açık piyasa veri akışlarıyla sağlanır (ör. Binance). Kripto isimleri ve fiyatları yalnızca sanal parayla oynanan oyun için canlı bağlam olarak gösterilir.

Gizlilik Politikası: https://api.cryptohighway.app/privacy
Kullanım Koşulları: https://api.cryptohighway.app/terms
Yaş sınırı: 17+
```
**3163 / 4000**

### Keywords (limit 100, comma-separated, no wasted spaces)
```
kripto,bitcoin,btc,eth,sol,jup,borsa oyunu,sanal para,canlı fiyat,odak,lider tablosu,strateji
```
**94 / 100 bayt (93 karakter)** — KARAR 70 + K-m (MAGAZA-2.0 §14.5). 1.3 notu: "oyun/borsa" dupe'ları silindi (başlıkta indeksli); "sabır"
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
