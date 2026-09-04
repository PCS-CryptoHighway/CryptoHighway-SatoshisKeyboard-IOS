# CRYPTOHIGHWAY — STRATEJİK BRIEF

_Sürüm: 2026-08-03 · revizyon 2026-09-04 (§3.3 · §5 · §6 · §11.6 · §12 · §14-D — TP/SL ve Long/Short damgası) · Tek dosyalık, kendi kendine yeterli · Okuyucu: stratejik pazarlama ajanı_
_Kod kökü (iOS): `/Users/ustareader/Documents/CryptoHighwayIOS` — bu belgede `ROOT` diye anılır._
_Kod kökü (backend): `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer` — `SERVER` diye anılır._

> **DOĞRULUK NOTU (2026-08-03).** Bu belgedeki her flag durumu, ürün kimliği, fiyat ve dosya yolu **2026-08-03 itibarıyla canlı prod'a karşı bizzat doğrulanmıştır** (canlı `FeatureFlag` tablosu + `PackDefinition`/`SeasonDefinition` kayıtları + kod okuması). Flag durumları **operasyonel olarak değişebilir**: bir özelliği pazarlama materyaline koymadan önce ajan, o özelliğin flag'ini ve içeriğinin `active` olup olmadığını **yayına çıkmadan önce yeniden teyit etmelidir.** Repo'daki `SERVER/LAUNCH_FLAGS_RUNBOOK.md` **bayattır ve kaynak değildir.**

> **DOĞRULUK NOTU (2026-09-04, ek).** 2026-08-03'te kırık bulunan iki kalem o tarihten sonra kapandı ve canlıya indi: **pozisyon TP/SL** (sunucu `642bcc2` 2026-08-04 + iOS `336cde2d` 2026-08-04 / `683f59d4` 2026-08-25; TestFlight 272'den itibaren her build taşır) ve **Long/Short sözlüğü** (sunucu `308c3ba` 2026-08-03 + `fde0965` 2026-08-21, iOS `1c9aa7e9` 2026-08-03 / `4fe571a5` 2026-08-24). 2026-09-04'te canlı sunucuya karşı salt-okur doğrulandı: kolonlar ve tetikleyici kod prod'da, iki worker canlı; **ama canlıda henüz hiçbir oyuncu TP/SL koymadı** (673 pozisyon · 0 TP/SL · 0 TP/SL kapanışı) — mekanizma kurulu, kullanılmamış. Emir (limit) TP/SL ise bilinçli kapalıdır (`FeatureGate.orderTpSlEnabled = false`). §3.3 · §5 · §6 · §11.6 · §12 · §14-D satırları buna göre damgalandı; 2026-08-03 metinleri tarihçe olarak yerinde bırakıldı. Damgayı SKILL (strategic-marketing) verdi; The Reader'ın veto hakkı saklıdır.

---

## 0. Bu belge nedir, nasıl kullanılır

Sen bu ürünün pazarlamasını kuracak stratejik ajansın. GitHub'dan tüm kodu çekebilirsin ama **ürünü anlamak için bu tek dosya yeterli olacak şekilde** yazıldı. Kod okumak istersen her bölümde dosya yolu ve satır numarası var; okumak istemezsen de her iddia burada düz Türkçe açıklandı.

**Bu belgenin üç işi var:**
1. Ürünün ne olduğunu, neden var olduğunu ve nasıl konumlandığını anlatmak (Bölüm 1–3).
2. Ürünün gerçekte nasıl çalıştığını — ekran ekran, akış akış — göstermek ki pazarlama gerçekle örtüşsün (Bölüm 4–7).
3. Sana **sert sınırlar** vermek: bu ürün App Store'a girecek; yanlış bir cümle submission'ı riske atar (Bölüm 11 — pazarlıksız).

**Kullanım kuralları (hepsi zorunlu):**
- **Halüsinasyon yasak.** Burada yazmayan bir özelliği pazarlamada kullanma. Emin değilsen "doğrulanmadı" diye işaretle ve sor.
- **Bölüm 11 her şeyin üstündedir.** Bir cümle yaratıcı olarak güzelse ama Bölüm 11'i ihlal ediyorsa, cümle ölür.
- **Oyun içi kopya İngilizcedir.** Bu belge Türkçe; ürün içindeki metinler (`STOP COUNTING / JUST ATTACK`, `IT IS GOING TO HURT MORE`, `LASER FOCUS AGAIN`) İngilizce kalır ve **birebir korunur** — bunlar slogan değil, doktrin metnidir.
- **Doktrin belgesi tek gerçek kaynaktır**: `ROOT/Doctrine/TRUE_MIND_EDUCATION.md`. Bu brief onun pazarlama katmanıdır, yerine geçmez.
- Bölüm 14'te sana bırakılan kararlar var. Onları uydurma, karar olarak sun.

**Jargon uyarısı:** Bölüm 13 sözlüktür. LFA, P1X, Omegatsu, Terminal, Order gibi kelimeler ürünün iç dilidir; sözlüğe bakmadan pazarlama cümlesi kurma.

---

## 1. Tek cümlede ürün + konumlandırma

> **CryptoHighway, oyuncunun önce zihnini/odağını eğittiği, sonra bu eğitimi iki simüle test alanında (eşya ticareti ve kripto piyasası) denediği bir iOS oyunudur.**

**App Store subtitle kararı:** `Train Your Mind & Markets`

**Konumlandırma cümlesi (kanonik):**
> Bu bir trading oyunu değil. Bu, trading'i **sınav alanı** olarak kullanan bir **zihin eğitimi** oyunudur.

### Neden başka yerde yok

