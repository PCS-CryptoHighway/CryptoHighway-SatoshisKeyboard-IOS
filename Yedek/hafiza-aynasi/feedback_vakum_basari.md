---
name: feedback-vakum-basari
description: "Bir aracın BAŞARISIZLIĞI, BAŞARISIYLA aynı şekle sahip olabilir — exit 0, boş liste, '0 isabet'. Araç koştu mu diye ayrıca ölçülmeden sonucu okunmaz."
metadata:
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-24T14:32:05.107Z
---

Bir ölçüm aracının **hiç çalışmamış** hâli, **temiz çıkmış** hâliyle aynı şekle
sahip olabilir: `exit 0` · boş dizi · `0 isabet` · `Tests: 0 total`. Bu durumda
sonucu okumak, ölçüm yapmamakla aynı şey — ama **ölçüm yapılmış gibi
raporlanır.**

**Tek oturumda DÖRT kez (2026-08-20):**

| Vaka | Görünen | Gerçek |
|---|---|---|
| `xcodebuild` | **exit 0** | `xcode-select` CommandLineTools'a bakıyordu → *build hiç koşmadı*; az kalsın "BUILD SUCCEEDED" denecekti |
| `xcodebuild` (2. deneme) | **exit 0** | simülatör adı yoktu → yine hiç koşmadı |
| `${PIPESTATUS[0]}` | `exit: ` (boş) | çıkış kodu `xcodebuild`in değil `tail`in |
| `all(kur[i] <= kur[i+1] …)` | **"✅ MONOTONİK"** | liste **boştu**; `all([])` daima `True` |

**2026-08-21 — İKİ YENİ VAKA, ikisi de KENDİ yazdığım nöbette:**
| Vaka | Görünen | Gerçek |
|---|---|---|
| abonelik geliri nöbeti | `5 passed` | test DB'sinde seed yok → davranış testleri ATLANIYORDU; **iki mutasyon da geçti**. Uyarı basılmıştı, ben yalnız "5 passed" okudum |
| `process.env.TZ` testi | 3 kez ölçüp "aynı" diyordu | Node saat dilimini **süreç başında** yakalar; çalışma anında atama ETKİ ETMEZ → test her koşulda yeşil, `getUTC*`→yerel mutasyonunu KAÇIRDI |

İkisinin de düzeltmesi aynı biçimde oldu: **kararı DB'den ve çalışma-anı
ortamından KOPAR.** Saf fonksiyona çıkar (her ortamda koşar) ya da yapısal
ölç (kaynağı oku: "gövde yalnız `getUTC*` kullanmalı"). Bir nöbet, ölçtüğü
şeyin dışındaki bir koşula bağlıysa o koşul sessizce onu kapatabilir.

**2026-08-21 — EN SİNSİ VAKA: dedektörün KENDİSİ bozuğu düzeltiyordu.**
Bir kaynak dosyanın UTF-8 olup olmadığı sorulacaktı. En doğal araç yalan söyler:

```js
buf.toString('utf8')   // ← bozuk baytı SESSİZCE U+FFFD'ye çevirir, HATA ATMAZ
```

Yani "oku ve bak" yaklaşımı **her dosya için temiz** der — kusuru bulmaz,
**siler**. Diğer üç vakada araç *hiç koşmuyordu*; burada araç koştu, veriyi
gördü ve **düzelterek** raporladı. Doğrusu hatayı ATAN moddur:
`new TextDecoder('utf-8', { fatal: true }).decode(buf)`.
Aynı sınıf: `parseInt('12abc')` → 12 · `JSON.parse` sonrası `?? {}` ·
`String(undefined)` → `"undefined"`. **Girdiyi sessizce onaran her fonksiyon
bir dedektör olarak kullanılamaz.**
Nöbetin kendisi bunu çivilemeli — `tests/app/source-encoding.test.ts`'in ilk
testi dedektöre **bilinen bozuk baytı** verir ve `false` döndüğünü doğrular;
`fatal:false` mutasyonu tam o testi kırar.

Daha önce aynı aile: zsh `$T` kelimelere bölünmediği için **mutasyon turu hiç
koşmadı** · `if (false)` mutasyonu süiti derletmedi → `Tests: 0 total` ·
3'ten fazla görüntü `Read` edilince çıktı **sessizce boş** döndü ·
prod tarama script'i 9 modeli **elle** listeliyordu, 3'ü *"model yok"* deyip
sessizce atlandı → 127 modelin 6'sı taranıp "temiz" denecekti (düzeltme:
kapsamı **şemadan türet**, elle yazma; ve kapsamın kendisini **say**).

**Why:** Bu deponun en pahalı hata sınıfı *"kod doğru, soran yok"*tur; bu onun
bir katman altı: **soran var ama soru hiç sorulmadı.** Ve sonuç her zaman
iyimser tarafa düşer — çünkü "hiçbir şey bulunamadı" ile "hiçbir şeye
bakılmadı" ayırt edilmez. `feedback_nobet_sadakati` ile aynı kök:
*kanıtın kendisi kanıtlanmadan kanıt değildir.*

