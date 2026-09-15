# İÇERİK DERİNLİĞİ ÖLÇÜMÜ — referans oyun vs CryptoHighway

**Tarih:** 2026-08-20 · **Okunan:** 228/228 görüntü · **Ajan:** 41, sıfır hata
**Kaynak:** `~/Downloads/Authenticity ile uretilecek icerikler/` (228 PNG · 690 MB · 2736×1260)

> **The Reader'ın tanımı (2026-08-19/20):**
> *"burada gacha rpg modelini örnek almayacağız… örnek alacağımız şey **içeriğin
> derinliği** — oyuncu **para harcamadan** oyunun içinde **çok derin bir oyun
> alanında** oyun oynayabiliyor. aynısı olmaz ama **derinliklerini uygula**.
> tek tek bütün resimleri analiz et neden geçiştiriyorsun"*

⚠ **KOPYALANMAYACAK:** isim · görsel · birebir metin · gacha/çekiliş/paket/fiyat
mekaniği. Bu belgedeki adlar yalnız **derinlik kanıtıdır**, taşınmaz.
Yasa: `referans-analizi-43.md` KOPYALANMAYACAKLAR + YASAK-24.

---

## 1. YÜZEY TİPİ DAĞILIMI

228 ekranın tamamı sınıflandırıldı (ölçüm dosyası: `/tmp/refanaliz/data.csv`).

| # | Yüzey tipi | Adet | Pay |
|---|---|---|---|
| 1 | Dükkân / vitrin | 35 | %15,4 |
| 2 | Savaş & oynanış modu | 19 | %8,3 |
| 3 | Onay / seçim modalı | 18 | %7,9 |
| 4 | Sosyal (sohbet·arkadaş·lonca·posta·haber) | 18 | %7,9 |
| 5 | Kutlama / ödül teslim overlay | 17 | %7,5 |
| 6 | Sinematik | 17 | %7,5 |
| 7 | Yükseltme / geliştirme | 17 | %7,5 |
| 8 | Etkinlik merkezi | 15 | %6,6 |
| 9 | Kademe rayı (grant/VIP/pass) | 15 | %6,6 |
| 10 | Sıralama / rapor | 15 | %6,6 |
| 11 | Çekiliş yüzeyi | 11 | %4,8 |
| 12 | Hub / navigasyon | 10 | %4,4 |
| 13 | Kozmetik koleksiyon | 7 | %3,1 |
| 14 | Görev merkezi | 5 | %2,2 |
| 15 | Ayar / profil | 3 | %1,3 |
| 16 | Idle toplama | 2 | %0,9 |
| 17 | Envanter | 2 | %0,9 |
| 18 | Roster | 1 | %0,4 |
| 19 | Kadro/formasyon | 1 | %0,4 |

**19 ayrı yüzey tipi.** Ekran başına ortalama 15,5 nesne, ortalama 6,1 alt sistem girişi. Toplam ham nesne 3.538, toplam alt-sistem girişi 1.392.

En kalabalık tek ekran: 44 nesne (çekiliş havuzu vitrini). En çok kapı taşıyan ekran: 24 giriş (paket modali arkasındaki chrome).

---

## 2. TOPLAM ADLANDIRILMIŞ NESNE

Ham toplam **3.538** — ama bu tekrarlı: chrome rayları (Bag/Shop/Fighter/Draw/Training/Arena/Explore/Challenge/Main Screen) 40+ ekranda yeniden sayılıyor. Tekilleştirdim, iki kademede:

**(a) Veride DOĞRUDAN adı geçen benzersiz varlık — sayıldı: ≈ 370**

