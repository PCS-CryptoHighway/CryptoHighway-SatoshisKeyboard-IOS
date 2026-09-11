# PARALEL KULVAR — **HIGH WATER** · içerik paketi

> **İlke:** Tek liste tek kaybetme yoludur. Aynı emek N ayrı eksende ölçülürse
> N kazanma yolu doğar — ve her tabloda oyuncunun satırı SABİT durur, mesafe
> bir duyguya değil bir SAYIYA döner.
>
> **Tek gerçek kaynak:** `ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json`
> **Sunucu bildirimi (ayna):** `src/content/paralel-kulvar/paralel-kulvar.icerik.ts`
> **Saf çekirdek:** `CryptoHighway/Components/ParallelLanes/ParallelLanesReading.swift`

---

## ① İÇERİK

İki yüzey, iki ayrı iş:

| yüzey | ne yapar | durum bugün |
|---|---|---|
| **KULVAR ŞERİDİ** (Leaderboard) | var olanı DÜRÜSTLEŞTİRİR | satır zaten çiziliyor; hangi tahtanın hangi mesafeyi *gerçekten* verdiği yazılı değildi |
| **HIGH WATER** (Profile) | karanlıktan çıkarır | 5 ölçü × 29 basamak KODDA VAR (`RecordsLedger.metrics`), yalnız bir KUTLAMA tetikliyor — **kovalanabilir listesi yok** |

