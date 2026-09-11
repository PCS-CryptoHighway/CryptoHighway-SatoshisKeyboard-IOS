# WHAT REMAINS — sıfırlanmayan defter (içerik paketi)

> **hat 21.6** · tür: yeni-sistem · 2026-09-11
> LFA'nın **ETRAFINA** kurulur, içine değil. LFA mekaniğine sıfır temas.

---

## 0 · ÖNCE ÖLÇÜM: bu sistemin YARISI zaten diskteydi

Bu kalem "sıfırdan tasarla" diye başladı ama ölçüm başka bir şey söyledi.
Üretime geçmeden önce yapılan tarama **üç komşu** buldu ve üçü de bu kalemin
kapsamını DARALTTI:

| komşu | ne yapıyor | kapsam kararı |
|---|---|---|
| **sunucu `defter.katalogu.ts`** (commit 48b44e5) | Katalog + servis + uçlar + 31 testlik nöbet ZATEN VARDI | yeniden tasarım YOK; bu tur **iOS aynası** üretti |
| **`gun-defteri` (THE DAY LEDGER)** | Dört ritmi adlandırıyor, KALICI ritminde **dört ZİRVE** satırı taşıyor | **yeni ekran açılmadı** — bu katman onun KALICI bölümünde yaşar |
| **`RecordsLedger` (FIRST MARKS)** | `plays` ekseni **AYNI `totalExecutions`** alanını okuyor, GEÇİŞTE otomatik kutluyor | eşik çakışması beyan edildi + tetik kilidi kondu |

**Bu üçü ölçülmeseydi** ürün üç kez yalan söylerdi: ikinci bir defter ekranı,
ikinci bir gerçek, ve aynı emek için üst üste iki kutlama.

---

## ① İÇERİK

**Ad:** `WHAT REMAINS` (EN kanonik) · TR başlık paritesi `GERİYE KALAN`
**Mantra [K]:** `MIDNIGHT TAKES THE DAY. IT DOES NOT TAKE THIS.`

**Lore [K]** — TME tonu; zorluk bir bedel değil bir **mülkiyet kanıtı**:

```
Two clocks run under this game and both of them forget.
The day forgets at midnight. The week forgets on the seventh turn.

This page is the third clock. It has no hands and it does not turn.
It only holds what you already did, in the order you did it.

Nothing here can be bought, shortened, frozen or paid back later.
That is not a rule against you. That is the only reason it is worth anything.
```

**Boş durum** — ZeroLaw: rakam değil KELİME (`"0 / 50"` bir duvardır;
ilk oturuşta açılan bir basamağı duvar gibi göstermek yalan olurdu):

> `NOT YET — the third clock has nothing yet. One chain starts it, and nothing takes it back.`

### Ömür sayaçları — dördü de CANLI, hiçbiri bayraklı değil

| kod | EN | TR | tür | sunucu alanı | merdiven |
|---|---|---|---|---|---|
| `CHAINS` | CHAINS | ZİNCİR | **TOPLAM** | `UserMissionProgress.totalExecutions` | ✅ |
| `DEEPEST_CHAIN` | DEEPEST CHAIN | EN DERİN ZİNCİR | ZIRVE | `longestChainCount` | — |
| `LONGEST_WATCH` | LONGEST WATCH | EN UZUN NÖBET | ZIRVE | `longestStreak` | — |
| `PEAK_COMBO` | PEAK COMBO | ZİRVE COMBO | ZIRVE | `UserRecord['lfa.peakCombo']` | — |

> **TOPLAM ≠ ZİRVE ve merdiven yalnız TOPLAM üstüne kurulur.** Bir zirveyi
> ödüllendirmek rekoru fiyatlandırmak olurdu. Komşu gün defteri zaten üç
> ZİRVEYİ okuyor; bu katmanın getirdiği YENİ şey `totalExecutions` ve onun
> üstündeki ödeyen düğümdür.

### 🔴 ÜRETİLMEYEN ÜÇ SAYAÇ — ve niye (tahmin değil, ölçüm)

Brief beş sayaç istedi; şema taraması **üçünün yazıcısı olmadığını** gösterdi:

- **toplam drop** — sunucuda ömür-boyu düşüş sayacı YOK. `UserItem`
  satırlarından türetmek SATIR sayardı, düşüş değil (tüketilebilirler
  `quantity` içinde birleşir) ⇒ **yanlış sayı, sayısızlıktan kötüdür.**
