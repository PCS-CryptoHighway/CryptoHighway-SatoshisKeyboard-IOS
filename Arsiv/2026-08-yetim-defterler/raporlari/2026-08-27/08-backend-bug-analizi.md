# CryptoHighway Backend — Derinlemesine Bug Analizi (Statik + Lokal Canlı Test)

- **Tarih:** 2026-08-27
- **Kapsam:** `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer` (Node/TS + Express 5 + Prisma 6 + PostgreSQL + Redis/BullMQ)
- **Yöntem:** Bölüm 1 statik tarama (çekirdek + Prisma şeması elle; 60+ feature modülü modül-grubu bazında derin okuma), Bölüm 2 lokal canlı test (docker compose ile lokal Postgres+Redis; uzak kaynak KULLANILMADI).
- **Not:** `.env`/secret değerleri bu rapora yazılmadı. Hiçbir kaynak dosya değiştirilmedi (yalnız bu rapor yazıldı).
- **Durum:** TAMAMLANDI — statik tarama + lokal canlı test bitti.
- **Özet sayılar:** ~25 Kritik (K-16 ile), ~31 Orta (O-17 ile), ~20 Düşük; canlı test: API lokalde ayağa kalktı, 22 uç/senaryo denendi, 2 yeni canlı bulgu (CT-1, M-1) + 4 statik bulgu canlı doğrulandı.

> **DENETİM DÜZELTMESİ (2026-08-27, DÖRDÜNCÜ/son tur):** 2 kalem daha işlendi. **(a) K-16'nın KAPSAMI GENİŞLETİLDİ** — meta'sız beşinci canlı üye eklendi: `mission/mission.service.ts:173` (`withDrawFunds`, meta yok) → `increaseMissionEnergy` (`:148`) → `reconcileSignalPositions` (`:275`) → `POST /intel/execute` (`mission.route.ts:112`) → `app.ts:320` **koşulsuz mount**. Rapor bu fonksiyonu §9b'de yarış açısından işlemiş, denetim-defteri açısından hiç işlememişti. Aynı taramada **ZAYIF/K-16 ayrımı** kayda geçti: `applyMutation` kullanmayan 14 dosyanın üçü (`matching.engine.ts:227,244` · `refinement.service.ts:387` · `lfa.service.ts:315`) **meta GEÇİYOR** → `MemoryCoreTransaction` yazılıyor, K-16 değil. Meta'sız evren tam olarak **5 çağrı / 2 dosya**. **(b)** §10 kapsam tablosu: "Prisma şeması (129 model)" → **138 model** (129 bayat sürüm okumasıydı; 07 §4 zaten 138 diyordu — çelişki kapatıldı).
>
> **DENETİM DÜZELTMESİ (2026-08-27, ÜÇÜNCÜ tur):** İkinci eleştirmen turunda 2 kalem işlendi. **(a) K-16 EKLENDİ** — `activeMission` doktrin baypasının en büyük ve **tek bugün-canlı** örneği (4 para mutasyonu, 0 `applyMutation`, `/active-intel` koşulsuz mount). Nüans kayda geçti: çift-ödeme kapanları burada **doğru** kurulmuş; eksik olan yalnız denetim defteri, yani önleyici kontrol var, tespit edici kontrol yok. **(b) O-17 EKLENDİ** — 6 canlı modülde şema doğrulaması yok; ancak eleştirmenin "6'sı da korumasız, ör. `daily-challenge.controller.ts:55` P1X harcayan korumasız yol" formülasyonu **doğrulanmadı ve düzeltildi**: 6 modülün 5'i elle savunuyor (`daily-challenge` 5 alanın 5'ini doğruluyor ve `X-Admin-Secret` kapılı), tek gerçek boşluk `v3-apple`. Bulgu, "korumasız girdi" yerine "savunma dağınık ve eşitsiz" olarak yeniden yazıldı. **(c)** `'ADMIN'` literali 136 → **137** satır.
>
> **DENETİM DÜZELTMESİ (2026-08-27, ikinci tur):** Bu rapor bir eleştirmen turundan geçti. Değişenler: (a) **iki yeni KRİTİK eklendi** — K-14 (yetki modeli fiilen ölü: `ADMIN` rolü hiç yaratılmıyor, 87 admin kapısı ulaşılamaz) ve K-15 (`photon/mergefall` çift P1X mint); (b) K-14'ün ikinci yüzü olarak `permission.service.ts:31` koşulsuz SUPER_ADMIN baypası kayda geçirildi; (c) **K-10 şiddeti düşürüldü** (latent kovasına taşındı), **O-8 şiddeti Orta → Düşük'e indirildi**; (d) **kapsam iddiası hatalıydı** — "60+ modülün tamamı tarandı" denmişti, kapsam tablosunda hiç geçmeyen **11 modül / ~6.300 satır** vardı; ayrıca `photon` gerçekten eksikti ve **oradan bir kritik çıktı**, yani "kritik bir açık işaretlenmedi" dürüstlük notu yanlıştı; (e) `schema.prisma` 3681 → **3689** satır.

---

## 1) KRİTİK BULGULAR

### K-14. 🔴 [KRİTİK] Yetki modeli fiilen ÖLÜ — `ADMIN` rolü hiç yaratılmıyor, 87 admin kapısı kalıcı ulaşılamaz

> **Bu bulgu ilk turda kaçtı.** Rapor bu sorunun **tek bir örneğini** görmüştü (`marketplace/pair/trade.pair.route.ts:103`, bölüm 9a'da "yanlış imza" diye ORTA işaretlenmiş) ama **sistemik olduğunu görmemişti.** Sorun bir route'un imza hatası değil; rol tablosunun kendisi.

**Ölçülen kanıt — dört seed dosyasının TAMAMI:**

| Dosya | İçerik | Sonuç |
|---|---|---|
| `src/seed/role.seed.json` | **Yalnız 2 rol:** `role-super-admin` / `SUPER_ADMIN`, `role-user` / `USER` | **`ADMIN` rolü YOK** |
| `src/seed/userrole.seed.json` | **12 satır, 12'si de `roleId: "role-user"`** | Hiçbir kullanıcı SUPER_ADMIN değil, hiçbiri ADMIN değil |
| `src/seed/permission.seed.json` | **Yalnız 3 izin:** `user/OWN_READ`, `user/OWN_UPDATE`, `user/OWN_DELETE` | `configuration/*`, `storeProduct/CREATE`, `featureFlag/WRITE` … hiçbiri tanımlı değil |
| `src/seed/rolepermission.seed.json` | **3 satır, üçü de `role-user`** | SUPER_ADMIN'e bağlı tek izin satırı yok |

`ADMIN` string'i kod tabanında **hiçbir yerde yaratılmıyor** — ne seed'de, ne migration'da, ne bir `role.create` çağrısında. Yalnızca *tüketiliyor*.

**Tüketim ölçümü:** `'ADMIN'` literali `src/**/*.ts` içinde **137 satırda** geçiyor (41 dosya). *(2. denetim turunda yeniden sayıldı: `grep -rn "'ADMIN'" src/ --include='*.ts' | wc -l` → 137; önceki 136 değeri bir satır eksikti.)* Bunların **87'si bir yetki kapısı** (`requirePermission(...)` / `ensurePermission(...)` / `allowRoles:`) ve o kapıların rol listesinde **`ADMIN` tek seçenek** — yani `'USER'` da `'SUPER_ADMIN'` de listede yok:
```
src/features/configuration/configuration.service.ts:22   ensurePermission('configuration/CREATE', { allowRoles: ['ADMIN'] });
src/features/configuration/configuration.service.ts:42   ensurePermission('configuration/UPDATE', { allowRoles: ['ADMIN'] });
src/features/configuration/configuration.service.ts:60   ensurePermission('configuration/DELETE', { allowRoles: ['ADMIN'] });
src/features/configuration/feature-flag.service.ts:141   ensurePermission('featureFlag/WRITE',    { allowRoles: ['ADMIN'] });
src/features/role/role.route.ts:72/137/143/149/155       requirePermission('role/CREATE|UPDATE|DELETE|READ', ['ADMIN'])
src/features/p1xelScore/p1xelScore.route.ts:59           requirePermission('pnl/SNAPSHOT', ['ADMIN'])
… (toplam 87)
```
Kapsanan yollar arasında: `storeProduct/CREATE|UPDATE|DELETE`, `configuration/*`, `featureFlag/READ|WRITE`, `category/*`, `game/*`, `item/*`, `role/*`, `permission/*`, `pnl/SNAPSHOT`.

**Kaçış yolu var mı? Üçü de kapalı:**
1. **`SUPER_ADMIN` baypası** (`permission.service.ts:31`, bkz. K-14b) her kapıyı açardı — ama `userrole.seed.json`'da **SUPER_ADMIN'i olan tek kullanıcı yok** (12/12 `role-user`).
2. **Explicit izin** (`ctx.permissions.includes(permission)`) çalışırdı — ama `permission.seed.json` yalnız 3 `user/OWN_*` izni tanımlıyor; `configuration/CREATE` gibi bir izin **satırı hiç mevcut değil**, dolayısıyla kimseye atanamaz.
3. **Çalışma zamanında rol atama** — tek uç `POST /roles/assign` (`role.route.ts:249`, kendisi `['SUPER_ADMIN']` kapılı) ve `role.route.ts` **`app.ts`'e hiç mount edilmemiş** (bölüm 7'de zaten "mount edilmemiş" diye yazılmış, ama sonucu bağlanmamıştı). `permission.route.ts` de mount edilmemiş. Yani rol/izin **yaratmanın ve atamanın API yolu yok.**

**Sonuç:** Sistem "ya tanrı modu ya hiç" durumunda ve şu an **hiç** tarafında. Tüm admin YAZMA yolları (ürün yaratma, konfigürasyon, feature flag, kategori, oyun tanımı, rol yönetimi) **kalıcı olarak erişilemez** — elle DB'ye INSERT atılmadan açılamaz. Bu aynı zamanda bu raporun bazı bulgularının şiddetini de değiştirir (bkz. K-10 düzeltmesi).

**İkinci sonuç — "yanlış güvenlik hissi":** 87 kapı okunduğunda "burası admin korumalı" izlenimi veriyor; gerçekte hiçbiri test edilebilir durumda değil, dolayısıyla bu kapıların arkasındaki kodun doğruluğu **hiç doğrulanmamış**. Bir gün `ADMIN` rolü seed'e eklendiğinde 87 yolun tamamı aynı anda ilk kez canlıya çıkar.

### K-14b. `permission.service.ts:31` — koşulsuz SUPER_ADMIN baypası (aynı kökün ikinci yüzü)

```ts
// src/core/services/permission.service.ts:30-31
  // 1) Süper admin
  if (ctx.roles.includes('SUPER_ADMIN')) return true;
```
`checkPermission` daha izin adına, sahipliğe (`ownerId`), `allowRoles`'a **bakmadan** `true` dönüyor. Aynı kalıp `:114`'te (`requireRole` yolu) tekrar ediyor. Yani `RolePermission` tablosu SUPER_ADMIN için **hiç okunmuyor** — izin modelinin ince taneli tarafı bu rol için tamamen devre dışı.

- **Neden bulgu:** K-14 ile birleşince yetki modeli iki uçlu hale geliyor — ya sınırsız (SUPER_ADMIN, hiçbir izin satırı gerekmez, denetlenemez) ya da tamamen kapalı (herkes; ADMIN yok). Aradaki tüm kademe (izin bazlı, en az yetki) **fiilen kullanılmıyor**: `permission.seed.json`'ın 3 satırlık olması bunun kanıtı — tablo doldurulmamış çünkü hiç gerekmemiş.
- **Ayrıca denetim boşluğu:** SUPER_ADMIN'in geçtiği kapı loglanmıyor; "hangi izinle geçti" sorusunun cevabı yok (`return true` erken çıkışlı).
- **Dürüstlük notu:** Bu dosya ilk turda kapsam tablosunda **"Elle tam okuma ✔ %100"** işaretlenmişti (çekirdek satırı) — ama bu yapı rapora yazılmamıştı. Yani "%100 okundu" işareti, "%100 rapor edildi" anlamına gelmiyormuş. Kapsam tablosunun bu ayrımı yapmaması ayrı bir kusur (bkz. bölüm 10 düzeltmesi).

