# THE TOLL AHEAD (İLERİDEKİ GİŞE) — içerik paketi · 21.6 yeni-sistem · 2026-09-11

> **İlke:** Bir ilerleme rayında birikim RİTMİ verir; rayın her N'inci düğümü
> birikimle değil ölçülen TEK bir beceriyle açılır. **Kademe bir bekleyişin
> değil bir KANITIN sonucudur.**
>
> **Tek gerçek kaynak (iOS):** `ContentPacks/kavsak-sinavi/kavsak-sinavi-icerik.json`
> **Tek gerçek kaynak (kural + eşiğin kökeni):** sunucu
> `src/content/kavsak-sinavi/esik-olcegi.ts` — ayrışırlarsa **sunucu kazanır**.
>
> **Kazanım kanalı:** HIGHWAY_PASS (sezon kademe rayı) — CANLI.
> **Satış:** yok. Üç anayasa satırının kesişimi (§5).
> **Durum:** `URETILDI-ICERIK+UX+CEKIRDEK+NOBET · PARK-OLCUM (iki geçiş) · PARK-UC (montaj + sunucu alanı)`

---

## 0 · 🔴 ÖNCE ÇAKIŞMA: bu tur kavşağa ÜÇ EL DEĞDİ

Bu kalemi açtığımda kavşak sisteminin **iki parçası zaten diskteydi**. Yeniden
tasarım YAPILMADI; ölçüldü ve sınır çizildi:

| parça | nerede | ne yapar | benim ilişkim |
|---|---|---|---|
| **eşik köken kapısı** | sunucu `src/content/kavsak-sinavi/esik-olcegi.ts` + `tests/icerik/kavsak-esik-olcegi-nobet.test.ts` (43 test · 9 mutasyon + kontrol) | bir sınav eşiğinin NEREDEN gelebileceğini çiviler | **BU HATTIN SUNUCU YARISI** — commit `48b44e5` ile inmiş; dokunulmadı, AYNALANDI |
| **çatal + rota** | sunucu `src/features/season/kavsak.katalog.ts` · iOS `Components/HighwayPass/Interchange/InterchangeCore.swift` | kavşakta yol seçimi, durum makinesi, sözleşme | **KARDEŞ HAT** (kavsak-haritasi) — dokunulmadı, cümleleri ANAHTARIYLA çağrıldı |
| **LFA yüzü** | *yoktu* | tırmanışın oynanan yerde görünmesi | **BU PAKET** |

⚠ **Açık kalan yarı tam olarak buydu ve kaynak belge bunu yazıyordu:**
`esik-olcegi.ts` → `ESIK_UX.ikinciYuzey` = *"LFAGame → sınav kartı (aynı cümle,
aynı ölçü adı)"*. Bir söz vardı, karşılığı yoktu — `HighwayPassView`'daki
`isInterchange`in üç görsel özellikten başka hiçbir yere gitmemesi gibi.

**İKİNCİ BİR GERÇEK ÜRETİLMEDİ.** Kardeş hatların yazdığı altı cümle burada
YENİDEN YAZILMADI, anahtarıyla çağrıldı (`interchange.rule.toll` ·
`interchange.gate.where` · `olcek.park.bos` · `olcek.park.sebep` ·
`olcek.kidem` · `olcek.premium.ayrim`). Nöbetin **K4** yasası bunu ölçer ve
mutasyon **M5** onu kırar. Emsal deponun kendi kaydında: `xpPerTier` dört
yerde yaşadı, üçü ayrışmıştı.

---

## 1 · Neyi ölçtüm, neye dayanarak