- **toplam seans** — seans diye kaydedilen bir şey YOK. `signalXp` hem
  EXECUTE hem REACTION'dan beslenir; onu "seans" diye okumak var olan bir
  alana olmayan bir anlam yüklemektir.
- **toplam duruş** — ömür-boyu "duruş" sayacı YOK.

**Kanalı ölçülemeyen sayaç üretilmedi.** Ölü içerik yazmaktansa eksik yazıldı.

### Ödeyen basamaklar — yalnız `CHAINS` üstünde

| kod | eşik | ad [K] | Gold | Gold/zincir | ulaşım (ölçülen tempo) |
|---|---|---|---|---|---|
| `CHAINS_50` | 50 | THE HAND LEARNS | 500 | **10** | **1. GÜN** — 3 dakikalık tek oturuş |
| `CHAINS_250` | 250 | THE DAY RESETS, THIS DOES NOT | 1.250 | 5 | 1. hafta |
| `CHAINS_1000` | 1.000 | THE FOURTH DIGIT | 3.000 | 3 | ~3. hafta |
| `CHAINS_4000` | 4.000 | NO ONE ASKED YOU TO | 8.000 | 2 | ~3. ay |
| `CHAINS_16000` | 16.000 | STILL HERE | 16.000 | **1** | ~1 yıl |

Basamak adları **fiil ya da durumdur, rütbe eki değil** — "I / II / III"
kazanılmış olanı yeniden fiyatlandırmanın dilidir.

**Eğri ölçüldü, uydurulmadı:** `daily-challenge.config.ts` (2026-08-22, LFA
kodundan çıkarılmış) — *"Omegatsu fazı 3,7 sn · 50 zincir ≈ 3 dk · 100 zincir
≈ 6 dk"*. Günün gerçek aralığı **10 (görev tavanı) – 100 (meydan okuma
hedefi)** zincir. ⚠ Sayılar **ilk kohortla yeniden ölçülür**.

**Birim ödül 10 → 1'e iner (onda bir).** Ömür boyu toplam 28.750 Gold; günlük
görev rayı zincir başına ~140 Gold ödüyor ⇒ bu defter o oranın **yüzde biri**
mertebesinde kalır: bir gelir musluğu değil bir **işaret**.

---

## ② HAREKET

| efekt | durum | RDL yolu | Reduce Motion | yaşam döngüsü |
|---|---|---|---|---|
| basamak varışı | **PARK-ÖLÇÜM** | `RDLMotion.akici(.reveal)` | işaret **SNAP** eder (bugünkü sevkiyat hâli) | tek atış, sürücü yok |
| sayaç tırmanışı | **PARK-ÖLÇÜM** | — | sayı doğrudan son değerinde | üretilmedi |
| basamak alındı | **ÜRETİLDİ** | `AchievementUnlockPayload → .achievementUnlocked` | host'un kendi yolu | host'un dwell'i |

**Kare bütçesi — niye iki efekt PARK:** şerit hiçbir pahalı kovaya girmiyor
(gölge yok · blur/material yok · gradyan yok · GeometryReader yok ·
Canvas/TimelineView yok · parçacık yok; çizilen şey düz metin ve 1pt çizgi).
**Sınıf ucuz görünüyor ama SAYI yok:** taban ölçümü bugün kırmızı (build 360 ·
min 107 fps · hitch ort. 14,5 ms/s; kapı 110/5). *Ölçülmemiş maliyet
"muhtemelen ucuz" diye eklenmez.*

Kutlama **üretilmedi, DEVRALINDI**: PnLCelebrationOverlay grameri kanon, host
`AchievementCelebrationOverlay.swift` zaten canlı. İzole ses YOK, ikinci kanal
YOK — defter hosta yalnız bir payload yollar.

### 🔴 VARIŞ KUTLAMAZ — TOPLAMA KUTLAR (çakışma kilidi)

Basamağa **ulaşmak** hiçbir kutlama tetiklemez; kutlama yalnız oyuncunun kendi
*topla* dokunuşunda doğar. Bu bir üslup tercihi değil:

> Komşu **FIRST MARKS** katmanı aynı `totalExecutions` sayacında **GEÇİŞTE
> otomatik** `◇ NEW RECORD ◇` ateşliyor ve basamakları `[10, 50, 100, 500,
> 1000, 5000]`. Bizim eşiklerle **50** ve **1000**'de çakışıyor. Tetik geçişte
> olsaydı aynı karede iki seremoni üst üste binerdi — RecordsLedger'ın kendi
> yazılı disiplini bunu yasaklıyor (*"üst üste seremoni yok — minimalist"*).

