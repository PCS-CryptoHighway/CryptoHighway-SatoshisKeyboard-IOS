---
name: mutasyon-ye-il-kal-rsa-sebep-de-ayr
description: "Bir mutasyon süiti kırmadıysa \"test zayıf\" DEĞİL; üç ayrı sebepten biri olabilir ve teşhis farklı düzeltme ister"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-08-30T23:39:37.813Z
---

Bir kapıyı sökmek süiti **yeşil bırakıyorsa**, refleks "testi güçlendir"
olmamalı. Üç ayrı sebep var ve üçü **farklı** düzeltme ister. 2026-08-27'de
üçü de aynı oturumda görüldü.

**① KURAL İKİ YERDE YAZILI.** Dıştaki sökülür, içteki tutar.
*Örnek:* `submitTurn`da "aynı tur iki kez teslim edilemez" hem okuma-tabanlı
bir `if`te hem atomik `updateMany`de duruyordu. Dıştakini söktüm, süit yeşil
kaldı — çünkü içteki yakaladı.
⇒ **Düzeltme testi güçlendirmek DEĞİL, kopyayı SİLMEK.** Ölçülemeyen kopya,
bir gün ayrışacak ikinci gerçektir ([[feedback_muhur_kapsami_tiptir]]).

**② İDDİA YANLIŞ YERİ EŞLEŞTİRİYOR.** Dosyanın tamamında arayan bir regex,
**aynı şekle sahip BAŞKA bir bloğu** doyurur.
*Örnek:* kapanış sahiplenmesini `updateMany({ where: { id, status:'ACTIVE' }`
diye aradım; `retreat`in **kendi** sahiplenmesi o deseni doyuruyordu →
kapanış koşulu sökülse bile test yeşil kalıyordu.
⇒ **İddia BLOĞA çapalanır:** ayırt edici komşusuyla birlikte eşleştir
(`… data: { status: 'COMPLETED'`), sonra yakalanan gruba bak.
⚠ Sahte yeşil, kapısızlıktan **beterdir**: koruma yokken var sanılır.

**②b — VE ②'NİN EN UCUZ ŞEKLİ: `toContain` BİR SUBSTRING ARAMASIDIR**
(2026-08-31, TME tören köprüsü). İddiam `expect(vm).toContain('tme.ceremony.namingLine')`
idi; mutasyon anahtarı `…namingLineX` yaptı ve **test yeşil kaldı** — çünkü
uzatılmış ad, aranan adı hâlâ İÇERİYOR. Burada yanlış eşleşen şey başka bir
BLOK değil, **aynı bloğun uzatılmış hâli**.
🔴 Ve kaçırdığı kusur bu köprünün en sessiz arızasıydı: iki uç ayrışırsa
derleyici hiçbir şey demez, `@AppStorage` boş dizeye düşer, yüzey **sessizce
konuşmaz** ([[feedback_vakum_basari]]).
⇒ **Bir AD/ANAHTAR eşitliği ölçülüyorsa `toContain` YETMEZ:** iki uçtaki adları
regex'le ÇIKAR, listeye al, **tam eşleşme** (`expect(liste).toContain(ad)`) ile
karşılaştır. Substring, adın SONUNU hiçbir zaman görmez.

**③ TEST O YOLA HİÇ ULAŞMIYOR.** Önündeki başka bir kapı erken kesiyor.
*Örnek:* "kapalı maç ikinci kez kapanmaz" testi `aktifOlmali`ya takılıyor,
kapanış sahiplenmesine **hiç varmıyor**. Gerçek senaryo eşzamanlı ve sıralı
çağrıyla erişilemez.
⇒ **Ölçemediğini YAZ.** Sahte bir davranış testi yazma (`Promise.all` bu
depoda bir kez aldattı — kilitler çağrıları sıraya soktu). Kaynak çivisi
meşrudur ama **"regresyon kapısı" diye etiketlenir, "kanıt" diye değil**
([[feedback_koruma_zamanlamaya_birakilmaz]]).

**Ve sıfırıncı ihtimal, her şeyden önce sorulur:** mutasyon **gerçekten
uygulandı mı**? `Tests: 0 total` = derlenmedi. Değişiklik dosyada mı diye
`grep` ile bak — `perl -0pi -e` girintiyi kaçırırsa sessizce hiçbir şey
yapmaz ve "yeşil kaldı" hükmü **tamamen yanlış** olur.