**How to apply:**
- Çıkış kodunu **doğrudan** oku (`cmd > log; echo $?`), boru hattının sonundan
  değil. Sonra **beklenen başarı dizesini** ayrıca say (`grep -c "BUILD SUCCEEDED"`).
- Bir "0" gördüğünde önce sor: **arama gerçekten koştu mu, doğru yere mi baktı?**
  ([[feedback-solve-dont-diagnose]]: bir "0" yalnız *baktığın yerdeki* yokluğu
  kanıtlar.)
- Her nöbetin **İLK testi vakum korumasıdır**: "kaç dosya/kalem okundun?" —
  eşiği sıfırdan büyük çivile. Bu oturumda yazılan üç kapının üçünde de var.
- Boş küme üzerinde `all()`/`every()` **daima doğrudur**; önce `length > 0`.
- **Dedektörü seçerken sor: bu fonksiyon bozuk girdiyi ONARIYOR mu?** Onarıyorsa
  dedektör değildir. `fatal`/`strict` modu olan varyantı kullan, ve nöbete
  **bilinen bozuk bir örnek** koyup `false` döndüğünü çivile.
- **Kapsamı elle yazma, türet ve SAY.** Elle liste sessizce eksilir; taranan
  model/alan/satır sayısı çıktının parçası olsun, "0 bulundu" tek başına yeterli
  bir cümle değildir.
- Emsal: `tests/store/gold-ladder-monotonic.test.ts` · `tests/faz3/half-up-rounding-ban.test.ts`
  · `tests/app/source-encoding.test.ts` · `tests/jobs/jobs-are-scheduled.test.ts`.

İlgili: [[feedback-nobet-sadakati]] · [[feedback-ham-sayi-yaniltir]] ·
[[feedback-cast-iddiadir]] · [[feedback-flaky-test-is-signal]] ·
[[feedback-goruntu-okuma-uclu]]

**YENİ BİÇİM (2026-08-22) — TSC HATASI SÜİTİ SESSİZCE KÜÇÜLTÜR.** Bir kapanış
parantezi yutuldu; TypeScript derlemesi kırıldı, o modülün export'larına bağlı
**47 test dosyası** *"Test suite failed to run"* ile HİÇ koşmadı. Süit çıktısı
şunu bastı: **`1116 passed, 1116 total, 0 failed`** — ve `tests/store/`ün
belgeli 11 kırmızısı bile "kayboldu", çünkü o dosyalar da koşmamıştı. Yani
kırmızının YOK OLMASI iyi haber gibi göründü.

Yakalayan: `deploy.sh`in taban kapısı — *"1116 geçen < taban 1614. '0 kırmızı'
burada kanıt değildir."* **Geçen test SAYISI tek başına kanıt değildir;
`tsc --noEmit` ve taban karşılaştırması ondan ÖNCE gelir.**

**YENİ BİÇİM (2026-08-23) — MUTASYON ÖLÇERİNİN KENDİSİ HER ZAMAN "0" DÖNDÜ.**
Üç mutasyonun üçü de *"nöbet yakalamadı"* çıktı. Nöbet sağlamdı; **ölçer**
bozuktu:

```bash
npx jest ... | grep -E "^ *(✓|✕)" | sed 's/\x1b\[[0-9;]*m//g' | grep -c "✕"
#              ^^^^ ANSI kodları HENÜZ TEMİZLENMEDEN çalışıyor
# satır gerçekte "  \e[31m✕..." → `^ *✕` ASLA eşleşmez → her koşumda 0
```

**`0` = "hiç kırılmadı" ile `0` = "hiç ölçemedim" aynı şekle sahipti** — ve
iyimser olanı okumak, üç sağlam nöbeti "işe yaramaz" diye çöpe attırabilirdi.
Düzeltme iki parça: (a) `sed`i boru hattının **başına** al, (b) ölçere kendi
vakum koruması: `Tests:` satırı yoksa sayı değil **`ÖLÇÜLEMEDİ`** döndür.
Sonra: taban 0 · M1 1 · M2 1 · M3 1.

*Nöbeti doğrulayan aracın kendisi de bir nöbettir ve o da doğrulanmalıdır.*
Pratik kural: mutasyon turuna **her zaman bir taban koşumu** koy (mutasyonsuz
hâlde 0 bekle) — çünkü bozuk ölçer tabanda da 0 der ama **M1'de de 0 der**;
ayrımı gören tek şey, en az bir mutasyonun POZİTİF dönmesidir. Hiçbiri
dönmüyorsa şüphe önce ölçere gider, nöbete değil.

**VE AYNI TURDA BİR KATMAN DAHA: KAPI VARDI, KOŞTURULMADI.**
`hpremium.s3` fiyat haritasına eklenmemişti ve bunu yakalayacak nöbet
(`catalog-prices-coverage`) **VARDI ve DOĞRUYDU** — s3 haritadan çıkarılınca
kırılıyor. İlk teşhisim *"koşan bir kapı yoktu"* idi ve **yanlıştı**: kusur
aletin değil yöntemin — tohumu eklediğim turda süiti koşmadım.
**Kapı, koşturulmayan kapıdır.** *"Kapı yok"* demeden önce `grep -rl` ile
ara: bu depoda bir kusurun nöbeti çoğu zaman zaten yazılmıştır
([[feedback-yokluk-iddiasi]]).

