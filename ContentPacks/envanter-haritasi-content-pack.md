# ENVANTER HARİTASI — içerik paketi (2026-09-10 · F21.6 · yeni-sistem)

> **Tez:** Her eşya kendi KANALINI kendi künyesinde yazar. Envanter bir depo
> olmaktan çıkıp **oynanmamış alt sistemlerin haritasına** döner: sahip
> OLUNMAYAN kalem gizlenmez, görünür durur, ŞARTINI söyler ve dokununca
> oyuncuyu oraya götürür. Liste elle yazılmaz — sunucu canlı config'lerden
> TÜRETİR, telefon YANKILAR.
>
> **Kazanım kanalı:** LFA düşüşü (birincil) · sıralama dilimi (ikincil).
> Üçüncü satır Terminal kervanı — o KAZANIM DEĞİL (Gold'la alım), nötr ve
> listenin SONUNDA. **Satış:** yok. Hiçbir kart, satır ya da hücre bir
> SKU'ya bağlı değildir; ödeme kanalları yalnız SÖYLENİR, satılmaz.
>
> **İKİ KOŞUM:** bu kalemin 1. koşumu sunucu tarafını sevk etti (commit
> `48b44e5`: `kanal-haritasi.ts` · `envanter-haritasi.kurulum.ts` · uç nokta ·
> 30 testlik nöbet) ve iOS'ta model/servis/depo/metin kapısı/iki `.strings`
> tablosunu yazdıktan sonra 23:28'de ÖLDÜ (görünüm, nöbet, mutasyon, paket
> yoktu). 2. koşum (bu belge) o dosyaları OLDUĞU GİBİ aldı — hiçbirini yeniden
> yazmadı — ve eksik yarıyı tamamladı: kart/bölüm görünümü · saf hesap + derlenen
> probe · `Inventory.swift` bağlantısı · 11 yasalı nöbet · 8+1 mutasyon · bu paket.

---

## 0 · Neyi ölçtüm, neye dayanarak

| İddia | Kanıt (sembol çapası — satır numarası DEĞİL) |
|---|---|
| Kanal listesi TÜRETİLİR | `src/features/user/item/kanal-haritasi.ts` → `kanallariCoz` · üyelik `uyeMi`: `HAVUZ` (`havuzUyeligi`, LFA yüklemi) · `VENDOR_FIYAT` (`GOLD_PRICES` anahtarları) · `TIER_GRANT` (`TIER_GRANTS` gövdesi yürünerek `TIER_GRANT_KODLARI`) · `VERI` (canlı `CaravanItem` penceresi, quest/season JSON) |
| LFA düşüşü CANLI, bayraksız | `lfa.socket.ts` `if (response.isOmegatsuTriggered)` → `resolveDrop`; `lfa.drop.ts` `resolveBasicDrop`/`resolveTieredDrop` → `acquisition: 'EARNED_DROP'` + `kazanimIziniYukselt(..., 'LFA düşüşü · ${dropTier}')`; `grep "flags\." src/features/lfa/*.ts` → 0 |
| Sıralama dilimi CANLI | `lfa-leaderboard-reward.worker.ts` `grantRewardItem` → `EARNED_RANK` + `Sıralama · ${tier.tierName}`; cron `0 0 * * *` / `0 0 * * 1` / `0 0 1 * *` |
| Kervan = Gold alımı, kanıt basmaz | `vendor-liquidity.config.ts` `VENDOR_ID='system_caravan_trader'` + `GOLD_PRICES` (24 kod); iz `PURCHASED_GOLD` (`matching.engine.ts`) → `kazanilmisMi` = false ⇒ nötr |
| Karanlık kanallar karta ÇIKMAZ | `feature-flag.service.ts` `PHASE_FLAG_SEED` → `QUESTS_ENABLED`/`SEASON_ENABLED`/`EVENTS_ENABLED` = false; `kanallariCoz` `talep === 'BAYRAK'` && bayrak ≠ true ⇒ düşer. Ayrıca YASA-2A: bu üçü teslimatta `UNKNOWN` yazıyor (`applyMutationTx`), yani bayrak açılsa bile `ACIK` olamaz — iz bağlanmadan |
| Kapanmış kohort bir yol DEĞİL | `EARLY_ARRIVAL` `talep: 'KAPALI_KOHORT'` → asla karta çıkmaz; `HaritaYuzeyi.yok` → `yurut` `break` |
| Renk TÜRETİLİR | `renkRolu(kanal) = kazanimYolu ? 'brandGold' : 'notr'` (sunucu); iOS `HaritaRenkKanunu` token'a çevirir, karar VERMEZ; bilinmeyen rol `?? .notr` |
| Sıra SUNUCUNUN | `kanallariCoz` `.sort`: kazanım önce, ödeme sonda; iOS `HaritaKarti.swift` + `HaritaHesap.swift` içinde `sorted`/`reversed` YOK (nöbet Y6) |
| Uç nokta canlı | `user.item.route.ts` `router.get('/harita', getEnvanterHaritasiHandler)` — `/:itemId`den ÖNCE; iOS `EnvanterHaritasiService` `/users/\(userId)/items/harita` |
| Rozet kafesi TEK yerde | sunucu `kazanim.ts` `kazanilmisMi` = `startsWith('EARNED_')`; iOS aynası `KazanimIzi.rozetBasar`; harita ikinci bir test KURMAZ |
| Perf tabanı | `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min **107 fps** · hitch **14,5 ms/s** — **KIRMIZI**, park efektleri BLOK B |
| Sunucu nöbeti yeşil | `npx jest tests/item/envanter-kanal-nobeti.test.ts` → **30/30** (YASA-1…11), 2026-09-10 23:38 |

### Kazanım eğrisi — ÖLÇÜLDÜ, uydurulmadı

Zar Omegatsu BAŞINA bir kez atılır. `lfa.waterfall.ts` `roll = Math.random() * 100`
ve eşikler oran değerlerini DOĞRUDAN toplar ⇒ `BASE_DROP_RATES` **yüzde
PUANIDIR** (Primal .00009 · Ancient .0009 · Paragon .0099 · Normal .0999 ·
Basic 1.0 ⇒ Σ **%1,111** / Omegatsu, combo 0). Combo çarpanı `1 + combo × 0,0001`.
Medyan = ln 0,5 / ln(1 − p):

| combo | P(düşüş)/Omegatsu | ilk dolu hücre (medyan) |
|---|---|---|
| 0 | %1,111 | **≈ 62. Omegatsu** |
| 1.000 | %1,222 | 56 |
| 10.000 | %2,222 | 31 |
| 100.000 | %12,22 | 5,3 |
| ≥ 890.300 | tavan %100 | 1 (garantili) |

Sayılar DONUK: `tests/lfa/lfa-freeze.test.ts` `ALTIN_BASE_DROP_RATES`. Sıralama
dilimi ilk gün açılır ama yalnız ilk 100 için (`REWARD_TABLE` 1..100); yeni
oyuncunun gerçekçi ilk kanalı düşüştür.

**GÜN 0:** harita ekranı ücretsizdir ve öyle KALIR — katalogu gizlemek "zorluk
gizlenemez" hükmünü çiğner. Kazanılan şey ekran değil **HÜCRE**dir.

> 🔴 **Ölçümün çıkardığı kusur (dokunulmadı, rapor):** `lfa.config.ts`
> `Basic: 1.00 // 100%` — YORUM YALAN. Kod yüzde puanı okur, Basic %1'dir.
> Yorumdan tasarlayan biri oyuncuya "her Omegatsu bir şey düşürür" derdi; kod
> "90'da bir" diyor. Donuk test DEĞERİ kilitler, YORUMU değil.

