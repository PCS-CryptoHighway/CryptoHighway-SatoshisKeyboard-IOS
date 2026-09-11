# KAYIT SALONU — THE RECORD HALL · İÇERİK PAKETİ (①②③ + NÖBET + MUTASYON)

**Tarih:** 2026-09-10 (gece) · **Hat:** 21.6 — yeni sistem, **LFA'nın ETRAFINA** (içine değil)
**Tür:** yeni-sistem · **Durum:** KISMEN (içerik · hareket · UX · nöbet · mutasyon TAM; yüzey ve sunucu okuma ucu PARK — sebepleri §8)

| Parça | Yol |
|---|---|
| iOS tek kaynağı | `ContentPacks/kayit-salonu/kayit-salonu-icerik.json` |
| EN dize bloğu (bekleyen) | `ContentPacks/kayit-salonu/RecordHall.en.strings.pending` (81 anahtar) |
| TR dize bloğu (bekleyen) | `ContentPacks/kayit-salonu/RecordHall.tr.strings.pending` (81 anahtar) |
| Saf çekirdek | `CryptoHighway/Components/RecordHall/RecordHallReading.swift` (398 satır, yalnız Foundation, typecheck exit=0) |
| Nöbet (iOS) | `tools/numbers/kayit_salonu_icerik_guard.py` — 12 yasa + vakum, `--strict` ile typecheck |
| Mutasyon sınavı | `tools/numbers/kayit_salonu_mutasyon.py` → `karne/kayit-salonu/` + `ContentPacks/kayit-salonu/mutasyon-karnesi-2026-09-10.txt` |
| KANON (sunucu) | `CryptoHighwayServer/src/content/kayit-salonu/kayit-salonu.icerik.ts` (commit `48b44e5`) + `tests/icerik/kayit-salonu-nobet.test.ts` (50 iddia) |

> **Tez:** Yenilgi veriye çevrilir. Oyuncu bir sonraki denemeye tahminle değil
> KANITLA girer — ve o kanıt yeni bir lütuf değildir: zaten ÖLÇÜLMÜŞ olanın
> sahibine geri verilmesidir.
>
> **Mantra [K]:** *"Bring the file, not the feeling. — The Reader"*

---

## 0. BU TURDA NE OLDU — dürüst durum

1. **Sunucu hattı sabah inmişti** (00:39–00:43, commit `48b44e5`): bildirim + 50
   iddialık nöbet. Gece yeniden koşuldu: **49/50 kırmızıydı.** YASA-4 "masa bugün
   boş" sayımı, kardeş bildirim `paralel-kulvar.icerik.ts`in bir `/** */`
   bloğunda tabloyu ADIYLA anmasını "kullanan" saymıştı — yorum kodu taklit
   eder. Tek satır: sayım artık `yorumsuz()`dan geçiyor → **50/50**. Commit
   atılmadı (ana oturum toplu commit atacak).
2. **iOS aynası 23:24–23:28'de inmişti** (JSON + iki bekleyen dize + saf
   çekirdek, typecheck `exit=0`) ama **nöbeti ve mutasyonu YOKTU** — JSON kendi
   `nobet` bölümünde ikisinin adını veriyordu, dosyalar diskte değildi. Bu tur
   ikisi yazıldı ve koşuldu: **M0 🟢 (--strict, typecheck exit=0) · 18/18.**
3. Ayna kanonla mekanik olarak eşitlendi: kanon regex'le "cast" edilmez, tsx ile
   GERÇEKTEN yüklenir (48 kanon kalemi ↔ 29 iOS kalemi ↔ 162 dize anahtarı).

---

## ① İÇERİK

### 1.1 Adlar — EN kanonik, TR paritesi (kanondan; ikinci ad üretilmedi)