**VE ÜÇÜNCÜ KATMAN: NÖBET ÖLÇTÜĞÜ ŞEYDEN BAŞKASINA TEPKİ VERİYORDU.**
Aynı test aynı kodla `7/7 → 6/7 → 7/7` döndü; tek değişen DB'nin o anki
içeriğiydi (başka bir süitin bıraktığı `com.test.*` fixture'ları). Komşu test
`startsWith: 'com.cryptohighway.'` daraltmasını taşıyordu, bu taşımıyordu —
tek yerde kapatılan kusur ikizinde yaşıyordu ([[feedback-ikiz-ekran]]).
Bedeli somut: **ilgisiz bir fixture artığı deploy kapısını tetikleyip bir
sürümü durdurdu** (*"13 > taban 11 — REGRESYONDUR"*).
İkiz vaka: *"ardıl sezon HİÇ YOK"* senaryosu **global** bir sorguya
dayanıyordu; başka süitin bıraktığı tek bir SCHEDULED satır onu *"devir
mantığı bozuk"* diye kırdı. Çözüm sessizce atlamak **değil** (o nöbeti vakuma
çevirir) — ön koşulu ölç ve ihlal edilirse **sebebiyle** söyle, ki sinyal
ortama gitsin, ölçülen mantığa değil.

**YENİ BİÇİM (2026-08-23) — `BUILD SUCCEEDED` "VARLIKLAR SAĞLAM" DEMEZ.**
Arka plan build'i `exit 0` + `** BUILD SUCCEEDED **` döndü. Aynı çıktıda üç
satır vardı:

    AssetCatalogSimulatorAgent … error: "The file couldn't be opened."
    UserInfo={NSURL=data:image/png;base64,iVBORw0…}

Build başarılı sayıldığı için kimse durmadı. Ölçüldüğünde:
`gold-coin.imageset/gold-icon.svg` bir SVG değil, SVG kılığında 160×160 bir
PNG'ydi ve base64'ü **KESİKTİ** — `IDAT` 18.953 bayt bildiriyor, dosyada
17.903 var, `IEND` yok. O varlık **altın satın alma kartının ikonuydu.**

İki ders:
1. **Başarı dizesi tek başına yetmez; aynı çıktıdaki `error:` satırları da
   SAYILIR.** Bu depoda kural zaten *"beklenen başarı dizesini ayrıca say"*dı;
   eksik olan tersi — **beklenmeyen hata dizesini de say.**
2. Bir varlık *"var ve boyutu makul"* olabilir ama **içi kesik** olabilir.
   Dosya boyutu bir bütünlük kanıtı değildir; PNG'de kanıt chunk zinciridir
   (sınır · CRC · `IEND`). Emsal: `tools/numbers/asset_butunlugu_guard.py`.

**VE İKİ KEZ ÖLÇERİM YANILDI, ikisi de kayıtlı vakalarımın tekrarı:**
· `guard | head -3` yazınca `$?` **head'in** çıkışı oldu → yakalanan bir
  mutasyon *"exit=0"* göründü. Bu, bu dosyanın **ilk** vakası — aynı gün
  yeniden çarptı. Çıkış kodu boru hattının sonundan değil **doğrudan** okunur.
· Yeni yazdığım nöbet, **kendi mühür yorumundaki** örnek metni
  (`href="data:image/png;base64,..."`) gerçek bir raster sandı → sayaç 17'de
  kaldı, 16 olmalıydı. *Yorumun kodu taklit etmesi* — `yorum_maskele` şart.

**SİMETRİK UYARI (2026-08-23) — "YOK" HÜKMÜ DE ERKEN OLABİLİR.**
Bu dosyanın tamamı *"başarı iddiası boş çıkabilir"* diyor. Aynı gün tersi
yaşandı: `testflight.sh` *"build 252 yüklendi"* dedi, ASC `builds` listesine
soruldu, **252 YOKTU** ve *"script yalan söylemiş"* diye hüküm yazdım.

**Yanlıştı.** Log Apple'ın KENDİ dizelerini taşıyordu:
`Progress %100: Upload succeeded.` · `Uploaded CryptoHighway` ·
`** EXPORT SUCCEEDED **` — ve hemen öncesinde
`Uploaded package is processing.` Yükleme gerçekti; **ASC listesi asenkron**.
Birkaç dakika sonra: `252 VALID`.

Yani *"listede yok"* iki şeyin şekli: **hiç yüklenmedi** ve **henüz
işlenmedi**. Aynı ASC dersinin ikizi — inceleme görselinde `assetDeliveryState`
sorulmadan "yüklendi" denemezdi; burada da işleme penceresi beklenmeden
"yok" denemez.

