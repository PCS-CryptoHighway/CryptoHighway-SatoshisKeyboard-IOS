# GÖRÜNÜM SLOTU — "HÂLİNİ KUŞAN" · içerik paketi (2026-09-10 · indeks 21.6 · tür: yeni-sistem)

> **Tez:** Görünüm **ayrı bir slottur**, gücün yan ürünü değil. Oyuncunun
> kuşandığı DÜNYA (The Still Dōjō / The Storm / The Forge) bugüne kadar bir
> SEÇİM değil bir YAN ÜRÜNDÜ: `LFAViewModel.syncWornDoctrine()` ekipman
> slotlarını sayıp baskın hattı `identityAmbienceLine`a yazıyordu, eşya
> slottan çıkınca kazanılmış hâl KAYBOLUYORDU. Kazanılan şey bir MÜLKTÜR;
> mülk buhar olamaz ([[user_zorluk_gece_bekcisi]] — zorluk kazanılanı
> koruyan duvardır).
>
> **Kazanım kanalı (üçü de canlı, üçü de bayraksız):** LFA düşüşü ·
> sıralama dilimi (ilk 25) · yaldız (relic takılıyken 25 Omegatsu zinciri).
> **Satış:** slotun kendisi SATILMAZ — ama kapının anahtarı (relic) bugün
> kervanda Gold'la satılıyor ve bu YENİ bir karar değil (§0.3). Bu yüzden
> görsel dil kökene göre ayrılır ve usta fazı parayla üretilemez.
>
> **İki tur:** 1. tur (`37205a26`) slot + şerit + 16 dize + metin nöbeti +
> 8 mutasyon. 2. tur (bu paket): (a) NÖTR çip (aksan ≈ altın kusuru),
> (b) usta kanalı ekranda, (c) 5/5 köprüsü seçimde tazelenir, (d) fikstür —
> slotun MANTIĞI `swiftc` ile derlenip KOŞTU ve **ilk koşusunda gerçek bir
> kusur yakaladı** (§5.3), (e) tek gerçek kaynak + AYNA yasası (§5.1),
> (f) bayat "taban yok" başlığı düzeltildi (§2).

---

## 0 · Neyi ölçtüm, neye dayanarak

### 0.1 Kanal kanıtı — üç kapı, üçü bayraksız (sembol çapası; satır değil)

