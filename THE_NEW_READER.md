# THE_NEW_READER.md — anlayış defteri (canlı iOS hattı)

> Bu dosya Reader'ın anlattıklarının değil, **Claude'un anladıklarının** kaydıdır.
> Gelecekteki oturum buradan öğrenir. Sunucu hattının defteri daha uzundur
> (`CryptoH1/CryptoHighwayServer/THE_NEW_READER.md`); burası iOS'a özgü olanı taşır.

## 1. Ustayı anlamak

- **25 yıllık oyuncu, kodcu değil.** Her şey oyuncu diliyle: test sunucusu, yama, save point,
  canlı sunucu. Jargon ilk geçtiği yerde tek cümleyle açıklanır; kodcuymuş gibi anlatmak yasak.
- **Acımasız dürüstlük ister ve alır.** *"Sen tüm planları işledin mi?"* sorusunun cevabı
  "HAYIR"sa HAYIR denir. Geçiştirme üç kez "work harder" ile yakalandı; her seferinde
  **bütün bir hat** atlanmıştı (görsel stüdyo · piksel planı · anatomi). Ders: kaynak listesi
  kafadan değil **diskten** türetilir.
- **Sözleri sınır değil AÇIDIR.** "Kırmızı nokta" dediyse sinyal ağının tamamı; "4 parmak"
  dediyse biyolojik tıklamanın tamamı. Bir detay verildiyse o sınıfın tamamı istenmiştir
  (TALEP-39 okuma yasası).
- **Ölçüm eksiltmez.** *"aga sen geliştirmek yerine eksiltmişsin yine"* — bir kalemi "zaten
  inmiş" bulmak fazı küçültmez, **başlangıç noktasını** değiştirir. Kod varlığı deneyim
  kanıtı değildir: `leaderboard.channel.ts` vardı ve oyuncu hâlâ rakip hissetmiyordu.
- **Kanıt görüntüdür.** *"bir daha bana görüntüleri sen vereceksin."* İNMİŞ damgası kare ister.
- **Güveni söz değil mekanizma kazanır.** *"I cant trust this plan, WHY?"* — beş kez
  "eksiksiz" dedik, beşinde yanlış çıktı; altıncıya söz değil script kondu.
- **Soru sevmez.** Yalnız gerçekten onun elinde olan sorulur (Apple hesabı · "ilerle" ·
  fiziksel cihaz · veto). Ekonomi ÖLÇÜM'ün, copy/ton SKILL'in.
- Motto **Authenticity — MONEY IN**: her işin para kapısına bağı söylenir; bağlanmayan iş
  "harcama"dır. Ama MONEY IN bir hedef değil **sıralama ölçütüdür**; asıl amaç Gerçek Zihin Eğitimi.

## 2. İşi anlamak — bu depo neden var

- Oyunun tezi: **LFA(ItemTerminal(CryptoMarket))**. Odak LFA'da kazanılır (tap/combo,
  saniyede 30'a kadar), Terminal'de ekonomiye döner, CryptoMarket'te test edilir —
  *"it is going to hurt more."* Zincir iç içe olmalı; bugün üç halka yan yana sekmede
  (KATMAN 1.A-2 yapısal borç); anatomi hattı (F7 matruşka) bunu kapı olmadan çözüyor.
- **Zorluk gece bekçisidir** (T10): kazanılan şey zorlukla korunur ⇒ zorluk satılamaz,
  sahte olamaz, gizlenemez. Bu yüzden "geri al" satışı, streak dondurma, telafi jetonu yasak
  (T11: pencere bir kez açılır).
- **VAY formülü** (görsel stüdyodan): oyuncunun eylemine dünyanın **anında · okunur · kişisel**
  tepkisi. Pasif/dekoratif/doku vay değildir. Her yeni alt-fazın cümlesi bu üçünü taşımalı.
