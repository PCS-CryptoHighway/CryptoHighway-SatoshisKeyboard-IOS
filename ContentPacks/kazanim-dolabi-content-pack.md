# THE PROOF LOCKER — kazanım dolabı içerik paketi

> **tür:** kozmetik-koleksiyon · **hat:** 21.6 · **tarih:** 2026-09-11
> **satılır mı:** HAYIR · **hareket:** PARK-OLCUM (taban kırmızı)
> **tek kaynak:** `ContentPacks/kazanim-dolabi/kazanim-dolabi-icerik.json`

---

## İLKE

Kilitli karo **GİZLENMEZ**; tam görünür durur ve üstünde **TAM anahtarını**
yazar. Kazanılan ile satın alınan aynı dolapta durur ama **asla aynı görsel
dili konuşmaz.**

**Mantra (EN, iki dilde AYNEN):** *"What you held, you wear. — The Reader"*
**Kural (EN, iki dilde AYNEN):** *"Nothing in this locker is for sale."*

---

## ⓪ ÖNCE BİR DÜZELTME — BRİFİNG DÖRT YÜZ SAYDI, KANAL ÜÇ VERDİ

Görev metninin açılışı dört yüz sayıyor: nöbet çerçeveleri · kavşak mühürleri ·
sezon FREE kimlik parçaları · **mertebe basamağının işareti**. Kanal kanıtı ise
üç ray veriyor ve şunu yazıyor: *"dolap SADECE bu üç raydan doğar."*

Çelişkiyi **ölçüm lehine** çözdüm ve reddettiklerimi gerekçesiyle yazdım:

| aday yüz | kanalı var mı | hüküm |
|---|---|---|
| nöbet çerçeveleri | ✅ `daily-return.service.ts` | **RAY A** |
| kavşak mühürleri (= sezon kademeleri) | ✅ `season.service.ts` | **RAY B** |
| Convergence crest | ✅ `orders.service.ts` | **RAY C** |
| "kırılmadan 100 zincir" | ✅ ama **BAŞKASININ** — `SicilHatti.zincir` | ❌ **RED** |
| mertebe/rütbe işareti | ✅ ama **BAŞKASININ** — `SicilHatti.esik` | ❌ **RED** |
| FightArena · TME yüzleri | ❌ bayrak karanlık/false | ❌ **RED** |

Son iki ray KAZANIM SİCİLİ'nin (2026-09-10) hatlarıdır. Dolapta ikizini
çizmek **İKİNCİ BİR MERDİVEN** doğururdu — ve bu deponun elinde tam o
kusurun taze bir örneği var (aşağıda §① sonu).

---

## ① İÇERİK

### Üç ray — adları DEVRALINIR, yeniden yazılmaz

| ray | ad (devralınan anahtar) | kural satırı | varış |
|---|---|---|---|
| **nöbet** | `streak.how.title` → "HOW STREAKS WORK" | *"The day is kept or it is not. Nothing in here restores a broken chain."* | StreakHubView |
| **kavşak** | `interchange.title` → "THE INTERCHANGE" | *"The free lane is paid in days, never in money."* | HighwayPassView |
| **mühür** | `orders.crestHall` → "THE CREST HALL" | *"An Order takes the week, not a player. No contribution, no seal."* | OrderHubView |

Nöbet rayının kural satırı, **erteleme kolaylığı satılamaz** yasağını
oyuncunun yüzüne yazar: streak freeze yok, telafi jetonu yok, ve dolap bunu
saklamak yerine ilan eder.

### Reçeteler — kilitli karo kendi anahtarını taşır

| anahtar | EN | TR |
|---|---|---|
| `locker.key.watch` | `Day %d+ unbroken` | `Gün %d+ kırılmadan` |
| `locker.key.interchange` | `%1$@ · Interchange %2$d · %3$d HXP` | `%1$@ · Kavşak %2$d · %3$d HXP` |
| `locker.key.seal.noOrder` | `Join an Order. Contribute. Let the week be theirs.` | `Bir Order'a katıl. Katkı ver. Hafta onların olsun.` |
| `locker.key.seal` | `Your Order takes the week, and you were in it.` | `Order'ın haftayı alır ve sen içindesindir.` |
| `locker.key.seal.held` | `%d sealed` | `%d mühür` |