---

## 1 · İÇERİK (EN kanonik · TR pariteli)

### 1.1 Mantra — [K], çevrilmez, ekrana basılmaz (`HaritaSozlugu`)

> **EVERY PIECE NAMES ITS ROAD.**
> **THE ROAD IS NAMED. THE WALK IS YOURS.**

**Lore:** Haritada kilit yoktur. Kilit "kapalı" der; harita "buradan geçilir"
der. Elde olmayan parça bir eksiklik değil bir YÖNDÜR — ve yönü söylemek onu
saklamaktan dürüsttür. Zorluk bir bedel değil bir mülkiyet kanıtıdır.

### 1.2 Kanal defteri — TEK KAYNAK `kanal-haritasi.ts` `KANAL_DEFTERI` (burası OKUMA kopyasıdır)

| id | iz (ölçülen) | talep | yüzey | EN ad · satır | TR ad · satır |
|---|---|---|---|---|---|
| `LFA_DROP` | EARNED_DROP | AÇIK | LFA | **LFA Drop** · Every Omegatsu you close rolls once. The chain decides, not the wallet. | LFA Düşüşü · Kapattığın her Omegatsu bir kez zar atar. Kararı zincir verir, cüzdan değil. |
| `RANK_SLICE` | EARNED_RANK | AÇIK | LEADERBOARD | **Rank Slice** · Hold a place in the standings when the board closes. This one cannot be bought. | Sıralama Dilimi · Tahta kapanırken sıralamada bir yer tut. Bu satın alınamaz. |
| `TERMINAL_CARAVAN` | PURCHASED_GOLD | AÇIK · nötr | TERMINAL | Terminal Caravan · The caravan lists it for Gold. Gold changes hands; no proof is minted. | Terminal Kervanı · Kervan onu Gold ile ilana çıkarır. Gold el değiştirir; kanıt basılmaz. |
| `SUB_DELIVERY` | GRANT_SUB | AÇIK · nötr | SUBSCRIPTION | Subscription Delivery · Arrives inside a delivery. Delivered, not earned. | Abonelik Teslimi · Bir teslimatın içinde gelir. Teslim edilir, kazanılmaz. |
| `CASH_SKU` | PURCHASED_CASH | AÇIK · nötr | STORE | Store Purchase · Bought outright. No proof badge follows it. | Mağaza Alımı · Doğrudan satın alınır. Ardından kanıt rozeti gelmez. |
| `QUEST_REWARD` | UNKNOWN ⚠ | BAYRAK | QUESTS | Quest Reward · Paid out when the day's quest closes. | Görev Ödülü · Günün görevi kapandığında ödenir. |
| `SEASON_TIER` | UNKNOWN ⚠ | BAYRAK | SEASON | Season Tier · Rides up with the tiers you climb this season. | Sezon Kademesi · Bu sezon tırmandığın kademelerle birlikte gelir. |
| `EVENT_TRACK` | UNKNOWN ⚠ | BAYRAK | EVENTS | Event Track · Handed over on the event track, to whoever finishes it. | Etkinlik Hattı · Etkinlik hattında, onu bitirene teslim edilir. |
| `EARLY_ARRIVAL` | EARNED_EVENT | KAPALI KOHORT | YOK | Early Arrival · Given to the first ten thousand. That door is behind you. | Erken Varış · İlk on bine verildi. O kapı artık arkanda. |

