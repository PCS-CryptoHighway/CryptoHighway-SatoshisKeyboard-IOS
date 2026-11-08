# KANIT KOZMETİKLERİ — PROOF COSMETICS · içerik paketi (2026-09-10 · indeks 21.6 · tür: kozmetik-koleksiyon)

> **İlke:** referansta kozmetik TEK bir raf değil, her biri KENDİ doluluk sayacını ve
> KENDİ besleyicisini taşıyan bağımsız raflardır; aynı varlık iki ayrı hatta
> koleksiyonlaşabilir. Alınan şey bu MEKANİZMADIR: üç raf, üç ayrı sayaç, üç ayrı
> canlı yazar — hiçbiri diğerinin sayacını beslemez. Kozmetik böylece gücü hiç
> kirletmeden kalıcı bir ilerleme ekseni olur.
>
> **Kanal:** üç raf, üçü bugün canlı, üçü ayrı tabloya yaslanıyor —
> ① **QUANTUM REFORGE** (forge izi) · ② **sıralama dönem kapanışı** (dönem mührü) ·
> ③ **Omegatsu zinciri, kimlik parçası TAKILIYKEN** (yaldız). **Hiçbiri satılmaz —
> ve bu bir tercih değil, kodda yazılı bir gerçek.**
>
> **Mantra [K]:** `NOTHING HERE HAS A PRICE. EVERYTHING HERE HAS A THRESHOLD.`

---

## 0 · NEREDEN BAŞLADIM — ölçüm, varsayım değil

Bu tur başladığında (23:32) yüzey **zaten diskteydi**: aynı ana oturumun bir önceki
alt-ajanı (23:08 → 23:28, `ListAgents`te "completed") `Components/Kanit/` üçlüsünü,
sayfayı, iki `Kanit.strings` tablosunu, rota + profil satırını, nöbeti ve mutasyon
koşucusunu yazıp bitirmişti. Ölçüm eksiltmez, **başlangıç noktasını değiştirir**
(THE_NEW_READER §1): ikinci bir yüzey yazmadım; var olanı ÖLÇTÜM ve bitiş tanımına
taşıdım. Diskte bulduğum ve bulmadığım:

| katman | dosya | bu tur ölçülen durum |
|---|---|---|
| raf kurucu (saf) | `Components/Kanit/KanitKozmetikleri.swift` | üç raf · üç kanal yolu + sembolü · kilitli/elde/kazanıldı üç hâl · eşikler `TierConstants` + `IdentityAppearanceSlot.ustaEsik`ten (literal yok) |
| metin kapısı | `Components/Kanit/KanitMetin.swift` | kendi tablosu `Kanit.strings` (Localizable üstünde ölçülmüş yazma çakışması gerekçeli) · `enYedek` EN aynası |
| yüzey | `Components/Kanit/KanitRafiView.swift` | **DERLENMİYORDU** — `sayacMetni` `@ViewBuilder` içinde `if/else` ile ATAMA yapıyordu; `swiftc -parse` geçiyor, `xcodebuild` düşüyordu (*"type '()' cannot conform to 'View'"*, satır 176). Ayrıca **21 sabit punto sitesi** (dinamik_tip mandalı kırmızı) ve `Text(ZeroLaw.notYet)` (strings_doctor C14 +1) |
| sayfa + rota + profil | `KanitKozmetikleriView.swift` · `MainFlowRouter.swift` (`case .kanitKozmetikleri` + `pushKanitKozmetikleri`) · `Profile.swift` (PROOF COSMETICS satırı) | rota doğumda atanmış; profil satırı push ediyor |
| tablolar | `Localization/{en,tr}.lproj/Kanit.strings` | 35 anahtar, EN↔TR küme eşit, mantra TR'de EN |
| nöbet | `tools/numbers/kanit_kozmetikleri_guard.py` | **M0 KIRMIZI ×2** — (a) Y1 sunucu kökü olarak ana kopyayı seçiyordu, `getLfaSealedRanks` orada 0 / `kusak-0`'da 2 → yanlış alarm; (b) Y4 mantranın kendisini ("NOTHING HERE HAS A **PRICE**") Swift gövdesinde para dili sayıyordu |
| mutasyon | `tools/numbers/kanit_kozmetikleri_mutasyon.py` | yazılmış, **hiç koşulmamış** (`reports/` ve `karne/` altında karne YOK) |
| içerik paketi | — | **YOKTU** (bu dosya) |
| komşu nöbetler | `alert_dili_guard` · `altin_yasasi_guard` · `strings_doctor C14` · `dinamik_tip_guard` | dördü de bu yüzey yüzünden kırmızıydı |

**Bu turun işi:** derlemeyi açmak · dört komşu nöbeti gerçek nedenle kapatmak · nöbetin
iki yanlış alarmını mekanizmayla kapatmak (+ Y12) · mutasyonu KOŞMAK ve diske yazmak ·
bu paketi yazmak. Kod yeniden yazılmadı; raf mantığı, metinler ve hareket kararı
önceki ajanın hâliyle kaldı (bkz. §8 dokunulan/dokunulmayan).

---

## 1 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` (görsellere bakılmadı, analiz okundu).

