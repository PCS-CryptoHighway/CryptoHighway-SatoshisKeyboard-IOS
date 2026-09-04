# THE_NEW_READER.md — anlayış defteri (STÜDYO · anatomi hattı)

> Bu dosya Reader'ın anlattıklarının değil, **Claude'un anladıklarının** kaydıdır. Ustayı
> anlamanın tamamı sunucu hattının `THE_NEW_READER.md`sinde (Kim · Nasıl çalışır · Neyi
> sever/reddeder · Projenin ruhu · Zincir · Para); burada **yalnız bu stüdyoya özgü** olan
> yazılır. İlk yazım 2026-09-04, F7.1'i 29 derle-koş turunda kapatan oturumdan.

## 1 · Neden anatomi var

Reader'ın külliyatının kapanmayan tek yapısal çelişkisi: tez `LFA(ItemTerminal(CryptoMarket))`
— odak **içeriden** kazanılır, ekonomide test edilir — ama uygulama üç sekmeyle oyuncuyu
mağazanın ortasına indiriyordu (varsayılan iniş Terminal'di). T8 bunu çözdü: *"iphone daki x
com uygulamasi gibi"* — **tek kök + içeriden varma**. EV eşiktir; ODA (LFA) ilk halka;
TERMINAL ODA'nın içinden; MARKET yalnız Terminal'den. Sekme yok, **tek tuş** var. 5-buton
denemesi Reader'ın kendi kararıyla askıda (plan `continue-nifty-pnueli.md` TALEP-50: *"yeniden
açılırsa Reader açıkça söyler"*); anatomi onun yerine geçer.

**Bu hat harcamadır** ve Reader bunu bilir: gelir, anatomi canlıya inince (F7.18) ve oyuncu
eşikten içeri yürüyünce gelir. Ama "sahtelik churn'dür" — mağazanın ortasına inen oyuncu
odak kazanmadan bedeli hisseder; o yüzden ilk dalgada.

## 2 · Kararların içyüzü (her biri neden böyle)

- **EV kök, iniş `.landing` (= EV).** İki kez kırıldı: yönlendirici `.main`de (08-30), sonra
  `.activity`de (08-31, bisect kalıntısı). Ders: **iniş tek kaynaktan doğar** — `BottomTab.
  landing`; kökte gölge kopya (`@State selectedTab`) üçüncü kırılmaydı (08-31 WIP → 09-04).
- **Tek tuş sabit yıldızdır.** T10: bağlamsal tuş yerel fayda verir, kas hafızasını söndürür.
  Madalyonun altında etiket zorunlu — ilk oyuncu testinde ikon yanılttı.
- **VİTRİN itilmez, geçilir.** Kök yanına ikinci `ActivityView` doğurmak `AmbientBreath`
  assert'iyle çöküyordu (gerçek telefonda). Yapısal imkânsızlık > savunmacı kod.
- **Madalyon yer kaplar** (`safeAreaInset`, `.overlay` değil). Apple'ın zorunlu işlem
  uyarısı ve "Trade" tuşu madalyonun altına düşüyordu (Guideline 1.4.1 / 3.1.5a) — para ve
  hukuk kusuru. 09-04'te bir kez daha doğrulandı: şerit üst katman olunca sayfa içeriği altına
  uzuyor ve dokunuşu altındaki (çubuk / TAP tuşu) alıyor.
- **Sekme çubuğu çizilmez.** A.2'nin özü; `d9095292` bisect için `.visible` yaptı, "sebep
  değil" diye bıraktı — dört gün teşhis kalıntısı olarak yaşadı ve madalyonun dokunuşunu çaldı.
- **Girişsiz kabuk** (`-uiProbe kabuk`) testin temeli: giriş ekranı ve `DisclaimerModal`in
  arkasında anatomi ölçülemez. Silinince testler bir sim'in kalıcı oturumuna yaslandı.
- **Kart büyüyerek ODA** (T12 Fork 1) ve **PRO derinlik** (Fork 2) — Reader birebir: *"1 numarayi
  deneyelim duruma gore duzeltmeler yapariz"* (SPEC §2.2 bunu "deneyelim, düzeltiriz" diye özetler).
  Kararın kendisi DOKUNULMAZ 11; **ayarlanabilir**, geri alınabilir değil (HUKUM SPEC'i yener).

## 3 · 2026-09-04'ün dersleri — "kabuk sağır" bir cümle değil üç kusurdu

1. **Gözlem ≠ mekanizma.** "Şeritler çıkınca oda tuşları işledi (13→48)" gözlemdi; altında
   üç ayrı kusur vardı (gölge kopya · TabView `Binding(get:set:)` geçişi düşürüyor · şerit
   gövdesinde `normalizeHeight`). Tek cümle üçünü de gizledi.
2. **a11y ≠ hit-test.** "`.accessibilityElement(children: .contain)` sağırlaştırır" iddiası
   EVView'ın 285 satırlık yeniden yazımı (`564736ab`, +100/−185) içinde doğdu; tek değişkenli değildi. Kimlik (`ekranKimligi`)
   1×1 işaretçiyle yayılmadan verilir — o yarısı doğruydu.
3. **Gövde içinde UIKit penceresi okumak.** `Normalize.computeUsableSize` gövde
   değerlendirmesi ortasında `window.safeAreaInsets` okuyor; kök-seviyesi şerit bir daha
   güncellenmiyor. Parametre · `@Binding` · `@EnvironmentObject` · environment anahtarı ·
   `Equatable` · yaprak içi · sabit `.id` — hiçbiri; aynı gövdenin klonu başka yerde
   güncellendi; sabit `6` yazınca uyandı. **SwiftUI'ın neden düşürdüğünü ölçemedim ve
   "anladım" demedim.** Alt bileşenler kendi gövdelerinde `normalize*` kullanıyor ve
   güncelleniyor — kural kök-seviyesi şerit içindir (7.23 nöbeti).
4. **`.id` örtüdür.** Değişken `.id` şeridi güncelledi ama yeniden kurdu; madalyon bir kare
   yok oldu, dokunuş altındaki 'Terminal' sekmesine gitti. "Çalıştı" görünen şey yeni kusurdu.
5. **Alet kendi kararsızlığını "kör" diye raporlar.** PozitifKontrol "ilk dokunulabilir tuş"a
   basıyordu (16→24 · 16→16). Deterministik tuşa bağla.
6. **Perdeler sınıf sınıf gelir.** Giriş · coachmark · "Streak'i koru" · Günlük Dönüş — her biri
   bir testi kör düşürdü. Tohum yeni perdeyi kapsamıyorsa tohum eksiktir; literal anahtar
   yazıyorsan çapraz not zorunlu.
7. **Kalan kırmızı adıyla kalır — ve teşhisi de düzeltilir.** ⑦: madalyon LFA TAP tuşunun
   içinde. İlk teşhisim "dokunuş yüzeyi UIKit (`LFAMultiTouchSurface`), LFA alanı `ignoresSafeArea`"
   idi — ikisi de YANLIŞTI (keşif: yüzey `MultiTouchTapView`, TAP tuşu SwiftUI `Button`, tuş
   satırı safe-area'ya saygılı). Gerçek neden aritmetik: kabuğun alt payı TabView içindeki
   sayfaya ulaşmıyor (TAP altı 882 ≈ 912−34). Ders: "UIKit kazanıyor" bir mekanizma iddiasıydı,
   ölçülmemişti; a11y çerçevelerini toplayıp çıkarmak yeterdi. `XCTExpectFailure` çözülünce
   kendi bağırır.
8. **Sondaj tekniği işe yarar:** köke görünmez klon çocuklar koyup hangisinin güncellendiğini
   izlemek (3 sonda + 3 klon, E11-E13) kusuru `AltSerit`e daralttı; E17-E21 madalyon → padding →
   `normalizeHeight`e indirdi. Ve **dokunuştan hemen önce `app.debugDescription`**
   dökümü, 30 s sonraki ağacın göstermediği (TAP tuşu madalyonun altında) şeyi gösterdi.

Bedel: ~2,5 saat (09:09-11:30), 29 derle-koş turu + 2 mutasyon. Kazanç: 6/7 yeşil + PozitifKontrol,
⑦ belgeli kırmızı (7.20), üç kök neden kodda adıyla, bir yerleşim çatışması ölçülmüş hâliyle defterde. **Bir dahaki ilk tur:** iz koy, tuşun handler'a ulaşıp
ulaşmadığını ölç — yorum okumak değil.

## 4 · Bu stüdyoda nasıl çalışılır

- **Kanıt = gerçek parmak.** `AnatomiUITests` (7) + `PozitifKontrol`. Kare kanıt değildir.
- **Tek değişken, tek tur.** Her hipotez bir derleme-test döngüsü (~4-5 dk). Sondaj klonları
  ve `NSLog` izleri (`simctl … log show`) yorumdan ucuzdur.
- **Perdeyi tohumla kapat**, ürünü değil: `ProbeDefaultsSeed` büyür; ürün akışı değişmez.
- **Odaya dokunma.** Oda gövdesi, LFA mekaniği, tap-zone donuk; kabuk ince şerittir.
- **Reader'ın kapısı TEK KELİMEDİR** ("ilerle"/"baktım" — T13, sunucu HUKUM-DEFTERI). Reader'a bir
  şey göndermeden önce üç soru: ölçebilir miyim · konuşuldu mu · tekrar mı — biri bile evetse
  gönderilmez. Kontrol listesi yok; kapıya giden her kanıt Claude'un ölçümüdür. Reader'ın işi:
  telefonda hissetmek, tuvalde karar, veto.
- **Defter önce:** DURUM (imleç aynası) · HUKUM (hüküm anında, kendi cümlesiyle) · bu dosya
  (anlayış) · CEVAPLAR (cevap kanalı; asıl kanal sunucu deposundaki CEVAPLAR).

## 5 · Açık sorular (ölçülmemiş; hipotez olarak dursun)

- **7.20 KAPANDI:** Reader *"Sen yapabilirsin."* → karar bende. Üç aday, tek değişkenle: pay sayfaya
  (geometri düzeldi, dokunuş düzelmedi) · UIKit kalkan (düzelmedi) · **dikey kardeş** (düzeldi).
  Ders: `safeAreaInset` bir görünümün ÇERÇEVESİNİ kısaltmaz, yalnız güvenli alanını daraltır;
  UIKit hit-test çerçeveye bakar. Sayfayı gerçekten kısaltmak için kardeş olmalı.
- **7.21 pencere:** Terminal `appearOpacity` 0.3 s + ODA giriş töreni 2.4 s; 0.3 s kayıp,
  1 s sınırda, 2 s tamam. Oda gövdesine dokunmadan ölçülebilen: dokunuş öncesi a11y (örten
  öğe yok) — UIKit geçişi/transaction? İz: `UIApplication.isIgnoringInteractionEvents`.
- **SwiftUI güncelleme düşmesi** (madde 3): mekanizma bilinmiyor; kural ölçümden.
