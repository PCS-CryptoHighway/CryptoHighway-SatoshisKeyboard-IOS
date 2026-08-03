# TME STREAK ENTEGRASYON TASARIMI — v5

_Baş mimar sentezi · v4 gövdesi + 5. tur denetim kararları (`TME_DESIGN_VERDICTS_R5.md`: BLOKE-1..8, F1-F6, performans/isim düzeltmeleri) · Doktrin (`Doctrine/TRUE_MIND_EDUCATION.md`) tamamen okundu · v4 (1396 satır) tamamen okundu · aşağıdaki her kod iddiası bu turda Read/grep ile YENİDEN doğrulandı._

**Bu belge v4'ün yerine geçer.** Uygulayıcı ajan yalnız bunu okur. `TME_STREAK_DESIGN.md` / `_V2` / `_V3` / `_V4` tarihsel kayıttır — v5 onların **sonuçlarını** taşır.

**FAZ 1a-i KARANLIKTA CANLIDIR** (`CryptoHighwayServer` `921be0a`, 58/58 test). v5 bunun **üstüne additive** gelir: landed alan adları, fonksiyon adları ve SQL şekli **değiştirilmez, yeniden adlandırılmaz.**

---

## 0. v5 revizyon kaydı

Bu tur bir **sertleştirme** turudur. 5. turun denetimi §6'nın (DURUŞ) manşet iddiasını yanlış buldu: mekanik, samimiyetsiz taahhüdü ödüllendiriyordu. v5 duruşun **birimini** değiştirerek sekiz blokerin altısını tek hamlede kapatır, kalan ikisini karar vererek kapatır ve altı teknik boşluğu (F1-F6) doldurur.

### 0.0 Fix tablosu — kod · ne değişti · neden