| iddia | kanıt (SEMBOL çapası — satır numarası değil) |
|---|---|
| Kanal canlı | `src/app.ts` → `seasonRouter` monte · `season.service.ts` → `seasonEnabled` (`SEASON_ENABLED`) · `lfa.socket.ts` → `tickSeasonXp('OMEGATSU_COMPLETE'/'LFA_DROP')` |
| Kavşak ekranda ama BOŞ | `HighwayPassView.tollMarker` → `let isInterchange = tier % 5 == 0`; tek kullanımı **üç görsel özellik** (lineWidth · çap · font) |
| İlk kavşak = 2.000 HXP | `tier % 5 == 0` × `season.config.ts → SEASON_XP_PER_TIER = 400` |
| Günlük tavan 3.000 HXP | `XP_CONFIG`: LOGIN 100×1 + OMEGATSU 20×50 + LFA_DROP 30×30 + TRADE 40×25. **FIGHTARENA_BOUT (25×10) SAYILMADI** — bayrağı DB'de yok, karanlık |
| Ölçülmüş oyuncu hızı ≈ 594 HXP/gün | `season.config.ts` yorumu: S1'de 71 kayıtta en iyi **17.820 HXP** ÷ 30 gün (`seed-season-3 DURATION_DAYS`) ⇒ ilk kavşak ≈ **4. gün** |
| Zincir merdiveni CANLI ve KALİBRE | `daily-challenge.config.ts → DAILY_CHALLENGE_MODIFIERS.targetScore` = **50 · 60 · 70 · 80 · 90 · 100**; yazılı aritmetik: tap→(≤1,9 sn)Ultimate→(≤4,0 sn)Omegatsu = 1 chain; Omegatsu fazı 3,7 sn ⇒ 50 chain ≈ 3 dk, 100 chain ≈ 6 dk |
| Streak merdiveni | iOS `StreakBadge.milestones` = 7 · 30 · 90 · 365 · 730 · 1280; sezon 30 gün ⇒ sezon içinde **yalnız ilk basamak** ulaşılabilir |
| Hile tavanı | `lfa.redis.ts` → `BIYOLOJIK_TAVAN_TEK_PARMAK = 35` × `DESTEKLENEN_PARMAK = 4` = **140** |
| "30 APS" adayı ÇÜRÜDÜ | `lfa.socket.ts` canlı kaydı: Reader'ın iki hesabında `peak_aps` **6 ve 11**. 30 APS gerçek elin 3-5 katı, hile bandının dibi |
| Ad boşta | canlı `Localizable.strings`: "toll" EN **0** · TR **0**; "trial" EN 12 (⇒ RED, T18) |
| Perf tabanı | `karne/perf-taban-2026-08-22/OLCUM.md`: build 360 · iPhone Air · min **107 fps** (kapı 110 ✗) · hitch **14,5 ms/s** (kapı 5 ✗) ⇒ **KIRMIZI** |

### 🔴 ÖLÇÜMÜN BULDUĞU GERİLİM (kusur raporu değil, ÖLÇÜM BORCU)

Kardeş hattın ölçü rotasyonu (`InterchangeGate.forFork`) çatal 2·5·8'i
**`longestChainCount`**a bağlıyor. Oyunun **tek canlı-kalibre zincir
merdiveni** ise `dailyChainCount` üzerinde yaşıyor (50…100, yazılı
aritmetiğiyle). `longestChainCount` monotoniktir ve dağılımı ölçülmemiştir ⇒
`esik-olcegi.ts` onu `sayiKabulEder: false` ile **PARK** etmiştir.

**Sonuç:** çatal 2·5·8, dağılım ölçülene kadar **yapısal olarak park**.
Ben bu gerilimi *çözmedim* (çözmek rotasyonu değiştirmek, yani kardeş hattın
kanonunu yeniden tasarlamak olurdu). Yaptığım şey **gizlenmemesini sağlamak**:
kart park ölçüde **sayı basmaz**, park cümlesini basar — sunucu bir sayı
göndermiş olsa bile (fail-closed). Nöbet **K3**, mutasyon **M4**.

### KESİN OLMAYAN

**Medyan oyuncunun HXP/gün'ü ÖLÇÜLMEDİ.** Elimde yalnız 71 kayıtlık S1'in
ZİRVESİ var, dağılımı yok. Bu yüzden *"medyan oyuncu N. günde kavşağa varır"*
cümlesi **yazılmadı** ve kart eşiği kendi ÜRETMİYOR — sunucudan okuyor.
`daily-challenge.config.ts`'in kendi kaydı da aynı şeyi söylüyor: *"sayı
UYDURULMAZ."*

---

## 2 · ① İÇERİK (EN kanonik · TR paritesi tam · 11 anahtar)

Dizeler: `ContentPacks/kavsak-sinavi/TollAhead.{en,tr}.strings.pending`
(canlı `Localizable.strings` bu turda başka hatların elinde ⇒ `.pending`).

### 2.1 Ad — ölçümle seçildi