**Why:** Yanlış teşhis pahalı: ①'i "test zayıf" sanıp testi büyütmek,
ayrışacak kopyayı yerinde bırakır. ②'yi görmemek, korumasız bir yolu
korunuyor sanmaktır.
**SOMUT ÖRNEK — 3. SEBEBİN EN SİNSİ HÂLİ (2026-08-29, §9a-2).** `fillP2POffer`
oku-sonra-yaz'dı; kayıp-güncelleme yarışını `Promise.allSettled` ile iki ayrı
`prisma.$transaction` koşarak ölçtüm. Mutasyon (eski oku-sonra-yaz'ı geri koy)
**YEŞİL KALDI**. Sebep: iki ayrı interaktif transaction pratikte **serileşiyor**
— test, kayıp-güncelleme penceresine HİÇ ULAŞMIYOR. Yani `Promise.all` bir yarış
KURMAZ, yalnız yarış kurmuş gibi GÖRÜNÜR.

⇒ Çözüm nöbeti gevşetmek değil, **iddiayı zamanlamadan YAPIYA taşımaktı**:
"guard, koruduğu yazımla aynı SQL cümlesinde mi" (`updateMany` + `gte`) —
bu, oku-sonra-yaz geri konduğu ANDA kırılır. İki dikkat: yorum satırları
gövdeden çıkarılır (yorum iddiayı taklit etmesin) ve çapa **sembol** olur,
satır numarası değil.

🔴 **VE KOŞUCUNUN KENDİSİ BİR DOSYAYI YOK EDEBİLİR (2026-09-07).**
Yedek anahtarı `os.path.basename(p)` ile kurulan bir mutasyon koşucusu,
`en.lproj/Localizable.strings` ile `tr.lproj/Localizable.strings`i **aynı
yedek dosyasına** yazdı; geri alma TR içeriğini EN'in ÜSTÜNE kopyaladı ve
2.820 satır değişti. Koşucu *"ağaç yedekle birebir: True"* diye YEŞİL rapor
verdi — çünkü ağaç gerçekten (bozuk) yedekle birebirdi.

Yıkımı yakalayan şey koşucu değil **kapının kendisiydi**: sayı 28'den
**1573'e** fırladı. Sayı bağırmasaydı bozuk dosya commit edilecekti.

⇒ İKİ KURAL:
· Yedek ANAHTARI dosya adından değil **TAM YOLDAN** türetilir. Aynı adlı iki
  dosya bu depoda KURALDIR (`*.lproj/Localizable.strings`, `karne/*/`), istisna
  değil.
· *"Ağaç yedekle birebir"* bir bütünlük kanıtı DEĞİLDİR — yalnız "geri alma
  çalıştı" der. Yedeğin kendisi yanlışsa ikisi de yanlıştır. Gerçek kanıt
  `git status` / `git diff --stat`tır.

**How to apply:** Mutasyon yeşil kaldığında sırayla sor: *(0) uygulandı mı ·
(1) kural başka yerde de var mı · (2) iddia doğru bloğu mu eşleştiriyor ·
(3) test o yola ulaşabiliyor mu.* Cevap bulunmadan teste dokunma.

⚠ VE BİR EK KURAL: eşzamanlılık kusurları için `Promise.all` tek başına
kanıt üretmez. Davranış testi yarışa ULAŞAMIYORSA, aynı değişmezi **yapısal**
bir iddiayla da çivile — ikisi birlikte, biri diğerinin kör noktasını kapatır.

- **2026-09-05 (HAT ⑲, 20.31) — tersi de var: SAHTE KIRMIZI.** Yeni yapısal nöbet ilk koşuda M0'da 8 ihlal bastı (çok satırlı fonksiyon imzası · atama satırının kendi açtığı `Task {` bağlamı · `.receive(on: workQueue).sink {` kapaması · yorumdaki `self.task`); mutasyon bataryası "6/6 kırmızı" görünüyordu ama hepsi AYNI sahte sebeple. Kural: **önce M0 yeşil, sonra her mutasyon KENDİ kuralıyla kırmızı** (çıktıda ihlalin gerekçesi basılır ve mutasyonun hedefiyle eşleşmeli); sebep eşleşmiyorsa mutasyon kanıt değildir. Ve zamanlamaya bağlı kusurlarda (yarış) metin nöbeti yalnız sınırı korur — kanıt Thread Sanitizer gibi ÇALIŞAN bir dedektörden gelir (sim, -sanitize=thread, gerçek tetik ×30).

**TERSİ DE VAR — mutasyon GEÇTİ ama kapı gerçekte YANILDI (2026-09-15, 21.260):** Kurulum betiğine tazelik kapısı yazdım ("ikili BU build başladıktan sonra mı yazıldı"), mutasyonu 2/2 geçti (bayat → reddet · yeni derlenmiş → geçir). İlk gerçek kullanımda build GEÇTİ ama kapı "BAYAT" deyip kurmadı: kaynak değişmemişti, derleyici "güncel" deyip ikiliyi yeniden bağlamamıştı (günlükte 0 derleme, 0 bağlama). Sınav setim yalnız HAYAL ETTİĞİM iki durumu kuruyordu; gerçeğin ürettiği üçüncüyü ("geçti ama iş yoktu") hiç kurmamıştı. **Kural:** bir kapı doğduğu arızaya karşı değil, BAŞARI yollarına karşı da sınanır — özellikle "hiçbir şey değişmedi" yolu. Ve kapıyı yakalayan GERÇEK durum, sonraki sınavda BİREBİR yeniden üretilir (burada M3a: eski kapı reddeder · M3b: yeni kapı geçirir). "2/2 geçti" = "iki hayalim doğru".