Tetiği dokunuşa bağlamak çakışmayı **yapısal olarak** imkânsız kılar: biri
geçişte otomatik, öteki kesinlikle sonra ve ancak elle. **Komşuya dokunulmadı.**

---

## ③ UX

- **Yüzey:** Day Ledger › KALICI bölümü — **aynı ekranda bir BÖLÜM, yeni ekran
  DEĞİL.** Dönmeyen saati ayrı bir ekrana taşımak aynı gerçeği iki yerde
  anlatırdı.
- **2 dokunuş:** Profile tab → DAY LEDGER row
- **Hedef alanı ≥44pt** · toplama düğmesi gerçek `Button` ⇒ VoiceOver'a **DÜĞME**
  der; salt-okunur satırlar düğme **taklidi yapmaz**
- **Boş durum** ZeroLaw kelimesiyle başlar ve **satın almaya götürmez**
- **Geri sayım YOK** — basamak süreye bağlı değil: bugün ulaşmayan yarın ulaşır

**Durumlar:** `ULASILMADI` (düğme yok · brandMuted) · `ULASILDI` (düğme VAR ·
brandGold) · `TOPLANDI` (düğme yok · brandGold) · `ODUL_UYGUN_DEGIL`.

**Misafir dürüstlüğü:** sayaç **ilerler**, para **ödenmez** ve bu **önceden**
söylenir (`odulUygun:false` ⇒ düğme hiç doğmaz). Emek harcandıktan sonra
söylemek, hiç söylememenin pahalı biçimidir.

**Kazanılan ≠ satın alınan:** bu yüzeyde **satın alınabilir öğe sayısı 0**.
Ayrım bir renk tercihiyle değil, satılabilir bir ucun **hiç olmamasıyla**
korunur — kazanılanın dili (`brandGold`) burada tek başınadır.

---

## ④ NÖBET — `tools/numbers/sifirlanmayan_defter_icerik_guard.py`

**On altı yasa:** Y0 VAKUM · Y1 KANALSIZ İÇERİK · Y2 AYNA · Y3 KAZANILAN≠SATIN ·
Y4 SATILMAZ (yapısal) · Y5 P1X ASLA · Y6 BİRİM ÖDÜL DÜŞER · Y7 MERDİVEN+ULAŞIM ·
Y8 SAHTE ACİLİYET · Y9 ERTELEME YOK · Y10 SAKİNLEŞTİRME YOK · Y11 LFA DONUK ·
Y12 HAREKET KÜNYESİ · Y13 DİL PARİTESİ+[K] · **Y14 KOMŞU ÇAKIŞMASI** · Y15 UX
(+ `Y8/Y9 SÖZLÜK AYNASI`).

Belirleyici üç tanesi:

- **Y2 AYNA** — sunucu TS'i ayrıştırılır; ad · mantra · sayaç kimlikleri ·
  basamak eşikleri/ödülleri/rozetleri birebir karşılaştırılır. *İki gerçek olmaz.*
- **Y14 KOMŞU ÇAKIŞMASI** — komşu merdiven **canlı Swift dosyasından** okunur;
  beyan edilen eşikler gerçekle tutmazsa ya da **beyansız** bir çakışma doğarsa
  KIRMIZI. Bir komşu yarın eşik eklerse bu kapı ısırır.
- **Y4 SATILMAZ** — prozayla değil **yapıyla**: `fiyat/sku/iap/bedel` anahtarı
  JSON'un hiçbir derinliğinde doğamaz. *Olmayan alan doldurulamaz.*

**Vakum kapısı:** çapa dosyası kaybolursa, sunucu kataloğu bulunamazsa, komşu
merdiven ayrıştırılamazsa ya da bir sayım 0 çıkarsa nöbet "ihlal yok" demez —
**kırılır**.

---

## ⑤ MUTASYON — `tools/numbers/sifirlanmayan_defter_mutasyon.py`

**21 mutasyon · 4 kontrol · başarısız 0** (karne:
`reports/sifirlanmayan-defter-mutasyon-2026-09-11.txt` + paket içi kalıcı kopya).
Yedek mutasyondan **önce diske** yazılır; koşucu her açılışta yarım kalmış bir
koşumu geri sarar (`finally` öldürülen süreçte koşmaz).

### İlk koşum bir NÖBET DELİĞİ buldu

