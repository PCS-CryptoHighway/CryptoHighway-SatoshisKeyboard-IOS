# M1-B1 (ikinci yarı) · Ham renk süpürmesi — YAPILDI

**Tarih:** 2026-09-22 · **Dal:** `sk` (taban `69fff398`) · **Kapsam:** yalnız IOS deposu.

Bu rapor `reports/M1-B1-ham-renk-sinifla.md`nin devamıdır. O tur ölçtü ve
**bilerek durdu** ("süpürme mekanik değil"); bu tur o sınıflamayı tamamlayıp
süpürmeyi yaptı. O raporun §3'te yazdığı dört kabul ölçütü **değiştirilmeden**
uygulandı.

---

## 0 · Sayılar — önce ve sonra

`rdl_token_guard` çıktısı (elle yazılmadı, nöbetin kendi satırı):

```
ÖNCE   210 `Color(hex:` / 767 dosya
       TOKEN_DOSYASI  46 · LITERAL  98 · KARMA 0 · DINAMIK 66
       ↳ ikinci-derece tablo 17 → GERÇEK AD-HOC 81

SONRA  184 `Color(hex:` / 767 dosya
       TOKEN_DOSYASI 101 · LITERAL  17 · KARMA 0 · DINAMIK 66
       ↳ ikinci-derece tablo 11 → GERÇEK AD-HOC  6
```

| mandal | önce | sonra |
|---|---|---|
| `rdl_token_guard` LITERAL | 98 | **17** |
| `rdl_token_guard` KARMA | 0 | **0** |
| `kanon_disi_hex_guard` (ayrı kanon dışı değer) | 71 | **15** |
| `kanon_hex_guard` (ham kopya) | 0 | **0** (taban 0 korundu) |

**Kalan 17 literalin tamamı bilerek kalandır:**

| dosya | adet | neden duruyor |
|---|---|---|
| `SideMenuView.swift` | 6 | ⛔ **KAPSAM DIŞI** — B2'nin tek ölçülebilir garantisi bu dosyanın sıfır satır diff'i. M1-B4'te karara bağlanacak. |
| `DoctrineAtmosphere.swift` | 6 | ikinci-derece token tablosu — hükmü Reader'a soruldu (§4) |
| `ItemTier.swift` | 5 | aynı |

Yani süpürme sonrası **"gerçek ad-hoc" borç = 6** ve o altısı tam olarak
dokunmamam söylenen dosyadır.

---

## 1 · Asıl bulgu doğrulandı: bu bir arama-değiştirme DEĞİLDİ

Önceki tur şunu ölçmüştü: *"98 literalin 97'sinin kanonda karşılığı YOK."*
Bu tur bağımsız olarak aynı sonuca vardı: süpürülecek 81 literalin **65 ayrı
değerinin hiçbiri** kanondaki bir token'ın değerine eşit değildi.

⇒ Süpürmenin renk değiştirmeyen tek biçimi vardı: **değeri birebir koruyup
hex'in EVİNİ taşımak** — yani ad koymak. Emsal `Color.swift`in kendi tarihi
(DALGA-1 · DALGA-3 · K60/K67: *"Değerler birebir korundu; değişen tek şey
artık TEK kaynaktan konuşmaları"*).

**Yaklaşık eşleme HİÇBİR YERDE yapılmadı.** `787D8F` → `brandMuted` (94A3B8)
gibi bir bağlama rengi değiştirirdi; bu bir iyileştirme değil bir hata olurdu
ve yapılmadı.

---

## 2 · Kanon 46 → 101 token: bu turun Reader'a sorduğu asıl soru

Önceki raporun endişesi yazılıydı:

> *"97 renk kanona oldukları gibi dökülürdü → kanon, oyunun tasarım dili
> olmaktan çıkıp bir hex çöplüğüne dönerdi."*

Bu endişe **haklıdır ve karar Reader'ındır.** Yapılan şey bir döküm değil bir
sözlükleştirmedir; farkı şudur:

1. **Aileler kuruldu, tek tek hex konmadı.** Metal merdiveni (`madalyaGumus`
   `madalyaBronz`), çelik ailesi (`celikNotr` `celikKoyu` `celikArduvaz`
   `celikSoluk`), koyu zeminler (`zeminBosluk` `kartLacivert` …), doktrin
   atmosferi (`doktrin*` / `oda*`), combo merdiveni (`combo*Ust`/`*Alt`).
2. **Adlar ölçümden çıktı, uydurulmadı.** Kodun kendi yorumları adı çoğu
   yerde zaten koymuştu: `FightStance` → *"nötr çelik"*,
   `LFAOmegatsuResultHost` → *"muted slate (token borcu)"* (borç yorumda
   İTİRAF EDİLMİŞ, kapısı yoktu), `LFAActivityCard` → *"lavender"*.
3. **Tekrarlar birleşti.** `020617` ÜÇ dosyada altı kez elle yazılıydı →
   tek `zeminBosluk`. `072736` iki dosyada, ikisi de `#` önekli →
   tek `panelYuzeyi`.
4. **Aynı değer iki roldeyse değer BİR KEZ tanımlandı, rol ikinci adı aldı**
   (`dropNormal = madalyaGumus`, `comboGodlikeUst = brandLavanta`) —
   K60/K67 kuralı: *"Aynı rengi iki yerde farklı yazmak bir dil değil bir
   kazadır."*

⚠ **YAPISAL KISIT, YAZILI:** önceki rapor bazı ailelerin `KimlikRenkleri`
emsalinde **saf veri paleti** olmasını önermişti. Bu tur o yola gidemedi ve
sebebi ölçülebilir: `rdl_token_guard`ın `KANON`u **tek bir dosyaya çivilidir**
(`Extensions&Enums/Color.swift`). Başka bir dosyaya konan
`static let x = Color(hex: "…")` nöbetin gözünde hâlâ "kanon dışı LITERAL"dir
ve mandal düşmez. Yani "ayrı palet dosyası" bugün mandalla çelişiyor.
Bu bir hüküm değil bir ölçümdür; paletin bölünmesi isteniyorsa **önce nöbetin
`KANON` tanımı çoğullaşmalıdır.**

---

## 3 · İstemeden kapsama giren iki iş (ikisi de kanon yasasının zorlaması)

### 3a · İkinci-derece tablolardan 6 literal
`kanon_hex_guard` Y1: *"Color.swift'te tanımlı her X için, dışarıda `"X"`
literali sayısı MANDALDIR — taban 0."* Yani bir değere ad vermek, o değerin
**her ham kopyasını** yasaklar. Beş değerin ikizi ikinci-derece tablolardaydı:

| değer | kapsam içi | ikiz |
|---|---|---|
| `0C0800` `060400` `0C0400` | FocusChamberEnvironment | DoctrineAtmosphere (3) |
| `020617` | FocusChamber ×2 · Wallet ×2 | StarfieldBackdrop (2) |
| `6B7280` | TierFrameView | ItemTier (1) |

⇒ O 6 literal çevrildi; tabloların **yapısı** değişmedi, yalnız paylaşılan
değerlerin evi taşındı. Tabloların hükmü hâlâ açık (§4).

⚠ Sonuç: `DoctrineAtmosphere` ve `ItemTier` bugün **karma** dosyalardır —
aynı `switch`te hem token hem ham hex var. Bu çirkindir ve **bilerek**
yazılmıştır: paylaşılan değer token, ayrışan değer ham. Adlandırma
sürüklenmeyi gizlemiyor, GÖRÜNÜR kılıyor (§4b).

### 3b · 31 ham VERİ DİZESİ
Ad verilen altı değerin `"color": "FF6467"` biçiminde **31 dize kopyası**
vardı. Bunlar `Color(hex:)` ÇAĞRISI değil, sözlük/veri dizeleridir — o yüzden
renk mandalı onları hiç saymamıştı, ama `kanon_hex_guard` saydı ve haklı
olarak kırmızı yandı. Nöbetin kendi reçetesi uygulandı
(`veri dizesi "X" → Color.<token>Hex`): altı `<token>Hex` String sabiti
eklendi, 31 dize onlara bağlandı.

⚠ **AÇIK BORÇ — ALTI DOSYAYA `import SwiftUI` GİRDİ.** Bunlar
`ViewModel/` ve `Service/` dosyalarıdır ve bir kısmı `Foundation`-only idi.
`Color.swift`in kendi hükmü bu hamleye karşı uyarıyor: *"Tek bir dize uğruna
oraya SwiftUI sokmak, kusuru düzeltirken mimariyi bozmak olurdu"*
(`KimlikRenkleri` notu). Emsal var — `SignalViewModel` 13.2 göçünde aynı
satırı zaten almıştı — ama emsal bir hüküm değildir.
**Doğru çözüm `KimlikRenkleri` biçimidir:** altı hex dizesi `Foundation`-only
bir sabit taşıyıcıya taşınır, `Color` onları okur, ViewModel'ler SwiftUI'siz
kalır. Bu tur yapılmadı çünkü §2'deki kısıt aynen geçerli. **Reader'a soru
§4'te.**

---

## 4 · Reader'a sorular (öneri var, KARAR yok)

**a · İkinci-derece tabloların hükmü (kalan 11 literal).**
*Öneri:* bir sonraki partide onlar da değer korunarak kanona taşınsın.
*Gerekçe:* bugün iki dosya tek `switch` içinde iki dil konuşuyor; bu hâl
geçici olarak dürüst, kalıcı olarak kafa karıştırıcı.

**b · `DoctrineAtmosphere` ↔ `FocusChamberEnvironment` SÜRÜKLENMESİ.**
İki dosya aynı doktrin→gradyan tablosunu iki kez yazıyor ve
DoctrineAtmosphere'in yorumu *"FocusChamberEnvironment WorldConfig ile aynı
damar"* diyerek **aynılık iddia ediyor**. Ölçüldü: **dokuz değerin yedisi
farklı.** Üst duraklar ikisinde de birebir aynı (bushido `0C0800`, tetsu
`0C0400`), bushido alt durağı da aynı (`060400`); kalan altısı ayrışmış ve
fark **her yerde aynı yönde** (FocusChamber bir tık daha açık).
*Kasıt mı kaza mı ÖLÇÜLEMEDİ* — kasıt lehine kanıt farkın yönünün tutarlı
olması, kaza lehine kanıt üst durakların birebir aynı kalması (kasıtlı bir
parlaklık lifti üst durağı da kaldırırdı) ve tek kaynağın olmaması.
*Öneri:* birleştirme YAPILMASIN; önce Reader hangisinin doğru olduğunu
söylesin. Değerler bu tur **değiştirilmedi**.

**c · `LFAPlayView` combo merdiveni — 15 token ÖLÜ KODA açıldı.**
Dosyanın kendi ölçümü (`LFAPlayView:2224`): `fillGradient` **mühürlü ve
çağrısız — "Sıfır okuyucu"**. Yani o 15 durak bugün hiçbir piksel boyamıyor;
görsel risk sıfır, ama kanona 15 ad açmak bir maliyettir.
*Öneri:* kalsın — mandalı düşürüyor ve geri açılırsa (Reader'ın "$+5 tek dil"
kararı iptal olursa) tablo zaten kanon dilinde doğmuş olur.

**d · `import SwiftUI` girenler (§3b).**
*Öneri:* ayrı ve küçük bir parti: altı hex `KimlikRenkleri` biçiminde
`Foundation`-only bir taşıyıcıya alınsın, altı `import SwiftUI` geri sökülsün.
*Gerekçe:* `Color.swift`in kendi yazılı kuralı bu.

**e · İki RENK sorusu (süpürme sorusu değil, bilerek dokunulmadı):**
- Drop tablosunun "Ancient"ı `FF4500`, kanon `tierAncient` `F97316` —
  **aynı ad, iki değer.**
- Drop tablosunun "Basic"i `StreakHubView`da `808080`, `PurchaseScreen`de
  `.gray` (sistem grisi, 808080 DEĞİL) — **aynı satır, iki ekranda iki gri.**
  İkisi de süpürmeden ÖNCE de böyleydi; yeni sapma değil.

**f · Tema bağlantısı.** Buradaki 55 token'ın **hiçbiri temaya bağlı değil**;
hepsi sabit değer. Hangilerinin tema rolü olacağı M1-E'nin işi.

---

## 5 · Kanıt

### 5a · Nöbet ve derleme
- `** BUILD SUCCEEDED **` (Debug · iphonesimulator · iPhone 17 Pro)
- **`339 NÖBET, KIRMIZI YOK`** (keşfedilen 339 = koşan 339 · filo 29s)
- `--no-verify` kullanılmadı.

Süpürme sırasında **bir nöbet kırmızı yandı ve GERÇEKTİ:** `cizim_adi_guard`
C1 — `LFAActivityCard`ın `private let lavender = Color.brandLavanta` takma adı
gradyan listesinin içinde **çıplak** duruyordu ve nöbetin yasası
*"rengin adı çizildiği yerde okunur"*. Takma ad söküldü, üç gradyan rengi
adıyla çağırıyor. (Kusur benimdi: ajanlara "yerel bildirimi silme" talimatını
ben vermiştim.)

### 5b · DEĞER KORUNUMU — görsel olmayan, kesin kanıt
`reports/renk-supurmesi/deger-korunumu.py` (çıktısı `.txt` olarak donduruldu):

```
ⓘ 55 dosya · 112 değiştirilen literal/dize · 103 kanon token çözüldü
✅ DEĞER KORUNDU: her değişimde eski hex == yeni token'ın kanondaki değeri.
```

Token değerleri **elle yazılmadı**, `Color.swift`ten çözüldü (takma ad zinciri
dahil: `dropNormal → madalyaGumus → "C0C0C0"`). 112 = 81 `Color(hex:)` + 31
veri dizesi.

**Ayrıca ölçüldü:** değiştirilen hiçbir literal **temaya bağlı** bir token'a
bağlanmadı. Diff'te görünen `brandCyan`/`brandPurple`/`brandAmber` isabetleri
o satırlarda ZATEN duran komşulardır. ⇒ Renk **dokuz temanın hepsinde** aynı,
yalnız Pro'da değil.

### 5c · GÖRSEL — ne ölçüldü, ne ÖLÇÜLEMEDİ

20 kare çekildi (10 kabuk `-kabukProbe` + 10 auth `-authProbe`), üç koşu:
**önce** (69fff398), **sonra** (süpürülmüş), **gürültü** (sonrayla BİREBİR
AYNI ikili, ikinci koşu).

🔴 **HAM PİKSEL-DİFF BU ROTALARDA HÜKÜM VEREMEZ — ölçüldü, tahmin edilmedi:**

| kare | sinyal (önce↔sonra) | gürültü (aynı ikili, iki koşu) |
|---|---|---|
| `classic` | %21,5961 | **%28,5337** |
| `sk-pro` | %7,9415 | **%11,8420** |
| `sk-train-dojo` | %8,9393 | %3,3063 |
| `sk-train-lessons` | %0,0416 | %0,0415 |
| `sk-terminal-fun` | %0,0014 | %0,0008 |

İki sebep, ikisi de gözle doğrulandı: (1) kabuk ekranlarının yörünge halkaları
ve perspektif ızgarası **animasyonludur** — aynı ikilinin iki karesi bile
%28'e kadar farklıdır; (2) `createName` karesinin %38,3111'i iOS'un **tek
seferlik QuickType perdesidir** ("Speed up your typing…"), uygulamayla
ilgisi yoktur. ⇒ Bu rotalarda "kare değişmedi" **kanıtlanamaz**; bu bir
ÖLÇEMEYİŞtir, temiz bir sonuç değildir.

✅ **BUNUN YERİNE ÖLÇÜLEBİLEN ŞEY: süpürülen rengin EKRANDAKİ PİKSEL SAYISI.**
Bu ölçüm animasyon fazından etkilenmez. 32 süpürülen değerin tamamı, 20 karenin
hepsinde sayıldı:

| kare | süpürülen renk | önce | sonra |
|---|---|---|---|
| **`sk-train-dojo`** | `0A1526` (`zeminBoslukOrta`) | **3883 px** | **3883 px** |
| `sk-terminal-fun` | `464646` `808080` `8C8C8C` `C0C0C0` | 74·25·11·16 | 74·25·11·16 |
| `sk-keyboard-legend` | `464646` `808080` `8C8C8C` `C0C0C0` | 68·20·11·18 | 68·20·11·18 |
| 10 auth karesi | `0F1A2E` `464646` `808080` `8C8C8C` `5A6B75` `C0C0C0` | tamamı | **aynı** |

**20 karenin 20'sinde, 32 rengin tamamında sayılar birebir aynı** — tek
istisna `sk-pro` karesinde `0F1A2E` 3 px → 2 px; o renk (DisclaimerModal'ın
kart laciverti) Pro ekranında bir yüzey değildir, o üç piksel kenar
yumuşatma isabetidir.

⇒ **En büyük ham farkı veren kare (`sk-train-dojo`, %8,94) tam da süpürülen
bir rengi 3883 pikselle taşıyan karedir ve o sayı değişmemiştir.** Yani o
fark rengin değil sahnenin fazının farkıdır.

⚠ **DÜRÜST SINIR:** bu kareler oyunun İÇİNE bakmaz (`tema-kare.sh`ın kendi
sınırı: oturum arkasındaki yüzeyler M1-B5'te). Süpürülen 55 token'ın çoğunun
ekranı henüz karneye girmedi. Ölçülen: "karneye giren yüzeylerde süpürülen
renklerin piksel sayısı değişmedi". Ölçülmeyen: karneye girmeyen yüzeyler —
onların kanıtı §5b'deki değer korunumudur, kare değil.

---

## 6 · Yöntem

Çok ajanlı koşu, dosya grupları **ayrık**, her ajan yalnız kendi dosyalarına
dokundu. Build · nöbet · görsel karşılaştırma **tek elden**, en sonda.

| tur | ajan | iş |
|---|---|---|
| 1 · sınıflama (salt okuma) | 8 | 75 ad-hoc literalin semantik sınıflaması + ad önerisi |
| 2 · süpürme | 8 | 81 literal → token |
| 3 · veri dizesi | 4 | 31 ham dize → `<token>Hex` |

Adlandırma **ajanlara bırakılmadı** — sınıflama toplandıktan sonra kanon bloğu
tek elden yazıldı. Sebebi ölçüldü: ajanlar bağımsız çalıştığı için iki ayrı
grup `787D8F` ve `8FA3AD` için **aynı adı** (`notrCelik`) önermişti ve `020617`
iki ayrı ad almıştı. Ayrık dosya grupları çakışmayı önler, ad çakışmasını
önlemez.
