# THE PROVING (SINANMA DEFTERİ) — içerik paketi · 21.6 yeni-sistem · 2026-09-11

> **Tek gerçek kaynak:** `src/content/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri.icerik.ts`
> (sunucu deposu, `kusak-0` worktree). Bu belge onun okunur hâlidir; ikisi ayrışırsa
> **bildirim kazanır** (nöbet bildirimi okur).
> iOS aynası `ContentPacks/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri-icerik.json`
> **elle yazılmaz** — `npx tsx tools/nobet/deneme-ve-dusus-defteri-ayna-uret.ts` ile üretilir.
> **Durum:** `URETILDI-ICERIK+UX · PARK-OLCUM (iki tek-atış geçiş) · PARK-UC (satır yazıcısı + migration)`

## İlke

**Oran ödenmeden ÖNCE gösterildi; bu sayfa yalnız ikisinin tuttuğunu denetler.**

Her ıska, her likidasyon bir SATIR yazar. Oyuncu ilan edilen oranla kendi
gerçekleşenini karşılaştırabildiği için kayıp **adil hissedilir** ve bir sonraki
deneme tahminle değil **kanıtla** kurulur. Satırı yazan şey kaybetmek değil
**risk almaktır**.

---

## ① İÇERİK (EN kanonik · TR paritesi tam)

| parça | EN | TR | kanal |
|---|---|---|---|
| sistem | **THE PROVING** | SINANMA DEFTERİ | REFORGE |
| altbaşlık | Every attempt and every fall, in the numbers you were shown. | Her deneme ve her düşüş, sana gösterilen sayılarla. | REFORGE |
| açılış | This ledger opened on %@. Nothing before that date was recorded, so nothing before it is shown. | Bu defter %@ tarihinde açıldı… | REFORGE |
| satır (oran) | **ATTEMPT** · `%1$@ · shown %2$d%% · %3$@ burned · %4$@` | DENEME | REFORGE |
| satır (eşik) | **FALL** · `%1$@ · threshold %2$@ · closed at %3$@ · %4$@` | DÜŞÜŞ | TERMINAL |
| sonuç | **ANSWERED** / **DID NOT ANSWER** | KARŞILIK VERDİ / KARŞILIK VERMEDİ | REFORGE |
| alt toplam | **SHOWN AND YOURS** | GÖSTERİLEN VE SENİN | REFORGE |
| ölçek uyarısı | Falls are listed but not averaged here: a liquidation threshold is a price, not a rate. | Düşüşler listelenir ama buraya ortalanmaz… | TERMINAL |
| dosya | **THE FILE** · What ended it / The threshold you were shown / How far past it went | DOSYA | TERMINAL |
| reçete | **THE CORRECTION** | DÜZELTME | TERMINAL |

**Mantralar ([K], imzasız — Reader'a atfedilmez; TR'de AYNEN EN kalır):**
- *The rate was shown before it was paid. This page only checks that the two agree.*
- *A line is written by risk, not by loss.*
- *Four attempts is weather. Nineteen is a reading. Seventy-three is evidence.*

Üçü de **kazanım tarifi taşır** (altın giyen her şey nasıl kazanıldığını söyler):
ilk satır · ilk eşikli kapanış · on dokuzuncu deneme.

### Ad ölçümü (canlı `Localizable.strings`, 2026-09-11)

| aday | EN/TR | hüküm |
|---|---|---|
| PROVING | 1/0 — ve o 1 **kod yorumu** (satır 1410) | **SEÇİLDİ** |
| TRIAL | 12/11 · `pulse.source.reforgeTrial` = "REFORGE TRIAL" (ücretli/hediye hak mekaniği) + `subs.trial.line` | RED — tek ada iki mekanik asılamaz (T18) |
| LEDGER | 22/20 · kervan defteri + `gun-defteri` hattının DAY LEDGER'ı | RED — ikinci "… LEDGER" olmaz |
| COUNT | 119 | RED — alt toplam başlığı düz ifadeye çevrildi |

**Sonuç dili icat edilmedi, CANLIDAN alındı:** `trade.trial.failed` = "THE REFORGE
DID NOT ANSWER — TRY AGAIN" · `quest.claim.failTitle` = "The ledger didn't answer".

### Veri tabloları (uydurulmadı — `calcBaseChance` ile tarandı)

**Oran merdiveni** (`refinement.service.ts:147`, 0..11009 tarandı):