| aday | isabet (canlı tablo) | hüküm |
|---|---|---|
| **TOLL** | EN 0 · TR 0 (kodda 2 tanımlayıcı: `tollMarker` · `InterchangeCore`) | **SEÇİLDİ** — oyunun kendi sözcüğü, oyuncuya ilk kez burada görünür |
| TRIAL | EN 12 · TR 11 (`subs.trial.line` · `pulse.source.reforgeTrial` = "REFORGE TRIAL") | RED — tek ada iki mekanik asılmaz (T18) |
| GATE | yaygın | RED — depoda bayrak/kapı anlamında teknik sözcük |

### 2.2 Mantra — [K], ÇEVRİLMEZ

> **`toll.mantra`** — *"THE CLIMB IS SHOWN WHERE IT IS EARNED."*

Bu hattın tezinin kendisi: tırmanış Highway Pass'te duruyordu, oyuncu LFA'da.

### 2.3 Kartın satırları

| kimlik | EN | TR | token |
|---|---|---|---|
| `toll.ahead.title` | **THE TOLL AHEAD** | İLERİDEKİ GİŞE | `colorTextDark` |
| `toll.ahead.subtitle` | Your season climbs while you play. This is the one node it does not climb into on its own. | Sezonun sen oynarken tırmanır. Bu, kendiliğinden tırmanmadığı tek düğüm. | `colorTextMutedDark2` |
| `toll.ahead.measure` | MEASURE · %@ | ÖLÇÜ · %@ | nötr |
| `toll.ahead.requirement` | REQUIREMENT · %1$@ %2$d | ŞART · %1$@ %2$d | `colorTextDark` |
| `toll.ahead.record` | YOUR RECORD · %d | SENİN KAYDIN · %d | `colorTextDark` |
| `toll.ahead.short` | %d SHORT | %d KALDI | nötr |
| `toll.ahead.cleared` | **CLEARED** | GEÇİLDİ | **`brandGold`** — tek altın |
| `toll.ahead.snapshot` | This card is read between runs, not during one. Nothing here moves while you play. | Bu kart koşular ARASINDA okunur, koşu sırasında değil. Sen oynarken burada hiçbir şey kımıldamaz. | nötr |
| `toll.ahead.empty.season` | NO SEASON IS RUNNING. NOTHING IS CLOSED BEHIND A PRICE — THERE IS SIMPLY NO TOLL TO STAND AT. | AÇIK BİR SEZON YOK. HİÇBİR ŞEY BİR BEDELİN ARDINA KAPANMADI — SADECE DURULACAK BİR GİŞE YOK. | nötr |
| `toll.ahead.a11y` | Toll ahead. Measure: %1$@. Requirement: %2$@. Your record: %3$@. Opens the interchange. | İleride gişe. Ölçü: %1$@. Şart: %2$@. Senin kaydın: %3$@. Kavşağı açar. | — |

**`toll.ahead.snapshot` bu hattın imza cümlesidir.** LFA DONUK hükmünün
oyuncuya yüksek sesle söylenmiş hâli: saha üstünde canlı sayaç yok, çünkü
gözün sahada kalması gerekiyor. Bir kısıtı gizlemek yerine **ilan etmek**.

### 2.4 Lore (EN kanonik · TR pariteli)

> *Every road has a place where the road itself asks a question. You do not
> answer it with what you have collected; you answer it with what your hand can
> still do. The toll takes nothing from you and gives nothing away. It only
> asks, and it asks the same thing of everyone standing there.*

> *Her yolun, yolun kendisinin bir soru sorduğu bir yeri vardır. O soruya
> biriktirdiğinle değil, elinin hâlâ yapabildiğiyle cevap verirsin. Gişe senden
> bir şey almaz ve bir şey de bağışlamaz. Yalnızca sorar — ve orada duran
> herkese aynı şeyi sorar.*

**Ton:** zorluk bir bedel değil bir **mülkiyet kanıtı**. Sakinleştirme dili
YASAK ve nöbeti var (**K11**).

### 2.5 Veri tablosu — dört ölçü, dört ayrı gerçek (sunucu aynası)

