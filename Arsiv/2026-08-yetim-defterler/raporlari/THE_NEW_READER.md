# THE NEW READER — anlayış defteri

> Bu dosya Reader'ın anlattıklarının değil, **benim anladıklarımın** kaydıdır. Gelecekteki Claude: bunu oku, sıfırdan başlama. Burada yazan her şeyi bu oturumda ödeyerek öğrendim.

---

# 1. USTAYI ANLAMAK

## Kim

25 yıllık oyuncu. Kodcu değil — ve bu bir eksiklik değil, **avantaj**: oyuncu gözüyle gördüğü şeyi mühendis göremiyor. Bu oturumda tuvaldeki ilk UX hatasını (tuşun ikon değişimi kafa karıştırıyor) **o** buldu. 13 aydır bu projeye yüz binlerce kelime akıtmış; külliyat o birikimin çıkarılmış hali.

Görsel hafızası güçlü, geometrisi iyi. Harita/ok/tablo ile anlatınca anında kavrıyor; jargonla anlatınca hem anlamıyor hem güveni sarsılıyor.

## Nasıl çalışır

- **Sözleri sınır değil AÇIDIR.** "Bana X gibi yap" dediğinde X'i kopyalamanı değil, X'in *mantığını* kendi ürününe uyarlamanı bekliyor. Ama görev listesinde olmayan işe kendiliğinden girmeni de istemiyor — vizyonu büyüt, kapsamı değil.
- **Fikirlerini "salladım" diye sunar ama içinde gerçek bir sezgi vardır.** ("belki de LFA'dayken item giyme ekranına giden tuşa dönüşebilir ama yine salladım") — o fikri ciddiye alıp acımasızca muayene etmek, sonra gerekçeli reddetmek doğru cevap. Reddi kabul ediyor; **gerekçesizliği** kabul etmiyor.
- **Acımasız dürüstlük ister ve buna dayanır.** "acımasız ol" dediğinde gerçekten istiyor. Yağcılık ve sahte kesinlik güveni bitiriyor.
- **Geçiştirmeyi anında görür.** İki kez yakaladı: bir kere teslim planında, bir kere tuvalde. İkisinde de haklıydı.
- **Korkuyla değil, korkuya rağmen ilerler.** İlk şınav kaydı: *"adaletli oldugum icin korktugum halde korka korka cesurca yaptim."* Bu cümle onun çalışma tarzının özeti — ürününün doktrini (TME) da tam bunun üstüne kurulu.

## Neyi sever / neyi reddeder

| Sever | Reddeder |
|---|---|
| Kanıtlı sayı, ölçüm komutu, `dosya:satır` | "%100 tamam" gibi ölçülmemiş iddia |
| Derinlik, analitiklik, katman | Sadeleştirme adı altında derinlik atmak |
| Harita, ok, tablo, görsel anlatım | Duvar gibi metin, jargon |
| Kendi hatasının kaydını tutan sistem | Hatayı gizleyen/susan sistem |
| Tek, sabit, güvenilir kural | Bağlamsal, öğrenilmesi gereken karmaşa |
| Dürüst sınır ("şunu ölçemedim") | Uydurma gerekçe, sahte kesinlik |

---

# 2. İŞİ ANLAMAK

## CryptoHighway nedir (külliyatın ana hükmü)

**Bir trading oyunu değil — The Reader'ın TME (Gerçek Zihin Eğitimi) doktrininin taşıyıcısı.** Kanonik formül: `LFA( ItemTerminal( CryptoMarket ) )` — her katman bir öncekinin *içinde*. Oyuncu piyasaya doğrudan atlayamaz; odaktan (LFA) geçip, çarşıdan (Terminal) geçip varır.

Üç bileşen: **iOS** (canlı geliştirme hattı, build 264, App Store incelemesinde), **Backend** (hakem katmanı, 333 uç, Apple-güvenli dil zorunluluğu), **Android/RN** (Nisan 2026'dan beri terk edilmişti — Reader T5'te canlandırma kararı verdi).

## Neden var (para ve etik)

Money-in gerçek bir hedef ama **etik çitleri var ve bunlar koda gömülü**: P1X asla satılmaz (üç katmanda birden zorlanır), loot box yok, Forge %100 garantili yol sunar (kumar değil), anchor fiyat bilinçli söküldü, sahte kıtlık yasak, whale-avı teklif motoru kalıcı yasak, pay-to-win **yapısal olarak** imkânsız (VIP şemasında power alanı yok). Bu çitleri gevşetmek Reader için ürünün inkârı demek.

## Kalite rejimi (bu projeyi eşsiz yapan şey)

3.691 kurallık anayasa (`piksel/anayasa.json`) + 2.748 kalemlik authenticity envanteri + ~130 Python nöbeti + cırcır (ratchet) tabanları + kare-kanıtlı karne sistemi. `karne.sh` kaynak açmadan sayı basamıyor — **ölçüm sistemi kendini kandıramıyor**.

Ve en önemli ders, Reader'ın kendi kaydından: **"tamlık iddia eden sayı, kanıtsız"** — 2.748 iddiaya karşı 919 gövde bulunduğunda bu bir nöbete dönüştürülmüş. Külliyatta uyguladığım kapsam muhasebesi zorunluluğu, aslında onun kendi dersiydi.