| Kimlik | EN | TR | Kanal | Durum |
|---|---|---|---|---|
| Sistem | **THE RECORD HALL** | KAYIT SALONU | omegatsu-zinciri | — |
| Katman ① | **THE ROW** | SATIR | omegatsu-zinciri | PARK-UC (§8) |
| Katman ② | **THE FALL FILE** | DÜŞÜŞ DOSYASI | dusus | CANLI-VERI |
| Katman ③ | **THE PATTERN** | DESEN | dusus | CANLI-VERI |
| Katman ④ | **SECOND PASS** | İKİNCİ GEÇİŞ | gunluk-zincir | PARK-UC (§8) |
| Mühür | **LESSON TAKEN** | DERS ALINDI | dusus | ödemez · geri alınmaz · brandGold |
| Mantra | *Bring the file, not the feeling. — The Reader* | [K] çevrilmez | dusus | PARK-UC (MantraVault kalemi `kiroku`, earnedBy *"your first sealed lesson"*) |

Ad kararları (ölçülmüş): **LEDGER** yok (sunucunun defteri) · **VOW/OATH/SWORN**
yok (doktrin hattı kuşanmak) · **UNSEALED** yok (mühür C anlamı; A ile C aynı
ekranda buluşamaz) · referans IP yok (Battle Report · Master Trial · Honor Shop ·
Newsflash). Kanon "VOW OF THE DAY" dedi, ayna **MANTRA OF THE DAY** der — sapma
JSON'da ölçümüyle yazılı (`satir_alanlari/gunun-mantrasi`), nöbet Y2 bu TEK
kimliği adıyla muaf tutar.

### 1.2 Lore (EN kanonik)

> The hall was not built to keep your best day. Your best day was already kept,
> and one number is a poor witness. The hall keeps the ordinary ones: the run
> that ended at forty, the position you opened without a line, the seven files
> that turned out to be the same file wearing seven dates. A record is not a
> trophy. It is the only thing that lets the next attempt begin with evidence
> instead of a guess. It is not sold here, and it never could be: it was
> measured off you, and it is only being handed back.

### 1.3 Veri tablosu — her alan ya ŞEMADAN gelir ya PARK'tır (uydurma yok)

**Satır (LFAScoreEntry — masa kurulu, sofra hiç açılmamış):**

| Alan | EN | Kaynak | Durum |
|---|---|---|---|
| tarih | DATE | `LFAScoreEntry.scoredAt` | ARSIVDE |
| skor | SCORE | `LFAScoreEntry.score` | ARSIVDE |
| tepe-aps | PEAK APS | `LFAScoreEntry.mr` | ARSIVDE |
| tepe-zincir | PEAK CHAIN | — | PARK-SEMA (koşu başına kolon yok; yazmak = migration) |
| drop | DROP | — | PARK-SEMA (hangi koşuya ait olduğu tutulmuyor; damga eşleştirme tahmindir) |
| gunun-mantrasi | MANTRA OF THE DAY | — | PARK-SEMA (mantra havuzu cihaz yereli; ikinci cihazda satır yalan söyler) |

