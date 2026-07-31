# TME STREAK ENTEGRASYON TASARIMI

_Baş mimar-hakem sentezi · 3 lens → 1 uygulanabilir tasarım · Doktrin belgesi (`/Users/ustareader/Documents/CryptoHighwayIOS/Doctrine/TRUE_MIND_EDUCATION.md`) tamamen okundu; aşağıdaki her kod iddiası Read/grep ile doğrulandı._

---

## 1. Özet

**Kurucu teşhis (üç lensin de vardığı, kodla doğrulanan gerçek):** bugün "streak" iki farklı şeyi anlatıyor ve doktrinin ölçmek istediği şeyi hiçbiri ölçmüyor.

- `UserMissionProgress.currentStreak` **uygulamayı açmakla** artıyor — `src/core/middlewares/auth.ts:86` → `ensureDailyStreak` → `recordActivity(userId,'EXECUTE',0)` (doğrulandı: `mission.progress.service.ts:93-140`, `:294-312`). Doktrin §10b'ye göre bu bir yalandır ("bu evrende sadece hareket yalan söylemez").
- Aynı alan LFA'nın **donuk** ekonomisini besliyor (`computeStreakOmegatsuMultiplier = max(1,streak)`, `streak × 1000` P1X, `computeLevel`). **Dolayısıyla dokunulamaz.**

**Karar: sayısala dokunma, anlamı ayır.**

| | Ad | Ne söyler | Kod |
|---|---|---|---|
| Mevcut | **PRESENCE** | "Geldin." | `currentStreak` — **tek satır kod değişmez**, yalnız kopya düzeltilir |
| Yeni | **TRUE MIND** (THE PLAN) | "Yaptın." | `TmeState` / `TmeDay` — yeni, server-authoritative |

**Zincir birebir kurulur** (§11): `günlük görev (MOVEMENT) → streak (CHAIN) → momentum (streakDays) → hız (CREST) → zihinsel seviye (MIND SCORE) → rozet ve lig (SEAL + MIND LEAGUE)`.

**Hakem kararlarının özeti (çakışma çözümleri):**

| Konu | Kabul | Ret gerekçesi |
|---|---|---|
| Rep birimi | **Lens 2** — yalnız zincir-tamamlayan aksiyon; `LFA_DROP` (ödül) ve `REFORGE_TRIAL_USE` (pozisyon AÇMA) rep değildir | Lens 1 açmayı sayıyordu; §2 "açıp **kapatmak**" diyor |
| +1 merdiveni | **Lens 2** — `sessionTarget` tavanı **9**, sonra +1 hacme değil **CREST**'e uygulanır (§3 "dokuza böl → tek seferde topla") | Lens 1'in tavansız +1'i gün 30'da 60 rep/gün → hem imkânsız hem karanlık desen. **RED** |
| Duruş mücadelesi | **Lens 2 mekaniği + Lens 3 guardrail'i** — mevcut zaman damgalarından türetilen açık-maruziyet birleşimi; likidasyon aralığı VOID | Lens 1'in 112,5 dk'lık "9 kez HOW'a dokun" ekranı = ödüllendirilmiş boşta bekleme + pil + review riski. **RED** (Lens 3 de reddetti) |
| Uyku sinyali | **Lens 3** — mekanize EDİLMEZ; yalnız alıntı + sabit karşı-satır | Lens 1'in `sleepMarks` (8 saat sessizlik = işaret) uyumayı cezalandırır. Gerçek zarar + review riski. **RED** |
| Lig adları | **Lens 2** (9 kademe, `IDENTITY_SETS` çakışması denetlenmiş) | Lens 1'in **THE SLEEPLESS** lig adı uykusuzluğu rütbeleştirir. **RED** |
| Lig düşüşü | **Lens 2 + Lens 3** — günde en fazla 1 kademe, her zaman önceden görünen tam sayı + FORECAST LINE | Lens 1'in yumuşatmasız anlık düşüşü sürpriz kayıp = karanlık desen |
| PULSE | **Lens 2** — **yeni key YOK** | Plan bir yükümlülük, claim edilecek şey değil; PulseLedger'ın kendi kuralı (satış/claim ayrımı) korunur |
| Leaderboard | **Lens 2** — mevcut `title=streak` stub'ı doldurulur | Lens 3'ün `title=mind` yeniden adlandırması iOS `LBModule` değişikliği ister; bedava kazanç kaybolur |
| Borç ödemesi | Üçü de aynı: **yalnız hareket, asla para** | — |
| Para ödülü | Üçü de aynı: **v1'de TME hiçbir Gold/P1X/HXP/item vermez** | Bu aynı zamanda en güçlü Apple savunmasıdır: borç satın alınamaz çünkü sistemde satın alınacak hiçbir şey yoktur |

**Kanonik isim (glossary):** görünen ad **TRUE MIND**; backend modül/route `tme`; iOS tip öneki `TrueMind`. Tek isim, tek yer.

---

## 2. TME STREAK tanımı

### 2.1 MOVEMENT — birim (§2: "zinciri tamamlayan aksiyon")

`tickTme(userId, metric, now)` — `tickQuest`'in kardeşi: `void`, fire-and-forget, hata yutulur, oyun yoluna sıfır etki.

| Metric | Çağrı yeri (doğrulandı) | MOVEMENT? |
|---|---|---|
| `OMEGATSU_COMPLETE` | `src/features/lfa/lfa.socket.ts:203` | ✅ |
| `TRADE_COMPLETE` | `src/features/marketplace/deployment/market.deployment.service.ts:321` | ✅ Terminal al-sat |
| `POSITION_CLOSE` | `src/features/leverage/activeMission/activeMission.service.ts:281` (`closeActiveMission`, `closeReason !== LIQUIDATION`) ve `:532` (`processBulkClose`) | ✅ §2 "açıp kapatmak" |
| `FIGHTARENA_BOUT` | `src/features/fightarena/fightarena.service.ts:415` | ✅ |
| `LFA_DROP` | `lfa.socket.ts:205` | ❌ ödül, hareket değil (çift sayım) |
| `REFORGE_TRIAL_USE` | `leverage/deployment.service.ts:261`, `workers/deployment.worker.ts:274` | ❌ pozisyon **açma**, zincir tamamlanmadı |

**Likidasyon rep vermez.** Zincir oyuncunun kararıyla kapanmadı. (Dürüstlük: likidasyon zaten kendi acısını `PnLCelebrationOverlay` üzerinden veriyor.)

### 2.2 PLAN — DIVISION fazı (§3)

```
sessionsToday = (UTC gün == Cuma) ? 3 : 2          // "cuma 3×"
sessionTarget = TmeState.sessionTarget             // 1'den başlar, TAVAN 9
planTarget    = sessionsToday × sessionTarget
```