| Aile | Sayı |
|---|---|
| Dövüşçü adı (Vacation Balrog, M. Bison, Chun-Li, Mad Ryu, Akuma, Abel, Decapre, Guy, Rolento, Yun…) | 45 |
| Item / materyal adı (Breakstone, Soul Shard, Awakening Conviction, Reunion Card, Fighter Crest…) | 45 |
| Oynanabilir mod adı | 32 |
| Mağaza / kategori sekmesi | 30 |
| Nav girişi | 26 |
| Dojo tesisi + güçlendirme düğümü | 23 |
| Etkinlik adı (sekmeler dahil) | 20 |
| VIP perk satırı (benzersiz) | 20 |
| Para birimi | 17 |
| Kozmetik kategorisi + adlandırılmış kozmetik | 17 |
| Sıralama hattı | 12 |
| Lonca alt ekranı | 12 |
| Sahne / bölge adı | 11 |
| Rank-kemer adı (Green Tiger V, Street Fighter III, King of the Streets, SSS+5…) | 9 |
| EX-Move adı | 8 |
| Fighting Heart düğümü | 6 |
| Görev metni (benzersiz) | ~25 |
| **Toplam** | **≈ 365–370** |

**(b) Izgara kapasitelerinden türetilen gerçek katalog: ≈ 600 (≈)**

Ekranlarda yazılı slot sayıları kullanılarak: dövüşçü kataloğu ≈120 (havuz 3×11=33/banner, roster 255/260 slot), EX-Move ≥22 (seçim ızgarası 2×11), Fighting Soul 30 slot, çanta ≥60 (30 dolu hücre × scroll × 4 sekme), mağaza SKU 48 (6 tezgâh × 8), kozmetik ≈67 (Avatar 16 + Sprite 16 + Skin 16 + Frame 8 + Scene 3 + Crown 4 + Nameplate 2 + Aura 2), + yukarıdaki adlandırılmış aileler.

**Not:** sahne/kat örnekleri (Challenge ≈700 sahne, Supreme Fist 761 kat) bu sayıya DAHİL DEĞİL — onlar içerik hacmi, adlandırılmış nesne değil.

**CryptoHighway: 83.**

---

## 3. ÜCRETSİZ ERİŞİLEBİLİR ORAN

| Mod | Adet | Pay |
|---|---|---|
| Ücretsiz | 112 | %49,1 |
| Kısmen kilitli (girilebilir, içinde ücretsiz eylem var) | 91 | %39,9 |
| **Ödeme arkası** | **23** | **%10,1** |
| Bilinmiyor (geçiş karesi) | 2 | %0,9 |

**Erişilebilir yüzey: 203/228 = %89,0.**

Kritik bulgu — ödeme arkası 23 yüzeyin dağılımı:
- 20'si dükkân/vitrin (Mall + Top Picks + Gift Packs)
- 2'si kademe rayı (Travel Perks II, Premium Fund)
- 1'i özel çağırma banner'ı

Yani **paywall tek mahallede toplanmış**. Tip bazında ölçüm:

| Tip | Yüzey | Erişilebilir | Ödeme arkası |
|---|---|---|---|
| Savaş / oynanış | 19 | 19 | **0** |
| Sıralama | 15 | 15 | **0** |
| Sosyal | 18 | 18 | **0** |
| Yükseltme | 17 | 17 | **0** |
| Etkinlik | 15 | 15 | **0** |
| Görev | 5 | 5 | **0** |
| Kozmetik | 7 | 7 | **0** |
| Hub | 10 | 10 | **0** |
| Dükkân | 35 | 15 | 20 |

**Hiçbir oynanış, ilerleme, sıralama veya sosyal yüzey ödeme arkasında değil.** Ödeme yalnız vitrinde.

---

## 4. EN DERİN 5 SİSTEM