**Bu tabloda tek bir eşik SAYISI yoktur.** Hepsi `%d` ile gelir: nöbet
basamakları `StreakTier.milestones`ten, HXP sunucunun `xpPerTier`ından.

### Lore (TME tonu — sakinleştirme dili yok)

> A locker is not a reward. It is the record of the days you did not break.
> Every door in here is glass: you can read what opens it long before you can
> open it. The key is never money and never luck — it is the same day, kept
> again.

### 🔴 ÖLÇÜLEN ÇARPIŞMA — UYGULAMADA İKİ STREAK MERDİVENİ YAŞIYOR

```
KANONİK  StreakBadge.swift        → milestones = [7, 30, 90, 365, 730, 1280]
RAKİP    AchievementsViewModel    → "streak-3" … "streak-365" = [3, 7, 30, 100, 365]
```

Dolap doğarken üçüncüsünü doğurmamanın tek **yapısal** yolu, merdiveni hiç
yazmamaktır: `nobetKarolari(seri:basamaklar:)` basamakları **PARAMETRE**
alır. Çekirdekte ne 7/30/90/365/730/1280 ne de 3/100 aranır — **hiçbiri
yoktur**, ve nöbet (D3) her ikisini de arar.

---

## ② HAREKET — `PARK-OLCUM`

**Taban ölçümü KIRMIZI** (`karne/perf-taban-2026-08-22/OLCUM.md`, build 360,
iPhone Air, 69 örnek): min fps **107** (kapı ≥110 ✗) · hitch **14,5 ms/s**
(kapı ≤5 ✗). Ölçülmemiş maliyet eklenmez ⇒ **efekt park, içerik ve UX sevk.**

| an | RDL yolu | travel | özellik | Reduce Motion hâli | yaşam döngüsü |
|---|---|---|---|---|---|
| karoların varışı | `RDLMotion.akici(.reveal)` + `staggerDelay` | ✅ | opacity · offset 6pt | 120 ms çapraz-geçiş, **offset sıfırlanır**; görünen şey boşluk değil — aynı yedi karo, tam opaklıkta | tek-atış |
| kilitli → kazanılmış | `RDLMotion.honest(.state, travel: false)` | ❌ | opacity · saturation | honest kapısı **dokunmaz**; karo anında ve tam renkli | tek-atış, yalnız yenilemede |
| kazanım ANI | — | — | — | — | **BAĞLANMAZ** |

- **kare bütçesi:** `null` — bu oturumda cihazda ölçüm yapılmadı, bir ms
  **uydurulmaz**. Sürekli maliyet **0 ms**: Timer yok · TimelineView yok ·
  Canvas yok · repeatForever yok · canlı sayaç aboneliği yok.
- **kademe tavanı:** `0.035 × min(i, 6) = 210 ms` — panelin kendi kaymasının
  (340 ms) İÇİNDE biter; iki animasyon değil **tek jest**. Sayı RDLMotion'ın
  kendi `staggerCap`ıdır, bu hat yeni sayı icat etmedi.
- **ceremony sayısı 0** — dolap tekrar tekrar açılan bir ekran; RDL yasa 1
  (kalıcılık ile süre terstir).
- **repeatForever YOK ⇒ `onDisappear` İDDİA EDİLMEZ.** Olmayan bir döngüyü
  durdurma taklidi de bir yalandır (nöbet D12 bunu kırmızıya çeker).
- **Kutlama BAĞLANMAZ.** Kazanım başka ekranlarda olur ve kutlama tetikleri
  bu turda başka bir hattın elinde. Dolap bir **kayıttır**, tören değil:
  sonradan bakılan yerde kutlama patlatmak izole ses = gürültüdür.
