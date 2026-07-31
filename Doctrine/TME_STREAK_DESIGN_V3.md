# TME STREAK ENTEGRASYON TASARIMI — v3

_Baş mimar sentezi · v2 gövdesi + 3. tur kapanışları (H1-H7, BLOKE-1..3, ORTA-4..6, DÜŞÜK-7..12) · Doktrin belgesi (`/Users/ustareader/Documents/CryptoHighwayIOS/Doctrine/TRUE_MIND_EDUCATION.md`) tamamen okundu; aşağıdaki her kod iddiası bu turda yeniden Read/grep ile doğrulandı._

**Bu belge v2'nin yerine geçer.** Uygulayıcı ajan yalnız bunu okur. `TME_STREAK_DESIGN.md` ve `TME_STREAK_DESIGN_V2.md` tarihsel kayıttır.

---

## 0. v3 revizyon kaydı

Bu tur bir **sertleştirme** turudur. Üç kategoride iş yapıldı: (1) v2'nin sessizce gevşettiği kapı geri kondu, (2) yanlış ölçen iki mekanizma (dokuz mührü, mindScore kalibrasyonu) doğru ölçer hâle getirildi, (3) derlemeyi kıran / sessizce yanlış sayan / sıcak yolu tıkayan üç uygulama hatası kapatıldı.

### 0.0 3. tur kapanış tablosu