**How to apply:** asenkron bir sistemde YOKLUK, en az VARLIK kadar kanıt
ister. Sor: *(a)* yerel taraf ne diyor (Apple'ın kendi çıktı dizesi),
*(b)* uzak tarafın işleme penceresi doldu mu. İkisi çelişiyorsa hüküm
BEKLER — "yalan söyledi" bir sonuç değil, ikinci bir ölçümün girdisidir.

**YENİ ŞEKİL — GÖNDERMEK ≠ KABUL EDİLMEK (2026-08-24).** Telemetriye bir
alan eklendi, build geçti, Release cihaza kuruldu, oyuncu oynadı —
prod'da 44 örneğin 44'ünde alan YOKTU. `AuthTelemetry.acceptToken` uymayan
çifti **kırpmaz, log yazmaz, hata vermez: sessizce düşürür**. Gönderilen
değer `String(describing: Screen)` idi ve boşluk/parantez taşıyordu.
Sessiz düşürme, hiç göndermemekle **aynı şekle** sahip: ölçüm "veri yok"
der ve yanlış teşhis doğar. ⇒ Bir alanı GÖNDERDİĞİNİ değil, karşı tarafın
KABUL ETTİĞİNİ ölç — ilk örnek prod'a düştüğünde alanın *varlığını* doğrula.

**🔴 EN PAHALI ŞEKİL — ALAN GELDİ, DEĞER DONMUŞTU (2026-08-24, aynı gün).**
Yukarıdaki ders uygulandı: alan prod'a düştü, *varlığı* doğrulandı, **112
örnek geldi.** Ve ben o örnekle bir fix'in işe yaradığına karar verip
*"min fps 4 → 41, 10× iyileşme ✓"* diye rapor ettim. **Yanlıştı.**

```
minFps  dağılımı:  { "41": 112 }         ← TEK DEĞER, 112 KEZ
psPub   dağılımı:  47…60 arası 13 değer  ← YANINDAKİ alan sağlıklı
```

`minFps` yalnız `start()`/`stop()`'ta sıfırlanan **monotonik azalan** bir
alandı: oturumun ilk dakikasında bir kez 41'e düştü, sonraki 55 dakika orada
dondu. Yani "bu 30 sn'nin en kötüsü" değil **"oturum başından beri en
kötüsü"** — ve *iyileşme YAPISAL OLARAK GÖRÜNEMEZDİ.* Fix öncesi "4" de aynı
şekilde donmuş bir sabitti; **iki donmuş sabiti karşılaştırıp bir zafer ilan
ettim.** İkizi: gönderilen `hitchMsPerSec` son 0,5 sn'nin anlık değeriydi →
30 sn'deki bir hitch'in gönderim anına denk gelme olasılığı ~%2, yani
hitch'lerin ~%98'i hiç görülmüyordu ([[feedback-ikiz-ekran]]).

**Neden bu şekil öncekilerden pahalı:** burada araç koştu, veri geldi, alan
doluydu, sayı makuldü, **dağılım bile sorulabilirdi ve sorulmadı**. Vakum
korumasının tüm eski biçimleri (exit kodu · alan varlığı · örnek sayısı)
BU vakayı geçirir. Yakalayan tek şey **değerin DAĞILIMINI** sormak oldu.

**How to apply — bir sayıyı karara dönüştürmeden ÖNCE:**
- **Dağılımı bas, ortalamayı değil.** `{ "41": 112 }` bir ölçüm değildir.
  Tek değerli bir dağılım = donmuş alan; iki değerli = şüpheli.
- **Alanın SIFIRLAMA KAPSAMINI oku.** Bir "min/max/peak" alanı hangi aralığı
  anlatıyor: pencere mi, oturum mu, süreç ömrü mü? Kapsamı yazılı değilse
  alan yanlış okunacak demektir ([[feedback-idempotency-kapsami]] ile aynı
  kök: anahtar SATIR başınayken korunması gereken KULLANICI başınaydı).
- **HUD ile TELEMETRİ farklı şeyler ister.** Ekranda oturum-boyu en kötü
  doğrudur (kullanıcı "bugün ne oldu"yu görür); telemetride her örnek KENDİ
  penceresini anlatmalıdır. Aynı değişkeni ikisine birden vermek kusurdur.
- Emsal nöbet: `tools/numbers/pencere_sifirlama_guard.py` (4 mutasyonla
  kanıtlı) — gönderilen alanın pencere değişkeninden okunduğunu VE gönderim
  sonrası sıfırlandığını çiviler.

🪞 **Ve o nöbetin KENDİSİ de aynı turda bir hata yaptı, M0'da yakalandı:**
`"hitchMsPerSec"\s*:\s*[^,]*gonderimHitchMax` arıyordu — değer ifadesi
`String(format: "%.1f", x)` **virgül taşıyor**, `[^,]*` onu geçemez; nöbet
DOĞRU kodu kırmızı yaktı. *Bir kapının kendisi de ölçülmeden güvenilmez* —
mutasyon turunun taban koşumu (M0) tam bunun içindir.

---

## 🔴 EN SİNSİ ŞEKLİ: **MUTASYONUN "UYGULANDI MI" DENETİMİ VAKUM OLABİLİR**
*(2026-08-29, K-4)*

Mutasyon yeşil kalınca sıfırıncı soruyu sordum — *"mutasyon gerçekten
uygulandı mı?"* — ve denetimim **EVET** dedi. Yanlıştı.

Mutasyon bir DB index'inin şeklini değiştiriyordu (kısmi → tam UNIQUE).
Denetimim `indexdef`te `WHERE` arayan bir `grep -c` idi:

```
0 → "kısmilik gitti, mutasyon uygulandı"
```

Ama index **hiç yaratılamamıştı** (tabloda birikmiş satırlar tam-UNIQUE'i
reddediyordu ve psql çıktısını `>/dev/null` ile susturmuştum). *Index YOK*
hâli de `grep -c 'WHERE'` için **0** döndürüyordu.

⇒ **Mutasyonun uygulanmadığı hâl, uygulandığı hâlle AYNI ŞEKLE sahipti** —
yani sıfırıncı soruyu sordum ama cevabı da vakumdu.

**How to apply:**
- Mutasyonun uygulandığını **var/yok** ile değil, **gerçek değeri BASARAK**
  doğrula: `indexdef`in kendisi, dosyadaki satır, flag'in okunan hâli.
  `grep -c` bir sayı verir; sayı üç farklı gerçeği (yok · farklı · beklenen)
  tek değere ezebilir.
- Mutasyonu uygulayan komutun **çıktısını susturma**. `>/dev/null` mutasyon
  harness'ında en pahalı alışkanlıktır: uygulanamayan mutasyon sessiz kalır.
- Şema/kısıt mutasyonlarında **ön koşulu da hazırla** (tabloyu temizle,
  çakışan satırı kaldır) — aksi hâlde mutasyon "reddedilir" ve sen onu
  "uygulandı" sanırsın.

**2026-08-30 — VAKUMU BU KEZ ARAÇ DEĞİL *BEN* ÜRETTİM (en ucuz ve en sinsi şekli).**
Prod deploy'unu şöyle başlattım:

```bash
bash scripts/deploy.sh 2>&1 | tail -60      # ← çıkış kodu artık TAIL'İN kodudur
```

Betik **1/6'da öldü** (`git push` non-fast-forward + `set -euo pipefail`), ama
harness *"completed — exit code 0"* dedi ve **"deploy başarılı"** diye okunacaktı.
Kurtaran tek şey çıktının 3 satır olmasıydı — 60 satırlık gürültülü bir hata
olsaydı `tail -60` onu gösterirdi ve ben yine `exit 0`ı okurdum.

⇒ **KURAL: bir deploy/kapı/test komutu ASLA boruya sokulmaz.** `| tail`, `| head`,
`| grep` bir *kolaylık* değil bir **KANIT İMHASIDIR**: kabuk, boru hattının çıkış
kodu olarak **son halkayı** verir. Çıktı uzunsa dosyaya yazılır ve ayrıca okunur.
*(Bu, yukarıdaki `${PIPESTATUS[0]}` vakasının kardeşi — aynı mekanizma, bu kez
aracın değil BENİM elimden.)*

**Aynı turda ikinci vakum, farklı organ: "meşgul" ≠ "ilerliyor".**
Test kapısı deploy'u reddetti: *"2 jest süreci ZATEN koşuyor"*. Ölçüm:
`ELAPSED 02:12:45` · **%0.0 CPU** · uykuda. Tam süit ~5-10 dk sürer ⇒ o süreçler
koşmuyordu, **kilitlenmişti**. Kapının gördüğü şey doğruydu (süreç VAR), çıkardığı
sonuç yanlıştı (iş İLERLİYOR). ⇒ **Bir sürecin varlığı, çalıştığının kanıtı
değildir; yaşını ve CPU'sunu sor.**

**2026-08-30 — ŞEMA BÜTÜN GERÇEK DEĞİLDİR (ve "drift yok" onu gizledi).**
M-2 squash'ında taban `prisma migrate diff --from-schema-datamodel` ile
üretildi. Kanıtım şuydu: boş DB'de `migrate deploy` → 143 tablo · şema↔DB
farkı **YOK**. Doğruydu — ve **yetersizdi**.

`migrate diff` SQL'i **ŞEMADAN** türetir. **Kısmi (WHERE'li) unique index
şemada ifade EDİLEMEZ** ⇒ üretilen tabanda yoktu. Yani sıfırdan kurulan bir
veritabanı **iki canlı para korumasından yoksun** doğuyordu
(`ActiveMission_mission_tek_acik_pozisyon` = çift pozisyon ·
`Refund_purchase_tek_yururlukte` = çift iade).

