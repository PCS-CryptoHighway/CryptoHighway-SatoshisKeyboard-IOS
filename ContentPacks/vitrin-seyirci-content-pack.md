# THE WITNESS — VİTRİNE SEYİRCİ · içerik paketi (2026-09-10 · indeks 21.6 / 6.30 · tür: yeni-sistem)

# SENTEZ: "kozmetik başkalarının göreceği satırda taşınır" mekanizması → CryptoHighway / LFA'nın ETRAFI

> **Mantra (EN kanonik, [K]):** *"A showcase without a witness is a mirror."*
> **Açık vitrin mantrası (EN kanonik, [K]):** *"You do not buy the eyes. You stand where they already look."*
> **Yaldız mantrası (EN kanonik, [K], yüzeysiz):** *"Gilding is wear, not paint."*

**İlke (tek cümle):** Vitrini değerli yapan şey bedeli değil **SEYİRCİSİDİR**;
görünürlük satılmaz, kazanılır.

**Tek gerçek kaynak (iOS aynası):** `ContentPacks/vitrin-seyirci/vitrin-seyirci-icerik.json`
**Sunucu kaynağı (kanon):** `CryptoHighwayServer/src/features/showcase/seyirci/seyirci.icerik.ts` (+ `.kapi` · `.cevap` · `.service` · `.route`)
**Nöbet (iOS):** `tools/numbers/vitrin_seyirci_guard.py` (Y0–Y13) · **Nöbet (sunucu):** `tests/showcase/vitrine-seyirci.test.ts` (§0–§11)
**Mutasyon (iOS):** `tools/numbers/vitrin_seyirci_mutasyon.py` → `karne/vitrin-seyirci/mutasyon-2026-09-10.txt` (15/15)
**Yaprak:** `CryptoHighway/Components/Showcase/Witness/WitnessSheet.swift` · **Punto kapısı:** `WitnessTip.swift`
**Model / servis:** `Model/WitnessShowcase.swift` · `Service/BackendService/WitnessService.swift` (YALNIZ GET)
**Kapılar:** `Components/LeaderBoard/LeaderBoardListView.swift` (tahta satırı) · `Components/Friends/FriendsDetailItem.swift` + `View/Main/Profile/ProfileSubViews/Friends.swift` (arkadaş satırı)
**Dizeler (canlı):** `Localization/{en,tr}.lproj/Localizable.strings` → `witness.*` (10 anahtar × 2 dil)

---

## 0. NEREDEN BAŞLADIM — ölçüm, varsayım değil

Bu tur boş bir sayfaya değil, **yarım kalmış bir sisteme** girdi. Diskte bulduğum:

