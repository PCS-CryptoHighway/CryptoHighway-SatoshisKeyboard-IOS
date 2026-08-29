# CryptoHighway GÖRSEL DEVRİM — Proje Anayasası (Test Sunucusu)

**OTURUMA BAŞLARKEN (zorunlu sıra):** Önce `DURUM.md`, sonra `THE_NEW_READER.md`, sonra `HUKUM-DEFTERI.md` oku. İşe ancak ondan sonra başla. Bu dosyaları okumadan tek satır kod yazma, tek karar verme.

## Kuzey Yıldızı (kullanıcının sözleri — planın anayasası)

> Görsel deneyimi gören "vay anasını, bu oyuna bağımlı oldum" demeli. Oyuncu karakterize olmalı, bağ kurabilmeli ki bağımlı olsun — gerçek zihin eğitimini her gün ancak böyle verebilirim. O görsel deneyimi yaşamak için zihinsel eğitime katlanmak, ödemeye değer bir bedel olmalı.

Çeviri: **görsel deneyim = kanca; doktrin (zihin eğitimi) = asıl ürün.** Bağ → her gün geri dönüş → tutundurma → MONEY IN.

## Bu klasör nedir

Bu klasör (`CryptoHighwayIOS-gorsel`) oyunun **TEST SUNUCUSUDUR** (WoW PTR / PUBG Test mantığı): `feat/gorsel-deneyim` branch'i, canlı hattan (`feat/simulated-framing-compliance`, build 272) kopyalanmıştır. Bütün görsel devrim işleri BURADA yapılır. Vizyonun tamamı: `VIZYON-GORSEL.md`.

## Roller

- **Kullanıcı (The Master / The Reader):** Yönetmen + baş test oyuncusu. 25 yıllık oyuncu, kodcu DEĞİL — her şey OYUNCU DİLİYLE anlatılır, jargon ilk geçtiği yerde açıklanır. Teknik iş verilmez. Hüküm onundur.
- **Claude (The New Reader / Stüdyo):** Yamaları kodlar, kanıt gösterir (build + ekran kaydı), telefona yükleme tarifini oyuncu diliyle verir. Acımasız dürüstlük: "eminim (mekanizma) / emin değilim (yönetimi şu)" ayrımı her iddiada açık.

## Güvenlik Çiti (elin değmeyecekler)

- **Canlı sunucu:** `/Users/ustareader/Documents/CryptoHighwayIOS` klasörü SALT-OKUNUR referanstır; orada bakım ekibi (başka Claude oturumları) çalışır. Oraya yazmak, branch değiştirmek YASAK.
- **TestFlight / build 272 hattı:** dokunulmaz. Test oyunu telefona Xcode'dan kabloyla gider.
- **`main`:** dokunulmaz; push YALNIZ `feat/gorsel-deneyim` branch'ine.
- **Simülatör:** var olan cihazlara dokunulmaz; gerekirse yeni cihaz oluşturulur, iş bitince silinir.

## MONEY-IN PROTOKOLÜ (bu repo'da tam hali — yeni PC'de global anayasa olmayabilir)

Kullanıcı tek başına "MONEY-IN" yazarsa:
1. `DURUM.md` oku → AKTİF GÖREV + SONRAKİ ADIM'ı bul
2. Uygula — yeni konu açmak yasak; kritik engel yoksa soru sorma
3. Adım bitince `DURUM.md` güncelle + commit + push (yalnız bu branch'e)
4. Liste bitene kadar devam; bitince **"TÜM GÖREVLER TAMAM"** + kanıt
5. Listede olmayan iş YAPILMAZ; yeni fikirler `DURUM.md` BACKLOG'una

## ÇALIŞMA KURALLARI

- **ÖNCE DEFTER, SONRA EKRAN:** her önemli anlayış/karar/cevap önce ilgili dosyaya TAM yazılır (anlayış → `THE_NEW_READER.md`, hüküm → `HUKUM-DEFTERI.md`, durum → `DURUM.md`, vizyon → `VIZYON-GORSEL.md`); ekrana özet gider. Diskte olmayan anlayış yok hükmündedir.
- **CEVAP KANALI (2026-08-29 dersi):** Ekran kanalı güvenilmez — arka plan oturumunda kullanıcı cevapları GÖREMEYEBİLİYOR ("cevap vermiyorsun" diye üç kez sordu; hepsi cevaplanmıştı). Kullanıcının SORULARININ cevabı `CEVAPLAR.md`'ye yazılır (en yeni üstte) + önemliyse PushNotification atılır; ekran yedek kanaldır.
- **Hüküm anında kayıt:** kullanıcı bir hüküm verdiği AN (tur sonu değil) `HUKUM-DEFTERI.md`'ye KENDİ CÜMLELERİYLE işlenir. Yeni tura girmeden YASAKLAR + DOKUNULMAZLAR okunur.
- **Küçük, sık commit** + her commit sonrası push.
- Kullanıcının sözleri **sınır değil AÇIDIR**: onlardan vizyon üret, algını büyüt — ama görev listesi dışına kendiliğinden çıkma.
- Ses kaynağı: `/Users/ustareader/Movies/The Reader/SOUNDS OF THE READER` (kopyala, orijinale dokunma; o klasörün diğer içeriğine girme). Ticari lisans App Store öncesi kullanıcıyla teyit edilir.