- **tap zone teması 0.** LFA donuk; dolap sahanın dışında ayrı bir ekran.

---

## ③ UX

- **Yüzey:** yeni itilen ekran · **Side-Navigator'dan 2 dokunuş** · karodan
  kazandıracak ekrana **3.**
- **Üç ray TEK kaydırmada.** Ray başına sekme YOK — sekme, dolabın tek
  vaadi olan *"hepsini bir arada gör"*ü bozardı.
- **Hedef alanı ≥ 44pt**, kilitli karo dahil: kilitli olmak onu küçültmez.
- **VoiceOver DÜĞME** — kilitli karo `.disabled` **değildir** ve "devre dışı"
  **demez**. Kazanılmış ile kilitli arasındaki tek fark **renktir**, erişim
  değil. Etiket: `locker.a11y.tile` → *"<ray>, <hâl>, key: <reçete>"*.
- **Boş durum boşluk değildir:** *"NOTHING EARNED. NOTHING HIDDEN."* Sıfır
  seride yedi karonun **yedisi de** tam çizilir ve **yedisi de** anahtarını
  yazar — ama hiçbiri altın değildir.
- **Sahte aciliyet YOK:** geri sayım yok · "son şans" yok · süreli rotasyon
  yok. Kazanılmış-ama-alınmamış sezon ödülü bile *"WAITING FOR YOU"* der,
  "kaçırmadan al" demez — sunucu onu arşiv sezonda bile saklıyor.

### Görsel dil — üç hâl, üç AYRI token, **yeni renk icat edilmedi**

| hâl | token | doygunluk | opaklık |
|---|---|---|---|
| kazanılmış | **`brandGold`** | 1 | 1 |
| satın alınmış | **`kervanAltini`** | 1 | 1 |
| kilitli | **`brandMuted`** | **0** | **0.35** |

`kervanAltini` bu hattın icadı değil: `Color.swift`in **kendi yorumu** o
token için zaten *"brandGold ASLA (kazanılmış 5/5 dili korunur): bu SATIN
ALINABİLİR tarafın sarısıdır"* diyor. Kural yazılıydı; dolap ona **uyar**.