| ölçü | EN / TR | sıfırlanma | ölçek | sayı kabul eder | canlı merdiven |
|---|---|---|---|---|---|
| `dailyChainCount` | TODAY'S CHAIN / BUGÜNÜN ZİNCİRİ | GÜNLÜK | MERDİVEN | **evet** | `targetScore` 50·60·70·80·90·100 |
| `longestChainCount` | THE LONGEST CHAIN / EN UZUN ZİNCİR | ASLA | **PARK** | **hayır** | — (dağılımı ölçülmedi) |
| `currentStreak` | THE RETURN / GERİ DÖNÜŞ | GÜN ATLAYINCA | MERDİVEN | evet | `StreakBadge.milestones` 7·30·90·365·730·1280 |
| `bestPeakAps` | THE PEAK HAND / ZİRVE EL | ASLA | BANT | evet | bant **35'in ALTINDA** kalır |

Kanıt cümleleri de sunucudan aynalanır (ör. `currentStreak` → *"You came back
on a day you did not feel like coming back."*). Nöbet **K3** dört alanı da
birebir karşılaştırır; mutasyon **M3** bir adı ayrıştırır ve kırmızı yakar.

---

## 3 · ② HAREKET — 🅿 **PARK-OLCUM**

**Sevk hâlinde yeni animasyon YOKTUR ve bu bir karar.** Dayanak
`karne/perf-taban-2026-08-22/OLCUM.md`: build 360 · iPhone Air · Release ·
min **107 fps** (kapı ≥110 ✗) · hitch 30 sn ORT **14,5 ms/s** (kapı ≤5 ✗)
⇒ taban **KIRMIZI**. Ölçülmemiş maliyet eklenmez.

| an | RDLMotion yolu | travel | özellik | Reduce Motion hâli | yaşam döngüsü | ship |
|---|---|---|---|---|---|---|
| kartın varışı | `RDLMotion.honest(RDLMotion.reveal, travel: true)` | evet | opacity + 6pt offset, 220 ms | honest kapısı 120 ms çapraz-geçişe indirir, **offset sıfırlanır**; aynı kart, aynı satırlar, tam opaklıkta — boşluk DEĞİL | tek-atış, tekrar yok | **PARK** |
| park → sayı | `RDLMotion.honest(RDLMotion.state, travel: false)` | hayır | opacity, 140 ms | `travel:false` ⇒ kapı **dokunmaz**; sayı anında ve tam görünür | tek-atış, sahne açılışında okunur | **PARK** |
| GEÇİLDİ hâli | MEVCUT `AchievementCelebrationHost` | — | — | host'un kendi kapısı | host yönetir | **BAĞLANMAZ** |

### Kare bütçesi — **ms İDDİA EDİLMİYOR**

- **Sürekli maliyet: 0 ms** ve bu ölçülebilir bir gerçek: `Timer` yok ·
  `TimelineView` yok · `Canvas` yok · `repeatForever` yok · per-frame iş yok ·
  `LFAStore` aboneliği yok. Kart bir **anlık görüntü** okur ve bir daha kendini
  çizmez.
- **Geçiş maliyeti ÖLÇÜLMEDİ** ⇒ `kareButcesiMs: null` + yazılı gerekçe.
  Tasarlanan sınıf TEXT/PROPERTY_ONLY'dir (var olan bir etiketin metni ve
  opaklığı değişir; yeni görünüm · katman · blur · gölge · layout
  geçersizleştirmesi yok) ve sevk edilmiş bir sınıfın içinde kalır — **ama
  sınıf eşitliği bir ms değildir.** Nöbet **K13**, mutasyon **M14** (bir sayı
  yazınca kırmızı).
- **`onDisappear` YAZILMADI ve bu da bir karar:** `repeatForever` yok ⇒
  durdurulacak döngü de yok. Olmayan bir döngüyü durdurma taklidi de bir
  yalandır. Nöbet bunu ayrıca ölçer.

### KUTLAMA ÜRETİLMEDİ

Kart yalnız **durumu** basar. Yeni kutlama tetiği açılmadı, izole ses
konmadı — ödül/kutlama overlay TETİKLERİ bu turda **başka bir hattın elinde**
ve oraya dokunmak onların işini sessizce ezerdi.

### ⚠ TAP ZONE'A SIFIR TEMAS

Çekirdek `.sirasinda` sahnesinde **yapısal olarak `nil` döner** — bir yorumla
değil, bir dönüş değeriyle. Nöbet **K5**, mutasyon **M6** (kapıyı sökünce
kırmızı) ve **M7** (çekirdeğe SwiftUI sokunca kırmızı).

---

## 4 · ③ UX

### 4.1 Yüzey ve dokunuş