| # | referansta ne var | almadık, çünkü |
|---|---|---|
| ① | **Besleyici olarak ÇEKİLİŞ** — hub raylarında "Draw" (IMG_3257 arka plan), Accessory Shop'ta rozetle alınan seri (IMG_3391). | Alamayız: loot box/gacha anayasada yok. Bizim üç kanalımızın üçü de DETERMİNİSTİK — forge seviyesi (`calcBaseChance(level<10) → 100`), dönem kapanışı (00:00 UTC worker, `processedAt`), kullanım sayacı (`masteryCount ≥ GILD_THRESHOLD`). Nöbet Y1 her rafın CANLI yazıcısını sunucuda AÇAR. |
| ② | **Kategori adları ve ikonografi** — Avatar / Avatar Frame / Sprite / Aura / Skin / Scene sekmeleri, isimli avatar ("Mad Ryu's Avatar"), "Initial Aura" (IMG_3256 · 3257 · 3259 · 3260). | Referansın IP'si. Eksenlerimiz kendi evrenimizin: **dövme izi · dönem · yaldız** (FORGE MARK · PERIOD SEAL · GILT GROUND). Glifler sistem SF sembolleri (`flame` · `calendar.badge.checkmark` · `seal.fill`). |
| ③ | **"This shop automatically refreshes every day · Auto refresh time 05:16:14"** (IMG_3391) ve sekmedeki kırmızı yeni-içerik rozeti (IMG_3256/3257/3259). | Kozmetik raf YENİLENMEZ, KAÇIRILAMAZ, KAPANMAZ — "erteleme kolaylığı satılamaz" hükmünün ikizi: **kaçırma korkusu da satılamaz**. Mühür rafının 12'lik sunucu tavanı (`MUHUR_SAYISI`) bir GÖRÜNTÜLEME sınırıdır, kapanma değil; ekranda hiç basılmaz. Nöbet Y5: geri sayım / son şans / yenilenme / kayıp sözlüğü iki tabloda 0, "12/twelve/on iki" 0. |
| ④ | **Kozmetiği rozet parasıyla FİYATLAMAK** — "Limit 1/1", fiyat 1 rozet, üstte bakiye 0 (IMG_3391). | Kanıt kozmetiği bir FİYAT değil bir EŞİK taşır. Yaldız `gildedAt` yalnız `masteryCount >= 25` ile yazılır, hiçbir satın alma yolu ona dokunmaz (`identity-mastery.service.ts:4` "yaldız SATIN ALINAMAZ"). Nöbet Y4: fiyat/satın alma/paket dili gövde + iki tabloda 0 (mantra yalnız OLUMSUZLAMA ile "PRICE" der). |
| ⑤ | **Tek durum satırı "Unlocked / In Use"** — karo kökenini taşımaz (IMG_3256 · 3260). | Bizde karo ÜÇ hâl taşır ve üçü de çizilir: KİLİTLİ (şart + kapı) · ELDE (çerçeve açık, çip YOK — satın alınmış/bilinmeyen kökenli parça; sessiz, aşağılanmaz) · KAZANILDI (altın çip). Kazanılan ile satın alınan aynı görsel dili paylaşmaz (§4 token tablosu). |

---

## 2 · İÇERİK — EN kanonik ([K] damgalar çevrilmez)

### 2.1 Adlar

| ne | EN kanonik | TR (oyuncuya görünen) | nerede yaşar |
|---|---|---|---|
| sistem / sayfa başlığı | **PROOF COSMETICS** | KANIT KOZMETİKLERİ | `kanit.title` · `.pageTitle` · Profil satırı `kanit.row` «Proof Cosmetics / Kanıt Kozmetikleri» (X60-C4) |
| raf ③ (en üstte — 1. gün açılır) | **GILT GROUND** | YALDIZ ZEMİNİ | `kanit.shelf.gilt` · `KanitRafi.yaldiz` |
| raf ② (2. gün) | **PERIOD SEAL** | DÖNEM MÜHRÜ | `kanit.shelf.seal` · `KanitRafi.muhur` |
| raf ① (günü ÖLÇÜLEMEDİ → en altta) | **FORGE MARK** | DÖVME İZİ | `kanit.shelf.forge` · `KanitRafi.forge` |
| kanıt çipi (tek kelime, mono, altın) | **EARNED** | KAZANILDI | `kanit.state.earned` — `Color.brandGold` YALNIZ burada + `acikZemin` |
| kilitli karo damgası [K] | **NOT YET** | NOT YET | `ZeroLaw.notYet` (depo-geneli sıfır yasası; `Text(verbatim:)`) |
| sıfır sayaç [K] | **TO 3** | TO 3 | `ZeroLaw.toTarget(N)` — "0 / 3" yerine hedef |
| n/N sayacı (nötr) | **%1$d / %2$d EARNED** | %1$d / %2$d KAZANILDI | `kanit.count` |
| elde şeridi (nötr) | **%d held** · **Held, not earned.** | %d elinde · Elinde var; kazanılmadı. | `kanit.held.count` · `kanit.held.rule` |
| karo adları [K] | PARAGON · ANCIENT · PRIMAL (tier kanonu) · BUSHIDO · TEMPEST · TETSU (hat kanonu) | çevrilmez | `TierDisplayInfo.prefix` · `IdentitySet.rawValue` |
| dönem adları [Ç] | DAILY · WEEKLY · MONTHLY | GÜNLÜK · HAFTALIK · AYLIK | `stats.period.*` (Localizable, mevcut) |

### 2.2 Mantra ve raf kuralları — lore, ekranda yaşayan hâliyle