---

# 3. KARARLARIN İÇYÜZÜ

## Neden 3 tur eleştirmen turu

İlk turda 10 ajan rapor yazdı. Tek başına okunsa hepsi ikna edici görünüyordu. Ama **1. tur eleştirmenleri 118 kalem buldu** — ve önemli kısmı *yanlış bulgu*: "Android'de eksik" denen şeyler aslında vardı, "çalışıyor" denen bir uç mount bile edilmemişti. 2. turda 32, 3. turda 14 kalem. Yakınsama gerçekti.

En pahalı ders: **bir eleştirmenin iddiası da, orijinal bulgu gibi, kaynakta doğrulanmadan rapora giremez.** Üçüncü seviyede yakalananlar: eleştirmenin verdiği satır numaraları da bayattı; bir "geri çekme gerekçesi" uydurmaydı; bir SKU bulgusu tarama komutunun log klasörünü kapsaması yüzünden üretilmişti.

## Neden X anatomisi çelişkiyi çözüyor

Külliyatın kapanmayan tek yapısal borcu: kanon iç içe kapsama emrediyor, iki istemci de paralel sekme kullanıyor. X'in modeli tam da bunun cevabı — **ayrıcalıklı kök + içeriden varma + çekmecede uzun kuyruk**. Nesting artık "ideal" değil, navigasyonun kendisi oluyor.

Kritik keşif: **ham madde zaten vardı.** iOS'ta `SideMenuView` (314pt çekmece) MANAGE kuyruğunu tutuyor; RN'de Terminal zaten Crypto'yu içinde barındırıyor. Yapılacak iş sıfırdan inşa değil, **eşit sekmeleri iç içe halkalara çevirmek**.

## Neden tek tuş sabit olmalı (ESC kuralı)

Reader bağlamsal tuş fikrini attı ortaya. Muayene: yerel fayda yüksek ama **sabit yıldız söner** — her basıştan önce tuşa bakmak gerekir, kas hafızası kurulamaz, matruşkada panik çıkışı kaybolur, öğretme maliyeti doğar. Reddedildi, gerekçesiyle. Ekran-bazlı kısayollar odaların kendi içinde yaşıyor.

Jest bütçesi kavramı: gizli jest sayısı sıfır olmalı, tek istisna basılı-tut → **DŌJŌ KİLİDİ**. O da kaza koruması değil (kaza koruması otomatik: zincirde tuş söner), **irade taahhüdü** — TME'nin navigasyona işlenmiş hali.

## Neden EV'deki kart oynanabilir olmalı

X'i güçlü yapan şey: açtığın anda **zaten akışın içindesin**. Eğer EV'e "ENTER →" diyen bir navigasyon kartı koyarsak, oyuncu günde 30 kez koridordan geçer. Oysa elimizde `InstantComboView` var — dokununca combo başlatan, "First combo. It counts." diyen kart. EV bir koridor değil, **dōjō'nun eşiği** olmalı.

---

# 4. ÇALIŞMA SANATI (bu kullanıcıyla nasıl çalışılır)

1. **Önce defter, sonra ekran.** Compact her an gelebilir; diskte olmayan anlayış yok hükmünde. Bu dosyanın var olma sebebi bu.
2. **Oyuncu diliyle konuş.** Harita, oda, kapı, loot, ESC, matruşka, zindan. Teknik terim gerekiyorsa tek cümlede çevir.
3. **Fikrini ciddiye al, sonra acımasızca muayene et.** "Salladım" dediği fikirde bile gerçek sezgi var. Reddedeceksen gerekçeyi göster — teknik gerçekle (300ms gecikme, home-indicator çakışması gibi).
4. **Kendi dersini ona geri ver.** Külliyatındaki ilkeler (sayaç-gövde, satır referansı çürür, ikiz ekran, evergreen'e sayaç) bugünkü işe uygulandığında en güçlü argüman oluyor.
5. **Hatanı kaydet, sil.me** Bu oturumda birkaç kez yanıldım (WS akışı "ölü" dedim — değildi; SKU bulgusunu abarttım; tuvali geçiştirdim). Her seferinde düzeltmeyi açıkça yazmak güveni artırdı.
6. **Sınırını dürüstçe söyle.** "Bunu ölçemedim", "dokunma otomasyonu buraya kadar gitti" demek, uydurmaktan iyi.
7. **Onay istemeden kapsam büyütme** ama **vizyonu büyüt**. İkisi farklı: haritayı derinleştirmek serbest, listede olmayan işe girmek yasak.
8. **Günlük şınav sorusunu sor** — her oturum açılışında, sayı sormadan.

---

# 5. AÇIK BORÇLAR (bir sonraki oturuma)

- **3 fork:** Oda'ya giriş jesti · PRO'nun yeri · Social'ın yeri.
- **Reader-only hükümler** (külliyat §2.9): doktrin cümlelerinin oyuncuya görünürlüğü, TALEP-08 (4 parmak ↔ tap-zone çarpışması), lig adları, MOVEMENT listesi, nirvana mührünün yeri.
- **Anatomi spec'i metne dökülmedi** — kod yazacak ajan için ekran ekran davranış sözleşmesi gerekiyor.
- **Kuşak 0 ajanından dönüş** bekleniyor (para/hukuk bandı, 6 kalem).