- **Birincil yüzey:** LFA giriş şeridi (koşu öncesi) — **sahanın KENARI**.
- **Dokunuş sayısı: 0** — kart zaten oyuncunun girdiği şeritte durur. Okumak
  için dokunmak gerekmez; *tırmanışın oynanan yerde görünmesinin* bütün anlamı
  budur.
- **Kavşağa 1 dokunuş** — kart bir DÜĞMEDİR ve Highway Pass'teki kavşağı açar.
  ⚠ Bu bir **okuma** yoludur, ödül tahsil yolu DEĞİL (26.42 dersi: kazanılmış
  ödüle 3 adım bir kusurdur).
- **İkincil yüzey:** koşu-sonu özeti — **KALAN** (sahnenin sahibi bu turda
  başka bir hat; çekirdek sahneyi tanır, montaj tek satır).

### 4.2 Boş durum — boşluk değil, sebebini söyleyen cümle

> *NO SEASON IS RUNNING. NOTHING IS CLOSED BEHIND A PRICE — THERE IS SIMPLY NO
> TOLL TO STAND AT.*

Ölçülmüş "çift karanlık" hâli (`season.service.ts` `available:false` +
`Profile.swift` `seasonVM.available`). Eşik parkken ise kardeş hattın park
cümleleri okunur (`olcek.park.bos` + `olcek.park.sebep`).

### 4.3 Erişilebilirlik

- Hedef alanı **≥44pt** (`TollAheadCekirdegi.hedefAlaniPt = 44`; kart gövdesi
  zaten büyüktür, ayrı hedef varsa `contentShape(Rectangle())` ile garanti).
- Tap jesti VoiceOver'a **DÜĞME** der: `.accessibilityAddTraits(.isButton)` +
  `toll.ahead.a11y`.
- Dynamic Type: sabit punto yazılmaz.

### 4.4 Kazanılan ≠ satın alınan — somut token

| hâl | token | niye |
|---|---|---|
| **GEÇİLDİ** | **`Color.brandGold`** | tek kazanılmış şey budur |
| KALDI · PARK · YASADIŞI | `colorTextMutedDark2` | nötr — henüz kanıt yok |
| premium şerit | **`tierPremium` bu kartta HİÇ KULLANILMAZ** | premium kavşağın parçası değil; kartında da yeri yok |

Altın **tek yerden** kurulur (`if case .gecildi = hal { token = kazanimTokeni }`)
ki bir gün ikinci bir dal altın giymesin. Nöbet **K8**, mutasyon **M10**.
Ayrıca `tools/numbers/altin_yasasi_allow.txt`e **KAZANILDI** sınıfıyla yazılı
gerekçesiyle kaydedildi (o nöbet yeni altın çapasını elle sınıflandırmadan
geçirmez).

### 4.5 Sahte aciliyet YOK

Geri sayım · "son şans" · "yalnız bugün" · sayaç **yok**. Mesafe **ölçünün
kendi birimiyle** söylenir (`%d SHORT`), zamanla değil — zamanla söylenen
mesafe bir şantajdır. **Yaklaşma bildirimi de yok** ("3 gün kaldı" merdiveni
şantaja çevirir). Nöbet **K10** + **K14**, mutasyon **M12** + **M15**.

---

## 5 · SATIŞ: **YOK** — üç anayasa satırının kesişimi

1. *"zorluk satılamaz/gizlenemez/sahte olamaz"* — kavşak bir ZORLUK düğümüdür;
   parayla açılan kavşak zorluğun kendisini satar.
2. *"pay-to-win yapısal imkânsız"* — kavşak kademeye ve sıralamaya kapı olduğu
   için atlama jetonu **doğrudan** pay-to-win olur.
3. *"erteleme kolaylığı satılamaz"* — "deneme hakkı" / "sınav bileti" satmak,
   streak freeze'in başka kılığıdır.

**Sınav bedava · sınırsız · düşmenin bedeli yalnız zaman.**

**Premium şerit bugünkü rolünde KALIR ve bu kod-kanıtlıdır:**
`season.service.ts → claimReward` yalnız `TRACK_PREMIUM && !p.premium → 403`
ile **premium ÖDÜLÜNÜ** kapatır; kademenin kendisi `tierFromXp` ile **sadece
HXP'den** doğar. Premium ne sınavı kolaylaştırır, ne deneme satar, ne kavşağı
atlatır.

