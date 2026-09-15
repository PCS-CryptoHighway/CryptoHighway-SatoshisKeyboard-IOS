# İÇERİK ÜRETİMİ — 228 referans ekranından CryptoHighway'e özgü derinlik

**Belge:** `icerik-uretimi-2026-08-19.md` · **Gövde (2. koşuş):** 2026-08-22
**Girdi:** İ0 (talep) · İ1 (`derinlik-olcumu.md`, 228/228 görüntü) · Ü4 çaprazı (`piksel-plani-2026-08-19.json`, 256 kalem) · 1. koşuş gövdesi
**Bu koşuşun farkı:** 1. koşuşta **KAZANIM YASASI YOKTU**. Ölçüldü: o gövdede `combo` 0 kez, `zincir` 0 kez geçiyordu — dokuz kanalın ikisi hiç kullanılmamıştı. Bu gövde yasayı **eksene** koyar ve her kalemi bir kanala bağlar.

> **Ü5 DAMGASI.** CryptoHighway sayılarının tamamı bu oturumda iki depoda sembolle yeniden ölçüldü. Prod DB sayıları 2026-08-22 salt-okur ölçümünden gelir. Referans oyun kolonu yeniden ölçülemez (228 görüntü tek seferlik okundu) — o kolon İ1'den **taşınır** ve öyle etiketlenir.

---

## 0. KAZANIM YASASI — belgenin ekseni

### 0.1 The Reader, birebir (2026-08-22)

> *"250 dolarlık külliyat ve downloads içindeki görsellerden yapılacak içerik entegrasyonu vardı, biz parayla değil, LFA laser modülü gibi authentic bize uyarlıcaktık, parayla satacağımız da olacak ama genellikle, lfa combo, ödül, zincir, streak, sıralama, quest, highwaypass, vip, etkinlik, vb şekilde oyuncular elde edecekti."*

### 0.2 DOKUZ KAZANIM KANALI — hiçbiri boş kalmaz

Kanal bir süs değil, **kodda ölçülmüş bir teslim yolu**dur. Her kanalın bugünkü gerçek teslim mekanizması:

| # | Kanal | Bugünkü teslim mekanizması (sembolle çapalı) | İçerik verebilir mi |
|---|---|---|---|
| ① | **LFA combo** | `ComboTier` (LFAPlayView) — idle + **10 basamak**, `forCombo` eşikleri 1·10·100·1K·10K·100K·1M·10M·100M·1B; `rung` = "n/10"; zirve `lfaPeakCombo`'ya **chain-complete'te** yazılır (tek yazar: `LFAOmegatsuResultHost`) | EVET — basamak/sicil |
| ② | **ödül** | `lfa.drop.ts#resolveDrop` → `resolveTieredDrop` (38 kodluk havuz, düzgün rastgele) + `resolveBasicDrop` (3 tüketilen) + `DailyReturnSlot.itemsJson` | EVET — item |
| ③ | **zincir (chain)** | `daily-challenge.config.ts` başlığı: *"tap → (≤1,9 sn) Ultimate → (≤4,0 sn) Omegatsu = **1 chain**"*. Sayaçlar: `UserMissionProgress.currentChainCount` / `longestChainCount` / `dailyChainCount` + `dailyChainDate`. İkinci eksen: `identity-mastery.service.ts#GILD_THRESHOLD = 25` → `UserItem.masteryCount` / `gildedAt` | EVET — yaldız + hedef |
| ④ | **streak** | `StreakTier` 7 kademe + **`milestones = [7, 30, 90, 365, 730, 1280]`** (kanonik tek kaynak); `computeDailyStreakP1xReward = streakDays × 1000` P1X; defter `/intel/leaderboard/streak` | EVET — rozet + kilometre taşı |
| ⑤ | **sıralama** | `LBModule` 6 hat gösteriyor, `leaderboard.service.ts` 3'ünde koşulsuz `getEmptyLeaderboard`. Ödül altyapısı VAR: `LeaderboardRewardConfig`/`Tier`/`Distribution` + `distributeLeaderboardRewards → grantReward`; şemada `itemCode` alanı mevcut | EVET — ama config ölçülmedi (§6-3) |
| ⑥ | **quest** | `QuestDefinition` — prod 6/6 `active`; `rewardGold` + `rewardItemsJson`; metric 3 tür (`OMEGATSU_COMPLETE` · `LFA_DROP` · `TRADE_COMPLETE`) | EVET — 2/6 bugün scroll veriyor |
| ⑦ | **Highway Pass** | `SeasonRewardTier.itemsJson` (FREE\|PREMIUM); HXP kaynağı `season.service.ts#XP_CONFIG` — LOGIN 100×1 · OMEGATSU 20×50 · LFA_DROP 30×30 · TRADE 40×25 · FIGHTARENA 25×10 | EVET — S2'de itemli kademe **0** |
| ⑧ | **VIP** | `VipTierConfig` 5 kademe; perk **yalnız kozmetik + stipend** (`frameMotif` · `color` · `monthlyStipendGold`) — şemada power alanı YOK | KISITLI — §0.5 |
| ⑨ | **etkinlik** | `LiveEvent.rewardConfigJson` = **tam görünür** rank ödül tablosu (`seed-events.ts` başlığı: *"loot-box/şans yok"*); `UserLiveEventEntry` | EVET — 3 etkinliğin 3'ü ENDED |

### 0.3 YÜRÜTME KURALI

> **Her içerik kalemi bir kazanım kanalına bağlanır. Kanalı olmayan içerik ÜRETİLMEZ.**
> Bir içerik *"nasıl elde edilir"* sorusunu **tek cümleyle** cevaplayamıyorsa plana girmez.
> Satılacak kalemler ayrıca işaretlenir ve **AZINLIKTA** kalır — oranı §4.4'te yazılıdır.

Sahipsiz içerik ölüdür. Bu belgede reddedilen 8 kalemin (§3.5) çoğu tam bu testte düşmüştür: nesne güzel, kanal yok.

### 0.4 EMSAL: LFA Laser — kopyalama değil AUTHENTIC UYARLAMA

`LFALaserView.swift` bir tür bütününden (idle/pasif gelir oyunları) alınmış bir ilkenin bize uyarlanmış hâlidir. Ne taşındı, ne taşınmadı:

| Taşınan (İLKE) | Taşınmayan (BİÇİM) |
|---|---|
| "Oynamadığın saatte de büyüdün" hissi | Türün adı, ikonu, kart yığını |
| Tek toplu teslim (`harvestCard`) | "Speed up — %25 daha hızlı" ücretli hızlandırma |
| Dürüst getiri dili (dosya notu: *"Laser dürüst getiri dili — Masters iması yok"*) | Uydurma çarpan vaadi |
| Kendi rotası (`pushLFALaser`, Side-Navigator, Try-Train altı) | Türün gezinme mimarisi |
| Kendi görsel dili (2026-04-26 yeniden yazım: *"minimalist milyarder"* — tek accent, bol whitespace) | Sci-fi 3 kartlı yığın |

**Uyarlamanın dört şartı** — §4'teki her kalem bu dörtlüyü taşır:
1. **İlke taşınır, isim/görsel/metin taşınmaz.**
2. **Kendi rotası vardır** (Route Doğumda Atanır).
3. **Kendi dilimiz konuşulur** (ölçülen sayı, vaat yok).
4. **Bir kazanım kanalına bağlıdır.**

### 0.5 ÖRNEK ALINMAYAN — gacha/para modeli

İ1'in tespiti: referansta 228 yüzeyin **203'ü (%89,0)** erişilebilir; ödeme arkasındaki 23 yüzeyin **20'si tek mahallede** — dükkânda. Savaş, sıralama, sosyal, yükseltme, etkinlik, görev, kozmetik ve hub yüzeylerinin ödeme arkasında olanı: **0**.

**Alınan tek büyüklük ÜCRETSİZ OYNANABİLİR DERİNLİKTİR.** Alınmayanlar:

| Alınmayan | Yasa |
|---|---|
| Gacha / çekiliş / pity çubuğu / havuz oranı (IMG_3328 · IMG_3334 · IMG_3341) | YASAK-24 + YASAK-10 (LOOT BOX YASAK) |
| Paket / fiyat / çapa mekaniği ("Save $X", üstü çizili fiyat) | `referans-analizi-43.md` §F |
| `COMING SOON` (referansta üç yerde) | §F → karşılığı **`Sealed.` / `Mühürlü.`**, tarih verilmez |
| `SOLD OUT` + uygulama-dışı satış | §F → sahte kıtlık + Apple 3.1.1 |
| `SPEED UP — %25 daha hızlı` | §F → zahmetsizlik yasağı |
| `Rate Locked While Subscribed` | §F → kayıp korkusuyla tutma |
| İsim · görsel · birebir metin | İ1 başlığı: *"Bu belgedeki adlar yalnız derinlik kanıtıdır, taşınmaz"* |

**⑧ VIP hakkında dürüst kayıt.** `accrueVipPoints`'in tüm çağıran listesi ölçüldü — **tek çağıran var**: `purchase.service.ts:691`, doğrulanmış transaction üzerinden. Yani bugün **VIP puanı yalnız satın almadan birikir**. Bu, kanalı yasadışı yapmaz (perkler kozmetik + stipend, pay-to-win yok) ama VIP'e bağlanan her kalemi **SATILAN** sınıfına sokar ve azınlık kotasına yazar. VIP puanının oyundan da birikmesi bir **ekonomi kararıdır** — ajan vermez, Reader'ın elindedir (§6-7).

