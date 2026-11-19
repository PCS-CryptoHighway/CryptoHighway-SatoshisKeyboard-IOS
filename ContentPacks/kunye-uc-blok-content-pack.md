# KÜNYE — ÜÇ BLOK · THE CARD IS A CONTRACT — içerik paketi (2026-09-10/11 · 21.6 · item-ailesi)

> **Tez:** Referansta bir eşyanın künyesi bir REKLAM değil bir SÖZLEŞMEDİR: ne
> yaptığı, kilitli olanın şartı ve karşılığı aynı kartta, sayıyla yazılıdır.
> Vaat edilen her satırın arkasında işleyen bir dal vardır; kilitli satır
> silinmez, şartıyla gösterilir. Oyuncu harcamadan önce hesap yapar; karar
> kumar olmaktan çıkar.
>
> **Kazanım kanalı:** SIRALAMA DİLİMİ (garantili, günlük ilk 25) + LFA DROP
> (RNG, Omegatsu sonu) + ERKEN-KULLANICI (0. gün, 3 eşya). Üçü de eşyayı
> VERİR; künye o eşyanın SİCİLİDİR. Blok ② ayrıca QUANTUM REFORGE
> önizlemesinden OKUR (eşya vermez, sayı verir).
> **Satış:** yok. Künyede `Button` yok, P1X harcatan kapı yok; nöbet Y7 kapıda.
>
> **İKİ TUR, TEK OTURUM (2026-09-10 gece):** 23:25–23:28 arasında
> `KunyeUcBlok.swift` · `KunyeMetin.swift` · `Kunye.strings` (EN/TR) yazıldı;
> oturumun bağlamı sıfırlandı ve 23:30'da aynı görev boş bağlamla yeniden
> başladı (ListAgents: bu süreçten başka yalnız `sefer` ajanı koşuyordu;
> dosyaların zaman damgası bu sürecin ömrünün içinde). Dosyalar kendi
> önceki turumun çıktısı sayıldı, SHA ile gözlendi (yabancı el değmedi) ve
> üstüne **2. tur** kuruldu: bu paket, nöbet, mutasyon, montaj ve üç
> doğruluk düzeltmesi (§8).

---

## 0 · Neyi ölçtüm, neye dayanarak