| Kanal | Sunucu sembolü | Köken izi | Bayrak |
|---|---|---|---|
| LFA düşüşü | `lfa.drop.ts → resolveTieredDrop` · havuz `status:'ACTIVE', consumable:false, itemCode notIn BASIC_CONSUMABLE_CODES` · çağrı `lfa.socket.ts` omegatsu teslim bloğu | `acquisition:'EARNED_DROP'` · `kazanimIziniYukselt(..., 'LFA düşüşü · tier')` | yok |
| Sıralama dilimi | `lfa-leaderboard-reward.worker.ts → REWARD_TABLE` sıra 1-25 `consumableOnly:false → grantRewardItem` · cron `0 0 * * *` / `0 0 * * 1` / `0 0 1 * *` UTC · `run-worker.ts` bootstrap | `acquisition:'EARNED_RANK'` · yorum: *"bu parça satın alınamaz; oyuncu onu bir dönem boyunca sıralamada durarak aldı"* | yok |
| Yaldız (usta) | `identity-mastery.service.ts → GILD_THRESHOLD = 25` · `registerIdentityMasteryTick` (kimlik item'ı TAKILIYKEN tamamlanan Omegatsu chain'i; 25'te `gildedAt`) · çağrı `lfa.socket.ts:342` fire-and-forget | `gildedAt` — *"yaldız SATIN ALINAMAZ — yalnız kullanımla kazanılır"* | yok |

**Prod kanıtı (iddia değil, canlı log — DURUM.md sıralama ölçüm turu):**
`🏆 Primal "Tetsu Anvil" · Ancient "Tanren Core" · Ancient "APSMaster" / Weekly: 3 verildi, 0 başarısız · 4 bot elendi` — bir `TETSU_` parçası sıralama yoluyla GERÇEKTEN dağıtıldı. Aynı ölçüm günlük tahtanın boş çıktığını söylüyor: haftalık kapı çalışıyor, günlük bugün boş.

Kapının ÖLÇÜSÜ zaten koddaydı, yeni sayaç icat edilmedi: `IdentitySet.codes` (hat başına 5 kod) · `DojoHomeView.sahiplenilen(_:)` · `IdentityLinesRail.ownedCount/nextMissingCode` · `leaderboard.service.ts → IDENTITY_SETS + kazanilmisMi → identityTitleEarned`.

### 0.2 Kazanım eğrisi — GÜN DEĞİL, COMBO DERİNLİĞİ

Havuz 41 aktif non-consumable item (İ3 ölçümü: *"CODEX 15 → TAM KATALOG 41"*). Belirli hattın parçası 5/41 = **%12,2**. Kupon toplayıcı beklentisi:

| eşik | beklenen tiered düşüş | combo 100k (%1,22/zincir) | combo 1M (%11,2) | combo ≥10M (Normal kademesi %100'e DOYAR) |
|---|---|---|---|---|
| **3/5 → hâl AÇILIR** | 8,2 × (5/5 + 5/4 + 5/3) ≈ **32** | ≈ **2.630 Omegatsu** | ≈ **290** | ≈ **32** |
| 5/5 (koleksiyon rozeti) | 8,2 × H(5)·5 ≈ **94** | ≈ 7.700 | ≈ 840 | ≈ 94 |
| **usta (yaldız)** | — | **25 zincir, relic takılıyken** — hatta ÖZEL, bir-iki oturumluk, parayla ÜRETİLEMEZ | | |

Düşüş formülü: tiered taban `%0,11079 × (1 + combo × 0,0001)` (`lfa.config.ts BASE_DROP_RATES` + `lfa.waterfall.ts applyComboBonus`). Prod'da ölçülmüş rekor **51 milyar combo** (DURUM ㉝, Int4 kırpması) — doyum bölgesi hayali değil, canlıda geçilmiş. Sıralama tek başına: haftalık ilk 25 → 1 item/hafta ⇒ 3/5 ≈ 32 hafta — **hızlandırıcıdır, vaat değil**; tek başına reklam edilemez.

**Usta fazı 5/5 DEĞİL, yaldız** — 5/5 ≈ 94 item, 3/5'in üç katı ve o üç kat KUPON ŞANSIDIR, ustalık değil. Yaldız (`GILD_THRESHOLD = 25`) hem hatta özel, hem oyuncunun kendi elinden geçmiş, hem de Gold'un ne `EARNED_DROP` ne `EARNED_RANK` ne zincir üretebilmesi sayesinde yapısal olarak satın alınamaz. 5/5 koleksiyon rozeti olarak kalır (unvan + `IdentityLinesRail` altını + `SetCompletionHost` töreni).

**Dürüst manşet:** bu içerik *"N. günde açılır"* diye SATILAMAZ — açılış takvime değil combo'ya bağlı. Oyuncuya gösterilen cümle n/5 + `EARNED IN LFA` grameridir; geri sayım/gün vaadi yok (nöbet Y5).

### 0.3 ⚠ Adayın YANLIŞ cümlesi — düzeltildi

Aday: *"sahiplik zaten yalnız drop ve Terminal kervanı (oyuncular arası P1X) yoluyla geliyor."* **DEĞİL.** Sistem satıcısı `system_caravan_trader` bu parçaları **GOLD** karşılığı satıyor (`scripts/seed-bushido-line.ts`: 25.000 / 40.000 / 60.000 / 90.000 / 120.000 Gold; prod *"VENDOR: 63 CANLI ilan"*) ve Gold gerçek parayla dolduruluyor (`gold_tier3 $9,99 → 25.000`). En ucuz relic bugün ≈ $9,99'luk kademeye eşit. Üstelik bu Reader'ın KENDİ hükmü (`leaderboard.service.ts` başlığı, 2026-08-11): *"MEVCUT doktrinler (BUSHIDO/TEMPEST/TETSU) artık KOSTÜMDÜR ve SATILABİLİR; KAZANILAN şey ayrı slottaki DOKTRİN KARAKTERİDİR."* Kanal VAR ve canlı; ama *"para bu kapıya hiç dokunamaz"* cümlesi kurulamaz — kurulursa yalan olur.

⇒ Üretim ŞU DÖRT ŞARTLA geçer, dördü de nöbetli:
1. Fiyat/vitrin/SKU tarafına **tek satır eklenmedi** — Gold ilanları yerinde, teklif rayına/pakete taşınmadı (Y4: şerit + 17 dizede para dili 0).
2. **Görsel dil kökene göre ayrılır** — `.kanitli`/`.usta` brandGold, `.acik` NÖTR (Y3 sembol çapası + Y8 belge yarısı).
3. **Usta fazı parayla üretilemez** — dayanağı `gildedAt` (fikstür MS5: "usta = 5/5" mutasyonu düşer).
4. **Açılış (3/5) köken SORMAZ** — sorsaydı bugün parçasını Gold'la almış oyuncular bir gecede hâlsiz kalırdı: sessiz kayıp, 1. ağırlık (Y7 sıra kapısı + fikstür MS3).

### 0.4 Komşu hattın sorusu — P2W sızıntısı var mı? (set-merdiveni paketi §6b-2)

Soru: *"görünüm slotu `syncWornDoctrine`ın ekipman şartını KALDIRIYOR MU? Kaldırıyorsa boşalan slot Gold'la (USD) alınmış stat'a gider."*
Cevap: görünüm için ekipman şartı **EVET kalkar** — referansın çekirdeği tam olarak budur. Bu bir P2W açığı **DEĞİLDİR**: (a) sıralama **ÇİĞ APS**'tir, item çarpanı YOKTUR (`lfa.redis.ts scoreBN += 1n`; [[project_lfacore_score_truth]]) ⇒ boşalan slot sıralamayı değiştiremez; (b) slot sayısı bu turda değişmedi ve slot satın alma kodu yok (iOS + sunucu grep: `unlockSlot/slotPrice/SLOT_UNLOCK` 0 isabet); (c) kozmetik relic'in bir güç slotu işgal etmesi bir VERGİYDİ — kaldırılan şey o vergidir. Kalan etki: stat item'ları P1X kazanma hızını artırır; bu eskiden de böyleydi ve bilinçli tasarımdır (endgame grind bedel ister).

---

## 1 · İÇERİK (EN kanonik · TR pariteli · [K] mühürlü olanlar çevrilmez)

### 1.1 Adlar

| Ne | EN ([K] = çevrilmez) | TR | Kaynak | Kanal |
|---|---|---|---|---|
| Sistem / şerit | **WEAR YOUR STATE** | HÂLİNİ KUŞAN | `dojo.worn.eyebrow` | — (yüzey adı) |
| Dünya · BUSHIDŌ | **THE STILL DŌJŌ** [K] | — | `IdentitySet.dunyaAdi` (verbatim) | lfa-dusus |
| Dünya · TEMPEST | **THE STORM** [K] | — | `IdentitySet.dunyaAdi` | lfa-dusus |
| Dünya · TETSU | **THE FORGE** [K] | — | `IdentitySet.dunyaAdi` | lfa-dusus |
| Rütbe çipleri | OPEN · EARNED · MASTER FORM · WORN | AÇIK · KAZANILMIŞ · USTA HÂLİ · KUŞANILI | `dojo.worn.chip.*` | bkz. 1.3 |

Dünya adları `FocusChamberEnvironment`ın `WorldConfig` yorumlarında zaten yazılıydı — orada YORUMDU, `dunyaAdi` ile VERİ oldu (yorum kodu taklit eder). İkinci bir sözlük icat edilmedi; referansın hiçbir özel adı taşınmadı.

### 1.2 Açıklamalar, lore, mantra — YENİ İMZA ÜRETİLMEDİ, bilerek

| Hat | Dünya cümlesi (EN kanonik → TR) | Mantra [K] (mühürlü, `doctrineLine`) | Unvan [K] | Lore (5 relic, `RelicLore.swift`, [K] mühürlü F3.1) |
|---|---|---|---|---|
| BUSHIDŌ | *The floor does not move. Neither do you.* → *Zemin kımıldamaz. Sen de kımıldamazsın.* | *Stillness is speed. — The Reader* | STILL HAND | ZANSHIN_BLADE *The cut ends. The awareness does not.* · ENSO_BRUSH · MUSHIN_KEYS · FUDO_EMBER · IKKEN_TAIKO |
| TEMPEST | *The room is charged before you touch it.* → *Odaya sen dokunmadan önce yük binmiştir.* | *Don't measure the storm. Be the storm. — The Reader* | STORMBORN | RAIKO_FANG *Thunder does not ask permission.* · ARASHI_KEYS · KAMINARI_DRUM · DENKO_COIL · SUSANOO_BANNER |
| TETSU | *Heat is the only honest teacher.* → *Isı, dürüst olan tek öğretmendir.* | *It is going to hurt more. — The Reader* | UNBROKEN | ANVIL *Everything that lands here leaves harder.* · HAMMER · CHAIN · BRAND · CORE |

**Slotun yasası** (şeridin kendi cümlesi, çevrilebilir nesir, imzasız): *"Your gear is what you carry. Your state is what you are — it stays when the gear comes off."* Ton TME: zorluk bir bedel değil bir MÜLKİYET KANITI; sakinleştirme dili yok (kelime kümesi nöbetli: `kusanma_dili_guard` + Y5).
🅿 **PARK-READER:** slot için *"— The Reader"* imzalı yeni bir mantra YAZILMADI — imza yalnız Reader'ındır. İsterse verir; şerit imzasız yasayla bütündür.

**Lore yeniden yazılmadı:** 15 relic'in kazınmış satırı `RelicLore` içinde [K] mühürlüdür (HUKUM-DEFTERI DOKUNULMAZ #9). Hâlin lore'u = dünya cümlesi + dünyanın kendisi (§1.5). Ekranda yeri olmayan ikinci bir lore paragrafı üretilmedi: kanalı olmayan içerik ölü içeriktir, güzel olması kurtarmaz.

### 1.3 Rütbe merdiveni — açılış köken sormaz, ROZET sorar

| Rütbe | Şart | Çip | Halka | Token | Kanal |
|---|---|---|---|---|---|
| `.kilitli` | sahiplenilen < 3 | `n/5 RELICS · OPENS AT 3` (eşik `%3$d` koddan) | nötr %18 | `colorTextMutedDark2` | lfa-dusus |
| `.acik` | ≥ 3/5, köken sorulmadı | **OPEN — NÖTR** (2. tur: aksan D9A441 brandGold'a o kadar yakın ki satın alınmış hâl KANIT gibi okunurdu) | hat aksanı | `colorTextMutedDark2` | lfa-dusus |
| `.kanitli` | sahip olunan HER parça `origin == "EARNED"` (nil ≠ kazanılmış) | EARNED · brandGold %55 | brandGold ince | `brandGold` | lfa-dusus / siralama-dilimi |
| `.usta` | hattın bir parçası `gildedAt != nil` | MASTER FORM · brandGold dolu | brandGold | `brandGold` | yaldiz |

Usta kanalı ekranda: açık kartta `MASTER FORM · n/25 CHAINS WITH A RELIC EQUIPPED` (2. tur; ilk yazımda hesaplanıyor ama çizilmiyordu — usta varyantı için "kanalsız içerik" ihlaliydi). Sayı `min(zincir, ustaEsik)` ile kırpılır: yaldız gecikmişse "27/25" yazılmaz.

### 1.4 Dizeler — 17 anahtar · kanonik kaynak `ContentPacks/gorunum-slotu/GorunumSlotu.{en,tr}.strings`

| anahtar | EN | TR |
|---|---|---|
| `dojo.worn.eyebrow` | WEAR YOUR STATE | HÂLİNİ KUŞAN |
| `dojo.worn.law` | Your gear is what you carry. Your state is what you are — it stays when the gear comes off. | Teçhizat taşıdığındır. Hâl, olduğun şeydir — eşya çıkınca da yerinde kalır. |
| `dojo.worn.channel` | EARNED IN LFA · OR BY STANDING IN THE TOP 25 | LFA'DA KAZANILIR · YA DA İLK 25'TE DURARAK |
| `dojo.worn.empty` | No state is open yet. Three relics of one line open that line's world. Until then the world follows what you equip. | Henüz açık bir hâl yok. Aynı hattan üç relic o hattın dünyasını açar. O zamana kadar dünya kuşandığın teçhizatı izler. |
| `dojo.worn.locked` | %1$d/%2$d RELICS · OPENS AT %3$d | %1$d/%2$d RELIC · %3$d'TE AÇILIR |
| `dojo.worn.chip.open` | OPEN | AÇIK |
| `dojo.worn.chip.proof` | EARNED | KAZANILMIŞ |
| `dojo.worn.chip.master` | MASTER FORM | USTA HÂLİ |
| `dojo.worn.chip.worn` | WORN | KUŞANILI |
| `dojo.worn.release` | RELEASE THE STATE | HÂLİ BIRAK |
| `dojo.worn.release.note` | The world follows your gear again. | Dünya yine teçhizatını izler. |
| `dojo.worn.desc.bushido` | The floor does not move. Neither do you. | Zemin kımıldamaz. Sen de kımıldamazsın. |
| `dojo.worn.desc.tempest` | The room is charged before you touch it. | Odaya sen dokunmadan önce yük binmiştir. |
| `dojo.worn.desc.tetsu` | Heat is the only honest teacher. | Isı, dürüst olan tek öğretmendir. |
| `dojo.worn.a11y.hint` | Wears this state | Bu hâli kuşanır |
| `dojo.worn.a11y.hint.locked` | Needs three relics | Üç relic ister |
| `dojo.worn.master.progress` | MASTER FORM · %1$d/%2$d CHAINS WITH A RELIC EQUIPPED | USTA HÂLİ · RELIC KUŞANILIYKEN %1$d/%2$d ZİNCİR |

Bu tablo BELGEDİR; gerçek kaynak kanonik `.strings` çifti, makine aynası `gorunum-slotu-icerik.json → dizeler`, ölçen Y8 (§5.1). Tablo ile kanonik ayrışırsa nöbet kırmızı basar — bu markdown'a bakılmaz.

### 1.5 Veri tablosu — hâl ne değiştirir (savaş ekranı, `FocusChamberEnvironment.WorldConfig`)

| Hat | zemin (top/mid/bottom) | motif | ışık merkezi | mote | aksan |
|---|---|---|---|---|---|
| BUSHIDŌ · THE STILL DŌJŌ | 0C0800 / 241705 / 060400 | enso | 0.5, 0.40 | 20 | D9A441 |
| TEMPEST · THE STORM | 00080E / 06182A / 00060E | storm (Bolt) | 0.5, 0.42 | 24 | 35E0FF |
| TETSU · THE FORGE | 0C0400 / 26100A / 1A0800 | forge | 0.5, 0.82 | 26 | E0562B |
| nötr (seçim yok, ekipman yok) | 020617 / 0A1526 / 020617 | chamber | 0.5, 0.40 | 12 | brandCyan |

Hâl seçimi bu tabloya YENİ satır eklemez — üç dünya zaten canlıydı; eklenen şey **seçme fiili** ve seçimin **kalıcılığıdır**. Skor çiğ APS ⇒ hâl skoru, çarpanı, drop'u DEĞİŞTİREMEZ (yapısal; zemin `allowsHitTesting(false)`).

---

## 2 · HAREKET — ölçüm sınırı dürüstçe

| | |
|---|---|
| **Yol** | `RDLMotion.akici(RDLMotion.state)` — 0,14 s easeInOut, TEK ATIŞ, el hızıyla (≤1/sn). Şerit ve slot içinde çıplak `withAnimation(` 0 (Y6). |
| **Değişen** | yalnız stroke rengi + çip opaklığı + kart zemin opaklığı; `.offset/.scaleEffect/.frame` OYNAMAZ ⇒ yeni layout pass yok |
| **Kare bütçesi** | Bu yüzeyin kendi maliyeti cihazda **ÖLÇÜLMEDİ**. İddia *"N ms"* DEĞİL, *"yeni maliyet sınıfı yok"*: `repeatForever` 0 · `Timer` 0 · `TimelineView` 0 · `Canvas` 0 · `.blur` 0 · gölge 0 (Y6 sözlüğü). Taban: `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · **min 107 fps (kapı ≥110 ✗) · hitch 14,5 ms/s (kapı ≤5 ✗)**. 1. turun *"taban yok"* başlığı BAYATLAMIŞTI — 2. turda düzeltildi: kırmızı taban parkı kaldırmaz, SERTLEŞTİRİR. |
| **Reduce Motion** | `RDLMotion.honest` tek kapı: açıkken 0,12 s çapraz-geçiş. Hareket YÜK TAŞIMAZ — seçili hâl halkadan ve WORN çipinden OKUNUR; kapalıyken görünen aynı kartın seçili hâlidir, boşluk değil. |
| **Yaşam döngüsü** | sürücü yok ⇒ durdurulacak ömür yok; `onDisappear` gerekmez (varsa şart — Y6). |
| **Tören** | YENİ KUTLAMA YAZILMADI: oyuncu şeritten hâl seçince var olan `DoctrineInvestitureHost` (`.doctrineInvested`) devreye girer — *The Investiture*, kanon. Ekipman yolu sessiz reconcile (çift tören yok; fikstür MS9 bunu sınar). İzole ses yok. |
| 🅿 **PARK-OLCUM** | **Usta hâlinin ışıltısı/nabzı** (parlak faz) — `repeatForever` ister ve bedeli tabansız savunulamaz; taban alındı ve KIRMIZI. Usta hâli bugün STATİK brandGold ile verilir (kanıt görünür, bedel sıfır). Efekt OLCUM.md sırasıyla iner: önce BLOK A (piksel değiştirmeyen perf), sonra BLOK B önce/sonra `perf_sample` — Reader'a yeniden okuma yaptırılmaz (T22). |

---

## 3 · UX

| | |
|---|---|
| **Yüzey** | Dōjō (`DojoHomeView`) — kuşanılmış/nötr odanın ALTI, `hatlarSeridi` defterinin ÜSTÜ. Yatay şerit (`IdentityLinesRail` emsali; dikey defter zaten dolu, yeni yerleşim dili icat edilmedi). |
| **Dokunuş** | Profil sekmesi (1) → `IdentityShowcaseCard` (2, `router.pushDojoHome`) → şeritte kart (3). Bırakma aynı ekranda, 1 dokunuş (`RELEASE THE STATE`). |
| **Boş durum** | `dojo.worn.empty` — üç kart yine n/5 ilerlemesiyle durur, kanal satırı boşta da çizilir; *"burası sana ait değil"* denmez (B0: oda fakirleşmez). |
| **44pt** | kart 168 × ≥76 pt (`ScaleButtonStyle`), bırakma düğmesi `minHeight 44` + `contentShape`. Kilitli kart `.disabled` — dokunulmaz ama GÖRÜNÜR (kilitli içerik aynı listede). |
| **VoiceOver** | Button + `accessibilityLabel(dünya adı)` + `accessibilityValue(rütbe · WORN · usta ilerlemesi)` + `accessibilityHint("Wears this state" / "Needs three relics")`. İkiz kural: çizilen her şey okunur, fazlası değil azı da değil. |
| **Kazanılan ≠ satın alınan** | brandGold YALNIZ `rutbeAltini · halkaRengi · rutbeCipi` içinde (`.kanitli`/`.usta`); `.acik` çipi ve halkası nötr/aksan. Nöbet Y3 SEMBOL çapasıyla sayar (satır kayar, sembol kalır). |
| **Sahte aciliyet** | 0 — geri sayım yok, "son şans" yok (Y5 sözlüğü EN+TR). |
| **Geri dönüş** | Bırakmak ceza değil dönüş: dünya yine ekipmanı izler; ekipman yoksa nötr. Tek yönlü kapı yok (fikstür MS10). |
| ⚠ **Açık gramer borcu** | Aynı ekranda iki ilerleme grameri: şerit `3/5 RELICS · OPENS AT 3` ↔ merdiven `3/5 · BİR PARÇA KALDI` (komşu hat, set-merdiveni). Eşik TEK kaynak (`IdentityLadder.durus → IdentityAppearanceSlot.acikEsik`), gramer İKİ. Tek gramer kararı ANA OTURUMUN — copy/ton SKILL alanı, Reader'a gitmez. |

---

## 4 · ALMADIĞIMIZ — kopyalama değil İLKE-ÇIKARMA (bu liste bir süs değil bir SINIRDIR)

Referanstan alınan tek şey MEKANİZMADIR: *görünüm ayrı bir slottur; kimliği güce dokunmadan görünür kılar* — Skin ekipmandan bağımsız seçilir, aynı varlık profilde ve savaşta iki ayrı hattır. Bizde: Dōjō (profil) seçer, LFA savaş ekranı (`FocusChamberEnvironment`) giyer.

1. **Kostüm SATIŞ rayı** — referansta hâl 6 ödeme-arkası ekranda *"Limit 1/1"* + iki katmanlı geri sayımla (46g vitrin / 16g indirim) satılıyor. Bizde hâl YALNIZ hattın relic'leriyle açılır; pakete konmaz, teklif rayına girmez, premium raya ASLA — konsaydı gösterge emeğe değil PARAYA bağlanırdı. Nöbet: Y4 (para dili 0) + Y5 (geri sayım 0).
2. **3B gövde giydirme + döndürülebilir model önizlemesi** — bizde karakter yuvarlak bir portre, gövde yok. Ölçülmemiş bir render bütçesi eklemek *"ölçülmeden maliyet eklenmez"* hükmüne çarpar. ⚠ Depodaki ölü MineRift gövde-giydirme kodu SİLİNMEZ — ileride altyapı (dönüştür-silme).
3. **Karakter / hamle / şehir özel isimleri** — hiçbiri taşınmadı; üç dünya adı deponun kendi `WorldConfig` adlarıdır.
4. **Aura sekmesinin 1-sahip-1-kilitli sığlığı** — şerit üç hattı birden, kendi ilerlemesiyle gösterir; hâl seçimi ancak üç hat da gerçek varyant taşıdığında anlamlıdır.

---

## 5 · NÖBET ve MUTASYON — bitiş tanımı (kod + nöbet + ≥2 mutasyon + kontrol, yedek diskte)

### 5.1 Metin nöbeti — `tools/numbers/gorunum_slotu_guard.py` · SEKİZ yasa

| # | Yasa | Ölçtüğü |
|---|---|---|
| Y1 | **KANAL** | `dojo.worn.channel` EN+TR'de var, EN değeri kanal ADI taşır (LFA/TOP 25/RANK/STANDING/CHAIN), şerit onu GERÇEKTEN çizer (yorum sayılmaz), şerit Dōjō'ya bağlı (`WornStateRail()`) |
| Y2 | **AYRI SLOT** | `identityAmbienceLine`ı yazan TEK dosya slot — `forKey: "identityAmbienceLine"` VE `forKey: yururlukAnahtari` iki yazılış birden aranır; `identityWornChoice` slotta var; okuyucu tabanı ≥30 (vakum) |
| Y3 | **KANIT DİLİ** | her `brandGold` isabeti `rutbeAltini/halkaRengi/rutbeCipi` gövdesinde; slot `origin ==` kıyası yapar |
| Y4 | **PARA KAPISI** | şerit + 17 dizede satış sözlüğü 0 (`brandGold` jetonu taramadan ayıklanır — ham arama bir kez yanılttı) |
| Y5 | **SAHTE ACİLİYET** | EN+TR aciliyet sözlüğü 0 |
| Y6 | **HAREKET** | çıplak `withAnimation(` 0 · `repeatForever` ⇒ `onDisappear` · TimelineView/Timer/blur/Canvas 0 · `RDLMotion.` şeritte var |
| Y7 | **EŞİK KODDA** | `dojo.worn.locked` `%3$d` alır; şerit `IdentityAppearanceSlot.acikEsik` okur; `durum(...)` içinde açılış guard'ı `origin` kıyasından ÖNCE (sessiz kayıp) |
| **Y8** | **AYNA** (2. tur) | (a) kanonik `.strings` ≡ `Localizable` dojo.worn.* (küme + değer, EN+TR) · (b) json `dizeler` ≡ kanonik · (c) json eşikler ≡ `static let acikEsik/ustaEsik` · (d) json `dunya_EN` ≡ şerit `dunyaAdi` literalleri · paketin kanal yasası (her hâl/rütbe `_kanal_kumesi`nden bir ad taşır) · belge yarısı kanıt dili (`brandGold` yalnız kanitli/usta). Onarım komutu basılır: `python3 tools/i18n/gorunum_slotu_dizeleri.py` |

Vakum koruması: dosya yoksa, anahtar tabanı (17) altındaysa, tarama boş dönerse KIRMIZI (`all([])` her zaman True). Yorum ayıklanır (kusuru anlatan yorum kusurun metnini alıntılar).

**M0 (2. tur, canlı ağaç):** `✅ 8 yasa yeşil · anahtar EN 17/TR 17 · okuyan 125 dosya · slot dışı yazma 0 · brandGold 2 isabet · ayna 34 eşleşme`.

**Mutasyon (`gorunum_slotu_mutasyon.py`, gölge kopya, geri yazma YOK):** 13 mutasyon + 2 kontrol — karne `reports/gorunum-slotu-mutasyon-2026-09-10.txt`. MG1-MG8 ilk turun (metin yasaları; 2. turda dize mutasyonları ÜÇ yerde birden değiştirir ki yalnız hedef yasa yansın, AYNA sussun — *mutasyon kendi kuralını kırar, komşusununkini değil*); MG9-MG13 ikinci turun: tablo↔kanonik ayrışması · belgede [K] dünya adı · belgede eşik · belgede kanalsız rütbe · belgede `.acik`a brandGold. Kontroller: K1 yerleşim sayısı (168→172) · K2 üç yerde TUTARLI metin (AYNA kıyastır, dondurma değil).

### 5.2 Fikstür nöbeti — `gorunum_slotu_fikstur_guard.py` · slotun MANTIĞI derlenir ve KOŞAR

Metin nöbeti dizeleri/jetonları ölçer; *3/5 açar mı, nil köken kanıt mı, bırakmak nötre mi düşer* sorularını metin ölçemez. Fikstür `IdentityAppearanceSlot.swift`in GERÇEK dosyasını iki stub'la (`gorunum_slotu_probe_stub.swift`) ve sınavla (`gorunum_slotu_probe.swift`) `xcrun swiftc -O`'ya verir, ikiliyi KOŞTURUR, iddiaları sayar. Derlenmeyen kanıt kanıt değildir; <35 iddia vakumdur.

**M0: 41 iddia derlendi ve koştu, hepsi ayakta** (EŞİK 4 · KANIT 2 · USTA 4 · SAHİPLİK 4 · ÇÖZÜM 6 · GÖÇ 1 · DURUM 20).

**Mutasyon (`gorunum_slotu_fikstur_mutasyon.py`):** 10 + 2 kontrol — karne `reports/gorunum-slotu-fikstur-mutasyon-2026-09-10.txt`, **10/10 derlendi ve düştü, 2/2 kontrol yeşil**: MS1 eşik kayar (17 iddia düştü) · MS2 nil köken kanıt · MS3 açılış köken sorar (Gold'la alan hâlsiz) · MS4 kapalı seçim geçer · MS5 usta = 5/5 (para usta üretir) · **MS6 ilk turun kusuru geri konur** · MS7 ekipman seçimi ezer · MS8 köprü tazelenmez · MS9 sessiz reconcile tören yayınlar · MS10 bırakmak nötre düşer. K1 yerel ad değişimi (derlenir) · K2 yorum değişimi.

### 5.3 🔴 Fikstür İLK KOŞUSUNDA gerçek bir kusur yakaladı — ve kapandı

`otomatikYaz(nil)` (tüm eşya çıkarıldı) anahtarı **SİLİYORDU**; `otomatikHat` silinmiş anahtarı *"göç günü / hiç yazılmamış"* sanıp YÜRÜRLÜKTEN okuyordu — yürürlük ise o an oyuncunun SEÇİMİYDİ. Sonuç: eşyası çıkarılmış oyuncunun *"HÂLİ BIRAK"* komutu sessizce yutuluyor; relic satıp kapanan hâl "otomatik" kılığında kalıyordu. Kod DOĞRU çalışıyordu, kural YANLIŞ soruluyordu — metin nöbeti bunu göremezdi. Düzeltme tek satır: `""` yazılır, anahtar silinmez (*boş dize = "ekipman yok, bunu BİLİYORUM"; yokluk = "henüz hiç sorulmadı" — ikisi aynı şekle sahip olamaz*). MS6 bu satırı geri koyar, fikstür düşer (1 iddia). Kanıt: `reports/gorunum-slotu-fikstur-mutasyon-2026-09-10.txt`.

### 5.4 Derleme kapısı — dürüst kayıt

`xcodebuild` (simülatör Debug, `-continue-building-after-errors`, ayrı DerivedData `build/GorunumDD`): **BUILD FAILED — yabancı dosya**: `Components/Showcase/Witness/WitnessTip.swift:37/54` (başka bir hattın UNTRACKED dosyası, main-actor izolasyon hatası); bir önceki koşuda `Components/Kanit/KanitRafiView.swift:176` (o hat aradaki dakikalarda düzeltti). Tüm modül tip-denetiminden geçirildi: **bu hattın dosyalarında 0 hata**. Slotun kendisi ayrıca fikstürle `swiftc -O` altında derlenip koştu. Tam yeşil `BUILD SUCCEEDED` kanıtı komşu hattın dosyası düzelince alınır — bu kalemin elinde değil.

`strings_doctor --strict`: **KIRMIZI — yabancı +1**: C14 (Text(model üyesi)) 171 → 172. Doktorun kendi sınıflandırıcısıyla bu hattın dosyaları 0 isabet (`Text(verbatim: set.dunyaAdi)` verbatim kapsam dışı; `Text(a11yDurum(...))`/`Text(ustaIlerlemeMetni(d))` fonksiyon çağrısı, üye erişimi değil). +1'in adresi: `KunyeUcBlok.swift` / `AnteroomShortlist.swift` (untracked) ya da `LFAItemEquipSection.swift` (başka hat değiştirdi) — o hatların işi.

`bash tools/nobetler.sh`: **kapıda KIRMIZI — yabancı dosya**: keşif kapısı `tools/numbers/unvan_muhru_mutasyon.py` kuyruk yorumundaki harfiyen keşif desenini nöbet sanıp süiti durduruyor (komşu hat da aynı şeyi raporladı). Bu kalemi ölçen nöbetler tek tek koşuldu: `gorunum_slotu_guard` ✅ · `gorunum_slotu_fikstur_guard` ✅ · uygulayıcı `gorunum_slotu_dizeleri` ✅ (17/17 zaten tabloda, dokunulmadı).

---

## 6 · ⚠ AYNI TURDA ÇAKIŞMA — RAPOR

**(a) Bu hattın dosyaları önceden DEĞİŞMİŞ bulundu** — ve bu bir çakışma DEĞİL, aynı kalemin yarım kalmış ikinci turuydu: `IdentityAppearanceSlot.swift` ve `WornStateRail.swift` uncommitted, üstlerinde *"2026-09-10, ikinci tur"* imzalı yorumlar; `gorunum_slotu_fikstur_*` + `probe*.swift` untracked (23:20-23:25 damgalı); fikstür M0 **KIRMIZI** (41'de 1 düşük: *"eşya yokken BIRAKMAK nötre döner"*) ve fikstür başlığı düzeltmeyi anlatıyor ama slot dosyasında düzeltme YOK. Yani önceki koşu kusuru bulmuş, kaydetmiş, düzeltmeden kesilmiş. Bu tur kaldığı yerden devam etti (§5.3); baştan yazılmadı. Çakışma listesindeki hiçbir dosyaya (SelectPairSheet · numpad · abonelik/drop tabloları · Streak drop · tören TETİKLERİ · Reforge · isim rengi/vitrin slotu · storefront-guard · teklik rayı · Boost Scroll) dokunulmadı.

**(b) `Localizable.strings` tek kaynak değil, AYNA oldu.** Komşu hattın ölçümü (00:19-00:20: blok iki kez ezildi) bu hat için de geçerliydi; 1. turun "kurtarma kopyası" (`gorunum_slotu_metinleri.txt`, 16 anahtar) 17. anahtar doğunca sessizce bayatlamıştı. Şimdi: kanonik `.strings` çifti + idempotent uygulayıcı (`tools/i18n/gorunum_slotu_dizeleri.py`, keşif desenini BİLEREK taşımaz: onaran kapı kaybı sessizleştirir, onarım GÖRÜNÜR kalır) + Y8. Değer farkında uygulayıcı DOKUNMAZ (çıkış 3): kimin haklı olduğuna uygulayıcı karar veremez.

**(c) Komşu hatlar bu slotun sabitlerine bağlandı:** `IdentityLadderRail.swift` → `IdentityAppearanceSlot.acikEsik` (set-merdiveni, `.durus`), `HatDerinligiCekirdegi.swift` → `IdentityAppearanceSlot.ustaEsik`. Sabit adları ve değerleri DEĞİŞMEDİ; değişseydi iki hat sessizce ayrışırdı. Y8(c) bu sayıları belgeyle de çiviler.

**(d) Bu worktree'de eşzamanlı yazan başka eller (ölçüldü):** `Components/Kanit/` · `Components/Showcase/` · `Components/RecordHall/` · `Components/LFAGame/Sefer/` · `Inventory/KunyeUcBlok.swift` · `KanitKozmetikleriView.swift` · `tools/numbers/{kanit_kozmetikleri,kul_rafi,unvan_muhru}_*` (untracked) ve `LFAItemEquipSection.swift` · `Localizable.strings` · `c14_baseline.txt` (modified). Hiçbirine dokunulmadı. Derleme/doktor/süit kırmızıları §5.4'te adresleriyle duruyor.

**(e) COMMIT ATILMADI** — ana oturum toplu commit atacak. Bu hattın dosya ayak izi §7'de.

---

## 7 · DOSYALAR (bu hattın ayak izi)

| Dosya | Durum | Ne |
|---|---|---|
| `CryptoHighway/Components/Identity/IdentityAppearanceSlot.swift` | M | slot (anahtarlar · eşikler · rütbe · saf `durum/cozumle` · yazarlar) — 2. tur: `otomatikYaz("")` kusuru + köprü tazeleme |
| `CryptoHighway/NewComponents/Common/WornStateRail.swift` | M | şerit — 2. tur: nötr `.acik` çipi · usta ilerleme satırı · bayat taban başlığı düzeltildi |
| `CryptoHighway/View/Main/Identity/DojoHomeView.swift` | M (1. tur satırı `WornStateRail()`; 2. tur satırları komşu hattın) | yüzey bağı |
| `CryptoHighway/ViewModel/LFAViewModel.swift` · `UserViewModel.swift` | 1. tur (committed) | üç yazma noktası `otomatikYaz`a, envanter `kalibiTazele`ye |
| `CryptoHighway/Localization/{en,tr}.lproj/Localizable.strings` | 17 `dojo.worn.*` (16 committed + `master.progress`) | AYNA |
| `ContentPacks/gorunum-slotu/GorunumSlotu.{en,tr}.strings` | YENİ | tek gerçek kaynak (17+17) |
| `ContentPacks/gorunum-slotu/gorunum-slotu-icerik.json` | YENİ | makine aynası: kanal kümesi · eşikler · hâller · rütbeler · dizeler · hareket · UX · eğri · almadığımız · düzeltme · P2W cevabı · park |
| `ContentPacks/gorunum-slotu-content-pack.md` | YENİ | bu belge |
| `tools/i18n/gorunum_slotu_dizeleri.py` | YENİ | idempotent uygulayıcı (nöbet değil) |
| `tools/i18n/gorunum_slotu_metinleri.txt` | M | kopya → işaret |
| `tools/numbers/gorunum_slotu_guard.py` | M | 7 → 8 yasa (AYNA), taban 16 → 17 |
| `tools/numbers/gorunum_slotu_mutasyon.py` | M | 8+1 → 13+2, üç-yerde-birden düzenleme, gölge ağaç ContentPacks'i de kopyalar |
| `tools/numbers/gorunum_slotu_fikstur_guard.py` · `_fikstur_mutasyon.py` · `gorunum_slotu_probe.swift` · `gorunum_slotu_probe_stub.swift` | YENİ (2. tur) | mantık nöbeti + 10 mutasyon + fikstür + stub |
| `reports/gorunum-slotu-mutasyon-2026-09-10.txt` · `reports/gorunum-slotu-fikstur-mutasyon-2026-09-10.txt` | karne (diskte) | mutasyon yedekleri — `finally` öldürülen süreçte koşmaz, her adım diske |