**Dosya (ActiveMission — Postgres'te kalıcı, çürümez):** ENTRY · LIQUIDATION LINE ·
YOUR TARGET · YOUR LINE (`NONE SET` = kurmadığını söyleyen null) · THE TICK THAT
CLOSED IT · HOW IT ENDED · OPENED · CLOSED · POWER · PAIR — 10 alan ARSIVDE;
**PRICE PATH PARK-KAYNAK** (fiyat serisi hiçbir yerde saklanmıyor; tek OHLC ucu
oyun-içi pazar takasından mum üretir — alakasız seriyi "senin kaybın" diye
çizmek dosyanın tek işini yok eder). Oyuncuya söylenir:
*"THE PRICE PATH IS NOT DRAWN HERE. We do not store the price of your pair
minute by minute, and we will not draw a line from somewhere else and call it
yours. What is stored is exact, and it is all here."*

### 1.4 Desenler — yedi dosyadan ÇAPRAZ okunur, her biri bir SEANS yazar

| Desen | EN gövde | Seans (atama, ayar değil) | Durum |
|---|---|---|---|
| **NO LINE** | You opened without a line. The line still existed — it was drawn for you, at the liquidation price, by something that does not know you. | Next position: set the line before you set the size. | CANLI |
| **NO TARGET** | No target was set on these. A position with no exit above it can only end below it. | Next position: name the exit price out loud before you enter. | CANLI |
| **HELD TOO LONG** | Your falls stayed open longer than your closes. Holding was not patience here; patience has a line and waiting does not. | One position today. Close it at your line, early or not at all. | CANLI |
| **HEAVY HAND** | The power you carried into the falls was higher than the power you carried into the closes. The size chose the outcome before the market did. | Next three positions: the same power on all three. Any power. The same one. | CANLI |
| **SAME PAIR** | The files are different days and the same pair. You are not losing to the market. You are losing to one habit that happens to have a ticker. | Next session: any pair but that one. | CANLI |
| LINE TOO CLOSE | — | — | **PARK-OLCU** ("sıradan gürültü" bandı için yayınlanmış sayı yok; uydurulmadı) |

Okuma kuralı: yedinin **dördü** (çoğunluk — SKILL kararı, Reader veto); kıyas
kapanışı yoksa iki kıyas deseni (HELD TOO LONG · HEAVY HAND) **okunmaz** —
kıyassız iddia uydurmadır. Yedi dosya + yedi gün dönüş şartı. Mühür: atamadan
sonra AÇILAN ilk pencere; hiçbir yere yazılmaz, kapanmış satırların saf
fonksiyonudur (ikinci cihazda aynı türer; geri alınamazlık yapıdır).

### 1.5 Eşikler — beşi de YAYINLANMIŞ sabit, taban ölçü 1 zincir ≥ 3,7 sn

| Eşik | Açılan | Dayanak (canlı dosya) |
|---|---|---|
| Zincir 1 (~4 sn) | THE ROW | `isFirstChainOfDay` ilk EXECUTE'ta true |
| Zincir 10 (~37 sn) | mantra alanı (ilk) | `MantraVault.earnable` zanshin *"10 Omegatsu chains"* |
| Zincir 25 (~1,5 dk) | mantra alanı (ikinci) | enso *"25 Omegatsu chains"* |
| İlk gerçek LIQUIDATION | THE FALL FILE | `ceremony.firstFall` sunucu yazar — takvim değil DÜŞÜŞ açar |
| Gün 7 | THE PATTERN + seans | ember *"a 7-day return streak"* — *"Track the pain. Ask again: HOW?"* |
| Gün 30 | duvarın tamamı | certainty *"a 30-day return streak"* |

Kıyas: günlük hedef 50–100 zincir (3–6 dk) — salonun ilk üç eşiği bunun ÇOK
altında; oyuncu salonu kazanmak için fazladan hiçbir şey yapmıyor.

### 1.6 Kanallar — dördü CANLI, dördü BAYRAKSIZ (nöbet Y1 rolüyle ölçer)

| Kanal | TANIM | ÇAĞRI |
|---|---|---|
| omegatsu-zinciri | `lfa.leaderboard.ts` `static async updateRank(` | `lfa.socket.ts` `LFALeaderboardService.updateRank(userId` |
| streak | `mission.progress.service.ts` `isFirstChainOfDay = type === 'EXECUTE'` | `lfa.socket.ts` `recordActivity(userId, 'EXECUTE'` |
| gunluk-zincir | `daily-challenge.service.ts` `function bugunkuZincir(` | aynı dosya `bugunkuZincir(progress)` |
| dusus | `user-record.service.ts` `'ceremony.firstFall'` (REKOR_ANAHTARLARI) | `activeMission.service.ts` `yuksekSuIsaretiYaz(userId, 'ceremony.firstFall'` |

`evaluateFlagsForUser` → lfa · leaderboard · daily-challenge · leverage/activeMission
dizinlerinde **0** (yorumsuz). `mission/`de 2 isabet var ve ikisi de
`streakMilestonesEnabled` (THE ROAD, kilometre taşı ödülleri) — sayacı değil
ödülü kapılar; salon ödül değil satır okur.

### 1.7 Satış — SATILMAZ, kural miras alınır

`user-record.service.ts` başlığı: *"EKONOMİYE DOKUNMAZ… Rekor satılmaz, rekorla
ödül verilmez."* Dört katman ücretsiz · kilitli 0 · kırpılıp satılmaz · saklama
penceresi yok · ikinci geçiş P1X basmaz (`claimRedisKey` + `SET NX` yapısal
kilit, nöbet Y5 canlılığını ölçer). MONEY IN bağı **dolaylı ve öyle
etiketlendi**: tutundurma kalemi (Gelir = … × Tekrar); tek başına gelir açmaz.

---

## ② HAREKET / EFEKT — ölçülmemiş maliyet EKLENMEDİ

| Parça | RDLMotion yolu | Kare bütçesi dayanağı | Reduce Motion hâli | Yaşam döngüsü |
|---|---|---|---|---|
| satır varışı | `RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(i)))` | **EMSAL:** canlı `SicilKaidesi.swift` varışının birebir aynısı — yalnız opaklık + 6pt kayma, kademe tavanı 6×0,035 = 210 ms, tek atış; yeni per-frame iş sınıfı yok | kayma 0, opaklık kalır, 120 ms; satırlar yerinde okunur | onAppear tek atış; onDisappear sıfırlar; repeatForever YOK |
| dosya açılışı | `RDLMotion.akici(RDLMotion.panel)` | EMSAL: panel (spring 0,34/0,86) deponun kanonik çekmece yolu | 120 ms çapraz geçiş; dosya anında yerinde | sunum kapanınca biter |
| mühür basımı | `RDLMotion.akici(RDLMotion.state)` | EMSAL: state (0,14 s, yalnız renk+opaklık, travel yok) — DURUM değişimi, tören değil | renk geçişi anında | tek atış; mühür kalıcı durum |
| fiyat yolu çizimi | — | **PARK-OLCUM** (iki kez park: kaynak yok + Canvas/Path kare bütçesi ölçülmemiş yeni sınıf) | parkta bile boşluk yok: sayılar ve mesafeler | yok (park) |

🔴 **ms rakamı iddia edilmiyor** — cihaz izi yok; CANLI üç parça "yeniden
kullanım" iddiasıdır (nöbet Y10: ölçülmemiş CANLI efektin tek meşru dayanağı
`EMSAL:`). Kutlama YOK: mühür bir durum değişimidir; istenirse achievement host
(PnLCelebrationOverlay DNA), izole ses gürültüdür. Tap zone'a SIFIR temas.