| iç seviye | ilan edilen taban oran | kaynak |
|---|---|---|
| 0–9 | **%100** — ıska matematiksel olarak imkânsız | `if (level < STANDARD_MAX) return 100` |
| 10 (Paragon +0) | %99 | `distFromParagon <= 0 → 99` |
| 1001 | **%25** — tabana ilk değen seviye (ölçüldü) | `Math.max(chance, 25)` |
| 1010 (Ancient +0) · 11010 (Primal +0) | %25 | aynı taban |

**Garanti merdiveni** (eşit-seviye kurban +50, scroll başına +5; 11.010 seviye tarandı,
**ulaşılamaz seviye 0**):

| scroll | seviye sayısı |
|---|---|
| 0 | 667 |
| 1 | 66 |
| 2 | 67 |
| 3 | 67 |
| 4 | 67 |
| **5** | **10.076 (%91,5 — TÜM Ancient + TÜM Primal)** |

⇒ Ancient'a giren ve tam scroll stoğu olmayan oyuncu ıskayı **seçmez, karşılar.**

**n merdiveni** (binom %95 yarım genişliği, p = 0,25; nöbet formülü **yeniden hesaplar**):

| n | yarım genişlik | defterin dili |
|---|---|---|
| < 19 | — | **ham sayı, yüzde YOK**: "41 deneme · 9 karşılık" |
| 19 | 19,47 puan | "gösterilen %X · senin %Y · ±20 puan" |
| 33 | 14,77 puan | ±15 |
| **73** | 9,93 puan | ±10 + **"bu artık izlenim değil kanıt"** (tek altın) |
| 289 | 4,99 puan | ±5 |

**Niye küçük N yasak:** %25 ilan edilen oranda **4 denemede 0 başarı olasılığı 0,3164** —
dürüst bir sistemde her üç oyuncudan biri. O oyuncuya "gösterilen %25 · senin %0"
yazmak defterin kendi gerekçesini tersine çevirir: şeffaflık aleti bir kazık kanıtına
dönüşür. **4 denemenin yüzdesi bir ölçüm değil bir gürültüdür.**

---

## ② HAREKET / EFEKT

Dayanak: `karne/perf-taban-2026-08-22/OLCUM.md` — build 360 · min **107 fps** · hitch ORT
**14,5 ms/s** ⇒ taban alındı ve **KIRMIZI** (kapı 110/5). Bu hattın **sürekli maliyeti 0 ms**:
Timer yok · per-frame iş yok · rolling-number yok · `repeatForever` yok · LFAStore
gözlemine abonelik yok.

| an | token | travel | Reduce Motion hâli | yaşam döngüsü | kare bütçesi | durum |
|---|---|---|---|---|---|---|
| sayfa açılışı | yok | — | aynı (statik) | tek çizim | 0 · 0 | **URETILDI** |
| satır → DOSYA | `RDLMotion.reveal` | evet | `honest(.reveal)` → 120 ms çapraz geçiş; dosya yol almaz, metin görünür. **Varsayılan STATİK.** | 220 ms tek-atış, tekrar yok | 0 sürekli · ≤220 ms — **bu sayfada ölçülmedi** | **PARK-OLCUM** |
| alt toplam kademesi | `RDLMotion.state` | hayır | aynen (renk/opaklık; `honest(travel:false)` dokunmaz). **Varsayılan STATİK.** | 140 ms tek-atış; eşik **sayfa açılışında** okunur, canlı sayaçla değil | 0 sürekli · ≤140 ms — ölçülmedi | **PARK-OLCUM** |

**KUTLAMA ÜRETİLMEZ — ve bu bir eksik değil bir hüküm.** n=19 / n=73 eşiği "yeterince
ıska biriktirdin" demektir; onu bir kutlamaya bağlamak **ıskayı ödüllendirmek** olurdu.
Eşik geçişi sessizdir: blok bir sonraki açılışta farklı okur. `ceremony` sayısı **0**,
PnLCelebrationOverlay grameri bu hatta **çağrılmaz**, izole ses yok.

Ölçülmemiş iki geçiş **açılmaz**; gönderilen hâl statiktir ve **statik hâl Reduce Motion
hâliyle aynıdır** — yani kapalıyken oyuncu boşluk değil, dürüst hâlin ta kendisini görür.

---

## ③ UX

