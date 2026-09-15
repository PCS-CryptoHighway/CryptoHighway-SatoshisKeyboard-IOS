# DEFTER DÜRÜSTLÜK KARNESİ — 2026-09-10

> **Kaynak:** sekiz denetçi, `defter-hukumleri.jsonl` (464 hüküm) dilim
> dilim; her hükmün `kanit` alanı KODA KARŞI açıldı. Sentez ajanı bütçe
> sınırında düştü; bu karne ham bulgulardan **solo** yazıldı.
> **Kapsam dürüstçe:** 465 hüküm AÇILDI, 89 bulgu RAPORLANDI, 74'ü kusurlu.
> Denetçilere "kusurluları raporla" dendi — 376 hüküm açılıp rapora girmedi.
> Bu yüzden aşağıdaki sayılar bir **örneklem oranı DEĞİLDİR**; deponun kendi
> %34 bayatlık ölçümüyle doğrudan karşılaştırılamaz.

## MANŞET

Defter yalan söylemiyor ama **eskimeyi kaydetmiyor**: kusurlu 74 hükmün
60'ı yazıldığı gün doğruydu ve sonra bayatladı. Kalan 14'ü yazıldığı gün
yanlıştı — ve o 14'ün ikisi bir HAKKI boşluğa park etmişti.

## SAYILAR

| verdi | adet | ne demek |
|---|---|---|
| **BAYAT** | 60 | hüküm doğruydu, kod/durum değişti, hüküm kapanmadı |
| **KANIT_TUTMUYOR** | 12 | kanıt başka bir şeyi gösteriyor (yorum · benzer ad · yanlış kök · dairesel) |
| **FAZLA_IDDIA** | 2 | bir yolu denetleyip tüm yollar hakkında hüküm |
| OLCULEMEDI | 10 | bugün sınanamaz (cihaz/prod gerektirir) |
| DOGRU (raporlanan) | 5 | denetçi özellikle not düştü |

**Ağırlık × verdi** (kusurlu 74):

| ağırlık | BAYAT | KANIT_TUTMUYOR | FAZLA_IDDIA | toplam |
|---|---|---|---|---|
| SESSIZ_KAYIP | — | **2** | — | **2** |
| IDDIA | 10 | 9 | 2 | **21** |
| ALET | 31 | 1 | — | 32 |
| CILA | 15 | — | — | 15 |
| BAG | 4 | — | — | 4 |

Okuma: bayatlığın **46'sı ALET+CİLA** — atölye borcu, oyuncuya değmiyor.
Ama **yazıldığı gün yanlış olan 14'ün 13'ü IDDIA ya da SESSİZ KAYIP** —
tam da defterin en çok güvenilmesi gereken yerinde.

## 🔴 EN TEHLİKELİ BEŞ

1. **`indeks:11.2` — GDPR/e-posta rıza borcu VAR OLMAYAN bir kaleme park
   edilmiş.** Hüküm *"zaten ayrı bir kalemde ve orada açık: `indeks:11.15`"*
   diyor. 11.x satırları 11.14'te bitiyor; 11.15 ne indekste ne defterde.
   Risk hükmün kendi içinde yazılıydı: *"yanlış toplanmış liste pratikte
   YAKILMIŞTIR."* Prod: 3 kayıt, rıza metni 0.
   **Kapandı:** borç gerçek adrese taşındı (`motor:eposta-riza-ve-gdpr-borcu`,
   ACIK; önce ÖLÇÜM, karar READER-EL).

2. **`pk:PK-teknik-15` — "programatik yapılamaz" diye Reader'a reçete
   devretmiş; hat İKİ tarafta da canlı.** `FPSCounterHUD` `perf_sample`
   gönderiyor, `perf-taban-oku.ts` okuyor, depo kendi kararını 08-24'te yazmış:
   *"Reader'ın yapacağı TEK şey FPS sayacını açıp 1-2 dakika gezmek."*
   Kayıtlı *"Reader'a kontrol listesi YASAK"* kuralının ihlali.
   **Sonucu:** UI/UX planının A adımı bu; taban alınmadığı için 20 içerik
   üretiminin 20'sinde efekt park.

3. **`indeks:3.0` — aynı gün iki uzlaşmaz tanım, YAPILDI dar olanla
   vurulmuş.** Satır 140 "dokuz kaleme bağlı, hepsi terminal olmadan
   kapanmaz"; satır 257 beş parçaya indirgeyip TAM KAPANDI. Damga anında
   dokuzun ÜÇÜ açıktı. (Bugün dokuzu da terminal — iddia SONRADAN doğru oldu.)