| İddia | Kanıt (sembol çapası — satır numarası DEĞİL) |
|---|---|
| Dal kümesi 8 ve sunucuyla birebir | `src/features/items/item.blueprint.ts#ITEM_BLUEPRINTS` anahtarları = `KunyeEtkiDali` raw değerleri (nöbet Y1 kümeyi EŞİTLER, elle liste yok) |
| Sekiz dalın sekizi İŞLİYOR (rol, varlık değil) | `lfa.service.ts#applyItemEffect`: `itemCode === 'ATACK_MASTER'` → `appliedCombo += effects.comboDamageBonus` · `APS` → `cpsMasterLimit` · `OMEGATSU` → `mugetsuMultiplier = Math.max(…, level)` · `FIRE` → `fireStackLimit` · `PRISM` → `phaseMultiplierBonus += level` · `ULTIMATE` → `p1xBonusPercent += stats.usdMultiplier` · `deployment.service.ts#resolveKeyboardMultiplier` (`KEYBOARD_REQUIRED`) · `refinement.service.ts` `REFINE_FIRE_ITEM_CODE = 'REFINE_MASTER'` + `REFINE_MASTER_INSUFFICIENT` |
| Skor SUNUCUDA hesaplanır | `lfa.socket.ts → LFAService → lfa.redis.ts` (`scoreBN += 1n`, DOKUNULMAZ #1). Künye bu yüzden **sunucu motorunu** yankılar, iOS taslağını (`ItemBlueprint.computeStat`) değil |
| OMEGATSU: taslak ≠ motor (+1) | `calculateItemStats` 1+level üretir; motor `Math.max(mugetsuMultiplier, level)` + `lfa.redis.ts` `max(1, omegatsuItemMul)` uygular. Künye motoru basar: ×max(1, level). **LFA DONUK — sayı DEĞİŞTİRİLMEDİ, bulgu raporlandı (§6-g)** |
| ATACK/ULTIMATE iOS motorunda okunmuyor ama sunucuda uygulanıyor | `kazanc_beyani_guard` Y3 iOS `LFAStore` okuyucularını ölçer (3/5 bağlı); sunucu `applyItemEffect` sekizini de uygular. Künye sunucuyu yankılar (§6-h) |
| Sıralama dilimi CANLI ve kayıtlı | `lfa-leaderboard-reward.worker.ts#startLFALeaderboardRewardWorker` (`cron.schedule` ×3, `EARNED_RANK`) · `run-worker.ts` `startLFALeaderboardRewardWorker()` · bayrak YOK · ölü ikiz `lfa-cycle.worker.ts#executeDailyCycleReset` (0 çağrı) kanal SAYILMADI |
| Rütbe ödülü **rastgele** bir non-consumable (ALL items) | worker `grantRewardItem`: `consumable: false, itemCode notIn BASIC_CONSUMABLE_CODES` havuzundan `Math.random()` — bu yüzden künye "RANK 4–10 LANDS **A PIECE**" der, "it" demez |
| LFA drop CANLI | `lfa.drop.ts#resolveTieredDrop` (`consumable: false`, `EARNED_DROP`); oran `lfa.config.ts#BASE_DROP_RATES` (tiered taban %0,11079; çarpan `1 + combo×0,0001`) |
| Erken-kullanıcı CANLI, misafir ALMAZ | `early-user-reward.service.ts#EARLY_USER_REWARD_ITEMS = ['FIRE_MASTER','KEYBOARD','REFINE_MASTER']` · `EARLY_USER_TOTAL_SLOTS = 10_000` · `if (!user?.email) return` |
| Reforge önizlemesi CANLI ve monte | `refinement.route.ts` `router.get('/preview/:userItemId'` · `app.ts` `app.use('/refinement', refinementRouter)` · iOS `RefinementService.getPreview` (salt-okur) |
| Yalnız 8 ad DÖVÜLÜR | `RefinementService.swift` yorumu: backend `/refinement/refinable-items` `ITEM_BLUEPRINTS keys`ini süzer ⇒ 30 dalsız ad merdiveni TIRMANMAZ; kilitli basamağın şartı onlar için tahta dilimidir (§1.4) |
| Havuz: 38 non-consumable + 3 consumable | `src/scripts/migrate-items.ts` (22 + 3) + `src/seed/master-items.seed.ts` (ULTIMATE_MASTER — migrate onu TAŞIMAZ) + `scripts/seed-{bushido,tempest,tetsu}-line.ts` (15). Dallı 8/38 = **%21,1** (aday metni 8/23 = %35 demişti: kimlik 15'i aynı `consumable:false, ACTIVE` havuzunda — komşu paket N≈38 ölçmüştü) |
| Sunucu-çapa sayıları | `EQUAL_LEVEL_BONUS = 50` · `BOOST_CHANCE_PER_SCROLL = 5` · `MAX_BOOST_SCROLLS = 5` · `MAX_KEYBOARD_LEVEL = 11010` · `phaseBaseMul = 10n` · `REWARD_TABLE` 1/2-3/4-10 — nöbet Y3 hepsini SAYIYLA eşitler |
| Kazanılan ≠ satın alınan | `user.item.service.ts` `acquisition` telde; iOS `KazanimIzi.rozetBasar` = `hasPrefix("EARNED_")`; sahnedeki tek altın `KokenHucresi` (`brandGold`, kapısı `rozetBasar`). Künyede `brandGold` **0** |
| Perf tabanı KIRMIZI | `karne/perf-taban-2026-08-22/OLCUM.md` (min 107 fps · hitch 14,5 ms/s) ⇒ efekt PARK (§2) |
| Dinamik tip borcu | `dinamik_tip_guard` taban 2484; künye **0** sabit punto sitesi (Y12) |
| Ayrı `.strings` tablosu bundle'a girer | `project.pbxproj`: `PBXFileSystemSynchronizedRootGroup` ×3, `Sicil.strings` için açık kayıt 0 ⇒ klasör senkron; `Kunye.strings` aynı yolla gelir |
| Derleme | `xcodebuild` (DEVELOPER_DIR=Xcode.app, sim Debug, `build/AgentDD`): SON hâlde **BUILD SUCCEEDED, exit 0** (build4); önceki üç koşuda modül yalnız **başkasının** `WitnessTip.swift`inde düşüyordu, künye/metin/sahne her koşuda **0 hata** (§6-f) |

### Kazanım eğrisi (combo cinsinden — takvim cinsinden DEĞİL)

- **DAKİKA 0** — e-posta ile kayıt: künye 3 DOLU kartla açılır (FIRE_MASTER ·
  KEYBOARD · REFINE_MASTER). Üçünün de canlı dalı var. REFINE_MASTER sayesinde
  blok ② **0. günden CANLI**: `GET /refinement/preview` gerçek sayı döndürür.
  Kontenjan 10.000, 2026-09-06'da tüketilen 18 ⇒ kapı fiilen herkese açık.
  ⚠ FIRE_MASTER +0'ın motor sayısı **0** (stack tavanı 0) — ilk kart
  "cap at 0" diye açılmasın diye nötr kural kondu (§1.3, §8-c).
  ⚠ MİSAFİR: ödül almaz (`if (!user?.email) return`), künyesi 0. günde YOK —
  sahne yalnız sahip olunan satırdan açılır, kilitli vitrin `LockedRelicTile`
  gramerindedir (silüet + kanal, tier iddiası yok).
- **GÜN 1, 00:00 UTC** — ilk sıralama dilimi: ilk 25'e garantili
  non-consumable eşya, seviyesi rütbeyle (1 → Primal 11010 · 2-3 → Ancient
  1010 · 4-10 → Paragon 10 · 11-25 → Normal 0) ⇒ blok ②'nin basamağı da dolar.
- **LFA DROP** medyan bekleme (p = %0,11079 × (1 + combo×0,0001), ln2/p):
  10.000 combo → ~313 Omegatsu · 100.000 → ~57 · 1.000.000 → ~6. İkinci dolu
  kart hediyeden değil oyundan geldiğinde eşik ~100.000 combo'dur.

> **Bugünkü kusur, tek cümleyle:** oyuncu bir eşyanın seviyesini görüyor,
> o seviyenin OYUNDA karşılığını, bir sonraki basamağın BEDELİNİ ve elindeki
> kopyanın ne olduğunu üç ayrı ekrandan topluyordu. Künye üçünü tek sicile
> indirir — ve düşen her 3 eşyadan 2'si stat cümlesi basamayacağı için
> dürüst sessizlik gösterir (bu bir kusur değil, adayın çözdüğü şey).

---

## 1 · İÇERİK (EN kanonik · TR pariteli · 43 anahtar)

### 1.1 Mantra — [K], ÇEVRİLMEZ

> **"A CARD IS A CONTRACT. EVERY LINE HAS A WORKING BRANCH BEHIND IT."**

`kunye.mantra` — ekrana basılmaz, sicilin dilidir (dosya başlığı + tablo).
TR tablosunda da EN kalır; nöbet Y8 bunu birebir denetler.

### 1.2 Üç blok

| # | Anahtar | EN | TR | Kural |
|---|---|---|---|---|
| ① | `kunye.block.play` | IN PLAY | OYUNDA | Cümle `kunye.effect.<KOD>`, sayı SUNUCU motorunun uyguladığı sayı. Dalsız eşya `effect.none`, consumable `effect.consumable`, **nötr seviye `effect.zero`** |
| ② | `kunye.block.ladder` | THE LADDER | MERDİVEN | Dört basamak SIRAYLA; kilitli olan şartıyla; sıradaki basamağın sözleşmesi önizlemeden OKUNUR; consumable'da merdiven YOK |
| ③ | `kunye.block.hand` | IN HAND | ELDE | Kopya (ZeroLaw: ×0 basılmaz) · yakılınca ne olur · set yeri (`IdentitySet.codes`) · **kanal satırı** |

### 1.3 Blok ① — sekiz cümle, türetim koddan (elle yazılmadı)

| Kod | Motorun sayısı (`KunyeEtkiDali.sayi`) | Sunucu satırı | EN cümle (`kunye.effect.<KOD>`) |
|---|---|---|---|
| ATACK_MASTER | `computeStat` = level (base 0, ×1) | `appliedCombo += comboDamageBonus` | +%@ combo on every strike while worn. |
| APS_MASTER | `computeStat` = level | `cpsMasterLimit = max(…, level)` | Up to %@ APS a second count, each one paying a full extra strike. |
| OMEGATSU_MASTER | **max(1, level)** — motor, taslak değil | `mugetsuMultiplier = max(…, level)` | ×%@ on every strike inside the Omegatsu phase. |
| FIRE_MASTER | `computeStat` = level | `fireStackLimit = max(…, level)` | Flame stacks cap at %@. Ten APS lights one; Ultimate spends them all. |
| PRISM_REFRACTOR | level (tavan yok) | `phaseMultiplierBonus += level` | Omegatsu phase multiplier 10 + %@ = ×%@. |
| ULTIMATE_MASTER | `computeStat` = 20 + min(l,10)×5 + max(0,l−10) — YÜZDE | `p1xBonusPercent += usdMultiplier` | +%@%% P1X on every Ultimate payout. |
| KEYBOARD | min(level, 11010) + 1 | `resolveKeyboardMultiplier` | ×%@ leverage on every Terminal position. This level sets it; nothing else does. |
| REFINE_MASTER | level (kapı etiketi) | `REFINE_MASTER_INSUFFICIENT` | Opens the Reforge for every item at %@ or below. Exempt from its own gate. |

**Nötr kural (2. tur):** motor sayısı nötr elemansa (ATACK/APS/FIRE/PRISM
= 0 · OMEGATSU = ×1) sayı BASILMAZ; tek dürüst cümle `kunye.effect.zero`
= *"NOTHING YET AT THIS LEVEL. THE REFORGE IS THE ONLY WAY UP."* / TR
*"BU SEVİYEDE HENÜZ HİÇBİR ŞEY. YUKARI TEK YOL REFORGE."* — ZeroLaw grameri
(dürüst eksiklik + yol). KEYBOARD ×1, ULTIMATE %20, REFINE +0 kapısı nötr
DEĞİLDİR: gerçek özelliklerdir.
Dalsız (30 ad): `effect.none` = *"CARRIES NO STAT — WORN, NOT WIELDED."*
Consumable (3): `effect.consumable` = *"NO STAT — SPENT IN THE REFORGE, NOT WORN."*

### 1.4 Blok ② — merdiven dizeleri

| Anahtar | EN | TR |
|---|---|---|
| `kunye.ladder.range` | +0 → +%@ | +0 → +%@ |
| `kunye.ladder.range.max` [K] | MAX | MAX |
| `kunye.ladder.state.here` | HERE | BURADASIN |
| `kunye.ladder.state.climbed` | CLIMBED | TIRMANILDI |
| `kunye.ladder.state.after` | AFTER %@ | %@ SONRA |
| `kunye.ladder.state.rank.one` | RANK %@ LANDS A PIECE | %@. SIRA BİR PARÇA İNDİRİR |
| `kunye.ladder.state.rank.band` | RANK %@–%@ LANDS A PIECE | %@–%@. SIRA BİR PARÇA İNDİRİR |
| `kunye.ladder.consumable` | NO LADDER. SPENT IN THE REFORGE, NOT CLIMBED. | MERDİVEN YOK. REFORGE'DA HARCANIR, TIRMANILMAZ. |
| `kunye.ladder.next` | NEXT · %@ | SIRADAKİ · %@ |
| `kunye.ladder.cost` | %@ P1X · %@ GOLD · BASE %@%% | %@ P1X · %@ GOLD · TABAN %%%@ |
| `kunye.ladder.copy.scroll` | Uses up a %@ copy. A Copy Scroll can stand in for it. | (canlı TR tablosundaki bayt; KARAR 133 b) |
| `kunye.ladder.copy.crossing` | Burns a %@ copy. No scroll covers this crossing. | Bir %@ kopya yakar. Bu geçişi hiçbir scroll karşılamaz. |
| `kunye.ladder.copy.tier` | Burns a %@ copy, or one at %@ for +%@ on the roll. | Bir %@ kopya yakar; ya da %@ seviyesinde bir kopya, zara +%@. |
| `kunye.ladder.hundred` | Same level +%@, five Boost Scrolls +%@: the hundred is always within reach. | Aynı seviye +%@, beş Boost Scroll +%@: yüz her zaman ulaşılabilir. |
| `kunye.ladder.gate` | Needs your RefineMaster at %@ or above. | RefineMaster'ın %@ ya da üstünde olmalı. |
| `kunye.ladder.max` | MAX. The ladder ends here; the Reforge refuses before it takes a P1X. | MAX. Merdiven burada biter; Reforge tek P1X almadan reddeder. |
| `kunye.ladder.noPath` | The Reforge does not take this name. Its rung is where it was earned. | Reforge bu adı almaz. Basamağı, kazanıldığı yerdir. |
| `kunye.ladder.reading` | READING THE REFORGE | REFORGE OKUNUYOR |
| `kunye.ladder.silent` | THE REFORGE DID NOT ANSWER. NOTHING IS GUESSED HERE. | REFORGE CEVAP VERMEDİ. BURADA HİÇBİR ŞEY TAHMİN EDİLMEZ. |

**Kilitli basamağın şartı iki yoldan yazılır (2. tur):** Reforge yolu olan
8 ad için "AFTER PARAGON +999" (önceki basamağın tepesi); yolu olmayan 30
ad için "RANK 4–10 LANDS A PIECE" — tahtanın dilimi deterministiktir ve o
basamağa BİR parça indirir; hangi adın geleceği seçilmez, cümle bu yüzden
*"a piece"* der. "Şansla açılır" yazılmadı; "AFTER +9" de yazılmadı çünkü
dövülmeyen bir ad için oynanarak karşılanamaz bir şart olurdu.
**`hundred` satırı** `isGuaranteed`in oyuncu dilidir: aynı seviye +50, beş
Boost Scroll +25 — yüz her zaman ulaşılabilir (Apple kumar savunması,
`refinement.types.ts` "deterministic-path preview").

### 1.5 Blok ③ — elde dizeleri

| Anahtar | EN | TR |
|---|---|---|
| `kunye.hand.free.all` | ×%@ · ALL FREE | ×%@ · HEPSİ SERBEST |
| `kunye.hand.free.some` | ×%@ FREE OF ×%@ · %@ LISTED ON THE TERMINAL | ×%@ SERBEST / ×%@ · %@ TERMINAL'DE LİSTEDE |
| `kunye.hand.burn.material` | Burns only into its own name. At the target's level: +%@ on the roll. | Yalnız kendi adına yakılır. Hedefin seviyesindeyse: zara +%@. |
| `kunye.hand.burn.spent` | Spent in the Reforge. Cost, not material. | Reforge'da harcanır. Malzeme değil, bedel. |
| `kunye.hand.burn.none` | Not burned. The Reforge does not take this name. | Yakılmaz. Reforge bu adı almaz. |
| `kunye.hand.set` | %@ · %@/%@ HELD | %@ · %@/%@ ELDE |
| `kunye.hand.set.none` | NO SET · STANDS ALONE | SET YOK · TEK BAŞINA DURUR |
| `kunye.hand.more` | MORE OF THESE FALL IN LFA DROP AND GO TO THE LEADERBOARD'S TOP 25 EACH DAY. | YENİ KOPYALAR LFA DÜŞÜŞÜNDE DÜŞER VE HER GÜN LİDERLİK TABLOSUNUN İLK 25'İNE GİDER. |
| `kunye.hand.more.consumable` | MORE OF THESE FALL AT BASIC IN LFA DROP AND GO TO LEADERBOARD RANKS 26–100. | YENİ KOPYALAR LFA DÜŞÜŞÜNDE BASIC KADEMEDE DÜŞER VE LİDERLİK TABLOSUNDA 26–100. SIRAYA GİDER. |

**Kanal satırı (2. tur, Y2):** kanal adları `KokenKanali.ad` (LFA DROP ·
LEADERBOARD) ve TR Sicil tablosu (LFA DÜŞÜŞÜ · SIRALAMA) ile AYNI — ikinci
sözlük kurulmadı (T18 dersi). Erken-kullanıcı kapısı bu satıra yazılmadı:
oyuncunun arkasında kalan bir kapıya çağırmak ölü vaattir. Tier söylenmez.

### 1.6 Ton kararları
Hiçbir dizede "merak etme / yakında / az kaldı / son şans" yok (Y10). Şart
bir teselli değil bir ölçüdür. *"THE REFORGE DID NOT ANSWER. NOTHING IS
GUESSED HERE."* — sunucu susunca ekran da susar; formül uydurulmaz (Y5).
Mekaniğin adı **Quantum Reforge / Reforge** (T18); `RefineMaster` bir eşya
adıdır, çevrilmez; `quantum_reforge_adi_guard` yeşil.

---

## 2 · HAREKET — 🅿 **PARK-OLCUM**

**Sevk edilen hâlde künyenin kendi animasyonu YOKTUR ve bu bir karardır.**

**Tasarlanan efekt (park):** basamak işaretinin `RDLMotion.reveal` (0.22 s
easeOut, repoda yaşayan token) ile bir kez oturması; `RDLMotion.akici(.reveal)`
üzerinden, tek atış, `repeatForever` yok.

**(a) Kare bütçesi — veremiyorum.** Taban var ve KIRMIZI:
`karne/perf-taban-2026-08-22/OLCUM.md` (build 360 · iPhone Air · min 107 fps
kapı ≥110 ✗ · hitch 14,5 ms/s kapı ≤5 ✗). Belge park efektlerini BLOK B'ye
bağlıyor; künye için "sonra" cihaz örneği yok. Verebildiğim tek dürüst şey
**maliyet SINIFI**: gölge yok · blur/material yok · gradyan yok · `Canvas`/
`TimelineView` yok · parçacık yok — düz metin + `RoundedRectangle` dolgu.
Sınıf ucuz görünüyor; **sayı yok, sayı olmadan efekt girmez**.

**(b) Reduce Motion hâli = BUGÜNKÜ SEVKİYAT HÂLİ.** Künye, sahnenin kendi
tek-atış bant girişiyle gelir (`ItemStageView.bandIn`: opaklık + 10pt kayma —
mevcut, benim eklediğim bir hareket değil). Kapalıyken görünen şey boşluk
değil, aynı üç bloğun hareketsiz hâlidir.

**(c) Yaşam döngüsü.** `repeatForever` yok ⇒ durdurulacak ömür yok ⇒
`onDisappear` borcu yok. `ViewThatFits` + `ScrollView` bir yerleşimdir,
animasyon değil.

**(d) Nöbet borcu koruyor.** Y9: dosyada `ÖLÇÜM BORCU` kaydı varken
`withAnimation` · `.animation(` · `repeatForever` · `RDLMotion` · `Animation.`
· `.transition(` belirirse kırmızı; ham `withAnimation(.easeInOut…)` koşulsuz
yasak (Reduce Motion kapısını atlar).

**Kutlama grameri:** yeni kutlama ÜRETİLMEDİ. Künye bir okumadır; drop /
Reforge törenleri başka hatların elinde (çakışma listesi), dokunulmadı.

---

## 3 · UX

| soru | cevap |
|---|---|
| Hangi yüzey | Profile › Inventory › eşya satırı → `ItemStageView` (tam ekran sahne) › sicil bandı: OWNED/LEVEL/MASTERY · FORGED/GILDED · **KÜNYE (üç blok)** · KÖKEN hücresi · INSCRIPTION |
| Kaç dokunuş | **1** (envanter satırı → sahne). Sahnenin içinde ek dokunuş yok: künye bir OKUMADIR |
| Sığmazsa | Bant `ViewThatFits(in: .vertical)`: sığdığı sürece eski yerleşim AYNEN; sığmayan ekranda yalnız bant kaydırılır, sahne ve aksiyon bandı yerinde durur |
| Boş durum — 0. gün | E-posta hesabı: 3 dolu kart. Misafir: eşya yok ⇒ sahne açılmaz; envanterin kilitli vitrini `LockedRelicTile` (silüet + kanal, tier iddiası yok) |
| Boş durum — sunucu susar | ② `THE REFORGE DID NOT ANSWER. NOTHING IS GUESSED HERE.` (formül yok) · okurken `READING THE REFORGE` |
| Dalsız eşya (30/38) | ① `CARRIES NO STAT — WORN, NOT WIELDED.` · ② basamaklar + `The Reforge does not take this name…` + kilitli şart "RANK 4–10 LANDS A PIECE" · ③ `Not burned…` |
| Consumable (3) | ① `NO STAT — SPENT IN THE REFORGE, NOT WORN.` · ② `NO LADDER…` (basamak çizilmez) · ③ `Spent in the Reforge. Cost, not material.` + 26–100 kanal satırı |
| Nötr seviye | ① `NOTHING YET AT THIS LEVEL. THE REFORGE IS THE ONLY WAY UP.` (sessiz ton) — FIRE_MASTER +0 ilk kartı budur |
| Dokunma hedefi | **YOK, bilerek** — künyede `Button`/tap yok (Y7). 44pt kuralı bu yüzden tetiklenmez; kapı olursa nöbet kırmızı + ≥44pt + DÜĞME rolü şart |
| VoiceOver | Her blok **tek öğe** (`.accessibilityElement(children: .combine)` — Y13): göz ne görüyorsa kulak onu duyar; kanal satırı da okunur |
| Dinamik tip | Sabit punto **0**: `.caption`/`.caption2` monospaced semantik stiller, "Daha Büyük Metin" ile ölçeklenir; satırlar `minimumScaleFactor(0.7)` + `lineLimit(1)` (basamak) / çok satır (cümle) |
| Kazanılan ≠ satın alınan | Künye **nötr**: `brandGold` 0. Kanıt altını sahnede yalnız `KokenHucresi` (`brandGold`, kapısı `KazanimIzi.rozetBasar`). Kilitli basamak `colorTextMutedDark2.opacity(0.35)`; mevcut basamak tier `nameColor`; tırmanılan beyaz %50 |
| Sahte aciliyet | Sıfır. Geri sayım yok, "son şans" yok, süre yok (Y10 sözlüğü EN+TR) |
| Sayı dili | Bedel tam ve gruplu (`TrueScale.exactAmount` — FACT-4); yüzde okunduğu gibi (98,9 → 99 OLMAZ); ZeroLaw: ×0 basılmaz, `NOT YET` |

---

## 4 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

1. **Stat enflasyonu** (ref. HP 346199 · ATK 33223 · güç 6183K): büyük sayı
   derinlik değil gürültüdür; LFA'nın çiğ APS sıralaması bu dile kapalı.
   Bizim sayılar motorun uyguladığı sayılardır ve nötr seviyede HİÇ basılmaz.
2. **Künyede "satın al" kapısı** (ref. 12/64/65 paket künyeleri: ₺4999,99 /
   ₺2499,99 tuşları, "Free" satırı, Limit sayaçları): künye bir vitrin değil
   bir sicildir. `Button` yok, P1X harcatan kapı yok (Y7).
3. **"Öncesi/sonrası" tablosunu Reforge ekranına taşımak:** o yüzey BAŞKA
   HATTIN elinde (çakışma listesi); künye yalnız envanter sahnesini kapsar.
4. **"Şansla açılır" şartı:** kilitli basamağın şartı ya bir önceki basamağın
   tepesi (dövülen 8 ad) ya da tahtanın deterministik dilimi (30 ad) — ve
   dilim cümlesi "a piece" der, "it" demez (rütbe ödülü havuzdan rastgele).
5. **Sekme + yan düğme mimarisi** (ref. IMG_3403: Deploy Effect | Resonance
   sekmeleri, Overview/Upgrade/Buff yan tuşları, "!" rozeti): üç blok tek
   kartta, tek okumada. Ünlem rozeti bir dürtüdür, sözleşme değil.
6. **Yıldız şeridi** (ref. 6 boş yıldız = "6 basamak ileri"): bizim merdiven
   sunucunun gerçek dört basamağıdır; sahte bir altıncı basamak icat edilmez.
7. **Kilitli bonus satırını "Star.1" gibi bir alt sisteme bağlamak:** kilitli
   satır silinmez ama şartı bizim gerçek mekaniğimizdir (Reforge / tahta).
8. **Erken-kullanıcı kapısını kanal satırına yazmak:** oyuncunun arkasında
   kalan kapıya çağırmak ölü vaattir (`KokenKapisi.yok` emsali).

---

## 5 · NÖBET ve MUTASYON

**Nöbet:** `tools/numbers/kunye_uc_blok_guard.py` — **13 yasa** (0 yeşil ·
1 ihlal · 2 vakum; 13 dosya çapası + 11 gövde ayrıştırma kapısı + boş-küme
kapısı). `KUNYE_KOK=<dizin>` ile kopya ağaçta koşar (mutasyon sınavı canlı
ağaca yazmaz). Sunucu yolu daima canlı (kusak-0).

| yasa | ne çiviler |
|---|---|
| Y1 | DAL AYNASI — `KunyeEtkiDali` ≡ `ITEM_BLUEPRINTS` anahtarları; sekiz dalın sekizi sunucuda İŞLEYEN satır (rol, varlık değil) |
| Y2 | KANALSIZ İÇERİK YOK — tablodaki 41 kalem kapalı kümeden kanal taşır; her kanalın sunucu ROLÜ canlı; künye ③ kanal satırını ÇİZER; adlar `KokenKanali.ad` / Sicil TR ile AYNI |
| Y3 | SUNUCU-ÇAPA SAYILARI — 50 · 5 · 5 · 11010 · 10 + `REWARD_TABLE` dilimleri sayıca eşit |
| Y4 | MERDİVEN TAM — dört basamak sırayla; `after` / `rank.band` / `consumable` şartları; `EmptyView()` yok; şart Reforge yolunun VARLIĞINA göre seçilir |
| Y5 | SAYI OKUNUR, ÜRETİLMEZ — `.sessiz` → `ladder.silent`; okuyucu düşünce `.sessiz`; şans/bedel hesaplanmaz; önizleme alanları okunur; nötr seviye sayı basmaz |
| Y6 | KAZANILAN ≠ SATIN ALINAN — künyede `brandGold` 0; kilitli basamak nötr token; köken altını `rozetBasar` arkasında |
| Y7 | SİCİL, VİTRİN DEĞİL — `Button`/tap/satış sembolü/`.refine(` yok; `getPreview(` var |
| Y8 | AYNA — `enYedek` ≡ EN (anahtar + değer); TR anahtar kümesi aynı; [K] ×2 TR'de EN; yer tutucu paritesi; koddaki her anahtar tabloda |
| Y9 | ÖLÇÜLMEMİŞ HAREKET GİRMEZ — `ÖLÇÜM BORCU` kayıtlı + 6 hareket sembolü 0; ham `easeInOut` kaçağı koşulsuz yasak |
| Y10 | SAHTE ACİLİYET YOK — 19 sözcüklük sözlük, EN+TR |
| Y11 | MONTE + TEK GRAMER — sahne `KunyeUcBlok(item: item)` çizer; `statMetni(` (ikinci "ne yapar") yok; `KokenHucresi(` aynı bantta; `bandIn` künyeyi kapsar |
| Y12 | DİNAMİK TİP — künyede `.font(.system(size:` / `.font(.inter(` 0; semantik stil ≥3 |
| Y13 | OKUMA, KAPI DEĞİL — `.accessibilityElement(children: .combine)` ≥2 |

**Mutasyon karnesi (2026-09-11 00:1x):** `tools/numbers/kunye_uc_blok_mutasyon.py`
— dosyalar geçici ağaca kopyalanır, orada bozulur, nöbet `KUNYE_KOK` ile oraya
bakar; canlı SHA-256 önce == sonra (`kunye=adc65fc4… metin=83f23615…
sahne=9a157642… koken=e960168f… en=5bb2f2ff… tr=5695af73… icerik=cea92047…`).
Yedek: `reports/kunye-uc-blok-mutasyon/*.orijinal` (gitignore); karne:
`reports/kunye-uc-blok-mutasyon/karne.txt`.

```
M0  (temiz, CANLI ağaç)                                  → 0  ✅
M0  (temiz, SAHNE kopyası)                               → 0  ✅
M1  Y1  · dal kümesi sunucuyla ayrışamaz (ULTIMATE düşer)→ 1  ✅  swiftc -parse OK  kırılan=Y1
M2  Y3  · sunucu-çapa sayısı kayamaz (50 → 45)           → 1  ✅  kırılan=Y3
M3  Y4  · basamak silinemez (ANCIENT düşer)              → 1  ✅  kırılan=Y4
M4  Y6  · kilitli basamak altın olamaz                   → 1  ✅  kırılan=Y6
M5  Y7  · dokunma kapısı giremez                         → 1  ✅  kırılan=Y7
M6  Y8  · yedek ↔ EN ayrışamaz                           → 1  ✅  kırılan=Y8
M7  Y9  · borç açıkken hareket giremez                   → 1  ✅  kırılan=Y9
M8  Y10 · "LAST CHANCE" (EN + yedek birlikte)            → 1  ✅  kırılan=Y10
M9  Y11 · künye sahneden sökülemez (EmptyView)           → 1  ✅  kırılan=Y11
M10 Y12 · sabit punto giremez                            → 1  ✅  kırılan=Y12
M11 Y5  · önizleme düşünce tahmin yok                    → 1  ✅  kırılan=Y5
M12 Y2  · tabloda kanalsız kalem olamaz                  → 1  ✅  kırılan=Y2
M13 Y8  · TR'den anahtar düşemez                         → 1  ✅  kırılan=Y8
M14 Y2  · kanal satırı çizilmeden duramaz                → 1  ✅  kırılan=Y2
M15 Y2  · kanal adı sözlükten ayrılamaz ("THE BOARD")    → 1  ✅  kırılan=Y2
M16 Y13 · blok VoiceOver'a tek öğe olmaktan çıkamaz      → 1  ✅  kırılan=Y13
M17 Y11 · sahneye ikinci "ne yapar" hücresi dönemez      → 1  ✅  kırılan=Y11
M18 Y6  · köken altını kazanım kapısından kopamaz        → 1  ✅  kırılan=Y6
M19 Y3  · rütbe dilimi REWARD_TABLE'dan kayamaz          → 1  ✅  kırılan=Y3
M20 Y4  · dalsız eşyanın kilitli basamağı şartsız kalamaz→ 1  ✅  kırılan=Y4
M21 Y5  · nötr seviye sayı basamaz (ZeroLaw)             → 1  ✅  kırılan=Y5
K1  KONTROL · künye aralık değişikliği                   → 0  ✅
K2  KONTROL · yorumdaki yasak semboller                  → 0  ✅
K3  KONTROL · TR çevirisi serbest ("OYUN İÇİNDE")        → 0  ✅
K4  KONTROL · sahnede alakasız aralık değişikliği        → 0  ✅
SON (canlı ağaç)                                         → 0  ✅   SHA önce == sonra
```
**21 mutasyon kendi yasasını kırdı (her birinde `kırılan` TEK yasa), 4
kontrol yeşil kaldı, hepsi geçerli Swift, canlı ağaç el değmedi.**

### 🔴 Nöbetin kendi gürültüsü — iki kez, ikisi de kapandı
1. **`enYedek` vakumu:** sözlük köşeli parantez literali; süslü sayaçla
   kesince bir sonraki fonksiyonun gövdesi okundu → 0 kayıt → çıkış 2.
   Denk köşeli parantez sayacı (dize içi `[` sayılmaz) kondu.
2. **`"kunye.effect."` öneki anahtar sanıldı:** `"kunye.effect." + rawValue`
   literali Y8'de "tabloda yok" dedi. Nokta ile biten literal atlanır;
   dinamik anahtarlar dal kümesinden türetilir.
3. **[K] satır içi yorum kaydı ÖLDÜRÜYORDU:** `/* [K] */ "kunye.mantra" = …`
   ortak `strings_kayitlari` (satır başından çıpalı — 2026-08-24 dersi:
   yorumlanmış kayıt canlı sayılmasın) tarafından okunmuyordu. İşaret ayrı
   satıra alındı (EN+TR). Kardeş `.pending` bloklarında aynı satır-içi
   desen var — tabloya girerken aynı tuzağa düşer (§6-l).

---

## 6 · ⚠ AYNI TURDA ÇAKIŞMA — RAPOR

**(a) Bağlam sıfırlanması (kendi hattım).** 23:25–23:28 dosyaları
önceki turumun; 23:30'da boş bağlamla devam. SHA gözlemi: bu oturum
boyunca yabancı el değmedi. Kanıt: karnedeki SHA önce == sonra.

**(b) `kilitli_vitrin_guard` KIRMIZI — benim değil.** İlk taramamda (23:4x)
yeşildi; 23:51'de `Inventory.swift` başka bir el tarafından değiştirildi
(`git status` M · mtime 23:51) ve nöbet "KAPI 1/2 KAPALI:
`remainingCatalogSection`" dedi. **DOKUNMADIM.**

**(c) `bos_durum_altin_standart_guard` KIRMIZI — `WitnessSheet.swift`**
(vitrin-seyirci hattı). Dokunmadım.

**(d) `dinamik_tip_guard` KIRMIZI süit genelinde** (2528 > taban 2484;
aynı gecenin yeni dosyaları). Künye **0** site ekler (Y12); sahnedeki mevcut
`.font(.system(size:` siteleri değiştirilmedi (sayı artmadı).

**(e) `bash tools/nobetler.sh` KAPIDA KIRMIZI** — yabancı
`tools/numbers/hat_ocagi_mutasyon.py` ve `unvan_muhru_mutasyon.py` keşif
desenini taşıyor (`MUTASYON KOŞUSU NÖBET SANILDI`). Benim
`kunye_uc_blok_mutasyon.py` deseni taşımıyor ve listede DEĞİL. Süit
koşamadığı için bu kalemi ölçen nöbetler tek tek koşuldu (23 numbers + 8
i18n nöbeti): `quantum_reforge_adi` · `kazanc_beyani` · `esik_adlandirmasi`
· `muhur_sozlugu` · `olu_tap` · `dolar_isareti` · `ciplak_print` ·
`countdown_kadans` · `kazanim_sicili` · `koken_muhru` · `koken_kapisi` ·
`envanter_govde` · `rdl_glif` · `karar_yuku` · `kusanma_dili` ·
`cover_cikis` · `toren_yaz_oku` · `compliance_metin` · `drop_merdiveni_aynasi`
· `set_merdiveni` · `gorunum_slotu` · `bicim_belirteci_paritesi` ·
`kanonik_ad` · `doktrin_sesi` · `para_yuzeyi_dili` · `cevirisiz_kopya` ·
`hukuk_unvan_paritesi` · `sahipsiz_yuzey_dili` · `kisa_yuva_tasma` → hepsi
**yeşil**; kırmızılar yalnız (b)(c)(d).

**(f) Derleme.** Bu kabukta `xcodebuild` yok (aktif geliştirici dizini
CommandLineTools); depo betikleri gibi `DEVELOPER_DIR=/Applications/Xcode.app/
Contents/Developer` ile koşuldu (sim, Debug, `build/AgentDD`). Modül
**başkasının** `WitnessTip.swift:37/54`ünde düşüyor (main-actor `normalize`
nonisolated bağlamda). `-continue-building-after-errors` ile tekrar: bütün
dosyalar tip-denetiminden geçti, `KunyeUcBlok` · `KunyeMetin` ·
`ItemStageView` **0 hata** (loglar `/tmp/kunye_build{2,3}.log`).
**Son derleme (build4, 2026-09-11 00:2x, künyenin SON hâli — nötr kural
dâhil): `** BUILD SUCCEEDED **`, `XCODEBUILD EXIT 0`** — yabancı
`WitnessTip` hatası bu arada sahibi tarafından kapanmış (`/tmp/kunye_build4.log`).

**(g) OMEGATSU_MASTER sunucu içinde ayrışık:** `calculateItemStats` 1+level
(istemciye giden stat), `applyItemEffect` `Math.max(…, level)` (uygulanan).
Reforge ekranı ve iOS `LFAStore` taslağı (1+level) basar/uygular; skor motoru
`level`. Künye motoru basar. **LFA DONUK; sunucu hattının kalemi** — ana
oturuma raporlandı (önceki turum da raporlamıştı).

**(h) iOS oyun motoru ATACK/ULTIMATE'ı okumuyor, sunucu uyguluyor:**
`kazanc_beyani_guard` Y3'ün ölçtüğü şey iOS `LFAStore`; sunucu
`applyItemEffect` sekizini de uygular ve skor sunucuda. Oyuncu ekranda
(canlı combo sayacı) ATACK'ın +N'ini görmeyebilir, cüzdan görür. Künye
sunucuyu yankılar; ayrışma ölçülmeli (sunucu/iOS motor hattı).

**(i) ETKİ hücresi künyeyle DEĞİŞTİRİLDİ** (`ItemStageView`): aynı ekranda
iki "ne yapar" grameri olmasın (OMEGATSU'da iki sayı ayrışırdı).
`kazanc_beyani_guard` yeşil kaldı: `statLabel` okuyucuları
`QuantumForgeView` + `AnteroomShortlist`; `statName` 1 okuyucu.

**(j) İki seed, iki ad:** `src/seed/item.seed.json` ITM_* adları EN
("Simian Blade"), `src/scripts/migrate-items.ts` TR ("Maymun Kılıcı").
Künye `item.name`i SUNUCUDAN okur, ad üretmez; hangi seed'in prod'da
olduğu bu hattın ölçümü değil — tabloda migrate adları var, kaynağıyla.

**(k) `lfa.config.ts` `Basic: 1.00 // 100%` yorumu yanlış** (gövde %1) —
önceki turum ve komşu hat raporlamıştı; dokunulmadı.

**(l) Kardeş `.pending` bloklarında `/* [K] */ "anahtar" = …;` satır-içi
deseni** var (kayit-salonu, kul-rafi, sefer…): tabloya OLDUĞU GİBİ
eklenirse ortak `strings_kayitlari` o kayıtları ÖLÜ sayar (§5 gürültü 3).
Sahiplerine kalır; raporluyorum.

**(m) Sahne yerleşimi cihazda GÖRÜLMEDİ.** `ViewThatFits`/`ScrollView`
dalı derlendi, kare alınmadı (sim/cihaz bu oturumda koşulmadı; simülatör
başka hatların elinde olabilir). İNMİŞ damgası kare ister — **ÖLÇÜLMEDİ**.

---

## 7 · İTEM AİLESİ — VERİ TABLOSU (koddan üretildi: `ContentPacks/kunye/gen_kunye_icerik.py`)

Kaynak: `ContentPacks/kunye/kunye-icerik.json` (41 kalem · 38 non-consumable
· 8 dallı · 30 dalsız · 3 consumable). Bir kod üç seed'in birinde yoksa
üretim durur (vakum). Kanal sütunu kapalı kümedir (Y2).

| kod | ad (seed) | kaynak | dal | ① | ② | set | kanallar |
|---|---|---|---|---|---|---|---|
| `APS_MASTER` | APSMaster | `migrate-items.ts` | ✅ | `kunye.effect.APS_MASTER` | reforge-onizleme | — | lfa-drop · siralama-dilimi |
| `ATACK_MASTER` | AttackMaster | `migrate-items.ts` | ✅ | `kunye.effect.ATACK_MASTER` | reforge-onizleme | — | lfa-drop · siralama-dilimi |
| `FIRE_MASTER` | FireMaster | `migrate-items.ts` | ✅ | `kunye.effect.FIRE_MASTER` | reforge-onizleme | — | lfa-drop · siralama-dilimi · erken-kullanici |
| `KEYBOARD` | Keyboard | `migrate-items.ts` | ✅ | `kunye.effect.KEYBOARD` | reforge-onizleme | — | lfa-drop · siralama-dilimi · erken-kullanici |
| `OMEGATSU_MASTER` | OmegatsuMaster | `migrate-items.ts` | ✅ | `kunye.effect.OMEGATSU_MASTER` | reforge-onizleme | — | lfa-drop · siralama-dilimi |
| `PRISM_REFRACTOR` | Prism Refractor | `migrate-items.ts` | ✅ | `kunye.effect.PRISM_REFRACTOR` | reforge-onizleme | — | lfa-drop · siralama-dilimi |
| `REFINE_MASTER` | RefineMaster | `migrate-items.ts` | ✅ | `kunye.effect.REFINE_MASTER` | reforge-onizleme | — | lfa-drop · siralama-dilimi · erken-kullanici |
| `ULTIMATE_MASTER` | Ultimate Master | `master-items.seed.ts` | ✅ | `kunye.effect.ULTIMATE_MASTER` | reforge-onizleme | — | lfa-drop · siralama-dilimi |
| `BUSHIDO_ENSO_BRUSH` | Ensō Brush | `seed-bushido-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | BUSHIDŌ | lfa-drop · siralama-dilimi |
| `BUSHIDO_FUDO_EMBER` | Fudō Ember | `seed-bushido-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | BUSHIDŌ | lfa-drop · siralama-dilimi |
| `BUSHIDO_IKKEN_TAIKO` | Ikken Taiko | `seed-bushido-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | BUSHIDŌ | lfa-drop · siralama-dilimi |
| `BUSHIDO_MUSHIN_KEYS` | Mushin Keys | `seed-bushido-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | BUSHIDŌ | lfa-drop · siralama-dilimi |
| `BUSHIDO_ZANSHIN_BLADE` | Zanshin Blade | `seed-bushido-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | BUSHIDŌ | lfa-drop · siralama-dilimi |
| `CRITICAL_OVERDRIVE` | Critical Overdrive | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_001` | Chaos Blade | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_002` | Maymun Kılıcı | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_003` | Şiş kebap bıçak | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_004` | Buldozer Ezerkan | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_005` | Para Kaldıran | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_006` | Böcek Temizleyici | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_007` | Item Getiren | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_008` | Kolluk Kuvvetleri | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_009` | Item Silici | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_010` | Kazıklayıcı | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_011` | Şafağın Mızrağı | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_013` | Ioslayıcı | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `ITM_015` | Androidleyici | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `MOMENTUM_LENS` | Momentum Lens | `migrate-items.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | — | lfa-drop · siralama-dilimi |
| `TEMPEST_ARASHI_KEYS` | Arashi Keys | `seed-tempest-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TEMPEST | lfa-drop · siralama-dilimi |
| `TEMPEST_DENKO_COIL` | Denkō Coil | `seed-tempest-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TEMPEST | lfa-drop · siralama-dilimi |
| `TEMPEST_KAMINARI_DRUM` | Kaminari Drum | `seed-tempest-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TEMPEST | lfa-drop · siralama-dilimi |
| `TEMPEST_RAIKO_FANG` | Raikō Fang | `seed-tempest-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TEMPEST | lfa-drop · siralama-dilimi |
| `TEMPEST_SUSANOO_BANNER` | Susanoo Banner | `seed-tempest-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TEMPEST | lfa-drop · siralama-dilimi |
| `TETSU_ANVIL` | Tetsu Anvil | `seed-tetsu-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TETSU | lfa-drop · siralama-dilimi |
| `TETSU_BRAND` | Yakiin Brand | `seed-tetsu-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TETSU | lfa-drop · siralama-dilimi |
| `TETSU_CHAIN` | Kusari Weight | `seed-tetsu-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TETSU | lfa-drop · siralama-dilimi |
| `TETSU_CORE` | Tanren Core | `seed-tetsu-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TETSU | lfa-drop · siralama-dilimi |
| `TETSU_HAMMER` | Kaji Hammer | `seed-tetsu-line.ts` | — | `kunye.effect.none` | kunye.ladder.noPath | TETSU | lfa-drop · siralama-dilimi |
| `GOLD` | Gold | `migrate-items.ts` | — | `kunye.effect.consumable` | yok-harcanir | — | lfa-drop-basic · siralama-dilimi-26-100 |
| `REFINEMENT_BOOST_SCROLL` | Boost Scroll | `migrate-items.ts` | — | `kunye.effect.consumable` | yok-harcanir | — | lfa-drop-basic · siralama-dilimi-26-100 |
| `REFINEMENT_COPY_SCROLL` | Copy Scroll | `migrate-items.ts` | — | `kunye.effect.consumable.material` | yok-tuketilir (KARAR 133 d · #330) | — | lfa-drop-basic · siralama-dilimi-26-100 |

Havuz payı: dallı 8/38 = **%21.1** — düşen her ~4 eşyadan 3'ü künyede stat cümlesi BASMAZ; dürüst sessizlik bu tasarımın kuralıdır, kusuru değil.

---

## 8 · 2. TUR ÖZETİ — üç mercek koştu, üç doğruluk kusuru çıktı, üçü kapandı

| mercek | bulgu (1. tur sevkiyatında) | kapanış (2. tur) |
|---|---|---|
| **İddia doğruluğu** (ağırlık 2) | Kilitli basamağın şartı HER eşyada "AFTER +9" idi — 30 dalsız ad için oynanarak karşılanamaz bir şart (yalnız 8 taslak dövülür). Consumable'a dört basamaklı merdiven çiziliyordu (Basic kademe eşya merdiveninde yaşamaz). | `KunyeMerdiven.sart(_:reforgeYolu:)`: yolu olan ad "AFTER …", olmayan ad tahta dilimi "RANK 4–10 LANDS A PIECE" (`KunyeSunucuCapasi.rutbe*` ← `REWARD_TABLE`, Y3); consumable `kunye.ladder.consumable`, basamak çizilmez (Y4) · M19/M20 |
| **ZeroLaw / dürüst eksiklik** | 0. günün ilk kartı (FIRE_MASTER +0) "Flame stacks cap at 0" diye açılacaktı — bir yokluğun stat dilinde söylenişi. | Nötr eleman kuralı (`KunyeEtkiDali.notr`: toplamsal 0 / çarpımsal 1) → `kunye.effect.zero` *"NOTHING YET AT THIS LEVEL. THE REFORGE IS THE ONLY WAY UP."*, sessiz ton (Y5) · M21 |
| **Kanalsız içerik yok** | Künye kanal SÖYLEMİYORDU — sicil okunuyor, çoğalma yolu yalnız köken hücresinde ve yalnız kazanılmış satırda. Satın alınmış/bilinmeyen kökenli eşyanın sahnesinde hiçbir kanal cümlesi yoktu. | ③'e `kunye.hand.more` / `.consumable` kanal satırı; adlar `KokenKanali.ad` + Sicil TR ile aynı (Y2) · M12/M14/M15 |
| **Kod canlıda ≠ canlıda çalıştı** | `KunyeUcBlok(` hiçbir yerde MONTE değildi (0 çağrı) — ölü varış. | `ItemStageView.sicilBandi` içine, ETKİ hücresinin YERİNE (tek "ne yapar" grameri); bant `ViewThatFits` ile sığmazsa kaydırılır; `bandIn` tek-atış giriş korunur (Y11) · M9/M17 |
| **Erişilebilirlik** | Beş sabit punto sitesi — künye "Daha Büyük Metin" ayarına sağırdı; depo mandalı (2484) zaten kırmızıydı. | Semantik `.caption`/`.caption2` monospaced; künye 0 site (Y12) · M10 |
| **Nöbet gürültüsü** | `enYedek` köşeli literali süslü sayaçla kesilince 0 kayıt; `"kunye.effect."` öneki anahtar sanıldı; satır-içi `/* [K] */` kaydı ortak okuyucuda ÖLÜYDÜ. | Denk köşeli sayaç; nokta ile biten literal atlanır; [K] işareti ayrı satırda (EN+TR). |

**Sevk hâli:** kod + nöbet (13 yasa) + 21 mutasyon (her biri TEK yasasını kırdı) + 4 kontrol + `swiftc -parse` + modül tip-denetimi (0 hata, §6-f) · efekt PARK-OLCUM · cihaz karesi YOK (§6-m). COMMIT ATILMADI — ana oturum toplu commit atacak.
