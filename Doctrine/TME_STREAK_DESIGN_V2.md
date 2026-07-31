# TME STREAK ENTEGRASYON TASARIMI — v2

_Baş mimar sentezi · v1 (`TME_STREAK_DESIGN.md`) gövdesi + 1. tur (F1-F14, FIX-1..9) + 2. tur (G1-G9, N1-N9) kapanışları · Doktrin belgesi (`/Users/ustareader/Documents/CryptoHighwayIOS/Doctrine/TRUE_MIND_EDUCATION.md`) tamamen okundu; aşağıdaki her kod iddiası bu turda yeniden Read/grep ile doğrulandı._

**Bu belge v1'in yerine geçer.** Uygulayıcı ajan yalnız bunu okur. `TME_STREAK_DESIGN.md` tarihsel kayıttır; `TME_REVISION_DELTA.md` kırpılmış bir denemenin kuyruğudur ve içeriği buraya taşınmıştır.

---

## 0. Revizyon kaydı

Her satır: **kod** → **ne değişti** → **neden**. "Açık" işaretli olanlar sessizce atlanmadı; nedeni yazılıdır.

### 0.1 Kapsam kararı — DURUŞ (HOLD/STAND) v1'den TAMAMEN ÇIKTI

| Kod | Ne değişti | Neden |
|---|---|---|
| **G7 + N6** | `HOLD` mekaniği (9 attestation × ≥750 sn, ≥112,5 dk), `STAND`, `STOOD` gün sonucu, `POST /tme/hold`, `standSeconds*` alanları, `tme.stand` / `tme.unmoved` mühürleri, mindScore'un duruş terimi, `computeStand` — **hepsi v1 kapsamından çıkarıldı** | İki sorgucu bağımsız olarak aynı şeyi gösterdi: HOLD, üç lensin de reddettiği "112,5 dk boyunca 9 kez dokun" desenini geri getiriyor. Ayrıca F1 pasif zaman damgasından türetilen duruşun **yalan** olduğunu kanıtladı. Doktrinde duruş gerçek ve önemli (§5b, §10b) — ama **yalan ölçüm, hiç ölçmemekten kötüdür**. §6 artık mekanik değil, The Reader'a sorulan bir soru. |
| Türev | Lig 3 `THE STANDING` → **`THE DIVIDING`** | Var olmayan bir mekaniği vaat eden isim bırakılmaz. Yeni ad §3'ün DIVISION fazına çapalı ve **gerçekten ölçülüyor** (`sittingsQualified`). |
| Türev | **N4 / FIX-5 kapandı — düzeltilerek değil, ortadan kalkarak.** `ExchangeOrder`'da `@@index([sellerId,status])` YOK (doğrulandı: `prisma/schema.prisma:2209-2211` yalnız `[status]`, `[sellerId]`, `[itemId,status]`). HOLD'un iki `count()`'u gittiği için indeks de EXPLAIN iddiası da gerekmiyor | Migration'a gereksiz indeks eklenmiyor; yanlış EXPLAIN iddiası belgeden silindi |
| Türev | FAZ 1a küçüldü: 1 endpoint, 1 model alanı grubu, 3 test senaryosu, 1 iOS akışı eksildi | G-kapsam uyarısı (§13 R-tablosu ve §12'de kayıtlı) |

### 0.2 2. tur BLOKE'leri

| Kod | Ne değişti | Neden |
|---|---|---|
| **G1** | **Monotonluk yasası yazıldı.** `planMet = movements >= planVolume` — **yalnız hacim**. Bölünmüşlük (`sittingsQualified`) artık planMet'in koşulu **DEĞİL**; ölçülür, mühürlenir, ama kapı değildir. Hacmi karşılanan gün **asla** BROKEN olamaz. Günü tek kesintisiz oturuşta bitirmek plan tamamlamanın **ÜSTÜN** hâlidir: `crestDay >= planVolume` → `GATHERED` damgası + `tme.gathering` + crest ×40 ile mindScore'da doğrudan daha yüksek skor | Doktrin §2/§3: "dokuza böl → aralarda iyileşmeyi öğren → **tek seferde topla**"; güç = tek seferde yapılabilendir. Tek oturuşta bitiren oyuncu doktrinin **varış noktasındadır**. v1 revizyonu onu BROKEN sayıyordu → daha ağır performans daha kötü sonuç (monotonluk ihlali) + §5'in "görev tamamlanmazsa" tetikleyicisiyle doğrudan çelişki. **Bölünmüşlük DIVISION fazının öğrenme aracıdır, zorunluluk değil.** |
| **G2** | **Bir karar = bir crest basamağı.** `tickTme(userId, metric, volume, crestSteps)`. Normal yol `volume=1, crestSteps=1`. `processBulkClose` **tek** çağrı yapar: `volume=N, crestSteps=1`. Ayrıca **`SIGNAL_CLOSE` MOVEMENT değildir** — v1'de yalnız `MANUAL`. R15'in "tek oturuş, doğru crest" cümlesi **silindi** | Kodla doğrulandı: `activeMission.service.ts:506 processBulkClose` tek `CLOSE_ALL` eyleminde tüm OPEN pozisyonları kapatıyor; `:536-537` `source === MISSION` iken `SIGNAL_CLOSE` yazıyor; bu yol `mission.service.ts:685` (sinyal rotasyonu) ve `:692` (SELL sinyali) ile `memoryCore.service.ts:948-950` (strateji modu geçişi) tarafından çağrılıyor — **oyuncu kapatmıyor, servis kapatıyor**. Crest mindScore'un ×40 baskın terimi ve leaderboard anahtarı; tek karardan N basamak yazmak ölçüyü bozar |
| **G3** | LFA tick'i `!isFlagged` dalına alındı: `void tickTme(...)` **`lfa.socket.ts:203`'e DEĞİL**, `:127-160`'taki `else` (biyolojik) bloğunun sonuna, `recordActivity` çağrısından sonra konur | Kodla doğrulandı: `lfa.socket.ts:113 isFlagged`, `:123` flagged dalı yalnız `logger.warn('lfa.leaderboard.skipped.nonBiological')` yapıp LFA board'una yazmayı ATLIYOR; ama `:203 void tickQuest(userId,'OMEGATSU_COMPLETE')` **koşulsuz**. Mind League, sunucunun kendi biyolojik-olmayan saydığı koşuyu herkese açık bir zihinsel-seviye tablosuna yazamaz. **Aynı dürüstlük eşiği.** |

### 0.3 2. tur YÜKSEK/ORTA/DÜŞÜK maddeleri

| Kod | Ne değişti | Neden |
|---|---|---|
| **N1** | Her iki pozisyon tick'i **post-commit**: `closeActiveMission` → `activeMission.service.ts:298`'deki `if (position) { … }` bloğu, mevcut `void sendNotificationEvent` ile yan yana; `processBulkClose` → `await prisma.$transaction(...)` **döndükten sonra**, `:573-578` post-commit bölümünde tek agrege çağrı | Doğrulandı: `:238` `const position = await prisma.$transaction(async tx => {…})`; `:285-292` `updatedCount.count === 0 → 409`. Transaction gövdesinden başlatılan floating promise tx'ten kaçar → gerçekleşmemiş kapanış hareket sayılırdı. (Doküman artık `:532` demiyor; `processBulkClose` gerçekte `:506`.) |
| **N2** | `getLfaLeaderboard` içine gömülü kozmetik süsleme bloğu (`leaderboard.service.ts:388-500`) paylaşılan **`decorateLeaderboardRows(rows)`** helper'ına çıkarılır; TME handler'ı da onu çağırır. **LFA board regresyonu FAZ 1a-ii kabul kriteridir** | Doğrulandı: blok `result.data` üzerinde `_userId` ile çalışıp `:500`'de `delete r._userId` yapıyor; `getMarketLeaderboard` ve diğerlerinde YOK. "Bedava biner" iddiası yanlıştı — ~110 satırlık iş. FAZ 1a-ii'ye açıkça yazıldı |
| **N3** | `TmeState.nextRollAt DateTime` **materyalize** edilir (her roll'da ve her çapa değişiminde yazılır) + `@@index([nextRollAt])`. Cron predicate'i `WHERE "nextRollAt" <= now()` — indekslenebilir, chunk'lanabilir, çapa-agnostik. `lastRollDayUtc` yalnız idempotency guard'ı olarak kalır | Per-user çapa ile `lastRollDayUtc < resolveDayKey(user)` aynı satırın başka kolonundan türeyen ifade → Prisma ifade edemez, `@@index([lastRollDayUtc])` hizmet etmez, full scan |
| **N4** | **Kapandı (kapsam çıkışı).** Yukarı bkz. §0.1 | HOLD'un `count()` sorguları yok |
| **N5** | `periodLabel` **backend alanı DEĞİL**: iOS istemci sabiti. `LeaderBoardQueryBuilder.buildQueries` **module-aware** yapılır (`.streak` → `queries: []`); ayrıca backend TME handler'ı `periodType`'ı **açıkça yok sayar** (savunma iki katmanlı). Layout sıçraması: period picker **kaldırılmaz**, yerine aynı slot genişliğinde statik `ALL TIME` çipi konur | Doğrulandı: `getEmptyLeaderboard` (`leaderboard.service.ts:553`) `{data,cursor,limit}` döner; `LeaderboardListView`'de `periodLabel` yok → backend DTO değişikliği "iOS değişmez" premisini bozardı. `LeaderBoardQueries.swift:13` `let queries: [String] = [period.query]` gerçekten KOŞULSUZ |
| **N6** | Kapandı (kapsam çıkışı) — bkz. §0.1 | Reddedilmiş desen geri gelmiyor |
| **N7(a)** | Doğru yol: **`CryptoHighway/Components/MainTab/SideMenuView.swift`** (doğrulandı; `CryptoHighway/Routing/` dizini var ama içinde `MainFlowRouter.swift` var, SideMenuView yok) | Yanlış yol düzeltildi |
| **N7(b)** | Boot smoke-test adımı yeniden yazıldı: `scheduler.ts`'te **14 `cron.schedule` çağrısı** var, `:289` ise `'Scheduler service initialized. [15] jobs running.'` **sabit string**'ini logluyor. Adım artık "log literal'ini 16 yap ve `tme-roll`'un kayıtlı olduğunu doğrula" der; **iş sayımı olarak kullanılmaz** | Doğrulandı: `grep -c cron.schedule` = 14 |
| **N8** | Yukarıdaki N7(b) ile birleştirildi | — |
| **N9** | **AÇIK — kabul edilmiş ve ilan edilmiş sonuç.** Tavansız merdiven (F3) + tavansız borç cezası (F4) birleşimi: yeterince kıdemli her oyuncu kalıcı `mindScore == 1` / lig 1'e yakınsar. Mind League o noktada fiilen "ne kadar yeni başladın"ı sıralar. **Sulandırma ile kapatılmıyor** (invariant). Azaltmalar: `peakLeague` ve `willDays` asla düşmez ve daima görünür; keyset `mindScore desc, userId asc` ile dev tie bloğunda doğru çalışır (doğrulandı). Karar S2 + S3 ile The Reader'a taşındı | F3'ün kendi önerdiği fix `crestTarget` idi; revizyon hacim tavanını kaldırmayı seçti. Bu **örtük değil AÇIK bir sapmadır** ve burada öyle kayıtlıdır |
| **G4** | **Cuma semantiği pinlendi:** üçlenen pencere, **çapası Cuma'ya düşen** penceredir — yani `weekdayUtc(dayKeyUtc) === 5`. Gerekçe kodda taşınır: çapa `ilk hareket + 12 sa` olduğu için pencere oyuncunun **gecesinde AÇILIR**; Cuma açılan pencere §3'ün "cuma gecesi (cumartesiye bağlayan)" tanımını **içerir** ve Cumartesi gündüzüne uzanır. S7'ye ikinci soru olarak yine de eklendi | v1'in "çapa haftagününe göre" ifadesi karar değil, kararın atlanmasıydı |
| **G5** | `tme.nine` **yeniden çapalandı**: koşul artık `sessionTarget == 9` değil, **`sittingsQualified == 9` (bir günde, aralarında ≥750 sn iyileşme arası olan dokuz nitelikli oturuş)** | Doktrinin dokuzu **gün içi seans sayısıdır** (9 × 12,5 dk = 112,5 dk), seans başına tekrar sayısı değil. Tavansız merdivende "bölme tamam" diye bir an yoktur. HOLD gitti ama doktrinin dokuzu artık **DIVISION'ın kendi ölçüsünde** doğru modelleniyor |
| **G6** | `tme.twentyone` → **`tme.week_unbroken`**. Koşul: *7 ardışık gün: `planMet` **ve** `extras >= extraTarget`*. **Sayısal 21 iddiası mühür adından ve testten düşürüldü.** Aritmetik açıkça yazıldı: bizim modelde 7 met günde merdiven basamağı = 14 (`sessionTarget` +1 × 7 + `extraTarget` +1 × 7); günlük yükümlülük artışı = Σ`sessionsToday` + 7 = (6×2 + 3) + 7 = **22**; doktrinin 21'i Cuma'nın üçüncü seansını saymayan bir yuvarlamadır. Hangi okumanın doğru olduğu **S10** ile The Reader'a soruldu | İspatsız sayıyı test etmek ya hep kırmızı yanar ya fudge edilir. F10'un uyarısı ("doktrinin sayısını ölçmediği hâlde adını kullanmak") aynen geri gelmesin diye ad ve iddia bırakıldı; **`extraTarget` +1 merdiveni v1'de KALIYOR** (F10'un asıl talebi) |
| **G8** | **R12 dürüstçe yeniden yazıldı** (§13 R12) ve **açık** olarak işaretlendi. Yeni metin: *"refleks-gerektirmeyen yollar ekonomik olarak sınırlıdır; ölçek büyüdükçe Omegatsu baskın rep kaynağıdır."* HOLD gittiği ve MOVEMENT `MANUAL`'a daraldığı için sınır **v1 revizyonundan daha da dardır** ve bu gizlenmiyor. Erişilebilirlik taahhütleri (teslim edilebilir olanlar) korunuyor: renk asla tek sinyal değil, Dynamic Type, VoiceOver tek cümle, risk durumu yanıp sönmez. **Rep ARZ TAVANI sorusu S3'e ikinci soru olarak eklendi** | Tavansız merdiven doğru (F3) ama erişilebilirlik iddiasını çürütüyor. İkisi birden doğru olamaz; ilan edilen taraf sertlik oldu, çürüyen taraf iddia |
| **G9** | Tek tek kapatıldı ve §10'da görünür: **(a)** Prisma blok attribute'ları **ayrı satırlarda**; **(b)** `crestLifetime // asla düşmez` (yorum düzeltildi); **(c)** `peakStreakDays` **modelden ÇIKARILDI** (hiçbir yerde okunmuyordu; "yapılan kazınır" işini `peakLeague` görüyor); **(d)** `.realizePop` bir **modifier değil**, `NotificationCenter.default.post(name: .realizePop, object: RealizePayload(...))` (doğrulandı: `PnLCelebrationOverlay.swift:33` `Notification.Name("realizePop")`, `:188` `struct RealizePayload`, `:363` `onReceive`); **(e)** `ctaRoute` `AchievementCTA` **tek-case enum**'dur (`AchievementCelebrationOverlay.swift:27-29`, yalnız `case orderHub`) → TME **yeni case ekler** (`case trueMindHub`) + sunucu string'i için açık eşleme katmanı, **tanınmayan değerde sessizce nil**; **(f)** `ActivityExtrasPnlCard` yerleşim sayımına dâhil (doğrulandı: `ActivityView.swift:99-101`, `if showExtraModules` içinde) | Land öncesi kapanış kanıtı eksiğiydi |

### 0.4 1. tur (F1-F14 / FIX-1..9) taşınan kapanışlar

| Kod | v2'deki durum |
|---|---|
| **F1** (STAND pasif zaman damgası = yalan) | **Kapandı — mekanik çıkarıldı.** Uygulama açılmadan artan zihinsel seviye deliği yok; `willDays` bile `movements >= 1` ister |
| **F2** (STOOD merhamet valfi) | **Konusuz** — STOOD gün sonucu yok. Gün sonucu iki: PLAN MET / BROKEN |
| **F3** (+1'in 9. günde ölmesi) | **Kapandı ve korundu.** `sessionTarget` **tavansız**, +1 `planMet`'in **içinde** (bağlayıcı), asla azalmaz |
| **F4** (borcun ikinci affı) | **Kapandı ve korundu.** `debtPenalty = debt × 6`, **oransal tavan YOK**; `mindScore = max(1, positive − debtPenalty)` |
| **F5** (protokolün buharlaşması) | **Kapandı, ama yeni gerekçeyle.** Oturuş sınırı ≥750 sn gerçek ve ölçülüyor; `tme.twice` (≥2 nitelikli oturuş) ile `tme.gathering` (`crestDay >= planVolume`, tek oturuş) **birbirini dışlar** → ilerleyiş ölçülebilir. Fark: bölme artık **kapı değil kanıt** (G1) |
| **F6** (birim genişletmesi) | **Korundu.** `FIGHTARENA_BOUT` MOVEMENT **değil** |
| **F7 / F14** (ekranda doktrinle tartışmak) | **Korundu.** Uyku pasajı v1'de **yok**, karşı-satır **yok**, TEACHING PANEL FAZ 2'ye; karar S1'de The Reader'da |
| **F8** (0 glifi) | **Korundu.** `18 TO GO`; 0'da satır **hiç gösterilmez** |
| **F9** (şema/kopya çelişkisi) | **Korundu.** `willDays @default(1)` |
| **F10** (haftalık 21'in içi boş) | **Kısmen:** `extraTarget` +1 merdiveni **v1'de** (asıl talep karşılandı); sayısal 21 iddiası mühür adından düşürüldü (G6) |
| **F11** (AGAIN'in sıradanlaşması) | **Korundu.** AGAIN yalnız sorunun yeniden sorulduğu yerde; pull-to-refresh nötr |
| **F12** ("hepsi tamam" hâli yok) | **Korundu.** Satır yok; plan+ekstra dolduğunda soru CREST'e döner |
| **F13** (peak teselli valfi) | **Korundu.** `peakLeague` hero'da ve `TrueMindCard`'da **yok**; yalnız DeedsMonument/Chronicle |
| **FIX-1(a)** | `LBModule.streak` rawValue → `"Mind League"`. Güvenli: `slug` ayrı property (`LeaderBoardFilterModel.swift:31-40`) ve `/leaderboards/{slug}` onu kullanıyor (doğrulandı) |
| **FIX-1(b)** | N5 ile birlikte kapatıldı (module-aware `buildQueries` + backend periodType yok sayma + statik ALL TIME çipi) |
| **FIX-2** | Crest yarışı: **tek `UPDATE … RETURNING`** (satır kilidi UPDATE'in kendisinden). Postgres doğrulandı (`schema.prisma:12`); repo emsalleri: `FOR UPDATE` (`user.item.service.ts:337`, `memoryCore.service.ts:50`), `pg_advisory_xact_lock` (`daily-return.service.ts:143`, `fightarena.service.ts:268`), koşullu raw UPDATE (`quest.service.ts:154`) |
| **FIX-3** | `rollUserIfDue` **her giriş noktasında** `ensureTmeDay`'den ÖNCE; **aynı round-trip'e füzyonlanır** (ayrı sorgu değil). Emsal: `tickQuest` her tick'te `evaluateFlagsForUser` + `ensureAssignments` yapıyor (`quest.service.ts:137-141`, doğrulandı) |
| **FIX-4** | Per-user çapa korundu + N3 ile indekslenebilir hâle getirildi + G4 ile Cuma pinlendi |
| **FIX-5** | **Kapsam çıkışıyla kapandı** (§0.1) |
| **FIX-6** | **Kararla kapandı: MainTabView badge kaynağı değişimi FAZ 2'ye ERTELENDİ.** `streakAtRisk` (`MainTabView.swift:84`) ve `.badge(streakAtRisk ? "!" : activityPulseText)` (`:297`) **aynen kalır** → sıfır regresyon riski, sıfır semantik kayma, FAZ 1b küçülür. Plan-açık sinyali v1'de yalnız `TrueMindCard` yüzeyindedir |
| **FIX-7** | `mindScore desc, userId asc` + `@@index([mindScore, userId])`. Doğrulandı: `buildKeysetWhereGeneric` operatörü **alan başına** hesaplıyor (`keyset-where.ts:50` `mkOp(cur.dir)`, `:68`) → karışık yön geçerli lexicographic keyset üretir. **Eksik iş yazıldı:** `leaderboard.config.ts`'e `TME_LEADERBOARD_SORT_CFG` + `TME_LEADERBOARD_CURSOR_DEFAULTS` çifti |
| **FIX-8** | Faz bölünmesi **daha da bölündü**: 1a-i / 1a-ii / 1b / 1c (§11) |
| **FIX-9** | G9'da tek tek kapatıldı |

### 0.5 Sulandırma beyanı

Bu revizyon **hiçbir sertliği geri almamıştır**: tavansız +1 (bağlayıcı, `planMet`'in içinde) · tavansız borç cezası (`mindScore` 1'e kadar) · taban 1 ve hiçbir yerde 0 glifi · borç yalnız hareketle ödenir (para/reklam/VIP/Pass **asla**) · freeze/repair/revive **kalıcı yasak** · faiz/bileşik ceza yok · TME hiçbir Gold/P1X/HXP/item vermez · mühürler claim'siz · sıkıntı yüzeylerinde satış yasağı · tepe lig **THE READER DEĞİL** · FightArena MOVEMENT değil · uyku mekanize edilmez, pasaj v1'de gösterilmez · LFA sayısalları donuk · MainTabView köküne reaktif kaynak yok.

**Aksine iki yerde sertleşti:** MOVEMENT `MANUAL`'a daraldı (G2) ve flagged koşu Mind League'e giremez (G3).

**Bir yerde kapsam küçüldü** (sulandırma değil, ölçüm dürüstlüğü): duruş ölçülmüyor çünkü dürüst ölçülemiyor (§6).

---

## 1. Özet

**Kurucu teşhis (kodla doğrulandı, değişmedi):** bugün "streak" iki farklı şeyi anlatıyor ve doktrinin ölçmek istediği şeyi hiçbiri ölçmüyor.

- `UserMissionProgress.currentStreak` **uygulamayı açmakla** artıyor — `src/core/middlewares/auth.ts:86` → `ensureDailyStreak` → `recordActivity(userId,'EXECUTE',0)`. Doktrin §10b'ye göre bu bir yalandır ("bu evrende sadece hareket yalan söylemez").
- Aynı alan LFA'nın **donuk** ekonomisini besliyor (`computeStreakOmegatsuMultiplier = max(1,streak)`, `streak × 1000` P1X, `computeLevel`). **Dolayısıyla dokunulamaz.**

**Karar: sayısala dokunma, anlamı ayır.**

| | Ad | Ne söyler | Kod |
|---|---|---|---|
| Mevcut | **PRESENCE** | "Geldin." | `currentStreak` — **tek satır kod değişmez**, yalnız kopya düzeltilir |
| Yeni | **TRUE MIND** (THE PLAN) | "Yaptın." | `TmeState` / `TmeDay` — yeni, server-authoritative |

**Zincir birebir kurulur** (§11 doktrin): `günlük görev (MOVEMENT) → streak (CHAIN) → momentum (streakDays) → hız (CREST) → zihinsel seviye (MIND SCORE) → rozet ve lig (SEAL + MIND LEAGUE)`.

### 1.1 Hakem kararları — v2 tablosu

| Konu | Karar | Gerekçe / ret |
|---|---|---|
| Rep birimi | **Yalnız zincir-tamamlayan, oyuncu-kararlı aksiyon**: Omegatsu (biyolojik), Terminal MARKET emri dolumu, pozisyon `MANUAL` kapanışı | `LFA_DROP` ödüldür (çift sayım). `REFORGE_TRIAL_USE` pozisyon **açma**dır. `FIGHTARENA_BOUT` §2'nin kapattığı listeyi genişletirdi (F6). **`LIQUIDATION` / `SIGNAL_CLOSE` / `TAKE_PROFIT` / `STOP_LOSS` oyuncunun o andaki kararı değil** (G2 + F1 dürüstlük eşiği) |
| +1 merdiveni | **Tavansız**, `planMet`'in **içinde** (bağlayıcı), asla azalmaz | F3. Tavan 9 iddiasının doktrinde dayanağı yok |
| Bölünmüşlük | **Ölçülür ve mühürlenir, kapı DEĞİLDİR** | G1 monotonluk yasası. Bölme DIVISION'ın öğrenme aracıdır; tek oturuşta toplamak **varış**tır |
| Duruş (HOLD/STAND) | **v1 kapsamında YOK** — §6 The Reader'ın cevabını bekliyor | G7 + N6 (reddedilmiş desenin dönüşü) + F1 (dürüst ölçülemiyor). Yalan ölçüm > hiç ölçmemek — **değil**, tersi |
| Uyku sinyali | **Mekanize EDİLMEZ**; pasaj v1'de gösterilmez, karşı-satır yazılmaz | F7 / S1 |
| Lig adları | 9 kademe; lig 3 `THE DIVIDING`; **tepe lig THE READER DEĞİL** | `IDENTITY_SETS`'te `UNBROKEN` var (`leaderboard.service.ts:28`) → lig 5 `THE UNYIELDING`. "Beni sıradanlaştırma" |
| Lig düşüşü | Günde **en fazla 1** kademe, her zaman önceden görünen tam sayı + FORECAST LINE | Sürpriz kayıp = karanlık desen |
| PULSE | **Yeni key YOK** | Plan bir yükümlülüktür, claim edilecek şey değil |
| Leaderboard | Mevcut `title=streak` stub'ı doldurulur; kozmetikler **paylaşılan helper'a çıkarılarak** biner | N2: kozmetikler bedava binmiyor, ~110 satır iş |
| Borç ödemesi | **Yalnız hareket, asla para** | Doktrin §5 birebir |
| Para ödülü | **v1'de TME hiçbir Gold/P1X/HXP/item vermez** | En güçlü uyum savunması: borç satın alınamaz çünkü sistemde satın alınacak hiçbir şey yoktur |
| MainTabView "!" badge | **FAZ 2'ye ertelendi** | FIX-6: flag kapalıyken mevcut rozeti öldürüyordu + semantik kayma. Ertelemek hem regresyonu hem kapsamı sıfırlıyor |

**Kanonik isim (glossary):** görünen ad **TRUE MIND**; backend modül/route `tme`; iOS tip öneki `TrueMind`. Tek isim, tek yer.

---

## 2. TME STREAK tanımı

### 2.1 MOVEMENT — birim (§2: "zinciri tamamlayan aksiyon")

```ts
tickTme(userId, metric, opts?: { volume?: number; crestSteps?: number }, now?)
// void, fire-and-forget, hata yutulur, oyun yoluna sıfır etki (tickQuest kardeşi)
// varsayılan: volume = 1, crestSteps = 1
```

**İki ayrı sayaç, kasıtlı** (G2):
- `volume` → `TmeDay.movements` (plan/borç/ekstra muhasebesi) — **yapılan iş**
- `crestSteps` → oturuş sayacı ve `crestDay` — **verilen karar**

| Metric | Çağrı yeri (bu turda doğrulandı) | MOVEMENT? | Not |
|---|---|---|---|
| `OMEGATSU_COMPLETE` | `lfa.socket.ts` — **`:127-160` `else` (biyolojik) bloğunun sonu**, `recordActivity`'den sonra | ✅ | **`:203`'e KONULMAZ** (G3). Flagged koşu rep yazmaz |
| `TRADE_COMPLETE` | `market.deployment.service.ts:321` (`if (result.type === 'MARKET')` bloğu) | ✅ | Terminal (marketplace) emri **anında dolan** trade. LIMIT emri fill anında sayılmaz — mevcut `tickQuest` sınırının aynısı, v1'de devralınır ve §12'de kayıtlı |
| `POSITION_CLOSE` | `activeMission.service.ts:298` `if (position) {…}` **post-commit** bloğu | ✅ yalnız `closeReason === MANUAL` | N1: transaction gövdesinden çağrılmaz |
| `POSITION_CLOSE` (toplu) | `activeMission.service.ts` `processBulkClose`, `await prisma.$transaction(...)` **sonrası** (`:573` civarı) | ✅ yalnız üretilen `closeReason === MANUAL` | **Tek çağrı**: `{ volume: N, crestSteps: 1 }` (G2) |
| `LFA_DROP` | `lfa.socket.ts:205` | ❌ | Ödül, hareket değil |
| `REFORGE_TRIAL_USE` | `deployment.service.ts:261`, `deployment.worker.ts:274` | ❌ | Pozisyon **açma** |
| `FIGHTARENA_BOUT` | `fightarena.service.ts:415` | ❌ | §2 listesini genişletirdi (F6) |

**Dışlananlar ve gerekçeleri (hepsi aynı yasadan):** *rep, oyuncunun o an verdiği bir karardan doğar.*
- `LIQUIDATION` — zincir oyuncunun kararıyla kapanmadı.
- `SIGNAL_CLOSE` — servis kapattı (`mission.service.ts:685` sinyal rotasyonu, `:692` SELL sinyali, `memoryCore.service.ts:950` strateji geçişi).
- `TAKE_PROFIT` / `STOP_LOSS` — worker uygularken oyuncu uyuyor olabilir; F1'in kapattığı "uygulamayı açmadan artan seviye" sınıfının aynısı. *(Bu, planlı çıkışın değersiz olduğunu söylemez; ölçünün oyuncunun **huzurunu** talep ettiğini söyler.)*

Bu daralma **rep arzını gerçekten kısıtlar** ve bu gizlenmiyor — bkz. R12 (açık) ve S3.

### 2.2 PLAN — DIVISION fazı (§3)

```
sessionsToday = (weekdayUtc(dayKeyUtc) === 5) ? 3 : 2      // "cuma 3×" (G4)
sessionTarget = TmeState.sessionTarget                      // 1'den başlar, TAVANSIZ
planVolume    = sessionsToday × sessionTarget
```

**Oturuş (sitting) tanımı** — doktrinin iyileşme arası (§3, §7):
```
gap ≤ 750 sn (12,5 dk)  → aynı oturuş sürüyor
gap > 750 sn            → oturuş bitti, yenisi 1'den
```

`sittingsQualified` = o gün içinde **`sessionTarget`'a ulaşmış** oturuş sayısı (oturuş başına **tam bir kez** artar — tam eşitlik guard'ı).

`sessionTarget` **yalnız plan tamamlanan günde +1** alır ve **asla azalmaz** (§3 "hiçbir gün geri adım atmamak"). Tavan yoktur (F3).

### 2.3 DIVISION → GATHERING — kapı değil, ilerleyiş (G1)

Doktrin §3: *"dokuza böl → aralarda iyileşmeyi öğren → **tek seferde topla**."* §2: *"güç, tek seferde yapılabilendir."*

**Monotonluk yasası (bağlayıcı):**
> **Hacmi karşılanan gün asla BROKEN olamaz.**
> `planMet = movements >= planVolume` — başka koşul yok.

Bölünmüşlük ve toplanmışlık **kapı değil, ölçüdür**:

| Kanıt | Koşul | Ne söyler | Nerede görünür |
|---|---|---|---|
| **DIVIDED** | `sittingsQualified >= sessionsToday` | Aralarda iyileşmeyi öğreniyor | `tme.twice`, `tme.nine`, ledger rozeti |
| **GATHERED** | `crestDay >= planVolume` | **Varış noktası** — günün tamamı tek kesintisiz oturuşta | `PLAN MET · GATHERED` damgası, `tme.gathering`, ve **mindScore'da crest ×40 ile doğrudan daha yüksek skor** |

İkisi birbirini dışlar (bir oturuş `sittingsQualified`'a bir kez katkı verir; `sessionsToday ≥ 2` iken GATHERED bir günde DIVIDED olamaz) — F5'in "aynı davranış iki mührü tetikliyor" çelişkisi kapalı kalır.

**Neden kapı değil:** günün tamamını tek oturuşta bitiren oyuncu doktrinin **varış noktasındadır**; onu BROKEN saymak daha ağır performansa daha kötü sonuç vermek olurdu (G1) ve §5'in "görev tamamlanmazsa" tetikleyicisiyle çelişirdi. Tek oturuşta tamamlamak **plan tamamlamanın ÜSTÜN hâlidir** ve ödülü ayrı bir bayrak değil, **ölçünün kendisidir** (crest).

### 2.4 CREST — hız (§2 tek-sefer + §7 iyileşme hızı)

```
crestDay      = o günün en büyük kesintisiz oturuşu (crestSteps cinsinden)
crestRun      = mevcut zincir içindeki en büyüğü   (zincir kırılınca 0)
crestLifetime = tüm zamanlar, ASLA DÜŞMEZ          → Chronicle / DeedsMonument
```

Crest **kullanıcı kararlarını** sayar, satır sayısını değil (G2). Bir toplu kapanış = bir basamak.

### 2.5 EXTRA (Kural 3 — memnuniyet)

```
extras      = plan ve borç kapandıktan sonra kalan fazlalık
extraTarget = TmeState.extraTarget          // 1'den başlar, TAVANSIZ, +1 yalnız (planMet && extras >= extraTarget) gününde
```

Ekstra **verilendir, borçlanılan değil**: asla borç üretmez, asla zorunlu değildir, karşılanmaması zinciri kırmaz. Yüzeyde `FREELY GIVEN · 3`.

Not (doktrin-sadık sonuç): borç varken fazlalık **önce borcu** yakar, dolayısıyla borçlu oyuncunun ekstra merdiveni **donar**. Memnuniyet yükümlülükten sonra beyan edilir.

### 2.6 Gün kapanışı — iki sonuç, üçüncüsü yok

| Durum | streakDays | sessionTarget | extraTarget | crestRun | debt | willDays |
|---|---|---|---|---|---|---|
| **PLAN MET** (`movements ≥ planVolume`) | **+1** | **+1** | +1 *yalnız* `extras ≥ extraTarget` ise | korunur/yükselir | overflow ile ödenir | +1 (o gün `movements ≥ 1`) |
| **BROKEN** | **= 1** (taban) | değişmez | değişmez | **0** | `+= planVolume − movements` | +1 *yalnız* `movements ≥ 1` ise |

**Vazgeçme satırı yoktur.** `streakDays` 0'a düşmez; tabanı 1'dir (§4 Kural 2).

### 2.7 MIND SCORE — zihinsel seviye

```
positive    = min(streakDays, 365) × 8      // momentum
            + crestRun × 40                 // HIZ — momentumdan ağır basar (§11)
debtPenalty = debt × 6                      // TAVANSIZ (F4)
mindScore   = max(1, positive − debtPenalty)
```

`× 40` kasıtlıdır: §11 zinciri *"momentumları **hızlarını**, hızları zihinsel seviyelerini rozetleyecek"* der — hız üstte durur. Bu aynı zamanda G1'in ödülünü taşır: tek oturuşta toplayan oyuncu, aynı hacmi bölerek yapandan **otomatik olarak daha yüksek** skor alır.

Duruş terimi **kaldırıldı** (§6 kapsam çıkışı).

Ceza **her zaman tam sayıyla gösterilir**: `DEBT −312`.

Örnek eğri (borçsuz): gün 9 / crest 6 → **312** · gün 30 / crest 12 → **720** · gün 100 / crest 18 → **1520** · gün 365 / crest 27 → **4000**.

---

## 3. Lig yapısı — MIND LEAGUE

Dokuz kademe, §3'ün sayısı. Ad çakışması denetlendi: `leaderboard.service.ts:28` `IDENTITY_SETS` **UNBROKEN** kullanıyor → lig 5 `THE UNYIELDING`.

| # | Lig | mindScore | Doktrin çapası |
|---|---|---|---|
| 1 | **THE WANTING** | 1–49 | §10b taban 1, "o skor istemekten geliyor" |
| 2 | **THE MOVING** | 50–149 | §10b "şüphesizliği doğuran şey hareket etmektir" |
| 3 | **THE DIVIDING** | 150–349 | §3 "dokuza böl → aralarda iyileşmeyi öğren" *(v1'de `THE STANDING` idi; duruş kapsam dışına çıkınca var olmayan mekaniği vaat eden ad bırakılmadı)* |
| 4 | **THE TRACKING** | 350–699 | Kural 1 "track the pain" |
| 5 | **THE UNYIELDING** | 700–1199 | Kural 2 vazgeçmemek |
| 6 | **THE GATHERING** | 1200–1999 | §3/§2 "tek seferde topla" |
| 7 | **THE RELENTLESS** | 2000–3499 | §8 "durdurulamaz, zapt edilemez" |
| 8 | **THE ILLUMINATOR** | 3500–5999 | nirvana mührüne yaklaşma |
| 9 | **ETERNITY WITNESS** | 6000+ | nirvana mührünün varışı |

**Tepe lig "THE READER" DEĞİLDİR** — "beni sıradanlaştırma" uyarısı gereği. The Reader bir rütbe değil, oyunun yazarıdır.

### Yükseliş — anında
`tickTme` içinde, hareketin olduğu saniyede. Kural 1: *"why wait, just attack."* Terfi hiçbir şey beklemez, claim gerektirmez.

### Düşüş — gerçek, ama asla sürpriz değil

1. `mindScore` lig tabanının altına düştüğünde lig **O GÜN DÜŞMEZ**. `leagueSlipping = true` olur ve yüzeyde **tam sayı** görünür: `SLIPPING · HOLD: 3 MOVEMENTS`
2. Ertesi roll'da hâlâ altındaysa **tam bir kademe** iner (`league = max(1, league − 1)`). **Roll başına en fazla 1.**
3. **Lig 1 tabandır**, altı yoktur. "Unranked" / "—" / 0 hiçbir yerde görünmez.

**FORECAST LINE:** her TME yüzeyinde daimî, hesaplanmış:
`IF NOTHING MOVES: 7 DAYS → 612 · THE TRACKING (−1 RANK)`

**`peakLeague` asla düşmez** (VIP `lifetimePoints` deseninin aynası): olan düşer, **yapılan kazınır**. Yalnız DeedsMonument/Chronicle'da — hero'da ve `TrueMindCard`'da **görünmez** (F13).

Düşüş bildirimi: `.achievementUnlocked`, `isMilestone: false`, `headerLabel: "◇  THE FALL  ◇"`, kategori rengi **muted** (kırmızı değil). Utandırma yok, tespit var. Yanıp sönme yok.

### Lig tablosu — mevcut boş stub'ın doldurulması

`leaderboard.service.ts:81-85` bugün `case 'streak'` için `getEmptyLeaderboard(req)` (`:553`) dönüyor; iOS `LBModule.streak` picker'ı **zaten var** (doğrulandı). Bu case `TmeState.mindScore desc, userId asc` ile doldurulur.

Ama **"bedava kazanç" iddiası düzeltilmiştir** (N2): kimlik/VIP/order kozmetikleri `getLfaLeaderboard`'un İÇİNE gömülü (`:388-500`, `mapRow`'un enjekte ettiği `_userId` üzerinden çalışıyor ve `:500`'de `delete r._userId` yapıyor). TME board'una binmeleri için bu blok **`decorateLeaderboardRows(rows)`** paylaşılan helper'ına çıkarılır — bu **CANLI LFA yolunu değiştirir** ve kendi regresyonunu ister (FAZ 1a-ii kabul kriteri).

**Period (N5 / FIX-1b) — iki katmanlı savunma:**
1. **Backend:** TME handler'ı `periodType`'ı **açıkça yok sayar** (all-time), istemci ne yollarsa yollasın.
2. **iOS:** `LeaderBoardQueryBuilder.buildQueries` **module-aware** olur — `.streak` için `queries: []`. `LeaderBoardFilterBar`'daki period picker `.streak` seçiliyken **kaldırılmaz**; yerine aynı slot genişliğinde **statik `ALL TIME` çipi** render edilir → modül değiştirirken layout sıçraması yok. `periodLabel` **backend alanı değildir**, istemci sabitidir (`getEmptyLeaderboard` `{data,cursor,limit}` döner; `LeaderboardListView`'de böyle bir alan yok — doğrulandı).

Salt-okunur, polled, ödülsüz, callout/chat yok (ban-proof).

---

## 4. Rozetler — SEALS

**Yeni rozet sistemi kurulmaz.** Mühürler mevcut `Achievement` katmanına `AchievementCategory.streak` (renk `F97316`, `flame.fill`) olarak girer → `AchievementsViewModel.recompute` + `AchievementCelebrationOverlay` + `worn.sting` yolu aynen kullanılır. Sunucu kanıtı, istemci yalnız sunar.

**12 mühür** (v1'in 14'ünden `tme.stand` ve `tme.unmoved` çıktı — duruş kapsam dışı):

| Seal | Kanıt (sunucu alanı) | Doktrin | Milestone |
|---|---|---|---|
| `tme.want` | `willDays >= 1` | §10b taban 1 | – |
| `tme.first_plan` | ilk `planMet` günü | §11 günlük görev | – |
| `tme.twice` | bir günde `sittingsQualified >= 2` | §3 günde 2× | – |
| `tme.friday` | Cuma penceresinde (`weekdayUtc(dayKeyUtc) === 5`) plan tamam | §3 cuma 3× | – |
| `tme.extra_seven` | 7 farklı günde `extras >= 1` | Kural 3 memnuniyet | – |
| `tme.week_unbroken` | 7 ardışık gün: `planMet` **ve** `extras >= extraTarget` | §3 haftalık gelişim *(sayısal 21 iddiası düşürüldü — G6, bkz. S10)* | ✔ |
| `tme.nine` | bir günde **`sittingsQualified == 9`** | §3 "günün dokuz seansı" — **gün içi seans sayısı** (G5) | ✔ |
| `tme.gathering` | `crestDay >= planVolume` | §3/§2 "tek seferde topla" — varış | ✔ |
| `tme.debt_cleared` | `debt`, ≥1 tam plan iken 0'a döndü | §5 borç borçtur | ✔ |
| `tme.hundred` | `crestLifetime >= 100` | §2 tek-sefer ölçüsü | ✔ |
| `tme.return` | kırılmadan sonra 7 ardışık `planMet` | §10 laser focus AGAIN | ✔ |
| `tme.eternity` | Lig 9 | nirvana | ✔ |

**Mühür ≠ para.** Otomatik basılır, **claim yoktur**, Gold/P1X/HXP/item vermez. Ödül = zihinsel seviyenin kendisi. TME hiçbir para akışına bağlanmadığı için borç/lig hiçbir satın alma yüzeyine dokunamaz.

**İki rozet dili net ayrılır:**
- `StreakBadgeT1…T7` (`StreakBadge.swift`) = **PRESENCE SEAL** — yalnız `StreakHubView`/Presence bağlamında. **Dokunulmaz.**
- **MIND LEAGUE CREST** = 9 varyant, `Shape` ile **çizilir** (`ThronePlinth: Shape` emsali, `VIPStatusView.swift:518` — doğrulandı). Raster asset üretilmez.

**İlk açılışta mühür spam'i yok:** ilk `getTmeHome` mühürleri **sessiz seed** eder (`HighwayPassViewModel.checkTierUp` deseni, `:73-79` — doğrulandı), kutlama yalnız o andan sonrakiler için.

---

## 5. Borç sistemi

### Yazılma — gizli değil, önceden ilan edilmiş
Günün planı pencere açılışında **tam sayıyla görünür**. Gün kapanışında (`rollTmeDays`) eksik kalan her hareket 1 borç. `TmeDay.debtWritten` kalıcı iz.

Doktrin §10b der ki *"borç yazmak da bir harekettir"* — bu, ledger'ın **dilinde** onurlandırılır, kilit olarak değil:
> `DEBT WRITTEN · 6` — `"This is movement. It is not quitting."`

Borç yazılan gün hücresi ledger'da **1** (muted) gösterir, asla 0.

### Ödeme — yalnız hareket
Fazlalık asla boşa gitmez, sıra sabit (§5 "borcu günlere bölersin, üstüne yaparsın"):
```
gelen MOVEMENT (volume) →  1) bugünün PLAN'ı  →  2) DEBT  →  3) EXTRA
```
Overflow `tickTme` içinde **aynı atomik UPDATE'te** borcu yakar.

**Kalıcı, ekranda yazılı yasa** (aynı zamanda reviewer'a verilecek cevap):
> **`DEBT IS PAID IN MOVEMENT ONLY. IT CANNOT BE BOUGHT.`**

Gold, P1X, item, reklam, VIP, Highway Pass premium, IAP — **hiçbiri borca dokunmaz**. Streak freeze / repair / revive **yoktur** (kalıcı yasak, v1 ertelemesi değil). **FAİZ YOK, bileşik ceza yok, artan çarpan yok.** Borç hiçbir ekranı, ödülü, drop'u, satın almayı **kilitlemez** — yalnız `mindScore`'u düşürür.

### İmkânsızlık eşiğinin önceden hissettirilmesi (§5, §10c)

**Uyku MEKANİZE EDİLMEZ.** Doktrinin önsezi talebi **hesaplanabilir gelecek** ile karşılanır:

| Kademe | Koşul | Yüzey |
|---|---|---|
| `CLEAR` | `debt == 0` | borç paneli hiç render olmaz |
| `PRESSED` | `debt >= 3 × planVolume` | borç çipi + `askLine` borca döner |
| `THRESHOLD` | `debt >= 9 × planVolume` | `THE THRESHOLD IS REAL` + tam aritmetik: `AT YOUR PACE (7d): 47 DAYS TO CLEAR` |

- Borca **tavan konmaz** (doktrin: borç affedilmez, eşik gerçektir) — ama borç **hiçbir şeyi elinden almaz**.
- `m > 140` olduğunda etiket doktrinin kendi sayısına döner: `140 DAYS WAS HIS NUMBER. YOURS IS <m>.`
- **İkinci borcu yazmadan ÖNCE uyarı** (§5 "ona göre uyarılar olmalı"): borç taşırken plan hâlâ açıkken şerit `WRITING A SECOND DEBT` gösterir — tam sayıyla, kapatılabilir, oyunu bloklamaz.
- Uyku pasajı **v1'de hiç gösterilmez**, hiçbir şerh de yazılmaz (F7). Karar S1'de.
- Oyun hiçbir yerde belirli bir saatte oynamayı gerektirmez; gece penceresinde bildirim planlanmaz.

---

## 6. DURUŞ — The Reader'ın cevabı bekleniyor

**v1'de duruş ölçülmez. Hiçbir mekaniği, alanı, mührü, ligi, endpoint'i yoktur.**

Bu bir küçümseme değil, bir dürüstlük kararıdır. Doktrinde duruş **gerçek ve merkezîdir**:

> §5b: *"Mücadele hâlinde kalmak. Beceremediği hâlde becerememeye devam etmek… Beklemek vazgeçmemektir."*
> §10b: *"Orada 1 saniye, ölmemiş vücudun 10 dakikasından daha zordur. Orada sordukları 1 soru hareketin kralıdır."*

### Sorun ne

İki tasarım denemesi de kırıldı:

1. **Pasif zaman damgasından türetme** (açık `ActiveMission` / `LISTED` `ExchangeOrder` aralıklarının birleşimi). Kodla çürütüldü: `ExchangeOrder`'da ne expiry ne `cancelledAt` var (`schema.prisma:2196-2211`) — bir satılmamış ilan **günde 86.400 sn duruş** üretir. Oyuncu bir item listeler, uygulamayı bir daha **açmaz**, her gün zihinsel seviyesi büyür. Bu, tasarımın düzeltmeye çalıştığı yalanın (`currentStreak` uygulamayı açmakla artıyor) **daha kötüsüdür**. Ve açık pozisyonla **uyuyan** oyuncuya günü hediye ederek §10c'yi tersine çevirir.
2. **Attestation** (açık maruziyet altında, ≥12,5 dk aralıklarla 9 dokunuş, ~112,5 dk). Doktrinen daha sadık — attestation §10b'nin "orada sordukları 1 soru" cümlesinin birebir gövdesi. Ama bu, tasarımın **kendi karar tablosunda üç lensin de reddettiği** mekaniktir: "112,5 dk boyunca 9 kez dokun" = ödüllendirilmiş boşta bekleme. İki bağımsız sorgucu (G7, N6) desenin sessizce geri döndüğünü tespit etti.

**Ortak kök:** oyunda, oyuncunun **kanıtlanmış huzurunda geçen zorluk süresini** ölçen dürüst bir sinyal **yok**. Yalan ölçüm, hiç ölçmemekten kötüdür — çünkü ölçtüğünü iddia eder.

### Hangi cevap hangi mekaniği açar

| The Reader'ın cevabı | Açılan mekanik | Maliyet |
|---|---|---|
| **A — "Duruş = açık maruziyet altında verilen 9 attestation'dır; boşta bekleme itirazını kabul etmiyorum."** | Attestation HOLD geri gelir; ama **açık ve kayıtlı bir üç-lens geri alması** olarak, ve şu şartlarla: hiçbir bildirim/hatırlatıcı planlanmaz, uygulamanın önplanda tutulması ŞART DEĞİLDİR, buton etiketi claim fiili değil **sorunun kendisidir** (`HOW DO YOU KEEP STANDING?`), 10. HOLD reddedilir (farmlanamazlık), ve HOLD hiçbir satın alma yüzeyiyle aynı ekranda görünmez | +1 endpoint, +3 alan, +3 test, +1 iOS akışı |
| **B — "Duruş, hareket edemezken bile ORADA olmaktır; oyun bunu yalnız oyuncunun ekranda geçirdiği zorluk süresiyle ölçebilir."** | Oturum/heartbeat pencereleriyle kesişimli duruş. **Bugün böyle bir sinyal yok** → önce güvenilir bir foreground-presence kaynağı inşa edilmeli (pil ve review maliyeti ayrıca değerlendirilir) | Yeni altyapı; FAZ 2'den erken olamaz |
| **C — "Duruş ölçülmez; o benim zeminimdir, oyuncunun ölçüsü hareketin kendisidir."** | v1 aynen kalır. Lig 3 `THE DIVIDING` kalır; `tme.stand`/`tme.unmoved` hiç doğmaz | Sıfır |
| **D — Başka bir gövde** | Tasarlanır | — |

**v1 varsayılanı C'dir** — çünkü C, hiçbir yalan söylemeyen tek seçenektir. Cevap geldiğinde bu bölüm mekaniğe dönüşür. İlgili sorular: **S5**, **S6**.

---

## 7. Taban 1'in görünür hâli

Kesin ayrım (Kural 2 + §10b): **duruş sayıları 1'de tabanlanır; bugünün ham sayımı gerçeği söyler.**

| Nicelik | 0 gösterilir mi | Neden |
|---|---|---|
| `mindScore`, `streakDays`, `league` | **HAYIR — taban 1** | Momentum sıfırlanır ama skor 1'dir; 0 vazgeçmektir |
| `willDays` | **monoton, ASLA azalmaz**, `@default(1)` | "istemek sıfırlanamaz" |
| `movements`, `crest`, `debt`, `extras` | **EVET, gerçek değer — ama 0'da satır HİÇ RENDER EDİLMEZ** | Hareket sayıcısıdır, yalan söyleyemez; ama 0 glifi basılmaz (F8) |

**Tek geçit:** `TrueMind.floor1(_:)` — TRUE MIND yüzeylerinde basılan her *duruş* sayısı bu formatterden geçer; ham yazım yasak (tek lint edilebilir nokta).

Günün işi **kalan** olarak yazılır, böylece 0 glifi hiç doğmaz:
```
18 TO GO   ·   THE DAY IS OPEN
```
Düşüşten sonra 1'in ilk göründüğü an, bir kereye mahsus:
```
1
THIS IS NOT NOTHING.
It is what wanting is worth. Move, and it grows.
```
Her TME kartının en altında sabit, hiç kaybolmayan satır:
> `WILL · 214` — `"The base is 1. It comes from wanting."`

`willDays` yalnız kanıt üretilen günlerde artar (`movements >= 1`), **asla azalmaz**. Boş durum yoktur: yeni oyuncu ilk saniyede `WANTING · 1`'dir; "başlamadın" dili, boş-ekran illüstrasyonu, `—` glifi yasaktır.

---

## 8. Dil ve kopya

### `askLine` — tek soru satırı, sunucu üretir
Her TME yüzeyinde **tam bir tane**, hep `HOW` ile başlar:

| Durum | askLine |
|---|---|
| slipping | `HOW DO YOU HOLD THE LINE?` |
| debt | `HOW DO YOU PAY 12?` |
| plan açık | `HOW DO YOU FINISH 4 MORE?` |
| plan tamam, ekstra açık | `HOW DO YOU GIVE ONE MORE?` |
| plan + ekstra tamam | `HOW DO YOU GATHER IT IN ONE?` |

**Öncelik ACIYA göredir, kolaylığa göre değil** (Kural 1 "track the pain"): `slipping > debt > plan > extra > crest`.

"Hepsi tamam" satırı **yoktur** (F12) — son satır bir kutlama değil, bir sonraki zorluğun sorusudur (§2 varış noktası).

### `AGAIN` = tekrar sor
`AGAIN` yalnız **sorunun yeniden sorulduğu** yerlerde kullanılır: askLine'ı yeniden sorma, düşüş ekranı, başarısızlık sonrası ATTACK. **Pull-to-refresh nötr kalır** (F11). Düşüş ekranının başlığı ürünün adıdır — slogan olarak değil, **yöntem** olarak:
```
LASER FOCUS. AGAIN.
You asked once. Ask again.
```

### `ATTACK` = tek birincil CTA
Hub'ın birincil butonu her zaman `ATTACK`; rotasını sunucu verir (`ctaRoute`/`ctaLabel`).

**Uygulama notu (G9e):** `ctaRoute` iOS'ta **string değil**, `AchievementCTA` enum'udur ve bugün **tek case**'i vardır (`AchievementCelebrationOverlay.swift:27-29`: `enum AchievementCTA { case orderHub }`). TME yeni bir case ekler (`case trueMindHub`) ve sunucudan gelen string için **açık eşleme katmanı** yazılır; **tanınmayan değer sessizce `nil`'e düşer** (CONTINUE aynen kalır, sıfır regresyon).

### `namingLine` — deneyimden SONRA isimlendirir
*"Metin öğretmez, yaşananı tanımlar."* Sunucu o günün olaylarından seçer, **günde en fazla 1**, asla önceden gösterilmez:
- ilk borç sonrası → `"A debt is a debt."`
- ilk kırılma sonrası → `"Momentum resets. Wanting does not."`
- ilk `tme.gathering` sonrası → `"You divided it into nine. Now you gather it in one."`
- ilk `tme.nine` sonrası → `"Nine sittings. The gaps taught you to recover."`

### Motivasyon dili YASAK
"You can do it", "Great job", ünlem işareti yok. Yalnız **soru, sayı ve gerçek**.

### Küçük feedback — kanonik dil
Rep sayıldı / plan doldu / borç ödendi → `NotificationCenter.default.post(name: .realizePop, object: RealizePayload(...))`. **Bu bir modifier değildir** (G9d; doğrulandı: `PnLCelebrationOverlay.swift:33` `Notification.Name("realizePop")`, `:188` `struct RealizePayload`, `:363` `onReceive`). Yeni pop motoru **yok**.

### Nirvana mührü — nereye kazınır
Birebir metin, tek karakteri değişmez:
> `Infinite Time balanced with intentional momentum makes The Mind a devised illuminator in any realm, of eternity witness.`

1. **Asıl kazıma yeri: DEEDS MONUMENT** (`CharacterHeroCard.swift:516+`) — oyunun zaten "kazınan, düşmeyen" yüzeyi. Lig 9 → `peakLeague = 9` → plinth'in taban yazıtı **kalıcı** açılır.
2. Tören: tek seferlik `.achievementUnlocked`, `isMilestone: true`, `headerLabel: "◇  NIRVANA  ◇"`, `title: "ETERNITY WITNESS"`, `description` = mühür birebir, `worn.sting`.
3. **Kazanılmadan gösterilmez.** Kilitli lig 9 satırı yalnız `— · SEALED` yazar.

### Mevcut yalanların düzeltilmesi (kopya, mekanik değil)
- `StreakHubView` başlığı `STREAK PROTOCOL` → **`PRESENCE`**; `howToCard` → *"Days you showed up."*
- `StreakTutorialSheet` "One chain a day…" satırı gerçek backend davranışına göre düzeltilir.
- `CharacterHeroCard` `statPill` etiketi `DAYS` → `PRESENCE`.
- `chainsAndBonusRow` LFA sayısını dürüstçe `CHAIN MULTIPLIER ×N` etiketler.
- `LeaderBoardFilterModel.swift` `case streak = "Streak"` → **`case streak = "Mind League"`** (FIX-1a; `slug` ayrı property olduğu için API kırılmaz — doğrulandı).

**Kabul edilen gerilim (kayıt, fix değil):** `currentStreak` PRESENCE olarak yeniden adlandırılsa da hâlâ LFA combo çarpanını besliyor — "sadece uygulamayı açmak" oyun içi güç üretmeye devam ediyor. LFA donuk olduğu için v1'de çözülemez; PRESENCE hiçbir yerde zihinsel seviye ya da eğitim başarısı gibi sunulmaz, yalnız "geldin" der.

---

## 9. Yeniden kullanılan mevcut sistemler

| Mevcut sistem | TME'deki rolü | Değişiklik |
|---|---|---|
| `tickQuest` çağrı ağı | Hareket kaynağı | 2 noktaya kardeş `void tickTme(...)` + 2 close noktasında **post-commit** yeni çağrı. LFA'da **`!isFlagged` dalına** (G3) |
| **Quest board** | PLAN'ın seans defteri; Gold kanalı olarak **aynen kalır** | Mekanik sıfır değişiklik. Yalnız şerit başlığı `DAILY OPS` → `TODAY'S PLAN · DAY N` |
| **`UserMissionProgress.currentStreak`** | **PRESENCE** | **Kod değişmez.** Yalnız kopya |
| **Daily Return streak** | **THE VIGIL** — rakip değil, kanıt | 28-gün takvimi aynen; TME hub'da kanıt çipi |
| **Highway Pass (HXP)** | Sezon gövdesi | `XP_CONFIG`'e dokunulmaz; TME hub'da tek kanıt çipi `TIER N` |
| **VIP** | — | **Sıfır TME avantajı.** Guardrail satırı: *"VIP grants no advantage in Mind League."* |
| **Doctrine Orders** | Ligin sosyal gövdesi | Değişmez; satır kozmetikleri `decorateLeaderboardRows` üzerinden biner (N2) |
| **`leaderboards?title=streak` STUB** | **MIND LEAGUE tablosu** | Stub `TmeState.mindScore desc, userId asc` ile doldurulur |
| **`AchievementCelebrationOverlay` + `.achievementUnlocked`** | Tüm TME törenleri | Yeni host YOK; `AchievementCTA`'ya tek case eklenir |
| **`.realizePop` / `RealizePayload`** | Küçük feedback | Kanonik dil, yeni motor YOK |
| **`RecordsLedger` / `AchievementsViewModel` / `AchievementCategory.streak`** | Mühür rafı | `recompute` genişletilir (12 mühür) |
| **`ThronePlinth: Shape`** (`VIPStatusView.swift:518`) | Lig crest'i emsali | Yeniden kullanılır |
| **`DeedsMonument`** | `peakLeague` + nirvana mührü | Satır eklenir |
| **VIP `lifetimePoints`** deseni | `peakLeague` "asla düşmez" | Desen kopyalanır |
| **Daily Return 3-katmanlı idempotency** | Rollover güvenliği | Desen kopyalanır |
| **`EffectsSettings`** | glow/pop gate | Aynen |
| **`IdentitySet` / worn accent / `worn.sting`** | Ryu bağı | Aynen |
| **MainTabView `streakAtRisk` "!" yuvası** | — | **DEĞİŞMEZ.** Badge kaynağı değişimi FAZ 2'ye ertelendi (FIX-6) |
| **PULSE** | — | **Yeni key YOK.** `PulseLedger.refresh()`'e yalnız `TrueMindViewModel.shared.fetchIfStale()` eklenir |
| **Feature flag çift-karanlık** | Açılış | `TME_ENABLED` → `PHASE_FLAG_SEED` (doğrulandı: `feature-flag.service.ts:30-40`, 8 kayıt, hepsi kapalı doğuyor) |
| **`utils/time.ts`** | Gün aritmetiği | Aynen; istemciden tarih/tz **asla** alınmaz |
| **`utils/keyset-where.ts`** | Leaderboard sayfalama | `buildKeysetWhereGeneric` alan-başına yön destekliyor (`:50`, `:68` — doğrulandı) |

---

## 10. Gerçekten yeni bileşenler

### Backend — `src/features/tme/`

**3 Prisma modeli** (G9a: her blok attribute **ayrı satırda**):

```prisma
model TmeState {
  id                String    @id @default(uuid())
  userId            String    @unique
  streakDays        Int       @default(1)   // taban 1
  willDays          Int       @default(1)   // monoton, asla azalmaz (F9)
  sessionTarget     Int       @default(1)   // +1, TAVANSIZ (F3)
  extraTarget       Int       @default(1)   // +1, TAVANSIZ (F10)
  crestRun          Int       @default(0)
  crestLifetime     Int       @default(0)   // asla düşmez (G9b)
  debt              Int       @default(0)
  mindScore         Int       @default(1)
  league            Int       @default(1)   // 1..9
  peakLeague        Int       @default(1)   // asla düşmez (VIP lifetimePoints deseni)
  leagueSlipping    Boolean   @default(false)
  dayAnchorHourUtc  Int?                    // ilk hareket + 12 sa, değişmez (FIX-4)
  currentDayKeyUtc  DateTime?               // açık pencerenin AÇILIŞ instant'ı
  nextRollAt        DateTime?               // MATERYALİZE — cron predicate'i (N3)
  lastRollDayUtc    DateTime?               // yalnız idempotency guard
  createdAt         DateTime  @default(now())
  updatedAt         DateTime  @updatedAt
  user              User      @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([mindScore, userId])
  @@index([league, mindScore])
  @@index([nextRollAt])
}

model TmeDay {
  id                String    @id @default(uuid())
  userId            String
  dayKeyUtc         DateTime  // pencerenin AÇILIŞ instant'ı
  planVolume        Int
  sessionsToday     Int
  sessionTargetSnap Int
  extraTargetSnap   Int
  movements         Int       @default(0)
  extras            Int       @default(0)
  sittingCount      Int       @default(0)  // AÇIK oturuşun sayacı
  sittingsQualified Int       @default(0)  // sessionTarget'a ulaşmış oturuş sayısı
  crestDay          Int       @default(0)
  planMet           Boolean   @default(false)
  gathered          Boolean   @default(false)
  debtWritten       Int       @default(0)
  debtPaid          Int       @default(0)
  lastMovementAt    DateTime?
  closedAt          DateTime?
  user              User      @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([userId, dayKeyUtc])
  @@index([userId, dayKeyUtc(sort: Desc)])
}

model TmeSealGrant {
  id        String   @id @default(uuid())
  userId    String
  sealCode  String
  dayKeyUtc DateTime
  createdAt DateTime @default(now())
  user      User     @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@unique([userId, sealCode])
  @@index([userId, createdAt])
}
```

`peakStreakDays` **çıkarıldı** (G9c: hiçbir yerde okunmuyordu).

### Gün penceresi ve çapa (FIX-4 + N3 + G4)

```
dayAnchorHourUtc = (utcHour(ilk MOVEMENT) + 12) % 24        // bir kez yazılır, DEĞİŞMEZ, ayarlanamaz
pencere          = [dayKeyUtc, dayKeyUtc + 24 sa)
sessionsToday    = weekdayUtc(dayKeyUtc) === 5 ? 3 : 2      // CUMA = pencerenin AÇILDIĞI gün
nextRollAt       = dayKeyUtc + 24 sa                        // MATERYALİZE, her roll'da yeniden yazılır
```

**Cuma gerekçesi (G4):** çapa `ilk hareket + 12 sa` olduğu için pencere oyuncunun **gecesinde açılır**. Cuma açılan pencere §3'ün *"cuma gecesi (cumartesiye bağlayan)"* anını **içerir** ve cumartesi gündüzüne uzanır — doktrinin üçlemek istediği gece penceredeki ilk gecedir. Kural **pinlenmiştir**, "çapa haftagününe göre" gibi belirsiz bir ifade bırakılmamıştır. S7'de yine de teyide açık.

**Oturuş açıkken erteleme:** roll anında `now − lastMovementAt <= 750 sn` ise roll **ertelenir**, `nextRollAt += 15 dk`, **sert tavan çapa+4 sa**. Erteleme bir dayKey'i **atlayamaz**: kapanan pencere her zaman `currentDayKeyUtc`'dir; kapanıştan sonra bir sonraki `dayKeyUtc` **çapadan** hesaplanır, saatten değil → en fazla bir pencere kısalır, hiçbiri atlanmaz. Bu bir test senaryosudur (T17).

### Servis — `tme.service.ts`

- `rollUserIfDue(userId, now, tx?)` — **her giriş noktasında `ensureTmeDay`'den ÖNCE** ve **aynı round-trip'e füzyonlanmış** (FIX-3; emsal: `tickQuest` her tick'te `evaluateFlagsForUser` + `ensureAssignments`, `quest.service.ts:137-141`)
- `ensureTmeDay(userId, now)` — `createMany skipDuplicates` + `@@unique`; `planVolume` **güncel** `sessionTarget`'tan snapshot
- `tickTme(userId, metric, opts, now)` — fire-and-forget; **tek atomik `UPDATE … RETURNING`** (FIX-2), aşağıda
- `computeMind(state)` / `resolveLeague(score)`
- `grantSeals(userId, ctx)` — `TmeSealGrant @@unique`
- `getTmeHome(userId, now)` — flag gate, askLine/namingLine/forecast, lazy-roll güvenlik ağı
- `rollTmeDays(now)` — cron gövdesi, `WHERE "nextRollAt" <= now()`, 500'lük cursor chunk, advisory lock

**Crest/oturuş — tek ifade, yarışsız (FIX-2):**

```sql
UPDATE "TmeDay" SET
  "movements"     = "movements" + $volume,
  "sittingCount"  = CASE WHEN "lastMovementAt" IS NULL
                          OR $now - "lastMovementAt" > interval '750 seconds'
                         THEN $steps ELSE "sittingCount" + $steps END,
  "crestDay"      = GREATEST("crestDay",
                      CASE WHEN "lastMovementAt" IS NULL
                             OR $now - "lastMovementAt" > interval '750 seconds'
                           THEN $steps ELSE "sittingCount" + $steps END),
  "sittingsQualified" = "sittingsQualified" +
                      CASE WHEN "sittingCount" < $sessionTargetSnap
                            AND (CASE WHEN … THEN $steps ELSE "sittingCount" + $steps END) >= $sessionTargetSnap
                           THEN 1 ELSE 0 END,
  "lastMovementAt" = $now
WHERE "userId" = $u AND "dayKeyUtc" = $d AND "closedAt" IS NULL
RETURNING "movements", "crestDay", "sittingsQualified", "planVolume", "planMet";
```

Satır kilidi UPDATE'in kendisinden gelir; uygulama alanında read-modify-write **yok**. Repo emsalleri doğrulandı: `FOR UPDATE` (`user.item.service.ts:337`, `memoryCore.service.ts:50`), `pg_advisory_xact_lock` (`daily-return.service.ts:143`, `fightarena.service.ts:268`), koşullu raw UPDATE (`quest.service.ts:154`). Postgres teyitli (`schema.prisma:12`).

`planMet` damgası ayrı, idempotent raw UPDATE (`WHERE "planMet" = false AND "movements" >= "planVolume"`) — quest emsali (`quest.service.ts:154-160`).

Borç ödemesi ve `extras` aynı transaction'da, sıra **PLAN → DEBT → EXTRA**.

### Endpoint'ler (`/tme`, `/quests` gibi mount)

- `GET /tme/home` → `{ available, serverNow, dayKey, dayClosesAt, state, today, league{index,name,floor,ceil,slipping,holdNeeded}, debt{amount,tier,daysToClearAtPace}, forecast{days,score,league,delta}, askLine, ctaRoute, ctaLabel, namingLine?, evidence{presenceDays,vigilDays,seasonTier}, seals[] }`
- `GET /tme/history?days=30` → `TmeDay` ızgarası (düşüşü görünür kılar)
- `GET /leaderboards?title=streak` → **mevcut stub doldurulur** (yeni endpoint değil); `periodType` **yok sayılır**

**`POST /tme/hold` YOKTUR** (§6).

**Cron:** `src/jobs/tme-roll.job.ts` — `*/15 * * * *` `{ timezone: 'UTC' }` (per-user çapa nedeniyle saatlik/çeyrek-saatlik; günlük tek atış değil). `WHERE "nextRollAt" <= now()` + `@@index([nextRollAt])` → indeksli, chunk'lanabilir, çapa-agnostik (N3). **Lazy-roll güvenlik ağı:** `getTmeHome` ve `tickTme` kendi kullanıcısı için roll'u aynı guard'larla dener → cron bir doğruluk bağımlılığı değil, **optimizasyondur**.

**Flag:** `TME_ENABLED` → `PHASE_FLAG_SEED`. Kapalıyken `getTmeHome` → `available:false` ve **`TmeState` satırı yaratılmaz** (retroaktif borç imkânsız); `tickTme` no-op.

### iOS — yeni dosyalar (6)

| Dosya | Ne |
|---|---|
| `CryptoHighway/Model/TrueMindHome.swift` | DTO'lar |
| `CryptoHighway/Service/BackendService/TrueMindService.swift` | `QuestService` aynası |
| `CryptoHighway/ViewModel/TrueMindViewModel.swift` | `.shared`, `fetchIfStale()` 60 sn, event-driven (`.gameActionPerformed`, `.positionClosed`); `detectLeagueChange` (`@AppStorage("tme.seenLeague")` sessiz seed), `detectSeals` (per-seal tek-atış guard). **Polling yok, scenePhase yok, timer yok** |
| `CryptoHighway/NewComponents/Activity/TrueMindCard.swift` | **Tek yeni Activity yüzeyi**, self-gating |
| `CryptoHighway/View/Main/TrueMind/TrueMindHubView.swift` | Hub: hero (crest + mindScore) · TODAY (oturuş pip / plan / askLine / ATTACK) · FORECAST LINE · DEBT · LADDER (9 kademe) · SEALS · `HOW THIS IS COUNTED` |
| `CryptoHighway/Components/TrueMind/MindLeagueCrest.swift` | 9 varyant `Shape`; konfigürasyon lig index'inden **her karede türetilir** (Canvas stateless kuralı) |

**Yerleşim** (doğrulandı, `ActivityView.swift:83-110`):
```
CharacterHeroCard()                              // :83  kimlik
TrueMindCard()        .padding(.top, 20)         // ← YENİ
ActivitySectionLabel("EQUIPMENT")                // top 28
LFAEquipmentSection() / LFABadgeSection()
if showExtraModules { ActivityExtrasPnlCard() }  // :99-101  (G9f — sayıma dâhil)
ActivitySectionLabel("LASER FOCUS AGAIN")
InstantComboView()                               // LFA kalbi — DOKUNULMAZ
```

`TrueMindCard` içeriği (tek panel, tek tap → Hub): lig crest + adı · `mindScore` · oturuş pip'leri · `movements / planVolume` (kalan olarak) · borç çipi (yalnız `debt>0`) · `askLine` · `WILL · N`. **`peakLeague` YOK** (F13).

**Değişen dosyalar (kopya/kablo):** `QuestStripView.swift`, `StreakHubView.swift`, `StreakTutorialSheet.swift`, `CharacterHeroCard.swift`, `PulseLedger.swift` (yalnız refresh çağrısı), `AchievementsViewModel.swift`, `AchievementCelebrationOverlay.swift` (+1 CTA case), `ActivityView.swift`, `LeaderBoardFilterModel.swift`, `LeaderBoardQueries.swift`, `LeaderBoardFilterBar.swift`, `MainFlowRouter.swift`, `CryptoHighway/Components/MainTab/SideMenuView.swift` (N7a).
**`MainTabView.swift` DEĞİŞMEZ** (FIX-6 ertelemesi).

### İdempotency tablosu

| Alan | Birincil | İkincil |
|---|---|---|
| Gün satırı | `@@unique([userId,dayKeyUtc])` + `createMany skipDuplicates` | — |
| Hareket + crest | **tek atomik `UPDATE … RETURNING`** (FIX-2) | `closedAt IS NULL` guard |
| `planMet` damgası | raw SQL `WHERE planMet = false AND movements >= planVolume` | quest emsali |
| Gün kapanışı | `closedAt IS NULL` koşullu `updateMany` (count===0 → no-op) | `TmeState.lastRollDayUtc` guard |
| Mühür | `TmeSealGrant @@unique([userId, sealCode])` | iOS tek-atış `@AppStorage` |
| Borç ödemesi | hareket UPDATE'i ile aynı transaction | — |
| Lig düşüşü | roll başına 1 kademe + `lastRollDayUtc` | — |

**Ekonomi:** TME hiçbir `applyMutation` çağırmaz (v1'de para vermez) → `recordActivity`'nin audit-izsiz P1X yolu gibi bir istisna **doğmaz**.

### Performans (120Hz ProMotion)
`TrueMindCard` yaprak view; yalnız `TrueMindViewModel.shared` (60 sn throttle) gözler. `TimelineView` yok, `repeatForever` yok, `overlayPreferenceValue` yok, **kökte yeni reaktif kaynak yok** (MainTabView hiç değişmiyor). `MindLeagueCrest` statik `Shape` fill; lig değişiminde tek-atış 0.30 sn reveal + `.onDisappear` snap + `Transaction(disablesAnimations:)`.

**Sıcak yol bütçesi (R4):** `tickTme` LFA socket yolunda; `rollUserIfDue` kontrolü `ensureTmeDay` ile **aynı round-trip'e füzyonlanır**, ayrı sorgu olarak atılmaz. LFA yolu asla beklemez (`void`, hata yutulur).

---

## 11. FAZ kapsamı ve adımları

**Faz 1 sözü:** *zihinsel seviye görünür olur, düşebilir, taban 1'dir, ve yalnız hareketle yükselir.*

FIX-8 ikiye bölmüştü; 2. tur (N2 + N3 + çapa senaryoları) bunun **yetersiz** olduğunu gösterdi. v2 dörde böler. **Her parça kendi başına deploy edilebilir ve karanlıkta sıfır iz bırakır.**

### FAZ 1a-i — şema + servis + testler (HİÇ KABLO YOK)

| # | Dosya / model | Ne yapılacak |
|---|---|---|
| 1 | `prisma/schema.prisma` | `TmeState`, `TmeDay`, `TmeSealGrant` + `User` relation'ları; migration. Blok attribute'ları ayrı satırlarda (G9a) |
| 2 | `src/features/tme/tme.service.ts` | `rollUserIfDue`, `ensureTmeDay`, `tickTme`, `computeMind`, `resolveLeague`, `grantSeals`, `getTmeHome`, `rollTmeDays` |
| 3 | `src/features/tme/__tests__/tme.service.test.ts` | §14'teki **20 senaryo** |

Bu parça hiçbir çağrı noktasına dokunmaz, hiçbir route mount etmez. Build + test yeşil → deploy. **Canlı davranış değişimi: sıfır.**

### FAZ 1a-ii — kablo + cron + leaderboard

| # | Dosya | Ne yapılacak |
|---|---|---|
| 4 | `src/features/tme/tme.controller.ts` + `tme.route.ts` + `tme.schema.ts` | `GET /tme/home`, `GET /tme/history` |
| 5 | `src/app.ts` (route index) | `/tme` mount (quest emsali) |
| 6 | `src/features/configuration/feature-flag.service.ts:30-40` | `PHASE_FLAG_SEED`'e `TME_ENABLED` |
| 7 | `src/features/lfa/lfa.socket.ts` | `void tickTme(userId,'OMEGATSU_COMPLETE')` → **`:127-160` `else` (biyolojik) bloğunun sonuna**, `recordActivity` sonrası. **`:203`'e DEĞİL** (G3) |
| 8 | `src/features/marketplace/deployment/market.deployment.service.ts:321` | `if (result.type === 'MARKET')` bloğunda `tickQuest` yanına `void tickTme(...,'TRADE_COMPLETE')` |
| 9 | `src/features/leverage/activeMission/activeMission.service.ts:298` | **post-commit** `if (position) {…}` bloğunda, `closeReason === MANUAL` guard'ı ile `void tickTme(...,'POSITION_CLOSE')` (N1) |
| 10 | aynı dosya, `processBulkClose` (`:506`) | `await prisma.$transaction(...)` **sonrası** (`:573` civarı) **tek** çağrı: `{ volume: N, crestSteps: 1 }`, yalnız üretilen `closeReason === MANUAL` iken (G2 + N1) |
| 11 | `src/jobs/tme-roll.job.ts` + `src/jobs/scheduler.ts` | `*/15 * * * *` UTC, `WHERE nextRollAt <= now()`, chunked, advisory-lock + `lastRollDayUtc` guard. `:289` log literal'i `[15]` → `[16]` |
| 12 | `src/features/leaderboard/leaderboard.service.ts` | **(a)** `:388-500` kozmetik bloğunu `decorateLeaderboardRows(rows)` helper'ına çıkar; `getLfaLeaderboard` onu çağırsın. **(b)** `:81` `case 'streak'` → `getTmeLeaderboard` (`mindScore desc, userId asc`, `periodType` yok sayılır, `decorateLeaderboardRows` çağırır). `dailychallenge/achievements/wallet` stub'da kalır |
| 13 | `src/features/leaderboard/leaderboard.config.ts` | `TME_LEADERBOARD_SORT_CFG` + `TME_LEADERBOARD_CURSOR_DEFAULTS` (FIX-7'nin eksik işi) |

**Bu parçanın en pahalı kalemi 12(a)'dır** — canlı LFA yolunu değiştirir ve kendi regresyonunu ister.

### FAZ 1b — iOS

| # | Dosya | Ne yapılacak |
|---|---|---|
| 14-19 | 6 yeni dosya (§10) | DTO · Service · ViewModel · Card · Hub · Crest |
| 20 | `ActivityView.swift:83` | `CharacterHeroCard` altına `TrueMindCard()` `.padding(.top, 20)` + `.refreshable`'a fetch |
| 21 | `MainFlowRouter.swift` | `case trueMind` + `pushTrueMind()` (`:124` `case streakHub` / `:340` `pushStreakHub()` emsali — doğrulandı) |
| 22 | `Components/MainTab/SideMenuView.swift` (N7a) | Try-Train kategorisine `True Mind` satırı (**pulse YOK**) |
| 23 | `PulseLedger.swift` | `refresh()`'e `TrueMindViewModel.shared.fetchIfStale()` — **yeni key yok** |
| 24 | `AchievementsViewModel.swift` | 12 TME mührü `AchievementCategory.streak` altında |
| 25 | `AchievementCelebrationOverlay.swift` | `enum AchievementCTA`'ya `case trueMindHub`; string→enum eşleme + tanınmayanda sessiz nil (G9e) |
| 26 | `LeaderBoardFilterModel.swift` · `LeaderBoardQueries.swift` · `LeaderBoardFilterBar.swift` | `case streak = "Mind League"` · module-aware `buildQueries` (`.streak` → `[]`) · statik `ALL TIME` çipi (N5) |
| 27 | Kopya düzeltmeleri | `StreakHubView` → PRESENCE · `StreakTutorialSheet` · `CharacterHeroCard` pill · `QuestStripView` başlığı · `VIPStatusView` guardrail satırı |

**`MainTabView.swift` bu fazda DEĞİŞMEZ** (FIX-6 → FAZ 2).

### FAZ 1c — doğrulama oturumu (kodlama bütçesinden AYRI)

Cihaz build + zorla yeniden başlat + Instruments + VoiceOver + 9 crest varyantı simülatör screenshot. §14 adım 10-20.

### Çıkış ve açılış
`TME_ENABLED` **kapalı** doğar → tüm yüzeyler sıfır iz. Açılış tek anahtarlıdır (içerik satırı gerekmez; TME'nin içeriği kod sabitidir).

### FAZ 2 (tanımlı, uygulanmadı)
MainTabView badge kaynağı (FIX-6) · SHORTEST PATH sheet · borç `acknowledge` ritüeli · TEACHING PANEL alıntıları (S1 bekliyor) · borç taksit ufku (LONG DIVISION 7/30/140) · `TrueMindReminderScheduler` (günde 1, gece penceresi yok) · CoachmarkEngine turu · CryptoMarket post-hoc isimlendirme satırı · **duruş mekaniği (S5/S6 cevabına göre)**.

---

## 12. Kapsam dışı — ilk sürümde YAPILMAYACAKLAR

**v1'de yok (v2 adayı):**
1. **Duruş / HOLD / STAND** — §6, The Reader'ın cevabı bekleniyor.
2. Per-user timezone seçimi — v1 yalnız **türetilmiş** çapa (ilk hareket + 12 sa), oyuncu ayarlayamaz (tz-shopping imkânsız).
3. Saat-pencereli seanslar, gece "vigil" damgası.
4. Oyuncu-seçimli borç taksit ufku.
5. Sunucu push bildirimi (v1'de TME hiç bildirim göndermez).
6. TME için WS kanalı; leaderboard polled.
7. Pixel-art raster crest seti (v1 `Shape` çizim).
8. **LIMIT emri dolumunun rep sayılması** — bugün `tickQuest` de yalnız `type === 'MARKET'` anında sayıyor (`market.deployment.service.ts:320`); TME bu sınırı devralır ve gizlemez.
9. `TAKE_PROFIT` / `STOP_LOSS` / `SIGNAL_CLOSE` / `LIQUIDATION` kapanışlarının rep sayılması (§2.1 gerekçeleri).
10. Presence geçmişinin TME'ye seed edilmesi — **herkes gün 1 / THE WANTING'den başlar**; miras Chronicle'da onurlandırılır. Kopya açıkça der: `THE PLAN BEGINS TODAY.`
11. MainTabView "!" badge kaynağının TME'ye çevrilmesi (FIX-6 → FAZ 2).

**Asla yapılmayacaklar (kalıcı yasak, v1 ertelemesi değil):**
12. **Streak freeze / repair / revive** — ücretli veya ücretsiz.
13. **Borcun para/reklam/VIP/Pass ile silinmesi**; borca faiz, bileşik ceza, artan çarpan.
14. **TME'den Gold/P1X/HXP/item/reklam ödülü**; mühür claim'i. Ödül = seviyenin kendisi.
15. **Uyku takibi, uykusuzluk teşviki, gece bildirimi, minimum süre şartı** — hiçbiri.
16. Rank'a bağlı içerik/eşya/özellik kilidi; satın alınmış hiçbir şey rank düşünce kaybolmaz.
17. Sıkıntı yüzeylerinde (borç paneli, THRESHOLD uyarısı, düşüş ekranı) **hiçbir satın alma / Offers / Founder / reklam / premium yüzeyi** — sert kural.
18. Göreli lig (başkalarının performansına bağlı promotion/relegation); callout/chat/karşılaştırmalı utandırma.
19. Lig düşüşünün 1'in altına inmesi, roll başına birden fazla kademe, uyarısız düşüş.
20. `recordActivity` / `ensureDailyStreak` / `computeStreakOmegatsuMultiplier` / `computeLevel` / `DAILY_STREAK_P1X_PER_DAY` / drop / tier / combo / quantum / pasif: **hiçbirine dokunulmaz.** `InstantComboView` / `LFAPlayView`'e gesture veya tap-frequency animasyonu eklenmez; korunan unseeded toplam-pop davranışı aynen kalır.
21. MainTabView kökünde yeni sürekli-reaktif kaynak; kök `overlayPreferenceValue` + Anchor.
22. Yeni kutlama host'u, yeni pop motoru, yeni PULSE key, yeni leaderboard board adı, yeni bildirim scheduler'ı.
23. `XP_CONFIG`, quest tanımları, daily-return takvimi, VIP tier'ları, Orders convergence — hiçbirine dokunulmaz.
24. `TopNavigatorBar`'ın 7 elemanı (glossary-kilitli) değiştirilmez.

---

## 13. Riskler

| # | Risk | Şiddet | Azaltma / durum |
|---|---|---|---|
| R1 | **İki streak kafa karışıklığı** — 400 günlük PRESENCE'ı olan oyuncu TRUE MIND'da gün 1 | Yüksek | PRESENCE/PLAN kopya ayrımı + `THE PLAN BEGINS TODAY.` + Chronicle'da mirasın onurlandırılması + hub'da `HOW THIS IS COUNTED` paneli |
| R2 | **Borç = ceza / karanlık desen okuması (Apple)** | Yüksek | Para dokunamaz (ekranda yazılı) · faiz yok · kilit yok · günlük plan pencere açılışında tam sayıyla ilan edilmiş · FORECAST LINE ile hiçbir kayıp sürpriz değil · `peakLeague` kalıcı · taban 1 · şeffaf formül paneli · sıkıntı yüzeyinde satış yasağı |
| R3 | **`tickTme` LFA socket sıcak yolunda gecikme** | Orta | `tickQuest` ile aynı desen (`void`, hata yutulur); `rollUserIfDue` + `ensureTmeDay` **tek round-trip**; hareket + crest **tek UPDATE** |
| R4 | **Eşzamanlı tick'te crest şişmesi** | Orta | FIX-2: tek `UPDATE … RETURNING`, satır kilidi + `CASE`; uygulama alanında read-modify-write yok. Test T7 |
| R5 | **Rollover sıra hatası / merdiven kaybı** | Orta | FIX-3: `rollUserIfDue` her giriş noktasında `ensureTmeDay`'den önce; ayrıca açık günün `planVolume`'u geriye dönük düzeltilir. Test T3 |
| R6 | **Gün sınırının seans ortasında kapanması** | Orta | FIX-4: per-user çapa + oturuş açıkken erteleme (sert tavan +4 sa) + `DAY CLOSES AT` + yarının planı önceden yazılı. Test T17 |
| R7 | **Rollover cron sıklığı** (artık çeyrek-saatlik) | Orta | N3: `WHERE nextRollAt <= now()` + `@@index([nextRollAt])` + 500'lük cursor chunk + advisory lock + lazy-roll güvenlik ağı |
| R8 | **`decorateLeaderboardRows` çıkarımı canlı LFA board'unu bozar** | Orta | **Yeni risk (N2).** Saf post-processing (yalnız `_userId` okur, satırları mutate eder, `delete` ile temizler) → mekanik çıkarım. FAZ 1a-ii kabul kriteri: LFA board'unda kimlik/VIP/order kozmetikleri **birebir aynı** |
| R9 | **İlk açılışta mühür/lig kutlama spam'i** | Orta | İlk `getTmeHome` **sessiz seed** (`HighwayPassViewModel.swift:73-79` deseni) |
| **R10** | **AÇIK — Refleks gerektiren rep dışlayıcı + rep arz tavanı** | **Orta, kapatılmadı** | **Dürüst hâl (G8):** refleks-gerektirmeyen yollar **ekonomik olarak sınırlıdır**. Terminal MARKET dolumu sermayeye ve piyasaya, `MANUAL` pozisyon kapanışı sermayeye bağlı; **sınırsız tek kaynak Omegatsu'dur ve 3,7 sn'lik refleks penceresine bağlıdır**. Tavansız merdiven büyüdükçe sistem giderek bu tek yola daralır. HOLD çıktığı ve MOVEMENT `MANUAL`'a daraldığı için arz **v1 revizyonundan daha dardır**. Teslim edilen erişilebilirlik: renk asla tek sinyal değil (ad + sayı + şekil), Dynamic Type, VoiceOver hero tek cümlede tüm durumu okur, risk durumu **yanıp sönmez**. **Kapatılamayan kısım:** günlük gerçek rep arz tavanı ve merdivenin onu keseceği gün ilan edilmedi → **S3**'e taşındı |
| **R11** | **AÇIK — kıdemli nüfusun `mindScore == 1`'e yakınsaması** | **Orta, kabul edilmiş** | **N9.** Tavansız merdiven (F3) + tavansız borç cezası (F4) matematiksel sonucu. Sulandırma yasak olduğu için kapatılmıyor. Azaltmalar: `peakLeague` ve `willDays` asla düşmez ve daima görünür; keyset dev tie bloğunda doğru çalışır (`mindScore desc, userId asc` — doğrulandı); borç **ilk hareketle hemen** erimeye başlar. Karar **S2** + **S3** |
| R12 | **Crest sıfırlanınca mindScore çöküşü** | Orta | Kasıtlı ve doktrin-sadık (momentum sıfırlanır). Düşüş **roll başına 1 kademe** + uyarılı; crest **tek iyi oturuşta** geri gelir → hızlı comeback. Korku gerçek, uçurum yok |
| R13 | **Tavansız borçla "ölü ekran"** | Orta | Kabul edilen doktrin sonucu (F4). Karşılığı ikinci valf değil **görünürlük**: FORECAST LINE + `AT YOUR PACE (7d): 47 DAYS TO CLEAR` + `willDays`/`peakLeague` hiç kaybolmaz |
| R14 | **Leaderboard sayfalama bozulması** | Düşük | FIX-7: `mindScore desc, userId asc` + `@@index([mindScore, userId])`; `buildKeysetWhereGeneric` alan-başına yön destekliyor (doğrulandı) |
| R15 | **Toplu kapanışın crest'i şişirmesi** | Düşük | **G2 ile çözüldü.** Bir karar = bir crest basamağı; `volume=N, crestSteps=1`. *(v1 R11/R15'in "rep sayısı = kapatılan pozisyon sayısı, doğru davranış" cümlesi **geri alınmıştır**.)* |
| R16 | **Activity'de kart yığılması** (hero + TrueMind + equipment + badge + **ExtrasPnl** + LFA + nav) | Düşük | G9f: sayım `ActivityExtrasPnlCard` dâhil. TrueMindCard tek panel, kompakt; `available:false` → sıfır iz |
| R17 | **Kabul edilen gerilim:** PRESENCE hâlâ LFA combo çarpanını besliyor | Kayıt | LFA donuk; v1'de çözülemez. PRESENCE hiçbir yerde zihinsel seviye/eğitim başarısı olarak sunulmaz |

---

## 14. Doğrulama adımları

### FAZ 1a-i — şema + servis + testler

1. `rm -rf dist && npm run build` — tsc exit 0 (deploy disiplini).
2. Birim testler (`tme.service.test.ts`), **20 senaryo**:

| # | Senaryo | Kapattığı |
|---|---|---|
| T1 | `planMet` → `streakDays +1`, `sessionTarget +1` | temel |
| T2 | `sessionTarget` **tavansız** — 30 ardışık met günde 30'a ulaşır | F3 |
| T3 | **Rollover sırası:** çapa geçişinden hemen sonraki ilk `tickTme` → bugünün satırı **yeni** `sessionTarget` ile açılır; açık satır varsa `planVolume` geriye dönük düzelir | FIX-3 |
| T4 | Cuma penceresi: `weekdayUtc(dayKeyUtc) === 5` → `sessionsToday == 3`; Perşembe açılıp Cuma'ya taşan pencere **üçlenmez** | G4 |
| T5 | Oturuş sınırı 749 sn / 751 sn (aynı oturuş / yeni oturuş) | F5 |
| T6 | `sittingsQualified` oturuş başına **tam bir kez** artar (tam eşitlik guard'ı) | F5 |
| T7 | **Eşzamanlı tick** (10 paralel) → `movements` doğru, `crestDay` **tek doğru değer** | FIX-2 |
| T8 | **Monotonluk:** `movements >= planVolume` ama `sittingsQualified == 1` → **PLAN MET**, borç 0, `streakDays +1` | **G1** |
| T9 | **GATHERED:** `crestDay >= planVolume` → `gathered = true` + `tme.gathering`; aynı gün `tme.twice` **basılmaz** | G1 / F5 |
| T10 | `crestLifetime` asla düşmez; `crestRun` BROKEN'da 0 | — |
| T11 | **Bir karar = bir crest basamağı:** `tickTme(volume:5, crestSteps:1)` → `movements +5`, `crestDay +1` | **G2** |
| T12 | `SIGNAL_CLOSE` / `LIQUIDATION` / `TAKE_PROFIT` / `STOP_LOSS` **rep vermez**; `MANUAL` verir | G2 / F1 |
| T13 | Borç yazımı ve overflow ile ödenmesi; sıra **PLAN → DEBT → EXTRA**; borç varken `extras` artmaz | §5 |
| T14 | `debtPenalty` **tavansız**; yeterli borçta `mindScore == 1` | F4 |
| T15 | `extraTarget` +1 yalnız `planMet && extras >= extraTarget`; karşılanmaması **borç yazmaz, zinciri kırmaz** | F10 |
| T16 | `tme.nine`: bir günde `sittingsQualified == 9` → basılır; `sessionTarget == 9` tek başına **basmaz** | **G5** |
| T17 | **Çapa:** ilk hareket UTC 09:00 → `dayAnchorHourUtc == 21`; oturuş açıkken roll **ertelenir**, +4 sa'te zorlanır, ve **hiçbir dayKey atlanmaz** (ardışık `dayKeyUtc`'ler tam 24 sa aralıklı kalır) | FIX-4 / N3 |
| T18 | Lig terfisi anında; düşüş roll başına **en fazla 1**; `league >= 1`; `peakLeague` asla düşmez | — |
| T19 | Mühür `@@unique` çift-basmaz; `rollTmeDays` iki kez → `closedAt` guard ile ikinci çağrı no-op | idempotency |
| T20 | **Flag kapalı:** `TME_ENABLED=false` → `getTmeHome` `available:false`, **`TmeState` satırı yaratılmamış** (retroaktif borç imkânsız), `tickTme` no-op | uyum |

3. **Regresyon:** tüm faz suite'leri (Orders 94/94, VIP 88/88, Events 79/79, Season 73/73) — yeni kırık yok.

### FAZ 1a-ii — kablo + cron + leaderboard

4. `rm -rf dist && npm run build` — exit 0.
5. **G3 kapısı:** `lfa:flagged_users` üyesi bir userId ile Omegatsu tamamla → LFA board'a yazılmıyor (mevcut davranış) **ve `TmeDay.movements` artmıyor**; flagged olmayan userId'de her ikisi de artıyor.
6. **N1 kapısı:** `closeActiveMission` 409 (`POSITION_STATE_CHANGED`) ürettiğinde `movements` **artmamış** olmalı; başarılı `MANUAL` kapanışta artmış olmalı. `processBulkClose`: transaction atarsa hiç tick yok; başarıda **tek** tick.
7. `GET /leaderboards?title=streak` → dolu liste; `periodType=DAILY|WEEKLY|MONTHLY` **üçü de aynı** all-time listeyi döner ve bu **kasıtlıdır** (handler periodType'ı yok sayar); **keyset sayfalama 3 sayfa boyunca satır atlamıyor/tekrarlamıyor**; `title=achievements` hâlâ boş stub.
8. **R8 kapısı (N2):** `GET /leaderboards?title=lfa` — `identityTitle` / `vipTier` / `orderCrests` / `identityBadges` alanları çıkarımdan **önceki** yanıtla birebir aynı (snapshot karşılaştırması).
9. **Boot smoke-test:** `scheduler.ts:289` log literal'i `[16] jobs` olarak güncellendi **ve** `tme-roll` kayıtlı. *(Not: dosyada 14 `cron.schedule` çağrısı var; log sabit bir string'dir, iş sayımı olarak kullanılmaz — N7b.)*
10. **Regresyon:** faz suite'leri + quest/LFA/market yolları etkilenmemiş.

### FAZ 1b — iOS

11. Cihaz build + kur + **zorla yeniden başlat** (yoksa eski build görünür — memory reçetesi).
12. Flag kapalı → Activity'de `TrueMindCard` **sıfır iz**, layout kayması yok; **LFA tab'ının "!" rozeti ve PULSE bastırma önceliği aynen çalışıyor** (MainTabView'a dokunulmadığı için beklenen: bit-birebir aynı).
13. Flag açık → kart render, tap → Hub; ladder 9 kademe, kilitli lig 9 `— · SEALED`.
14. Simülatör screenshot: `MindLeagueCrest` **9 varyant** + taban-1 satırı + **hiçbir yerde `0`, `—`, "unranked" yok**; hero'da `18 TO GO · THE DAY IS OPEN`; borç/crest/extras satırları 0'da **görünmüyor**.
15. `TrueMindCard`'da ve hero'da **`peakLeague` görünmüyor**; DeedsMonument'ta görünüyor.
16. Lig up / seal → `AchievementCelebrationOverlay` **tek gösterim** (çift-atış yok); düşüş → `THE FALL`, muted, yanıp sönmüyor. Tanınmayan `ctaRoute` string'i → CONTINUE aynen (sessiz nil).
17. Leaderboard: modül picker'da **"Mind League"**; seçilince period picker yerinde **statik `ALL TIME` çipi** var (**layout sıçraması yok**); diğer modüllerde period barı aynen çalışıyor.
18. **Instruments** — Activity scroll + Hub açılış: 120Hz sabit, main thread ≤ 8,33 ms; `repeatForever` ve timer **yok**; AttributeGraph cycle uyarısı yok.
19. Reduce Motion / EffectsSettings kapalı → glow ve reveal susuyor, sayılar aynen okunuyor.
20. VoiceOver: hero **tek cümlede** tüm durumu okuyor (lig, skor, kalan, borç, kapanış saati).

### Doktrin denetimi (kabul kriteri)

21. **Taban 1** → hiçbir TME yüzeyinde `0`, `—`, "unranked" yok; `WILL` monoton ve `@default(1)`. ✔ (F8/F9)
22. **+1 rekor** → `sessionTarget` günlük +1, **tavansız**, **bağlayıcı** (planMet'in içinde), asla geri adım. ✔ (F3)
23. **Monotonluk** → hacmi karşılanan gün asla BROKEN değil; tek oturuşta toplamak **üstün** hâl ve crest ×40 ile ölçülüyor. ✔ (**G1**)
24. **Bölme gerçek ama kapı değil** → ≥750 sn iyileşme arası ölçülüyor; `tme.twice` / `tme.nine` / `tme.gathering` farklı davranışlarla tetikleniyor. ✔ (F5/G5)
25. **Ölçü dürüst** → bir kullanıcı kararı = bir crest basamağı; servis-kapanışları ve flagged koşular rep yazmaz. ✔ (**G2/G3**)
26. **Memnuniyet ekstrası** → plan üstü, asla zorunlu, asla borç üretmez, **kendi +1 merdiveni var**. ✔ (F10)
27. **NASIL?** → her TME yüzeyinde tam bir `askLine`, acıya göre öncelikli; "hepsi tamam" satırı yok. ✔ (F12)
28. **AGAIN** → yalnız sorunun yeniden sorulduğu yerlerde; pull-to-refresh nötr. ✔ (F11)
29. **Borç** → yalnız hareketle ödenir, ekranda yazılı; **oransal ceza tavanı yok**; eşik FORECAST LINE ile önceden görünür. ✔ (F4)
30. **Birim kesin** → yalnız Omegatsu (biyolojik) / Terminal MARKET dolumu / `MANUAL` pozisyon kapanışı; FightArena dışarıda. ✔ (F6)
31. **Doktrinle ekranda tartışılmıyor** → uyku pasajı v1'de yok, karşı-satır yok. ✔ (F7/F14)
32. **Yalan ölçüm yok** → duruş ölçülmüyor çünkü dürüst ölçülemiyor; §6 bunu açıkça söylüyor ve The Reader'a soruyor. ✔ (**G7/N6**)
33. **Mühür** → DeedsMonument'a **birebir** kazınır, satın alınamaz, kazanılmadan önizlenmez. ✔
34. **Zincir** → `MOVEMENT → CHAIN → momentum → CREST → MIND SCORE → SEAL + LEAGUE`; Hub layout'u bu sırayı okur. ✔

---

## 15. The Reader'a sorulacaklar

Yalnız The Reader'ın karar verebileceği açık maddeler. Hiçbiri kod tarafından varsayılmadı; her biri v1'de **güvenli tarafta** bırakıldı.

**S1 — Uyku pasajı ve gösterilecek cümleler (F7, doktrin §12 açık soru 4).**
§6 ve §10c'deki uyku öğretisi ("Eğer gerçekten isteseydin uyuyamazdın", "ağlaya ağlaya yaparlardı") oyuncuya gösterilecek mi? **v1 kararı: gösterilmiyor, hiçbir şerh de yazılmıyor.** Daha genel olarak — doktrinin hangi cümleleri oyuncuya görünür, hangileri The Reader'ın şahsi zemini olarak kalır? FAZ 2'nin TEACHING PANEL'i bu listeyi bekliyor.

**S2 — Duvarın sertliği: merdiven kırılma gününde de düşmeli mi? (F3 / R11).**
v1 kararı: `sessionTarget` **asla azalmaz** — kaçırılan gün onu yalnız dondurur. Sonuç: oyuncu plateau'ya vardığında her gün borç yazar, `mindScore`'u kalıcı erir ve **lig 1'e yakınsar** (R11 matematiksel olarak kaçınılmaz). Geri dönüşün tek yolu bir gün rekoru **aşmaktır**. Doktrin §10'da The Reader'ın kendi düşüşü ("balanced focus yaptığım için düşmüştüm") ve yeniden tırmanışı var.
**Soru: düşüş, planı da kendi kanıtlanmış seviyene geri indirir mi, yoksa plan hep en yüksek noktada mı kalır?**

**S3 — "Tek seferde" biriminin insan ölçeği + rep arz tavanı (doktrin §12 açık soru 1 · G8/R10).**
İki parça:
(a) Doktrinde +1/seans ile 12 → 3000 ≈ 8 yıl. Oyunda bir rep ~30-90 saniye; gün N'de günlük yük ≈ 2N rep (Cuma 3N). Gün 30 = 60 rep ≈ 1,5-2 saat. **Bu, kastedilen tırmanış hızı mı — yoksa "daha hızlı yükselten bir kapı" var mıydı ve oyunda karşılığı olmalı mı?**
(b) **Oyunun gerçek rep ARZ TAVANI kaçtır** (gün başına azami uygulanabilir Omegatsu + Terminal dolumu + `MANUAL` kapanış), ve merdiven bu tavanı **hangi günde keser?** O gün ilan edilmeden, tavansız merdiven "eşik gerçektir" değil "herkes eninde sonunda lig 1'e çöker" demektir ve 9 kademeli yapı tek terminal duruma iner.

**S4 — MOVEMENT listesinin genişletilmesi (F6 · G2).**
Doktrin §2 birimi "kesin" diyerek üçe kapatıyor. v1'de dışarıda: FightArena bout'u (DŌJŌ), LIMIT emri dolumu, `TAKE_PROFIT`/`STOP_LOSS` kapanışları, `SIGNAL_CLOSE`. **Bu liste genişletilecek mi?** Özellikle: oyuncunun **önceden koyduğu** bir TP/SL emri tetiklendiğinde — o, planın gerçekleşmesi mi (§8 "plana göre hareket ettiğim için acı da plana göre beliriyor") yoksa oyuncunun o an vermediği bir karar mı?

**S5 — Duruşun oyundaki gövdesi (F1 · G7 · N6 · §6).**
**En kritik açık madde.** Duruş v1'den tamamen çıkarıldı çünkü iki gövde de kırıldı: pasif zaman damgası **yalan ölçüyor** (uygulamayı açmayan oyuncuya seviye veriyor), attestation ise **üç lensin reddettiği "112,5 dk boyunca 9 kez dokun" ekranını** geri getiriyor. §6'daki A/B/C/D seçeneklerinden hangisi? **v1 varsayılanı C** (ölçülmez) — çünkü hiçbir yalan söylemeyen tek seçenek o.

**S6 — "Duruş tutar mı, ilerletir mi?" (F2).**
S5'e A veya B cevabı gelirse: doktrin §5b "112,5 dakika olursa sayılır" der ama "momentum ancak görev tamamlanırsa korunur" der. Duruş günü **streak'i sabit mi tutar** (+1 yok, sıfırlama yok), yoksa **tam bir gün mü** sayılır? v1'in önceki revizyonu "tutar, ilerletmez" demişti.

**S7 — Gün çapası ve Cuma (FIX-4 · G4).**
Gün, oyuncunun ilk TME hareketinden **12 saat sonrasına** çapalanıyor (sunucu türevli, değişmez, ayarlanamaz) — global oyuncu için gün ortasında kapanmayı önlüyor. Cuma ×3 ise **çapası Cuma'ya düşen pencereye** bağlandı (pencere oyuncunun gecesinde açıldığı için "cuma gecesi, cumartesiye bağlayan" anını içerir).
**İki soru: (a) başka bir çapa mı isteniyor — herkes için ortak bir "gece" saati, ya da namaz vakitlerine bağlı bir yapı (§3'ün kendi çapası)? (b) çapa Cuma gecesini hangi güne yazar — pencerenin açılışı mı, kapanışı mı?**

**S8 — Lig adları ve mühür isimleri.**
Dokuz kademe (`THE WANTING` → `ETERNITY WITNESS`) ve 12 mühür kodu doktrinden türetildi; tepe lig kasıtlı olarak **THE READER değil**. **Değişiklik: lig 3 `THE STANDING` → `THE DIVIDING`** (duruş kapsam dışına çıkınca var olmayan bir mekaniği vaat eden ad bırakılmadı). İsimler onaylanıyor mu? S5'e A/B cevabı gelirse lig 3 tekrar `THE STANDING` olsun mu?

**S9 — Nirvana mührünün yeri.**
Birebir metin DeedsMonument'a kazınıyor ve yalnız Lig 9'da açılıyor. Başka bir yere de kazınmalı mı (ör. profil, Chronicle girişi), yoksa tek yer doğru mu?

**S10 — Haftalık 21'in tam tanımı (F10 · G6).**
Doktrin: *"haftalık gelişim böyle 21 eder: günde 3 artış (2 esas seans + ekstra), 7 gün."* Oyundaki modelde sayı tutmuyor ve bu **gizlenmedi** — mühür adı `tme.week_unbroken` yapıldı, sayısal iddia düşürüldü. İki okuma var:
- **(a)** Merdiven basamağı günde 3'tür (seans-1 +1, seans-2 +1, ekstra +1) ve **Cuma'nın üçüncü seansı yeni bir basamak değil, aynı miktarın tekrarıdır** → 7 gün = tam **21**. Bu doğruysa `sessionTarget` tek skaler olmaktan çıkıp **seans-başına hedefe** dönmeli.
- **(b)** Artış seans başınadır; o zaman hafta = 2×6 + 3 (Cuma) + 7 (ekstra) = **22** ve doktrindeki 21 bir yuvarlamadır.
**Hangisi?** Cevap (a) ise şema değişir; (b) ise mevcut yapı kalır ve `tme.week_unbroken` adı kalıcılaşır.

---

_Kayıt disiplini: bu belge `TME_STREAK_DESIGN.md`'nin yerine geçer. Sonraki sorgu turları bu dosyanın üstünde çalışır; her tur §0'a yeni bir alt bölüm ekler. Belge git ile versiyonlanır._