🪞 **Eksiği ben görmedim, TAM SÜİT KAPISI gördü** — iki test kırmızıya döndü
ve tam olarak o iki index'i işaret etti. *"Drift yok" iddiası ŞEMAYA GÖRE
doğruydu; ölçtüğü şey sorulan şey değildi.*

⚠ **Ve ilk taramam da vakumdu:** `grep 'CREATE UNIQUE INDEX.*WHERE'` **0**
döndürdü — çünkü `WHERE` alt satırdaydı. Sıfır çıkması bir temizlik değil bir
**körlüktü**, ve tam da bu dosyanın anlattığı şekle sahipti. Doğrusu: yorumları
at, **noktalı virgülle İFADELERE böl**, sonra ara.

**Kural (genelleştirilebilir):** bir artefaktı bir MODELDEN üretiyorsan, o
modelin **ifade edemediği** her şey sessizce düşer. Sor: *bu üreticinin
göremediği ne var?* — ve cevabı **üretilen şeyle değil, KAYNAĞIN TAMAMIYLA**
karşılaştır. (Kapı: `tests/ops/kurulum-tabani.test.ts` → arşivdeki her
şemadışı artefakt tabanda da bulunmalı; mutasyonla kanıtlı.)

**2026-08-30 — NÖBETİN KENDİSİNDE İKİ VAKUM, ikisini de MUTASYON buldu.**
T10 bekçi satırı için yazdığım kapı M0'da 6/6 yeşildi. Mutasyonlar iki
körlük çıkardı — ikisi de "yeşil ama hiçbir şey ölçmüyor" sınıfı:

