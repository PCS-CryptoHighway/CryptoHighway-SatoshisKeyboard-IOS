# THE DAY LEDGER (GÜN DEFTERİ) — içerik paketi · 21.6 yeni-sistem · 2026-09-11

> **Tek gerçek kaynak:** sunucu bildirimi `src/content/gun-defteri/gun-defteri.icerik.ts`
> → iOS aynası `ContentPacks/gun-defteri/gun-defteri-icerik.json` (ELLE YAZILMAZ,
> `tools/numbers/gun_defteri_ayna_uret.py` üretir) → dizeler + çekirdek.
> Bu belge onların okunur hâlidir; ayrışırlarsa JSON değil **sunucu bildirimi** kazanır
> (nöbet YASA-12 AYNA ikisini karşılaştırır).
>
> **Durum:** `URETILDI-ICERIK+UX+CEKIRDEK · PARK-OLCUM (üç efekt) · PARK-YUZEY (ekran çizilmedi) · PARK-DIZE (canlı .strings'e eklenmedi)`

## İlke — "Dört saat döner, biri dönmez."

Oyuncu bugün hangi hakkı ne kadar kullandığını, hangi saatin ne zaman döndüğünü ve
hangi katmanın **hiç dönmediğini** tek yüzeyde okur. Defter bir ödül değil, kendi
emeğinin **makbuzudur**.

### Niye var — ölçülmüş sessiz kayıp, ve bugünkü gerçek hâli

Sunucu `season.service.ts` → `tickSeasonXp` gövdesinde `if (used >= cfg.dailyCap) return;`
ile HXP'yi **söylemeden** düşürüyor. Ağırlık merdiveninin 1. basamağı.

🔴 **BRIEF'İN BİR CÜMLESİ ARTIK ESKİ (ölçüm, 2026-09-11).** Brief iOS tarafını
*"`HighwayPassView.swift:705-726` tavanı sabit literal olarak basıp KULLANIMI hiç
göstermiyor"* diye çapaladı. Bugün o kod **yok**: elle yazılmış `hxpSources` tablosu
2026-09-10'da söküldü, kart artık sunucunun `dailyQuota` alanını okuyor
(`Text(verbatim: "\(source.kota.used)/\(source.kota.dailyCap)")`), kota dolan satır
sönüyor ve `highway.earn.capReached` cümlesi *"runs still count — score, P1X and drops
are unaffected"* diyor. Yani **sessiz kaybın para yüzeyindeki yarısı KAPALI.**

Defterin kapattığı, kapanmamış üç boşluktur:

1. **Dört ritim hiçbir yerde birlikte adlandırılmıyor** — oyuncu hangi sayacın hangi
   saate bağlı olduğunu tek yüzeyde göremiyor.
2. **KALICI katmanın sıfırlanmadığı hiçbir ekranda yazmıyor** — `longestStreak`,
   `longestChainCount`, `bestPeakAps` monotonik (`Math.max` merdiveni) ama bu bir
   **söz** olarak hiçbir yerde verilmiyor.
3. **Kaçırılan gün dürüstçe görünmüyor** — oysa o gün kalıcı katmanın KANIT günüdür.

Defter dördüncü bir sayaç **doğurmaz**; var olan sayacı görünür kılar.

---

## ① İÇERİK (EN kanonik · TR paritesi)