| yer | EN | TR |
|---|---|---|
| sayfa altı mantra **[K]** | NOTHING HERE HAS A PRICE. EVERYTHING HERE HAS A THRESHOLD. | (EN kalır) |
| alt başlık | Three shelves. None for sale. Each fed by a different channel. | Üç raf. Hiçbiri satılık değil. Her birini ayrı bir kanal besler. |
| GILT GROUND kuralı | Twenty-five chains with the line worn. The ground opens under the line and never closes. | Yirmi beş zincir, hat takılıyken. Zemin hattın altında açılır ve bir daha kapanmaz. |
| PERIOD SEAL kuralı | Be on the board when the period closes. The server dates the seal; nothing else can. | Dönem kapanırken tahtada ol. Mührün tarihini sunucu basar; başka hiçbir şey basamaz. |
| FORGE MARK kuralı | Carry one piece to the rung. The frame follows where the piece stands; the proof follows where it came from. | Bir parçayı basamağa taşı. Çerçeve parçanın durduğu yeri izler; kanıt geldiği yeri. |
| Paragon şartının alt satırı (yalnız kod-kanıtlı garanti) | Ten steps. Every one of them guaranteed. | On adım. Her biri garantili. |

Kural satırı raf BOŞKEN de yazılıdır — hedef gizlenmez (T10: zorluk gizlenemez).
Ton TME: zorluk bir bedel değil bir MÜLKİYET KANITI; sakinleştirme dili yok
(`doktrin_sesi_guard` iki kovada yeşil).

### 2.3 KANAL DEFTERİ — veri tablosu (tek gerçek kaynak sunucu; iOS sayar, hesaplamaz)

| raf | N | karo | KAZANILDI ne zaman | iOS'un okuduğu alan | CANLI YAZAR (sunucu, `kusak-0`) :: nöbetin aradığı sembol | eşik / tavan | kim ALAMAZ |
|---|---|---|---|---|---|---|---|
| ③ GILT GROUND | 3 (hat başına 1: BUSHIDO · TEMPEST · TETSU) | hat zemini | hattın herhangi bir parçası `gildedAt != nil` | `UserItem.isGilded` · `masteryCount` | `src/features/user/item/identity-mastery.service.ts` :: `GILD_THRESHOLD` (=25); tick `lfa.socket.ts:342 registerIdentityMasteryTick` — drop teslimi SONRASI, fire-and-forget, LFA matematiğine sıfır temas | 25 — iOS aynası `IdentityAppearanceSlot.ustaEsik`; metinde `%d` | kimse satın alamaz; `gildedAt: null` guard'lı idempotent yazım |
| ② PERIOD SEAL | 3 (DAILY · WEEKLY · MONTHLY; ALL_TIME kapanmaz → plakası yok) | dönem plakası | o dönem tipinde ≥1 satır `sealedAt != nil` | `SealedRankEntry.isSealed` · `rank` · `formattedSealedAt` | `src/features/statistics/statistics.service.ts` :: `getLfaSealedRanks` — mühür anı `LeaderboardRewardDistribution.processedAt`; basan `src/workers/lfa-leaderboard-reward.worker.ts` (00:00 UTC) | sunucu en çok 12 dönem döndürür (`MUHUR_SAYISI`) — GÖRÜNTÜLEME sınırı, ekranda BASILMAZ | istemci tarih basamaz; hiçbir SKU tarih satamaz |
| ① FORGE MARK | 3 (PARAGON · ANCIENT · PRIMAL basamakları) | tier çerçevesi | `level >= eşik` olan parça VARSA çerçeve açılır; çip yalnız `KazanimIzi.rozetBasar` (EARNED_*) parça ile | `UserItem.level` · `acquisition` | `src/features/refinement/refinement.service.ts` :: `calcBaseChance` — `level < STANDARD_MAX → 100`; kademeler `STANDARD_MAX=10 · PARAGON_MAX=1010 · ANCIENT_MAX=11010` | iOS aynası `TierConstants.standardMax/paragonMax/ancientMax`; metinde `%d` | seviye satılmaz; Gold'la alınıp dövülen parça çerçeveyi AÇAR ama çipi ALAMAZ → **ELDE** hâli |

Ek gerçek (⚠ `level`i ÜÇ yazar besler): ocak (refinement.service), kademeli düşüş
(`lfa.drop.ts` tier'i önce roll eder), tahta ödülü (`lfa-leaderboard-reward.worker`
`REWARD_TABLE`). Çerçeve "parçanın durduğu basamağı" izler; kanıt parçanın kazanım
izinden gelir — kanal satırı bu yüzden üç adı birden anar: **QUANTUM REFORGE · TIERED
DROP · BOARD REWARD**.

Sıra ANLAMLI ve ÖLÇÜLMÜŞ: en erken açılan raf en üstte (yaldız → mühür → forge).

### 2.4 KAZANIM EĞRİSİ — koddan hesaplandı, uydurulmadı