Bugün karta çıkan: ilk beş (bayraklar kapalı, kohort kapalı). Karanlık üçlü
bayrak açıldığı gün **ve** iz bağlandığı gün (YASA-2A) kendiliğinden belirir.

### 1.3 Boş / eksik hâl cümleleri — sunucudan (`HARITA_METINLERI`), istemci uydurmaz

| durum | EN | TR |
|---|---|---|
| `YOLSUZ` | No open road · This piece sits outside every live pool today. | Açık yol yok · Bu parça bugün hiçbir canlı havuzun içinde değil. |
| `YALNIZ_ODEME` | No earned road · Only a paid road today. Nothing here mints proof. | Kazanım yolu yok · Bugün yalnız ödeme yolu var. Burada kanıt basılmaz. |
| `KOKENSIZ` | Origin unrecorded · It arrived before the ledger did. Nothing is claimed. | Kökeni kayıtsız · Defterden önce geldi. Burada bir iddia yok. |

### 1.4 İskelet dizeleri — 25 anahtar, `Harita.strings` (EN/TR) ≡ `HaritaMetin.enYedek` (nöbet Y8)

| anahtar | EN | TR |
|---|---|---|
| `harita.title` | THE MAP | HARİTA |
| `harita.subtitle` | Every piece names its road. Nothing here is hidden. | Her parça yolunu söyler. Burada hiçbir şey saklı değil. |
| `harita.count.held` | %@ OF %@ HELD | %@ / %@ ELDE |
| `harita.count.unheld` | %@ ON THE MAP · %@ | HARİTADA %@ · %@ |
| `harita.count.none` **(2. koşumda eklendi — ZERO LAW: "0 OF T" basılmaz)** | %@ ON THE MAP · NONE HELD YET | HARİTADA %@ · HENÜZ HİÇBİRİ ELDE DEĞİL |
| `harita.card.unheld` | NOT HELD | ELDE DEĞİL |
| `harita.more` / `harita.less` | +%@ MORE ROADS / FEWER ROADS | +%@ YOL DAHA / DAHA AZ YOL |
| `harita.a11y.more` / `.less` | Shows every road for this piece / Hides the extra roads | Bu parçanın tüm yollarını gösterir / Fazla yolları gizler |
| `harita.empty.title` | EVERY POSITION IS HELD | HER MEVKİ ELDE |
| `harita.empty.body` | Nothing on the map is unheld. What remains is Quantum Reforge: levels, not pieces. | Haritada elde olmayan parça kalmadı. Kalan şey Quantum Reforge: parça değil, seviye. |
| `harita.empty.cta` | OPEN QUANTUM REFORGE | QUANTUM REFORGE'U AÇ |
| `harita.failed.title` | THE MAP DID NOT LOAD · SHOWING THE CATALOG | HARİTA YÜKLENMEDİ · KATALOG GÖSTERİLİYOR |
| `harita.failed.cta` | READ THE MAP AGAIN | HARİTAYI YENİDEN OKU |
| `harita.a11y.opens.<YÜZEY>` ×9 | Opens Laser Focus Again / the leaderboard / the Terminal caravan / subscriptions / the Terminal caravan's cash shelf / the daily quest / the Highway Pass / live events / "No destination. This road cannot be walked from here" | … (TR paritesi tabloda) |

**Ton kararı:** hiçbir dizede "merak etme / yakında / az kaldı" yok. Şart bir
teselli değil bir ölçüdür. "NONE HELD YET" bir mesafe bildirimidir, avuntu
değil. Oran · kademe adı · geri sayım · "son şans" · şans dili HİÇBİR dizede
yoktur — nöbet Y4 sunucu testinin YASA-7 desenini iki tabloda ve kartın Swift
literallerinde koşar.

---

## 2 · HAREKET — 🅿 **PARK-OLCUM**

**Sevk edilen hâlde bu hattın hiçbir dosyasında animasyon yoktur; bu bir
eksiklik değil ölçümün hükmüdür.**