- **Okuma yüzeyi:** `Profile › THE PROVING` (yeni ekran) — **2 dokunuş**.
- **Satır bir düğmedir:** ≥ **44pt**, VoiceOver'a *"Open the file for this attempt.
  Shown %1$d percent. %2$@."* der (rol: **düğme**).
- **Çizim disiplini:** sayfa **statik** açılır; liste sayfalanır (ilk 50 satır); **canlı
  sayaç yoktur** — alt toplam sayfa açılışında ve dosya kapanışında yeniden okunur, tap
  başına değil. (LFAStore gözlemi × 30 APS yeniden çizim 5-sekme çöküşünün kök sınıfıdır;
  bu sayfa o gözleme **hiç abone olmaz**.)
- **Boş durum (defter):** *"Nothing has gone wrong yet — and that is a fact about the
  ladder, not about you. Below Paragon every reforge is announced at 100% and answered at
  100%. The first line waits at the first rate under 100."*
  **CTA YOKTUR** ve bu bir unutma değil bir karardır: Reforge'a yönlendirmek P1X + Gold +
  **Boost Scroll** harcamaya yönlendirmektir ve Boost Scroll ücretli raylarda satılıyor
  (`packdefinition.seed.json` + `subscription-grant.service.ts`). **Bir defterin boş
  sayfası bir satış yüzeyi olamaz.**
- **Boş durum (düşüş):** *"No falls recorded. A position that closes at your own hand is
  not a fall and is not written here."*
- **Kazanılan ≠ satın alınan (somut token):** satır ve dosya **`colorTextDark`** (nötr) ·
  okuma satırı **`brandCyan`** · **`brandGold` YALNIZ** n≥73 kanıt okumasında ve üç
  mantrada — üçü de **kazanım tarifi taşır**. Bu hatta satın alınan hiçbir parça yoktur,
  dolayısıyla satın alma dili hiç görünmez.
- **Sahte aciliyet yok:** geri sayım, "son şans", kota, "acele et" — hiçbiri; nöbet
  sözlüğü tarar.
- **Sakinleştirme dili yok:** defter teselli etmez, **sayar**.

---

## KAZANIM KANALI ve KANITI

| kanal | rol (nöbet YASA-2 bunu **rolüyle** arar) |
|---|---|
| **REFORGE** | tanım `refinement.service.ts` → `export function calcBaseChance` · çağrı `zarTutar(effectiveChance)` · rota `app.ts` → `app.use('/refinement', refinementRouter)` · **bayraksız (ölçüldü: `src/features/refinement` içinde 0 flag)** |
| **TERMINAL** | tanım `prisma/schema.prisma` → `enum ActiveMissionCloseReason` · çağrı `activeMission.service.ts` → `yuksekSuIsaretiYaz(userId, 'ceremony.firstFall'` · **bayraksız (ölçüldü: dizindeki 2 `_ENABLED` isabetinin İKİSİ DE YORUM)** |

**İlan ile sonuç eşli:** önizleme ve icra AYNI `effectiveChance`i kullanır; zar tam o
sayıya atılır (`rng() * 100 <= effectiveChance`) — gizli ikinci oran yok. Nöbet bu üç
satırı ayrı ayrı çiviler.

**Kazanım eğrisi:** defter **günle değil riskle** açılır. ① ilk satır iç seviye 10 ·
② ilk anlamlı sapma 1001 · ③ satır kaçınılmaz (%91,5) · ④ alt toplam n=19'da doğar,
n=73'te "kanıt" der · ⑤ Terminal tarafı eşiksiz (ilk likidasyon ilk satırı yazar).

**Satış:** **satılmaz · kilitlenmez · bulanıklaştırılmaz.** İstisna aranmadı — satmak
anayasayı üç ayrı yerden çiğnerdi: (a) kendi yenilgisinin kaydı zaten kazanılmıştır;
(b) kendi düşüşünü kapının ardına koymak *zorluğu gizlemektir*; (c) "ilan edilen oran vs
gerçekleşen"i satmak, **%100 garantili Quantum Reforge beyanının denetlenebilirliğini
paralı hâle getirirdi**. Kısaltılmış/bulanık defter gösterip "tamamını aç" diye satmak da
yasak (sahte kıtlık). P1X'e hiç dokunulmuyor. MONEY IN bağı **dolaylı** ve dürüstçe öyle
etiketlendi: bu bir SATIŞ değil **TUTUNDURMA** kalemidir (Gelir = … × **Tekrar**).

---