- **③ YALDIZ — 1. GÜN, o günün ilk yarısı.** Günlük meydan okuma hedefleri 50–100 zincir/gün
  (`daily-challenge.config.ts:142…184 targetScore: 50,60,80,70,90,100,50`), `recordActivity('EXECUTE')`
  her Omegatsu'da (`daily-challenge.service.ts:61`). Hedefini tutturan oyuncu 25'i EN HAFİF
  GÜNÜN YARISINDA geçer. **Ön koşul:** kimlik hattı parçası TAKILI (en ucuzu 25.000 Gold —
  `seed-bushido-line.ts:38-66 priceGold`; GOLD ile, gerçek parayla veya P1X'le DEĞİL). Parça
  yoksa karo "No piece of this line yet" der ve LFA'ya değil, dürüstçe hattın kendisine
  bakılır.
- **② MÜHÜR — DAILY 2. GÜN.** İlk sıralanan koşudan sonraki 00:00 UTC worker koşusu
  (`scheduler.ts:291 cron '5 0 * * *'` LFA'yı `continue` ile atlar; tek dağıtıcı worker).
  WEEKLY en geç 8. gün (`yest.getUTCDay() === 0`, scheduler.ts:305) · MONTHLY en geç 32. gün
  (`today.getUTCDate() === 1`, :306). Dönem kapanmış ama defter yazmamışsa plaka AÇILMAZ,
  "bekliyor" basılır (`stats.sealed.pending`), tarih uydurulmaz.
- **① FORGE — ilk çerçeve level 10 = PARAGON +0.** 0→10 arası ON adımın ONU da %100
  (`calcBaseChance`). Bedel TAM ölçülebilir: `calcP1xCost = targetLevel × 1_000_000_000`
  ⇒ Σ(1..10) = **55.000.000.000 P1X** · `calcGoldCost = targetLevel` ⇒ **55 Gold** · her adımda
  bir eşit-seviye kurban.
  🔴 **GÜN SAYISI BU DEPODAN ÖLÇÜLEMEDİ:** P1X birikimi LFA skor tarafında (Redis/istemci)
  oluşuyor; sunucuda "P1X/koşu" sabiti yok (`grep p1xBalance src/features/lfa` → yalnız
  okuma, `lfa.controller.ts:97`). Tek sunucu musluğu `DAILY_STREAK_P1X_PER_DAY = 1000`
  (mission.progress.service.ts:35) — 55 milyarın yanında ölçü değil. Bu yüzden ekranda
  "N gün kaldı" YOK, yalnız "REACH RUNG %d" + Paragon için "Ten steps. Every one of them
  guaranteed." Ölçülmemiş gün sayısı yazılsaydı oyuncuya yalan söylerdi.

### 2.5 Oyuncuya görünen metinler — EN / TR paritesi (35 anahtar, `Kanit.strings`)

| anahtar | EN | TR |
|---|---|---|
| `kanit.title` | PROOF COSMETICS | KANIT KOZMETİKLERİ |
| `kanit.row` | Proof Cosmetics | Kanıt Kozmetikleri |
| `kanit.subtitle` | Three shelves. None for sale. Each fed by a different channel. | Üç raf. Hiçbiri satılık değil. Her birini ayrı bir kanal besler. |
| `kanit.mantra` [K] | NOTHING HERE HAS A PRICE. EVERYTHING HERE HAS A THRESHOLD. | (EN) |
| `kanit.shelf.gilt` / `.seal` / `.forge` | GILT GROUND / PERIOD SEAL / FORGE MARK | YALDIZ ZEMİNİ / DÖNEM MÜHRÜ / DÖVME İZİ |
| `kanit.rule.gilt` / `.seal` / `.forge` | (§2.2) | (§2.2) |
| `kanit.channel.gilt` | OMEGATSU CHAIN · LINE WORN | OMEGATSU ZİNCİRİ · HAT TAKILIYKEN |
| `kanit.channel.seal` | LEADERBOARD · PERIOD CLOSE | LİDERLİK TABLOSU · DÖNEM KAPANIŞI |
| `kanit.channel.forge` | QUANTUM REFORGE · TIERED DROP · BOARD REWARD | QUANTUM REFORGE · KADEMELİ DÜŞÜŞ · TABLO ÖDÜLÜ |
| `kanit.count` | %1$d / %2$d EARNED | %1$d / %2$d KAZANILDI |
| `kanit.state.earned` | EARNED | KAZANILDI |
| `kanit.forge.rung` | RUNG %d | BASAMAK %d |
| `kanit.cond.forge` | REACH RUNG %d | %d. BASAMAĞA ULAŞ |
| `kanit.cond.forge.paragon` | Ten steps. Every one of them guaranteed. | On adım. Her biri garantili. |
| `kanit.cond.seal` | On the board at close | Kapanışta tabloda ol |
| `kanit.cond.gilt` | %1$d / %2$d CHAINS · WORN | %1$d / %2$d ZİNCİR · TAKILIYKEN |
| `kanit.cond.gilt.noPiece` | No piece of this line yet | Bu hattan henüz parça yok |
| `kanit.seal.best` | BEST #%d | EN İYİ #%d |
| `kanit.gate.lfa` / `.board` / `.forge` | OPEN LASER FOCUS AGAIN / SEE THE BOARD / OPEN THE FORGE | LASER FOCUS AGAIN'İ AÇ / TAHTAYA BAK / OCAĞI AÇ |
| `kanit.record.reading` / `.silent` | READING THE RECORD / THE RECORD DID NOT ANSWER | SİCİL OKUNUYOR / SİCİL CEVAP VERMEDİ |
| `kanit.a11y.earned` / `.held` / `.locked` | %@, earned / %@, held, not earned / %@, locked, %@ | %@, kazanıldı / %@, elinde, kazanılmadı / %@, kilitli, %@ |
| `kanit.a11y.gate.lfa` / `.board` / `.forge` | Opens Laser Focus Again / Opens the leaderboard / Opens the forge | Laser Focus Again'i açar / Sıralamayı açar / Ocağı açar |
| `kanit.held.count` / `.rule` | %d held / Held, not earned. | %d elinde / Elinde var; kazanılmadı. |
| `kanit.gilt.chains` | %d chains | %d zincir |

Eşik sayıları METİNDE DEĞİL KODDA (`%d`): 25 `IdentityAppearanceSlot.ustaEsik`ten,
10/1010/11010 `TierConstants`ten. Sunucu eşiği değişirse ekran yalan söylemez (Y2).
`KanitMetin.enYedek` EN tablosunun BİREBİR aynasıdır; tablo bundle'a ulaşmazsa ekranda
anahtar adı değil doğru İngilizce görünür (Y9).

---

## 3 · HAREKET — 🅿 **PARK-OLCUM**: aday efektler parkta, varış RDL'nin var olan sınıfında

| kalem | hâl |
|---|---|
| **RDLMotion yolu** | Üç raf kartının TEK ATIŞLIK varışı: `.animation(RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(indeks))), value: varildi)` — 220 ms easeOut, kademe 0/35/70 ms (tavan 6), yalnız opaklık + 6 pt kayma. Doğrudan `withAnimation(.easeInOut(duration:))` YOK (Y7; M5 kanıtı). Bu, RDL'nin "rozet varışı, satır belirişi" için tanımladığı sınıfın kendisidir; **yeni bir maliyet sınıfı değildir**. |
| **Kare bütçesi (ms)** | 🔴 **İDDİA EDİLMİYOR.** Cihaz izi (iPhone Air · 120 Hz · 8,33 ms) olmadan bir ms yazmak "muhtemelen ucuz" demektir. Taban BUGÜN alındı ve **KIRMIZI**: `karne/perf-taban-2026-08-22/OLCUM.md` build 360 Release, prod `perf_sample` 69 örnek → **min fps 107 (kapı ≥110 ✗) · hitch 30 sn ORT 14,5 ms/s (kapı ≤5 ✗)**. Kırmızı tabana kare-başına iş EKLENMEZ. |
| **PARK edilen üç efekt** | (a) yeni kazanılan karoda tek atışlık altın süpürme · (b) kesik çizgili karoda nefes (`breathPeriod` 4,0 s, `repeatForever`) · (c) tier çerçevesinde parıltı. Üçü de kare-başına-iş sınıfı; ölçülmeden eklenmez. İçerik ve UX parkta DEĞİL. |
| **Reduce Motion hâli** | Kayma SIFIRLANIR (`@Environment(\.accessibilityReduceMotion)` → `offset 0`); opaklık `RDLMotion.honest` kapısında 120 ms çapraz-geçişe iner. Kapalıyken görünen şey BOŞLUK DEĞİL: aynı üç raf, aynı sayaçlar, aynı şartlar, aynı kapılar — hareketin içinde hiçbir bilgi yoktur. |
| **Yaşam döngüsü** | `onAppear` → `varildi = true` + mühür kaydını okur (`statsVM.fetchStatistics(title: "lfa")`); `onDisappear` → `varildi = false`. `repeatForever` · `TimelineView` · `Canvas` · `.blur(` · `Timer` YOK (Y7) ⇒ durdurulacak süregiden animasyon yok, `disablesAnimations` borcu yok. |
| **Kutlama** | YOK — ve bu bir karar: raf bir ödül değil bir SİCİLDİR. Yaldız ve mühür törenleri zaten kendi host'larında; buraya izole ses koymak gürültü olurdu (PnLCelebrationOverlay grameri kanonda kalır). Bu turun çakışma listesi kutlama tetiklerini zaten yasaklıyor. |
| **Park açma reçetesi** | Sayfa açılışında Instruments → Animation Hitches; (a)/(b)/(c) tek tek, efektli/efektsiz, "sonra" ölçümü bir sonraki oyun oturumunun otomatik `perf_sample` örnekleri (Reader'a yeniden okuma yaptırılmaz — T22). Fark ana iş parçacığında ≤ 0,2 ms **ve taban yeşil** ise efekt iner; değilse KALICI PARK. |

---

## 4 · UX

| yüzey | ne görünür | dokunuş | boş / nötr hâl |
|---|---|---|---|
| **Profil → PROOF COSMETICS satırı** (`ProfileItem`, `star`) | KAZANIM SİCİLİ satırının hemen altında: sicil "neyi KAZANDIN" der, kanıt kozmetikleri "kazandığın ne GİYİYOR" | Profil'den **1** · sekme çubuğundan **2** | satır her zaman var; sayfa hiçbir kapının arkasında değil (boş rafı saklamak hedefi gizlemektir) |
| **Sayfa** (`KanitKozmetikleriView` → `KanitRafiView`) | başlık + alt başlık → üç raf kartı (glif · ad · n/N sayacı · kural · KANAL satırı · 3 karo · varsa elde şeridi) → mantra | 0 — bakılır | ilk açılışta 9 karonun 9'u kilitli ve ÇİZİLİ: kesik çizgi + NOT YET + ŞART + kapı oku; sayaç "TO 3" (ZeroLaw); mühür rafı kaydı okurken "READING THE RECORD", okuyamazsa "THE RECORD DID NOT ANSWER" — "0" bir cevap değil, yokluk iddiasıdır |
| **Kilitli karo** | silüet (sönük tier çerçevesi / boş plaka / %25 ikon) · ad · NOT YET · şart (`%d`) · `arrow.up.right` | **1** — karonun kendisi `Button`; `ScaleButtonStyle` + `hapticFeedback()`; rota: yaldız → `pushLFAPlay()` · mühür → `pushLeaderBoard(context: .lfa)` · forge → `pushQuantumForge()` | altın YOK — hedef ışığı bile nötr |
| **Elde karo** (yalnız forge rafı) | çerçeve açık, RUNG %d, `brandMuted` | 0 — dokunulmaz | çip YOK, cümle YOK, gri "mühürsüz" rozeti YOK — satın alınan aşağılanmaz, sessizdir; raf altında nötr şerit "%d held · Held, not earned." |
| **Kazanılmış karo** | tam görsel · ad · sunucu gerçeği (RUNG %d / BEST #%d + mühür tarihi / %d chains) · altın EARNED çipi · altın zemin | 0 — bakılır | — |

**Erişilebilirlik:** hedef alanı her karoda `minHeight: 44` (normalize EDİLMEZ); kilitli karo
`accessibilityAddTraits(.isButton)` + etiket ("%@, locked, %@") + ipucu ("Opens the forge");
kazanılmış/elde karo `accessibilityElement(children: .ignore)` + tek cümle; punto
`KanitTip` üzerinden Dynamic Type ile büyür (varsayılan ayarda piksel-eş). Sahte aciliyet:
geri sayım / "son şans" / yenilenme / kayıp dili iki tabloda 0 (Y5).

**Token sözlüğü — kazanılan ≠ satın alınan, somut:**

| rol | KAZANILDI | ELDE (nötr) | KİLİTLİ (hedef) |
|---|---|---|---|
| zemin | `Color.brandGold.opacity(0.07)` dolgu + `.opacity(0.35)` çizgi (`acikZemin`) | `colorSurfaceDark2.opacity(0.6)` + `brandMuted.opacity(0.25)` çizgi | dolgu YOK; `colorTextMutedDark2.opacity(0.35)` kesik çizgi `[3,3]` |
| çip | `EARNED` — `Color.brandGold` mürekkep + `brandGold.opacity(0.7)` kapsül (`kanitCipi`) | YOK | `NOT YET` — `colorTextMutedDark2` |
| alt satır mürekkebi | `colorTextDark.opacity(0.62)` | `Color.brandMuted` | `colorTextDark.opacity(0.55)` |
| kapı oku | YOK | YOK | `Color.brandCyan.opacity(0.8)` |
| n/N sayacı | nötr `colorTextMutedDark2` — sayı bir rozet değildir | " | " |

`Color.brandGold` bu dosyada TAM 4 isabet, dördü `kanitCipi` + `acikZemin` bildirimlerinde
(Y3 bildirim haritası; `altin_yasasi_allow.txt` KAZANILDI sınıfı `1,3,0`).

---

## 5 · NÖBET — `tools/numbers/kanit_kozmetikleri_guard.py` · on iki yasa, adıyla

| yasa | ne çiviler |
|---|---|
| **Y0 VAKUM** | 9 dosya diskte · iki tablo ≥30 anahtar · sunucu deposu bulundu (ÇOK-ADAY: ana kopya + worktree'ler, en çok kanal çözen seçilir ve BASILIR — bu tur eklendi; yanlış alarm veren nöbet kapatılır). "Ölçemedim" bir başarı değildir. |
| **Y1 KANAL — kanalsız içerik yok** | her `KanitRafi` bir `kanalKaynagi` + `kanalSembolu` taşır; dosya SUNUCUDA vardır ve sembol YORUMSUZ gövdesindedir; EN kanal satırı bir kanal ADI anar (REFORGE/BOARD/LEADERBOARD/CHAIN/DROP); TR'de var; yüzey satırı ÇİZER (`kanalKey`). |
| **Y2 EŞİK KODDA** | 10/1010/11010 `TierConstants`ten, 25 `ustaEsik`ten; gövdede çıplak literal YOK; şart metinleri `%d`. |
| **Y3 ALTIN — kazanılan ≠ satın alınan görsel dili** | `brandGold` YALNIZ `kanitCipi` + `acikZemin`; `kilitliKaro` · `eldeKaro` · `eldeSeridi` · `sayacMetni` altın ailesinden hiçbir token taşımaz; kanıt seçicisi sunucu aynası (`rozetBasar` · `isGilded` · `isSealed`), yeni "kazanıldı mı" testi (`hasPrefix`) YOK. |
| **Y4 PARA** | gövde + iki tablo: fiyat / satın alma / paket / P1X / Gold dili 0; sınır cümleleri (mantra · alt başlık) yalnız OLUMSUZLAMA ile (bu tur: `enYedek` ayna satırları Swift taramasından düşürüldü — tablo kuralı zaten tartıyor). |
| **Y5 ACELE YOK** | geri sayım / son şans / yenilenme 0; mühür metinlerinde kayıp dili 0; "12/twelve/on iki" 0. |
| **Y6 KİLİT** | kurucu her raf için N karo üretir; yüzey `.kilitli` dalını `kilitliKaro` ile çizer; `ForEach` süzmez; şart `kanit.cond.*`; sıfır sayaç `ZeroLaw.toTarget`. |
| **Y7 HAREKET** | çıplak `withAnimation(` / ham `.animation(.easeInOut(` 0; `RDLMotion.honest` VAR; `repeatForever` ⇒ `onDisappear`; `TimelineView` · `Canvas` · `.blur(` · `Timer` 0. |
| **Y8 ÖLÜ RAF YOK** | sayfa `KanitRafiView()` çağırır; rota `case .kanitKozmetikleri` + `pushKanitKozmetikleri`; Profil satırı push eder ve başlığı kendi tablosundan okur. |
| **Y9 AYNA** | `enYedek` ≡ EN (anahtar VE değer); TR küme ≡ EN; mantra TR'de EN. |
| **Y10 LFA DONUK** | `LFAViewModel` · `LFAStore` · `scoreBN` · `comboCount` · `resolveDrop` · `equipItem` 0; jest (`onTapGesture` · `DragGesture` · `LongPressGesture` · `MagnificationGesture`) 0. |
| **Y11 ERİŞİM** | kilitli karo `.isButton` + etiket + ipucu; `minHeight: 44` ≥ 3. |
| **Y12 PUNTO** (bu tur) | Kanit yüzeyinde sabit punto kalıbı 0; `KanitTip.swift` diskte; yüzey onu çağırır — dinamik_tip mandalıyla AYNI regex. |

Her metin araması yorumsuz gövdede ([[feedback_yorum_kodu_taklit_eder]]; MK2 kanıtı).
Nöbet `tools/nobetler.sh` ile diskten keşfedilir; koşucu (`*_mutasyon.py`) keşif desenini
bilerek taşımaz.

**Komşu nöbetlerde bu yüzey için yapılanlar:** `alert_dili_guard` artık `.pageTitle`
literalini Localizable + kardeş tablolarda (`Kanit/Sicil/Kunye.strings`) çözer (yasa aynı:
iki dilde çözülmek zorunda; nerede durduğu değil çözülüp çözülmediği ölçülür) ·
`altin_yasasi_allow.txt`e `KanitRafiView` KAZANILDI `1,3,0` satırı · `strings_doctor C14`
için `Text(verbatim: ZeroLaw.notYet)` · `dinamik_tip` için 21 site → `KanitTip`.

---

## 6 · MUTASYON KARNESİ — her mutasyon KENDİ yasasını kırdı, ikisi kontrol yeşil kaldı

Koşucu `tools/numbers/kanit_kozmetikleri_mutasyon.py` → karne
`reports/kanit-kozmetikleri-mutasyon-2026-09-10.txt` (SÜRÜMLÜ kopya) + yerel kopya
`karne/kanit-kozmetikleri/karne-2026-09-10.txt`; yedek
`karne/kanit-kozmetikleri/yedek/` (9 canlı dosya, koşudan ÖNCE, birebir).
⚠ `karne/*` `.gitignore`da (satır 80): oradaki kopya ve yedek YEREL kalır; depoda
görünen kanıt `reports/` altındaki iki dosyadır (mutasyon + derleme).
Yöntem: geçici GÖLGE kopya (canlı ağaca dokunulmadı; M0' canlı ↔ yedek BİREBİR), her satır
anında diske, her Swift mutasyonu `xcrun swiftc -parse`, **kırmızı yetmez DOĞRU yasadan
kırmızı** (`\bYn\b`, yalnız beklenen yandıysa TEK YASA). M0 gölge ✅ · M0' canlı ✅.

| # | mutasyon | kırdığı | parse | sonuç |
|---|---|---|---|---|
| M1 | yaldız kanal kaynağı sunucuda olmayan dosyaya | Y1 | ✓ | 🔴 TEK YASA |
| M2 | kilitli karonun kesik çizgisi `brandGold` | Y3 | ✓ | 🔴 TEK YASA |
| M3 | yaldız eşiği literal `25` | Y2 | ✓ | 🔴 TEK YASA |
| M4 | mühür kuralına "Last chance —" (EN + yedek birlikte) | Y5 | ✓ | 🔴 TEK YASA |
| M5 | varış `.animation(.easeInOut(duration: 0.3))` — RDL dışı | Y7 | ✓ | 🔴 TEK YASA |
| M6 | rota `case .kanitKozmetikleri` satırı silinir | Y8 | ✓ | 🔴 TEK YASA |
| M7 | `ForEach(raf.karolar.filter { $0.durum != .kilitli })` | Y6 | ✓ | 🔴 TEK YASA |
| M8 | TR kapı metnine "4.999 Gold ile aç" | Y4 | ✓ | 🔴 TEK YASA |
| M9 | `enYedek` EARNED → OWNED (tablo değişmez) | Y9 | ✓ | 🔴 TEK YASA |
| M10 | `.accessibilityAddTraits(.isButton)` silinir | Y11 | ✓ | 🔴 TEK YASA |
| M11 | kazanılmış karoya `.onTapGesture { }` | Y10 | ✓ | 🔴 TEK YASA |
| M12 | TR tablosu SİLİNİR | Y0 | — | 🔴 TEK YASA (vakum, yeşil sayılmadı) |
| M13 | sayaç puntosu `.font(.system(size: normalize(9)…))`a döner | Y12 | ✓ | 🔴 TEK YASA |
| MK1 | KONTROL: `baslikBlogu` → `baslikBloguK` (davranış aynı) | — | ✓ | 🟢 KALDI |
| MK2 | KONTROL: YORUMDA `withAnimation(.easeInOut(duration: 0.3))` + `price · purchase · P1X` | — | ✓ | 🟢 KALDI |

`SONUÇ · mutasyon 13 · tek-yasa 13 · kontrol 2 · başarısız 0`.

**Derleme kanıtı (parse ≠ derleme):** `xcodebuild -scheme CryptoHighway -configuration Debug
-destination 'generic/platform=iOS Simulator'` (Xcode 26.6, `DEVELOPER_DIR` ile — makinede
`xcode-select` CLT'ye bakıyor). Üç koşu: ① 🔴 `KanitRafiView.swift:176` `@ViewBuilder`
içinde atama · ② 🔴 `KanitTip.swift:50/67` `normalize()` ana-aktör (Swift 6 yalıtımı) ·
③ 🔴 **başka hattın** `Components/Showcase/Witness/WitnessTip.swift:37/54` — aynı ana-aktör
kusuru (Kanit dosyalarında hata YOK; o dosyaya dokunulmadı) · ④ **GÖLGE ✅ exit 0** —
canlı ağacın rsync kopyasında WitnessTip'e TEK satır `@MainActor` yaması, ayrı DerivedData;
beş Kanit dosyası arm64 + x86_64 derlendi, Kanit için 0 uyarı; **`CryptoHighway.app/
en.lproj/Kanit.strings` (2067 B) ve `tr.lproj/Kanit.strings` (2698 B) bundle'a indi** —
senkron klasör grubu kendi tabloyu kopyalıyor, `KanitMetin.t` cihazda anahtar adı basmaz.
Ayrıntı: `reports/kanit-kozmetikleri-derleme-2026-09-10.txt` (sürümlü kopya; aynısı
`karne/kanit-kozmetikleri/derleme-2026-09-10.txt`). Parse geçen ilk kesim
derlenmiyordu — "derlenmeyen mutasyon kanıt değildir" cümlesi bu tur canlı ağacın kendisi
için geçerli çıktı. Canlı ağacın BÜTÜN olarak derlenmesi kardeş hattın WitnessTip
bir-satırlık borcuna bağlı (§7-f).

---

## 7 · KALAN — gizlenmiyor

| # | kalem | niye burada bitmedi | yol |
|---|---|---|---|
| a | **Forge rafının GÜN sayısı** | P1X musluğu bu depodan ölçülemez (§2.4) | LFA skor tarafında P1X/koşu dağılımı ölçülür (prod `perf_sample` gibi salt-okur örnek); ölçülmeden ekrana gün yazılmaz |
| b | **Üç park efekt** (süpürme · nefes · parıltı) | taban KIRMIZI, kare bütçesi ölçülmemiş | §3 park açma reçetesi |
| c | **Cihaz karesi YOK** | İNMİŞ damgası kare ister (HUKUM-DEFTERI YASAK-9); `device-deploy.sh` Reader-el | Profil → PROOF COSMETICS: 9 kilitli karo + bir yaldızlı hesapta altın çip kareleri `karne/kanit-kozmetikleri/` altına |
| d | **`KanitTip` ↔ `WitnessTip` ikinci kopya** | aynı mekanizma iki hatta; ortak `RDLTip`e terfi iki hat de indikten sonra (kardeş hattın dosyasına bağlanmak onun düşmesiyle bu rafı düşürürdü) | `Extensions&Enums/RDLTip.swift` + iki nöbet aynı kapıyı işaret eder |
| e | **Suit-seviyesi mandallar** (`dinamik_tip` 2528 > 2484 · `strings_doctor C14` 174 > 171 · `tek_yukleme` 80 > 79) | bu yüzeyin payı SIFIR (Kanit sabit punto 0 · Kanit C14 0 · Kanit spinner 0); kalan artış aynı dakikalarda uçuşta olan öteki hatların yeni dosyalarından | her hat kendi payını kapatır; mandal ortak |
| f | **`tools/nobetler.sh` başlamıyor** | başka hattın `tools/numbers/unvan_muhru_mutasyon.py` dosyası keşif deseni (`sys.exit(main())`) taşıyor → koşucu "MUTASYON KOŞUSU NÖBET SANILDI" ile çıkıyor; o dosyaya DOKUNULMADI | o hat `raise SystemExit(main())`e çevirir; bu tur suit tek tek koşuldu (263 nöbet) |
| g | **Harita hattının altın çapaları** (`HaritaKarti.swift` ×3 · `EnvanterHaritasi.swift`) `altin_yasasi_guard`ı kırmızı tutuyor | başka hattın dosyaları | o hat allow satırlarını yazar |
| h | **Localizable'a DOKUNULMADI** — raf kendi tablosunu taşır | ölçülmüş yazma çakışması (§0) | tablo `Kanit.strings` olarak kalır; birleştirme istenirse tek turda, çakışma bitince |

---

## 8 · ⚠ AYNI TURDA ÇAKIŞMA — rapor

- **Önceden var olan (önceki alt-ajanın, bu tur DEĞİŞTİRİLEN):** `Components/Kanit/KanitRafiView.swift`
  (derleme düzeltmesi `sayacMetni`/`sayacDegeri` · `Text(verbatim:)` · 21 punto → `KanitTip` ·
  `@Environment(\.dynamicTypeSize)`) · `tools/numbers/kanit_kozmetikleri_guard.py` (çok-aday
  sunucu kökü · Y4 ayna satırı · Y12) · `tools/numbers/kanit_kozmetikleri_mutasyon.py`
  (yeniden yazıldı: yedek diske, tek-yasa ölçümü, M10–M13, MK2, silme mutasyonu).
- **Önceden var olan, DOKUNULMAYAN:** `KanitKozmetikleri.swift` · `KanitMetin.swift` ·
  `KanitKozmetikleriView.swift` · `Kanit.strings` (EN/TR) · `MainFlowRouter.swift` ve
  `Profile.swift` içindeki kanıt satırları.
- **Bu tur YENİ:** `Components/Kanit/KanitTip.swift` · bu paket ·
  `reports/kanit-kozmetikleri-mutasyon-2026-09-10.txt` · `karne/kanit-kozmetikleri/{karne-…,
  yedek/, derleme-…}` · `tools/i18n/alert_dili_guard.py` (kardeş tablo çözümü, +1 blok) ·
  `tools/numbers/altin_yasasi_allow.txt` (+1 satır, sona ekleme).
- **Çakışma listesi (SelectPairSheet · Terminal numpad · abonelik/drop tabloları · Streak drop
  · kutlama tetikleri · Reforge bedel · isim rengi/vitrin slotu satın alma · DAILY SPIN/REFORGE
  BOOST · sunucu storefront-guard/teklif rayı/tests):** hiçbirine dokunulmadı. Vitrin SLOT
  satışı (`cosmetic-purchase.service.ts`, `ShowcaseManagement`) ile bu raf AYNI ekranda
  buluşmaz: yaldız "zemini" kendi sayfasında, brandGold; slot adedi kendi akışında, nötr.
- **Ağaçta uçuşta olan öteki hatlar (gözlendi, dokunulmadı):** Sefer · Kunye · Harita ·
  RecordHall · Witness/Showcase · Sicil (yarım yeniden adlandırma) · Tally · Interchange.
  `Profile.swift`, `MainFlowRouter.swift`, `Localizable.strings` bu hatların da elinde.
- Commit atılmadı (ana oturum atar).