### Tasarlanan efekt (park)
- "+N MORE ROADS" açılışı → `RDLMotion.akici(.reveal)` (0,22 s easeOut,
  akordiyon — repoda yaşayan token, yeni sayı yok)
- satır varışı → `RDLMotion.staggerDelay(index)` (tavan 6 × 35 ms = 210 ms)
- basılı-bırak → `LFAPressStyle` (tapIn 0,08 / tapOut spring 0,22-0,7) — bu
  VAR: yeni maliyet değil, deponun kanıtlanmış dokunuş hissi

### (a) Kare bütçesi — VERİLEMİYOR
Taban VAR ve KIRMIZI: build 360 · min 107 fps (kapı ≥110 ✗) · hitch 14,5 ms/s
(kapı ≤5 ✗). `OLCUM.md` park efektlerini **BLOK B**'ye bağlar: yalnız cihazda
"önce/sonra" örneğiyle iner, önce BLOK A gelir. Cihaz Reader'da; bu oturum
"sonra" örneğini üretemez. **Maliyet sınıfı:** `tools/perf/offscreen_baseline.txt`
kovalarının hiçbirine girmiyor (gölge · blur · gradyan · GeometryReader ·
Canvas/TimelineView · parçacık YOK; çizilen şey metin, 2pt fitil, 0,5pt çizgi,
40pt ikon). Sınıf ucuz GÖRÜNÜYOR; sayı YOK; **sayı olmadan efekt girmez.**
Aynı gün üç kardeş kalem (set-merdiveni · künye-üç-blok · köken-mührü) aynı
kararı verdi.

### (b) Reduce Motion hâli = sevk edilen hâl
"+N" dokununca satırlar **SNAP** eder: kaymadan, tam opaklıkta, tam metinle.
Boşluk değil, dürüst hâl. Efekt indiğinde `RDLMotion.honest` yol alan hareketi
120 ms çapraz-geçişe indirir; snap hâli o gün de Reduce Motion'ın hâli kalır.

### (c) Yaşam döngüsü
`repeatForever` yok ⇒ `onDisappear` borcu yok. Efekt indiğinde de tek atış.
Nöbet Y9: `HaritaKarti.swift` `ÖLÇÜM BORCU` literali dururken herhangi bir
animasyon sembolü (`withAnimation` · `.animation(` · `repeatForever` ·
`RDLMotion` · `Animation.` · `.transition(`) belirirse KIRMIZI; ham
`withAnimation(.easeInOut` koşulsuz yasak (Reduce Motion kapısını atlar).

### Kutlama
ÜRETİLMEDİ. Harita bir okuma yüzeyidir; kazanım anının töreni achievement
host'ta / `SetCompletionHost`'ta zaten yaşıyor. İzole ses YOK.

---

## 3 · UX

