# TABAN FPS OKUMASI — CİHAZ YARISI (KAPI-1)

> GEREK-1883 · GEREK-1877 (taban KAPI, karne KUYRUK) · GEREK-1878 (taban
> alınmadan chrome/hareket dokunuşu land edilemez) · GEREK-1900 (cihazda
> önce/sonra HUD kanıtı olmadan chrome değişikliği land edilemez).
>
> KUSUR NEYDİ: bu dosya bugüne kadar HİÇ doğmamıştı. `karne/` altında 32 dizin
> vardı, `find karne -name 'OLCUM*'` BOŞ dönüyordu; `karne/terminal-sim/KARNE.md`
> SEMBOL `## Cihaz yarısına devredilenler (KAPI-1 açılınca)` madde 1 ölçümü
> cihaz yarısına DEVREDİYOR ve o yarı hiç geri gelmedi. Bu arada iOS deposuna
> 2026-07-23'ten bu yana 479 commit indi — yani "taban alınmadan chrome/hareket
> dokunuşu land edilemez" kuralı 479 kez sessizce çiğnendi. Sessizliğin sebebi
> ölçümün zor olması değil, İHLALİ GÖREN BİR ALET OLMAMASIYDI.
>
> NEDEN BU ÇÖZÜM: dosya BUGÜN doğar, sayıları BOŞ (`OLCULEMEDI`) doğar ve
> `tools/numbers/plan_hijyen_guard.py` onu HER koşumda okur. Böylece eksiklik
> bir daha sessiz kalamaz: nöbet her turda "TABAN BOŞ" diye bağırır. Uydurma
> sayı YAZILMAZ — "ölçemedim" ile "sorun yok" aynı şekle sahip olamaz
> (deponun kayıtlı vakum dersi).

<!-- ⚠ BU BLOK MAKİNE TARAFINDAN OKUNUR.
     Okuyan: tools/numbers/plan_hijyen_guard.py SEMBOL `taban_olcumu_oku`.
     Alan adlarını ve tablo kolon sırasını DEĞİŞTİRME; biçimin tek sahibi
     o ayrıştırıcıdır (ikinci bir sözlük yazılmaz). Sayı yerine `OLCULEMEDI`
     yazmak MEŞRUDUR ve nöbet onu ölçüm SAYMAZ. -->

BUILD: 360
TARIH: 2026-09-10
CIHAZ: iPhone Air (iPhone18,4) · iOS 26.6.1 · tek cihaz
KONFIG: Release
OKUYAN: Reader (HUD açık oyun oturumu, "telefonda fps testi yaptım iyi") + otomatik `perf_sample` (prod salt-okur, 22:40)

## Hüküm

**TABAN ALINDI — VE KAPI-1 İKİ YARISIYLA KIRMIZI.** Sayılar Reader'ın elle
okuduğu HUD değil, HUD açıkken 30 sn'de bir sunucuya düşen `perf_sample`
örnekleridir (`scripts/perf-taban-oku.ts` mantığı, prod'dan salt-okur;
Debug/simülatör örnekleri hükümden DÜŞÜLDÜ: bugün 3 Debug, 0 sim).

| ölçü | build 360 · ana sekme (`tab.main`) · uzun oturum · 69 örnek | kapı |
|---|---|---|
| min fps | **107** (p10 109 · medyan 111) | ≥ 110 → ✗ |
| hitch · en kötü 0,5 sn penceresi | medyan 52,7 ms · p90 66,7 · max 83,5 | (eşik uygulanmaz) |
| hitch · 30 sn ORTALAMASI | **medyan 14,5 ms/s · p90 17,0 · max 19,8** | ≤ 5 ms/s → ✗ |
| açılış ilk 60 sn (`acilis`) | min 48-103 · hitch 135-450 ms | ısınma, tabana KATILMAZ |

Aynı gün build 354/356/359 aynı şekli veriyor (uzun oturum min 105-107,
ORT 13-15 ms/s) — yani kırmızı bir build'in değil, oyunun bugünkü tabanıdır.

**İki gerçek yan yana:** Reader'ın hissi "iyi" (medyan 111 fps, panel
akıcı); sayacın gördüğü, saniyede ~15 ms'lik sürekli küçük takılma ve uzun
oturumda 110'un hemen altına inen taban. Apple'ın kendi ölçeğinde 5 ms/s
"iyi", 10+ "kritik"tir. Göz fark etmez, sayaç fark eder; ikisi de yazılır.