- Para gerçeği: $10,97 · 12 satın alma · 1 ödemeli abone (EXPIRED) · 44 kullanıcı (tümü
  tanıdık) · MRR ≈ $0. Çarpımın sıfır terimi **kurulum**; onu açan App Store incelemesi
  (272 masada). Bu yüzden inceleme kuyruğuna dokunulmaz, TestFlight düz build atılır.

## 3. Kararların içyüzü (NEDEN)

- **Build 272 incelemede kalır:** 42+ saatlik kuyruk IN_REVIEW'a geçti; takas kuyruğu sıfırlar.
  Fazların çıktısı 1.3'e birikir. Reader mührü.
- **Anatomi 5-butonun yerine geçti:** 5 sekme bir kez çökme üretti (TabView tüm kökleri
  canlı tutar → `LFAStore` gözlemi kalıcı monteli → 30 APS × re-render); Reader geri aldı.
  Tuval (2026-08-29) daha yeni: matruşka EV→ODA→TERMINAL→MARKET→PRO, tek tuş ESC.
- **F7.1 blokaj:** `MainTabView` köküne takılan her katman çiziliyor ama dokunuş almıyor
  (13→48 tek değişkenli kanıt). `.accessibilityElement(children: .contain)` kökte tüm tuşları
  sağırlaştırıyor; çözüm `View.ekranKimligi(_:)` 1×1 saydam işaret.
- **K4 koç havuzu EN-kanonik:** havuz zaten TR/EN ikizli ve rastgele — kusur çeviri
  eksikliği değil KARIŞIKLIK; ikizler silinir.
- **İNMİŞ = kanıt dosyası:** `commit:` tek başına yetmez, çünkü 25.1'in kodu 31 Ağu'da indi
  ve oyuncu hâlâ karesini görmedi. Vakum: 0/0 kapı yeşil sayılmaz, ⚠ basılır.
- **Motor bu oturumda:** iki oturum aynı klasöre yazarsa ikisi de bayat kayıt üretir; Reader
  *"tabiki burası"* dedi.
- **Sim karesi kabul, ama etiketli:** sim davranışı kanıtlar (tek-atış, temizlik, nötr hâl);
  fps/hitch/pil yalnız cihazda. 25.10 bu yüzden `İNMİŞ(sim · cihaz karesi YOK)`.

## 4. Çalışma sanatı — bu ustayla nasıl çalışılır

1. Oturum açılışı: `DURUM.md` → `THE_NEW_READER.md` → `HUKUM-DEFTERI.md` → `PLAN.md` damgası
   (🔴 ise önce damga). "Authenticity - MONEY IN" duyulunca **açılış karnesi** basılır.
2. Her kalem: **ölç** (NEREDEN BAŞLIYORUZ, kanıt dosyasıyla) → kod → nöbet → ≥2 mutasyon →
   `BUILD SUCCEEDED` → `device-deploy.sh` → *"telefona attım, bak"* ⏸ → **"ilerle"** →
   `testflight.sh` düz build → indeks satırı → `damgala.py` → DURUM imleç → commit + push
   (`rev-list --count` ile ÖLÇ; feature dalı, `push origin main` no-op).
3. Ham sayı yanıltır: "N tane" görünce önce sınıflandır (87 ikon ↔ 41 item: 45'i türev).
4. Bayat kayıt bitmemiş işten pahalıdır: dokunmadan önce koda bak; kapanmışsa aynı turda yaz.
5. Tören zamanlaması/spring/ses **aynen**; yeni köprü satırı eklenebilir, tören değişmez.
6. Yeni gesture yok; yeni tasarım dili icat edilmez (RDL + RealizePop + celebration DNA).
7. Rapor kapanış değil aradır; dalgalar arasında durulmaz; durmak yalnız Reader kararı
   ya da fiziksel engelde (telefon kilitli) meşrudur.
8. Cevaplar `CEVAPLAR.md`ye (en yeni üstte); ekran yedek kanaldır.