---

## ③ UX

| Katman | Yol | Dokunuş | Hedef | VoiceOver |
|---|---|---|---|---|
| ROW | Profile › Record Hall › day | 2 | ≥44pt | DÜĞME (`recordhall.a11y.day`) |
| FALL_FILE | Profile › Record Hall › row file | 2 | ≥44pt | DÜĞME (`recordhall.a11y.file`) |
| PATTERN | Profile › Record Hall › PATTERN | 1 | ≥44pt | DÜĞME (`recordhall.a11y.pattern`) |
| SECOND_PASS | Profile › Record Hall › day › SECOND PASS | 2 | ≥44pt | DÜĞME |

**Boş durumlar** (çıplak "yok" yasak; özür yok, teselli yok):
- ROW → *NO ROWS YET. One chain writes the first one — about four seconds of play. There is nothing here to unlock and nothing here to wait for.*
- FALL FILE → *NO FALL YET. This file opens the first time a position is liquidated. It cannot be opened early, and nothing you can buy opens it.*
- PATTERN → *NOT ENOUGH FILES. A pattern needs seven. Six is a story, and a story will tell you whatever you already believe.* — kilit dili "LOCKED" demez, kalan mesafeyi söyler: `%d OF 7 FILES` · `%d OF 7 DAYS`
- SECOND PASS → *NOTHING FINISHED YET. A day can be run again once it is behind you. Finish one first; the hall will keep it.*