⇒ SONUÇ: GEREK-1878 kilidi ("taban alınmadan chrome/hareket dokunuşu land
edilemez") AÇILDI — taban var. Ama taban kırmızı olduğu için sıra ÖNCE
piksel değiştirmeyen performans işine (BLOK A · `PK-teknik-02`: MainTabView
kökü dört ViewModel'i gözlüyor) gelir; efektler (BLOK B · F21 park efektleri)
"önce/sonra" ile iner ve "sonra" bir sonraki oyun oturumunun otomatik
örnekleridir — Reader'a yeniden okuma yaptırılmaz (T22).

⚠ ETİKET SÖZLÜĞÜ: HUD `ekran` alanı `MainFlowRouter.perfEkranAdi` +
`MainTabView`'ın sekme damgasından gelir — `tab.main` = **Terminal**
(`NewTerminalView`, ana sekme) · `tab.streak`/`tab.lfa` = LFA tarafı · `kok` =
kök yığın (itilen ekran yok) · itilen ekranın adı. Yan menü bir katman, ekran
değil — ayrı satırı yok. Bugünkü örneklerin tamamı Terminal ve kök; LFA
sekmesinden HUD açıkken örnek düşmedi, o satırlar dürüstçe boş. Eski hüküm
("dokuzu OLCULEMEDI, cihaz yok") bu satırla kapanmıştır.

## ÖN KAPI — ALET HAZIR MI? (bugün ölçüldü, İKİSİ DE GEÇTİ)

Ölçüm, aleti ölçmeden başlamaz. Bir kapı kendi kurulumunu ölçemez; bu yüzden
önce ALET sınandı:

| Ölçüm | Komut | Sonuç | Hüküm |
|---|---|---|---|
| HUD hitch okuyabiliyor mu | `grep -c 'hitch' CryptoHighway/Components/Settings/FPSCounterHUD.swift` | **26** | ✅ ≥1 |
| İkinci (bozan) yol kapandı mı | `grep -rn 'FpsCounterOverlay' CryptoHighway/` | **1 isabet** | ✅ CANLI REFERANS 0 |

⚠ İKİNCİ SATIR SINIFLANDIRILDI, HAM SAYILMADI ("ham sayı yanıltır" dersi):
tek isabet `FPSCounterHUD.swift` içindeki bir YORUM cümlesidir
(*"Components/Common/FpsCounterOverlay.swift'ten AYNEN taşındı"*). Gerçek
durum: `CryptoHighway/Components/Common/FpsCounterOverlay.swift` **YOK**,
`FpsDebug` sembolü kodda **YOK**, `View/MainTabView.swift` içinde montaj
**YOK**. Yani PK-teknik-01 kapanmıştır ve GEREK-1883'ün emrettiği
`FpsDebug.on = true` adımı ARTIK GEÇERSİZDİR — o emir ölçüm aletini
MainTabView kökünün reaktif zincirine monte ediyordu, yani ölçtüğü şeyi
bozuyordu (build 212/214'ün "Activity açılmıyor" deseni). Aletin bugünkü
yolu aşağıdaki reçetedir.

## REÇETE — Reader'ın cihaz oturumu

### NE
Üç sahnede taban kare-hızı okuması: **LFA Play · Terminal · Side Navigator**.
Her sahne için **60 sn × 3 tekrar**. Kaydedilen: `min fps` · `hitch ms/s`.

### NİYE SENDE
Fiziksel cihaz gerektirir; otomatikleştirilemez. Telefonun uyanık ve kilidi
açık olması `installd` için atlanamaz bir ön koşuldur.

### ADIM ADIM

1. **Release build kur** — `bash scripts/device-deploy.sh --release`
   (Debug KABUL EDİLMEZ: Debug'ta ölçüm optimize edilmemiş kodu ölçer.)
2. **Low Power Mode KAPALI** olmalı. Açıksa panel 60Hz'e kilitlenir ve
   `min fps ≥ 110` fiziken imkânsız hâle gelir — kırmızı, oyunun değil
   ayarın kırmızısı olur.
3. **Settings → Graphics & Performance** aç:
   · `Frame Rate Limit` = **Native** (60/30 seçiliyse taban anlamsızdır)
   · `Render Scale` = **100%**
   · `FPS Counter` = **AÇIK** (varsayılan KAPALI; opt-in)
4. Sahneye git. Sağ üstte kapsül görünür:
   `<anlık fps> FPS <ms> ms  H <hitch>  min <taban fps>`
5. **SAYACI SIFIRLA — atlanırsa okuma YANLIŞ olur.** `min` kümülatiftir
   (açıldığından beri görülen EN KÖTÜ 0,5 sn penceresi) ve ekran değiştirmekle
   sıfırlanmaz; Settings'ten sahneye yürürken yaşanan geçiş hitch'ini de
   taşır. Sıfırlama: **sahnedeyken uygulamayı arka plana at (Home) ve geri
   dön.** `didEnterBackground → stop()` her şeyi sıfırlar,
   `didBecomeActive → start()` temiz başlatır ve ilk 0,5 sn penceresi
   (ısınma) tabana KATILMAZ.
6. **60 sn oyna** — sahne durgun bırakılmaz; LFA Play'de tap, Terminal'de
   kaydırma, Side Navigator'da aç/kapa. Durgun ekran her zaman 120 yazar ve
   hiçbir şey kanıtlamaz.
7. **İKİ SAYIYI FARKLI OKU:**
   · `min` → 60 sn'nin SONUNDA oku (kümülatif taban).
   · `H` → **ANLIKTIR**, her 0,5 sn'de sıfırlanır. 60 sn boyunca GÖRÜLEN EN
     BÜYÜK değeri kaydet. Sonda okunan H, o anki yarım saniyeyi ölçer —
     seansı değil.
8. 5-7'yi her sahne için **3 kez** tekrarla. Tek okuma kararsızlığı gizler
   (kayıtlı ders: "kararsız test = sinyal").

### DOĞRULAMA
Bir satır ancak `min` VE `H` birlikte yazıldıysa ölçülmüş sayılır. Ölçülemeyen
satıra `OLCULEMEDI` + nedeni yazılır; "sorun yok" YAZILMAZ.

### BANA NE SÖYLE
Doldurulmuş tabloyu + `CIHAZ:` `TARIH:` `OKUYAN:` alanlarını. Bir sahne
kırmızıysa hangi hareket sırasında düştüğünü de söyle — hitch üreten dokunuşu
o cümle bulur.

## ÖLÇÜM TABLOSU

Kapı: **min fps ≥ 110** VE **hitch ≤ 5 ms/s** (kesişim — en kötü yarı hükmü verir).

| # | Sahne | Tekrar | min fps | hitch ms/s | Hüküm |
|---|---|---|---|---|---|
| 1 | Terminal (HUD: tab.main, uzun) | 1 | 110 | 36.6 | KIRMIZI — hitch ORT 16.1 ms/s (16:46:58Z, 4500 pencere) |
| 2 | Terminal (HUD: tab.main, uzun) | 2 | 113 | 51.6 | KIRMIZI — hitch ORT 13.2 ms/s (16:46:28Z) |
| 3 | Terminal (HUD: tab.main, uzun) | 3 | 109 | 49.6 | KIRMIZI — min 109 < 110 · hitch ORT 15.6 ms/s (16:45:58Z) |
| 4 | kök yığın (HUD: kok, orta) | 1 | 107 | 66.7 | KIRMIZI — min 107 · hitch ORT 9.0 ms/s (19:24:16Z) |
| 5 | kök yığın (HUD: kok, orta) | 2 | 102 | 78.1 | KIRMIZI — min 102 · hitch ORT 12.6 ms/s (19:23:46Z) |
| 6 | kök yığın (HUD: kok, orta) | 3 | 105 | 82.7 | KIRMIZI — min 105 · hitch ORT 10.6 ms/s (19:23:16Z) |
| 7 | LFA Play | 1 | OLCULEMEDI | OLCULEMEDI | OLCULEMEDI — bugün HUD açıkken LFA sekmesinde örnek 0 (`tab.streak`/`tab.lfa` yok) |
| 8 | LFA Play | 2 | OLCULEMEDI | OLCULEMEDI | OLCULEMEDI — örnek 0 |
| 9 | LFA Play | 3 | OLCULEMEDI | OLCULEMEDI | OLCULEMEDI — örnek 0; sonraki oturumda kendiliğinden dolar |

`hitch ms/s` sütunu reçetenin 7. adımındaki gibi 30 sn'de GÖRÜLEN EN BÜYÜK
0,5 sn penceresidir (`hitchMsPerSec`); Apple eşiği ORTALAMA içindir ve o
değer Hüküm sütununda (`hitchOrt`). İkisi de kırmızı; sayı okunmadan
"iyi" yazılmadı.

## BU DOSYA BAYATLAYABİLİR

`BUILD:` alanı ölçümün hangi build'de alındığını söyler. Kod ilerlediğinde
taban geride kalır — ve geride kalmış bir taban, "sonra" okumasını anlamsız
kılar. Nöbet bunu her koşumda karşılaştırır ve UYARIR; **BLOKLAMAZ** (bloklayıcı
olsaydı her build bir cihaz oturumu isterdi ve MONEY IN dururdu).

---

## 🔧 ÖLÇÜM YOLU AÇILDI (2026-08-24) — TALEP-05

> Bu dosya iki gündür `OLCULEMEDI` ile duruyordu ve sebebi yazılıydı:
> ölçüm **birinin telefonda HUD'a bakıp sayıyı ELLE YAZMASINA** bağlıydı.
> O adım hiç gelmedi — çünkü *"kural yazılıydı, aleti yoktu."*
>
> **Artık ölçümün kendisini taşıyan bir yol var.** `FpsTracker` zaten
> `minFps` ve `hitchMsPerSec`i hesaplıyordu ama yalnız EKRANA yazıyordu;
> şimdi HUD açıkken ~30 saniyede bir `perf_sample` olayı gönderiyor
> (props: `minFps` · `hitchMsPerSec` · `windows`).
>
> ⚠ Isınma penceresi hariç **60 pencere görülmeden gönderilmez** — kısa bir
> seansın "min"i oyunu değil ALETİ ölçer (ilk layout maliyeti).

### Reader'ın yapacağı TEK şey
Cihazda **Ayarlar → Graphics → FPS sayacı**nı aç ve 1–2 dakika gez.
Başka hiçbir şey yok: sayı yazmak, ekran görüntüsü almak, rapor etmek gerekmez.

### Okuma (bende)
```
npm run perf:taban
```
KAPI-1 ölçütünü uygular: **min fps ≥ 110 VE hitch ≤ 5 ms/s.**

🔴 **Sıfır örnek "performans iyi" DEĞİLDİR** — "kimse HUD'u açmadı" demektir.
İkisi aynı şekle sahip olamaz, o yüzden örnek yokken script `ÖLÇÜLEMEDİ`
der ve exit 1 verir. Aynı sebeple 3'ten az örnek de hüküm vermez: tek bir
30 sn'lik pencere bir cihazın tabanı değildir.

**BUGÜNKÜ DURUM:** `npm run perf:taban` → `EXIT=1 · ÖLÇÜLEMEDİ: hiç
perf_sample yok`. Yol açık, veri henüz yok.

**Ve taban, ölçtüğü kadarını iddia eder:** yalnız HUD açıkken gezilen
ekranları kapsar. Kapsanmayan ekran ölçülmemiştir — "sorun yok" değil.

---

## 🔴 ALET DEĞİŞTİ — 2026-09-11 (build 376) · ESKİ SAYILARLA KIYASLAMAYIN

İki kusur arka arkaya bulundu ve ikincisi kapının NİYE hiç açılmadığını
açıklıyor.

### ① Takılmanın adresi prod'a hiç ulaşmıyordu (17.4)
500 prod örneğinin 9'u adres alanını taşıyordu ve **dokuzunun da değeri
"yok"tu** — yani alan YALNIZ takılma OLMADIĞINDA görünüyordu. Sebep sözlük
kapısıydı (`AuthTelemetry.acceptToken`): paketlenmiş adres `'=' '/' '·'`
taşıdığı için sessizce düşürülüyordu. Artık her yüzey kendi anahtarında
(`hnA`/`hnAms`/`hnAn` · B · C) ve `hitchYuzeySay` "kaç ayrı yüzey" der.

### ② `hitchMsPerSec` bir TAKILMA değil KADANS AÇIĞI ölçüyordu (17.5)
Adres düzelince gelen ilk gerçek örnek ortalama gecikmeyi **3,5 ms** gösterdi
— 120 Hz'de bir karenin bütçesi 8,33 ms. Yani "takılma" sayılanların çoğu bir
kareyi bile geçmiyordu. Cebir canlı veriyle doğrulandı:

| ekran | minFps | formülün beklediği | GERÇEKTEN ÖLÇÜLEN |
|---|---|---|---|
| kok/acilis | 18 | 850 | 852,1 |
| tab.main/uzun | 105 | 125 | 83,5 |

`hitchMsPerSec ≈ (1 − fps/120) × 1000`. Alan bağımsız bir ölçü değil,
**`minFps`in yeniden yazılmış hâliydi**. Sebep: `preferredFrameRateRange`
120 İSTİYOR, `targetTimestamp` o isteğe göre kuruluyor ve 120'nin altındaki
her kare — **tamamen akıcı 60 Hz dahil** — "geç" sayılıyordu.

**Bunun bedeli ölçülebilir:** `hitch ≤ 5 ms/s` kapısı yapısal olarak
geçilemezdi (oyunun sürekli %99,5 oranında 120 Hz vermesi gerekirdi) ve altı
görsel efekt o kapının arkasında park etti. Park, oyunun yavaşlığından değil
**aletin tanımından** kapalıydı.

**Yeni tanım (Apple'ın hitch tanımı):** kaçırılan teslim BİR KAREDEN uzun
olmalı. Kararlı 60 Hz → 0 borç. 55 ms süren bir kare → 38,9 ms borç.
Nöbet: `hitch_olcum_guard` KOŞUL 4 (iki çapa, ikisi de mutasyonla sınandı).

### Ne yapılmalı
· 376 öncesi hiçbir `hitchMsPerSec` değeri yeni eşikle kıyaslanamaz.
· Taban YENİDEN alınır: HUD açık, 376 ile birkaç dakika gezinti.
· `min ≥ 110` yarısı DEĞİŞMEDİ — o zaten fps'i ölçüyordu ve dürüsttü.

⚠ Yeni sayıların düşük çıkması bir performans iyileşmesi DEĞİLDİR. Alet
düzeldi; oyun aynı oyun.

---

## İLK DÜRÜST OKUMA — build 376, 2026-09-11 23:0x

Alet düzeldikten sonra ölçülen ilk pencereler. **Bu bir TABAN DEĞİLDİR** —
bu dosyanın kendi kuralı 3'ten az örneğe hüküm verdirmez ve Release tarafında
elimde **bir** pencere var.

### Release (dbg=0) — n=1, HÜKÜM VERMEZ
| pencere | minFps | hitchORT | hitchMAX | adres |
|---|---|---|---|---|
| tab.main/acilis | 93 | **3,7** | 33,9 | tab.main = 123 ms / 15 takılma |

### Debug (dbg=1) — n=11, yalnız ALETİ doğrular
minFps medyan 94 · **hitchORT medyan 4,6** · hitchMAX 31–59 ·
adres her pencerede `tab.main`, 12–21 takılma / 112–163 ms.

Aynı cihazda 375 (eski alet, tek pencere): hitchORT **121,6** · 925 "takılma".
Aradaki fark bir performans kazancı değil, **aletin düzelmesidir**.

### Kapının iki yarısı artık AYRI yerlerde duruyor
* `hitch ≤ 5 ms/s` — **GEÇİYOR** (Release 3,7 · Debug medyan 4,6). Bu yarı
  eskiden yapısal olarak geçilemezdi; artık gerçek kaçırılmış kareleri sayıyor
  ve sayı eşiğin altında.
* `min ≥ 110` — **GEÇMİYOR** (93). Ve bu, uygulama `tab.main`de BOŞTA
  dururken ölçüldü: ekranda bir şey olmadan kare hızı 120'ye çıkmıyor.

⇒ Park kapısını bugüne kadar tutan şey **hitch yarısıydı ve o yarı yalandı**.
Gerçek engel şimdi adıyla görünür oldu: `tab.main` boştayken bile kare hızı
düşük. Bir sonraki iş bu; adres artık elimizde, tahmin gerekmiyor.

### Ne eksik
Release tarafında tek pencere var çünkü telefon büyük ihtimalle ekranı
kapattı (HUD arka planda DURUR — ölçüm aleti arka planda ölçmez, bu doğru
davranıştır). Gerçek taban, HUD açıkken birkaç dakikalık **oynanmış** bir
seans ister: LFA'da bir zincir, Terminal'de bir gezinti, Profil'de bir
kaydırma, DAY LEDGER'a bir giriş.