## 🔴 ZEMİN EKSİK — VE GİZLENMİYOR

Reforge **bugün hiçbir deneme kaydı yazmıyor**: dokunduğu tabloların tamamı `item` ·
`userItem` · `userItemEquipment`. `effectiveChance` hesaplanıyor, zar atılıyor, istemciye
dönüyor ve **atılıyor**.

**Tek kalıcı iz — ve niye yetmez (ölçüldü):** P1X bedeli `withDrawFunds`'tan geçtiği için
`MemoryCoreTransaction` satırı doğuyor (`type=REFINEMENT_COST` · `referenceId=userItem.id`
· `meta={itemCode, level}`). Yani *kaç deneme, hangi seviyede, ne zaman* geriye dönük
okunabilir. **Ama `boostItemsUsed` ve `equalLevelBonus` hiçbir yere yazılmıyor** (eşya
yakma defteri şemada yok). Seviyeden geri hesaplanan oran, scroll ya da kurban kullanılmış
her denemede **gerçekten gösterilenden düşük** çıkar.

⇒ **HÜKÜM: geriye dönük satır YAZILMAZ.** Defter ilk satırını yazıcı indiği gün yazar ve
bunu ekranda söyler (`proving.opened.on`). Nöbet bunu iki yönlü ölçer: alanlar
*hesaplanıyor* ama hiçbir `create/update/upsert` gövdesine *girmiyor*.

---

## KOPYALANMAYACAKLAR (referanstan neyi ALMADIK, niye)

1. **Maç VİDEO TEKRARI + 30 günlük saklama** (IMG_3438) — kayıt/oynatma için taban
   ölçümümüz yok; ölçülemeyen maliyet eklenmez. Yerine **sayısal iz**.
2. **Rakip künyesinin tek seferde açılması / satın alınması** — aksi hâlde "rakip okuma"
   bir beceri değil bir **ürün** olurdu.
3. **Defteri abonelik/paket arkasına koymak** — kendi yenilgisini görmeyi kapının ardına
   koymak zorluğu **gizlemektir**.
4. **Referansın stat panelindeki rakip güç sayıları** — bizde skor çiğdir; kıyas çarpanla
   değil eylem sayısıyla yapılır.
5. **Pity sayacı / "artık gelmesi lazım"** — rastgeleliğin sattığı teselli; bizim yolumuz
   %100 garantili ve **ilan edilmiş**.
6. **Üst üste ıska sonrası telafi bonusu** — zorluğu geri satmak olurdu; erteleme
   kolaylığı da satılamaz.
7. **Başkalarının ıska/düşüş tahtası** — defter **senin**; başkasının düşüşünü vitrine
   koymak bağ değil utanç üretir.
8. **Referansın özel isimleri/ikonografisi** — IP alınmaz; alınan şey **mekanizma ve ilke**.

Ayrıca **şans/kumar dili** (luck · pity · gamble · jackpot · bahis) bu hattın kendi
yasağıdır: Reforge ilan edilen oranlı bir **yükseltme yoludur, gacha değildir**; şans
dili onu kumar gibi çerçeveler ve "loot box/gacha yok" beyanını görsel olarak çürütürdü.

---

## ④ NÖBET — `tests/icerik/deneme-ve-dusus-defteri-nobet.test.ts` (on dört yasa + VAKUM)