| # | Kod / yer | v4'te | v5'te | Neden |
|---|---|---|---|---|
| **V5-1** | `TmeStandAttempt` (yeni model, v4'ün `TmeStandProof`'unun yerine) | duruş birimi = **bir park + bir dönüş** | duruş birimi = **ARDIŞIK SONUÇSUZ DENEMELER**; kanıt yalnız **aynı pair'de ikinci ardışık sonuçsuz denemede** credit edilir | BLOKE-1/2/3/4'ü birden kapatan tek fix. Doktrin: *"kalkamadığım yerde deniyorum ama KALKAMAMAYA DEVAM EDİYORUM"* — süreklilik esastır; iki uçtaki parantez süreklilik değildir (§6.2 KAPI 6) |
| **V5-2** | `openStandAttempt` KAPI 1, `market.deployment.service.ts:64-67` (`tradePair` zaten yükleniyor) | fiyat kapısı **YOK** | **MAKULLÜK KAPISI**: emir fiyatı, **oluşturulma anında** sunucu-denetimli banttaysa deneme sayılır; verdict oluşturma anında donar | BLOKE-3. K3'ün ters teşviki (*"dolmayacak fiyat koy"*) çözülür: banttaki emir **gerçekten dolabilir** (§6.2 KAPI 1) |
| **V5-3** | §6.5, §0.3, §12 madde 19 | *"duruş sıfır ödül verir"* | **beyan DÜZELTİLDİ**: duruş **TME'nin kendi para biriminde ÖDENİR** — seviye, mühür, anıt bandı. Gold/P1X/HXP/item **yok**. `tme.unmoved` + `THE STANDING` bandı **v1'de KALIR**, çünkü v5'in süreklilik kapısı onları hak edilir kılar (≥5 ardışık gün) | BLOKE-4. Yanlış beyan yerine dürüst beyan |
| **V5-4** | §6b.9 `StandArcView` | 5 çentik, biri saf LFA oyuncusunda **kalıcı karanlık** | **4 çentik varsayılan**; 5. çentik (İLK DURUŞ) yalnız `standLifetime >= 1` olan oyuncuda **var olur** | BLOKE-5. Kalıcı karanlık pip AYNA DEĞİLDİR. STRAIN kaynağı FAZ 2'de gelince yay herkes için beşlenir |
| **V5-5** | §6b.7 geçiş tablosu | `magnitude` bir basamak yukarı / `.strong` | ark **yalnız** `header`/`subtitle`/`accent` boyar; `magnitude` ve `amount`'a **DOKUNAMAZ** | BLOKE-6. *"Bu evrende sadece hareket yalan söylemez"* — şiddet miktardan türer, arktan değil |
| **V5-6** | §7b.2 FACT-BALANCE | *"tek esneme: bakiye kısaltılabilir (`1.9M+`)"* | **muafiyet SİLİNDİ**. Bakiye asla kısaltılmaz/ölçeklenmez — **yasa**. `TrueScale.balance` **hiç yazılmaz** (ölü kod + gereksiz denetim yüzeyi) | BLOKE-7. §7b.10 ve §12 madde 35 "ASLA" diyordu; iki hüküm birden duramaz |
| **V5-7** | §3 FORECAST LINE + §7b.8 madde 4 | kartta çürümüş gelecek skoru **tam rakam**, mevcut skor **yok** | **kartta forecast lig/rank dilinde** (`−1 RANK IN 7 DAYS`), rakam yok; **Hub'da ikisi de tam** (mevcut skor **ve** projeksiyon, yan yana). Uyarının **eylem** sayısı (`HOLD: 3 MOVEMENTS`, `DEBT 312`) kartta da **daima tam** | BLOKE-8. Korku çerçevesi kırılır; FACT-9 eylem sayısında korunur |
| **V5-8** | `market.deployment.service.ts:362` / `:414` + `cancelMarketDeploymentTx:438-447` | `tickStand(..., filled: order.filledQuantity)` — `order` transaction'dan **ÖNCE** okunuyor, `updateMany` claim güncel satırı döndürmüyor → kısmen dolmuş emir "SONUÇSUZ" sayılabilirdi | **yarış yapısal olarak yok edildi**: kanıt üretimi iptal anında okunan nesneye **hiç bakmaz**; emir **TERMINAL olduktan sonra** (CANCELLED/FILLED — matcher artık dokunamaz, `status IN (OPEN,PARTIAL)` filtresi) **tembel** okunur (§6.4 `resolveAttempt`) | F1. Fix, kod eklemek yerine bağımlılığı silmek |
| **V5-9** | KAPI 2 predicate'i | *"kapanışta bir rezervasyon satırı vardı"* — kodda **üç farklı şekil** | **kapalı form**, tek satır, join'siz: `type='LIMIT' AND ("reservedAmount" IS NOT NULL AND "reservedAmount" > 0 OR "reservedItemId" IS NOT NULL)` — üç şekli de kapsar (BUY+P1X `:151`, BUY+ITEM `:236-237`, SELL `:130`), status filtresi **YOK** | F2. Aksi hâlde uygulayıcı `status='ACTIVE'` yazar ve mekanik **sessizce ölür** |
| **V5-10** | `TmeState.lastCommitEndAt` + `breakStandIfIdle` | B1 (gün içi boşta-bozulma) — yazım noktası **hiç tanımlı değil**, üç ayrı kablo isterdi | **B1 KALDIRILDI** (kolon dahi açılmaz). İşini v5'in zinciri + roll kırılması **daha sert** yapıyor (§6.3). İstenirse FAZ 1a-iv'te döner | F3 + performans tuzağı (a): `rollUserIfDue` ve `getTmeHome` başına **2 ek sorgu/kullanıcı** eklenmiyor |
| **V5-11** | `tickStand` TmeState/dayKey politikası | tanımsız | **(a)** `TmeState` yoksa **SESSİZ RETURN** — çapa asla bir emir iptalinden doğmaz (`anchorHourFromFirstMovement:160` sözleşmesi korunur). **(b)** credit'ten önce `rollUserIfDue(userId, now)` çağrılır → kanıt daima **doğru pencereye** düşer. **(c)** credit edilemeyen zincir adımı `chainedAt` ile kaydedilir ama **saklanmaz** (kasıtlı yanma, §6.5'te yazılı) | F4 |
| **V5-12** | §6.3 | *"çiftlik imkânsız / boşta bekleme tam olarak 0 üretir"* | **dürüstçe yeniden yazıldı**: iddia "imkânsız" değil, **"bedeli mekaniğin kendisidir"**. Bir kanıtın fiyatı: bantta gerçek rezervasyon + ≥750 sn gerçek dolma riski + 12 saat içinde **aynı pair'de ikinci deneme**; günde 2 tavan; **kanıtsız gün standRun'ı sıfırlar** | F5 |
| **V5-13** | §6b.2 `phaseOf` | `64 − clz(mask)` — JS'te **yanlış** (mask=1 ⇒ faz 33) | **`phaseOf(mask) = 32 − Math.clz32(mask)`** | F6 |
| **V5-14** | §6.9 kablo tablosu | `market.deployment.service.ts` **`createOrder`** | o dosyada `createOrder` **YOK**. Gerçek ad **`createMarketDeployment` (`:58`)**; LIMIT dalı **`:327`**. (`createOrder` iOS `MarketPlaceViewModel.swift:219`'un adıdır.) Ayrıca `NewTerminalViewModel.swift` yolu **`CryptoHighway/View/Main/Terminal/`** (v4 `ViewModel/` diyordu) | isim gerçekliği |
| **V5-15** | §6b.4 yarış gerekçesi | *"phaseMask yalnız bit kazanır (monoton)"* | **yanlış** — `CASE WHEN ⟨NEW⟩ THEN 1` mask'i sıfırlar. Doğru gerekçe: **satır kilidi serileştirir** (`tickTme` kullanıcı başına `TmeState FOR UPDATE`, `tme.service.ts:614-616`) | denetim: gerekçe yanlıştı, davranış doğruydu |
| **V5-16** | §10 sıcak yol bütçesi | *"`creditPendingStands` = 6. ifade, yeni round-trip yok"* | v5'te `tickTme`'ye **hiç dokunulmuyor**: credit, sipariş-açılış yolunda **kendi küçük transaction'ında** koşar. `tickTme`'nin tek eklemesi §6b.2'nin **üç SQL satırıdır** (yeni statement yok). LFA sıcak yolunda **sıfır ek ifade** | performans tuzağı (b) — dürüst bütçe |
| **V5-17** | §7b.2 FACT-2 | *"piyasa verisi daima tam"* ile `CoinValue.swift:143 formatVol` kısaltmasının kalması çelişiyordu | **açık istisna**: kotasyon / fiyat / 24s high-low / değişim **daima tam (R2)**; **24 saat HACMİ** bir karar sayısı değil, ortam istatistiğidir → **R1 (floor)**. Lint kapısı buna göre daraltıldı | denetim: yasa test edilebilir olmalı |
| **V5-18** | §7b, doğrulama madde 40 | *"performans sırasında tally yok"* ✔ (abartılı) | **yeniden yazıldı**: *"ham tally yok; efor R1'de, tam sayı yalnız R2'de"*. 6. Kural'ın **çekirdek mekanizması** (birim yeniden tabanlama: RUNG / DECADE CIRCLE) **S14'e bağlı ve v1'de UYGULANMIYOR** — kayda geçti | denetim: kısaltma büyüklüğü **korur**, yeniden tabanlama **yok eder** |
| **V5-19** | §7b.2 başlığı | LEDGER LINE doktrin türevi gibi sunuluyordu | **DIŞARIDAN GELEN kısıt** olarak adlandırıldı: bilinçli, gerekçeli **SAPMA**. *"The Reader KENDİ hedefini ölçekler; biz oyuncuya KOTE ETTİĞİMİZİ asla ölçeklemeyiz."* | kayıt düzeltmesi |
| **V5-20** | §11 faz planı | 1a-iii BLOKE | **1a-iii AÇIK** (F1-F4 kapandı, B1 çıkarıldı) — tek oturum. **R25 (`StandingOrdersView`) FAZ 1b'de ZORUNLU madde**, kabul kriteri | denetim: *"o yüzey olmadan duruş mekaniği ölü doğar"* |

### 0.1 v4'ten devralınan LANDED HİZALAMA (Y1/Y2/Y3 — değişmedi, bağlayıcı)

`src/features/tme/tme.service.ts` başlığında pinlenmiş üç düzeltme **v5'in de normatif metnidir**:

**(Y1) CUMA SAYIMI** — `d = (5 − w) mod 7` iken `fridays = floor((n + 6 − d) / 7)` (`countFridayWindows`, `:173-177`).

**(Y2) OTURUŞ SAYACI İKİYE AYRILDI:**

| Alan | Şart | Nereye gider |
|---|---|---|
| `sittingsReached` | hedefe ULAŞMIŞ oturuş — **SÜRE ŞARTSIZ** | **`planMet` kapısı** |
| `sittingsQualified` | hedefe ulaşmış **VE** ≥750 sn sürmüş | **YALNIZ mühürler** |

```
planMet = movements >= planVolume
          AND ( sittingsReached >= sessionsToday   OR   gathered )
```
(Doğrulandı: `tme.service.ts:389`, `closeWindowInto` içinde `movements >= planVolume && (reached >= sessionsToday || gathered)`.)

**(Y3) `tme.nine` predicate'i `>= 9`** (== 9 değil); `grantSeals` **COMMIT sonrası**, fire-and-forget (`tickTme` `:704`).

### 0.2 v4'ten aynen taşınan değişmezler

Tavansız +1 merdiveni (`s.sessionTarget += 1`, `:392`) · tavansız borç cezası · **taban 1 ve hiçbir yerde 0 glifi** · borç **yalnız hareketle** ödenir · freeze/repair/revive **kalıcı yasak** · faiz/bileşik ceza yok · TME hiçbir Gold/P1X/HXP/item vermez · mühürler claim'siz · sıkıntı yüzeylerinde satış yasağı · tepe lig **THE READER DEĞİL** · FightArena MOVEMENT **değil** · uyku mekanize edilmez · LFA sayısalları **donuk** · `MainTabView` köküne reaktif kaynak yok ve `AchievementCTA` enum'una **dokunulmaz** · server-authoritative + idempotent · 120Hz.

### 0.3 Sulandırma beyanı — v5 (DÜZELTİLMİŞ, V5-3)

v4'ün *"duruş sıfır ödül verir"* beyanı **yanlıştı ve geri alındı.** Doğru beyan:

> **Duruş, TME'nin kendi para biriminde ödenir: seviyenin kendisi.** `willDays`, `standLifetime`, `standPeak`, `tme.first_stand`, `tme.unmoved`, DeedsMonument `THE STANDING` bandı, ark bit 4. **Bunlar ödüldür** (§12 madde 19: *"Ödül = seviyenin kendisi"*) ve v5'in süreklilik kapısı onları **hak edilir** kılar.
> **Duruşun VERMEDİĞİ:** Gold, P1X, HXP, item, drop, reklam ödülü, enerji — hiçbiri. Ve plana / borca / `streakDays`'e / lige / `mindScore`'a **temassız**.

**v5'te SERTLEŞEN dört yer:**
1. Duruşun birimi süreklilik oldu — tek park + tek dönüş artık **sıfır** üretir (V5-1).
2. Fiyat bandı geldi — piyasadan kopuk emir duruş **değildir** (V5-2).
3. **Kanıtsız gün `standRun`'ı sıfırlar** — park-et-unut ve "günde bir önemsiz hareket" mini-freeze'i **tam olarak** ölür (§6.3).
4. Bakiye muafiyeti silindi — para yüzeyinde tek bir esneme kalmadı (V5-6).

**Kalıcı red listesine v5'te eklenenler:** duruş kanıtının **fiyat bandı dışından** üretilmesi · aynı anda açılan paralel emirlerden zincir türetilmesi · `standRun`'ın kanıtsız günde korunması · arkın `magnitude`/`amount`'a dokunması · bakiyenin kısaltılması.

---

## 1. Özet

**Kurucu teşhis (değişmedi):** bugünkü `UserMissionProgress.currentStreak` **uygulamayı açmakla** artıyor (`auth.ts:86` → `ensureDailyStreak` → `recordActivity(userId,'EXECUTE',0)`) ve aynı alan LFA'nın **donuk** ekonomisini besliyor → dokunulamaz.

**Karar: sayısala dokunma, anlamı ayır.**

| | Ad | Ne söyler | Kod |
|---|---|---|---|
| Mevcut | **PRESENCE** | "Geldin." | `currentStreak` — **tek satır kod değişmez** |
| Yeni | **TRUE MIND** (THE PLAN) | "Yaptın." | `TmeState` / `TmeDay` / `TmeSealGrant` — **LANDED** |
| v4→v5 | **THE STANDING** | "Başaramazken **denemeye devam ettin**." | `TmeStandAttempt` + `TmeState.stand*` — additive |

**Birinci zincir:** `günlük görev (MOVEMENT) → streak (CHAIN) → momentum (streakDays) → hız (CREST) → zihinsel seviye (MIND SCORE) → rozet ve lig (SEAL + MIND LEAGUE)`.

**İkinci, paralel zincir (v5'te birimi değişti):** `taahhüt → sonuçsuz kapanış → AYNI PAIR'DE YENİ TAAHHÜT → duruş kanıtı → THE STANDING → willDays`. İki zincirin tek kesişimi `willDays`tir — yani **istemek**.

### 1.1 Hakem kararları — v5 deltası

| Konu | v4 | v5 |
|---|---|---|
| **Duruşun birimi** | bir park + bir dönüş | **ardışık sonuçsuz denemeler** (ikinci denemede credit) |
| **Fiyat makullüğü** | yok | **bant kapısı**, oluşturma anında donar |
| **`standRun` sürekliliği** | B1 (750 sn boşta) + B2 (boş gün) | **kanıtsız gün → 0** (B1 kaldırıldı, daha sert) |
| **Duruşun ödülü** | "sıfır" (yanlış beyan) | **seviyenin kendisi** — dürüst beyan, para yok |
| **Ark çentik sayısı** | 5 (biri kalıcı karanlık) | **4 + koşullu 5.** |
| **Ark `magnitude`** | bir basamak yukarı | **dokunamaz** |
| **FACT-BALANCE** | `1.9M+` esnemesi | **yasa: daima tam** |
| **FORECAST rakamı** | kartta tam | **kartta rank dili, Hub'da iki rakam birden** |
| **Credit'in koştuğu yer** | `tickTme` transaction'ı (6. ifade) | **sipariş açılış yolu**, kendi transaction'ı — LFA sıcak yolu **temiz** |
| Mühür sayısı | 14 | **14** (aynı; `tme.first_stand` + `tme.unmoved` korunur) |

---

## 2. TME STREAK tanımı

### 2.1 MOVEMENT — birim

```ts
tickTme(userId, metric, opts?: { volume?: number; crestSteps?: number }, now?)
// void, fire-and-forget, hata yutulur (tickQuest kardeşi); varsayılan volume=1, crestSteps=1
```

`TME_MOVEMENT_METRICS` **landed ve kesindir** (`tme.service.ts:102`): `OMEGATSU_COMPLETE` · `TRADE_COMPLETE` · `POSITION_CLOSE`.

| Metric | Çağrı yeri | MOVEMENT? |
|---|---|---|
| `OMEGATSU_COMPLETE` | `lfa.socket.ts:127-160` `else` (biyolojik) bloğunun sonu — **`:203`'e DEĞİL** | ✅ |
| `TRADE_COMPLETE` | `market.deployment.service.ts:321` (`result.type === 'MARKET'`) | ✅ |
| `POSITION_CLOSE` | `activeMission.service.ts:298` **post-commit**; toplu: `processBulkClose` transaction **sonrası**, tek çağrı `{volume:N, crestSteps:1}` | ✅ yalnız `closeReason === 'MANUAL'` |
| `LFA_DROP` / `REFORGE_TRIAL_USE` / `FIGHTARENA_BOUT` | — | ❌ |

Guard **`source` üzerinden değil, üretilen `closeReason` üzerinden** kurulur — landed `isMovementCloseReason` (`:115`) tek gerçek kaynaktır.

**Dışlama yasası:** *rep, oyuncunun o an verdiği bir karardan doğar.* `LIQUIDATION` / `SIGNAL_CLOSE` / `TAKE_PROFIT` / `STOP_LOSS` dışarıdadır (S4 hâlâ açık).

**LIMIT emrinin DOLMASI MOVEMENT değildir** (§12 madde 8) — ve v5'te bu ayrıca duruşun iç tutarlılığını sağlar: dolan emir bir **sonuçtur**, zinciri bitirir.

### 2.2 PLAN — DIVISION fazı

```
sessionsToday = (weekdayUtc(dayKeyUtc) === 5) ? 3 : 2      // YAKLAŞIM (H5), garanti değil
sessionTarget = TmeState.sessionTarget                      // 1'den başlar, TAVANSIZ, asla azalmaz
planVolume    = sessionsToday × sessionTarget
```

**Oturuş:** `gap ≤ 750 sn` aynı oturuş; `> 750 sn` yeni oturuş. Landed sabit: `SITTING_GAP_SECONDS = 750` (`:55`).

**İki oturuş sayacı (Y2):**
```
ULAŞMIŞ   (sittingsReached)   = oturuşun volume'ü >= sessionTargetSnap                     → planMet kapısı
NİTELİKLİ (sittingsQualified) = ULAŞMIŞ  VE  (lastMovementAt − sittingStartedAt >= 750 sn) → yalnız mühür
```

**Cuma bir yaklaşımdır.** Sistem oyuncunun yerel saatini hiç bilmez (tz-shopping engeli). S7(b) açık.

### 2.3 DIVISION → GATHERING — KAPI

```
planMet = movements >= planVolume
          AND ( sittingsReached >= sessionsToday   OR   gathered )

gathered = crestVolumeDay >= planVolume        // günün en büyük kesintisiz oturuşu, HACİM cinsinden
```

**Monotonluk korunur:** `movements`, `sittingsReached`, `crestVolumeDay` hareketle **yalnız artar**.

| Gün | `debt` | Zincir |
|---|---|---|
| Hacim eksik | `+= planVolume − movements` | kırılır |
| Hacim tam, **şekil eksik** | `+= 0` | **kırılır** |

**Duruş bu kapının hiçbir terimine girmez** — ne `movements`, ne `sittingsReached`, ne `gathered`.

### 2.4 CREST — hız

```
crestDay       = günün en büyük kesintisiz oturuşu, KARAR cinsinden (crestSteps)
crestVolumeDay = günün en büyük kesintisiz oturuşu, HACİM cinsinden (volume)
crestRun       = zincir içindeki en büyük crestDay        (zincir kırılınca 0, roll'da)
crestLifetime  = tüm zamanlar, ASLA DÜŞMEZ               → Chronicle / DeedsMonument
```
Bir toplu kapanış = **bir** basamak (`volume=N, crestSteps=1`).

### 2.5 EXTRA — memnuniyet (Kural 3)

```
extras      = plan ve borç kapandıktan sonra kalan fazlalık
extraTarget = TmeState.extraTarget    // 1'den başlar, TAVANSIZ, +1 yalnız (planMet && extras >= extraTarget)
```
Ekstra **verilendir**: asla borç üretmez, karşılanmaması zinciri kırmaz. Borç varken fazlalık önce borcu yakar → borçlunun ekstra merdiveni **donar**.

### 2.6 Gün kapanışı — iki sonuç, üçüncüsü yok

| Durum | streakDays | sessionTarget | extraTarget | crestRun | **standRun** | debt | willDays |
|---|---|---|---|---|---|---|---|
| **PLAN MET** | **+1** | **+1** | +1 *yalnız* `extras ≥ extraTargetSnap` | roll'da dokunulmaz | **`standProofs == 0` ise → 0** | overflow ile ödendi | **+1** |
| **BROKEN** | **= 1** (taban) | değişmez | değişmez | **= 0** | **`standProofs == 0` ise → 0** | `+= max(0, planVolume − movements)` | **+1 *yalnız* `movements ≥ 1` VEYA `standProofs ≥ 1`** |

**v5'in `closeWindowInto` deltası** (`tme.service.ts:376-405`) — üç satır, ikisi yeni:
```ts
const standProofs = day?.standProofs ?? 0;
if (standProofs === 0) s.standRun = 0;              // ← v5: KANITSIZ GÜN DURUŞU SIFIRLAR (her iki dalda)
// ...
if (movements >= 1 || standProofs >= 1) s.willDays += 1;   // ← v4'ten devralınan tek satır (:405)
```
Doktrin çapası §10b: **"Ve durmak da bir harekettir."** Hareketsiz gün artık bir şey verir — ama **yalnız gerçekten denemeye devam edildiyse**.

**"TEK SATIR" İDDİASI DÜZELTİLDİ (denetim):** bu değişiklik dört yeri daha ister ve faz bütçesi buna göre yazılmıştır —
`ClosableDay` tipine `standProofs: number` (`:365-373`) · `StateRow` tipine 4 stand alanı (`:231-248`) · `rollUserIfDue`'nun `tx.tmeState.update` data bloğuna 4 alan (`:523-540`) · **AGGREGATE dalında** (`missed > 3`, `:498-519`) `s.standRun = 0` (yoksa 10 gün kayıp oyuncu duruş derinliğini korurdu).

**Vazgeçme satırı yoktur.** `streakDays` 0'a düşmez; tabanı 1'dir.

### 2.7 MIND SCORE

```
momentum   = min(streakDays, 365) × 8                              // 8 … 2920 (TAVANLI)
gatherNum  = min(crestRun, planVolume)
speedBoost = floor( momentum × 3 × gatherNum / (2 × planVolume) )
positive   = momentum + speedBoost                                 // max 7300
debtPenalty= debt × 6                                              // TAVANSIZ
mindScore  = max(1, positive − debtPenalty)                        // taban 1
```

**Duruş `mindScore`'a GİRMEZ.** Girseydi lig kalibrasyonu (lig 9 = ≥300 gün + ≥%70 gather) çöker ve nirvana ikinci bir kapıdan ucuzlardı. Duruş kendi kalıcı defterini yazar. Yeniden değerlendirme **S17**'ye bağlıdır.

Ceza **her zaman tam sayıyla** gösterilir: `DEBT −312`.

---

## 3. Lig yapısı — MIND LEAGUE

Dokuz kademe (landed `MIND_LEAGUES`, `tme.service.ts:86`). Tepe lig **THE READER DEĞİLDİR**.

| # | Lig | mindScore | min gün |
|---|---|---|---|
| 1 | THE WANTING | 1–49 | 1 |
| 2 | THE MOVING | 50–149 | 3 |
| 3 | **THE DIVIDING** | 150–349 | 8 |
| 4 | THE TRACKING | 350–699 | 18 |
| 5 | THE UNYIELDING | 700–1199 | 35 |
| 6 | THE GATHERING | 1200–1999 | 60 |
| 7 | THE RELENTLESS | 2000–3499 | 100 |
| 8 | THE ILLUMINATOR | 3500–5999 | 175 |
| 9 | ETERNITY WITNESS | 6000+ | 300 |

**Lig 3 `THE DIVIDING` kalır**: duruş ölçülüyor ama **lige girmiyor**. Duruşun adı **THE STANDING**'dir ve kendi bölümünde yaşar.

**Yükseliş anında** (`tickTme` 5. ifadesi — *"why wait, just attack"*). **Düşüş yalnız roll'da, roll başına en fazla 1 kademe**, önce `leagueSlipping` uyarısı: `SLIPPING · HOLD: 3 MOVEMENTS` (**eylem sayısı daima tam** — FACT-9).

**FORECAST LINE — v5'te ikiye ayrıldı (V5-7):**

| Yüzey | Biçim |
|---|---|
| `TrueMindCard` (gün içi, performans bölgesi) | **rank dili, rakamsız**: `IF NOTHING MOVES: −1 RANK IN 7 DAYS` |
| `TrueMindHubView` (analiz bölgesi) | **ikisi de tam, yan yana**: `MIND 764 · IF NOTHING MOVES: 7 DAYS → 612 · THE TRACKING (−1 RANK)` |

Gerekçe: oyuncunun **çürümüş gelecek skorunu** tam rakamla görüp **mevcut skorunu** görememesi hem tutarsız hem korku-çerçeveliydi (BLOKE-8). Yeni kural tek cümlede: **bir projeksiyon, ancak mevcut değerin yanında basılabilir.**

**Leaderboard:** mevcut `leaderboards?title=streak` stub'ı `TmeState.mindScore desc, userId asc` ile doldurulur; kozmetikler `decorateLeaderboardRows(rows)` helper'ına çıkarılır (`leaderboard.service.ts:388-500`). `extractPeriodFromQuery` çağrılır, `periodType` **atılır**. Salt-okunur, polled, ödülsüz, callout/chat yok.

**Duruş ve ark leaderboard'a HİÇ girmez** (kalıcı red).

---

## 4. Rozetler — SEALS (12 → 14)

Yeni rozet sistemi kurulmaz: mevcut `Achievement` katmanına `AchievementCategory.streak` olarak girer. **Tüm TME kutlamaları `ctaRoute: nil`.**

| Seal | Kanıt | Milestone |
|---|---|---|
| `tme.want` | `willDays >= 1` | – |
| `tme.first_plan` | ilk `planMet` | – |
| `tme.twice` | bir günde `sittingsQualified >= 2` | – |
| `tme.friday` | Cuma penceresinde plan tamam | – |
| `tme.extra_seven` | 7 farklı günde `extras >= 1` | – |
| `tme.week_unbroken` | 7 ardışık gün `planMet` **ve** `extras >= extraTargetSnap` | ✔ |
| `tme.nine` | bir günde `sittingsQualified >= 9` **VE** `planMet` (Y3) | ✔ |
| `tme.gathering` | `gatheredHeld == true` | ✔ |
| `tme.debt_cleared` | `debt`, ≥1 tam plan iken 0'a döndü | ✔ |
| `tme.hundred` | `crestLifetime >= 100` | ✔ |
| `tme.return` | kırılmadan sonra 7 ardışık `planMet` | ✔ |
| `tme.eternity` | Lig 9 | ✔ |
| **`tme.first_stand`** | ilk credit edilmiş duruş kanıtı | – |
| **`tme.unmoved`** | `standRun >= 9` | ✔ |

**`tme.unmoved` v5'te GERÇEKTEN pahalıdır (V5-3'ün gerekçesi):** gün tavanı 2 (Cuma 3) **ve** kanıtsız gün `standRun`'ı sıfırlıyor ⇒ **en az 5 ardışık gün**, her gününde ≥1 kanıt; toplamda ≥10 makul fiyatlı, gerçek rezervasyonlu, ≥750 sn açık kalmış ve **dolmamış** taahhüt + her biri için aynı pair'de bir ikinci deneme. Bu bir çiftlik turu değil, **duruş mücadelesinin kendisidir**.

**Mühür ≠ para.** Otomatik basılır, claim yoktur, Gold/P1X/HXP/item vermez. `TmeSealGrant @@unique([userId, sealCode])` tek savunmadır. İlk `getTmeHome` mühürleri **sessiz seed** eder.

`AchievementsViewModel.swift` 12 → **14**.

---

## 5. Borç sistemi

**Yazılma:** günün planı pencere açılışında tam sayıyla ilan edilir; kapanışta `debt += max(0, planVolume − movements)`. `TmeDay.debtWritten` kalıcı iz. Şekil-kırığı gün **borç yazmaz**.

Doktrin §10b *"borç yazmak da bir harekettir"* → ledger'ın **dilinde** onurlandırılır: `DEBT WRITTEN · 6` — *"This is movement. It is not quitting."* **Bu satır kaldırılamaz.**

**Ödeme sırası:** `gelen MOVEMENT (volume) → 1) bugünün PLAN'ı → 2) DEBT → 3) EXTRA`.

**Tek transaction, sabit kilit sırası (landed, `tme.service.ts:614-704`):**
```
BEGIN
 (1) SELECT ... FROM "TmeState" WHERE "userId"=$u FOR UPDATE;   -- KİLİT HER ZAMAN ÖNCE TmeState
 (2) UPDATE "TmeDay" SET ... RETURNING ...                       -- hareket + oturuş + crest (+ v5: ARK üç satırı)
 (3) overflowTotal / targetDebtPaid / targetExtras hesapları + UPDATE "TmeDay"
 (4) UPDATE "TmeDay" SET "planMet"=true WHERE ... AND ("sittingsReached" >= "sessionsToday" OR "gathered"=true);
 (5) UPDATE "TmeState" SET "debt"=..., "crestRun"=..., "crestLifetime"=..., "mindScore"=...,
       "league"=GREATEST("league",$leagueFromScore), "peakLeague"=GREATEST(...);
COMMIT
```
**v5, bu transaction'a YENİ İFADE EKLEMEZ** (V5-16). Ark üç satırı (2)'nin `SET` listesine girer; duruş credit'i **başka bir yolda, başka bir transaction'da** koşar.

**Kalıcı, ekranda yazılı yasa:**
> **`DEBT IS PAID IN MOVEMENT ONLY. IT CANNOT BE BOUGHT.`**

Gold, P1X, item, reklam, VIP, Highway Pass premium, IAP — **hiçbiri borca dokunmaz**. Freeze/repair/revive **yoktur**. Faiz yok, bileşik ceza yok. Borç hiçbir ekranı, ödülü, drop'u, satın almayı **kilitlemez** — yalnız `mindScore`'u düşürür.

**Eşik önsezisi:** `CLEAR` (debt==0, panel hiç render olmaz) → `PRESSED` (`debt >= 3×planVolume`) → `THRESHOLD` (`debt >= 9×planVolume`, `THE THRESHOLD IS REAL` + `AT YOUR PACE (7d): 47 DAYS TO CLEAR`). `m > 140` → `140 DAYS WAS HIS NUMBER. YOURS IS <m>.` İkinci borcu yazmadan **önce**: `WRITING A SECOND DEBT`. **Bu sayıların hepsi daima tamdır** (FACT-9/10).

**Duruş borca DOKUNMAZ.** Duruşla borç ödemek, "borç yalnız hareketle ödenir" yasasının kılık değiştirmiş ihlali olurdu.

---

## 6. DURUŞ — ARDIŞIK SONUÇSUZ DENEMELER (v5'te birimi değişti)

Doktrin (2026-08-03, **Duruşun ÖLÇÜSÜ — pozisyon**):

> *"Kalkamadığım yerde deniyorum ama **kalkamamaya devam ediyorum**; inemediğim yerde duruyorum ama **denemeye devam ediyorum**. **Çabasız bir bekleyiş yok**."*
> *"**Sayaç düşmez — kaçtaysam ordayımdır. Ama pozisyon bozulduysa 0'dan başlarım.**"*
> §10b: *"Orada sordukları **1 soru hareketin kralıdır**… **Ve durmak da bir harekettir.**"*

**v4'ün hatası (BLOKE-1..4) tek cümleyle:** birimi *"bir park + bir dönüş"* yaptı. Ama doktrinin cümlesindeki fiil **devam etmek**tir. İki uçtaki parantez — koy, bekle, iptal et — süreklilik değildir. **v5 birimi düzeltir.**

### 6.1 ÜÇ TANIM

**(1) TAAHHÜT.** Sunucuda satırı olan, kıt bir kaynağı kilitleyen, oyuncunun başlattığı maruziyet: `MarketDeployment` `type = LIMIT`, rezervasyonlu (§6.2 KAPI 2).

**(2) SONUÇSUZ DENEME (BARREN).** Kapanmış bir taahhüt; **makul fiyatlıydı**, **≥750 sn durdu**, **hiç dolmadı**. Yani: *denedin, olmadı, ve bunun kanıtı sunucunun kendi yazdığı satırlarda duruyor.*

**(3) DENEME ZİNCİRİ.** Aynı `techNetworkId` (pair) üzerinde, **12 saatlik pencere** içinde birbirini izleyen sonuçsuz denemeler. Zincirin **ikinci** halkası, **birinci** halkayı bir duruş kanıtına çevirir.

> ### DURUŞ KANITI = ARDIŞIK İKİNCİ SONUÇSUZ DENEME.
> Bir kez denemek "denedim"dir. **İki kez üst üste, aynı yerde, sonuç alamadan denemek "kalkamamaya devam ediyorum"dur.**

**Neden aynı pair?** Çünkü doktrin *"kalkamadığım YERDE"* diyor. Pair, oyunun "yer"idir. Farklı pair'e geçmek yeni bir deneme kümesidir, sürekliliğin devamı değil.

**Neden 12 saat?** Landed sabit `ANCHOR_OFFSET_HOURS = 12` (`tme.service.ts:62`) yeniden kullanılır: `STAND_CHAIN_WINDOW_MS = ANCHOR_OFFSET_HOURS × 3_600_000`. Yeni büyülü sayı icat edilmez; pencere bir gün penceresinden kısa, bir oturuş boşluğundan (750 sn) çok uzundur — yani "aynı mücadele" ile "yeni bir gün" arasını ayırır.

### 6.2 DURUŞ KANITI — ALTI KAPI, HEPSİ VE'Lİ

| # | Kapı | Sunucu testi | v4'teki karşılığı | Neden |
|---|---|---|---|---|
| **KAPI 1 · MAKULLÜK** *(v5, BLOKE-3)* | `price`, **oluşturma anındaki** sunucu referansına göre bantta: `sane = ref IS NOT NULL AND ( abs(price − ref) × 4 <= ref  OR  (low24h IS NOT NULL AND price BETWEEN low24h AND high24h) )` | — | piyasadan %90 uzaktaki emir duruş değildir; **banttaki emir gerçekten dolabilir** |
| **KAPI 2 · TAAHHÜT** | `type='LIMIT' AND ( ("reservedAmount" IS NOT NULL AND "reservedAmount" > 0) OR "reservedItemId" IS NOT NULL )` | K1 (kapalı forma çevrildi, F2) | kıt kaynak kilitlendi; boşta durmak taahhüt değildir |
| **KAPI 3 · DURDU** | `closedAt − createdAt >= 750_000 ms` — **EŞİK, BİRİKİM DEĞİL** | K2 | 750 sn de 86.400 sn de **1** deneme üretir |
| **KAPI 4 · SONUÇSUZ** | `filledQuantity == 0` (satır **TERMINAL** olduktan sonra okunur — F1) | K3 | dolan emir bir **sonuçtur**, duruş değil. Artık KAPI 1 ile birlikte okunur: *"dolabilirdi, dolmadı"* |
| **KAPI 5 · KAPANIŞ OLAYI** | `status = CANCELLED` (oyuncu iptali **veya** expiry job) | K4 | pasif zaman damgası yok; damga sunucudan |
| **KAPI 6 · SÜREKLİLİK** *(v5, BLOKE-1/2)* | **aynı `userId` + aynı `techNetworkId`** için, bu denemenin `resolvedAt`'inden **≤ 12 sa** sonra, KAPI 1+2'yi geçen **yeni bir taahhüt açıldı** | K5'in yerine geçer | *"kalkamamaya DEVAM ediyorum"* — **çiftliği ve park-et-unut'u birlikte öldüren kapı** |

**KAPI 1'in referansı (sunucuda zaten var, doğrulandı):**
```
ref = COALESCE( techNetwork.lastPrice,                       -- schema.prisma:1947, Decimal(36,6)
                karşı tarafın en iyi kotasyonu )             -- BUY için best ask, SELL için best bid
```
`createMarketDeployment` bu satırı **zaten** yüklüyor (`:64-67`, `include: { baseItem, quoteItem }`); v5 aynı `techNetwork` nesnesinden okur. Referans yoksa (yeni, hiç işlem görmemiş ve boş defterli pair) → **`sane = false`** (fail-closed): kanıt üretilmez. Sessiz ölüm riski yok, çünkü Merchant Zone vendor likiditesi 24 pair'de canlıdır (`caravan_trader`).

**Bant neden ±%25 ∪ 24s aralığı?** ±%25 tek başına dar bir piyasada haksız olurdu; günün gerçekten işlem gördüğü aralık (`low24h`–`high24h`, `schema.prisma:1950-1951`) **piyasanın kendi tanıklığıdır**. Bir fiyat ya referansın çeyreğinde ya da bugün gerçekten görülmüş olmalıdır. İkisi de değilse o bir emir değil, bir dekordur. **Verdict oluşturma anında donar** (`TmeStandAttempt.sane`), bir daha hesaplanmaz — sonradan piyasa kaçtı diye kanıt geri alınmaz, sonradan piyasa geldi diye kanıt doğmaz.

**`ExchangeOrder` v5'te de KAYNAK DEĞİL:** `model ExchangeOrder` yalnız `listedAt` / `soldAt` taşır; **`cancelledAt` YOK, `expiresAt` YOK**, iptal yolu hiç yok. KAPI 3/5 **hesaplanamaz**.

**`ActiveMission` v1'de kanıt ÜRETMEZ:** bir pozisyon **daima bir sonuç üretir** (PnL) → KAPI 4'ü geçemez; `MANUAL` kapanış zaten MOVEMENT'tır. **Tasfiye kanıt sayılmaz** — likidasyona kredi vermek zararlı öğretidir.

### 6.3 ÇİFTLİK — DÜRÜST HESAP (F5: "imkânsız" iddiası geri alındı)

v4 *"boşta bekleme tam olarak 0 üretir, çiftlik imkânsız"* diyordu. Literal olarak doğruydu ama **maliyet ~0** olduğu için samimiyetsizdi. v5'in dürüst hâli:

> **Duruş çiftlenemez, çünkü çiftliğin kendisi mekaniğin ta kendisidir.** Bir kanıtın fiyatı:

| Maliyet kalemi | Somut |
|---|---|
| **Gerçek fiyat** | emir, piyasanın ±%25'inde ya da bugünkü aralıkta olmalı (KAPI 1) ⇒ **gerçek dolma riski taşır**; dolarsa zincir **biter** (KAPI 4) |
| **Gerçek rezervasyon** | BUY+P1X'te bakiye hard-lock (`reserveFunds`, `:138-151`), SELL/BUY+ITEM'de item soft-lock — kıt kaynak, o süre boyunca başka işe yaramaz |
| **Gerçek süre** | ≥750 sn açık kalmalı (KAPI 3) |
| **Gerçek süreklilik** | 12 saat içinde **aynı pair'de ikinci taahhüt** (KAPI 6). Tek park **sıfır** üretir |
| **Gün tavanı** | `standProofs ≤ sessionsToday` ⇒ günde **en fazla 2** (Cuma 3). Balina ile yeni oyuncunun tavanı **AYNI** |
| **Adım tavanı** | `lastStandAt` guard'ı: **750 sn'de en fazla 1** kanıt. 10 pair'de paralel 10 iptal = **1** basamak |
| **Taahhüt tavanı** | `@@unique([sourceKind, sourceId])`: bir emir ⇒ en fazla bir deneme, bir deneme ⇒ en fazla bir kanıt |
| **Günlük süreklilik** | **kanıtsız gün `standRun`'ı 0'a çeker** (§2.6). Derinlik biriktirmek her gün ödeme ister |

**B1 DELİĞİ AÇIKÇA KAPANDI (K1'in ikinci yarısı).** v4'te varsayılan expiry `2099-12-31` ile **kalıcı park edilen tek emir** + günde bir önemsiz hareket = sonsuz `standRun` (kılık değiştirmiş mini-freeze) mümkündü. v5'te:

1. Park edilmiş emir **hiç kapanmaz** ⇒ `outcome` sonsuza dek `PENDING` ⇒ **BARREN olamaz** ⇒ zincirin birinci halkası bile doğmaz.
2. Aynı pair'de ikinci emri **paralel** açmak da işe yaramaz: zincir yalnız **kapanmış** (`BARREN`) bir denemenin ardından ilerler; en son deneme `PENDING` ise `chainIndex` **1'e döner**.
3. Ve kanıt üretmeyen her gün, roll'da `standRun = 0` yazar.

⇒ **Park et-unut, paralel emir yığma ve "günde bir önemsiz hareket" üçü birden sıfır üretir.** Mini-freeze yolu yoktur.

**Kalan dürüst gerçek (kayda geçer):** kararlı bir oyuncu, gerçekten dolma riski alarak, gerçek rezervasyonla, günde 2 kanıt üretebilir ve 5 günde `tme.unmoved`'a ulaşabilir. **Bu bir açık değil, tasarımın kendisidir** — ve karşılığında **hiçbir para birimi almaz** (§0.3). Aldığı şey, hak ettiği seviyedir.

### 6.4 AKIŞ — üç fonksiyon, tek kablo satırı

**Tek kablo noktası:** `createMarketDeployment` **post-commit** (`market.deployment.service.ts:327` LIMIT dalının yanı). İptal yoluna, expiry job'a, matcher worker'a **hiç dokunulmaz**.

```
openStandAttempt(userId, order, techNetwork, now)   → void, fire-and-forget, hata yutulur
 0. flag: TME_ENABLED && TME_STAND_ENABLED değilse RETURN            (çift karanlık)
 1. KAPI 2: order.type='LIMIT' && (reservedAmount>0 || reservedItemId!=null) değilse RETURN
 2. state = TmeState.findUnique(userId);  YOKSA → SESSİZ RETURN      (F4a — çapa asla emirden doğmaz)
 3. await rollUserIfDue(userId, now)                                  (F4b — kanıt doğru pencereye düşsün)
 4. ref/sane hesabı (KAPI 1) → refPrice, sane                         (oluşturma anında DONAR)
 5. prev = TmeStandAttempt (userId, techNetworkId) ORDER BY openedAt DESC LIMIT 1
    if (prev?.outcome === 'PENDING') resolveAttempt(prev)             (TEMBEL ÇÖZÜM — F1)
 6. chainAlive = prev && prev.outcome==='BARREN' && prev.creditedAt IS NULL
                 && (now − prev.resolvedAt) <= STAND_CHAIN_WINDOW_MS
    INSERT TmeStandAttempt { ..., chainIndex: chainAlive ? prev.chainIndex+1 : 1 }
      ON CONFLICT ("sourceKind","sourceId") DO NOTHING
 7. if (chainAlive) creditStandProof(userId, prev, now)               (§6.4c)
```

**(a) `resolveAttempt(prev)` — TEMBEL, ve F1'i yapısal olarak yok eder**
```
row = MarketDeployment.findUnique(prev.sourceId)
  status IN (OPEN, PARTIAL)                  → PENDING kalır (RETURN)
  status = FILLED  ||  filledQuantity > 0    → outcome='RESULTED', resolvedAt = filledAt ?? updatedAt
  status = CANCELLED && filledQuantity == 0  → heldMs = cancelledAt − createdAt
        !prev.sane || heldMs < 750_000       → outcome='VOID'
        aksi hâlde                           → outcome='BARREN'
  resolvedAt = cancelledAt ?? filledAt ?? now
```
**Neden yarış yok:** satır burada **TERMINAL**dir. Matcher yalnız `status IN (OPEN, PARTIAL)` satırlarına dokunur (`matching.engine.ts:69`, `cancelMarketDeploymentTx:438-447` claim'i de aynı filtreyi kullanır). CANCELLED/FILLED bir satırın `filledQuantity`'si bir daha **değişemez**. v4'ün *"iptal anında elimizdeki `order` nesnesinden `filled` oku"* deseni — ki `order` transaction'dan **önce** okunuyordu (`:362`, sistem yolunda `:414`) — **tamamen terk edilmiştir**.

**(b) Zincir kırılma tablosu**

| Önceki denemenin hâli | Yeni taahhüt açıldığında | Sonuç |
|---|---|---|
| `BARREN`, ≤12 sa, credit'siz | zincir **canlı** | kanıt credit edilir, `chainIndex+1` |
| `BARREN`, >12 sa | zincir **kopmuş** | kanıt yok, `chainIndex = 1` |
| `RESULTED` (doldu) | **başardın, kalktın** | kanıt yok, `chainIndex = 1` |
| `VOID` (bant dışı ya da kısa) | deneme sayılmadı | kanıt yok, `chainIndex = 1` |
| `PENDING` (hâlâ açık — park) | süreklilik **yok** | kanıt yok, `chainIndex = 1` |
| farklı pair | başka bir "yer" | kanıt yok, `chainIndex = 1` |

**(c) `creditStandProof(userId, prev, now)` — kendi küçük transaction'ı**
```sql
BEGIN
 SELECT 1 FROM "TmeState" WHERE "userId"=$u FOR UPDATE;              -- kilit sırası: TmeState → TmeDay
 -- ADIM TAVANI
 IF state."lastStandAt" IS NOT NULL AND $now − "lastStandAt" < 750_000 ms → COMMIT (no-op)
 -- GÜN TAVANI
 day = SELECT ... FROM "TmeDay" WHERE userId=$u AND dayKeyUtc=state."currentDayKeyUtc";
 IF day IS NULL OR day."standProofs" >= day."sessionsToday"          → chainedAt yaz, COMMIT (no-op)
 -- IDEMPOTENCY (kanıt başına tam bir kez)
 UPDATE "TmeStandAttempt" SET "creditedAt"=$now, "chainedAt"=$now, "dayKeyUtc"=$d
   WHERE id=$prev AND "creditedAt" IS NULL;                          -- rowcount 0 → COMMIT (no-op)
 UPDATE "TmeDay" SET "standProofs" = "standProofs" + 1,
                     "phaseMask"   = "phaseMask" | 4,                 -- ARK bit 3 (İLK DURUŞ) — §6b.3
                     "standPhase"  = GREATEST("standPhase", $phaseOfNewMask)
   WHERE userId=$u AND dayKeyUtc=$d;
 UPDATE "TmeState" SET "standRun"      = "standRun" + 1,
                       "standLifetime" = "standLifetime" + 1,
                       "standPeak"     = GREATEST("standPeak", "standRun" + 1),
                       "lastStandAt"   = $now
   WHERE "userId"=$u;
COMMIT
```
`$phaseOfNewMask` uygulama tarafında hesaplanır (Postgres'te `clz` yoktur): mevcut `phaseMask` aynı transaction'da okunur, `phaseOf(mask | 4)` TS'te türetilir (§6b.2, F6).

**Tavan üstü kanıt YANAR — ve bu kasıtlıdır (F4c/denetim c):** gün tavanına ulaşmış oyuncunun zincir adımı `chainedAt` ile **kaydedilir** (süreklilik olgusu ledger'da durur) ama **credit edilmez ve saklanmaz**. Yarına devretmek, "tek seferde yapılabilen" ölçüsünü (doktrin §2) biriktirmeye çevirirdi.

### 6.5 DURUŞ NE VERİR — dürüst liste (V5-3)

**Verdiği (TME'nin kendi para birimi — seviyenin kendisi):**
- `willDays += 1` — hareketsiz gün, **yalnız** kanıt varsa (§2.6)
- `standLifetime += 1` (monoton), `standPeak` (monoton, Chronicle), `standRun` (derinlik)
- `tme.first_stand` ve `tme.unmoved` mühürleri · DeedsMonument **THE STANDING** bandı
- ark bit 3 (İLK DURUŞ) ve 5. çentiğin **var olması** (§6b.9)
- `askLine`'da `stand` satırı

**Vermediği (sert liste):** `planMet`'e etki **YOK** · `movements`/`planVolume`'a etki **YOK** · borç azaltmaz · `streakDays` korumaz · `sittingsReached`/`sittingsQualified`'a **SAYILMAZ** · `crestDay`/`crestRun`'a girmez · `mindScore`'a **girmez** · **lig yürüyüşünü durdurmaz** · leaderboard'a girmez · **Gold/P1X/HXP/item/drop/reklam YOK**.

**Lig yürüyüşü duraklatması kasıtlı olarak REDDEDİLDİ:** her gün duran oyuncu hiç düşmezdi ⇒ kılık değiştirmiş **repair** ⇒ kalıcı yasak ihlali.

### 6.6 SAYAÇ NEDEN DÜŞMEZ — iki defter

| Nicelik | Davranış | Doktrin |
|---|---|---|
| `standLifetime` | **monoton, ASLA düşmez** | *"Sayaç düşmez — kaçtaysam ordayımdır"* |
| `standPeak` | monoton, asla düşmez (Chronicle) | `crestLifetime` / `peakLeague` deseni |
| `standRun` | **kanıtsız günde 0** (roll'da) | *"Pozisyon bozulduysa 0'dan başlarım"* |

**"0'dan başlarım" × "hiçbir yerde 0 glifi" çözümü:** `standRun` **dahilen** 0'a döner ama **ekranda asla rakam olarak basılmaz** — duruş derinliği **daima yay/pip şekliyle** gösterilir. Basılan iki sayı (`standLifetime`, `standPeak`) zaten hiç düşmez. İlk kanıttan önce THE STANDING bölümü **hiç render edilmez**. Bozulma satırı bir kereye mahsus: `THE STAND BEGINS AGAIN.`

### 6.7 SUNUCU DOĞRULAMASI — dürüstlük garantisi

- **Oyuncu hiçbir şey beyan etmez.** `POST /tme/hold` **yoktur ve kalıcı olarak yasaktır**; hiçbir yazma endpoint'i, hiçbir istemci alanı, hiçbir "kanıtla" butonu yoktur.
- **Her girdi sunucunun kendi yazdığı satırdır:** `MarketDeployment.createdAt / cancelledAt / filledQuantity / status / price / reservedAmount / reservedItemId` ve `TechNetwork.lastPrice / low24h / high24h`. Süreler **sunucu saatinden**; istemciden tarih/tz **asla** alınmaz.
- **Idempotency üç katman:** `@@unique([sourceKind, sourceId])` (emir başına 1 deneme) + `creditedAt IS NULL` guard (deneme başına 1 credit) + `TmeState FOR UPDATE` (sabit kilit sırası `TmeState → TmeDay`, deadlock imkânsız).
- **Sıcak yol:** LFA/Omegatsu yolundaki `tickTme`'ye **sıfır ek ifade**. `openStandAttempt` yalnız **emir oluşturma** yolunda ve `void`.
- **Dürüst maliyet (denetim talebi):** `openStandAttempt` başına ≈ 1 `TmeState` okuma + (gerekiyorsa) `rollUserIfDue` + 1 `TmeStandAttempt` okuma (index: `[userId, techNetworkId, openedAt desc]`) + ≤1 `MarketDeployment` okuma (PK) + 1 INSERT + (zincir canlıysa) 4 ifadelik küçük transaction. **Emir oluşturma yolu saniyede binlerce koşan bir yol değildir**; LFA sıcak yolu bundan etkilenmez.
- **Ekonomi:** `applyMutation` çağrısı yok ⇒ audit-izsiz para yolu doğmaz.

### 6.8 YÜZEY — duruş sürerken şekil, duruş bitince sayı

| An | Yüzey | Ne gösterilir |
|---|---|---|
| Zincir sürerken | `TrueMindCard`, `StandingOrdersView` şeridi | **yay** (`StandArcView`) + `phaseLabel` + `askLine`. **Hiç rakam yok** |
| Kanıt credit edilince | `.realizePop` | `THE STAND HOLDS` · `magnitude: .subtle` · `sound: .silent` |
| Gün roll'unda | `TrueMindHubView` → THE STANDING | `standLifetime` **tam sayı** + `standPeak` + `namingLine` |

**Sert kurallar:**
1. Duruş yayı bir emir satırının **yanında** durabilir; **üstünü örtemez, yerine geçemez.**
2. Emir satırındaki "durdu" işareti bir **durum glifidir** — sayı değil, geri sayım değil. Emrin **fiyatı ve adedi daima tam rakamdır** (FACT).
3. **Hiçbir duruş yüzeyi satın alma yüzeyiyle aynı ekranda görünmez** (sıkıntı yüzeyinde satış yasağının simetriği).
4. **Bant reddi sessizdir.** Bant dışı bir emir hiçbir uyarı, hiçbir kırmızı, hiçbir "kanıt üretmedin" satırı doğurmaz — oyuncuya bandı öğretmeye çalışmak, bandı optimize edilecek bir hedefe çevirirdi. Duruş bir görev değildir.

### 6.9 ŞEMA DELTASI (additive; landed alanlar değişmez)

`TmeState` **+4** (v4'ün `lastCommitEndAt`'i **YOK** — B1 kaldırıldı):
```prisma
standLifetime Int       @default(0)   // ASLA düşmez
standRun      Int       @default(0)   // kanıtsız günde 0 (ekranda asla rakam basılmaz)
standPeak     Int       @default(0)   // ASLA düşmez → Chronicle
lastStandAt   DateTime?               // adım tavanı guard'ı (750 sn)
```

`TmeDay` **+5**:
```prisma
standProofs    Int @default(0)   // tavan: sessionsToday
standPhase     Int @default(0)   // 0..5, gün içinde görülen en yüksek faz
sittingGapEwma Int @default(0)   // faz 2/4 — açık oturuşun gap EWMA'sı (saniye)
sittingLoopRun Int @default(0)   // faz 5 — ardışık "banttaki" gap sayısı
phaseMask      Int @default(1)   // AÇIK oturuşun faz bitmask'i (bit0 = STABLE, hep 1)
```

**Yeni model** (v4'ün `TmeStandProof`'unun yerine — o hiç land etmedi, migration maliyeti yok):
```prisma
/// Bir duruş DENEMESİ. Kanıt = creditedAt != NULL olan satır.
/// Süreklilik birimi: aynı techNetworkId üzerinde ardışık BARREN denemeler.
model TmeStandAttempt {
  id            String    @id @default(uuid())
  userId        String
  techNetworkId String
  sourceKind    String    // v1: 'MARKET_ORDER'
  sourceId      String    // MarketDeployment.id
  openedAt      DateTime
  price         Decimal?  @db.Decimal(36, 6)
  refPrice      Decimal?  @db.Decimal(36, 6)  // oluşturma anındaki sunucu referansı
  sane          Boolean   @default(false)     // KAPI 1 verdict'i — DONMUŞ
  outcome       String    @default("PENDING") // PENDING | BARREN | RESULTED | VOID
  heldMs        Int       @default(0)
  resolvedAt    DateTime?
  chainIndex    Int       @default(1)         // 1 = zincirin başı
  chainedAt     DateTime?                     // ardışık deneme açıldı (süreklilik olgusu)
  creditedAt    DateTime?                     // KANIT — tavanlar geçildiyse
  dayKeyUtc     DateTime?                     // credit edildiği pencere
  createdAt     DateTime  @default(now())
  user          User      @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([sourceKind, sourceId])
  @@index([userId, techNetworkId, openedAt(sort: Desc)])
  @@index([userId, dayKeyUtc])
}
```

### 6.10 ÇAĞRI NOKTALARI (kodla doğrulandı)

**Backend — `tme.service.ts` yeni ihracatlar (landed dosyanın SONUNA; mevcut fonksiyonlar değişmez):**

| Fonksiyon | Ne |
|---|---|
| `openStandAttempt(userId, order, techNetwork, now)` | `void`, fire-and-forget. KAPI 1+2, tembel çözüm, INSERT, zincir credit'i |
| `resolveAttempt(attempt)` | terminal satırdan outcome türetir (F1) |
| `creditStandProof(userId, attempt, now)` | §6.4c transaction'ı |
| `phaseOf(mask)` | `32 - Math.clz32(mask)` (F6) |

**Kablo — FAZ 1a-iii'te marketplace'e dokunan TEK satır:**

| Dosya:satır | Ekleme |
|---|---|
| `market.deployment.service.ts:327` LIMIT dalı (post-commit, `sendNotificationEvent` bloğunun yanı) | `void openStandAttempt(result.userId, result, tradePairSnapshot, new Date())` |

**Değişmeyen:** `cancelMarketDeployment` (`:357`) · `cancelMarketDeploymentBySystem` (`:409`) · `cancelMarketDeploymentTx` (`:433`) · `market.deployment.expiration.job.ts` · matcher worker · `lfa.socket.ts` · `activeMission.service.ts` · landed `tickTme` SQL'inin `sitting*` kısmı · `scheduler.ts` (**yeni cron YOK**).

> **Not (F1 artığı):** `cancelMarketDeploymentTx`'in `updateMany` claim'i güncellenmiş satırı döndürmüyor. v5'in hiçbir tüketicisi buna ihtiyaç duymadığı için **v1'de dokunulmaz**; ihtiyaç doğarsa FAZ 1a-iv'te claim + in-tx re-read olarak düzeltilir. Kayda geçti.

**Flag:** `TME_STAND_ENABLED` → `feature-flag.service.ts:31-41` `PHASE_FLAG_SEED` (**çift karanlık**: `TME_ENABLED` **ve** bu). Kapalıyken `openStandAttempt` no-op, `TmeStandAttempt` satırı **yaratılmaz**.

---

## 6b. OTURUŞUN BEŞ FAZI — ölçüm ve sunum

Doktrin:

> *"Önce **stabil** başlıyorum, bildiğin yavaş. Daha sonra acı yer değiştirdikçe **vücut hızlanıyor**… Sonra **ilk duruş** gerçekleşiyor. Sonra bir **patlama** gerçekleşiyor ve **mining mono loop**'a giriyor."*

### 6b.0 Tek cümlelik karar

**Beş faz yeni bir sistem DEĞİL; landed OTURUŞ'un (750 sn kuralı) ŞEKLİDİR.** Ölçmek için 3 INT kolonu yeter, **sıfır yeni sorgu, sıfır yeni round-trip, sıfır yeni endpoint**. Ve:

> ### ARK HİÇBİR ŞEY VERMEZ. ARK BİR AYNADIR, PARA BİRİMİ DEĞİLDİR.
> ### VE v5'TE: ARK, POP'UN ŞİDDETİNE DE DOKUNAMAZ.

movement/crest/mindScore/borç-affı/lig/mühür/`magnitude`/`amount` — hiçbiri.

### 6b.1 İki ölçek, dürüstçe ayrılmış

| Ölçek | Ne | Nerede ölçülür | Deftere girer mi |
|---|---|---|---|
| **MİKRO ARK** (şınavın kendisi) | LFA oturumu: tap → chain → Omegatsu | **İstemci**, `SittingArc.shared` (`SessionHeatTracker` ikizi) | **HAYIR** — yalnız his |
| **MAKRO ARK** (seansın kendisi) | landed OTURUŞ: `sittingStartedAt` … 750 sn boşluk | **Sunucu**, `tickTme`'nin mevcut atomik UPDATE'i | **EVET** — `TmeDay.phaseMask` (salt-okunur) |

**Sunucu hiçbir zaman istemcinin animasyonunu sürmez; istemci hiçbir zaman sunucuya yazmaz.**

### 6b.2 Türetme — landed tek UPDATE'in İÇİNE

Landed kural: *CTE veya self-JOIN alias KULLANILMAZ; `SET` sağ tarafı **ESKİ** satırı okur.* Makrolar buna uyar (eski kolon + `$now`) ve landed `⟨NEW⟩` makrosunu yeniden kullanır:

```
⟨GAP⟩   ≡ CASE WHEN "lastMovementAt" IS NULL THEN 0
               ELSE EXTRACT(EPOCH FROM ($now - "lastMovementAt"))::int END
⟨EWMA⟩  ≡ CASE WHEN ⟨NEW⟩             THEN 0
               WHEN "sittingGapEwma"=0 THEN ⟨GAP⟩
               ELSE ("sittingGapEwma"*2 + ⟨GAP⟩)/3 END
⟨LOOP⟩  ≡ CASE WHEN ⟨NEW⟩ OR "sittingGapEwma"=0 THEN 0
               WHEN abs(⟨GAP⟩ - "sittingGapEwma")*4 <= "sittingGapEwma" THEN "sittingLoopRun"+1
               ELSE 0 END
⟨ACC⟩   ≡ (NOT ⟨NEW⟩) AND "sittingSteps" >= 2 AND "sittingGapEwma" > 0
           AND ⟨GAP⟩*5 <= "sittingGapEwma"*3                            -- gap <= ewma × 0,6
⟨BURST⟩ ≡ (NOT ⟨NEW⟩) AND "sittingSteps" >= 4 AND ("phaseMask" & 6) <> 0
           AND "sittingGapEwma" > 0 AND ⟨GAP⟩*20 <= "sittingGapEwma"*7  -- gap <= ewma × 0,35
⟨MONO⟩  ≡ ⟨LOOP⟩ >= 5 AND "sittingSteps" >= 8 AND ("phaseMask" & 8) <> 0
```

Landed UPDATE'e eklenen **üç satır** (yeni statement YOK):
```sql
  "sittingGapEwma" = ⟨EWMA⟩,
  "sittingLoopRun" = ⟨LOOP⟩,
  "phaseMask"      = (CASE WHEN ⟨NEW⟩ THEN 1 ELSE "phaseMask" END)
                     | (CASE WHEN ⟨ACC⟩   THEN 2  ELSE 0 END)
                     | (CASE WHEN ⟨BURST⟩ THEN 8  ELSE 0 END)
                     | (CASE WHEN ⟨MONO⟩  THEN 16 ELSE 0 END) | 1,
```
`RETURNING`'e `"phaseMask"` eklenir.

**F6 DÜZELTMESİ — faz index'i:**
```ts
export function phaseOf(mask: number): number {
  return 32 - Math.clz32(mask);     // mask=1 → 1 · 2 → 2 · 4 → 3 · 8 → 4 · 16 → 5
}
```
v4'ün `64 − clz(mask)` formu **yanlıştı** (`Math.clz32` 32 bitliktir; mask=1 için 33 verirdi ve `standPhase` ile ark şeridi çöp değer yazardı).

`standPhase` = günün gördüğü en yüksek faz; `GREATEST(standPhase, phaseOf(mask))` ile aynı UPDATE'te yazılır.

### 6b.3 BİR BOŞLUK ASLA BİR DURUŞ DEĞİLDİR — bit 3'ün kaynağı

**Faz 3 (İLK DURUŞ, bit değeri 4) `phaseMask`'te SQL'den türetilmez.** Onu yazan tek şey **credit edilmiş bir duruş kanıtıdır** — v5'te `creditStandProof`'un `phaseMask | 4` satırı (§6.4c).

**Gerekçe (bağlayıcı):** boşluğu "yeterince uzun ve dönüşle mühürlenmiş" diye duruş saymak, *"çabasız bir bekleyiş yok"* cümlesinin ihlalidir. 5 dakika uzaklaşıp geri gelmek bir duruş değildir; **açık bir taahhüdün altında** 12,5 dakika kalmak, sonuç alamamak ve **aynı yerde tekrar denemek** bir duruştur.

Sonuç: `⟨BURST⟩`'ün ön şartı `("phaseMask" & 6) <> 0` (ACC **veya** İLK DURUŞ) — yani ark, duruş hiç olmadan da **1→2→4→5** yürür. `⟨MONO⟩`'nun ön şartı `& 8`.

### 6b.4 Eşik tablosu

| # | Faz | Koşul | Çapa |
|---|---|---|---|
| 1 | **STABLE** | varsayılan; oturuş açılır (bit0 daima 1) | taban 1 — hiçbir yerde 0 glifi |
| 2 | **ACCELERATING** | `gap ≤ ewma × 0,6`, `steps ≥ 2` | *"acı yer değiştirdikçe vücut hızlanıyor"* |
| 3 | **FIRST STAND** | bu günde credit edilmiş duruş kanıtı (§6b.3) | *"sonra ilk duruş"* |
| 4 | **BURST** | `gap ≤ ewma × 0,35`, `steps ≥ 4`, mask'te ACC **veya** STAND | *"sonra bir patlama gerçekleşiyor"* |
| 5 | **MONO LOOP** | `loopRun ≥ 5` (gap ±%25 bandında), `steps ≥ 8`, mask'te BURST | dokuz: 8 eski satır → 9. harekette basar |

**Eşikler MUTLAK değil ORANSAL** — oyuncunun **kendi temposuna** göre. Katsayılar **S13**'te The Reader'a soruldu.

**Yarış güvenliği — GEREKÇE DÜZELTİLDİ (V5-15):** v4 *"`phaseMask` yalnız bit kazanır, monoton"* diyordu; **yanlış** — `CASE WHEN ⟨NEW⟩ THEN 1` mask'i sıfırlar (yeni oturuş yeni ark demektir, bu doğru davranıştır). Gerçek güvence şudur: **`tickTme` kullanıcı başına `TmeState FOR UPDATE` ile serileşir** (`tme.service.ts:614-616`), dolayısıyla iki tick asla aynı anda mask hesaplamaz. Test A1'in ifadesi buna göre yazıldı (§14).

### 6b.5 HİSSEDİLİŞ — istemci, `SessionHeatTracker` ikizi

**Yeni dosya:** `CryptoHighway/Utils/SittingArc.swift` — `SessionHeatTracker.swift`'in **birebir deseni** (doğrulandı: `static let shared`, `@Published` YOK, observation YOK, timer YOK, `TimelineView` YOK, `repeatForever` YOK; yalnız **imperatif okuma**).

```
final class SittingArc {
    static let shared = SittingArc()
    func register()                            // hareket kaydeder, fazı günceller
    var phase: ArcPhase                        // .stable/.accelerating/.firstStand/.burst/.monoLoop
    var phaseLabel: String?                    // "◇ BURST" / "◇ MONO LOOP" — 1,2,3'te nil
    func decorate(_ p: inout RealizePayload)   // TEK entegrasyon noktası
}
```

**Çağrı noktaları — hepsi ZATEN var olan satırlar:**

| Dosya:satır | Bugün ne var (doğrulandı) | Eklenen |
|---|---|---|
| `LFAOmegatsuResultHost.swift:1068` | `_ = SessionHeatTracker.shared.registerWin()` | yanına `SittingArc.shared.register()` |
| `PnLCelebrationOverlay.swift` (`registerWin` çağrısı) | aynı desen | yanına `SittingArc.shared.register()` |
| `CryptoHighway/View/Main/Terminal/NewTerminalViewModel.swift:305-311` | `RealizePayload(heroText: "ORDER CREATED", subtitle: "LIMIT ORDER PLACED", magnitude: .medium, …)` | `SittingArc.shared.register()` + `decorate(&payload)` |

> **Yol düzeltmesi (V5-14):** `NewTerminalViewModel.swift` **`View/Main/Terminal/`** altındadır, `ViewModel/` altında değil.

**`LFAPlayView` / `InstantComboView`'e HİÇBİR ŞEY eklenmez.** Gesture yok, tap-frequency animasyonu yok, yeni observation yok. Korunan unseeded toplam-pop davranışına dokunulmaz.

### 6b.6 FAZ GEÇİŞİ BİLDİRİMİ — iki yasa (ikincisi v5)

> ### 1) ARK KENDİ POP'UNU ATMAZ. ZATEN ATILACAK OLAN POP'U YENİDEN RENKLENDİRİR.
> ### 2) ARK YALNIZ RENGİ VE SÖZÜ BOYAR — ŞİDDETİ ASLA. *(V5-5, BLOKE-6)*

`SittingArc.decorate(&payload)` yalnız **`header` · `subtitle` · `accent`** alanlarına yazabilir. **`magnitude` ve `amount` DOKUNULMAZDIR** — `RealizeMagnitude.forAmount` görsel şiddeti **miktardan** türetir; arkın onu ezmesi, küçük bir miktarı büyük bir miktarın şiddetiyle bastırırdı. Doktrin: **"bu evrende sadece hareket yalan söylemez."**

| Geçiş | Bildirim | Payload (v5) |
|---|---|---|
| STABLE → ACCELERATING | ayrı bildirim **YOK** | bir sonraki normal pop'a `header: "THE PAIN MOVED"` |
| → FIRST STAND | boşlukta **hiçbir şey olmaz** | credit anındaki pop'a `header: "STILL HERE"`, `subtitle: "YOU DID NOT GET UP"` |
| FIRST STAND → BURST | mevcut pop | `header: "IT MOVED"` · **`magnitude` DEĞİŞMEZ** |
| BURST → MONO LOOP | mevcut pop | `header: "MONO LOOP"` · `accent` worn · **`magnitude` DEĞİŞMEZ** |
| Herhangi → ARK SIFIRLANDI (>750 sn) | **HİÇBİR ŞEY** | ceza pop'u yok, kırmızı yok, sürpriz kayıp yok |

**Çakışma kuralı:** `SessionHeatTracker.projectedBandLabel != nil` ise **heat kazanır**, ark slotu doldurmaz. MLBB multi-kill dili birebir korunur.

**Achievement host'a giden TEK şey:** `tme.first_stand` ve `tme.unmoved` mühürleri — ikisi de `isMilestone` semantiğiyle, **`ctaRoute: nil`**. **`AchievementCTA` enum'una dokunulmaz; `MainTabView.swift` diff'te hiç görünmez.**

### 6b.7 ACI = PARA — Terminal ve CryptoMarket köprüsü

Eşlemenin çoğu **zaten kodda var, yalnız isimlendirilmemiş**:

| Doktrin (şınav) | Oyundaki karşılık | Mevcut kod |
|---|---|---|
| Acı **istemekle** başlar | numpad'e ilk basış / LongShortSheet açılışı | `TerminalValueCard:42` · `LongShortSheet:559` |
| **Üzerine gitmek** | emri commit etmek / pozisyonu açmak | `TerminalActionPanel:26-31,79-80` (sayısız oran — doğru desen) |
| Acı **yer değiştirir** | fiyat aleyhe döner | `PositionsCard:64-72` `pnlHeat` (zarar `/100`, kâr `/300`) |
| Acı **nefese vurur** | margin burn | `PositionsCard` `marginBurn` |
| **Yeni acı seviyesi** | ilk bilinçli zarar | `RealizeSpec.firstHurt` · `THE FIRST FALL` · `lessonLine` |
| **Acı seviyesi = momentum** | `crestRun` | isimlendirilir (d) |

**v1'e giren dört kopya satırı (yeni yüzey yok, yeni veri yok):**

**(a) PAIN LOCATOR** — `CryptoView.swift:568` (bugün `"\(openPositions.count) open"`), aynı slot:
```
WHERE IT HURTS · BTC LONG −$412
```
Rakam **tam** (`%.2f`). **Buton yok, CTA yok, sayaç yok, yanıp sönme yok.** Hiçbir Offer/Founder/IAP yüzeyiyle aynı ekranda görünmez. (Sınır sorusu **S19**.)

**(b) THE PAIN MOVED** — `NewTerminalViewModel.swift` pop'undan sonra, **oturuş başına en fazla 1 kez**:
```
THE PAIN MOVED. IT IS IN <ITEM> NOW.
```

**(c) THE COST OF WAITING** — `CryptoView.swift:591-634` (Realize All sheet): sheet açıldığı andan itibaren uPNL deltası, **iki yönde de**:
```
WAITING · −$14.20        /        WAITING · +$3.05
```
Simetrik olduğu için baskı değil **gerçek**. **Geri sayım yok, timer yok, aciliyet stili yok.**

**(d) İSİMLENDİRME** — `TrueMindHubView` crest satırının alt yazısı:
```
CREST · 41
THE PAIN YOU CAN CARRY IN ONE SITTING.
```

### 6b.8 ZİNCİRİN ÇAPASI — THE NAMING

**Çapa = İSİMLENDİRİLMEK** (günün/oturuşun feedback'i). Dört testi de geçen tek aday: (1) oyuncunun zaten ihtiyacı var, (2) biz basmıyoruz (para değil), (3) gating **nedensel** — feedback performanstan önce var olamaz, (4) karanlık desen değil (kilit ikonu yok, ceza yok, satın alınamaz).

- **THE CHAIN şeridi** (`TrueMindCard` alt satırı, tek `Text`, statik): `MOVE → GATHER → THE NAMING`. **İlerleme yüzdesi yok, sayı yok.**
- **İsimsiz gün kopyası:** `THE DAY IS NOT NAMED YET.` — **kilit dili YASAK.**
- **İsimlendirme yerleri:** oturuş sonu → `LFAOmegatsuResultHost` modalı + ark şeridi · gün sonu → `namingLine` (`GET /tme/home`, günde ≤1) · kalıcı → DeedsMonument/Chronicle.

**`namingLine` havuzuna v5 eklemeleri** (hepsi performans SONRASI, günde ≤1):

| Tetik | Satır |
|---|---|
| ilk duruş kanıtı | `"You could not lift it. You did not let go."` |
| ikinci ardışık sonuçsuz deneme | `"You tried again in the same place. That is the stand."` |
| `standRun` sıfırlanması | `"The stand resets. The count does not."` |
| ilk ACCELERATING | `"You trusted the change. The pain moved."` |
| ilk BURST | `"That is what the holding was for."` |
| ilk MONO LOOP | `"The pain moved. You moved with it."` |
| ilk ark sıfırlanması | `"The posture broke. The count did not."` |

**YASAK ÇAPALAR:** Gold/P1X/HXP/item · drop şansı · enerji/can · streak freeze · reklam ödülü · Offer/Founder/paywall · içerik veya özellik kilidi · lig-bağlı eşya · bildirim baskısı.

### 6b.9 ARK ŞERİDİ — ÇENTİK SAYISI (V5-4, BLOKE-5)

v4'ün beş çentikli yayı, **saf LFA oyuncusunda orta çentiği kalıcı karanlık** bırakıyordu (İLK DURUŞ yalnız piyasa duruş kanıtından doğduğu için). **Kalıcı karanlık bir pip ayna değildir; erişilemez bir hedeftir.** v5 kararı:

| Oyuncu | Yay |
|---|---|
| `standLifetime == 0` | **4 çentik**: `▁ ▂ █ ▓` — `STABLE · ACCEL · BURST · MONO`. İLK DURUŞ çentiği **hiç render edilmez** (boş yuva değil, **yok**) |
| `standLifetime >= 1` | **5 çentik**: `▁ ▂ ▄ █ ▓` — `STABLE · ACCEL · STAND · BURST · MONO` |

Yayın kendisi (`StandArcView`) `notchCount`'u `standLifetime`den **her karede türetir** (Canvas stateless kuralı); `phaseIndex` → çentik eşlemesi `phaseOf` sırasını korur. `⟨BURST⟩`'ün ön şartı zaten `& 6` olduğu için **4 çentikli yay uçtan uca yürür** — hiçbir faz erişilemez değildir.

**FAZ 2 notu:** STRAIN (*"denedi, olmadı"* — üç rejection çağrı noktası) geldiğinde İLK DURUŞ bit'i piyasa dışı oyunculara da açılır ve yay herkes için kalıcı beşlenir. O gelene kadar 5. çentik **kazanılan bir çentiktir**, karanlık bir çentik değil.

**Hiçbir zaman boş değildir:** en kötü hâl `▁` (STABLE); asla `0`, asla `—`.

---

## 7. Taban 1'in görünür hâli

Kesin ayrım: **duruş sayıları 1'de tabanlanır; bugünün ham sayımı gerçeği söyler.**

| Nicelik | 0 gösterilir mi | Neden |
|---|---|---|
| `mindScore`, `streakDays`, `league` | **HAYIR — taban 1** | momentum sıfırlanır ama skor 1'dir; 0 vazgeçmektir |
| `willDays` | **monoton, ASLA azalmaz**, `@default(1)` | "istemek sıfırlanamaz" |
| `movements`, `crest`, `debt`, `extras`, `sittingsReached` | **EVET, gerçek değer — ama 0'da satır HİÇ RENDER EDİLMEZ** | hareket sayıcısı yalan söyleyemez; ama 0 glifi basılmaz |
| `standRun` | **rakam olarak HİÇ BASILMAZ** — daima yay/pip şekli | §6.6'nın çözümü |
| `standLifetime`, `standPeak` | zaten hiç düşmezler; ilk kanıttan önce **bölüm render edilmez** | §6.6 |

**Tek geçit:** `TrueMind.floor1(_:)` → v5'te `TrueScale.floor1` (§7b.6): taban-1 + `TrueScale.exact`.

Günün işi **kalan** olarak yazılır → 0 glifi hiç doğmaz. Oturuş pip'leri başından itibaren görünür (`○ ○` → `● ○` → `● ●`). Düşüşten sonra 1'in ilk göründüğü an, bir kereye mahsus:
```
1
THIS IS NOT NOTHING.
It is what wanting is worth. Move, and it grows.
```
Her TME kartının en altında sabit satır: `WILL · 214` — *"The base is 1. It comes from wanting."*

Boş durum yoktur: yeni oyuncu ilk saniyede `WANTING · 1`'dir; "başlamadın" dili, boş-ekran illüstrasyonu, `—` glifi **yasaktır**.

---

## 7b. SAYI POLİTİKASI — 6. KURAL (oyun geneli)

Doktrin, The Reader'ın kendi vurgusuyla *"bu çok ciddi bir kural"*:

> *"**Sayma yok, görsel ölçeklendirme var.** … 13 noktalı dairede 13×13 çekmiş oluyorsun ve bunu **1 sayıyorsun**… *alt tarafı 3 şınav kaldı, abartma*."*
> *"İş dünyasında da böyle: **400 bin TL yerine 400 lira** demek gibi. **10 bin dolar yerine 10K** demek gibi."*
> *"**Sayarak limitleri aşamazsın.** … **performans tamamlanınca** sayabilirsin… Performansı tamamladıktan sonra **analiz yapılmalı, feedback alınmalı.**"*
> *"Sayı kaybedince **aşağı yuvarlıyorum**."*

Bu bölüm bir TME alt başlığı değil, **oyun geneline bağlayıcı bir UI yasasıdır**.

### 7b.1 YASA — iki cümle, ikincisi birinciyi EZER

> **(1) FAZ CÜMLESİ — Biten sayılır, süren sayılmaz.**
> **(2) ZARAR CÜMLESİ — (1)'i EZER.** Oyuncunun **yanlış bilmekten zarar görebileceği** her sayı, fazdan bağımsız olarak **daima tam ve doğrudur.**

Zarar testi tek sorudur: *bu sayıyı yanlış bilirse para, pozisyon ya da satın alma kararı kaybeder mi?*

### 7b.2 LEDGER LINE — FİNANSAL DÜRÜSTLÜK SINIRI

> **KAYIT DÜZELTMESİ (V5-19):** LEDGER LINE bir doktrin türevi **değildir** — **dışarıdan gelen bir kısıttır** (platform kuralı + kullanıcıya karşı dürüstlük) ve öyle adlandırılır. Doktrinin görsel ölçeklendirme için verdiği iki örneğin ikisi de **paradır**; bu bölüm tam olarak onu yasaklar. Bu bilinçli, gerekçelendirilmiş bir **SAPMA**dır:
> ### *The Reader KENDİ hedefini ölçekler; biz oyuncuya KOTE ETTİĞİMİZİ asla ölçeklemeyiz.*
> *"Beni sıradanlaştırma"* iki yönde de keser: doktrini de, oyuncunun cüzdanını da ucuzlatmayız.

Bir sayı aşağıdakilerden **herhangi biri** doğruysa **FACT**'tir → **daima tam**; asla ölçeklenmez, floor/ceil edilmez, gizlenmez, bulanıklaştırılmaz, **hiçbir moda/ayara/faza tabi değildir**:

1. **Bakiye** — Gold, P1X, USD cüzdan, item adedi
2. **Fiyat / kotasyon / piyasa verisi** — `lastPrice`, `priceChange24h`, high/low. **İSTİSNA (V5-17): 24 saat HACMİ** bir karar sayısı değil ortam istatistiğidir → **R1 (floor)** kalabilir (`CoinValue.swift:143 formatVol`). Kotasyon, fiyat, 24s yüksek/düşük ve değişim **daima R2**
3. **PnL, PnL%, margin, size, entry, likidasyon fiyatı, margin burn**
4. **Maliyet / fiyat etiketi** — Store, Merchant, Caravan, IAP, Offers, Pass premium
5. **Kullanıcının yazdığı ya da onayladığı işlem girdisi** — numpad değeri, estimated total, quantity, leverage, trial kalan hakkı
6. **Bir bakiyeye yazılacak ödül miktarı** — `+N GOLD`, `+N P1X`
7. **Paylaşılabilir / dışa aktarılan kayıt** — ENGRAVE panosu
8. **GÜVENLİK sayıları** — likidasyon fiyatı, margin burn, yetersiz bakiye uyarısı. **Hiçbir mod, ayar, faz bunları susturamaz.**
9. **UYARI sayıları** — `SLIPPING · HOLD: 3 MOVEMENTS`, `WRITING A SECOND DEBT`, borç eşiği. **v5 inceltmesi (V5-7):** uyarının **eylem sayısı** her yüzeyde tam; uyarının **skor projeksiyonu** yalnız mevcut skorun yanında, Hub'da tam basılır — bir projeksiyon asla tek başına gösterilmez
10. **BORÇ** — `debt`. Efor sayısıdır ama **olgu gibi davranır**: daima tam, daima görünür, asla kısaltılmaz

**Kalan her şey EFFORT'tur** ve 6. Kural'a tabidir: combo, score, APS, chain sayısı, quest ilerlemesi, plan kalanı, `mindScore`, crest, `standRun`, deeds, online sayacı, streak günü.

> ### *Yaptığını ölçekle. Sahip olduğunu, borçlandığını, ödediğini ve sana kote edileni ASLA ölçekleme.*

**ESNEME YOKTUR (V5-6, BLOKE-7).** v4'ün *"tek esneme: FACT-BALANCE `1.9M+`"* maddesi **SİLİNDİ**. Bakiye — stat pill, header çipi, her yer — **daima tam**. `TrueScale.balance` fonksiyonu **hiç yazılmaz**; ölü kod ve gereksiz bir denetim yüzeyi doğurur. §7b.10 ve §12 madde 35 "ASLA" der; iki hüküm birden duramazdı, **yasak kazandı**.

### 7b.3 ÜÇ REGISTER

| Register | Ad | Biçim | Ne zaman |
|---|---|---|---|
| **R0** | **MUTE** | rakam YOK — şekil, ışık, pip, renk, dolum | performans sürerken, efor sayacı |
| **R1** | **SHORT** | kanonik `formatToShortNumber` (floor, `1.2K` / `3.4M`) | performans sürerken, yön bulmak gerektiğinde |
| **R2** | **LEDGER** | tam, gruplu, tam hassasiyet | performans SONRASI **+ her FACT/SAFETY/WARNING/DEBT** |

**Register yasası:** bir yüzey aynı anda **tek** register'dadır ve register **tasarımcının zevkinin değil, performans penceresinin** fonksiyonudur.

**HİÇBİR ŞEY GİZLENMİYOR — rakam BASILMIYOR.** R0/R1'e alınan her yüzey `.accessibilityValue(TrueScale.exact(...))` ile **tam değeri taşır**.

### 7b.4 PERFORMANS HARİTASI

| # | Performans | BAŞLAR | BİTER | POST yüzeyi (mevcut) |
|---|---|---|---|---|
| **P1** | **LFA zinciri** | zincirin ilk tap'i | Omegatsu sonuç modalı | `LFAOmegatsuResultHost.swift:471-522` |
| **P2** | **Terminal emri** | numpad odağı | emir oluşturuldu | `TradeSuccessSheetView` (`NewTerminalView.swift:667-673`) |
| **P3** | **Pozisyon ömrü** | pozisyon açılışı | realize / kapanış | `PnLCelebrationOverlay` |
| **P4** | **TME günü** | pencere açılışı | roll | `GET /tme/history` ızgarası + roll sonrası Hub özeti |

**P3'ün özel durumu:** pozisyon ömrü oyunun en uzun performansıdır — **ama gösterdiği her sayı FACT'tir. Burada Zarar Cümlesi kazanır.**

**Mevcut çelişkinin kaydı (doğrulandı):** `LFAPlayView.swift:318-322`'deki `STOP COUNTING / JUST ATTACK` mantrası, `:800`'deki **72pt ham tally'nin tam üstünde** beliriyor. Politikanın birinci işi budur.

### 7b.5 AŞAĞI YUVARLAMA YASASI

| Nicelik sınıfı | Yuvarlama | Gerekçe |
|---|---|---|
| **Kazanılan / yapılan** — combo, score, APS, movements, crest, extras, `mindScore`, XP | **FLOOR** — asla `round`, asla `ceil` | yapmadığın rep'in kredisini alamazsın |
| **Borçlanılan / kalan** — `debt`, kalan plan, kalan oturuş, `TO GO` | **CEIL** | borç indirime uğramaz |
| **Para / fiyat / PnL / girdi / güvenlik / BAKİYE** | **HİÇBİRİ** — doğal hassasiyet | olgu yuvarlanmaz |

> **Türetilmiş yasa: hiçbir yuvarlama oyuncunun lehine olamaz.**

**Bugünkü ihlal (doğrulandı):** kodda **38** adet `%.1fK / %.1fM / %.1fB / %.0fK` var; `String(format:)` **half-up** yuvarlar (`LFAStore.formatCombo`, `Model/LFAStore.swift:193-198`: 999.950 → `1.0M`). Kanonik `formatToShortNumber` (`SymbolFormatting.swift`, `floor(shortVal * 10) / 10`) **doğru**; yerel kopyalar **yanlış** ve bazıları **para yüzeyinde kaybı oyuncunun lehine hafifletiyor**.

### 7b.6 KANONİK UYGULAMA — tek geçit

**Yeni dosya:** `CryptoHighway/Extensions&Enums/TrueScale.swift`
```swift
enum TrueScale {
    static func effort(_ v: Int) -> String          // "1.2K"  FLOOR (R1)
    static func exact(_ v: Int) -> String           // "1,234" gruplu (R2)
    static func exactMoney(_ v: Double) -> String   // "12,340.50" 2dp, ASLA floor
    static func owed(_ v: Int) -> String            // CEIL, tam
    static func floor1(_ v: Int) -> String          // max(1, v) → exact
}
```
> **`balance(_:)` YAZILMAZ** (V5-6). Bakiye `exact` / `exactMoney` kullanır.

Yerel kısaltma kopyaları buraya yönlendirilir: `LFAStore:193` · `LFADamageBurst.formatBurst` · `LFAOmegatsuResultHost:836` · `DropMultiplierLockedOverlayHost` · `ActivityPnl:92` · `CoinValue:143` · `CoinStatsCard:142,154` · `LiveFeedView:90` · `FullPathCostView:277` · `StreakHubView:561` · `HeaderView:285` · `RewardService:31` · `StatisticsService:32,56` · `TycoonService:40` · `LFAPlayView:1128` (**sil — ölü**).

**Lint kapısı (kabul kriteri):**
```
grep -rn '%\.[01]f[KMB]' --include="*.swift" CryptoHighway                              → 0 hit   (bugün 38)
grep -rn 'formatToShortNumber' Components/CryptoMarket NewComponents/Terminal View/Main/Purchase → 0 hit
```
(`CoinValue.swift:143 formatVol` bu ikinci kapının **dışındadır** — FACT-2 istisnası, V5-17.)

**`SymbolFormatting.swift` bug fix (v1):** `<1000` dalı `return isInteger ? String(Int(num)) : String(num)` → `String(format: "%.2f", num)`. Bu satır **bugün bir para yolunda canlıdır** (`PositionsCard` PnL): backend `"12.340000000000002"` gönderirse ekrana aynen basılır.

### 7b.7 YÜZEY YÜZEY HÜKÜM

#### (a) LFA — PERFORMANS SIRASI (v1)

| Dosya:satır | Bugün | Hüküm |
|---|---|---|
| `LFAPlayView.swift:800` (+`:818` sheen mask) | 72pt **ham** `rawCombo` | **R1** → `TrueScale.effort`. `.contentTransition(.numericText())` **aynen kalır**; mask overlay **aynı string'i** alır; `.accessibilityValue(TrueScale.exact(...))` |
| `LFAPlayView.swift:682` | `Text("\(liveAPS)")` — 5Hz morph | **R0 MUTE** → rakam `Text` **silinir**; `APS` etiketi kalır ve mevcut `apsAccent` rengini alır. **120Hz bütçesine saf kazanç** (S12) |
| `LFAPlayView.swift:751` | `displayScore` kapsülü | **R1**; kapsül kalır (layout sıçraması yok) |
| `LFAPlayView.swift:1316-1329`, `:1413-1426` | `"1,240. You passed 890…"` | koşu içinde **numarasız**; iki sayı Omegatsu modalına iner. Surpass **flash'ı** aynen kalır |
| `LFAPlayView.swift:1120, 1128` | ölü kod (`computeLiveComboMul`, `formatBigMul`) | **SİL** |
| `LFAPlayView.swift:336` → `HeaderView.swift:60` | `1,240 ONLINE` | `showsCounts: Bool = true`; yalnız LFAPlayView `false`. **`TopNavigatorBar`'a dokunulmaz** |
| `InstantComboView.swift:395`, `LFAButton.swift:324` | `formatCombo` | **floor'a geç**. Tier renk merdiveni (`:416-439`) **dokunulmaz** |
| `LFADamageBurst.swift:73` | `heroText: "+\(formatBurst(total))"` | **v1'de DEĞİŞMEZ** (yalnız `formatBurst` floor'a geçer). Glifleştirme **ERTELENDİ → S16** |

**Demir kural teyidi:** hiçbiri combo/drop/tier/leaderboard/quantum/pasif **mekaniğine** dokunmaz; gesture, yeni animasyon, yeni timer, yeni `@State` eklemez. `DamageBurstEmitter.spawn/emit/window/suppressUntil` gövdeleri (**KORUNAN** unseeded toplam-pop dâhil) **bit-birebir aynı kalır** — yalnız basılan string'in formatı değişir.

#### (b) LFA — PERFORMANS SONRASI (sayma DOĞRUDUR)

`LFAOmegatsuResultHost.swift:471-512` `CountingText` SCORE / PEAK APS **AYNEN KALIR** (`formatScoreNumber:886` doğru biçim) · `:515-522` STREAK statik · `:598` `+N P1X` **FACT-6 → kısaltma kaldırılır** · **EKLENİR:** koşudan taşınan analiz satırı `PEAK APS 31 · BEST 34` / `PASSED 890` + `namingLine` + ark şeridi · `CharacterHeroCard` THE CHRONICLE (`:145-176`) **tam sayı, gruplu**.

#### (c) Terminal (P2) — neredeyse dokunulmaz, çünkü hepsi FACT

`TerminalValueCard` · `TerminalCashCard` · `TerminalMerchantsCard` · `TerminalNumpad` → **FACT-1/2/5 → DEĞİŞMEZ, TAM.** `TerminalActionPanel:26-31,79-80` `commitRatio` → **model yüzey** (oran, sayı basmadan). `TerminalCaravanView.swift:381` `formatToShortNumber(item.price)` → **İHLAL (FACT-4) → DÜZELT.** `NewTerminalView.swift:667-673` `CountingText` → doğru.

#### (d) CryptoMarket (P3) — Zarar Cümlesi kazanır

`PositionsCard.swift:45-46` PnL `"$\(formatToShortNumber(pnlUsd))"` → **İHLAL → `TrueScale.exactMoney`** (para kısaltılıyor **ve** ham-Double bug'ı burada canlı) · `:48-51` PnL% · `:74-76` marginBurn · value/entry/size/liq → **DEĞİŞMEZ, TAM** · `:64-72` `pnlHeat` → model yüzey · ENGRAVE → tam · `CryptoView.swift:553,560,591-634` → tam · `CoinValue.swift` fiyat/değişim **tam**, `formatVol:143` R1 floor (V5-17) · `LongShortSheet.swift:426-687` **DEĞİŞMEZ, TAM**.

#### (e) Activity / kroma

`CharacterHeroCard.swift:46-50` P1X stat pill → **TAM** (V5-6) · `:236` streak pill → tam (kopya `DAYS` → `PRESENCE`) · `:127` `N OF M TRIALS PASSED` → tam · `QuestStripView.swift:87` halka içi `3/8` → **R0** (halka dolumu ölçektir) · `:35` `2/5` → **R1** `3 LEFT` · `:115,136,149` `+Ng` → FACT-6 tam · `ActivityPnl.swift:92-123` → **İHLAL → DÜZELT** · `HeaderView.swift:285` `formatOnlineCount` → ambient, R1 floor · `TopNavigatorBar.swift` → **dokunulmaz** · `PackRevealHost.swift:247-252` → tam · `BalanceDeltaWatcher.swift:92,137` `+1.2K P1X` → **İHLAL → DÜZELT** (`+1,240 P1X`) · `RecordsLedger.swift:41-58` → tam.

### 7b.8 TME YÜZEYLERİNİN 6. KURALA BAĞLANMASI

1. **Gün ilanı bir kez.** Pencere açılışında `TODAY: 2 SITTINGS` (+ borç varsa `DEBT 312`). Sonra gün boyunca plan **rakam olarak bir daha basılmaz** (S18).
2. **Gün içi kalan = oturuş birimi**, `owed` (CEIL): `TWO SITTINGS LEFT` → `ONE SITTING LEFT` → `LAST SITTING`.
3. **Oturuş içi = halka/pip**, rakam yok.
4. **`TrueMindCard` gün içinde `mindScore` RAKAMINI basmaz** — crest + lig adı + bir sonraki lige oransal yay. **Ve forecast de rakamsızdır** (`−1 RANK IN 7 DAYS`) — V5-7. Tam `mindScore` **ve** tam projeksiyon **birlikte** Hub'ın `HOW THIS IS COUNTED` panelinde ve roll sonrası özette.
5. **`debt` daima tam ve daima görünür** (FACT-10). `DEBT WRITTEN · 6` satırı aynen kalır.
6. **Uyarının eylem sayısı daima tam** (FACT-9): `SLIPPING · HOLD: 3 MOVEMENTS`.
7. **`GET /tme/history` ızgarası tam sayı basar** (performans sonrası); taban 1 aynen geçerli.
8. **Roll sonrası tek seferlik ÖZET:** `MOVEMENTS 58 · SITTINGS 2 · CREST 31 · EXTRAS 4 · DEBT PAID 12 · STAND 2`. **Tam sayı, motivasyon dili yok.** Yeni host değil — mevcut `AchievementCelebrationOverlay`, `ctaRoute: nil`.
9. **`askLine` sayı taşıyabilir mi?** `HOW DO YOU PAY 12?` (borç = FACT) ✔ · `HOW DO YOU FINISH 4 MORE?` → **`HOW DO YOU FINISH THE SITTING?`** ✘→✔.

### 7b.9 GUARDRAIL'LER, ERİŞİLEBİLİRLİK, AYAR

- **VoiceOver daima tam okur.** R0/R1'e alınan her yüzey `.accessibilityValue(TrueScale.exact(...))` taşır.
- **Renk asla tek sinyal değildir**; Dynamic Type korunur.
- **Ayar (v1, `Settings.swift` yeni `COUNTING` bölümü):** `SHOW EXACT COUNTS DURING PLAY` — `@AppStorage("counting.exactDuringPlay")`, **varsayılan OFF**. Alt metin: *"Counting is a leash. This is the only place you can put it back on."* **FACT / SAFETY / WARNING / DEBT bu anahtardan ETKİLENMEZ.**
- **Performans kazancı (120Hz):** `:682`'nin 5Hz `.numericText()` morph'u kalkar; `:800` hero'su ≤6 karakter render eder. **Net kazanç; yeni timer/`repeatForever` yok.**
- **Karanlık desen sınırı:** hiçbir sayı sürprizle kaybolmaz · hiçbir mod varsayılan açık değil · her re-base tek dokunuşla geri alınır · **hiçbir gizleme bir satın almayı kolaylaştırmaz**.

### 7b.10 V1 / DEFERRED / KALICI RED

**V1 — sırasıyla (1 → 4)**
1. **Dürüstlük düzeltmeleri (ÖNCE):** `SymbolFormatting` ham-Double bug'ı · `PositionsCard:45-46` · `ActivityPnl:92` · `TerminalCaravanView:381` · `BalanceDeltaWatcher:92,137` · `LFAOmegatsuResultHost:836` · 38 half-up sitesi → floor
2. `TrueScale.swift` (**`balance` hariç**) + kopyaların yönlendirilmesi + lint kapısı
3. LFA performans-sırası re-base (§7b.7a)
4. Performans-sonrası kanonizasyon + `QuestStripView` R0/R1 + `Settings COUNTING` + `accessibilityValue`

**DEFERRED**
- **RUNG tipografisi** ve **DECADE CIRCLE** — 6. Kural'ın **çekirdek mekanizması** (birim yeniden tabanlama) bunlardadır ve **v1'de UYGULANMIYOR** (V5-18, S14). Not: `InstantComboView:416-439` ondalık tier merdivenini **zaten** taşıyor — DECADE CIRCLE en ucuz ve en birebir okuma
- `+N` damage-burst glifleştirmesi (S16) · STAND MODE · faz-güdümlü dinamik register · RUNG-CROSSING seremonisi · 5 segmentli APS tempo çubuğu · Highway Pass/VIP/Orders/FightArena taraması

**KALICI RED — asla**
- Para, fiyat, PnL, maliyet, **bakiye**, işlem girdisi, güvenlik veya uyarı sayısının ölçeklenmesi, gizlenmesi, yuvarlanması
- Varsayılan açık, tek dokunuşla geri alınamayan hiçbir gizleme · VoiceOver'dan tam değerin çıkarılması · paranın floor/ceil edilmesi
- Likidasyon fiyatı / margin burn / yetersiz bakiye uyarısında **herhangi bir susturma**
- Bir sayıyı gizleyip **satın almayı kolaylaştıran** hiçbir kombinasyon
- **Bir projeksiyonun, mevcut değeri olmadan tek başına basılması** *(v5)*

---

## 8. Dil ve kopya

### `askLine` — tek soru satırı, sunucu üretir
Her TME yüzeyinde **tam bir tane**, hep `HOW` ile başlar. Landed `ASK_LINES` (`tme.service.ts:845`) genişletilir:

| Durum | Koşul | askLine |
|---|---|---|
| slipping | `leagueSlipping` | `HOW DO YOU HOLD THE LINE?` |
| debt | `debt > 0` | `HOW DO YOU PAY 12?` |
| plan | `movements < planVolume` | `HOW DO YOU FINISH THE SITTING?` |
| shape | hacim tam, `sittingsReached < sessionsToday`, `!gathered` | `HOW DO YOU SIT WITH IT AGAIN?` |
| **stand** *(v5 koşulu değişti)* | son deneme `BARREN` **ve** zincir penceresi (12 sa) hâlâ açık | **`HOW DO YOU TRY AGAIN IN THE SAME PLACE?`** |
| extra | plan tamam, `extras < extraTarget` | `HOW DO YOU GIVE ONE MORE?` |
| crest | plan + ekstra tamam | `HOW DO YOU GATHER IT IN ONE?` |

**Öncelik ACIYA göredir** (Kural 1 "track the pain"):
```
slipping > debt > plan > shape > stand > extra > crest
```
"Hepsi tamam" satırı **yoktur** — son satır bir kutlama değil, bir sonraki zorluğun sorusudur.

> **v5 notu:** `stand` satırı artık *"durmaya devam et"* değil, **"aynı yerde tekrar dene"** der — çünkü ölçtüğümüz şey budur. Satır bir görev listesi değildir: bant, süre ve tavan **hiçbir zaman** ekranda anlatılmaz (§6.8 kural 4).

### `AGAIN` = tekrar sor
Yalnız **sorunun yeniden sorulduğu** yerlerde: `shape` satırı, `stand` satırı, düşüş ekranı, başarısızlık sonrası ATTACK. **Pull-to-refresh nötr kalır.** Düşüş ekranı başlığı:
```
LASER FOCUS. AGAIN.
You asked once. Ask again.
```

### `ATTACK` — ve `AchievementCTA` ile KARIŞTIRILMAZ
Hub'ın birincil butonu her zaman `ATTACK`; rotasını sunucu verir (`ctaRoute`/`ctaLabel`, `GET /tme/home`). Bu **string**, `TrueMindHubView`'in kendi iç enum'una (`TrueMindAttackRoute`) eşlenir ve doğrudan `MainFlowRouter`'ın **mevcut** push'ları çağrılır. **Tanınmayan string → buton `ATTACK` kalır ve LFA Play'e gider.** Bu yol `AchievementCTA`'ya, `MainTabView`'a ve `.achievementCTA` bildirimine **hiç uğramaz**.

> **Doğrulandı (v5 turunda yeniden):** `MainTabView.swift:438-440` ve `:443-445` — aynı `.onReceive(.achievementCTA)` gövdesinde **iki adet default'suz exhaustive switch**, ikisi de `case .orderHub:` tek satırlı. `AchievementCTA`'ya case eklemek **her ikisini de** kırar. **v5'te de DOKUNULMAZ.**

### `namingLine` — deneyimden SONRA isimlendirir
Sunucu o günün olaylarından seçer, **günde en fazla 1**, asla önceden gösterilmez. Landed havuz + §6b.8'in yedi satırı. Ayrıca: ilk borç → `"A debt is a debt."` · ilk kırılma → `"Momentum resets. Wanting does not."` · ilk şekil-kırığı → `"The work was done. The day was not."` · ilk `tme.gathering` → `"You divided it into nine. Now you gather it in one."` · ilk `tme.nine` → `"Nine sittings. The gaps taught you to recover."`

### Motivasyon dili YASAK
"You can do it", "Great job", ünlem işareti yok. Yalnız **soru, sayı ve gerçek**.

### Küçük feedback — kanonik dil
`NotificationCenter.default.post(name: .realizePop, object: RealizePayload(...))`. **Yeni pop motoru YOK.** Duruş kanıtı credit edildiğinde: `RealizePayload(heroText: "THE STAND HOLDS", magnitude: .subtle, tone: .gain, sound: .silent)`. Mühürler → `.achievementUnlocked`, **hepsi `ctaRoute: nil`**.

### Nirvana mührü — nereye kazınır
Birebir metin, tek karakteri değişmez:
> `Infinite Time balanced with intentional momentum makes The Mind a devised illuminator in any realm, of eternity witness.`

`CharacterHeroCard.swift` `DeedsMonument` plinth taban yazıtı, yalnız `peakLeague == 9`'da. Veri yolu: `TrueMindViewModel` `UserDefaults "tme.peakLeague"` yazar, `chronicle` computed var'ı **senkron okur** — emsal aynı dosyada: `lfaPeakCombo`. **Yeni observation YOK.** Ayrıca `Deed(key:"mind", …, label:"PEAK MIND")` bandı (`peakLeague >= 2`) ve `Deed(key:"stand", icon:"figure.stand", value: standPeak, label:"THE STANDING")` (`UserDefaults "tme.standPeak"`).

### Mevcut yalanların düzeltilmesi (kopya, mekanik değil)
`StreakHubView` başlığı → **`PRESENCE`** · `StreakTutorialSheet` gerçek davranışa göre · `CharacterHeroCard:236` `DAYS` → `PRESENCE` · `chainsAndBonusRow` → `CHAIN MULTIPLIER ×N` · `LeaderBoardFilterModel` `case streak = "Mind League"` (slug ayrı property) · `QuestStripView` başlığı → `TODAY'S PLAN · DAY N`.

**Kabul edilen gerilim (kayıt):** `currentStreak` PRESENCE olarak yeniden adlandırılsa da hâlâ LFA combo çarpanını besliyor. LFA donuk olduğu için v1'de çözülemez; PRESENCE hiçbir yerde zihinsel seviye gibi sunulmaz.

---

## 9. Yeniden kullanılan mevcut sistemler

| Mevcut sistem | TME'deki rolü | Değişiklik |
|---|---|---|
| `tickQuest` çağrı ağı | Hareket kaynağı | kardeş `void tickTme(...)`; LFA'da **`!isFlagged` dalına** |
| Quest board | PLAN'ın seans defteri; Gold kanalı **aynen** | mekanik sıfır; şerit başlığı + halka rakamı R0 |
| `UserMissionProgress.currentStreak` | **PRESENCE** | **kod değişmez**, yalnız kopya |
| Daily Return streak | **THE VIGIL** — rakip değil kanıt | 28-gün takvimi aynen |
| Highway Pass (HXP) | Sezon gövdesi | `XP_CONFIG` dokunulmaz; tek kanıt çipi `TIER N` |
| VIP | — | **sıfır TME avantajı**: *"VIP grants no advantage in Mind League."* |
| Doctrine Orders | Ligin sosyal gövdesi | değişmez |
| `leaderboards?title=streak` STUB | **MIND LEAGUE tablosu** | stub doldurulur |
| `AchievementCelebrationOverlay` + `.achievementUnlocked` | Tüm TME törenleri | **yeni host YOK, yeni CTA case YOK** |
| `.realizePop` / `RealizePayload` | Küçük feedback **ve ark dekorasyonu** | kanonik dil; **yeni motor YOK**; ark yalnız `header`/`subtitle`/`accent` |
| `SessionHeatTracker` | `SittingArc`'ın **deseni** | birebir kopyalanır |
| `pnlHeat` | PAIN LOCATOR sıralaması | mevcut hesap, yeni veri yok |
| `formatToShortNumber` | R1 register'ın motoru | `TrueScale` onu sarar; yeni matematik icat edilmez |
| **`TechNetwork.lastPrice/high24h/low24h`** *(v5)* | **KAPI 1 referansı** | **salt-okunur**; `createMarketDeployment` bu satırı zaten yüklüyor (`:64-67`) |
| **`MarketDeployment.reservedAmount/reservedItemId`** *(v5)* | KAPI 2 predicate'i | salt-okunur, join'siz |
| `RecordsLedger` / `AchievementsViewModel` / `AchievementCategory.streak` | Mühür rafı | `recompute` **14 mühür** |
| `ThronePlinth: Shape` (`VIPStatusView:518`) | Lig crest'i emsali | yeniden kullanılır |
| `DeedsMonument` (`CharacterHeroCard:516`) | `peakLeague` + nirvana + **THE STANDING** | `Deed` bandı + opsiyonel `inscription` |
| `UserDefaults "lfaPeakCombo"` deseni | `tme.peakLeague`, `tme.standPeak` | desen kopyalanır — **yeni observation yok** |
| `extractPeriodFromQuery` (`leaderboard.service.ts:511`) | `periodType` ayıklama | çağrılır, sonuç **atılır** |
| MainTabView `streakAtRisk` "!" yuvası | — | **DEĞİŞMEZ** (FAZ 2) |
| PULSE | — | **yeni key YOK**; `PulseLedger.refresh()`'e yalnız `TrueMindViewModel.shared.fetchIfStale()` |
| Feature flag çift-karanlık | Açılış | `TME_ENABLED` (landed) + `TME_STAND_ENABLED` |
| `utils/time.ts` | Gün aritmetiği | aynen; istemciden tarih/tz **asla** alınmaz |
| **`market.deployment.route.ts`** | Duruşun oyuncu yüzeyi | **route'lar ZATEN VAR** (`:71` GET `/deployments`, `:89` DELETE `/deployments/:id`) — **iOS tarafı eksik (R25)** |

---

## 10. Gerçekten yeni bileşenler

### Backend

**LANDED (v5'te değişmez):** `TmeState` · `TmeDay` · `TmeSealGrant` · `tme.service.ts` (`rollUserIfDue` iki dallı catch-up · `ensureTmeDay` · `tickTme` 5 ifadeli tek transaction · `computeMind` · `resolveLeague` · `grantSeals` · `getTmeHome` · `rollTmeDays`) · sabitler (`SITTING_GAP_SECONDS=750` `:55`, `ANCHOR_OFFSET_HOURS=12` `:62`, `CATCHUP_SEQUENTIAL_LIMIT=3` `:69`, `MOMENTUM_DAY_CAP=365` `:72`, `TME_ROLL_ADVISORY_LOCK_KEY` `:75`) · `MIND_LEAGUES` · `TME_MOVEMENT_METRICS` · `isMovementCloseReason` · `TME_SEAL_CODES` · `countFridayWindows`.

**v5 additive:** §6.9 şema deltası (`TmeState` +4, `TmeDay` +5, `model TmeStandAttempt`) · `openStandAttempt` / `resolveAttempt` / `creditStandProof` / `phaseOf` · yeni sabit `STAND_CHAIN_WINDOW_MS = ANCHOR_OFFSET_HOURS * 3_600_000` ve `STAND_SANE_BAND_NUM/DEN = 1/4` · §6b.2'nin üç SQL satırı · `TME_SEAL_CODES` +2 · `ASK_LINES` +1 · `TmeHome` yanıtına `stand{...}` ve `arc{...}`.

**Endpoint'ler:** `GET /tme/home` (`+ stand{run,lifetime,peak,proofsToday,capToday,chainOpen}`, `+ arc{phase,phaseLabel,mask,notchCount}`) · `GET /tme/history?days=30` · `GET /leaderboards?title=streak`.

**`POST /tme/hold` YOKTUR ve kalıcı olarak yasaktır.**

**Cron:** `src/jobs/tme-roll.job.ts` — `*/15 * * * *` UTC, `WHERE "nextRollAt" <= now()`, 500'lük cursor chunk, advisory lock. **Duruş için YENİ CRON YOK** ve v5'te roll'a **ek sorgu da yok** (B1 kaldırıldı — V5-10).

### iOS — yeni dosyalar (9)

| # | Dosya | Ne |
|---|---|---|
| 1 | `Model/TrueMindHome.swift` | DTO'lar + `enum TrueMindAttackRoute` (**`AchievementCTA` DEĞİL**) + `stand`/`arc` alanları |
| 2 | `Service/BackendService/TrueMindService.swift` | `QuestService` aynası |
| 3 | `ViewModel/TrueMindViewModel.swift` | `.shared`, `fetchIfStale()` 60 sn, event-driven; `UserDefaults "tme.peakLeague"` + `"tme.standPeak"`. **Polling yok, scenePhase yok, timer yok** |
| 4 | `NewComponents/Activity/TrueMindCard.swift` | Tek yeni Activity yüzeyi, self-gating; ark şeridi + duruş yayı + THE CHAIN |
| 5 | `View/Main/TrueMind/TrueMindHubView.swift` | Hub: hero · TODAY · **MIND + FORECAST (ikisi de tam)** · DEBT · THE STANDING · LADDER · SEALS · `HOW THIS IS COUNTED` |
| 6 | `Components/TrueMind/MindLeagueCrest.swift` | 9 varyant `Shape`; konfigürasyon lig index'inden **her karede türetilir** |
| 7 | `Components/TrueMind/StandArcView.swift` | **4 ya da 5** çentikli `Shape` yay (§6b.9); `phaseIndex` + `notchCount`'tan her karede türetilir. `TimelineView` yok, `repeatForever` yok, `.onDisappear` snap |
| 8 | `Utils/SittingArc.swift` | `SessionHeatTracker` ikizi |
| 9 | `Extensions&Enums/TrueScale.swift` | Sayı politikasının tek geçidi (**`balance` yok**) |

### iOS — KRİTİK KABLO BOŞLUĞU (R25 — ZORUNLU)

**Doğrulandı (bu turda yeniden):** `CryptoHighway/ViewModel/MarketPlaceViewModel.swift` yalnız `getPairs` / `getPairSnapshot` / `getMarketQuote` / `buyAnItem` / `sellAnItem` / **`createOrder` (`:219`)** taşıyor. **Açık LIMIT emirlerini listeleyecek/iptal edecek hiçbir iOS yüzeyi YOK** — hâlbuki backend route'ları **zaten var**. `CryptoHighway/View/Main/Terminal/NewTerminalViewModel.swift:294` LIMIT emri **yaratıyor** (varsayılan expiry `"2099-12-31T23:59:59Z"`) ama oyuncu onu bir daha göremiyor, iptal edemiyor.

> **v5'te bu boşluk mekaniğin hayat şartıdır:** duruş kanıtı **iptal edilmiş** (ya da expire olmuş) taahhütten doğar ve süreklilik **oyuncunun aynı pair'de tekrar denemesini** ister. `StandingOrdersView` olmadan oyuncu birinci halkayı bile kapatamaz. **Mekanik %100 ölü doğar.**

| # | Dosya | Ne |
|---|---|---|
| 10 | `ViewModel/MarketPlaceViewModel.swift` | `listMyOrders()` + `cancelOrder(id:)` (**mevcut** route'lar) |
| 11 | **YENİ** `View/Main/Terminal/StandingOrdersView.swift` | **THE STANDING** — açık LIMIT emirleri + iptal. Her satırda: fiyat/adet **TAM RAKAM** (FACT), `heldQualified` **glifi** (sunucudan `Bool`, iOS'ta timer YOK), `filledQuantity` durumu. **Hiçbir Offers/Founder/Caravan/IAP yüzeyi taşımaz** (§6.8 kural 3) |
| 12 | `View/Main/Terminal/NewTerminalView.swift` | Emir yaratıldıktan sonra StandingOrders'a giden **nötr** satır (CTA baskısı yok) |

**Yerleşim** (`ActivityView.swift:83-110`, doğrulandı):
```
CharacterHeroCard()                              // :83 kimlik
TrueMindCard()        .padding(.top, 20)         // ← YENİ
ActivitySectionLabel("EQUIPMENT")
LFAEquipmentSection() / LFABadgeSection()
if showExtraModules { ActivityExtrasPnlCard() }
ActivitySectionLabel("LASER FOCUS AGAIN")
InstantComboView()                               // LFA kalbi — DOKUNULMAZ
```

**DOKUNULMAYAN:** `MainTabView.swift` · `AchievementCelebrationOverlay.swift` · `InstantComboView.swift` (yalnız `:395` format tek satırı) · `LFAButton.swift` (yalnız `:324`) · `DamageBurstEmitter` spawn davranışı · `TopNavigatorBar.swift`.

### Performans (120Hz ProMotion)
`TrueMindCard` yaprak view; yalnız `TrueMindViewModel.shared` (60 sn throttle) gözler. `TimelineView` yok, `repeatForever` yok, `overlayPreferenceValue` yok, **kökte yeni reaktif kaynak yok**. `MindLeagueCrest` / `StandArcView` statik `Shape` fill. `SittingArc` **imperatif**.

**Sıcak yol bütçesi (dürüst hâl, V5-16):** `tickTme` = roll+ensure füzyonu (1 round-trip) + tek transaction içinde **5 ifade** — v5 **yeni ifade eklemez**, yalnız 2. ifadenin `SET` listesine üç sütun yazar. Duruş credit'i **emir açılış yolunda**, ayrı ve seyrek. **LFA yolu asla beklemez.**

---

## 11. FAZ kapsamı ve adımları

**Faz 1 sözü:** *zihinsel seviye görünür olur, düşebilir, taban 1'dir, yalnız hareketle yükselir — ve **başaramazken tekrar denemek** de bir defterdir.*

### FAZ 1a-i — şema + servis + testler ✅ **LANDED**

`CryptoHighwayServer` **`921be0a`** — `prisma/schema.prisma:2949-3024` (3 model) · `src/features/tme/tme.service.ts` (1135 satır) · `tests/tme/tme.service.test.ts` (**58** senaryo).
**Hiçbir çağrı noktasına bağlı değil, route mount edilmemiş, cron kayıtlı değil. Canlı davranış değişimi: SIFIR.**

### FAZ 1a-ii — kablo + cron + leaderboard *(tek oturum, ONAYLI)*

| # | Dosya | Ne |
|---|---|---|
| 1 | `tme.controller.ts` + `.route.ts` + `.schema.ts` | `GET /tme/home`, `GET /tme/history` |
| 2 | `src/app.ts` | `/tme` mount (quest emsali) |
| 3 | `feature-flag.service.ts:31-41` | `PHASE_FLAG_SEED`'e `TME_ENABLED` |
| 4 | `lfa.socket.ts` | `void tickTme(userId,'OMEGATSU_COMPLETE')` → `:127-160` `else` bloğunun sonuna. **`:203`'e DEĞİL** |
| 5 | `market.deployment.service.ts:321` | `result.type === 'MARKET'` bloğunda `tickQuest` yanına `void tickTme(...,'TRADE_COMPLETE')` |
| 6 | `activeMission.service.ts:298` | **post-commit**, `isMovementCloseReason(closeReason)` guard'ı ile |
| 7 | aynı dosya `processBulkClose` (`:506`, transaction sonrası ~`:573`) | **tek** çağrı `{volume:N, crestSteps:1}` |
| 8 | `src/jobs/tme-roll.job.ts` + `scheduler.ts` | `*/15 * * * *` UTC, chunked, advisory-lock; log literal `[15]` → `[16]` |
| 9 | `leaderboard.service.ts` | (a) `:388-500` kozmetik bloğu → `decorateLeaderboardRows(rows)`; (b) `:81` `case 'streak'` → `getTmeLeaderboard` |
| 10 | `leaderboard.config.ts` | `TME_LEADERBOARD_SORT_CFG` + cursor defaults |

**En pahalı kalem 9(a)'dır** — canlı LFA yolunu değiştirir ve kendi regresyonunu ister (snapshot kabul kriteri).

**Sıra zorunluluğu:** 1a-ii **1a-iii'ten ÖNCE** gelmelidir — `tickTme` bugün hiçbir yerden çağrılmıyor; çağrılmazsa `TmeState` hiç doğmaz ve `openStandAttempt` **sessizce no-op** kalır (§6.4 adım 2).

### FAZ 1a-iii — DURUŞ + ARK *(tek oturum, çift karanlık — v5'te BLOKE DEĞİL)*

Denetimin kapısı: *"F1-F4 kapatıldıktan ve B1 ayrı faza alındıktan sonra tek oturumda land edilebilir."* v5'te F1 (V5-8), F2 (V5-9), F3 (V5-10: B1 **kaldırıldı**), F4 (V5-11) kapandı; F5 (V5-12) ve F6 (V5-13) de kapandı. **Faz açıktır.**

| # | Dosya | Ne |
|---|---|---|
| 1 | `prisma/schema.prisma` | §6.9 deltası: `TmeState` +4, `TmeDay` +5, `model TmeStandAttempt` + migration |
| 2 | `tme.service.ts` (SONA eklenir) | `openStandAttempt` · `resolveAttempt` · `creditStandProof` · `phaseOf` · 2 yeni sabit |
| 3 | `tme.service.ts` landed UPDATE'in içi | §6b.2'nin **üç satırı** + `RETURNING "phaseMask"` + `standPhase` GREATEST. **Yeni statement YOK** |
| 4 | `tme.service.ts` `closeWindowInto` + `ClosableDay` + `StateRow` + `rollUserIfDue` data bloğu + AGGREGATE dalı | `standProofs` okunur; `standRun` sıfırlama; `willDays` koşuluna `\|\| standProofs >= 1` (**"tek satır" değil — §2.6**) |
| 5 | `tme.service.ts` `TME_SEAL_CODES` + `grantSeals` | `tme.first_stand`, `tme.unmoved` |
| 6 | `tme.service.ts` `ASK_LINES` + `getTmeHome` | `stand` satırı + `stand{}`/`arc{}` yanıt alanları |
| 7 | `market.deployment.service.ts:327` | **TEK** çağrı: `void openStandAttempt(...)` |
| 8 | `feature-flag.service.ts` | `TME_STAND_ENABLED` → `PHASE_FLAG_SEED` |
| 9 | `tests/tme/tme.stand.test.ts` | §14'ün **18** senaryosu |

**Karanlık:** `TME_ENABLED` **ve** `TME_STAND_ENABLED` ikisi de kapalı doğar. Canlı davranış değişimi: sıfır.

### FAZ 1a-iv — *(opsiyonel, yalnız ihtiyaç doğarsa)*
`cancelMarketDeploymentTx`'in güncellenmiş satırı döndürmesi · B1 (gün içi boşta-bozulma) geri getirilecekse `lastCommitEndAt` + üç yazım noktası (iptal · dolum · pozisyon kapanışı) + `breakStandIfIdle`. **v5'te hiçbiri gerekli değildir** (§6.3).

### FAZ 1b-0 — SAYI HİJYENİ *(iOS-only, TME flag'inden BAĞIMSIZ, KOŞULSUZ ONAYLI)*
§7b.10'un V1 listesi, sırasıyla (1)→(4). Üçü **gerçek, canlı para-yüzeyi bug'ı**. Ayrı commit, ayrı doğrulama, ayrı build. **Hiçbir blokeri yoktur; beklemesi için sebep yok.**

### FAZ 1b — iOS TME yüzeyleri
9 yeni dosya (§10) · `ActivityView.swift:83` yerleşimi · `MainFlowRouter` `case trueMind` + `pushTrueMind()` · `SideMenuView` Try-Train satırı (**pulse YOK**) · `PulseLedger.refresh()` tek satır · `AchievementsViewModel` **14** mühür · Leaderboard üçlüsü · `CharacterHeroCard` `chronicle` iki yeni `Deed` + `DeedsMonument` `inscription` · kopya düzeltmeleri.

> ### ZORUNLU MADDE (R25): `MarketPlaceViewModel.listMyOrders()/cancelOrder(id:)` + `StandingOrdersView` + `NewTerminalView`'den nötr giriş satırı.
> **Bu üç kalem FAZ 1b'nin kabul kriteridir.** Onlar olmadan `TME_STAND_ENABLED` **açılamaz** — açılırsa mekanik ölü doğar ve oyuncu kendi emrini iptal bile edemez.

**`MainTabView.swift` ve `AchievementCelebrationOverlay.swift` DEĞİŞMEZ.**

### FAZ 1c — doğrulama oturumu (kodlama bütçesinden AYRI)
Cihaz build + **zorla yeniden başlat** + Instruments + VoiceOver + simülatör screenshot'ları (§14).

### Çıkış ve açılış
`TME_ENABLED` kapalı doğar; `TME_STAND_ENABLED` ayrıca kapalı. Açılış sırası: **TME_ENABLED → (gözlem) → `StandingOrdersView` canlı → TME_STAND_ENABLED**. İçerik satırı gerekmez; TME'nin içeriği kod sabitidir.

### FAZ 2 (tanımlı, uygulanmadı)
MainTabView badge kaynağı · `AchievementCTA → trueMindHub` (EK A) · SHORTEST PATH sheet · borç `acknowledge` ritüeli · TEACHING PANEL (S1) · borç taksit ufku · `TrueMindReminderScheduler` · CoachmarkEngine turu · **STRAIN** (`strainSteps` + 3 rejection çağrı noktası: `INSUFFICIENT_P1X_FOR_ONEGETSU` `lfa.service.ts:234` · `INSUFFICIENT_*` `market.deployment.service.ts:104,126,209,232` · `POSITION_STATE_CHANGED` `activeMission.service.ts:293,367`) → **ark 5. çentiğinin piyasa dışı kaynağı** (§6b.9) · `ActiveMission` tabanlı duruş kanıtı · duruşun `mindScore`'a girmesi (S17) · RUNG / DECADE CIRCLE / STAND MODE.

---

## 12. Kapsam dışı — YAPILMAYACAKLAR

**v1'de yok (v2+ adayı):**
1. Per-user timezone seçimi — yalnız türetilmiş çapa (ilk **MOVEMENT** + 12 sa), oyuncu ayarlayamaz.
2. Çapanın yeniden hesaplanması (S7c).
3. Saat-pencereli seanslar, gece "vigil" damgası.
4. Oyuncu-seçimli borç taksit ufku.
5. Sunucu push bildirimi — **v1'de TME hiç bildirim göndermez.**
6. TME için WS kanalı; leaderboard polled.
7. Pixel-art raster crest seti.
8. LIMIT emri **dolumunun** rep sayılması.
9. `TAKE_PROFIT` / `STOP_LOSS` / `SIGNAL_CLOSE` / `LIQUIDATION` kapanışlarının rep sayılması (**S4**).
10. Atlanan pencerelerin `TmeDay` olarak materyalize edilmesi.
11. Presence geçmişinin TME'ye seed edilmesi — **herkes gün 1 / THE WANTING'den başlar**.
12. MainTabView "!" badge kaynağının TME'ye çevrilmesi.
13. `AchievementCTA`'ya yeni case (EK A).
14. `ActiveMission` tabanlı duruş kanıtı.
15. **STRAIN** (FAZ 2).
16. **HOLD BRIDGE** — 750 sn'yi aşan boşluğun strain ile köprülenmesi.
17. **B1 (gün içi boşta-bozulma)** — v5'te gereksiz (§6.3); istenirse FAZ 1a-iv.

**ASLA yapılmayacaklar (kalıcı yasak):**
18. Streak freeze / repair / revive — ücretli veya ücretsiz.
19. Borcun para/reklam/VIP/Pass ile silinmesi; borca faiz, bileşik ceza; telafi borcuna tavan.
20. TME'den Gold/P1X/HXP/item/reklam ödülü; mühür claim'i. **Ödül = seviyenin kendisi** — ve duruş **tam olarak bu para biriminde** ödenir, başka hiçbirinde (§0.3).
21. Uyku takibi, uykusuzluk teşviki, gece bildirimi, minimum süre şartı.
22. Rank'a bağlı içerik/eşya/özellik kilidi; satın alınmış hiçbir şey rank düşünce kaybolmaz.
23. **Sıkıntı yüzeylerinde** (borç paneli, THRESHOLD, düşüş ekranı, **duruş yüzeyi**) hiçbir satın alma / Offers / Founder / reklam / premium yüzeyi.
24. Göreli lig; callout/chat/karşılaştırmalı utandırma.
25. Lig düşüşünün 1'in altına inmesi, roll başına birden fazla kademe, uyarısız düşüş.
26. `recordActivity` / `ensureDailyStreak` / `computeStreakOmegatsuMultiplier` / `computeLevel` / `DAILY_STREAK_P1X_PER_DAY` / drop / tier / combo / quantum / pasif: **hiçbirine dokunulmaz.** `InstantComboView` / `LFAPlayView`'e gesture veya tap-frequency animasyonu eklenmez; **korunan unseeded toplam-pop davranışı aynen kalır.**
27. MainTabView kökünde yeni sürekli-reaktif kaynak; kök `overlayPreferenceValue` + Anchor.
28. Yeni kutlama host'u, yeni pop motoru, yeni PULSE key, yeni leaderboard board adı, yeni bildirim scheduler'ı.
29. `XP_CONFIG`, quest tanımları, daily-return takvimi, VIP tier'ları, Orders convergence.
30. `TopNavigatorBar`'ın 7 elemanı (glossary-kilitli).
31. `POST /tme/hold` / herhangi bir attestation butonu.
32. **Duruş süresinin BİRİKİMİ** — yalnız eşik (KAPI 3); bir taahhüt en fazla bir deneme, bir deneme en fazla bir kanıt.
33. **Duruşun borcu / streak'i / ligi koruması** (kılık değiştirmiş repair).
34. **Likidasyonun duruş kanıtı sayılması.**
35. **Duruşun veya arkın leaderboard'a / lige girmesi; duruşun satın alınabilmesi.**
36. Gerçek **bakiye** / fiyat / PnL / maliyet / işlem girdisi / güvenlik / uyarı sayılarının ölçeklenmesi, gizlenmesi, yuvarlanması **(v5: bakiye muafiyeti de silindi)**.
37. **Fiyat bandı dışındaki emirden duruş kanıtı üretilmesi** *(v5)*.
38. **Paralel açılmış emirlerden zincir türetilmesi** *(v5)* — zincir yalnız **kapanmış** bir denemenin ardından ilerler.
39. **`standRun`'ın kanıtsız günde korunması** *(v5)*.
40. **Arkın `magnitude`/`amount`'a dokunması** *(v5)*.
41. **Bandın, sürenin ve tavanların oyuncuya bir görev listesi olarak anlatılması** *(v5, §6.8 kural 4)*.

---

## 13. Riskler

v3'ün R1-R19'u geçerlidir (özellikle R2 borç/Apple, R3 sıcak yol, R10 rep arzı, R11 kıdemli yakınsaması, R18 tek-tıklık plan kapanışı, R19 şekil kapısı).

| # | Risk | Şiddet | Azaltma / durum |
|---|---|---|---|
| **R20** | Duruşun idle-farm'a dönüşmesi | Yüksek → **kapatıldı** | Süreklilik birimi (KAPI 6) + bant (KAPI 1) + üç tavan + **kanıtsız gün sıfırlaması**. Tek park **0** üretir (§6.3). Testler D5-D9, D13 |
| **R21** | Duruşun kılık değiştirmiş repair olması | Yüksek → **kapatıldı** | Duruş plana/borca/streak'e/lige/`mindScore`'a **temassız** (§6.5). Test D10 |
| **R22** | `standRun = 0` ile "hiçbir yerde 0 glifi" çelişkisi | Orta | `standRun` **rakam olarak hiç basılmaz**; ilk kanıttan önce bölüm render edilmez (§6.6, §7) |
| **R23** | Sayı politikasının finansal yanıltma okunması (Apple) | Yüksek | §7b.2: 10 FACT sınıfı daima tam, **bakiye muafiyeti de kaldırıldı**; ayar yalnız efor sayılarını etkiler; VoiceOver daima tam. Kabul kriteri: lint + screenshot + VoiceOver |
| **R24** | 6. Kural fix'inin LFA'da regresyon sanılması | Orta | Değişen tek şey **basılan string'in formatı**; `DamageBurstEmitter` gövdeleri bit-birebir aynı. `git diff --stat` kabul kriteri |
| **R25** | **Duruş mekaniğinin ölü doğması** (iOS'ta açık emir yüzeyi yok) | **Yüksek** | `StandingOrdersView` + `listMyOrders`/`cancelOrder` **FAZ 1b'de ZORUNLU** ve `TME_STAND_ENABLED` açılışının **ön şartı** (§11) |
| **R26** | Ark eşiklerinin oyunun temposuna uymaması | Düşük | Eşikler **oransal**; ark **hiçbir şey vermediği** için yanlış kalibrasyonun ekonomik maliyeti sıfır. Katsayılar S13 |
| **R27** *(v5)* | **Bandın çok dar/geniş olması** — dar olursa dürüst emirler kanıt üretmez, geniş olursa dekor emirler üretir | Orta | Bant iki kaynaktan: ±%25 **veya** bugünkü gerçek işlem aralığı. Verdict **donmuş** ve ekranda hiç anlatılmıyor ⇒ optimize edilecek bir hedef değil. Katsayı **S20**'ye açık; değişirse geriye dönük kanıt **etkilenmez** |
| **R28** *(v5)* | **Referanssız pair'de sessiz ölüm** — `lastPrice` NULL ve defter boşsa hiçbir kanıt doğmaz | Düşük | Fail-closed kasıtlı. Merchant Zone vendor likiditesi 24 pair'de canlı (`caravan_trader`). Test D14 bunu **beklenen davranış** olarak pinler |
| **R29** *(v5)* | **12 saatlik zincir penceresinin sert kenarı** — 12 sa 1 dk sonra dönen oyuncu zinciri kaybeder | Düşük | Kayıp **yalnız o zincirin ilerlemesidir**; `standLifetime`/`standPeak` düşmez, borç doğmaz, hiçbir ceza yoktur. Pencere ekranda geri sayım olarak **gösterilmez** (§6.8 kural 4) |

---

## 14. Doğrulama adımları

### FAZ 1a-i ✅ (landed — 58/58)

### FAZ 1a-ii — kablo + cron + leaderboard
1. `rm -rf dist && npm run build` — exit 0.
2. **G3 kapısı:** `lfa:flagged_users` üyesi userId ile Omegatsu → LFA board'a yazılmıyor **ve `TmeDay.movements` artmıyor**; flagged olmayanda ikisi de artıyor.
3. **N1 kapısı:** 409 (`POSITION_STATE_CHANGED`) → `movements` artmamış; `MANUAL` kapanışta artmış. `processBulkClose`: transaction atarsa hiç tick yok, başarıda **tek** tick.
4. `GET /leaderboards?title=streak` → dolu; üç `periodType` de aynı all-time listeyi döner (**Prisma hatası YOK**); keyset 3 sayfa boyunca satır atlamıyor/tekrarlamıyor.
5. **R8 kapısı:** `title=lfa` yanıtı çıkarımdan **önceki** yanıtla **birebir aynı** (snapshot).
6. Boot smoke-test: `scheduler.ts` log `[16] jobs` **ve** `tme-roll` kayıtlı.
7. Regresyon: Orders 94 / VIP 88 / Events 79 / Season 73 + TME 58 — yeni kırık yok.

### FAZ 1a-iii — DURUŞ + ARK · `tests/tme/tme.stand.test.ts` (18 senaryo)

| # | Senaryo |
|---|---|
| **D1** | `heldMs = 749_999` → `outcome='VOID'`; `750_000` → `BARREN` (KAPI 3 eşiği) |
| **D2** | **F1 REGRESYONU:** emir CANCELLED olurken matcher kısmen doldurmuş (`filledQuantity > 0`) → `resolveAttempt` **RESULTED** yazar, kanıt YOK. (Okuma terminal satırdan yapıldığı için "okuma-sonrası PARTIAL" yarışı **oluşamaz**) |
| **D3** | 86.400 sn duran, sonra iptal edilen emir + ikinci deneme = **TAM 1 kanıt** (birikim yok) |
| **D4** | Aynı `sourceId` ile 10 paralel `openStandAttempt` → `TmeStandAttempt` **1 satır**; 10 paralel credit → `standLifetime +1` |
| **D5** | **KAPI 6:** bir BARREN deneme + **hiç ikinci deneme yok** → kanıt YOK, `willDays` artmadı, `standRun` artmadı |
| **D6** | **KAPI 6 penceresi:** ikinci deneme 12 sa **+1 dk** sonra → kanıt YOK, `chainIndex = 1`; 11 sa 59 dk sonra → kanıt VAR |
| **D7** | **Aynı pair şartı:** BARREN deneme A pair'inde, ikinci deneme B pair'inde → kanıt YOK |
| **D8** | **Paralel park:** aynı pair'de iki emir aynı anda açık (ilki `PENDING`) → ikinci açılışta kanıt YOK, `chainIndex = 1` |
| **D9** | **B1 DELİĞİ:** expiry `2099-12-31` ile park edilmiş tek emir + her gün 1 MOVEMENT, 5 gün → `standProofs = 0` her gün, `standRun` **her roll'da 0**, `tme.unmoved` **basılmaz** |
| **D10** | **Adım tavanı:** aynı anda 10 pair'de zincir kapanışı → `standRun +1` (10 değil); 751 sn sonra bir daha +1 |
| **D11** | **Gün tavanı:** 5 nitelikli zincir kapanışı, `sessionsToday = 2` → `standProofs == 2`, fazlası `chainedAt` alır ama `creditedAt` **NULL** kalır ve **yarına devretmez**; Cuma → 3 |
| **D12** | `standProofs >= 1 && movements == 0` gün → `willDays +1`; `debt` **tam yazıldı**, `streakDays = 1`, `mindScore` **değişmedi**, `league` normal yürüdü, `sittingsReached` **artmadı** |
| **D13** | **KANITSIZ GÜN:** dün 2 kanıt (`standRun = 2`), bugün 0 kanıt + plan **TAM** → roll'da `standRun = 0`, `standLifetime` ve `standPeak` **değişmedi** |
| **D14** | **KAPI 1 (bant):** `lastPrice = 100` iken `price = 80` → `sane = true`; `price = 10` → `sane = false` → deneme `VOID`, kanıt YOK. `lastPrice = NULL` ve defter boş → `sane = false`. `low24h = 5` iken `price = 6` → `sane = true` (24s aralığı) |
| **D15** | **KAPI 2:** `MARKET` tipi → kanıt YOK; `LIMIT` + `reservedAmount` NULL + `reservedItemId` NULL → kanıt YOK; SELL (`reservedItemId` dolu, `reservedAmount` NULL) → **kanıt VAR** |
| **D16** | **F4a:** `TmeState` olmayan kullanıcı emir açıp iptal ediyor → `TmeState` **yaratılmadı**, `TmeStandAttempt` satırı **yok**, çapa yazılmadı |
| **D17** | **F4b:** penceresi 2 gün gecikmiş kullanıcı → credit'ten önce `rollUserIfDue` koştu, kanıt **yeni pencereye** düştü, eski pencere borçla kapandı |
| **D18** | **Flag kapalı** (`TME_STAND_ENABLED=false`) → `TmeStandAttempt` satırı **yaratılmadı**, `TmeState.stand*` hepsi 0, `openStandAttempt` no-op |
| **A1** | **Ark serileşmesi:** aynı kullanıcıda ardışık 10 tick → `phaseMask` beklenen bitleri taşır; `⟨NEW⟩` sonrası mask `1`'e döner (**gerekçe: satır kilidi**, V5-15) |
| **A2** | **Faz 3 yalnız duruştan:** 5 dk boşluk + dönüş → `phaseMask & 4 == 0`; credit edilmiş kanıt sonrası `& 4 != 0` |
| **A3** | `⟨BURST⟩` ön şartı: mask'te ACC/STAND yokken bit 8 **yazılmaz** |
| **A4** | `⟨MONO⟩`: `loopRun >= 5 && steps >= 8 && (mask & 8)` üçü birden |
| **A5** | **F6:** `phaseOf(1)=1`, `phaseOf(2)=2`, `phaseOf(4)=3`, `phaseOf(8)=4`, `phaseOf(16)=5`; `phaseOf(19)=5` |

**Ek:** `rm -rf dist && npm run build` exit 0 · landed 58 TME testi + tüm faz suite'leri yeşil · **`tickTme`'nin sorgu sayısı ve ifade sayısı DEĞİŞMEDİ** (credit ayrı yolda — V5-16).

### FAZ 1b-0 — SAYI HİJYENİ
8. `grep -rn '%\.[01]f[KMB]' --include="*.swift" CryptoHighway` → **0 hit** (bugün 38).
9. Para/işlem/satın alma yüzeylerinde `formatToShortNumber` → **0 hit** (`CoinValue:143 formatVol` hariç — FACT-2 istisnası).
10. Cihaz build exit 0; `git diff --stat`'ta `MainTabView.swift` ve `AchievementCelebrationOverlay.swift` **HİÇ YOK**; `DamageBurstEmitter` gövdeleri **bit-birebir aynı**.
11. **LFA koşusu screenshot:** ekranda **hiçbir ham tally rakamı yok**; combo `1.2M` formunda; `STOP COUNTING` mantrası artık ham bir tally'nin üstünde belirmiyor; APS rakamı yok.
12. **Omegatsu modal screenshot:** SCORE ve PEAK APS **tam ve gruplu**, count-up çalışıyor; `+N P1X` tam.
13. **VoiceOver:** combo hero, score kapsülü ve APS HUD **tam değeri** okuyor.
14. **FACT kapısı:** `PositionsCard` PnL `$12,340.50`; `CoinValue` fiyat/değişim tam; `TerminalCashCard` bakiye tam; **stat pill / header çipindeki bakiyeler TAM (kısaltma yok — V5-6)**; IAP/Store fiyatları tam.
15. `SHOW EXACT COUNTS DURING PLAY` açık/kapalı → efor sayıları R2/R1; **FACT sayıları hiçbir konumda değişmiyor.**
16. **Instruments:** LFA koşusu 120Hz sabit, main thread ≤ 8,33 ms, yeni timer/`repeatForever` yok.

### FAZ 1b — iOS TME yüzeyleri
17. Cihaz build + kur + **zorla yeniden başlat**.
18. `git diff --stat`'ta `MainTabView.swift` ve `AchievementCelebrationOverlay.swift` **HİÇ YOK**; build exit 0.
19. Flag kapalı → Activity'de `TrueMindCard` **sıfır iz**, layout kayması yok.
20. Flag açık → kart render, tap → Hub; ladder 9 kademe + `minDays`; kilitli lig 9 `— · SEALED`.
21. **Screenshot:** `MindLeagueCrest` 9 varyant + taban-1 satırı + **hiçbir yerde `0`, `—`, "unranked" yok**; `TODAY: 2 SITTINGS` **bir kez**; oturuş pip'leri; borç/crest/extras 0'da görünmüyor.
22. **Forecast kapısı (V5-7):** kartta forecast **rakamsız** (`−1 RANK IN 7 DAYS`); Hub'da **mevcut skor ve projeksiyon birlikte tam**; hiçbir yerde projeksiyon tek başına rakamla basılmıyor.
23. **Duruş yüzeyi:** THE STANDING bölümünde **hiçbir yerde rakam yok** (yalnız yay + faz etiketi); `StandingOrdersView`'da emir fiyatı/adedi **birebir tam**; **`StandingOrdersView`'da hiçbir Offers/Founder/Caravan/IAP yüzeyi yok** (gözle doğrulanır).
24. **Ark kapısı (V5-4):** `standLifetime == 0` oyuncuda yay **4 çentik** (karanlık orta pip **YOK**); ilk kanıttan sonra yay **5 çentiğe** dönüyor; en kötü hâl `▁`; ark sıfırlanması **sessiz**.
25. **Pop kapısı (V5-5):** ark aktifken atılan pop'un `magnitude`'ü, ark kapalıyken aynı miktarda atılan pop ile **birebir aynı**; yalnız `header`/`subtitle`/`accent` farklı.
26. Lig up / seal → `AchievementCelebrationOverlay` **tek gösterim**, buton **CONTINUE** (`ctaRoute: nil`); düşüş → `THE FALL`, muted.
27. `TrueMindCard`'da ve hero'da `peakLeague` **görünmüyor**; DeedsMonument'ta `PEAK MIND` **ve** `THE STANDING` bandı görünüyor; lig 9'da plinth yazıtı **birebir**.
28. Leaderboard: picker'da **"Mind League"**; seçilince statik `ALL TIME` çipi.
29. **Instruments:** Activity scroll + Hub + StandingOrders 120Hz sabit, main thread ≤ 8,33 ms; `repeatForever`/timer yok; **AttributeGraph cycle uyarısı yok**.
30. Reduce Motion / `EffectsSettings` kapalı → glow ve reveal susuyor, sayılar aynen okunuyor. VoiceOver: hero **tek cümlede** lig, skor, kalan, şekil, **duruş**, borç, kapanış saatini okuyor.

### Doktrin denetimi (kabul kriteri)
31. **Taban 1** → hiçbir TME yüzeyinde `0`/`—`/"unranked" yok; `WILL` monoton. ✔
32. **+1 rekor** → `sessionTarget` günlük +1, tavansız, bağlayıcı. ✔
33. **Bölme bağlayıcı** → `planMet` şekil kapısını (`sittingsReached`) içeriyor; tek istisna `gathered`. ✔ (Y2)
34. **Dokuz gerçekten dokuz** → `tme.nine` `sittingsQualified >= 9` + `planMet`. ✔ (Y3)
35. **Nirvana ucuz değil** → lig 9 ≥300 kesintisiz gün + ≥%70 gather; **duruş bu kapıyı açmaz.** ✔
36. **Ölçü dürüst** → bir kullanıcı kararı = bir crest basamağı; servis-kapanışları ve flagged koşular rep yazmaz. ✔
37. **NASIL?** → her yüzeyde tam bir `askLine`, acıya göre öncelikli. ✔
38. **AGAIN** → yalnız sorunun yeniden sorulduğu yerlerde; pull-to-refresh nötr. ✔
39. **Borç** → yalnız hareketle ödenir, ekranda yazılı; **duruş borca dokunmaz**; eşik önceden görünür. ✔
40. **Duruş dürüst** *(v5, yeniden yazıldı)* → duruş **ardışık sonuçsuz denemedir**; tek park, paralel emir yığma ve park-et-unut **0 üretir**; kanıt makul fiyatlı, gerçek rezervasyonlu ve gerçekten dolabilir bir taahhütten doğar; kanıtsız gün derinliği sıfırlar; sayaç düşmez. **Ödülü TME'nin kendi para birimidir — ve hiçbir Gold/P1X/HXP/item yoktur.** ✔
41. **Beş faz bir ayna** → ark hiçbir şey vermez, kendi pop'unu atmaz, **`magnitude`'e dokunmaz**, leaderboard'a girmez, **kalıcı karanlık pip basmaz**. ✔
42. **6. Kural** *(v5, dürüstleştirildi)* → **ham tally yok; efor R1'de, tam sayı yalnız R2'de.** Doktrinin çekirdek mekanizması olan **birim yeniden tabanlama (RUNG / DECADE CIRCLE) v1'de UYGULANMIYOR** ve S14'e bağlıdır. ✔(kısmi, kayda geçti)
43. **Finansal dürüstlük** → para/fiyat/PnL/maliyet/girdi/güvenlik/uyarı/borç **ve bakiye** daima tam, hiçbir ayardan etkilenmiyor, VoiceOver tam okuyor. ✔
44. **Zincir** → `MOVEMENT → CHAIN → momentum → CREST → MIND SCORE → SEAL + LEAGUE`; paralel defter: `TAAHHÜT → SONUÇSUZ KAPANIŞ → AYNI YERDE TEKRAR → THE STANDING → WILL`. ✔

---

## 15. The Reader'a sorulacaklar

v3'ün **S1-S11** soruları **açıktır ve geçerlidir** (S3(b) ve S4 hâlâ **KOD-BLOKLAYICI**: rep arz tavanı ve MOVEMENT listesinin genişletilmesi).

**Kapananlar:** S5 (duruşun gövdesi → taahhüt kanıtı, v5'te **ardışık deneme**) · S6 (duruş ne verir → kendi defteri) · S8'in ikinci yarısı (lig 3 adı → `THE DIVIDING` kalır).

**v4'ten devam eden açıklar:** **S12** (`liveAPS` rakamı gerçekten kalkıyor mu?) · **S13** (ark eşik katsayıları: 0,6 / 0,35 / ±%25×5 / steps 2-4-8) · **S14** (combo hero tipografisi: `1.2M` / RUNG / DECADE CIRCLE — **6. Kural'ın çekirdeği buna bağlı**) · **S16** (`+N` tap pop'unun glifleşmesi; v1 varsayılanı **DEĞİŞMEZ**) · **S17** (duruş `mindScore`'a girmeli mi? v5 kararı **HAYIR**; alternatif: kendi ayrı rozet ekseni, leaderboard'a girmeden) · **S18** (gün ilanının Hub'da tam görünmesi) · **S19** (PAIN LOCATOR sınırı).

**Kapanan:** **S15** — FACT-BALANCE `+` işareti. **Cevap verildi: bakiye DAİMA TAM** (V5-6); `balance()` fonksiyonu yazılmaz.

**v5'in yeni soruları:**

**S20 — Makullük bandının genişliği.**
v5: `|price − ref| ≤ ref/4` (±%25) **veya** `price ∈ [low24h, high24h]`. Dar bant dürüst ama iddialı emirleri dışarıda bırakır; geniş bant dekoru içeri alır. **±%25 onaylanıyor mu, yoksa ±%10 (sert) ya da ±%50 (yumuşak) mı?** Not: bant değişse bile **geçmiş kanıtlar etkilenmez** (verdict donmuştur).

**S21 — Zincir penceresi 12 saat.**
`ANCHOR_OFFSET_HOURS`'a çapalandı. Daha kısa (ör. 3 sa) süreklilik iddiasını sertleştirir ama günün iki ucunda çalışan oyuncuyu cezalandırır; daha uzun (24 sa) zinciri gevşetir. **12 sa onaylanıyor mu?**

**S22 — `tme.unmoved` eşiği.**
`standRun >= 9` + günde 2 tavan + kanıtsız gün sıfırlaması ⇒ **en az 5 ardışık gün**. Doktrinin sayısı dokuzdur; ama duruş defterinde dokuz "gün" mü olmalı (⇒ eşik 18) yoksa dokuz "kanıt" mı (mevcut)? **Karar?**

**S23 — Duruşun kendi görünür ekseni.**
Duruş lige girmiyor (kalıcı). Ama `standPeak` yalnız Chronicle'da yaşıyor. **THE STANDING'in kendi kademeleri olmalı mı** (ör. 5 basamak: FIRST STAND → THE RETURN → THE UNMOVED → …), leaderboard'a **girmeden** ve hiçbir şey vermeden? (S17'nin kardeşi.)

---

## EK A — FAZ 2 reçetesi: `AchievementCTA` → `trueMindHub` (UYGULANMADI)

**v1'de UYGULANMAZ.** Kutlama CONTINUE'sunun Hub'a varması istendiğinde **tek commit'te üç dosya birlikte** değişir; aksi hâlde build kırılır:

1. `Components/Animations/AchievementCelebrationOverlay.swift:27-29` → `enum AchievementCTA { case orderHub; case trueMindHub }`
2. `View/MainTabView.swift` — **İKİ AYRI** default'suz switch (`:438-440` ve `:443-445`, ikisi de aynı `.onReceive(.achievementCTA)` gövdesinde). **Her ikisine de** `case .trueMindHub: router.pushTrueMind()`.
3. `MainFlowRouter.swift` — `case trueMind` + `pushTrueMind()`.

---

## EK B — v5'in doğruladığı kod iddiaları (tek bakışta)

| İddia | Doğrulama (bu turda Read/grep) |
|---|---|
| FAZ 1a-i landed, karanlık, kablosuz | `921be0a`; `src/features/tme/tme.service.ts` **1135 satır**; `tests/tme/tme.service.test.ts` 58 senaryo |
| İki oturuş sayacı gerçek | `schema.prisma:2995-2998` `sittingReached`/`sittingsReached` + `sittingQualified`/`sittingsQualified` |
| `planMet` kapısı | `tme.service.ts:389` `movements >= planVolume && (reached >= sessionsToday \|\| gathered)` |
| `willDays` tek satır | `tme.service.ts:395` (planMet) ve **`:405`** `if (movements >= 1) s.willDays += 1;` |
| `closeWindowInto` imzası + `ClosableDay` | `:365-373` (7 alan) ve `:376-405` |
| `rollUserIfDue` state update bloğu | `:523-540` (12 alan) · AGGREGATE dalı `:498-519` · `crestRun = 0` `:507` |
| `ensureTmeState` yalnız `tickTme`'den | `:299-315`, çağrısı `:594`; çapa `anchorHourFromFirstMovement` `:160-161` |
| Landed sabitler | `SITTING_GAP_SECONDS=750` `:55` · `ANCHOR_OFFSET_HOURS=12` `:62` · `CATCHUP_SEQUENTIAL_LIMIT=3` `:69` · `MOMENTUM_DAY_CAP=365` `:72` |
| `tickTme` transaction'ı kullanıcı başına serileşiyor | `:614-616` `SELECT 1 FROM "TmeState" … FOR UPDATE` |
| `grantSeals` post-commit | `:704`, fire-and-forget |
| **`createOrder` YOK** — gerçek ad | `market.deployment.service.ts:58` `export async function createMarketDeployment`; LIMIT dalı **`:327`** `if (result.type === 'LIMIT')` |
| **F1: `order` transaction'dan ÖNCE okunuyor** | `:362` (kullanıcı yolu) ve `:414` (sistem yolu); `cancelMarketDeploymentTx:438-447` `updateMany` claim'i güncel satırı **döndürmüyor** |
| **F2: üç rezervasyon şekli** | BUY+P1X → yalnız `reservedAmount` (`:151`, `reserveFunds:138`) · BUY+ITEM → `MarketItemReservation` (`:284-295`) + `reservedAmount` (`:237`) · SELL → `MarketItemReservation` (`:264-274`), `reservedItemId` (`:130`), `reservedAmount` **NULL** |
| İptalde rezervasyon `CANCELLED`'a çekiliyor (status filtresi kullanılamaz) | `:471-479` (BUY+ITEM), `:484-494` (SELL); item rezervasyonu **soft-lock** (`:466-470` notu) |
| KAPI 2 kolonları mevcut | `schema.prisma:1983-1985` `reservedItemId String?`, `reservedAmount Decimal?` |
| KAPI 1 referansı mevcut | `schema.prisma:1947` `lastPrice Decimal?`, `:1950-1951` `high24h`/`low24h`; `createMarketDeployment:64-67` `techNetwork`'ü zaten yüklüyor |
| Matcher yalnız açık emirlere dokunuyor (terminal satır donuk) | `matching.engine.ts:69` `status: { in: [OPEN, PARTIAL] }`; cancel claim'i de aynı filtre (`:441`) |
| Emir listeleme/iptal route'ları var | `market.deployment.route.ts:70` POST, **`:71` GET `/deployments`**, **`:89` DELETE `/deployments/:id`** |
| Expiry yolu | `src/jobs/market.deployment.expiration.job.ts:52` → `cancelMarketDeploymentBySystem(order.id, now)` |
| `MarketDeployment` indeksleri yeterli | `@@index([userId, status])`, `@@index([type, status, expiresAt])` |
| `ExchangeOrder` yetersiz | yalnız `listedAt`/`soldAt`; `cancelledAt` YOK, `expiresAt` YOK |
| **iOS'ta emir yüzeyi YOK (R25)** | `CryptoHighway/ViewModel/MarketPlaceViewModel.swift:219` yalnız `createOrder`; `listMyOrders`/`cancelOrder` **grep: 0 hit** |
| LIMIT emri varsayılan expiry | `CryptoHighway/View/Main/Terminal/NewTerminalViewModel.swift:294` `"2099-12-31T23:59:59Z"` → `:296` `createOrder(...)` → `:305-311` `RealizePayload("ORDER CREATED")` |
| `MainTabView` iki exhaustive switch | `:438-440`, `:443-445`, ikisi de tek `case .orderHub:` |
| Kanonik formatter floor kullanıyor | `SymbolFormatting.swift` `floor(shortVal * 10) / 10.0` |
| Ham Double sızıntısı | aynı dosya `:180-181` `return isInteger ? String(Int(num)) : String(num)` |
| PnL para yüzeyinde kısaltılıyor | `PositionsCard.swift:45-46` `"$\(formatToShortNumber(pnlUsd))"` |
| 38 half-up sitesi | `grep -rn '%\.[01]f[KMB]' --include="*.swift" CryptoHighway` → 38 |
| `LFAStore.formatCombo` half-up | `Model/LFAStore.swift:193-198` |
| `LFAPlayView` ham combo + mantra çelişkisi | `:318-322` `STOP COUNTING / JUST ATTACK`; `:800` `Text(lfaStore.rawCombo)` 72pt; `:682` `Text("\(liveAPS)")` |
| Ölü kod | `:1120` `computeLiveComboMul`, `:1128` `formatBigMul` |
| `SessionHeatTracker` deseni | `Utils/SessionHeatTracker.swift:23` `static let shared`, `:62` `projectedBandLabel` — `@Published` yok |
| `RealizePayload` alanları | `heroText`/`subtitle`/`header`/`amount`/`magnitude`/`tone`/`accent`/`sound`/`duration`; `RealizeMagnitude.forAmount` **miktardan** türetir (V5-5'in gerekçesi) |
| Omegatsu modal count-up | `LFAOmegatsuResultHost.swift:471-512` `CountingText`, `:886` `formatScoreNumber`, `:1068` `SessionHeatTracker.shared.registerWin()` |
| `pnlHeat` zarar 3× yakıyor | `PositionsCard.swift:64-72` — zarar `/100`, kâr `/300` |

---

_Kayıt disiplini: bu belge `TME_STREAK_DESIGN_V4.md`'nin yerine geçer. Sonraki sorgu turları bu dosyanın üstünde çalışır; her tur §0'a yeni bir alt bölüm ekler. Belge git ile versiyonlanır; her tur bir commit'tir._