**① SIRALAMA İDDİASI, SIRALANAN ŞEY YOKKEN DE YEŞİL.**
```ts
expect(z.indexOf(SINYAL)).toBeLessThan(z.indexOf('A debt is a debt.'));
```
Satır SÖKÜLÜNCE `indexOf` **−1** döner ve `−1 < n` **DOĞRUDUR**. Yani sıra
testi, sıraladığı şey hiç yokken de geçiyordu. ⇒ **Bir sıralama iddiası,
sıralananların VAR olduğunu ÖNCE kanıtlamalıdır.**

**② DİL KURALI, KAYNAĞA DEĞİL TESTİN KENDİ KOPYASINA bakıyordu.**
Kuralları `const BEKCI = '...'` sabitine uyguluyordum. Kaynaktaki satır
*"Great job! Keep going, you can do it!"* ile değiştirildiğinde iddia **yeşil
kaldı** — sabit değişmemişti. ⇒ **Bir kural, kuralın YAŞADIĞI yerden okunur.**
Düzeltme: metinler kaynaktan `matchAll` ile çıkarıldı, sonra sınandı; ve
çıkarımın kendisi bir vakum testiyle çivilendi (`length >= 7`).

⇒ Ders tek: **M0'ın yeşil olması nöbetin ÇALIŞTIĞINI göstermez.** Bir kapının
ölçtüğü şeyi ancak mutasyon söyler — ve mutasyon bazen kapının kendisini
düzeltir, kodu değil.

---

## 🔴 VAKUM KÖTÜMSER TARAFA DA DÜŞER — VE ORADA **SAHTE KANIT** ÜRETİR
*(2026-08-31, TME tören kapısı)*

Bu dosyanın tüm vakaları *"başarısızlık başarı gibi görünüyor"* şeklindeydi.
Aynı mutasyon turunda **tersi** iki kez oldu ve **daha tehlikeli** çıktı:

| Ne yaptım | Görünen | Gerçek |
|---|---|---|
| `cd <iOS deposu>` sonra `npx jest …` | **`EXIT=1`** | jest **config bulamadı**, tek test bile koşmadı. `cd` Bash aracında **kalıcıdır** |
| `xcodebuild …` sonra `grep -c "error:"` | **`1`** (bir hata) | `xcode-select` CommandLineTools'a bakıyordu; **derleme hiç başlamadı**, o "hata" aracın kendi arıza satırıydı |

🔴 **Neden iyimser vakumdan pahalı:** iyimser vakum *"koruma var"* yalanını
üretir. Kötümser vakum **mutasyon turunun içinde** *"mutasyon kırdı"* yalanını
üretir — yani **zayıf bir nöbet mutasyon-kanıtlı ilan edilir.** İlkinde
koruma eksiktir; ikincisinde koruma eksiktir **ve kanıtlı sanılır.**

**How to apply — mutasyon turunun demir kuralı:**
- **Bir mutasyonun kırdığını, KIRILAN TESTİN ADINI okuyarak doğrula.** Çıkış
  kodu, kırmızı sayısı ya da `grep -c "error:"` **yetmez**; üçü de aracın
  kendi arızasıyla aynı şekle sahiptir.
- **`Tests:` satırı yoksa sonuç `ÖLÇÜLEMEDİ`dir**, "kırıldı" değil. Beklenen
  test adı çıktıda görünmüyorsa tur geçersizdir.
- Mutasyon turunda **`cd` kullanma** — mutlak yol ver. Bash'te çalışma dizini
  çağrılar arasında yaşar ve bir sonraki komutu sessizce başka depoda koşturur.
- Ve bunun kardeşi bir aile: **`toContain` bir SUBSTRING aramasıdır.** Bir
  ad/anahtar eşitliği ölçülüyorsa mutasyon adı UZATIRSA test yeşil kalır
  (`…namingLine` ⊂ `…namingLineX`). Adları **çıkar ve tam eşleştir**
  ([[feedback-mutasyon-yesil-kalirsa]] ②b).

## 🔴 VE SAHTE KIRMIZI DA BİR VAKUMDUR — nöbet ölçtüğü şeye değil, BAŞKA BİR
## KLASÖRÜN TAZELİĞİNE tepki verdi *(2026-08-31)*

`ios_sozlesme_guard` sunucu kaynağını yalnız **ana checkout'un çalışma
ağacından** okuyordu. Ama sunucu işi bir **git worktree**'sinde yürüyor ve
oradan `main`e iniyor; ana checkout `git pull` edilene kadar **bayat** kalır.