**Hex hiçbir yerde tekrarlanmaz** — ne çekirdekte ne JSON'da. Tek evi
`Color.swift`tir, nöbet oradan çözer (gerekçe §⑤'te).

### İlkenin "aynı dolapta durur" yarısı nerede gerçekleşiyor

Sunucunun **aynı** `tiers[]` dizisi hem FREE hem PREMIUM satırı taşır.
**Sahiplenilmiş** premium karo dolapta durur — **nötr** dilde. **Sahipsiz**
premium karo **hiç çizilmez** (`if odemeli && !satir.alindi { return nil }`),
çünkü o bir karo değil bir **satış vitrini** olurdu. Ve `premiumPurchasable`
bu yüzeyde **hiç okunmaz** — onu okumak, dolabı satış kanalına çevirmenin
en kısa yoludur.

---

## ④ NÖBET — `tools/numbers/kazanim_dolabi_icerik_guard.py`

On altı adlandırılmış yasa + vakum kapısı. M0 **YEŞİL** (25 kalem · 50 dize ·
11 çapa · 3 ray · 3 hâl).

`D1` kanalsız içerik yok · `D2` kanal canlı (rolüyle, varlıkla değil) ·
`D3` üçüncü merdiven yok · `D4` sayı sunucudan · `D5` kazanılan ≠ satın
alınan · `D6` satılmaz · `D7` sahte aciliyet yok · `D8` sakinleştirme yok ·
`D9` dil paritesi + [K] · `D10` biçim jetonları · `D11` ayna ≡ çekirdek ·
`D12` hareket dürüst · `D13` UX sözleşmesi · `D14` LFA donuk · `D15` ikiz
cümle yok · `D16` saf çekirdek **derlenir ve koşar** (71 iddia).

---

## ⑤ MUTASYON — 16 mutasyon + 3 kontrol, hepsi doğru

Karne: `karne/kazanim-dolabi/mutasyon-2026-09-11.txt` (ikizi paket içinde).
**Kopya ağaçta koşuldu — canlı dosyaya dokunulmadı.**

> ⚠ `tek-yasa=False` bir başarısızlık DEĞİLDİR. Ölçüt: **beklenen yasa
> ateşledi mi?** Fazladan ateşleyenlerin tamamı iki bağımsız dedektörün
> AYNI gerçek kusuru görmesidir (çoğunlukla D16'nın koşan sınavı metin
> nöbetiyle aynı kusuru yakalaması) — yani derinlemesine savunma.
> **Yanlış sebeple kırmızı olan tek mutasyon yoktur.**

---

## 🔴 NÖBETİN KENDİSİ ÜÇ KEZ DÜZELTİLDİ — ve üçü de gerçek bulguydu

1. **Çapa "static"e iniyordu.** `static let milestones` çapası ilk jetona
   bölünüyor ve **her Swift dosyasında** bulunuyordu. *Her yerde bulunan bir
   çapa, çapa değildir.* → tam literal araması.
2. **Para taraması iki kez yanlış kırmızı verdi** — Swift'in `$0` kapanış
   argümanı ve `%1$@` biçim jetonu yüzünden. *Ham sayı yanıltır:* bir `$`
   önce **sınıflandırılır**, sonra sayılır. Tarama **gevşetilmedi, daraltıldı**
   — gerçek bir fiyat hâlâ kırmızıdır.
3. **Kendi `.strings` regex'imi taşıyordum** ve `nobet_strings_capasi_guard`
   beni adımla yakaladı: çıpasız desen **yorumlanmış kayıtları canlı sayar**
   (canlı sözlükte ölçülmüş bedeli EN 8 · TR 8 ölü anahtar). Tek kaynağa
   geçtim — ama körü körüne değil: çıpalı desen bu paketin
   `/* [K] */ "key" = …` damgalarını **sessizce düşürürdü**, yani kusuru
   düzeltirken ikincisini doğururdu. Çözüm ikisini birden korur
   (`yorumsuz` → sonra çıpalı ayrıştırıcı).

### Ve bir dördüncüsü: **ham hex kopyası** (`kanon_hex_guard`)

Çekirdek ham hex döndürüyordu ve `kanon_hex_guard` onu yakaladı: *"ham kopya
ARTTI 3 > taban 0 — renk token'dan gelir."* **Haklıydı.** Ham hex bir
KOPYADIR ve kopyalar ayrışır: `kervanAltini` yarın değişse çekirdek eski
değeri sessizce taşırdı. Daha kötüsü, nöbetim çekirdeğin hex'ini JSON'un
hex'iyle karşılaştırıyordu — yani **iki kopyayı birbirine onaylatıyordu**;
ikisi birden eskiyebilir ve nöbet yeşil kalabilirdi.

Çözüm bir muafiyet **değil**: çekirdek artık **token ADI** döndürür
(saflığını korur, `Color` tipini içeri almaz), hex'i nöbet `Color.swift`ten
**çözer** ve üçünün ayrı olduğunu orada doğrular.

> `kanon_hex_guard` bu düzeltmeden sonra **YEŞİLE döndü** — yani suitte
> yalnız benim dosyam yüzünden kırmızıydı ve bu hat onu kapattı.

### Ve bir mecaz için nöbeti gevşetmedim

EN boş durum cümlesi *"Read the price before you pay it in days"* idi —
mecazdı ve tam olarak "bedel para değildir" diyordu. Nöbetin para sözlüğü
yine de kırmızı yaktı. **Cümleyi değiştirdim, nöbeti değil:** insanların
takıldığı bir nöbet, birinin sonradan gevşettiği nöbettir — ve gerçek
sızıntı tam o kapıdan girer.

---

## KOPYALANMAYANLAR — referanstan neyi ALMADIK ve NİYE

| referanstaki hâl | hüküm |
|---|---|
| Komşu sekmede çift sayaçlı kostüm satışı (IMG_3291 46g/16g · IMG_3292 32g/02g) | **ALINMADI.** Dolabın sekmesi yok, komşusu yok. Tek sayacı `%1$d / %2$d PROVEN` ve **paydası satın alınanı saymaz.** |
| "Limit 1/1" tekil sahiplik kıtlığı | **ALINMADI.** Kıtlık ancak kurallar şeffafsa statüdür; "yalnız bir kişi alabilir" bir kural değil bir kıskaçtır. |
| IMG_3293: "ücretsiz ilerleme yolu görünmüyor" | **TAM TERSİ ALINDI.** Ücretsiz yol yalnız görünür değil, her kilitli karonun **üstünde yazılıdır**. |
| Koleksiyonun büyük kısmı çekilişten | **ALINMADI.** Üç ray da deterministik. Mühür bile şansa değil per-capita lideri order + `points > 0` katkı şartına bağlı — ve o belirsizlik reçetede **olasılık** dilinde durur, "şans" diye satılmaz. |
| Süreli rotasyon · "son şans" | **ALINMADI.** |
| Karakter/kostüm adları, taç ve plaka ikonografisi | **TAŞINMADI.** Alınan tek şey bir **mekanizma**: *"kilitli karo görünür kalır ve anahtarını yazar"* — ve o bile bu depoda zaten yaşıyordu (`StreakHubView.badgeRung`, 2026-09-04). Dolap onu **icat etmiyor, çoğaltıyor.** |

Bugünkü satın alma akışlarına (isim rengi, vitrin slotu) **dokunulmadı** —
dolap onların **yanına** ikinci ve asıl yolu açar, yerlerini almaz.

---

## KALAN

1. **Ekran (`KazanimDolabiView.swift`) + Side-Navigator montajı.** Bu turda
   çekirdek + içerik + nöbet üretildi; görünüm ve navigasyon montajı **canlı**
   dosyalara dokunur ve bu turda iki hat daha paralel koşuyor. Ölü varış da
   yazmadım: çekirdek şu an çekirdek klasörü dışından çağrılmıyor ve bu satır
   onu **yazılı olarak** söylüyor. Reçete JSON'un `kalan[0]`ındadır.
2. **Zincir ve rütbe karoları** — reddedildi, gerekçe §⓪.
3. **Haftalık mühür LİSTESİ ucu yok** (`/orders/standings` yalnız bir sayaç
   döndürür). Bu yüzden mühür rayı **tek karodur**. Reçete: `GET /orders/crests`.
   Uç doğduğu gün dolap N karoya **kendiliğinden** genişler.
4. **Kare bütçesi ms** — taban yeşile dönünce cihazda önce/sonra otomatik
   `perf_sample` ile. Reader'a elle okuma yaptırılmaz.

---

## ÇAKIŞMA RAPORU

Bu tur **yalnız yeni dosya** açtı. Çakışma listesindeki hiçbir yüzeye
dokunulmadı. `StreakHubView` · `StreakBadge` · `AchievementsViewModel` ·
`season.service.ts` · `orders.service.ts` · `daily-return.service.ts` yalnız
**okundu**. Okunan hiçbir dosya beklenmedik hâlde bulunmadı.

⚠ `tools/nobetler.sh` başka bir hat tarafından değiştirilmiş (` M`) —
**dokunmadım**. Gerek de yok: suit nöbetleri diskten **keşfediyor**, yani bu
hattın nöbeti kendiliğinden koşuyor. Mutasyon koşucusu suitin kendi kuralı
gereği keşif desenini bilerek kırar (*"kaynağı değiştiren betik nöbet
değildir"*) ve **yardımcı** kovasına düşer — doğrulandı.