| yasa | ne çiviler |
|---|---|
| **YASA-1** | KANALSIZ İÇERİK YOK — her parça kapalı sözlükten bir kanal taşır; kanıtsız kanal kullanılamaz |
| **YASA-2** | KANAL CANLI — **rol** sorgusu (tanım + çağrı + rota) · bayraksızlık **ölçülür**, yorumlar ayıklanır · ilan edilen oran ile zarın atıldığı sayı AYNI değişken |
| **YASA-3** | KAZANILAN ≠ SATIN ALINAN — `brandGold ⟺ kazanilan` (iki yönlü) · KAYIT altın giyemez · **3b:** altın giyen kazanım tarifi taşır |
| **YASA-4** | SATILMAZ · KİLİTLENMEZ · BULANIKLAŞTIRILMAZ — fiyat/iap/paywall anahtarı doğmaz |
| **YASA-5** | İKİ ÖLÇEK TEK ORTALAMAYA GİRMEZ — ORAN toplanır, ESIK toplanmaz ve bu **söylenir**; kapanış sebepleri şemanın birebir aynası |
| **YASA-6** | KÜÇÜK N YÜZDE YAZMAZ — bant binom formülüyle **yeniden hesaplanır** ve n'in bandı sağlayan **en küçük** tam sayı olduğu doğrulanır; "kanıt" dili yalnız ±10'da |
| **YASA-7** | GEÇMİŞ UYDURULMAZ — geriye dönük yazım kapalı · eksik alanların gerçekten yazılmadığı **ölçülür** · PARK sebepsiz olmaz |
| **YASA-8** | KUMAR SÖZLÜĞÜ YASAK + sonuç dili canlıdan |
| **YASA-9** | SAHTE ACİLİYET + SAKİNLEŞTİRME YASAK · EN/TR **biçim belirteci paritesi** · [K] mantraları TR'de aynen EN |
| **YASA-10** | HAREKET KAPISI — RDLMotion sözlüğü iOS dosyasından doğrulanır · ölçülmemiş ⇒ PARK-OLCUM · **ceremony 0** · süreklilik 0 ms |
| **YASA-11** | LFA DONUK — altı alan "yok" · bildirim hiçbir mutasyon noktası ilan etmez · oran/garanti merdiveni **bağımsız aritmetikle** tutuyor |
| **YASA-12** | AYNA — iOS JSON + `.strings.pending` bildirimle birebir (kimlik · EN · token · n merdiveni · satır grameri · anahtar paritesi) |
| **YASA-13** | UX — ≥44pt · VoiceOver düğme · **boş durum CTA'sız** ve sebebi yazılı |
| **YASA-14** | IP ALINMAZ + ALMADIKLARIMIZ listesi gerekçeli |
| **VAKUM** | her tarayan yasa sayar — boş listeye bakan yasa kördür ⇒ KIRMIZI |

**M0:** `Tests: 51 passed, 51 total`.
İlk M0 **1 kırmızı** verdi ve kusur **nöbetin kendisindeydi**: dize anahtarı sorgusu
`^"anahtar"` diye satır başına çapalanmıştı, `[K]` damgalı satırlar ise
`/* [K] */ "anahtar" = …` diye başlıyor — nöbet onları **sessizce atlıyordu**. Çapa
söküldü; içerik değişmedi.

## ⑤ MUTASYON KARNESİ

`tools/nobet/deneme-ve-dusus-defteri-mutasyon.sh` — **19 mutasyon + 2 kontrol**, yedek
**mutasyondan ÖNCE diske** (`…icerik.ts.YEDEK` + `…ayna.json.YEDEK`; `finally` öldürülen
süreçte koşmaz). Karne: `tools/nobet/deneme-ve-dusus-defteri-mutasyon-karnesi.txt`.

Koşucu üç körlüğü **kendi içinde** kapatır:
1. **Eşleşmeyen perl** → mutasyon dosyaya değmediyse "UYGULANMADI · ESLESMEDI — KANIT
   DEĞİL" (sessiz yeşil taban sınavına dönüşemez).
2. **Derlenmeyen mutasyon** → `Tests: 0 total` görülürse "DERLENMEDI — KANIT DEGIL".
3. **`KURU=1`** kuru koşumu, testi hiç koşmadan yalnız "mutasyon uygulandı mı"yı ölçer.

| # | kırdığı kural |
|---|---|
| M1 | YASA-1 kanalsız içerik yok |
| M2 | YASA-2 kanal CANLI (tanım rolü) |
| M3 | YASA-2 bayraksızlık ÖLÇÜM (iddia değil) |
| M4 | YASA-3 kayıt altın giyemez |
| M5 | YASA-3b altın giyen kazanım tarifi taşır |
| M6 | YASA-4 bulanıklaştırılamaz |
| M7 | YASA-5 iki ölçek tek ortalamaya girmez |
| M8 | YASA-6 bant binom formülüyle yeniden hesaplanır |
| M9 | YASA-6b küçük N yüzde yazmaz |
| M10 | YASA-7 geçmiş uydurulmaz |
| M11 | YASA-8 kumar sözlüğü yasak |
| M12 | YASA-9 sahte aciliyet yok |
| M13 | YASA-10 ölçülmemiş maliyet eklenmez |
| M14 | YASA-10b kutlama üretilmez (ceremony 0) |
| M15 | YASA-11 LFA donuk |
| M16 | YASA-13 boş durum CTA taşımaz |
| M17 | YASA-14 IP alınmaz |
| M18 | YASA-12 ayna sunucuyla birebir |
| M19 | YASA-12b ayna satır grameri birebir |
| KONTROL-1 | zararsız gerekçe metni → **YEŞİL kalmalı** |
| KONTROL-2 | **yorum içindeki** yasak anahtar (`fiyat: 999`) → **YEŞİL kalmalı** |