### K-15. 🔴 [KRİTİK] `photon/mergefall`: ÇİFT P1X MINT + audit defteri dışı ödül + istemci-güvenli skor

> **Bu modüle ilk turda HİÇ BAKILMAMIŞTI.** `photon` (2.953 satır) kapsam tablosunda "◐ ~%70" kutusunda duruyordu ve o kutunun altına *"kritik bir açık işaretlenmedi"* yazılmıştı. **Yanlıştı** — modül açıldığında ilk okumada çıkan bulgu bu.

**(a) Çift mint — `mergefall.service.ts:79-118` (`finishMergefall`):**
```ts
const mergefall = await tx.mergefall.findUnique({
  where: { id: mergefallId, status: MergefallStatus.ACTIVE },   // ← durum OKUNUYOR
});
if (!mergefall) throw new HttpError(404, 'Mergefall not found');
…
const updated = await tx.mergefall.update({
  where: { id: mergefall.id },                                   // ← KOŞULSUZ yazılıyor
  data: { status: MergefallStatus.FINISHED, finishedAt: new Date(), score: mergefall.scoreSnapshot },
});
await depositFunds(tx, { userId, amount: updated.score });        // ← para
```
Durum `findUnique` ile okunuyor, `update` ise **koşulsuz** (`updateMany({ where: { id, status: ACTIVE } })` + `count === 0 → throw` DEĞİL). READ COMMITTED altında eşzamanlı iki `finish` isteği **ikisi de** satırı `ACTIVE` görür, ikisi de `update`'i geçer, ikisi de `depositFunds` çağırır → **aynı koşu için P1X iki kez basılır.** İstemcinin tek yapması gereken `POST …/finish`'i iki kez paralel atmak.

Bu, raporun **kendi "DOĞRU KURULMUŞ" listesinde** övdüğü kalıbın ihlali: *"leverage kapatma/harvest çift-ödeme kapanları (`updateMany where status:OPEN + count===0 throw`)"*. Aynı depoda doğru desen var, bu hat almamış.

**(b) Ekonomi doktrini ihlali (üç katman birden eksik):** `depositFunds` doğrudan çağrılıyor — `applyMutation` YOK, `idempotencyKey` YOK, `EconomyMutation` audit satırı YOK. Bu, raporun `reward/reward.service.ts:21-37` ve `lfa.service.ts:257,455` için zaten işaretlediği doktrin ihlalinin **birebir aynısı**; photon taranmadığı için o başlığa dahil edilememişti. Sonuç: çift mint gerçekleştiğinde defterde izi bile kalmaz — `MemoryCoreTransaction` yazılmaz, sonradan tespit/geri alma yolu yok.

**(c) İstemci-güvenli skor — `mergefall.service.ts:47-76` (`submitMergefallScore`):**
```ts
const { mergefallId, userId, tier } = validate(submitMergefallScoreCommandSchema, cmd);
…
data: { scoreSnapshot: { increment: MERGEFALL_TIER_SCORES[tier] } }
```
`tier` **istemciden** geliyor; sunucu tarafında oyun durumu doğrulaması yok, çağrı sayısı sınırı yok. İstemci en yüksek `tier`i istediği kadar gönderip `scoreSnapshot`'ı **sınırsız** şişirir; `finishMergefall` o skoru doğrudan `depositFunds` tutarına çevirir. Yani (a)'ya gerek bile kalmadan **tek çağrıyla keyfi miktarda P1X**.
Deponun kendisi bunu biliyor — `src/app.ts:265-267`:
> `// KALAN GERÇEK AÇIK: skorlama hâlâ istemci-güvenli ('submit-score'/'mine' istemcinin bildirdiği değeri alır). LFA-only launch'ta gate KALIR; re-enable için sunucu-otoriter skorlama ön koşuldur.`