| # | Sistem | Katman | Ölçülen kanıt |
|---|---|---|---|
| 1 | **Ana ekran hub / chrome** | **6 eşzamanlı katman** | sol ray 7 + sağ ray 3 + üst ray 7 + alt bar 9 + harita düğüm zinciri + modal; tek karede maks **24 kapı** (IMG_3311), hub ortalaması 19 |
| 2 | **Draw merkezi** | **8–9 katman** | 4 havuz sekmesi × 3 mod (Special Summon / Divination / Draw) × Wish List × pity çubuğu (14/20, 14/30, 24/30) × 33'lük havuz vitrini × 1x/10x × (i) oran sayfası — **44 nesne**, veri setindeki en kalabalık ekran |
| 3 | **Mall > Fighting VIP (Mastery)** | **4 katman × 12 kademe** | 6 kategori → Lv.1…Lv.12 sol/sağ sayfalama → kademe başına 4–10 perk satırı → 2 claim + 4 satın-alma yuvası; 11 kademe kartı ölçüldü, toplam ≈100 perk satırı; altSistem 4→17 aralığında |
| 4 | **Etkinlik merkezleri (Old Buddies + Event)** | **4 katman, 2 merkez PARALEL** | Old Buddies 8 sekme (Welcome Back / Sign-In / Missions / Exchange / Pack / Offers / Grant / Perks) → sekme içi alt sekme (Daily Mission \| Achievements) → liste scroll → satır başına 2 ödül + Claim/Go; aynı anda 5 sekmeli ikinci Event merkezi açık |
| 5 | **Dövüşçü yatırım zinciri** | **7 paralel hat × 4 eksen** | Tek karakter üstünde Equipment · Skill · Garage · Soul Power · Promote · Awaken · Fighting Soul; her karakterde rank (B→SSS+5) + yıldız (1★→6★) + seviye (200→240) + promote alt-kademesi; Fighting Heart tek başına merkez Lv25 + 5 sınıf düğümü × (seviye + 3 yetenek slotu) |

Onur listesi: **Dojo** — 5 tesis × 3 düğüm × 3–4 kademe = **60+ basamak** tek ekranın altında.

---

## 5. ALT SİSTEM SAYIMI

Tekilleştirilmiş sayım (1.392 ham girişten ayrıştırıldı):

**Toplam ayrı sistem ≈ 70.** Bunlardan **oynanış üreten (savaş/koşu/tur) mod: 28.**

Oynanış modları: Challenge (kampanya) · Task Challenge · Training/Dojo · Arena · Battle Royale · Ladder Match · Super Showdown (kilitli) · Shadaloo City · Supreme Fist · Thunder Tower · Wind Tower · Flame Tower · Path of Trials · Solo Bounty · Team Bounty · Trial Grounds · Inverse World · Master Trial · Guild Crusade · Guild Boss Rush · Guild Shadowlands · Effigy Clash · Budo Battle · Wonderland Training · Spar · Awaken · Limit Break · EX-Move Learning.

Oynanış dışı sistem (≈42): Fighter/Promotion · Fighting Heart (5 düğüm) · Fighting Soul · Equipment · Garage · Soul Power · Engraving · Deploy+Presets · Assist Fighters · Wish List · 4 çekiliş hattı · Divination · Idle Gains · Missions (4 sekme) · Royal/Heroic Grant · Travel Perks · Premium Fund · Fighting VIP · Milestones · Mail · Friends+Mercenary · Chat (5 kanal) · Newsflash · Old Buddies (8) · Event Center (5) · Material Exchange · Exchange Tent ×2 · Global Awakening · Trial of Justice · 6 tezgâh · 6 Mall kategorisi · Top Picks · Kozmetik (7 kategori) · Bag · Player Settings · Sign-In · Check-In Plan · Guild (6 alt ekran) · Glory Prize · Leaderboard altyapısı.

**CryptoHighway ≈ 15** (LFA · Trade · Streak · ActivePosition · Store · Quest · Mission · LiveEvent · Caravan · Daily Return · Günlük görev · Market teklifi · Season · Leaderboard · VIP).

---

## 6. UZUN VADELİ HEDEF SAYISI

Ekranlarda **sayısal göstergesi olan** merdivenler sayıldı: **≈ 70 ayrı merdiven.**