---

## 1. ÖLÇÜM — hedef derinlik vs bugünkü derinlik

### 1.1 🔴 GÖRÜNMEZLİK: sorunun şekli değişti

Bugün prod'da salt-okur ölçülen tablo, "içerik eksik" teşhisini çürüttü:

```
Katalog ................... 41 item
Hiç kimsede olmayan ....... 0        ← "26'sı yok" iddiası ÇÜRÜDÜ
Medyan oyuncu GÖRÜYOR ..... 10 / 41  (%24)
Ortalama .................. 13,9     (%34)
En az / en çok ............ 1 / 41
```

**Sebep tek satır.** `Inventory.swift` → `userItems.filter { $0.quantity > 0 }` (dosyada **iki** yerde: liste kaynağında ve `codexRow` içinde). Envanter yalnız **sahip olunanı** gösteriyor. Sahip olunmayanın kataloğu/vitrini yok:

```
grep -rn "notOwned|lockedItem|itemCatalog|allItemsCatalog" --include='*.swift' CryptoHighway/  → 0
VAKUM POZİTİF KONTROL: grep -rn "userItems" ...                                               → 110
```

Tarama sağır değil. Yüzey gerçekten yok.

> **⇒ MEDYAN OYUNCU İÇİN KATALOĞUN %76'SI VAR OLMAYAN İÇERİKTİR.**

**⚠ Bu sayı bir kez YANLIŞ çıktı.** `groupBy._count.itemId` benzersiz item değil **SATIR** sayıyor (688 satır → bir oyuncuda "152 item"; 41 kataloglu bir dünyada imkânsız). `Set` ile yeniden sayıldı. Aynı disiplin bu oturumda ikinci kez iş gördü: `ItemIcon.swift#localAsset` içinde ham `case` sayımı **45** verdi; sınıflandırılınca **4 tier-suffix + 41 itemCode** çıktı. Ham sayı sınıflandırılmadan kullanılmaz.

### 1.2 🔴 GÖRÜNMEZLİK KANAL KANAL — ve içerideki emsal

Görünmezlik yalnız item'da değil. Dokuz kanalın hepsi bugün ölçüldü:

| # | Kanal | Aile | Katalogda | Medyan oyuncunun GÖRDÜĞÜ | Ölçüm yeri |
|---|---|---|---|---|---|
| ① | LFA combo | `ComboTier` basamağı | **10** | **10 (%100)** | `LFATutorialView#comboLadderSection` → `ForEach(ComboTier.allCases.filter { $0 != .idle })` — label/range/rung enum'dan türer |
| ② | ödül | Item kodu | **41** | **10 (%24)** | prod: benzersiz kod / kullanıcı medyanı |
| ③ | zincir | Günlük modifier | **7** | **1 (%14)** | `getModifierForDate` yalnız bugünü döner |
| ④ | streak | `StreakBadgeT1…T7` | **7** | **1 (%14)** | 7 imageset diskte; `StreakBadge(` render yeri sayısı **1** (`HeaderStreakBadge`), `forStreak(days)` tek kademe döner |
| ⑤ | sıralama | Gösterilen hat | **6** | 6 — ama **3'ü kalıcı boş** | `LBModule.allCases` 6; `getEmptyLeaderboard` koşulsuz 3 `case` |
| ⑥ | quest | `QuestDefinition` | **6** | **6 (%100)** | prod 6/6 `active`; `QuestStripView` hepsini listeler |
| ⑦ | Highway Pass | Sezon kademesi | **100** | 100 — ama **itemli 0** | `seed-season-2.ts` → `itemsJson: []` (her iki şeritte) |
| ⑧ | VIP | Kademe çerçevesi | **5** | **2 (%40)** | `VIPStatusView`: `hero(current)` + `ladderBar(next)`; beşinin tamamı hiçbir yerde |
| ⑨ | etkinlik | `LiveEvent` | **3** | **0** | üçü de ENDED; `endsAt` 03/07 Ağustos ⇒ 14 günlük `past` penceresinin dışında |

**Bu tablonun en önemli satırı ①'dir.** Combo merdiveni **zaten tam görünür** ve **katalogdan türetiliyor** — hiçbir sayı elle yazılmıyor (dosya yorumu: *"aralıklar `ComboTier.range`'den gelir"*). Yani aradığımız çözüm **oyunun içinde zaten bir kez doğru yapılmış**. §4'ün sekiz kaleminin tamamı bu iç emsalin kopyasıdır: **kaynak enum/katalog → tam liste → oyuncunun kendi işareti.**

### 1.3 Açık tablosu (referans kolonu İ1'den TAŞINDI; CH kolonu BUGÜN ölçüldü)

