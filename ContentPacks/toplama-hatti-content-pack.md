# THE TALLY / ÇETELE — toplama hattı · içerik paketi (2026-09-10 → 11 · indeks 21.6 · tür: yeni-sistem)

> **İlke:** Koleksiyon eylemleri tek bir KALICI sayım hattını besler; hat sekiz
> düğümlü, GERİ SAYIMSIZ ve son düğüm hep açıktır — *grand prize is always
> available*: hedef hep açık, zaman baskısı yok, bugün ulaşmayan yarın ulaşır.
> Her düğüm bir kozmetik **nişan** (sigil) öder; nişan **dolap defterine**
> (THE CABINET) düşer, para değil.
>
> **Kazanım kanalı:** Omegatsu zinciri (birincil — alt düğümler) · yaldız ·
> LFA drop / tahta ödülü (relik) · hat tamamlığı. Dördü de canlı, dördü de
> bayraksız (kanıtlar §0). **Satış:** yok. Düğüm, vuruş, nişan hiçbir rayda
> satılmaz; hat elmas/P1X ÖDEMEZ, P1X'le AÇILMAZ; nişan Item satırı bile
> değildir (Terminal'e düşemez — §4 ④).
>
> **Durum:** `KISMEN` — içerik · UX · saf çekirdek · mühürlü şerit · nöbet ·
> mutasyon ÜRETİLDİ ve yeşil; **kasa sunucuda YOK (PARK-SUNUCU)**, efekt
> **PARK-OLCUM**. Ölü varış yasağı yüzünden şerit MÜHÜRLÜ doğdu (§3, §5 Y4).

---

## 0 · Neyi ölçtüm, neye dayanarak (sembol çapası — satır numarası değil)

| İddia | Kanıt |
|---|---|
| Zincir kanalı canlı, bayraksız | `src/sockets/wssOnline.ts` → `handleLFAAction` → `recordActivity(` (lfa.socket.ts, ÇAĞRI) → `mission.progress.service.ts` `longestChainCount = Math.max(...)` (monotonik). `lfa.socket.ts` içinde `*_ENABLED` / `flags.` okuması yok |
| Yaldız kanalı canlı | `lfa.socket.ts` → `registerIdentityMasteryTick(` → `identity-mastery.service.ts` `export const GILD_THRESHOLD = 25` + `gildedAt: new Date()` (idempotent; yalnız `IDENTITY_PREFIXES` parçası TAKILIYKEN; başlık: *"yaldız SATIN ALINAMAZ — yalnız kullanımla kazanılır"*) |
| Relik kanalı canlı | `lfa.drop.ts` `resolveTieredDrop(` (consumable=false havuz ≈38, `acquisition: EARNED_DROP`) · `kazanim.ts` `export function kazanilmisMi(` → `startsWith('EARNED_')` · tahta ödülü `leaderboard-rewards.seed.json` `APS_MASTER` (EARNED_RANK) |
| **Kasa sunucuda ŞART** (istemciden türetilemez) | ① `Achievement.swift` künyesi *"Client-side achievement system"* — 22 sayaç cihazda; ② **`userItem.delete` üç yolda** (`exchange.service.ts` · `item.service.ts` · `refinement.service.ts` burnItem): satılan/yakılan relik satırı YOK OLUYOR ⇒ "bir zamanlar kazanılmış" izi ancak OLAY DEFTERİYLE kalıcı; ③ `SeasonXpEvent.dedupeKey` `season:` ailesi — çetele kendi `tally:` anahtarını taşır, o boruyu tüketmez |
| **Tuzak kanıtı** | `lfa.drop.ts` `ensureTradePairForItem(` — her düşen Item için otomatik GOLD çifti. Nişan Item olsaydı Terminal'de Gold'la alınır, sınır sessizce çökerdi ⇒ nişan ayrı defterde (`TallySigil`), Item değil |
| 22 sayacın kümesi | `AchievementsViewModel.swift` `id: "..."` × 22 — nöbet Y13 kümeyi DOSYADAN türetir |
| Para hareketli sayaçlar | Reforge bedeli `refinement.service.ts` `calcGoldCost` (P1X + GOLD, Gold IAP'den) · `wealth-gold-1k` Gold bakiyesi · `collector-100` tüketilebilir + Gold kopyalar · Master parçaları `vendor-liquidity.config.ts` (`APS_MASTER: 55`, Gold) ve `tier-grant.config.ts` (abonelik `GRANT_SUB`) |
| Perf tabanı | `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min **107 fps** (kapı ≥110 ✗) · hitch **14,5 ms/s** (kapı ≤5 ✗) — park efektleri BLOK B |
| Ad çakışması | `crest` = Orders'ın kazanılmış amblemi (`orders.crestHall`) · `notch` = TrueMind oturuş arkı (`TrueMind.swift notchCount`) · `ladder` = tier hattı · `THE EARNED SEAL` = kazanım mührü ⇒ dördü de KULLANILMADI (T18: tek ada iki mekanik) |

### Kazanım eğrisi (combo cinsinden — takvim cinsinden DEĞİL)

| düğüm | eşik | ilk yol | oyuncu ne zaman |
|---|---|---|---|
| 1 | 10 | `chain:1` (+10) | **İLK GÜN, İLK SEANS** — ilk tamamlanan Omegatsu zinciri (`combat-first-omegatsu` threshold 1 canlı) |
| 2 | 30 | + `chain:10` (+20) | 10 zincir |
| 3 | 60 | + ilk yaldız (+30) **ya da** `chain:100` (+40 → 70) | 25 zincir parça takılı; parçası olmayan oyuncu 100 zincirle de ulaşır — bilerek iki yol |
| 4 | 100 | 70 + yaldız · 3 relik · ya da `chain:500` (130) | |
| 5 | 200 | `chain:1000` tek başına 210 | zincirin tavanı |
| 6 | 350 | zincir YETMEZ — relik (+10, havuz ≈38) · yaldız (+30, havuz 15) · hat (+50, havuz 3) | koleksiyon şart |
| 7 | 600 | 210 + 3 hat (150) + 8 yaldız (240) | |
| 8 | 1000 | kaynak tavanının (1190) %84'ü | büyük ödül — süresiz açık |

Relik düşüşü combo 0'da ≈903 Omegatsu bekler (`BASE_DROP_RATES` Σ tiered
%0,1108), 100k combo'da ≈82, 1M'de ≈9. **Bu yüzden alt düğümler ZİNCİRLE
beslenir**; ters kurulsaydı yeni oyuncu ilk düğümü ~900 Omegatsu bekler ve hat
doğduğu an ölürdü (`quest.katalogu.ts` ULAŞILABİLİRLİK YASASI: *"sayacı, o gün
oyunu açan HER oyuncu tetikleyebiliyor mu?"*). Nöbet Y3 bunu SAYIYLA çiviler ve
çalışan Swift sınavı (`tools/toplama-hatti/tally_cekirdek_sinav.swift`, 65
iddia) davranışla doğrular.

---

## 1 · İÇERİK (EN kanonik · TR pariteli · [K] çevrilmez)

### 1.1 Adlar

| ne | EN kanonik | TR | nerede yaşar |
|---|---|---|---|
| sistem | **THE TALLY** | ÇETELE | `tally.title` · `TallySeridi` |
| sayım birimi | tally (mass noun; prose'da *stroke*) | çetele / vuruş | `tally.count` = "TALLY %d" |
| düğüm (8) | **KNOT** | DÜĞÜM | `tally.knot` · `tally.next` |
| ödül | **SIGIL** (kozmetik nişan) | NİŞAN | `tally.sigil.*` |
| defter | **THE CABINET** | DOLAP DEFTERİ | `tally.cabinet.*` |
| tek rozet | **SIGIL WAITING** | NİŞAN BEKLİYOR | `tally.pending.*` |

*Neden bu sözcükler:* referansın "Collection Points / node" dili alınmadı;
sözlük kendi evrenimizin — duvar · sayım · düğüm · dolap. `crest`/`notch`/
`ladder`/`seal` ölçüldü, başka mekaniklerin adı, kullanılmadı (§0).

### 1.2 Mantra — [K], çevrilmez

> **"THE WALL KEEPS THE COUNT. THE COUNT KEEPS NO CLOCK. — The Reader"**

`tally.mantra` — iki tabloda da EN. "Keeps no clock": geri sayımsızlık bir
teselli değil bir KURALDIR; sakinleştirme dili değil, sınır cümlesi.

### 1.3 Dört aile — buraya NE yazar (veri tablosu)

| aile | EN | kanal | sunucu alanı | konu | vuruş | havuz | tavan | kazanım kapısı |
|---|---|---|---|---|---|---|---|---|
| chain | OMEGATSU CHAIN | omegatsu-zinciri | `UserMissionProgress.longestChainCount` | eşik 1 · 10 · 100 · 500 · 1000 | +10 · +20 · +40 · +60 · +80 | — | 210 | yok (zincir satın alınamaz) |
| gild | GILT PIECE · 25 CHAINS WORN | yaldiz | `UserItem.gildedAt` | itemCode (BUSHIDO_/TEMPEST_/TETSU_) | +30 | 15 | 450 | yok — yaldız KULLANIM kanıtıdır; parça satın alınmış olsa da 25 zincir satın alınamaz (Kanıt rafıyla aynı kural) |
| relic | FIRST EARNED RELIC | lfa-drop (+ tahta-odulu) | `UserItem.acquisition` | itemCode, consumable=false | +10 | ≈38 | 380 | **EARNED_\*** — Gold/abonelik kopyası yazmaz |
| line | LINE COMPLETE · FIVE EARNED | hat-tamamligi | `acquisition × IdentitySet.codes` | hat (bushido · tempest · tetsu) | +50 | 3 | 150 | **EARNED_\* ×5** — kervandan tamamlanan hat KUŞANILIR ama çeteleye YAZMAZ |

**Kaynak tavanı 1190 · hattın tavanı 1000.** *"THE LINE ENDS AT 1000. THE
COUNT DOES NOT."* — tavan görünür, sayım durmaz.

Dedupe: `tally:<userId>:<family>:<subject>` — KONU başına bir satır (eşik ·
itemCode · hat). Zincirde konu OLAY değil EŞİKTİR; aynı Omegatsu iki kez
sayılamaz çünkü eşik bir kez geçilir. `season:` boru hattı kullanılmaz (Y11).

### 1.4 Sekiz düğüm, sekiz nişan (ad [K] · lore ve açıklama çevrilir — lore TR'si KARAR 132 e / X39, yalnız `tr.lproj/Tally.strings`te)

| # | eşik | nişan (EN, [K]) | lore (EN; TR tabloda) | açıklama EN | açıklama TR | glif |
|---|---|---|---|---|---|---|
| 1 | 10 | **ONE STROKE** | One stroke on the wall. Nobody saw it. The wall did. | The first finished chain. Ten on the tally. | İlk tamamlanan zincir. Çeteleye on. | `line.diagonal` |
| 2 | 30 | **THE GATE** | Four strokes and a bar across them. The first shape a count makes. | Ten chains. The tally makes its first shape. | On zincir. Çetele ilk şeklini alır. | `number` |
| 3 | 60 | **GILT STROKE** | Twenty-five chains with the piece worn. The stroke is gilt now; gilt does not come off. | The first gilt piece, or a hundred chains. Either road, sixty. | İlk yaldızlı parça ya da yüz zincir. İki yol da altmış. | `sparkle` |
| 4 | 100 | **THE SHELF** | A hundred on the wall. Now there is something to keep. | A hundred. Relics start to count here. | Yüz. Her relic burada saymaya başlar. | `books.vertical.fill` |
| 5 | 200 | **THE COUNT** | Two hundred. You stopped counting. The wall did not. | Two hundred. A thousand chains reach this alone; a smaller collection reaches it sooner. | İki yüz. Bin zincir buraya tek başına ulaşır; küçük bir koleksiyon daha erken ulaşır. | `sum` |
| 6 | 350 | **THE PATIENT HAND** | Three hundred and fifty. Nothing here was rushed, because nothing here could be. | Three hundred and fifty. No chain count reaches this alone. Relics, gilt pieces, finished lines. | Üç yüz elli. Hiçbir zincir sayısı buraya tek başına ulaşmaz. … | `hand.raised.fill` |
| 7 | 600 | **THE LONG WALL** | Six hundred strokes. The wall is longer than the room now. | Six hundred. Lines finished, pieces gilt, relics kept. | Altı yüz. Hatlar tamamlanmış, parçalar yaldızlanmış, birçok relic tutulmuş. | `rectangle.split.3x1.fill` |
| 8 | 1000 | **THE FULL TALLY** | One thousand. The line ends here. The count does not. | One thousand. The last knot. Reach it whenever you reach it; it does not close. | Bin. Son düğüm. Ne zaman ulaşırsan o zaman ulaş; kapanmaz. | `checkmark.seal.fill` · **kilometre taşı** |

**Ton kararı (TME):** "You stopped counting. The wall did not." —
[[user_sinav_cekme_doktrini]] 6. kural (SAYMA YOK) nişanın kendi cümlesi oldu.
"Nothing here was rushed, because nothing here could be." — zorluk bir bedel
değil bir MÜLKİYET KANITI. Hiçbir dizede "merak etme / az kaldı / yakında" yok.

### 1.5 Dizeler — 59 anahtar · `Tally.strings` (EN/TR) ≡ `TallyMetin.enYedek`

Öne çıkanlar (tam liste iki tabloda):

| anahtar | EN | TR |
|---|---|---|
| `tally.subtitle` | One line. Eight knots. Fed by what you earn, never by what you buy. | Tek hat. Sekiz düğüm. Kazandığınla beslenir, satın aldığınla asla. |
| `tally.ceiling` | THE LINE ENDS AT %1$d. THE COUNT DOES NOT. | HAT %1$d'DE BİTER. SAYIM BİTMEZ. |
| `tally.cabinet.empty` | No sigil yet. The first knot is ten away — one finished chain writes ten. Nothing here is sold. Nothing here runs out. | Henüz nişan yok. İlk düğüm on uzakta — bir tamamlanmış zincir on yazar. Burada hiçbir şey satılmaz. Burada hiçbir şey tükenmez. |
| `tally.channel` | Everything on this wall comes from the chamber: chains, gilt pieces, earned relics, finished lines. Nothing else writes here. | Bu duvardaki her şey odadan gelir: … Başka hiçbir şey buraya yazmaz. |
| `tally.bought.rule` | A bought piece writes nothing here. Wear it and chain with it — the wear writes. | Satın alınan parça buraya hiçbir şey yazmaz. Tak ve onunla zincir kur — kullanım yazar. |
| `tally.record.silent` | THE COUNT DID NOT ANSWER | SAYIM CEVAP VERMEDİ |
| `tally.record.total` | The count answered with a total only; its lines did not add up, so only the total is shown. | Sayım yalnız toplamla cevap verdi; … yalnız toplam gösteriliyor. |

Sayılar METİNDE DEĞİL KODDA: eşikler `TallyHatti`, yaldız eşiği
`IdentityAppearanceSlot.ustaEsik` (sunucu `GILD_THRESHOLD` aynası) — `%d` ile
dolar.

### 1.6 22 sayaç — ilk kez bir kasaya bağlanır (sınıflandırma, "ham sayı yanıltır")

"22 sayaç kasaya bağlanır" cümlesi ölçülünce **7 bağlanır, 15 bağlanmaz** çıktı;
bağlamak ya anayasayı (para hareketli) ya ilkeyi (yalnız sahiplik + kullanım +
set) çiğnerdi. Her karar gerekçeli, JSON `sayac_siniflandirmasi` + Swift
`TallySayaclari.tablo` (nöbet Y13/Y14 kümeyi VM'den türetip eşitler):

| karar | sayaçlar | neden |
|---|---|---|
| **BAGLI · chain (5)** | combat-first-omegatsu · chains-10 · -100 · -500 · -1000 | `longestChainCount` monotonik, satın alınamaz; 1.–5. düğümün yolu |
| **SARTLI · relic (2)** | collector-master-1 · -3 | Master EARNED_RANK ile gelirse +10; `APS_MASTER` vendor'da 55 Gold ve abonelik hediyesi (GRANT_SUB) olduğundan koşulsuz bağlanamaz — kapı `kazanilmisMi` |
| **BAGLANMAZ (15)** | combat-aps-30/-50 | APS sıralamanın ekseni (çiğ APS) — çeteleyi skora komşu yapar (ALMADIĞIMIZ ①'in ikizi) |
| | streak-3/7/30/100/365 | VARLIK sayacı, sahiplik/kullanım/set değil; streak kendi rayını öder (drop çarpanı) — tek emek iki kez ödenmez |
| | forge-first/paragon/ancient/primal | Reforge bedeli **P1X + GOLD** (`calcGoldCost`), Gold IAP'den ⇒ para hareketli |
| | wealth-p1x-1m/-1b | bakiye bir eylem değil bir durum; monotonik değil; sunucuda zirve alanı yok ⇒ **kanal kanıtı yok** |
| | wealth-gold-1k | Gold IAP ile alınır — parayla vuruş |
| | collector-100 | toplam adet; tüketilebilir + Gold kopyalar sayılıyor |

---

## 2 · HAREKET — 🅿 **PARK-OLCUM**

**Sevk edilen hâlde sıfır animasyon.** Düğüm dolduğunda ve nişan çekildiğinde
hâl SNAP eder.

**Tasarlanan (parkta):**
- düğüm dolusu — ulaşılan işaretin bir kez oturması, yalnız opaklık,
  `RDLMotion.akici(RDLMotion.reveal)` (0.22 s easeOut, repoda yaşayan token),
  travel yok;
- nişanın dolaba varışı — opaklık + 6pt kayma, `RDLMotion.reveal` +
  `staggerDelay`; Kanıt rafının varış sınıfı;
- kutlama — **üretilmedi**: çekim `TallySeridi.kutlamaYuku(_:)` ile
  `AchievementUnlockPayload`a çevrilir, sunucu onayından SONRA
  `.achievementUnlocked` ile KANONİK host'a gider (PnLCelebration /
  Achievement DNA'sı); 8. düğüm `isMilestone: true`. İzole ses YOK (Y16).

**(a) Kare bütçesi — VERİLEMİYOR.** Taban var ve KIRMIZI (build 360 · min 107
fps · hitch 14,5 ms/s; §0). Belge park efektlerini BLOK B'ye bağlıyor: yalnız
"önce/sonra" cihaz örnekleriyle iner. Cihaz Reader'da; bu oturum "sonra"
örneğini üretemez. Verebildiğim tek dürüst şey **maliyet SINIFI**
(`tools/perf/offscreen_baseline.txt` sözlüğü): gölge yok · blur yok · gradyan
yok · `GeometryReader` yok · `Canvas`/`TimelineView` yok · parçacık yok —
sekiz 8pt daire, düz metin, bir `Button`. **Sınıf ucuz görünüyor; sayı yok;
sayı olmadan efekt girmez.**

**(b) Reduce Motion hâli = bugünkü sevk hâli.** Kapalıyken görünen şey boşluk
değil, canlı olan dürüst hâldir; hareketin içinde hiçbir bilgi yoktur. Efekt
indiğinde yalnız `RDLMotion.honest` kapısından geçer (travel=false ⇒ opaklık
aynen; kayma 120 ms çapraz-geçiş).

**(c) Yaşam döngüsü.** `repeatForever` yok ⇒ durdurulacak ömür yok; tek atış.

**(d) Nöbet borcu koruyor.** Y7: `ÖLÇÜM BORCU` literali dururken şeritte
`withAnimation` · `.animation(` · `repeatForever` · `RDLMotion` · `Animation.` ·
`TimelineView` · `Canvas` · `.blur(` · `Timer` belirirse kırmızı; ham
`withAnimation(.easeInOut…` her Tally dosyasında koşulsuz yasak (M12).

---

## 3 · UX

| soru | cevap |
|---|---|
| Hangi yüzey | `AchievementsView` → `heroSection` altı, 22 sayacın üstü (**mühür kalkınca**). Başarım ekranı sayaçların evi; çetele onların ilk kez kasaya bağlandığı yer |
| Kaç dokunuş | **2** (Side Navigator → ACHIEVEMENTS · ya da Profil → Başarımlar kartı) · nişan çekimi **3** |
| Boş durum — defter yok | *THE COUNT DID NOT ANSWER* / *READING THE COUNT* — sayı UYDURULMAZ, sıfır basılmaz |
| Boş durum — sıfır | TALLY 0 · NEXT KNOT AT 10 · sekiz düğüm şartıyla · dolap: *"No sigil yet. The first knot is ten away — one finished chain writes ten. Nothing here is sold. Nothing here runs out."* · dört kaynak satırı · kanal cümlesi. Hedef gizlenmez |
| Bekleyen ödül | **tek meşru rozet**: ulaşılmış, çekilmemiş düğüm → ONE SIGIL WAITING / %d SIGILS WAITING + DRAW THE SIGIL. Kazanılmış hak, süreli baskı değil; hiçbir zaman kapanmaz (`bekleyenler(1000, {})` sekizi de bekler — sınavda) |
| Tavan | *THE LINE ENDS AT 1000. THE COUNT DOES NOT.* — tavan görünür, sayım durmaz |
| Toplam tutmazsa | kırılım basılmaz, yalnız sunucu toplamı + sebep cümlesi (`tally.record.total`) — sefer hattının banka-gerçeği deseni |
| Hedef alanı | DRAW THE SIGIL native `Button` (VoiceOver rolü DÜĞME) · `.frame(minHeight: 44)` + `.contentShape(Rectangle())` · 44 bilerek `normalize` edilmez (HIG mutlak) — Y10, M17 |
| VoiceOver | hat **tek öğe, tek cümle** (`sesliCumle`): *"Tally N, knot k of 8, next knot at M, p sigils waiting. Everything on this wall comes from the chamber…"* — kanal cümlesi gören oyuncuya (`kaynakBlogu`) ve VoiceOver'a AYRI AYRI çizilir (set-merdiveni M2 dersi; M03 bunu sınar). Her düğüm işareti: *"<ad>, in the cabinet / waiting to be drawn / locked, at M"* |
| Kazanılan ≠ satın alınan | `brandGold` YALNIZ `dugumIsareti` (ulaşılmış dal) · `bekleyenBlogu` · `bekleyenKarti` · `dolapKarosu`; kilitli düğüm `colorTextMutedDark2.opacity(0.35)`; kaynak satırları `brandCyan` (kanal rengi, Kanıt rafıyla aynı). Satın alınan kozmetikler (vitrin slotu · isim rengi — `cosmetic-purchase.service.ts`, dokunulmadı) bu şeritte HİÇ görünmez; nötr dilleri kendi yüzeylerinde kalır. Nöbet Y2 `brandGold` sayımını izinli gövdelerle eşitler (M05) |
| Sahte aciliyet | sıfır — geri sayım / süre / "son şans" / rotasyon yok (Y5, M10) |
| Jest | YOK. Tap zone'a sıfır temas; şerit LFA okumaz (Y8, M13) |

---

## 4 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` IMG_3233 · 3235 · 3236 · 3237
(görsellere bakılmadı, analiz okundu).

1. **GÜÇ merdiveniyle beslenen hat** — *"Awaken 31 A fighters to A+"*, *"8 A
   fighters to SSS+1"*. O hat doğrudan savaş gücüne çıkıyor, pay-to-win'e
   komşu. Bizim hat YALNIZ sahiplik (relik) + kullanım (zincir · yaldız) + set
   tamamlığından beslenir; hiçbir çarpana/skora/drop'a DOKUNMAZ, sıralama çiğ
   APS kalır. Bu yüzden APS ve forge sayaçları da bağlanmadı (§1.6).
2. **Kademe sekmelerinin yanındaki kırmızı "!"li SÜRELİ etkinlik ve komşu
   "Trial of Justice" geri sayımı (04d 05h).** Geri sayım / "son şans" dili
   yasak. Tek meşru rozet BEKLEYEN NİŞAN (kazanılmış hak). *"Grand prize is
   always available"* cümlesini ALDIK; yanındaki saati almadık.
3. **Ödül olarak ELMAS** (80/100/120 · 200/300/400). Hat KOZMETİK öder, para
   değil; yoksa koleksiyon bir gelir musluğuna döner ve "içerik kazanımla
   gelir" tersine çevrilir.
4. **Takas çadırı / Material Exchange rayı.** Ayrı hat, ayrı hasat; çetele
   dönüştürmez, sayar. — Ve bizim depoya özgü ek: nişan **Item satırı bile
   değildir**: `ensureTradePairForItem` her Item'a GOLD çifti açar; Item olan
   nişan Terminal'de alınır olurdu (Y12, M20).
5. **Kademe SEKMELERİ (B / A / SSS).** Tek hat, sekiz düğüm; sekme yok. Sekme
   ilerlemeyi böler; tek hat oyuncuya tek sayı söyler.
6. **Özel adlar, portreler, ikonografi, "Collection Points / node" dili.**
   Glifler sistem SF sembolleri; sözlük duvar · sayım · düğüm · dolap.

---

## 5 · NÖBET ve MUTASYON

**Nöbet:** `tools/numbers/tally_icerik_guard.py` — **17 yasa** (Y0–Y16), keşif
desenli (`sys.exit(main())`), `--kok DIZIN --yuzeyler DOSYA` ile gölge ağaçta
koşar, `CHW_SERVER` ile sunucu kökü verilebilir (varsayılan: kanal kanıtlarının
HEPSİNİ taşıyan ilk kök — bugün `kusak-0` worktree'si, çünkü `kazanim.ts` yalnız
orada). Çalışan Swift sınavını (`xcrun swiftc`) DERLER ve KOŞTURUR.

| yasa | ne çiviler |
|---|---|
| Y0 VAKUM | dosyalar · JSON · ≥8 düğüm · ≥40 anahtar · sunucu kökü bulundu · swiftc var |
| Y1 KANAL | aile/nişan kanalı kapalı kümede; 9 kanal kanıtı (dosya + sembol + ROL) sunucuda yorumsuz gövdede; kanal cümlesi hem `kaynakBlogu` hem `sesliCumle` |
| Y2 ALTIN | nişan `kazanilan`+`brandGold`; aile satın alınamaz, izinli alan; şeritte brandGold yalnız ulaşılmış dallarda |
| Y3 ULAŞILIR | eşikler artan; 1.≤chain:1 · 2.≤+chain:10 · 3.≤+yaldız · son≤tavan; zincir eşikleri ≡ AchievementsViewModel; **çalışan sınav yeşil** |
| Y4 ÖLÜ VARIŞ | PARK ⇒ yuzey null + mühür + dış çağrı 0 + harita ULASILAMAZ; kasa inmişse PARK BAYAT; kasa yokken CANLI olamaz — çift yönlü |
| Y5 / Y6 | sahte aciliyet · sakinleştirme sözlükleri (EN+TR) sıfır |
| Y7 HAREKET | `ÖLÇÜM BORCU` + animasyon sembolü yasak; ham `withAnimation(` koşulsuz yasak |
| Y8 LFA DONUK | LFA sembolleri ve jestler yok; çekirdek SwiftUI import etmez |
| Y9 PARİTE | EN≡TR küme; [K] (mantra · ad) eşit; `.desc` ve `.lore` çevrili; `enYedek` ≡ EN; JSON ad/lore ≡ EN |
| Y10 ERİŞİM | Button · minHeight 44 · contentShape · label · hint; hat tek a11y öğesi; `normalize(44)` yasak |
| Y11 KASA | ham alan (`longestChainCount` · `gildedAt` · `acquisition` · `userItems`) ve cihaz deposu yok; `TallyDefteri` + `tutarliMi`; dedupe `tally:` — `season:` yasak |
| Y12 KOZMETİK | `odul_turu=kozmetik` · `item_satiri=false`; nişan metninde gold/p1x/elmas/gem/scroll yok |
| Y13 22 SAYAÇ | küme ≡ VM; karar+gerekçe; para hareketli BAGLANMAZ |
| Y14 AYNA | Swift ≡ JSON (düğümler · zincir · vuruş/havuz · glif · 22 sayaç); `altinHex` ≡ `brandGoldHex`; kasa inmişse sunucu ≡ JSON (silahlı) |
| Y15 AD | `crest` · `notch` · `ladder` · `seal` · `vow` · `oath` · `çentik` geçmez |
| Y16 KUTLAMA | `AchievementUnlockPayload` + `isMilestone`; izole ses/haptik yok |

**Mutasyon karnesi:** `tools/numbers/tally_mutasyon.py` → `karne/toplama-hatti/
mutasyon-2026-09-11.txt` (artımlı; yedek `karne/toplama-hatti/yedek/`). Canlı
ağaca YAZMAZ: gölge ağaç + canlı dosyaların SHA-256'sı önce/sonra birebir
(`json=8bb0a5a13cc8 · en=958d76d136c3 · tr=0428deebf9e3 · metin=3d6fad903fab ·
çekirdek=f43d608051ea · şerit=dcdff13451a5`). Keşif desenini TAŞIMAZ (koşucu
onu YARDIMCI kovasına sayar).

```
M0  taban (gölge)                                    → 0  🟢
M01 Y1  aileden kanal silinir                        → 🔴 ✅
M02 Y1  kanal kanıtı sembolü uydurma                 → 🔴 ✅
M03 Y1  gören oyuncudan kanal cümlesi kalkar         → 🔴 ✅  (VoiceOver'da kalsa da)
M04 Y2  nişan token brandCyan                        → 🔴 ✅
M05 Y2  kilitli düğüme brandGold                     → 🔴 ✅
M06 Y3  1. düğüm 50 (JSON+Swift)                     → 🔴 ✅  çalışan sınav da düştü
M07 Y3  zincir eşiği 10→15 (katalogdan ayrışır)      → 🔴 ✅
M08 Y4  kasa yokken CANLI + yüzey dolu               → 🔴 ✅
M09 Y4  mühür dururken dış çağıran                   → 🔴 ✅
M10 Y5  "LAST CHANCE — ENDS IN"                      → 🔴 ✅
M11 Y6  TR "Acelesi yok."                            → 🔴 ✅
M12 Y7  ham withAnimation(.easeInOut                 → 🔴 ✅
M13 Y8  .onTapGesture                                → 🔴 ✅
M14 Y9  TR anahtar silinir                           → 🔴 ✅
M15 Y9  enYedek EN'den ayrışır                       → 🔴 ✅
M16 Y9  TR açıklama EN kopyası                       → 🔴 ✅
M17 Y10 minHeight 44 → 28                            → 🔴 ✅
M18 Y11 çekirdek longestChainCount türetir           → 🔴 ✅
M19 Y11 dedupe `season:`                             → 🔴 ✅
M20 Y12 nişan Item satırı olur                       → 🔴 ✅
M21 Y12 lore "+500 GOLD"                             → 🔴 ✅
M22 Y13 wealth-gold-1k BAGLI                         → 🔴 ✅
M23 Y13 bir sayaç silinir (21)                       → 🔴 ✅
M24 Y14 Swift eşik 600→650 (ayna)                    → 🔴 ✅
M25 Y15 nişan adı "THE CREST"                        → 🔴 ✅
M26 Y16 AudioServicesPlaySystemSound                 → 🔴 ✅
M27 Y0  düğümler boşaltılır (VAKUM)                  → 🔴 ✅
K1  yorumda yasak sözcükler                          → 🟢 ✅  (yorum kod değildir)
K2  meşru TR yeniden yazım                           → 🟢 ✅
K3  çekirdekte boşluk/yorum                          → 🟢 ✅
SON (canlı ağaç)                                     → 0  🟢   SHA önce == sonra
SONUÇ: 30/30
```

### Nöbetin kendi iki gürültüsü (M0'da yakalandı, kapandı)
1. **Y11 negasyonu ihlal saydı:** JSON'daki dedupe açıklaması *"`season:`
   anahtarı KULLANILMAZ"* diyordu; alt-dize araması onu kullanım sandı. Çözüm
   anahtar ŞABLONUNU prozdan ayırmak oldu (`dedupe_olay` yalnız şablon,
   `dedupe_olay_not` gerekçe) — nöbet şablonu ölçer, cümleyi değil.
2. **Y14 `let` gövdesini `var/func` sanıyordu:** `govde()` yalnız `var|func`
   bildirimi buluyordu, `static let glifler` görünmez kaldı ve ayna boş
   karşılaştırıldı. Glif tablosu artık kendi deseniyle okunur; mutasyon
   M24/M06 aynayı iki yönde sınar.

---

## 6 · ⚠ AYNI TURDA ÇAKIŞMA — RAPOR (dokunulmadı)

- **`KanitKozmetikleri.swift` / `KanitRafiView.swift`** (başka ajan, aynı gün,
  untracked): üç raf `gildedAt`/`sealed`/`level` okur. Çetele bu raflara
  YAZMAZ, sayaçlarını beslemez; yaldız ailesi aynı alanı OKUR, iki yüzey aynı
  kuralı taşır (köken sorulmaz). Nişanlar o raflara EKLENMEDİ (dosya
  başkasının); dolap satırı şeridin kendi içinde. Kasa inince "dördüncü raf"
  kararı ana oturumun.
- **`AchievementsView.swift`** DEĞİŞTİRİLMEDİ (mühür): montaj bağlama turunda.
  İçinde ham `withAnimation(.easeOut(duration: 0.5))` var — brief'in saydığı 8
  kaçaktan biri; raporlandı, o turun kalemi.
- **`Localizable.strings`** iki dilde de başka hatların elinde (git status M);
  `Tally.strings` AYRI tablo (Kanit.strings emsali), yarışa girmedi.
- **`bash tools/nobetler.sh` KAPIDA KIRMIZI — yabancı dosya:**
  `tools/numbers/unvan_muhru_mutasyon.py` keşif desenini taşıyor ("MUTASYON
  KOŞUSU NÖBET SANILDI"); set-merdiveni paketi §6(f) aynı şeyi raporlamıştı,
  hâlâ açık, sahibine kalır. Bu kalemin nöbeti TEK BAŞINA koşuldu ve yeşil;
  `yuzey_an_guard.py` de yeşil (142 yüzey · ULAŞILAMAZ 6, koda karşı
  doğrulandı — `TallySeridi` kaydı dahil).
- **Sunucu hattına devredilen:** kasa (`src/features/tally/`: `TallyEvent` +
  `TallySigil` · `GET /tally` · `POST /tally/draw` · dört yazar, hepsi teslim
  SONRASI ve non-fatal — şablon JSON `sunucu_sozlesmesi`). İndiğinde nöbet Y4
  kendiliğinden "PARK BAYAT" der; Y14 sunucu tablosunu JSON'a karşı ölçer.

---

## 7 · DOSYALAR (hepsi YENİ; var olan dosyaya dokunulmadı)

| dosya | ne |
|---|---|
| `ContentPacks/toplama-hatti/toplama-hatti-icerik.json` | tek gerçek kaynak: aileler · düğümler · nişanlar · 22 sayaç · sunucu sözleşmesi · hareket · UX · satış · kopyalanmayanlar · çakışma |
| `CryptoHighway/Localization/en.lproj/Tally.strings` · `tr.lproj/Tally.strings` | 59 anahtar, EN kanonik, TR parite, [K] eşit |
| `CryptoHighway/Components/Tally/TallyMetin.swift` | metin kapısı + `enYedek` aynası |
| `CryptoHighway/Components/Tally/TallyCekirdegi.swift` | saf çekirdek (Foundation): düğümler · aileler · DTO aynası · `tutarliMi` · kutlama kartı · 22 sayaç tablosu |
| `CryptoHighway/Components/Tally/TallySeridi.swift` | **MÜHÜRLÜ** şerit: sekiz düğüm · bekleyen nişan · DRAW (44pt, VoiceOver) · kaynaklar · dolap · mantra · `kutlamaYuku` |
| `tools/toplama-hatti/tally_cekirdek_sinav.swift` | çalışan sınav (@main, 65 iddia) |
| `tools/toplama-hatti/yuzey_kaydi.py` | yüzey haritası kaydı (idempotent) |
| `tools/numbers/tally_icerik_guard.py` | nöbet, 17 yasa |
| `tools/numbers/tally_mutasyon.py` | mutasyon sınavı (gölge ağaç) |
| `karne/toplama-hatti/mutasyon-2026-09-11.txt` + `yedek/` | karne + yedek |
| `~/.claude/plans/piksel/yuzeyler.json` | `TallySeridi` ULASILAMAZ kaydı (host 20 · toplam 142) |