**(d) Aynı desen iki kardeş serviste daha:**
- `src/features/photon/room/room.service.ts:723` — oda bitişinde `room.players.map(player => depositFunds(tx, { userId: player.userId, amount: rewardPerPlayer }))`; ödül `activePlayerCount × tier × dimension` ile hesaplanıyor, yine `applyMutation`/idempotency yok. Burada çift mint **oyuncu sayısı kadar katlanır**.
- `src/features/photon/fightarena/fight-arena.service.ts:246` — `fightArena.update` koşulsuz (`status: COMPLETED` yazımı guard'sız), hemen ardından kazanana `depositFunds`. Aynı çift-finish yarışı.

**Şiddet ve tahliye:** Şu an `photon` router'ı `LFA_ONLY_LAUNCH` gate'i arkasında mount edilmiyor (`app.ts:268-270`) → **latent**, bugün canlıda sömürülemez. Ancak (1) gate bir env değişkeni (tek satırlık operasyonel karar), (2) gate açıldığı gün üç servis birden aynı anda canlıya çıkar, (3) K-1/p2p ile birlikte "gate arkasında biriken kritik borç" kovasının en pahalı kalemi. **Ön koşul olarak yazıya geçirilmeli:** photon re-enable, sunucu-otoriter skorlama + `updateMany` guard'ı + `applyMutation` zinciri tamamlanmadan yapılamaz.

### K-16. 🔴 [KRİTİK] Denetim defteri yazmayan CANLI para mutasyonları — `activeMission` (4 çağrı) + `mission.service.ts:173` (1 çağrı)

> **Bu bulgu iki turda da kaçtı.** Rapor bu ihlal sınıfını `reward`, `lfa`, `photon` ve `daily-challenge` için doğru işaretlemişti — ama **en çok para akıtan ve gate arkasında OLMAYAN** hattı listelememişti. Diğerlerinin hepsi ya latent (photon: `LFA_ONLY_LAUNCH`) ya da dar yollar; bu hat kaldıraç ürününün ana damarı.
>
> **ÜÇÜNCÜ TURDA KAPSAM GENİŞLETİLDİ:** bulgu ilk yazımında yalnız `activeMission.service.ts`'i kapsıyordu. `applyMutation` kullanmayan 14 dosyanın tamamı tarandığında **beşinci bir canlı üye** çıktı: `mission/mission.service.ts:173`. Aynı tarama, meta'sız olan ile meta geçen çağrılar arasındaki ayrımı da netleştirdi (aşağıdaki ikinci tablo).

**Ölçüm — meta'SIZ çağrılar (ne `EconomyMutation` ne `MemoryCoreTransaction` yazılıyor):**

| Dosya:Satır | Çağrı | Ne yapıyor |
|---|---|---|
| `leverage/activeMission/activeMission.service.ts:101` | `withDrawFunds(tx, { userId, amount: parsed.baseEnergy, source:'RESERVED', pool })` | Pozisyon açılışında teminat düşümü |
| `leverage/activeMission/activeMission.service.ts:233` | `depositFunds(tx, { userId, amount: pnl, source:'BALANCE' })` | Kâr hasadı ödemesi |
| `leverage/activeMission/activeMission.service.ts:397` | `depositFunds(tx, …)` | Pozisyon kapanış ödemesi |
| `leverage/activeMission/activeMission.service.ts:877` | `depositFunds(tx, …)` | Toplu kapanış / iade ödemesi |
| **`mission/mission.service.ts:173`** | `withDrawFunds(tx, { userId, amount: params.addEnergy, source:'BALANCE', pool:'MAIN' })` | **Pozisyon büyütmede (scale-in) P1X düşümü — 3. turda eklendi** |

`activeMission.service.ts` içinde `applyMutation` sayımı: **0** (`grep -c applyMutation` → 0). Beş çağrının hiçbirinde `meta` alanı geçmiyor, dolayısıyla **`idempotencyKey` de yok**. Sonuç: bu beş para hareketinin hiçbiri için ne bir `EconomyMutation` ne de bir `MemoryCoreTransaction` satırı yazılıyor.

**Beşinci üyenin canlılık zinciri (koşulsuz, gate yok):**
`mission.service.ts:173` ← `increaseMissionEnergy` (`mission.service.ts:148`) ← `reconcileSignalPositions` (`mission.service.ts:275`) ← `POST /intel/execute` (`mission.route.ts:112`) ← `app.ts:320` → `app.use('/intel', missionRouter);` **koşulsuz mount** (`LFA_ONLY_LAUNCH` sarmalayıcısının dışında). Rapor bu fonksiyonu §9b'de **yarış/idempotency** açısından zaten işlemişti (`mission.service.ts:210-306`, çift `/intel/execute` → çift pozisyon); **denetim-defteri açısından hiç işlememişti.** İki kusur aynı fonksiyonda üst üste binmektedir: çift çekim mümkün **ve** çift çekimin izi kalmıyor — K-16'nın en kötü kombinasyonu bu satırdadır.

**ÖNEMLİ AYRIM — meta GEÇEN çağrılar K-16 DEĞİL (ZAYIF sınıf):** `applyMutation` kullanmayan 14 dosya tarandığında üçünün `withDrawFunds`/`depositFunds` çağrılarına **üçüncü argüman olarak `meta` geçtiği** görüldü. Bu çağrılar `applyMutation` zincirinden (kilit + pool + `idempotencyKey`) yoksundur, ama **`MemoryCoreTransaction` satırı yazarlar** → tespit edici kontrol kısmen vardır. Bunları K-16 ile aynı kovaya koymak ölçümü şişirir:

| Dosya:Satır | meta? | Yazılan defter | Sınıf |
|---|---|---|---|
| `marketplace/engine/matching.engine.ts:227` | ✔ (`TRADE_BUY`, `referenceId: trade.id`) | `MemoryCoreTransaction` | **ZAYIF** — `applyMutation` yok, ama iz var |
| `marketplace/engine/matching.engine.ts:244` | ✔ (`TRADE_SELL`) | `MemoryCoreTransaction` | **ZAYIF** |
| `refinement/refinement.service.ts:387` | ✔ (`REFINEMENT_COST`, `referenceId: targetItem.id`) | `MemoryCoreTransaction` | **ZAYIF** |
| `lfa/lfa.service.ts:315` | ✔ (`WITHDRAW`, `referenceType:'LFA_ONEGETSU'`) | `MemoryCoreTransaction` | **ZAYIF** |
| `activeMission.service.ts:101,233,397,877` + `mission.service.ts:173` | ✖ **YOK** | **hiçbiri** | 🔴 **K-16** |

Yani meta'sız canlı mutasyon evreni **tam olarak 5 çağrı / 2 dosyadır**; gerisi zayıf ama kör değildir.

**GATE ARKASINDA DEĞİL — canlı:** `src/app.ts:317` → `app.use('/active-intel', activeMissionRouter);` **koşulsuz**. K-1 (`v3-exchange`, `:314-316`) ve K-15 (`photon`, `:268-270`) `LFA_ONLY_LAUNCH` sarmalayıcısının içindeyken bu satır sarmalayıcı dışında. Yani rapordaki doktrin-ihlali ailesinin **tek bugün-canlı üyesi** budur ve aynı zamanda en büyüğüdür.

**ÖNEMLİ NÜANS — bu bir çift-ödeme bulgusu DEĞİL:** Çift-ödeme kapanları bu dosyada **DOĞRU kurulmuş** ve bunu kayda geçirmek gerekir:
- `:208-226` — `tx.activeMission.updateMany(...)` ile koşullu işaretleme, `if (isaretlendi.count === 0) { … continue; }` ile kaybeden yarış atlanıyor.
- `:404-414` — aynı desen (`updateMany` + `updatedCount.count === 0`).
- `:847-866` — aynı desen (`kapandi.count === 0 → continue`).
- Dosyanın kendi yorumları (`:178-193`) bu kusurun 2026-08-22'de bilinçli olarak kapatıldığını, düzeltmenin "önce koşullu işaretleme, sonra ödeme" sıra tersine çevirmesi olduğunu ve `settledP1x: { increment }`'in kurtarmadığını açıkça anlatıyor. Yani ekip bu sınıfı **anlamış ve çözmüş.**

**Eksik olan tek şey DENETİM DEFTERİ — ve asıl bulgu bu:** Kapanlar bir çift-mint'i *önler*, ama defter onu *görünür kılar*. Burada defter yok. Somut sonuç: **K-15 sınıfı bir çift-mint bu hatta gerçekleşirse (yeni bir kod yolu eklenerek, bir kapan atlanarak ya da bir migration sırasında) tespit yolu yoktur.** `EconomyMutation` tablosunda satır olmadığı için "bu kullanıcıya bu pozisyon için kaç kez ödendi" sorusu sorulamaz; mutabakat, geri alma ve olay sonrası inceleme yapılamaz. Kapanlar **önleyici** kontroldür, defter **tespit edici** kontroldür — burada ikinci savunma katmanı tamamen yok, üstelik ürünün en çok para taşıyan hattında.

- **Şiddet gerekçesi:** Latent değil (canlı), hacim yüksek (kaldıraç ana akışı), ve K-2'nin aggregate/pool drift'i ile birleşince bakiye anormalliğinin **kaynağı bulunamaz** hale gelir — drift mi, çift ödeme mi, hangi pozisyondan geldi sorularının cevabı defterdedir, defter yoktur.
- **Düzeltme sınıfı:** Beş çağrıyı `applyMutation` zincirine almak (pozisyon id + eylem türünden türetilen `idempotencyKey` ile). `activeMission`'ın dördünde kapanlar zaten doğru olduğu için bu **davranış değiştirmez**, yalnız iz bırakır; `mission.service.ts:173`'te ise `idempotencyKey` aynı zamanda §9b'deki çift-`/intel/execute` yarışını da kapatır — orada düzeltme hem iz bırakır hem davranışı düzeltir.

### K-1. `v3-exchange`: çift satış race'i + cüzdan fasadını baypas + item kaybı (latent, gate arkasında)
`src/features/v3-exchange/exchange.service.ts` — bu modül `LFA_ONLY_LAUNCH !== 'false'` iken mount edilmiyor (`src/app.ts:314-316`), yani bugün canlıda kapalı; ancak yeniden açıldığı gün aşağıdakilerin tamamı canlıya çıkar:
- **Çift satış (race):** `exchange.service.ts:33-46` — `status !== 'LISTED'` kontrolü transaction DIŞINDA; iki eşzamanlı alıcı aynı emri geçebilir. Transaction içinde `exchangeOrder.update` koşulsuz (`updateMany + where status:'LISTED'` değil) → item iki kez yaratılır, satıcıya iki kez ödenir, iki alıcıdan da para düşülür.
- **Cüzdan fasadı baypası (doktrin ihlali):** `exchange.service.ts:48-57` — `MemoryCore.p1xBalance` aggregate kolonuna doğrudan `increment/decrement`; `EconomyService.applyMutation`/`depositFunds` zinciri (kilit + pool + tx log + idempotencyKey) tamamen atlanıyor. Cüzdan okuması (`getMemoryCoreByUserId`, memoryCore.service.ts:266) pool toplamından hesaplandığı için alıcının HARCANABİLİR bakiyesi hiç düşmez → pratikte bedava item + kalıcı aggregate/pool desync.
- **Bakiye kontrolü yanlış kaynaktan:** `exchange.service.ts:39` — kontrol, zaten drift'li olan aggregate `p1xBalance` üzerinden (bkz. K-2); ayrıca kontrol tx dışında → TOCTOU, eşzamanlı iki alımla negatif bakiye.
- **Item kaybı:** `exchange.service.ts:16` — `listObject` `userItem.delete` yapar; `UserItem.quantity > 1` yığın ise TÜM yığın silinir, satışta alıcıya `quantity: 1` (default) ve `level: 0` yaratılır (`:60-66`) → hem adet hem refinement seviyesi kaybolur.
- **Satın alma çökmesi:** `exchange.service.ts:60-66` — alıcıda aynı `(userId, itemId, level=0)` satırı zaten varsa `user_item_unique_user_item` unique ihlali (P2002) → 500, alım imkânsız.
- **İptal yolu yok:** serviste yalnız `listObject`/`buyObject` var; satıcı listelemeyi geri alamaz → item süresiz rehin.

### K-2. `MemoryCore` aggregate ↔ pool bakiyesi desync: reserve/release dual-write eksik
`src/features/memoryCore/memoryCore.service.ts` — `withdrawFromPool` (:376-384), `depositToPool` (:433-441) ve `forceWithDrawFunds` (:667-677) pool satırıyla birlikte `MemoryCore.p1xBalance/p1xReserved` aggregate kolonlarını da günceller ("dual-write"). Ancak:
- `reserveFromPool` (:522-558) ve `releaseToPool` (:576-637, MAIN fallback dahil) YALNIZ `MemoryCorePoolBalance` satırını günceller; aggregate'e dokunmaz.
- Sonuç: her rezervasyonda aggregate `p1xBalance` şişer; rezerv, `withDrawFunds(source:'RESERVED')` ile uzlaştığında aggregate `p1xReserved` hiç artmamışken azaltılır → **negatife düşer** ve `p1xBalance` kalıcı olarak gerçek değerin ÜZERİNDE kalır.
- Bu drift'li aggregate'i OKUYAN yerler: `v3-exchange/exchange.service.ts:39` (bakiye KONTROLÜ), `daily-challenge/daily-challenge.service.ts:368` (oyuncuya dönen `newBalance`), `lfa/lfa.controller.ts:97-98`, `p1xelScore.service.ts:203`. Yani oyuncuya yanlış bakiye gösterme + (gate açılırsa) yanlış bakiyeyle satın alma onayı.
- Öneri sınıfı: reserve/release'e aynı dual-write'ı eklemek YA DA aggregate kolonları tamamen bırakıp tüm okumaları pool toplamına almak.

### K-3. Abonelik iade edildiğinde verilen ödüller GERİ ALINMIYOR (sınırsız tekrarlanabilir gelir kaybı)
`src/features/subscription/subscription.service.ts:191-234` (REVOKE/REFUND dalı) + `src/features/refund/refund.service.ts:426`. Abonelik satın alması `Purchase` satırı YAZMIYOR (yalnız `UserSubscription`); dolayısıyla iade webhook'unda `processAppleRefund` eşleşecek consumable `Purchase` bulamaz (`refund.apple.no_consumable_purchase` → null). Kod tabanında `SubscriptionGrantLog`'u tersine çeviren tek satır yok. Somut sonuç: Ultimate ($44.99) alan oyuncu ~225.000 Gold + master/parşömen alır, Apple'dan iade eder, hepsini korur. Kataloğun en pahalı ürününde tekrarlanabilir. **Bu raporun EN AĞIR ekonomi bulgusu.**

### K-4. `Refund.purchaseId @unique` ↔ `reversedAt` mantığı çelişiyor (gerçek re-iade imkânsız)
`src/features/refund/refund.service.ts:72` "reversedAt damgalı iade yeni iadeyi engellemez" der ve 409 kapısını buna göre kurar; ancak şema `Refund { purchaseId @unique }` (schema.prisma:2046). REFUND_REVERSED sonrası GERÇEK bir iade geldiğinde `tx.refund.create` P2002 alır → tüm `$transaction` geri alınır → item düşümü de iptal olur. Sonuç: para iade edilir, item oyuncuda kalır, Apple sonsuz retry'a düşer. Doğrulandı (kod satır 72 + şema satır 2046 çelişkili).

### K-5. Refund yolunda atomik olmayan read-modify-write (grant silme / çift kredi)
`src/features/refund/refund.service.ts:120` (GOLD), `:223`/`:321` (ITEM/PACK), `:764` (reverseRefund kredi). Örn. `newGoldQty = (goldUserItem?.quantity ?? 0) - decBy` okunup `update({data:{quantity:newGoldQty}})` yazılıyor — atomik `decrement` değil. Okuma-yazma penceresinde araya giren bir grant (atomik `increment`) tamamen silinir; READ COMMITTED bunu engellemez. PACK dalı N kez döngüde tekrarladığı için pencere daha da geniş. Aynı serviste P1X tarafı (`forceWithDrawFunds`) satır kilidiyle DOĞRU yapıyor — item tarafı almamış. Doğrulandı (satır 120 okundu).

### K-6. `reverseRefund` idempotency transaction dışında → çift kredi
`src/features/refund/refund.service.ts:754,764`. `purchase.refund.reversedAt` kontrolü `$transaction`'dan önce; `reversedAt` üzerinde koşullu update/unique yok. Eşzamanlı iki REFUND_REVERSED (Apple retry + elle) ikisi de `reversedAt===null` görür, ikisi de `kredile()` çalıştırır → item/gold iki kez geri yüklenir.

### K-7. Google iade webhook'u TÜM hataları yutup 200 dönüyor → iade kalıcı kaybı
`src/features/refund/refund.controller.ts:165` — `catch { logger.error(...); res.status(200).send('OK - Error logged'); }`. Pub/Sub 200'ü ACK sayar, bir daha göndermez. `processGoogleRefund` DB hatası/409 attığında iade kalıcı kaybolur. Apple tarafında (subscription.service.ts) aynı sınıf için "2xx olmayan dön ki retry olsun" doğru yazılmış — bu dosyada ters.

### K-8. Ödeme sağlayıcı `NODE_ENV !== 'production'` iken fail-open mock
`src/features/store-provider/index.ts:8` + `mock.adapter.ts:42`. Production dışı her ortamda `MockStoreAdapter` devrede; `validatePurchase` "fail"/"invalid" içermeyen HER receipt için `isValid:true` döner. Staging gerçek DB'ye bakıyorsa ya da prod'da `NODE_ENV` yanlış set edilirse her kullanıcı bedava sınırsız Gold/pack/abonelik alır.

### K-9. Ham receipt / purchaseToken düz metin loglanıyor ve DB'de saklanıyor
`src/features/purchase/purchase.service.ts:126,583,679` — `receipt`/`command`/`data` loglanıyor; logger redaksiyon seti (`core/config/logger.ts`) `receipt` içermiyor → maskelenmez. Google yolunda `receipt = purchaseToken` (canlı yetki sırrı). Ayrıca `Purchase.receipt` şemada ham `@db.Text`. refund.service aynı iş için `maskSecret` kullanıyor; purchase yolu almamış.

### K-10. `deleteStoreProduct` mali kayıtları cascade ile siliyor **(latent, gate arkasında — şiddet DÜŞÜRÜLDÜ)**

> ⚠ **ŞİDDET DÜZELTMESİ.** İlk tur bunu koşulsuz "Kritik" yazmıştı. Yanlış kova: `deleteStoreProduct` `ensurePermission('storeProduct/DELETE', { allowRoles: ['ADMIN'] })` kapısının arkasında ve **`ADMIN` rolü kod tabanında hiç yaratılmıyor** (K-14). Yani uç **bugün fiilen çağrılamaz** — ne bir oyuncu, ne bir operatör, ne de yanlışlıkla bir script. K-1 (`v3-exchange`, `LFA_ONLY_LAUNCH` gate'i) ve p2p ile aynı **"latent, gate arkasında"** kovasına taşındı.
>
> **Neden yine de kritik olarak listede kalıyor:** kova değişti, kalem değişmedi. K-14 çözüldüğü gün (ki çözülmesi gerekiyor — 87 admin yolu bugün ölü) bu uç **aynı anda** açılır ve ilk `DELETE /store-products/:id` çağrısı geri alınamaz veri kaybı üretir. Yani K-14'ün düzeltmesi, K-10'un düzeltmesini **ön koşul** yapar. Bu bağımlılık yazıya geçirilmiştir.

`src/features/store-product/store-product.service.ts:90` — `storeProduct.delete()`. Zincir: `TopUp/CaravanItem.storeProduct onDelete:Cascade` → `Purchase.topup/caravanItem Cascade` → `Refund.purchase Cascade`. Tek `DELETE /store-products/:id` o ürünün tüm satın alma+iade geçmişini yok eder. `SubscriptionPlan` tarafı bilerek `SetNull`'a çevrilmiş (schema yorumu "audit HIGH"), TopUp/CaravanItem kolu atlanmış. `PurchaseArchive`'ın varlık gerekçesiyle çelişir.

### K-11. Chat: yetkisiz DM/parti dinleme ve okuma (IDOR üçlüsü)
- `src/sockets/wssOnline.ts:565-576` + `src/features/chat/chat.socket.ts:101-146` — `chat:subscribe` istemcinin `channels` dizisine yazdığı HERHANGİ bir string'i kontrolsüz kabul eder. `dmKey()` deterministik (`dm:<uidA>|<uidB>`, sıralı) ve `senderId` dünya sohbetinde açık → iki UID öğrenen saldırgan `dm:uidA|uidB`'ye abone olup o iki kişinin tüm canlı DM'lerini alır.
- `src/features/chat/chat.controller.ts:92-94` — `GET /chat/history?channel=party:<roomId>` parti üyeliğini denetlemez; schema yorumu "serviste denetlenir" der, denetlenmez.
- `src/features/chat/chat.socket.ts:176` — `handleChatHistory` parti üyeliğini denetlemez, bilinmeyen kanal sessizce `world`'e düşer (HTTP tarafında bilerek düzeltilen kusur WS'te duruyor).

### K-12. Hesap silme 22 FK'sız tabloyu temizlemiyor (artık PII + gizlilik taahhüdü ihlali)
`src/features/user/user.service.ts:251-319`. `pruneGuestUser` (`guest-prune.service.ts:130`) `FKLESS_USER_TABLES` listesini açıkça siler; normal `deleteUser` bu listeye hiç dokunmaz. Gerçek kullanıcı silindiğinde `EconomyMutation`, `AnalyticsEvent`, `UiErrorLog`, `UserSeasonProgress`, `UserExperiment`, `UserSegment`… satırları `userId` ile yaşamaya devam eder. `guest-prune.service.ts:12` tuzağı açıkça yazmış ama düzeltme yalnız misafir yoluna uygulanmış; `deleteUser` yalnız `purchaseIncident`'i kimliksizleştiriyor.

### K-13. `identity-claim`: ilk isim hakkı yarışta çoğalıyor (bedava rename)
`src/features/user/identity-claim.service.ts:160-186`. `isFirstNaming = user.identityNamedAt === null` okunup `update` KOŞULSUZ yazılıyor (guard `updateMany({where:{identityNamedAt:null}})` değil). Eşzamanlı N istek hepsi `null` görüp bedava isim alır, Gold merdiveni (100→250→500→1000) atlanır. Bedelli dalda da (`:191-209`) `renameCount` tx dışında okunup iki istek 100 Gold öder (doğrusu 100+250); üstelik `idempotencyKey` ikisinde de aynı → `applyMutationTx` ikinciyi `replayed` sayıp audit satırını atlar ama Gold zaten düşmüştür (defter izi kaybı). Doğru desen aynı depoda (`cosmetic-purchase.service.ts:89` advisory lock) var, burada yok.

---

## 2) ORTA BULGULAR

### O-1. Zod `validator` doğrular ama DÖNÜŞTÜRMEZ
`src/core/middlewares/validator.ts:12` — `schema.parse(req)` sonucu ATILIYOR; handler'lar ham `req.body/query`'yi okumaya devam ediyor. `z.coerce`/`transform`/`default` kullanan şemalarda doğrulanan değer ile kullanılan değer farklı olabilir; fazladan alanlar da strip edilmez (mass-assignment yüzeyi, `data: req.body` yazan handler varsa tehlikeli).

### O-2. `applyMutationTx` idempotency: eşzamanlı replay'de P2002 → oyuncuya 500
`src/features/memoryCore/economy.service.ts:173-183` — idempotency "önce findUnique sonra create" ile; İKİ EŞZAMANLI aynı-key isteği ikisi de findUnique'ten boş geçer, ikinci `economyMutation.create` unique ihlaliyle patlar. Transaction geri alındığı için **çift grant OLMAZ** (doğru), ama ikinci istek `replayed:true` yerine yakalanmamış P2002 → 500 alır. P2002'yi yakalayıp ilk kaydı dönmek gerek.

### O-3. `updateSubscriptionStatus` check-then-insert → Apple sonsuz retry
`src/features/subscription/subscription.service.ts:437-490` — `findUnique({originalTransactionId})` sonra `create`. `originalTransactionId @unique` olduğu için eşzamanlı iki webhook'ta ikinci P2002 → `prismaProblems` 409 → controller 2xx dönmez → Apple sonsuz retry. `upsert` olmalıydı.

### O-4. `purchase` idempotent-hit dalı REFUNDED durumuna bakmıyor
`src/features/purchase/purchase.service.ts:391-435` — `existingPurchase` REFUNDED olsa bile `{...existingPurchase, delivered:false}` dönüyor; istemci "işlendi" sayıp transaction'ı finish eder, iade edilmiş işlem "başarılı" görünür. REFUNDED'da ayrı kod dönmeli.

### O-5. Refund kaynak eşleştirme `findFirst + OR` sıralamasız → yanlış Purchase iade edilebilir
`src/features/refund/refund.service.ts:426,846` — üç koşuldan biri `{originalTransactionId}` birden çok satıra uyabilir (boş-dize sentinel'i K-9'la birleşince). `orderBy` yok → hangi Purchase'ın iade edileceği DB planına kalıyor.

### O-6. `originalTransactionId ?? ''` boş dize sentinel'i (yanlış eşleşme yüzeyi)
`src/features/purchase/purchase.service.ts:474` — Apple/Google original vermezse boş dize yazılıyor; refund/reverse/consumption üçü de `{originalTransactionId}` ile `findFirst` yapıyor → boş dize taşıyan tüm satırlar aynı kovaya düşer. `null` yazılmalı (kolon nullable).

### O-7. Refund askı (suspend) kaldırma yalnız `UserItem`'a bakıyor, P1X borcunu görmüyor
`src/features/refund/refund.service.ts:611,820` — PACK dalı "herhangi bir negatif item" ile alakasız iadeyi askıya sürükleyebilir; `halaBorclu` sorgusu `memoryCore` P1X negatifliğini kontrol etmediği için P1X borçlusu hatalı askıdan çıkar. Askı `auth.ts` üzerinden hesabı komple kilitler, geri alma yolu dar.

### O-8 → **D-8. `transferUserItem`'da tekrarlayan (redundant) sahiplik koşulu** — şiddet Orta → **DÜŞÜK**

> ⚠ **ŞİDDET DÜZELTMESİ VE BAŞLIK GERİ ÇEKİMİ.** İlk tur bunu *"envanter hırsızlığı yüzeyi"* diye yazmıştı. **Abartılıydı** — o niteleme geri çekiliyor.

`src/features/user/item/user.item.service.ts:497-502`:
```ts
const dec = await tx.userItem.updateMany({
  where: { id: fromUserItemId, userId: seller.userId, itemId, quantity: { gte: quantity } },
  data:  { quantity: { decrement: quantity } },
});
if (dec.count === 0) throw new HttpError(400, 'INSUFFICIENT_QUANTITY');
```
**Neden düşük:**
1. Tespit doğru ama etkisi yok: `userId: seller.userId` koşulu gerçekten tekrarlayan (`seller` aynı satırdan okunmuş), yani **hiçbir şey filtrelemiyor** — ama bir şeyi *gevşetmiyor* da. Sahiplik doğrulaması bu `where` yan tümcesinde değil, çağıranda yapılıyor.
2. Düşümün kendisi **atomik ve doğru**: `updateMany` + `quantity: { gte }` + `count === 0 → throw`. Bu, raporun başka yerlerde (K-5, K-13, K-15) *eksik olduğu için* kritik yazdığı kalıbın **doğru** uygulanmış hali. Yani lost-update, negatif adet, çift transfer yolu yok.
3. Fonksiyon `TxOnly` imzalı bir **iç yol** — `tx` parametresi alıyor, HTTP'ye açık bir uç değil. Dışarıdan çağrılamaz; sömürü için önce bir route'un onu çağırması gerekir.
4. Tek mevcut çağıran (`gift.service.ts:98`) sahiplik/arkadaşlık/engel kapılarını taşıyor.

**Geriye kalan gerçek kalem (bu yüzden silinmiyor, Düşük'e iniyor):** koşulun *tekrarlayan* olması, ileride bir okuyucuya **"sahiplik burada doğrulanıyor"** izlenimi verir. Yeni bir çağıran (takas/barter) bu izlenime güvenip kendi kapısını koymazsa açık **o zaman** doğar. Yani bu bir **tuzak/okunabilirlik borcu**, bugün açık bir hırsızlık yüzeyi değil. Düzeltme: koşulu kaldırıp `seller`ı çağıranın doğruladığını fonksiyon başına yorum olarak yazmak, ya da gerçek `expectedOwnerId` parametresi alıp onunla filtrelemek.

### O-9. Equip "swap" transaction'sız → slot boş kalabilir
`src/features/user/item/user.item.service.ts:868-881` — `deleteMany(...)` sonra ayrı `userItemEquipment.create`; arada hata (unique/bağlantı) olursa item gitti yenisi gelmedi. Tek `$transaction` olmalı.

### O-10. `gift` yolunda hiçbir kayıt yok (`Gift` modeli mevcut değil)
`src/features/gift/gift.service.ts:109-118` — item transferi yapılıyor, yalnız `logger.info`; alıcıya bildirim yok, denetim izi yok, iade/şikâyette geri sarılacak kayıt yok. Ekonomiye item taşıyan bir yolun `EconomyMutation` disiplini dışında olması bir delik. Ayrıca hediye kapıları (arkadaşlık/engel/sahiplik) `$transaction` dışında (TOCTOU).

### O-11. Auth'suz uçlarda mail-bomba / SMTP maliyeti (rate limit boşlukları)
- `src/features/pre-registration/pre-registration.route.ts:45` — `POST /pre-registrations/request` PUBLIC, hız sınırı YOK, gerçek mail gönderiyor. Tekrar istek (`pre-registration.service.ts:147`) kurbanın bekleyen token'ını da geçersiz kılar (kayıt engelleme).
- `src/core/middlewares/rate-limit.ts:69-75` — e-posta anahtarlı sınır FARKLI e-postaları sınırlamaz; bir IP `POST /auth/verifications` ile dakikada ~1200 farklı adrese doğrulama maili tetikleyebilir.
- `src/features/auth/auth.route.ts:240` — `/auth/check-username` hiçbir hız sınırı taşımaz (kullanıcı adı numaralandırma).
- `src/features/avatar/avatar.route.ts:33` — auth'suz `/avatars` her istekte önbeleksiz Firebase Storage listeler (kimliksiz fatura amplifikasyonu).

### O-12. `POST /auth/login` ham Firebase hatasını 500 ile sızdırıyor (kullanıcı numaralandırma)
`src/features/auth/auth.controller.ts:519-533` + `utils/firebaseRestApi.ts:33` — `throw new Error('SignIn failed: '+JSON.stringify(data))`; errorMiddleware 500'e yükseltip `message`'ı gövdeye basar. Yanlış şifre 401 değil 500 döner, gövdede `EMAIL_NOT_FOUND`/`INVALID_LOGIN_CREDENTIALS` ayrımı görünür.

### O-13. 4 haneli OTP + kaynak-bazlı sayaç şifre sıfırlamayı taşıyor
`src/features/auth/auth.controller.ts:202,293-320` — `randomInt(1000,9999)` (9000 kombinasyon), sayaç `(e-posta+IP özeti)` başına 5; çok-IP saldırgan sayacı N katına çıkarır (e-posta-global tavan 60/15dk). 5 dk TTL tek gerçek savunma. 6 hane + e-posta-global sayaç standardı.

### O-14. `friend` accept: transaction içinde global prisma ile okuma + guard'sız iki-yönlü create
`src/features/friend/friend.service.ts:126,142-147` — `getFriendRequest` `tx` değil global `prisma` kullanıyor (PENDING kontrolü kilitsiz), `tx.friendRequest.update` koşulsuz. Ayrıca `tx.friend.create` iki kez guard'sız; taraf için satır zaten varsa P2002 → accept kalıcı 500/409. `upsert`/`createMany({skipDuplicates})` olmalı.

### O-15. `getStoreProducts` INACTIVE ürünleri de USER'a döndürüyor + yetki doğrulamadan sonra
`src/features/store-product/store-product.service.ts:11-27` — filtre yok (emekli SKU'lar istemciye açık); `createStoreProduct`'ta `validate` `ensurePermission`'dan önce (yetkisiz çağıran şema hata mesajlarını görür).

### O-17. Şema doğrulaması hiçbir katmanda olmayan 6 CANLI modül — savunma elde, dağınık ve eşitsiz

**Ölçüm:** Aşağıdaki 6 modülün **ne route'unda `validator` middleware'i ne de servisinde `validate(...)` çağrısı var** (`grep -c validator` route dosyalarında → 0; `grep -rn 'validate('` altı modülün tamamında → **0 eşleşme**). Altısı da canlı mount edilmiş: `daily-challenge` (`app.ts:352`), `chat` (`:291`), `notification/consent` (`:323` altında marketing-consent), `v3-apple` (`:204`, **PUBLIC** — authenticator'dan önce), `barter` (`:296`), `gift` (`:293`).

**O-1 ile birleşimi:** `validator.ts:12` zaten `schema.parse(req)` sonucunu attığı için, şema kullanan yollarda bile handler ham `req.body`'yi okuyor. Bu 6 modülde şema hiç yok — yani tek savunma hattı, her geliştiricinin handler içinde elle yazdığı kontroller.

**DENETİM DÜZELTMESİ — bu bulgunun ilk formülasyonu ciddi biçimde ABARTILIYDI.** İkinci denetim turunda "ham `req.body` doğrudan handler'a giriyor, ör. `daily-challenge.controller.ts:55` (P1X harcayan yol)" iddiasıyla önerilmişti. Altı modülün handler'ları tek tek açıldığında tablo şu:

| Modül | Elle savunma | Durum |
|---|---|---|
| `gift` | `gift.controller.ts:21-24` üçlü `typeof` kontrolü + `gift.service.ts:76` `Number.isInteger(adet) && adet >= 1` | **KAPALI** — üstelik kodda gerekçesi yazılı ("`as` bir iddiadır, denetlemez, SUSTURUR") |
| `daily-challenge` | `controller.ts:56-68` — `coin`/`side` `typeof === 'string'`, `sizeP1x` `Number.isFinite && > 0`, `leverage` `Number.isInteger && > 0`, `note` `String()` ile daraltılıyor. Ayrıca uç `:50-53` `X-Admin-Secret` kapısının arkasında | **KAPALI** — önerilen "P1X harcayan korumasız yol" örneği **yanlıştı**: 5 alanın 5'i de doğrulanıyor ve yol admin sırrıyla kapılı |
| `chat` | `chat.controller.ts:20` `dize(kaynak, alan)` yardımcısı — tüm `req.body` okumaları (`:30,56,57`) bundan geçiyor | KAPALI (yardımcı üzerinden) |
| `barter` | `barter.controller.ts:51` `as { toUserId?: unknown }` + `:69` `kalemleriOku(...)` okuyucusu — `unknown` tipiyle daraltma zorunlu kılınmış | KAPALI (okuyucu üzerinden) |
| `notification/consent` | Controller (`marketing-consent.controller.ts:25`) `req.body?.source`'u **kontrolsüz** geçiriyor, ama **servis** yakalıyor: `marketing-consent.service.ts:89-92` parametreyi `source: unknown` tipliyor ve `if (!isSource(source)) throw new HttpError(400, …, 'CONSENT_SOURCE_INVALID')` | KAPALI (servis katmanında) |
| **`v3-apple`** | `apple.controller.ts:15` `const { signedPayload } = req.body;` — **hiçbir tip kontrolü yok.** `:17` yalnız falsy kontrolü yapıyor, `:23` `signedPayload.length` okuyor | **AÇIK (tek gerçek boşluk)** |

**Yani "6 korumasız modül" iddiası düşüyor; 5'i savunuyor, 1'i savunmuyor.** Geriye kalan gerçek kalemler:

1. **`v3-apple` (tek somut açık):** `signedPayload` string olarak doğrulanmıyor. Etkisi **sınırlı** çünkü değer doğrudan `processAppleWebhook`'a gidiyor ve orada JWS imza/sertifika zinciri doğrulaması var (rapor bunu bölüm 4'te "cert zinciri + bundleId kontrolü doğru" diye kaydetmişti) — yani yol **fail-closed**. String olmayan bir gövde `.length`'te `undefined` üretir (çökme yok), decoder'da düşer. Sınıf: **Düşük-Orta**, ama uç PUBLIC olduğu için yazıya geçiyor.
2. **Asıl sistemik kalem — savunmanın *dağınık* olması:** 6 modülde 6 farklı savunma dili var (`typeof` üçlüsü, `dize()` yardımcısı, `kalemleriOku()` okuyucusu, `Number.isFinite`/`isInteger` karışımı, servis-içi type guard, hiç). Hiçbiri şemaya bağlı değil, hiçbiri diğerini bilmiyor, hiçbiri sözleşmeyi tek yerde tanımlamıyor. Bunun üç sonucu var: (a) **eşitsizlik** — `v3-apple` boşluğu tam olarak böyle doğdu; (b) **denetlenemezlik** — "bu uç hangi gövdeyi kabul eder" sorusunun makine-okunur cevabı yok, dolayısıyla kapsam bu raporda olduğu gibi elle dosya açarak ölçülmek zorunda; (c) **regresyon yüzeyi** — yeni bir alan eklendiğinde onu doğrulamayı hatırlamak geliştiriciye kalıyor.
3. **KVKK/İYS notu:** `notification/consent` (pazarlama izni) yükümlülük yolu olduğu için burada doğrulamanın **servis katmanında** olması yeterli ama kırılgan: controller'ın kontrolsüz geçirme alışkanlığı, servisin guard'ı bir gün gevşerse sessizce açılır. İzin kaydının kaynağı (`source`) denetim delili olduğundan bu yolun şemaya bağlanması öncelikli.

- **Sınıf:** Orta (sistemik/tutarlılık; tekil sömürü yüzeyi olarak Düşük). O-1 ile aynı kök: *doğrulama altyapısı var ama sözleşme tek kaynaktan yürütülmüyor.*
- **Metodoloji notu:** Bu madde, denetim turunda önerilen hâliyle rapora girseydi 5 yanlış alarm eklemiş olurdu. Ö-benzeri kural burada da geçerli: **bir eleştirmen iddiası da, orijinal bulgu gibi, kaynak dosyada açılıp doğrulanmadan rapora giremez.** (Bkz. 02 numaralı Android raporunun Ö8 maddesi — aynı ders, farklı depo.)

### O-16. Bildirim/VIP/consume hataları telafisiz yutuluyor
`src/features/vip/vip.service.ts:102` (accrueVipPoints tüm hataları yutar, VipPointsLedger unique olduğu için retry güvenli olurdu ama yok); `src/features/purchase/purchase.service.ts:582` (Google `consume` hatası yutuluyor, token tüketilmemiş kalır → oyuncu tekrar satın alamaz, kuyruk yok); `src/features/orders/orders.service.ts:341` (`catch { alreadyReserved=true }` her hatayı "zaten rezerve" sayar → o haftanın ödülleri sessiz atlanır).

---

## 3) DÜŞÜK BULGULAR

- `src/features/leverage/deployment/deployment.service.ts:402-450` + `deployment.route.ts:140` — `editOrder` servis fonksiyonu ham `data`'yı `updateManyAndReturn`'e yayıyor; controller (`:112`) şu an boş obje geçtiği için no-op ama route'ta `validator` yok, servis mass-assignment'a kırılgan (status/baseEnergy/price gibi kolonlar yazılabilir hâle gelirse tehlike). Ayrıca özellik yarım/ölü.
- `src/features/subscription/subscription.service.ts:89` — `expiresDate` yoksa `new Date()` ("şimdi"); `RENEWAL_EXTENDED`/`SUBSCRIBED` dalında Apple tarih göndermezse abonelik "şu an bitti" yazılır ("undefined ≠ şimdi" kuralı ihlali).
- `src/features/store/item/store.item.rule.ts:109` — kayıtlı `storeItemBidOnlyLowerThanPriceRule` hiç koşmuyor (`bidStoreItem` `runRules` çağırmıyor); teklif ilan fiyatının üstünde verilebilir. (Tablo prod'da ölü.)
- `src/features/store-provider/google.adapter.ts:72` — `transactionId: data.orderId!` non-null assertion; Google `orderId` vermezse `undefined` zorunlu kolona gider → ödeme alınmış hâlde Prisma hatası.
- `src/features/auth/auth.controller.ts:458-462` — `resetToken` sabit-zamanlı karşılaştırılmıyor + ölü `used` kontrolü (gerçek koruma `delCache`).
- `src/features/user/user.controller.ts:54-76` — `isVerified` Firebase yazımı başarısızken de DB'de `true` yazılabiliyor (anlık tutarsızlık, sonraki denemede onarılıyor).
- `src/features/role/role.service.ts:47` — `update` verisine `id` sızıyor (permission.service'te doğru yazılmış, tutarsız).
- `src/features/memoryCore/economy.service.ts:117-120` + tüketiciler — LFA ödül yolu (`lfa.service.ts:257,455`) `applyMutation` yerine doğrudan `depositFunds/withDrawFunds` kullanıyor: `EconomyMutation` audit/idempotency doktrini dışında (kazanç tarafı, mimari tercih ama doktrin sapması olarak işaretlenir).

---

## 4) GÜVENLİK BULGULARI (özet — detaylar ilgili bölümlerde)

**Kritik/Yüksek:**
- IAP transaction'ı kullanıcıya bağlanmıyor: `store-provider/apple.adapter.ts:146` — `appAccountToken` hiç kullanılmıyor; geçerli bir transactionId'yi ele geçiren ilk hesap sahiplenir, `@@unique(provider,transactionId)` yalnız ikinciyi durdurur.
- Apple JWS `APPLE_APP_ID` yoksa yalnız `logger.warn` + devam (`apple.jws-verifier.ts:66-73`) — production'da fail-open imza parametresi. (Cert zinciri + bundleId kontrolü doğru.)
- Google Pub/Sub gövdesi doğrulanmıyor (`subscription.service.ts:360`): `packageName` kontrol edilmiyor; kaynak doğrulaması yalnız query-string'deki paylaşılan sır (access-log'a düşer), sabit-zamanlı değil.
- **Yetki modeli fiilen ölü (K-14):** `ADMIN` rolü hiç yaratılmıyor → 87 admin kapısı ulaşılamaz; `permission.service.ts:31` koşulsuz SUPER_ADMIN baypası (K-14b) → "ya tanrı modu ya hiç". Rol atama ucu (`/roles/assign`) mount edilmemiş. Bu, hem bir **erişilebilirlik arızası** hem de bir **denetlenebilirlik boşluğu**: SUPER_ADMIN'in geçtiği kapı hiç loglanmıyor.
- **`photon` çift mint + istemci-güvenli skor (K-15)** — latent (gate arkasında), ama gate tek env değişkeni.
- Fail-open mock ödeme (K-8), ham receipt sızıntısı (K-9), chat IDOR (K-11), hesap-silme PII (K-12), identity-claim yarışı (K-13) yukarıda.
- ~~envanter hırsızlığı yüzeyi (O-8)~~ — **geri çekildi**, Düşük'e indirildi (D-8): düşüm atomik, fonksiyon `TxOnly` iç yolu. Bkz. D-8.

**IDOR durumu (doğrulanmış):** `/users/:id/{memory-core,subscriptions,store,items,notifications}` → `requireSelfOrAdmin` VAR. `GET/PUT/DELETE /users/:id` → middleware yok ama serviste self-or-admin kontrolü var. Gerçek IDOR yalnız chat kanallarında (K-11). Purchase `userId` her zaman `req.user.uid`'den (spoofing kapalı, doğrulandı).

**ŞÜPHELİ (doğrulanmalı):** `GET /users` (`user.route.ts:417` + `user.service.ts:382`) `select` olmadan tüm kullanıcı satırlarını (email/birthDate/identities) döndürüyor; kapı `requirePermission('user/READ')` (allowRoles boş). Seed JSON'u `USER` rolüne `user/READ` veriyorsa her oyuncu tüm tabanın e-postalarını çeker → **canlı testte RolePermission tablosu doğrulanmalı.**

---

## 5) EKONOMİ / VERİ TUTARLILIĞI RİSKLERİ (özet)

- **Aggregate/pool desync (K-2)** — oyuncuya yanlış bakiye + gate açılırsa yanlış bakiyeyle satın alma onayı.
- **Abonelik iade clawback yok (K-3)** — en pahalı üründe sınırsız tekrarlanabilir gelir kaybı.
- **Refund RMW + çift kredi (K-5, K-6)** — grant silme / item çift yükleme.
- **v3-exchange (K-1)** — gate arkasında ama açılırsa çift satış + bedava item + fasad baypası.
- **photon çift mint (K-15)** — gate arkasında; açılırsa `mergefall`/`room`/`fightarena` üçünde birden çift P1X + istemci-güvenli skorla sınırsız mint, üstelik `EconomyMutation` defteri dışında (tespit/geri alma yolu yok).
- **`activeMission` + `mission` denetim defteri yok (K-16) — bu kovanın CANLI üyeleri:** 5 para mutasyonu (`activeMission.service.ts:101,233,397,877` + `mission.service.ts:173`) `applyMutation` zinciri dışında ve **meta'sız**; `/active-intel` ve `/intel` koşulsuz mount. Çift-ödeme kapanları doğru kurulmuş olduğu için bugün bilinen bir çift-mint yok; ancak bir gün olursa **defterde izi kalmaz** → mutabakat/geri alma/olay incelemesi yapılamaz. Yukarıdaki "DOĞRU KURULMUŞ" listesindeki leverage kapanları tam da bu dosyadan geliyor: aynı dosya önleyici kontrolü geçmiş, tespit edici kontrolü almamış.
- **Gate arkasında biriken borç bir kova haline geldi:** K-1 (v3-exchange), K-15 (photon), p2p/offers, K-10 (ADMIN kapısı arkasında). Ortak risk: bunların hepsi **tek bir env değişkeni ya da tek bir seed satırı** ile aynı anda canlıya çıkabilir; hiçbiri kademeli açılış planına bağlı değil.
- **DOĞRU KURULMUŞ olanlar (kayda geçiriliyor):** Purchase idempotency (`@@unique(provider,transactionId)` + integrity + userMismatch + PurchaseIncident); SubscriptionGrantLog `@@unique(subscriptionId,reason,monthIndex)` + `pg_advisory_xact_lock`; daily-return/quest/season claim DB-unique + `applyMutationTx`; leverage kapatma/harvest çift-ödeme kapanları (`updateMany where status:OPEN + count===0 throw`); marketplace SELL/BUY rezervasyonunda `FOR UPDATE` satır kilidi; P1X tamsayı kapısı (reserve/withdraw reddeder, release/deposit yuvarlar+loglar); matching engine self-trade + bot-bot wash yasağı; AdMob SSV imza doğrulaması.

---

## 6) EKSİKLER (test kapsamı, koruma boşlukları)

- **Abonelik "ödendi, teslim yok" telafi yolu yok** (`subscription.service.ts:453`): istemci StoreKit'te öder ama `/subscriptions/purchase` çağrısını yapamadan çökerse Apple `SUBSCRIBED` gönderir, sunucu abonelik satırı bulamaz, kurtaramaz. Tek restore yolu (`subscription-restore.service.ts:50`) `PaymentProvider.GOOGLE` sabitli + `googleProductId` ile arıyor → iOS için ulaşılamaz.
- `SubscriptionGrantReason.RESTORE` enum'u 0 çağrıya sahip (ölü); `SUBSCRIBED` grant vermiyor (yalnız `DID_RENEW`).
- Refund grace tarama tek turda `take:500`, döngü yok — sürekli 500+ birikirse en yeniler hiç sıraya girmez.
- `tier-grant.config.ts:255` — ŞÜPHELİ: dört tier'ın yorumları ile kod değerleri çelişiyor (yorum "200→1.000/10M first" der, kod 1.500/225.000). "Mağaza bir şey der, sunucu başkasını verir" sınıfı — `store-promise-parity.test.ts` nöbeti var deniyor, hangi tarafın doğru olduğu koddan belirsiz.
- **Test kapsamı:** proje kapsamlı jest kurulumuna sahip (`tests/` altında 50+ test, `__mocks__/nodemailer`, `.env.test`, `test:coverage`, mutasyon testi araçları `scripts/mutate.sh`). Ancak `deployment.route.ts` başında `//TODO: TESTLER YAZILACAK`, `purchase.controller.ts:9` refactor TODO'su var. Refund re-iade senaryosu (K-4) ve abonelik clawback (K-3) için nöbet testi yok. Canlı test bölümünde test suite koşumu denenecek.

---

## 7) BOZUK YAPILAR / ÖLÜ KOD

- `src/features/role/role.route.ts` ve `src/features/permission/permission.route.ts` — **hiçbir yere mount edilmemiş** (`app.ts`'te import/mount yok; 2. turda doğrulandı). `/roles/assign`, tüm `/permissions` uçları erişilemez; operasyonel yetki yönetimi yüzeyi fiilen yok. **→ Bu, K-14'ün üçüncü kilidi:** `ADMIN` rolü seed'de yok, çalışma zamanında yaratılamaz, ve rol atayacak tek uç da mount edilmemiş. İlk tur bu maddeyi "ölü kod" olarak yazmış ama **sonucunu bağlamamıştı**; sonucu, 87 admin kapısının kalıcı ölü olmasıdır.
- `src/features/role/role.controller.ts:100,144` — `req.params.roleId` her zaman `undefined` (route param `:id`), schema `roleId` zorunlu → `POST/DELETE /roles/:id/permissions` her çağrıda `validate` patlar (kalıcı bozuk).
- `src/features/store/item/store.item.controller.ts:116` — `referenceStoreItemId` yolu ölü (StoreItem tablosu artık yazılmıyor, her zaman 404).
- `src/features/user/item/user.item.controller.ts:28` — `getUserItemByIdHandler` export ediliyor ama hiçbir route kullanmıyor (ölü).
- `store/sale/` altında 4 dosya 0 baytlık boş (`store.sale.controller.ts`, `store.sale.route.ts`, `store.sale.rule.ts`, `store/item/store.item.mapper.ts`).
- `v3-exchange`, `p2p (offers/trades)`, `photon`, `v3-prompt` — `LFA_ONLY_LAUNCH` gate'i ile mount edilmiyor; içlerindeki bug'lar (K-1 dahil) latent.
- `editOrder` (yukarıda D bölümü) — yarım/no-op özellik.

---

## 8) CANLI TEST SONUÇLARI (yalnız LOKAL)

**Ortam durumu:** Docker daemon kapalıydı → `open -a Docker` ile başlatıldı (~5 sn'de hazır). `docker-compose.yml` okundu (servisler: `postgres:16`, `redis:7`). Compose container'ları `5432/tcp` portunu host'a **publish etmiyordu** ve host 5432'de zaten Homebrew Postgres vardı (çakışma) → çakışmayı önlemek ve mevcut veriye dokunmamak için compose image'larıyla **izole container'lar ayrı portlarda** kaldırıldı: `postgres:16 → 127.0.0.1:5433`, `redis:7 → 127.0.0.1:6380`.

**`.env` DATABASE_URL:** `localhost:5432/chw-test-tmp` — LOKAL (uzak değil). Yine de `.env`'e hiç dokunulmadı; tüm çağrılara compose kimlikleriyle **inline** `DATABASE_URL=postgresql://dev:devpass@localhost:5433/chw_bugscan2` geçirildi. Uzak/prod DB veya API'ye hiç bağlanılmadı.

**Migration:** `prisma migrate deploy` izole DB'de **BAŞARISIZ** → bulgu (aşağıda M-1). Şema `prisma db push` ile temiz DB'ye uygulandı (sync başarılı). API `FIREBASE_AUTH_MOCK=true`, izole DB+Redis, `NODE_ENV=development`, `LFA_ONLY_LAUNCH=true` ile arka planda başlatıldı; `Server is running` doğrulandı. Firebase mock token'larıyla auth'lu uçlar test edildi.

### Denenen uçlar tablosu

| # | İstek | Beklenen | Gözlenen | Sonuç |
|---|-------|----------|----------|-------|
| 1 | `GET /health` | degrade bildirir | 503, `db:ok, redis:true`, `apple.eksikler:["APPLE_APP_ID"]`, `request:unmeasured, p95:null`, `storefront:62 violations` | ✔ health çalışıyor; statik bulgular canlı doğrulandı |
| 2 | `GET /users` (token yok) | 401 | 401 | ✔ |
| 3 | `GET /users` (çöp token) | 401 | 401 | ✔ |
| 4 | `POST /auth/check-username` `{}` | 400 | 400 `body.username: Required` | ✔ validasyon |
| 5 | `POST /auth/check-username` geçerli | 200 | 200 `{exists:false}` | ✔ |
| 6 | `GET /market/prices` (public) | 200 | 200 | ✔ public mount |
| 7 | `GET /.well-known/apple-app-site-association` | 200 auth'suz | 200 | ✔ (app.ts:176 doğrulandı) |
| 8 | `GET /users/u_alice` (rolsüz) | 403 | 403 | ✔ permission kapısı |
| 9 | `GET /users/u_alice` (USER rolü, kendi) | 200 | 200 (tam profil) | ✔ |
| 10 | **IDOR:** `GET /users/u_bob` (Alice USER) | 403 | 403 `OWNER_MISMATCH` | ✔ serviste self-or-admin var — **IDOR YOK** |
| 11 | **PII:** `GET /users?limit=5` (Alice USER) | 403 | 403 | ✔ explicit `user/READ` gerekli, USER rolü yetmez — **liste PII güvenli** |
| 12 | `GET /users/u_alice/items` (kendi) | 200 | 200 `{data:[]}` | ✔ |
| 13 | **IDOR:** `GET /users/u_bob/items` (Alice) | 403 | 403 | ✔ `requireSelfOrAdmin` çalışıyor |
| 14 | Sınır: `GET /users/u_alice/items?limit=-5` | reddedilir | 400 `Limit must be between 1 and 100` | ✔ |
| 15 | Sınır: `?limit=999999999` | reddedilir | 400 (aynı) | ✔ üst sınır korunuyor |
| 16 | `POST /chat/reports` `{reason:""}` | 400 | 400 `REPORT_NO_REASON` | ✔ |
| 17 | `POST /chat/blocks` `{userId:u_bob}` (1.) | 200 | 200 `{blocked:true}` | ✔ |
| 18 | **Idempotency:** aynı block (2.) | 200 idempotent | 200 `{blocked:true}` | ✔ `upsert` — çift kayıt yok |
| 19 | `POST /chat/blocks` kendini | 400 | 400 `BLOCK_SELF` | ✔ guard |
| 20 | `POST /chat/blocks` var olmayan userId | 400/404 | **500 + ham Prisma hatası (dosya yolu+satır+şema adı)** | ✖ **CANLI BULGU (CT-1)** |
| 21 | **K-11:** `GET /chat/history?channel=party&roomId=ghostroom` (üye değil) | üyelik reddi | **200 `party:ghostroom` + messages** | ✖ **K-11 canlı doğrulandı** — party history üyelik denetlemiyor |
| 22 | `GET /chat/history?channel=dm...` (ham anahtar) | reddedilir | 400 `Unknown channel` | ✔ DM anahtarı sunucuda kurulur — HTTP DM güvenli |

### Canlı testte bulunan/doğrulanan etiketli bulgular

- **[CANLI BULGU — ORTA] CT-1:** `POST /chat/blocks` var olmayan `userId` ile → HTTP 500 ve gövdede **ham Prisma hata metni**: `Invalid prisma.userBlock.upsert() invocation in .../chat.service.ts:197:26 ... Foreign key constraint violated on UserBlock_blockedId_fkey`. İki kusur: (a) hedef varlık kontrolü yok (FK ihlali → 500, oysa 404 olmalı); (b) iç dosya yolu + satır + şema adı istemciye sızıyor (`chat.service.ts` `prismaProblems` sarmalayıcısını kullanmıyor). O-12'nin (ham hata sızıntısı) canlı örneği.
- **[CANLI DOĞRULANDI — KRİTİK] K-11 (party):** `GET /chat/history` party kanalında üyelik denetlemiyor (test #21). DM tarafı ise güvenli (test #22, `dmKey` sunucuda). WS `chat:subscribe` DM dinleme riski koddan doğrulandı (kanalAboneleri sadece `chatChannels.has`), WS handshake gerektirdiği için HTTP ile denenmedi.
- **[CANLI DOĞRULANDI — KRİTİK] K-8:** API boot log'u `*** MOCK STORE ADAPTER AKTİF *** Hiçbir satın alma gerçek değil` bastı (`NODE_ENV=development`). Production dışı her ortamda ödeme doğrulaması fail-open — doğrulandı.
- **[CANLI DOĞRULANDI — YÜKSEK] Apple JWS:** `/health` `apple.eksikler:["APPLE_APP_ID"]`, `env:production` — imza doğrulama parametresi eksik, yalnız warn ile geçiliyor (Güvenlik bölümü).
- **[CANLI DOĞRULANDI — DÜŞÜK] Metrikler:** `/health` `request.status:"unmeasured", p95:null` — istek süresi süreç-içi biriktirilmiyor (yalnız log). Statik gözlem doğrulandı.
- **[CANLI BULGU — ORTA] M-1 (migration drift):** `prisma migrate deploy` temiz DB'de `20260425000000_add_chain_count` migration'ında **P3018** ile durdu: `relation "UserMissionProgress" does not exist`. Migration geçmişi sıralı deploy edilemiyor; yeni ortam kurulumu/CI yalnız `db push` ile ayağa kalkabilir. Migration'lar ile `schema.prisma` ayrışmış.
- **[CANLI GÖZLEM — DÜŞÜK]:** Firebase mock'ta `auth().listUsers` implemente değil → guest-prune job `TypeError` atıyor (yalnız mock/test ortamı; prod'da gerçek firebase var).
- **[DOĞRULANDI — POZİTİF]:** Auth reddi (401), permission kapısı (403), self-or-admin IDOR koruması (self 200 / other 403), sınır-değer clamp (limit 1-100), block idempotency (upsert), self-block guard, zod body validasyonu, DM anahtarının sunucuda kurulması — hepsi canlı çalışıyor.

**Temizlik:** node süreçleri durduruldu; izole container'lar (`chw_pg_bugscan`, `chw_redis_bugscan`) kaldırıldı; compose container'larına ve `.env`'e dokunulmadı; Docker Desktop açık bırakıldı (kapatma yasağı).

---

## 9) ALT-MODÜL DERİN TARAMA BULGULARI (takas/p2p/exchange/caravan + progression)

> Bağımsız derin okumalarla üretilen, `dosya:satır` kanıtlı ek bulgular. Kritik olanlar üstteki bölümlere de yansıtıldı.

### 9a. Takas / P2P / Exchange / Caravan / Offer-Engine

- **[KRİTİK]** `p2p/offer/offer.service.ts:72-92` — `fillP2POffer` lost-update: `remainingQty` mutlak değerle yazılıyor; atomik guard'lı `tryReserveOfferQty` (:56) **ölü kod** (0 çağrı). İki alıcı aynı stoğu satın alır. *(latent — /offers gate arkasında)*
- **[KRİTİK]** `p2p/trade/trade.service.ts:51` — guard okuması `getP2POffer` transaction DIŞINDA (global prisma); status kontrolü tx'in görmediği snapshot'ta.
- **[KRİTİK]** `p2p/offer/offer.service.ts:97-122` — `cancelP2POffer` çift iade: `updateMany(status:OPEN)` sahiplenmesi yok; iki eşzamanlı iptal `releaseFunds(remaining+pending)` iki kez → başka tekliflerin rezervi serbest bakiyeye kaçar.
- **[KRİTİK]** `p2p/trade/trade.service.ts:85` + `trade.schema.ts:14,22` — `qty` ondalık kabul; cüzdan bacağı yuvarlar (0.5→1) ama `remainingQty` tam 0.5 düşer → defter/cüzdan asimetrisi, iptalde hayali iade (para basma).
- **[KRİTİK]** `barter/barter.service.ts:189-213` — iki-kilit son-saniye değişimi TAM kapatmıyor: içerik sürümü/hash yok. B masayı görür → A `setBarterItems`(ucuz) kilitleri düşürür → A lock → B'nin onayı gelir → B'nin görmediği ucuz masa yürür. `expectedVersion`/etag gerekiyor.
- **[ORTA]** `p2p/*` şemaları — `unitPrice/totalQty/qty >= 0` (sıfır fiyat/adet teklif üretilebilir, min sınır yok); `baseAsset` PCS/USD iken `reserveFunds` her hâlde P1X rezerve ediyor (varlık tipi karışması).
- **[ORTA]** `offer-engine/offer-engine.service.ts:266-292` — istemci `type:'purchase'` uydurabilir (varlık kontrolü yok) → satın almadan `purchasedAt` yazıp huni sayısını şişirir; var olmayan `templateCode`'la sınırsız satır.
- **[ORTA]** `caravan/ad-reward/caravan.ad-reward.service.ts:276-285` — günlük cap yarışı: `count()` sonra `applyMutation`; N eşzamanlı SSV cap'i aşar (200 Gold × N).
- **[ORTA]** `barter/barter.service.ts:266` (cancelBarter durum guard'sız update, COMPLETED→CANCELLED), `:164-182` (setBarterItems tx'inde status yeniden doğrulanmıyor).
- **[ORTA]** `p2p/trade/trade.service.ts:25` — `buyerId: getSecureContext()?.userId` `undefined` olabilir → Prisma filtreyi düşürür → **tüm kullanıcıların SETTLED işlemleri döner** (veri sızıntısı).
- **[ORTA]** `v3-exchange/exchange.route.ts:6-7` — para uçlarında `validator`/`requirePermission` YOK; `priceP1x` ham gövdeden (K-1'in kaynağı).
- **[ORTA → K-14'ün alt kalemi]** `marketplace/pair/trade.pair.route.ts:103` — `requirePermission('ADMIN')` yanlış imza (`'ADMIN'` permission adı sanılıyor, allowRoles boş) → uç ölü; servis içi ikinci kapı yok. **DÜZELTME:** İlk tur bunu izole bir imza hatası sandı. Değil — bu, **K-14'ün tek bir örneği**. Uç yalnız imza yanlış olduğu için değil, `ADMIN` rolü hiç var olmadığı için de ölü; imza düzeltilse bile açılmaz. Sistemik teşhis için bkz. **K-14**.
- **[ORTA]** `marketplace/trade/market.trade.controller.ts:43` — `limit` sınırsız (`Date.now()-ms*limit`, `getOHLCData`'da `take` yok) → `limit=1e9` tüm tabloyu tarar; `limit=abc` → Invalid Date.
- **[DÜŞÜK]** caravan topup/item ve barter route'larında `requirePermission` import ama kullanılmıyor (tek katman servis içi); `processGenericAdReward` idempotency unique'siz (çift mint); `ALLOW_INSECURE_ADMOB_SSV` NODE_ENV kısıtsız.

### 9b. Progression (reward/leaderboard/season/refinement/mission/daily-challenge)

- **[KRİTİK]** `reward/reward.service.ts:21-37` — `grantReward` fasadı tamamen atlıyor: `depositFunds`'a **meta bile yok** → `MemoryCoreTransaction` de yazılmıyor, `EconomyMutation` yok, P1X-satılmaz invaryantı yok. Leaderboard ödülü + FIRST_N kampanyası bu yoldan denetim defteri dışında para basıyor. (`:445-448` günlük görev ödülü aynı sınıf.)
- **[KRİTİK]** `daily-challenge/daily-challenge.service.ts:298-374` — claim idempotency **yalnız Redis SET NX**; DB claim tablosu YOK, `applyMutation` yok. Redis flush/eviction/failover = aynı gün tekrar P1X. (Kardeş DailyReturn DB-unique taşıyor; bu hat istisna.)
- **[KRİTİK]** `leaderboard/reward/leaderboard.reward.service.ts:230-243,384-396` — `LeaderboardRewardDistribution` unique kaydı döngü **başında okunup sonunda yazılıyor**; per-user claim satırı yok. Cron + admin `/rewards/distribute-manual` eşzamanlı → tüm tabloya **iki kez** ödül. `:400-404` dış catch hatayı yutup `FAILED` döndürünce grant'ler yapılmış ama kayıt yazılmamış → sonraki koşu yeniden dağıtır.
- **[KRİTİK]** `refinement/refinement.service.ts:106-116` — `burnItem` check-then-write (`findUnique`→koşulsuz `decrement`); eşzamanlı iki refine → `quantity=-1`. GOLD için de (`:405-413`) → negatif Gold / bedava scroll. `:421` `refineItem` idempotency anahtarı YOK → çift POST malzeme+P1X+Gold ikinci kez yakar; zar `Math.random()` (CSPRNG değil).
- **[ORTA]** `leaderboard/reward/leaderboard.reward.service.ts:313-317` — `getExcludedRewardUserIds()` null dönerse filtre düşürülüp devam → bot/misafir gerçek ödül alır. `leaderboard/leaderboard.handler.ts:87,142,255,320` — tüm sayaç yazımları read-modify-write (`playCount+1`, `winRate`), BullMQ eşzamanlıysa güncelleme kaybı; `increment` olmalı.
- **[ORTA]** `season/season.service.ts:441-467` — devir penceresinde (takvim içinde ama status ACTIVE değil) kazanılan HXP kaydedilmeden atılıyor (yalnız warn). `:473-492` günlük cap `count()` check-then-write, `dedupeKey` sayaçtan türetiliyor (satır silinirse delinir).
- **[ORTA]** `mission/mission.service.ts:210-306` — `reconcileSignalPositions` açık pozisyonları tx DIŞINDA okuyup emir açıyor; `/intel/execute` eşzamanlı iki kez → aynı sembol iki pozisyon, P1X iki kez çekilir (uçta idempotency yok). `mission.cycle.service.ts:109-160` iki OPEN cycle doğabilir (kısmi unique yok).
- **[ORTA]** `reward/reward.service.ts:53-114` — `currentParticipants` duplicate kontrolünden ÖNCE artırılıyor, `existing`'de geri alınmıyor → ilk-N kontenjanı yanar. `early-user-reward.service.ts:69-348` — global advisory kilidi tutan tx içinde `sendNotificationEvent` (BullMQ); kuyruk yavaşsa tüm 10.000 slot tahsisi bloklanır.
- **[ORTA]** `mission/mission.leaderboard.service.ts:87-158` — bot/misafir dışlaması uygulanmıyor (streak tahtası uyguluyor; aynı ekran iki kural).
- **[DÜŞÜK]** `season/season.route.ts:32`, `quest/quest.route.ts:32`, `mission/mission.controller.ts:174` — zod yok / `limit` sınırsız; `events/events.service.ts:444` SETTLING geçişinde `active:true` filtresi yok; `mission.progress.service.ts:345` `dailyStreakFiredCache` sınırsız Map (bellek sızıntısı).
- **[DOĞRU BULUNANLAR]** `quest.claimQuest`, `season.claimReward`, `events.settleEvent`, `mission.recordActivity` (Serializable + idempotencyKey), `early-user-reward` advisory kilidi — doktrine uygun.

---

## 10) KAPSAM MUHASEBESİ (%100 hedef)

> **ÖLÇÜM DAMGASI:** Bu rapordaki tüm sayılar ve `dosya:satır` çapaları `CryptoHighwayServer` deposunun `bc540cc` commit'inde ölçülmüştür. Depo o tarihten sonra ilerledi (`7422024`, `91b0d74`); sayıları doğrulamak için `git show bc540cc:<yol>` kullanın.

> ⚠ **BU BÖLÜM YENİDEN YAZILDI.** İlk turdaki kapsam iddiası **hatalıydı**: "60+ feature modülünün tamamı tarandı" denmişti, oysa kapsam tablosunda **adı hiç geçmeyen 11 modül** vardı. Ayrıca "◐ ~%70" kutusuna konan `photon` gerçekten eksikti ve **oradan bir KRİTİK çıktı** — yani o kutunun altındaki *"kritik bir açık işaretlenmedi"* notu da yanlıştı. İkisi de aşağıda düzeltildi.

**Statik tarama — `src/` modül kapsamı:** `core/`, `workers/`, `jobs/`, `sockets/`, `utils/`, `middleware/` + tam `prisma/schema.prisma` (**3689 satır** — ilk turdaki 3681 yanlıştı, yeniden sayıldı) tarandı. Feature modülü kapsamı için aşağıdaki iki tabloya bakınız: ilk tablo taranan modüller, ikinci tablo **ilk turda hiç açılmayanlar**.

### 🔴 İlk turda kapsam tablosunda HİÇ GEÇMEYEN modüller (~6.300 satır)

| Modül | Satır | Eleştirmen turunda bakıldı mı? | Sonuç |
|---|---:|---|---|
| `app` | 2.684 | ✔ | Kritik çıkmadı. (`app.ts:265-267` yorumu K-15'in kanıtı olarak kullanıldı; `app.ts:268-270` photon gate'i.) |
| `configuration` | 794 | ✔ | Kritik çıkmadı; servis içi `ensurePermission` taşıyor — ama kapıların hepsi `allowRoles:['ADMIN']`, yani **K-14 nedeniyle fiilen ölü** |
| `item` | 599 | ✔ | Kritik çıkmadı; servis içi `ensurePermission` var |
| `game` | 497 | ✔ | Kritik çıkmadı; servis içi `ensurePermission` var |
| `category` | 493 | ✔ | Kritik çıkmadı; servis içi `ensurePermission` var |
| `ui-log` | 454 | ✔ | Kritik çıkmadı |
| `v3-badge` | 330 | ✔ | Kritik çıkmadı |
| `showcase` | 180 | ✔ | Kritik çıkmadı |
| `items` | 111 | ✔ | Kritik çıkmadı |
| `v3-tycoon` | 99 | ✔ | Kritik çıkmadı |
| `v3-apple` | 63 | ✔ | Kritik çıkmadı |
| **TOPLAM** | **~6.304** | | **Bu 11 modülden yeni kritik çıkmadı** — ama bu, ilk turun "%100 tarandı" demesini haklı çıkarmaz; şans eseri boş çıktı. |

**Not:** `configuration`/`category`/`game`/`item` modüllerinin servis içi `ensurePermission` taşıması ilk bakışta olumlu görünür; K-14 ile birleştiğinde tersine döner — bu kapıların **tamamı** `allowRoles:['ADMIN']` ve dolayısıyla o modüllerin yazma yüzeyi bugün erişilemez durumdadır.

### 🔴 `photon` — "◐ ~%70" kutusundaki gerçek boşluk

`photon` (**2.953 satır**) ilk turda "kısmi / örnekleme düzeyinde" işaretlenmişti ve bölümün sonuna *"kritik bir açık işaretlenmedi"* yazılmıştı. **Bu not yanlıştı ve geri çekiliyor:** modül bu turda açıldı ve ilk okumada **K-15** çıktı — çift P1X mint + audit defteri dışı ödül + istemci-güvenli skor, üstelik üç serviste birden (`mergefall`, `room`, `fightarena`).

**Alınan ders (yönteme yazıldı):** "kısmi taradım, kritik görmedim" cümlesi **kurulamaz**. Taranmamış bir alan hakkında söylenebilecek tek dürüst şey "bilmiyorum"dur. İlk tur, bakmadığı bir modül için negatif bir iddiada bulunmuş; o iddia tam olarak orada yanlış çıkmıştır. Kapsam tablosunda bundan sonra ◐ ve ✖ kutularının altına **bulgu iddiası yazılmayacak.**

**İkinci ders — "%100 okundu" ≠ "%100 rapor edildi":** `core/services/permission.service.ts` ilk turda "Elle tam okuma ✔ %100" işaretliydi, ama koşulsuz SUPER_ADMIN baypası (K-14b) rapora hiç yazılmamıştı. Kapsam tablosu *okuma* ile *raporlama* arasındaki farkı ölçmüyor; bu ayrım yapılmadıkça "%100" işareti bir güvence değil.

| Alan | Yöntem | Durum |
|------|--------|-------|
| Çekirdek (auth, rate-limit, error, permission, context, db, redis, bullmq, eventBus, validator, self-or-admin, subscription mw) | Elle tam okuma | ✔ %100 |
| Prisma şeması (**138 model** + 61 enum) | Elle tam okuma | ✔ %100 |
| Ekonomi çekirdeği (economy.service, memoryCore.service) | Elle tam okuma | ✔ %100 |
| auth · user · role · permission · avatar · friend · chat · gift · pre-registration | Derin okuma | ✔ %100 |
| purchase · subscription · store · store-provider · store-product · store-offer · orders · refund · trial · vip | Derin okuma | ✔ %100 |
| leverage · marketplace(engine+deployment) · workers(market) | Elle tam okuma | ✔ %100 |
| lfa · daily-return (idempotency örnekleri) | Elle okuma | ✔ örneklendi |
| marketplace/pair·vendor·trade · barter · p2p · v3-exchange · caravan · offer-engine | Derin okuma (43 dosya) | ✔ %100 |
| mission · season · leaderboard · reward · quest · daily-challenge · refinement · events · experiment | Derin okuma (51 dosya) | ✔ %100 |
| workers/ · jobs/ · scheduler · notification · analytics · health · statistics · bots · clash · tme · p1xelScore | Kısmi (scheduler+market worker+queue configs elle; leaderboard/reward worker'ları progression taramasında) | ◐ **kısmi** — retry/backoff/idempotency ana hatlar kapsandı; satır-satır denetim yapılmadı. *(Bulgu iddiası yazılmıyor: bakılmayan yer hakkında "temiz" denemez.)* |
| **`photon`** (mergefall · room · fightarena · minerift · key) | 2. turda açıldı | ✖ → ✔ **K-15 buradan çıktı** (çift mint + audit dışı ödül + istemci-güvenli skor). İlk turda ◐ kutusundaydı ve yanlışlıkla "temiz" sayılmıştı. |
| **`app` · `configuration` · `category` · `game` · `item` · `items` · `showcase` · `ui-log` · `v3-apple` · `v3-badge` · `v3-tycoon`** | 2. turda açıldı | ✖ → ✔ İlk turda **tabloda hiç yoktu** (~6.300 satır). Yeni kritik çıkmadı; ayrıntı yukarıdaki tabloda. |

**Kapsanmayan/sınırlı (dürüst liste):** `notification` worker'larının ve `clash`/`minerift` servislerinin satır-satır tam denetimi yapılmadı; kuyruk retry, idempotency ve istemci-güvenli skor açıları yalnız **desen düzeyinde** tarandı. **Bu alanlar hakkında bu raporda olumlu ya da olumsuz bulgu iddiası YOKTUR** — `photon` deneyiminden sonra (bkz. yukarısı) bakılmayan alan için "temiz" denmiyor. Ayrı bir tur gerekiyor; öncelik `clash` (photon'un kardeş oyun modülü, aynı `depositFunds` kalıbını taşıma ihtimali yüksek).

**Canlı test kapsamı:** 22 uç/senaryo denendi (health, auth reddi, validasyon, IDOR, PII, sınır değer, idempotency, chat). Ödeme/abonelik uçları gerçek StoreKit imzası gerektirdiği için canlı denenmedi (statik + mock-adapter gözlemiyle kapsandı); marketplace order akışı TechNetwork/item seed gerektirdiği için canlı denenmedi (statik olarak tam okundu).

**Bulgu sayıları (2. tur sonrası):** Kritik 13 + **2 yeni (K-14 yetki modeli, K-15 photon)** + (alt-modül) 9 ≈ **24 kritik**; Orta ~29 (O-8 Düşük'e indi); Düşük ~21; Canlı test etiketli 7 (2 yeni bulgu: CT-1, M-1). Toplam ~72+ ayrı bulgu.

**2. turda değişenlerin muhasebesi:**
| Değişiklik | Kalem |
|---|---|
| ➕ Eklenen kritik | K-14 (+K-14b), K-15 |
| ⬇ Şiddeti düşürülen | K-10 (Kritik → latent/gate arkası), O-8 → D-8 (Orta → Düşük) |
| 🔁 Yeniden sınıflandırılan | 9a'daki `trade.pair.route.ts:103` (izole imza hatası → K-14'ün örneği) |
| 🔢 Düzeltilen sayı | `schema.prisma` 3681 → **3689** satır |
| 📋 Düzeltilen kapsam iddiası | 11 modül (~6.300 satır) tabloya eklendi; `photon` ◐→✔ ve "kritik işaretlenmedi" notu geri çekildi |
