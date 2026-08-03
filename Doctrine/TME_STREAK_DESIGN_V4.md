# TME STREAK ENTEGRASYON TASARIMI — v4

_Baş mimar sentezi · v3 gövdesi + 4. tur (doktrin 6. KURAL · DURUŞUN ÖLÇÜSÜ · OTURUŞUN BEŞ FAZI) · Doktrin belgesi (`Doctrine/TRUE_MIND_EDUCATION.md`) tamamen okundu · v3 (1226 satır) tamamen okundu · aşağıdaki her kod iddiası bu turda Read/grep ile yeniden doğrulandı._

**Bu belge v3'ün yerine geçer.** Uygulayıcı ajan yalnız bunu okur. `TME_STREAK_DESIGN.md` / `_V2.md` / `_V3.md` tarihsel kayıttır — v3'ün gerekçe metinleri (H1-H7, BLOKE-1..3, ORTA-4..6, DÜŞÜK-7..12 tartışmaları) orada durur; v4 onların **sonuçlarını** taşır.

**FAZ 1a-i ARTIK KARANLIKTA CANLIDIR** (`CryptoHighwayServer` `921be0a`, 58/58 test). v4 bunun **üstüne additive** gelir: landed alan adları, fonksiyon adları ve SQL şekli **değiştirilmez, yeniden adlandırılmaz.**

---

## 0. v4 revizyon kaydı

Bu tur bir **genişleme** turudur, sertleştirme değil. Doktrinde üç yeni madde açıldı ve üçü de v3'ün açık bıraktığı yerlere birebir oturdu:

| Doktrin maddesi | v3'teki hâl | v4'teki hâl |
|---|---|---|
| **6. KURAL — SAYMA YOK, GÖRSEL ÖLÇEKLENDİRME VAR** | yok (kural henüz kayda geçmemişti) | **§7b SAYI POLİTİKASI** — oyun geneli; finansal dürüstlük sınırı pazarlıksız çizildi |
| **DURUŞUN ÖLÇÜSÜ = POZİSYON** | §6 **ERTELENDİ** (S5 bekliyordu) | **§6 DOLDU** — açık taahhüt + beş kapı; boşta-bekleme çiftliği yapısal olarak imkânsız |
| **OTURUŞUN BEŞ FAZI** | yok | **§6b** — 4 INT kolon, sıfır yeni sorgu, ark hiçbir şey VERMEZ |

### 0.0 4. tur kapanış tablosu

| Kod | Karar | Nerede |
|---|---|---|
| **V4-1** | **DURUŞ ÖLÇÜLÜYOR.** Ölçü = **açık taahhüt** (`MarketDeployment` LIMIT), beş VE'li kapı; kanıt **beklerken değil DÖNERKEN** kristalleşir (K5). S5'in cevabı **E — attestation değil, TAAHHÜT KANITI**. `POST /tme/hold` **yoktur ve kalıcı olarak yasaktır** | §6 |
| **V4-2** | **DURUŞ TEK ŞEY VERİR: `willDays += 1`.** Plana, borca, streak'e, `mindScore`'a, lige, `sittingsReached/Qualified`'a **hiçbir etkisi yok**. S6'nın cevabı **C — ne tutar ne ilerletir**; kendi kalıcı defterini yazar | §6.5 |
| **V4-3** | **SAYAÇ DÜŞMEZ, POZİSYON BOZULURSA OTURUŞ SIFIRLANIR.** `standLifetime`/`standPeak` monoton; `standRun` bozulmada dahilen 0'a döner ve **ekranda hiçbir zaman rakam olarak basılmaz** (taban-1 yasağıyla çelişki böyle çözülür) | §6.4 |
| **V4-4** | **BEŞ FAZ ÖLÇÜLÜYOR — ama ark bir AYNADIR, para birimi değil.** Hiçbir şey vermez; `phaseMask` monoton bit-OR, mevcut tek atomik UPDATE'in içinde türetilir. Yeni statement yok, yeni round-trip yok | §6b |
| **V4-5** | **BİR BOŞLUK ASLA BİR DURUŞ DEĞİLDİR.** Faz 3 (İLK DURUŞ) yalnız **credit edilmiş duruş kanıtından** türetilir — ne EWMA oranından ne süre eşiğinden. Doktrin (B)(1) *"çabasız bir bekleyiş YOK"* bu tek kararla korunur | §6b.3 |
| **V4-6** | **SAYI POLİTİKASI = iki cümle.** (1) *Biten sayılır, süren sayılmaz.* (2) *Oyuncunun yanlış bilmekten ZARAR göreceği her sayı, fazdan bağımsız, daima tam ve doğrudur* — ve (2) daima (1)'i ezer | §7b.1 |
| **V4-7** | **FİNANSAL DÜRÜSTLÜK SINIRI (LEDGER LINE)** on maddeyle, test edilebilir hâlde yazıldı. Para/fiyat/PnL/maliyet/girdi/ödül-miktarı/güvenlik/uyarı/borç/dışa-aktarım **asla ölçeklenmez, asla gizlenmez, asla yuvarlanmaz, hiçbir ayardan etkilenmez** | §7b.2 |
| **V4-8** | **AŞAĞI YUVARLAMA YASASI.** Kazanılan → **FLOOR**; borçlanılan/kalan → **CEIL**; para → **hiçbiri**. Bugün kodda **38** adet half-up (`%.1fK/M/B`) sitesi var ve bazıları **para yüzeyinde kaybı oyuncunun lehine hafifletiyor** — v1 fix | §7b.4 |
| **V4-9** | **ÜÇ GERÇEK BUG bulundu ve v1'e alındı** (hepsi para yüzeyi): `SymbolFormatting` ham-Double sızıntısı · `PositionsCard` PnL kısaltması · yerel half-up kopyaları. Ayrıca ölü kod (`computeLiveComboMul`/`formatBigMul`) | §7b.7, §13 |
| **V4-10** | **LANDED KODLA HİZALAMA (zorunlu).** v3'ün `sittingsQualified` tek-sayaç modeli landed kodda **ikiye ayrılmış** (`sittingsReached` = planMet kapısı, süre şartsız; `sittingsQualified` = yalnız mühürler, ≥750 sn). v4 **landed adları kullanır**; v3'ün §2.3 formülü buna göre düzeltildi | §0.1 |
| **V4-11** | **FAZ PLANI YENİDEN BÖLÜNDÜ.** 1a-i ✅ LANDED · 1a-ii kablo/cron/leaderboard · **1a-iii DURUŞ + ARK (yeni, tek oturum, karanlık)** · **1b-0 SAYI HİJYENİ (yeni, iOS-only, TME flag'inden bağımsız, hemen değer üretir)** · 1b iOS yüzeyleri · 1c doğrulama | §11 |
| **V4-12** | **RUNG/DECADE-CIRCLE/`+N`-glif ERTELENDİ.** 6. Kural'ın v1 gövdesi mevcut kanonik `formatToShortNumber` ile kurulur; iki-parçalı mantis+basamak tipografisi ve damage-burst glifleştirmesi The Reader'ın kararına bağlandı (S12, S14, S16) | §7b.5, §15 |

### 0.1 LANDED KODLA HİZALAMA — v3'ten üç sapma (bağlayıcı)

`src/features/tme/tme.service.ts` dosya başlığında pinlenmiş üç düzeltme **v4'ün normatif metnidir**. v3 metni bu üç noktada **geçersizdir**:

**(Y1) CUMA SAYIMI.** v3 §10'un kapalı formu `floor((n + ((5 − w) mod 7)) / 7)` **aritmetik olarak yanlıştır** (7 başlangıç gününün 6'sında). Landed doğru form — `d = (5 − w) mod 7` iken:
```
fridays = floor( (n + 6 − d) / 7 )
```
`countFridayWindows` bu hâliyle yazılı ve üç karşı-örnekle test edilmiş. **v4 bu formu kullanır.**

**(Y2) OTURUŞ SAYACI İKİYE AYRILDI — v4'ün planMet formülü budur.** v3'ün H1+H2 bileşimi, `sessionTarget = 1` olan yeni oyuncuda bölme yolunu fiilen ULAŞILAMAZ yapıyor ve *"oturuşu 750 sn'ye taşımak için bekle"* teşviki kuruyordu — yani §12 madde 18'in ("minimum süre şartı YOK") ihlali. Landed hâl:

| Alan | Şart | Nereye gider |
|---|---|---|
| `sittingsReached` | hedefe ULAŞMIŞ oturuş — **SÜRE ŞARTSIZ** | **`planMet` kapısı** |
| `sittingsQualified` | hedefe ulaşmış **VE** ≥750 sn sürmüş | **YALNIZ mühürler** (`tme.twice`, `tme.nine`) |