| katman | durum (bu tur ölçüldü) |
|---|---|
| **Sunucu yarısı** | `kusak-0` worktree'sinde COMMİTLİ (`48b44e5`): `seyirci.icerik/kapi/cevap/service/route/schema/controller.ts` · `app.ts:392 app.use('/showcases', …)` auth sınırının altında · testler 51/51 · sunucu mutasyon karnesi TAM (7 + 1 kontrol, `tools/nobet/seyirci-mutasyon-karnesi.txt`). |
| **iOS yaprak** | `WitnessSheet.swift` · `WitnessShowcase.swift` · `WitnessViewModel.swift` · `WitnessService.swift` — İZLENMEYEN, bir önceki koşunun taslağı; başlıkları var olmayan bir nöbete (`vitrin_seyirci_guard.py`) atıf yapıyordu. |
| **iOS kapılar** | `LeaderBoardListView` (Button + tek `.sheet(item:)`), `FriendsDetailItem` (`showcaseAction`), `Friends` (`.vitrin` dalı) — `git diff` üç dosyada da YALNIZ bu hattın hunk'ları. |
| **Dizeler** | `witness.*` 10 anahtar EN+TR canlı tabloda (HEAD'de 0 → önceki koşu yazmış). |
| **Derleme** | `karne/vitrin-seyirci/xcodebuild-2026-09-10.log`: başka hattın hatasında durmuş (`Components/Kanit/KanitRafiView.swift:176`), `-devam` koşusu **BUILD INTERRUPTED** — yani iOS yarısı hiç derlenmemişti. |
| **Eksik** | içerik paketi YOK · iOS nöbeti YOK · mutasyon YOK · karne klasöründe yalnız iki build logu + boş `yedek/`. |

**Bu turda bulunan üç kusur (kod okunarak, log değil):**

1. **Derlenmeyen çağrı.** `FriendsDetailItem`in memberwise sırası `username · avatarUrl · deleteAction · gift · barter · message · showcaseAction`; `Friends.swift` çağrısı `showcaseAction:`ı `deleteAction:`tan ÖNCE geçiyordu — Swift'te derleme hatası. İlk build başka dosyada durduğu için hiç görülmemişti. Argüman en sona taşındı (bildirim sırası), yorumla çivilendi.
2. **Derleme aleti CLT'ye bakıyordu.** `xcodebuild` → *"requires Xcode, but active developer directory is CommandLineTools"*; önceki koşu Xcode'un tam yolunu kullanmış. `DEVELOPER_DIR` ile koşuldu (bkz. §VIII).
3. **Dinamik tip mandalı.** `dinamik_tip_guard.py` (bugün doğdu) depo genelinde 2.541 > 2.484 kırmızı; yaprağın payı **26 sabit punto sitesi**. Kural *"yeni metin sabit puntoyla girmez"*; depoda `@ScaledMetric`/`relativeTo` emsali **sıfır**. Çözüm §VI-erişilebilirlik: `WitnessTip` — yaprağın tek punto kapısı, gerçekten ölçekleniyor; klasörde sabit site **0**.

---

## I. MEKANİZMA KANUNLARI

1. **Kapı tek cümle:** vitrin, sahibi CANLI bir dönem tahtasında (DAILY/WEEKLY/MONTHLY)
   sıralı yüzün içinde DURUYORSA izleyiciye açılır. Para yok, abonelik yok, slot
   yok, arkadaşlık yok. `seyirciKapisi(siralar)` fonksiyonuna Gold/VIP/slot
   verilecek bir yer YOKTUR — görünürlüğü satılabilir yapmak için önce imzayı
   değiştirmek gerekir ve sunucu nöbeti (§2) tam orada durur.
2. **100 uydurma değil.** `lfa-leaderboard-reward.worker.ts REWARD_TABLE` son
   kademe `rankEnd: 100`, dağıtım `Math.min(rankedUserIds.length, 100)`. Oyunun
   BUGÜN sıralı saydığı dilim; yeni eşik icat edilmedi (sunucu §3 worker'dan türetir).
3. **Sıra kaynağı TEK:** Postgres `lfaSira` — listeyle AYNI anahtar, botlar
   dışarıda, satır yoksa null. Ödül worker'ının Redis ZSET lexicografik sırası
   KULLANILMAZ (iki sıra = ikiz-ekran kusuru).
4. **Ton sunucudan, istemci seçmez.** `tone: 'brandGold' | 'brandMuted'`
   `kazanim.ts kazanilmisMi` sözlüğünden türer; iOS `SeyirciTonu.renk` klasördeki
   TEK altın bağlamasıdır ve yalnız `== "brandGold"` kapısıyla yanar. Bilinmeyen
   ton nötre düşer (fail-closed). Kural iki yerde durursa yanlış taraf sessizce kayar.
5. **Beyaz liste, kara liste değil.** Zarf `copy · lines · player · relics ·
   standing · state · title · viewerIsOwner · witnessed`; oyuncu `avatarUrl · name ·
   username`; relic `gild · imageUrl · level · name · seal · tone`. Envanter
   miktarı · ham iç anahtar · bakiye · e-posta ASLA — sunucuda (§6) ve istemcide
   (Y4: `Decodable` tanımadığı anahtarı düşürür, model sunucudan geniş olamaz).
6. **Kapalı vitrin dürüsttür.** 404 değil 200: `state: UNWITNESSED`, raf boş,
   **kural zarfın içinde** (`unwitnessed.body`). "Gizlenmiş" değil "henüz
   açılmamış". Sahip kendi kapalı vitrinini görür ama gerçeği duyar: *"a mirror
   today"* — sahibe yalan söyleyen zarf sessiz kayıptır (bugün oyuncu görünmeyen
   bir rafa 1.000 Gold'la raf ekliyor; bu sistem satışı büyütmez, karşılığını VAR EDER).
7. **Çapa `username`.** Tahta satırı iç anahtarı bilerek siler
   (`delete r._userId`), arkadaş satırı `friend.id` taşır; ortak alan `username`
   (`@unique`). Ham `userId` ne istenir ne kabul edilir (`seyirci.schema.ts strict`).
8. **LFA'nın ETRAFINDA.** Tap zone'a hiçbir şey eklenmedi; yaprakta jest yok
   (tek yol `Button`), LFA tipi yok (Y11). Yaldız tetiği `lfa.socket.ts:342`
   zincir bittikten SONRA, fire-and-forget — mekaniğe sıfır temas.

---

## II. İÇERİK — EN kanonik ([K] damgalar çevrilmez)

### II.1 Adlar

| ne | EN kanonik | TR | nerede |
|---|---|---|---|
| sistem | **THE WITNESS** | vitrine seyirci (gövde) | dosya adları · nöbet · indeks |
| açık vitrin başlığı | **THE FACE YOU SHOW** | GÖSTERDİĞİN YÜZ | `witness.title` (zarf `copy.heading`) |
| kapalı vitrin başlığı | **NO WITNESS YET** | HENÜZ SEYİRCİ YOK | `unwitnessed.title` |
| raf şeridi | **CARRIED** | — ([K] mono şerit) | `WitnessSheet.relicRafi` |
| hat şeridi | **LINES** | — ([K] mono şerit) | `WitnessSheet.hatlar` |
| dönem adları | DAILY BOARD · WEEKLY BOARD · MONTHLY BOARD | GÜNLÜK · HAFTALIK · AYLIK TAHTA | `witness.period.*` |

Ad çakışması ölçüldü: "witness" kelimesi oyunda başka bir mekaniğin adı DEĞİL —
`OrderHubView` `salutes.witnessed` bir SAYAÇ alanı, `identity-claim.service.ts
findEligibilityWitness` iç bir yardımcı; oyuncuya görünen ikinci bir "WITNESS"
başlığı yok. "THRESHOLD/EŞİK" (L2 ekonomik kapı) ve "VOW/SWORN" (doktrin hattı)
sözcükleri bu sistemde geçmez.

### II.2 Mantralar — doktrin damgaları [K] (sunucu `MANTRALAR`)

| kod | EN | kanal | yüzey |
|---|---|---|---|
| `mantra.mirror` | A showcase without a witness is a mirror. | LFA_PERIOD_BOARD | kapalı vitrin, yaprağın dibi |
| `mantra.eyes` | You do not buy the eyes. You stand where they already look. | LFA_PERIOD_BOARD | açık vitrin, yaprağın dibi |
| `mantra.wear` | Gilding is wear, not paint. | IDENTITY_MASTERY | **PARK-YUZEY** — sunucu zarfı bugün yalnız mirror/eyes seçiyor; yüzey vermek `seyirci.cevap.ts`e yeni seçim dalı ister (sunucu commitli, bu tur açmadı) |

### II.3 Yüzey metinleri (sunucu `SEYIRCI_METINLERI` — JSON aynası birebir, Y3)

| kod | EN | TR | kanal |
|---|---|---|---|
| `witness.title` | THE FACE YOU SHOW | GÖSTERDİĞİN YÜZ | LFA_PERIOD_BOARD |
| `witness.subtitle` | Witnessed — this showcase stands on a period board. | Görüldü — bu vitrin bir dönem tahtasında duruyor. | LFA_PERIOD_BOARD |
| `unwitnessed.title` | NO WITNESS YET | HENÜZ SEYİRCİ YOK | LFA_PERIOD_BOARD |
| `unwitnessed.body` | A showcase opens to watchers by standing, not by paying. Stand inside the ranked hundred on the daily, weekly or monthly board and this face becomes visible. | Vitrin izleyiciye ödeyerek değil DURARAK açılır. Günlük, haftalık ya da aylık tahtada sıralı yüzün içinde dur — bu yüz o zaman görünür olur. | LFA_PERIOD_BOARD |
| `owner.mirror` | Your showcase is a mirror today. One standing turns it into a window. | Vitrinin bugün bir ayna. Bir kez sırada durmak onu pencereye çevirir. | LFA_PERIOD_BOARD |
| `relics.empty` | Nothing carried yet. What you carry is what they read. | Henüz taşınan bir şey yok. Ne taşıyorsan onu okurlar. | LFA_DROP |
| `seals.legend` | Gold marks proof. Everything bought stays quiet. | Altın kanıtı işaretler. Satın alınan sessiz kalır. | LFA_PERIOD_BOARD |

### II.4 Mühürler — relic'in KÖKENİ (kaynak sözlük `kazanim.ts`; bu tablo onun ekran dili)

| acquisition | EN | TR | kanal | görsel |
|---|---|---|---|---|
| `EARNED_RANK` | **BY RANK** | SIRAYLA | LFA_PERIOD_BOARD | kapsül dolgusu brandGold · mürekkep inkOnAccent |
| `EARNED_DROP` | **BY THE CHAIN** | ZİNCİRLE | LFA_DROP | " |
| `EARNED_EVENT` | **BY THE SEASON** | SEZONLA | EARLY_USER_EVENT | " |
| `UNKNOWN` · `PURCHASED_*` · `GRANT_SUB` | — | — | — | **mühür ÇİZİLMEZ** (nil), ad brandMuted, gri rozet YOK, teselli YOK |

**Yaldız (ayrı kanal, kökenden bağımsız):** `GILDED · 25 CHAINS` / `YALDIZLI · 25 ZİNCİR`
— IDENTITY_MASTERY. Satın alınmış bir kostüm 25 zincir boyunca TAKILIYKEN
yaldızlanabilir: çerçeve/ad **nötr** kalır (parça satın alınmış), yaldız satırı
**altın** olur (aşınma kazanılmış). İki kanal ayrı boyanır (sunucu §5).

### II.5 İstemci dizeleri (yaprağın kabuğu — canlı tablo `witness.*`, JSON aynası Y7)

| anahtar | EN | TR | yüzey |
|---|---|---|---|
| `witness.a11y.hint` | Opens the showcase | Vitrini açar | iki kapının VoiceOver ipucu |
| `witness.a11y.close` | Close the showcase | Vitrini kapat | kapat düğmesi etiketi |
| `witness.standing.line` | `#%1$d · %2$@` | `%2$@ · #%1$d` | duruş satırı (KONUM, rozet değil) |
| `witness.period.daily/weekly/monthly` | DAILY/WEEKLY/MONTHLY BOARD | GÜNLÜK/HAFTALIK/AYLIK TAHTA | duruş satırı |
| `witness.cta.arrange` | ARRANGE YOUR SHOWCASE | VİTRİNİNİ DİZ | boş raf kapısı → `pushShowcaseManagement()` |
| `witness.cta.stand` | STAND ON THE BOARD | TAHTADA DUR | kapalı vitrin / sahip-ayna kapısı → `pushLFA()` |
| `witness.error.title` | Could not read this showcase. | Bu vitrin okunamadı. | ağ hatası (boş-durum DEĞİL) |
| `witness.error.body` | The board did not answer. Read again. | Tahta cevap vermedi. Yeniden oku. | RE-READ |

### II.6 KANAL DEFTERİ — her cümle bir ÇAPA (nöbet Y2 ROL sorgusuyla ısırır)

| kanal | oyuncu cümlesi (EN / TR) | canlı kanıt (dosya :: ROL) |
|---|---|---|
| **LFA_PERIOD_BOARD** | Stand inside the ranked hundred on a period board. / Dönem tahtasında sıralı yüzün içinde dur. | `leaderboard.service.ts :: export async function lfaSira(` · `lfa-leaderboard-reward.worker.ts :: rankEnd: 100` + `Math.min(rankedUserIds.length, 100)` · `seyirci.service.ts :: lfaSira(hedef.id` |
| **LFA_DROP** | Taken from the chain, in the middle of the loop. / Zincirden alındı — döngünün ortasında. | `lfa.drop.ts :: acquisition: 'EARNED_DROP'` |
| **EARLY_USER_EVENT** | Given for being early, once, and never again. / Erken geldiğin için verildi — bir kez, bir daha değil. | `early-user-reward.service.ts :: 'EARNED_EVENT'` |
| **IDENTITY_MASTERY** | Twenty-five chains finished while you wore it. / Sen kuşanırken bitmiş yirmi beş zincir. | `identity-mastery.service.ts :: export const GILD_THRESHOLD = 25` + `masteryCount: { gte: GILD_THRESHOLD }` |
| **UÇ** (kanal değil, kapı) | — | `app.ts :: app.use('/showcases', showcaseWitnessRouter)` · `seyirci.route.ts :: router.use(authenticator)` ÖNCE, `router.get('/:username')` SONRA |

Y2 iki sunucu kökünü dener (ana kopya `main` dalında modülü taşımayabilir),
en az ihlal vereni seçer ve HANGİSİ olduğunu basar (bugün `kusak-0`).

---

## III. KAZANIM EĞRİSİ — koddan, uydurulmadan

- **Gün 1'de açılabilir — "oynadın" değil "sırada durdun" ile.**
  `leaderboard.handler.ts handleLfaLeaderboard` İLK skorda satırı doğurur
  (`create({… playCount: 1})`) ve `getPeriodStartsForDate` DAILY+WEEKLY+MONTHLY'yi
  aynı anda açar ⇒ tahtaya giriş 1 LFA turu mesafesinde. Kapı: üç dönemden en az
  birinde `rank ≤ 100`.
- **Küçük nüfusta kapı geniştir, nüfus büyüdükçe kendiliğinden daralır.** Bu
  sahte kıtlık değil ilan edilmiş bir sıra kuralıdır: geri sayım yok, satın
  alınamaz, kural zarfın içinde yazılı.
- **Derinlik mührü ayrı:** yaldız 25 tamamlanmış Omegatsu zinciri, parça
  takılıyken (`registerIdentityMasteryTick`, idempotent `updateMany`).
- **Duruş satırı** en iyi tek duruşu söyler: küçük sıra kazanır, eşit sırada uzun
  dönem ağır basar (MONTHLY 3 > WEEKLY 2 > DAILY 1) — *#7 · WEEKLY BOARD*.

**ÖLÇEMEDİĞİM (dürüstlük kaydı):**
- Bugün canlıda top-100'e girmek kaç skor ister — prod DB okuması çitli. *"Gün 1'de %X oyuncu geçer"* cümlesi bilerek KURULMADI.
- Yaldız kaç GÜN eder — seans başına zincir sayısı bu depodan ölçülemedi.
- Kare bütçesi — taban KIRMIZI (§V), efekt PARK.
- Cihaz karesi — bu turda sim/cihaz görüntüsü alınmadı; İNMİŞ damgası Reader'ın "telefona attım, bak" turuna bağlı (kod varlığı deneyim kanıtı değildir).

---

## IV. ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` (görsellere bakılmadı, analiz okundu).

| # | referansta ne var | almadık, çünkü |
|---|---|---|
| ① | **Gezilebilir 2.5D lonca sahnesi** — üyeler sahnede karakter, ≥8 tıklanabilir kapı, kilitli küre düğümleri (IMG_3379) | Ölçülmemiş sahne bütçesi (taban zaten kırmızı) ve bizde lonca YOK. Alınan yalnız mekanizma: "başkasını görürsün" tek bir yaprağa indi. |
| ② | **Profil satırında açılan alanlar** — seviye + EXP çubuğu · toplam güç 6183K · sunucu no · 6 savaşçı kadrosu · lonca adı · rozet sayısı (IMG_3255 Basic Info) | Okuma ucumuz YALNIZ 3 relic + köken mührü + yaldız + hat unvanı verir; envanter · bakiye · e-posta · iç anahtar ASLA (beyaz liste). "Güç" sayısı bizde yoktur: skor çiğ APS'tir; güç + kadro + seviye birleşince pay-to-win iması doğar. |
| ③ | **"Vitrini genişlet" bir MAĞAZA kalemi** (Player Settings / Accessory Shop ızgarası) | Görünürlük SATILMAZ. Gold yalnız raf SAYISINI değiştirir (`SHOWCASE_SLOT_PRICE_GOLD = 1000`, başka hattın yüzeyi — dokunulmadı); bu sistem o satışı büyütmez, karşılığını var eder. |
| ④ | **"Zone 1 Top 1" / "Zone 1 No. 42"** bölge/sunucu unvan rozetleri (IMG_3325) | Bölge/sunucu kavramı yok. Duruş satırı unvan değil ADRES'tir: brandCyan glif + nötr metin, altın DEĞİL — sıra bir kanıt rozeti değil o an durulan yerdir. |
| ⑤ | **Kilit ikonu / "Locked" / geri sayımlı açılış** | Kilit "ödersen açılır" der. Kapalı vitrin `eye.slash` ile "henüz açılmamış"tır; geri sayım / son şans dili YASAK (Y6). |
| ⑥ | **Özel isimler · karakter/şehir/hamle adları · ikonografi** | Hiç taşınmadı. Sözlük kendi evrenimizin: odak · sabır · zincir · döngünün ortası · tahta · duruş. Glifler SF sembolleri. |

**REDDEDİLENLER (gerekçeli):**

| aday | karar |
|---|---|
| İkinci kapı: "bir hattı 5/5 tamamla" → vitrin açılır | **RED.** BUSHIDO/TEMPEST/TETSU artık KOSTÜM ve SATILABİLİR (Reader 2026-08-11) ⇒ 5/5 sahiplik kapısı = görünürlüğün satılması. Kazanılmış hâli hedeflenebilir değil (`grantRewardItem` üniform rastgele; göç eski satırları UNKNOWN doğurdu) ⇒ açıldığı gün tamamlanamaz vaat. `identityTitleEarned` yine de GÖSTERİLİR (`UnvanMuhruKapsulu`), kapı olarak KULLANILMAZ. |
| Açılma anı için kutlama / ses | **RED.** Açılmak bir DURUM'dur; kazanım anı (sıralama ödülü) kendi host'unda kutlanır. İzole ses gürültüdür (Y12). |
| Tahta satırına "vitrini gör" ikonu/kolonu | **RED.** Satır zaten dokunuş alanı taşır; ikon olmayan bir tıklanabilirlik vaadi ve gürültü. Satır düğme olur, görünüm birebir kalır. |

---

## V. HAREKET SÖZLEŞMESİ — PARK-OLCUM (mekanik okunur)

**Taban:** `karne/perf-taban-2026-08-22/OLCUM.md` — BUILD 360 · ölçülen 6 okumanın
**6'sı KIRMIZI** (min fps 102–113 < 110 · hitch 36–83 ms/s > 5) · 3 satır
OLCULEMEDI. Nöbet Y8 bu tabanı **her koşuda** `plan_hijyen_guard.taban_olcumu_ayristir`
ile okur: taban kırmızıyken klasörde animasyon çağrısı = KIRMIZI; taban yeşile
dönerse `PARK-OLCUM` **bayat** sayılır (efekt önce/sonra ölçümle açılır ya da
gerekçe yeniden yazılır). Park bir yorum değil, bir mekanizmadır.

| | BUGÜN (canlı) | AÇILACAK HÂL (ölçümle) |
|---|---|---|
| hareket | yalnız iOS'un sheet sunum geçişi — ek maliyet **0**; içeride animasyon çağrısı **0** | relic'lerin kademeli varışı: `RDLMotion.akici(RDLMotion.reveal)` 220 ms + `staggerDelay(i)` 35 ms × ≤6 = ≤210 ms; yalnız opaklık + 6pt offset (Canvas yok, per-frame iş yok) |
| kare bütçesi | 0 ms eklendi (ölçülemeyen maliyet EKLENMEZ) | **ÖLÇÜLMEDİ** — açılış koşulu cihazda önce/sonra `perf_sample` ("sonra" = sonraki oyun oturumunun otomatik örnekleri; Reader'a yeniden okuma yaptırılmaz, T22) |
| Reduce Motion | sistem geçişini iOS kısaltır; içerik hareketsiz ve TAM — boşluk değil, dürüst statik hâl | `RDLMotion.honest(.reveal, travel: true)` → 120 ms çapraz geçiş |
| yaşam döngüsü | ambient/`repeatForever` YOK → durdurulacak şey yok; yaprak kapanınca `WitnessViewModel` serbest | tek atış; `onDisappear` gerekmez; `onAppear`da durum sıfır |
| zemin | `bgDeepEnd` DÜZ — blur/material yok | aynı |
| kutlama / ses | **YOK** — açılmak bir durumdur; izole ses gürültü | aynı |
| haptik | `hapticFeedback()` yalnız düğme basışında (standart dokunuş geri bildirimi) | aynı |

Doğrudan `withAnimation(` HER HÂLDE yasak (Reduce Motion kapısını atlar);
mutasyon MV7 bunu kanıtladı.

---

## VI. UX

**Yüzeyler ve dokunuş:**

| yüzey | dokunuş | jest | yuva | çapa |
|---|---|---|---|---|
| Sıralama satırı (`LeaderBoardListView` → `RankUserScore`) | **1** | satırın kendisi `Button` — yeni kolon YOK, yeni ikon YOK, görünüm birebir | TEK `.sheet(item: $seyirciHedefi)` (`sheet_zinciri_guard`: bir tip, bir yuva); `userVM` + `router` açıkça geçilir | `WitnessTarget(username: row.username)` |
| Arkadaş satırı (`FriendsDetailItem` avatar+ad → `Friends`) | **1** | `Button`; `showcaseAction` verilmezse alan düz kalır (istek satırları birebir aynı); beşinci CTA metni YOK | `Friends.Modal` enum'una `.vitrin(Friend)` — ikinci `.sheet` açılamaz | `hedef.username` |
| Kendi profilin (`IdentityShowcaseCard`) | — | **DOKUNULMADI** (başka hat) | — | — |

**Boş durumlar (çıplak "yok" yasak: glif · başlık · sebep · KAPI):**

| hâl | glif | başlık / sebep | kapı |
|---|---|---|---|
| Vitrin görülmemiş, izleyen yabancı | `eye.slash` (kilit DEĞİL) | NO WITNESS YET / `unwitnessed.body` — kural açıkça, geri sayımsız | **STAND ON THE BOARD** → `pushLFA()` |
| Vitrin açık ama raf boş | `square.dashed` | CARRIED / `relics.empty` | **ARRANGE YOUR SHOWCASE** → `pushShowcaseManagement()` (dizmek; slot satın alma akışı DEĞİL) |
| Sahip kapalı vitrinine bakıyor | — | THE FACE YOU SHOW / `owner.mirror` | **STAND ON THE BOARD** |
| Ağ cevap vermedi | `EmptyListView(isError:)` | `witness.error.*` — hata, boş vitrin değil | **RE-READ** |

**Erişilebilirlik:**
- İki kapı da `Button` → VoiceOver **DÜĞME** der; `.accessibilityHint(witness.a11y.hint)`.
- Kapat 44×44 pt **mutlak** (`.frame(minWidth: 44, minHeight: 44)` — normalize edilmez); kapılar `minHeight: 44`; arkadaş satırında avatar 48pt ⇒ ≥44.
- Relic karesi `accessibilityElement(children: .ignore)` + sesli etiket *"ad, BY RANK, GILDED · 25 CHAINS"* — renk TEK sinyal değil; mühür metni her zaman yazılır.
- **Dinamik tip:** punto tek kapıdan — `WitnessTip.inter` (`Font.custom(_:size:relativeTo: .body)`) ve `WitnessTip.mono/simge` (`UIFontMetrics` + `@Environment(\.dynamicTypeSize)` okunur → ayar değişince gövde yeniden çizilir). Varsayılan ayarda görünüm sabit puntoyla birebir; klasörde sabit site **0** (Y13).

**Görsel dil ayrımı (somut token):**

| ne | edinim | token | hex |
|---|---|---|---|
| köken mührü (BY RANK / BY THE CHAIN / BY THE SEASON) · yaldız satırı · kazanılmış hat unvanı | **kazanılan** | `Color.brandGold` | `FFD700` |
| satın alınmış / bilinmeyen kökenli relic adı · satın alınmış setten doğan unvan | nötr | `Color.brandMuted` | `94A3B8` |
| duruş satırı glifi · kapılar (STAND / ARRANGE) | açık | `Color.brandCyan` | `2DD4A8` |
| başlık · gövde · lejant · mantra · şerit | açık | `.colorTextDark` | — |

Bu sistemde **satın alınan hiçbir parça yoktur**; Y5 `edinim = "satin-alinan"`
gören ilk kalemde kırmızı yanar. Sahte aciliyet yok: geri sayım yok, "son şans" yok.

---

## VII. NÖBET ve MUTASYON KARNESİ

`tools/numbers/vitrin_seyirci_guard.py` — **on üç yasa + vakum**: Y0 kapı kendi
kurulumunu ölçer · Y1 kanalsız içerik yok · Y2 kanal kanıtı canlı (ROL, iki kök) ·
Y3 ayna ≡ kaynak · Y4 beyaz liste aynası · Y5 kazanılan ≠ satın alınan · Y6 sahte
aciliyet/sakinleştirme yok · Y7 dil paritesi + [K] · Y8 hareket kapısı (mekanik
taban) · Y9 tek yuva + çapa username · Y10 erişilebilirlik · Y11 LFA donuk/jest yok ·
Y12 kutlama/ses yok · Y13 dinamik tip.

M0 🟢 (26 kalem · 20 witness dizesi · 2 swift · kök `kusak-0` · taban build 360,
6/6 kırmızı). **13 mutasyon + 2 kontrol, 15/15** (`karne/vitrin-seyirci/mutasyon-2026-09-10.txt`):

```
MV1  yüzey metninden `kanal` silinir              → 🔴 Y1
MV2  JSON EN metni sunucudan sapar                → 🔴 Y3
MV3  modele `email` alanı eklenir                 → 🔴 Y4
MV4  nötr ton da altın olur                       → 🔴 Y5
MV5  oyuncu metnine 'Last chance — hurry'         → 🔴 Y6
MV6  JSON istemci dizesi canlı tablodan sapar     → 🔴 Y7
MV7  yaprağa doğrudan withAnimation(              → 🔴 Y8
MV8  WitnessTarget `userId` taşır                 → 🔴 Y9 (+Y4)
MV9  kapat düğmesi 30×30                          → 🔴 Y10
MV10 yaprağa .onTapGesture eklenir                → 🔴 Y11
MV11 yaprağa PnLCelebrationOverlay girer          → 🔴 Y12
MV12 bir metne sabit punto döner                  → 🔴 Y13
MV13 dedektör körleştirilir (VAKUM)               → 🔴 Y0  "11 kalem tarandı, dosyada 26 var"
MK1  JSON'a meşru `not` alanı                     → 🟢 KALDI
MK2  Swift YORUMUNA yasak jetonlar                → 🟢 KALDI  (yorum kodu taklit eder)
```

Yedekler mutasyondan **önce** `karne/vitrin-seyirci/yedek/` altına yazıldı; sha256
öncesi/sonrası birebir; geri yükleme sonrası taban 🟢. ⚠ `karne/*` `.gitignore:80`
ile İZLENMEZ — depoda görünmeyen kanıt yok hükmündedir; karnenin kalıcı kopyası
`ContentPacks/vitrin-seyirci/mutasyon-karnesi-2026-09-10.txt` (kul-rafi emsali). Mutasyon dosyası koşucu
desenini KASTEN taşımaz (YARDIMCI kovası) — paralel süpürmede kendi kendine koşup
ağacı mutasyona uğratmasın (anteroom dersi).

**Bu turda yakalanan tuzak — sıfır kapısı kördür.** İlk vakum kapısı yalnız
"kalem == 0" diyordu. `KALEM_BOLUMLERI = []` körleştirmesi sayıyı 26'dan **11**'e
düşürüyor (istemci dizeleri + yaldız listenin dışından geliyor), sıfıra değil —
kapı yeşil kalacaktı. Şimdi taranan sayı dosyadan DOĞRUDAN sayılan toplama eşit
olmak zorunda; MV13 tam bu satırla kırmızı yanıyor.

**Paylaşılan dosyalar mutasyona uğratılmadı:** `Localizable.strings` ve
tahta/arkadaş dosyaları başka hatlarla ortak; geri yükleme başkasının değişikliğini
ezerdi. Onların yasaları (Y7 canlı tablo, Y9/Y10 kapılar) JSON ve model üzerinden sınandı.

---

## VIII. DERLEME KANITI ve KOMŞU NÖBETLER

- `karne/vitrin-seyirci/xcodebuild-tur2-2026-09-10.log` (DEVELOPER_DIR ile, `-continue-building-after-errors`):
  tek hata `Components/Kanit/KanitRafiView.swift:176 type '()' cannot conform to 'View'` — **başka hattın izlenmeyen dosyası**; Witness · Friends · LeaderBoard dosyalarında **0 hata**.
- `karne/vitrin-seyirci/xcodebuild-tur3-2026-09-10.log`: başka hattın hatası kapanmış; kalan **2 hata BENİM** — `WitnessTip.swift:37/:54 call to main actor-isolated global function 'normalize' in a synchronous nonisolated context`. `normalize()` ana-aktör izoleli; punto kapısı `@MainActor` ile işaretlendi (çağrılar zaten `body`'den).
- `karne/vitrin-seyirci/xcodebuild-tur4-2026-09-11.log`: **`** BUILD SUCCEEDED **` · 0 hata** · WitnessTip · WitnessSheet · WitnessShowcase · WitnessViewModel · WitnessService · LeaderBoardListView · Friends derlendi. Nöbet tur-4'ten sonra yeniden 🟢.
- `karne/vitrin-seyirci/nobetler-2026-09-10.log`: tam süpürme **KOŞMADI** — koşucunun ön kapısı üç BAŞKA hattın mutasyon betiğini nöbet sanıp durdu (`hat_ocagi_mutasyon.py` · `kavsak_haritasi_mutasyon.py` · `unvan_muhru_mutasyon.py` koşucu desenini taşıyor). Bu hattın mutasyon dosyası listede YOK (deseni taşımıyor); nöbeti `sys.exit(main())` deseniyle keşfedilir. Süpürme o üç dosya düzeltilince koşar.
- Komşu nöbetler (bu turun ölçümü): `altin_yasasi` 🔴 ×2 — ikisi de başka hat (KanitRafiView · EnvanterHaritasi); Witness girişi izin listesinden geçmiş (`SeyirciTonu`). `sheet_zinciri` ✅ (⚠ taban bayat: Friends 2→1, indirilmeli). `anatomi_omurga` ✅ · `rdl_token` ✅ · `rdl_benimseme` ✅ · `kare_hizi_talebi` ✅ · `ios_sozlesme` ✅ · `vitrin_sozlesmesi` ✅ · `baslik_a11y` ✅ · `ciplak_print` ✅ · `dolar_isareti` ✅ · `olu_tap` ✅. `dinamik_tip` 🔴 depo geneli (2541 > 2484, birçok hat) — bu hattın payı 26 → **0**.

**Bitiş tanımı karşısında:** kod ✅ (derlendi) · nöbet ✅ (13 yasa + vakum) ·
mutasyon ✅ (13 + 2 kontrol, diske) · lokal doğrulama ✅ (tur-4 log) · commit ⏸
(ana oturum toplu atar) · cihaz karesi ⏸ (Reader: "telefona attım, bak").