Sonuç: alan sunucuda YAZILMIŞ ve `main`e İNMİŞ olduğu hâlde nöbet
*"SÖZLEŞME KIRIK"* dedi ve **doğru bir push'u reddetti**.

⇒ Düzeltme **gevşetme değil KAPSAM**: ana checkout + tüm worktree'ler taranır,
ve gevşemediği mutasyonla kanıtlandı (sunucuda karşılığı olmayan sahte bir
alan hâlâ kırmızı yakıyor).

**Genel kural:** bir nöbet başka bir deponun/klasörün **çalışma ağacını**
okuyorsa, ölçtüğü şey *kod* değil *o klasörün senkronluğudur*. Sor: **bu
kaynağın tek gerçeği nerede** — çalışma ağacında mı, `main`de mi, birden çok
kopyada mı? Kapsamı oraya göre kur.

## 🔴 BİR TEST TÜM SÜİTİ (VE DEPLOY'U) KİLİTLEYEBİLİR — ve şekli "hâlâ koşuyor"
*(2026-08-31, aynı turda İKİ kez)*

Yeni bir test bir SEED dosyasından sabit okuyordu; o dosya `PrismaClient`
import ediyor. Sonuç: test yeşil geçti ama **jest kapanmadı** — açık bir DB
istemcisi tutuyordu.

| Görünen | Gerçek |
|---|---|
| `npx jest <tek dosya>` 600 sn sonra "arka plana alındı" | test 1 sn'de bitmişti, **süreç kapanmıyordu** |
| deploy *"1.5/6 test kapısı"*ta bekliyor | tam süit **%0.0 CPU**'da asılı, **12 dakika** |
| `ps` çıktısında süreç VAR | koşmuyor — yaşı ve CPU'su sorulmadan anlaşılmaz |

🔴 **Ve bedeli sadece zaman değildi: deploy'un test kapısı kilitlendi**, yani
bir prod teslimi benim yazdığım bir test yüzünden durdu. *"Hâlâ koşuyor"* ile
*"asılı"* aynı şekle sahip.

**Aynı tur, ikinci vaka:** bir servisten saf bir formatter import etmek de
aynı şeyi yaptı (servis Prisma + Redis kuyruğu açıyor).

**How to apply:**
- **VERİ ile DAVRANIŞI AYIR.** Bir testin okuduğu sabit/formatter, yan etkisi
  olan bir modülün İÇİNDE yaşamamalı. Saf modüle çıkar (`*.data.ts`,
  `odul-ozeti.ts`); seed/servis onu import etsin, test de.
- **`--forceExit` bir çözüm DEĞİL bir maskedir**: asılı bağlantıyı gizler ve
  bir gün başka bir yerde patlar. Testi `--forceExit`SİZ koştur; kapanmıyorsa
  import zincirinde yan etki var demektir.
- Bir süit "uzun sürüyor" gibi göründüğünde **yaşını ve CPU'sunu sor**
  (`ps -o etime,%cpu`). %0.0 CPU + dakikalar = asılı, koşan değil.

## 🔴 AYNI SÜİTİ FARKLI KOMUTLA KOŞMAK FARKLI SONUÇ VERİR *(2026-08-31)*

Tam süiti turlarca `npx jest --runInBand` ile koştum ve sayıları rapor ettim.
Bir tur **çöktü**: `FATAL ERROR: Reached heap limit — JavaScript heap out of
memory`, ardından native stack dump.

Sebep kodda değildi: **deploy'un kendi kapısı** `npm run test:full` kullanıyor
ve o komut `--max-old-space-size=4096` veriyor. Benim çağrım varsayılan
heap'le koşuyordu.

⇒ İki koşum **aynı süit değildi** — ve ben ikisinin sayılarını aynı ölçü gibi
raporladım. Çökme olmasa fark hiç görünmeyecekti.

**How to apply:** bir kapıyı doğrularken **kapının kendi komutunu** koştur
(`package.json`daki script), elle kurduğun bir yaklaşımı değil. Bayrak farkı
(heap, timeout, reporter, env dosyası) sonucu sessizce değiştirir; en iyi
hâlde sayılar oynar, en kötü hâlde süit çöker ve sen "flaky" dersin.

**2026-09-05 eki — kapıların hepsi geçti, kusur karede çıktı:** ajan çıktısını `.strings`e işleyen kendi defter scriptim `\n`yi `\\n` yaptı; derleme + `strings_doctor` + 140 nöbet hepsi yeşil kaldı, oyuncuya "\n" literali basılacaktı. İlk sim karesi yakaladı. Kural: **kare commit'ten ÖNCE okunur**; kapı zinciri "oyuncu ne görüyor"u ölçmez. Ve mutasyon koşucusunun "KAPI BULUNAMADI"sı mutasyon değil eşleme hatasıdır — kırmızı sayısı düşükse önce koşucu sorgulanır.