**SONUÇ — 22/22 TUTTU** (M0 + 19 mutasyon + 2 kontrol) · KAÇIRDI 0 · UYGULANMADI 0 ·
DERLENMEDİ 0 · geri yükleme **TEMİZ** (bildirim + ayna). Her mutasyon **kendi** yasasını
kırdı; koşumdan sonra temiz ağaçta M0 yine **51/51**.

⚠ İki mutasyon (M4 · M8) kendi yasasının yanında **YASA-12'yi de** kırdı ve bu bir
gürültü değil bir ÖZELLİK: ayna bildirimden üretildiği için bildirimi elle değiştiren
biri aynayı da bayatlatır — AYNA yasası o bayatlığı aynı turda yakalıyor.

## KALAN (üretilmeyen ne ve NİYE)

1. **Satır yazıcısı** — `model ProvingLine {userId, kanal, ilanTuru, ilanDegeri, sonuc,
   yakilanP1x, yakilanGold, boostSayisi, esitKurban, referansId, olusmaAni}` + yazım
   noktası. **PARK-UC:** yeni tablo migration ister (prod deploy) **ve** yazım noktası
   `refinement.service.ts` içindedir — o dosya çakışma listesindeki *"Boost Scroll
   ekonomisi"* ile aynı gövdededir. Sahte kablo çekilmedi (kod canlıda ≠ çalıştı).
2. **Terminal yazıcısı** — alanlar (`closeReason` · `failureThreshold` · `closePrice`)
   şemada **var ve dolu**; eksik olan satırı okunabilir kılan uç. Aynı migration ile iner.
3. **Reforge / Terminal altbilgi girişleri** — **PARK-YUZEY-CAKISMA** (Reforge bedel/getiri
   ekranları ve ödül/kutlama overlay tetiği başka hatların elinde).
4. **Hareket ölçümü** — `.reveal` / `.state` tek-atış geçişleri bu sayfada ÖNCE/SONRA
   örneğiyle ölçülmeden açılmaz → **PARK-OLCUM**; statik hâl gönderilir.
5. **iOS yüzeyi (ProvingView + FileSheet)** — uç yokken **ölü varış** olurdu; ekran
   bağlanmadı, yüzey planı JSON'da yazılı.
6. **Dizeler `.pending`** — `Localizable.strings` EN/TR başka hatlarca değiştirilmiş
   (git ` M`); blok, dosyanın sahibi turda olduğu gibi eklenir.

## DOSYALAR

Sunucu (`kusak-0` worktree):
- `src/content/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri.icerik.ts` — **tek kaynak**
- `tests/icerik/deneme-ve-dusus-defteri-nobet.test.ts` — 14 yasa + vakum (51 iddia)
- `tools/nobet/deneme-ve-dusus-defteri-mutasyon.sh` — 19 mutasyon + 2 kontrol (+ KURU modu)
- `tools/nobet/deneme-ve-dusus-defteri-mutasyon-karnesi.txt` — karne
- `tools/nobet/deneme-ve-dusus-defteri-ayna-uret.ts` — iOS aynası üreticisi
- `tools/nobet/deneme-ve-dusus-defteri.icerik.ts.YEDEK` · `…-ayna.json.YEDEK`

iOS (`~/Documents/CryptoHighwayIOS`):
- `ContentPacks/deneme-ve-dusus-defteri/deneme-ve-dusus-defteri-icerik.json` — **üretilmiş** ayna
- `ContentPacks/deneme-ve-dusus-defteri/Proving.en.strings.pending` · `Proving.tr.strings.pending` (29 + 29 anahtar, 3 [K])
- `ContentPacks/deneme-ve-dusus-defteri-content-pack.md` — bu belge

**Dokunulmayan:** `refinement.service.ts` · `activeMission.service.ts` ·
`prisma/schema.prisma` · `storefront-guard.ts` · teklif rayı · `Localizable.strings` ·
çakışma listesindeki her yüzey. (Mutasyon yalnız **bildirimi** ve **aynayı** değiştirir,
ikisi de bu hattın kendi dosyalarıdır.)
