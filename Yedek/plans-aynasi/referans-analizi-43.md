# REFERANS ANALİZİ — 43 EKRAN GÖRÜNTÜSÜ

> **Amaç (The Reader, 2026-08-11):** "Bu fotoğraflardan hem hangi tuşun nerede olduğunu
> analiz edeceksin hem de bizde eksik olan features'ları tespit edeceksin ki sonradan
> authenticity içerisinde bizim planlara bağlı kalarak bu eksik features ve yanlış arayüz
> kullanıcı deneyimlerini, tuş yerlerini vs dönüştüreceksin."
>
> **Yöntem:** kopyalama değil — motorun kuralı (`strategic-marketing` §6 tersine mühendislik):
> **önce envanter, sonra analiz**; taktiği değil **İLKEYİ** çıkar; sonra çeviri testi
> (bu ilke bizim talep/sofistikasyon/hacmimize çevrilebiliyor mu).
> Her öğe dört kutuya oturur: **öğe → tetikleyici → zihinsel adım → eşik hareketi**.
>
> **Kaynak:** "Self Improvement (HQ)" — topluluk/kampüs uygulaması (chess-rank + coin +
> power-up ekonomisi). Bizim türümüz değil; **kimlik ve statü ekonomisi** açısından emsal.
>
> **Bağlayıcı:** `~/.claude/plans/continue-nifty-pnueli.md` (AUTHENTICITY / True Power Chain),
> `docs/satis-katalogu-2026-08-10.md`, memory demir kuralları. Hiçbir dönüşüm bu üçünü ihlal edemez.

---

## PARTİ 1 — görüntü 1-5

### G1 · "YOU HAVE THE HIGHEST RANK" — rütbe/güç modalı

**ARAYÜZ ANATOMİSİ**
| Konum | Öğe | Not |
|---|---|---|
| Üst-sol | Başlık `YOU HAVE THE HIGHEST RANK` | büyük, kalın, tek satır; ünvan değil DURUM bildiriyor |
| Üst-sağ | Kapat `✕` | **kare** buton, koyu dolgu, köşeleri yumuşak — sheet başlığıyla aynı hizada |
| Gövde ⬆ | `YOUR CHESS RANK` kartı | arka planda **satranç tahtası deseni** (kimlik dokusu, dekor değil) |
| ↳ | `♔ Diamond King` | ikon + isim; rütbenin **adı var** |
| Gövde ⬇ | `YOUR POWER LEVEL +192%` + 3 perk ikonu | tek satırda: yüzde **ve** hangi perklerden geldiği |
| ↳ sol | `Level 23 → Level 24` | mevcut→sonraki, **ok** ile |
| ↳ sağ | `2,769 / 2,948 Points` | sağa yaslı, monospace hissi |
| ↳ | İlerleme çubuğu | kırmızı→turuncu→sarı **gradyan**, dolum ~%94 |
| Alt | `YOUR PERKS:` + 4 satır | her satır: **solda gradyan blok içinde satranç taşı ikonu** · ad · sağda `›` |
| Son satır | `CREATE A CLAN - COMING SOON!` | `⌄` ile **açılır**, altında gerekçe metni |

**MEKANİZMA (ilke)**
1. **Tek ekranda üç katman**: kim olduğun (rütbe) · ne kadar güçlü olduğun (%) · sıradaki eşik (level + puan).
2. **Yüzdenin kaynağı görünür** — `+192%` yanındaki üç ikon, o yüzdeyi hangi perklerin
   ürettiğini söylüyor. Sayı **iddia değil toplam**.
3. **Perk listesi = gelecek vaadi + mevcut envanter** aynı listede; kilitli olan
   ayrı bir yere sürülmemiş, **aynı sırada** duruyor ve açılınca kendini anlatıyor.
4. Satranç metaforu **tutarlı**: rütbe adı, taş ikonları, tahta dokusu — tek dünya.

**BİZDE NE VAR / NE YOK**
- ✅ VAR: `signalLevel` 1-4 + streak eşikleri (316/640), VIP tier, tier badge T1-T7.
- ❌ YOK: **tek ekranda "kim olduğun + gücün + sıradaki eşik"** birleşimi. Bizde streak
  hub'ı, VIP ekranı, profil ayrı ayrı; **birleşik güç kimliği yok**.
- ❌ YOK: **gücün kaynağının görünür dökümü** (`+192%` → hangi perk kaç puan).
  Bizde `signalLevel` var ama **hiçbir şeye dokunmuyor** (kod doğrulandı) — yani
  bizim "level"ımız onların "power level"ının içi boş hâli.
- ❌ YOK: perk listesinin **kilitli+açık birlikte** gösterimi; bizde kilitli sistem
  çoğu yerde tamamen görünmez (dark-launch).

**AUTHENTICITY SÜZGECİ — dönüştürürken**
- `+192%` bizde **uydurma olamaz**: her puanın kod kaynağı olmalı (fiyat/çapa uydurma yasağı).
- `COMING SOON` **yasak** — bizde karşılığı `Sealed.` / `Mühürlü.` (karanlık vaat yasağı).
- Rütbe adı satılamaz olmalı; satılan bir şey rütbe adı taşıyamaz (FOUNDER≠GENESIS dersi).

---

### G2 · POWER UPS — "Exchange Coins for Power Ups" vitrini