- **2026-09-05 (HAT ⑰):** bir ajan tarayıcısı "202 `String(format:)` çağrısının 0'ı uyumsuz" dedi — tipi DEĞİŞKEN ADINDAN tahmin ediyordu (`displayLvl` hiçbir desene uymadı → sessizce geçti); gerçekte 285'i öldüren tam o satırdı (EN kalıbı `%@`←Int). Kural: kusurun sınıfı "çalıştırınca ölür" ise nöbet de ÇALIŞTIRIR (swiftc ile gerçek kalıp + gerçek tipler; düzeltme öncesi exit −11) — metin/isim eşleştirme kanıt değil. Ve `unclean_shutdown.stage` gibi "son X" alanları ölüm YERİ değil son GÜNCELLENME anıdır: alanı kimin ne zaman yazdığı okunmadan manşet kurulmaz (LFA sanılan çöküş Forge'daydı, 18 s sonra).

- **2026-09-15 (HAT ⑱ — ARAÇ VAR, ÇALIŞMIYOR):** `xcodebuild -downloadComponent MetalToolchain` **exit 0** döndü, 838,9 MB indi, `xcrun --find metal` dolu bir yol bastı — üç yeşil işaret. Ama o yoldaki şey Xcode'la gelen **107 KB'lık bir kabuk**tu ve gerçek gölgelendiriciyle çağrıldığında *"cannot execute tool 'metal' due to missing Metal Toolchain"* dedi. Gerçek hata (`DiskArbitration is unavailable` — kurulum disk imajı bağlayamadı) 838 MB'lık ilerleme çıktısının EN SONUNDAYDI ve exit kodu yine 0'dı. Kural: **bir aracın VAR OLMASI ÇALIŞTIĞI anlamına gelmez**; `which`/`--find` bir yol döndürünce soru bitmez. Kanıt, aracın GERÇEK girdiyle ürettiği ÇIKTIDIR (burada `.metal` → `.air` dosyası), varlığı değil. Ve uzun çıktıda exit kodu tek başına okunmaz — son satırlar `tail` ile ayrıca okunur.

- **2026-09-15 (HAT ⑲ — TUZAK ÇAĞRIDA):** `teslim-bekle.sh` 40 denemede başarısız oldu, KIRMIZI bastı, `exit 1` verdi — ama görev bildirimi **exit code 0** dedi, çünkü onu `... | tail -40` ile başlatmıştım ve bir boru hattının çıkış kodu SON komuttan (`tail`) gelir. Çıkış koduna güvenseydim 'bekleyici başarıyla tamamlandı' diye yanlış rapor verecektim; yakalayan şey `rev-list --count` → 15 oldu. Kural: **aracın dürüstlüğü onu ÇAĞIRAN satır kadardır.** Uzun koşan betiği boruya sokma (`> kayit.txt 2>&1` kullan); boru şartsa `set -o pipefail`. Ve betik hükmünü METNE de bassın (`HUKUM: GONDERILEMEDI`) — çıkış kodu yutulur, satır yutulmaz.

- **2026-09-15 (HAT ⑳ — VARLIK TAZELİK DEĞİLDİR):** Kurulum betiği build adımını `xcodebuild … | grep` ile koşuyordu (boru çıkış kodunu yuttu) ve sonra yalnız *".app klasörü VAR mı?"* diye sordu. VARDI — **önceki başarılı build'den kalmaydı.** Betik o bayat .app'i kurmaya çalıştı, cihaz *"imza doğrulanamadı"* dedi. Ekrana düşen SON hata imzaydı; ASIL sebep (derleme düştü) üç satır yukarıda gömülüydü — sona bakan teşhis yanlış sınıfı bulurdu. Kural: **bir ürünün VAR olması, onu ŞİMDİKİ işin ürettiği anlamına gelmez.** Kapı varlığı değil TAZELİĞİ sorar: işin başına bir çıpa koy (`mktemp`), ürün ondan yeni mi (`-nt`). Mutasyonla sınandı (bayat → reddet · taze → geçir) ve aynı gün gerçek bir düşüşte doğrulandı: *"BUILD DÜŞTÜ — kurulum DENENMEDİ."* İkinci ders: bir betiğin başlığında yazan ders (burada 50. satır: "NEDEN BORU YOK") o betiğin HER adımına uygulanmış değildir — bir adımda uygulanıp komşu adımda unutulabilir. Ders dosyada yazılıysa bile adım adım sınanır.

- **2026-09-15 (HAT ㉑ — DESEN SEÇENEK SANILDI):** Sürüklenme denetimi `grep -qF "-name '*.swift' …" dosya` koşuyordu. Desen TİREYLE başladığı için grep onu bir SEÇENEK sandı ve `Invalid argument` verdi; denetim o hatayı "ifade betikte YOK" diye raporladı. Aracın hatası yine bir sonuç gibi göründü (bu sefer yanlış kırmızı). Çare `grep -e` (ya da `--`). **İkinci ders:** denetim düzelince yeşil verdi — ama o yeşil tek başına kanıt değildi, çünkü denetimin KIRMIZI olabildiği hiç görülmemişti (önceki kırmızı hatadan geliyordu). Ayrıca sınandı: ifadeyi içermeyen dosyada çıkış 1, içerende 0. Yalnız yeşil verebilen denetim de vakumdur.