| parça | EN | TR | kanal |
|---|---|---|---|
| sistem | **THE DAY LEDGER** | GÜN DEFTERİ | QUEST |
| mantra [K] | **FOUR CLOCKS TURN. ONE DOES NOT.** | *(çevrilmez)* | STREAK |
| tanım | Everything you spent today, written down… | Bugün harcadığın her şey yazılı… | QUEST |
| kalıcı beyanı | PERMANENT — this layer has no clock and has never reset… | KALICI — bu katmanın saati yok ve hiç sıfırlanmadı… | STREAK |
| kota doldu | OMEGATSU IS FULL FOR TODAY — 50 of 50. Your taps keep counting: score, P1X and drop are untouched. Only HXP waits… | OMEGATSU BUGÜN DOLDU — 50/50… | HIGHWAY_PASS |
| tavan ne sayar | A cap counts events, not points. During a ×2 window each event is worth double, and the cap stays exactly where it was. | Tavan olayları sayar, puanları değil… | ETKINLIK |
| kaçırılan gün | MISSED — you did not play on this day… Your streak restarted at one. The permanent layer below did not move. | KAÇIRILDI — … Aşağıdaki kalıcı katman yerinden oynamadı. | STREAK |
| gün kapanışı | DAY CLOSED. Today's work was offered to four permanent counters… | GÜN KAPANDI. Bugünün emeği dört kalıcı sayaca sunuldu… | ZINCIR |
| boş durum | NOTHING WRITTEN YET TODAY… It has nothing to sell you and nothing to press you with. | BUGÜN HENÜZ HİÇBİR ŞEY YAZILMADI… | QUEST |
| lore | *A ledger is not a scoreboard…* (tam metin JSON'da) | *Defter bir skor tahtası değildir…* | STREAK |

**Dört ritim (saat cümlesi MUTLAK, geri sayım DEĞİL):**

| ritim | EN | döner mi | saat cümlesi | saat sembolü (sunucu) |
|---|---|---|---|---|
| GUN | DAY | ✔ | "Turns at 00:00 UTC." | `toUtcMidnight` · `src/utils/time.ts` |
| HAFTA | WEEK | ✔ | "Turns Monday 00:00 UTC." | `getUtcWeekStart` · `src/utils/time.ts` |
| SEZON | SEASON | ✔ | "…That date was written once and is never moved." | `getSeasonHome` · `season.service.ts` |
| KALICI | PERMANENT | ✖ | "This layer has no clock. It has never reset." | **yok** (alan `null`) |

**Defterin 12 satırı** (her satır: bir SAYAÇ + bir SAAT + bir KANAL; sayı **daima
sunucudan**):

| satır | ritim | sunucu kaynağı | iOS ucu | hâl |
|---|---|---|---|---|
| gun.zincir | GÜN | `bugunkuZincir` (daily-challenge.service) | `DailyChallengeStatus.currentChain` | CANLI |
| gun.hxp.giris / omegatsu / dusus / takas | GÜN | `getDailyQuota` | `SeasonQuotaDTO` | CANLI-BAYRAKLI (`SEASON_ENABLED`) |
| gun.hxp.arena | GÜN | `getDailyQuota` | `SeasonQuotaDTO` | **KARANLIK** (`FIGHTARENA_ENABLED`) — satır doğar, çizilmez |
| hafta.siralama | HAFTA | `resolveCurrentPeriod` | `LBPeriod.weekly` | CANLI |
| sezon.serit | SEZON | `getSeasonHome` → `season.endsAt` | `SeasonInfoDTO` | CANLI-BAYRAKLI |
| kalici.enUzunSeri / enUzunZincir / enYuksekAps | KALICI | `recordActivity` (`Math.max` merdiveni) | `SignalProgress` | CANLI |
| kalici.muhurler | KALICI | `getLfaSealedRanks` | `SealedRankEntry` | CANLI |

**Kalıcı katmanın kanıtı iddia değil, üç `Math.max`:** `Math.max(progress.longestStreak…)`,
`…longestChainCount…`, `…bestPeakAps…`. ⚠ Sunucu bildirimi brief'in `resetStreak`
çapasını **düzeltti**: o fonksiyon hiçbir yerden çağrılmıyor; gerçek sıfırlama
`recordActivity` içindeki `newStreak = 1` dalıdır. Bu yüzden kalıcılık ölü koda değil
ÜÇ CANLI satıra çapalandı.

**Ad ölçümü (canlı `Localizable.strings`, 2026-09-11):** "DAY LEDGER" 0/0 ·
`dayLedger.*` öneki 0/0 ⇒ çakışma yok. Tek başına "LEDGER" EN'de 3 başlıkta + 22
satırda kervan/işlem defteri anlamında geçiyor ⇒ **tek sözcüklü ad reddedildi.**

---

## ② HAREKET / EFEKT

**Taban ölçümü:** `karne/perf-taban-2026-08-22/OLCUM.md` — build 360 · iPhone Air ·
min **107** fps (kapı 110 ✗) · hitch 30 sn ortalaması **14,5 ms/s** (kapı 5 ✗).
**Taban KIRMIZI.** Bu yüzden bu yüzeyin **sürekli maliyeti 0 ms**: per-frame iş yok,
Timer yok, rolling-number yok, `repeatForever` yok.

| an | durum | token | kare bütçesi | Reduce Motion hâli | yaşam döngüsü |
|---|---|---|---|---|---|
| satır varışı | **CANLI** | `RDLMotion.reveal` | Yeni maliyet SINIFI yok: opaklık + küçük ofset, ≤6 kademe, yeni katman/blur/gölge yok. Token uygulamada zaten canlı. `0.035 × 6 = 210 ms`de biter, panelin kendi geçişinin İÇİNDE | Kademe düşer; satırlar TAM ve OKUNUR hâlde anında yerinde durur — sayılar ilk kareden doğru | Açılışta bir kez, tekrar yok |
| sayaç tırmanışı | **PARK** | — | ölçülmedi | Sayı doğrudan son değerinde | üretilmedi |
| kota halkası nabzı | **PARK** | — | ölçülmedi | Halka sabit, statik yay | üretilmedi |
| gün kapanış töreni | **PARK** | — | ölçülmedi | Düz metin satırı | üretilmedi |

Üç PARK'ın gerekçeleri JSON'da yazılı. Kota halkası **iki** sebeple park:
nabız aciliyet üretir (yasak) **ve** sürekli çizim ölçülmedi.

🔴 **Bütçe PROZA DEĞİL KOD:** çekirdek `varisTavaniSn = 0.21` ve
`if reduceMotion { return 0 }` taşır; sınav `S7a…S7g` bunu koşarak ölçer ve mutasyon
`M21` (Reduce Motion dalını sökme) **yakalanır**. Bir hareket sözü, ancak kırılabilir
olduğunda sözdür.

---

## ③ UX

- **Yüzey:** `Profile › Day Ledger` — **2 dokunuş** (Profile sekmesi → DAY LEDGER satırı).
  İkinci giriş: `Highway Pass › EARN HXP kartı › DAY LEDGER satırı` (1 dokunuş).
- **Dokunulabilir tek iki şey:** satır açıklaması ve takvimdeki gün hücresi. İkisi de
  **≥44pt** ve VoiceOver'a **düğme** der. Salt-okunur satırlar düğme **taklidi yapmaz**.
- **Kota dolunca ne olur:** satır söner (`colorTextMutedDark2`) ve cümle yazılır —
  *"Your taps keep counting: score, P1X and drop are untouched. Only HXP waits for the
  next day."* Eksik söylenen doğru, yanlıştan az zarar vermez.
- **Boş durum:** *"NOTHING WRITTEN YET TODAY… It has nothing to sell you and nothing to
  press you with. Come back after one round."* — satın almaya **götürmez**, sakinleştirme
  dili yok.
- **Kaçırılan gün:** takvimde `MISSED` görünür, **suçlanmaz** (çekirdekte
  `takvimSuclamasi = false`).
- **Kazanılan ≠ satın alınan (somut token):** defterin her satırı KAZANIM dilinde
  **`brandGold`**; bu yüzeyde **satın alınabilir öge sayısı 0** olduğu için nötr rozet
  de yoktur. Sönme bir ceza değil "bugünlük bitti" okumasıdır (emsal: `HighwayPassView`
  `source.kota.dolu` dalı).
- **Sahte aciliyet yok:** "00:00 UTC" bir **rotasyon beyanıdır** (emsal
  `quest.strip.empty.body`, `daily.ch.rule4`), geri sayım değil. Hiçbir sayaç nabız atmaz.

---

## ④ NÖBET — `tools/numbers/gun_defteri_icerik_guard.py` (20 yasa)

`Y0 VAKUM` · `Y1 KANALSIZ İÇERİK YOK` · `Y2 KANAL KANITI CANLI (rol + mount sütun 0)` ·
`Y3 KAZANILAN≠SATIN ALINAN` · `Y4 SATILMAZ` · `Y5 LFA DONUK` · `Y6 SAHTE ACİLİYET YOK` ·
`Y7 SAKİNLEŞTİRME YOK` · `Y8 SUÇLAMA YOK` · `Y9 ERTELEME YOK` · `Y10 DÖRT RİTİM` ·
`Y11 SAYAÇ SUNUCUDAN` · `Y12 AYNA` · `Y13 HAREKET KÜNYESİ` · `Y14 DİL PARİTESİ + [K]` ·
`Y15 UX` · `Y16 KOTA DÜRÜSTLÜĞÜ` · `Y17 ÖLÜ VARIŞ YOK` · `Y18 ÇEKİRDEK SINAVI` ·
`Y19 SESSİZ KAYIP ÇAPASI`.

**M0 yeşil:** `✅ GÜN DEFTERİ: 20 yasa yeşil · 12 satır · 10 metin · 4 ritim (1 dönmeyen)
· 4 hareket · 40/40 dize · çekirdek derlendi ve koştu`

**Nöbet YAZARKEN yakaladığı üç gerçek kusur** (hiçbiri prozayla bulunamazdı):

1. `LeaderBoardFilterModel` diye bir **tip yok** — ad dosya adından uydurulmuştu.
   Gerçek sembol `LBPeriod.weekly`. (*Dosya adı bir sembol değildir.*)
2. `colorTextDark` / `colorTextMutedDark2` `Color.swift`te **yok**, varlık
   kataloğunda (`color-text-dark.colorset`). Yokluk iddiası **kapsam** ister.
3. `app.use('/season', seasonRouter);` satırı **satır sonu yorumu** taşıyor; kaba metin
   eşleşmesi canlı bir mount'u "hiç yok" diye kırmızı yakıyordu — *yorum kodu taklit eder.*
4. **Suit sayımında bir vakum** (`tools/nobetler.sh` koşusu): yardımcı modül
   `gun_defteri_ayna_okur.py` docstring'inde keşif desenini **adıyla anmıştı**; keşif
   `#` yorumlarını ayıklıyor ama docstring'i ayıklamıyor ⇒ modül "nöbet" sanılıp
   koşturuldu ve **boş çıktıyla yeşil yandı** — 281 nöbetten biri hiçbir şey ölçmüyordu.
   Desen dosyadan söküldü; artık `sys.exit(main())` bu hatta **yalnız** nöbet dosyasında
   geçiyor (`grep` ile doğrulandı).

## ⑤ MUTASYON — `tools/numbers/gun_defteri_mutasyon.py`

**21 mutasyon + 3 kontrol, hepsi TEMİZ SAHNE KOPYASINDA** (canlı depo hiç değişmez;
`finally` öldürülen süreçte koşmaz, bu yüzden geri alma sözü verilmedi).
Karne: `reports/gun-defteri-mutasyon-2026-09-11.txt` (+ kalıcı kopya
`ContentPacks/gun-defteri/MUTASYON-KARNESI.txt`).

```
✅ HÜKÜM: 21 mutasyonun hepsi KENDİ yasasını kırdı · 3 kontrol yeşil kaldı · taban yeşil
```

Öne çıkan mutasyonlar: `M06` çekirdek SwiftUI ithal eder → **Y5** · `M12` çekirdeğe
elle yazılmış tavan (50) konur → **Y11** (ikiz tablo geri gelemez) · `M19` çekirdek
kullanımı tavana kırpmaz olur → **Y18** (probe `S2a`/`S2c` kırmızı) · `M21` Reduce
Motion dalı sökülür → **Y13 + Y18**.

**Kontroller (yanlış kırmızı avı):** `K01` çekirdeğe *"last chance / geri sayım /
streak freeze"* **alıntılayan yorum** eklenir → yeşil kalır · `K02` dize dosyasına aynı
sözcükleri içeren yorum satırı → yeşil kalır · `K03` JSON yeniden biçimlendirilir →
yeşil kalır. İlk ikisi nöbetin **yorumu değil DEĞERİ** okuduğunu kanıtlar.

---

## KAZANIM KANALI ve KANITI

Defterin **yüzeyi kazanılmaz, satırları kazanılır**; her satırı kendi kanalı basar.
Kanalı kapalı satır **hiç basılmaz** — kilitli/soluk da değil, yok.

| kanal | rol kanıtı (sunucu, ROL sorgusu) |
|---|---|
| QUEST | `daily-challenge.route.ts` → `getUserChallengeStatusHandler` · mount `app.use('/daily-challenge', dailyChallengeRouter);` **sütun 0** (bayraksız) |
| HIGHWAY_PASS | `season.service.ts` → `tickSeasonXp` · çağrı `lfa.socket.ts` `tickSeasonXp(userId` · mount `/season` (SEASON_ENABLED) |
| STREAK · ZINCIR · LFA_COMBO | `mission.progress.service.ts` → `recordActivity` · çağrı `lfa.socket.ts` `recordActivity(userId, 'EXECUTE'` · mount `/lfa` (bayraksız) |
| SIRALAMA | `utils/time.ts` → `resolveCurrentPeriod` · çağrı `leaderboard.service.ts` · mount `/leaderboards` (bayraksız) |

**Kazanım eğrisi:** GÜN satırı **1. günün ilk Omegatsu zincirinde** dolar
(`bugunkuZincir` yeni günde 1'den başlar). KALICI satırın seri hanesi **2. günden önce
2 olamaz** (takvimin kendisi, kilit değil). KALICI katman kendini oyuncunun **ilk
kaçırdığı gün** ispatlar. HAFTA: ilk kapanmış dönem en geç 7. günde. SEZON/ARENA:
bayrakla — kapalıyken **hiç görünmez**.

## SATIŞ — yoktur, ve üç sebebi var

1. Kotanın nerede durduğunu paralı yapmak **"zorluğu gizlemek"**tir; zorluk
   satılamaz/gizlenemez/sahte olamaz.
2. Kota yenilemesi · "hemen bitir" jetonu · **streak-freeze** · telafi jetonu YOK.
   Kota bittiğinde tek yol **yarın gelmektir**.
3. Defterin varlık sebebi bir **sessiz kaybı kapatmaktır**; sessiz kaybın kapatılması
   için para alınamaz.

Çekirdek bunu **beyaz listeyle** uygular: `afordansGecerliMi` yalnız
`DEFTERI_AC · TAKVIMDE_GUN_SEC · SATIR_ACIKLAMASI` için `true` döner — bilinmeyen bir
ad da reddedilir, yani yeni bir satış afordansı "listede yoktu" diye sızamaz.

## KOPYALANMAYACAKLAR — referanstan ne ALMADIK ve NİYE

| almadığımız | ölçülen hâl | niye |
|---|---|---|
| geri sayım = satış hızlandırıcısı | ödeme-arkası 23 ekranın 21'inde (%91) geri sayım; ücretsizde %37, kısmen-kilitlide %27 | Geri sayım kararı hızlandırmak için kullanılmaz. Defterde saat **bilgi** taşır: mutlak an yazılır, animasyon yoktur, hiçbir sayaç nabız atmaz. |
| ikinci aciliyet katmanı | üç ekranda İKİ sayaç üst üste ("kademeli aciliyet") | Tek yüzeyde ikinci aciliyet katmanı kurulmaz. **Bir satır, bir saat.** |
| harcama tamponu penceresi | bilet penceresi etkinlikten 2 gün ÖNCE kapanıyor | Pencere bir kez yazılır, asla uzatılmaz/kısaltılmaz. |
| süresi dolan KAZANILMIŞ ödül | postadaki ödülde "süresi dolunca kaybolur" baskısı | Kazanılmış ödül süresi dolduğu için alınmaz. |
| sayacın kendisini satan hızlandırıcı | 24h hızlandırıcılar | Kota parayla yenilenmez; "hemen bitir" jetonu yok. |
| enerji/can barı · giriş bileti | kotanın yaygın hâli oynamayı kısar | Kota **oynamayı kısmaz, yalnız ödül hızını**. Vuruşlar sayılmaya devam eder. |

## KOMŞU SINIRLARI (çakışma yok, ölçüldü)

- **Highway Pass EARN HXP kartı** aynı kota sayısını zaten gösteriyor. Defter onu
  kopyalamaz: kart *"bugün ne kadar kaldı"*, defter *"hangi saat ne zaman döner ve hangi
  katman hiç dönmez"* der. Sayı iki yerde **okunur**, tek yerde **hesaplanır**.
- **THE ROAD** `currentStreak`/kırılma/mühür ile ilgilenir; defter yalnız `longestStreak`i
  OKUR.
- **WHAT REMAINS (sifirlanmayan-defter)** ömür sayaçlarına **basamak ödülü** bağlar;
  defter hiçbir şey ödemez, hiçbir eşik tanımlamaz. Biri ödül merdiveni, öteki makbuz.

## KALAN (üretilmeyen ve NİYE)

1. **PARK-YUZEY** — `Profile › Day Ledger` ekranı (SwiftUI) çizilmedi. İçerik + çekirdek
   + dizeler hazır; çekirdek **kendi klasörü dışından çağrılmıyor** (ölü varış yasağı,
   nöbet Y17 ölçüyor).
2. **PARK-OLCUM** — üç efekt; taban FPS kırmızı olduğu için ölçülmemiş maliyet eklenmedi.
3. **PARK-DIZE** — `.strings.pending` blokları canlı `Localizable.strings`e eklenmedi:
   iki dosya da şu an başka hatlarca değiştirilmiş (` M`). Sahibi olan tur **olduğu gibi**
   append eder (40 anahtar, EN/TR birebir).
4. **PARK-SUNUCU (gerçek eksik)** — takvimin *"hangi günler oynandı"* ucu **yok**.
   `MISSED` bugün yalnız streak okumasından türetilebilir; gün-gün takvim ucu sunucuda
   doğmalı. Bu iOS'ta çözülemez — uydurma takvim basmaktansa takvim **hiç basılmaz**.
5. **SUNUCU YARISI (başka oturumun kalemi)** — `tests/icerik/gun-defteri-nobet.test.ts`
   YASA-1 yanlış-kırmızısı ve `tools/nobet/gun-defteri-mutasyon.sh` bu turda ele
   alınmadı (görev #78/#79, sunucu deposu). iOS yarısı onları beklemez.

## DOSYALAR

```
ContentPacks/gun-defteri/gun-defteri-icerik.json          (tek kaynak · üretilmiş ayna)
ContentPacks/gun-defteri/DayLedger.en.strings.pending      (40 anahtar)
ContentPacks/gun-defteri/DayLedger.tr.strings.pending      (40 anahtar · [K] birebir)
ContentPacks/gun-defteri/MUTASYON-KARNESI.txt
CryptoHighway/Components/DayLedger/DayLedgerReading.swift  (saf çekirdek, Foundation-only)
tools/numbers/gun_defteri_ayna_okur.py                     (yardımcı: TS bildirim ayrıştırıcı)
tools/numbers/gun_defteri_ayna_uret.py                     (yardımcı: aynayı + dizeleri üretir)
tools/numbers/gun_defteri_icerik_guard.py                  (nöbet · 20 yasa)
tools/numbers/gun_defteri_mutasyon.py                      (21 mutasyon + 3 kontrol)
tools/numbers/gun_defteri_probe.swift                      (48 sınav · derlenir ve koşar)
reports/gun-defteri-mutasyon-2026-09-11.txt
```