**ARAYÜZ ANATOMİSİ**
| Konum | Öğe | Not |
|---|---|---|
| Üst-sol | `POWER UPS` | küçük, **harf aralıklı** (letterspaced) bölüm etiketi |
| Üst-sağ | `✕` | **daire** buton (G1'de kareydi — tutarsızlık) |
| Hero eyebrow | `MEMBER REWARDS EXCHANGE` | altın, harf aralıklı |
| Hero başlık | **Exchange Coins** (altın) / **for Power Ups** (beyaz) | iki-tonlu tek başlık |
| Alt başlık | "Convert daily effort into status, recognition, and sharper campus tools." | **ne alacağını üç kelimeyle** söylüyor: statü · tanınma · araç |
| Bakiye | `YOUR BALANCE 🪙 6821` | çerçeveli hap, ortalanmış |
| Yardım satırı | "Collect coins by posting wins, completing lessons, logging in, and more." | **nasıl kazanılır** hemen bakiyenin altında |
| Kart | görsel alan + eyebrow + tek cümle vaat | görselde ürünün **sonucu** var (emoji rozetleri), ürünün kendisi değil |
| Kart sağ-üst | `ⓘ` | detay için ayrı kapı — kart yüzeyi temiz kalıyor |

**MEKANİZMA (ilke)**
1. **Bakiye + kazanma yolu yan yana.** "6821 coin'in var" ile "coin şöyle kazanılır"
   arasında hiç mesafe yok → vitrin, kapalı cüzdanı olan oyuncuyu dışlamıyor.
2. **Alt başlık ekonominin sözleşmesi**: *günlük emek → statü/tanınma/araç.* Tek cümlede
   "bu para neyi satın alır" tanımlı.
3. Kart görseli **sonucu** gösteriyor (kullanıcı adının yanındaki emoji), ürünü değil.

**BİZDE NE VAR / NE YOK**
- ✅ VAR: Gold bakiyesi, Gold satın alma, Forge/pazar harcama yerleri.
- ❌ YOK: **"Gold nasıl kazanılır" satırının vitrinde durması.** Bizim mağaza Gold'u
  yalnız SATIYOR; kazanma yolu aynı yüzeyde yazmıyor → "ödemeyen dışarıda" hissi.
- ❌ YOK: **tek cümlelik ekonomi sözleşmesi** ("bu para neyi satın alır").
  Katalog §1'de üç sınıf anayasası var (Ritim/Parkur/Acele) ama **ekranda yazmıyor**.
- ❌ YOK: **ⓘ kapısı deseni** para kartlarında (planın §2b-d L3 codex katmanının tam yeri).

---

### G3-G5 · Power-Up kartlarının satın alma mekaniği

**ARAYÜZ ANATOMİSİ (kart şablonu — üç örnekte de birebir aynı)**
```
┌──────────────────────────────┐
│  [tam genişlik görsel]   ⓘ   │   ← görsel + sağ-üst info
├──────────────────────────────┤
│  BAŞLIK (altın, ortalanmış)  │
│  tek cümle açıklama          │   ← uzunsa "…" ile kırpılıyor (KUSUR)
│  ┌────────────────────────┐  │
│  │ ✓ ♔  (koşul rozeti)    │  │   ← YALNIZ koşullu ürünlerde (G5)
│  └────────────────────────┘  │
│  ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ (koşul barı)│
│  ┌────────────────────────┐  │
│  │ 🪙 550 / 550 coins     │  │   ← bedel hap'ı
│  └────────────────────────┘  │
│  ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬ (bedel barı)│
│  ┌────────────────────────┐  │
│  │        REDEEM          │  │   ← altın gradyan, tam genişlik
│  └────────────────────────┘  │
└──────────────────────────────┘
```

**MEKANİZMA (bu partinin en değerli bulgusu)**
1. **İKİ AYRI KAPI, İKİ AYRI ÇUBUK.** Bir ürün hem **rütbe koşulu** hem **bedel** isteyebilir
   ve ikisi **ayrı ilerleme çubuğuyla** gösterilir. Oyuncu "neden alamıyorum"u tek bakışta
   çözer: eksik olan hangisi, çubuktan belli.
2. **Bedel bir İLERLEME olarak sunulmuş**: `80 / 80 coins` — sahip olduğun/gereken.
   Yetmiyorsa çubuk yarım kalır; bu bir **hedef** hissi verir, bir **duvar** değil.
3. **REDEEM tek eylem** — kart başına bir buton, karar yükü 1.
4. Koşul rozeti (`✓ ♔`) **karşılandığında yeşil tik** alıyor: durum ikonla da kodlanmış.

**KUSURLAR (kopyalanmayacak)**
- Açıklama metinleri **kırpılıyor** ("in ever…", "in The Council, …") — kart, taşımak
  istediği bilgiyi taşıyamıyor. Bizim `ⓘ` + kalıcı etiket katmanımız bunu çözer.
- `✕` butonu G1'de kare, G2-G5'te daire — **tek hareket sözlüğü yok** (bizim RDLMotion
  ve RDL kararımızın tam olarak önlediği şey).
- "COMING SOON" karanlık vaat.

**BİZDE NE VAR / NE YOK**
- ✅ VAR: Forge'da olasılık önizlemesi (benzer "bedel şeffaflığı" ruhu), Highway Pass tier'ları.
- ❌ YOK: **çift-kapı görselleştirmesi** (koşul barı + bedel barı). Bizde bir ürün
  alınamıyorsa oyuncu **neden** alamadığını göremiyor.
- ❌ YOK: **"bedel = ilerleme çubuğu"** sunumu. Bizim Gold fiyatları çıplak sayı;
  "12.500 Gold'un var, 25.000 gerekiyor" görsel yakınlığı yok.
- ❌ YOK: rütbe-kapılı ürün kavramı (bizde VIP perk var ama ürün kapısı olarak kullanılmıyor).
- ❌ YOK: **hizmet sınıfı ürünler** — kullanıcı adına emoji, mesaj hızı, DM hakkı,
  klan kurma. Katalog bu sınıfı "kapasite/hizmet/sosyal" diye tanımlamıştı ve
  çoğunu Kova 2-3'e koymuştu; burada **canlı emsali** görülüyor.

**AUTHENTICITY SÜZGECİ**
- "SPEED UP — bekleme süresini %25 azaltır" bizde **zahmetsizlik ihlali** olurdu.
  Bizim karşılığımız hız değil **kapasite/görünürlük** olmalı.
- Coin ile satın alınan her şey **güç taşımamalı** (kostüm/kozmetik/hizmet), aksi hâlde
  "kazanılmış" ekseni çöker.

---

## PARTİ 1 — ÇIKARILAN İLKELER (dönüşüm hammaddesi)

| # | İlke | Bizdeki karşılığı / boşluk |
|---|---|---|
| P1 | Kimlik + güç + sıradaki eşik **tek ekranda** | YOK — üç ayrı ekrana dağılmış |
| P2 | Gücün **kaynağı görünür** (yüzde → hangi perk) | YOK — üstelik `signalLevel` içi boş |
| P3 | Bakiye ile **kazanma yolu** yan yana | YOK — mağaza yalnız satıyor |
| P4 | Ekonominin **tek cümlelik sözleşmesi** vitrinde | Katalogda var, ekranda yok |
| P5 | **Çift kapı, çift çubuk** (koşul + bedel) | YOK — "neden alamıyorum" cevapsız |
| P6 | Bedel bir **ilerleme** olarak sunulur | YOK — çıplak fiyat |
| P7 | Kilitli içerik **aynı listede**, açılır gerekçeyle | YOK — dark-launch tamamen gizliyor |
| P8 | Kart başına **tek eylem** (REDEEM) | VAR (korunmalı) |
| P9 | `ⓘ` ile derin bilgi, kart yüzeyi temiz | Planda var (§2b-d L3), uygulanmadı |
| P10 | **Hizmet sınıfı ürünler** (isim/mesaj/sosyal) | Katalogda Kova 2-3; canlı emsal doğrulandı |

---

## PARTİ 2-9 — görüntü 6-43

### G6-G11 · Power-Up kartlarının KİLİT ve DETAY durumları

**ÜÇ FARKLI "ALINAMAZ" HÂLİ — üçü görsel olarak AYRIŞTIRILMIŞ (en iyi tasarım kararları)**
| Durum | Görsel imza | Buton |
|---|---|---|
| Alınabilir | görsel net, iki bar dolu | **dolu altın** `REDEEM` |
| Geçici kapalı | görselin üstünde `COMING SOON` hapı | **dolu altın** ama `COMING SOON` yazıyor (tıklanamaz) |
| Kilitli | görsel **karartılmış** + ortada **daire içinde kilit** | **çerçeveli/boş** `COMING SOON` |

Ayrıca kilitli üründe (`CREATE A CLAN`) bedel barı **kısmi**: `6.821 / 10.000` — dolu kısım
altın, kalan gri. Oyuncu ne kadar uzakta olduğunu **görüyor**.

**ⓘ DAVRANIŞI (G8-G11):** ⓘ yeni ekran açmıyor; **aynı kartın üstüne** koyu bir katman
serip **tam metni** gösteriyor, sağ-üstte kendi `✕`'i var. Kart yüzeyi temiz kalıyor,
derin bilgi bir dokunuş ötede. `DIRECT MESSAGES` detayında karşılıklılık şartı bile
yazılı: *"Requires the other user to obtain this Power-up."*

**BİZDE NE YOK**
- ❌ **Üç ayrı "alınamaz" hâlinin görsel ayrımı.** Bizde kilitli/kapalı/yakında ayrımı yok;
  dark-launch her şeyi tek biçimde gizliyor.
- ❌ **Kısmi ilerleme görünürlüğü** ("10.000'in 6.821'indesin").
- ❌ **ⓘ yerinde-katman deseni** — planın §2b-d L3 codex katmanının tam uygulanışı.

**AUTHENTICITY SÜZGECİ — KOPYALANMAYACAK**
- `COMING SOON` üç yerde birden: kart hapı + başlık parantezi + buton metni. Bizde
  **karanlık vaat yasağı** var → karşılığı `Sealed.` / `Mühürlü.` ve **tarih verilmez**.
- `(TEMPORARILY UNAVAILABLE)` başlığa yazılmış — ürün adı hâline gelmiş. Bizde yasak.

---

### G12-G16, G24-G25 · PROFİL — üç sekmeli kimlik ekranı (bu setin EN DEĞERLİ bulgusu)

**ANATOMİ**
```
[banner görsel]                                    ✕ (sağ-üst, daire)
 ⬤avatar(çerçeveli)+rütbe rozeti     kullanıcıadı 🛡⚡   ← ad RENKLİ (rol rengi)
 ─────────────────────────────────────────────────────
 ♔ Diamond King            ▬▬▬▬▬▬▬▬▬▬▬  [🪙 6.82k]   ← rütbe + ilerleme + bakiye TEK SATIR
                    "The Reader | Yusuf İslam Aydın"   ← bio
 ┌──────────┬──────────┬──────────┐
 │   Info   │ Journey  │  Stats   │                    ← ÜÇ SEKME
 └──────────┴──────────┴──────────┘
```

**INFO sekmesi (G24):** Power Level: 23 · `+192%` + 3 rozet · Power Points: 27.936 ·
Login Streak: 14+ days · sonra **çip ızgarası** (Employed · 60+/week · 7x/week ·
AI Automation) · sonra **Roles** açılır menüsü + renkli noktalı rol çipleri.

**JOURNEY sekmesi (G25):** **tarihli günlük** — `08/07/2025 · [kampüs] › 🏆 | victories`
başlıklı kart, altında serbest metin + @mention'lar (rozetleriyle) + **ekli görseller**.
Oyuncunun kendi zafer arşivi, başkasına görünür.

**STATS sekmesi (G12-G16):** dört ölçüm, **her biri farklı grafik diliyle**:
| Ölçüm | Değer | Görselleştirme |
|---|---|---|
| Current login streak | 706 days | **çizgi grafik** (yükselen) |
| Longest login streak | 706 days | çizgi grafik |
| Lessons completed | 1297 | **halka/arc grafik** |
| Messages posted | 231 | **nokta sıraları** |

**MEKANİZMA**
1. **Kimlik üç zamanlı**: Info = ŞU AN kimsin · Journey = NE YAPTIN · Stats = NE KADAR.
   Üçü tek ekranda, sekme ile. Bu, "kazanılmış kimlik"in tam sergisi.
2. **Sayı tek başına bırakılmamış** — her istatistiğin bir görsel biçimi var ve biçimler
   birbirinden farklı, yani ekran tek tip grafik duvarı değil.
3. **Rütbe + ilerleme + bakiye tek satırda** — üç ayrı bilgi, bir bakış.

**BİZDE NE VAR / NE YOK**
- ✅ VAR: `StreakHubView` (EFFORT/LEVEL tile'ları), `IdentityShowcaseCard`,
  `showcase.service.ts`, CHRONICLE kavramı (plan §4), `bestPeakAps`/`longestStreak`/
  `longestChainCount`/`totalExecutions` verileri **zaten kayıtlı**.
- ❌ YOK: **üç sekmeli tek profil ekranı.** Bizde bilgi 3-4 ekrana dağılmış.
- ❌ YOK: **JOURNEY** — tarihli, ekli, başkasına görünür zafer günlüğü. CHRONICLE planda
  var, **kod yok**.
- ❌ YOK: **grafik dili.** Bizim sayılarımız çıplak; çizgi/halka/nokta biçimleri yok.
  (120Hz kuralı: bu grafikler STATİK — repeatForever gerektirmez, bütçeye etkisi sıfır.)
- ❌ YOK: **başkasının profilini görme** — skill koşusu bunu zaten "SEYİRCİ YÜZEYİ"
  eksiği olarak yakalamıştı (`showcase.route.ts`'te `/:userId` YOK). Burada canlı emsali.
- ❌ YOK: kişisel bilgi çipleri (bizde profil boş).

---

### G17, G34 · AYARLAR — 10 satır, TEK çerçeveli grup

**ANATOMİ:** üstte "Welcome, <ad>" kartı (avatar + ad) → `Settings` başlığı →
**tek altın-çerçeveli kart** içinde 10 satır (ikon + etiket + `›`) → dışarıda **kırmızı
çerçeveli `Logout`** → altında `Logout All Devices` (kilit ikonu) → **sürüm satırı**
(`v2.419.4 build 2d83116 web`) → alt sekme çubuğu.

Satırlar: My Account · Notifications · Profile · Connected Devices · My Membership ·
Affiliate Dashboard · Refer a Friend · Advanced · Provide Feedback · What's New.

**MEKANİZMA**
1. **Yıkıcı eylem grubun DIŞINDA** ve kırmızı — kazara dokunma bariyeri görsel.
2. **Sürüm numarası görünür** — destek için, güven işareti.
3. 10 satır tek grupta: bizim skill denetimimiz "12 satır → 4 bölüm" demişti; burada
   gruplama YOK ama satır sayısı 10 ve hepsi aynı sınıf (hesap yönetimi) — yine de
   `What's New` ile `Logout` aynı listede olmamalı.

**BİZDE NE YOK**
- ❌ **Connected Devices** + **Logout All Devices** (güvenlik yüzeyi).
- ❌ **What's New** (sürüm notları — dönen oyuncuya "ne değişti" cevabı; planın
  "geri dönüş ekranı" kovasının tam ortası).
- ❌ **Provide Feedback** (oyuncu sesi kapısı).
- ❌ **Refer a Friend** / **Affiliate** (bizde P2P yok — launch kararı; ama davet
  mekaniği kataloğun Kova-3 "OPEN SEAT hediye" kalemiyle akraba).
- ❌ Sürüm/build satırı.

---

### G18-G20 · MY ACCOUNT — alan-alan düzenlenebilir hesap

**ANATOMİ:** `←` + başlık → **JOIN THE COUNCIL** tanıtım kartı (4 ✓ maddesi + `›`) →
avatar + `@kullanıcıadı` + rozetler + **✏️** + altında **kullanıcı ID'si** (ⓘ ile) →
`Account Information` kartı: her satır **ikon | küçük-caps ETİKET / değer | ✏️**
(USERNAME · EMAIL ADDRESS **(UNVERIFIED)** · PHONE NUMBER *Not Set* · PASSWORD `••••`) →
`Two-factor Authentication` + **yeşil durum bandı** → VIEW RECOVERY CODES /
REMOVE AUTHENTICATOR → dipnot kartı: *"Looking to customize your profile? → Head to your
profile settings."*

**MEKANİZMA**
1. **Durum etiketi değerin YANINDA**: `EMAIL ADDRESS (UNVERIFIED)` — sorunu ayrı bir
   uyarı kutusuna sürmek yerine alanın kendisine yazmış.
2. **Boş alan gizlenmiyor**: `PHONE NUMBER — Not Set` görünür duruyor (ZeroLaw'ın aynısı).
3. **Her alan kendi ✏️'siyle** — tek bir "Düzenle" moduna girmek yok, karar yükü 1.
4. **Çapraz köprü**: hesap ekranı, profil ekranına yönlendiriyor (iki ekran birbirini biliyor).

**BİZDE NE YOK**
- ❌ **2FA** (ve kurtarma kodları).
- ❌ **Alan-alan inline düzenleme** deseni; bizde e-posta/şifre değişimi yüzeyleri dağınık.
- ❌ **Doğrulanmamış e-posta durumunun alanda gösterilmesi** — bizim kayıt hunisi
  bulgularıyla (T0-8) doğrudan akraba.
- ❌ Kullanıcı ID'sinin kopyalanabilir gösterimi (destek için).

---

### G21-G23 · PROFİL DÜZENLEME — kimliğin ayar paneli

**ANATOMİ:** `Custom Status` (metin alanı + Change/Remove) → `Avatar` (dairesel önizleme +
Remove) → `Custom Background` (banner önizleme + Remove) → `BIO (Max 200 characters)`
(çok satırlı) → `Save` → **CHECKLIST RESET SETTINGS** (Timezone · Daily Reset Time ·
"Next reset: ...") → **PERSONAL INFORMATION** (6 alan) → `Preview`.

**🔴 EN KRİTİK BULGU — SIFIRLAMA SAATİ KULLANICININ**
`Timezone: Istanbul (Europe)` · `Daily Reset Time: 03:34` · `Next reset: Aug 11 at 3:34 AM`
Oyuncu **günün ne zaman bittiğini kendi seçiyor** ve sistem **bir sonraki sıfırlamayı
tarih-saat olarak yazıyor**.

**Bizde:** `mission.progress.service.ts` `getToday()` → **`Date.UTC(...)`**. Yani günümüz
**00:00 UTC'de** bitiyor; Türkiye'de saat **03:00**. Gece 01:00'de oynayan bir oyuncu
streak'ini **bir gün ileri** yazıyor sanıyor. Streak bizim en saf kazanılmış eksenimiz ve
**günün ne zaman bittiği ekranda hiçbir yerde yazmıyor.**
→ Bu, streak milestone tasarımının ÖN KOŞULU oldu.

**MEKANİZMA (diğer)**
1. **Preview bölümü** — oyuncu kendi kartını **başkasının göreceği hâliyle** görüyor.
   "Sergileme" hissinin ucuz ve güçlü hâli.
2. Her düzenlenebilir varlığın yanında `Remove` — geri alma her zaman görünür.

**BİZDE NE YOK**
- ❌ **Kullanıcı seçimli gün sıfırlama saati + timezone** (yukarıdaki kritik bulgu).
- ❌ **"Bir sonraki sıfırlama: <tarih saat>"** satırı (quest boş durumunda "00:00 UTC"
  yazmayı planlamıştık — bu ondan daha iyisi: **kişisel** ve **tarihli**).
- ❌ Custom status · custom background · bio.
- ❌ **Preview** (kendi kartını başkasının gözüyle görme).

---

### G26-G33 · ÜYELİK — abonelik yönetiminin tam anatomisi

**G26-27 mevcut plan kartı:** kalkan ikonu + `VETERAN STATUS` hapı + `🔒 Rate Locked While
Subscribed` + "You're on the exclusive CADET Veteran Plan!" + `Your current perks:`
(4 yeşil ✓) + **yükseltme şeridi** ("Up to $360/year with longer commitments!") →
`MEMBERSHIP STATUS`: Active + kayıtlı kart (Visa ···· 0258, Expires 10/34, ✏️).

**G28-29 plan karşılaştırma:** üç kart alt alta —
| Plan | Şerit | Fiyat | Tasarruf | CTA rengi |
|---|---|---|---|---|
| CADET | — | $49,99/ay | — | (mevcut) |
| HERO'S YEAR | yeşil **Recommended** | ~~$49.99~~ **$39.99** | "Save $120.00 vs monthly" | yeşil |
| CHAMPION | mor **Best Value** | ~~$49.99~~ **$34.99** | "Save $360.00 vs monthly" | mor |

**G29-30 tek seferlik ürünler:** "Enhance your experience — Unlock premium content with
one-time purchases. **Get lifetime access**." Sahip olunanlar **yeşil `✓ Owned` hapı**
taşıyor (satın alma butonu yerine).

**G30-31 MEMBERSHIP TOP-UP:** Days / Amount alanları + hızlı butonlar (+7d +30d +3mo +1yr)
+ **sürgü** + canlı özet ("Topping up: 1 month for $46.45") + "Discount: 5% off" +
altın CTA. Yani **süre satın alma** — abonelikten ayrı bir ödeme sınıfı.

**G31-32 BILLING HISTORY + MANAGE:** tarih/açıklama tablosu (2023'e kadar) →
"Your membership renews on August 12, 2026 (**in 2 days**)" → `AUTO RENEW` satırı +
**kırmızı QUIT** → parlayan altın "LIKE YOUR MEMBERSHIP? UPGRADE HERE".

**G33 VANGUARD:** taç + dev gradyan wordmark + `THE FRONTLINE` + **kırmızı diyagonal
"SOLD OUT" damgası** + `$500/mo` + iki özellik kartı (biri kesikli çerçeveli, kilitli) +
turuncu `ASK ABOUT VANGUARD` + altta `● ACTIVE: CADET ($50 monthly)`.

**BİZDE NE VAR / NE YOK**
- ✅ VAR: 4 abonelik kademesi, Apple üzerinden yenileme.
- ❌ YOK: **fatura geçmişi** (Apple'da; bizde uygulama içinde yok — güven kaldıracı).
- ❌ YOK: **"X gün sonra yenilenir" sayacı** — yenileme tarihi ekranda.
- ❌ YOK: **sahip olunan tek-seferlik ürünlerin `✓ Owned` hâli** — skill koşusu bunu
  zaten yakalamıştı (`purchasedProductsID` yazılıyor ama hiçbir view okumuyor).
- ❌ YOK: **mevcut planın perk listesi + yükseltme karşılaştırması** tek ekranda.
- ❌ YOK: kayıtlı ödeme yöntemi görünürlüğü (Apple'da — bizde gerekmiyor).

**AUTHENTICITY SÜZGECİ — BUNLAR KOPYALANMAZ**
- **Üstü çizili çapa fiyat** (`~~$49.99~~ $39.99`) → bizim **fiyat/çapa uydurma yasağımız**.
  Apple'da yıllık plan zaten kendi fiyatını beyan eder; ikinci bir "tasarruf" iddiası
  ancak Apple'ın kendi rakamıyla yazılabilir.
- **`SOLD OUT` + `$500/mo` + `ASK ABOUT VANGUARD`** → sahte kıtlık + uygulama dışı satış.
  İkisi de bizde yasak (ve Apple 3.1.1 ihlali).
- **`Rate Locked While Subscribed`** → "ayrılırsan kaybedersin" korkusu. Bizim
  "it hurts more" ilkemiz **bedeli** anlatır, **kaybı tehdit etmez**.
- **QUIT kırmızı buton** → dürüst; bunu koruyabiliriz (iptalin gizlenmemesi).

---

### G35-G36 · BİLDİRİM AYARLARI — granülerlik

**ANATOMİ:** `Device` bölümü (Push Notifications **ENABLED** yeşil metin · Extra Sound
Effects toggle · In-App Notification Sound toggle) → `Advanced Settings` (**AFK Push**
toggle + iki cümlelik açıklama) → **`Global Settings` | `Campus-Specific` sekmeleri** →
`Reactions` kartı (2 checkbox satırı, ikon+başlık+açıklama+☑) → `Sound` kartı (2 satır) →
en altta **Device ID + Session ID** düz metin.

**MEKANİZMA**
1. **Toggle ≠ checkbox**: cihaz-seviyesi ayarlar toggle, içerik-seviyesi tercihler checkbox.
   İki farklı karar sınıfı, iki farklı kontrol.
2. **Her satırın kendi açıklaması** — "VIP Reaction Notifications: Professors, Captains,
   and elite students" — kimden geldiğini söylüyor.
3. **Global vs bağlam-özel** ayrımı sekmede.
4. **AFK Push**: uygulama açıkken gelen mesajı birkaç dakika okumazsan yine push atar.
   Küçük ama çok akıllı bir tutma mekaniği.

**BİZDE NE YOK**
- ❌ **Bildirim tercih ekranı yok** (bizde push var, ayarı yok). Planın "bildirim zinciri"
  (B-09→B-16) kalemleri bunun yerini tutmuyor — bu bir AYAR yüzeyi.
- ❌ Ses ayrımı (efekt sesi ≠ bildirim sesi) — bizde `EffectsSettings` var ama bildirim yok.
- ❌ Device/Session ID görünürlüğü (destek).

---

### G37-G39 · MESAJLAR & ARKADAŞLAR + alt-sayfa menüsü

**G37-38:** `Messages & Friends` başlığı + `···` menüsü (**All Friends / Outgoing /
Blocked Users**) → arama alanı → `Showing all` + **All ⇄ Unread** toggle →
**`Saved Messages — Your personal space`** (mavi kart, kitap ikonu) → boş durum:
kişi ikonu + "You have no DMs yet" + **`Refresh` butonu**. Sağ kenarda **yandan bakan
çekmece** (avatarlar + `27` rozeti) — ekran kaydırılabilir panel yapısında.

**G39 alt-sayfa menüsü:** Settings · Profile · Checklist · Wallet · **King** · Friends ·
Live Chat Support — her satır ikon + etiket + `›`. (`King` = rütbe ekranı; ikonu
kullanıcının kendi rütbesi.)

**BİZDE NE YOK**
- ❌ Sosyal katmanın tamamı (DM/arkadaş/engelleme) — bu **launch kararıyla** dışarıda
  (P2P yok). Ama **`Saved Messages` (kendine not)** sosyal olmayan, tek kişilik bir
  özellik ve bizim "Sensei Memory"/CHRONICLE hattıyla akraba.
- ❌ **Boş durumda `Refresh`** — bizim 10 boş durum tasarımımızda "yönlendiren buton"
  var ama "yeniden dene" yok (ağ hatası ile boşluk ayrımı).
- ❌ Alt-sayfa hızlı menüsü (bizde side navigator var; bu ondan daha kısa ve **kendi
  rütbeni ikon olarak** kullanıyor).

---

### G40-G41 · CHECKLIST — günlük disiplin motoru (bizim TME'mizin emsali)

**ANATOMİ:** `Checklist | Schedule` sekmeleri → **geri sayım hapı** `01:15:42` + altında
`3:34 AM` (sıfırlamaya kalan) + `Share` + `Import` butonları → **gruplar** (`General Tasks`,
`Strategic Marketing`) her birinin sağında `+` → görev satırı: **☐ kutu | başlık |
`🔁 Daily` yeşil etiket | sağda `···` ya da 🗑** → altta `+ Create Group` ve
`Add Campus Tasks` → en altta sabit **"Describe your task"** girişi + takvim ikonu +
altın gönder butonu.

**MEKANİZMA**
1. **Geri sayım her zaman ekranda** — "günün bitmesine 1:15:42". Aciliyet **gerçek** ve
   **kişisel** (kendi seçtiği saate göre).
2. **Kullanıcı kendi görevini yazabiliyor** + hazır kampüs görevlerini içe aktarabiliyor.
   Yani sistem hem reçete veriyor hem kişiselleşiyor.
3. **Share** — checklist'i paylaşma (sosyal kanıt üretimi, bedava pazarlama).
4. Grup başına farklı satır-eylemi (`···` vs 🗑) — **tutarsızlık**, kopyalanmaz.

**BİZDE NE VAR / NE YOK**
- ✅ VAR: Daily Challenge, Quest tahtası, Daily Return 28 günlük parkur, streak.
- ❌ YOK: **kullanıcının kendi yazdığı görev** — bizim TME protokolümüz (2×/gün + cuma 3×)
  tam olarak bu yapıyı istiyor ve bugün oyunda karşılığı yok.
- ❌ YOK: **sıfırlamaya geri sayım** (yukarıdaki timezone bulgusuyla aynı kök).
- ❌ YOK: **paylaş** — oyuncunun kendi disiplinini dışarı taşıması.

---

### G42 · INBOX — bildirim merkezi

**ANATOMİ:** üstte `All Notifications ⌄` filtre + sağda **4 ikon** (👁 okundu-işaretle ·
⚙filtre · 🗑temizle · ⚙ayar) → bildirim kartları: **kanal başlığı** satırı
(`Chat: # 🥷 | hero-rants`) + sağında `✕` (tek tek kapat) → yazar satırı (avatar + ad +
rozetler) → içerik → `Read more` → sağ altta zaman, sağ kenarda **okunmadı noktası**.
Bir kartta **satır-içi ses oynatıcı** (▶ + scrubber + `2x` + `00:00 / 06:09`).

**MEKANİZMA**
1. **Bildirim bir KART, satır değil** — kaynağı, yazarı, içeriği ve zamanı taşıyor;
   uygulamaya dönen oyuncu "ne kaçırdım"ı tek ekranda okuyor.
2. **Tek tek kapatma** — okundu saymak değil, **eleme**.
3. **Satır-içi medya** — içeriği tüketmek için başka ekrana gitmiyorsun.

**BİZDE NE YOK**
- ❌ **Bildirim merkezi/inbox YOK.** Bizde push var, uygulama içinde geçmişi yok.
  Planın "geri dönüş ekranı" (3 gün sonra açınca) sorusunun en güçlü cevabı bu.
- ❌ `Read more` ile uzun içerik (bizim kırpılan metin sorunumuzun çözümü).

---

## 🔬 ÖLÇÜM — 2026-08-23: bu listenin ONU koda karşı sınandı

> Bu analiz **2026-08-11** tarihli. Aradan geçen sürede iş indi ve liste
> bayatladı. Deponun demir kuralı: *"bir kalem 'açık' yazıyorsa DOKUNMADAN
> ÖNCE koda bak; plan bir HİPOTEZ kaydıdır, kanıt kodadır."* Aşağıdaki on
> kalem ölçüldü (grep + dosya okuması, tahmin yok):

| # | Kalem | Bugünkü ölçüm |
|---|---|---|
| **#19** | `✓ Owned` hâli | ✅ **KAPANDI** — `PurchaseScreen.swift` `packOwned = iapManager.purchasedProductsID.contains(product.id)`. Analizin *"hiçbir view okumuyor"* cümlesi **BAYAT** |
| **#10** | gün sınırı / sıfırlama saati | ✅ **KAPANDI (streak yüzeyinde)** — `StreakHubView.dayBoundaryLine` + `streak.dayBoundary` = *"The day closes at %@"*, VoiceOver'ı *"…%@ **your time**"* diyor. ⚠ Kullanıcı SEÇİMLİ timezone hâlâ yok; kapanan şey **görünürlük**, seçim değil |
| **#30** | bildirim AYAR ekranı | ✅ **KAPANDI** — `Components/Settings/NotificationsSettingsView.swift`, **15 Toggle**, konu bazlı (`topicSystem`/`topicMarket`/`topicTrade`/`topicMarketing`/`topicSocial`) |
| **#4** | başkasının profili (`/:userId`) | 🔴 AÇIK — `showcase.route.ts`te `:userId` **0 isabet** |
| **#22** | 2FA + kurtarma kodları | 🔴 AÇIK — iOS'ta 0 isabet |
| **#23** | Connected Devices / Logout All | 🔴 AÇIK — 0 isabet |
| **#28** | What's New | 🔴 AÇIK — 0 isabet |
| **#11** | kullanıcının kendi yazdığı görev | 🔴 AÇIK — 0 isabet (⚠ TME protokolünün tam istediği yapı) |
| **#26** | fatura geçmişi / "X gün sonra yenilenir" | 🔴 AÇIK — 14 isabetin **14'ü hukuki metin** (disclaimer + Terms), ekran yok |
| **#29** | Provide Feedback kapısı | 🔴 AÇIK — 13 isabetin **13'ü** `support@cryptohighway.app`, hukuki sayfalarda; oyuncu sesi için ayrı kapı yok |

**Ve bir compliance kontrolü yapıldı:** bu oturumda `MARKETING` izninin **dört**
ayrı kopyası bulunup kapatılmıştı (servis · user.service · DB DEFAULT · migration).
Beşincisi bu ekranda olabilirdi — **değil**: `topicMarketing: Bool = false`
varsayılan KAPALI, sunucudan gelen `activeTopics`e göre set ediliyor ve yalnız
oyuncu açtıysa listeye giriyor. iOS opt-in tarafı **temiz**.

🪞 **VE BU ÖLÇÜMDE BİR KEZ YANILDIM:** #30'u önce *"yok"* saydım, çünkü
`View/Main/Profile/ProfileSubViews/Notifications.swift`e baktım — o bir bildirim
LİSTESİ; ayar ekranı `Components/Settings/` altındaydı. **Bir feature'ı "yok"
ilan etmeden önce tahmin edilen dizin değil, TÜM ağaç aranır.** Aynı hatanın bu
oturumdaki üçüncü tekrarı (önce `landing.route.ts`e bakıp `site.route.ts`i
kaçırdım, sonra sunucu dosyalarını iOS kökünde aradım).

---

## 43 GÖRÜNTÜNÜN ÖZETİ — EKSİK FEATURE LİSTESİ (ham, önceliksiz)

### A. KİMLİK VE SERGİ
1. Üç sekmeli profil (Info / Journey / Stats) — tek ekranda kim/ne yaptın/ne kadar
2. **JOURNEY** — tarihli, ekli, başkasına görünür zafer günlüğü (CHRONICLE'ın kodu)
3. **STATS grafikleri** — çizgi/halka/nokta; statik, 120Hz'e etkisiz
4. **Başkasının profilini görme** (`/:userId` ucu yok)
5. Profil önizleme ("başkası seni böyle görüyor")
6. Custom status · custom background · bio
7. Birleşik **güç kimliği modalı** (rütbe + güç + sıradaki eşik + perk listesi)
8. Gücün **kaynağının dökümü** (yüzde → hangi perk)

### B. GÜNLÜK DİSİPLİN (bizim çekirdeğimiz — en büyük boşluk burada)
9. **🔴 Kullanıcı seçimli timezone + gün sıfırlama saati** (bizde sabit 00:00 UTC)
10. **🔴 Sıfırlamaya geri sayım** + "sonraki sıfırlama: tarih saat"
11. Kullanıcının **kendi yazdığı görev** + hazır görev içe aktarma
12. Checklist **paylaşma**
13. **Streak milestone ödülleri** (zaten tasarım turunda)

### C. VİTRİN VE EKONOMİ
14. **Çift kapı, çift çubuk** (koşul barı + bedel barı)
15. Bedelin **ilerleme** olarak sunulması (`6.821 / 10.000`)
16. Üç ayrı "alınamaz" hâlinin **görsel ayrımı**
17. Bakiye + **kazanma yolu** yan yana
18. Ekonominin **tek cümlelik sözleşmesi** vitrinde
19. `✓ Owned` hâli (satın alınmış ürünün butonu değişir)
20. **ⓘ yerinde-katman** deseni
21. Hizmet sınıfı ürünler (isim rozeti, kapasite, sosyal)

### D. HESAP VE GÜVEN
22. **2FA + kurtarma kodları**
23. **Connected Devices** + Logout All Devices
24. Alan-alan inline düzenleme (✏️ her satırda)
25. Doğrulama durumunun **alanın etiketinde** gösterilmesi
26. **Fatura geçmişi** + "X gün sonra yenilenir"
27. Sürüm/build satırı · Device/Session ID (destek)
28. **What's New** (dönen oyuncuya "ne değişti")
29. **Provide Feedback** kapısı

### E. BİLDİRİM VE DÖNÜŞ
30. **Bildirim ayar ekranı** (toggle/checkbox ayrımı, global vs bağlam)
31. **AFK Push** deseni
32. **INBOX / bildirim merkezi** — kart yapılı, tek tek kapatılabilir, satır-içi medya
33. Boş durumda **Refresh** (ağ hatası ≠ gerçek boşluk)

### F. KOPYALANMAYACAKLAR (hüküm ihlali — kayda geçti)
- `COMING SOON` (üç yerde) → **`Sealed.`**
- Üstü çizili çapa fiyat + "Save $X vs monthly" → **fiyat/çapa uydurma yasağı**
- `SOLD OUT` + `$500/mo` + uygulama-dışı satış → **sahte kıtlık + Apple 3.1.1**
- `Rate Locked While Subscribed` → kayıp korkusuyla tutma
- `SPEED UP — %25 daha hızlı` → **zahmetsizlik yasağı**
- Kırpılan açıklamalar (`…`) → kart taşıyamadığı bilgiyi taşımaya çalışıyor
- `✕` butonunun kare/daire tutarsızlığı → **tek hareket sözlüğü** (RDL) buna karşı