| Ölçü | Referans (İ1, 2026-08-20) | CryptoHighway (2026-08-22) | Açık |
|---|---|---|---|
| **Adlandırılmış nesne (veride sayılan)** | ≈370 | **109** | **≈3,4×** |
| Adlandırılmış nesne (katalog türetimi) | ≈600 (≈) | 109 | ≈5,5× ⚠ ölçek farklı — §6-1 |
| Envanter / item kalemi | ≥90 | **41** | ≈2,2× |
| Ayrı sistem | ≈70 | ≈15 | ≈4,7× |
| Ücretsiz oynanış modu | 28 | 1 (LFA) | 28× — **kapatılmayacak, DONUK ve doğru** |
| Uzun vadeli merdiven | ≈70 | ≈9 | ≈7,8× |
| Sıralama hattı — gösterilen | 16 | **6** | 2,7× |
| **Sıralama hattı — GERÇEK** | 16 | **3** | **5,3×** |
| Günlük yenilenen ayrı kalem | ≥31 | **10** | ≈3,1× |
| Günlük döngünün yayıldığı sistem | 20 | **4** | **5×** |
| **Eş zamanlı AKTİF süreli hat** | 20 (13'ü ücretsiz) | **0** | varlık/yokluk |

**102 → 109 düzeltmesi (Ü5).** 1. koşuşun 102'lik sayımı **iki aileyi kaçırmıştı**: `StreakBadgeT1…T7` (7 ayrı imageset, diskte doğrulandı) sayılmamıştı. `ComboTier`'in 10 basamağı ise **adlandırılmış BASAMAK** sınıfına yazıldı, nesne sayımına girmedi — SPARK/COMBO/…/ABSOLUTE bir durumun adıdır, bir varlığın değil. 102 + 7 = **109**. `dailyMarketOffer` (prod = 2) yine girmedi: mevcut çiftler üzerine yazılan teklifler, adlandırılmış nesne değil.

### 1.4 Bugünkü prod gerçeği (ölçüm damgası — 2026-08-22)

```
Item ACTIVE ................ 41   (tüketilmeyen 39 · drop havuzu 38)
   BUSHIDO_×5 · TEMPEST_×5 · TETSU_×5 · ITM_(001–011,013,015)=13
   APS_MASTER · ATACK_MASTER · CRITICAL_OVERDRIVE · FIRE_MASTER · KEYBOARD
   MOMENTUM_LENS · OMEGATSU_MASTER · PRISM_REFRACTOR · REFINE_MASTER · ULTIMATE_MASTER
   GOLD · REFINEMENT_BOOST_SCROLL · REFINEMENT_COPY_SCROLL
season_launch_1 ... ENDED  · 100 kademe · itemli 9  (FREE t10/t30/t50 · PREM t5/10/20/30/40/50)
season_2 .......... ACTIVE · 100 kademe · itemli 0
   S1: ilerleyen 71 · ULAŞILAN EN YÜKSEK KADEME 17 · tier≥5: 3 kişi · premium 0 · claim 30
   S2: ilerleyen  5 · ULAŞILAN EN YÜKSEK KADEME  3 · tier≥5: 0 kişi · premium 0 · claim  3
LiveEvent .......... 3, üçü de ENDED
QuestDefinition .... 6, 6'sı da active
FeatureFlag (13) ... DAILY·QUESTS·SEASON·VIP·EVENTS·ORDERS·OFFERS·GUEST·REFORGE_TRIAL·IDENTITY_CLAIM = AÇIK
                     ADS · BOTS · TME_ENABLED = KAPALI
kullanıcı 43 · userItem satırı 701 · item sahibi kullanıcı 27  (16 kullanıcıda SIFIR item)
benzersiz item kodu / kullanıcı:  min 1 · MEDYAN 10 · max 41
katalogda hiç dokunulmamış kod: YOK (41/41 en az bir oyuncuda)
son 7 gün: 9 misafir + 1 e-posta + 0 OAuth · misafir→kalıcı 0/14 · GERÇEK NAKİT $0
```

### 1.5 Tablodaki en sert dört satır

1. **Sezonun 100 kademesi 30 gün boyunca 0 adlandırılmış nesne teslim etti.** S1'de tek adlandırılmış nesne PREMIUM t50'deydi; premium satın alan 0, ulaşılan en yüksek kademe 17. S2 merdiveni **sıfıra düşürdü**. ⑦ Highway Pass kanalı bugün **item taşımıyor**.
2. **Medyan oyuncu 41 nesnenin 10'una dokunmuş (%24)** — ve kalan 31'in 15'i silüet olarak görünebilir, ama yalnızca ≥1 item'ı olana; **16/43 oyuncuda o kapı da kapalı** (`codexSection` bugün `itemList`'in `else` dalının içinde).
3. **Sıralamada 6 hat gösteriliyor, 3'ü gerçek.** Aynı sunucuda **bağlanmamış 5 gerçek uygulama** duruyor; `mindleague`'in kapısı ölçüldü: `TME_ENABLED = false`.
4. **④ streak kanalında 7 rozet üretilmiş, oyuncu 1'ini görüyor.** 7 imageset diskte, tek render yeri `HeaderStreakBadge`. Kanonik merdiven `[7, 30, 90, 365, 730, 1280]` kodda yazılı ve oyuncuya **hiçbir yerde bütün olarak gösterilmiyor**.

---

## 2. İ2 SÜZGEÇ — kopyalanmayacaklar

`derinlik-olcumu.md` §9'un 12 yapı ilkesi. Her ilke **sekiz süzgeçten + kanal testinden** geçti. **Elenen de kayıttır.**

### 2.1 Süzgeçler

| Süzgeç | Ne eler |
|---|---|
| **sahte kıtlık** | Arkasında alınabilir kalem olmayan rozet/sayaç/"son X saat" |
| **uydurma sayı** | Ölçülmemiş oran/çarpan/yüzde; iki kaynaklı sayı (istemci ile sunucu ayrı yazıyorsa) |
| **zahmetsizlik dili** | "daha hızlı", "atla", "kolaylaştır" — doktrin: *"it is going to hurt more"* |
| **pay-to-win** | Parayla alınan güç. `VipTierConfig` şemasında power alanı YOK — bu sınır korunur |
| **karanlık vaat** | Gelmeyecek şeyin sözü; "yakında"; koşulu yazılmayan kilit |
| **baskı aracı** | Kayıp korkusuyla tutma; kalıcı içeriğe geri sayım (`TimeWindowLabel` mührü: *"Kalıcı içeriğe sayaç KONMAZ"*) |
| **P1X satışı imâsı** | P1X yalnız oyunda kazanılır; hiçbir SKU/kademe/perk P1X taşımaz |
| **loot box** | Gizli oran, pity çubuğu, kapalı havuz |
| **KANAL TESTİ** | Dokuz kanaldan birine bağlanamıyorsa üretilmez |

### 2.2 12 ilkenin hükmü

| # | İlke (İ1 §9) | Hüküm | Kanal | Gerekçe (sembolle çapalı) |
|---|---|---|---|---|
| 1 | Tek reset saati, çok sayaç | **DARALTILDI** | ③ + ⑥ | Reset saati BİZDE VAR (UTC 00:00; quest/daily-return/daily-challenge/season). "Her yüzeye sayaç" → **baskı aracı** süzgecinde eledi. Hayatta kalan: `QuestStripView`'ın sabit `"00:00 UTC"` dizesi (`quest.strip.cleared.next` · `quest.strip.empty.body`) DailyReturn'ün **yerel saat** diline çekilsin — aynı ekranda üç zaman dili var. |
| 2 | Bekleyen-iş rozet haritası (IMG_3227: 20+ kırmızı "!") | **GEÇTİ (şartlı)** | ②③④⑥ | Şart: rozet varsa arkasında **alınabilir kalem VAR**. Şartsız hâli **sahte kıtlık**tır. Bugünkü karşılık `PulseLedger`; kapsamı satır değil pano. |
| 3 | **Kilidi göster, koşulu yaz** (IMG_3267 · IMG_3381) | **GEÇTİ — en güçlü** | ①→⑨ hepsi | Referansta 91/228 yüzey kısmen kilitli ve koşul yazılı. Bizde **zaten üç yerde uygulanmış**: 22 achievement (`AchievementsView#nearThreshold` + `ZeroLaw.toTarget`), 15 doktrin relic'i (`codexRow` UNFORGED silüeti) ve **10 combo basamağı** (`comboLadderSection`). §1.2 tablosunun kalan altı satırında uygulanmamış. Biçim kopyalanmaz: `COMING SOON` yerine `Sealed.`, tarih verilmez. |
| 4 | Her basamakta ücretsiz sütun (IMG_3269 · IMG_3278) | **GEÇTİ — ADRES DÜZELTİLDİ** | ⑦ | İlke iki-sütunlu ücretli/ücretsiz ray içindir ⇒ adresi **sezon rayı** (`SeasonRewardTier.track`). Günlük dönüş takvimine taşınması **ELENDİ**: orada ücretli sütun yok, 28/28 dolu. Ek yasak: takvimin iki scroll kodu **en ucuz SKU'nun içeriğidir** (`starter_099`); artırmak MONEY IN'i deler. |
| 5 | Görev = ışınlanma tuşu (IMG_3265, `Go`\|`Claim`) | **GEÇTİ** | ⑥ | `QuestDefinition` modelinde **`route` alanı YOK** (id·code·title·line·metric·target·rewardGold·rewardItemsJson·cadence·active — sayıldı). `QuestStripView`'da tek `Button` = CLAIM. Route Doğumda Atanır'a birebir uyar. |
| 6 | Yoklukta da büyüme + oranı GÖSTER (IMG_3249: +1443/min) | **ELENDİ (tavan cümlesi hariç)** | — | `tycoon.service.ts` → `const P1X_PER_HOUR = 1_500_000;` tek girdi geçen süre; item/badge/abonelik SIFIR sorgu. Oranı oynatılabilir kılmak **pasif mekaniğe dokunmaktır** — `feedback_lfa_locked`'da *pasif* açıkça DONUK. Hayatta kalan tek şey: BÜYÜME değil **SINIR** cümlesi, sunucu yanıtından türetilir (`amount / offlineHours`), istemciye gömülmez. |
| 7 | Öncesi → sonrası hesabı (IMG_3350 · IMG_3355) | **GEÇTİ** | ⑦⑧ | Referansta 6 onay modalı aynı kalıpta. Bizde kısmen var (`RefinementPreviewResponse`). Kapsamı VIP kademe / item tier / doktrin harcamalarına genişler. |
| 8 | Geri alınabilir yatırım | **ELENDİ (bu tur)** | — | Doktrin/kimlik ekseninde geri alma *"earned in play — never bought"* mührüyle çelişir; ekonomi tarafı `REFORGE_TRIAL_ENABLED` altında ayrı hat. Yeni geri-alma yolu = yeni ekonomi kararı ⇒ **kanal testinde varış yok**. |
| 9 | **Zorluğu oyuncu KENDİ kurar** (IMG_3456) | **GEÇTİ — ama ÜRETİM KALEMİ DEĞİL** | (①③) | Reader'ın *"it is going to hurt more"* doktrininin birebir mekanik karşılığı ve **sistem TAM yazılmış**: `model TmeState` (planVolume·sessionTarget·extraTarget·debt·mindScore·league·peakLeague) + `model TmeDay` + `tme.service.ts` + `leaderboard.service.ts → case 'mindleague'` (gerçek `prisma.tmeState.findMany`). Hiç Gold/P1X/HXP/item vermiyor — saf derinlik. **`TME_ENABLED = false` (bugün ölçüldü).** Bu bir içerik değil **bayrak kararıdır** ⇒ LAUNCH_FLAGS_RUNBOOK §0: bayrağı ajan açmaz. |
| 10 | Ödül rotasını oyuncu dizer (IMG_3270 · IMG_3465) | **ELENDİ** | — | `SeasonRewardTier` → `@@unique([seasonId, tier, track])`; **userId boyutu YOK**. Tema seçimi kullanıcı-başına ödül çözümlemesi ister ⇒ yeni tablo + claim yolu değişikliği. **Varış yok ⇒ üretilmez.** |
| 11 | Paralel kulvar + sabit "kendi satırın" (IMG_3392 hub · IMG_3393–3399) | **GEÇTİ — iki kaleme bölündü** | ⑤ | (a) 3 kalıcı boş hattın kapatılması — boş hat **karanlık vaat**tir; (b) sabit "kendi satırın" sıfırdan inşa DEĞİL, **PORT**: `SignalLeaderboardSheet#userRankFooter` tam olarak istenen şeydir (`isInTop50` + ayırıcı + "You" + `ZeroLaw.rank`). Sunucu uçları hazır: `statistics.route.ts GET /:userId/:title` + `mission.route.ts GET /leaderboard/streak`. |
| 12 | Aynı varlığı ikinci eksende yeniden say (IMG_3258/3260) | **ELENDİ (bir satır hariç)** | ③ | İkinci eksen **ZATEN İNMİŞ ve canlı**: `UserItem.masteryCount` + `gildedAt`, `GILD_THRESHOLD = 25`, tetik `lfa.socket.ts → registerIdentityMasteryTick` (bayrak arkasında değil), render 4 yüzeyde. Hayatta kalan tek boşluk: codex satırında **ustalık TOPLAMI** basılmıyor. İ1'in kendi biçimi (aynı 16 karakteri iki sekmede iki koleksiyon saymak) **dolgu/sahte-derinlik** siciline yakın; bizim yaldız eksenimiz ondan üstün çünkü gerçek bedeli var: **takılıyken 25 zincir**. |
| — | Kapanış: "boş raf da bir yüzeydir" (IMG_3385 Glory Prize boş durum · IMG_3324/3327 boş sohbet) | **GEÇTİ — ADRES DÜZELTİLDİ** | ⑨ | Hedeflenen blok ÖLÜ: `events.service.ts` → `ORDERS_ENABLED` açıkken `buildConvergenceEntry` **koşulsuz** `status:'ACTIVE'` döner, `nowList` asla boşalmaz ⇒ iOS `noRunningEventBlock` (`now.isEmpty && soon.isEmpty`) **hiç render edilmiyor**. Gerçek raf kalemi: `section(...)` boş listede tamamen kayboluyor — başlık boşken de bassın, **tarih ve ödül vaat edilmeden**. |

**Süzgeç sonucu:** 12 ilkenin **3'ü tamamen elendi** (6 · 8 · 10), **1'i tek satıra daraltıldı** (12), **1'inin geniş biçimi elendi** (1), **1'i içerik değil bayrak kararı** olduğu için iş kolundan çıktı (9), **6'sı geçti** (2 · 3 · 4 · 5 · 7 · 11 + kapanış).

**Eleme gerekçelerinin süzgeç dağılımı:** kanal testi 2 (8 · 10) · pasif-mekanik DONUK 1 (6) · baskı aracı 1 (1-geniş) · sahte derinlik 1 (12-geniş).

---

## 3. İ3 AÇIK — ve ÖNCE GÖRÜNÜRLÜK

### 3.1 KARAR ÖLÇÜMLE VERİLDİ: görünür kılmak mı, üretmek mi?

Soru: *var olan içeriğin büyük kısmı görünmüyor — yeni içerik üretmeden ÖNCE var olanı görünür kılmak daha ucuz ve daha dürüst mü?* Üç eksende ölçüldü.

**(a) ARTEFAKT BEDELİ — bir yeni adlandırılmış item kaç parça ister?**

| # | Artefakt | Kanıt |
|---|---|---|
| 1 | prod `Item` satırı + kanonik seed | `tests/seed/grant-catalog.test.ts` kodu `seedItems`+`seedMasterItems`'ten türetip doğruluyor; ayrı scriptle seed'lenen kod testi kırar |
| 2 | `Assets.xcassets/…/item-<x>.imageset` SVG | `ItemIcon.swift` başlığı: *"Yeni ikon eklemek = imageset SVG + aşağıdaki switch'e satır"* |
| 3 | (kimlik hattıysa ×3 daha: `-paragon` `-ancient` `-primal`) | 87 asset = 42 taban + 45 tier varyantı (15 kimlik × 3); yetim asset **0** |
| 4 | `ItemIcon.swift#localAsset` switch satırı | elle yazılmış switch; listede olmayan kod `item-default` jenerik piksele düşer |
| 5 | `RelicLore.swift#lines` girdisi (EN) | 41 anahtar |
| 6 | TR karşılığı | **BUGÜN SİSTEM YOK** — §4/İÇ-B1 |
| 7 | Drop dengesi gözden geçirmesi | aşağıda (b) |

⇒ **200 yeni nesne ≈ ≥1.200 artefakt** + denge kararı + TR sisteminin sıfırdan kurulması.

Buna karşılık **§1.2'nin dokuz kanalını görünür kılmanın bedeli**, dosya dosya sayıldı: **10 iOS dosyası + 2 sunucu dosyası + 1 migration + ≈176 lokalizasyon anahtarı.** **Yeni asset 0 · yeni item kodu 0 · yeni seed satırı 0.**

**(b) MEKANİK RİSKİ — belirleyici olan bu.**
`lfa.drop.ts → resolveTieredDrop` havuzu **düzgün rastgele** seçiyor:

```
where: { status:'ACTIVE', consumable:false, itemCode:{ notIn: BASIC_CONSUMABLE_CODES } }
const chosen = items[Math.floor(Math.random() * items.length)];
```

Bugünkü havuz: 41 ACTIVE − 2 scroll − GOLD = **38 kod**, her birinin düşme olasılığı 1/38 = **%2,63**.
Kataloğa 10 nesne eklemek havuzu 48'e çıkarır ⇒ var olan her item'ın drop olasılığı **%2,08'e düşer (−%21 göreli)**.
**Yeni adlandırılmış nesne üretmek, LFA drop dağılımını değiştirmektir** — ve LFA mekanikleri (drop dahil) DONUK.

**(c) DÜRÜSTLÜK.** Referansın derinliği yeni nesne üretmekten gelmiyor: 228 yüzeyin 91'i kısmen kilitli, kilitli kostüm 3B önizlenebiliyor, kilidin koşulu yazılı (IMG_3256–3260 · IMG_3267). Bizde üretilmiş içeriğin **bedeli çoktan ödenmiş**: 41 kodun 41'i prod'da ACTIVE, 41'inin yerel SVG'si var, 41'inin lore cümlesi yazılmış, 41'i ücretsiz drop havuzunda, **41'ine en az bir oyuncu dokunmuş**; 7 streak rozeti diskte; 5 VIP çerçevesi seed'li; 7 günlük modifier yazılmış. Eksik olan tek şey **vitrin**.

**(d) KANAL TESTİ.** Yeni 200 nesne üretilirse **hangi kanaldan gelecekleri de kararlaştırılmalıdır** — 200 kanal ataması. Var olanı görünür kılmakta kanal zaten belli: nesne hangi yoldan geliyorsa vitrini o yolu yazar.

### 3.2 HÜKÜM

> **GÖRÜNÜRLÜK ÖNCE — ölçüldü, doğrulandı, gerekçelendirildi.**
>
> 1. **Ucuzluk:** 12 dosya + ≈176 anahtar **vs** ≥1.200 artefakt. Oran ≈1:7.
> 2. **Güvenlik:** görünürlük **donmuş mekaniğe dokunmayan tek yol**; yeni nesne drop dağılımını −%21 göreli oynatır.
> 3. **Dürüstlük:** bedeli ödenmiş 109 nesnenin medyan oyuncuya görünen kısmı ölçüldü ve dokuz kanalın altısında %50'nin altında.
> 4. **Kanal:** görünürlük kaleminin kanalı kendiliğinden bellidir; yeni nesnenin kanalı ayrıca kararlaştırılmalıdır.
> 5. **İç emsal:** ① combo kanalı bunu **zaten doğru yapmış** (10/10 görünür, katalogdan türer). Kopyalanacak model dışarıda değil, içeride.
>
> ⇒ Bu turda yeni nesne üretimi kataloğa DEĞİL, **dile** yapılır (§4 Dalga B — hepsi metin, **sıfır yeni `Item` satırı**).

### 3.3 ÜRETİLMEYECEKLER — ve nedeni (sahipsiz içerik ölüdür)

| Reddedilen | Süzgeç | Neden üretilmiyor |
|---|---|---|
| 4. kimlik hattı / yeni item ailesi | pay-to-win değil ama **mekanik** | Havuz 38 → 43 ⇒ her item'ın drop olasılığı −%12 göreli. Donmuş mekaniğe dokunur. Ayrıca nesne başına ≥6 artefakt + TR sistemi yok |
| Ödül temasını oyuncu seçsin (§9-10) | **kanal testi** | `SeasonRewardTier` `@@unique([seasonId, tier, track])` — userId boyutu yok. Yeni tablo + claim yolu değişikliği ister. **Varış yok** |
| Pasif oranı "yönetilebilir eksen" yapmak (§9-6) | **mekanik DONUK** | `P1X_PER_HOUR` sabit, tek girdi geçen süre; item/abonelik sorgusu 0. Kalan: sunucu yanıtından türetilen tek TAVAN cümlesi |
| Her yüzeye geri sayım (§9-1 geniş) | **baskı aracı** | `TimeWindowLabel.swift` mührü: *"Kalıcı içeriğe sayaç KONMAZ"* |
| Achievements hattını tahtaya bağlamak | **kanal testi** | Sunucuda achievement modeli YOK; 22 başarım tamamen istemcide (`AchievementsViewModel`: *"No backend round-trip"*). Bu turda **kapatılır** (İÇ-A3), bağlanmaz |
| Günlük dönüş takvimine nesne serpmek | **MONEY IN** | §9-4'ün adresi değil. Takvimin iki scroll kodu `starter_099`'un içeriği ⇒ artırmak en ucuz SKU'yu değersizleştirir |
| `COMING SOON` / "yakında" etiketi | **karanlık vaat** | `referans-analizi-43.md` §F. Karşılığı `Sealed.` / `Mühürlü.`, **tarih verilmez** |
| Sahte oyuncu / doldurulmuş tahta | **uydurma sayı** | YASAK-16. Az kişi varsa az kişi gösterilir |
| VIP puanının oyundan birikmesi | **yetki** | Kanalı ⑧'i ücretsizleştirirdi ama bu bir **ekonomi kararıdır**; ajan vermez. §6-7'de ölçüm komutuyla Reader'a bırakıldı |

---

## 4. İ4 YERLEŞTİRME — kalem tablosu

**16 kalem. 16'sının da kanalı var, varışı var, kaynak görüntüsü var.** Varış bulunamayan 9 kalem §3.3'te reddedildi.

**Faz tanımı:** F0 = yanlış söyleyen metnin düzeltilmesi (hiçbir şey beklemez) · F1 = sıfır yeni varlık, tek sevkiyatta inen görünürlük · F2 = veri yolu/route/şema eklenen kalemler.
**Efor** artefakt sayısıyla verilir (dosya · anahtar · satır); **süre tahmini yapılmaz**.

### 4.1 DALGA A — GÖRÜNÜRLÜK (10 kalem · sıfır yeni varlık)

| ID | Ne | KAZANIM KANALI | Nereye iner (seed/yüzey/AN/faz) | Kaynak IMG | Hayatta kalan ilke | Efor |
|---|---|---|---|---|---|---|
| **İÇ-A1** | CODEX tam katalog: 15 → **41 silüet**; sahip olunmayan mevcut UNFORGED biçimiyle. **Ve kapı açılır** — `codexSection` bugün `itemList`'in `else` dalının içinde ⇒ sıfır item'lı oyuncu CODEX'i hiç görmez | **② ödül** — nesne LFA kademeli drop'undan ya da Terminal pazarından gelir | seed: yok (kaynak `ItemIcon#localAsset` 41 case + `RelicLore#lines` 41 anahtar) · yüzey: `Inventory.swift#codexSection`/`#codexRow` · AN: **ilk envanter açılışı, sıfır item'la bile** · F1 | IMG_3256 · IMG_3258 · IMG_3260 (kozmetik koleksiyon: sahip olunmayan da tam görselle sergilenir) | §9-3 kilidi göster | **1 dosya · 0 yeni varlık** |
| **İÇ-A2** | CODEX satırında **ustalık toplamı**: sahiplik `3/5` yanına yaldız sayacı | **③ zincir** — yaldız takılıyken **25 zincir** ile kazanılır (`GILD_THRESHOLD`) | veri: `UserItem.masteryCount`/`gildedAt` (DTO'da mevcut) · yüzey: `Inventory.swift#codexRow#setOwned` · AN: aynı an; 25. zincirde sayaç kımıldar · F1 | IMG_3258/3260 (aynı varlık ikinci eksende) | §9-12 (daraltılmış) | **1 dosya · 0 yeni alan** |
| **İÇ-A3** | 3 kalıcı boş sıralama hattını **kapat** (bağlanamaz oldukları için) | **⑤ sıralama** — kalan 3 hat gerçek ölçümle kazanılır (lfa · market · streak) | sunucu: `leaderboard.service.ts` üç `case` silinir · yüzey: `LeaderBoardFilterModel.swift#LBModule` · AN: tahta ilk açılışında — 6 seçenek 3'e iner · F1 | IMG_3392 (7 hattın 7'si gerçek; boş hat yok) | §9-11 + karanlık vaat yasağı | **2 dosya · 3 anahtar SİLİNİR** |
| **İÇ-A4** | **Kendi satırın sabit** — listede yoksa bile, zirveyle farkı sayıyla | **⑤ sıralama** | PORT: `SignalLeaderboardSheet.swift#userRankFooter` → `LeaderBoard.swift` · uçlar hazır: `statistics.route.ts GET /:userId/:title` + `mission.route.ts GET /leaderboard/streak` · AN: tahta her açılışında · F2 | IMG_3393–3399 (yedi tablonun yedisinde kendi satır sabit) | §9-11 | **1 dosya · 0 yeni uç** |
| **İÇ-A5** | Quest satırı **ışınlanma tuşu**: `QuestDefinition`'a `route` alanı + satır-içi Go | **⑥ quest** | sunucu: `schema.prisma#QuestDefinition.route` + `scripts/seed-quests.ts#QUESTS` · yüzey: `QuestStripView.swift#questRow` → `MainFlowRouter` (`pushLFAPlay`·`pushTrade`·`pushTerminalCaravan` hazır) · AN: Activity'ye her girişte, 6 satırın 6'sında · F2 | IMG_3265 (`Go`\|`Claim` ikilisi, 5 görev ekranının 5'inde) | §9-5 | **3 dosya · 1 migration · 6 eşleme** |
| **İÇ-A6** | Günlük meydan okumanın **7 günlük rayı** — bugünün modifier'ı değil haftanın tamamı | **③ zincir** — her modifier'ın hedefi `targetScore` = **zincir sayısı** (50·60·80·70·90·100·50) | sunucu: `daily-challenge.config.ts#DAILY_CHALLENGE_MODIFIERS` → `upcoming` alanı `TodayChallengeResponse`'a · yüzey: `DailyChallengeView.swift` · AN: meydan okuma ekranı açıldığında — *"her Pazartesi Deep Water"* · F2 · **⚠ ÖN KOŞUL İÇ-B4** | IMG_3268 (Check-In Plan haftalık ray) · IMG_3464 (Path of Trials 3 kademe önden görünür) | §9-3 + §9-1 | **2 dosya · 0 yeni modifier** |
| **İÇ-A7** | Live Events **rafı raf gibi**: STARTING SOON / RECENT başlıkları boşken de bassın; **tarih ve ödül vaat edilmeden** | **⑨ etkinlik** — sıra `rewardConfigJson`'daki tam görünür rank tablosuyla kazanılır | yüzey: `LiveEventCalendarView.swift#content(_:)#section(...)` · sunucu değişikliği yok · AN: Live Events her açılışında · F2 | IMG_3385 (Glory Prize BOŞ DURUM: spot ışıklı kaide + *"has not obtained any yet"*) · IMG_3324/3327 | İ1 kapanış notu | **1 dosya · 0 sunucu** |
| **İÇ-A8** | **Combo Merdiveni sicili**: 10 basamağın hangisine ulaşıldığı işaretlensin (`lfaPeakCombo` → `ComboTier.forCombo(peak)`); merdiven kişisel tarihe dönüşsün | **① LFA combo** — basamak yalnız dokunuşla tırmanılır; hiçbir item/abonelik oynatmaz | yüzey: `LFATutorialView.swift#comboLadderSection` (10 satır zaten enum'dan türüyor) · veri: `lfaPeakCombo` (tek yazar `LFAOmegatsuResultHost`, chain-complete flush) · AN: LFA el kitabı her açılışında · F1 · **⚠ MEKANİK DOKUNUŞ YOK — salt gösterim** | IMG_3456 (Master Trial: solda 1→6 kademe merdiveni, ulaşılan işaretli) · IMG_3441 (rütbe kartı) | §9-3 kilidi göster | **1 dosya · 0 yeni varlık · 0 mekanik** |
| **İÇ-A9** | **Streak rozet merdiveni**: 7 rozetin **7'si**, her birinin gün eşiği ve kanonik kilometre taşları `[7, 30, 90, 365, 730, 1280]` yazılı | **④ streak** — kesintisiz gün sayısıyla kazanılır; satın alınamaz | yüzey: `StreakHubView.swift` (yeni bölüm; `chainsAndBonusRow` komşusu) · kaynak: `StreakBadge.swift#StreakTier` + `milestones` + diskteki 7 imageset · AN: Streak sayfası her açılışında · F1 | IMG_3366 (Comeback Grant Level cetveli: tüm kademeler görünür) · IMG_3268 | §9-3 + §9-4 (basamak boş kalmaz) | **1 dosya · 0 yeni asset · 12 anahtar (6×2 dil)** |
| **İÇ-A10** | **VIP kademe vitrini**: 5 kademenin **5'i** çerçevesiyle + eşiğiyle; bugün yalnız *current* + *next* görünüyor. **Ve dürüst cümle**: puanın nasıl biriktiği yazılır | **⑧ VIP** — 💰 **SATILAN** (ölçüldü: `accrueVipPoints` tek çağıranı `purchase.service.ts`) | yüzey: `VIPStatusView.swift#ladderBar` → tam merdiven · kaynak: `VipTierConfig` 5 satır + `TierFrameView` motifleri · AN: VIP sayfası her açılışında · F1 | IMG_3280–3285 (Fighting VIP: Lv.1→12 kademe kartları, hepsi önden gezilebilir) | §9-3 + §9-7 (öncesi→sonrası) | **1 dosya · 0 yeni asset · 10 anahtar (5×2 dil)** |

### 4.2 DALGA B — YAZILACAK DİL (6 kalem · sıfır yeni `Item` satırı)

| ID | Ne | KAZANIM KANALI | Nereye iner (seed/yüzey/AN/faz) | Kaynak IMG | Hayatta kalan ilke | Efor |
|---|---|---|---|---|---|---|
| **İÇ-B1** | **41 relic lore cümlesinin TR ikizi** + cümlelerin lokalizasyon sistemine alınması | **② ödül** — nesnenin kimliği iki dilde | kaynak: `RelicLore.swift#lines` (bugün 41 satır **sabit kodlanmış İngilizce**; `AppLocale`/`LocalizedStringKey` 0 isabet) → `Localization/{en,tr}.lproj` · yüzey: `BuyItemSheet` · `ItemStageView` · `PurchaseScreen` (+ İÇ-A1 sonrası codex) · AN: bir relic'e ilk dokunuşta · **F1 — İÇ-A1 ile aynı sevkiyat** | IMG_3318 (Fighting Soul: nesnenin kendi detay/stat kartı) | EN+TR lock-step yasası | **82 anahtar (41×2) · 1 dosya boşalır** |
| **İÇ-B2** | **26 görünmez item için EDİNME CÜMLESİ** (EN+TR) — ve cümle **kanalı adlandırır**: *"LFA kademeli drop"* / *"Terminal Caravan"* | **② ödül** (yasanın metin taşıyıcısı) | yüzey: `Inventory.swift#codexRow` silüet satırı · AN: sahip olunmayan bir nesneye bakıldığında · F1 · ⚠ **oran YAZILMAZ** — drop düzgün rastgele ve havuz büyüklüğü değişken; uydurma oran yasağı | IMG_3267 (kilit koşulu ölçülebilir yazılı) · IMG_3381 | §9-3 *koşulu yaz* | **52 anahtar (26×2)** |
| **İÇ-B3** | **Sezon 2 ödül rayı içerik planı** — hangi kod, hangi kademe, hangi şerit | **⑦ Highway Pass** — HXP ile kazanılır · 💰 **KARMA** (FREE sütun ücretsiz; PREMIUM şerit `season_2__premium_pass` $4.99) | seed: **yeni** `scripts/enrich-season2-milestones.ts` (emsal `enrich-season1-milestones.ts`) → `SeasonRewardTier.itemsJson` · yüzey: `HighwayPassView#tollMarker`/`#nodeState` · AN: sezon rayı her açılışında, **t1–t17 aralığında** · F2 | IMG_3269 (Royal Grant: 3 sütunun 1'i her kademede açık) · IMG_3278 | §9-4 (adres düzeltildi) | **1 yeni script · ≤17 kademe · 0 yeni item kodu** |
| **İÇ-B4** | **Daily Challenge metninin gerçeğe çekilmesi** (EN+TR) | **③ zincir** | anahtarlar: `daily.ch.subtitle` (*"a different rule transforms LFA"* — config'in kendi ölçümü hiçbir kuralın LFA'yı dönüştürmediğini söylüyor) · `daily.ch.rule3` (*"bonus drop multiplier"* — ödül `depositFunds(pool:'ACTIVITY')` ile P1X yatırma, drop çarpanı değil) · `daily.ch.rule4` (*"rolls in"* şans imâsı, oysa `dayKey % 7` sabit döngü) + `DailyChallengeActivityCard` hardcoded EN fallback · **F0 — İÇ-A6'nın ön koşulu** | IMG_3456 (modifier'ın gerçek etkisi ekranda yazılı) | Authenticity yasa-4: yerine getirilmeyen söz | **8 anahtar (4×2) · 1 fallback** |
| **İÇ-B5** | **HXP kazanım tablosu sunucudan gelsin** — bugün `HighwayPassView#hxpSources` 5 satırı **sabit kodlu** (100/1 · 20/50 · 30/30 · 40/25 · 25/10) ve sunucudaki `XP_CONFIG` ile **birebir aynı**; kaynak İKİ | **⑦ Highway Pass** | sunucu: `season.service.ts#XP_CONFIG` sezon yanıtına eklenir · yüzey: `HighwayPassView.swift#hxpSources` sabit dizi silinir · AN: Highway Pass her açılışında · F2 · ⚠ **bugün yalan DEĞİL** — bu bir **drift kapısıdır**, uydurma sayı doğmadan kapatılır | IMG_3249 (dakika-başı oran ekranda basılı, tek kaynak) | §9-6'dan hayatta kalan: **oran gösterilir, ölçülen oran** | **2 dosya · 5 satır tek kaynağa iner** |
| **İÇ-B6** | **"Chain" çift-yazım kapısı + oyun-içi tanım.** Ölçüldü: kelime **üç ayrı anlamda** yaşıyor — mekanik (Omegatsu zinciri), **item kodu `TETSU_CHAIN`**, ve pazarlama dili (*"tap-chain dōjō"*, `site.route.ts` + `landing.route.ts`). `glossary_lfa.md`'ye zincir maddesi + oyunda tek cümlelik tanım | **③ zincir** | sözlük: `glossary_lfa.md` · yüzey: `StreakHubView#chainsAndBonusRow` metric tile ipucu · AN: Streak sayfasında ilk zincir sayıldığında · F1 | IMG_3392 (yedi hattın her birinin adı tek anlamlı) | Mühür/ad disiplini — emsal: `seed-vip-tiers.ts` *"'Quantum' LFA özelliğinin adı — çift-yazım yasak"* | **1 sözlük maddesi · 2 anahtar · 1 kapı kuralı** |

### 4.3 KANAL KAPSAMA — dokuzunun dokuzu doludur

| # | Kanal | Kalemler | Adet |
|---|---|---|---|
| ① | LFA combo | İÇ-A8 | 1 |
| ② | ödül | İÇ-A1 · İÇ-B1 · İÇ-B2 | 3 |
| ③ | zincir | İÇ-A2 · İÇ-A6 · İÇ-B4 · İÇ-B6 | 4 |
| ④ | streak | İÇ-A9 | 1 |
| ⑤ | sıralama | İÇ-A3 · İÇ-A4 | 2 |
| ⑥ | quest | İÇ-A5 | 1 |
| ⑦ | Highway Pass | İÇ-B3 · İÇ-B5 | 2 |
| ⑧ | VIP | İÇ-A10 | 1 |
| ⑨ | etkinlik | İÇ-A7 | 1 |
| | | **TOPLAM** | **16** |

**Boş kanal: 0.** En zayıf kanallar ① ④ ⑥ ⑧ ⑨ (birer kalem) — çünkü bu kanallarda tek bir görünürlük hamlesi kanalın tamamını açıyor (10/10 · 7/7 · 6/6 · 5/5 · rafın kendisi).

### 4.4 💰 SATILAN KALEMLER — işaretli ve AZINLIKTA

| ID | Kanal | Satış teması | Ücretsiz karşılığı aynı planda var mı |
|---|---|---|---|
| **İÇ-A10** | ⑧ VIP | **TAM SATILAN** — VIP puanı yalnız `purchase.service.ts` üzerinden birikir | EVET — İÇ-A9 (streak rozeti) aynı "kademe vitrini" hissini ücretsiz kanalda verir |
| **İÇ-B3** | ⑦ Highway Pass | **KARMA** — FREE sütun ücretsiz, PREMIUM şerit $4.99 | EVET — planın kendi korkuluğu: nesneler **oyuncunun fiilen ulaştığı t1–t17 aralığına** konur, FREE sütunda boş basamak bırakılmaz |

```
Tam satılan kalem  : 1 / 16 = %6,3
Satış temaslı kalem: 2 / 16 = %12,5
Tamamen ücretsiz   : 14 / 16 = %87,5
```

**Kota tutuyor.** Ve satılan kalemlerin ikisi de **kozmetik/hız** eksenindedir: `VipTierConfig` şemasında power alanı yoktur; sezon PREMIUM şeridi toplam ödül havuzunu artırmaz, ikinci bir şerit açar.

### 4.5 KORKULUKLAR (İÇ-B3'e özel, ölçülmüş)

- **Kimlik hattı kodları DIŞARIDA** (`BUSHIDO_` / `TEMPEST_` / `TETSU_`) — *"earned in play — never bought"* mührü.
- **Scroll ARTIRILMAZ**: `REFINEMENT_BOOST_SCROLL` + `REFINEMENT_COPY_SCROLL` en ucuz SKU'nun (`starter_099`) içeriğidir.
- **P1X ASLA** hiçbir kademede.
- **Kod prod `Item`'da ACTIVE olmalı** (alan adı `Item.itemCode`), yoksa claim transaction'ı 500'e düşer.
- **Emsal ZAYIF, kopyalanmaz**: S1'in 9 "itemli" kademesinin 8'i scroll'dü; tek adlandırılmış nesne PREMIUM t50'deydi; premium alan 0, ulaşılan en yüksek kademe 17 ⇒ **30 günde teslim edilen adlandırılmış nesne 0**.

### 4.6 BAYRAK KARARI — iş kolu dışı

`TME_ENABLED = false` (bugün ölçüldü). Mind League — §2/9'un birebir mekanik karşılığı, `TmeState` + `TmeDay` + `tme.service.ts` + gerçek `mindleague` sıralaması — **hazır ve karanlıkta**. Hiç Gold/P1X/HXP/item vermiyor, yani saf ⑨-ötesi derinlik. Bayrak Reader'ın elindedir; bu belge onu açmaz, **kaydeder**.

---

## 5. İ5 KAPI — doğrulama

Beş kapı. Her biri **kalem inmeden ÖNCE ve SONRA aynı komutla** koşar. **Her negatif grep'in yanında pozitif kontrol koşar** (vakum koruması).

### 5.1 Kanalsız kalem = 0 ⭐ YENİ KAPI

Yasanın kapısı budur. Kalem sayısı ile kanallı kalem sayısı **eşit olmalı**, ve dokuz kanalın **dokuzu da** en az bir kez geçmeli.

```bash
DOC=~/.claude/plans/icerik-uretimi-2026-08-19.md

# (1) kalem sayısı
KALEM=$(grep -cE '^\| \*\*İÇ-[AB][0-9]+\*\*' "$DOC")

# (2) kanal taşıyan kalem sayısı
KANALLI=$(grep -cE '^\| \*\*İÇ-[AB][0-9]+\*\*.*(①|②|③|④|⑤|⑥|⑦|⑧|⑨)' "$DOC")

echo "kalem=$KALEM kanallı=$KANALLI"        # EŞİT OLMALI (bugün 16 / 16)

# (3) dokuz kanalın dokuzu da temsil edilmeli
for k in ① ② ③ ④ ⑤ ⑥ ⑦ ⑧ ⑨; do
  n=$(grep -cE "^\| \*\*İÇ-[AB][0-9]+\*\*.*$k" "$DOC")
  [ "$n" -eq 0 ] && echo "BOŞ KANAL: $k"
done

# (4) VAKUM KONTROLÜ — kapı sağır mı? Olmayan bir işaret 0 dönmeli,
#     var olan bir işaret >0 dönmeli.
grep -cE '^\| \*\*İÇ-[AB][0-9]+\*\*.*⑩' "$DOC"   # 0 beklenir (10. kanal yok)
grep -cE '^\| \*\*İÇ-[AB][0-9]+\*\*.*②' "$DOC"   # >0 beklenir (bugün 3)

# (5) satılan kalem oranı — AZINLIK kuralı
SATILAN=$(grep -cE '^\| \*\*İÇ-[AB][0-9]+\*\*.*💰' "$DOC")
echo "satılan=$SATILAN / $KALEM"             # < %50 OLMALI (bugün 2/16 = %12,5)
```

**Bugünkü sonuç:** kalem 16 · kanallı 16 · boş kanal 0 · satılan 2/16 (%12,5). **TEMİZ.**

### 5.2 Uydurma sayı = 0

Bu belgedeki her CryptoHighway sayısının bir ölçüm komutu vardır. Referans kolonu İ1'den taşınmıştır ve **açıkça öyle etiketlenmiştir**. Yeniden ölçülemeyen hiçbir sayı "bugünkü" diye sunulmadı.

```bash
# (a) prod salt-okur sayım (SSH: ubuntu@api.cryptohighway.app, PEM ~/.ssh/cryptohighway-server.pem)
#     Item · SeasonRewardTier · LiveEvent · QuestDefinition · FeatureFlag · UserSeasonProgress · VipTierConfig
#     ⚠ HAM SAYI YANILTIR: benzersiz item DAİMA Set ile sayılır, groupBy._count.itemId ile DEĞİL.

# (b) İKİ KAYNAKLI SAYI AVI — istemci ile sunucu aynı sayıyı ayrı yazıyor mu?
grep -n 'xp: [0-9]\+, dailyCap: [0-9]\+' CryptoHighwayIOS/CryptoHighway/View/Main/HighwayPassView.swift
grep -n 'xp: [0-9]\+, dailyCap: [0-9]\+' CryptoHighwayServer/src/features/season/season.service.ts
#  → İÇ-B5 inmeden ÖNCE: iki dosyada da 5 satır (bugün DEĞERLER EŞLEŞİYOR — bu bir drift kapısıdır, yalan değil)
#  → İÇ-B5 indikten SONRA: iOS tarafı 0 satır

# (c) VAKUM: negatif taramanın sağır olmadığı kanıtlanır
grep -rn "notOwned\|lockedItem\|itemCatalog\|allItemsCatalog" --include='*.swift' CryptoHighway/ | wc -l  # 0
grep -rn "userItems" --include='*.swift' CryptoHighway/ | wc -l                                          # 110 ⇒ tarama çalışıyor

# (d) VAKUM: bayrak okuması "hepsi kapalı" artefaktı değil
#     FeatureFlag 13 satır, karışık true/false ⇒ okuma gerçek
```

**Bu turda ham sayı iki kez sınıflandırıldı:** `ItemIcon#localAsset` ham `case` 45 → 4 tier-suffix + **41 itemCode**; prod `groupBy._count.itemId` 688 satır → `Set` ile **41 benzersiz kod**.

### 5.3 Çevrilmemiş çift = 0

```bash
grep -o '^"[^"]*"' en.lproj/Localizable.strings | sort -u > /tmp/en_all.txt
grep -o '^"[^"]*"' tr.lproj/Localizable.strings | sort -u > /tmp/tr_all.txt
comm -23 /tmp/en_all.txt /tmp/tr_all.txt   # EN-only  → 0 olmalı
comm -13 /tmp/en_all.txt /tmp/tr_all.txt   # TR-only  → 0 olmalı
```

**Bugünkü sonuç: EN 2529 · TR 2529 · EN-only 0 · TR-only 0 — TEMİZ.**

⚠ **Ama kapı bir şeyi göremiyor.** `RelicLore.swift#lines` **41 İngilizce cümleyi** `.strings` sistemine hiç sokmadan üç canlı yüzeyde render ediyor. Kapı temiz görünüyor çünkü borç kapının **dışında** duruyor. İÇ-B1'in varlık nedeni budur ve kapıya yeni bir kural ekler:

```bash
# Sabit kodlanmış oyuncu-metni avı
grep -c '": "' CryptoHighway/Components/Inventory/RelicLore.swift   # bugün 41 → hedef 0
grep -rn 'Text("' <yeni/değişen dosya>                              # yeni kalemde 0 olmalı
```

⚠ Ve **anahtar sayılır, satır değil**: `daily.ch` için ham grep EN 21 / TR 19 verdi (fark 2 gibi göründü); anahtarlar ayıklanınca **17/17, fark 0** — aradaki 4 satır yorumdu.

### 5.4 Kanonik ad ihlali = 0

```bash
# (a) çift-yazım tuzağı — aynı kelime iki kanonik anlamda mı?
grep -rn "TETSU_CHAIN" --include='*.ts' --include='*.swift' .          # item kodu
grep -rn "currentChainCount\|dailyChainCount" --include='*.ts' .        # mekanik
grep -rn "tap-chain" --include='*.ts' .                                 # pazarlama dili
#  → üçü de çıkıyor ⇒ İÇ-B6 açık. Emsal hüküm: seed-vip-tiers.ts "'Quantum' … çift-yazım yasak"

# (b) bilerek çevrilmeyen satırlar korunur
grep -n "BİLEREK ÇEVRİLMEZ" CryptoHighway/Components/Identity/SetCompletionHost.swift
```

- Kanonik adlar **çevrilmez**: Streak · Quest · Highway Pass · VIP · LFA · P1X · Gold · Omegatsu · Chain. İÇ-B1 yalnız **lore cümlesini** çevirir; İÇ-B6 kanonik adı **tanımlar**, çevirmez.
- `SetCompletionHost.swift#doctrineLine` hükmü korunur: *"— The Reader"* imzalı doktrin satırları çevrilmez.
- **Mühür sözlüğü:** SEALED üç anlam; **A (kazanıldı) ile C (yok) aynı ekranda buluşamaz.** İÇ-A1'in silüet satırı C sınıfıdır ve kazanılmış relic'le aynı görsel dili taşımaz. Aynı kural İÇ-A9 (kazanılmamış rozet) ve İÇ-A10 (ulaşılmamış kademe) için de geçerlidir.

### 5.5 Kopyalanmış isim / metin = 0

Referans oyunun 24 özel adı, sevk edilen metinde arandı (`--include='*.swift' --include='*.strings'` — **tırnaklı**, ZSH kuralı):

| Depo | Aranan | İsabet |
|---|---|---|
| iOS (`CryptoHighway/`) | Chun-Li · Akuma · Balrog · Shadaloo · Supreme Fist · Fighting Heart · Breakstone · Soul Shard · Fighting Soul · Awakening Conviction · Reunion Card · Fighter Crest · Trial Grounds · Inverse World · Old Buddies · Glory Prize · Royal Grant · Heroic Grant · Travel Perks · Premium Fund · Battle Royale · Wish List · Idle Gains · Divination | **0 / 24** |
| Sunucu (`src` `scripts` `prisma`) | yukarıdakilerin 11'i | **0 / 11** |
| **Vakum kontrolü (pozitif)** | STILL HAND 23 · Omegatsu 55 (iOS) / 45 (sunucu) · Highway Pass 14 · Zanshin 2 · Short Watch 1 · TETSU_ANVIL 2 | tarama **çalışıyor** |

**Sonuç: kopyalanmış isim/metin 0 — vakum korumalı.**

### 5.6 Kalem-başı kabul koşulları (mutasyonlu — nöbet gerçekten ölçüyor mu)

- **İÇ-A1:** 0 item'lı yeni kullanıcı Inventory'yi açar → ekranda **41** kart/silüet sayılır (bugün: ekran hiç açılmıyor). *Mutasyon:* katalogdan bir kod silinince sayı 40'a düşmeli — hem kimlik ailesinden hem master ailesinden. Düşmüyorsa liste katalogdan türemiyordur.
- **İÇ-A3:** `LBModule.allCases.count == 3` **ve** `getEmptyLeaderboard` çağrı sayısı 0. *Mutasyon:* hattı geri eklersen nöbet kırılmalı.
- **İÇ-A4:** test kullanıcısı listenin dışına konur → kendi satırı görünür, zirveyle farkı yazılı, **literal `"0"` basılmaz** (`ZeroLaw.rank`).
- **İÇ-A5:** 6 satırın 6'sında dokunuş bir rotaya gider. *Mutasyon:* metric→rota eşlemesinden bir metric silinince o satır Go göstermemeli.
- **İÇ-A6:** ekranda 7 satır. *Mutasyon:* `DAILY_CHALLENGE_MODIFIERS`'a 8. eleman eklenince şerit 8 satır olmalı. Çarpan **çarpan olarak** basılır (0.75 = tabanın dörtte üçü); "+%50" yalanı geri gelmemeli.
- **İÇ-A8:** merdivende **10** satır ve tam **1'i** "ulaşıldı" işaretli. *Mutasyon:* `lfaPeakCombo`'yu 999 → 1.000 yapınca işaret bir basamak yukarı kaymalı (MASSIVE eşiği). Kaymıyorsa işaret `forCombo`'dan türemiyordur. **⚠ Aynı testte `rawCombo` akışına, tap-zone'a ve drop'a tek satır dokunulmadığı doğrulanır.**
- **İÇ-A9:** merdivende **7** rozet. *Mutasyon:* `StreakTier.milestones` dizisinden bir eşik silinince kilometre taşı satırı azalmalı; `StreakBadgeT4.imageset` silinince o satır kırılmalı (asset'ten türüyor mu?).
- **İÇ-A10:** merdivende **5** kademe. *Mutasyon:* `VipTierConfig`'e 6. kademe eklenince ekran 6 göstermeli. Ve ekranda **"puan yalnız satın almadan birikir"** anlamını taşıyan cümle bulunmalı — yoksa karanlık vaat.
- **İÇ-B1:** `RelicLore.swift`'te `": "` sayısı 0; `.strings` anahtar farkı 0.
- **İÇ-B3:** `SELECT track, count(*) FROM "SeasonRewardTier" WHERE itemsJson::text <> '[]' GROUP BY track` → nesneler **t1–t17** aralığında; kimlik hattı kodu **0**; scroll adedi S1 seviyesini **aşmaz**.
- **İÇ-B5:** iOS'ta sabit `xp:`/`dailyCap:` satır sayısı 0. *Mutasyon:* sunucuda `OMEGATSU_COMPLETE.xp` 20 → 25 yapılınca ekran 25 göstermeli.

---

## 6. ÖLÇÜLEMEDİ

Bunlar **"sorun yok" demek DEĞİLDİR.** Her biri kapatılmadan bir kalemin durumunu değiştirebilir. Her satırın **ölçüm komutu** vardır.

1. **REFERANS KOLONU YENİDEN ÖLÇÜLEMEZ.** 228 görüntü İ1'de tek seferlik okundu. §1.3'ün referans kolonu **taşınan** veridir. Ayrıca İ1'in kendi uyarısı geçerli: referansın ≈600'lük katalog türevi **ızgara slot sayılarından** türetilmiştir, bizim 109 ise koddan/seed'den doğrudan sayımdır — **iki yöntem aynı değildir**; karşılaştırma yalnız ≈370 kolonu üstünden kurulur.
 **ÖLÇÜM:** `python3 -c "import json;d=json.load(open('~/.claude/plans/piksel/derinlik-ham.json'));print(sum(1 for r in d if r.get('okundu')))"` → 228 ise İ1 tam; yeni ölçüm için 228 görüntünün yeniden okunması gerekir.

2. **YÜZEY ÖLÇEĞİ DÖNÜŞÜMÜ YAPILMADI.** Referansın 228'i **ekran karesi**, bizim 131'imiz **kod yüzeyi** (rota/sheet/overlay/host/alert). "131 vs 228" oranı KURULMADI ve kurulmuş gibi de yazılmadı.
 **ÖLÇÜM:** `yuzeyler.json`'daki 131 kaydın her birine `ekranKaresiMi` alanı eklenip cihazda screenshot'la eşlenmesi; ancak o zaman oran kurulur.

3. **⑤ SIRALAMA KANALININ ÖDÜL CONFIG'İ ÖLÇÜLMEDİ.** `LeaderboardRewardConfig` / `LeaderboardRewardTier` / `LeaderboardRewardDistribution` modelleri ve `distributeLeaderboardRewards → grantReward` yolu **kodda var**; şemada `itemCode` alanı var. Prod'da **kaç config satırı olduğu ve hiç dağıtım koşup koşmadığı sayılmadı.** Boşsa ⑤ kanalı bugün yalnız **sıra** teslim ediyor, **nesne** teslim etmiyor.
 **ÖLÇÜM:** `SELECT "leaderboardId","periodType","isActive" FROM "LeaderboardRewardConfig";` + `SELECT count(*) FROM "LeaderboardRewardDistribution";` (ikisi de salt-okur).

4. **⑧ VIP: `monthlyStipendGold` FİİLEN ÖDENDİ Mİ?** 5 kademede 0/200/500/1200/3000 Gold seed'li, ama prod'da premium 0 ve gerçek nakit $0 ⇒ **hiç ödenmemiş olması beklenir**; doğrulanmadı.
 **ÖLÇÜM:** `SELECT count(*) FROM "VipPointsLedger";` + stipend grant log'u: `grep -rn "stipend" /home/ubuntu/CryptoHighwayServer/logs | tail`.

5. **⑧ VIP PUANININ OYUNDAN BİRİKMESİ — EKONOMİ KARARI, ÖLÇÜM DEĞİL.** `accrueVipPoints`'in tek çağıranı ölçüldü (satın alma). Kanalı ücretsizleştirmek isteniyorsa ikinci bir çağıran gerekir; bu ARPPU/enflasyon kararıdır.
 **ÖLÇÜM (karar öncesi):** `grep -rn "accrueVipPoints" --include='*.ts' src` → bugün 2 satır (tanım + tek çağıran). Karar Reader'ın.

6. **BİR ÜCRETSİZ OYUNCUNUN İLK 30 GÜNÜNDE FİİLEN KAÇ FARKLI NESNEYE DOKUNDUĞU.** Katalog tarafı ölçüldü (medyan 10/41), ama **zaman ekseni yok**: analytics olay listesinde item/quest **kimliği** taşınmıyor (`quest_claimed` sayılıyor, hangi quest bilinmiyor).
 **ÖLÇÜM:** `SELECT u.id, min(ui."createdAt"), count(DISTINCT ui."itemId") FROM "UserItem" ui JOIN "User" u ON u.id=ui."userId" GROUP BY u.id;` ile ilk-dokunuş tarihinden 30 günlük pencere çizilir — `createdAt` alanının UserItem'da bulunduğu doğrulanmalı.

7. **⑨ ETKİNLİK KANALI HİÇ KOŞMADI.** 3 LiveEvent'in üçü de ENDED; `UserLiveEventEntry` satır sayısı ölçülmedi. Kanalın **teslim yolu hiç sınanmamış** olabilir.
 **ÖLÇÜM:** `SELECT count(*) FROM "UserLiveEventEntry";` + `SELECT code,status,"settledAt" FROM "LiveEvent";` → `settledAt` üçünde de NULL ise ödül dağıtımı **hiç koşmamıştır**.

8. **③ ZİNCİR: `DAILY_CHALLENGE` ENSTRÜMANTASYONU YOK.** `DailyChallengeViewModel` + `DailyChallengeView` + `DailyChallengeActivityCard` üçünde tek `AnalyticsManager` çağrısı yok (vakum kontrolü: aynı tarama kardeş dosyalarda `daily_return_claim`, `quest_claimed` yakalıyor). ⇒ İÇ-A6'nın etkisi **öncesi de sonrası da ölçülemez**; kaleme "TEKRAR çarpanı" gibi bir etki iddiası **yazılamaz** (ve yazılmadı).
 **ÖLÇÜM:** `grep -rn "AnalyticsManager" --include='*.swift' CryptoHighway/View/Main/DailyChallenge/ CryptoHighway/ViewModel/DailyChallengeViewModel.swift` → bugün 0; enstrümantasyon inince >0.

9. **④ STREAK MERDİVENİNİN GERÇEK DAĞILIMI.** `StreakTier` 7 kademe ve `milestones` 6 eşik kodda; ama prod'da **kaç oyuncunun hangi kademede olduğu** sayılmadı. Eğer 43 kullanıcının tamamı T7'deyse (`<7 gün`), İÇ-A9 vitrini 7 rozetin 6'sını **erişilmemiş** gösterecektir — bu dürüsttür ama tonu etkiler.
 **ÖLÇÜM:** `SELECT "currentStreak", count(*) FROM "UserMissionProgress" GROUP BY 1 ORDER BY 1;`

10. **MINERIFT / MERGEFALL / FIGHTARENA'NIN OYNANABİLİRLİĞİ.** `src/seed/game.seed.json`'da beşi de ACTIVE ve bu üç ad 109'luk sayıma dahil edildi. Ama ulaşılabilirlik ölçülmedi: gated/ölü yolun arkasındaysa **adlandırılmış nesne sayımından düşer** ve 109 → 106 olur.
 **ÖLÇÜM:** `grep -rn "pushMinerift\|pushMergefall\|pushFightArena" --include='*.swift' CryptoHighway/` + her rotanın bayrak koşulu; rota yoksa ya da bayrak kapalıysa sayımdan düşülür.

11. **`noRunningEventBlock`'UN KADERİ BİR KARAR BEKLİYOR.** Blok ve 4 lokalizasyon anahtarı (`events.none.body` / `bodyNoSeason` / `cta` / `ctaAlt`, EN+TR) `ORDERS_ENABLED` açık kaldığı sürece **hiç render edilmiyor**. İki yol: koşul `convergence`'ı hariç tutacak şekilde düzeltilir, ya da blok "ORDERS kapanırsa diye" bilinçli yedek olarak dosya başlığında MÜHÜRLENİR. Bu belge karar vermez, kaydeder.
 **ÖLÇÜM:** `curl -s $API/events | jq '{now:(.now|length),soon:(.soon|length),past:(.past|length)}'` → bugün `{now:1,soon:0,past:0}`.

12. **`REFORGE_TRIAL_ENABLED` = true'nun İÇERİK YÜZEYİ ÖLÇÜLMEDİ.** Bayrak açık ölçüldü ama arkasındaki yüzeyin kaç adlandırılmış nesne gösterdiği sayılmadı; §2/9-8 (geri alınabilir yatırım) elemesi bu ölçüm gelirse **yeniden bakılabilir** hâle gelir.
 **ÖLÇÜM:** `grep -rn "REFORGE_TRIAL" --include='*.swift' --include='*.ts' .` → gated yüzeyler listelenir, her birinde `ItemIcon(`/`Text(` sayımı yapılır.

---

### KAPANIŞ — bu belgenin tek cümlesi

**109 adlandırılmış nesne üretilmiş, medyan oyuncu bunların yarısından azını görüyor; dokuz kazanım kanalının biri (① LFA combo) işi zaten doğru yapmış, kalan sekizi o emsalin kopyasıyla — sıfır yeni varlık, sıfır mekanik dokunuşla — açılır.**