### Ad — ölçümle seçildi
`HIGH WATER` · TR gövde `YÜKSEK SU`. Canlı sözlükte **EN 0 · TR 0** isabet
(boş), ama deponun KENDİ sözcüğü: sunucunun rekor yazıcısı
`yuksekSuIsaretiYaz` (20.46) ve kuralı birebir *"yüksek-su işareti / yalnız
yükselir"*. Reddedilenler: `RECORDS` (EN 6 · TR 4 — zaten kutlamanın ad
uzayı), `MILESTONE` (EN 11 · TR 9 — achievement dili), `MASTERY` (referansın
sözcüğü), `LANES` (bkz. ②'nin altındaki bulgu).

### Beş ölçü · 29 basamak (icat edilmedi, AYNALANDI)

| ölçü | başlık | basamaklar | sunucu alanı |
|---|---|---|---|
| combo | `%d COMBO` | 10·25·50·100·250·500·1000·2500·5000 | `UserRecord[lfa.peakCombo]` |
| chains | `%d CHAINS` | 3·5·25·50·250 | `UserMissionProgress.longestChainCount` |
| aps | `%d APS PEAK` | 5·10·15·20·25 | `UserMissionProgress.bestPeakAps` |
| plays | `%d PLAYS` | 10·50·100·500·1000·5000 | `UserMissionProgress.totalExecutions` |
| watch | `%d-DAY WATCH` | 2·5·14·50 | `UserMissionProgress.longestStreak` |

### Kazanım eğrisi — GÜN 1, uydurma değil
İlk basamak **10 COMBO** ve TEK Onegetsu tuşu +10 combo verir
(`LFA_CONFIG.ACTIONS.Onegetsu.combo=10`) ⇒ **bir tapta** geçilir. Gün 1'de
dört ölçü açılır (combo · 3 chains · 5 aps · 10 plays); **2-DAY WATCH gün 1'de
İMKÂNSIZ** (`newStreak` yalnız `lastActive==dün` ise artar) — mantra
*"One rung on every measure"* bu yüzden bir günde toplanamaz.

### Lore (kısaltılmış)
> Yüksek su işareti bir hatıra değildir. Suyun ulaştığı tam yüksekliğe, ulaştığı
> gün, taşa açılmış bir çizgidir… Su her zaman geri çekilir. **Çizgi çekilmez.**
> …Birinde sonuncu olacaksın. Aynı gün, aynı seanstan, aynı ellerle, bir
> başkasında birinci olacaksın. İki sayı da yalan değil, ikisi de senin tamamın
> değil. Taşın yapmayı reddettiği tek şey geri inmektir.

### Mantra — [K], çevrilmez
> **No one can take a number you already reached.** — The Reader
> *kazanımı:* `One rung on every measure`

---

## ② ÖLÇÜMÜN ÇÜRÜTTÜĞÜ ÜÇ ŞEY (brief → gerçek)

1. **"Dört tahtada da üstündekiyle SAYILI fark"** → `above` **yalnız LFA**'da
   üretiliyor; `marketSiram · streakSiram · mindLeagueSiram` üçü de
   `above: null` döndürüyor ve bu KASITLI. Dört tahtada fark vaat eden metin
   YALAN olurdu.
2. **"Ödül eşiğine kalan mesafe"** → ödül konfigürasyonu **iki** canlı tahtada
   var (`lfa`, `market`); `streak`/`mindleague` **YOK** — ve olmadığı SÖYLENİR
   (*"Bu tahtada ödül yok. Buradaki sıra bir ödül değil, bir ayna."*).
3. **"Dört kulvar"** → Mind League **KARANLIK** (`TME_ENABLED` kapalı DOĞUYOR).
   Karanlık tahta bir kulvar olarak SAYILMAZ; seçicide görünür, kapısı yoktur.

### 🔴 Bu paketin en pahalı iki ölçümü

**(a) SATIN ALINANIN KELİMESİ.** Bu oyunda `lane/şerit` **satın alınan** şeyin
adı: *"The premium lane is yours"* · *"Üst şerit bir kez alınır"* (EN 9 · TR 7
isabetin tamamı Highway Pass). Anayasa kazanılanla satın alınanı **görsel
dilde** ayırıyor; aynı ayrım **sözcükte** de geçerli. İki cümle düzeltildi
(*"This lane is not open yet"* → *"This board is not open yet"*). Nöbet:
sunucu **YASA-13**, iOS **Y9**.

**(b) İKİZ CÜMLE.** Şeridin dört cümlesi EKRANDA ZATEN VAR ve aday metin
dördünü de yeniden yazmıştı; üçü ayrışıyordu — en pahalısı bir sözcüktü:
aday *"TICKS"* derken ekran *"TAPS"* diyor. Cümleler artık **devralınıyor**
(`leaderboard.self.row` · `lfa.rank.above.line` · `lfa.rank.rival.line` ·
`lfa.rank.above.top`) ve bildirim canlı dizenin **aynası**. Nöbet: sunucu
**YASA-14**, iOS **Y7**.

**(c) İKİZ SAYI.** "Nöbet" iki sayıyı adlandırıyordu: merdivenin `watch`i
**EN UZUN** seri (`longestStreak`), kulvarın skoru **ŞU ANKİ** seri
(`currentStreak`). Metinler ayrı yazıldı + ayrımı söyleyen bir cümle var
(`highwater.twin`).

---

## ③ HAREKET — `durum: PARK-OLCUM`

**Taban KIRMIZI** (`karne/perf-taban-2026-08-22/OLCUM.md`, build 360:
min FPS **107** / kapı 110 · hitch **14,5 ms/s** / kapı 5). Ölçülmemiş maliyet
EKLENMEZ.

| an | RDL yolu | Reduce Motion | yaşam döngüsü | sevk |
|---|---|---|---|---|
| salon satırlarının varışı | `RDLMotion.honest(RDLMotion.reveal.delay(RDLMotion.staggerDelay(i)))` | 0.12 sn çapraz geçiş; beş ölçü aynı yerde TAM opaklıkta | tek atış, tekrar yok | **PARK-OLCUM** (sevkte durağan) |
| mesafe sayısının tazelenmesi | — (hareket yok) | fark yok | yok | **CANLI** (maliyet 0) |
| basamak kutlaması | mevcut `.achievementUnlocked` | host'un kendi kapısı | host yönetir | **BAĞLANMAZ** (yeni tetik yok) |
| basamak dolum metresi (çubuk + parıltı) | — | park | yok | **PARK-OLCUM** |

- **Sürekli maliyet 0:** Timer · TimelineView · Canvas · `repeatForever` ·
  per-frame iş **YOK**.
- **Kare bütçesi `null` ve sebebi yazılı:** cihazda ölçüm yapılmadı, ms
  UYDURULMADI. Tasarlanan tek geçiş `OPACITY_ONLY` (layout geçersizleştirmesi
  yok) ve stagger bütçesi kardeş yüzeylerin ilan ettiğiyle aynı (210 ms) —
  ama **sınıf eşitliği bir ms değildir**.
- **LFA DONUK:** tap zone teması **0**; iki yüzey de LFA sahnesinin dışında.

---

## ④ UX

| yüzey | dokunuş | hedef | VoiceOver | boş durum |
|---|---|---|---|---|
| kulvar şeridi | 1 | ≥44pt | DÜĞME | `boards.empty` |
| HIGH WATER salonu | 2 | ≥44pt | DÜĞME | `highwater.empty` |

- **Kazanılan ≠ satın alınan:** tören rengi `brandGold` **yalnız iki yerde** —
  salon başlığı ve TEPE basamağı. Mesafe · sıra · kalan · sonraki basamak
  nötr/cyan. ZİRVE satırı da cyan, çünkü canlı ekranın kendi yazılı kuralı öyle
  diyor (`LeaderBoard.swift`: *"brandGold bu dosyada kutsanmış iki tintle
  sınırlı"*).
- **Sahte aciliyet YOK:** geri sayım · "son şans" · yaklaşma bildirimi yok.
  Ödül cümlesi KURALI söyler (*"dönem kapanınca"*), kalan süreyi değil.
- **Salon ücretsiz ve kapısız:** bayrak arkasında değil, ödeme arkasında değil.
  Merdiven bedava; basamağa çıkmak zor.
- **Taşınır:** salon `records.rung.*` kutlama muhasebesini OKUMAZ, yalnız
  DEĞERDEN türetir ⇒ telefon değişince doğru gelir. Yapısal: saf çekirdek
  `UserDefaults` ithal etmez.

---

## ⑤ NÖBET + MUTASYON

**Sunucu** — `tests/icerik/paralel-kulvar-nobet.test.ts` · **14 yasa** · 76 test
M0 yeşil. Koşucu `tools/nobet/paralel-kulvar-mutasyon.sh`, karne
`tools/nobet/paralel-kulvar-mutasyon-karnesi.txt`:
**M0 GREEN · M1–M11 hepsi RED (her biri kendi yasasında) · KONTROL GREEN.**

**iOS** — `tools/numbers/paralel_kulvar_icerik_guard.py` · **13 yasa (Y0–Y12)**
+ vakum kapıları; `--strict` derler ve saf çekirdek sınavını KOŞAR.
Koşucu `tools/numbers/paralel_kulvar_mutasyon.py`, karne
`karne/paralel-kulvar/mutasyon-karnesi-2026-09-11.txt` (kalıcı kopya bu klasörde):
**--strict koşumda 27/27 — M0 yeşil · 23 mutasyon kırmızı · 3 KONTROL yeşil.**

Saf çekirdek sınavı: `tools/numbers/paralel_kulvar_probe.swift` — 27 iddia,
derlenip koşuyor (`xcrun swiftc -O -parse-as-library`).

### İki kusur bu turda MUTASYONUN KENDİSİNDEN çıktı
1. **Sunucu KONTROL'ü hiçbir şey yamalamadan "GREEN" yazıyordu** (hedef metin
   değişmişti). Artık `yama` düşerse karneye `YAMA TUTMADI` yazılır ve adım
   kanıt sayılmaz.
2. **iOS sahne kopyası iki çapa dosyasını taşımıyordu** ⇒ her adım iki BAYAT
   ihlalle kırmızıydı. Üç KONTROL'ün yeşil beklenip kırmızı düşmesi bunu
   yakaladı — kontrolün varoluş sebebi tam olarak budur.

---

## ALMADIKLARIMIZ (kopyalanmayacaklar)

| ne | niye alınmadı |
|---|---|
| **dolgu havuzu** (insan kılığında bot + çapraz-sunucu) | İnsan kılığı mühürle yasak (`bot.identity.ts`, 2026-08-17: sistem adı + rozet). Ve iddia ölçüldüğü kadar: `lfa`/`market` LİSTELERİ süzmüyor, ama SIRA · ÜSTÜNDEKİ · ÖDÜL üçü de süzüyor — metin tam bu üçünü söylüyor. |
| **birinci vitrini** (kürsü sahnesi) | Satın alınabilir çerçeve/vitrinle karışır; kazanılanı satın alınanla aynı görsel dile sokar. |
| **Reset Challenge** (prestij sıfırlama) | Kazanılan iz yalnız YUKARI hareket eder; dayanağı SQL: `GREATEST(EXCLUDED.value, …)`. Sıfırlama bir gün "hızlı yeniden kurma" satmanın kapısı olur. |
| **kayıp telafisi** (streak freeze / jeton) | Erteleme kolaylığı satılamaz. Nöbetin kırılması kusur değil ÖLÇÜMDÜR. |
| **basamak vitrini** (rozet/kozmetik satışı) | Rekor defteri fiyat/ödül/sıralama ÜRETMEZ (kural 3). Kanıtın kozmetiği satılırsa kanıt bir mağaza rafı olur. |

**Satış:** `satilir_mi: false` · hızlandırıcı YOK · `sifirlanabilir: false` ·
parayla kısalmaz. Tek para bağı DOLAYLI ve dürüst: **görünür bir sonraki
basamak = ertesi gün geri dönme sebebi = Tekrar terimi.**

---

## KALAN (bu turda YAPILMADI — ve niye)

1. **MOUNT** — `Profile › HIGH WATER` satırı açılmadı. `Profile.swift` aynı gün
   kardeş hatların elinde ve **üç raf** (PROOF SHELF · RECORD HALL · HIGH WATER)
   aynı sekmeye düşüyor; yerleşim **ana oturum kararı**. Paket kuralı taşır,
   yüzeyi işgal etmez.
2. **STRINGS** — `ParallelLanes.en/tr.strings` canlı bundle'a eklenmedi
   (`.pending`). Ek sahibinin turunda yapılır ve **kendi çözücüsüyle** okunmalı
   (`SicilMetin` emsali: `AppLocale.t` yalnız `Localizable`a bakar, bulamayınca
   HAM ANAHTARI ekrana basar — 2026-09-10 ölçümü).
3. **ŞERİT METNİ** — `boards.header/info/empty` `LeaderBoard.swift`'e bağlanmadı;
   şeridin tetiği başka hattın elinde. Bağlama tek satır, kural burada yazılı.
4. **BASAMAK DOLUM METRESİ** — PARK-OLCUM (taban kırmızı).

### Ölçüm borçları
- **kare bütçesi** — cihazda ms ölçülmedi; kapanış şartı: taban yeşil + "önce/sonra".
- **medyan oyuncu** — basamakların gerçek geçilme dağılımı yok (elde yalnız mekanizma var).
- **tık mesafesi kapsamı** — ödül çizgisindeki satırın ilk sayfada bulunma oranı
  ölçülmedi; bulunmadığında mesafe zaten ÇİZİLMEZ (uydurma yok).