### 🔴 SESSİZ KAYIP KAPISI — ve NİYE BİR KAPI KURMADIM

Görev tarifi *"geçilince kavşak açılır ve aradaki 4 basamak ücretsiz şeritte
serbest kalır"* diyordu; bu, kademeyi **rehin alan** bir kapıdır. Kardeş hattın
sözleşmesi (`SINAV_SOZLESMESI.duzSerit`) bu soruyu ölçümle **zaten kapatmıştı**:

> *"Sınav geçilmediyse segment DÜZ ŞERİTTE ödenir: merdiven durmaz, ödül
> kaybolmaz, hiçbir kademe rehin alınmaz."*

Sebebi benim görev tarifimde de yazılıydı: premium pass'i **ödemiş** oyuncu,
ödediği 50 kademenin önünde bir beceri duvarı bulursa bu **sessiz kayıp**
(ağırlık merdiveninin 1. basamağı) + iade riskidir. **İkinci bir kural
yazmadım**; var olanı aynaladım. Sınav bir KAPI değil bir KANITTIR — kazandığı
şey kademe değil, **geçişin kendisi ve onun altın rozetidir**.

⚠ **UYGULAMA PENCERESİ:** kavşak sınavı **ancak yeni bir sezonla** doğar
(`UYGULAMA_PENCERESI.hedefSezonDurumu = 'SCHEDULED'`). Başlamış bir sezonun
ekonomisi **canlı bir sözleşmedir** ve geriye dönük daraltılmaz
(`season.config.ts`).

---

## 6 · KOPYALANMAYANLAR — referansın IP'si ASLA alınmadı

| referansta | bizde |
|---|---|
| Kademe RAYININ KENDİSİ satılıyor ("Packs Purchased 1→5"; kaydın kendi cümlesi: *"ücretsiz oyuncu bu rayda ilerleyemez, yalnız görür"*) | **ALINMADI** — hiçbir kavşak parayla açılmaz, atlama jetonu yok |
| Bölüm kademesi 9.000 gem'e satılıyor ("Travel Perks II · Earn x45,000 · 3000% Rebate") | **ALINMADI** — kademe HXP ile gelir, kavşak KANITLA açılır |
| Kademe satılırken şart bulanıklaştırılıyor | **ALINMADI** — ölçünün ADI, KÖKENİ ve eşiği kilitliyken de ekranda yazılı. Gizlenen zorluk zorluk değil TUZAKTIR |
| Geri sayımlı "son şans" perdesi | **ALINMADI** — kıtlık ancak kurallar şeffafsa statüdür |
| Etkinlik/afiş özel adları, karakter ve şehir adları, ikonografi | **ALINMADI** — alınan tek şey MEKANİZMA: *"birikim ritmi + ölçülen tek kanıt"* |
| Oyun içi canlı ilerleme çubuğu | **ALINMADI** — saha üstünde canlı sayaç hem ölçülmemiş kare maliyeti hem gözü sahadan alan bir dikkat vergisidir |
| — | **LFA'ya dokunulmadı:** combo/drop/tier/sıralama/quantum/pasif formülü aynen; sistem LFA'nın ETRAFINA kuruldu |

---

## 7 · ④ NÖBET — `tools/numbers/kavsak_sinavi_icerik_guard.py` (15 yasa + VAKUM)

`K1` KANALSIZ İÇERİK YOK · `K2` KANAL CANLI (rolüyle, varlıkla değil; sunucu
deposu yoksa KIRMIZI) · `K3` AYNA ≡ SUNUCU (4 ölçü × 7 alan + Swift hükmü) ·
`K4` İKİZ CÜMLE YOK · `K5` LFA DONUK / SAHA ÜSTÜNDE KART YOK · `K6` EŞİK
UYDURULMAZ (35/140 başarı eşiği olamaz) · `K7` ÖLÜ VARIŞ YOK · `K8` KAZANILAN ≠
SATIN ALINAN · `K9` SATILMAZ · `K10` SAHTE ACİLİYET YOK · `K11` SAKİNLEŞTİRME
YOK · `K12` DİL PARİTESİ + [K] + BİÇİM JETONLARI · `K13` HAREKET DÜRÜST ·
`K14` UX SÖZLEŞMESİ · `K15` SAF ÇEKİRDEK DERLENİR VE KOŞAR · **VAKUM**.

