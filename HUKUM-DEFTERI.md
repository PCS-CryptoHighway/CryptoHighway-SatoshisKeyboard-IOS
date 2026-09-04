# HUKUM-DEFTERI.md — The Reader'ın hükümleri (STÜDYO · anatomi hattı)

> Her hüküm verildiği AN buraya, **Reader'ın kendi cümlesiyle** (parafraz yasak) yazılır:
> tarih · hüküm · teşhis · yapılan. Dipte iki kalıcı liste büyür: **YASAKLAR** ve
> **DOKUNULMAZLAR**. Yeni tura girmeden önce okunur.
>
> **Ana kaynak:** `~/Documents/CryptoHighwayRaporlari/HUKUM-DEFTERI.md` — T1-T12 (T8-T12
> anatominin kurucu hükümleri) + YASAKLAR (12) + DOKUNULMAZLAR (11). Oradaki hükümler burada
> da geçerlidir; **kopyalanmaz, atıf yapılır** (kopya bir gün ayrışır). Sunucu hattının
> defteri `CryptoH1/CryptoHighwayServer/HUKUM-DEFTERI.md` (T1-T14) de geçerlidir.
> Bu dosya yalnız **bu dalda** verilen hükümleri ve ölçümden doğan kuralları tutar.

## Hükümler (yeni üstte)

### 2026-09-04 · 7.20 kararı devredildi
> **Reader:** *"Sen yapabilirsin."*
**Bağlam:** raporum 7.20'yi "iki dokunulmaz çatışıyor (SPEC §2.1 Konum ↔ tap-zone DONUK); ikisini de
koruyan kabuk çözümü var mı önce ölçmek; SKILL seçer, veto senin; çıkmazsa tuval kararı" diye
yazmış, ⑥ için "ilerle dersen" demişti.
**Teşhis:** hüküm — 7.20'nin kararı Claude'a (SKILL + ölçüm) bırakıldı; tuval kararı beklenmez;
Reader'ın veto hakkı saklı. Aynı zamanda 7.20 için go-ahead (anatomi hattının içi). ⑥ F20.1
için "ilerle" beklenmeye devam eder (yeni hat kelime ister).
**Yapılan:** üç aday ölçüldü (pay sayfaya · UIKit kalkan · dikey kardeş); **şerit dikey kardeş** kazandı
(`yuzeyVeSerit`, `73ea1859`): ⑦ yeşil, madalyon aynı yerde, oda dokunulmadı. 8/8 + M3/M4. Kanıt
`fazlar/kanit/7-20-madalyon-tapzone-2026-09-04.txt`.