```
planMet = movements >= planVolume
          AND ( sittingsReached >= sessionsToday   OR   gathered )
```
(v3 §2.3'ün formülündeki `sittingsQualified` → **`sittingsReached`** olarak okunur. Kod bu hâliyle canlıdır: `tme.service.ts:388`.)

**(Y3) `tme.nine` predicate'i `== 9` DEĞİL `>= 9`.** `== 9` on nitelikli oturuş yapan oyuncudan mührü geri alırdı — monotonluk ihlali. `grantSeals` çağrı noktası da pinlendi: `tickTme`'nin transaction'ı **COMMIT olduktan SONRA**, aynı fire-and-forget try içinde.

### 0.2 v3'ten aynen taşınan değişmezler

Tavansız +1 merdiveni (bağlayıcı, `planMet`'in içinde) · tavansız borç cezası · **taban 1 ve hiçbir yerde 0 glifi** · borç **yalnız hareketle** ödenir (para/reklam/VIP/Pass **asla**) · freeze/repair/revive **kalıcı yasak** · faiz/bileşik ceza yok · TME hiçbir Gold/P1X/HXP/item vermez · mühürler claim'siz · sıkıntı yüzeylerinde satış yasağı · tepe lig **THE READER DEĞİL** · FightArena MOVEMENT **değil** · uyku mekanize edilmez · LFA sayısalları **donuk** · `MainTabView` köküne reaktif kaynak yok ve `AchievementCTA` enum'una **dokunulmaz** (BLOKE-1) · server-authoritative + idempotent · 120Hz.

### 0.3 Sulandırma beyanı — v4

**Hiçbir sertlik geri alınmadı.** v4 üç yeni ölçü ekler ve üçü de **sıfır ödül** verir:
- Duruş: yalnız `willDays += 1` (zaten "istemek" defteri). Plan/borç/streak/lig/mindScore'a **temassız**.
- Ark: **hiçbir şey** vermez — kendi pop'unu bile atmaz.
- Sayı politikası: bir görüntü kuralıdır; hiçbir mekaniği, eşiği, ödülü değiştirmez.

**v4'te SERTLEŞEN iki yer:**
1. **Boşta bekleme artık açıkça, yapısal olarak ödüllendirilemez hâle geldi** (K5 + B2). v3'te duruş yoktu; şimdi var ve çiftlenemez.
2. **Para yüzeylerinde yuvarlama disiplini** yasa hâline geldi: hiçbir yuvarlama oyuncunun lehine olamaz. Bu, bugün canlı olan bir yanlışın düzeltilmesidir.

**Kalıcı olarak reddedilenler listesine v4'te eklenenler:** `POST /tme/hold` ve her türlü attestation butonu · duruş süresinin **birikimi** (yalnız eşik) · likidasyonun duruş kanıtı sayılması · duruşun/arkın leaderboard'a veya lige girmesi · gerçek bakiye/fiyat/PnL/IAP rakamlarının ölçeklenmesi, gizlenmesi veya bulanıklaştırılması.

---

## 1. Özet

**Kurucu teşhis (değişmedi):** bugünkü `UserMissionProgress.currentStreak` **uygulamayı açmakla** artıyor (`auth.ts:86` → `ensureDailyStreak` → `recordActivity(userId,'EXECUTE',0)`) ve aynı alan LFA'nın **donuk** ekonomisini besliyor → dokunulamaz.

**Karar: sayısala dokunma, anlamı ayır.**

| | Ad | Ne söyler | Kod |
|---|---|---|---|
| Mevcut | **PRESENCE** | "Geldin." | `currentStreak` — **tek satır kod değişmez** |
| Yeni | **TRUE MIND** (THE PLAN) | "Yaptın." | `TmeState` / `TmeDay` / `TmeSealGrant` — **LANDED** |
| **v4** | **THE STANDING** | "Başaramazken bırakmadın." | `TmeStandProof` + `TmeState.stand*` — additive |

**Zincir birebir kurulur:** `günlük görev (MOVEMENT) → streak (CHAIN) → momentum (streakDays) → hız (CREST) → zihinsel seviye (MIND SCORE) → rozet ve lig (SEAL + MIND LEAGUE)`.

**v4'ün eklediği ikinci, paralel zincir:** `açık taahhüt → dönüş (K5) → duruş kanıtı → THE STANDING (kalıcı defter) → willDays`. Bu zincir **birinciye hiç karışmaz** — kesişimleri yalnız `willDays`tir, yani "istemek".

### 1.1 Hakem kararları — v4 deltası

| Konu | v3 | v4 |
|---|---|---|
| **Duruş** | ERTELENDİ | **ÖLÇÜLÜYOR** — açık taahhüt, beş kapı, dönüşte credit (§6) |
| **Duruş ne verir** | — | **yalnız `willDays +1`** (S6 = C) |
| **Duruş nasıl kanıtlanır** | attestation (ürün riski) | **oyuncu hiçbir şey beyan etmez** — girdi zaten sunucunun kendi yazdığı satırdır (S5 = E) |
| **Beş faz** | — | **türetilmiş, salt-okunur ayna** (§6b) |
| **Performans sırasında sayı** | tanımsız | **yok ya da ölçeklenmiş** (§7b) |
| **Performans sonrası sayı** | tanımsız | **tam sayı + analiz + feedback ZORUNLU** (§7b) |
| **Para yüzeyinde sayı** | tanımsız | **DAİMA TAM — pazarlıksız** (§7b.2) |
| `sittingsQualified` planMet kapısı | evet | **hayır — `sittingsReached`** (Y2, landed) |
| Lig 3 adı | `THE DIVIDING` | **`THE DIVIDING` kalır** — duruş kendi defterini yazdığı için lig adı taşınmaz (S8'e cevap) |
| Mühür sayısı | 12 | **14** (+`tme.first_stand`, +`tme.unmoved`) |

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

Guard **`source` üzerinden değil, üretilen `closeReason` üzerinden** kurulur — landed `isMovementCloseReason(closeReason)` (`tme.service.ts:115`) tek gerçek kaynaktır. `memoryCore.service.ts:948` (source'suz → `MANUAL`) ve `activeMission.controller.ts:114` (`MARKETPLACE` → `MANUAL`) **sayılır**; `memoryCore.service.ts:950` (`'MISSION'` → `SIGNAL_CLOSE`) sayılmaz.

**Dışlama yasası:** *rep, oyuncunun o an verdiği bir karardan doğar.* `LIQUIDATION` / `SIGNAL_CLOSE` / `TAKE_PROFIT` / `STOP_LOSS` bu yüzden dışarıdadır (S4 hâlâ açık).

### 2.2 PLAN — DIVISION fazı

```
sessionsToday = (weekdayUtc(dayKeyUtc) === 5) ? 3 : 2      // YAKLAŞIM (H5), garanti değil
sessionTarget = TmeState.sessionTarget                      // 1'den başlar, TAVANSIZ, asla azalmaz
planVolume    = sessionsToday × sessionTarget
```

**Oturuş:** `gap ≤ 750 sn` aynı oturuş; `> 750 sn` yeni oturuş (`sittingStartedAt = now`). Sabit landed: `SITTING_GAP_SECONDS = 750`.

**İki oturuş sayacı (Y2 — landed):**
```
ULAŞMIŞ  (sittingsReached)   = oturuşun volume'ü >= sessionTargetSnap             → planMet kapısı
NİTELİKLİ(sittingsQualified) = ULAŞMIŞ  VE  (lastMovementAt − sittingStartedAt >= 750 sn) → yalnız mühür
```
Her ikisi de oturuş başına **tam bir kez** artar (`sittingReached` / `sittingQualified` bayrakları; oturuş değişince `false`).

**Cuma bir yaklaşımdır.** Sistem oyuncunun yerel saatini hiç bilmez (tz-shopping engeli). UTC+13 karşı-örneği v3 §2.2'de kayıtlıdır ve geçerlidir. S7(b) açık.

### 2.3 DIVISION → GATHERING — KAPI

```
planMet = movements >= planVolume
          AND ( sittingsReached >= sessionsToday   OR   gathered )

gathered = crestVolumeDay >= planVolume        // günün en büyük kesintisiz oturuşu, HACİM cinsinden
```

**Monotonluk korunur:** `movements`, `sittingsReached`, `crestVolumeDay` üçü de hareketle **yalnız artar**; hiçbir ek hareket bir günü MET'ten BROKEN'a çeviremez.

| Gün | `debt` | Zincir |
|---|---|---|
| Hacim eksik | `+= planVolume − movements` | kırılır |
| Hacim tam, **şekil eksik** | `+= 0` | **kırılır** |

Borç **yapılmamış işi** izler; zincir **disiplini** izler. Şekil eksikliği asla sürpriz değildir: oturuş pip'leri ve `askLine.shape` günün başından itibaren görünür.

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
Ekstra **verilendir**: asla borç üretmez, asla zorunlu değildir, karşılanmaması zinciri kırmaz. Borç varken fazlalık önce borcu yakar → borçlunun ekstra merdiveni **donar**.

### 2.6 Gün kapanışı — iki sonuç, üçüncüsü yok

| Durum | streakDays | sessionTarget | extraTarget | crestRun | debt | willDays |
|---|---|---|---|---|---|---|
| **PLAN MET** | **+1** | **+1** | +1 *yalnız* `extras ≥ extraTargetSnap` | roll'da dokunulmaz | overflow ile ödendi | **+1** |
| **BROKEN** | **= 1** (taban) | değişmez | değişmez | **= 0** (roll'da) | `+= max(0, planVolume − movements)` | **+1 *yalnız* `movements ≥ 1` VEYA (v4) `standProofs ≥ 1`** |

**v4'ün TEK satırlık değişikliği** (`tme.service.ts:405`):
```ts
// ÖNCE:  if (movements >= 1) s.willDays += 1;
// SONRA: if (movements >= 1 || standProofs >= 1) s.willDays += 1;
```
Doktrin çapası §10b: **"Ve durmak da bir harekettir."** v3 §6'nın açıkça kayda geçirdiği boşluk (*"hiç hareket edemeyen gün oyuncuya hiçbir şey vermez"*) **hiçbir şeyi affetmeden** kapanır.

**Vazgeçme satırı yoktur.** `streakDays` 0'a düşmez; tabanı 1'dir.

**Yazım yerleri (landed, ORTA-5):** `crestRun` yükselişi / `crestLifetime` / `mindScore` / `league` **terfisi** / `peakLeague` → `tickTme`'nin 5. ifadesinde **anında**. `crestRun` sıfırlanması / `league` **düşüşü** / `leagueSlipping` → **yalnız roll'da**.

### 2.7 MIND SCORE

```
momentum   = min(streakDays, 365) × 8                              // 8 … 2920 (TAVANLI)
gatherNum  = min(crestRun, planVolume)
speedBoost = floor( momentum × 3 × gatherNum / (2 × planVolume) )  // = momentum × 1,5 × oran
positive   = momentum + speedBoost                                 // max 7300
debtPenalty= debt × 6                                              // TAVANSIZ
mindScore  = max(1, positive − debtPenalty)                        // taban 1
```

**Duruş `mindScore`'a GİRMEZ** (V4-2). Girseydi §2.7'nin tüm kalibrasyonu (lig 9 = ≥300 gün + ≥%70 gather) çöker ve nirvana ikinci bir kapıdan ucuzlardı. Duruş kendi kalıcı defterini yazar; zihinsel seviyeye dokunmaz. Bu, `mindScore`'a girmesinin **ertelenmesi** değil, **v4'ün kararıdır**; yeniden değerlendirme S17'ye bağlıdır.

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

**Lig 3 `THE DIVIDING` kalır** (S8'e v4 cevabı): duruş artık ölçülüyor ama **lige girmiyor**; ligin adını duruşa vermek, ölçmediği bir şeyi ölçüyormuş gibi göstermek olurdu. Duruşun adı **THE STANDING**'dir ve kendi bölümünde yaşar.

**Yükseliş anında** (`tickTme` 5. ifadesi — *"why wait, just attack"*). **Düşüş yalnız roll'da, roll başına en fazla 1 kademe**, önce `leagueSlipping` uyarısı: `SLIPPING · HOLD: 3 MOVEMENTS`. Lig 1 tabandır. `peakLeague` asla düşmez (yalnız DeedsMonument/Chronicle'da).

**FORECAST LINE** her TME yüzeyinde daimî: `IF NOTHING MOVES: 7 DAYS → 612 · THE TRACKING (−1 RANK)`. Bu satır **daima tam sayıdır** (§7b.2 madde 9).

**Leaderboard:** mevcut `leaderboards?title=streak` stub'ı `TmeState.mindScore desc, userId asc` ile doldurulur; kozmetikler `decorateLeaderboardRows(rows)` helper'ına çıkarılarak biner (`leaderboard.service.ts:388-500`). `extractPeriodFromQuery` çağrılır, `periodType` **atılır**, yalnız `periodQueryRest` kullanılır. Salt-okunur, polled, ödülsüz, callout/chat yok.

**Duruş ve ark leaderboard'a HİÇ girmez** (kalıcı red).

---

## 4. Rozetler — SEALS (12 → 14)

Yeni rozet sistemi kurulmaz: mevcut `Achievement` katmanına `AchievementCategory.streak` olarak girer; `AchievementsViewModel.recompute` + `AchievementCelebrationOverlay` + `worn.sting` yolu aynen. **Tüm TME kutlamaları `ctaRoute: nil`** (BLOKE-1).

Landed `TME_SEAL_CODES` (12) **aynen kalır**; v4 iki kod ekler:

| Seal | Kanıt | Milestone |
|---|---|---|
| `tme.want` | `willDays >= 1` | – |
| `tme.first_plan` | ilk `planMet` | – |
| `tme.twice` | bir günde `sittingsQualified >= 2` (**nitelikli**, ≥750 sn) | – |
| `tme.friday` | Cuma penceresinde plan tamam | – |
| `tme.extra_seven` | 7 farklı günde `extras >= 1` | – |
| `tme.week_unbroken` | 7 ardışık gün `planMet` **ve** `extras >= extraTargetSnap` | ✔ |
| `tme.nine` | bir günde `sittingsQualified >= 9` **VE** `planMet` (Y3) | ✔ |
| `tme.gathering` | `gatheredHeld == true` (toplama oturuşu ≥750 sn) | ✔ |
| `tme.debt_cleared` | `debt`, ≥1 tam plan iken 0'a döndü | ✔ |
| `tme.hundred` | `crestLifetime >= 100` | ✔ |
| `tme.return` | kırılmadan sonra 7 ardışık `planMet` | ✔ |
| `tme.eternity` | Lig 9 | ✔ |
| **`tme.first_stand`** *(v4)* | ilk `creditedAt != NULL` duruş kanıtı | – |
| **`tme.unmoved`** *(v4)* | `standRun >= 9` (gün tavanı 2/3 ⇒ **≥4 kesintisiz gün** ister) | ✔ |

**Mühür ≠ para.** Otomatik basılır, claim yoktur, Gold/P1X/HXP/item vermez. `TmeSealGrant @@unique([userId, sealCode])` tek savunmadır. İlk `getTmeHome` mühürleri **sessiz seed** eder (`HighwayPassViewModel.checkTierUp:73-79` deseni).

`AchievementsViewModel.swift` 12 → **14**.

---

## 5. Borç sistemi

**Yazılma:** günün planı pencere açılışında tam sayıyla ilan edilir; kapanışta `debt += max(0, planVolume − movements)`. `TmeDay.debtWritten` kalıcı iz. Şekil-kırığı gün **borç yazmaz**.

Doktrin §10b *"borç yazmak da bir harekettir"* → ledger'ın **dilinde** onurlandırılır: `DEBT WRITTEN · 6` — *"This is movement. It is not quitting."* **Bu satır kaldırılamaz.**

**Ödeme sırası:** `gelen MOVEMENT (volume) → 1) bugünün PLAN'ı → 2) DEBT → 3) EXTRA`.

**Tek transaction, sabit kilit sırası (landed):**
```
BEGIN
 (1) SELECT ... FROM "TmeState" WHERE "userId"=$u FOR UPDATE;   -- KİLİT HER ZAMAN ÖNCE TmeState
 (2) UPDATE "TmeDay" SET ... RETURNING ...                       -- hareket + oturuş + crest (§10)
 (3) overflowTotal  = max(0, movements_new − planVolume)
     targetDebtPaid = min(state.debt + day.debtPaid, overflowTotal)
     deltaDebt      = targetDebtPaid − day.debtPaid              -- daima >= 0 (monoton)
     targetExtras   = overflowTotal − targetDebtPaid
     UPDATE "TmeDay" SET "debtPaid"=$targetDebtPaid, "extras"=$targetExtras
       WHERE ... AND "debtPaid" <= $targetDebtPaid;
 (4) UPDATE "TmeDay" SET "planMet"=true
       WHERE ... AND "planMet"=false AND "movements">="planVolume"
         AND ("sittingsReached" >= "sessionsToday" OR "gathered"=true);   -- Y2
 (5) UPDATE "TmeState" SET "debt"=GREATEST(0,"debt"−$deltaDebt), "crestRun"=GREATEST(...),
       "crestLifetime"=GREATEST(...), "mindScore"=$mindScore,
       "league"=GREATEST("league",$leagueFromScore), "peakLeague"=GREATEST(...)
       WHERE "userId"=$u;
COMMIT
```

**Kalıcı, ekranda yazılı yasa:**
> **`DEBT IS PAID IN MOVEMENT ONLY. IT CANNOT BE BOUGHT.`**

Gold, P1X, item, reklam, VIP, Highway Pass premium, IAP — **hiçbiri borca dokunmaz**. Freeze/repair/revive **yoktur**. Faiz yok, bileşik ceza yok. Borç hiçbir ekranı, ödülü, drop'u, satın almayı **kilitlemez** — yalnız `mindScore`'u düşürür.

**Eşik önsezisi:** `CLEAR` (debt==0, panel hiç render olmaz) → `PRESSED` (`debt >= 3×planVolume`) → `THRESHOLD` (`debt >= 9×planVolume`, `THE THRESHOLD IS REAL` + `AT YOUR PACE (7d): 47 DAYS TO CLEAR`). `m > 140` → `140 DAYS WAS HIS NUMBER. YOURS IS <m>.` İkinci borcu yazmadan **önce** uyarı: `WRITING A SECOND DEBT`. **Bu sayıların hepsi daima tamdır** (§7b.2 madde 9-10).

**Duruş borca DOKUNMAZ** (V4-2). Duruşla borç ödemek, borcun "hareketle ödenir" yasasının kılık değiştirmiş ihlali olurdu.

---

## 6. DURUŞ — ÖLÇÜLÜYOR (v3'te ERTELENMİŞTİ)

Doktrin (2026-08-03, **Duruşun ÖLÇÜSÜ — pozisyon**):

> *"Kalkamadığım yerde deniyorum ama kalkamamaya devam ediyorum… **Çabasız bir bekleyiş YOK** — istemekten ve denemekten vazgeçmiyorum."*
> *"**Sayaç düşmez — kaçtaysam ordayımdır. Ama pozisyon bozulduysa 0'dan başlarım.**"*

v3'te duruş ertelenmişti çünkü iki gövde de kusurluydu: pasif zaman damgası **yalan ölçüyordu**, attestation **ürün riski** taşıyordu. Doktrinin bu maddesi **üçüncü bir gövdeyi** mümkün kıldı ve v4 onu uygular.

### 6.1 İki tanım

**POZİSYON = AÇIK TAAHHÜT.** Sunucuda satırı olan, kıt bir kaynağı kilitleyen, **oyuncunun başlattığı** maruziyet:

| Kod | Kaynak | Kilitlenen | Kanıt alanları (kodda doğrulandı) |
|---|---|---|---|
| **P1** | `MarketDeployment` `status ∈ (OPEN, PARTIAL)` | P1X/USD rezervasyonu **veya** `MarketItemReservation` | `createdAt` · `cancelledAt` · `expiresAt` · `filledQuantity` · `status` |
| **P2** | `ActiveMission` `status = OPEN` | margin (`energyP1x`) risk altında | `openedAt` · `closedAt` · `closeReason` |

**BOZULMA = DURMAYI BIRAKMAK.** Kaybetmek değil, tasfiye olmak değil, zarar etmek değil:

- **B1 (gün içi, anlık):** açık taahhüt sayısı **0** VE son taahhüt kapanışından bu yana **> 750 sn** (`SITTING_GAP_MS`) → duruş bozuldu. *Pozisyona 12,5 dakika içinde geri dönmedin.*
- **B2 (roll'da):** kapanan pencerede `standProofs == 0 AND movements == 0` → duruş bozuldu. *İçinde hiçbir şey olmayan gün.* **B2 olmadan** tek bir toz emri park edip sonsuza dek bozulmamak mümkündü; kapatıldı.

Bozulma **cezalandırmaz**: borç yazmaz, streak'e dokunmaz, `mindScore`'a dokunmaz. Yalnız duruş **derinliğini** taban'a döndürür.

### 6.2 DURUŞ KANITI — beş kapı, hepsi VE'li

Bir `MarketDeployment` LIMIT emri şu beşi **birden** geçerse **tam 1** duruş kanıtıdır:

| # | Kapı | Sunucu testi | Neden |
|---|---|---|---|
| **K1 · TAAHHÜT** | `type = 'LIMIT'` ve kapanışta bir rezervasyon satırı vardı | kıt kaynak kilitlendi | boşta durmak taahhüt değildir |
| **K2 · DURDU** | `closedAt − createdAt >= 750_000 ms` — **EŞİK, BİRİKİM DEĞİL** | 750 sn de 86.400 sn de **1** kanıt üretir | duruş süre biriktirmez |
| **K3 · SONUÇSUZ** | `filledQuantity == 0` | hiçbir ödül üretmedi | dolan emir bir **sonuçtur**, duruş değil |
| **K4 · KAPANIŞ OLAYI** | `status → CANCELLED` (oyuncu iptali **veya** expiry job) | kesikli olay, damga sunucudan | pasif zaman damgası yok |
| **K5 · TEKRAR DENEDİ** | kanıt `creditedAt = NULL` yazılır; **sonraki** `tickTme` **ya da sonraki taahhüt açılışı** onu credit eder; roll'da credit'siz kalan **imha edilir** | *"çabasız bir bekleyiş YOK"* | **çiftliği öldüren kapı** |

**K5 tek başına idle-farming'i imkânsız kılar.** Emri bırakıp gitmek asla sayılmaz: kanıt ancak oyuncu **geri dönüp denemeye devam ettiğinde** kristalleşir. Doktrin birebir: *"kalkamadığım yerde deniyorum ama kalkamamaya devam ediyorum"* — **kanıt = dönüş.**

**v3'ün kalıcı reddi ihlal edilmedi.** v3 §6, "pasif zaman damgasından türetme"yi kalıcı reddetti (bir `ExchangeOrder` ilanı günde 86.400 sn duruş üretiyordu). **Reddedilen şey BİRİKİMDİ.** Burada süre bir **kapıdır**, bir miktar değil; bir taahhüt en fazla **bir** kanıt verir (`@@unique([sourceKind, sourceId])`).

**`ExchangeOrder` v4'te de KAYNAK DEĞİL — kodla çapalı gerekçe.** `prisma/schema.prisma` `model ExchangeOrder`: yalnız `listedAt` / `soldAt`; **`cancelledAt` YOK, `expiresAt` YOK**, iptal yolu hiç yok (`exchange.service.ts` yalnız `LISTED` ve `SOLD` yazar). K2/K4 **hesaplanamaz**. Dışarıda kalır.

**`ActiveMission` v1'de kanıt ÜRETMEZ (yalnız duruşu ayakta tutar).** Bir pozisyon **daima bir sonuç üretir** (PnL) → K3'ü hiçbir zaman geçemez; `MANUAL` kapanış zaten MOVEMENT'tır (çift sayım olurdu). **Tasfiye kanıt sayılmaz** — likidasyona kredi vermek zararlı öğretidir ve savunulamaz. Ama açık pozisyon **P2 olarak duruşu ayakta tutar** (B1 sayacını durdurur): doktrin §10b *"pozisyonda beklemek… ciddi bir hareket içeriyor"* karşılanır, likidasyon ödüllendirilmez.

### 6.3 ÇİFTLİK NEDEN İMKÂNSIZ — üç bağımsız tavan

1. **Taahhüt tavanı** — `@@unique([sourceKind, sourceId])`: bir emir ⇒ en fazla bir kanıt. Yarış, retry, çift hook fark etmez.
2. **Adım tavanı** — `standRun` **750 sn'de en fazla 1** ilerler (`lastStandAt` guard). Aynı anda iptal edilen 100 emir = **1 basamak**. Toplu kapanışın `crestSteps=1` yasasının (G2/R18) birebir aynası.
3. **Gün tavanı** — `standProofs = LEAST(standProofs + n, sessionsToday)` → günde **en fazla 2** (Cuma 3).

⇒ **Balina ile yeni oyuncunun tavanı AYNIDIR: 2/gün.** Her basamak ≥750 sn gerçek rezerve maruziyet **artı** bir geri-dönüş eylemi ister. **Boşta bekleme tam olarak 0 üretir** (taahhüt yok ⇒ K1 yok; dönüş yok ⇒ K5 yok). **Duruş satın alınamaz** — *"borç yalnız hareketle ödenir"* yasasının kardeşi.

### 6.4 SAYAÇ NEDEN DÜŞMEZ — iki defter

| Nicelik | Davranış | Doktrin |
|---|---|---|
| `standLifetime` | **monoton, ASLA düşmez** | *"Sayaç düşmez — kaçtaysam ordayımdır"* |
| `standPeak` | monoton, asla düşmez (Chronicle) | `crestLifetime` / `peakLeague` deseni |
| `standRun` | bozulmada **taban'a** döner | *"Pozisyon bozulduysa 0'dan başlarım"* |

**"0'dan başlarım" × "hiçbir yerde 0 glifi" çelişkisinin çözümü:** `standRun` **dahilen** 0'a döner ama **ekranda asla rakam olarak basılmaz** — duruş derinliği **daima yay/pip şekliyle** gösterilir (§6.7). Basılan iki sayı (`standLifetime`, `standPeak`) zaten hiç düşmez. İlk kanıttan önce THE STANDING bölümü **hiç render edilmez** (v3 §7: 0'da satır render edilmez). Bozulma satırı bir kereye mahsus: `THE STAND BEGINS AGAIN.`

### 6.5 DURUŞ NE VERİR — sıfır merhamet

**Verdiği tek şey:** `willDays += 1` (§2.6'daki tek satır).

**Vermediği her şey (sert liste):** `planMet`'e etki **YOK** · `movements`/`planVolume`'a etki **YOK** · borç azaltmaz · `streakDays` korumaz · `sittingsReached`/`sittingsQualified`'a **SAYILMAZ** (duruş iyileşme değildir; Y2'nin şekil kapısı dokunulmaz kalır) · `crestDay`/`crestRun`'a girmez · `mindScore`'a **girmez** · **lig yürüyüşünü durdurmaz** · Gold/P1X/HXP/item **YOK**.

**Lig yürüyüşü duraklatması kasıtlı olarak REDDEDİLDİ:** her gün duran oyuncu hiç düşmezdi ⇒ kılık değiştirmiş **repair** mekaniği ⇒ kalıcı yasak ihlali.

### 6.6 SUNUCU DOĞRULAMASI — dürüstlük garantisi

- **Oyuncu hiçbir şey beyan etmez.** `POST /tme/hold` **yoktur ve kalıcı olarak yasaktır**; hiçbir yazma endpoint'i, hiçbir istemci alanı, hiçbir "kanıtla" butonu yoktur. v3'ün A şıkkı **kapanmıştır**.
- **Her girdi zaten var olan, sunucunun kendi yazdığı satırdır:** `MarketDeployment.createdAt / cancelledAt / filledQuantity / status`. Süreler **sunucu saatinden**; istemciden tarih/tz **asla** alınmaz.
- **Idempotency:** `@@unique([sourceKind, sourceId])` (taahhüt başına 1) + `creditedAt IS NULL` guard (credit başına 1) + `TmeState FOR UPDATE` (sabit kilit sırası `TmeState → TmeDay`, deadlock imkânsız).
- **Sıcak yol:** `tickStand` iptal yolunda `void` (fire-and-forget, hata yutulur); `creditPendingStands` **mevcut transaction'ın 6. ifadesi** — yeni round-trip yok, `n`'e bağlı döngü yok, **yeni cron yok**.
- **Ekonomi:** `applyMutation` çağrısı yok ⇒ audit-izsiz para yolu doğmaz.

### 6.7 YÜZEY — duruş sürerken şekil, duruş bitince sayı

6. Kural'ın (§7b) duruş üzerindeki birebir uygulaması:

| An | Yüzey | Ne gösterilir |
|---|---|---|
| Duruş sürerken | `TrueMindCard`, `StandingOrdersView` şeridi | **5 çentikli yay** (`StandArcView`) + `phaseLabel` + `askLine`. **Hiç rakam yok** |
| Duruş bozulunca / gün roll'unda | `TrueMindHubView` → THE STANDING | `standLifetime` **tam sayı** + `standPeak` + faz analizi + `namingLine` |

**Sert kurallar (finansal dürüstlük sınırının duruş üzerindeki hâli):**
1. Duruş yayı bir emir/pozisyon satırının **yanında** durabilir; **üstünü örtemez, yerine geçemez.**
2. Emir satırındaki "durdu" işareti bir **durum glifidir** — sayı değil, sayaç değil, geri sayım değil. Emrin fiyatı ve adedi **daima tam rakamdır**.
3. **Hiçbir duruş yüzeyi satın alma yüzeyiyle aynı ekranda görünmez** (v3 §12 madde 20'nin simetriği: sıkıntı yüzeyinde satış yasak ⇒ **satış yüzeyinde duruş yasak**).

### 6.8 ŞEMA DELTASI (additive; landed alanlar değişmez)

`TmeState` **+5**:
```prisma
standLifetime   Int       @default(0)   // ASLA düşmez
standRun        Int       @default(0)   // bozulmada 0 (ekranda asla rakam basılmaz)
standPeak       Int       @default(0)   // ASLA düşmez → Chronicle
lastStandAt     DateTime?               // adım tavanı guard'ı (750 sn)
lastCommitEndAt DateTime?               // B1 bozulma saati
```

`TmeDay` **+5**:
```prisma
standProofs         Int @default(0)   // tavan: sessionsToday
standPhase          Int @default(0)   // 0..5, gün içinde görülen en yüksek faz
sittingGapEwma      Int @default(0)   // faz 2/4 — açık oturuşun gap EWMA'sı (saniye)
sittingLoopRun      Int @default(0)   // faz 5 — ardışık "banttaki" gap sayısı
phaseMask           Int @default(1)   // AÇIK oturuşun faz bitmask'i (bit0 = STABLE, hep 1)
```

**Yeni model** — çift sayımı **yapısal olarak** imkânsız kılan tek savunma:
```prisma
model TmeStandProof {
  id         String    @id @default(uuid())
  userId     String
  dayKeyUtc  DateTime
  sourceKind String    // v1: 'MARKET_ORDER'
  sourceId   String    // MarketDeployment.id
  heldMs     Int
  creditedAt DateTime? // K5 — NULL iken SAYILMAZ; roll'da NULL kalırsa imha
  createdAt  DateTime  @default(now())
  user       User      @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([sourceKind, sourceId])
  @@index([userId, dayKeyUtc, creditedAt])
}
```

### 6.9 ÇAĞRI NOKTALARI (kodla doğrulandı)

**Backend — `tme.service.ts` yeni ihracatlar (landed dosyanın SONUNA eklenir; mevcut fonksiyonlar değişmez):**

- `tickStand(userId, src, now)` → `void`, fire-and-forget, hata yutulur (`tickTme` kardeşi). K1-K4 + `INSERT … ON CONFLICT DO NOTHING`.
- `creditPendingStands(userId, dayKey, tx)` → `tickTme`'nin **mevcut transaction'ına 6. ifade** olarak girer (yeni round-trip **yok**):
  `UPDATE "TmeStandProof" SET "creditedAt"=$now WHERE "userId"=$u AND "dayKeyUtc"=$d AND "creditedAt" IS NULL RETURNING id` + gün/adım tavanları.
- `breakStandIfIdle(userId, now)` → B1; `rollUserIfDue` başında + `getTmeHome`'da tembel.

**Kablo (FAZ 1a-iii, dört satır):**

| Dosya:satır | Ekleme |
|---|---|
| `market.deployment.service.ts` `cancelMarketDeployment` post-commit (`:380` transaction sonrası) | `void tickStand(order.userId, { kind:'MARKET_ORDER', id: order.id, openedAt: order.createdAt, closedAt: cancelledAt, filled: order.filledQuantity, type: order.type })` |
| `market.deployment.service.ts` `cancelMarketDeploymentBySystem` (`:409-425`, expiry yolu) | aynı çağrı — `market.deployment.expiration.job.ts` buradan geçer, **job'a dokunulmaz** |
| `market.deployment.service.ts` `createOrder` LIMIT dalı (kuyruk sonrası) | `void creditPendingStands(...)` — **yeni taahhüt açmak da bir dönüştür** (K5) |
| `tme.service.ts:405` | `willDays` koşuluna `\|\| standProofs >= 1` |

**Değişmeyen:** `lfa.socket.ts` · `activeMission.service.ts` · `market.deployment.expiration.job.ts` · landed `tickTme` SQL'inin `sitting*` kısmı · `scheduler.ts` (yeni cron **YOK**).

**Flag:** `TME_STAND_ENABLED` → `feature-flag.service.ts:31-41` `PHASE_FLAG_SEED` (**çift karanlık**: `TME_ENABLED` **ve** bu). Kapalıyken `tickStand` no-op, `TmeStandProof` satırı **yaratılmaz**.

---

## 6b. OTURUŞUN BEŞ FAZI — ölçüm ve sunum

Doktrin:

> *"Önce **stabil** başlıyorum, bildiğin yavaş. Daha sonra acı yer değiştirdikçe **vücut hızlanıyor**… Sonra **ilk duruş** gerçekleşiyor. Sonra bir **patlama** gerçekleşiyor ve **mining mono loop**'a giriyor."*
> *"Bu **çiğ acı loop'u** iş dünyasında da **para olarak** konumlandırılmalı. Şınavda acıyı takip ediyorsun; iş dünyasında parayı — yani acıyı."*

### 6b.0 Tek cümlelik karar

**Beş faz yeni bir sistem DEĞİL; landed OTURUŞ'un (750 sn kuralı) ŞEKLİDİR.** Ölçmek için **3 INT kolonu** yeter (§6.8), **sıfır yeni sorgu, sıfır yeni round-trip, sıfır yeni endpoint**. Ve:

> ### ARK HİÇBİR ŞEY VERMEZ. ARK BİR AYNADIR, PARA BİRİMİ DEĞİLDİR.

movement/crest/mindScore/borç-affı/lig/mühür — hiçbiri. Bu tek karar, arkı bütün guardrail'lerden yapısal olarak muaf tutar.

### 6b.1 İki ölçek, dürüstçe ayrılmış

| Ölçek | Ne | Nerede ölçülür | Deftere girer mi |
|---|---|---|---|
| **MİKRO ARK** (şınavın kendisi) | LFA oturumu: tap → chain → Omegatsu | **İstemci**, `SittingArc.shared` (`SessionHeatTracker` ikizi) | **HAYIR** — yalnız his |
| **MAKRO ARK** (seansın kendisi) | landed OTURUŞ: `sittingStartedAt` … 750 sn boşluk | **Sunucu**, `tickTme`'nin mevcut atomik UPDATE'i | **EVET** — `TmeDay.phaseMask` (salt-okunur) |

Ayrım zorunludur: doktrinin beş fazı bir şınav setinin içinde geçer (saniyeler), TME'nin hareket birimi ise dakikalar arasıdır. İkisine de aynı beş isim verilir, ama **sunucu hiçbir zaman istemcinin animasyonunu sürmez, istemci hiçbir zaman sunucuya yazmaz.**

### 6b.2 Türetme — landed tek UPDATE'in İÇİNE, aynı makro diliyle

Landed kural: *CTE veya self-JOIN alias KULLANILMAZ; `SET` sağ tarafı **ESKİ** satırı okur.* Aşağıdaki makrolar buna uyar (hepsi eski kolon + `$now`) ve landed `⟨NEW⟩` makrosunu yeniden kullanır:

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
           AND ⟨GAP⟩*5 <= "sittingGapEwma"*3                        -- gap <= ewma × 0,6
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
`RETURNING`'e `"phaseMask"` eklenir. **Faz index'i ayrı kolon değildir** — mask'in en yüksek bit'inden uygulama tarafında türetilir (`phaseOf(mask) = 64 − clz(mask)`).

`standPhase` = günün gördüğü en yüksek faz; `GREATEST(standPhase, phaseOf(mask))` ile `TmeDay`'e yazılır (aynı UPDATE).

### 6b.3 BİR BOŞLUK ASLA BİR DURUŞ DEĞİLDİR — bit 4'ün kaynağı (V4-5)

**Faz 3 (İLK DURUŞ) bit'i `phaseMask`'te SQL'den türetilmez.** Onu yazan tek şey **credit edilmiş bir duruş kanıtıdır**:

```
bit4 (İLK DURUŞ) = bu oturuşta standProofs arttı   →  creditPendingStands içinde OR'lanır
```

**Gerekçe (bağlayıcı):** boşluğu "yeterince uzun ve dönüşle mühürlenmiş" diye duruş saymak, doktrinin *"çabasız bir bekleyiş YOK"* cümlesinin ihlalidir. 5 dakika uzaklaşıp geri gelmek bir duruş değildir; **açık bir taahhüdün altında** 12,5 dakika kalmak ve sonuç alamadan geri dönmek bir duruştur. Bu yüzden ark, duruşu **ölçmez** — duruştan **haber alır**.

Sonuç: `⟨BURST⟩`'ün ön şartı `("phaseMask" & 6) <> 0` (ACC **veya** İLK DURUŞ), `⟨MONO⟩`'nun ön şartı `& 8` (BURST). Ark hâlâ tek başına 1→2→4→5 yürüyebilir; 3'ü yalnız gerçek duruş açar.

### 6b.4 Eşik tablosu — hepsi mevcut bir sabite çapalı

| # | Faz | Koşul | Çapa |
|---|---|---|---|
| 1 | **STABLE** | varsayılan; oturuş açılır (bit0 daima 1) | taban 1 — hiçbir yerde 0 glifi |
| 2 | **ACCELERATING** | `gap ≤ ewma × 0,6`, `steps ≥ 2` | *"acı yer değiştirdikçe vücut hızlanıyor"* |
| 3 | **FIRST STAND** | bu oturuşta credit edilmiş duruş kanıtı (§6b.3) | *"sonra ilk duruş"* |
| 4 | **BURST** | `gap ≤ ewma × 0,35`, `steps ≥ 4`, mask'te ACC **veya** STAND | *"sonra bir patlama gerçekleşiyor"* |
| 5 | **MONO LOOP** | `loopRun ≥ 5` (gap ±%25 bandında), `steps ≥ 8`, mask'te BURST | dokuz (§3): 8 eski satır → 9. harekette basar |

**Eşikler MUTLAK değil ORANSAL** — oyuncunun **kendi temposuna** göre. LFA-ağırlıklı hızlı oyuncu ile Terminal-ağırlıklı yavaş oyuncu aynı arkı yaşayabilir; bu, `mindScore`'un crest terimini plana görelileştiren H3 kararının aynısıdır. Katsayılar S13'te The Reader'a soruldu.

**Yarış güvenliği:** yeni ifadelerin hepsi ESKİ satır + `$now`; satır kilidi zaten landed UPDATE'te. `phaseMask` yalnız bit **kazanır** (monoton) → eşzamanlı iki tick mask'i geri saramaz.

### 6b.5 HİSSEDİLİŞ — istemci, `SessionHeatTracker` ikizi

**Yeni dosya:** `CryptoHighway/Utils/SittingArc.swift` — `SessionHeatTracker.swift`'in **birebir deseni** (doğrulandı: `static let shared`, `@Published` YOK, observation YOK, timer YOK, `TimelineView` YOK, `repeatForever` YOK; yalnız **imperatif okuma**, tıpkı `projectedBandLabel` gibi).

```
final class SittingArc {
    static let shared = SittingArc()
    func register()                            // hareket kaydeder, fazı günceller
    var phase: ArcPhase                        // .stable/.accelerating/.firstStand/.burst/.monoLoop
    var phaseLabel: String?                    // "◇ BURST" / "◇ MONO LOOP" — 1,2,3'te nil
    func decorate(_ p: inout RealizePayload)   // TEK entegrasyon noktası
}
```

**Çağrı noktaları — hepsi ZATEN var olan satırlar, yeni gözlem yok:**

| Dosya:satır | Bugün ne var (doğrulandı) | Eklenen |
|---|---|---|
| `LFAOmegatsuResultHost.swift:1068` | `_ = SessionHeatTracker.shared.registerWin()` | yanına `SittingArc.shared.register()` |
| `PnLCelebrationOverlay.swift` (`registerWin` çağrısı) | aynı desen | yanına `SittingArc.shared.register()` |
| `NewTerminalViewModel.swift:308` | `RealizePayload(heroText: "ORDER CREATED")` | `SittingArc.shared.register()` + `decorate(&payload)` |

**`LFAPlayView` / `InstantComboView`'e HİÇBİR ŞEY eklenmez.** Gesture yok, tap-frequency animasyonu yok, yeni observation yok. Korunan unseeded toplam-pop davranışına dokunulmaz.

### 6b.6 FAZ GEÇİŞİ BİLDİRİMİ — tek yasa

> ### ARK KENDİ POP'UNU ATMAZ. ZATEN ATILACAK OLAN POP'U YENİDEN RENKLENDİRİR.

Bu yasa tek başına garanti eder: yeni pop motoru yok · yeni host yok · yeni ses yok · yeni bildirim adı yok · 120Hz'de sıfır ek iş · kutlama enflasyonu yok.

`SittingArc.decorate(&payload)` **yalnız mevcut `RealizePayload` alanlarını** doldurur (doğrulandı: `heroText`, `subtitle`, `header`, `amount`, `magnitude`, `tone`, `accent`, `sound`, `duration`):

| Geçiş | Bildirim | Payload |
|---|---|---|
| STABLE → ACCELERATING | ayrı bildirim **YOK** | bir sonraki normal pop'a `header: "THE PAIN MOVED"` |
| → FIRST STAND | boşlukta **hiçbir şey olmaz** (pop yalan olurdu) | dönüş hareketinin pop'una `header: "STILL HERE"`, `subtitle: "YOU DID NOT GET UP"` |
| FIRST STAND → BURST | dönüşteki mevcut pop | `header: "IT MOVED"`, `magnitude` bir basamak yukarı (mevcut 28→34→40→46 merdiveni) |
| BURST → MONO LOOP | mevcut pop | `header: "MONO LOOP"`, `magnitude: .strong` |
| Herhangi → ARK SIFIRLANDI (>750 sn) | **HİÇBİR ŞEY** | ceza pop'u yok, kırmızı yok, sürpriz kayıp yok. Şerit sessizce `STABLE`'a döner |

**Çakışma kuralı (sıfır regresyon):** `SessionHeatTracker.projectedBandLabel != nil` ise **heat kazanır**, ark slotu doldurmaz. Mevcut MLBB multi-kill dili birebir korunur.

**Achievement host'a giden TEK şey:** `tme.unmoved` mührü (§4) ve `tme.first_stand` — ikisi de `isMilestone` semantiğiyle, **`ctaRoute: nil`**. **BLOKE-1 korunur: `AchievementCTA` enum'una dokunulmaz, `MainTabView.swift` diff'te hiç görünmez.**

**Ark şeridi (statik, animasyonsuz, taban 1):** `TrueMindCard` + `LFAOmegatsuResultHost`
```
▁ ▂ ▄ █ ▓          dolu = phaseMask bit'i
STABLE ACCEL STAND BURST MONO
```
Hiçbir zaman boş değil — en kötü hâl `▁` (STABLE); asla `0`, asla `—`.

### 6b.7 ACI = PARA — Terminal ve CryptoMarket köprüsü

Doktrin: *"Şınavda acıyı takip ediyorsun; iş dünyasında parayı — yani acıyı. Paraya yaklaşıyorsun, acıya yaklaşıyorsun."*

Eşlemenin çoğu **zaten kodda var, yalnız isimlendirilmemiş**:

| Doktrin (şınav) | Oyundaki karşılık | Mevcut kod |
|---|---|---|
| Acı **istemekle** başlar | numpad'e ilk basış / LongShortSheet açılışı | `TerminalValueCard:42` · `LongShortSheet:559` |
| **Üzerine gitmek** | emri commit etmek / pozisyonu açmak | `TerminalActionPanel:26-31,79-80` (**sayısız oran** — doğru desen) |
| Acı **yer değiştirir** | fiyat aleyhe döner / ısı pozisyonlar arası göçer | `PositionsCard:64-72` `pnlHeat` (zarar `/100`, kâr `/300` — **zarar zaten 3× yakıyor**) |
| Acı **nefese vurur** | margin burn | `PositionsCard` `marginBurn` |
| **Yeni acı seviyesi** | ilk bilinçli zarar / ilk likidasyon | `RealizeSpec.firstHurt` · `THE FIRST FALL` · `lessonLine` · `hurtShake` |
| **Acı seviyesi = momentum** | `crestRun` | isimlendirilir (aşağıda) |

**v1'e giren üç kopya satırı (yeni yüzey yok, yeni veri yok):**

**(a) PAIN LOCATOR** — `CryptoView.swift:568` (bugün `"\(openPositions.count) open"`): aynı slot, aynı font →
```
WHERE IT HURTS · BTC LONG −$412
```
En yüksek `pnlHeat`'e sahip pozisyon; rakam **tam** (`%.2f`, kısaltmasız — §7b.2 FACT-3). **Buton yok, CTA yok, "kurtar" yok, sayaç yok, yanıp sönme yok.** Hiçbir Offer/Founder/IAP yüzeyiyle aynı ekranda görünmez.

**(b) THE PAIN MOVED** — `NewTerminalViewModel.swift:308` sonrası, **oturuş başına en fazla 1 kez**, `namingLine` kardeşi:
```
THE PAIN MOVED. IT IS IN <ITEM> NOW.
```
Analiz bölgesi (işlem bitti). Emsal: `TerminalCaravanView.swift:494-520` post-hoc anlatı satırları.

**(c) THE COST OF WAITING** — `CryptoView.swift:591-634` (Realize All sheet): sheet açıldığı andan itibaren uPNL deltası, **iki yönde de**:
```
WAITING · −$14.20        /        WAITING · +$3.05
```
Simetrik olduğu için baskı değil **gerçek**. **Geri sayım yok, timer yok, aciliyet stili yok.** Doktrinin *"zorluk olarak hareketten önceki bekleyiş"* cümlesinin ölçüsü; tamamen mevcut canlı veriden türer.

**(d) İSİMLENDİRME** — `TrueMindHubView` crest satırının alt yazısı:
```
CREST · 41
THE PAIN YOU CAN CARRY IN ONE SITTING.
```
Doktrin §11: *"oyuncunun biriktirdiği şey para değil taşıyabildiği acı kapasitesi."* `crestRun` zaten budur; yalnız adı konur.

### 6b.8 ZİNCİRİN ÇAPASI — THE NAMING

Doktrin: *"Yemekten önce duş, duştan önce edit, editten önce video, videodan önce şınav… Zincirin ucunda bir ödül değil bir **ihtiyaç** durur."*

**Çapa = İSİMLENDİRİLMEK** (günün/oturuşun feedback'i). Dört testi de geçen tek aday:

1. **Oyuncunun zaten ihtiyacı var** — doktrin §11: *"adam zihninin hangi seviyede olduğunu bilecek… seviyesinin düşmesini istemeyecek."*
2. **Biz basmıyoruz** — Gold/P1X/HXP/item değil; TME'nin "para vermez" yasağı ihlal edilmiyor.
3. **Gating YAPAY DEĞİL, NEDENSEL** — feedback performanstan **önce var olamaz** (6. Kural'ın kendisi). Kilitlemiyoruz; henüz doğmamış oluyor. *"Feedback makes them good at things, not practice. They need to practice to have a feedback."*
4. **Karanlık desen değil** — kilit ikonu yok, ceza yok, satın alınamaz, atlanabilir.

**Uygulama:**
- **THE CHAIN şeridi** (`TrueMindCard` alt satırı, tek `Text`, statik): `MOVE → GATHER → THE NAMING`. Tamamlanan halkalar worn accent, gelmeyen halka muted. **İlerleme yüzdesi yok, sayı yok** (performans bölgesi).
- **İsimsiz gün kopyası:** `THE DAY IS NOT NAMED YET.` — **kilit dili YASAK** ("Kilitli", "Tamamla ve aç", 🔒 yok). Ham sayılar her zaman görünür; bekleyen şey rakam değil **isim**.
- **İsimlendirme yerleri (hepsi mevcut yüzey):** oturuş sonu → `LFAOmegatsuResultHost` modalı + ark şeridi · gün sonu → `namingLine` (`GET /tme/home`, günde ≤1) · kalıcı → `CharacterHeroCard` DeedsMonument/Chronicle.

**`namingLine` havuzuna v4 eklemeleri** (hepsi performans SONRASI, günde ≤1, asla önceden gösterilmez):

| Tetik | Satır |
|---|---|
| ilk duruş kanıtı | `"You could not lift it. You did not let go."` |
| ilk duruş bozulması | `"The stand resets. The count does not."` |
| ilk ACCELERATING | `"You trusted the change. The pain moved."` |
| ilk BURST | `"That is what the holding was for."` |
| ilk MONO LOOP | `"The pain moved. You moved with it."` |
| ilk ark sıfırlanması | `"The posture broke. The count did not."` |

**YASAK ÇAPALAR (kayda geçer):** Gold/P1X/HXP/item · drop şansı · enerji/can · streak freeze · reklam ödülü · Offer/Founder/paywall · içerik veya özellik kilidi · lig-bağlı eşya · bildirim baskısı. Hiçbiri ihtiyaç değildir; hepsi minted ödüldür ve §12 ile zaten yasaktır.

---

## 7. Taban 1'in görünür hâli

Kesin ayrım: **duruş sayıları 1'de tabanlanır; bugünün ham sayımı gerçeği söyler.**

| Nicelik | 0 gösterilir mi | Neden |
|---|---|---|
| `mindScore`, `streakDays`, `league` | **HAYIR — taban 1** | momentum sıfırlanır ama skor 1'dir; 0 vazgeçmektir |
| `willDays` | **monoton, ASLA azalmaz**, `@default(1)` | "istemek sıfırlanamaz" |
| `movements`, `crest`, `debt`, `extras`, `sittingsReached` | **EVET, gerçek değer — ama 0'da satır HİÇ RENDER EDİLMEZ** | hareket sayıcısı yalan söyleyemez; ama 0 glifi basılmaz |
| **`standRun`** *(v4)* | **rakam olarak HİÇ BASILMAZ** — daima yay/pip şekli | §6.4'ün çözümü |
| **`standLifetime`, `standPeak`** *(v4)* | zaten hiç düşmezler; ilk kanıttan önce **bölüm render edilmez** | §6.4 |

**Tek geçit:** `TrueMind.floor1(_:)` — TRUE MIND yüzeylerinde basılan her *duruş* sayısı bu formatterden geçer; ham yazım yasak. **v4'te bu geçit `TrueScale` içine taşınır** (§7b.6): `floor1` = taban-1 + `TrueScale.exact`.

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

> *"**Sayma yok, görsel ölçeklendirme var.** … 13 noktalı dairede 13×13 çekmiş oluyorsun ve bunu **1 sayıyorsun**. Beynini hipnoz ediyorsun… *alt tarafı 3 şınav kaldı, abartma* — o sırada fiziksel olarak 13×13×3 şınav kalmışken."*
> *"İş dünyasında da böyle: **400 bin TL yerine 400 lira** demek gibi. **10 bin dolar yerine 10K** demek gibi."*
> *"**Sayarak limitleri aşamazsın. Limit aşmak istiyorsan saymayacaksın.** Sonradan, kontrol etmek ve öğrenmek için, **performans tamamlanınca** sayabilirsin. Performans esnasında hesap kitap yok… Performansı tamamladıktan sonra **analiz yapılmalı, feedback alınmalı.**"*
> *"Sayı kaybedince **aşağı yuvarlıyorum**."*

Bu bölüm bir TME alt başlığı değil, **oyun geneline bağlayıcı bir UI yasasıdır**.

### 7b.1 YASA — iki cümle, ikincisi birinciyi EZER

> **(1) FAZ CÜMLESİ — Biten sayılır, süren sayılmaz.**
> Sayılabilir olan bitmiştir. Performans sürerken tally yoktur; performans bittiğinde **tam sayı, analiz ve feedback ZORUNLUDUR.**
>
> **(2) ZARAR CÜMLESİ — (1)'i EZER.**
> Oyuncunun **yanlış bilmekten zarar görebileceği** her sayı, fazdan bağımsız olarak **daima tam ve doğrudur.**

Zarar testi tek sorudur: *bu sayıyı yanlış bilirse para, pozisyon ya da satın alma kararı kaybeder mi?* Evet ise sayı **asla ölçeklenmez, asla gizlenmez, asla yuvarlanmaz.**

**Bu bir "istisna listesi" değildir — sınır yasanın içinden çıkar.** Bir bakiye, bir kotasyon, bir PnL tick'i **o an itibarıyla bitmiş bir olgudur**; bir rep ise sürmektedir. Doktrin sayma yasağını **kendi tekrarına** koyar, dünyanın olgularına değil. The Reader *"400 bin yerine 400"* derken **kendi hedefini** küçültür — kimseye yanlış fiyat söylemez.

### 7b.2 LEDGER LINE — FİNANSAL DÜRÜSTLÜK SINIRI (pazarlıksız, test edilebilir)

Bir sayı aşağıdakilerden **herhangi biri** doğruysa **FACT**'tir → **daima tam**; asla ölçeklenmez, asla floor/ceil edilmez, asla gizlenmez, asla bulanıklaştırılmaz, **hiçbir moda/ayara/faza tabi değildir**:

1. **Bakiye** — Gold, P1X, USD cüzdan, item adedi
2. **Fiyat / kotasyon / piyasa verisi** — `lastPrice`, `priceChange24h`, high/low
3. **PnL, PnL%, margin, size, entry, likidasyon fiyatı, margin burn**
4. **Maliyet / fiyat etiketi** — Store, Merchant, Caravan, IAP, Offers, Pass premium
5. **Kullanıcının yazdığı ya da onayladığı işlem girdisi** — numpad değeri, estimated total, quantity, leverage, trial kalan hakkı
6. **Bir bakiyeye yazılacak ödül miktarı** — `+N GOLD`, `+N P1X`
7. **Paylaşılabilir / dışa aktarılan kayıt** — ENGRAVE panosu
8. **GÜVENLİK sayıları** — likidasyon fiyatı, margin burn, yetersiz bakiye uyarısı. **Hiçbir mod, hiçbir ayar, hiçbir faz bunları susturamaz.**
9. **UYARI sayıları** — TME FORECAST LINE, `SLIPPING · HOLD: 3 MOVEMENTS`, `WRITING A SECOND DEBT`, borç eşiği. *Sürpriz kayıp = karanlık desen; uyarı daima tam sayıdır.*
10. **BORÇ** — `debt`. Efor sayısıdır ama **olgu gibi davranır**: daima tam, daima görünür, asla kısaltılmaz (§5 "borç affedilmez").

**Kalan her şey EFFORT'tur** ve 6. Kural'a tabidir: combo, score, APS, chain sayısı, quest ilerlemesi, plan kalanı, `mindScore`, crest, `standRun`, deeds, online sayacı, streak günü.

**Tek cümlelik ezber:**
> ### *Yaptığını ölçekle. Sahip olduğunu, borçlandığını, ödediğini ve sana kote edileni ASLA ölçekleme.*

**Tek esneme — FACT-BALANCE (ve yalnız o):** kroma yüzeylerinde duran **stok** bakiyeler (stat pill, header çipi) kısaltılabilir — **ancak** floor edilir **ve** `+` işareti taşır (`1.9M+`) **ve** tek dokunuşla tam değer açılır. `floor + "+"` inşaen doğrudur: *"en az 1.9M"* bir yalan değildir. FACT-PRICE / COST / PNL / INPUT / SAFETY / WARNING **asla** kısaltılmaz. (v1 varsayılanı için S15'e bakınız — cevap gelene kadar **tam** basılır.)

### 7b.3 ÜÇ REGISTER

| Register | Ad | Biçim | Ne zaman |
|---|---|---|---|
| **R0** | **MUTE** | rakam YOK — şekil, ışık, pip, renk, dolum | performans sürerken, efor sayacı |
| **R1** | **SHORT** | kanonik `formatToShortNumber` (floor, `1.2K` / `3.4M`) | performans sürerken, yön bulmak gerektiğinde |
| **R2** | **LEDGER** | tam, gruplu, tam hassasiyet | performans SONRASI **+ her FACT/SAFETY/WARNING/DEBT** |

**Register yasası:** bir yüzey aynı anda **tek** register'dadır ve register **tasarımcının zevkinin değil, performans penceresinin** fonksiyonudur.

**HİÇBİR ŞEY GİZLENMİYOR — rakam BASILMIYOR.** R0/R1'e alınan her yüzey `.accessibilityValue(TrueScale.exact(...))` ile **tam değeri taşır** ve tek dokunuşla R2'ye açılır. Bu, tüm politikanın savunma hattıdır ve tek noktadan denetlenebilir.

### 7b.4 PERFORMANS HARİTASI — "esnası" ve "sonrası" tam olarak neresi

Oyunda dört performans var; her birinin **zaten var olan** bir "sonrası" yüzeyi var. Politikanın işi yeni ekran icat etmek değil: **saymayı sürenin içinden alıp bitenin içine taşımak.**

| # | Performans | BAŞLAR | BİTER | POST yüzeyi (mevcut) |
|---|---|---|---|---|
| **P1** | **LFA zinciri** | zincirin ilk tap'i | Omegatsu sonuç modalı | `LFAOmegatsuResultHost.swift:471-522` |
| **P2** | **Terminal emri** | numpad odağı | emir oluşturuldu | `TradeSuccessSheetView` (`NewTerminalView.swift:667-673`) |
| **P3** | **Pozisyon ömrü** | pozisyon açılışı | realize / kapanış | `PnLCelebrationOverlay` |
| **P4** | **TME günü** | pencere açılışı (`dayKeyUtc`) | roll (`nextRollAt`) | `GET /tme/history` ızgarası + roll sonrası Hub özeti |

**P1 alt fazları** (§6b'nin beş fazının LFA'daki karşılığı): STABİL = combo kuruluşu · HIZLANMA = Ultimate penceresi (1,9 sn) · İLK DURUŞ = Onegetsu · PATLAMA = Omegatsu penceresi (3,7 sn) · MONO LOOP = `showReaderMantra`'nın zaten bastığı boss fazı. **v1'de register bu fazlara göre DİNAMİK değişmez** — register'ı `liveAPS`'e veya tap frekansına bağlamak *"LFAPlayView'e tap-frequency state animation eklenmez"* demir kuralını ihlal eder. **v1 = statik register ataması.** Faz-güdümlü kısılma **DEFERRED**.

**P3'ün özel durumu:** pozisyon ömrü oyunun en uzun performansıdır ve doktrinin "duruş"unun tam karşılığıdır — **ama gösterdiği her sayı FACT'tir. Burada Zarar Cümlesi kazanır.** P3'te hiçbir sayı v1'de re-base edilmez.

**Mevcut çelişkinin kaydı (doğrulandı):** `LFAPlayView.swift:318-322`'deki `STOP COUNTING / JUST ATTACK` mantrası, `:800`'deki **72pt ham tally'nin tam üstünde** beliriyor. Oyun şu an ekranda kendi kuralını yalanlıyor. Politikanın birinci işi budur.

### 7b.5 AŞAĞI YUVARLAMA YASASI — floor / ceil / exact

Doktrin: *"Sayı kaybedince aşağı yuvarlıyorum."* Yasa:

| Nicelik sınıfı | Yuvarlama | Gerekçe |
|---|---|---|
| **Kazanılan / yapılan** — combo, score, APS, movements, crest, extras, `mindScore`, XP, bakiye kısaltması | **FLOOR** — asla `round`, asla `ceil` | yapmadığın rep'in kredisini alamazsın |
| **Borçlanılan / kalan** — `debt`, kalan plan, kalan oturuş, `TO GO` | **CEIL** | borç indirime uğramaz; kalan iş küçültülmez |
| **Para / fiyat / PnL / girdi / güvenlik** | **HİÇBİRİ** — doğal hassasiyet (USD 2 hane, fiyat `formattedPrice` merdiveni) | olgu yuvarlanmaz |

> **Türetilmiş yasa: hiçbir yuvarlama oyuncunun lehine olamaz.**

**Bugünkü ihlal (bu turda sayıldı):** kodda **38** adet `%.1fK / %.1fM / %.1fB / %.0fK` kullanımı var; `String(format:)` **half-up** yuvarlar. `LFAStore.formatCombo` (`Model/LFAStore.swift:193-198`) 999.950 combo'yu **`1.0M`** gösterir — oyuncuya yapmadığı 50 tap'in kredisi verilir. Kanonik `formatToShortNumber` (`Extensions&Enums/SymbolFormatting.swift`) `floor(shortVal * 10) / 10` ile **doğru** davranır; yerel kopyalar **yanlış**.

**Ve para yüzeyinde bu ihlal daha ağırdır:** kanonik formatter `floor`'u **işaretli** değer üzerinde uygular → kâr `+1234 → 1.2K` (aşağı, kazancı eksik gösterir), zarar `−1234 → −1.3K` (aşağı, kaybı **fazla** gösterir). Bu, The Reader'ın kuralının birebir uygulanmış hâlidir. Half-up kullanan yerel kopyalar ise **kaybı hafifletebiliyor** — yasanın ihlali.

### 7b.6 KANONİK UYGULAMA — tek geçit, tek lint noktası

**Yeni dosya:** `CryptoHighway/Extensions&Enums/TrueScale.swift`

```swift
enum TrueScale {
    // EFFORT — R1 (kanonik formatToShortNumber'ı sarar; yeni matematik icat etmez)
    static func effort(_ v: Int) -> String          // "1.2K"  FLOOR
    // LEDGER — R2
    static func exact(_ v: Int) -> String           // "1,234" gruplu, en_US_POSIX
    static func exactMoney(_ v: Double) -> String   // "12,340.50" 2dp, ASLA floor
    // FACT-BALANCE (yalnız stat pill / header çipi)
    static func balance(_ v: Int) -> String         // "1.9M+" floor + "+"
    // OWED
    static func owed(_ v: Int) -> String            // CEIL, tam
    // TABAN 1 (v3'ün TrueMind.floor1 geçidi buraya taşınır)
    static func floor1(_ v: Int) -> String          // max(1, v) → exact
}
```

`TrueScale` **tek gerçek kaynaktır**. Yerel kısaltma kopyaları buraya yönlendirilir: `LFAStore:193` · `LFADamageBurst.formatBurst` · `LFAOmegatsuResultHost:836` (`formatP1xReward`) · `DropMultiplierLockedOverlayHost` · `ActivityPnl:92` · `CoinValue:143` · `CoinStatsCard:142,154` · `LiveFeedView:90` · `FullPathCostView:277` · `StreakHubView:561` · `HeaderView:285` · `RewardService:31` · `StatisticsService:32,56` · `TycoonService:40` · `LFAPlayView:1128` (**sil — ölü**).

**Lint kapısı (kabul kriteri):**
```
grep -rn '%\.[01]f[KMB]' --include="*.swift" CryptoHighway            → 0 hit   (bugün 38)
grep -rn 'formatToShortNumber' Components/CryptoMarket NewComponents/Terminal View/Main/Purchase → 0 hit
```

**`SymbolFormatting.swift` bug fix (v1):** `<1000` dalı
```swift
let isInteger = floor(num) == num
return isInteger ? String(Int(num)) : String(num)          // ← HAM Double sızıntısı
```
→ `String(format: "%.2f", num)`. Bu satır **bugün bir para yolunda canlıdır** (`PositionsCard` PnL): backend `"12.340000000000002"` gönderirse ekrana aynen basılır.

### 7b.7 YÜZEY YÜZEY HÜKÜM

#### (a) LFA — PERFORMANS SIRASI (v1)

| Dosya:satır (doğrulandı) | Bugün | Hüküm |
|---|---|---|
| `LFAPlayView.swift:800` (+`:818` sheen mask) | 72pt **ham** `rawCombo` | **R1** → `formatToShortNumber(...)`. `.contentTransition(.numericText())` **aynen kalır**; mask overlay **aynı string'i** alır (sheen bozulmaz); `.accessibilityValue(TrueScale.exact(...))` |
| `LFAPlayView.swift:682` | `Text("\(liveAPS)")` — 5Hz `.numericText()` morph | **R0 MUTE** → rakam `Text` **silinir**; `APS` etiketi kalır ve mevcut `apsAccent` rengini alır (renk merdiveni **zaten var**, yeni animasyon eklenmez). **120Hz bütçesine saf kazanç** |
| `LFAPlayView.swift:751` | `displayScore` kapsülü | **R1** → `formatToShortNumber`. Kapsül **kalır** (layout sıçraması yok); tam skor zaten modalda |
| `LFAPlayView.swift:1316-1329` | `"1,240. You passed 890, STILL HAND."` | koşu içinde **numarasız** (`"YOU PASSED IT. STILL HAND."`); iki sayı Omegatsu modalına iner. Surpass **flash'ı** aynen kalır |
| `LFAPlayView.swift:1413-1426` | `"the chain reached 1,240"` | **numarasız** (`"YOU HAVE BEEN HIGHER."`); sayı modalda |
| `LFAPlayView.swift:1120, 1128` | `computeLiveComboMul` + `formatBigMul` — **ölü kod** (grep: yalnız tanım, çağrı yok) | **SİL** |
| `LFAPlayView.swift:336` → `HeaderView.swift:60` | oyun içinde `1,240 ONLINE` | `HeaderView`'e `showsCounts: Bool = true`; **yalnız** LFAPlayView `false` geçer → `TERMINAL · LIVE · STREAK 12d`. **`TopNavigatorBar`'a dokunulmaz** (glossary-kilitli) |
| `InstantComboView.swift:395`, `LFAButton.swift:324` | `formatCombo` → `1.2K` | **floor'a geç** (`TrueScale.effort`). Tier renk merdiveni (`:416-439`) **dokunulmaz** — o zaten görsel ölçeklendirmedir |
| `LFADamageBurst.swift:73` | `heroText: "+\(formatBurst(total))"`, `amount: total` | **v1'de DEĞİŞMEZ** (yalnız `formatBurst` floor'a geçer). Glifleştirme **ERTELENDİ → S16** — korunan pop hattı, yalnız The Reader'ın açık kararıyla |
| `OnegetsuOverlay.swift` | sayı yok | **model yüzey** — politikanın hedef estetiği zaten burada |

**Demir kural teyidi:** yukarıdakilerin hiçbiri combo/drop/tier/leaderboard/quantum/pasif **mekaniğine** dokunmaz; gesture, yeni animasyon, yeni timer, yeni `@State`, yeni tap-frequency tepkisi eklemez. `DamageBurstEmitter.spawn/emit/window/suppressUntil` gövdeleri (**KORUNAN** unseeded remount toplam-pop'u dâhil) **bit-birebir aynı kalır** — yalnız basılan string'in formatı değişir. *Denetim bunu regresyon sanmasın diye kayda geçirilmiştir.*

#### (b) LFA — PERFORMANS SONRASI (sayma DOĞRUDUR, korunur ve güçlendirilir)

| Dosya:satır | Hüküm |
|---|---|
| `LFAOmegatsuResultHost.swift:471-512` `CountingText` SCORE / PEAK APS | **AYNEN KALIR.** Count-up burada doktrine uygundur: performans bitti, feedback zamanı. `formatScoreNumber` (`:886`, gruplu, kısaltmasız) **doğru** biçimdir |
| `:515-522` STREAK statik | doğru — gün sayısı bitmiş birimdir |
| `:598` `+N P1X` | **FACT-6 (ödül)** → `formatP1xReward` (`:836`) kısaltması **kaldırılır**, tam sayı gruplu |
| **EKLENİR (v1, tek `Text` + ark şeridi)** | koşudan taşınan analiz satırı: `PEAK APS 31 · BEST 34` / `PASSED 890` + `namingLine`. *Doktrinin talep ettiği "analiz ve feedback" yeri budur* |
| `CharacterHeroCard.swift` THE CHRONICLE (`:145-176`) | **anıt sayar** → 5 deed'in hepsi **tam sayı, gruplu**. Anıtta kısaltma yok |

#### (c) Terminal (P2) — neredeyse dokunulmaz, çünkü hepsi FACT

`TerminalValueCard:42,53,55` · `TerminalCashCard:80,85,100,111` · `TerminalCashCardInfo:135` · `TerminalMerchantsCard:107,123,151,162` · `TerminalNumpad` → **FACT-1/2/5 → DEĞİŞMEZ, TAM.** Politikanın işlem girdisine dokunma yetkisi yoktur.

`TerminalActionPanel:26-31, 79-80` `commitRatio` → **model yüzey**: oran **sayı basmadan** buton scale + dolum çizgisi olarak görselleşiyor. 6. Kural'ın para yüzeyinde doğru uygulanmış hâli zaten burada; yeni bir şey icat edilmez.

`TerminalCaravanView.swift:381` `formatToShortNumber(item.price)` → **İHLAL (FACT-4) → DÜZELT, tam sayı.**

`NewTerminalView.swift:667-673` `CountingText ×N` → **doğru** (post-performans).

#### (d) CryptoMarket (P3) — Zarar Cümlesi kazanır

| Dosya:satır | Hüküm |
|---|---|
| `PositionsCard.swift:45-46` PnL `"$\(formatToShortNumber(pnlUsd))"` | **İHLAL → DÜZELT (v1).** Para kısaltılıyor (`$12,340.50` → `$12.3K`, 40 dolar kayboluyor) **ve** ham-Double bug'ı burada canlı → `TrueScale.exactMoney` |
| `:48-51` PnL% `%.2f%%` · `:74-76` `marginBurn` · value/entry/size/liq | **DEĞİŞMEZ, TAM** (FACT-3 + SAFETY-8) |
| `:64-72` `pnlHeat` aurası | **model yüzey** — sayı basmadan şiddeti gösteriyor |
| ENGRAVE panosu | **FACT-7 → TAM** (zaten öyle) |
| `CryptoView.swift:553,560` uPNL · `:591-634` Realize All | **DEĞİŞMEZ, TAM** |
| `CoinValue.swift:68,79,85,116-122` | fiyat/değişim **TAM**; `formatVol:143` (piyasa verisi) kısaltma kalır ama **floor**'a geçer |
| `LongShortSheet.swift:426-687` | **DEĞİŞMEZ, TAM** — açılış sheet'i bir **karar** yüzeyidir; trial `"3/5 TASTES LEFT"` FACT-5 |

#### (e) Activity / kroma

| Dosya:satır | Hüküm |
|---|---|
| `CharacterHeroCard.swift:46-50` P1X stat pill | **FACT-BALANCE** → v1'de **tam**; `balance` formu S15'e bağlı |
| `:236` streak pill | bitmiş birim → tam (kopya `DAYS` → `PRESENCE`) |
| `:127` `N OF M TRIALS PASSED` | post-performans kimlik → **tam** |
| `QuestStripView.swift:87` halka içi `3/8` (7pt) | **R0** → rakam silinir; **halka dolumu ölçektir** |
| `QuestStripView.swift:35` `2/5` şerit | **R1** → `3 LEFT` |
| `:115,136,149` `+Ng` Gold ödülü | **FACT-6** → tam (zaten ham Int, doğru) |
| `ActivityPnl.swift:92-123` `formatPnlShort` | **İHLAL → DÜZELT** (PnL türevi, half-up) |
| `HeaderView.swift:196,250,317` GOLD/P1X/uPNL | bugün render edilmiyor (`legacyContent`); **canlanırsa** FACT → tam. Kayda geçti |
| `HeaderView.swift:285` `formatOnlineCount` | **ambient dünya sayacı**, R1, zaten floor → kalır |
| `TopNavigatorBar.swift:80,111,113` | glossary-kilitli → **dokunulmaz** |
| `PackRevealHost.swift:247-252` `+N GOLD` | **FACT-6 + post-performans** → tam (zaten doğru) |
| `BalanceDeltaWatcher.swift:92,137` `+1.2K P1X` | **İHLAL → DÜZELT** (bakiye kredisi) → `+1,240 P1X` |
| `RecordsLedger.swift:41-58` | post-performans anıt → **tam** (zaten öyle) |

### 7b.8 TME YÜZEYLERİNİN 6. KURALA BAĞLANMASI

v3 §7'nin `18 TO GO` kopyası ve `TrueMindCard`'ın `mindScore` rakamı **6. Kural'dan önce** yazıldı. v4'te bağlanır:

1. **Gün ilanı bir kez.** Pencere açılışında `TODAY: 2 SITTINGS` (ve borç varsa `DEBT 312`). Sonra gün boyunca plan **rakam olarak bir daha basılmaz**.
2. **Gün içi kalan = oturuş birimi**, `owed` (CEIL) ile: `TWO SITTINGS LEFT` → `ONE SITTING LEFT` → `LAST SITTING`. `movements/planVolume` kesri gün içinde **hiç görünmez**.
3. **Oturuş içi = halka/pip**, rakam yok. v3'ün pip'leri (`○ ○` / `● ○`) **korunur** — zaten doğru dildeler.
4. **`TrueMindCard` gün içinde `mindScore` RAKAMINI basmaz** — crest + lig adı + bir sonraki lige oransal yay. Tam `mindScore` Hub'ın `HOW THIS IS COUNTED` panelinde ve **roll sonrası** özette.
5. **`debt` daima tam ve daima görünür** (FACT-10). `DEBT WRITTEN · 6` satırı aynen kalır.
6. **FORECAST LINE daima tam** (FACT-9): `IF NOTHING MOVES: 7 DAYS → 612 · THE TRACKING (−1 RANK)`.
7. **`GET /tme/history` ızgarası tam sayı basar** — burası performans sonrasıdır; taban 1 (asla 0 glifi) aynen geçerli.
8. **Roll sonrası tek seferlik ÖZET** — *"performansı tamamladıktan sonra analiz yapılmalı, feedback alınmalı"* cümlesinin gövdesi: gün kapandığında Hub'da bir kez `MOVEMENTS 58 · SITTINGS 2 · CREST 31 · EXTRAS 4 · DEBT PAID 12 · STAND 2`. **Tam sayı, sayma serbest, motivasyon dili yok.** Yeni host değil — mevcut `AchievementCelebrationOverlay`, `ctaRoute: nil`.
9. **`askLine` sayı taşıyabilir mi?** `HOW DO YOU PAY 12?` (borç = FACT, izinli) ✔ · `HOW DO YOU FINISH 4 MORE?` → **`HOW DO YOU FINISH THE SITTING?`** (gün içi plan tally'si yasak) ✘→✔.

### 7b.9 GUARDRAIL'LER, ERİŞİLEBİLİRLİK, AYAR

- **VoiceOver daima tam okur.** R0/R1'e alınan her yüzey `.accessibilityValue(TrueScale.exact(...))` taşır. Bu, *"gizleme değil, basmama"* iddiasının kanıtıdır.
- **Renk asla tek sinyal değildir** — şekil (pip/dolum) + metin + renk birlikte taşır; Dynamic Type korunur (v3 R10 teslimi).
- **Ayar (v1, `Settings.swift` içinde yeni `COUNTING` bölümü):**
  `SHOW EXACT COUNTS DURING PLAY` — `@AppStorage("counting.exactDuringPlay")`, **varsayılan OFF**. Açılınca LFA'da re-base edilen tüm **efor** sayıları R2'ye döner. Tek anahtar, geri dönüşü anında. Alt metin: *"Counting is a leash. This is the only place you can put it back on."*
  **FACT / SAFETY / WARNING / DEBT bu anahtardan ETKİLENMEZ** — onlar zaten daima tamdır.
- **Performans kazancı (120Hz bütçesi):** `:682`'nin 5Hz `.numericText()` morph'u kalkar; `:800` hero'su `minimumScaleFactor(0.35)` ile 7 haneli metin yeniden düzeni yerine ≤6 karakter render eder. **Net kazanç; hiçbir yeni timer/`repeatForever` yok.**
- **Karanlık desen sınırı:** hiçbir sayı sürprizle kaybolmaz · hiçbir mod varsayılan açık değil · her re-base tek dokunuşla geri alınır · **hiçbir gizleme bir satın almayı kolaylaştırmaz** · sıkıntı yüzeylerinde satış yasağı aynen.

### 7b.10 V1 / DEFERRED / KALICI RED

**V1 — sırasıyla (1 → 4)**
1. **Dürüstlük düzeltmeleri (ÖNCE bunlar — sıfır doktrin riski, saf kazanç):** `SymbolFormatting` ham-Double bug'ı · `PositionsCard:45-46` · `ActivityPnl:92` · `TerminalCaravanView:381` · `BalanceDeltaWatcher:92,137` · `LFAOmegatsuResultHost:836` · 38 half-up sitesi → floor
2. `TrueScale.swift` + kopyaların yönlendirilmesi + lint kapısı + `TrueMind.floor1` taşınması
3. LFA performans-sırası re-base: `:800` · `:682` · `:751` · `:336`/`HeaderView:60` · `:1316`/`:1413` numarasız · `:1120`/`:1128` sil · `InstantComboView:395` / `LFAButton:324` floor
4. Performans-sonrası kanonizasyon: modal `CountingText` korunur + analiz satırı + ark şeridi; CHRONICLE tam sayı; `QuestStripView` R0/R1; `Settings` `COUNTING` bölümü + `accessibilityValue`

**DEFERRED (kendi turunu ister)**
- **RUNG tipografisi** (mantis `1.2` + ayrı basamak glifi) ve **DECADE CIRCLE** (9 noktalı merdiven) — iki parçalı layout değişikliği, S14
- **`+N` damage-burst glifleştirmesi** — korunan pop hattı, S16
- **STAND MODE** (P3'te pozisyon kartlarının opsiyonel `pnlHeat`-only görünümü) — para yüzeyine dokunur; ayrı güvenlik denetimi + 5 guardrail (opt-in · tek dokunuşta geri · asla varsayılan · karar/commit sheet'lerinde asla · likidasyon riski varken asla)
- **Faz-güdümlü dinamik register** — `liveAPS`/tap frekansına bağlanma riski
- **RUNG-CROSSING seremonisi** (basamak atlama = tören) — achievement host route + `isMilestone` gerekir
- 5 segmentli APS tempo çubuğu · Highway Pass/VIP/Orders/FightArena taraması · leaderboard rank rakamları · para-dışı kalan format kopyaları

**KALICI RED — asla**
- Para, fiyat, PnL, maliyet, bakiye, işlem girdisi, güvenlik veya uyarı sayısının **ölçeklenmesi, gizlenmesi, yuvarlanması**
- Varsayılan açık, tek dokunuşla geri alınamayan **hiçbir gizleme**
- VoiceOver'dan tam değerin çıkarılması
- Paranın floor/ceil edilmesi
- Likidasyon fiyatı / margin burn / yetersiz bakiye uyarısında **herhangi bir susturma**
- Bir sayıyı gizleyip **satın almayı kolaylaştıran** hiçbir kombinasyon

---

## 8. Dil ve kopya

### `askLine` — tek soru satırı, sunucu üretir
Her TME yüzeyinde **tam bir tane**, hep `HOW` ile başlar. Landed `ASK_LINES` (`tme.service.ts:845`) genişletilir:

| Durum | Koşul | askLine |
|---|---|---|
| slipping | `leagueSlipping` | `HOW DO YOU HOLD THE LINE?` |
| debt | `debt > 0` | `HOW DO YOU PAY 12?` |
| plan | `movements < planVolume` | **`HOW DO YOU FINISH THE SITTING?`** (v4 — §7b.8 madde 9) |
| shape | hacim tam, `sittingsReached < sessionsToday`, `!gathered` | `HOW DO YOU SIT WITH IT AGAIN?` |
| **stand** *(v4)* | `standRun >= 1` **VE** açık taahhüt var | **`HOW DO YOU KEEP STANDING?`** |
| extra | plan tamam, `extras < extraTarget` | `HOW DO YOU GIVE ONE MORE?` |
| crest | plan + ekstra tamam | `HOW DO YOU GATHER IT IN ONE?` |

**Öncelik ACIYA göredir** (Kural 1 "track the pain"):
```
slipping > debt > plan > shape > stand > extra > crest
```
"Hepsi tamam" satırı **yoktur** — son satır bir kutlama değil, bir sonraki zorluğun sorusudur.

### `AGAIN` = tekrar sor
Yalnız **sorunun yeniden sorulduğu** yerlerde: `shape` satırı, düşüş ekranı, başarısızlık sonrası ATTACK. **Pull-to-refresh nötr kalır.** Düşüş ekranı başlığı:
```
LASER FOCUS. AGAIN.
You asked once. Ask again.
```

### `ATTACK` — ve `AchievementCTA` ile KARIŞTIRILMAZ (BLOKE-1)
Hub'ın birincil butonu her zaman `ATTACK`; rotasını sunucu verir (`ctaRoute`/`ctaLabel`, `GET /tme/home`). Bu **string**, `TrueMindHubView`'in kendi iç enum'una (`TrueMindAttackRoute`) eşlenir ve doğrudan `MainFlowRouter`'ın **mevcut** push'ları çağrılır (`pushLFAPlay()`, `pushTerminalCaravan()`, `pushTrade()`). **Tanınmayan string → buton `ATTACK` kalır ve LFA Play'e gider** (güvenli varsayılan, asla crash yok). Bu yol `AchievementCTA`'ya, `MainTabView`'a ve `.achievementCTA` bildirimine **hiç uğramaz**.

> **Doğrulandı (v4 turunda yeniden):** `MainTabView.swift:438-440` ve `:443-445` — aynı `.onReceive(.achievementCTA)` gövdesinde **iki adet default'suz exhaustive switch**, ikisi de `case .orderHub:` tek satırlı. `AchievementCTA`'ya case eklemek **her ikisini de** kırar. **v4'te de DOKUNULMAZ.**

### `namingLine` — deneyimden SONRA isimlendirir
Sunucu o günün olaylarından seçer, **günde en fazla 1**, asla önceden gösterilmez. Landed havuz + §6b.8'in altı yeni satırı. Ayrıca:
- ilk borç → `"A debt is a debt."`
- ilk kırılma → `"Momentum resets. Wanting does not."`
- ilk şekil-kırığı → `"The work was done. The day was not."`
- ilk `tme.gathering` → `"You divided it into nine. Now you gather it in one."`
- ilk `tme.nine` → `"Nine sittings. The gaps taught you to recover."`

### Motivasyon dili YASAK
"You can do it", "Great job", ünlem işareti yok. Yalnız **soru, sayı ve gerçek**.

### Küçük feedback — kanonik dil
`NotificationCenter.default.post(name: .realizePop, object: RealizePayload(...))`. **Yeni pop motoru YOK.** Duruş kanıtı credit edildiğinde: `RealizePayload(heroText: "THE STAND HOLDS", magnitude: .subtle, tone: .gain, sound: .silent)`. Mühürler → `.achievementUnlocked`, **hepsi `ctaRoute: nil`**.

### Nirvana mührü — nereye kazınır
Birebir metin, tek karakteri değişmez:
> `Infinite Time balanced with intentional momentum makes The Mind a devised illuminator in any realm, of eternity witness.`

`CharacterHeroCard.swift` `DeedsMonument` plinth taban yazıtı, yalnız `peakLeague == 9`'da. Veri yolu: `TrueMindViewModel` `UserDefaults "tme.peakLeague"` yazar, `chronicle` computed var'ı **senkron okur** — **emsal aynı dosyada: `lfaPeakCombo`**. Yeni observation YOK. Ayrıca `Deed(key:"mind", icon:"brain.head.profile", value:<lig adı>, label:"PEAK MIND")` bandı (`peakLeague >= 2`).

**v4 ekler:** `Deed(key:"stand", icon:"figure.stand", value: standPeak, label:"THE STANDING")` — aynı `UserDefaults "tme.standPeak"` deseni, **yeni observation YOK**.

### Mevcut yalanların düzeltilmesi (kopya, mekanik değil)
`StreakHubView` başlığı → **`PRESENCE`** · `StreakTutorialSheet` gerçek davranışa göre · `CharacterHeroCard:236` `DAYS` → `PRESENCE` · `chainsAndBonusRow` → `CHAIN MULTIPLIER ×N` · `LeaderBoardFilterModel` `case streak = "Mind League"` (slug ayrı property, API kırılmaz) · `QuestStripView` başlığı `DAILY OPS` → `TODAY'S PLAN · DAY N`.

**Kabul edilen gerilim (kayıt):** `currentStreak` PRESENCE olarak yeniden adlandırılsa da hâlâ LFA combo çarpanını besliyor. LFA donuk olduğu için v1'de çözülemez; PRESENCE hiçbir yerde zihinsel seviye ya da eğitim başarısı gibi sunulmaz.

---

## 9. Yeniden kullanılan mevcut sistemler

| Mevcut sistem | TME'deki rolü | Değişiklik |
|---|---|---|
| `tickQuest` çağrı ağı | Hareket kaynağı | kardeş `void tickTme(...)`; LFA'da **`!isFlagged` dalına** |
| **Quest board** | PLAN'ın seans defteri; Gold kanalı **aynen** | mekanik sıfır; şerit başlığı + halka rakamı R0 (§7b) |
| `UserMissionProgress.currentStreak` | **PRESENCE** | **kod değişmez**, yalnız kopya |
| Daily Return streak | **THE VIGIL** — rakip değil kanıt | 28-gün takvimi aynen; hub'da kanıt çipi |
| Highway Pass (HXP) | Sezon gövdesi | `XP_CONFIG` dokunulmaz; tek kanıt çipi `TIER N` |
| VIP | — | **sıfır TME avantajı**; guardrail satırı: *"VIP grants no advantage in Mind League."* |
| Doctrine Orders | Ligin sosyal gövdesi | değişmez; kozmetikler `decorateLeaderboardRows` üzerinden |
| `leaderboards?title=streak` STUB | **MIND LEAGUE tablosu** | stub doldurulur |
| `AchievementCelebrationOverlay` + `.achievementUnlocked` | Tüm TME törenleri | **yeni host YOK, yeni CTA case YOK** |
| `.realizePop` / `RealizePayload` | Küçük feedback **ve ark dekorasyonu** | kanonik dil; **yeni motor YOK** |
| **`SessionHeatTracker`** *(v4)* | `SittingArc`'ın **deseni** | birebir kopyalanır: singleton, imperatif okuma, `@Published` yok |
| **`RealizePayload.header/subtitle/magnitude`** *(v4)* | Ark faz bildirimi | **mevcut alanlar**; yeni alan eklenmez |
| **`pnlHeat`** *(v4)* | PAIN LOCATOR sıralaması | mevcut hesap, yeni veri yok |
| **`formatToShortNumber`** *(v4)* | R1 register'ın motoru | `TrueScale` onu sarar; yeni matematik icat edilmez |
| `RecordsLedger` / `AchievementsViewModel` / `AchievementCategory.streak` | Mühür rafı | `recompute` **14 mühür** |
| `ThronePlinth: Shape` (`VIPStatusView:518`) | Lig crest'i emsali | yeniden kullanılır |
| `DeedsMonument` (`CharacterHeroCard:516`) | `peakLeague` + nirvana + **THE STANDING** | `Deed` bandı + opsiyonel `inscription` |
| `UserDefaults "lfaPeakCombo"` deseni | `tme.peakLeague`, **`tme.standPeak`** | desen kopyalanır — **yeni observation yok** |
| Daily Return 3-katmanlı idempotency | Rollover güvenliği | desen kopyalanır |
| `extractPeriodFromQuery` (`leaderboard.service.ts:511`) | `periodType` ayıklama | çağrılır, sonuç **atılır** |
| MainTabView `streakAtRisk` "!" yuvası | — | **DEĞİŞMEZ** (FAZ 2) |
| PULSE | — | **yeni key YOK**; `PulseLedger.refresh()`'e yalnız `TrueMindViewModel.shared.fetchIfStale()` |
| Feature flag çift-karanlık | Açılış | `TME_ENABLED` (landed) + **`TME_STAND_ENABLED`** (v4) |
| `utils/time.ts` | Gün aritmetiği | aynen; istemciden tarih/tz **asla** alınmaz |
| **`market.deployment.route.ts` `listUserOrdersHandler` / `cancelMarketOrderHandler`** *(v4)* | Duruşun oyuncu yüzeyi | **route'lar ZATEN VAR** (`:71` GET `/deployments`, `:89` DELETE `/deployments/:id`) — iOS tarafı eksik |

---

## 10. Gerçekten yeni bileşenler

### Backend

**LANDED (v4'te değişmez):** `TmeState` · `TmeDay` · `TmeSealGrant` · `tme.service.ts` (`rollUserIfDue` iki dallı catch-up · `ensureTmeDay` · `tickTme` 5 ifadeli tek transaction · `computeMind` · `resolveLeague` · `grantSeals` · `getTmeHome` · `rollTmeDays`) · sabitler (`SITTING_GAP_SECONDS=750`, `ANCHOR_OFFSET_HOURS=12`, `CATCHUP_SEQUENTIAL_LIMIT=3`, `MOMENTUM_DAY_CAP=365`, `TME_ROLL_ADVISORY_LOCK_KEY`) · `MIND_LEAGUES` · `TME_MOVEMENT_METRICS` · `isMovementCloseReason` · `TME_SEAL_CODES` · `countFridayWindows` (Y1 formu).

**v4 additive:** §6.8 şema deltası (`TmeState` +5, `TmeDay` +5, `TmeStandProof`) · `tickStand` / `creditPendingStands` / `breakStandIfIdle` · §6b.2'nin üç SQL satırı · `TME_SEAL_CODES` +2 · `ASK_LINES` +1 (`stand`) · `TmeHome` yanıtına `stand{...}` ve `arc{...}`.

**Endpoint'ler:** `GET /tme/home` (v4: `+ stand{run,lifetime,peak,proofsToday,capToday}`, `+ arc{phase,phaseLabel,mask}`) · `GET /tme/history?days=30` · `GET /leaderboards?title=streak`.

**`POST /tme/hold` YOKTUR ve kalıcı olarak yasaktır** (§6.6).

**Cron:** `src/jobs/tme-roll.job.ts` — `*/15 * * * *` UTC, `WHERE "nextRollAt" <= now()` + `@@index([nextRollAt])`, 500'lük cursor chunk, advisory lock. **Duruş için YENİ CRON YOK.**

### iOS — yeni dosyalar (9)

| # | Dosya | Ne |
|---|---|---|
| 1 | `Model/TrueMindHome.swift` | DTO'lar + `enum TrueMindAttackRoute` (**`AchievementCTA` DEĞİL**) + `stand`/`arc` alanları |
| 2 | `Service/BackendService/TrueMindService.swift` | `QuestService` aynası |
| 3 | `ViewModel/TrueMindViewModel.swift` | `.shared`, `fetchIfStale()` 60 sn, event-driven; `detectLeagueChange` (sessiz seed), `detectSeals`; `UserDefaults "tme.peakLeague"` + **`"tme.standPeak"`** yazımı. **Polling yok, scenePhase yok, timer yok** |
| 4 | `NewComponents/Activity/TrueMindCard.swift` | Tek yeni Activity yüzeyi, self-gating; **ark şeridi + duruş yayı + THE CHAIN** |
| 5 | `View/Main/TrueMind/TrueMindHubView.swift` | Hub: hero · TODAY · FORECAST · DEBT · **THE STANDING** · LADDER · SEALS · `HOW THIS IS COUNTED` |
| 6 | `Components/TrueMind/MindLeagueCrest.swift` | 9 varyant `Shape`; konfigürasyon lig index'inden **her karede türetilir** (Canvas stateless kuralı) |
| 7 | **`Components/TrueMind/StandArcView.swift`** *(v4)* | 5 çentikli `Shape` yay; `phaseIndex`'ten her karede türetilir. `TimelineView` yok, `repeatForever` yok, `.onDisappear` snap + `Transaction(disablesAnimations:)` |
| 8 | **`Utils/SittingArc.swift`** *(v4)* | `SessionHeatTracker` ikizi (§6b.5) |
| 9 | **`Extensions&Enums/TrueScale.swift`** *(v4)* | Sayı politikasının tek geçidi (§7b.6) |

### iOS — KRİTİK KABLO BOŞLUĞU (v4'ün kapatmak zorunda olduğu)

**Doğrulandı:** `ViewModel/MarketPlaceViewModel.swift` yalnız `getPairs` / `getPairSnapshot` / `getMarketQuote` / `buyAnItem` / `sellAnItem` / **`createOrder` (`:219`)** taşıyor. **Açık LIMIT emirlerini listeleyecek/iptal edecek hiçbir iOS yüzeyi YOK** — hâlbuki backend route'ları **zaten var** (`market.deployment.route.ts:71` GET `/deployments`, `:89` DELETE `/deployments/:id`). `NewTerminalViewModel.swift:294-302` LIMIT emri **yaratıyor** (varsayılan expiry `2099-12-31`) ama oyuncu onu bir daha göremiyor.

> **Duruş mekaniğinin birincil kaynağı bugün oyuncuya erişilemez durumdadır. FAZ 1b bunu kapatmak ZORUNDADIR — yoksa mekanik ölü doğar.**

| # | Dosya | Ne |
|---|---|---|
| 10 | `ViewModel/MarketPlaceViewModel.swift` | `listMyOrders()` + `cancelOrder(id:)` (**mevcut** route'lar) |
| 11 | **YENİ** `View/Main/Terminal/StandingOrdersView.swift` | **THE STANDING** — açık LIMIT emirleri + iptal. Her satırda: fiyat/adet **TAM RAKAM** (FACT), `heldQualified` **glifi** (sunucudan `Bool`, iOS'ta timer YOK), `filledQuantity` durumu |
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
`TrueMindCard` yaprak view; yalnız `TrueMindViewModel.shared` (60 sn throttle) gözler. `TimelineView` yok, `repeatForever` yok, `overlayPreferenceValue` yok, **kökte yeni reaktif kaynak yok**. `MindLeagueCrest` ve `StandArcView` statik `Shape` fill; değişimde tek-atış reveal + `.onDisappear` snap. `SittingArc` **imperatif** — hiçbir view'a bağlanmaz.

**Sıcak yol bütçesi (dürüst hâl):** `tickTme` = roll+ensure füzyonu (1 round-trip) + tek transaction içinde **6 ifade** (v4'te `creditPendingStands` 6. ifade olarak eklendi). `tickStand` iptal yolunda `void`. LFA yolu **asla beklemez**.

---

## 11. FAZ kapsamı ve adımları

**Faz 1 sözü:** *zihinsel seviye görünür olur, düşebilir, taban 1'dir, yalnız hareketle yükselir — ve başaramazken bırakmamak da bir defterdir.*

### FAZ 1a-i — şema + servis + testler ✅ **LANDED**

`CryptoHighwayServer` **`921be0a`** — "TRUE MIND EDUCATION STREAK temeli — şema + servis + 58 test (KARANLIK, kablosuz)".
`prisma/schema.prisma:2949-3024` (3 model) · `src/features/tme/tme.service.ts` (~1100 satır) · `tests/tme/tme.service.test.ts` (**58** senaryo).
**Hiçbir çağrı noktasına bağlı değil, route mount edilmemiş, cron kayıtlı değil. Canlı davranış değişimi: SIFIR.**
Üç pinlenmiş sapma (Y1/Y2/Y3) **§0.1'de v4'ün normatif metnidir**.

### FAZ 1a-ii — kablo + cron + leaderboard *(tek oturum)*

| # | Dosya | Ne |
|---|---|---|
| 1 | `src/features/tme/tme.controller.ts` + `.route.ts` + `.schema.ts` | `GET /tme/home`, `GET /tme/history` |
| 2 | `src/app.ts` | `/tme` mount (quest emsali) |
| 3 | `feature-flag.service.ts:31-41` | `PHASE_FLAG_SEED`'e `TME_ENABLED` |
| 4 | `lfa.socket.ts` | `void tickTme(userId,'OMEGATSU_COMPLETE')` → `:127-160` `else` (biyolojik) bloğunun sonuna. **`:203`'e DEĞİL** |
| 5 | `market.deployment.service.ts:321` | `result.type === 'MARKET'` bloğunda `tickQuest` yanına `void tickTme(...,'TRADE_COMPLETE')` |
| 6 | `activeMission.service.ts:298` | **post-commit**, `isMovementCloseReason(closeReason)` guard'ı ile |
| 7 | aynı dosya `processBulkClose` (`:506`, transaction sonrası ~`:573`) | **tek** çağrı `{volume:N, crestSteps:1}`, yalnız üretilen `closeReason === 'MANUAL'` |
| 8 | `src/jobs/tme-roll.job.ts` + `scheduler.ts` | `*/15 * * * *` UTC, chunked, advisory-lock; log literal `[15]` → `[16]` |
| 9 | `leaderboard.service.ts` | (a) `:388-500` kozmetik bloğu → `decorateLeaderboardRows(rows)`; (b) `:81` `case 'streak'` → `getTmeLeaderboard` |
| 10 | `leaderboard.config.ts` | `TME_LEADERBOARD_SORT_CFG` + cursor defaults |

**En pahalı kalem 9(a)'dır** — canlı LFA yolunu değiştirir ve kendi regresyonunu ister (snapshot kabul kriteri).

### FAZ 1a-iii — DURUŞ + ARK *(YENİ, tek oturum, çift karanlık)*

| # | Dosya | Ne |
|---|---|---|
| 1 | `prisma/schema.prisma` | §6.8 deltası: `TmeState` +5, `TmeDay` +5, `model TmeStandProof` + migration |
| 2 | `tme.service.ts` (SONA eklenir) | `tickStand` · `creditPendingStands` · `breakStandIfIdle` · `phaseOf` |
| 3 | `tme.service.ts` landed UPDATE'in içi | §6b.2'nin **üç satırı** + `RETURNING "phaseMask"` + `standPhase` GREATEST. **Yeni statement YOK** |
| 4 | `tme.service.ts:405` | `willDays` koşuluna `\|\| standProofs >= 1` |
| 5 | `tme.service.ts` `TME_SEAL_CODES` + `grantSeals` | `tme.first_stand`, `tme.unmoved` (+2 `add(...)`) |
| 6 | `tme.service.ts` `ASK_LINES` + `getTmeHome` | `stand` satırı + `stand{}`/`arc{}` yanıt alanları |
| 7 | `market.deployment.service.ts` | §6.9'un üç çağrısı (cancel · system-cancel · createOrder LIMIT dalı) |
| 8 | `feature-flag.service.ts` | `TME_STAND_ENABLED` → `PHASE_FLAG_SEED` |
| 9 | `tests/tme/tme.stand.test.ts` | §14'ün **16** senaryosu |

**Karanlık:** `TME_ENABLED` **ve** `TME_STAND_ENABLED` ikisi de kapalı doğar. Canlı davranış değişimi: sıfır.

### FAZ 1b-0 — SAYI HİJYENİ *(YENİ, iOS-only, TME flag'inden BAĞIMSIZ)*

**Bu faz TME'ye bağlı değildir ve hemen değer üretir** — üçü gerçek bug olan para-yüzeyi düzeltmeleri. §7b.10'un V1 listesi, sırasıyla (1)→(4). Ayrı commit, ayrı doğrulama, ayrı build.

**Neden ayrı faz:** doktrin riski sıfır, kapsamı LFA/CryptoMarket/Terminal geneli, ve TME açılış takvimini beklemesi için hiçbir sebep yok. Lint kapısı (§7b.6) kabul kriteridir.

### FAZ 1b — iOS TME yüzeyleri

9 yeni dosya (§10) · `ActivityView.swift:83` yerleşimi · `MainFlowRouter` `case trueMind` + `pushTrueMind()` · `SideMenuView` Try-Train satırı (**pulse YOK**) · `PulseLedger.refresh()` tek satır · `AchievementsViewModel` **14** mühür · Leaderboard üçlüsü (`Mind League` + module-aware `buildQueries` + statik `ALL TIME` çipi) · `CharacterHeroCard` `chronicle` **iki** yeni `Deed` (`PEAK MIND`, `THE STANDING`) + `DeedsMonument` `inscription` · kopya düzeltmeleri · **`MarketPlaceViewModel` + `StandingOrdersView` (zorunlu)**.

**`MainTabView.swift` ve `AchievementCelebrationOverlay.swift` DEĞİŞMEZ.**

### FAZ 1c — doğrulama oturumu (kodlama bütçesinden AYRI)
Cihaz build + **zorla yeniden başlat** + Instruments + VoiceOver + simülatör screenshot'ları (§14).

### Çıkış ve açılış
`TME_ENABLED` kapalı doğar; `TME_STAND_ENABLED` ayrıca kapalı. Açılış sırası: **TME_ENABLED → (gözlem) → TME_STAND_ENABLED**. İçerik satırı gerekmez; TME'nin içeriği kod sabitidir.

### FAZ 2 (tanımlı, uygulanmadı)
MainTabView badge kaynağı · `AchievementCTA → trueMindHub` (EK A reçetesi) · SHORTEST PATH sheet · borç `acknowledge` ritüeli · TEACHING PANEL (S1 bekliyor) · borç taksit ufku · `TrueMindReminderScheduler` · CoachmarkEngine turu · **STRAIN** (`strainSteps` + 3 rejection çağrı noktası: `INSUFFICIENT_P1X_FOR_ONEGETSU` `lfa.service.ts:234` · `INSUFFICIENT_*` `market.deployment.service.ts:104,126,209,232` · `POSITION_STATE_CHANGED` `activeMission.service.ts:293,367`) · `ActiveMission` tabanlı duruş kanıtı (K3 çözülürse) · duruşun `mindScore`'a girmesi (S17) · RUNG tipografisi / DECADE CIRCLE / STAND MODE (§7b.10).

---

## 12. Kapsam dışı — YAPILMAYACAKLAR

**v1'de yok (v2+ adayı):**
1. Per-user timezone seçimi — yalnız türetilmiş çapa (ilk hareket + 12 sa), oyuncu ayarlayamaz (tz-shopping imkânsız).
2. Çapanın yeniden hesaplanması — atipik ilk hareket saati kalıcıdır (S7c).
3. Saat-pencereli seanslar, gece "vigil" damgası.
4. Oyuncu-seçimli borç taksit ufku.
5. Sunucu push bildirimi — **v1'de TME hiç bildirim göndermez.**
6. TME için WS kanalı; leaderboard polled.
7. Pixel-art raster crest seti (v1 `Shape` çizim).
8. LIMIT emri **dolumunun** rep sayılması (`tickQuest` sınırı devralınır ve gizlenmez).
9. `TAKE_PROFIT` / `STOP_LOSS` / `SIGNAL_CLOSE` / `LIQUIDATION` kapanışlarının rep sayılması (**S4**).
10. Atlanan pencerelerin `TmeDay` olarak materyalize edilmesi (agrega telafide ara satır yok; ledger boşlukları **ABSENT** olarak türer).
11. Presence geçmişinin TME'ye seed edilmesi — **herkes gün 1 / THE WANTING'den başlar**; miras Chronicle'da onurlandırılır: `THE PLAN BEGINS TODAY.`
12. MainTabView "!" badge kaynağının TME'ye çevrilmesi.
13. `AchievementCTA`'ya yeni case (EK A).
14. **`ActiveMission` tabanlı duruş kanıtı** — K3 (sonuçsuzluk) tanımı çözülmeden olmaz (§6.2).
15. **STRAIN** — "denedi, olmadı" sinyalleri; v1'in "sıfır yeni sinyal" prensibini bozar (FAZ 2).
16. **HOLD BRIDGE** — 750 sn'yi aşan boşluğun strain ile köprülenmesi; crest'i şişirme yüzeyi açar.

**ASLA yapılmayacaklar (kalıcı yasak):**
17. Streak freeze / repair / revive — ücretli veya ücretsiz.
18. Borcun para/reklam/VIP/Pass ile silinmesi; borca faiz, bileşik ceza, artan çarpan; telafi borcuna tavan.
19. TME'den Gold/P1X/HXP/item/reklam ödülü; mühür claim'i. **Ödül = seviyenin kendisi.**
20. Uyku takibi, uykusuzluk teşviki, gece bildirimi, minimum süre şartı.
21. Rank'a bağlı içerik/eşya/özellik kilidi; satın alınmış hiçbir şey rank düşünce kaybolmaz.
22. **Sıkıntı yüzeylerinde** (borç paneli, THRESHOLD, düşüş ekranı, **duruş yüzeyi**) hiçbir satın alma / Offers / Founder / reklam / premium yüzeyi.
23. Göreli lig; callout/chat/karşılaştırmalı utandırma.
24. Lig düşüşünün 1'in altına inmesi, roll başına birden fazla kademe, uyarısız düşüş.
25. `recordActivity` / `ensureDailyStreak` / `computeStreakOmegatsuMultiplier` / `computeLevel` / `DAILY_STREAK_P1X_PER_DAY` / drop / tier / combo / quantum / pasif: **hiçbirine dokunulmaz.** `InstantComboView` / `LFAPlayView`'e gesture veya tap-frequency animasyonu eklenmez; **korunan unseeded toplam-pop davranışı aynen kalır.**
26. MainTabView kökünde yeni sürekli-reaktif kaynak; kök `overlayPreferenceValue` + Anchor.
27. Yeni kutlama host'u, yeni pop motoru, yeni PULSE key, yeni leaderboard board adı, yeni bildirim scheduler'ı.
28. `XP_CONFIG`, quest tanımları, daily-return takvimi, VIP tier'ları, Orders convergence.
29. `TopNavigatorBar`'ın 7 elemanı (glossary-kilitli).
30. **`POST /tme/hold` / herhangi bir attestation butonu** *(v4)*.
31. **Duruş süresinin BİRİKİMİ** — yalnız eşik (K2); bir taahhüt en fazla bir kanıt *(v4)*.
32. **Duruşun borcu / streak'i / ligi koruması** (kılık değiştirmiş repair) *(v4)*.
33. **Likidasyonun duruş kanıtı sayılması** *(v4)*.
34. **Duruşun veya arkın leaderboard'a / lige girmesi; duruşun satın alınabilmesi** *(v4)*.
35. **Gerçek bakiye / fiyat / PnL / maliyet / işlem girdisi / güvenlik / uyarı sayılarının ölçeklenmesi, gizlenmesi, yuvarlanması veya bulanıklaştırılması** — §7b.2 *(v4)*.

---

## 13. Riskler

v3'ün R1-R19'u **geçerlidir** (özellikle R2 borç/Apple, R3 sıcak yol, R10 rep arzı, R11 kıdemli yakınsaması, R18 tek-tıklık plan kapanışı, R19 şekil kapısı). v4'ün eklediği yedi risk:

| # | Risk | Şiddet | Azaltma / durum |
|---|---|---|---|
| **R20** | **Duruşun idle-farm'a dönüşmesi** | Yüksek → **kapatıldı** | K5 (dönüşte credit + roll'da imha) + K1 (rezervasyon) + K3 (sonuçsuzluk) + üç bağımsız tavan (§6.3). Boşta bekleme **tam olarak 0** üretir. Testler D5, D6, D7, D9 |
| **R21** | **Duruşun kılık değiştirmiş repair olması** | Yüksek → **kapatıldı** | Duruş **yalnız `willDays +1`** verir; plana/borca/streak'e/lige/`mindScore`'a **temassız** (§6.5). Test D10 |
| **R22** | **`standRun = 0` ile "hiçbir yerde 0 glifi" çelişkisi** | Orta | `standRun` **rakam olarak hiç basılmaz**; yay/pip şekli. İlk kanıttan önce bölüm render edilmez (§6.4, §7) |
| **R23** | **Sayı politikasının finansal yanıltma okunması (Apple)** | **Yüksek** | §7b.2 LEDGER LINE: 10 FACT sınıfı daima tam; ayar **yalnız efor** sayılarını etkiler; VoiceOver daima tam; her re-base tek dokunuşla geri; **hiçbir gizleme satın almayı kolaylaştırmaz**. Kabul kriteri: lint + screenshot + VoiceOver |
| **R24** | **6. Kural fix'inin LFA'da regresyon sanılması** | Orta | Değişen tek şey **basılan string'in formatı**; `DamageBurstEmitter` gövdeleri bit-birebir aynı; korunan toplam-pop kayda geçirildi (§7b.7a). `git diff --stat` kabul kriteri |
| **R25** | **Duruş mekaniğinin ölü doğması** (iOS'ta açık emir yüzeyi yok) | **Yüksek** | Doğrulandı: `MarketPlaceViewModel`'de yalnız `createOrder` var. **`StandingOrdersView` + `listMyOrders`/`cancelOrder` FAZ 1b'de ZORUNLU** (§10) |
| **R26** | **Ark eşiklerinin oyunun temposuna uymaması** | Düşük | Eşikler **oransal** (oyuncunun kendi EWMA'sına göre), mutlak değil; ark **hiçbir şey vermediği** için yanlış kalibrasyonun ekonomik maliyeti sıfır. Katsayılar S13 |

---

## 14. Doğrulama adımları

### FAZ 1a-i ✅ (landed — 58/58)

### FAZ 1a-ii — kablo + cron + leaderboard
1. `rm -rf dist && npm run build` — exit 0.
2. **G3 kapısı:** `lfa:flagged_users` üyesi userId ile Omegatsu → LFA board'a yazılmıyor **ve `TmeDay.movements` artmıyor**; flagged olmayanda ikisi de artıyor.
3. **N1 kapısı:** 409 (`POSITION_STATE_CHANGED`) → `movements` artmamış; `MANUAL` kapanışta artmış. `processBulkClose`: transaction atarsa hiç tick yok, başarıda **tek** tick. `memoryCore.setStrategyMode`'da **birinci** (source'suz) sayılıyor, **ikinci** (`'MISSION'`) sayılmıyor.
4. `GET /leaderboards?title=streak` → dolu; `periodType=DAILY|WEEKLY|MONTHLY` üçü de aynı all-time listeyi döner (**Prisma hatası YOK**); keyset 3 sayfa boyunca satır atlamıyor/tekrarlamıyor; `title=achievements` hâlâ boş stub.
5. **R8 kapısı:** `title=lfa` yanıtı — `identityTitle`/`vipTier`/`orderCrests`/`identityBadges` çıkarımdan **önceki** yanıtla **birebir aynı** (snapshot).
6. Boot smoke-test: `scheduler.ts` log `[16] jobs` **ve** `tme-roll` kayıtlı.
7. Regresyon: Orders 94 / VIP 88 / Events 79 / Season 73 + TME 58 — yeni kırık yok.

### FAZ 1a-iii — DURUŞ + ARK · `tests/tme/tme.stand.test.ts` (16 senaryo)

| # | Senaryo |
|---|---|
| **D1** | `heldMs = 749_999` → kanıt YOK; `750_000` → kanıt VAR (K2 eşiği) |
| **D2** | `filledQuantity > 0` → kanıt YOK (K3) |
| **D3** | **86.400 sn duran emir = TAM 1 kanıt** (birikim yok) |
| **D4** | Aynı `sourceId` ile 10 paralel `tickStand` → `TmeStandProof` **1 satır**, `standLifetime +1` |
| **D5** | **K5:** kanıt yazıldı, hiç sonraki eylem yok → roll'da `creditedAt IS NULL` **imha**; `standLifetime` artmadı, `willDays` artmadı |
| **D6** | **Adım tavanı:** aynı anda 100 emir iptal + 1 hareket → `standRun +1` (100 değil) |
| **D7** | **Gün tavanı:** 5 nitelikli kanıt, `sessionsToday = 2` → `standProofs == 2`; Cuma → 3 |
| **D8** | **B1:** tüm taahhütler kapandı + 751 sn geçti → `standRun = 0`; `standLifetime`/`standPeak` **değişmedi** |
| **D9** | **B2:** `movements == 0 && standProofs == 0` gün → roll'da `standRun = 0`; **park edilmiş açık emir korumaz** |
| **D10** | `standProofs >= 1 && movements == 0` gün → `willDays +1`; `debt` **tam yazıldı**, `streakDays = 1`, `mindScore` **değişmedi**, `league` normal yürüdü, `sittingsReached` **artmadı** |
| **D11** | `MARKET` tipi emir (K1) → kanıt YOK; `LIMIT` + rezervasyonsuz → kanıt YOK |
| **D12** | Flag kapalı (`TME_STAND_ENABLED=false`) → `TmeStandProof` satırı **yaratılmadı**, `TmeState.stand*` hepsi 0, `tickStand` no-op |
| **A1** | **Ark monotonluğu:** 10 paralel tick → `phaseMask` bit kaybı yok; `⟨NEW⟩` sonrası mask `1`'e döner |
| **A2** | **Faz 3 yalnız duruştan:** 5 dk boşluk + dönüş → `phaseMask & 4 == 0` (boşluk duruş DEĞİLDİR); credit edilmiş kanıt sonrası `& 4 != 0` |
| **A3** | `⟨BURST⟩` ön şartı: mask'te ACC/STAND yokken `gap ≤ ewma×0,35` gelse bile bit 8 **yazılmaz** |
| **A4** | `⟨MONO⟩`: `loopRun >= 5 && steps >= 8 && (mask & 8)` üçü birden; ikisi varken **yazılmaz** |

**Ek:** `rm -rf dist && npm run build` exit 0 · landed 58 TME testi + tüm faz suite'leri yeşil · `tickTme` sorgu sayısı **artmadı** (creditPendingStands mevcut transaction'ın içinde).

### FAZ 1b-0 — SAYI HİJYENİ
8. `grep -rn '%\.[01]f[KMB]' --include="*.swift" CryptoHighway` → **0 hit** (bugün 38).
9. Para/işlem/satın alma yüzeylerinde `formatToShortNumber` → **0 hit**.
10. Cihaz build exit 0; `git diff --stat`'ta `MainTabView.swift` ve `AchievementCelebrationOverlay.swift` **HİÇ YOK**; `DamageBurstEmitter.spawn/emit/window/suppressUntil` gövdeleri **bit-birebir aynı**.
11. **LFA koşusu screenshot:** ekranda **hiçbir ham tally rakamı yok**; combo `1.2M` formunda; `STOP COUNTING` mantrası artık **ham bir tally'nin üstünde belirmiyor**; APS rakamı yok, `APS` etiketi `apsAccent` rengiyle canlı.
12. **Omegatsu modal screenshot:** SCORE ve PEAK APS **tam ve gruplu**, count-up çalışıyor; `+N P1X` tam.
13. **VoiceOver:** combo hero, score kapsülü ve APS HUD **tam değeri** okuyor.
14. **FACT kapısı:** `PositionsCard` PnL `$12,340.50` (kısaltmasız, 2 hane); `CoinValue` fiyat/değişim tam; `TerminalCashCard` bakiye/tahmini toplam tam; `TerminalCaravanView` fiyat tam; IAP/Store fiyatları tam.
15. `SHOW EXACT COUNTS DURING PLAY` açık → efor sayıları R2'ye dönüyor; kapalı → geri gidiyor; **FACT sayıları hiçbir konumda değişmiyor.**
16. **Instruments:** LFA koşusu 120Hz sabit, main thread ≤ 8,33 ms, yeni timer/`repeatForever` yok.

### FAZ 1b — iOS TME yüzeyleri
17. Cihaz build + kur + **zorla yeniden başlat**.
18. **BLOKE-1 kapısı:** `git diff --stat`'ta `MainTabView.swift` ve `AchievementCelebrationOverlay.swift` **HİÇ YOK**; build exit 0.
19. Flag kapalı → Activity'de `TrueMindCard` **sıfır iz**, layout kayması yok; LFA "!" rozeti ve PULSE önceliği aynen.
20. Flag açık → kart render, tap → Hub; ladder 9 kademe + `minDays`; kilitli lig 9 `— · SEALED`.
21. **Screenshot:** `MindLeagueCrest` 9 varyant + taban-1 satırı + **hiçbir yerde `0`, `—`, "unranked" yok**; `TODAY: 2 SITTINGS` **bir kez**, gün içi `TWO SITTINGS LEFT`; oturuş pip'leri; borç/crest/extras 0'da görünmüyor.
22. **Duruş yüzeyi:** THE STANDING bölümünde **hiçbir yerde rakam yok** (yalnız yay + faz etiketi); `StandingOrdersView`'da emir fiyatı/adedi **birebir tam**; `PositionsCard`/`CoinValue`/`TerminalCashCard` rakamları **eskisiyle aynı, tam**.
23. **Ark şeridi:** `▁ ▂ ▄ █ ▓` beş glif, en kötü hâl `▁`; ark sıfırlanması **sessiz** (pop yok, kırmızı yok).
24. Lig up / seal → `AchievementCelebrationOverlay` **tek gösterim**, buton **CONTINUE** (`ctaRoute: nil`); düşüş → `THE FALL`, muted, yanıp sönmüyor.
25. `TrueMindCard`'da ve hero'da `peakLeague` **görünmüyor**; DeedsMonument'ta `PEAK MIND` **ve** `THE STANDING` bandı görünüyor; lig 9'da plinth yazıtı **birebir**.
26. Leaderboard: picker'da **"Mind League"**; seçilince period yerine **statik `ALL TIME` çipi** (layout sıçraması yok).
27. **Instruments:** Activity scroll + Hub + StandingOrders 120Hz sabit, main thread ≤ 8,33 ms; `repeatForever`/timer yok; **AttributeGraph cycle uyarısı yok**; `CharacterHeroCard`'a yeni observation eklenmediği doğrulandı.
28. Reduce Motion / `EffectsSettings` kapalı → glow ve reveal susuyor, sayılar aynen okunuyor. VoiceOver: hero **tek cümlede** lig, skor, kalan, şekil, **duruş**, borç, kapanış saatini okuyor.

### Doktrin denetimi (kabul kriteri)
29. **Taban 1** → hiçbir TME yüzeyinde `0`/`—`/"unranked" yok; `WILL` monoton. ✔
30. **+1 rekor** → `sessionTarget` günlük +1, tavansız, bağlayıcı. ✔
31. **Bölme bağlayıcı** → `planMet` şekil kapısını (`sittingsReached`) içeriyor; tek istisna `gathered`. ✔ (Y2)
32. **Dokuz gerçekten dokuz** → `tme.nine` `sittingsQualified >= 9` (≥750 sn'lik oturuşlar) + `planMet`. ✔ (Y3)
33. **Nirvana ucuz değil** → lig 9 ≥300 kesintisiz gün + ≥%70 gather oranı; **duruş bu kapıyı açmaz.** ✔
34. **Ölçü dürüst** → bir kullanıcı kararı = bir crest basamağı; servis-kapanışları ve flagged koşular rep yazmaz. ✔
35. **NASIL?** → her yüzeyde tam bir `askLine`, acıya göre öncelikli (`stand` dâhil). ✔
36. **AGAIN** → yalnız sorunun yeniden sorulduğu yerlerde; pull-to-refresh nötr. ✔
37. **Borç** → yalnız hareketle ödenir, ekranda yazılı; **duruş borca dokunmaz**; eşik önceden görünür. ✔
38. **Duruş dürüst** → çabasız bekleyiş **tam olarak 0** üretir; sayaç düşmez, pozisyon bozulursa oturuş sıfırlanır; duruş hiçbir ödül vermez. ✔ *(v4)*
39. **Beş faz bir ayna** → ark hiçbir şey vermez, kendi pop'unu atmaz, leaderboard'a girmez. ✔ *(v4)*
40. **6. Kural** → performans sırasında tally yok; performans sonrası tam sayı + analiz + feedback var. ✔ *(v4)*
41. **Finansal dürüstlük** → para/fiyat/PnL/maliyet/girdi/güvenlik/uyarı/borç **daima tam**, hiçbir ayardan etkilenmiyor, VoiceOver tam okuyor. ✔ *(v4)*
42. **Zincir** → `MOVEMENT → CHAIN → momentum → CREST → MIND SCORE → SEAL + LEAGUE`; paralel defter: `TAAHHÜT → DÖNÜŞ → THE STANDING → WILL`. ✔

---

## 15. The Reader'a sorulacaklar

v3'ün **S1-S11** soruları **açıktır ve geçerlidir** (S3(b) ve S4 hâlâ **KOD-BLOKLAYICI**: rep arz tavanı ve MOVEMENT listesinin genişletilmesi — merdivenin arzını, borcun ve ligin tüm eğrisini belirler).

**v3'te KAPANANLAR:**
- **S5 (duruşun gövdesi) → CEVAP: E — TAAHHÜT KANITI.** Attestation değil, pasif zaman damgası değil; açık taahhüt + beş kapı + dönüşte credit (§6). `POST /tme/hold` kalıcı olarak yasak.
- **S6 (duruş tutar mı ilerletir mi?) → CEVAP: C — ne tutar ne ilerletir.** Kendi kalıcı defterini yazar; yalnız `willDays +1` (§6.5).
- **S8'in ikinci yarısı (lig 3 `THE STANDING` olsun mu?) → HAYIR.** Duruş ölçülüyor ama **lige girmiyor**; adı kendi bölümünde yaşar (§3).

**v4'ün yeni soruları:**

**S12 — `liveAPS` rakamı gerçekten kalkıyor mu?**
Performans sırasında tek "hız aynası" o. v1 önerisi: rakam gider, `APS` etiketi mevcut `apsAccent` renk merdivenini taşımaya devam eder; tam PEAK APS sonuç modalında zaten var (`CountingText`). Alternatif: 5 segmentli tempo çubuğu (yeni view → risk). **Onay?**

**S13 — Ark eşik katsayıları.**
`0,6` (hızlanma) · `0,35` (patlama) · `±%25 × 5` (mono loop) · `steps ≥ 2 / 4 / 8` (dokuz). Doktrinin verdiği tek sayı **dokuz**; gerisi oyunun ölçeğine göre seçildi ve **hiçbir ödüle bağlı değil**. **Onaylanıyor mu?**

**S14 — Combo hero'nun tipografisi.**
v1: kanonik `formatToShortNumber` → `1.2M` (tek `Text`, sıfır layout riski). Alternatif (**RUNG**): mantis `1.2` büyük + basamak glifi `M` küçük, altında — doktrinin 13×13 hipnozuna daha sadık, ama iki parçalı layout. Üçüncüsü: **hiç rakam yok**, yalnız 9 noktalı DECADE CIRCLE (`InstantComboView:416-439`'daki mevcut ondalık merdivenin görünür hâli). **Hangisi?**

**S15 — FACT-BALANCE `+` işareti.**
Stat pill / header çipindeki büyük bakiyeler `1.9M+` (floor + `+`, tek dokunuşta tam) olsun mu, yoksa bakiyeler de mi **daima tam** basılsın (8 hane taşır)? **v1 varsayılanı: daima tam.**

**S16 — `+N` tap pop'unun glifleşmesi.**
Politikanın en yüksek-his-riskli maddesi: her tap'te merkeze basılan `+3`'ün **rakamı** gidip yalnız şiddeti (flash/scale/glow) kalabilir (`amount` payload'da kalır → `RealizeMagnitude.forAmount` görsel şiddeti sayıdan türetmeye devam eder). Doktrin buna "sayma" der; ama pop **kullanıcı-mühürlü** bir histir. **v1 varsayılanı: DEĞİŞMEZ.** Rakam gitsin mi, yoksa yalnız ≥1K'da mı glife dönsün?

**S17 — Duruş `mindScore`'a girmeli mi?**
v4 kararı: **HAYIR** — girseydi lig kalibrasyonu (≥300 gün + ≥%70 gather) çöker ve nirvana ikinci bir kapıdan ucuzlardı. Ama doktrin *"durmak da bir harekettir"* diyor. Duruş sonsuza dek yalnız `willDays`'te mi kalsın, yoksa ileride **kendi ayrı ligi/rozeti** mi olsun (leaderboard'a girmeden)?

**S18 — TME gün ilanının görünürlüğü.**
`TODAY: 2 SITTINGS` gün içinde bir daha hiç görünmüyor (§7b.8 madde 1). Oyuncu unutursa Hub'a girip **tam planı** görebilmeli mi (o zaman R2'ye dönmüş olur), yoksa Hub da mı birim dilinde kalsın?

**S19 — PAIN LOCATOR sınırı.**
`WHERE IT HURTS · BTC LONG −$412` doktrinin *"acıyı takip et, paraya yaklaş"* cümlesinin birebir uygulaması. Ama oyuncuyu en büyük kaybına bakmaya çağırıyor. Butonsuz/CTA'sız/timersız hâliyle onay mı, yoksa yalnız Realize All sheet'inde mi görünsün?

---

## EK A — FAZ 2 reçetesi: `AchievementCTA` → `trueMindHub` (UYGULANMADI)

**v1'de UYGULANMAZ** (BLOKE-1). Kutlama CONTINUE'sunun Hub'a varması istendiğinde **tek commit'te üç dosya birlikte** değişir; aksi hâlde build kırılır:

1. `Components/Animations/AchievementCelebrationOverlay.swift:27-29` → `enum AchievementCTA { case orderHub; case trueMindHub }`
2. `View/MainTabView.swift` — **İKİ AYRI** default'suz switch (`:438-440` ve `:443-445`, ikisi de aynı `.onReceive(.achievementCTA)` gövdesinde; biri `showSidebar` dalında, diğeri `else` dalında). **Her ikisine de** `case .trueMindHub: router.pushTrueMind()`.
3. `MainFlowRouter.swift` — `case trueMind` + `pushTrueMind()`.

**Belge dili de daralır:** *"MainTabView değişmez"* → *"MainTabView'ın rozet/PULSE kaynağı değişmez"*; doğrulama adımı 18 "yalnız bu iki satır" olarak yeniden yazılır.

---

## EK B — v4'ün doğruladığı kod iddiaları (tek bakışta)

| İddia | Doğrulama |
|---|---|
| FAZ 1a-i landed, karanlık, kablosuz | `921be0a`; `src/features/tme/tme.service.ts` tek dosya; `tests/tme/tme.service.test.ts` **58** `it()` |
| Landed sayaç ikiye ayrılmış | `schema.prisma` `sittingReached`/`sittingsReached` + `sittingQualified`/`sittingsQualified`; `tme.service.ts:388` `reached >= sessionsToday \|\| gathered` |
| `willDays` tek satır | `tme.service.ts:395` (planMet) ve `:405` (`if (movements >= 1)`) |
| `MarketDeployment` duruş için yeterli | `createdAt` · `cancelledAt` · `expiresAt` · `filledQuantity` · `status` + `@@index([userId, status])` |
| `ExchangeOrder` yetersiz | yalnız `listedAt`/`soldAt`; **`cancelledAt` YOK, `expiresAt` YOK** |
| Emir listeleme/iptal route'ları var | `market.deployment.route.ts:71` GET `/deployments`, `:89` DELETE `/deployments/:id` |
| iOS'ta emir yüzeyi YOK | `MarketPlaceViewModel.swift` — yalnız `createOrder` (`:219`); liste/iptal yok |
| `MainTabView` iki exhaustive switch | `:438-440`, `:443-445`, ikisi de tek `case .orderHub:` |
| Kanonik formatter floor kullanıyor | `SymbolFormatting.swift` `floor(shortVal * 10) / 10.0` |
| Ham Double sızıntısı | aynı dosya `<1000` dalı: `return isInteger ? String(Int(num)) : String(num)` |
| PnL para yüzeyinde kısaltılıyor | `PositionsCard.swift:45-46` `"$\(formatToShortNumber(pnlUsd))"` |
| 38 half-up sitesi | `grep -rn '%\.[01]f[KMB]' --include="*.swift" CryptoHighway` → 38 |
| `LFAStore.formatCombo` half-up | `Model/LFAStore.swift:193-198` |
| `LFAPlayView` ham combo + mantra çelişkisi | `:318-322` `STOP COUNTING / JUST ATTACK`; `:800` `Text(lfaStore.rawCombo)` 72pt |
| `liveAPS` 5Hz text morph | `:682` `Text("\(liveAPS)")` + `.contentTransition(.numericText())` |
| Ölü kod | `:1120` `computeLiveComboMul`, `:1128` `formatBigMul` — grep: yalnız tanım, çağrı yok |
| `SessionHeatTracker` deseni | `Utils/SessionHeatTracker.swift:23` `static let shared`, `:28` `coolWindow = 90`, `:62` `projectedBandLabel` — `@Published` yok |
| `RealizePayload` alanları | `PnLCelebrationOverlay.swift` — `heroText`/`subtitle`/`header`/`amount`/`magnitude`/`tone`/`accent`/`sound`/`duration`; `RealizeMagnitude.forAmount` |
| Omegatsu modal count-up | `LFAOmegatsuResultHost.swift:471-512` `CountingText`, `:886` `formatScoreNumber`, `:1068` `SessionHeatTracker.shared.registerWin()` |
| `pnlHeat` zarar 3× yakıyor | `PositionsCard.swift:64-72` — zarar `/100`, kâr `/300` |

---

_Kayıt disiplini: bu belge `TME_STREAK_DESIGN_V3.md`'nin yerine geçer. Sonraki sorgu turları bu dosyanın üstünde çalışır; her tur §0'a yeni bir alt bölüm ekler. Belge git ile versiyonlanır; her tur bir commit'tir._