| Kod | Karar | Nerede |
|---|---|---|
| **H1** | **Bölme kapısı GERİ GELDİ, monotonluk korunarak.** `planMet = movements >= planVolume AND (sittingsQualified >= sessionsToday OR gathered)`. Bölme bağlayıcıdır; **tek istisna** hacmi tek oturuşta karşılamaktır (doktrinin varış noktası). §0.5'in "hiçbir sertlik geri alınmadı" beyanı düzeltildi — v2 bunu **geri almıştı**, v3 geri koydu | §2.3, §2.6, §0.5 |
| **H2** | **`tme.nine` yanlış ölçüyordu → doğru ölçer hâle getirildi.** `TmeDay.sittingStartedAt` eklendi; **nitelikli oturuş** = `sessionTarget`'a ulaşmış **VE** ilk-son hareket arası ≥ 750 sn. `tme.nine` = bir günde 9 nitelikli oturuş **+ planMet**. Boşta-bekleme çiftliği yapı gereği imkânsız (MOVEMENT hiçbir zaman pasif değildir) | §2.2, §4, §10 |
| **H3** | **mindScore yeniden kalibre edildi — nirvana artık satın alınamaz.** `crest × 40` **kaldırıldı**; crest terimi plana göreli bir **çarpan**a dönüştü: `positive = momentum + momentum × 1,5 × min(crestRun, planVolume)/planVolume`. Sonuç: lig 9 matematiksel olarak **≥300 kesintisiz gün** ister; gün-1 canavarı 20 puan alır (lig 1). Her ligin ispatlanmış minimum gün tabanı var | §2.7, §3 |
| **H4** | **Duruş: "kapandı" DEĞİL, ERTELENDİ.** §6 yeniden yazıldı: attestation **yalan ölçmüyordu**; ürün-riski kararıyla çıkarıldı. "v1 varsayılanı C'dir" ifadesi kaldırıldı → *"cevap gelene kadar v1 duruşu ölçmez"*. A/B/C/D şıkları artık The Reader'ın ağzından tırnak içinde yazılmıyor. A şıkkının tam spesifikasyonu hazır bekletiliyor | §6, §15 S5 |
| **H5** | **G4'ün Cuma garantisi geri alındı.** UTC hafta günü bir **YAKLAŞIMDIR**; yerel cuma gecesini içermesi **garanti değildir**. UTC+13 karşı-örneği belgeye yazıldı. "pinlendi / içerir" dili kaldırıldı | §2.2, §10, §15 S7 |
| **H6** | **S3(b) ve S4 KOD-BLOKLAYICI ilan edildi.** Şema yazılmadan cevaplanmalı; FAZ 1a-i'nin giriş kapısına yazıldı | §11 kapı, §15 |
| **H7** | **Tek-tıklık plan kapanışı AÇIKÇA ilan edildi** (R18) ve mekanik olarak kendini sınırlıyor: toplu kapanış `crestSteps=1` verdiği için gather oranı ≈ 0 → mindScore katkısı ≈ 0, ve `tme.gathering` mührü `gatheredHeld` (≥750 sn) ister → tek tık mühür basmaz | §13 R18, §4 |
| **BLOKE-1** | **`AchievementCTA` enum'una v1'de DOKUNULMAZ.** Tüm TME kutlamaları `ctaRoute: nil` ile gelir → CONTINUE aynen, `MainTabView.swift` **bit-birebir aynı**, iki exhaustive switch derlenir. v2'nin FAZ 1b adım 25'i **SİLİNDİ**. Ayrıca v2 iki farklı CTA'yı karıştırmıştı: Hub'ın `ATTACK` butonu `AchievementCTA` **değildir** | §8, §11, ek A |
| **BLOKE-2** | **`sittingsQualified` SQL'i düzeltildi.** Postgres'te `SET` sağ tarafı ESKİ satırı okur; v2'nin guard'ı `sessionTargetSnap == 1` iken yeni oturuşu asla saymıyordu. Guard iki dala ayrıldı ve H2'nin süre şartı ile birleştirildi. Düzeltilmiş SQL §10'da tam hâliyle yazılı; T6b senaryosu eklendi | §10, §14 T6b |
| **BLOKE-3** | **Catch-up TANIMLANDI ve sıcak yol korundu.** `missed <= 3` → sıralı roll; `missed > 3` → **tek yazımlık agrega telafi** (O(1), ara `TmeDay` satırı YOK, Cuma sayımı O(1) aritmetikle tam). Lig düşüşü asla toplu uygulanmaz — roll başına 1 kademe **yürünür**. `GET /tme/history` boşlukları **ABSENT** hücresi olarak türetir (ledger yalan söylemez) | §10 catch-up, §14 T21 |
| **ORTA-4** | **Borç ödemesi uygulanabilir hâle getirildi.** Tek UPDATE iki tabloya yazamaz → **tek transaction, sabit kilit sırası** (`TmeState` FOR UPDATE → `TmeDay`), monoton türetilmiş `debtPaid`/`extras` (çift ödeme imkânsız). §5'in "aynı atomik UPDATE" cümlesi düzeltildi | §5, §10 |
| **ORTA-5** | **Yazım yerleri netleşti.** `crestRun`/`crestLifetime`/`mindScore`/`league`/`peakLeague` → `tickTme`'nin **5. ifadesinde** (anında). `leagueSlipping` ve lig **düşüşü** yalnız roll'da. §2.6 tablosu düzeltildi. Sıcak yol bütçesi dürüstçe 5 ifade olarak yazıldı | §2.6, §3, §10 |
| **ORTA-6** | Test yolu repo konvansiyonuna alındı: **`tests/tme/tme.service.test.ts`** (doğrulandı: repo'da `src/**/__tests__` YOK; `jest.config.js` `setupFiles: <rootDir>/tests/setup/test-env.ts`) | §11, §14 |
| **DÜŞÜK-7** | DeedsMonument/`peakLeague` kazıması adım listesine **ayrı satır** olarak girdi (adım 27a-b) ve maliyeti düşürüldü: `CharacterHeroCard`'a yeni observation eklenmez — `UserDefaults` "tme.peakLeague" okunur (**mevcut emsal**: aynı dosyada `lfaPeakCombo` böyle okunuyor) | §8, §11 |
| **DÜŞÜK-8** | Kırık referans düzeltildi: G8 → **R10** (R12 değil) | §0.3 |
| **DÜŞÜK-9** | Çapa sınırı **açıkça kabul edildi** (yeniden çapalama YOK — ikinci bir valf açmaz) + ilk pencerenin **12 saat** olduğu ve borç muhasebesinin bunu bildiği yazıldı; T17b senaryosu eklendi; S7'ye üçüncü soru | §10, §14 T17b, §15 S7 |
| **DÜŞÜK-10** | Somutlaştı: `getTmeLeaderboard` **`extractPeriodFromQuery`'yi çağırır** (doğrulandı: `leaderboard.service.ts:511`), `periodType`'ı atar, yalnız `periodQueryRest`'i kullanır | §3, §11 adım 12 |
| **DÜŞÜK-11** | İki `MANUAL` toplu kapanış yolu kayda geçti: `memoryCore.service.ts:948` **source'suz** → `MANUAL` (**sayılır**), `:950` `'MISSION'` → `SIGNAL_CLOSE` (dışlanır); `activeMission.controller.ts:114` `MARKETPLACE` → `MANUAL` (**sayılır**) | §2.1 |
| **DÜŞÜK-12** | Geriye dönük `planVolume` düzeltmesi **yalnız pencerede hiç hareket yokken** (`movements == 0`). Hareket başladıysa pencere ilan edilen sayıyla kapanır | §10, §13 R5 |

### 0.1 v3'te birim düzeltmesi (yeni bulgu — R3'ün üstünde)

H1'in formülü `crestDay >= planVolume` diyor. Kodda bu **birim uyumsuzdur**: v2'de `crestDay` **karar** (crestSteps) cinsinden, `planVolume` **hareket** (volume) cinsindendi (G2: toplu kapanış `volume=N, crestSteps=1`). O hâliyle sermayeli oyuncu 40 hacmi tek tıkla kapatıp `crestDay = 1` alır ve istisnadan **geçemezdi** — hâlbuki hacmi gerçekten tek oturuşta karşılamıştı.

Düzeltme: oturuş sayacı **ikiye** ayrıldı.

| Alan | Birim | Ne ölçer | Nereye gider |
|---|---|---|---|
| `sittingSteps` → `crestDay` | **karar** (crestSteps) | HIZ — tek oturuşta verilen karar sayısı | `crestRun` → `mindScore` |
| `sittingVolume` → `crestVolumeDay` | **hareket** (volume) | TOPLANMIŞLIK — tek oturuşta karşılanan iş | `gathered` → H1 istisnası |

`gathered = crestVolumeDay >= planVolume`. H1'in istisnası **birim-tutarlı** hâle geldi ve monotonluk korundu.

### 0.2 v2'den taşınan kapanışlar (F1-F14 / FIX-1..9 / G1-G9 / N1-N9)

v2 §0.2-§0.4'teki bütün kapanışlar geçerlidir, **iki istisna** ile:

- **G1 KISMEN GERİ ALINDI (H1).** "Monotonluk yasası = yalnız hacim" cümlesi yanlıştı. Yeni yasa §2.3'te. G1'in doğru kalan yarısı: *hacmi tek oturuşta karşılayan gün asla BROKEN olamaz.*
- **G5 YENİDEN ÇAPALANDI (H2).** `tme.nine` artık dokuz **boşluk** değil, dokuz **nitelikli oturuş** (≥750 sn süren, hedefe ulaşmış).
- **G9(e) DÜZELTİLDİ (BLOKE-1).** `AchievementCTA`'ya case eklenmez.
- **G8'in referansı düzeltildi (DÜŞÜK-8):** dürüst erişilebilirlik metni **R10**'dadır.

### 0.3 Sulandırma beyanı — v3 (dürüst hâl)

**v2'nin beyanı yanlıştı.** v2, F5'in bölme şartını sessizce kaldırıp bunu "kapandı" diye işaretlemişti; §0.5'teki *"bu revizyon hiçbir sertliği geri almamıştır"* cümlesi o hâliyle **gerçek değildi**. Bu, v3'te kayda geçirilmiş ve **düzeltilmiştir**.

**v3'te ayakta duran değişmezler:** tavansız +1 merdiveni (bağlayıcı, `planMet`'in içinde) · tavansız borç cezası (`mindScore` 1'e kadar) · taban 1 ve hiçbir yerde 0 glifi · borç **yalnız hareketle** ödenir (para/reklam/VIP/Pass **asla**) · freeze/repair/revive **kalıcı yasak** · faiz/bileşik ceza yok · TME hiçbir Gold/P1X/HXP/item vermez · mühürler claim'siz · sıkıntı yüzeylerinde satış yasağı · tepe lig **THE READER DEĞİL** · FightArena v1'de MOVEMENT **değil** · uyku mekanize edilmez, pasaj v1'de gösterilmez · LFA sayısalları **donuk** · MainTabView köküne reaktif kaynak **yok** (ve v3'te MainTabView **hiç değişmiyor**) · server-authoritative + idempotent · 120Hz.

**v3'te SERTLEŞEN dört yer:**
1. Bölme kapısı geri geldi (H1) — v2'de kapı değildi, artık **bağlayıcı**.
2. Nitelikli oturuş **süre tabanı** kazandı (H2) — ≥750 sn; dokuz artık gerçekten 112,5 dakika.
3. `mindScore` crest terimi **tavanlandı ve plana görelileşti** (H3) — lig 9 artık ≥300 gün ister; gün-1'de erişilemez.
4. `tme.gathering` mührü `gatheredHeld` (≥750 sn süren toplama oturuşu) ister — tek tık mühür basmaz (H7).

**Bir yerde kapsam ERTELENDİ** (silinmedi, kapanmadı): duruş. §6, The Reader'ın cevabını bekliyor.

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

### 1.1 Hakem kararları — v3 tablosu

| Konu | Karar | Gerekçe / ret |
|---|---|---|
| Rep birimi | **Yalnız zincir-tamamlayan, oyuncu-kararlı aksiyon**: Omegatsu (biyolojik), Terminal MARKET emri dolumu, pozisyon `MANUAL` kapanışı | `LFA_DROP` ödüldür (çift sayım). `REFORGE_TRIAL_USE` pozisyon **açma**dır. `FIGHTARENA_BOUT` §2'nin kapattığı listeyi genişletirdi (F6). `LIQUIDATION` / `SIGNAL_CLOSE` / `TAKE_PROFIT` / `STOP_LOSS` oyuncunun o andaki kararı değil (G2 + F1) |
| +1 merdiveni | **Tavansız**, `planMet`'in **içinde** (bağlayıcı), asla azalmaz | F3 |
| **Bölünmüşlük** | **KAPIDIR** — `sittingsQualified >= sessionsToday`; **tek istisna** `gathered` | **H1.** v2 bunu kapı olmaktan çıkarmıştı; §3'ün günlük yapısı ölçülüyor ama hiç gerekmiyordu |
| **Nitelikli oturuş** | `sessionTarget`'a ulaşmış **VE** ≥750 sn sürmüş | **H2.** Süresiz oturuş, dokuzu dokuz olmaktan çıkarır |
| **Hız (crest)** | mindScore'a **plana göreli çarpan** olarak girer, tavansız terim olarak değil | **H3.** Tavansız crest, nirvanayı gün-1'de satın alınabilir yapıyordu |
| Duruş (HOLD/STAND) | **v1 kapsamında YOK — ERTELENDİ**, §6 The Reader'ın cevabını bekliyor | H4. Attestation yalan ölçmüyordu; **ürün riski** kararıyla çıkarıldı |
| Uyku sinyali | **Mekanize EDİLMEZ**; pasaj v1'de gösterilmez, karşı-satır yazılmaz | F7 / S1 |
| Lig adları | 9 kademe; lig 3 `THE DIVIDING`; **tepe lig THE READER DEĞİL** | `IDENTITY_SETS`'te `UNBROKEN` var (`leaderboard.service.ts:28`) → lig 5 `THE UNYIELDING` |
| Lig düşüşü | Roll başına **en fazla 1** kademe, her zaman önceden görünen tam sayı + FORECAST LINE. **Agrega telafide bile toplu düşüş yok** | BLOKE-3. Sürpriz kayıp = karanlık desen |
| PULSE | **Yeni key YOK** | Plan bir yükümlülüktür, claim edilecek şey değil |
| Leaderboard | Mevcut `title=streak` stub'ı doldurulur; kozmetikler **paylaşılan helper'a çıkarılarak** biner | N2: ~110 satır iş |
| Borç ödemesi | **Yalnız hareket, asla para**; tek transaction, sabit kilit sırası | ORTA-4 |
| Para ödülü | **v1'de TME hiçbir Gold/P1X/HXP/item vermez** | Borç satın alınamaz çünkü sistemde satın alınacak hiçbir şey yoktur |
| **`AchievementCTA`** | **DEĞİŞMEZ** — TME kutlamaları `ctaRoute: nil` | **BLOKE-1.** İki default'suz exhaustive switch (`MainTabView.swift:438-440`, `:443-445`) derlemeyi kırar |
| MainTabView "!" badge | **FAZ 2'ye ertelendi** | FIX-6 |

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
- `crestSteps` → oturuş karar sayacı ve `crestDay` — **verilen karar**

| Metric | Çağrı yeri (bu turda doğrulandı) | MOVEMENT? | Not |
|---|---|---|---|
| `OMEGATSU_COMPLETE` | `lfa.socket.ts` — **`:127-160` `else` (biyolojik) bloğunun sonu**, `recordActivity`'den sonra | ✅ | **`:203`'e KONULMAZ** (G3). Flagged koşu rep yazmaz |
| `TRADE_COMPLETE` | `market.deployment.service.ts:321` (`if (result.type === 'MARKET')` bloğu) | ✅ | Terminal emri **anında dolan** trade. LIMIT dolumu sayılmaz (mevcut `tickQuest` sınırı devralınır, §12'de kayıtlı) |
| `POSITION_CLOSE` | `activeMission.service.ts:298` `if (position) {…}` **post-commit** bloğu | ✅ yalnız `closeReason === MANUAL` | N1: transaction gövdesinden çağrılmaz |
| `POSITION_CLOSE` (toplu) | `activeMission.service.ts` `processBulkClose`, `await prisma.$transaction(...)` **sonrası** (`:573` civarı) | ✅ yalnız üretilen `closeReason === MANUAL` | **Tek çağrı**: `{ volume: N, crestSteps: 1 }` (G2) |
| `LFA_DROP` | `lfa.socket.ts:205` | ❌ | Ödül, hareket değil |
| `REFORGE_TRIAL_USE` | `deployment.service.ts:261`, `deployment.worker.ts:274` | ❌ | Pozisyon **açma** |
| `FIGHTARENA_BOUT` | `fightarena.service.ts:415` | ❌ | §2 listesini genişletirdi (F6) |

**Toplu kapanışın üç çağrı yolu — adjudike edildi (DÜŞÜK-11, kodla doğrulandı):**

| Çağrı | Üretilen `closeReason` | TME |
|---|---|---|
| `memoryCore.service.ts:948` — `closeAllActiveMissions(userId)` (**source YOK**) | `MANUAL` (`activeMission.service.ts:536-537`) | ✅ **SAYILIR** — strateji modu değişimi bir oyuncu kararıdır |
| `memoryCore.service.ts:950` — `closeAllActiveMissions(userId, undefined, 'MISSION')` | `SIGNAL_CLOSE` | ❌ dışlanır |
| `activeMission.controller.ts:114` — `closeAllActiveMissions(userId, query.side, DeploymentSource.MARKETPLACE)` | `MANUAL` | ✅ **SAYILIR** |

Uygulayıcı bunları yanlışlıkla dışlamasın diye açıkça yazılmıştır. Guard **`source` üzerinden değil, üretilen `closeReason === MANUAL` üzerinden** kurulur.

**Dışlananlar ve gerekçeleri (hepsi aynı yasadan):** *rep, oyuncunun o an verdiği bir karardan doğar.*
- `LIQUIDATION` — zincir oyuncunun kararıyla kapanmadı.
- `SIGNAL_CLOSE` — servis kapattı (`mission.service.ts:685`, `:692`, `memoryCore.service.ts:950`).
- `TAKE_PROFIT` / `STOP_LOSS` — worker uygularken oyuncu uyuyor olabilir; F1'in kapattığı sınıfın aynısı. *(Bu, planlı çıkışın değersiz olduğunu söylemez; ölçünün oyuncunun **huzurunu** talep ettiğini söyler.)* **S4 bunu kod öncesi karara bağlar (H6).**

### 2.2 PLAN — DIVISION fazı (§3)

```
sessionsToday = (weekdayUtc(dayKeyUtc) === 5) ? 3 : 2      // "cuma 3×" — YAKLAŞIM, bkz. H5
sessionTarget = TmeState.sessionTarget                      // 1'den başlar, TAVANSIZ
planVolume    = sessionsToday × sessionTarget
```

**Cuma semantiği — GARANTİ DEĞİL, YAKLAŞIM (H5).** v2 bunu "pinlendi / cuma gecesini içerir" diye yazmıştı; bu **ispatlanmamış bir iddiaydı** ve geri alınmıştır. Sistem oyuncunun yerel saatini **hiç bilmez** (kasıtlı: tz-shopping engeli). Çapa `ilk hareket + 12 sa` olduğu için pencere **tipik olarak** oyuncunun gecesinde açılır, ama bu bir garanti değildir.

> **Karşı-örnek (belgeye kayıtlı):** UTC+13 oyuncusu, çapa 20:00 UTC → yerel Cumartesi 09:00. `weekdayUtc(dayKeyUtc)` **CUMA** der; pencere yerel Cumartesi 09:00 → Pazar 09:00'dır ve içinde **hiç cuma gecesi yoktur**.

Kayıtlı hâl: **"Cuma = çapası UTC Cuma'ya düşen pencere. Bu bir yaklaşımdır; yerel cuma gecesini içermesi garanti edilmez."** Karar S7'de.

**Oturuş (sitting) tanımı** — doktrinin iyileşme arası (§3, §7):
```
gap ≤ 750 sn (12,5 dk)  → aynı oturuş sürüyor
gap > 750 sn            → oturuş bitti, yenisi 1'den (sittingStartedAt = now)
```

**NİTELİKLİ OTURUŞ (H2 — v3'ün yeni tanımı):**
```
nitelikli = (oturuşun toplam volume'ü >= sessionTargetSnap)
            AND (lastMovementAt − sittingStartedAt >= 750 sn)
```
`sittingsQualified` = o gün içindeki nitelikli oturuş sayısı; **oturuş başına tam bir kez** artar (`sittingQualified` bayrağı, oturuş değişince `false`'a döner).

**Neden süre şartı zorunluydu:** v2'nin dokuzu 9 **boşluktu**. Gün 1'de `sessionTarget = 1` olduğu için `tme.nine`, 12,5 dk arayla dokuz tek dokunuşla — yani ~112,5 dakikaya yayılmış 9 tap ile — basılabiliyordu. Bu, üç lensin ve G7/N6'nın öldürdüğü **ödüllendirilmiş boşta bekleme** deseninin ta kendisidir. Doktrinin dokuzu 9 × **12,5 dakikalık çalışma**dır (§3).

**Süre şartının aritmetiği:** bir oturuşun ≥750 sn sürmesi için, aralarındaki her boşluk ≤750 sn olan **en az iki** hareket gerekir. Yani nitelikli oturuş **her zaman** en az bir 12,5 dakikalık pencereyi kapsar; dokuz nitelikli oturuş **en az 9 × 750 sn = 112,5 dakika** ayrık, meşgul süre demektir. Doktrinin sayısı birebir gelir.

**Neden boşta-bekleme çiftliği yapı gereği imkânsız:** MOVEMENT hiçbir zaman pasif değildir. Her rep ya biyolojik Omegatsu (3,7 sn refleks penceresi), ya Terminal emri dolumu, ya `MANUAL` pozisyon kapanışıdır. Reddedilen HOLD attestation'ı çıplak bir "kanıtla" butonuydu; burada **böyle bir buton yoktur**. Dokuz nitelikli oturuş = 112,5 dakikaya yayılmış, her biri gerçek bir karar olan en az 18 aksiyon.

**Dokuzun büyüklüğü değil ŞEKLİ ölçülür (ilan edilmiş kalibrasyon):** `tme.nine` günün **şeklini** ölçer (dokuz dönüş, ≥112,5 dk). Günün **büyüklüğü** merdivende (`sessionTarget`) yaşar. Gün-1 oyuncusunun dokuzu küçüktür çünkü merdiveni 1'dir — bu bir delik değil, ölçünün doğru yerde durmasıdır. Ek şart: **`tme.nine` yalnız `planMet` günlerde basılır.**

`sessionTarget` **yalnız plan tamamlanan günde +1** alır ve **asla azalmaz** (§3 "hiçbir gün geri adım atmamak"). Tavan yoktur (F3).

### 2.3 DIVISION → GATHERING — KAPI (H1)

Doktrin §3: *"dokuza böl → aralarda iyileşmeyi öğren → **tek seferde topla**."* §2: *"güç, tek seferde yapılabilendir."*

**v2 hatası:** v2 bölme kapısını tamamen kaldırıp (`planMet = movements >= planVolume`) bunu "F5 kapandı" diye işaretlemişti. Sonuç: §3'ün günlük yapısı ölçülüyor ama **hiçbir zaman gerekmiyordu** — F5'in teşhis ettiği buharlaşma başka kapıdan geri gelmişti.

**v3 yasası (bağlayıcı):**

> ```
> planMet = movements >= planVolume
>           AND ( sittingsQualified >= sessionsToday   // BÖLDÜ
>                 OR gathered )                        // ya da TEK SEFERDE TOPLADI
> ```
> Bölme **bağlayıcıdır**. Tek istisnası, hacmi **tek oturuşta** karşılamaktır — doktrinin varış noktası.

```
gathered = crestVolumeDay >= planVolume     // günün en büyük kesintisiz oturuşu, HACİM cinsinden
```

**Monotonluk neden korunur:** `movements`, `sittingsQualified`, `crestVolumeDay` üçü de hareketle **yalnız artar**; hiçbir ek hareket bir günü MET'ten BROKEN'a çeviremez. Daha ağır performans asla daha kötü sonuç vermez. Kapı bir **şekil** şartıdır, bir miktar cezası değil.

| Kanıt | Koşul | Ne söyler | Nerede görünür |
|---|---|---|---|
| **DIVIDED** | `sittingsQualified >= sessionsToday` | Aralarda iyileşmeyi öğreniyor | `tme.twice`, `tme.nine`, oturuş pip'leri |
| **GATHERED** | `crestVolumeDay >= planVolume` | **Varış noktası** — günün tamamı tek kesintisiz oturuşta | `PLAN MET · GATHERED` damgası, `tme.gathering` (`gatheredHeld` şartıyla) |

**İki ayrı defter (v3'ün açık sonucu):**

| Gün | `debt` | Zincir |
|---|---|---|
| Hacim eksik | `+= planVolume − movements` | kırılır |
| Hacim tam, **şekil eksik** | `+= 0` (yapılmamış iş yok) | **kırılır** |

Borç **yapılmamış işi** izler; zincir **disiplini** izler. İkisi ayrı şeylerdir ve öyle kalır. Şekil-kırığı gün borç yazmaz ama momentum'u sıfırlar — doktrin §5'in "görev tamamlanmazsa momentum sıfırlanır" cümlesi birebir.

**Şekil eksikliği asla sürpriz değildir:** yüzeyde günün **başından itibaren** oturuş pip'leri (`○ ○` / `● ○`) ve `askLine`'ın `shape` durumu görünür (§8). Hacim dolup şekil eksikken askLine: `HOW DO YOU SIT WITH IT AGAIN?`

### 2.4 CREST — hız (§2 tek-sefer + §7 iyileşme hızı)

```
crestDay       = o günün en büyük kesintisiz oturuşu, KARAR cinsinden (crestSteps)
crestVolumeDay = o günün en büyük kesintisiz oturuşu, HACİM cinsinden (volume)
crestRun       = mevcut zincir içindeki en büyük crestDay   (zincir kırılınca 0)
crestLifetime  = tüm zamanlar, ASLA DÜŞMEZ                  → Chronicle / DeedsMonument
```

Crest **kullanıcı kararlarını** sayar, satır sayısını değil (G2). Bir toplu kapanış = bir basamak.

### 2.5 EXTRA (Kural 3 — memnuniyet)

```
extras      = plan ve borç kapandıktan sonra kalan fazlalık
extraTarget = TmeState.extraTarget   // 1'den başlar, TAVANSIZ, +1 yalnız (planMet && extras >= extraTarget) gününde
```

Ekstra **verilendir, borçlanılan değil**: asla borç üretmez, asla zorunlu değildir, karşılanmaması zinciri kırmaz. Yüzeyde `FREELY GIVEN · 3`.

Not (doktrin-sadık sonuç): borç varken fazlalık **önce borcu** yakar, dolayısıyla borçlu oyuncunun ekstra merdiveni **donar**. Memnuniyet yükümlülükten sonra beyan edilir.

### 2.6 Gün kapanışı — iki sonuç, üçüncüsü yok (ORTA-5 ile düzeltildi)

| Durum | streakDays | sessionTarget | extraTarget | crestRun | debt | willDays |
|---|---|---|---|---|---|---|
| **PLAN MET** | **+1** | **+1** | +1 *yalnız* `extras ≥ extraTarget` ise | **roll'da dokunulmaz** (tick'te zaten yükseldi) | overflow ile ödendi | +1 (o gün `movements ≥ 1`) |
| **BROKEN** | **= 1** (taban) | değişmez | değişmez | **= 0** (roll'da sıfırlanır) | `+= max(0, planVolume − movements)` | +1 *yalnız* `movements ≥ 1` ise |

**Yazım yerleri — kesin (ORTA-5):**

| Alan | Nerede yazılır | Ne zaman |
|---|---|---|
| `crestRun` **yükselişi** | `tickTme` 5. ifadesi (`GREATEST(crestRun, crestDay)`) | **anında** |
| `crestRun` **sıfırlanması** | `rollTmeDays` / catch-up | gün kapanışında, yalnız BROKEN |
| `crestLifetime` | `tickTme` 5. ifadesi (`GREATEST`) | anında, asla düşmez |
| `mindScore` | `tickTme` 5. ifadesi **ve** roll (borç/streak değişince yeniden hesap) | anında + kapanışta |
| `league` **terfisi** | `tickTme` 5. ifadesi | **anında** (Kural 1: "why wait, just attack") |
| `league` **düşüşü** | yalnız `rollTmeDays` | roll başına **en fazla 1 kademe** |
| `leagueSlipping` | yalnız `rollTmeDays` | uyarı bayrağı; düşüş bir sonraki roll'da |
| `peakLeague` | `tickTme` 5. ifadesi (`GREATEST`) | anında, asla düşmez |

**Vazgeçme satırı yoktur.** `streakDays` 0'a düşmez; tabanı 1'dir (§4 Kural 2).

### 2.7 MIND SCORE — zihinsel seviye (H3: yeniden kalibre edildi)

**v2'nin deliği:** `mindScore = min(streakDays,365)×8 + crestRun×40`. Momentum **tavanlı** (max 2920), crest **tavansız** ve zincir boyunca **hiç düşmez**. Sonuç: aralarında ≤12,5 dk olan 150 kesintisiz rep — normal bir akşam seansı — **gün 1'de 6000+** yani **ETERNITY WITNESS** + nirvana cümlesinin DeedsMonument'a kazınması demekti. Bu, *"pratik olmadan feedback hak edilmez"* ile ve *"beni sıradanlaştırma"* uyarısıyla doğrudan çelişiyordu.

**v3 formülü — hız, momentumu ÇARPАR; yerine geçmez:**

```
momentum   = min(streakDays, 365) × 8                     // 8 … 2920  (TAVANLI)
gatherNum  = min(crestRun, planVolume)                    // clamp — plana göreli
speedBoost = floor( momentum × 3 × gatherNum / (2 × planVolume) )   // = momentum × 1,5 × oran
positive   = momentum + speedBoost                        // max 2920 × 2,5 = 7300
debtPenalty= debt × 6                                     // TAVANSIZ (F4)
mindScore  = max(1, positive − debtPenalty)               // taban 1 (Kural 2)
```

`planVolume` = o günün planı (≥1, sıfıra bölme imkânsız).

**Gerekçe (§11 zinciri birebir):** doktrin *"momentumları **hızlarını**, hızları **zihinsel seviyelerini** rozetleyecek"* der. Hız, momentumun **üzerine binen** bir niteliktir — momentumun **yerine geçen** bir miktar değil. v2'nin toplamsal `crest × 40`'ı hızı momentumdan bağımsız bir para birimine çevirmişti; v3 onu momentumun çarpanı yapar. Momentumu olmayanın çarpacak hiçbir şeyi yoktur — bu, doktrinin kendi sırası.

**Hız artık bir ORAN:** "tek seferde ne kadarını taşıyabiliyorsun" — `crestRun / planVolume`. Bu, §2'nin ölçüsünün ("güç, tek seferde yapılabilendir") plana göreli, dürüst hâlidir; ham rep sayısı değildir. Yan fayda: merdiven büyüdükçe eski bir crest'in oranı düşer → **zihinsel seviyenin düşme korkusu** (§11 madde 0) tek bir büyük seanstan sonra sönmez, canlı kalır.

**Örnek hesaplar (kesintisiz zincir, `sessionTarget = streakDays`, `planVolume = 2 × sessionTarget`):**

| Senaryo | streak | plan | crestRun | momentum | speedBoost | mindScore | Lig |
|---|---|---|---|---|---|---|---|
| **Yeni oyuncu**, günü ikiye bölmüş | 1 | 2 | 1 | 8 | 6 | **14** | 1 THE WANTING |
| **Yeni oyuncu**, günü toplamış | 1 | 2 | 2 | 8 | 12 | **20** | 1 THE WANTING |
| **Gün-1 canavarı** — 150 kesintisiz rep | 1 | 2 | 150→2 | 8 | 12 | **20** | **1** (v2'de **9** idi) |
| 30 gün, ikiye bölerek | 30 | 60 | 30 | 240 | 180 | **420** | 4 THE TRACKING |
| 30 gün, toplayarak | 30 | 60 | 60 | 240 | 360 | **600** | 4 THE TRACKING |
| 100 gün, ikiye bölerek | 100 | 200 | 100 | 800 | 600 | **1400** | 6 THE GATHERING |
| 100 gün, toplayarak | 100 | 200 | 200 | 800 | 1200 | **2000** | 7 THE RELENTLESS |
| 365 gün, ikiye bölerek | 365 | 730 | 365 | 2920 | 2190 | **5110** | 8 THE ILLUMINATOR |
| **365 gün, toplayarak** | 365 | 730 | 730 | 2920 | 4380 | **7300** | **9 ETERNITY WITNESS** |
| **Kıdemli borçlu** — 200. günde kırıldı, borç 900 | 1 | 402 | 0 | 8 | 0 | `max(1, 8−5400)` = **1** | 1 (roll başına 1 kademe **yürüyerek** iner) |

**Nirvana artık ispatlanmış bir eşiktir.** Lig 9 için 6000 gerekir; azami skor `20 × streakDays` (d ≤ 365) olduğundan **lig 9 matematiksel olarak `streakDays >= 300` ister**. Ayrıca 365. günde bile lig 9 için gather oranı ≥ %70 gerekir (2920 × (1 + 1,5r) ≥ 6000 → r ≥ 0,70) — yani **730 hareketlik bir günün ~512 kararını tek kesintisiz oturuşta** vermek. Doktrinin *"yüzlerce gün sonra… günde 6000 tane çekiyorsun, artık nirvanadasın"* cümlesi birebir gelir; skorun 6000'i doktrinin 6000'idir. **H3(b)'nin istediği süre kanıtı ayrı bir gate olarak eklenmedi — formülün kendisinden çıkıyor.**

**Her ligin ispatlanmış minimum gün tabanı** (`20d ≥ taban`): §3 tablosunda sütun olarak yazılıdır.

**Toplu kapanışın kendini sınırlaması (H7):** `volume=N, crestSteps=1` → `crestRun` büyümez → `gatherNum/planVolume ≈ 0` → `speedBoost ≈ 0`. Sermayeli oyuncu planı tek tıkla **kapatabilir** (zincir korunur, merdiven +1) ama **zihinsel seviyesi neredeyse hiç artmaz**. Bu ilan edilmiştir (R18), gizlenmemiştir.

Ceza **her zaman tam sayıyla gösterilir**: `DEBT −312`.

---

## 3. Lig yapısı — MIND LEAGUE

Dokuz kademe, §3'ün sayısı. Ad çakışması denetlendi: `leaderboard.service.ts:28` `IDENTITY_SETS` **UNBROKEN** kullanıyor → lig 5 `THE UNYIELDING`.

**Yeni sütun (H3):** `min gün` = o lige girebilmek için gereken **ispatlanmış** en az kesintisiz gün sayısı. Azami skor `20 × min(streakDays,365)` olduğundan bu bir alt sınır değil, bir **teoremdir** — hiçbir oyuncu bu günden önce o lige giremez.

| # | Lig | mindScore | **min gün** | Doktrin çapası |
|---|---|---|---|---|
| 1 | **THE WANTING** | 1–49 | 1 | §10b taban 1, "o skor istemekten geliyor" |
| 2 | **THE MOVING** | 50–149 | **3** | §10b "şüphesizliği doğuran şey hareket etmektir" |
| 3 | **THE DIVIDING** | 150–349 | **8** | §3 "dokuza böl → aralarda iyileşmeyi öğren" |
| 4 | **THE TRACKING** | 350–699 | **18** | Kural 1 "track the pain" |
| 5 | **THE UNYIELDING** | 700–1199 | **35** | Kural 2 vazgeçmemek |
| 6 | **THE GATHERING** | 1200–1999 | **60** | §3/§2 "tek seferde topla" |
| 7 | **THE RELENTLESS** | 2000–3499 | **100** | §8 "durdurulamaz, zapt edilemez" |
| 8 | **THE ILLUMINATOR** | 3500–5999 | **175** | nirvana mührüne yaklaşma |
| 9 | **ETERNITY WITNESS** | 6000+ | **300** | nirvana mührünün varışı |

**Tepe lig "THE READER" DEĞİLDİR** — "beni sıradanlaştırma" uyarısı gereği. The Reader bir rütbe değil, oyunun yazarıdır.

**Lig 9'un ikinci şartı formülden çıkar (H3b):** 365 gün tavanında bile lig 9, gather oranı ≥ %70 ister. Yani ETERNITY WITNESS = **hem yüzlerce gün, hem tek-seferde-toplama**. Ayrı bir gate eklenmemiştir çünkü gerekmedi.

### Yükseliş — anında
`tickTme`'nin 5. ifadesinde, hareketin olduğu saniyede (ORTA-5). Kural 1: *"why wait, just attack."* Terfi hiçbir şey beklemez, claim gerektirmez.

### Düşüş — gerçek, ama asla sürpriz değil

1. `mindScore` lig tabanının altına düştüğünde lig **O ROLL DÜŞMEZ**. `leagueSlipping = true` olur (yalnız roll'da yazılır) ve yüzeyde **tam sayı** görünür: `SLIPPING · HOLD: 3 MOVEMENTS`
2. Ertesi roll'da hâlâ altındaysa **tam bir kademe** iner (`league = max(1, league − 1)`). **Roll başına en fazla 1.**
3. **Lig 1 tabandır**, altı yoktur. "Unranked" / "—" / 0 hiçbir yerde görünmez.
4. **Agrega telafide bile toplu düşüş yoktur** (BLOKE-3): 180 gün uzak kalan oyuncu geri döndüğünde skoru anında çöker ama ligi **her roll'da bir kademe yürüyerek** iner ve her adımı FORECAST LINE'da önceden görünür.

**FORECAST LINE:** her TME yüzeyinde daimî, hesaplanmış:
`IF NOTHING MOVES: 7 DAYS → 612 · THE TRACKING (−1 RANK)`

**`peakLeague` asla düşmez** (VIP `lifetimePoints` deseninin aynası): olan düşer, **yapılan kazınır**. Yalnız DeedsMonument/Chronicle'da — hero'da ve `TrueMindCard`'da **görünmez** (F13).

Düşüş bildirimi: `.achievementUnlocked`, `isMilestone: false`, `headerLabel: "◇  THE FALL  ◇"`, kategori rengi **muted** (kırmızı değil), **`ctaRoute: nil`** (BLOKE-1). Utandırma yok, tespit var. Yanıp sönme yok.

### Lig tablosu — mevcut boş stub'ın doldurulması

`leaderboard.service.ts:81-85` bugün `case 'streak'` için `getEmptyLeaderboard(req)` (`:553`) dönüyor; iOS `LBModule.streak` picker'ı **zaten var** (doğrulandı). Bu case `TmeState.mindScore desc, userId asc` ile doldurulur.

Kozmetikler bedava binmez (N2): kimlik/VIP/order kozmetikleri `getLfaLeaderboard`'un İÇİNE gömülü (`:388-500`, `mapRow`'un enjekte ettiği `_userId` üzerinden çalışıyor, `:500`'de `delete r._userId`). TME board'una binmeleri için bu blok **`decorateLeaderboardRows(rows)`** paylaşılan helper'ına çıkarılır — bu **CANLI LFA yolunu değiştirir** ve kendi regresyonunu ister (FAZ 1a-ii kabul kriteri).

**Period (N5 / FIX-1b / DÜŞÜK-10) — iki katmanlı savunma, somut hâli:**
1. **Backend:** `getTmeLeaderboard` **`extractPeriodFromQuery(req.query.query)` çağırır** (doğrulandı: `leaderboard.service.ts:511-546`), dönen `periodType`'ı **atar**, yalnız `periodQueryRest`'i generic filtre kurucusuna verir. Bu tek cümle zorunludur: aksi hâlde ham `periodType==DAILY` token'ı generic filtreye düşer ve `TmeState`'te olmayan bir alan üzerinden Prisma hatası verir.
2. **iOS:** `LeaderBoardQueryBuilder.buildQueries` **module-aware** olur — `.streak` için `queries: []`. `LeaderBoardFilterBar`'daki period picker `.streak` seçiliyken **kaldırılmaz**; yerine aynı slot genişliğinde **statik `ALL TIME` çipi** render edilir → layout sıçraması yok. `periodLabel` **backend alanı değildir**, istemci sabitidir.

Salt-okunur, polled, ödülsüz, callout/chat yok (ban-proof).

---

## 4. Rozetler — SEALS

**Yeni rozet sistemi kurulmaz.** Mühürler mevcut `Achievement` katmanına `AchievementCategory.streak` (renk `F97316`, `flame.fill`) olarak girer → `AchievementsViewModel.recompute` + `AchievementCelebrationOverlay` + `worn.sting` yolu aynen kullanılır. Sunucu kanıtı, istemci yalnız sunar.

**Tüm TME kutlamaları `ctaRoute: nil` ile gelir (BLOKE-1).** `AchievementCTA` enum'una v1'de dokunulmaz.

**12 mühür:**

| Seal | Kanıt (sunucu alanı) | Doktrin | Milestone |
|---|---|---|---|
| `tme.want` | `willDays >= 1` | §10b taban 1 | – |
| `tme.first_plan` | ilk `planMet` günü | §11 günlük görev | – |
| `tme.twice` | bir günde `sittingsQualified >= 2` (**nitelikli**, ≥750 sn) | §3 günde 2× | – |
| `tme.friday` | `weekdayUtc(dayKeyUtc) === 5` penceresinde plan tamam | §3 cuma 3× *(yaklaşım — H5)* | – |
| `tme.extra_seven` | 7 farklı günde `extras >= 1` | Kural 3 memnuniyet | – |
| `tme.week_unbroken` | 7 ardışık gün: `planMet` **ve** `extras >= extraTarget` | §3 haftalık gelişim *(sayısal 21 iddiası düşürüldü — G6, bkz. S10)* | ✔ |
| **`tme.nine`** | bir günde **`sittingsQualified == 9` VE `planMet`** (H2) | §3 "günün dokuz seansı" — ≥112,5 dk meşgul süre | ✔ |
| **`tme.gathering`** | **`gatheredHeld == true`** — toplama oturuşu **≥750 sn sürmüş** (H7) | §3/§2 "tek seferde topla" — varış | ✔ |
| `tme.debt_cleared` | `debt`, ≥1 tam plan iken 0'a döndü | §5 borç borçtur | ✔ |
| `tme.hundred` | `crestLifetime >= 100` | §2 tek-sefer ölçüsü | ✔ |
| `tme.return` | kırılmadan sonra 7 ardışık `planMet` | §10 laser focus AGAIN | ✔ |
| `tme.eternity` | Lig 9 | nirvana | ✔ |

**`tme.nine` ve `tme.gathering` bir günde birlikte basılamaz:** dokuz nitelikli oturuş, günün tamamının tek oturuşta karşılanmasıyla bağdaşmaz (`sessionsToday >= 2` iken). F5'in "aynı davranış iki mührü tetikliyor" çelişkisi kapalı kalır.

**`gatheredHeld` neden `gathered`'dan ayrı:** `gathered` H1'in **plan kapısıdır** — hacmi tek oturuşta karşılayan gün MET olmalıdır, tek tıkla bile olsa (monotonluk). Ama **mühür bir onurdur**: `tme.gathering` yalnız toplama oturuşu gerçekten ≥750 sn **sürdüyse** basılır. Sermayeli oyuncunun tek tıkı planı kapatır, mührü kazandırmaz.

**Mühür ≠ para.** Otomatik basılır, **claim yoktur**, Gold/P1X/HXP/item vermez. Ödül = zihinsel seviyenin kendisi. TME hiçbir para akışına bağlanmadığı için borç/lig hiçbir satın alma yüzeyine dokunamaz.

**İki rozet dili net ayrılır:**
- `StreakBadgeT1…T7` (`StreakBadge.swift`) = **PRESENCE SEAL** — yalnız `StreakHubView`/Presence bağlamında. **Dokunulmaz.**
- **MIND LEAGUE CREST** = 9 varyant, `Shape` ile **çizilir** (`ThronePlinth: Shape` emsali, `VIPStatusView.swift:518` — doğrulandı). Raster asset üretilmez.

**İlk açılışta mühür spam'i yok:** ilk `getTmeHome` mühürleri **sessiz seed** eder (`HighwayPassViewModel.checkTierUp` deseni, `:73-79` — doğrulandı), kutlama yalnız o andan sonrakiler için.

---

## 5. Borç sistemi

### Yazılma — gizli değil, önceden ilan edilmiş
Günün planı pencere açılışında **tam sayıyla görünür**. Gün kapanışında (`rollTmeDays` veya agrega telafi) eksik kalan her hareket 1 borç: `debt += max(0, planVolume − movements)`. `TmeDay.debtWritten` kalıcı iz.

**Şekil-kırığı gün borç yazmaz** (§2.3): hacim tamsa yapılmamış iş yoktur. Zincir yine de kırılır. İki defter ayrıdır.

Doktrin §10b der ki *"borç yazmak da bir harekettir"* — bu, ledger'ın **dilinde** onurlandırılır, kilit olarak değil:
> `DEBT WRITTEN · 6` — `"This is movement. It is not quitting."`

Borç yazılan gün hücresi ledger'da **1** (muted) gösterir, asla 0.

### Ödeme — yalnız hareket, TEK TRANSACTION, SABİT KİLİT SIRASI (ORTA-4)

Fazlalık asla boşa gitmez, sıra sabit (§5 "borcu günlere bölersin, üstüne yaparsın"):
```
gelen MOVEMENT (volume) →  1) bugünün PLAN'ı  →  2) DEBT  →  3) EXTRA
```

**v2'nin hatası:** *"Overflow `tickTme` içinde AYNI ATOMİK UPDATE'te borcu yakar"* — `debt` `TmeState`'te, atomik UPDATE ise `TmeDay`'de. **Tek UPDATE iki tabloya yazamaz**; iddia yazıldığı gibi uygulanamazdı. Ayrıca overflow'un yarışsız türetimi tanımsızdı → iki eşzamanlı tick çift ödeme yapabilirdi.

**v3'ün uygulanabilir hâli — tek transaction, beş ifade, sabit kilit sırası:**

```
BEGIN
 (1) SELECT "debt","streakDays","crestRun","crestLifetime","league","peakLeague","sessionTarget"
       FROM "TmeState" WHERE "userId" = $u FOR UPDATE;          -- KİLİT HER ZAMAN ÖNCE TmeState
 (2) UPDATE "TmeDay" SET ... RETURNING ...                       -- hareket + oturuş + crest (§10 SQL)
 (3) türetim (yarışsız, çünkü (1) satır kilidini tutuyor):
       overflowTotal  = max(0, movements_new − planVolume)
       targetDebtPaid = min(state.debt + day.debtPaid, overflowTotal)
       deltaDebt      = targetDebtPaid − day.debtPaid            -- daima >= 0 (monoton)
       targetExtras   = overflowTotal − targetDebtPaid
     UPDATE "TmeDay" SET "debtPaid" = $targetDebtPaid, "extras" = $targetExtras
       WHERE "userId"=$u AND "dayKeyUtc"=$d AND "debtPaid" <= $targetDebtPaid;
 (4) UPDATE "TmeDay" SET "planMet" = true
       WHERE "userId"=$u AND "dayKeyUtc"=$d AND "planMet" = false
         AND "movements" >= "planVolume"
         AND ("sittingsQualified" >= "sessionsToday" OR "gathered" = true);   -- H1 KAPISI
 (5) UPDATE "TmeState" SET
       "debt"          = GREATEST(0, "debt" − $deltaDebt),
       "crestRun"      = GREATEST("crestRun", $crestDay),
       "crestLifetime" = GREATEST("crestLifetime", $crestDay),
       "mindScore"     = $mindScore,          -- (5)'in girdileriyle uygulama tarafında hesaplanır
       "league"        = GREATEST("league", $leagueFromScore),   -- TERFİ anında; düşüş asla burada
       "peakLeague"    = GREATEST("peakLeague", $leagueFromScore)
       WHERE "userId" = $u;
COMMIT
```

- **Kilit sırası her yerde `TmeState` → `TmeDay`** (deadlock imkânsız). Emsal doğrulandı: `FOR UPDATE` `user.item.service.ts:337`, `memoryCore.service.ts:50`.
- `targetDebtPaid` **monoton türetilmiştir** (mutlak hedef, artımsal değil) ve (3)'ün `WHERE "debtPaid" <= $targetDebtPaid` guard'ı geç gelen bir tick'in geri sarmasını engeller → **çift ödeme imkânsız**.
- `league` burada **yalnız yükselir** (`GREATEST`). Düşüş **yalnız roll'da**, roll başına 1 kademe (ORTA-5).
- **Dürüst sıcak yol bütçesi (R3 güncellendi):** roll+ensure füzyonu (1 round-trip) + bu transaction (5 ifade). "Tek round-trip" iddiası **yalnız roll+ensure için** geçerlidir; `tickTme`'nin tamamı için değildir. LFA yolu asla beklemez (`void`, hata yutulur).

**Kalıcı, ekranda yazılı yasa** (aynı zamanda reviewer'a verilecek cevap):
> **`DEBT IS PAID IN MOVEMENT ONLY. IT CANNOT BE BOUGHT.`**

Gold, P1X, item, reklam, VIP, Highway Pass premium, IAP — **hiçbiri borca dokunmaz**. Streak freeze / repair / revive **yoktur** (kalıcı yasak). **FAİZ YOK, bileşik ceza yok, artan çarpan yok.** Borç hiçbir ekranı, ödülü, drop'u, satın almayı **kilitlemez** — yalnız `mindScore`'u düşürür.

### İmkânsızlık eşiğinin önceden hissettirilmesi (§5, §10c)

**Uyku MEKANİZE EDİLMEZ.** Doktrinin önsezi talebi **hesaplanabilir gelecek** ile karşılanır:

| Kademe | Koşul | Yüzey |
|---|---|---|
| `CLEAR` | `debt == 0` | borç paneli hiç render olmaz |
| `PRESSED` | `debt >= 3 × planVolume` | borç çipi + `askLine` borca döner |
| `THRESHOLD` | `debt >= 9 × planVolume` | `THE THRESHOLD IS REAL` + tam aritmetik: `AT YOUR PACE (7d): 47 DAYS TO CLEAR` |

- Borca **tavan konmaz** (doktrin: borç affedilmez, eşik gerçektir) — ama borç **hiçbir şeyi elinden almaz**.
- `m > 140` olduğunda etiket doktrinin kendi sayısına döner: `140 DAYS WAS HIS NUMBER. YOURS IS <m>.`
- **İkinci borcu yazmadan ÖNCE uyarı** (§5): borç taşırken plan hâlâ açıkken şerit `WRITING A SECOND DEBT` gösterir — tam sayıyla, kapatılabilir, oyunu bloklamaz.
- Uyku pasajı **v1'de hiç gösterilmez**, hiçbir şerh de yazılmaz (F7). Karar S1'de.
- Oyun hiçbir yerde belirli bir saatte oynamayı gerektirmez; gece penceresinde bildirim planlanmaz.

---

## 6. DURUŞ — KAPANMADI, ERTELENDİ (H4)

**v1'de duruş ölçülmez. Hiçbir mekaniği, alanı, mührü, ligi, endpoint'i yoktur.**

**Bu bir kapanış değildir.** Doktrin §11 madde 2 açıkça *"POZİSYONDA BEKLEME… ve bu SAYILIR"* diyerek bir tasarım talep ediyor. O tasarım üretilmedi; **ertelendi**. Bu bölüm, cevap gelene kadar açık kalır.

### v2'nin gerekçesi düzeltildi

v2 iki ayrı denemeyi tek kaba koyup *"yalan ölçüm, hiç ölçmemekten kötüdür"* diyerek ikisini birden sildi. **Bu gerekçe yalnız birinci deneme için doğruydu.**

1. **Pasif zaman damgasından türetme** — açık `ActiveMission` / `LISTED` `ExchangeOrder` aralıklarının birleşimi. **Bu gerçekten yalan ölçüyordu** ve kodla çürütüldü: `ExchangeOrder`'da ne expiry ne `cancelledAt` var (`schema.prisma:2196-2211` — bu turda yeniden doğrulandı: yalnız `[status]`, `[sellerId]`, `[itemId,status]` indeksleri) → bir satılmamış ilan **günde 86.400 sn duruş** üretirdi. Oyuncu bir item listeler, uygulamayı bir daha açmaz, her gün zihinsel seviyesi büyür. Bu, tasarımın düzeltmeye çalıştığı yalanın (`currentStreak` uygulamayı açmakla artıyor) **daha kötüsüdür**. **Reddi doğrudur ve kalıcıdır.**

2. **Attestation** (açık maruziyet altında, ≥12,5 dk aralıklarla 9 dokunuş). **Bu YALAN ÖLÇMÜYORDU** — kanıtlanmış huzuru ölçüyordu ve §10b'nin *"orada sordukları 1 soru hareketin kralıdır"* cümlesinin birebir gövdesiydi. Reddi bir **ürün riski** kararıydı: desen, "112,5 dk boyunca 9 kez dokun" ekranına benziyor. **v2 bunu "yalan ölçüm" diye etiketleyerek yanlış bir gerekçe yazdı; o etiket geri alınmıştır.**

**Kayda geçen dürüst cümle:** *attestation yalan söylemiyordu; onu ürün riski kararıyla çıkardık.*

### Cevap gelene kadar

**Cevap gelene kadar v1 duruşu ölçmez.** Bu bir varsayılan tercih değil, bir bekleme hâlidir. Aşağıdaki şıklar tasarım seçenekleridir; **hiçbiri The Reader'ın ağzından yazılmamıştır**.

| Şık | Açılan mekanik | Maliyet |
|---|---|---|
| **A — attestation** | Attestation HOLD geri gelir, **açık ve kayıtlı bir üç-lens geri alması** olarak. Tam spesifikasyon aşağıda hazır | +1 endpoint, +3 alan, +3 test, +1 iOS akışı |
| **B — foreground presence** | Oturum/heartbeat pencereleriyle kesişimli duruş. **Bugün böyle bir sinyal yok** → önce güvenilir bir foreground-presence kaynağı inşa edilmeli (pil ve review maliyeti ayrıca değerlendirilir) | Yeni altyapı; FAZ 2'den erken olamaz |
| **C — ölçülmez** | v1 aynen kalır. Lig 3 `THE DIVIDING` kalır; `tme.stand`/`tme.unmoved` hiç doğmaz | Sıfır |
| **D — başka bir gövde** | Tasarlanır | — |

**A şıkkının hazır tam spesifikasyonu** (cevap A ise maliyet küçük — bekletiliyor):
- `POST /tme/hold`, gövdesiz, sunucu saatiyle damgalanır.
- Nitelikli HOLD: bir öncekinden **≥750 sn** sonra. Günde **9'uncuya kadar** kabul; **10. HOLD reddedilir** (`409 HOLD_SATURATED`) → farmlanamaz.
- **Hiçbir bildirim/hatırlatıcı planlanmaz.** Uygulamanın önplanda tutulması **şart değildir** (pil maliyeti sıfır).
- Buton etiketi bir claim fiili değil, **sorunun kendisidir**: `HOW DO YOU KEEP STANDING?`
- HOLD **hiçbir satın alma yüzeyiyle aynı ekranda görünmez**.
- Duruş günü streak'i **tutar mı, ilerletir mi** → S6.

**Erteleme süresince kapanmayan boşluk (kayıt):** BROKEN gününde `willDays` yalnız `movements >= 1` ile artar; **hiç hareket edemeyen gün oyuncuya hiçbir şey vermez**. `DEBT WRITTEN · 6 — "This is movement. It is not quitting."` satırı bu boşluğu kısmen kapatır. **O satır kaldırılamaz** — duruş yokken tek dürüst tanıma odur.

İlgili sorular: **S5**, **S6**, **S8**.

---

## 7. Taban 1'in görünür hâli

Kesin ayrım (Kural 2 + §10b): **duruş sayıları 1'de tabanlanır; bugünün ham sayımı gerçeği söyler.**

| Nicelik | 0 gösterilir mi | Neden |
|---|---|---|
| `mindScore`, `streakDays`, `league` | **HAYIR — taban 1** | Momentum sıfırlanır ama skor 1'dir; 0 vazgeçmektir |
| `willDays` | **monoton, ASLA azalmaz**, `@default(1)` | "istemek sıfırlanamaz" |
| `movements`, `crest`, `debt`, `extras`, `sittingsQualified` | **EVET, gerçek değer — ama 0'da satır HİÇ RENDER EDİLMEZ** | Hareket sayıcısıdır, yalan söyleyemez; ama 0 glifi basılmaz (F8) |

**Tek geçit:** `TrueMind.floor1(_:)` — TRUE MIND yüzeylerinde basılan her *duruş* sayısı bu formatterden geçer; ham yazım yasak (tek lint edilebilir nokta).

Günün işi **kalan** olarak yazılır, böylece 0 glifi hiç doğmaz:
```
18 TO GO   ·   THE DAY IS OPEN
```
Oturuş pip'leri **başından itibaren** görünür (H1'in kapısı sürpriz olmasın diye):
```
○ ○        →  ● ○        →  ● ●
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

| Durum | Koşul | askLine |
|---|---|---|
| slipping | `leagueSlipping` | `HOW DO YOU HOLD THE LINE?` |
| debt | `debt > 0` | `HOW DO YOU PAY 12?` |
| plan | `movements < planVolume` | `HOW DO YOU FINISH 4 MORE?` |
| **shape** (v3, H1) | hacim tam, `sittingsQualified < sessionsToday` ve `!gathered` | **`HOW DO YOU SIT WITH IT AGAIN?`** |
| extra | plan tamam, `extras < extraTarget` | `HOW DO YOU GIVE ONE MORE?` |
| crest | plan + ekstra tamam | `HOW DO YOU GATHER IT IN ONE?` |

**Öncelik ACIYA göredir, kolaylığa göre değil** (Kural 1 "track the pain"): `slipping > debt > plan > shape > extra > crest`.

`shape` satırı `AGAIN` kelimesini hak eder çünkü **soru yeniden sorulmaktadır** (F11'in kuralı): iş bitti, disiplin bitmedi — bir kez daha otur.

"Hepsi tamam" satırı **yoktur** (F12) — son satır bir kutlama değil, bir sonraki zorluğun sorusudur (§2 varış noktası).

### `AGAIN` = tekrar sor
`AGAIN` yalnız **sorunun yeniden sorulduğu** yerlerde kullanılır: askLine'ı yeniden sorma (`shape`), düşüş ekranı, başarısızlık sonrası ATTACK. **Pull-to-refresh nötr kalır** (F11). Düşüş ekranının başlığı ürünün adıdır — slogan olarak değil, **yöntem** olarak:
```
LASER FOCUS. AGAIN.
You asked once. Ask again.
```

### `ATTACK` = tek birincil CTA — ve `AchievementCTA` ile KARIŞTIRILMAZ (BLOKE-1)

Hub'ın birincil butonu her zaman `ATTACK`; rotasını sunucu verir (`ctaRoute`/`ctaLabel` alanları `GET /tme/home` yanıtında).

**v2'nin hatası (G9e):** v2 bu sunucu alanını iOS'un `AchievementCTA` enum'uyla aynı şey sandı ve *"TME yeni bir case ekler (`case trueMindHub`)"* dedi. **Bunlar iki farklı CTA'dır** ve enum'a case eklemek derlemeyi kırar:

> Doğrulandı — `MainTabView.swift`'te **iki adet default'suz exhaustive switch** var (`:438-440` ve `:443-445`, ikisi de `.onReceive(.achievementCTA)` gövdesinde):
> ```swift
> switch route {
> case .orderHub: router.pushOrderHub()
> }
> ```
> `enum AchievementCTA { case orderHub }` (`AchievementCelebrationOverlay.swift:27-29`) tek case'lidir. Yeni case → **her iki switch "switch must be exhaustive" verir** → build kırılır. Bu, v2'nin "MainTabView DEĞİŞMEZ" (FIX-6) sözüyle ve doğrulama adımı 12'nin "bit-birebir aynı" kriteriyle doğrudan çelişiyordu.

**v3 kararı:**
1. **`AchievementCTA` enum'una DOKUNULMAZ.** Tüm TME kutlamaları (`mühür`, `lig terfisi`, `THE FALL`, `nirvana`) `ctaRoute: nil` ile post edilir → CONTINUE aynen davranır, `MainTabView.swift` **hiç değişmez**, sıfır regresyon, sıfır dosya.
2. **Hub'ın `ATTACK` rotası ayrı bir yol izler:** sunucudan gelen `ctaRoute` **string'i**, `TrueMindHubView`'in kendi iç enum'una (`TrueMindAttackRoute`) eşlenir ve doğrudan `MainFlowRouter`'ın **mevcut** push'ları çağrılır (`pushLFAPlay()`, `pushTerminalCaravan()`, `pushTrade()` — hepsi doğrulandı: `MainFlowRouter.swift` `case lfaPlay`, `case terminalCaravan`, `case trade`). **Tanınmayan string → buton `ATTACK` kalır ve LFA Play'e gider** (güvenli varsayılan, asla crash yok). Bu yol `AchievementCTA`'ya, `MainTabView`'a ve `.achievementCTA` bildirimine **hiç uğramaz**.
3. **FAZ 2 için hazır reçete (uygulanmadı, ek A):** kutlama CONTINUE'sunun Hub'a varması istenirse `AchievementCTA`'ya `case trueMindHub` eklenir **ve aynı commit'te iki switch'e de** `case .trueMindHub: router.pushTrueMind()` satırı yazılır; "MainTabView değişmez" ifadesi "MainTabView'ın **rozet/PULSE kaynağı** değişmez" olarak daraltılır; doğrulama 12 buna göre yeniden yazılır.

### `namingLine` — deneyimden SONRA isimlendirir
*"Metin öğretmez, yaşananı tanımlar."* Sunucu o günün olaylarından seçer, **günde en fazla 1**, asla önceden gösterilmez:
- ilk borç sonrası → `"A debt is a debt."`
- ilk kırılma sonrası → `"Momentum resets. Wanting does not."`
- **ilk şekil-kırığı sonrası (v3)** → `"The work was done. The day was not."`
- ilk `tme.gathering` sonrası → `"You divided it into nine. Now you gather it in one."`
- ilk `tme.nine` sonrası → `"Nine sittings. The gaps taught you to recover."`

### Motivasyon dili YASAK
"You can do it", "Great job", ünlem işareti yok. Yalnız **soru, sayı ve gerçek**.

### Küçük feedback — kanonik dil
Rep sayıldı / plan doldu / borç ödendi → `NotificationCenter.default.post(name: .realizePop, object: RealizePayload(...))`. **Bu bir modifier değildir** (G9d; doğrulandı: `PnLCelebrationOverlay.swift:33` `Notification.Name("realizePop")`, `:188` `struct RealizePayload`, `:363` `onReceive`). Yeni pop motoru **yok**.

### Nirvana mührü — nereye kazınır (DÜŞÜK-7 ile maliyetlendirildi)
Birebir metin, tek karakteri değişmez:
> `Infinite Time balanced with intentional momentum makes The Mind a devised illuminator in any realm, of eternity witness.`

1. **Asıl kazıma yeri: DEEDS MONUMENT** (`CharacterHeroCard.swift:516` — `private struct DeedsMonument: View`, doğrulandı; `deeds: [Deed]`, `accent`, `isEarned` alır ve `:263`'te `chronicle` ile çağrılır). Lig 9 → `peakLeague = 9` → plinth'in **taban yazıtı** kalıcı açılır.
2. **Veri yolu — yeni observation YOK (DÜŞÜK-7'nin maliyetini düşüren karar):** `CharacterHeroCard`'a `TrueMindViewModel` bağlanmaz. `TrueMindViewModel` lig değişiminde `UserDefaults.standard.set(peakLeague, forKey: "tme.peakLeague")` yazar; `chronicle` computed var'ı bunu **senkron okur**. **Bu, aynı dosyada zaten uygulanan emsalin birebir aynısıdır** (doğrulandı: `let combo = UserDefaults.standard.integer(forKey: "lfaPeakCombo")` → `Deed(key: "combo", …)`). Sıfır yeni reaktif kaynak, sıfır AttributeGraph riski.
3. Kazınan iki şey: `Deed(key: "mind", icon: "brain.head.profile", value: <lig adı>, label: "PEAK MIND", raw: peakLeague)` bandı (peakLeague ≥ 2 iken) **ve** `peakLeague == 9` iken plinth taban yazıtı (`DeedsMonument`'a opsiyonel `inscription: String?` parametresi eklenir — tek `Text`, mevcut `monumentColor` ile).
4. Tören: tek seferlik `.achievementUnlocked`, `isMilestone: true`, `headerLabel: "◇  NIRVANA  ◇"`, `title: "ETERNITY WITNESS"`, `description` = mühür birebir, `worn.sting`, **`ctaRoute: nil`**.
5. **Kazanılmadan gösterilmez.** Kilitli lig 9 satırı yalnız `— · SEALED` yazar.

### Mevcut yalanların düzeltilmesi (kopya, mekanik değil)
- `StreakHubView` başlığı `STREAK PROTOCOL` → **`PRESENCE`**; `howToCard` → *"Days you showed up."*
- `StreakTutorialSheet` "One chain a day…" satırı gerçek backend davranışına göre düzeltilir.
- `CharacterHeroCard` `statPill` etiketi `DAYS` → `PRESENCE` (doğrulandı: `:236`).
- `chainsAndBonusRow` LFA sayısını dürüstçe `CHAIN MULTIPLIER ×N` etiketler.
- `LeaderBoardFilterModel.swift` `case streak = "Streak"` → **`case streak = "Mind League"`** (FIX-1a; `slug` ayrı property olduğu için API kırılmaz — doğrulandı).

**Kabul edilen gerilim (kayıt, fix değil):** `currentStreak` PRESENCE olarak yeniden adlandırılsa da hâlâ LFA combo çarpanını besliyor. LFA donuk olduğu için v1'de çözülemez; PRESENCE hiçbir yerde zihinsel seviye ya da eğitim başarısı gibi sunulmaz, yalnız "geldin" der.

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
| **`AchievementCelebrationOverlay` + `.achievementUnlocked`** | Tüm TME törenleri | Yeni host YOK, **yeni CTA case YOK** (BLOKE-1) |
| **`.realizePop` / `RealizePayload`** | Küçük feedback | Kanonik dil, yeni motor YOK |
| **`RecordsLedger` / `AchievementsViewModel` / `AchievementCategory.streak`** | Mühür rafı | `recompute` genişletilir (12 mühür) |
| **`ThronePlinth: Shape`** (`VIPStatusView.swift:518`) | Lig crest'i emsali | Yeniden kullanılır |
| **`DeedsMonument`** (`CharacterHeroCard.swift:516`) | `peakLeague` + nirvana mührü | 1 `Deed` bandı + opsiyonel `inscription` (DÜŞÜK-7) |
| **`UserDefaults "lfaPeakCombo"` okuma deseni** | `tme.peakLeague` veri yolu | Desen kopyalanır — yeni observation yok |
| **VIP `lifetimePoints`** deseni | `peakLeague` "asla düşmez" | Desen kopyalanır |
| **Daily Return 3-katmanlı idempotency** | Rollover güvenliği | Desen kopyalanır |
| **`extractPeriodFromQuery`** (`leaderboard.service.ts:511`) | `periodType` ayıklama | TME handler'ı **çağırır ve sonucu atar** (DÜŞÜK-10) |
| **MainTabView `streakAtRisk` "!" yuvası** | — | **DEĞİŞMEZ** (FIX-6 → FAZ 2) |
| **PULSE** | — | **Yeni key YOK.** `PulseLedger.refresh()`'e yalnız `TrueMindViewModel.shared.fetchIfStale()` eklenir |
| **Feature flag çift-karanlık** | Açılış | `TME_ENABLED` → `PHASE_FLAG_SEED` (doğrulandı: `feature-flag.service.ts:31-41`, 8 kayıt) |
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
  dayAnchorHourUtc  Int?                    // ilk hareket + 12 sa, DEĞİŞMEZ (FIX-4 / DÜŞÜK-9)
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
  sittingStartedAt  DateTime?                // H2 — AÇIK oturuşun ilk hareketi
  sittingVolume     Int       @default(0)    // AÇIK oturuşun HACMİ (v3 birim ayrımı)
  sittingSteps      Int       @default(0)    // AÇIK oturuşun KARAR sayısı (v3)
  sittingQualified  Boolean   @default(false) // AÇIK oturuş zaten sayıldı mı (H2)
  sittingsQualified Int       @default(0)    // nitelikli oturuş sayısı
  crestDay          Int       @default(0)    // gün içi en büyük oturuş — KARAR
  crestVolumeDay    Int       @default(0)    // gün içi en büyük oturuş — HACİM (v3)
  gathered          Boolean   @default(false) // crestVolumeDay >= planVolume (H1 istisnası)
  gatheredHeld      Boolean   @default(false) // toplama oturuşu >= 750 sn sürdü (H7 mühür şartı)
  planMet           Boolean   @default(false)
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

`peakStreakDays` **yoktur** (G9c). v2'nin `sittingCount` alanı **`sittingVolume` + `sittingSteps`** olarak ikiye ayrılmıştır (§0.1).

### Gün penceresi ve çapa (FIX-4 + N3 + H5 + DÜŞÜK-9)

```
dayAnchorHourUtc = (utcHour(ilk MOVEMENT) + 12) % 24        // bir kez yazılır, DEĞİŞMEZ, ayarlanamaz
pencere          = [dayKeyUtc, dayKeyUtc + 24 sa)
sessionsToday    = weekdayUtc(dayKeyUtc) === 5 ? 3 : 2      // YAKLAŞIM (H5), garanti değil
nextRollAt       = dayKeyUtc + 24 sa                        // MATERYALİZE, her roll'da yeniden yazılır
```

**Cuma (H5):** `weekdayUtc(dayKeyUtc) === 5` bir **yaklaşımdır**. Sistem yerel saati bilmez; pencerenin yerel cuma gecesini içermesi **garanti edilmez** (UTC+13 karşı-örneği §2.2'de). "pinlendi / içerir" dili geri alınmıştır. S7(b).

**Çapanın kabul edilmiş sınırı (DÜŞÜK-9) — düzeltme yolu AÇILMADI:**
- Oyuncunun **ilk** hareketi atipik bir saatteyse (uykusuz 03:00), çapa kalıcı olarak oraya oturur ve FIX-4'ün amacı (gün sınırının seans ortasında kapanmaması) o oyuncu için sağlanmaz. **Bu sınır kabul edilmiştir.** Yeniden-çapalama eklenmedi: çapayı hareket ettirmek pencere sınırlarını kaydırır, borç muhasebesini geriye dönük belirsizleştirir ve **ikinci bir merhamet valfi** açar. Doktrin buna izin vermez. S7(c) ile The Reader'a taşındı.
- **İlk pencere yapı gereği ~12 saattir:** çapa `ilkHareket + 12 sa` olduğundan, ilk hareketi içeren pencere `ilkHareket − 12 sa`'te açılmıştır ve `ilkHareket + 12 sa`'te kapanır. **Borç muhasebesi bunu bilir ve oran uygulamaz** — ilk günün `planVolume`'u da tam `sessionsToday × sessionTarget`'tır (yeni oyuncuda 2). Prorasyon = merhamet valfi; yok. Senaryo T17b.

**Oturuş açıkken erteleme:** roll anında `now − lastMovementAt <= 750 sn` ise roll **ertelenir**, `nextRollAt += 15 dk`, **sert tavan çapa+4 sa**. Erteleme bir dayKey'i **atlayamaz**: kapanan pencere her zaman `currentDayKeyUtc`'dir; kapanıştan sonra bir sonraki `dayKeyUtc` **çapadan** hesaplanır, saatten değil → en fazla bir pencere kısalır, hiçbiri atlanmaz (T17).

### ATLANAN PENCERELERİN TELAFİSİ — CATCH-UP (BLOKE-3, v3'te tanımlandı)

**Sorun (v2'de tanımsızdı):** `rollUserIfDue` fire-and-forget LFA socket yolunda çalışıyor ve T17 "hiçbir dayKey atlanmaz" diyordu. 180 gün uzak kalmış bir oyuncu döndüğünde bu, ilk hareketinde 180 `TmeDay` satırı + 180 borç yazımı + 180 lig kaydırması demekti — sıcak yolda saniyelerce süren bir promise. Cron tarafı ise pas başına tek pencere kapatsaydı 180 gün için ~45 saat gecikme olurdu. İki uç da kabul edilemez.

**v3 kuralı — iki dal, ikisi de O(1) sınırlı:**

```
missed = kapanması gereken pencere sayısı  (nextRollAt'ten now'a, çapa aritmetiğiyle)

missed <= 3   →  SIRALI ROLL: her pencere normal yolla kapanır, TmeDay satırları materyalize
missed >  3   →  AGREGA TELAFİ: TEK transaction, TEK yazım, ARA SATIR YOK
```

**Agrega telafi gövdesi (tek transaction, sabit kilit sırası `TmeState` → `TmeDay`):**
1. **Açık `TmeDay` normal kapanır** (gerçek verisi olan tek gündür): kendi `planMet` değerlendirmesi, kendi borcu, `closedAt` damgası.
2. Kalan `n = missed − 1` pencere **hiç materyalize edilmez**. Borçları O(1) aritmetikle hesaplanır:
   ```
   fridays   = countFridayWindows(firstAbsentDayKeyUtc, n)
             = floor( (n + ((5 − weekdayUtc(firstAbsentDayKeyUtc)) mod 7)) / 7 )
   debtAdded = sessionTarget × (2 × n + fridays)      // sessionTarget donuk: kaçırılan gün onu artırmaz
   ```
   Cuma sayımı **tam**, döngüsüz. `sessionTarget` kaçırılan günlerde değişmediği için tek çarpan yeterlidir.
3. Tek `TmeState` UPDATE: `debt += debtAdded`, `streakDays = 1`, `crestRun = 0`, `leagueSlipping = true`, `mindScore` yeniden hesap, `currentDayKeyUtc` = **şu anı içeren** pencere, `nextRollAt` = o pencerenin sonu, `lastRollDayUtc` = o pencerenin anahtarı. `willDays`, `sessionTarget`, `extraTarget`, `crestLifetime`, `peakLeague` **dokunulmaz**.
4. **Lig: toplu düşüş YOK.** Agrega telafi ligi **en fazla bir kademe** indirir; kalan mesafe sonraki roll'larda **roll başına bir kademe yürünerek** kapanır ve her adım FORECAST LINE'da önceden görünür. "Uyarısız / sürprizli düşüş yok" yasası (§3, §12 madde 19) agrega yolda da geçerlidir.

**Borç tavanı yoktur** (değişmez): telafi borcu tam hesaplanır. Sınırlanan şey **iş miktarıdır, ceza değil** — 180 pencere de 1800 pencere de aynı tek yazımla kapanır.

**Sıcak yol korunur:** `tickTme` içindeki `rollUserIfDue` en fazla `max(3 sıralı roll, 1 agrega transaction)` iş yapar; `n`'e bağlı hiçbir döngü yoktur. Arka plan kuyruğu **gerekmez** (yeni altyapı yok). Cron aynı fonksiyonu çağırır.

**Materyalizasyon yasası (T17'nin iddiası daraltıldı):** *"hiçbir dayKey atlanmaz"* yalnız **aktif oyuncu** için geçerlidir (`missed <= 3`). Atlanan dönem için `TmeDay` materyalizasyonu **zorunlu değildir**.

**Ledger yalan söylemez:** `GET /tme/history?days=30` ardışık `dayKeyUtc`'ler arasındaki boşlukları **ABSENT** hücresi olarak türetir (muted, `1` gösterir — taban 1, asla 0, asla boş). Oyuncu kaçırdığı günleri görür; sistem onları uydurmaz.

### Servis — `tme.service.ts`

- `rollUserIfDue(userId, now, tx?)` — **her giriş noktasında `ensureTmeDay`'den ÖNCE** ve **aynı round-trip'e füzyonlanmış** (FIX-3; emsal doğrulandı: `quest.service.ts:137-141`). İki dallı catch-up yukarıda.
- `ensureTmeDay(userId, now)` — `createMany skipDuplicates` + `@@unique`; `planVolume` **güncel** `sessionTarget`'tan snapshot
- `tickTme(userId, metric, opts, now)` — fire-and-forget; §5'teki **beş ifadeli tek transaction**
- `computeMind(state, planVolume)` / `resolveLeague(score)` — §2.7 formülü
- `grantSeals(userId, ctx)` — `TmeSealGrant @@unique`
- `getTmeHome(userId, now)` — flag gate, askLine/namingLine/forecast/evidence, lazy-roll güvenlik ağı
- `rollTmeDays(now)` — cron gövdesi, `WHERE "nextRollAt" <= now()`, 500'lük cursor chunk, advisory lock

**Hareket + oturuş + crest — TEK İFADE, YARIŞSIZ (FIX-2 + BLOKE-2 + H2):**

`⟨NEW⟩` aşağıda bir **makro**dur: her geçtiği yere **birebir aynı ifadeyle genişletilir**.
**CTE veya self-JOIN alias KULLANILMAZ** — kilitsiz ikinci bir okuma yarış açar. Postgres'te `SET` sağ tarafındaki tüm kolon referansları **ESKİ satır** değerleridir; aşağıdaki her guard buna göre yazılmıştır.

```
⟨NEW⟩  ≡  ("lastMovementAt" IS NULL OR $now - "lastMovementAt" > interval '750 seconds')
⟨VOL⟩  ≡  (CASE WHEN ⟨NEW⟩ THEN $volume ELSE "sittingVolume" + $volume END)
⟨STP⟩  ≡  (CASE WHEN ⟨NEW⟩ THEN $steps  ELSE "sittingSteps"  + $steps  END)
⟨HELD⟩ ≡  ((NOT ⟨NEW⟩) AND "sittingStartedAt" IS NOT NULL
           AND $now - "sittingStartedAt" >= interval '750 seconds')
```

```sql
UPDATE "TmeDay" SET
  "movements"        = "movements" + $volume,
  "sittingStartedAt" = CASE WHEN ⟨NEW⟩ THEN $now ELSE "sittingStartedAt" END,
  "sittingVolume"    = ⟨VOL⟩,
  "sittingSteps"     = ⟨STP⟩,
  "crestVolumeDay"   = GREATEST("crestVolumeDay", ⟨VOL⟩),
  "crestDay"         = GREATEST("crestDay",       ⟨STP⟩),

  -- H2: nitelikli oturuş = hedefe ulaştı VE >= 750 sn sürdü. Yeni oturuşun İLK
  -- hareketinde ⟨HELD⟩ daima FALSE → boşta-bekleme ile nitelik kazanılamaz.
  "sittingQualified" = CASE
      WHEN ⟨NEW⟩ THEN false
      ELSE "sittingQualified"
           OR (⟨VOL⟩ >= "sessionTargetSnap" AND ⟨HELD⟩)
    END,

  -- BLOKE-2 FIX: guard iki dala ayrıldı. v2'nin tek dallı guard'ı
  -- ("sittingCount" < $target) sessionTargetSnap == 1 iken YENİ oturuşu asla
  -- saymıyordu (ESKİ sayaç zaten 1'di) -> sittingsQualified 1'de kilitleniyordu.
  "sittingsQualified" = "sittingsQualified" + CASE
      WHEN (NOT "sittingQualified")
       AND (⟨VOL⟩ >= "sessionTargetSnap")
       AND ⟨HELD⟩
      THEN 1 ELSE 0 END,

  "gathered"     = "gathered"     OR (⟨VOL⟩ >= "planVolume"),
  "gatheredHeld" = "gatheredHeld" OR (⟨VOL⟩ >= "planVolume" AND ⟨HELD⟩),

  "lastMovementAt" = $now
WHERE "userId" = $u AND "dayKeyUtc" = $d AND "closedAt" IS NULL
RETURNING "movements", "crestDay", "crestVolumeDay", "sittingsQualified",
          "sessionsToday", "gathered", "gatheredHeld",
          "planVolume", "planMet", "debtPaid", "extras";
```

**Guard'ın doğruluğu (`sessionTarget == 1`, BLOKE-2 senaryosu):**

| t (sn) | gap | ⟨NEW⟩ | ⟨VOL⟩ | ⟨HELD⟩ | `sittingQualified` | `sittingsQualified` |
|---|---|---|---|---|---|---|
| 0 | — | **true** (NULL) | 1 | false | false | 0 |
| 750 | 750 | false (`> 750` değil) | 2 | **true** | **true** | **1** |
| 1600 | 850 | **true** | 1 | false | false (reset) | 1 |
| 2350 | 750 | false | 2 | **true** | **true** | **2** |

→ `sessionTarget == 1` iken iki ayrı oturuş **2** verir. v2'nin SQL'i burada **1'de kilitliydi** ve `tme.twice` / `tme.nine` / DIVIDED kanıtı erişilemezdi. Senaryo **T6b**.

`planMet` damgası **ayrı, idempotent** raw UPDATE'tir — §5 adım (4); H1 kapısını (`sittingsQualified >= sessionsToday OR gathered`) içerir. Emsal: `quest.service.ts:154-160` (doğrulandı).

Borç ödemesi ve `extras`: §5 adım (3), **aynı transaction**, sıra **PLAN → DEBT → EXTRA**.

**Geriye dönük `planVolume` düzeltmesi (DÜŞÜK-12):** açık pencerenin `planVolume`'u **yalnız `movements == 0` iken** güncellenebilir. Hareket başladıysa pencere **ilan edilen sayıyla** kapanır; merdiven bir sonraki pencerede yakalar. İlan edilmiş bir sayının gün ortasında yükselmesi karanlık desendir.

### Endpoint'ler (`/tme`, `/quests` gibi mount)

- `GET /tme/home` → `{ available, serverNow, dayKey, dayClosesAt, state, today{movements,planVolume,sittingsQualified,sessionsToday,gathered,extras,extraTarget}, league{index,name,floor,ceil,minDays,slipping,holdNeeded}, debt{amount,tier,daysToClearAtPace}, forecast{days,score,league,delta}, askLine, ctaRoute, ctaLabel, namingLine?, evidence{presenceDays,vigilDays,seasonTier}, seals[] }`
- `GET /tme/history?days=30` → `TmeDay` ızgarası + türetilmiş **ABSENT** hücreleri (BLOKE-3)
- `GET /leaderboards?title=streak` → **mevcut stub doldurulur** (yeni endpoint değil); `extractPeriodFromQuery` çağrılır ve `periodType` **atılır** (DÜŞÜK-10)

**`POST /tme/hold` YOKTUR** (§6 — ertelendi, A şıkkının spesifikasyonu hazır).

**Cron:** `src/jobs/tme-roll.job.ts` — `*/15 * * * *` `{ timezone: 'UTC' }`. `WHERE "nextRollAt" <= now()` + `@@index([nextRollAt])` → indeksli, chunk'lanabilir, çapa-agnostik (N3). **Lazy-roll güvenlik ağı:** `getTmeHome` ve `tickTme` kendi kullanıcısı için roll'u aynı guard'larla dener → cron bir doğruluk bağımlılığı değil, **optimizasyondur**.

**Flag:** `TME_ENABLED` → `PHASE_FLAG_SEED`. Kapalıyken `getTmeHome` → `available:false` ve **`TmeState` satırı yaratılmaz** (retroaktif borç imkânsız); `tickTme` no-op.

### iOS — yeni dosyalar (6)

| Dosya | Ne |
|---|---|
| `CryptoHighway/Model/TrueMindHome.swift` | DTO'lar + `enum TrueMindAttackRoute` (string→route eşlemesi, **`AchievementCTA` DEĞİL**) |
| `CryptoHighway/Service/BackendService/TrueMindService.swift` | `QuestService` aynası |
| `CryptoHighway/ViewModel/TrueMindViewModel.swift` | `.shared`, `fetchIfStale()` 60 sn, event-driven (`.gameActionPerformed`, `.positionClosed`); `detectLeagueChange` (`@AppStorage("tme.seenLeague")` sessiz seed), `detectSeals` (per-seal tek-atış guard), **`UserDefaults "tme.peakLeague"` yazımı** (DÜŞÜK-7). **Polling yok, scenePhase yok, timer yok** |
| `CryptoHighway/NewComponents/Activity/TrueMindCard.swift` | **Tek yeni Activity yüzeyi**, self-gating |
| `CryptoHighway/View/Main/TrueMind/TrueMindHubView.swift` | Hub: hero (crest + mindScore) · TODAY (oturuş pip / plan / askLine / ATTACK) · FORECAST LINE · DEBT · LADDER (9 kademe + `minDays`) · SEALS · `HOW THIS IS COUNTED` |
| `CryptoHighway/Components/TrueMind/MindLeagueCrest.swift` | 9 varyant `Shape`; konfigürasyon lig index'inden **her karede türetilir** (Canvas stateless kuralı) |

**Yerleşim** (doğrulandı, `ActivityView.swift:83-110`):
```
CharacterHeroCard()                              // :83  kimlik
TrueMindCard()        .padding(.top, 20)         // ← YENİ
ActivitySectionLabel("EQUIPMENT")                // top 28
LFAEquipmentSection() / LFABadgeSection()
if showExtraModules { ActivityExtrasPnlCard() }  // :99-101  (G9f)
ActivitySectionLabel("LASER FOCUS AGAIN")
InstantComboView()                               // LFA kalbi — DOKUNULMAZ
```

`TrueMindCard` içeriği (tek panel, tek tap → Hub): lig crest + adı · `mindScore` · **oturuş pip'leri** · `movements / planVolume` (kalan olarak) · borç çipi (yalnız `debt>0`) · `askLine` · `WILL · N`. **`peakLeague` YOK** (F13).

**Değişen dosyalar (kopya/kablo):** `QuestStripView.swift`, `StreakHubView.swift`, `StreakTutorialSheet.swift`, `CharacterHeroCard.swift`, `PulseLedger.swift` (yalnız refresh çağrısı), `AchievementsViewModel.swift`, `ActivityView.swift`, `LeaderBoardFilterModel.swift`, `LeaderBoardQueries.swift`, `LeaderBoardFilterBar.swift`, `MainFlowRouter.swift`, `CryptoHighway/Components/MainTab/SideMenuView.swift` (N7a).

**`MainTabView.swift` DEĞİŞMEZ** (FIX-6) **ve `AchievementCelebrationOverlay.swift` DEĞİŞMEZ** (BLOKE-1) — v2'nin listesinde olan bu ikinci dosya v3'te listeden **çıkarılmıştır**.

### İdempotency tablosu

| Alan | Birincil | İkincil |
|---|---|---|
| Gün satırı | `@@unique([userId,dayKeyUtc])` + `createMany skipDuplicates` | — |
| Hareket + oturuş + crest | **tek atomik `UPDATE … RETURNING`** (FIX-2) | `closedAt IS NULL` guard |
| Borç ödemesi | `TmeState` **FOR UPDATE** ile serileşir; mutlak hedef + `WHERE "debtPaid" <= $target` | aynı transaction |
| `planMet` damgası | raw SQL `WHERE planMet=false AND movements>=planVolume AND (sittingsQualified>=sessionsToday OR gathered)` | quest emsali |
| Gün kapanışı | `closedAt IS NULL` koşullu `updateMany` (count===0 → no-op) | `TmeState.lastRollDayUtc` guard |
| **Agrega telafi** | tek transaction + `lastRollDayUtc` guard; ikinci çağrı `missed == 0` görüp no-op | `nextRollAt` materyalize |
| Mühür | `TmeSealGrant @@unique([userId, sealCode])` | iOS tek-atış `@AppStorage` |
| Lig düşüşü | roll başına 1 kademe + `lastRollDayUtc` | agrega telafide de 1 kademe |

**Ekonomi:** TME hiçbir `applyMutation` çağırmaz (v1'de para vermez) → `recordActivity`'nin audit-izsiz P1X yolu gibi bir istisna **doğmaz**.

### Performans (120Hz ProMotion)
`TrueMindCard` yaprak view; yalnız `TrueMindViewModel.shared` (60 sn throttle) gözler. `TimelineView` yok, `repeatForever` yok, `overlayPreferenceValue` yok, **kökte yeni reaktif kaynak yok** (MainTabView hiç değişmiyor, `CharacterHeroCard`'a yeni observation eklenmiyor). `MindLeagueCrest` statik `Shape` fill; lig değişiminde tek-atış 0.30 sn reveal + `.onDisappear` snap + `Transaction(disablesAnimations:)`.

**Sıcak yol bütçesi — dürüst hâl (R3 güncellendi, ORTA-4/ORTA-5):** `tickTme` LFA socket yolundadır ve şu işi yapar: `rollUserIfDue` + `ensureTmeDay` **tek round-trip'e füzyonlanmış**, ardından **tek transaction içinde 5 ifade** (FOR UPDATE · hareket UPDATE · settle UPDATE · planMet damgası · TmeState UPDATE). "Tek round-trip" iddiası yalnız roll+ensure içindir. LFA yolu **asla beklemez** (`void`, hata yutulur, oyun yoluna sıfır etki).

---

## 11. FAZ kapsamı ve adımları

**Faz 1 sözü:** *zihinsel seviye görünür olur, düşebilir, taban 1'dir, ve yalnız hareketle yükselir.*

### KOD ÖNCESİ KAPI (H6 — bağlayıcı)

**Şema yazılmadan önce cevaplanması ZORUNLU iki soru:** **S3(b)** (günlük gerçek rep arz tavanı) ve **S4** (MOVEMENT listesinin genişletilmesi). İkisi de merdivenin **arzını**, dolayısıyla borcun ve ligin **tüm eğrisini** belirler. R2'nin S2/S7 için koyduğu kuralın aynısı: bunlar FAZ 1a-i'den **sonraya bırakılamaz**. Cevap gelmeden `prisma/schema.prisma` dosyasına dokunulmaz.

Ayrıca **BLOKE-2, BLOKE-3, ORTA-4, ORTA-5 bu belgede pinlenmiştir** — uygulayıcı ajanın tahmin yapması gereken hiçbir tasarım kararı kalmamıştır.

### FAZ 1a-i — şema + servis + testler (HİÇ KABLO YOK)

| # | Dosya / model | Ne yapılacak |
|---|---|---|
| 1 | `prisma/schema.prisma` | `TmeState`, `TmeDay`, `TmeSealGrant` + `User` relation'ları; migration. Blok attribute'ları ayrı satırlarda (G9a). **v3 alanları:** `sittingStartedAt`, `sittingVolume`, `sittingSteps`, `sittingQualified`, `crestVolumeDay`, `gathered`, `gatheredHeld` |
| 2 | `src/features/tme/tme.service.ts` | `rollUserIfDue` (**iki dallı catch-up**), `ensureTmeDay`, `tickTme` (**5 ifadeli tek transaction**), `computeMind`, `resolveLeague`, `grantSeals`, `getTmeHome`, `rollTmeDays` |
| 3 | **`tests/tme/tme.service.test.ts`** (ORTA-6 — repo konvansiyonu; `src/**/__tests__` YOK) | §14'teki **24 senaryo** |

Bu parça hiçbir çağrı noktasına dokunmaz, hiçbir route mount etmez. Build + test yeşil → deploy. **Canlı davranış değişimi: sıfır.**

**Bölme seçeneği (R3'ün önerdiği risk-sıfırlayıcı, hâlâ geçerli):** `1a-i-A` = şema + migration + `tickTme`/`ensureTmeDay`/`rollUserIfDue`/`rollTmeDays` çekirdeği + T1-T14, T17, T17b, T19-T21 · `1a-i-B` = `getTmeHome` kompozisyonu + `grantSeals` 12 mühür + T15, T16, T6b, T18, T22-T24. İkisi de kablosuz, ikisi de karanlıkta sıfır iz.

### FAZ 1a-ii — kablo + cron + leaderboard

| # | Dosya | Ne yapılacak |
|---|---|---|
| 4 | `src/features/tme/tme.controller.ts` + `tme.route.ts` + `tme.schema.ts` | `GET /tme/home`, `GET /tme/history` |
| 5 | `src/app.ts` (route index) | `/tme` mount (quest emsali) |
| 6 | `src/features/configuration/feature-flag.service.ts:31-41` | `PHASE_FLAG_SEED`'e `TME_ENABLED` |
| 7 | `src/features/lfa/lfa.socket.ts` | `void tickTme(userId,'OMEGATSU_COMPLETE')` → **`:127-160` `else` (biyolojik) bloğunun sonuna**, `recordActivity` sonrası. **`:203`'e DEĞİL** (G3) |
| 8 | `src/features/marketplace/deployment/market.deployment.service.ts:321` | `if (result.type === 'MARKET')` bloğunda `tickQuest` yanına `void tickTme(...,'TRADE_COMPLETE')` |
| 9 | `src/features/leverage/activeMission/activeMission.service.ts:298` | **post-commit** `if (position) {…}` bloğunda, `closeReason === MANUAL` guard'ı ile `void tickTme(...,'POSITION_CLOSE')` (N1) |
| 10 | aynı dosya, `processBulkClose` (`:506`) | `await prisma.$transaction(...)` **sonrası** (`:573` civarı) **tek** çağrı: `{ volume: N, crestSteps: 1 }`, yalnız üretilen `closeReason === MANUAL` iken. **Guard `source` değil `closeReason` üzerinden** — `memoryCore:948` (source'suz) ve `controller:114` (MARKETPLACE) **sayılır**, `memoryCore:950` (MISSION) sayılmaz (DÜŞÜK-11) |
| 11 | `src/jobs/tme-roll.job.ts` + `src/jobs/scheduler.ts` | `*/15 * * * *` UTC, `WHERE nextRollAt <= now()`, chunked, advisory-lock + `lastRollDayUtc` guard. `:289` log literal'i `[15]` → `[16]` |
| 12 | `src/features/leaderboard/leaderboard.service.ts` | **(a)** `:388-500` kozmetik bloğunu `decorateLeaderboardRows(rows)` helper'ına çıkar; `getLfaLeaderboard` onu çağırsın. **(b)** `:81` `case 'streak'` → `getTmeLeaderboard` (`mindScore desc, userId asc`; **`extractPeriodFromQuery` çağrılır, `periodType` atılır, yalnız `periodQueryRest` kullanılır** — DÜŞÜK-10; `decorateLeaderboardRows` çağırır). `dailychallenge/achievements/wallet` stub'da kalır |
| 13 | `src/features/leaderboard/leaderboard.config.ts` | `TME_LEADERBOARD_SORT_CFG` + `TME_LEADERBOARD_CURSOR_DEFAULTS` (FIX-7'nin eksik işi) |

**Bu parçanın en pahalı kalemi 12(a)'dır** — canlı LFA yolunu değiştirir ve kendi regresyonunu ister.

### FAZ 1b — iOS

| # | Dosya | Ne yapılacak |
|---|---|---|
| 14-19 | 6 yeni dosya (§10) | DTO (+`TrueMindAttackRoute`) · Service · ViewModel · Card · Hub · Crest |
| 20 | `ActivityView.swift:83` | `CharacterHeroCard` altına `TrueMindCard()` `.padding(.top, 20)` + `.refreshable`'a fetch |
| 21 | `MainFlowRouter.swift` | `case trueMind` + `pushTrueMind()` (`:124` `case streakHub` / `:340` `pushStreakHub()` emsali — doğrulandı) |
| 22 | `Components/MainTab/SideMenuView.swift` (N7a) | Try-Train kategorisine `True Mind` satırı (**pulse YOK**) |
| 23 | `PulseLedger.swift` | `refresh()`'e `TrueMindViewModel.shared.fetchIfStale()` — **yeni key yok** |
| 24 | `AchievementsViewModel.swift` | 12 TME mührü `AchievementCategory.streak` altında, **hepsi `ctaRoute: nil`** |
| 25 | ~~`AchievementCelebrationOverlay.swift`~~ | **SİLİNDİ (BLOKE-1).** `AchievementCTA`'ya case eklenmez; dosya değişmez |
| 26 | `LeaderBoardFilterModel.swift` · `LeaderBoardQueries.swift` · `LeaderBoardFilterBar.swift` | `case streak = "Mind League"` · module-aware `buildQueries` (`.streak` → `[]`) · statik `ALL TIME` çipi (N5) |
| **27a** | `CharacterHeroCard.swift` — `chronicle` computed var (`:145-175`) | **DÜŞÜK-7.** `UserDefaults.standard.integer(forKey: "tme.peakLeague")` oku; `> 1` ise `Deed(key:"mind", icon:"brain.head.profile", value: <lig adı>, label:"PEAK MIND", raw: peakLeague)` ekle. **Emsal aynı dosyada: `lfaPeakCombo`.** Yeni observation YOK |
| **27b** | `CharacterHeroCard.swift` — `DeedsMonument` (`:516`) | **DÜŞÜK-7.** Opsiyonel `inscription: String?` parametresi + `peakLeague == 9` iken plinth tabanına nirvana metninin **birebir** tek `Text`'i (monospaced, `monumentColor`, `EffectsSettings` gate'siz — statik) |
| 28 | Kopya düzeltmeleri | `StreakHubView` → PRESENCE · `StreakTutorialSheet` · `CharacterHeroCard` `statPill` (`:236`) · `QuestStripView` başlığı · `VIPStatusView` guardrail satırı |

**`MainTabView.swift` bu fazda DEĞİŞMEZ** (FIX-6) **ve `AchievementCelebrationOverlay.swift` DEĞİŞMEZ** (BLOKE-1).

### FAZ 1c — doğrulama oturumu (kodlama bütçesinden AYRI)

Cihaz build + zorla yeniden başlat + Instruments + VoiceOver + 9 crest varyantı simülatör screenshot. §14 adım 11-21.

### Çıkış ve açılış
`TME_ENABLED` **kapalı** doğar → tüm yüzeyler sıfır iz. Açılış tek anahtarlıdır (içerik satırı gerekmez; TME'nin içeriği kod sabitidir).

### FAZ 2 (tanımlı, uygulanmadı)
MainTabView badge kaynağı (FIX-6) · **`AchievementCTA` → `trueMindHub` (ek A reçetesi)** · SHORTEST PATH sheet · borç `acknowledge` ritüeli · TEACHING PANEL alıntıları (S1 bekliyor) · borç taksit ufku (LONG DIVISION 7/30/140) · `TrueMindReminderScheduler` (günde 1, gece penceresi yok) · CoachmarkEngine turu · CryptoMarket post-hoc isimlendirme satırı · **duruş mekaniği (S5/S6 cevabına göre)**.

---

## 12. Kapsam dışı — ilk sürümde YAPILMAYACAKLAR

**v1'de yok (v2/v3 adayı):**
1. **Duruş / HOLD / STAND** — §6, The Reader'ın cevabı bekleniyor (**ertelendi, kapanmadı**).
2. Per-user timezone seçimi — v1 yalnız **türetilmiş** çapa (ilk hareket + 12 sa), oyuncu ayarlayamaz (tz-shopping imkânsız).
3. **Çapanın yeniden hesaplanması** — atipik ilk hareket saati kalıcıdır (DÜŞÜK-9, S7c).
4. Saat-pencereli seanslar, gece "vigil" damgası.
5. Oyuncu-seçimli borç taksit ufku.
6. Sunucu push bildirimi (v1'de TME hiç bildirim göndermez).
7. TME için WS kanalı; leaderboard polled.
8. Pixel-art raster crest seti (v1 `Shape` çizim).
9. **LIMIT emri dolumunun rep sayılması** — bugün `tickQuest` de yalnız `type === 'MARKET'` anında sayıyor (`market.deployment.service.ts:320`); TME bu sınırı devralır ve gizlemez.
10. `TAKE_PROFIT` / `STOP_LOSS` / `SIGNAL_CLOSE` / `LIQUIDATION` kapanışlarının rep sayılması (§2.1; **S4 kod-bloklayıcı**).
11. **Atlanan pencerelerin `TmeDay` olarak materyalize edilmesi** — agrega telafide ara satır yaratılmaz (BLOKE-3); ledger boşlukları ABSENT olarak türetir.
12. Presence geçmişinin TME'ye seed edilmesi — **herkes gün 1 / THE WANTING'den başlar**; miras Chronicle'da onurlandırılır. Kopya açıkça der: `THE PLAN BEGINS TODAY.`
13. MainTabView "!" badge kaynağının TME'ye çevrilmesi (FIX-6 → FAZ 2).
14. **`AchievementCTA`'ya yeni case** (BLOKE-1 → FAZ 2, ek A).

**Asla yapılmayacaklar (kalıcı yasak, v1 ertelemesi değil):**
15. **Streak freeze / repair / revive** — ücretli veya ücretsiz.
16. **Borcun para/reklam/VIP/Pass ile silinmesi**; borca faiz, bileşik ceza, artan çarpan. **Telafi borcuna tavan da konmaz.**
17. **TME'den Gold/P1X/HXP/item/reklam ödülü**; mühür claim'i. Ödül = seviyenin kendisi.
18. **Uyku takibi, uykusuzluk teşviki, gece bildirimi, minimum süre şartı** — hiçbiri. *(Nitelikli oturuşun ≥750 sn şartı bir "minimum süre şartı" değildir: oyuncudan ekranda kalmak istenmez, yalnız ölçünün gerçekten bir oturuş olduğu doğrulanır; kaçırılması borç yazmaz, yalnız o oturuş sayılmaz.)*
19. Rank'a bağlı içerik/eşya/özellik kilidi; satın alınmış hiçbir şey rank düşünce kaybolmaz.
20. Sıkıntı yüzeylerinde (borç paneli, THRESHOLD uyarısı, düşüş ekranı) **hiçbir satın alma / Offers / Founder / reklam / premium yüzeyi** — sert kural.
21. Göreli lig (başkalarının performansına bağlı promotion/relegation); callout/chat/karşılaştırmalı utandırma.
22. Lig düşüşünün 1'in altına inmesi, roll başına birden fazla kademe, uyarısız düşüş — **agrega telafide bile**.
23. `recordActivity` / `ensureDailyStreak` / `computeStreakOmegatsuMultiplier` / `computeLevel` / `DAILY_STREAK_P1X_PER_DAY` / drop / tier / combo / quantum / pasif: **hiçbirine dokunulmaz.** `InstantComboView` / `LFAPlayView`'e gesture veya tap-frequency animasyonu eklenmez; korunan unseeded toplam-pop davranışı aynen kalır.
24. MainTabView kökünde yeni sürekli-reaktif kaynak; kök `overlayPreferenceValue` + Anchor.
25. Yeni kutlama host'u, yeni pop motoru, yeni PULSE key, yeni leaderboard board adı, yeni bildirim scheduler'ı.
26. `XP_CONFIG`, quest tanımları, daily-return takvimi, VIP tier'ları, Orders convergence — hiçbirine dokunulmaz.
27. `TopNavigatorBar`'ın 7 elemanı (glossary-kilitli) değiştirilmez.

---

## 13. Riskler

| # | Risk | Şiddet | Azaltma / durum |
|---|---|---|---|
| R1 | **İki streak kafa karışıklığı** — 400 günlük PRESENCE'ı olan oyuncu TRUE MIND'da gün 1 | Yüksek | PRESENCE/PLAN kopya ayrımı + `THE PLAN BEGINS TODAY.` + Chronicle'da mirasın onurlandırılması + hub'da `HOW THIS IS COUNTED` paneli |
| R2 | **Borç = ceza / karanlık desen okuması (Apple)** | Yüksek | Para dokunamaz (ekranda yazılı) · faiz yok · kilit yok · günlük plan pencere açılışında tam sayıyla ilan edilmiş · **şekil kapısı da baştan görünür (oturuş pip'leri)** · FORECAST LINE ile hiçbir kayıp sürpriz değil · `peakLeague` kalıcı · taban 1 · şeffaf formül paneli · sıkıntı yüzeyinde satış yasağı |
| R3 | **`tickTme` LFA socket sıcak yolunda gecikme** | Orta | `tickQuest` deseni (`void`, hata yutulur); roll+ensure tek round-trip; **tek transaction 5 ifade — dürüstçe ilan edildi** (ORTA-4/5) |
| R4 | **Eşzamanlı tick'te crest şişmesi** | Orta | FIX-2: tek `UPDATE … RETURNING`, satır kilidi + `CASE`. Test T7 |
| **R4b** | **Eşzamanlı tick'te ÇİFT BORÇ ÖDEMESİ** | Orta | **Yeni (ORTA-4).** `TmeState` **FOR UPDATE** ile serileşme + mutlak hedef türetimi + `WHERE debtPaid <= $target`. Test T22 |
| R5 | **Rollover sıra hatası / merdiven kaybı** | Orta | FIX-3: `rollUserIfDue` her giriş noktasında önce; geriye dönük `planVolume` düzeltmesi **yalnız `movements == 0` iken** (DÜŞÜK-12). Test T3, T23 |
| R6 | **Gün sınırının seans ortasında kapanması** | Orta | FIX-4: per-user çapa + oturuş açıkken erteleme (sert tavan +4 sa) + `DAY CLOSES AT` + yarının planı önceden yazılı. Test T17 |
| **R6b** | **Atipik ilk hareket saatinde çapanın kalıcı yanlış oturması** | Orta | **AÇIK — kabul edilmiş (DÜŞÜK-9).** Yeniden çapalama **eklenmedi** (ikinci merhamet valfi olurdu). İlk pencere 12 saattir ve prorasyon yoktur. S7(c) |
| R7 | **Rollover cron sıklığı** | Orta | N3: `WHERE nextRollAt <= now()` + `@@index([nextRollAt])` + 500'lük cursor chunk + advisory lock + lazy-roll güvenlik ağı |
| **R7b** | **Uzun süre uzak kalanın dönüşünde sıcak yol tıkanması** | Orta | **Kapatıldı (BLOKE-3).** `missed <= 3` sıralı; `missed > 3` **tek yazımlık agrega** (O(1), Cuma sayımı dâhil). Ara satır yok, kuyruk yok. Test T21 |
| R8 | **`decorateLeaderboardRows` çıkarımı canlı LFA board'unu bozar** | Orta | Saf post-processing (yalnız `_userId` okur, satırları mutate eder, `delete` ile temizler). FAZ 1a-ii kabul kriteri: LFA board kozmetikleri **birebir aynı** (snapshot) |
| R9 | **İlk açılışta mühür/lig kutlama spam'i** | Orta | İlk `getTmeHome` **sessiz seed** (`HighwayPassViewModel.swift:73-79` deseni) |
| **R10** | **AÇIK — refleks gerektiren rep dışlayıcı + rep arz tavanı** | **Orta, kapatılmadı** | **Dürüst hâl (G8; DÜŞÜK-8: doğru referans budur).** Refleks-gerektirmeyen yollar **ekonomik olarak sınırlıdır**: Terminal MARKET dolumu sermayeye ve piyasaya, `MANUAL` kapanış sermayeye bağlı; **sınırsız tek kaynak Omegatsu'dur ve 3,7 sn'lik refleks penceresine bağlıdır**. Teslim edilen erişilebilirlik: renk asla tek sinyal değil (ad + sayı + şekil), Dynamic Type, VoiceOver hero tek cümlede tüm durumu okur, risk durumu **yanıp sönmez**. **Kapatılamayan kısım S3(b)'dedir ve artık KOD-BLOKLAYICIDIR (H6)** |
| **R11** | **AÇIK — kıdemli nüfusun `mindScore == 1`'e yakınsaması** | **Orta, kabul edilmiş** | **N9.** Tavansız merdiven (F3) + tavansız borç cezası (F4) matematiksel sonucu. Sulandırma yasak. Azaltmalar: `peakLeague` ve `willDays` asla düşmez ve daima görünür; keyset dev tie bloğunda doğru çalışır; borç **ilk hareketle hemen** erimeye başlar. Karar **S2** + **S3** |
| R12 | **Crest sıfırlanınca mindScore çöküşü** | Orta | Kasıtlı ve doktrin-sadık. Düşüş **roll başına 1 kademe** + uyarılı; crest **tek iyi oturuşta** geri gelir → hızlı comeback. Korku gerçek, uçurum yok. **v3'te crest oransal olduğu için korku zincir boyunca canlı kalır** (H3) |
| R13 | **Tavansız borçla "ölü ekran"** | Orta | Kabul edilen doktrin sonucu (F4). Karşılığı ikinci valf değil **görünürlük**: FORECAST LINE + `AT YOUR PACE (7d): 47 DAYS TO CLEAR` + `willDays`/`peakLeague` hiç kaybolmaz |
| R14 | **Leaderboard sayfalama bozulması** | Düşük | FIX-7: `mindScore desc, userId asc` + `@@index([mindScore, userId])`; `buildKeysetWhereGeneric` alan-başına yön destekliyor (doğrulandı) |
| R15 | **Toplu kapanışın crest'i şişirmesi** | Düşük | **G2 ile çözüldü.** Bir karar = bir crest basamağı; `volume=N, crestSteps=1` |
| R16 | **Activity'de kart yığılması** | Düşük | Sayım `ActivityExtrasPnlCard` dâhil. TrueMindCard tek panel, kompakt; `available:false` → sıfır iz |
| R17 | **Kabul edilen gerilim:** PRESENCE hâlâ LFA combo çarpanını besliyor | Kayıt | LFA donuk; v1'de çözülemez. PRESENCE hiçbir yerde zihinsel seviye/eğitim başarısı olarak sunulmaz |
| **R18** | **İLAN — sermayeli oyuncu günlük planı TEK kararla kapatabilir** | **Kayıt, gizlenmedi** | **H7.** `processBulkClose` `volume=N` yazar → hacim tek tıkla dolar ve `gathered` sayesinde H1 kapısından geçer (monotonluk gereği geçmelidir). **Kendini sınırlar:** `crestSteps=1` → gather oranı ≈ 0 → `speedBoost` ≈ 0 → zihinsel seviye neredeyse hiç artmaz; `tme.gathering` mührü `gatheredHeld` (≥750 sn) istediği için **basılmaz**. Yani borçtan kaçmanın tek-tıklık bir yolu vardır ama **seviye kazanmanın yoktur.** S3(b) ile birlikte değerlendirilir |
| **R19** | **Şekil kapısının "haksızlık" okunması** — hacmi yapıp günü kaybetmek | Orta | **Yeni (H1).** Azaltma: kapı **günün başından itibaren** görünür (oturuş pip'leri + `askLine.shape`), **borç yazmaz** (yalnız zincir kırılır), ve **tek bir sonraki hareketle** kapanabilir (aynı oturuşu 750 sn'ye taşımak ya da ikinci oturuşu açmak). `namingLine`: *"The work was done. The day was not."* |

---

## 14. Doğrulama adımları

### FAZ 1a-i — şema + servis + testler

1. `rm -rf dist && npm run build` — tsc exit 0 (deploy disiplini).
2. Birim testler (**`tests/tme/tme.service.test.ts`** — ORTA-6), **24 senaryo**:

| # | Senaryo | Kapattığı |
|---|---|---|
| T1 | `planMet` → `streakDays +1`, `sessionTarget +1` | temel |
| T2 | `sessionTarget` **tavansız** — 30 ardışık met günde 30'a ulaşır | F3 |
| T3 | **Rollover sırası:** çapa geçişinden hemen sonraki ilk `tickTme` → bugünün satırı **yeni** `sessionTarget` ile açılır | FIX-3 |
| T4 | Cuma penceresi: `weekdayUtc(dayKeyUtc) === 5` → `sessionsToday == 3`; Perşembe açılıp Cuma'ya taşan pencere **üçlenmez** | G4/H5 |
| T5 | Oturuş sınırı 749 sn / 750 sn / 751 sn (aynı oturuş / aynı oturuş / **yeni** oturuş) | F5 |
| T6 | `sittingsQualified` oturuş başına **tam bir kez** artar (`sittingQualified` bayrağı) | F5 |
| **T6b** | **`sessionTarget == 1` iken iki ayrı oturuş → `sittingsQualified == 2`** (v2 SQL'i burada 1'de kilitleniyordu; mevcut T5/T6 bu bugu YAKALAMAZ) | **BLOKE-2** |
| **T6c** | **Nitelikli oturuş süre tabanı:** hedefe ulaşan ama **<750 sn** süren oturuş `sittingsQualified`'ı **artırmaz**; aynı oturuş 750 sn'yi geçince artırır (bir kez) | **H2** |
| T7 | **Eşzamanlı tick** (10 paralel) → `movements` doğru, `crestDay` **tek doğru değer** | FIX-2 |
| **T8** | **H1 KAPISI:** `movements >= planVolume` ama `sittingsQualified == 1 < sessionsToday == 2` ve `!gathered` → **BROKEN**, `debt += 0`, `streakDays = 1`, `crestRun = 0` | **H1** |
| **T8b** | **H1 İSTİSNASI:** aynı hacim tek oturuşta (`crestVolumeDay >= planVolume`) → **PLAN MET**, `gathered = true` | **H1** |
| T9 | **GATHERED mührü:** `gathered && gatheredHeld` → `tme.gathering`; **tek tıklık toplu kapanış** `gathered=true` ama `gatheredHeld=false` → mühür **basılmaz**; aynı gün `tme.twice` basılmaz | H7 / F5 |
| T10 | `crestLifetime` asla düşmez; `crestRun` BROKEN'da 0 (**roll'da**), MET'te tick'te yükselir | ORTA-5 |
| T11 | **Bir karar = bir crest basamağı:** `tickTme(volume:5, crestSteps:1)` → `movements +5`, `crestDay +1`, `crestVolumeDay +5` | G2 / §0.1 |
| T12 | `SIGNAL_CLOSE` / `LIQUIDATION` / `TAKE_PROFIT` / `STOP_LOSS` **rep vermez**; `MANUAL` verir (source'suz ve MARKETPLACE toplu kapanışlar **dâhil**) | G2 / F1 / DÜŞÜK-11 |
| T13 | Borç yazımı ve overflow ile ödenmesi; sıra **PLAN → DEBT → EXTRA**; borç varken `extras` artmaz | §5 |
| T14 | `debtPenalty` **tavansız**; yeterli borçta `mindScore == 1` | F4 |
| T15 | `extraTarget` +1 yalnız `planMet && extras >= extraTarget`; karşılanmaması **borç yazmaz, zinciri kırmaz** | F10 |
| **T16** | **`tme.nine`:** bir günde 9 **nitelikli** oturuş **ve** `planMet` → basılır; 9 tek-dokunuş (süre tabanı yok) → **basmaz**; `sessionTarget == 9` tek başına → **basmaz** | **H2 / G5** |
| T17 | **Çapa:** ilk hareket UTC 09:00 → `dayAnchorHourUtc == 21`; oturuş açıkken roll **ertelenir**, +4 sa'te zorlanır; aktif oyuncuda ardışık `dayKeyUtc`'ler tam 24 sa aralıklı | FIX-4 / N3 |
| **T17b** | **İlk pencere 12 saattir** ve `planVolume` prorasyona uğramaz; ilk pencerenin borcu tam plana göre yazılır | **DÜŞÜK-9** |
| T18 | Lig terfisi **tick'te anında**; düşüş **yalnız roll'da**, roll başına **en fazla 1**; `league >= 1`; `peakLeague` asla düşmez | ORTA-5 |
| T19 | Mühür `@@unique` çift-basmaz; `rollTmeDays` iki kez → `closedAt` guard ile ikinci çağrı no-op | idempotency |
| T20 | **Flag kapalı:** `TME_ENABLED=false` → `getTmeHome` `available:false`, **`TmeState` satırı yaratılmamış**, `tickTme` no-op | uyum |
| **T21** | **CATCH-UP:** 90 (ve 180) gün uzak kalmış kullanıcı → ilk `tickTme` **sabit sayıda sorgu** (n'e bağlı döngü yok), **toplam borç doğru** (Cuma sayımı dâhil, `sessionTarget × (2n + fridays)`), **ara `TmeDay` satırı yaratılmamış**, lig **yalnız 1 kademe** inmiş, `nextRollAt`/`currentDayKeyUtc` doğru pencerede | **BLOKE-3** |
| **T22** | **Çift borç ödemesi yok:** aynı anda 10 paralel overflow tick'i → `TmeState.debt` **tam bir kez** azalır, `debtPaid + extras == overflowTotal` | **ORTA-4 / R4b** |
| **T23** | **Geriye dönük plan düzeltmesi:** `movements == 0` iken `planVolume` güncellenir; `movements > 0` iken **güncellenmez** | **DÜŞÜK-12** |
| **T24** | **mindScore kalibrasyonu:** gün 1 + 150 kesintisiz rep → `mindScore <= 20`, `league == 1`; gün 365 + tam gather → `mindScore == 7300`, `league == 9`; `streakDays < 300` iken **hiçbir crest** lig 9 üretemez | **H3** |

3. **Regresyon:** tüm faz suite'leri (Orders 94/94, VIP 88/88, Events 79/79, Season 73/73) — yeni kırık yok.

### FAZ 1a-ii — kablo + cron + leaderboard

4. `rm -rf dist && npm run build` — exit 0.
5. **G3 kapısı:** `lfa:flagged_users` üyesi bir userId ile Omegatsu tamamla → LFA board'a yazılmıyor **ve `TmeDay.movements` artmıyor**; flagged olmayan userId'de her ikisi de artıyor.
6. **N1 kapısı:** `closeActiveMission` 409 (`POSITION_STATE_CHANGED`) ürettiğinde `movements` **artmamış**; başarılı `MANUAL` kapanışta artmış. `processBulkClose`: transaction atarsa hiç tick yok; başarıda **tek** tick. **DÜŞÜK-11 kapısı:** `memoryCore.setStrategyMode` çağrısında **birinci** (source'suz) toplu kapanış sayılıyor, **ikinci** (`'MISSION'`) sayılmıyor.
7. `GET /leaderboards?title=streak` → dolu liste; `periodType=DAILY|WEEKLY|MONTHLY` **üçü de aynı** all-time listeyi döner (**Prisma hatası YOK** — `extractPeriodFromQuery` token'ı ayıklıyor, DÜŞÜK-10); **keyset sayfalama 3 sayfa boyunca satır atlamıyor/tekrarlamıyor**; `title=achievements` hâlâ boş stub.
8. **R8 kapısı (N2):** `GET /leaderboards?title=lfa` — `identityTitle` / `vipTier` / `orderCrests` / `identityBadges` alanları çıkarımdan **önceki** yanıtla birebir aynı (snapshot).
9. **Boot smoke-test:** `scheduler.ts:289` log literal'i `[16] jobs` **ve** `tme-roll` kayıtlı. *(Dosyada 14 `cron.schedule` çağrısı var; log sabit bir string'dir, iş sayımı olarak kullanılmaz — N7b.)*
10. **Regresyon:** faz suite'leri + quest/LFA/market yolları etkilenmemiş.

### FAZ 1b — iOS

11. Cihaz build + kur + **zorla yeniden başlat** (yoksa eski build görünür — memory reçetesi).
12. **BLOKE-1 kapısı:** `git diff --stat` çıktısında **`MainTabView.swift` ve `AchievementCelebrationOverlay.swift` HİÇ YOK**; build exit 0 (iki exhaustive switch dokunulmadı).
13. Flag kapalı → Activity'de `TrueMindCard` **sıfır iz**, layout kayması yok; **LFA tab'ının "!" rozeti ve PULSE bastırma önceliği aynen çalışıyor**.
14. Flag açık → kart render, tap → Hub; ladder 9 kademe + `minDays` sütunu, kilitli lig 9 `— · SEALED`.
15. Simülatör screenshot: `MindLeagueCrest` **9 varyant** + taban-1 satırı + **hiçbir yerde `0`, `—`, "unranked" yok**; hero'da `18 TO GO · THE DAY IS OPEN` **ve oturuş pip'leri**; borç/crest/extras satırları 0'da **görünmüyor**.
16. **Şekil kapısı görünür:** hacim dolu / şekil eksik durumda `askLine` = `HOW DO YOU SIT WITH IT AGAIN?` ve pip'ler `● ○` gösteriyor.
17. `TrueMindCard`'da ve hero'da **`peakLeague` görünmüyor**; **DeedsMonument'ta `PEAK MIND` bandı görünüyor** (27a); lig 9'da plinth taban yazıtı birebir (27b).
18. Lig up / seal → `AchievementCelebrationOverlay` **tek gösterim** (çift-atış yok) ve buton **CONTINUE** (ctaRoute nil); düşüş → `THE FALL`, muted, yanıp sönmüyor.
19. Leaderboard: modül picker'da **"Mind League"**; seçilince period picker yerinde **statik `ALL TIME` çipi** (**layout sıçraması yok**); diğer modüllerde period barı aynen.
20. **Instruments** — Activity scroll + Hub açılış: 120Hz sabit, main thread ≤ 8,33 ms; `repeatForever` ve timer **yok**; AttributeGraph cycle uyarısı yok; `CharacterHeroCard`'a yeni observation eklenmediği doğrulandı.
21. Reduce Motion / EffectsSettings kapalı → glow ve reveal susuyor, sayılar aynen okunuyor. VoiceOver: hero **tek cümlede** tüm durumu okuyor (lig, skor, kalan, **şekil**, borç, kapanış saati).

### Doktrin denetimi (kabul kriteri)

22. **Taban 1** → hiçbir TME yüzeyinde `0`, `—`, "unranked" yok; `WILL` monoton ve `@default(1)`. ✔ (F8/F9)
23. **+1 rekor** → `sessionTarget` günlük +1, **tavansız**, **bağlayıcı**, asla geri adım. ✔ (F3)
24. **Bölme BAĞLAYICI** → `planMet` şekil kapısını içeriyor; tek istisna `gathered`. ✔ (**H1**)
25. **Dokuz gerçekten dokuz** → nitelikli oturuş ≥750 sn; `tme.nine` ≥112,5 dk meşgul süre + `planMet` ister. ✔ (**H2**)
26. **Nirvana ucuz değil** → lig 9 matematiksel olarak ≥300 kesintisiz gün + ≥%70 gather oranı ister; gün-1'de erişilemez. ✔ (**H3**)
27. **Ölçü dürüst** → bir kullanıcı kararı = bir crest basamağı; servis-kapanışları ve flagged koşular rep yazmaz. ✔ (G2/G3)
28. **Memnuniyet ekstrası** → plan üstü, asla zorunlu, asla borç üretmez, kendi +1 merdiveni var. ✔ (F10)
29. **NASIL?** → her TME yüzeyinde tam bir `askLine`, acıya göre öncelikli (`shape` dâhil); "hepsi tamam" satırı yok. ✔ (F12)
30. **AGAIN** → yalnız sorunun yeniden sorulduğu yerlerde; pull-to-refresh nötr. ✔ (F11)
31. **Borç** → yalnız hareketle ödenir, ekranda yazılı; oransal ceza tavanı yok; telafi borcuna tavan yok; eşik FORECAST LINE ile önceden görünür. ✔ (F4)
32. **Birim kesin** → yalnız Omegatsu (biyolojik) / Terminal MARKET dolumu / `MANUAL` pozisyon kapanışı; FightArena dışarıda. ✔ (F6)
33. **Doktrinle ekranda tartışılmıyor** → uyku pasajı v1'de yok, karşı-satır yok. ✔ (F7/F14)
34. **Duruş: ERTELENDİ, kapanmadı** → §6 gerekçesi dürüst (attestation yalan ölçmüyordu), varsayılan dayatılmıyor, A şıkkı hazır. ✔ (**H4**)
35. **Cuma bir yaklaşımdır** → belge kanıtlayamadığı bir şeyi kanıtlanmış göstermiyor. ✔ (**H5**)
36. **Mühür** → DeedsMonument'a **birebir** kazınır, satın alınamaz, kazanılmadan önizlenmez. ✔
37. **Zincir** → `MOVEMENT → CHAIN → momentum → CREST → MIND SCORE → SEAL + LEAGUE`; Hub layout'u bu sırayı okur. ✔

---

## 15. The Reader'a sorulacaklar

Yalnız The Reader'ın karar verebileceği açık maddeler. Hiçbiri kod tarafından varsayılmadı; her biri v1'de **güvenli tarafta** bırakıldı. **S3(b) ve S4 KOD-BLOKLAYICIDIR** (H6) — şema yazılmadan cevaplanmalı.

**S1 — Uyku pasajı ve gösterilecek cümleler (F7, doktrin §12 açık soru 4).**
§6 ve §10c'deki uyku öğretisi ("Eğer gerçekten isteseydin uyuyamazdın", "ağlaya ağlaya yaparlardı") oyuncuya gösterilecek mi? **v1 kararı: gösterilmiyor, hiçbir şerh de yazılmıyor.** Daha genel olarak — doktrinin hangi cümleleri oyuncuya görünür, hangileri The Reader'ın şahsi zemini olarak kalır? FAZ 2'nin TEACHING PANEL'i bu listeyi bekliyor.

**S2 — Duvarın sertliği: merdiven kırılma gününde de düşmeli mi? (F3 / R11).**
v1 kararı: `sessionTarget` **asla azalmaz** — kaçırılan gün onu yalnız dondurur. Sonuç: oyuncu plateau'ya vardığında her gün borç yazar ve lig 1'e yakınsar (R11). Geri dönüşün tek yolu bir gün rekoru **aşmaktır**.
**Soru: düşüş, planı da kendi kanıtlanmış seviyene geri indirir mi, yoksa plan hep en yüksek noktada mı kalır?**

**S3 — "Tek seferde" biriminin insan ölçeği + rep arz tavanı (doktrin §12 açık soru 1 · R10). (b) KOD-BLOKLAYICI.**
(a) Doktrinde +1/seans ile 12 → 3000 ≈ 8 yıl. Oyunda bir rep ~30-90 saniye; gün N'de günlük yük ≈ 2N rep (Cuma 3N). Gün 30 = 60 rep ≈ 1,5-2 saat. **Bu, kastedilen tırmanış hızı mı — yoksa "daha hızlı yükselten bir kapı" var mıydı?**
(b) **Oyunun gerçek rep ARZ TAVANI kaçtır** (gün başına azami uygulanabilir Omegatsu + Terminal dolumu + `MANUAL` kapanış), ve merdiven bu tavanı **hangi günde keser?** v3 notu: yeni mindScore formülü nirvanayı ≥300 güne çapaladığı için bu soru artık **lig eğrisinin de** ön şartıdır — tavan 730 hareket/günün altındaysa lig 9 fiilen erişilemez olur.

**S4 — MOVEMENT listesinin genişletilmesi (F6 · G2). KOD-BLOKLAYICI.**
Doktrin §2 birimi "kesin" diyerek üçe kapatıyor. v1'de dışarıda: FightArena bout'u (DŌJŌ), LIMIT emri dolumu, `TAKE_PROFIT`/`STOP_LOSS` kapanışları, `SIGNAL_CLOSE`. **Bu liste genişletilecek mi?** Özellikle: oyuncunun **önceden koyduğu** bir TP/SL emri tetiklendiğinde — o, planın gerçekleşmesi mi (§8 *"plana göre hareket ettiğim için acı da plana göre beliriyor"*) yoksa oyuncunun o an vermediği bir karar mı? Bu daralma §8'in öğretisiyle ters yönde bir teşvik kuruyor: önceden plan kuran oyuncu rep almıyor, o an tıklayan alıyor.

**S5 — Duruşun oyundaki gövdesi (F1 · G7 · N6 · §6). ERTELENMİŞ, KAPANMAMIŞ.**
**En kritik açık madde.** Duruş v1'den çıkarıldı çünkü bir gövde **yalan ölçüyordu** (pasif zaman damgası) ve diğeri **ürün riski** taşıyordu (attestation — yalan ölçmüyordu; bu düzeltme v3'te kayda geçti, H4). §6'daki A/B/C/D'den hangisi? **Cevap gelene kadar v1 duruşu ölçmez.** A şıkkının tam spesifikasyonu §6'da hazır bekliyor.

**S6 — "Duruş tutar mı, ilerletir mi?" (F2).**
S5'e A veya B cevabı gelirse: doktrin §5b "112,5 dakika olursa sayılır" der ama "momentum ancak görev tamamlanırsa korunur" der. Duruş günü **streak'i sabit mi tutar** (+1 yok, sıfırlama yok), yoksa **tam bir gün mü** sayılır?

**S7 — Gün çapası ve Cuma (FIX-4 · G4 · H5 · DÜŞÜK-9). Üç soru.**
(a) Başka bir çapa mı isteniyor — herkes için ortak bir "gece" saati, ya da namaz vakitlerine bağlı bir yapı (§3'ün kendi çapası)?
(b) **Cuma ×3 hangi pencereye yazılmalı?** v3, `weekdayUtc(dayKeyUtc) === 5`'in bir **yaklaşım** olduğunu ve yerel cuma gecesini içermesinin **garanti edilmediğini** kayda geçirdi (UTC+13 karşı-örneği §2.2). Yerel gece garanti edilemiyorsa Cuma kuralı bu hâliyle kalsın mı?
(c) **Atipik ilk hareket saati** (uykusuz 03:00) çapayı kalıcı olarak yanlış yere oturtuyor ve düzeltme yolu **bilerek açılmadı** (ikinci merhamet valfi olurdu). Bu sınır kabul mü, yoksa ilk 7 günün hareket saatlerinden bir kez yeniden-çapalama (sonra dondur) isteniyor mu?

**S8 — Lig adları ve mühür isimleri.**
Dokuz kademe (`THE WANTING` → `ETERNITY WITNESS`) ve 12 mühür kodu doktrinden türetildi; tepe lig kasıtlı olarak **THE READER değil**. Lig 3 `THE DIVIDING`. İsimler onaylanıyor mu? S5'e A/B cevabı gelirse lig 3 tekrar `THE STANDING` olsun mu?

**S9 — Nirvana mührünün yeri.**
Birebir metin DeedsMonument plinth'ine kazınıyor ve yalnız Lig 9'da açılıyor; ayrıca `PEAK MIND` bandı `peakLeague >= 2`'de görünüyor. Başka bir yere de kazınmalı mı (ör. profil, Chronicle girişi), yoksa tek yer doğru mu?

**S10 — Haftalık 21'in tam tanımı (F10 · G6).**
Doktrin: *"haftalık gelişim böyle 21 eder: günde 3 artış (2 esas seans + ekstra), 7 gün."* Oyundaki modelde sayı tutmuyor ve bu **gizlenmedi** — mühür adı `tme.week_unbroken`, sayısal iddia düşürüldü. İki okuma:
- **(a)** Merdiven basamağı günde 3'tür ve **Cuma'nın üçüncü seansı yeni bir basamak değil, aynı miktarın tekrarıdır** → 7 gün = tam **21**. Doğruysa `sessionTarget` tek skaler olmaktan çıkıp **seans-başına hedefe** dönmeli (şema değişir).
- **(b)** Artış seans başınadır; hafta = 2×6 + 3 + 7 = **22** ve doktrindeki 21 bir yuvarlamadır (mevcut yapı kalır).

**S11 — mindScore'un yeni kalibrasyonu (v3 · H3). YENİ.**
v2'nin `crest × 40` toplamsal terimi nirvanayı gün-1'de erişilebilir kılıyordu. v3 hızı **momentumun çarpanı** yaptı: `positive = momentum × (1 + 1,5 × crestRun/planVolume)`, tavan 7300. Sonuç: lig 9 = **≥300 kesintisiz gün + ≥%70 tek-oturuş oranı**; skorun 6000'i doktrinin 6000'idir.
**Soru: hız momentumun çarpanı mı olmalı (v3), yoksa momentumdan bağımsız kendi para birimi mi (v2)?** Doktrin §11 zinciri ("momentumları hızlarını, hızları zihinsel seviyelerini rozetleyecek") v3 okumasını destekliyor ama karar The Reader'ındır. Ek: `1,5` katsayısı ve `20 × gün` tavanı onaylanıyor mu?

---

## EK A — FAZ 2 reçetesi: `AchievementCTA` → `trueMindHub` (uygulanmadı)

Bu reçete **v1'de UYGULANMAZ** (BLOKE-1). Kutlama CONTINUE'sunun True Mind Hub'a varması istendiğinde, **tek commit'te üç dosya birlikte** değişir; aksi hâlde build kırılır.

1. `CryptoHighway/Components/Animations/AchievementCelebrationOverlay.swift:27-29`
   ```swift
   enum AchievementCTA {
       case orderHub
       case trueMindHub          // + eklenen
   }
   ```
2. `CryptoHighway/View/MainTabView.swift` — **İKİ AYRI** default'suz switch (`:438-440` ve `:443-445`, ikisi de aynı `.onReceive(.achievementCTA)` gövdesinde; biri `showSidebar` dalında, diğeri `else` dalında). **Her ikisine de** satır eklenir:
   ```swift
   switch route {
   case .orderHub:     router.pushOrderHub()
   case .trueMindHub:  router.pushTrueMind()      // + eklenen (İKİ YERDE)
   }
   ```
3. `MainFlowRouter.swift` — `case trueMind` + `pushTrueMind()` (FAZ 1b adım 21'de zaten var).

**Belge dili de daralır:** *"MainTabView değişmez"* → *"MainTabView'ın **rozet/PULSE kaynağı** değişmez"*; doğrulama adımı 12'nin "`MainTabView.swift` diff'te hiç yok" kriteri "yalnız bu iki satır" olarak yeniden yazılır.

---

_Kayıt disiplini: bu belge `TME_STREAK_DESIGN_V2.md`'nin yerine geçer. Sonraki sorgu turları bu dosyanın üstünde çalışır; her tur §0'a yeni bir alt bölüm ekler. Belge git ile versiyonlanır; her tur bir commit'tir._