| soru | cevap |
|---|---|
| Hangi yüzey | `Inventory.swift` liste kuyruğu: CODEX'in altında, eski "CATALOG · N LOCKED" ızgarasının YERİNDE (`haritaVeyaKatalog`). Yeni ekran YOK. Boş envanterde de çizilir (İÇ-A1 deseni) |
| Kaç dokunuş | Profil → Envanter = 2; kart zaten açık ekranda (0); kanal satırı **3. ve SON** dokunuş → varış yüzeyi (`HaritaYuzeyi.yurut`, rota haritası TEK yerde) |
| Sahip olmayan kart | ikon silüet (`opacity 0.45` + kesikli çerçeve — `LockedRelicTile` grameri, saturation filtresi EKLENMEDİ: ölçülmemiş) · ad · "NOT HELD" nötr · en çok İKİ kanal satırı, kalanı "+N MORE ROADS" (snap) |
| Kanal satırı | `kazanim` → brandGold metin + 2pt brandGold fitil + chevron; `notr` → `colorTextDark.dimmed()`, fitil YOK, ilk nötr satırdan önce hairline ayırıcı, listenin SONUNDA |
| Boş hâl (kart) | `YOLSUZ` / `YALNIZ_ODEME` cümlesi SUNUCUDAN, nötr, dokunulmaz — kart boş bırakılmaz, ŞART söyler |
| Boş hâl (bölüm) | her mevki eldeyse: "EVERY POSITION IS HELD" + "…What remains is Quantum Reforge: levels, not pieces." + **OPEN QUANTUM REFORGE** (≥44pt) |
| Düşüş | harita okunamazsa: eski kilitli vitrin + "THE MAP DID NOT LOAD · SHOWING THE CATALOG" + **READ THE MAP AGAIN** (`oku(zorla:)`). Düşüş dürüsttür, sessiz değil; bir kez okunduysa bayat harita boş haritadan dürüsttür (5 dk TTL) |
| Sayaç | "N ON THE MAP · H OF T HELD" — üç sayı TEK evrenden (`Sayim.tutarli`, N = T − H); tutarsızsa sayı BASILMAZ; H = 0 → "NONE HELD YET" (ZERO LAW) |
| Evren | doktrin kodları (CODEX zaten set olarak çiziyor — çifte vitrin yok, İ3 kaydı) ve sarf kodları (`itemCatalog.filter(\.consumable)`) DIŞARIDA; iki küme CANLI veriden türer, literal yok |
| Sahip olunan kopya — "aynı hücre" | elde olanı harita İKİNCİ kez basmaz. Aynı hücre iki kardeş yüzeyde canlı: liste satırında `KokenMuhru` (brandGold damga, yalnız `EARNED_*`) + sahnede `KokenHucresi` (sunucunun `sourceLabel`i + kapı). `KOKENSIZ` cümlesi sunucuda hazır; iOS'ta elde olan kart çizilmediği için basılmaz — ve `UNKNOWN` izde kardeş doktrin "hiçbir şey basma" der; iki yüzey çelişmez |
| Hedef alanı | her `Button` `.frame(minHeight: 44)` + `.contentShape(Rectangle())`; **44 normalize EDİLMEZ** (HIG mutlak). Nöbet Y10: 4 düğme / 4 × 44 |
| VoiceOver | kanal satırı native `Button` ⇒ DÜĞME; etiket "<AD>. <cümle>"; ipucu `harita.a11y.opens.<YÜZEY>` (9 yüzeyin 9'u iki tabloda). `yuzey == YOK` satırı DÜĞME DEĞİL — gitmediği yere düğme konmaz; ipucu "No destination…" |
| Kazanılan ≠ satın alınan | token düzeyinde TEK yer `HaritaRenkKanunu`: `.brandGold` → `Color.brandGold`; `.notr` → `Color.colorTextDark.dimmed()`; bilinmeyen rol `.notr` (fail-closed). Kart dosyasında altın token bu kanunun dışında GEÇMEZ (Y5) |
| Sahte aciliyet | sıfır: geri sayım yok, "son şans" yok, stok sayacı yok, `CASH_SKU` penceresinin ölüm saati karta TAŞINMAZ (sunucu kararı), kırmızı nokta yok, kilit ikonu yok (Y4 + Y7) |
| Dil | kanal adı/cümlesi `HaritaDil.tr` ile `adTr/satirTr` ya da `ad/satir`; ad `uppercased(with: locale)` (TR "İ" doğru); iskelet `HaritaMetin.t` uygulama dilinden |
| Dynamic Type | punto YALNIZ `HaritaTip`ten: Inter gövde `Font.custom(_:size:relativeTo: .body)`, mono bant/simge SEMANTİK stil (`.caption`/`.caption2`, monospaced). Sabit punto sitesi bu dosyada **0** (`dinamik_tip_guard` mandalı 2.484'e tek site eklemez). Üçüncü kopya (`KanitTip`·`WitnessTip` kardeş) BİLEREK ve kayıtlı; ortak `RDLTip` üç hat inince |
| Boş durum ADI | `haritaEmptyState` + glif `map` — `bos_durum_altin_standart_guard` boş durumu SEMBOL ADINDAN keşfeder; ilk yazımdaki `hepsiElde` adı yüzeyi dört-parça yasasının görüş alanı DIŞINDA bırakıyordu (repo'nun kayıtlı kusur sınıfı). Şimdi ölçülüyor: 17 sembol tarandı, harita temiz |

---

## 4 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

1. **'Shop' satırı kazanım satırlarıyla AYNI listede, AYNI dille** (ref.
   "How to Obtain"). Alınmadı: ödeme kanalı listenin SONUNDA ve NÖTR, kazanım
   brandGold; sıra ve renk SUNUCUDAN türer, istemci yeniden karar vermez.
2. **20+ kırmızı "!" rozeti** (ref. 17: tek ekranda 20'den fazla). Alınmadı:
   bekleyen-iş rozeti bilgi değil DÜRTÜDÜR. Bu haritada kırmızı nokta yoktur;
   hiçbir satır "yapılacak iş" olarak işaretlenmez (Y7).
3. **Kanalın yanına oran/kademe iddiası.** Alınmadı: `resolveTieredDrop` önce
   kademeyi, sonra havuzdan rastgele eşyayı çeker — "bu eşya Ancient'ten
   gelir" bugün YANLIŞ olur. Kart yalnız KANAL söyler (Y4).
4. **Kilit ikonu / "LOCKED" dili.** Alınmadı: kilit "kapalı"yı söyler; biz
   ŞART söyleriz. Silüet + "NOT HELD" + yol.
5. **"Şu paketten çıkar" yönlendirmesi ve kart-açılış nadirlik sinematiği.**
   Alınmadı: loot box/gacha yok, sahte kıtlık yok, whale-avı yok.
6. Referansın özel isimleri · ikonografisi · hamle adları taşınmadı. Alınan tek
   şey MEKANİZMADIR: *nesne kendi kanalını taşır ve kanal gezilebilir.*

---

## 5 · NÖBET — `tools/numbers/envanter_haritasi_guard.py` (11 yasa + vakum)

| yasa | adı | ne çiviler |
|---|---|---|
| Y1 | HARITA-CAPA CANLI | `EnvanterHaritasi.swift` başlığındaki 7 `HARITA-CAPA: <yol> :: <sembol>` iddiası sunucu diskinde açılır, sembol YORUMSUZ gövdede aranır |
| Y2 | KANAL METNİ SUNUCUNUN | kartta hiçbir kanal ADI literal değil (26 sunucu adı sunucudan okunup kartta aranır); kart `ad/adTr` · `satir/satirTr` · `HaritaDil` · `bosDurumMetni` okur |
| Y3 | İKİ BİRLİK AYNADA | `HaritaKanalId`≡`KanalId` · `HaritaYuzeyi`≡`VarisYuzeyi` · `HaritaRenkRolu`≡`RenkRolu` · `HaritaBosDurum`≡`BosDurum`; Swift alanları ⊆ TS arayüzleri |
| Y4 | ORAN / ACİLİYET YOK | EN+TR tablo + kart literalleri: sunucu YASA-7 deseni (yer tutucular sökülerek) |
| Y5 | KAZANILAN ≠ SATIN ALINAN | altın TOKEN yalnız `HaritaRenkKanunu` `.brandGold` dalında; `.notr` dalı altın taşımaz; `?? .notr` |
| Y6 | SIRA SUNUCUNUNDUR | `sorted`/`reversed`/`shuffled`/`kanallar.filter` YOK; katlama `prefix` + `GORUNEN_TAVAN`; "+N" var |
| Y7 | DÜRTÜ YOK | kırmızı · "!" · badge · kilit · Timer/countdown/Date() YOK |
| Y8 | METİN AYNASI | `enYedek` ≡ EN (anahtar+değer) · TR ≡ EN küme · boş değer yok · 9 yüzey × 2 tablo ipucu · kartın çağırdığı her anahtar tabloda |
| Y9 | ÖLÇÜLMEMİŞ HAREKET GİRMEZ | `ÖLÇÜM BORCU` dururken animasyon sembolü yok; ham `withAnimation(.easeInOut` koşulsuz yasak |
| Y10 | HEDEF 44 + DÜĞME | Button sayısı = `.frame(minHeight: 44` sayısı = `contentShape` sayısı; 44 normalize edilmez; `onTapGesture` yok; `acikMi` dallanması; `.yok → break` |
| Y11 | ÖLÜ HARİTA YOK | `Inventory.swift` `HaritaBolumu(` + `EnvanterHaritasiStore()` + `harita.oku()`; düşüş söylenir; servis `/items/harita` |

Vakum: dedektör kendi sınavını verir (yorum sökücü · önizleme kesici · çapa/
union/arayüz/sözlük/case ayrıştırıcıları · rol-vs-token ayrımı · Y4 yer
tutucu); dosya yoksa/sunucu yoksa/0 çapa → 🔴 ÖLÇÜLEMEDİ.

> **Nöbetin kendi dersi (2. koşum):** ilk yazım `rol == .brandGold` enum
> dalını altın TOKEN sanıp kendi ilk koşusunda kırmızı yandı. Rol ile token
> ayrıldı (`ALTIN_TOKEN` = `Color.brandGold` · `brandGold.opacity` ·
> `(.brandGold)`), dedektör sınavına o ayrım eklendi. Yanlış kırmızı da kırık
> bir kapıdır.

---

## 6 · KANIT — mutasyon karnesi + derleme

**M0:** ✅ "7 çapa canlı, 26 sunucu adı kartta yok, 24 anahtar aynada, 4 düğme/4×44pt, 11 yasa"

| mutasyon | kırdığı yasa | sonuç |
|---|---|---|
| MH1 `.notr` dalı `Color.brandGold` döner | Y5 | 🔴 "NÖTR dal altına boyanmış" |
| MH2 `Array(kart.kanallar.reversed())` | Y6 | 🔴 "kart kanalları YENİDEN SIRALIYOR: `.reversed(`" |
| MH3 kanal satırı `minHeight: 32` | Y10 | 🔴 "4 düğmeye karşı 3 `.frame(minHeight: 44`" |
| MH4 kanal adı `"LFA Drop"` literalinden | Y2 | 🔴 "kart kanal adını KENDİ yazıyor" |
| MH5 `// harita.oku()` | Y11 | 🔴 "`Inventory.swift` haritayı OKUMUYOR" |
| MH6 `withAnimation(.easeInOut(duration: 0.3)) { acik.toggle() }` | Y9 | 🔴 "`ÖLÇÜM BORCU` dururken hareket sembolü: `withAnimation`" |
| MH7 `"RANK_SLICES"` | Y3 | 🔴 "`HaritaKanalId` ≠ TS `KanalId`" |
| MH8 `enYedek` "NOT HELD" → "NOT OWNED" | Y8 | 🔴 "yedek ile EN AYRIŞMIŞ" |
| KONTROL mantra cümlesi değişir | hiçbiri | ✅ yeşil KALDI |
| M0 geri koyma sonrası | — | ✅ yeşil |

Sekiz mutasyonun sekizi DERLENEBİLİR değişikliklerdir (tip bozan mutasyon
kanıt değil). Yedek + karne: `reports/envanter-haritasi-mutasyon-2026-09-10/`
(`orijinal/` dört dosya + `karne.txt`). Koşucu `--kurtar` taşır; keşif deseni
tek parça yazılmadı (`nobetler.sh` onu nöbet sanmaz).

**Derlenen kanıt:** `swiftc -parse-as-library HaritaHesap.swift
envanter_haritasi_probe.swift` → 12/12 sınav ✅ (evren dışlama · N = T − H
200 rastgele evrende · katlama sırayı korur · "+N" yalnız tavan aşılınca).
**Sözdizimi:** 7 dosya `swiftc -parse` exit 0. **Tablo:** `plutil -lint` EN/TR OK.
**strings_doctor:** Harita tablosu için sıfır bulgu; bloklayıcı sınıflar 0;
kırılan mandallar (C12/C14) başka hatların dosyalarında
(`MarketProvenanceLine` · `UserCard` · `QuestStripView`).
**Sunucu:** `tests/item/envanter-kanal-nobeti.test.ts` 30/30 ✅.

### 6.1 Komşu nöbetler — bütün suit, sınıflandırılmış

`tools/nobetler.sh` bu turda HİÇ koşamadı: başka bir hattın izlenmeyen
`tools/numbers/unvan_muhru_mutasyon.py` dosyası keşif desenini taşıyor ve
koşucu ilk satırda çıkıyor (dosyaya dokunulmadı — o hattın işi). Keşif
mantığı `/tmp`de birebir kopyalanıp (elle liste yok, `*_mutasyon.py`
atlanır) koşuldu: **274 nöbet · 260 yeşil · 14 kırmızı · kırmızıların
HİÇBİRİ bu hattın dosyasını anmıyor.** İlk koşumda üçü BENİMDİ ve kapatıldı:

| nöbet | ilk koşum | ne yapıldı |
|---|---|---|
| `altin_yasasi_guard` | 4 kutsanmamış altın çapası (HaritaRenkKanunu 0,0,6 · HaritaKartiGorunumu 0,0,1 · HaritaOkumaNotu 0,0,2 [= `#Preview` fikstürü, nöbet son tipe yazar] · HaritaRenkRolu 0,0,1) | nöbetin ÖLÇTÜĞÜ tuple'larla `altin_yasasi_allow.txt`e 4 satır KAZANILDI (gerekçeli) — tahmin değil ölçüm |
| `dinamik_tip_guard` | kartta 17 sabit punto sitesi | `HaritaTip` kapısı; dosyada 0 site. Mandal hâlâ kırmızı: **2536 > 2484, +52 başka hatların** (Tally/Sefer/…) |
| `kilitli_vitrin_guard` | KAPI 1+2 kapalı: çağrı yerlerinde `remainingCatalogSection` literali yoktu | ad geri alındı: `remainingCatalogSection` = harita-veya-ızgara, eski ızgara `lockedCatalogGrid`; iki kapı ✅ |

Kalan 14 kırmızı, dosya adıyla başka hatların: `dokunus_hissi` (LineDepthRail · TallySeridi) · `dizi_nesri` (+2 = `LineDepthRail.p`) · `strings_doctor` (C12/C14 mandalı: MarketProvenanceLine · UserCard · QuestStripView; Harita tablosu için 0 bulgu, bloklayıcı 0) · `nobet_vakum_kapisi` (kör 4 < taban 5 — taban DÜŞÜRÜLMELİ, biri kör bir nöbeti düzeltmiş) · `altin_yasasi` (AvDefteriCekirdegi · TallySeridi) · `bos_durum_altin_standart` (WitnessSheet ×2) · `build_borcu` (telefon borcu — ana oturum) · `dinamik_tip` (+52) · `ios_sozlesme` (TallyCekirdegi) · `kanon_hex` (Sefer · Tally) · `kazanim_sicili_icerik` (KazanimIzi `sicil.empty.opening.title` ölü anahtar) · `nobet_strings_capasi` (av_defteri nöbeti çıpasız) · `tek_bos_durum` (LineDepthRail · TallySeridi) · `tek_yukleme_dili` (+1 spinner, Trade.swift ×6).

Bu hattın dokunduğu komşu nöbetlerin hepsi yeşil: `koken_muhru` (Inventory.swift `acquisition: item.acquisition` yerinde) · `koken_kapisi` · `kazanim_sicili` · `kilitli_vitrin` · `hedef_alani` (21 ≤ 21) · `tap_a11y` · `reduce_motion_kapisi` · `olu_tap` · `bos_durum_altin_standart` (harita için) · `tek_bos_durum`.

> ⚠ **BORÇ — SwiftUI gövdesi derlenmedi:** bu makinede `xcodebuild` yok
> (`xcode-select` CommandLineTools). `HaritaKarti.swift`, `Inventory.swift`
> bağlantısı ve depo/servis yalnız SÖZDİZİMİ düzeyinde doğrulandı; tip
> denetimi ilk Xcode build'inde koşar. Kullanılan her sembol diskte ölçüldü
> (`pushLFA` · `pushLeaderBoard(context:)` · `pushTerminalCaravan` ·
> `pushPurchase(tab:)` · `pushDailyChallenge` · `pushHighwayPass` ·
> `pushLiveEvents` · `pushQuantumForge` · `ItemIcon(itemCode:imageUrl:size:)` ·
> `Color.dimmed()` · `LanguageManager.shared.locale` · `HaritaKanali:
> Identifiable`), ama ölçülmüş sembol derlenmiş kod değildir.

---

## 7 · DOSYALAR

**1. koşumdan (olduğu gibi alındı, yeniden yazılmadı):**
- `CryptoHighway/Model/EnvanterHaritasi.swift` — model + 7 HARITA-CAPA + rota haritası
- `CryptoHighway/Service/BackendService/EnvanterHaritasiService.swift`
- `CryptoHighway/ViewModel/EnvanterHaritasiStore.swift`
- `CryptoHighway/Components/Inventory/HaritaMetin.swift` (+ `harita.count.none`)
- `CryptoHighway/Localization/en.lproj/Harita.strings` · `tr.lproj/Harita.strings` (+ `harita.count.none`)
- sunucu (commit `48b44e5`): `src/features/user/item/kanal-haritasi.ts` · `envanter-haritasi.kurulum.ts` · `envanter-haritasi.service.ts` · `envanter-haritasi.controller.ts` · `user.item.route.ts` (`/harita`) · `tests/item/envanter-kanal-nobeti.test.ts`

**2. koşumda üretilen:**
- `CryptoHighway/Components/Inventory/HaritaKarti.swift` — `HaritaTip` (punto kapısı) · `HaritaRenkKanunu` · `HaritaBolumu` · `HaritaKartiGorunumu` · `HaritaOkumaNotu`
- `CryptoHighway/Components/Inventory/HaritaHesap.swift` — saf evren/sayım/katlama
- `CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift` — `@StateObject harita` · `harita.oku()` · `remainingCatalogSection` (= harita, düşüşte `lockedCatalogGrid`) · `sarfKodlari` (+43/−4 satır; kilitli ızgara düşüş yolu olarak KALDI)
- `tools/numbers/altin_yasasi_allow.txt` — 4 satır EKLENDİ (paylaşılan dosya; başka bir hat da aynı turda 2 satır ekledi — yalnız sona eklendi, mevcut satıra dokunulmadı)
- `tools/numbers/envanter_haritasi_guard.py` · `tools/numbers/envanter_haritasi_mutasyon.py` · `tools/numbers/envanter_haritasi_probe.swift`
- `reports/envanter-haritasi-mutasyon-2026-09-10/{orijinal/,karne.txt}`
- bu paket

---

## 8 · AÇIK BULGULAR (kod yazılmadı, rapor)

1. **`lfa.config.ts` `Basic: 1.00 // 100%`** — yorum yalan, kod %1. LFA DONUK;
   yorum bile düzeltilmedi (ana oturum kararı). Donuk test değeri kilitler,
   yorumu değil ⇒ yalan süresiz yaşar.
2. **YASA-2A açığı (sunucu, ölçülmüş):** görev · sezon · etkinlik ödülleri
   `applyMutationTx` geçidinden `UNKNOWN` izle akıyor. Bayrak açılmadan ÖNCE iz
   bağlanmalı; yoksa harita altın söz verir, teslimat rozetsiz gelir. Sunucu
   nöbeti bunu kapıda tutuyor (çelişen kanal `ACIK` olamaz).
3. **`refinement.service.ts` stack birleşme dalı** `kazanimIziniYukselt`
   çağırmıyor (kardeş köken-mührü hattının bulgusu) — kazanılmış parça satın
   alınmış stack'in üstüne dövülürse iz yukarı çıkmaz.
4. **Kardeş künye hattı `kunye.hand.more`** dizesi "TOP 25 EACH DAY" ve
   "RANKS 26–100" sayılarını ELLE yazıyor (`KunyeMetin.swift`, bu tur
   değişti). `REWARD_TABLE` kayarsa o cümle sessizce yalan olur; haritanın
   yaklaşımı (sayı yok, kanal var) orada da geçerli. O hattın nöbetine
   bırakıldı; burada dokunulmadı.
5. **Derleme borcu:** bkz. §6 — Xcode olmayan makinede SwiftUI gövdesi tip
   denetiminden geçmedi.

## 9 · Reader'a giden

**YOK.** Harita bir kadraj/adlandırma/copy kalemidir (SKILL kararı, Reader'ın
vetosu saklı). Efekt parkı bir ölçüm kararıdır ve Reader'dan okuma istemez —
"sonra" örneği bir sonraki oyun oturumunun otomatik `perf_sample`larıdır (T22).