Seanslar **saat penceresi değil bloktur**: ilk `sessionTarget` hareket = Seans 1, sonraki = Seans 2. (Saat çapası UTC-only global oyuncuda yalan olurdu; §3'ün yapısı korunur, saat iddiası yapılmaz.)

`sessionTarget` **yalnız plan tamamlanan günde +1** alır ve **asla azalmaz** (§3 "hiçbir gün geri adım atmamak").

### 2.3 GATHERING fazı — +1'in doktrini sulandırmadan sonsuzlaşması

Gün 9'da `sessionTarget = 9` → plan **18** (Cuma 27) ve **orada sabitlenir**. Sonrası doktrinin kendi geçişidir (§3: "dokuza böl → aralarda iyileşmeyi öğren → **tek seferde topla**"; §2: "güç, tek seferde yapılabilendir"):

> **FAZ I — DIVISION (gün 1-9):** +1 **hacme** uygulanır.
> **FAZ II — GATHERING (gün 10+):** +1 artık **CREST**'e uygulanır — tek oturuşta yapılan hareket rekoru.

Zorluk sonsuz büyür, **günlük yükümlülük sonlu kalır**. Sonsuz tırmanan zorunluluk (klasik karanlık desen) mimari olarak imkânsızdır. Günlük tavan: **18 rep (Cuma 27)** — ilan edilmiş, sabit.

### 2.4 CREST — hız (§2 tek-sefer + §7 iyileşme hızı)

```
gap ≤ 750 sn (12,5 dk = doktrinin seans süresi)  → oturuş sürüyor
gap > 750 sn                                     → oturuş bitti, yenisi 1'den
crestDay      = o günün en büyük kesintisiz oturuşu
crestRun      = mevcut zincir içindeki en büyüğü   (zincir kırılınca 0)
crestLifetime = tüm zamanlar, ASLA düşmez          → Chronicle / DeedsMonument
```

Tek yeni alan yeter: `TmeDay.lastMovementAt`. Aralar ölçüldüğü için "9'a böl → tek seferde topla" ilerleyişi **ölçülebilir** olur.

### 2.5 EXTRA (Kural 3 — memnuniyet)

```
extras = max(0, movements − planTarget)
```
Ekstra **verilendir, borçlanılan değil**: asla borç üretmez, asla zorunlu değildir, planı büyütmez (v1). Yüzeyde `FREELY GIVEN · 3`. `extraTarget` +1 merdiveni v2.

### 2.6 Gün kapanışı — üç sonuç, dördüncüsü yok

| Durum | streakDays | sessionTarget | crestRun | debt | willDays |
|---|---|---|---|---|---|
| **PLAN MET** (`movements ≥ planTarget`) | +1 | +1 (≤9) | korunur/yükselir | overflow ile ödenir | +1 |
| **STOOD** (`standSeconds ≥ 6750`) | **+1** | değişmez | korunur | `+= planTarget − movements` | +1 |
| **BROKEN** | **= 1** (taban) | değişmez | **0** | `+= planTarget − movements` | değişmez |

İkinci satır §5b'nin birebir muhasebesidir: *"112,5 dakika olursa sayılır"* ama *"momentum ancak görev tamamlanırsa korunur"* → streak yaşar, rekor ilerlemez, borç yine yazılır. **Vazgeçme satırı yoktur.**

### 2.7 MIND SCORE — zihinsel seviye

```
positive    = min(streakDays,365) × 8          // momentum
            + crestRun × 40                    // HIZ — momentumdan ağır basar (§11)
            + min(9, floor(standLifetime/6750)) × 20   // duruş, tavan 180
debtPenalty = min(debt × 6, floor(positive / 2))       // her zaman acıtır, asla yok etmez
mindScore   = max(1, positive − debtPenalty)
```

`× 40` kasıtlıdır: §11 zinciri "momentumları **hızlarını**, hızları zihinsel seviyelerini rozetleyecek" der — hız üstte durur.
`debtPenalty` tavanı kasıtlıdır: borç asla skoru sinyalsiz bırakmaz (aksi hâlde ağır borçlu oyuncu için sistem ölü ekrana döner ve geri dönüş görünmez olur). Ceza **her zaman tam sayıyla gösterilir**: `DEBT −312`.

Örnek eğri: gün 9/crest 6 → 312 · gün 30/crest 12 → 720 · gün 100/crest 18/stand 4 → 1600 · gün 365/crest 27/stand 9 → 4180.

---

## 3. Lig yapısı — MIND LEAGUE

Dokuz kademe, §3'ün sayısı. Ad çakışması denetlendi: `leaderboard.service.ts:28` `IDENTITY_SETS` **UNBROKEN** kullanıyor → lig 5 `THE UNYIELDING`.

| # | Lig | mindScore | Doktrin çapası |
|---|---|---|---|
| 1 | **THE WANTING** | 1–49 | §10b taban 1, "o skor istemekten geliyor" |
| 2 | **THE MOVING** | 50–149 | §10b "şüphesizliği doğuran şey hareket etmektir" |
| 3 | **THE STANDING** | 150–349 | §5b duruş mücadelesi |
| 4 | **THE TRACKING** | 350–699 | Kural 1 "track the pain" |
| 5 | **THE UNYIELDING** | 700–1199 | Kural 2 vazgeçmemek |
| 6 | **THE GATHERING** | 1200–1999 | §3 "tek seferde topla" |
| 7 | **THE RELENTLESS** | 2000–3499 | §8 "durdurulamaz, zapt edilemez" |
| 8 | **THE ILLUMINATOR** | 3500–5999 | nirvana mührü |
| 9 | **ETERNITY WITNESS** | 6000+ | nirvana mührünün varışı |

**Tepe lig "THE READER" DEĞİLDİR** — "beni sıradanlaştırma" uyarısı gereği. The Reader bir rütbe değil, oyunun yazarıdır.

### Yükseliş — anında
`tickTme` içinde, hareketin olduğu saniyede. Kural 1: *"why wait, just attack."* Terfi hiçbir şey beklemez, claim gerektirmez.

### Düşüş — gerçek, ama asla sürpriz değil

Üç kilitli kural:

1. `mindScore` lig tabanının altına düştüğünde lig **O GÜN DÜŞMEZ**. `leagueSlipping = true` olur ve yüzeyde **tam sayı** görünür:
   `SLIPPING · HOLD: 3 MOVEMENTS`
2. Ertesi gün rollover'da hâlâ altındaysa **tam bir kademe** iner (`league = max(1, league − 1)`). **Günde en fazla 1.**
3. **Lig 1 tabandır**, altı yoktur. "Unranked" / "—" / 0 hiçbir yerde görünmez.

**FORECAST LINE (Lens 3, kabul):** her TME yüzeyinde daimî, hesaplanmış:
`IF NOTHING MOVES: 7 DAYS → 612 · THE TRACKING (−1 RANK)`
Hiçbir düşüş sürpriz değildir; oyuncu bugünden görür.

**`peakLeague` asla düşmez** (VIP `lifetimePoints` deseninin birebir aynası): olan düşer, **yapılan kazınır**. DeedsMonument'a yazılır.

Düşüş bildirimi: `.achievementUnlocked`, `isMilestone: false`, `headerLabel: "◇  THE FALL  ◇"`, kategori rengi **muted** (kırmızı değil). Utandırma yok, tespit var. Yanıp sönme yok.

### Lig tablosu — mevcut boş stub'ın doldurulması

`leaderboard.service.ts:81-86` bugün `title=streak` için `getEmptyLeaderboard(req)` (satır 553) dönüyor; iOS `LBModule.streak` picker'ı **zaten var**. Bu case `TmeState.mindScore desc, updatedAt asc` ile doldurulur → **yeni endpoint, yeni UI, yeni satır render'ı YOK.** `identityBadges / identityTitle / vipTier / orderCrests` kozmetikleri bedava biner (`LeaderboardListView`, doğrulandı). Salt-okunur, polled, ödülsüz, callout/chat yok (ban-proof).

---

## 4. Rozetler — SEALS

**Yeni rozet sistemi kurulmaz.** Mühürler mevcut `Achievement` katmanına `AchievementCategory.streak` (renk `F97316`, `flame.fill`) olarak girer → `AchievementsViewModel.recompute` + `AchievementCelebrationOverlay` + `worn.sting` yolu aynen kullanılır. Sunucu kanıtı, istemci yalnız sunar.

| Seal | Kanıt (sunucu alanı) | Doktrin | Milestone |
|---|---|---|---|
| `tme.want` | `willDays >= 1` | §10b taban 1 | – |
| `tme.first_plan` | ilk `planMet` günü | §11 günlük görev | – |
| `tme.twice` | bir günde 2 seans dolu | §3 günde 2× | – |
| `tme.friday` | Cuma 3-seans planı tamam | §3 cuma 3× | – |
| `tme.extra_seven` | 7 farklı günde `extras ≥ 1` | Kural 3 memnuniyet | – |
| `tme.twentyone` | 7 ardışık gün: plan + ekstra | §3 haftalık 21 | ✔ |
| `tme.stand` | bir günde `standSeconds ≥ 6750` | §5b duruş | – |
| `tme.unmoved` | 9 ömürlük tam duruş | §5b | ✔ |
| `tme.nine` | `sessionTarget == 9` (bölme tamam) | §3 dokuza böl | ✔ |
| `tme.gathering` | `crestDay ≥ planTarget` (günün tamamı tek oturuşta) | §3/§2 tek seferde topla | ✔ |
| `tme.debt_cleared` | `debt`, ≥1 tam plan iken 0'a döndü | §5 borç borçtur | ✔ |
| `tme.hundred` | `crestLifetime >= 100` | §2 tek-sefer ölçüsü | ✔ |
| `tme.return` | kırılmadan sonra 7 ardışık `planMet` | §10 laser focus AGAIN | ✔ |
| `tme.eternity` | Lig 9 | nirvana | ✔ |

**Mühür ≠ para.** Otomatik basılır, **claim yoktur**, Gold/P1X/HXP/item vermez. Ödül = zihinsel seviyenin kendisi. Bu bilinçli bir uyum kararıdır: TME hiçbir para akışına bağlanmadığı için borç/lig hiçbir satın alma yüzeyine dokunamaz.

**İki rozet dili net ayrılır:**
- `StreakBadgeT1…T7` (`StreakBadge.swift`) = **PRESENCE SEAL** — yalnız `StreakHubView`/Presence bağlamında. **Dokunulmaz.**
- **MIND LEAGUE CREST** = 9 varyant, `Shape` ile **çizilir** (`ThronePlinth: Shape` emsali, `VIPStatusView.swift:518`). Raster asset üretilmez (Claude raster üretemez — memory kaydı).

**İlk açılışta mühür spam'i yok:** ilk `getTmeHome` mühürleri **sessiz seed** eder (`HighwayPassViewModel.checkTierUp` deseni), kutlama yalnız o andan sonrakiler için.

---

## 5. Borç sistemi

### Yazılma — gizli değil, önceden ilan edilmiş
Günün planı **00:00 UTC'de tam sayıyla görünür**. Gün kapanışında (`rollTmeDays`) eksik kalan her hareket 1 borç. `TmeDay.debtWritten` kalıcı iz.

Doktrin §10b der ki *"borç yazmak da bir harekettir"* — bu, ledger'ın **dilinde** onurlandırılır, kilit olarak değil:
> `DEBT WRITTEN · 6` — `"This is movement. It is not quitting."`

Borç yazılan gün hücresi ledger'da **1** (muted) gösterir, asla 0.

### Ödeme — yalnız hareket
Fazlalık asla boşa gitmez, sıra sabit (§5 "borcu günlere bölersin, üstüne yaparsın"):
```
gelen MOVEMENT →  1) bugünün PLAN'ı  →  2) DEBT  →  3) EXTRA
```
Overflow `tickTme` içinde **aynı transaction'da** borcu yakar.

**Kalıcı, ekranda yazılı yasa** (aynı zamanda reviewer'a verilecek cevap):
> **`DEBT IS PAID IN MOVEMENT ONLY. IT CANNOT BE BOUGHT.`**

Gold, P1X, item, reklam, VIP, Highway Pass premium, IAP — **hiçbiri borca dokunmaz**. Streak freeze / repair / revive **yoktur** (kalıcı yasak, v1 ertelemesi değil). **FAİZ YOK, bileşik ceza yok, artan çarpan yok.** Borç hiçbir ekranı, ödülü, drop'u, satın almayı **kilitlemez** — yalnız `mindScore`'u düşürür.

### İmkânsızlık eşiğinin önceden hissettirilmesi (§5, §10c)

Doktrin: *"borç birikirse imkânsız hâle geleceği yer olacak — ona göre dopamin ve uyarılar olmalı"* ve *"eşiğin işareti bir sayı değil: uyuyabiliyor olmak."*

**Uyku MEKANİZE EDİLMEZ.** (Lens 1'in `sleepMarks`'ı reddedildi: 8 saatlik sessizliği cezalandırmak fiilen uyumayı cezalandırmaktır — gerçek zarar + doğrudan review riski.) Doktrinin önsezi talebi **hesaplanabilir gelecek** ile karşılanır:

| Kademe | Koşul | Yüzey |
|---|---|---|
| `CLEAR` | `debt == 0` | borç paneli hiç render olmaz |
| `PRESSED` | `debt ≥ 3 × planTarget` | borç çipi + `askLine` borca döner |
| `THRESHOLD` | `debt ≥ 9 × planTarget` | `THE THRESHOLD IS REAL` + tam aritmetik: `AT YOUR PACE (7d): 47 DAYS TO CLEAR` |

- Borca **tavan konmaz** (doktrin: borç affedilmez, eşik gerçektir) — ama borç **hiçbir şeyi elinden almaz**, yalnız sayı büyür ve dürüstçe gösterilir.
- `m > 140` olduğunda etiket doktrinin kendi sayısına döner: `140 DAYS WAS HIS NUMBER. YOURS IS <m>.`
- **İkinci borcu yazmadan ÖNCE uyarı** (§5 "ona göre uyarılar olmalı"): borç taşırken plan hâlâ açıkken şerit `WRITING A SECOND DEBT` gösterir — tam sayıyla, kapatılabilir, oyunu bloklamaz.
- Uyku pasajı yalnız **TEACHING PANEL'de, tırnaklı ve atıflı alıntı** olarak görünür, hiçbir mekaniğe bağlı değildir, ve yanında sabit karşı-satır durur:
  > `The ledger waits. It never asks for your sleep.`
- Oyun hiçbir yerde belirli bir saatte oynamayı gerektirmez; gece penceresinde bildirim planlanmaz.

---

## 6. Duruş mücadelesinin oyundaki karşılığı — THE STAND

§5b'nin oyundaki tam karşılığı **açık pozisyon taşımaktır**; doktrin zaten "pozisyonda bekleme" diyor. Yeni ekran yok, yeni gesture yok, yeni sensör yok.

```
STAND = o UTC günde EN AZ BİR açık maruziyetin bulunduğu saniyeler
        (aralıkların BİRLEŞİMİ — 5 pozisyon 5× saymaz)
```

İki kaynak, ikisi de sunucuda **hâlihazırda zaman damgalı**:

1. `ActiveMission.openedAt / closedAt` (`OPEN` → `[openedAt, now]`) — CryptoMarket pozisyonu
2. `ExchangeOrder.listedAt / soldAt` (`LISTED` → `[listedAt, now]`; `SOLD` → `[listedAt, soldAt]`) — Terminal'de satışta duran ilan. §10b: *"kendini akıntının ortasına koymak."*

**İki kaynak olması zorunludur:** tek kaynak olsaydı "streak için kaldıraçlı pozisyon tut" baskısı doğardı. Terminal ilanı **risksiz alternatiftir** ve kopya bunu açıkça söyler.

**Guardrail (Lens 3, kabul):** o gün `LIQUIDATION` ile kapanan pozisyonun aralığı **VOID** edilir. Öğreti "zararı asla kesme" değil, **"planında dur"**dur (§8: *"zaten plana göre hareket ettiğim için acı da plana göre beliriyor"*). Batmaya mahkûm pozisyonu 112 dakika tutmak ödüllendirilmez.
`CANCELLED` ilanlar sayılmaz — `ExchangeOrder`'da `cancelledAt` yok; doğru zaman damgası olmadan sayılmaz (v2 migration).

**Muhasebe birebir doktrinden:**
- `standSeconds ≥ 750` (12,5 dk) → **günü tamamlamaz**, ama kanıttır (`willDays`, `tme.stand` yolu ilerler).
- `standSeconds ≥ 6750` (112,5 dk) → **`stoodDay = true`, gün SAYILIR** → streak yaşar, `sessionTarget` ilerlemez, borç yine yazılır.

Yüzey satırı: `STANDING · 71:20 / 112:30`, sorusu `HOW DO YOU KEEP STANDING?`, ve dürüstlük satırı:
> `12.5 minutes does not complete the day. 112.5 does.`
> `YOU CANNOT MOVE. YOU DO NOT LEAVE. THIS COUNTS.`

Merhamet valfi olarak değil, **ayrı bir antrenman** olarak sunulur.

---

## 7. Taban 1'in görünür hâli

Kesin ayrım (Kural 2 + §10b): **duruş sayıları 1'de tabanlanır; bugünün ham sayımı gerçeği söyler.**

| Nicelik | 0 gösterilir mi | Neden |
|---|---|---|
| `mindScore`, `streakDays`, `league` | **HAYIR — taban 1** | Momentum sıfırlanır ama skor 1'dir; 0 vazgeçmektir |
| `willDays` | **monoton, ASLA azalmaz** | "istemek sıfırlanamaz" |
| `movements`, `crest`, `standSeconds`, `debt`, `extras` | **EVET, gerçek değer** | Hareket sayıcısıdır; yalan söyleyemez |

**Tek geçit:** `TrueMind.floor1(_:)` — TRUE MIND yüzeylerinde basılan her *duruş* sayısı bu formatterden geçer; ham yazım yasak (tek lint edilebilir nokta).

Dürüstlük dili: günün *işi* gerçeği söyler ama yanındaki cümle **durumu** söyler:
```
0 OF 8   ·   THE DAY IS OPEN
```
Düşüşten sonra 1'in ilk göründüğü an, bir kereye mahsus:
```
1
THIS IS NOT NOTHING.
It is what wanting is worth. Move, and it grows.
```
Her TME kartının en altında sabit, hiç kaybolmayan satır:
> `WILL · 214` — `"The base is 1. It comes from wanting."`

`willDays` yalnız kanıt üretilen günlerde artar (`movements ≥ 1 || standSeconds ≥ 750`), **asla azalmaz**. Boş durum yoktur: yeni oyuncu ilk saniyede `WANTING · 1`'dir; "başlamadın" dili, boş-ekran illüstrasyonu, `—` glifi yasaktır.

---

## 8. Dil ve kopya

### `askLine` — tek soru satırı, sunucu üretir
Kopya sunucudan gelir ki durumla asla ayrışmasın (`AchievementUnlockPayload`'ın `ctaRoute/ctaLabel` deseni zaten var). Her TME yüzeyinde **tam bir tane**, hep `HOW` ile başlar:

| Durum | askLine |
|---|---|
| slipping | `HOW DO YOU HOLD THE LINE?` |
| debt | `HOW DO YOU PAY 12?` |
| plan açık | `HOW DO YOU FINISH 4 MORE?` |
| stand aktif | `HOW DO YOU KEEP STANDING?` |
| plan tamam, ekstra açık | `HOW DO YOU GIVE ONE MORE?` |
| hepsi tamam | `HOW DO YOU BEAT TODAY TOMORROW?` |

**Öncelik ACIYA göredir, kolaylığa göre değil** (Kural 1 "track the pain"): `slipping > debt > plan > stand > extra > tomorrow`.

### `AGAIN` = tekrar sor
`AGAIN` kelimesi **Refresh / Retry / Try again**'in yerini alır: TRUE MIND yüzeylerinde pull-to-refresh başlığı ve her hata/boş durum butonu `AGAIN`'dir. Düşüş ekranının başlığı ürünün adıdır — slogan olarak değil, **yöntem** olarak:
```
LASER FOCUS. AGAIN.
You asked once. Ask again.
```

### `ATTACK` = tek birincil CTA
Hub'ın birincil butonu her zaman `ATTACK`; rotasını sunucu verir (`ctaRoute`/`ctaLabel`). askLine LFA'ya işaret ediyorsa LFA'ya, borç Terminal'de daha hızlı ödeniyorsa Terminal'e.

### `namingLine` — deneyimden SONRA isimlendirir
Pedagoji maddesi birebir: *"metin öğretmez, yaşananı tanımlar."* Sunucu o günün olaylarından seçer, **günde en fazla 1**, asla önceden gösterilmez:
- ilk borç sonrası → `"A debt is a debt."`
- ilk `stoodDay` sonrası → `"Standing is not quitting."`
- ilk kırılma sonrası → `"Momentum resets. Wanting does not."`
- ilk `tme.gathering` sonrası → `"You divided it into nine. Now you gather it in one."`

### Motivasyon dili YASAK
"You can do it", "Great job", ünlem işareti yok. Yalnız **soru, sayı ve gerçek**.

### Nirvana mührü — nereye kazınır
Birebir metin, tek karakteri değişmez:
> `Infinite Time balanced with intentional momentum makes The Mind a devised illuminator in any realm, of eternity witness.`

1. **Asıl kazıma yeri: DEEDS MONUMENT** (`CharacterHeroCard.swift:516+`) — oyunun zaten "kazınan, düşmeyen" yüzeyi. Lig 9 → `peakLeague = 9` → plinth'in taban yazıtı **kalıcı** açılır.
2. Tören: tek seferlik `.achievementUnlocked`, `isMilestone: true`, `headerLabel: "◇  NIRVANA  ◇"`, `title: "ETERNITY WITNESS"`, `description` = mühür birebir, `worn.sting`.
3. **Kazanılmadan gösterilmez.** Kilitli lig 9 satırı yalnız `— · SEALED` yazar. (Pratik olmadan feedback hak edilmez.)

### Mevcut yalanların düzeltilmesi (kopya, mekanik değil)
- `StreakHubView` başlığı `STREAK PROTOCOL` → **`PRESENCE`**; `howToCard` → *"Days you showed up."*
- `StreakTutorialSheet` "One chain a day…" satırı gerçeğe göre düzeltilir (bugün backend davranışıyla çelişiyor).
- `CharacterHeroCard` `statPill` etiketi `DAYS` → `PRESENCE`.
- `chainsAndBonusRow` LFA sayısını dürüstçe `CHAIN MULTIPLIER ×N` etiketler.

---

## 9. Yeniden kullanılan mevcut sistemler

| Mevcut sistem | TME'deki rolü | Değişiklik |
|---|---|---|
| `tickQuest` çağrı ağı (6 nokta, doğrulandı) | Hareket kaynağı | 3 noktaya kardeş `void tickTme(...)` + 2 yeni close noktası |
| **Quest board** (`quest.service.ts`, `QuestStripView`) | PLAN'ın seans defteri; Gold kanalı olarak **aynen kalır** | Mekanik sıfır değişiklik. Yalnız şerit başlığı `DAILY OPS` → `TODAY'S PLAN · DAY N` + seans pip satırı |
| **`UserMissionProgress.currentStreak`** | **PRESENCE** — LFA combo/level/drop ekonomisini sürmeye devam eder | **Kod değişmez.** Yalnız kopya |
| **Daily Return streak** | **THE VIGIL** — rakip değil, kanıt | 28-gün takvimi aynen; TME hub'da kanıt çipi |
| **Highway Pass (HXP)** | Sezon gövdesi | `XP_CONFIG`'e dokunulmaz; TME hub'da tek kanıt çipi `TIER N` |
| **VIP** | — | **Sıfır TME avantajı.** Guardrail notuna eklenir: *"VIP grants no advantage in Mind League."* |
| **Doctrine Orders** | Ligin sosyal gövdesi | Değişmez; satır kozmetikleri (`orderCrests`, `identityTitle`) TME board'una bedava biner |
| **`leaderboards?title=streak` STUB** (`leaderboard.service.ts:81-86`, `getEmptyLeaderboard` :553) | **MIND LEAGUE tablosu** | Stub `TmeState.mindScore desc` ile doldurulur → iOS `LBModule.streak` **kod yazmadan** canlanır |
| **`AchievementCelebrationOverlay` + `.achievementUnlocked`** | Tüm TME törenleri, mühürler, lig iniş/çıkışı | Yeni host YOK |
| **`.realizePop` / `RealizePayload`** (`PnLCelebrationOverlay.swift:33,188`) | Küçük feedback (rep sayıldı, set doldu, borç ödendi) | Kanonik dil, yeni motor YOK |
| **`RecordsLedger` / `AchievementsViewModel` / `AchievementCategory.streak`** | Mühür rafı | `recompute` genişletilir |
| **`ThronePlinth: Shape`** (`VIPStatusView.swift:518`) + `RoadLedgerLine` | Lig crest'i ve ledger satırları | Yeniden kullanılır |
| **`DeedsMonument`** | `peakLeague` + nirvana mührü | Satır eklenir |
| **VIP `lifetimePoints`** deseni | `peakLeague` "asla düşmez" | Desen kopyalanır |
| **Daily Return 3-katmanlı idempotency** | Rollover/claim güvenliği | Desen kopyalanır |
| **`EffectsSettings`** | glow/pop gate | Aynen |
| **`IdentitySet` / worn accent / `worn.sting`** | Ryu bağı — crest accent + milestone | Aynen |
| **MainTabView `streakAtRisk` "!" yuvası** | Plan açık sinyali | Kaynak `lfaLastChainTs`+`lfaLastChainStreak` (istemci, **yanlış**) → `tmePlanMet`+`tmePlanDayKey` (sunucu, doğru). İki düşük-frekans `@AppStorage` yerine iki düşük-frekans `@AppStorage` → **köke net sıfır yeni reaktivite** |
| **PULSE** | — | **Yeni key YOK.** Plan bir yükümlülüktür, claim edilecek şey değil; mühürler otomatik basıldığı için claim de yok. `PulseLedger.refresh()`'e yalnız `TrueMindViewModel.shared.fetchIfStale()` eklenir |
| **Feature flag çift-karanlık** | Açılış | `TME_ENABLED` → `PHASE_FLAG_SEED` (doğrulandı: satır 31-40) |
| **`utils/time.ts`** (`toUtcMidnight`, `todayUtc00`, `DAY_MS`) | Gün sınırı | Aynen; istemciden tarih/tz **asla** alınmaz |

---

## 10. Gerçekten yeni bileşenler

### Backend — `src/features/tme/`

**3 Prisma modeli** (scout'un "gün geçmişi yok" boşluğunu kapatır):

```prisma
model TmeState {
  id String @id @default(uuid())
  userId String @unique
  streakDays Int @default(1)              // taban 1
  peakStreakDays Int @default(1)
  willDays Int @default(0)                // monoton, asla azalmaz
  sessionTarget Int @default(1)           // +1, TAVAN 9
  crestRun Int @default(0)
  crestLifetime Int @default(0)           // asla düşer
  standSecondsLifetime Int @default(0)
  debt Int @default(0)
  mindScore Int @default(1)
  league Int @default(1)                  // 1..9
  peakLeague Int @default(1)              // asla düşmez (VIP deseni)
  leagueSlipping Boolean @default(false)
  lastRollDayUtc DateTime?
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
  user User @relation(fields:[userId], references:[id], onDelete: Cascade)
  @@index([mindScore]) @@index([league, mindScore]) @@index([lastRollDayUtc])
}

model TmeDay {
  id String @id @default(uuid())
  userId String
  dayKeyUtc DateTime
  planTarget Int
  sessionsTarget Int
  movements Int @default(0)
  extras Int @default(0)
  standSeconds Int @default(0)
  crestDay Int @default(0)
  planMet Boolean @default(false)
  stoodDay Boolean @default(false)
  debtWritten Int @default(0)
  debtPaid Int @default(0)
  lastMovementAt DateTime?
  closedAt DateTime?
  user User @relation(fields:[userId], references:[id], onDelete: Cascade)
  @@unique([userId, dayKeyUtc])
  @@index([userId, dayKeyUtc(sort: Desc)])
  @@index([dayKeyUtc, closedAt])
}

model TmeSealGrant {
  id String @id @default(uuid())
  userId String
  sealCode String
  dayKeyUtc DateTime
  createdAt DateTime @default(now())
  user User @relation(fields:[userId], references:[id], onDelete: Cascade)
  @@unique([userId, sealCode])
  @@index([userId, createdAt])
}
```

**Servis** — `tme.service.ts` (`quest.service.ts` desenlerinin birebir aynası):
- `ensureTmeDay(userId, now)` — `createMany skipDuplicates` + `@@unique`
- `tickTme(userId, metric, now)` — fire-and-forget; `movements++`, crest (750 sn gap), `planMet` damgası (raw SQL null-guard, quest emsali), overflow → borç ödemesi, **anlık lig terfisi**
- `computeStand(userId, dayKeyUtc)` — `ActiveMission` ∪ `ExchangeOrder` aralık birleşimi, likidasyon VOID
- `computeMind(state)` / `resolveLeague(score)`
- `grantSeals(userId, ctx)` — `TmeSealGrant` @@unique
- `getTmeHome(userId, now)` — flag gate, askLine/namingLine/forecast, **lazy-roll güvenlik ağı**
- `rollTmeDays(now)` — cron gövdesi

**Endpoint'ler** (`/tme`, `/quests` gibi mount):
- `GET /tme/home` → `{ available, serverNow, dayKey, state, today, league{index,name,floor,ceil,slipping,holdNeeded}, debt{amount,tier,daysToClearAtPace}, forecast{days,score,league,delta}, askLine, ctaRoute, ctaLabel, namingLine?, evidence{presenceDays,vigilDays,seasonTier}, seals[] }`
- `GET /tme/history?days=30` → `TmeDay` ızgarası (düşüşü görünür kılar)
- `GET /leaderboards?title=streak` → **mevcut stub doldurulur** (yeni endpoint değil)

**Cron:** `src/jobs/tme-roll.job.ts` — `10 0 * * *` `{ timezone: 'UTC' }`, `scheduler.ts`'e 15. iş (00:05 leaderboard ödül job'ıyla çakışmaz). Tüm kullanıcıyı taramaz:
`WHERE lastRollDayUtc < yesterday AND (streakDays > 1 OR debt > 0 OR leagueSlipping OR EXISTS(TmeDay yesterday))`, cursor ile 500'lük chunk.
**Lazy-roll güvenlik ağı:** `getTmeHome` kendi kullanıcısı için roll'u aynı guard'larla tekrar dener → cron doğruluk bağımlılığı değil **optimizasyon**. (Scout'un "streak lazy, stale kalıyor" boşluğu böyle kapanır.)

**Flag:** `TME_ENABLED` → `PHASE_FLAG_SEED`. Kapalıyken `getTmeHome` → `available:false` ve **`TmeState` satırı yaratılmaz** (retroaktif borç imkânsız).

### iOS — yeni dosyalar (6)

| Dosya | Ne |
|---|---|
| `CryptoHighway/Model/TrueMindHome.swift` | DTO'lar |
| `CryptoHighway/Service/BackendService/TrueMindService.swift` | `QuestService` aynası |
| `CryptoHighway/ViewModel/TrueMindViewModel.swift` | `.shared`, `fetchIfStale()` 60s, event-driven (`.gameActionPerformed`, `.positionClosed`); `detectLeagueChange` (`@AppStorage("tme.seenLeague")` sessiz seed), `detectSeals` (per-seal tek-atış guard), `tmePlanMet`/`tmePlanDayKey` yazımı (redundant-write guard). **Polling yok, scenePhase yok** |
| `CryptoHighway/NewComponents/Activity/TrueMindCard.swift` | **Tek yeni Activity yüzeyi**, self-gating |
| `CryptoHighway/View/Main/TrueMind/TrueMindHubView.swift` | Hub: hero (crest + mindScore + CARVED peak) · TODAY (seans pip / plan / askLine / ATTACK) · FORECAST LINE · DEBT · STAND · LADDER (9 kademe, kilitliler dahil) · SEALS · TEACHING PANEL · `HOW THIS IS COUNTED` |
| `CryptoHighway/Components/TrueMind/MindLeagueCrest.swift` | 9 varyant `Shape`; konfigürasyon lig index'inden **her karede türetilir** (Canvas stateless kuralı) |

**Yerleşim — scout slot (b), doğrulandı** (`ActivityView.swift:83-90`):
```
CharacterHeroCard()                              // kimlik
TrueMindCard()        .padding(.top, 20)         // ← YENİ, kimliğin hemen altında
ActivitySectionLabel("EQUIPMENT")  top 28
LFAEquipmentSection() / LFABadgeSection()
ActivitySectionLabel("LASER FOCUS AGAIN")
InstantComboView()                               // LFA kalbi — DOKUNULMAZ
ActivityExtrasNavSection()
```
`TrueMindCard` içeriği (tek panel, tek tap → Hub): lig crest + adı · `mindScore` · seans pip'leri (◆◆◇) · `movements / planTarget` · borç çipi (yalnız `debt>0`) · `askLine` · `WILL · N`.

**Değişen dosyalar (kopya/kablo, mekanik değil):** `QuestStripView.swift`, `StreakHubView.swift`, `StreakTutorialSheet.swift`, `CharacterHeroCard.swift`, `MainTabView.swift` (badge kaynağı), `PulseLedger.swift` (yalnız refresh çağrısı), `AchievementsViewModel.swift`, `ActivityView.swift`, `LeaderBoardFilterModel.swift` (STUB yorumu kalkar).

### İdempotency tablosu

| Alan | Birincil | İkincil |
|---|---|---|
| Gün satırı | `@@unique([userId,dayKeyUtc])` + `createMany skipDuplicates` | — |
| `planMet` damgası | raw SQL `WHERE planMet = false AND movements >= planTarget` | quest emsali |
| Gün kapanışı | `closedAt IS NULL` koşullu `updateMany` (count===0 → no-op) | `TmeState.lastRollDayUtc` guard |
| Mühür | `TmeSealGrant @@unique([userId, sealCode])` | iOS tek-atış `@AppStorage` |
| Borç ödemesi | `tickTme` tek transaction (`movements` + `debt` atomik) | — |
| Lig düşüşü | rollover başına 1 kademe + `lastRollDayUtc` | — |

**Ekonomi:** TME hiçbir `applyMutation` çağırmaz (v1'de para vermez) → `recordActivity`'nin audit-izsiz P1X yolu gibi bir istisna **doğmaz**.

### Performans (120Hz ProMotion)
`TrueMindCard` yaprak view; yalnız `TrueMindViewModel.shared` (60s throttle) gözler. `TimelineView` yok, `repeatForever` yok, `overlayPreferenceValue` yok, kökte yeni reaktif kaynak yok. `MindLeagueCrest` statik `Shape` fill; lig değişiminde tek-atış 0.30s reveal + `.onDisappear` snap + `Transaction(disablesAnimations:)`.

---

## 11. FAZ 1 kapsamı ve adımları

**Faz 1 sözü:** *zihinsel seviye görünür olur, düşebilir, taban 1'dir, ve yalnız hareketle yükselir.* Tek oturumda land edilir.

| # | Dosya / model | Ne yapılacak |
|---|---|---|
| 1 | `prisma/schema.prisma` | `TmeState`, `TmeDay`, `TmeSealGrant` + `User` relation'ları; migration |
| 2 | `src/features/tme/tme.service.ts` | `ensureTmeDay`, `tickTme`, `computeStand`, `computeMind`, `resolveLeague`, `grantSeals`, `getTmeHome`, `rollTmeDays` |
| 3 | `src/features/tme/tme.controller.ts` + `tme.route.ts` + `tme.schema.ts` | `GET /tme/home`, `GET /tme/history` |
| 4 | `src/app.ts` (veya route index) | `/tme` mount (quest emsali) |
| 5 | `src/features/lfa/lfa.socket.ts:203` · `marketplace/deployment/market.deployment.service.ts:321` · `fightarena/fightarena.service.ts:415` | `tickQuest` satırının yanına `void tickTme(...)` |
| 6 | `src/features/leverage/activeMission/activeMission.service.ts:281` (`closeReason !== LIQUIDATION`) ve `:532` | Yeni `void tickTme(userId, 'POSITION_CLOSE')` |
| 7 | `src/features/configuration/feature-flag.service.ts:31-40` | `PHASE_FLAG_SEED`'e `TME_ENABLED` |
| 8 | `src/jobs/tme-roll.job.ts` + `src/jobs/scheduler.ts` | `10 0 * * *` UTC, chunked, advisory-lock + state guard |
| 9 | `src/features/leaderboard/leaderboard.service.ts:81` | `case 'streak'` → `getTmeLeaderboard` (`mindScore desc, updatedAt asc`); `dailychallenge/achievements/wallet` stub'da kalır |
| 10 | `CryptoHighway/Model/TrueMindHome.swift` | DTO'lar |
| 11 | `CryptoHighway/Service/BackendService/TrueMindService.swift` | `getHome`, `getHistory` |
| 12 | `CryptoHighway/ViewModel/TrueMindViewModel.swift` | `.shared`, 60s throttle, `detectLeagueChange` + `detectSeals` (sessiz seed), `tmePlanMet`/`tmePlanDayKey` yazımı |
| 13 | `CryptoHighway/Components/TrueMind/MindLeagueCrest.swift` | 9 varyant `Shape` (`ThronePlinth` emsali) |
| 14 | `CryptoHighway/NewComponents/Activity/TrueMindCard.swift` | Self-gating kart |
| 15 | `CryptoHighway/View/Main/Activity/ActivityView.swift:83` | `CharacterHeroCard` altına `TrueMindCard()` `.padding(.top, 20)` + `.refreshable`'a fetch |
| 16 | `CryptoHighway/View/Main/TrueMind/TrueMindHubView.swift` + `MainFlowRouter.swift` | Hub ekranı + `Screen.trueMind` + `pushTrueMind()` (satır 340 `pushStreakHub` deseni) |
| 17 | `CryptoHighway/Routing/SideMenuView.swift` | Try-Train kategorisine `True Mind` satırı (**pulse YOK**) |
| 18 | `CryptoHighway/View/MainTabView.swift:84,297` | `streakAtRisk` kaynağını `tmePlanMet`/`tmePlanDayKey`'e çevir (net-sıfır yeni reaktivite) |
| 19 | `PulseLedger.swift` | `refresh()`'e `TrueMindViewModel.shared.fetchIfStale()` — **yeni key yok** |
| 20 | `AchievementsViewModel.swift` | 14 TME mührü `AchievementCategory.streak` altında |
| 21 | Kopya düzeltmeleri | `StreakHubView` → PRESENCE · `StreakTutorialSheet` · `CharacterHeroCard` pill · `QuestStripView` başlığı · `VIPStatusView` guardrail satırı |
| 22 | `src/features/tme/__tests__/tme.service.test.ts` | Aşağıdaki 12 senaryo |

**Faz 1 çıkışı:** `TME_ENABLED` **kapalı** doğar → tüm yüzeyler sıfır iz. Açılış tek anahtarlıdır (içerik satırı gerekmez; TME'nin içeriği kod sabitidir).

**Faz 2 (bu tasarımda tanımlı, uygulanmadı):** SHORTEST PATH sheet · borç `acknowledge` ritüeli · TEACHING PANEL alıntıları · borç taksit ufku (LONG DIVISION 7/30/140) · `extraTarget` +1 merdiveni · `TrueMindReminderScheduler` (günde 1, gece penceresi yok) · CoachmarkEngine turu · `ExchangeOrder.cancelledAt` migration · CryptoMarket `YOU STOOD IN IT.` post-hoc isimlendirme satırı.

---

## 12. Kapsam dışı — ilk sürümde YAPILMAYACAKLAR

**v1'de yok (v2 adayı):**
1. Per-user timezone — v1 yalnız UTC 00:00 (tüm mevcut sistemlerle tutarlı; tz-shopping imkânsız kalır).
2. Saat-pencereli seanslar, gece "vigil" damgası.
3. Oyuncu-seçimli borç taksit ufku (v1 yalnız türetilmiş gösterim).
4. Sunucu push bildirimi (v1'de TME hiç bildirim göndermez).
5. TME için WS kanalı; leaderboard polled.
6. Pixel-art raster crest seti (v1 `Shape` çizim).
7. `ExchangeOrder.cancelledAt` — iptal edilmiş ilanlar STAND'e sayılmaz.
8. Presence geçmişinin TME'ye seed edilmesi — **herkes gün 1 / THE WANTING'den başlar**; miras Chronicle'da onurlandırılır. Kopya açıkça der: `THE PLAN BEGINS TODAY.`

**Asla yapılmayacaklar (kalıcı yasak, v1 ertelemesi değil):**
9. **Streak freeze / repair / revive** — ücretli veya ücretsiz. Klasik paraya çevrilmiş streak karanlık deseni.
10. **Borcun para/reklam/VIP/Pass ile silinmesi**; borca faiz, bileşik ceza, artan çarpan.
11. **TME'den Gold/P1X/HXP/item/reklam ödülü**; mühür claim'i. Ödül = seviyenin kendisi.
12. **Uyku takibi, uykusuzluk teşviki, gece bildirimi, minimum süre şartı** — hiçbiri.
13. Rank'a bağlı içerik/eşya/özellik kilidi; satın alınmış hiçbir şey rank düşünce kaybolmaz.
14. Sıkıntı yüzeylerinde (borç paneli, THRESHOLD uyarısı, düşüş ekranı) **hiçbir satın alma / Offers / Founder / reklam / premium yüzeyi** — sert kural.
15. Göreli lig (başkalarının performansına bağlı promotion/relegation); callout/chat/karşılaştırmalı utandırma.
16. Lig düşüşünün 1'in altına inmesi, günde birden fazla kademe, uyarısız düşüş.
17. `recordActivity` / `ensureDailyStreak` / `computeStreakOmegatsuMultiplier` / `computeLevel` / `DAILY_STREAK_P1X_PER_DAY` / drop / tier / combo / quantum / pasif: **hiçbirine dokunulmaz.** `InstantComboView` / `LFAPlayView`'e gesture veya tap-frequency animasyonu eklenmez; korunan unseeded toplam-pop davranışı aynen kalır.
18. MainTabView kökünde yeni sürekli-reaktif kaynak; kök `overlayPreferenceValue` + Anchor.
19. Yeni kutlama host'u, yeni pop motoru, yeni PULSE key, yeni leaderboard board adı, yeni bildirim scheduler'ı.
20. `XP_CONFIG`, quest tanımları, daily-return takvimi, VIP tier'ları, Orders convergence — hiçbirine dokunulmaz.
21. `TopNavigatorBar`'ın 7 elemanı (glossary-kilitli) değiştirilmez.

---

## 13. Riskler

| # | Risk | Şiddet | Azaltma |
|---|---|---|---|
| R1 | **İki streak kafa karışıklığı** — oyuncu 400 günlük PRESENCE'ı varken TRUE MIND gün 1'den başlıyor | Yüksek | PRESENCE/PLAN kopya ayrımı + `THE PLAN BEGINS TODAY.` + Chronicle'da mirasın onurlandırılması + hub'da `HOW THIS IS COUNTED` paneli |
| R2 | **STAND kaldıraca itiyor algısı** | Yüksek | İki kaynak (Terminal ilanı = risksiz yol) + likidasyon VOID + açık kopya: *"A listing counts the same as a position."* Ticaret tavsiyesi imasından kaçınılır |
| R3 | **Borç = ceza / karanlık desen okuması (Apple)** | Yüksek | §5 savunma seti: para dokunamaz (ekranda yazılı) · faiz yok · kilit yok · günlük tavan 18/27 ilan edilmiş · FORECAST LINE ile hiçbir kayıp sürpriz değil · `peakLeague` kalıcı · taban 1 · şeffaf formül paneli · sıkıntı yüzeyinde satış yasağı |
| R4 | **`tickTme` LFA socket sıcak yolunda gecikme** | Orta | `tickQuest` ile birebir aynı desen: `void`, fire-and-forget, hata yutulur; tek `TmeDay` upsert + koşullu `TmeState` update. LFA yolu asla beklemez |
| R5 | **Rollover cron tüm kullanıcıyı tarar** | Orta | Dar `WHERE` + 500'lük cursor chunk + lazy-roll güvenlik ağı (cron doğruluk bağımlılığı değil) |
| R6 | **İlk açılışta mühür/lig kutlama spam'i** | Orta | İlk `getTmeHome` **sessiz seed** (`checkTierUp` deseni); kutlama yalnız o andan sonrası |
| R7 | **UTC 00:00 Pasifik/Asya için gün ortası** | Orta | Kabul edilen bilinen sınır; tüm mevcut sistemlerle tutarlı. Planın gün içinde tam sayıyla görünür olması etkiyi yumuşatır |
| R8 | **Refleks gerektiren rep dışlayıcı** (Omegatsu 3,7 sn penceresi) | Orta | Günü kapatmanın **en az iki refleks-gerektirmeyen yolu** her zaman var: Terminal al-sat, pozisyon kapanışı, STAND. Erişilebilirlik: renk tek sinyal değil (ad + sayı + şekil); Dynamic Type; VoiceOver hero tek cümlede tüm durumu okur; risk durumu **yanıp sönmez** |
| R9 | **Crest sıfırlanınca mindScore çöküşü** (gün 100 → ~88) | Orta | Kasıtlı ve doktrin-sadık (momentum sıfırlanır). Ama düşüş **günde 1 kademe** + uyarılı; crest **tek iyi oturuşta** geri gelir → hızlı comeback. Korku gerçek, uçurum yok |
| R10 | **STAND hesabı pahalı sorgu** | Düşük | Yalnız `getTmeHome` ve rollover'da; iki indeksli tablo, gün penceresi ile sınırlı; sonuç `TmeDay.standSeconds`'a yazılır |
| R11 | **`ActiveMission` bulk-close (`:532`) toplu tick fırtınası** | Düşük | Rep sayısı = kapatılan pozisyon sayısı (doğru davranış); tek `TmeDay` update'e agrege edilir, satır başına tick değil |
| R12 | **Activity'de kart yığılması** (hero + TrueMind + equipment + badge + LFA + 6 kart) | Düşük | TrueMindCard tek panel, kompakt; `available:false` → sıfır iz. Görsel denetim doğrulama adımında |

---

## 14. Doğrulama adımları

**Backend**
1. `npm run build` — `rm -rf dist` önce (deploy disiplini); tsc exit 0.
2. Birim testler (`tme.service.test.ts`), 12 senaryo:
   `planMet` +1 ve `sessionTarget` artışı · `sessionTarget` **tavan 9** · Cuma `sessionsToday=3` · crest 750 sn gap sınırı (749/751) · `stoodDay` 6749/6750 sınırı · likidasyon aralığı VOID · likidasyon `POSITION_CLOSE` rep vermez · borç yazımı ve overflow ile ödenmesi · `debtPenalty` tavanı ve `mindScore` tabanı 1 · lig terfisi anında / düşüş günde en fazla 1 + `league ≥ 1` · `peakLeague` asla düşmez · mühür `@@unique` çift-basmaz.
3. Idempotency: aynı `tickTme` iki kez concurrent → tek `TmeDay`, doğru `movements`; `rollTmeDays` iki kez → `closedAt` guard ile ikinci çağrı no-op.
4. Sahte saatle rollover: gün atlatarak `BROKEN` / `STOOD` / `PLAN MET` üç yolu da doğrula; `lastRollDayUtc` guard'ı.
5. **Flag kapalı testi:** `TME_ENABLED=false` → `GET /tme/home` `available:false`, **`TmeState` satırı yaratılmamış** (retroaktif borç imkânsız), `tickTme` no-op.
6. `GET /leaderboards?title=streak` → dolu liste, kozmetikler (`identityTitle`/`vipTier`/`orderCrests`) biniyor; `title=achievements` hâlâ boş stub (regresyon yok).
7. **Regresyon:** tüm faz suite'i (Orders 94/94, VIP 88/88, Events 79/79, Season 73/73) — yeni kırık yok. Quest/LFA/market yolları etkilenmemiş.
8. Boot smoke-test: `scheduler.ts` "[15] jobs" → **16** ve `tme-roll` listede.

**iOS**
9. Cihaz build + kur + **zorla yeniden başlat** (yoksa eski build görünür — memory reçetesi).
10. Flag kapalı → Activity'de TrueMindCard **sıfır iz**, layout kayması yok.
11. Flag açık → kart render, tap → Hub; ladder 9 kademe, kilitli lig 9 `— · SEALED`.
12. Simülatör screenshot ile gözle doğrulama: `MindLeagueCrest` 9 varyant + taban-1 satırı + `0 OF 8 · THE DAY IS OPEN` (hiçbir yerde `—` / "unranked" yok).
13. Lig up / seal → `AchievementCelebrationOverlay` tek gösterim (çift-atış yok); düşüş → `THE FALL`, muted, yanıp sönmüyor.
14. MainTabView "!" badge'i artık sunucu `tmePlanMet`'ten geliyor; gün tamamlanınca kayboluyor; PULSE claim sayısını bastırma önceliği bozulmamış.
15. **Instruments** — Activity scroll + Hub açılış: 120Hz sabit, main thread ≤ 8,33 ms; `repeatForever` yok; AttributeGraph cycle uyarısı yok.
16. Reduce Motion / EffectsSettings kapalı → glow ve reveal susuyor, sayılar aynen okunuyor.
17. VoiceOver: hero tek cümlede tüm durumu okuyor.

**Doktrin denetimi (kabul kriteri)**
18. Taban 1 → hiçbir TME yüzeyinde `0`, `—`, "unranked" yok; `WILL` monoton. ✔
19. +1 rekor → `sessionTarget` günlük +1, seans başına, Cuma ×3, asla geri adım, tavan 9'dan sonra CREST'e geçiş. ✔
20. Duruş → 12,5 dk saymaz, 112,5 dk sayar; momentum korunur, rekor kırılmaz, borç yine yazılır. ✔
21. Memnuniyet ekstrası → plan üstü, asla zorunlu, asla borç üretmez. ✔
22. NASIL? → her TME yüzeyinde tam bir `askLine`, acıya göre öncelikli; AGAIN = tekrar sor (refresh/retry verb'ü). ✔
23. Borç → yalnız hareketle ödenir, ekranda yazılı; para hiçbir yerden dokunamaz; eşik FORECAST LINE ile önceden görünür. ✔
24. Mühür → DeedsMonument'a **birebir** kazınır, satın alınamaz, kazanılmadan önizlenmez. ✔
25. Zincir → `MOVEMENT → CHAIN → momentum → CREST → MIND SCORE → SEAL + LEAGUE`, hub'ın layout'u bu sırayı okur. ✔