### 2026-09-04 · hat açılışı
> **Reader:** *"ilerle"* (üç kez: F25 hattı · ② F7.1 anatomi · ③ F0.8 anatomi motoru)
**Teşhis:** "ilerle" = PLAN imlecindeki hattı yürüt; yeni hat kelime ister, hattın içi
durmadan yürür (memory `feedback_ilerle_rule` + `feedback_surekli_calis`; sunucu defteri T13:
Reader'ın kapısı TEK KELİMEDİR).
**Yapılan:** F7.1 29 derle-koş turunda kapandı (üç kök neden), bu motor kuruldu.

### 2026-08-30 · ikinci teslim
> **Reader:** *"yapamamissin. CH Anatomi uygulamasi bosbozuk."*
> Ustanın tarifi (en geç 08-30; `d9095292` ve `ba8d1be9` gövdelerinde birebir): *"içeri giriyorum
> ama hiçbir şey açılmıyor."*
**Teşhis:** doğruydu — kök `.ev` ama yönlendirici `.main`de; her kapı görünmeyen yığına
itiyordu. Kanıt ekran karesiydi; kare "çizildi"yi kanıtlar, "çalışıyor"u kanıtlamaz.
**Yapılan:** `BottomTab.landing` tek kaynak · VİTRİN itilmez geçilir · **gerçek parmak
testi** (`AnatomiUITests`) doğdu; çalışmayan şey "oldu" diye teslim edilmedi (`d9095292`).

### 2026-08-31 · tuval yolu (kayıt: Claude'un commit notu — Reader'ın birebir cümlesi kayıtlı değil)
`564736ab` gövdesi: "USTANIN YOLU: anatomi-tuvali/ içindekiler yapılacak." Bu cümle Claude'un
notudur; Reader'ın tuvali yaptırma emrinin birebir cümlesi kaynaklarda yok. Kaynak olarak
tuvalin kendisi (`anatomi-tuvali/SPEC.md`, 2026-08-29) ve T8-T12 hükümleri alınır.
**Yapılan:** EV tuvale göre yeniden kuruldu; kartın `.fixedSize`ı tüm ekranın dokunuşunu
kesiyordu — ters bisect, tek değişken (`ba8d1be9`, 08-31).

### 2026-08-29 · ilk teslim
> **Reader:** *"ch anatomi diye kurdugun uygulama ... bambaska sacma sapan yokluk icinde bir
> sey ... tek bir bottom navigator tusu uzerinde konustuk 10 saattir daha o tus bile yok."*
**Teşhis:** haklıydı — bundle kimliği tek başına EV ekranına bağlıydı: oyun yok, gezinme yok.
**Yapılan:** CH Anatomi canlı oyunun **tıpatıp aynısı** oldu, tek farkı anatomi; A.2 TEK TUŞ +
A.3 EV KÖKÜ indi (`d37f8c79`).

### Kurucu hükümler (atıf — Raporlar T8-T12, Reader'ın cümleleri orada)
- **T8** *"Anatomiyi iphone daki x com uygulamasi gibi yapacagiz."* → matruşka omurga.
- **T10** *"her sayfada bu tek tusun ise yaradigi sey degisse nasil olur... ama yine
  salladim"* → tek tuş, işlevi SABİT (bağlamsal tuş reddedildi).
- **T11** *"sen ilk yaptigini neden bozdun ... sen kisa kestin bir sey gelistirmeden."* →
  kısa kesme yasak, geliştir.
- **T12** Fork 1 *"1 numarayi deneyelim duruma gore duzeltmeler yapariz"* → kart büyüyerek ODA ·
  Fork 2 *"1 numarayi deneyelim duruma gore duzeltme yapariz"* → PRO Market'in içinde derinlik ·
  sosyal = Order'ı ateşle; tasarım sonrası *"sevdim bunu"*.

---

# YASAKLAR (bir daha denenmez)

Raporlar YASAKLAR 1-12 burada da geçerlidir (özellikle **6** bağlamsal tek tuş · **7**
çift-tık / alt-orta kaydırma · **8** landing'i dashboard'laştırmak · **9** mühürlü kararı
"kusur" saymak). Bu dalda ölçümden doğanlar (**Reader hükmü değil, ölçüm kuralı**):

13. **Kabuk şeridinin gövdesinde `normalize*` çağırmak** — gövde içinde UIKit
    `safeAreaInsets` okuması şeridi bir daha güncellemiyor (2026-09-04, 21 tur).
14. **Şeridi `.id(yüzey)` ile yeniden kurmak** — madalyon bir kare yok olup dokunuşu
    altındakine kaçırıyor (⑦, E5/FINAL-1).
15. **Sekme çubuğunu görünür bırakmak** (`.toolbar(.visible, for: .tabBar)`) — `d9095292`
    bisect kalıntısıydı; madalyonun dokunuşunu çalıyordu.
16. **Harness'ten `-uiProbe kabuk` / tohumu silmek** — test bir sim'in kalıcı oturumuna
    yaslanır, taze sim'de kör düşer (297fce8a'da silinmişti).
17. **"Kabuk sağır / kök neden bulunamadı" cümlesini kanıtsız yazmak** — dört gün üç kusuru
    örttü. Önce iz koy: tuş handler'a ulaşıyor mu?
18. **Ekran karesini "çalışıyor" kanıtı saymak** — iki teslim (08-29, 08-30) bundan düştü.

# DOKUNULMAZLAR (sonraki hiçbir değişiklik bozamaz)

Raporlar DOKUNULMAZLAR 1-11 burada da geçerlidir (matruşka omurga · ESC kuralı · EV
kompozisyonu · çekmece avatardan · VİTRİN yaşar · tasarım dili · kart büyüyerek · PRO derinlik).
Bu dalda eklenenler:

12. **Oda gövdeleri bit-for-bit** — `LFAPlayView` · `NewTerminalView` · `CryptoView`; matruşka
    onların ÜSTÜNE takılan ince şerittir (`HalkaBar`, `halkaBariyle`).
13. **LFA mekaniği DONUK · tap-zone'a yeni gesture ASLA** (global yasak). ODA'nın dokunuş yüzeyi
    `MultiTouchTapView` (`LFAPlayView:490`, tam ekran, `ignoresSafeArea`); TAP/ULTI/ONE SwiftUI
    `Button`. 7.20: kabuğun alt payı sayfaya ulaşmadığı için tuş satırı madalyonun altına iniyor —
    oda gövdesi değişmez, pay kabuk tarafından verilir.
14. **Gerçek parmak testi** (`AnatomiUITests` 7 test + `PozitifKontrol`) her anatomi kalemi
    için kapı; kalan kırmızı `XCTExpectFailure` + indeks kalemiyle **adıyla** kalır.
15. **Şerit yüzeyin DİKEY KARDEŞİDİR** (`yuzeyVeSerit`: `VStack{ YuzeyKabi; AltSerit }`), `safeAreaInset`
    ya da overlay DEĞİL: sayfanın çerçevesi şeridin üstünde biter; `ignoresSafeArea` bile o çerçeveyi
    aşamaz (7.20, ölçüldü E26/E30/E31/E32).
16. **Girişsiz kabuk + tohum** (`-uiProbe kabuk -seedProbeDefaults -noPushPrompt
    -noAutoDailyReturn`) harness'in temelidir.