**Kazanılan ≠ satın alınan (somut token):** kanıt çipi ve LESSON TAKEN mührü
`Color.brandGold` (`FFD700`, canlı Color.swift'ten okunur); nötr gövde
`brandMuted` (`94A3B8`); kayıp SAYISI `brandRed`, satır kırmızı ZEMİN almaz.
Satın alınan taraf **yapısal olarak boş** — bu sistemde `satin-alinan` edinim
yoktur (nöbet Y3 ilk kalemde kırmızı). Sahte aciliyet yok: geri sayım / "son
şans" / "acele" sözlüğü kanondan okunur ve taranır. Gizlilik: salon yalnız
oyuncunun KENDİ satırlarını okur; rakip künyesi yoktur.

---

## ④ ALMADIKLARIMIZ (kopyalama değil ilke-çıkarma)

1. **Rakip dosyası hazır verilmedi** — bilgi bir özellik değil beceri olsun; rakiplik zaten kazanılıyor (`rakipGunSayisi`).
2. **30 günlük saklama penceresi** — kıtlık kaldıracı; kaybın kaydı mülkiyet kanıtıdır.
3. **Savunma dizilimi** — ayrı karar ("kaybedilen şey yalnız sıralama puanı"), bu adaya bulaştırılmadı.
4. **İkinci tur ödülü** — P1X basmaz; gün+oyuncu kilidi yapısal.
5. **×1,5 ikinci tur hedefi** — yayınlanmış sabit değil; ikinci geçiş hedefin ÜSTÜNDEKİ zinciri sayar.
6. **İnceleme kilidi** — "neden düştüğünü" kapı ardına koymak sessiz kayıptır.
7. **Fiyat yolu çizimi** — PARK-KAYNAK + PARK-OLCUM, ikisi de yazılı.
8. **Mühür töreni / mühür depolaması** — durum değişimidir; saf fonksiyondur.
9. **IP** — Battle Report · Master Trial · Honor Shop · Newsflash · rakip portreleri.

---

## ⑤ NÖBET — `tools/numbers/kayit_salonu_icerik_guard.py` (on iki yasa + vakum)

Y0 KANALSIZ İÇERİK YOK · Y1 KANAL CANLI + BAYRAKSIZ (rol sorgusu, çok-aday
sunucu kökü, bulunamazsa KIRMIZI) · Y2 AYNA ≡ KANON (kanon tsx ile yüklenir;
katman · alan · desen · mühür · metin · eşik · kanal eşlemesi; iki ölçülmüş
sapma ADIYLA muaf) · Y3 KAZANILAN ≠ SATIN ALINAN (hex canlı Color.swift'ten) ·
Y4 ÖLÜ VARIŞ YOK (PARK ⇒ yüzey null; PARK desen dizesiz; çağıran sayımı) ·
Y5 ÜCRETSİZ · SATILMAZ · ÖDÜL TEKRARLANMAZ (kilit canlı) · Y6 DOSYA UYDURMAZ
(kolon şemada; arşiv masası + indeksler + migration; Swift saklı alan sayısı =
ARSIVDE; PARK alan Swift'te doğamaz) · Y7 EŞİK UYDURULMAZ (MantraVault canlı
metinleri; 3,7 sn; Swift `filesRequired`) · Y8 DİL (kanonun kendi yasak
listeleri + ad çakışması; kelime sınırı) · Y9 PARİTE + [K] + YER TUTUCU ·
Y10 HAREKET KAPISI + SAF ÇEKİRDEK (`--strict` typecheck) · Y11 ULAŞILABİLİRLİK ·
VAKUM. `tools/nobetler.sh` keşfediyor (`sys.exit(main())`), mutasyon betiği
bilerek keşif dışı.

## ⑥ MUTASYON KARNESİ — 18/18 (kalıcı kopya: `ContentPacks/kayit-salonu/mutasyon-karnesi-2026-09-10.txt`)

| # | Mutasyon | Kırması beklenen | Sonuç |
|---|---|---|---|
| M0 | taban (--strict typecheck exit=0) | — | 🟢 |
| MA1 | FALL_FILE `kanal` silinir | Y0 | 🔴 Y0,Y2 (çift örtü) |
| MA2 | sunucu kökü yok edilir | Y1 | 🔴 TEK YASA |
| MA3 | yalnız ayna: EN desen gövdesi değişir | Y2 | 🔴 TEK YASA |
| MA4 | mühür token'ı brandMuted | Y3 | 🔴 TEK YASA |
| MA5 | PARK katman ROW'a yüzey | Y4 | 🔴 TEK YASA |
| MA6 | FALL_FILE kilitli=true | Y5 | 🔴 TEK YASA |
| MA7 | JSON+kanon: kaynak olmayan kolona | Y6 | 🔴 TEK YASA |
| MA8 | JSON+kanon: desen eşiği 7→5 | Y7 | 🔴 TEK YASA |
| MA9 | EN+kanon: "Last chance — hurry." | Y8 | 🔴 TEK YASA |
| MA10 | EN alt başlığa "sworn" | Y8 | 🔴 TEK YASA |
| MA11 | TR'den iOS'a özgü anahtar silinir | Y9 | 🔴 TEK YASA |
| MA12 | hareket yolu `withAnimation(.easeInOut(duration: 0.3))` | Y10 | 🔴 TEK YASA |
| MA13 | RecordHallProbe.swift `withAnimation(` | Y10 | 🔴 TEK YASA |
| MA14 | PATTERN 3 dokunuş | Y11 | 🔴 TEK YASA |
| MA15 | dize deseni körleştirilir (VAKUM) | yeşil DÖNMEMELİ | 🔴 |
| MK1 | EN aynasına yorum + sıra değişimi | — | 🟢 kaldı |
| MK2 | Swift YORUMUNDA withAnimation( | — | 🟢 kaldı |
| MK3 | komşu-hat prozası düzenlenir | — | 🟢 kaldı |

Geri yükleme sonrası taban 🟢 · ağaç yedekle birebir · kanon dokunulmamış.
Yedekler mutasyondan ÖNCE `karne/kayit-salonu/yedek/` altına yazıldı.

---

## ⑦ ÇAKIŞMA GÖZLEMLERİ (raporlanır, DOKUNULMADI)

- **FALL FILE ↔ THE RECKONING (dusus-defteri):** ikisi de aynı `ActiveMission`
  satırının dosyasını çizer. Öneri (SKILL, Reader veto): TEK dosya ekranı —
  salonun FALL FILE kapısı Reckoning'in dosyasını açar; salonun kendine özgü
  katkısı dosyalar ARASI desen + seans + mühürdür. **Karar ana oturumda.**
- **AD: "THE ROW"** — Reckoning'in dosya başlığı da THE ROW; bir ad iki mekanik.
  Öneri: Reckoning'in dosya başlığı "THE FILE". Komşunun dosyasına dokunulmadı.
- **dusus-defteri** JSON'u `tools/numbers/dusus_defteri_guard.py` adını veriyor;
  dosya DİSKTE YOK (yalnız `b0_dusus_guard.py`). Bu paketin sorunu değil.
- **Sunucu nöbeti düzeltmesi** `tests/icerik/kayit-salonu-nobet.test.ts` — tek
  satır (`yorumsuz(oku(goreli))`) + gerekçe yorumu; 49/50 → 50/50. Commit'siz.
- Ağaçta bu hattın dışında değişmiş dosyalar var (anteroom · set-merdiveni ·
  Sicil · Localizable.strings …) — kardeş hatlara ait, dokunulmadı.

## ⑧ KALAN — ve NİYE

| Kalan | Niye |
|---|---|
| `Profile › Record Hall` yüzeyi (ekran) | Saf çekirdek çağıransız (bilerek); yüzeyin doğuşu §7'deki tek-dosya-ekranı kararına bağlı — ana oturum. |
| ROW + SECOND PASS katmanları CANLI'ya | `LFAScoreEntry`yi yazan/okuyan sıfır satır: `lfa-score` kuyruğu tüketicisi + salt-okur GET sunucu hattının işi; uç doğmadan ekrana konursa ölü varış (Y4). |
| SECOND PASS hedefi | `getModifierForDate` rotasyonu iOS'ta YENİDEN HESAPLANMAZ; hedef satırla birlikte sunucudan gelmeli. |
| Fiyat yolu | PARK-KAYNAK + PARK-OLCUM. |
| LINE TOO CLOSE deseni | PARK-OLCU: yayınlanmış gürültü bandı yok. |
| Mantra `kiroku` MantraVault'a | kilidini açan olay (ilk LESSON TAKEN) yüzeysiz; PARK-UC. |
| Dize bloklarının `Localizable.strings`e girişi | iki dosya bu gece başka hatların elinde; blok `.pending` bekliyor, sahibi tur OLDUĞU GİBİ ekler. |