`M20` yasak sözcüğü çöp bir sözcükle değiştirdi — liste **dolu kaldığı için**
vakum kapısı görmedi ve **nöbet yeşil kaldı.** Budanmış bir sözlük, boş bir
sözlük kadar kördür. Çözüm bir yorum değil bir **yasa** oldu: iki sözlük artık
sunucu nöbetinin kanonuna (`ACELE_SOZLUGU` · `ERTELEME_SOZLUGU`) çivili.
Yeniden koşumda `M20` ısırdı.

### En önemli KONTROL

`K4` — basamak satırı yokluğu **adıyla** anar: *"No streak shield protected this
and no purchase shortened it."* Nöbet bu cümleye kırmızı yansaydı **düzeltme
yolu cümleyi zayıflatmak olurdu** — yani nöbet içeriğin kendisine karşı
çalışırdı. Bu yüzden `purchase` / `streak shield` yasak listede **değildir** ve
olmamalıdır; satılmazlık yapıyla denetlenir. K4 yeşil kaldı.

---

## KOPYALANMAYACAKLAR — ne almadık, niye

| almadığımız | ölçülen hâli | niye |
|---|---|---|
| **zorla çekiliş hattı** | Referansın 'Go' tuşu oyuncuyu çekiliş hatlarına zorla dokunduruyor | loot box/gacha YOK; hedef yalnız **oynanışla ölçülen** metriğe bağlı, rastgelelik taşımaz |
| **14 günlük giriş takvimi** | Sadece GİRİŞ yaparak dolan ikinci kalıcı hat | **giriş bir emek değildir**; o rol Günlük Dönüş'te ve erteleme kolaylığı hiçbir biçimde eklenmez — pencere bir kez açılır |
| **kalıcı hattın para basması** | Referansta kalıcı hat satın alınabilir para (elmas) basıyor | ödül **yalnız Gold**; P1X ASLA, item YOK. Kazanım kanallarını besler, mağazayı değil |
| **hat adları + rozet ikonografisi** | Referansın kendi kimliği | özel ad · hat adı · ikonografi ASLA taşınmaz; alınan **mekanizma ve ilke** |
| **I/II/III rütbe kademesi** | Aynı ödülün kademelerle yeniden fiyatlandırılması | basamak adları fiil/durumdur; kademe kazanılmışı yeniden fiyatlandırmanın dilidir |
| **"sayım" dili** | Bu tür katmanların adı çoğunlukla sayımdan gelir | adda COUNT/SAYIM **bilerek yok**; Sınav Çekme Doktrini'nin 6. kuralı |

---

## KALAN

- **PARK-YÜZEY** — SwiftUI bölümü çizilmedi. İçerik + hareket künyesi + UX
  sözleşmesi hazır; **komşu Day Ledger yüzeyi de PARK**, ölü varış açılmadı.
- **PARK-ÖLÇÜM** — basamak varışı · sayaç tırmanışı (taban FPS kırmızı).
- **PARK-DİZE** — `.strings.pending` blokları canlı `Localizable.strings`'e
  eklenmedi (iki dosya da başka hatlarca değiştirilmiş). Ad çakışması ölçüldü:
  `WHAT REMAINS` 0/0 · `whatRemains.` 0/0 · `GERİYE KALAN` 0.
- **PARK-İSTEMCİ** — `GET /ledger` için iOS servis/ViewModel yazılmadı; uç canlı
  ve **bayraksız**, taşıyıcı sonraki turda.

---

## DOSYALAR

```
ContentPacks/sifirlanmayan-defter/sifirlanmayan-defter-icerik.json   (iOS tek kaynak)
ContentPacks/sifirlanmayan-defter/WhatRemains.en.strings.pending     (36 anahtar)
ContentPacks/sifirlanmayan-defter/WhatRemains.tr.strings.pending     (36 anahtar · 12 [K])
ContentPacks/sifirlanmayan-defter/MUTASYON-KARNESI.txt
tools/numbers/sifirlanmayan_defter_icerik_guard.py                   (16 yasa · M0 yeşil)
tools/numbers/sifirlanmayan_defter_mutasyon.py                       (21 mutasyon · 4 kontrol)
reports/sifirlanmayan-defter-mutasyon-2026-09-11.txt
```

**Sunucu tarafı (bu tur DEĞİŞMEDİ, yalnız ölçüldü ve aynalandı):**
`src/features/defter/{defter.katalogu,defter.service,defter.controller,defter.route}.ts` ·
`tests/defter/sifirlanmayan-defter.test.ts` — **31/31 yeşil, veritabanı açmadan.**