| Pazardaki kategori | Ne yapar | CryptoHighway'in farkı |
|---|---|---|
| Trading simülatörleri (paper trading app'leri) | Piyasayı taklit eder, öğretmeye çalışır | Bizde piyasa **hedef değil sınav**; asıl ürün odak disiplini |
| Odaklanma / meditasyon app'leri (Forest, Headspace) | Sakinleştirir, "iyi hissettirir" | Bizim doktrin **"iyi hissetmeye çalışma, gurur duy"** der; sakinleştirmez, üzerine gitmeyi öğretir |
| Idle/tap oyunları | Dopamin döngüsü satar, anlam yok | Bizde tap döngüsünün **adı, felsefesi ve ölçüsü** var (LFA = doktrinin birinci disiplini) |
| Kripto oyunları / P2E | Gerçek para kazanma vaadi | Bizde **gerçek para YOK**, kazanç vaadi YOK; kazanılan şey taşınabilen acı kapasitesi |

**Ürünün savunulabilir tekliği (moat):** mekanik değil, **doktrin**. Rakip combo sistemini kopyalayabilir; "The Reader of True Mind Education"ın yaşayarak ürettiği kural setini kopyalayamaz. Doktrinin kendi ifadesiyle:

> "Bu TRUE MIND EDUCATION'ı **başka yerde bulamazlar**, deneyimlemek zorundalar." (`TRUE_MIND_EDUCATION.md` §11)

**Ürünün var oluş sebebi (pazarlamanın çekirdek hikâyesi):**
> "Binlerce insan bana kitap yaz diyor; ben oyun yazdım. Çünkü kitap olmaz. Okuyup anlamak, öğrenmek sayılmıyor. **Öğrenmenin tek yolu denemek.**" (§0)

Bu cümle landing page'in kalbidir: **oyun bir anlatım aracı değil, bir deneyimletme aracıdır.**

---

## 2. Kurucu ve doktrin — The Reader of True Mind Education

**Kurucu:** Yusuf İslam Aydın — kendini **"The Reader of True Mind Education"** olarak konumlandırır.
**Doktrin belgesi:** `ROOT/Doctrine/TRUE_MIND_EDUCATION.md` (603 satır, canlı belge, ilk kayıt 31 Temmuz 2026, her sorgu turunda büyür).
**İşletme kimliği:** PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (İstanbul, Türkiye) — App Store yayıncısı.

### Doktrin nedir, ne değildir

Belgenin kendi uyarısı (pazarlama ajanı bunu ihlal etmemeli):

> "Bu bir 'kişisel gelişim' derlemesi değildir ve öyle okunamaz. Burada yazan her şey denenmiş, ölçülmüş ve tutmuş bir pratiğin tutanağıdır. The Reader'ın uyarısı kayda geçmiştir: **'beni sıradanlaştırma.'**"

→ **Pazarlama sonucu:** "life coach", "mindfulness", "motivasyon", "kişisel gelişim" kelimeleri **kullanılmaz**. Ton: tutanak, kayıt, disiplin, mertebe.

### Aktarılabilirlik iddiası (pazarlamanın en güçlü kozu)

> "Bu deneyimlediğim eğitim sayesinde geliştirdim. **Özel değilim.**" (§1)

Bu cümle "gurusu olan ürün" tuzağını kırar: doktrin doğuştan yetenek iddiası değil, **eğitimle kazanılmış ve dolayısıyla öğretilebilir** bir şeydir. Landing page'in ikna omurgası burasıdır.

### Doktrinin pazarlamada kullanılabilir çekirdek maddeleri

| Madde | Doktrindeki hâli | Pazarlama karşılığı |
|---|---|---|
| **1. Kural — IT IS GOING TO HURT MORE** | "Keyfinin yerine gelmesini bekleme, çünkü daha çok acıyacak. Sadece zaman kaybediyorsun." + operasyonel yarısı: *"why wait, just attack, track the pain"* | Ürünün en tanınabilir cümlesi. TETSU hattının doktrin satırı olarak oyunda zaten canlı (`SetCompletionHost.swift`) |
| **2. Kural — SIFIR YOK / TABAN 1** | "0 yok, asla yok. En kötü durumda bile skorları 1 olacak. O skor **istemekten** geliyor." | "Vazgeçmek bir seçenek olarak kodlanmadı." Sıfırlanan şey momentum, istemek değil |
| **3. Kural — MEMNUN OLMAK ZORUNDALAR** | "Memnuniyeti göstermenin yolu hareket etmekten geçiyor, çünkü bu evrende **sadece hareket yalan söylemez**." | "Only movement doesn't lie" — güçlü, kısa, satılabilir |
| **4. Kural — GURUR DUY** | "İyi hissetmeye çalışmayacaklar. Gurur duymaya odaklanacaklar. **Mutlu değil muhteşem olacaklar.**" | Wellness kategorisinden ayrışma cümlesi |
| **6. Kural — SAYMA YOK** | "Sayarak limitleri aşamazsın. Performans esnasında hesap kitap yok. Performansı tamamladıktan sonra analiz yapılmalı." | Oyunda birebir canlı: LFA sırasında ekranda `STOP COUNTING / JUST ATTACK` yazar; sayılar performans SONRASI gelir |
| **§10 — LASER FOCUS AGAIN** | "Odaklanmak kalıcı bir hâl değildir; **sürekli yapılması gereken bir iştir**. AGAIN = tekrar sor: *nasıl?*" | Ürün adının kendisi yöntemdir. LFA bir modül adı değil, doktrinin birinci disiplini |
| **§11 — ölçülecek şey** | "DAILY True Mind Education STREAK seviyesi onların momentumlarının, hızlarının, **zihinsel seviyelerinin** rozeti olacak." | Streak = zihinsel seviye rozeti. Rozet ve lig sistemi bu yüzden var |
| **§11 — 4 kazanç** | "item düşer + zihinsel eğitim + Terminal'de eşya ticareti eğitimi + CryptoMarket'te kripto trading eğitimi" | Üç eğitim çerçevesinin doğrudan kaynağı |

### Kritik ayrım: doktrinin hangi kısmı oyuncuya gösterilir

Doktrin bunu kendisi çözmüştür:

> "Sözleri okuyup deneyimlediği şeyi tespit etmeliler. Çünkü **feedback makes them good at things, not practice.** Also **they need to practice to have a feedback.**"

→ Metnin işi öğretmek değil, **oyuncunun yaşadığı şeyi isimlendirmektir.** Pazarlama da böyle yazılır: önce deneyimi göster, sonra adını koy. Didaktik metin duvarı **reddedilmiştir**.

**Uyarı (Bölüm 14'e bağlanır):** doktrinin bir kısmı The Reader'ın şahsi zeminidir (ör. mutluluk, ölüm bilinci, sakatlık anlatıları) ve **oyuncuya söylenecek öğreti değildir**. Doktrin §12'de bu ayrımın "The Reader tarafından çizileceği" açıkça açık bırakılmıştır. Pazarlama ajanı bu ayrımı kendi başına çizmez.

---

## 3. ÜÇ EĞİTİM

Ürünün omurgası budur. Her pazarlama materyali bu üçlüyü bu sırayla kurar: **önce zihin, sonra iki test alanı.**

### 3.1 Gerçek Zihin Eğitimi — LFA (Laser Focus Again)

**Nedir:** Ekrana dokunarak (tap) sürdürülen bir odak zinciri. Ana ekran: `ROOT/CryptoHighway/View/Main/Game/LFAPlayView.swift`.

**Nasıl oynanır (gerçek mekanik, koddan):**
1. Ekranın **herhangi bir yerine** dokunursun → `Normal` atak. Swipe → `Dash`. (`LFAPlayView.swift:255-273`, `MultiTouchTapView`, 4 parmağa kadar)
2. Her atak **combo**'yu artırır. Ama dokunmayı bırakırsan **1.9 saniyede combo −1** düşmeye başlar (`SERVER/src/features/lfa/lfa.config.ts` `DECAY_WINDOW_MS = 1900`; decay worker `SERVER/src/workers/lfa-decay.worker.ts`).
3. Atak sonrası **1.9 saniyelik pencere** açılır: **Ultimate** basabilirsin. Ultimate combo'yu **yakar** ve 1:1 oranında P1X'e çevirir, geriye tam 2 combo bırakır (`SERVER/src/features/lfa/lfa.redis.ts:168-171`, `lfa.service.ts:322-341`).
4. Ultimate sonrası yine **1.9 saniyelik pencere**: **Omegatsu**. Omegatsu **3.7 saniyelik boss fazı** açar (`OMEGATSU_PHASE_MS = 3700`). Bu fazda her atak çarpanla sayılır.
5. Fazın sonunda: skor, item drop şansı, streak +1.

**Ne öğretir (mekanik → ders eşlemesi, doktrinde kayıtlı — `TRUE_MIND_EDUCATION.md` §11):**

| Mekanik | Öğrettiği şey |
|---|---|
| Combo birikimi | **Sürdürülen dikkat** — kesintisiz olduğu sürece büyür |
| 1.9 sn decay | **Dalgınlığın bedeli** — durduğun anda düşmeye başlar |
| Onegetsu maliyeti 1.000.000 P1X | **Ertelenmiş ödül** — biriktirip yatırım yapma disiplini (`lfa.service.ts:23`) |
| Omegatsu 3.7 sn fazı | **Akış penceresi** ve doktrinin "birim hareketi" (§2: bir sınav hareketi = bir Omegatsu fazı) |
| APS 35 tavanı | **Biyolojik dürüstlük sınırı** — makro/bot bu eşikte işaretlenir (`lfa.redis.ts:144-165`) |
| Tier merdiveni (Basic→Normal→Paragon→Ancient→Primal) | **Ustalık basamakları** |
| Daily streak | **Momentum** — doktrinin ölçtüğü asıl büyüklük |

**Oyuncu ne YAŞAR (pazarlamanın anlatacağı şey):**
İlk dokunuşta ekran ateşlenir — ses, haptik, ışık, kamera nabzı. Combo sayısı devasa mono rakamlarla ortada durur. Ama ekranın ortasında bir de şu yazar:

> **STOP COUNTING**
> **JUST ATTACK**

(`LFAPlayView.swift:316-332` — 24pt beyaz / 30pt brandPurple, tracking 4)

Bu, doktrinin 6. Kuralının birebir ürüne düşmüş hâlidir: performans sırasında sayma, sonrasında analiz et. Omegatsu fazına girdiğinde dünya değişir — tünel vignette, doygunluk artışı, doktrin rengine bürünmüş lazer izleri (`ROOT/CryptoHighway/Components/LFAGame/FocusChamberEnvironment.swift`, 711 satır). Faz bitince **CHAIN COMPLETE** töreni gelir: zirve combo, zirve APS, düşen item, streak bonusu (`ROOT/CryptoHighway/Components/LFAGame/LFAOmegatsuResultHost.swift`).

**Kritik pazarlama notu:** LFA'nın sayısal mekanikleri **DONUKtur** (dondurulmuştur, değiştirilmez). Pazarlama bunları abartamaz, yeniden yorumlayamaz. İzinli katman: sunum, isimlendirme, anlatı.

**Yol haritası uyarısı:** Doktrine tam sadık streak/lig/rozet sistemi (**TME — True Mind Education streak**) backend'de **karanlıkta duruyor**: `SERVER/src/features/tme/tme.service.ts` yeni bir temel olarak mevcut ama **kablosuzdur** — route mount edilmemiş, cron yok, iOS'ta hiç referansı yok (grep ile doğrulandı) ve `TME_ENABLED` flag'i kapalıdır. Tasarım belgeleri: **`ROOT/Doctrine/TME_STREAK_DESIGN_V5.md` (en güncel — V4'ün yerine geçer)**, revizyon farkı `ROOT/Doctrine/TME_REVISION_DELTA.md`. **Bu sistem henüz oyuncuda YOK — pazarlamada söz verilemez.** Bugün oyuncunun gördüğü streak, mevcut daily streak sistemidir (`StreakHubView.swift`).

---

### 3.2 Eşya Ticareti Eğitimi — Terminal

**Nedir:** Oyun içi eşyaların (item) oyuncular arası alınıp satıldığı gerçek bir **emir defteri** (order book). Ana ekran: `ROOT/CryptoHighway/View/Main/Terminal/NewTerminalView.swift`.

**Jargon açıklaması:** "Emir defteri" borsaların çalışma biçimidir — herkesin alım/satım teklifleri fiyat sırasına dizilir, eşleşenler işleme döner. Burada gerçek bir tanesi çalışıyor.

**Nasıl çalışır (koddan doğrulanmış):**
- **Para birimi GOLD'dur** (oyun içi sanal altın). `SERVER/src/features/store/item/store.item.service.ts`
- **Sat:** item'ını fiyat belirleyip listelersin → sistem bunu bir **LIMIT SELL emri**ne dönüştürür (`store.item.service.ts:42-77`).
- **Al:** ya belirli bir listeyi alırsın, ya "şu item'dan N adet" dersin ve sistem **en ucuzdan doldurur** (`store.item.service.ts:179-263`).
- **Teklif ver:** "bid" = BUY LIMIT emri (`store.item.service.ts:357-393`).
- **Eşleşme motoru:** fiyat önceliği, eşit fiyatta FIFO (ilk giren ilk dolar), işlem maker fiyatından (`SERVER/src/features/marketplace/engine/matching.engine.ts`).
- **Komisyon YOK** — marketplace tarafında fee alanı hiç yok.
- **Likidite:** sistem taciri `caravan_trader` 24 pair'de kademeli satış yapar (`SERVER/scripts/seed-vendor-liquidity.ts`). Ödenen GOLD dolaşımdan çıkar → **deflasyonist ekonomi, para basılmaz.**
- **Compliance kilidi:** GOLD'un kendisi listelenemez — kod bunu açıkça reddeder (`store.item.service.ts:35-38`).

**Ne öğretir:**
- LIMIT ile MARKET emri farkı
- Emir defteri derinliği, fiyat-zaman önceliği
- Spread ve likidite okuma
- **Rekabetçi fiyatlama** — "en ucuz önce dolar" bilgisiyle rakibe göre konumlanma
- Envanterin sermayeye dönüşü
- Kısmi dolum (partial fill) ve rezervasyon kavramı
- **Arz-talep sezgisi:** LFA'dan düşen item'ın değerini kendin belirlersin

**Bağlı sistem — Quantum Forge** (`ROOT/CryptoHighway/View/Main/Forge/QuantumForgeView.swift`): item'ları yükseltme/birleştirme. Maliyet `hedef seviye × 1e9 P1X + hedef seviye GOLD`; başarı şansı **satın almadan önce ekranda gösterilir** ve **%100 garantili deterministik bir yol vardır** (`SERVER/src/features/refinement/refinement.service.ts`). Bu, beklenen değer / risk-getiri dersidir — ve aynı zamanda bir **Apple compliance savunmasıdır** (rastgele kutu değil, şeffaf olasılık + garanti yolu).

**Oyuncu ne YAŞAR:** Terminal'in üstünde kalıcı bir "pair" (işlem çifti) kartı durur; alt kısımda kervan (Merchant Zone) listeleri akar. Numpad'e miktar girip **Execute** basarsın. İşlem olunca item ikonu ve sayaç yükselen bir kutlama gelir. Kendi item'ını listelemek için `Open Merchant` sayfası açılır — fiyat, adet, toplam.

---

### 3.3 Kripto Borsa Eğitimi — CryptoMarket (Pro sekmesi)

**Nedir:** BTC / ETH / SOL üzerinde **tamamen simüle** kaldıraçlı pozisyon açma alanı. Ana ekran: `ROOT/CryptoHighway/View/Main/Terminal/CryptoView.swift`.

**⚠️ Bu bölüm pazarlamanın en riskli alanıdır. Bölüm 11'i okumadan buraya dair tek cümle yazma.**

**Nasıl çalışır:**
- **Fiyat kaynağı:** Binance halka açık WebSocket (BTC/ETH/SOL trade akışı) — `SERVER/src/features/market/binance.service.ts`. Fiyatlar **yalnızca estetik/atmosferik bağlamdır**; oyunda gerçek bir işlem gerçekleşmez.
- **Kaldıraç SEÇİLMEZ, KAZANILIR.** Kaldıraç = `keyboard item seviyesi + 1` (`SERVER/src/features/leverage/deployment/deployment.service.ts:82-96`). Klavyen yoksa **pozisyon açamazsın** — 403 `KEYBOARD_REQUIRED`. Bu, oyunun en özgün öğretim tasarımıdır: risk kapasitesi bir ayar değil, hak edilmiş bir şeydir.
- **Barbell kuralı:** Barbell modundayken tek pozisyonun teminatı toplam sermayenin **%10'unu aşamaz** (`leverage/deployment/deployment.service.ts:128-160`). Yani oyun, pozisyon boyutlandırma disiplinini **zorla** öğretir.
- **Likidasyon:** zarar teminatın %99.5'ine ulaşınca pozisyon kapanır (`SERVER/src/features/leverage/activeMission/liquidation.watcher.ts:136-170`).
- **Komisyon:** 0.

**Ne öğretir:**
- Kaldıraç = risk çarpanı (ve burada kazanılmış bir yetki)
- Teminat / likidasyon eşiği ilişkisi
- Canlı volatilite altında karar verme
- Pozisyon boyutlandırma disiplini (Barbell %10)
- Gerçekleşmemiş kâr/zarar (uPNL) takibi

**✅ DÜZELTİLDİ — POZİSYON TP/SL GERÇEK (2026-08-03'te kırıktı · sunucu `642bcc2` 2026-08-04 · iOS `336cde2d`/`683f59d4` · 2026-09-04 canlı sunucuya karşı doğrulandı — kurulu, henüz kullanılmamış):**

_Tarihçe (2026-08-03 bulgusu, aynen — atıfladığı satırlar bugün başka gövde taşır):_
Take-Profit / Stop-Loss iOS'ta tam bir arayüz olarak var ve istemci değerleri **gönderiyor** (`ROOT/CryptoHighway/ViewModel/PositionsViewModel.swift:416-429`, `ViewModel/OrderViewModel.swift:255-268`, `Components/CryptoMarket/TpSlSheet.swift`, `TpSlPosition.swift`) — ama backend bu gövdeyi **atıyor**: `addOrderHandler` çağrıyı boş bir nesneyle yapıyor (`addOrder(positionId, userId, {})` — `SERVER/src/features/leverage/activeMission/activeMission.controller.ts:78`) ve veritabanı şemasında `takeProfit`/`stopLoss` alanları **hiç yok** (`prisma/schema.prisma` üzerinde grep = **0 eşleşme**).

→ ~~**Sonuç: girilen TP/SL değeri hiçbir yere yazılmıyor, hiçbir zaman tetiklenmiyor. Bu bir "eksik" değil, sessiz bir kırık.**~~ *(2026-08-03)*

**Bugün (2026-09-04):** istemci `PositionsViewModel.swift:424 updateTpSl` + `PositionsService.swift:49 X-TpSl-Semantics` başlığıyla gönderir; sunucu `activeMission.controller.ts:136-137` gövdeyi `parseUpdateTpSlBody` ile alır, `ActiveMission.takeProfit/stopLoss` (`schema.prisma:1079/1084`) yazar; seviye, likidasyon fiyatının içinde olmak zorundadır (bant `tp-sl.band.ts` — dışı reddedilir, "saklanabilir ama uygulanamaz seviye" yok); `tp-sl.decision.ts` seviyeyi geçen ilk tick'te pozisyonu kapatır (kapanış fiyatı = tetikleyen tick, hedef fiyat değil), `closeReason = TAKE_PROFIT|STOP_LOSS`, oyuncuya bildirim gider. Başlıksız eski istemci sessizce düşmez, 400 `TP_SL_CLIENT_OUTDATED` alır. Lokal DB'de 14 süit / 265 test yeşil (2026-09-04). **Canlıda kullanım: sıfır** (673 pozisyonun hiçbirinde TP/SL yok) — ilk gerçek tetikleme ölçülene dek aşağıdaki "kalan boşluk" notu geçerlidir. **Emir (limit) TP/SL ayrı ve KAPALI** (`FeatureGate.swift:117 orderTpSlEnabled = false`; sunucu `Deployment` modelinde kolon yok) — ekranda yok, iddia yok.

→ **Sonuç (2026-09-04): pozisyon TP/SL yazılır ve tetiklenir; "sessiz kırık" kapandı.**

**PAZARLAMA SINIRI — DAMGA (2026-09-04, Bölüm 11.6 ile birlikte):** 2026-08-03 yasağının gerekçesi ("backend gövdeyi atıyor, şemada alan yok") düştü; koşulu ("düzeltme canlıya çıkana kadar") sağlandı. Yasak **şartlı serbestliğe** döndü:
- ✅ **Pozisyon TP/SL ekran görüntüsünde/videoda gösterilebilir** — SIMULATED filigranlı Pro kadrajı içinde, Bölüm 11.1 çerçevesinde.
- ✅ "Hedefini ve stop seviyeni önceden koy" anlatılabilir — **simüle pozisyonun** aracı olarak; kayıp/kazanç daima **sanal bakiye** bağlamında.
- ❌ Hâlâ kurulamaz: "koruma", "sermayeni koru", "otomatik risk kesme", "yatırımını güvene al" gibi gerçek para / broker / güvence imalı cümleler (Bölüm 11.1-11.2, 11.4).
- ❌ **Emir (limit) TP/SL gösterilmez** — bilinçli kapalı, ekranda yok.
- ⚠️ **Kalan boşluk (dürüstçe):** canlıda henüz hiçbir oyuncu TP/SL koymadı ve hiçbir pozisyon TP/SL ile kapanmadı (2026-09-04 salt-okur: 673 · 0 · 0). Bu "çalışmıyor" kanıtı değil, "kullanılmadı" kanıtıdır (kod prod'da, kolonlar prod'da, iki tetik döngüsü canlı, 265 test yeşil). İlk gerçek tetikleme ölçülene dek TP/SL **ana mesaj değil, ikincil özellik** olarak anlatılır; ölçülünce bu madde düşer.
- Damga SKILL kararıdır; The Reader tek kelimeyle geri alabilir. Ajan bu sınırı kendi başına genişletemez.

_Tarihçe (2026-08-03 metni, aynen):_ ❌ Stop-loss koruması / otomatik risk kesme vaat edilemez — hiçbir dilde, hiçbir imada. · ❌ Ekran görüntüsünde, video reklamda ya da landing page görselinde TP/SL alanı GÖSTERİLEMEZ — arayüz çalışıyormuş izlenimi verir. · ❌ "Riskini önceden tanımla", "kaybını sınırla", "otomatik kâr al" cümleleri kurulamaz. · Bu yasak düzeltme canlıya çıkana kadar geçerlidir. (Not: düzeltme başlatıldı… Yasak, düzeltme prod'da doğrulanana dek kalkmaz; ajan kendi başına kaldıramaz.)

**✅ Düzeltme (bayat bulgu — 2026-09-04): "Long/Short yönü ters" kapandı.** Matematik (`SERVER/src/utils/p1xelScore.ts:8-13`) tek karakter değişmedi — ATTACK düşüşte, REINFORCE yükselişte kazanır; **sözlük** düzeltildi: sunucu `308c3ba` (2026-08-03; doğru yön yeni ve eklemeli `direction` alanıyla iner, teldeki `side` kelimesi bilerek donuk — eski kurulumlarda uPNL işareti dönmesin diye) + `fde0965` (2026-08-21, sinyal emirleri etiketten); iOS `1c9aa7e9`/`4fe571a5` (`Components/Common/SideFormatter.swift` tek karar noktası: `direction` varsa yön odur; `LongShortSheet.swift:251` Long butonu artık REINFORCE gönderir; `tools/numbers/yon_sozlugu_guard.py` nöbeti). `LongShortSheet.swift:3-15` bugün `p1xelScore.ts`'yi kaynak gösterir ve aynı şeyi söyler: **LONG = yükselişte kazanır, SHORT = düşüşte.** Sunucu `tests/side/` 7 süit + iOS nöbeti kilitler. Pazarlama Long/Short'u Bölüm 11.1 çerçevesinde anlatabilir ("simüle piyasa mekaniği"; "gerçek piyasa" kelimesi yalnız fiyat kaynağı için). Bölüm 14-D kapandı.

_Tarihçe (2026-08-03 metni, aynen):_ ⚠️ İkinci bilinen tutarsızlık — "Long/Short yönü ters görünüyor": "Long" etiketli pozisyon, fiyat düşerken kazanıyor (`p1xelScore.ts:5-16` ile `LongShortSheet.swift:5-10` birbirini yalanlıyor). İstemci ve sunucu kendi içinde tutarlı ama finansal semantik ters. Pazarlama "gerçek piyasa mekaniği öğretir" iddiasını bu düzeltilene kadar Long/Short üzerinden kuramaz.

**Oyuncu ne YAŞAR:** Grafiğin üstünde daimi **"SIMULATED / FROM LIVE MARKET DATA"** filigranı durur (`CryptoView.swift:140-155`). İlk girişte zorunlu bir **SimulationNoticeSheet** açılır. Pozisyon kapatınca ekranın ortasında `$+5` tarzı bir "realize" patlaması olur; kaldıraca göre ekran sarsılır. Likidasyon olursa `THE FIRST FALL` başlığı ve bir **ders cümlesi** gelir — doktrinin `it is going to hurt more` katmanı burada devreye girer (`ROOT/CryptoHighway/Components/Animations/PnLCelebrationOverlay.swift`).

---

## 4. Oyuncu yolculuğu ve dolaşım haritası

### 4.1 İlk 60 saniye (koddan doğrulanmış zincir)

1. **Splash video** — `ROOT/CryptoHighway/View/SplashVideoView/SplashVideoView.swift` (`v3.mp4`)
2. **Onboarding — 5 sayfa** (`ROOT/CryptoHighway/View/Onboarding/Onboarding.swift`):
   `SIMULATED FOCUS TRAINING` → `THE HEART OF THE GAME · Laser Focus Again` → `DISCIPLINE PROTOCOL · Build Your Streak` → `THE LADDER · Quantum Forge` → **`THREE PATHS · EARN ONE`** (üç kimlik hattı sıralı reveal — App Store slide'ı için hazır kompozisyon)
3. **Kayıt zinciri:** AuthOptions → CreateAccount → VerifyEmail (4 haneli kod) → CreateName → CreateUsername → CreatePassword → AvatarSelection → StartView (**doğum tarihi, 17+ kapısı**). OAuth (Apple/Google) yolu kısadır: doğrudan CreateUsername'e düşer.
4. **İlk landing = LFA sekmesi.** Normal default Terminal'dir ama yepyeni kullanıcı **tam bir kez** LFA'ya düşürülür (`MainTabView.swift:665-680`). Yani **ilk eylem = ilk dokunuş.**
5. Üst üste binen katmanlar (öncelik sırasıyla):
   **DisclaimerModal** (kapatılamaz, kabul zorunlu) → **WelcomeCarousel** 3 panel (güven: "P1X asla satılmaz" → kalp: LFA → tempo: abonelik) → **Coachmark turu** 5 adım (Focus Chamber → Attack → Ultimate → Omegatsu → Score & Drops)
6. **İlk dopamin:** ekrana dokun → ses + haptik + ışık nabzı + combo sayacı. 1 saniye sonra koç sorar: *"ask. how?"* — doktrinin `nasıl?` sorusu (§10) ürünün ilk cümlesidir.

### 4.2 İlk gün

- LFA'da ilk **zinciri tamamla** (Normal → Ultimate → Omegatsu) → **CHAIN COMPLETE** töreni + ilk item drop + streak 1
- Sekmeye ikinci dokunuş (çift-tık) → **Activity** ekranı: karakter kartı, ekipman, günlük görevler
- Terminal'e geç → `.terminal` coachmark turu → ilk eşya alım-satımı
- Pro'ya geç → **SimulationNoticeSheet** → `KEYBOARD_REQUIRED` duvarına çarp → "THE ROAD OF THE KEYBOARD" merdivenini gör (1x → 11x → 1011x → 11011x) → klavye takma ekranına yönlen

### 4.3 Günlük döngü (rutin oyuncu)

1. Aç → default **Terminal**
2. Otomatik sahneler: **Daily Return** (günlük ödül sahnesi), koşullu kimlik/dojo kartları
3. **Sekme rozeti yönlendirir:** bugünün zinciri yapılmadıysa LFA sekmesinde `!` işareti belirir (`MainTabView.swift:297`)
4. LFA → zinciri tamamla → `!` söner, yerine **toplanacak ödül sayısı** gelir
5. LFA sekmesine ikinci dokunuş → **Activity** → quest/daily claim turu
6. Yan menü (soldan swipe) → Highway Pass / Live Events / Orders / Daily Challenge
7. Ekonomi turu: Terminal (al-sat) → Pro (pozisyon aç/kapat) → GOLD azalınca **PurchaseScreen**
8. Kimlik turu: Activity hero → Profile → Inventory → **ItemStageView** (tam ekran relic vitrini) → Quantum Forge

### 4.4 Uzun vade (retention mimarisi)

| Eksen | Ne biriktirir | Nerede görünür |
|---|---|---|
| **Streak** | Momentum / zihinsel seviye | StreakHubView, sekme rozeti, THE CHRONICLE |
| **Kimlik hatları** | BUSHIDŌ / TEMPEST / TETSU — 5'li set tamamlama | CharacterHeroCard, SetCompletionHost töreni |
| **Tier merdiveni** | Standard → Paragon → Ancient → Primal Ancient | TierFrameView, ItemStageView |
| **THE CHRONICLE** | Kişisel rekorlar anıtı (gün nöbeti, zincir, zirve combo, zirve APS) — kaide rekor sayısıyla **fiziksel olarak büyür** | `CharacterHeroCard.swift:516-657` |
| **Orders (doktrin toplulukları)** | Haftalık Convergence yarışı, sosyal kanıt | OrderHubView |
| **Leaderboard** | Günlük/haftalık/aylık lig; #1'e Primal item | LeaderBoard |

**Kritik retention mekanizması (doktrinden):** oyuncunun kaybetmek istemediği şey para değil, **görünür zihinsel seviyesidir.**
> "Zihinsel seviyesinin kaybolmasını ya da düşmesini istemeyecek." (§11)

---

## 5. Ekran ekran ürün haritası

**Navigasyon iskeleti:** 3 görünür sekme (soldan sağa) — **LFA · Terminal · Pro** (`ROOT/CryptoHighway/View/MainTabView.swift`). Her sekmeye **çift dokunuş** özel bir eyleme gider. Soldan swipe → yan menü; sağdan swipe → Profile. Yan menü 10 kategoriye ayrılmış akordeon (`ROOT/CryptoHighway/Components/MainTab/SideMenuView.swift`).

| Ekran | Ne | Nereden girilir | Ne hissettirir | Pazarlamada nasıl kullanılır |
|---|---|---|---|---|
| **LFA Play** `View/Main/Game/LFAPlayView.swift` | Oyunun kalbi — tap/combo/Omegatsu | LFA sekmesi (tek tık), yan menü | Nefes kesen odak odası; dünya doktrin rengine bürünür | **Hero shot #1.** `STOP COUNTING / JUST ATTACK` karesi. Video reklam ana sahnesi |
| **Dōjō ritüeli** (LFAPlayView içi, `:278-312`) | Seans başına bir kez: `◇ THE DŌJŌ ◇` → unvanın → kazandığın mantra | LFA'ya girişte | Tanınma anı — "usta seni tanıdı" | **Hero shot #2.** Marka + kimlik + felsefe tek karede |
| **CHAIN COMPLETE** `Components/LFAGame/LFAOmegatsuResultHost.swift` | Zincir bitiş töreni: skor, zirve, drop, streak | Omegatsu fazı bitince | Zafer; ekran sarsılır (0.7) | **Hero shot #3.** "Bir zinciri tamamladın" hikâyesi |
| **Activity** `View/Main/Activity/ActivityView.swift` | Karakter merkezi: hero kart, ekipman, LFACore 3 tuş, günlük kartlar | LFA sekmesi çift-tık, yan menü | "Burası benim karakterim" | Kimlik/ilerleme anlatısı |
| **CharacterHeroCard** `NewComponents/Activity/CharacterHeroCard.swift` | Prestij çerçevesi + unvan + strand epithet + **THE CHRONICLE** anıtı | Activity içi | Gurur; kazanılmış statü | **Hero shot #5.** "Bu benim karakterim" tek karede |
| **Terminal** `View/Main/Terminal/NewTerminalView.swift` | Eşya emir defteri + numpad + Merchant Zone | Orta sekme (default) | Odaklı iş masası | Eşya ticareti eğitimi görselleri |
| **CryptoMarket (Pro)** `View/Main/Terminal/CryptoView.swift` | BTC/ETH/SOL simülasyonu, grafik, pozisyon paneli | Sağ sekme | Gerilim; her karede SIMULATED filigranı | ⚠️ **Sadece Bölüm 11 kurallarıyla.** Filigran görselde MUTLAKA görünmeli |
| **ItemStageView** `View/Main/Profile/ProfileSubViews/ItemStageView.swift` | Tam ekran relic vitrini (148pt tier çerçeve, dövülmüş metal, kazınmış lore) | Inventory'de satıra dokunma | Müze/rölyef duygusu | **Hero shot #4.** Primal item = dönen altın kenar + taç |
| **RealizePop / PnL** `Components/Animations/PnLCelebrationOverlay.swift` | Kâr/zarar kutlaması + `THE FIRST FALL` / `THE FIRST EDGE` + ders cümlesi | Pozisyon kapanınca | Ödül ya da ders — ikisi de kişisel | **Hero shot #6.** "it is going to hurt more" görsel karşılığı |
| **Quantum Forge** `View/Main/Forge/QuantumForgeView.swift` | Item yükseltme; olasılık peşin gösterilir, %100 yol var | Yan menü > Trade-Forge | Kumar değil hesap | Şeffaflık kanıtı olarak kullanılabilir |
| **StreakHub (LFA Hub)** `View/Main/Streak/StreakHubView.swift` | Streak hero, zincir/bonus, drop analizi, 7 rank rozeti | Yan menü, LFA sticky header | Momentum panosu | Disiplin anlatısı |
| **Onboarding s.5** `View/Onboarding/Onboarding.swift:275-350` | `THREE PATHS · EARN ONE` — üç dünya sıralı reveal | İlk açılış | Seçim ve adanma | **App Store slide'ı için hazır** |
| **ReaderLoadingView** `NewComponents/Common/ReaderLoadingView.swift` | Siyah zemin + Matrix yağmuru + "The Reader on The Keyboard" silüeti | Her navigasyon yüklemesi | Marka mührü | Marka kimliği görseli; statik screenshot'ta bile okunur |
| **PurchaseScreen** `View/Main/Purchase/PurchaseScreen.swift` | Abonelik / GOLD / paketler | Yan menü, GOLD çipi, çeşitli CTA | Değer sunumu | ⚠️ Bölüm 10 + 11 |
| **OrderHub** `View/Main/OrderHubView.swift` | Doktrin toplulukları, haftalık Convergence, Feed | Yan menü > Orders | Aidiyet | ✅ **Flag AÇIK ve canlı.** Üyelik kuşanılan doktrinden türer → tohumlanmış içerik gerekmez; kuşanmış her oyuncuda dolu render eder. Topluluk anlatısı serbest |
| **Highway Pass** `View/Main/HighwayPassView.swift` | Sezon geçişi, 50 kademe × 2 şerit | Yan menü, Profile | İlerleme otobanı | ✅ **Flag AÇIK, sezon aktif, premium şerit bağlı ve satılabilir** ($4.99 — Bölüm 10.1) |
| **VIP Hub** `View/Main/VIP/VIPStatusView.swift` | Ömürlük rank + aktif perk'ler | Yan menü > Marketplace | Statü | Perk'ler **yalnız kozmetik + GOLD stipend** — pay-to-win DEĞİL |
| **Live Events** `View/Main/LiveEventCalendarView.swift` | Turnuva takvimi + detay + leaderboard | Yan menü > Daily | Etkinlik | ✅ **Flag AÇIK; 3 etkinlik ACTIVE ve güncel** (`trading_cup_launch`, `lfa_tournament_launch`, `double_yield_weekend`) |
| **Dōjō / FightArena** `View/Main/Games/FightArena/` | PARRY/ART/STRIKE bout, duruş odası, kata merdiveni | **Activity > GAME MODULES kartı** (`NewComponents/Activity/GameModulesCard.swift:21` → `pushGamesHub()`). ⚠️ Yan menüdeki Fun-Games satırları (Merge-Fall / Mine-Rift / Fight-Arena) `isLocked: true` + boş action'dır → **oradan ERİŞİLEMEZ** (`Components/MainTab/SideMenuView.swift:170-174`) | Yeni oyun modu | Yol haritası materyali |
| **Graphics Settings** `Components/Settings/GraphicsSettingsView.swift` | 5 kalite preset + 7 efekt toggle + FPS sayacı | Settings | Kontrol ve dürüstlük | "Enerji bütçeni sen seç" — teknik kalite kanıtı |

**Screenshot alırken zorunlu koşullar (kritik, atlanırsa görseller sönük çıkar):**
- **Doktrin kuşanılmış hesap şart.** Kuşanılmamışsa 87 ayrı yüzeydeki `DoctrineAtmosphere` nötre düşer, dünya sönük görünür.
- En fotojenik hat: **TEMPEST** (cyan `#35E0FF`); en sıcak: **TETSU** (turuncu `#E0562B`).
- **5/5 set + Primal tier item** aynı karede = altın + dönen kenar + taç.
- Efekt ayarı **Ultra** (intensity 1.3) → flash/glow/shake maksimum.
- FPS HUD kapalıdır (`FpsDebug.on = false`) — screenshot'a girmez.

**Screenshot için ZAYIF ekranlar (kullanma):** boş pozisyon listesi (içinde `"No postitions found."` yazım hatası canlı), boş arama ekranı, Settings/AccountInfo/Notifications jenerik listeleri. ~~ve **TP/SL sheet'i** (arayüz çalışıyor görünür ama backend no-op — Bölüm 3.3)~~ *(2026-09-04: TP/SL sheet'i bu listeden çıktı — aşağıdaki düzeltme)*.

**Düzeltme (eski bir yanlış):** Orders ve Live Events **artık zayıf ekran değildir** — ikisinin de flag'i AÇIK, ikisi de içerikli render ediyor ve **screenshot için GÜÇLÜ adaylardır** (Orders = aidiyet/Convergence tablosu; Events = turnuva takvimi). Ayrıca flag kapalıyken bile bu ekranlar "tamamen boş" değildi: tasarlanmış, açıklayıcı bir `unavailableState` render edilir (`OrderHubView.swift:546`, `LiveEventCalendarView.swift:195`).

**Düzeltme (bayat bulgu — 2026-09-04):** **TP/SL sheet'i artık zayıf ekran değildir** — sunucu seviyeyi yazar ve tetikler (Bölüm 3.3). Screenshot'a girecekse SIMULATED filigranlı Pro kadrajı içinde, **pozisyon** TP/SL'i ile (emir TP/SL'i kapalı, kadrajda yok) ve Bölüm 11.6'nın şartlı sınırlarıyla; ana mesaj değil, ikincil kare (canlıda ilk gerçek tetikleme ölçülene dek).

---

## 6. Görsel deneyim talimatları

Tasarım dilinin kanonik adı: **RDL — Reader Design Language.** Renk merkezi: `ROOT/CryptoHighway/Extensions&Enums/Color.swift`.

### 6.1 Renk

| Katman | Token | Hex |
|---|---|---|
| Ana marka | `brandCyan` | `#2DD4A8` |
| | `brandBlue` | `#60A5FA` |
| | `brandPurple` | `#8B5CF6` |
| | `brandAmber` | `#F59E0B` |
| | **`brandGold`** | `#FFD700` |
| Zemin | `deepNavy` | `#0A1128` |
| | `bgDeepEnd` | `#1A2345` |
| İşlem semantiği | `brandGreen` (long/buy) | `#10B981` |
| | `brandRed` (short/sell/kayıp) | `#EF4444` |
| Tier | Paragon / Ancient / Primal | `#3B82F6` / `#F97316` / `#EF4444` |
| Coin | BTC / ETH / SOL | `#F7931A` / `#627EEA` / `#9945FF` |
| Kimlik hatları | BUSHIDŌ / TEMPEST / TETSU | `#D9A441` / `#35E0FF` / `#E0562B` |

**PAZARLIKSIZ RENK KURALI:**
> **`brandGold` (#FFD700) YALNIZCA KAZANILAN ŞEYLER İÇİNDİR.** Satın alınan GOLD **amber** (`#F59E0B`) gösterilir. Bu, sinyal dürüstlüğüdür ve oyunda zaten uygulanır (`PackRevealHost`, `IdentityShowcaseCard`). Pazarlama görsellerinde de aynı ayrım korunur: **para ile alınan hiçbir şey altın renkte gösterilmez.**

### 6.2 Tipografi

- **Gövde:** Inter (`ROOT/CryptoHighway/Fonts/inter/`, 18 ağırlık)
- **Kimlik katmanı (asıl karakter):** `.system(design: .monospaced)` — SF Mono. Kodda **549 kullanım.**
- **Kanonik damga kalıbı:** mono, `weight: .black`, `tracking(2–4)`, BÜYÜK HARF.
  Örnekler: `◇ SET COMPLETE ◇` · `THE CHRONICLE` · `▲ NEW` · `◆ THE ◆` · `CHAIN COMPLETE`
- **Damga glifleri (kanon):** `◇ … ◇` = tören · `◆ … ◆` = rank/statü · `▲ NEW` = taze rekor
- Tüm mono metin `.tracking(2-4)` ile küçük ölçekte okunur → **App Store thumbnail'inde çalışır.**

**Pazarlama talimatı:** Landing page ve reklam görsellerinde eyebrow/etiket/sayı katmanı **mono + tracking + uppercase** olacak; gövde metni Inter. Bu ikili ürünün parmak izidir.

### 6.3 Kart ve çerçeve dili

- Ölçek referansı: 393×852 (iPhone 15/16 Pro) — `ROOT/CryptoHighway/Utils/Normalize.swift`, 2.862 çağrı.
- **Tier çerçevesi** (`Components/Common/TierFrameView.swift`): Standard (düz) → Paragon (gem'li) → Ancient → **Primal Ancient** (3sn dönen açısal gradyan kırmızı→turuncu→altın + 1.5sn nabız + taç ikonu).
- **Kimlik motifleri:** BUSHIDŌ = kapanmamış ensō halkası + kırmızı mühür · TEMPEST = kırık şimşek + mor kıvılcım · TETSU = demir çubuk + kor.
- Item ikonları **pixel-art SVG**, 87 imageset (`Assets.xcassets/Images/items/`). Kimlik item'larının tier varyantları var.

### 6.4 Kutlama ve geri bildirim dili

**Altın standart (kanon):** oyundaki HER görsel geri bildirim, Pro'da pozisyon kapanınca ekranın ortasında çıkan **`$+5` pop**'unun aynı dilini konuşur. Motor: `Components/Animations/PnLCelebrationOverlay.swift` (802 satır).

Şiddet merdiveni: `subtle / medium / strong / massive` → font 28/34/40/46, flash 0.08→0.35, glow 4→22.
Anlatı alanları: `lessonLine` (ders cümlesi), `heatBand` (`×3 ASCENDING` / `×5 UNCHAINED` / `×8 UNSTOPPABLE`), `firstHurt` = **THE FIRST FALL**, `firstTriumph` = **THE FIRST EDGE**.
Finisher: **Deed Stamp** — BUSHIDŌ tek çapraz katana / TEMPEST çatallı şimşek / TETSU yatay örs darbesi.

**Pazarlama talimatı:** Reklam videosunda kutlama anını göstereceksen bu dili kullan: **merkezde mono kahraman metin + tam ekran renk flaşı + tek atışlık mühür.** Konfeti, parlak parçacık yağmuru, jenerik "level up" dili **yasak** — ürünün estetiği ile çakışır.

### 6.5 Ses ve haptik

- 43 ses dosyası (`ROOT/CryptoHighway/Audio/`), yönetici: `Service/SFXManager.swift`.
- **Miks hiyerarşisi:** fısıltı 0.28 (adım/sekme) → alçak 0.38 → atak 0.35 (5 ses kanalı) → orta 0.55 → yüksek 0.72 → **zirve 0.88** (Paragon/Ancient/Primal ekipman).
- **identitySting:** 15 kimlik item'ının her birinin kendi leitmotifi var.
- Ambiyans: ekran başına döngü, 1.2sn çapraz geçiş; kullanıcı başka müzik dinliyorsa **hiç başlamaz.**
- Haptik: 8 olay tipi, kullanıcı ayarından kapatılabilir.

### 6.6 Hareket ve performans bütçesi

**Bu ürünün pazarlıksız teknik sözü: 120Hz ProMotion'da sabit akıcılık, minimum enerji.**

- Ana thread bütçesi: 8.33 ms.
- Oyuncunun kontrolü var: 5 kalite preset (`lowPower / balanced / medium / max / ultra`), 7 bireysel efekt anahtarı, yoğunluk kaydırıcısı, opsiyonel FPS sayacı (`Components/Settings/GraphicsSettingsView.swift`).
- Panel cihazın **gerçek** maksimum yenileme hızını gösterir — ekranın başlığı bir **"dürüstlük sözleşmesi"**dir.

**Pazarlama talimatı:** "60 FPS", "120 FPS garantili" gibi rakam iddiaları **kurulmaz** (cihaza ve ayara bağlıdır). İzinli çerçeve: *"Efektlerin ne kadar yakacağını sen seçersin — ayarlar dürüsttür."*

### 6.7 YAPILMAYACAKLAR (görsel)

- ❌ Konfeti, jenerik dopamin efektleri, "casino" ışıkları
- ❌ Satın alınan içeriğin altın (`brandGold`) renkte gösterilmesi
- ❌ Gerçek borsa arayüzü taklidi ya da gerçek broker markası çağrıştıran görseller
- ❌ Para simgesi ($, €, ₺) ile oyun içi kazanç gösterimi — oyunun para birimleri **P1X** ve **GOLD**'dur
- ❌ Yazım hatası olan ekranların ya da `unavailableState` (flag kapalı) durumlarının screenshot'ı *(2026-09-04: **TP/SL sheet'i** bu listeden çıktı — Bölüm 3.3/11.6 damgası; emir TP/SL'i zaten ekranda yok)*
- ❌ Doktrin kuşanılmamış hesapla çekilmiş screenshot (dünya sönük çıkar)
- ❌ Çocuk figürü, çocuk çizgi film estetiği, oyuncak dili (yaş sınıflandırması 17+)

---

## 7. Tutorial ve onboarding

### 7.1 Bugün nasıl çalışıyor

**Coachmark motoru:** `ROOT/CryptoHighway/Components/Tutorial/CoachmarkEngine.swift` (632 satır). Ekranın üstüne koyu bir perde iner, öğretilecek eleman **delik açılarak** aydınlatılır, yanında kart çıkar. Vurgu rengi **kuşanılan doktrinin rengidir.**

**9 ekran / 30 adım:**

| Ekran | Adım | Ne öğretir |
|---|---|---|
| LFA Play | 5 | odak odası → atak → ultimate → omegatsu → skor & drop |
| Terminal | 5 | pair seç → yön değiştir → item'lar → aksiyon → mağaza |
| Pro | 6 | coin → grafik → attack → aksiyon → reinforce → sekmeler |
| Streak | 3 | hero → drop → oyna |
| Forge | 2 | hero → rehber |
| Activity | 3 | hero → navigasyon → çekirdek |
| Profile / Wallet / CryptoEquip | 2+2+2 | cüzdan, envanter, barbell, ekipman slotları |

Türkçe + İngilizce destekli (`CoachmarkText.tr`). Her tur ekranının başlığında ⓘ **tekrar oynat** düğmesi var — tutorial'lar kalıcıdır, bir kez kaçırılıp kaybolmaz.

**Ayrıca:**
- **Tutorial Hub** (`View/Main/Tutorials/TutorialHubView.swift`): LFA / Streak / Quantum Forge / Tier System / Subscription rehberleri
- **Welcome Carousel** (post-auth 3 panel): güven → kalp → tempo
- **Keyboard duvarı ders anlatımı** (`LongShortSheet.swift:341-406`): "THE ROAD OF THE KEYBOARD" — kaldıraç merdiveni 1x → 11x → 1011x → 11011x, "Equip Keyboard" CTA'sı ile çıkmaz sokak değil

**Pedagojik ilke (doktrinden):** metnin işi öğretmek değil, **oyuncunun yaşadığını isimlendirmek**. Bu yüzden coachmark'lar kısa; asıl öğretmen mekaniğin kendisidir.

### 7.2 Pazarlama materyalinde nasıl anlatılır

**Kurulacak cümleler:**
- "Oyun sana ders anlatmaz. Yaşatır, sonra adını koyar."
- "Her tutorial tekrar açılabilir — hiçbir şey bir kere kaçırılıp kaybolmaz."
- "İlk 60 saniyede tek bir şey öğrenirsin: dokun. Gerisi zincirdir."

**Kurulmayacak cümleler:**
- ❌ "Trading öğretir / trader olursun" → Bölüm 11
- ❌ "Ders programı / kurs / sertifika" → ürün bir eğitim kurumu değil, bir oyundur

---

## 8. Landing page talimatı

Domain: `cryptohighway.app` (destek + pazarlama URL'si). Privacy/Terms `api.cryptohighway.app/privacy` ve `/terms` adreslerinde canlı.

> ⚠️ **KAYNAK UYARISI (düzeltme).** Yayındaki Privacy/Terms sayfalarının kaynağı **`ROOT/AppStoreSubmission/privacy-policy.html` / `terms-of-use.html` DEĞİLDİR.** O dosyalar repo'da duran, **canlı olmayan taslaklardır.** Canlı sayfalar `SERVER/src/features/app/legal.route.ts` içinde **inline template string** olarak üretilir ve `SERVER/src/app.ts:149`'da (`app.use('/', legalRouter)`) mount edilir. **Ajan hukuki metinden alıntı yapacaksa, ekran görüntüsü alacaksa ya da landing page'e metin taşıyacaksa kaynak yalnızca `legal.route.ts`'tir (ya da canlı URL'nin kendisi).** İki kaynak birbirinden ayrışmış olabilir; HTML dosyalarına dayanan bir alıntı yanlış olabilir.

### 8.1 HERO

**Görsel:** LFA Play boss fazı — `STOP COUNTING / JUST ATTACK` karesi. Doktrin kuşanılmış, TEMPEST hattı, Ultra efekt. Alternatif: Dōjō ritüeli karesi.

**Kurulacak metin:**
```
TRAIN YOUR MIND & MARKETS
Laser Focus Again.
Önce zihnini eğit. Sonra iki sınav alanında dene.
[ App Store'dan indir ]
```

**Hero altı zorunlu satır (küçük ama görünür):**
```
100% simulated. Virtual currency only. No real money, no real trading.
```

**Kurulamaz:** "Kripto kazan", "yatırım öğren", "trader ol", "gerçek piyasada kazanmaya hazırlan".

### 8.2 KANIT (neden bu var)

Kurucunun cümlesi, tırnak içinde, mono tipografiyle:
```
"Binlerce insan bana kitap yaz diyor; ben oyun yazdım.
 Çünkü okuyup anlamak, öğrenmek sayılmıyor.
 Öğrenmenin tek yolu denemek."
                          — The Reader of True Mind Education
```
Yanında: *"Özel değilim. Bu eğitimle geliştirdim."* → aktarılabilirlik kancası.

**Görsel:** ReaderLoadingView (siyah + Matrix yağmuru + Reader silüeti). Marka mührü.

### 8.3 ÜÇ EĞİTİM (sayfanın omurgası — üç blok, bu sırayla)

**Blok 1 — GERÇEK ZİHİN EĞİTİMİ**
Görsel: LFA boss fazı / CHAIN COMPLETE töreni.
Metin: combo = sürdürülen dikkat · 1.9 saniye = dalgınlığın bedeli · Omegatsu = akış penceresi · streak = momentumun görünür seviyesi.
Kanonik cümle: **"Odaklanmak kalıcı bir hâl değil. Sürekli yapılması gereken bir iş."**

**Blok 2 — EŞYA TİCARETİ EĞİTİMİ (Terminal)**
Görsel: Terminal emir defteri + Merchant Zone.
Metin: gerçek bir emir defteri, fiyat-zaman önceliği, spread okuma, kendi fiyatını koyma, komisyon yok, para basılmaz.
Kanonik cümle: **"Fiyatı sen koyarsın. En ucuz olan önce dolar. Gerisi rekabettir."**

**Blok 3 — KRİPTO BORSA EĞİTİMİ (CryptoMarket)**
Görsel: Pro ekranı — **SIMULATED filigranı görselde MUTLAKA okunur olacak.**
Metin: kaldıraç seçilmez, kazanılır (klavye seviyesi); tek pozisyon sermayenin %10'unu aşamaz; likidasyon gerçektir (oyun içinde).
Kanonik cümle: **"Kaldıraç bir ayar değil. Hak edilmiş bir yetki."**
Blok altı zorunlu: `Simulated trading only. Live BTC/ETH/SOL prices are aesthetic context. Not investment advice.`

### 8.4 SOSYAL KANIT

⚠️ **Bugün gerçek kullanıcı yorumu, indirme sayısı ya da başarı hikâyesi YOKTUR. Uydurulamaz.**

İzinli kanıt biçimleri:
- **Ürün içi kanıt görselleri:** leaderboard, THE CHRONICLE anıtı, streak rozetleri, Orders Convergence tablosu
- **Kurucu kanıtı:** doktrinin kendi tutanağı (§2 "planladım, denedim ve çalışıyor")
- **Şeffaflık kanıtı:** "P1X asla satılmaz", "Forge olasılığı peşin gösterilir, %100 garantili yol vardır", "loot box yok"

Bu üçüncüsü aslında **en güçlü sosyal kanıttır** çünkü sektörün tersini yapıyor. Ayrı bir "GÜVEN" bloğu hak eder:
```
P1X asla satılmaz — sadece oynayarak kazanılır.
Loot box yok. Kumar yok.
Her yükseltmenin başarı ihtimali önceden gösterilir; her zaman %100'lük bir yol vardır.
Kazanılan altın renklidir; satın alınan değildir. Sinyaller dürüsttür.
```

### 8.5 CTA

Tek birincil CTA: **App Store indirme.**
CTA üstü cümle: *"Bir zincir tamamla. Adını sonra koyarız."*
CTA altı: yaş sınıflandırması (17+), Privacy, Terms linkleri.

### 8.6 Görsel kaynak tablosu (hangi görsel nereden)

| Sayfa bölümü | Ekran | Dosya |
|---|---|---|
| Hero | LFA boss fazı | `View/Main/Game/LFAPlayView.swift:219-370` |
| Kanıt | ReaderLoading | `NewComponents/Common/ReaderLoadingView.swift` |
| Blok 1 | CHAIN COMPLETE | `Components/LFAGame/LFAOmegatsuResultHost.swift` |
| Blok 2 | Terminal | `View/Main/Terminal/NewTerminalView.swift` |
| Blok 3 | Pro (filigranlı) | `View/Main/Terminal/CryptoView.swift:140-155` |
| Kimlik | CharacterHeroCard | `NewComponents/Activity/CharacterHeroCard.swift` |
| Koleksiyon | ItemStageView | `View/Main/Profile/ProfileSubViews/ItemStageView.swift` |
| Seçim/adanma | Onboarding s.5 | `View/Onboarding/Onboarding.swift:275-350` |

---

## 9. Mesaj çerçevesi ve ton

### 9.1 Tonun üç yasası

1. **Tutanak dili, vaaz dili değil.** Doktrin yaşanmış bir pratiğin kaydıdır. "Sen de yapabilirsin!" değil, "bu denendi, ölçüldü, tuttu".
2. **Integrity çerçevesi.** Bu üründe savaş/saldırganlık/düşman dili kullanılmaz. Kullanılan çerçeve: **bütünlük (integrity), doğruluk (correctness), hijyen, kullanıcıya özen.** ("Attack" kelimesi oyun içi mekanik adıdır — pazarlamada bir kişiye/kuruma karşı kullanılmaz.)
3. **Duygu yönetilmez, odak yönetilir.** *"I don't care if I cry or not. I only care what I have laser focused."* Ürün sakinleştirme vaat etmez.

### 9.2 Kanonik cümleler (birebir korunur, İngilizce kalır)

```
LASER FOCUS AGAIN
STOP COUNTING. JUST ATTACK.
IT IS GOING TO HURT MORE.
Only movement doesn't lie.
Stillness is speed.                      (BUSHIDŌ)
Don't measure the storm. Be the storm.   (TEMPEST)
It is going to hurt more.                (TETSU)
Train your mind with True Mind Education.
```

Nirvana cümlesi (ileri seviye, **birebir korunacak**, bağlamsız kullanılmaz):
```
Infinite Time balanced with intentional momentum makes The Mind
a devised illuminator in any realm, of eternity witness.
```

### 9.3 Türkçe pazarlama cümleleri (kurulabilir)

- "Önce zihnini eğit. Sonra iki sınav alanında dene."
- "Odaklanmak bir hâl değil, bir iştir. Yeniden. Ve yeniden."
- "Vazgeçmek bu oyunda bir sayı değil. Taban her zaman 1."
- "Sayma. Sonra sayarsın."
- "Biriktirdiğin şey para değil — taşıyabildiğin ağırlık."
- "Kaldıraç bir ayar değil, kazanılmış bir yetki."

### 9.4 Ne söylenmez (ton düzeyinde)

- ❌ "Mutlu ol", "rahatla", "stresini at" → doktrin bunu açıkça reddeder
- ❌ "Hayatını değiştir", "finansal özgürlük", "başarı formülü"
- ❌ "Kişisel gelişim", "life coach", "mindfulness"
- ❌ Kurucunun şahsi anlatılarının (sakatlık, uykusuzluk, 10.000 gecesi) pazarlama malzemesine dönüştürülmesi — bunlar tutanaktır, reklam değildir. **Bölüm 14'te The Reader'ın onayına bağlı.**
- ❌ Rakip küçültme, "diğer app'ler seni uyutuyor" tarzı saldırgan karşılaştırma

---

## 10. Para-kazanma haritası

**Temel yasa:** oyun içi kazanç para birimi **P1X asla satılmaz.** Bu kod düzeyinde birden çok yerde zorlanır (abonelik grant tablolarının tümünde `p1x: '0'`, satın alma kataloğunda yalnız GOLD, marketplace'te GOLD listelenemez, paywall metninde açık yazar: *"P1X is earned only by playing — never sold"*).

### 10.1 Satılan ürünler (StoreKit)

| Ürün | Tip | USD |
|---|---|---|
| `sub.basic` | Abonelik (aylık) | 0.99 |
| `sub.premium` | Abonelik | 1.99 |
| `sub.pro` | Abonelik | 8.99 |
| `sub.ultimate` | Abonelik | 44.99 |
| `gold_tier_1` | Tüketilebilir · 1.000 GOLD | 0.99 |
| `gold_tier2` | Tüketilebilir · 5.000 GOLD | 4.99 |
| `gold_tier3` | Tüketilebilir · 25.000 GOLD | 9.99 |
| `pack.starter` | Tek seferlik paket | 4.99 |
| `pack.starter099` | FIRST STEP (500 GOLD + 1 Boost) | 0.99 — **prod'da `active: true`, canlı** (Offers Rail açık) |
| `pack.season1_premium_pass` | **Highway Pass premium şeridi** (`season_launch_1__premium_pass`) | **4.99 — prod'da `active: true`, bağlı ve satılabilir** |
| `pack.founder` | Genesis Founder (5.000 GOLD + FIRE_MASTER + 5 Boost) | 4.99 — `active: false` (**bilerek pasif**, pazarlamada yer almaz) |

_Tam ürün kimlikleri `com.cryptohighway.` ön ekiyle kullanılır (ör. `com.cryptohighway.pack.hpremium.s1`)._

Abonelikler oyun içi GOLD, ekipman ve pasif bonuslar verir. **Hiçbiri P1X vermez.**

### 10.2 Faz sistemleri ve flag durumu

⚠️ **Flag durumu değişkendir. Tek doğru kaynak canlı `FeatureFlag` tablosudur. Repo'daki `LAUNCH_FLAGS_RUNBOOK.md` BAYATTIR — ona güvenilmez.** Aşağıdaki tablo **2026-08-03 tarihinde canlı prod'a karşı doğrulanmış** okumadır (bu turda yapılan açılışlar dahil):

| Sistem | Flag | Durum (2026-08-03, canlı) | Pazarlamada kullanılabilir mi |
|---|---|---|---|
| Daily Return (28 gün, 207 GOLD + 5 scroll) | `DAILY_ENABLED` | **AÇIK** | ✅ Evet |
| Quests (günlük görevler) | `QUESTS_ENABLED` | **AÇIK** | ✅ Evet |
| Highway Pass (sezon, 50×2 kademe) | `SEASON_ENABLED` | **AÇIK** · `season_launch_1` aktif · premium şerit **bağlı ve satılabilir** | ✅ Evet — ücretsiz **ve** premium şerit anlatılabilir |
| VIP (ömürlük rank + kozmetik perk) | `VIP_ENABLED` | **AÇIK** | ✅ Evet — "pay-to-win değil, kozmetik + GOLD stipend" |
| Offers Rail (kişiselleştirilmiş teklifler) | `OFFERS_ENABLED` | **AÇIK** · aktif teklifler: `starter_099` ("FIRST STEP", 168 saatlik pencere, `requiresNoPurchase`) ve `gold_best_rate` ("GOLD · BEST RATE") | ✅ Evet — **anchor/üstü çizili fiyat dili kullanılmadan** (aşağıya bak) |
| Live Events (turnuvalar) | `EVENTS_ENABLED` | **AÇIK** · **3 etkinlik ACTIVE ve güncel**: `trading_cup_launch`, `lfa_tournament_launch`, `double_yield_weekend` | ✅ Evet |
| Doctrine Orders (topluluklar) | `ORDERS_ENABLED` | **AÇIK** · üyelik kuşanılan doktrinden türer → tohumlanmış içerik gerekmez, kuşanmış her oyuncuda canlıdır | ✅ Evet |
| Rewarded Ads | `ADS_ENABLED` | **KAPALI** — bilerek en sona bırakıldı; AdMob hesabı + SDK entegrasyonu **kullanıcı adımıdır**, iOS'ta reklam SDK'sı yok | ❌ Hayır — flag açılsa bile hiçbir şey olmaz |
| Reforge Trial | `REFORGE_TRIAL_ENABLED` | **KAPALI** — kod hazır ama karanlıkta | ❌ Hayır |
| TME Streak (doktrin streak sistemi) | `TME_ENABLED` | **KAPALI** — yeni temel, **kablosuz** (route/cron/iOS yok) | ❌ Hayır |

**Kesin kural (değişmedi):** Flag'i KAPALI bir özellik pazarlamada, screenshot'ta, landing page'de, App Store metninde **yer alamaz.** Bugün bu kural yalnızca **ADS, REFORGE_TRIAL ve TME**'yi kapsar. Flag kapalıyken ekranlar "tamamen boş" render etmez; tasarlanmış bir `unavailableState` gösterirler (`OrderHubView.swift:546`, `LiveEventCalendarView.swift:195`) — ama bu ekranlar yine de pazarlamaya giremez.

> **Ajan uyarısı:** Bu tablo bir anlık görüntüdür. Yayına çıkmadan önce canlı `FeatureFlag` tablosunu **ve** ilgili içeriğin (`SeasonDefinition` / `LiveEvent` / `OfferDefinition` / `PackDefinition`) `active` durumunu yeniden teyit et. Flag açık + içerik pasif = özellik oyuncuda **yok** demektir.

### 10.3 Etik guardrail'ler (pazarlamanın kozu olarak kullanılabilir)

- ✅ **Loot box YOK.** Forge'da her denemenin olasılığı peşin gösterilir, %100 garantili yol vardır.
- ✅ **Kumar YOK.**
- ✅ **P1X satılmaz.**
- ✅ **VIP pay-to-win değil** — perk'ler kozmetik + GOLD stipend; şemada güç alanı yok, leaderboard skoruna etkisi yok.
- ✅ **Highway Pass premium şeridi P1X vermez.**
- ✅ **Marketplace'te komisyon yok.**
- ✅ **Reklam yok** (bugün itibarıyla; SDK entegre değil).
- ✅ **Anchor (üstü çizili karşılaştırma fiyatı) KULLANILMIYOR.** Offers Rail açılırken **anchor alanları payload'lardan bilinçli olarak ÇIKARILDI** — gerekçe dürüstlüktü. Doğrulanamayan anchor'ı olduğu için `gold_loyalty` teklifi **açılıştan hariç tutuldu**; `starter_pack` ise `PackDefinition`'ı olmadığından hariç tutuldu. Bugün oyuncuya gösterilen hiçbir teklifte referans/üstü çizili fiyat yoktur → **yanıltıcı fiyat karşılaştırması riski bugün YOKTUR** ve bu bir guardrail olarak pazarlanabilir ("indirim tiyatrosu yok").
- ⚠️ **İleriye dönük not (bugünkü bir sorun değil):** Gelecekte herhangi bir teklife anchor fiyat **eklenirse**, AB Omnibus fiyat şeffaflığı kuralı devreye girer (referans fiyatın son 30 günde gerçekten uygulanmış olması gerekir). Anchor eklenmediği sürece bu kural tetiklenmez.

---

## 11. UYUM SINIRLARI — pazarlama ajanının ASLA yapmayacakları

> **Bu bölüm pazarlıksızdır. Bir ihlal App Store submission'ını riske atar ve kullanıcı güvenini bozar.**
> App Store kategorisi: **Games → Simulation** (ikincil: Casual). Yaş sınıflandırması: **17+**.
> Bundle: `com.pcs.cryptohighway` · Yayıncı: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ.

### 11.1 SİMÜLASYON ÇERÇEVESİ (ihlal edilemez)

- Oyun **%100 simülasyondur.** Gerçek işlem, gerçek para, gerçek yatırım, gerçek kripto sahipliği **YOKTUR.**
- **"SIMULATED" çerçevesi her yerde korunur.** Fiyat gösteren her pazarlama görselinde simülasyon ifadesi okunur olmalıdır.
- ❌ Gerçek para kazanma, gerçek yatırım, gerçek ticaret **ima edilemez.**
- ❌ "Para yatır", "para çek", "cash out", "bakiye", "portföy değeri" gibi gerçek finansal işlem dili **kullanılamaz.**
- ❌ Gerçek bir borsa/broker ile ortaklık, yakınlık ya da benzerlik **ima edilemez.**

### 11.2 YATIRIM TAVSİYESİ YASAĞI

- ❌ Yatırım tavsiyesi verilemez veya ima edilemez.
- ❌ "Sinyal", "al/sat önerisi", "kazandıran strateji", "piyasayı yenmeyi öğren" **kullanılamaz.**
- BTC/ETH/SOL fiyatları (Binance halka açık veri) **yalnızca estetik bağlamdır.** Pazarlama bunu "canlı piyasa erişimi" ya da "gerçek zamanlı trading" olarak sunamaz.
- ❌ "Trader olursun", "gerçek piyasaya hazırlar", "finansal okuryazarlık sertifikası" — hepsi yasak.

### 11.3 OYUN İÇİ PARA

- **P1X gerçek parayla SATILMAZ.** Bu cümle ters çevrilemez, yumuşatılamaz, "şimdilik" diye nitelenmez.
- GOLD satın alınabilir ama **gerçek dünya değeri yoktur, dışarı aktarılamaz, geri çevrilemez.**
- ❌ **Kumar yok, loot box yok.** "Şansını dene", "kutu aç", "çevir kazan" dili kullanılamaz.

### 11.4 KAZANÇ VAADİ YASAĞI

- ❌ "Zengin olursun", "para kazanırsın", "gelir elde edersin", "ekstra kazanç" — **kesinlikle yasak.**
- ✅ **İzinli vaat, tek: zihin eğitimi, odak, disiplin.**
- Doktrindeki "para" ve "zenginlik" ifadeleri **The Reader'ın kendi tutanağıdır ve oyuncuya vaat değildir.** Pazarlama bunları vaade dönüştüremez.

### 11.5 KİTLE VE YAŞ

- ❌ **Çocuklara yönelik pazarlama yok.** Çocuk figürü, oyuncak estetiği, okul/çocuk kanalı hedeflemesi yok.
- Yaş sınıflandırması **17+**; kayıt sırasında doğum tarihi kapısı var (`StartView.swift`).
- Reklam hedeflemesi 17+ olarak sınırlanır.

### 11.6 GERÇEĞE SADAKAT

- ❌ Kapalı flag'li özellik pazarlanamaz (Bölüm 10.2 — bugün: ADS, REFORGE_TRIAL, TME).
- ⚠️ **Take-Profit / Stop-Loss — şartlı serbest (2026-09-04 damgası; eski metin: "mutlak yasak").** 2026-08-03'teki gerekçe (backend gövdeyi atıyor, şemada alan yok) bugün yanlış: sunucu seviyeyi yazar ve tetikler, kod ve kolonlar prod'da (Bölüm 3.3). Kalan sınır Bölüm 11.1-11.4'tür: TP/SL yalnız **simüle pozisyonun aracı** olarak anlatılır ve gösterilir; **"koruma", "sermayeni koru", "otomatik risk kesme", güvence/gerçek-para/broker imalı cümle KURULAMAZ**; "kaybını sınırla" ancak "sanal bakiyende" bağlamıyla. **Emir (limit) TP/SL kapalıdır — gösterilmez.** Canlıda ilk gerçek tetikleme ölçülene dek (bugün 0/673) TP/SL ana mesaj yapılmaz. Damga SKILL kararıdır, The Reader tek kelimeyle geri alır.
- ❌ **Rewarded ads pazarlanamaz** — SDK yok, flag kapalı.
- ❌ Sahte kullanıcı yorumu, sahte indirme sayısı, sahte başarı hikâyesi üretilemez.
- ✅ "Long/Short" anlatımı serbest (2026-09-04 damgası; eski metin: "kurulamaz"): yön sözlüğü düzeltildi (Bölüm 3.3) — LONG yükselişte, SHORT düşüşte kazanır; ekran ve sunucu aynı sözlükte. Cümle Bölüm 11.1 çerçevesinde kurulur: **"simüle piyasa mekaniği"**; "gerçek piyasa" kelimesi yalnız fiyat kaynağı (canlı Binance fiyatı) için.

### 11.7 ZORUNLU İFADELER (fiyat/işlem gösteren her materyalde)

```
Simulated trading. Virtual in-game currency only. No real money, no real trades,
no deposits or withdrawals. Live BTC/ETH/SOL prices are aesthetic context only.
Not financial advice.
```
Türkçe:
```
Simüle ticaret. Yalnızca oyun içi sanal para. Gerçek para, gerçek işlem,
para yatırma veya çekme yoktur. Canlı BTC/ETH/SOL fiyatları yalnızca
atmosferik bağlamdır. Yatırım tavsiyesi değildir.
```

Ürün içinde bu çerçeve zaten uygulanıyor: ilk açılışta kapatılamaz disclaimer (EN+TR), Pro'ya ilk girişte SimulationNoticeSheet, grafikte kalıcı filigran, her fiyat yüzeyinde inline footer, kervan altında "Virtual content only — no real-world value."

---

## 12. Repo haritası

### 12.1 iOS — `ROOT` = `/Users/ustareader/Documents/CryptoHighwayIOS`

```
Doctrine/                      ← ÜRÜNÜN RUHU. Önce burayı oku.
  TRUE_MIND_EDUCATION.md         ana doktrin (603 satır, canlı belge)
  TME_STREAK_DESIGN_V5.md        doktrin-native streak tasarımı — ★ EN GÜNCEL (V4'ün yerine geçer)
  TME_REVISION_DELTA.md          V-sürümleri arasındaki revizyon farkı
  TME_STREAK_DESIGN{,_V2,_V3,_V4}.md tarihsel kayıt (V4 artık geçerli sürüm DEĞİL)
  TME_DESIGN_VERDICTS{,_R2..R5}.md tasarım kararları
  EXTRACTION_LOG.md              doktrin kazı tutanağı

AppStoreSubmission/            ← ONAYLI PAZARLAMA METİNLERİ (buradan başla)
  app-store-metadata.md          App Store başlık/subtitle/açıklama, EN + TR
  review-notes.md                Apple review notları
  privacy-policy.html            ⚠️ CANLI DEĞİL — repo taslağı. Canlı kaynak: SERVER/src/features/app/legal.route.ts
  terms-of-use.html              ⚠️ CANLI DEĞİL — repo taslağı. Canlı kaynak: SERVER/src/features/app/legal.route.ts

CryptoHighway/
  View/                        ekranlar (ana ekranlar burada)
    Main/Game/LFAPlayView.swift        LFA — oyunun kalbi
    Main/Terminal/NewTerminalView.swift Terminal
    Main/Terminal/CryptoView.swift      CryptoMarket (Pro)
    Main/Activity/ActivityView.swift    karakter merkezi
    Main/Purchase/PurchaseScreen.swift  paywall
    Onboarding/Onboarding.swift         5 sayfa onboarding
    MainTabView.swift                   navigasyon kökü + tüm overlay host'ları
  Components/                  yeniden kullanılan UI + animasyonlar
    Animations/PnLCelebrationOverlay.swift  kutlama motoru (altın standart)
    LFAGame/FocusChamberEnvironment.swift   doktrin dünyası (711 satır)
    LFAGame/LFAOmegatsuResultHost.swift     CHAIN COMPLETE töreni
    Tutorial/CoachmarkEngine.swift          tutorial motoru
    Identity/SetCompletionHost.swift        3 kimlik hattının TEK KAYNAĞI
    Common/TierFrameView.swift              tier çerçeve dili
  NewComponents/               daha yeni UI katmanı
    Activity/CharacterHeroCard.swift        THE CHRONICLE anıtı
    Common/ReaderLoadingView.swift          marka yükleme ekranı
  Routing/MainFlowRouter.swift  tüm navigasyon rotaları (45+ ekran)
  Extensions&Enums/Color.swift  RDL renk merkezi
  Utils/EffectsSettings.swift   performans/efekt ayarları
  Service/SFXManager.swift      ses sistemi
  Audio/                        43 ses dosyası
  Assets.xcassets/Images/items/ 87 pixel-art item ikonu
  Fonts/inter/                  Inter font ailesi
```

### 12.2 Backend — `SERVER` = `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer`

Node.js / TypeScript / Prisma / PostgreSQL / Redis. Prod: **`api.cryptohighway.app`**

```
src/features/
  lfa/                LFA motoru (server-authoritative)
    lfa.config.ts       sabitler: DECAY 1900ms, OMEGATSU 3700ms, drop oranları
    lfa.redis.ts        combo/çarpan/skor state makinesi
    lfa.drop.ts         item düşürme
    lfa.waterfall.ts    drop olasılık şelalesi
  marketplace/engine/matching.engine.ts   emir eşleştirme motoru
  store/item/store.item.service.ts        Terminal listeleme/alım
  leverage/deployment/deployment.service.ts        kripto pozisyonları + kaldıraç kuralları
  leverage/activeMission/liquidation.watcher.ts    likidasyon
  leverage/activeMission/activeMission.controller.ts  pozisyon TP/SL güncelleme (`parseUpdateTpSlBody` + `X-TpSl-Semantics` eski-istemci kapısı; 2026-09-04 damgası — eski not "gövdeyi atıyor" bayat)
  leverage/activeMission/tp-sl.band.ts               geçerli TP/SL bandı (likidasyonun içi; gösterilen sınır = kabul edilen sınır)
  leverage/activeMission/tp-sl.decision.ts           tick'te TP/SL tetik kararı (likidasyon önce)
  app/legal.route.ts                      ★ CANLI Privacy/Terms sayfaları (inline HTML; app.ts:149'da mount)
  market/binance.service.ts               Binance halka açık fiyat akışı
  refinement/refinement.service.ts        Quantum Forge
  purchase/purchase.service.ts            IAP doğrulama + grant
  subscription/grant/tier-grant.config.ts abonelik ödül tablosu (hepsinde p1x:'0')
  season/ quest/ daily-return/ events/ vip/ orders/ offer-engine/  faz sistemleri
  configuration/feature-flag.service.ts   flag motoru
  tme/tme.service.ts                      TME streak — KARANLIK, bağlı değil
src/workers/          decay, fire, leaderboard ödülü, likidasyon
scripts/              seed betikleri (vendor likidite, quest, sezon, event, VIP)
docs/                 API + özellik dokümantasyonu, ASC ürün metinleri
LAUNCH_FLAGS_RUNBOOK.md   ⚠️ BAYAT — canlı FeatureFlag tablosuna güven
glossary.md               terim sözlüğü
```

### 12.3 Okuma sırası önerisi (pazarlama ajanı için)

1. `ROOT/Doctrine/TRUE_MIND_EDUCATION.md` — ruh
2. Bu belge (`ROOT/STRATEGIC_BRIEF.md`) — çeviri katmanı
3. `ROOT/AppStoreSubmission/app-store-metadata.md` — ton referansı ⚠️ **(subtitle ve app adı bu brief ile ÇELİŞİYOR — Bölüm 14/B ve 14/C. Karar verilene kadar "onaylı metin" sayılmaz.)**
4. `ROOT/CryptoHighway/View/Main/Game/LFAPlayView.swift` — kalbi gör
5. `ROOT/CryptoHighway/Components/Identity/SetCompletionHost.swift` — üç kimlik hattı

---

## 13. Sözlük

| Terim | Anlamı |
|---|---|
| **TME** | True Mind Education — kurucunun geliştirdiği zihin eğitimi doktrini. Ürünün felsefi çekirdeği |
| **The Reader** | Kurucunun unvanı: "The Reader of True Mind Education" (Yusuf İslam Aydın) |
| **LFA** | **Laser Focus Again** — hem oyunun ana modülü hem doktrinin birinci disiplini. "AGAIN" = *nasıl?* sorusunu tekrar sor demek |
| **Combo** | Kesintisiz atak zinciri sayacı. Sürdürülen dikkatin sayısal karşılığı |
| **Decay** | 1.9 saniye dokunmazsan combo'nun düşmesi. Dalgınlığın bedeli |
| **Ultimate** | Combo'yu yakıp P1X'e çeviren aksiyon. Geriye 2 combo bırakır |
| **Onegetsu** | 1.000.000 P1X maliyetli özel atak. Ertelenmiş ödül dersi |
| **Omegatsu** | 3.7 saniyelik "boss fazı". Doktrinin **birim hareketi** — bir sınav hareketi = bir Omegatsu fazı |
| **Chain / Zincir** | Normal → Ultimate → Omegatsu dizisinin tamamlanması. Günlük görev budur |
| **Streak** | Ardışık gün sayısı = momentum = görünür zihinsel seviye |
| **P1X** | Oyun içi kazanç para birimi. **Asla satılmaz**, yalnızca oynayarak kazanılır |
| **GOLD** | Oyun içi sanal altın. Kazanılabilir veya satın alınabilir. Terminal'in işlem para birimi |
| **Terminal** | Eşya ticareti ekranı — gerçek emir defteri mekaniği (orta sekme) |
| **CryptoMarket / Pro** | BTC/ETH/SOL simülasyon ekranı (sağ sekme) |
| **Barbell** | Risk yönetim modu: tek pozisyonun teminatı sermayenin %10'unu aşamaz |
| **Keyboard** | Kaldıracı belirleyen item. Kaldıraç = klavye seviyesi + 1. Yoksa pozisyon açılamaz |
| **Quantum Forge** | Item yükseltme sistemi. Olasılık peşin gösterilir; %100 garantili yol vardır |
| **Tier** | Item kalite merdiveni: Standard → Paragon → Ancient → Primal Ancient |
| **Drop** | LFA zinciri sonunda düşen item |
| **RDL** | **Reader Design Language** — ürünün kanonik tasarım dili (renk, tipografi, kart, hareket) |
| **Doktrin hattı / Identity Line** | BUSHIDŌ (*Stillness is speed*), TEMPEST (*Be the storm*), TETSU (*It is going to hurt more*). 5 item toplayınca unvan kazanılır |
| **Order** | Kuşandığın doktrin hattının topluluğu. Haftalık "Convergence" yarışı. **Flag AÇIK ve canlı** — üyelik kuşanılan doktrinden türer, tohumlanmış içerik gerekmez |
| **THE CHRONICLE** | Kişisel rekor anıtı — kaidesi rekor sayısıyla fiziksel olarak büyür |
| **PULSE** | Toplanmayı bekleyen ödül sayacı (sekme rozetinde görünür) |
| **Highway Pass** | Sezon geçişi: 50 kademe × 2 şerit (ücretsiz + premium). **Flag açık, sezon aktif, premium şerit bağlı ve satılabilir ($4.99)** |
| **VIP** | Ömürlük rank + aktif perk sistemi. Perk'ler yalnız kozmetik + GOLD stipend |
| **Daily Return** | 28 günlük giriş ödülü takvimi (toplam 207 GOLD + 5 scroll) |
| **Coachmark** | Ekran üstü nokta atışı tutorial (9 ekran / 30 adım) |
| **RealizePop** | Ürünün kanonik geri bildirim animasyonu — Pro'daki `$+5` pop'u; tüm oyun bu dili konuşur |
| **Feature flag** | Bir özelliği canlıda açıp kapatan anahtar. Kapalı = özellik oyuncuda yok (ekran tasarlanmış bir `unavailableState` gösterir) |
| **Anchor fiyat** | Teklifin yanında gösterilen üstü çizili "eski fiyat". **Bu üründe KULLANILMIYOR** — dürüstlük gerekçesiyle payload'lardan çıkarıldı |

---

## 14. Açık sorular / ajanın karar vermesi gerekenler

Bunları **uydurma**; karar önerisi olarak sun ve onay al.

> **Not:** Bu listenin önceki sürümündeki üç madde **çözülmüştür ve kaldırılmıştır** — (a) "hangi flag'ler lansmanda açık olacak" (OFFERS/EVENTS/ORDERS **açıldı**, Bölüm 10.2), (b) "Highway Pass premium satılabilir mi" (**satılabilir**, Bölüm 10.1), (c) "anchor fiyat Omnibus doğrulaması" (**anchor kullanılmıyor**, Bölüm 10.3), (d) "TP/SL kırık / Long/Short ters" (**ikisi de kapandı**, 2026-09-04 — Bölüm 3.3 damgası; kalan tek not: canlıda ilk gerçek TP/SL tetiklemesi henüz ölçülmedi).

**A. Doktrin metninin görünür kısmı.** Doktrin §12'de The Reader'ın "hangi cümleler oyuncuya görünecek" ayrımını **kendisinin çizeceği** kayıtlıdır. Kurucunun şahsi anlatıları (sakatlık, uykusuzluk, ölüm bilinci, mutluluk üzerine sözler) pazarlamada kullanılmadan önce onay gerekir. → **Öneri hazırla, onay al.**

**B. App Store subtitle çakışması — GERÇEK VE AÇIK KARAR.** Bu brief'in verdiği karar `Train Your Mind & Markets`; ancak `ROOT/AppStoreSubmission/app-store-metadata.md` dosyasında yazılı subtitle `Virtual trades, real focus`. **İkisi çelişiyor ve hangisinin kazanacağı ajanın kararıdır.** Karar verildiğinde kaybeden dosya güncellenmeli (iki kaynak açık bırakılamaz).

**C. Uygulama adı — GERÇEK VE AÇIK KARAR.** Metadata'daki App Name `CryptoHighway: Trade Sim Game`. Bu, brief'in "önce zihin eğitimi" konumlandırmasıyla doğrudan gerilimde: ad "trade sim" vaat ederken brief "mind training" vaat ediyor. Ad hangi vurguyla devam edecek? (Kısıt: **"Sim Game" ifadesi bir compliance kalkanıdır** — kaldırılırsa yerine eşdeğer güçte bir simülasyon sinyali konmalıdır, Bölüm 11.1.) B ve C birlikte karara bağlanmalı; ad + subtitle tek bir konumlandırma cümlesi kurmalıdır.

**D. (KAPANDI 2026-09-04) Kripto eğitimi iddiasının derinliği.** Engel kalmadı: pozisyon TP/SL gerçek, Long/Short sözlüğü doğru (Bölüm 3.3). Kalan tek soru saf pazarlama seçimidir — CryptoMarket anlatımı huni içinde ne ağırlıkta vurgulanır (LFA önce, ticaret sonra: Bölüm 2). Bölüm 11.1 çerçevesi ("simüle piyasa mekaniği") ve 11.6'nın şartlı TP/SL sınırı geçerli. _Eski metin: TP/SL kırık ve Long/Short ters; bunlar düzeltilmeden pazarlanamaz._

**E. TME streak sistemi ne zaman?** Doktrine tam sadık streak/lig/rozet sistemi backend'de karanlıkta hazır ama bağlı değil ve iOS tarafı yok. Bu, brief'in en güçlü hikâyesi (**"zihinsel seviyen görünür ve düşebilir"**) — ama bugün oyuncuda yok. → **Lansman hikâyesine dahil edilecek mi, yoksa v1.1 anlatısına mı bırakılacak?**

**F. Sosyal kanıt stratejisi.** Gerçek kullanıcı verisi yok. İlk kullanıcı dalgasından kanıt toplama planı (leaderboard hikâyeleri, streak rekorları, kullanıcı klipleri) lansmanla eşzamanlı kurgulanmalı.

**G. Pazar önceliği.** Metadata EN (birincil) + TR mevcut. Global hedefleniyor ama ilk dalga pazar seçimi (US/TR/global) karar bekliyor.

---

_Belge sonu. Her iddia koddan doğrulanabilir; şüphede kalınan noktalar açıkça "doğrulanmadı" ya da "⚠️" ile işaretlendi. Doktrin belgesi (`ROOT/Doctrine/TRUE_MIND_EDUCATION.md`) canlıdır ve büyür — bu brief onun bir anlık pazarlama izdüşümüdür._