4. **`pk:PK-compliance-30` — yokluk iddiası YANLIŞ DEPODA ölçülmüş.** "Yok"
   denen üç ASC betiği sunucuda MEVCUT ve hükümden önce eklenmiş; kanıttaki
   `find` çıktısı iOS deposunun. Defter aynı gün kendi kendine yakalamış
   (satır 15: *"ölçümü yanlış depodan yaptım"*) ama kusurlu satır duruyor.
   **Aynı gün ikizi çıktı:** iOS `olay_taksonomi_guard` sunucuyu üç ay eski
   ANA CHECKOUT'tan okuyordu — kök artık çözülüyor ve raporlanıyor.

5. **`indeks:17.1` — kanıt DAİRESEL.** Tek kanıtı indeksin kendi satırı;
   iddianın tekrarı. Park etiketle gerekçelendirilmiş, ölçümle değil.

## DESEN — kusurlu hükümlerin ortak şekli

- **Kanıt sütunu DOLU ama YANLIŞ ŞEYİ gösteriyor:** yorum satırı · benzer adlı
  sembol · flag arkasında ölü · yanlış kök · indeksin kendi satırı. Dolu alan
  doğru değer değildir — defterin kendisinde.
- **Park açılınca hüküm kapanmıyor.** Bugün ölçüldü: dünkü ÜÇ park hükmüm
  (`motor:telefon-parkta-2026-09-09` · `motor:ios-push-telefon-borcu-2026-09-09` ·
  `motor:store-buy-bid-miras-kirmizi`) bugün BAYAT — parkı açtım, hükmü
  kapatmadım. Kural: **park açılan gün hüküm kapanır**, aynı commit'te.
- **Bir yolu denetleyip tüm yollar hakkında hüküm** (nakit rayı · 3.0 · 26.30).
  Kapının bir yerde durması ikizinde durduğu anlamına gelmez.
- **Sayı kanıtı bayatlıyor** (C8 119→108, altin_yasasi çapa sayıları, cron
  job id). Sayı kanıt değil ANLIK ÖLÇÜMDÜR; hüküm sayıyı değil ÖLÇME
  KOMUTUNU çapalamalı.

## HASAT — KISMEN kümeleri (bütçe sınırında yarım)

| küme | durum | ne oldu |
|---|---|---|
| cuzdan-havuz (SESSİZ KAYIP) | KISMEN | alt kusur (iki şerit toplamı ≠ bakiye) kapalı; çürütücü kalan yarıyı adlandırdı |
| sezon-otobani (SESSİZ KAYIP) | KISMEN | günlük kota sabiti iOS'tan sunucuya; çürütme 0/3 KOŞMADI |
| envanter-sicil (IDDIA) | BAYAT | zaten yapılmış — `useritem-koken-kapilari` nöbeti var |
| siralama-tahtasi (IDDIA) | KAPANDI → **Y3 VAKUMDU** | 12 tahtanın 10'u olmayan ödül vaat ediyordu; nöbetin Y3'ü Y4'ün nil'iyle tatmin oluyordu — bugün kapatıldı, MX1 kanıtlı |
| dojo-kata-clash (BAG) | — | üretim ajanı bütçede düştü |
| sosyal-tarikat (BAG) | — | üretim ajanı bütçede düştü |

## KAPSAM SINIRI — ne DENETLENMEDİ

- 376 hüküm açıldı, rapora girmedi (denetçi yalnız kusurluyu yazdı).
- Sentez ajanı koşmadı; bu karne solo yazıldı ve ham bulgular iş çıktısında.
- OLCULEMEDI 10: cihaz/prod gerektiren hükümler — Reader tabanı alınca ikisi
  açılır.

## SIRADAKİ ÜÇ İŞ

1. **Park-açılış disiplini** — `defter_kapisi.py`ye yasa: PARK-* bir hükmün
   `kanit`inde anılan koşul (build, push, cihaz) bugün TUTMUYORSA hüküm BAYAT
   ve kapı sarı. Üç bayat park hükmüm bunun ilk kanıtı.
2. **Sayı çapası yerine komut çapası** — hükümlerde `C8 119` gibi anlık
   sayılar yerine `strings_doctor --strict` gibi ÖLÇME KOMUTU yazılır; sayı
   parantezde, tarihli.
3. **12 KANIT_TUTMUYOR'un kalanı** — 5'i bu turda ele alındı (11.2 · teknik-15
   · 3.0 · compliance-30 · 17.1); kalan 7 (26.30 · compliance-08 · 8.1 · 3.6 ·
   guvenlik-11 · 6.19 · mukerrer-altfaz) bir sonraki demette, her biri kendi
   ölçümüyle.

## BİR CÜMLELİK DERS

Defterin en tehlikeli satırı yanlış olan değil, **doğruyken bayatlayan ve
kapanmayan** satırdır — çünkü o satır kuyruğa bir daha girmez.