Aile bazında:
- **Karakter ekseni (10):** hesap seviyesi · toplam güç · rank B→SSS+5 · yıldız 1★→6★ · seviye 200→240 · promote alt-kademesi · roster 255/260 · Practice Level · Limit Break kapasite 16/28 · Fighting Soul yıldız
- **Kule/kampanya (7):** Challenge 22-12→46-15 (≈700 sahne) · Supreme Fist 240→761 · Thunder 17 · Wind 3 · Flame 19 · Trial Grounds yüzdeleri · Inverse World 9 düğüm
- **Sıralama/lig (16):** Wind · Thunder · Flame · Master · Infernal · Challenge Cleared · Supreme Fist · Arena sezon · BR Global · BR Server · BR kemer rütbesi · Ladder rank · Guild Round Ranking · Master Trial (My Server / Cross-server / Friends) · Trial Leaderboard
- **Kademe rayı (10):** Royal Grant 2100+ · Heroic Grant 1440+ · Travel Perks II (Chapter 21→25+) · Premium Fund (Floor 220→300) · Mastery Lv.1→12 · Collection Points 8 kademe · Comeback Grant Lv.1→10 · Packs Purchased 1→5 · Trial Chest 10 slot · Master Trial Reward Progress 12 kademe
- **Yükseltme ağacı (9):** Fighting Heart merkez Lv25 · 5 sınıf düğümü · Dojo 5 tesis · Dojo 15 düğüm · EX-Move seviye · EX-Move yıldız 0/6 · EX-Move koleksiyonu 22+ · Equipment · Engraving T-kademesi
- **Koleksiyon (9):** 7 kozmetik kategorisi · Fighting Soul 5/30 · fragment eşikleri (60'lık, A:13/9999, B:12/99K)
- **Sosyal (5):** Guild Level 9299/10000 · üye 2/30 · Total Activity · Friends 25/100 · Glory Prize vitrini
- **Takvim (4):** Sign-In 14 gün · Check-In Plan · Monthly Card 30 gün · Path of Trials 3×18

Toplam **kademe basamağı ≥ 2.000** (yalnız Supreme Fist 761 + Challenge ≈700 zaten 1.461).

**CryptoHighway: ≈ 9 merdiven / 230 basamak** (200 sezon ödülü · 15 sıralama · 5 VIP · 6 streak · 4 item tier + quest/mission/daily-return/item/doktrin tamamlama).

---

## 7. GÜNLÜK DÖNGÜ SAYISI

**≥ 31 ayrı kalem her gün yenileniyor**, **20 farklı sisteme dağılmış**:

Missions Daily (+5 kademeli Activity sandığı) · Royal Grant günlük tavan 0/490 · Check-In Plan · Sign-In Rewards · Daily Offer Free Pack ×3 sekme · Gift Packs Daily Free · Top Picks Daily 1/1 ×4 sekme · General Store stok + Limit 3/3 · Guild Shop stok · Honor Shop stok + Limit 1/1 · Accessory Shop (açıkça "refreshes every day") · Guild Donation 2/2 · Guild Crusade tally · Guild Shadowlands 3 hak · Shadaloo City reset · Solo Bounty reset · Team Bounty (8/20) · Ladder 5 ücretsiz dövüş · Arena Daily attempts · Daily Fast Gains · Idle Gains toplama · Dojo daily idle cash · Dojo daily idle T1 accessory · Friends daily gift 0/60 · Draw "first share of the day" · Comeback Pack Free 0/1 · Comeback Exchange Daily Limit · Comeback Daily Mission · Mail Daily Gift · Monthly Card daily chest · Mercenaries (haftalık, günlük komşusu).

Üstüne: **5 haftalık** (Weekly Missions · Weekly Gift Packs · BR 10 hak/hafta · Mercenaries · sezon kesiti) + **5 aylık** (Monthly Gift Packs · Monthly Card · Dismissal/City Shop 22g · Draw Reset 28g · monthly chosen fighter draws) + **8 sezonluk**.

### Ölçülen yapısal sır: TEK RESET SAATİ

21 farklı ekrandaki geri sayımlar tek noktaya çıkıyor. Sunucu saati ekranda basılı (UTC-2, 23:17:34 → 23:18:44). Doğrulama:

| Ekran | Geri sayım | Ekran anı | Hedef |
|---|---|---|---|
| Missions Daily | 05:41:05 | ≈23:18:50 | 04:59:55 |
| Gift Packs | 05:36:57 | ≈23:23 | ≈05:00 |
| General Store | 05:16:33 | ≈23:43 | ≈05:00 |
| Shadaloo City | 05:09:25 | ≈23:50 | ≈05:00 |
| Team Bounty | 05:07:48 | ≈23:52 | ≈05:00 |

Ve tüm çok-günlü sayaçlar aynı ekle bitiyor: `04d 05h` · `07d 05h` · `10d 05h` · `11d 05h` · `13d 05h` · `14d 05h` · `18d 05h` · `32d 05h` · `42d 05h` · `46d 05h`.

**31 sayaç, 1 saat.** Oyuncuya öğretilen tek şey var: "her gün 05:00'te bir randevum var."

**CryptoHighway: 6 günlük kalem / 3 döngü** (1 daily-return claim + 3 günlük görev + 2 market teklifi) — üçü de tek ekran bölgesinde.

---

## 8. AÇIK TABLOSU

| Ölçü | Referans oyun | CryptoHighway | Kat |
|---|---|---|---|
| Analiz edilen yüzey | 228 | ölçülmedi | — |
| Yüzey tipi çeşidi | 19 | ölçülmedi | — |
| **Adlandırılmış nesne (veride sayılan)** | **≈370** | **83** | **≈4,5×** |
| **Adlandırılmış nesne (katalog türetimi)** | **≈600 (≈)** | **83** | **≈7,2×** |
| Envanter / item kalemi | ≥90 | 41 | ≈2,2× |
| **Ayrı sistem** | **≈70** | **≈15** | **≈4,7×** |
| **Ücretsiz oynanış modu** | **28** | **1 (LFA)** | **28×** |
| **Uzun vadeli merdiven** | **≈70** | **≈9** | **≈7,8×** |
| Toplam kademe basamağı | ≥2.000 | 230 | ≈8,7× |
| **Sıralama / lig hattı** | **16** | **1** | **16×** |
| **Günlük yenilenen ayrı kalem** | **≥31** | **6** | **≈5,2×** |
| Günlük döngünün yayıldığı sistem | 20 | 3 | ≈6,7× |
| Görev tanımı | ≥40 | 7 | ≈5,7× |
| **Eş zamanlı AKTİF süreli hat** | **20 (13'ü ücretsiz)** | **0** | **∞** |
| Kozmetik/koleksiyon kategorisi | 7 (≈67 kalem) | 3 doktrin (15 parça) | ≈2,3× kategori · ≈4,5× kalem |
| Para birimi | ≈17 | ölçülmedi | — |
| Ücretsiz erişilebilir yüzey oranı | %89,0 | ölçülmedi | — |
| Ödeme arkası yüzeyin tek bölgede toplanma oranı | %87 (20/23 dükkân) | — | — |

**Tabloda en sert üç satır:**
1. **Eş zamanlı aktif etkinlik: 20 vs 0.** Bu bir oran değil, bir varlık/yokluk. Referans oyunda tek oturumda 20 canlı geri sayım aynı anda dönüyor; CryptoHighway'de 3 tanım var, 0'ı aktif.
2. **Ücretsiz oynanış modu: 28 vs 1.** Kapanabilir bir açık değil — LFA DONUK ve doğru karar. Kapanabilir olan, LFA'nın ETRAFINDAKİ kademe/koleksiyon/sıralama katmanı.
3. **Günlük kalem 31 vs 6, ama 20 sisteme karşı 3 sistem.** Asıl fark sayıda değil, YAYILIMDA.

---

## 9. DERİNLİĞİ ÜRETEN YAPI İLKELERİ

12 madde. Hiçbiri gacha/paket/fiyat içermiyor; hepsi ölçülen yapıdan çıkarıldı.

**1 — Tek reset saati, çok sayaç**
*Yapı:* 31 farklı sayaç, 20 farklı sistemde, tek ana (05:00 sunucu) bağlı; çok-günlü sayaçlar bile `…d 05h` ile bitiyor.
*His:* "Randevum var." Oyuncu 31 şeyi ezberlemiyor, 1 saati ezberliyor.
*CH karşılığı:* Daily return · günlük görev · market teklifi · streak kesiti · sezon dilimi — hepsi tek "CryptoHighway saati"ne bağlansın ve AYNI geri sayım her ekranın köşesinde görünsün.

**2 — Bekleyen-iş rozet haritası**
*Yapı:* 20+ giriş noktasında eşzamanlı kırmızı "!"; rozet görülünce sönüyor (Aura sekmesinde ölçüldü). Rozet = "burada gerçekten alınabilir bir kalem var".
*His:* Boş ekran yok; "nereye gideceğim" sorusu hiç doğmuyor.
*CH karşılığı:* Her nav girişinde GERÇEK-durum rozeti: toplanabilir ödül, dolmuş streak eşiği, hazır quest, biriken pasif. Sahte rozet yasak — rozet varsa arkasında alınabilir kalem VAR.

**3 — Kilidi göster, koşulu yaz**
*Yapı:* 91/228 yüzey "kısmen kilitli" ve kilitlerin neredeyse hepsinde koşul yazılı: Boss Rush → "Stage 12-40'ı bitir + 10 SSS dövüşçü topla"; Dojo düğümü → "Complete Stage 27-20 (803/1012)". Kilitli kostüm 3B önizlenebiliyor, kilitli aura tam görselle sergileniyor.
*His:* "Kapalı ama sebebini biliyorum, yolu da biliyorum." Kilit engel değil hedef oluyor.
*CH karşılığı:* Kilitli her kalem (VIP kademe, sezon ödülü, doktrin parçası, item tier) tam görselle + tek cümlelik ÖLÇÜLEBİLİR koşulla + ilerleme sayacıyla gösterilsin. Gri kutu ve "yakında" yasak.

**4 — Her basamakta ücretsiz sütun**
*Yapı:* Comeback Grant'te Normal hattın 10 kademesi kesintisiz akıyor, Advanced kilitli yanında duruyor. Royal Grant'te 3 sütunun 1'i her kademede açık. 15 kademe-rayı ekranının 13'ünde ücretsiz sütun dolu.
*His:* "Ödemeyen de her basamakta bir şey alıyor." Kopuş noktası doğmuyor.
*CH karşılığı:* 200 sezon ödülünün ücretsiz sütununda BOŞ basamak kalmasın. Boş basamak = o basamakta oyuncuyu kaybetme.

**5 — Görev = ışınlanma tuşu**
*Yapı:* Her görev satırında `Go` \| `Claim` ikilisi; Go doğrudan ilgili alt sisteme atlıyor (Awaken / Story / Supreme Fist / Draw). 5 görev ekranının 5'inde aynı kalıp.
*His:* Görev listesi "yapılacaklar" değil, "gitme yolu".
*CH karşılığı:* 6 quest + 1 mission + 3 günlük görevin her satırı tek dokunuşla ilgili ekrana götürsün; dolan satır yerinde Claim'e dönüşsün (ayrı ekrana gitmesin).

**6 — Yoklukta da büyüme + oranı GÖSTER**
*Yapı:* Idle Gains 43 saatlik birikimi tek Claim ile ≈20 kalem olarak veriyor; dakika-başı oranlar ekranda yazılı (+1443/min, +7418/min, +930/min). Oran görünür olduğu için "oranı yükselt" hedefi kendiliğinden doğuyor — Dojo'nun tüm 15 düğümü bu oranı besliyor.
*His:* "Oynamadığım saatte de büyüdüm; büyüme hızımı ben belirliyorum."
*CH karşılığı:* Pasif çıktı (LFALaser) gün/saat başına GERÇEK oran olarak gösterilsin, dönüşte tek toplu teslim edilsin, ve hangi eylemin oranı yükselttiği aynı ekranda yazılsın. Uydurma oran yok — ölçülen oran.

**7 — Öncesi → sonrası hesabı**
*Yapı:* Awakening Details modalı 5 satırlık kıyas tablosu veriyor (Power 21993→22631, HP 36869→37860, ATK 2847→2944, DEF 548→565), bedeli yazıyor, Cancel/Confirm sunuyor. 6 ayrı onay modalı aynı kalıpta.
*His:* "Ne aldığımı harcamadan önce biliyorum." Aldatılma hissi sıfır.
*CH karşılığı:* Her harcama/yükseltme (VIP kademe, item tier, doktrin) öncesi tam öncesi→sonrası tablosu + net bedel + geri dönüş.

**8 — Geri alınabilir yatırım**
*Yapı:* Fighting Heart'ta `Reset` puanları geri veriyor; Awaken'da `Reset / Dismiss / Return / Substitute` dört ayrı geri-alma yolu; Master Trial'da `Reset Challenge`.
*His:* "Yanlış yatırım korkum yok — denerim." Deney cesareti = derinliğin gerçekten keşfedilmesi.
*CH karşılığı:* Doktrin/build kararları geri alınabilir olsun (kaynak iadesiyle). Geri alınamayan karar, denenmeyen karardır.

**9 — Zorluğu oyuncu KENDİ kurar**
*Yapı:* Master Trial'da oyuncu kendine ceza seçiyor ("dost Agility dövüşçülerin ATK'sını %20 düşür"), `+/-` ile seviyesini yükseltiyor, Challenge Score buna göre hesaplanıyor. Ödül zorlukla değil, SEÇİLEN zorlukla artıyor.
*His:* "Acıyı ben seçtim." — Reader'ın "it is going to hurt more" doktrininin birebir mekanik karşılığı.
*CH karşılığı:* Seans öncesi oyuncunun kendi kısıtını ilan ettiği bir sınav katmanı (LFA mekaniğine dokunmadan: hedef + kısıt beyanı). Çıktısı skor değil, kazanılan unvan/rozet.

**10 — Ödül rotasını oyuncu dizer**
*Yapı:* Trial Chest'te 10 slotluk rayı oyuncu kendi seçtiği sandıklarla dolduruyor; Heroic Grant'te 5 temadan biri seçilince turun TÜM kademe ödülleri değişiyor ("Grant theme switched").
*His:* "Bu benim rotam." Aynı içerik, sahiplik hissiyle iki kat değerli.
*CH karşılığı:* Sezon hattında oyuncu ödül temasını seçsin (hangi doktrin parçası / hangi kaynak akacak). Aynı 200 ödül, oyuncunun dizdiği sırayla.

**11 — Paralel kulvar + sabit "kendi satırın"**
*Yapı:* Milestones'ta 7 ayrı puan hattı; aynı oyuncu Wind 10300 / Thunder 19100 / Flame 9550 / Master 3150 / Infernal 2300 ile FARKLI sıralarda. Ve her tablonun altında kendi satırın SABİT — listede olmasa bile "Unlisted / 0" olarak, zirveyle farkı sayıyla.
*His:* "Bir kulvarda sonuncuysam başka kulvarda ilkim." Tek liste = tek kaybetme yolu; 7 liste = 7 kazanma yolu.
*CH karşılığı:* Tek leaderboard yerine 3–4 gerçek ölçüm ekseni (tutarlılık · hacim · streak sürekliliği · doktrin ustalığı). Kullanıcının satırı her tabloda sabit + zirveyle farkı yazılı. Sahte kullanıcı YOK — az kişi varsa az kişi gösterilir.

**12 — Aynı varlığı ikinci eksende yeniden say**
*Yapı:* Sprite ve Skin sekmeleri AYNI karakter setini iki ayrı koleksiyon olarak sunuyor (16+16 karo). Trial Grounds'un 8 sahne adı (Shadaloo Warehouse/Labyrinth, Frozen Cave, Arctic Lake, Collapsed Cave…) Inverse World'de birebir tekrarlanıyor — aynı mekân, ters kural. Koleksiyon tek varlık üretmeden iki katına çıkıyor.
*His:* "Bildiğim şeyi yeniden keşfediyorum."
*CH karşılığı:* Mevcut 41 item ve 3 doktrin, ikinci bir eksende ayrı tamamlanma yüzdesi taşısın — "sahiplik" ayrı, "kullanım ustalığı" ayrı. Yeni içerik üretmeden envanter derinliği iki katına çıkar.

---

### Kapanış notu — boş raf de bir yüzeydir

Glory Prize vitrini lonca hiç ödül kazanmamışken bile spot ışıklı 3B kaideyle sahneleniyor ("Guild has not obtained any Glory Prizes yet"). Guild sohbeti boşken kapasite sayacı (2/30) duruyor. Boş durum "hata" değil, **doldurulacak raf** olarak tasarlanmış.

CryptoHighway'in bugünkü **3 live event / 0 AKTİF** durumu tam da bu ekran. Bugün yapılabilecek en ucuz derinlik hamlesi yeni içerik üretmek değil: o rafı raf gibi göstermek — kaç slot var, ne tür hat gelir, nasıl dolar, ilk hat ne zaman açılır.