**M0:** `✅ TEMİZ — on beş yasa tutuyor · 11 kalem · 11 dize · 9 çapa · 4 ölçü ·
çekirdek 33 iddiayla KOŞTU`

### İlk koşumda nöbetin KENDİSİ iki yanlış alarm verdi — ikisi de düzeltildi

1. **K2 rol deseni eksikti.** TS'te tanım dört şekilde yazılır; desen
   `export async function` ve niteleyicisiz `function`ı kaçırıyordu. Ayrıca
   "çağrı" yalnız `X(` sanılıyordu — oysa `app.use('/season', seasonRouter)`
   bir kullanımdır ve parantezi kendi adının yanında değildir. Desen ölçümle
   genişletildi.
2. **K9 fiyatı bir SÖZCÜK sanıyordu.** `$` biçim jetonundan (`%1$@`), "price"
   ise fiyatı **REDDEDEN** cümleden geliyordu (*"NOTHING IS CLOSED BEHIND A
   PRICE"*). **Bir yasağın sözcüğünü yasaklamak, yasağı yazamamaktır.** Kapı
   ikiye bölündü: (a) satın alma EYLEMİ (CTA/uç adları), (b) FİYAT = para
   glifi/birim **sayıya yapışık**.

---

## 8 · ⑤ MUTASYON KARNESİ — 17 mutasyon + 3 KONTROL, **21/21**

`tools/numbers/kavsak_sinavi_mutasyon.py` · karne
`karne/kavsak-sinavi/mutasyon-2026-09-11.txt` + kalıcı kopya
`ContentPacks/kavsak-sinavi/mutasyon-karnesi-2026-09-11.txt`.
**Yedek ÖNCE diske** (`karne/kavsak-sinavi/yedek/`) — `finally` öldürülen
süreçte koşmaz.

| # | mutasyon | kırdığı yasa | sonuç |
|---|---|---|---|
| M0 | mutasyonsuz taban | — | 🟢 |
| M1 | metin kaleminden kanal söküldü | K1 | 🔴 K1 |
| M2 | kanal kümesine karanlık sistem eklendi | K1 | 🔴 K1 |
| M3 | ölçü adı sunucudan ayrıştırıldı | K3 | 🔴 K3 |
| M4 | çekirdek park ölçüyü "sayı kabul eder" yaptı | K3 | 🔴 K3 + K15 |
| M5 | kardeş hattın cümlesi yeniden yazıldı | K4 | 🔴 K4 |
| M6 | SAHNE KAPISI söküldü (saha üstünde kart) | K5 | 🔴 K5 + K15 |
| M7 | çekirdeğe SwiftUI sokuldu | K5 | 🔴 K5 |
| M8 | hile bandı kapısı etkisizleştirildi | K6 | 🔴 K6 + K15 |
| M9 | oyuncu metnine çıplak 140 yazıldı | K6 | 🔴 K6 |
| M10 | kazanılmamış hâle altın giydirildi | K8 | 🔴 K8 |
| M11 | başlığa FİYAT kondu (`$4.99`) | K9 | 🔴 K9 |
| M12 | sahte aciliyet dili eklendi | K10 | 🔴 K10 |
| M13 | TR biçim jetonu düşürüldü | K12 | 🔴 K12 |
| M14 | ölçülmemiş kare bütçesi sayıyla yazıldı | K13 | 🔴 K13 |
| M15 | geri sayım açıldı | K14 | 🔴 K14 |
| M16 | çekirdek DERLENMEZ hâle getirildi | K15 | 🔴 K15 |
| M17 | dize tablosu boşaltıldı | VAKUM | 🔴 VAKUM |
| K-1 | metin sırası ters çevrildi | — | 🟢 yeşil kaldı |
| K-2 | serbest gerekçe metni uzatıldı | — | 🟢 yeşil kaldı |
| K-3 | çekirdeğe yorum satırı eklendi | — | 🟢 yeşil kaldı |

**Geri yükleme sonrası taban 🟢 · ağaç yedekle BİREBİR.**

⚠ **M4 · M6 · M8 ikişer yasa kırdı (kendi yasası + K15) ve bu bir kaza
DEĞİL.** Üçü de çekirdeğin DAVRANIŞINI değiştiriyor; çalışan sınav (33 iddia)
o davranışı ayrıca ölçüyor. Koşucu her kırmızıda **kırılan yasanın ADINI**
doğrular — yani bir mutasyonun "sadece derlenmediği için" kırmızı olması
kabul edilmiyor.

---

## 9 · Üretilen dosyalar

| dosya | ne |
|---|---|
| `ContentPacks/kavsak-sinavi/kavsak-sinavi-icerik.json` | iOS tek kaynak: ayna · sahneler · ölçüler · metinler · lore · hareket · UX · almadıklarımız · ölçüm borçları · kalan |
| `ContentPacks/kavsak-sinavi/TollAhead.{en,tr}.strings.pending` | 11 anahtar, biçim jetonları birebir, [K] mantra çevrilmedi |
| `CryptoHighway/Components/LFAGame/TollTrial/TollAheadCekirdegi.swift` | SAF çekirdek — yalnız `Foundation`; altı yasa **yapısal** |
| `tools/kavsak-sinavi/toll_ahead_cekirdek_sinav.swift` | çekirdeğin ÇALIŞAN sınavı — 33 iddia, `@main`, exit 0 |
| `tools/numbers/kavsak_sinavi_icerik_guard.py` | 15 yasa + VAKUM (nöbetler.sh keşfine girer) |
| `tools/numbers/kavsak_sinavi_mutasyon.py` | 17 mutasyon + 3 kontrol (keşif deseni bilerek kırık) |
| `tools/numbers/altin_yasasi_allow.txt` | **+1 satır** — altın çapasının KAZANILDI sınıflandırması (paylaşılan dosya, ekleme-ile-büyür) |
| `karne/kavsak-sinavi/` | mutasyon karnesi + yedek |

---

## 10 · KALAN — ne üretilmedi ve NİYE

| kalem | niye | reçete |
|---|---|---|
| **Kartın LFA şeridine MONTAJI** | `LFAPlayView.swift` ve `FocusChamberEnvironment.swift` bu turda **başka ajanların elinde** (ölçüldü: ` M` kirli). Aynı dosyaya yazmak onların işini sessizce ezerdi | `TollAheadCekirdegi.kart(sahne: .oncesi, …)` + bir satır görünüm |
| **Koşu-sonu sahnesi** | ödül/kutlama overlay TETİKLERİ başka bir hattın elinde | sahne `.sonrasi` çekirdekte TANIMLI; montaj tek satır |
| **Sunucu ucu (kavşak durumu alanı)** | bugün `/season/home` kavşak durumu taşımıyor; kardeş hattın sözleşmesi var, rotası yok | alan gelince kart canlı okur. **Gelene kadar yüzeye bağlanmaz** — ölü varış üretilmez (nöbet K7) |
| **Sezon 4 penceresi** | başlamış sezonun ekonomisi canlı sözleşmedir | `UYGULAMA_PENCERESI.hedefSezonDurumu = 'SCHEDULED'` |
| **Eşik SAYILARI** | medyan dağılım ölçülmedi | ilk kohortla `UserSeasonProgress.xp` + `dailyChainCount` yüzdelikleri basılır; o güne kadar kart park cümlesini basar |
| **Kare bütçesi (ms)** | taban KIRMIZI, bu oturumda cihaz ölçümü yok | perf aleti + "önce/sonra" cihaz örneği |

---

## 11 · Komşu nöbetler (dürüstlük notu)

Tam süit: **281 nöbet · 15 kırmızı.** Ölçüldü: **14'ü bu hattın izini
taşımıyor** (dokunus_hissi · dizi_nesri · strings_doctor · nobet_vakum_kapisi ·
av_defteri_icerik · bos_durum_altin_standart · dinamik_tip · gun_siniri ·
hesap_kapsam · ios_sozlesme · kazanim_sicili_icerik · nobet_strings_capasi ·
tek_bos_durum_recete · tek_yukleme_dili — hepsi başka hatların açık WIP'i).

**15.'si `altin_yasasi_guard` idi ve İÇİNDE BENİM ÇAPAM VARDI:** yeni bir
`brandGold` çapası izin listesinden geçmeden giremez. Sınıflandırma yazıldı
(**KAZANILDI**, gerekçesiyle) ⇒ o nöbetin ihlali **6 → 5** düştü. Kalan 5
başka hatların çapalarıdır (HatDerinligi · LineDepthRail · AvDefteri ×2 ·
TallySeridi) ve **dokunulmadı**.
