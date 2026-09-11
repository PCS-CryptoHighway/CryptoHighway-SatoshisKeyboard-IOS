# THE INTERCHANGE + THE ATLAS — içerik paketi (2026-09-10/11 · hat 21.6 · kavsak-haritasi)

> **Tez:** Otobanda her beşinci gişe zaten büyük çizilir ve ardında hiçbir
> karar yoktur. Bu paket o boş daireye bir **ÇATAL** koyar: gişe parayla değil
> **KAYITLA** geçilir, çatalda bir yol seçilir, **seçilmeyen yol o kesim için
> kapanır**. Yol GÜÇ vermez; yalnız sonraki beş gişenin **ne ödediğini**
> değiştirir. Kalıcı katman (**THE ATLAS**) codex hatlarını ve başarım yolunu
> tek haritada "buradasın → sıradaki" imleciyle gösterir; ödül vaat etmez.
>
> **Kazanım kanalı:** sezon HXP (Highway Pass, CANLI — prod 2026-08-26
> `SEASON_ENABLED=true`) + LFA'nın kalıcı kaydı (`bestPeakAps` ·
> `longestChainCount` · `currentStreak`, CANLI, SALT OKUNUR).
> **Satış:** yok. Dört anayasa maddesinin kesişimi (§5).
>
> **Durum: KISMEN.** İçerik + UX + hareket sözleşmesi + saf çekirdek + nöbet +
> mutasyon ÜRETİLDİ; efekt **PARK-OLCUM** (taban kırmızı); sınav SAYILARI ve
> yol MİKTARLARI **ölçüme borçlu**; sunucu rotası + iOS sayfası **kalan** (§8).

---

## 0 · Neyi ölçtüm, neye dayanarak

| İddia | Kanıt (sembol çapası — satır numarası DEĞİL) |
|---|---|
| Kavşak çizili ama BOŞ | `HighwayPassView.tollMarker` → `let isInterchange = tier % 5 == 0`; tek kullanım üç görsel özellik (lineWidth · width/height · font) |
| Sezon HXP canlı | `lfa.socket.ts` → `tickSeasonXp(userId,'OMEGATSU_COMPLETE')` / `'LFA_DROP'`; `season.service.ts` → `seasonEnabled` (`SEASON_ENABLED`); prod ölçümü `autenticity-envanter:4996` (2026-08-26 true) |
| Tahsil ücretsiz şeritte | `season.service.ts` → `claimable: earned && trackOpen && !claimed`, `trackOpen = track === TRACK_FREE || progress.premium` |
| Sınav verisi canlı ve temiz | `mission.progress.service.ts` → `Math.max(progress.bestPeakAps, peakAps)`; kaynak `lfa.socket.ts` → `recordActivity(userId,'EXECUTE',peakApsValue)` anti-cheat'in temiz dalında ("BAYRAKLI koşu bu dala HİÇ girmez") |
| Sezon ekonomisi | `season.config.ts` → `SEASON_XP_PER_TIER = 400` · `SEASON_MAX_TIER = 50` |
| Ücretsiz şeridin bugünü (= GOLD ROAD) | `seed-season-3.ts` → `freeGold(tier) = tier % 5 === 0 ? 300 : 120`; item FREE 10/30/50 (scroll) |
| Sezon teslimatı ROZETSİZ | `kanal-haritasi.ts` → `SEASON_TIER.izYazar: 'UNKNOWN'` ("kademe tırmanılarak kazanılır, teslimat rozetsiz gelir") — RELIC ROAD'un ön koşulu (Y16) |
| 140 hile eşiği | `lfa.flag-sebep.ts` — kavşak sınavına kopyalanamaz (Y12) |
| Arena karanlık | `feature-flag.service.ts` → `PHASE_FLAG_SEED` `FIGHTARENA_ENABLED` (kapalı doğar); envanter "arena karanlık, açılış Reader kararı" (Y14) |
| Perf tabanı | `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min 107 fps · hitch 14,5 ms/s — **KIRMIZI**; park efektleri BLOK B |
| Ad çakışması | "interchange" oyunun kendi sözcüğü (dosya yorumu + `isInterchange`), oyuncu metninde 0; "atlas" iki Localizable + 572 Swift'te 0 |

### Kazanım eğrisi — tek sayıyla değil ARALIKLA

İlk çatal = tier 5 = 5 × 400 = **2.000 HXP**. Sezon tavanı 20.000 ⇒ 10 kavşak
düğümü, **9 çatal** (tier 50 bitiş çizgisidir, önünde kesim yoktur).

| uç | dayanak | ilk çatal |
|---|---|---|
| ÜST (ölçülmüş, prod) | S2 6. gün en iyi oyuncu 8.840 HXP ⇒ ~1.473/gün | **2. gün** |
| ORTA (hesap) | ~5 Omegatsu (100) + 2 drop (60) + LOGIN 100 = 260/gün | **8. gün** — hesap, ölçüm değil |
| ALT (koddan) | yalnız LOGIN 100/gün | **20. gün** |
| teorik tavan | 100 + 1.000 + 900 + 1.000 = 3.000/gün | 1. gün |

⚠ **Medyan oyuncunun hızı ÖLÇÜLMEDİ** (`UserSeasonProgress.xp` yüzdelikleri —
ham ortalama DEĞİL). Sınav eşikleri de aynı sebeple **null** doğar (§1.3).

---

## 1 · İÇERİK (EN kanonik · TR pariteli · 56 anahtar)

Tek kaynak: `ContentPacks/kavsak-haritasi/kavsak-haritasi-icerik.json`.
Dizeler: `ContentPacks/kavsak-haritasi/Interchange.{en,tr}.strings.pending`
(iki Localizable başka hatların elinde ` M` — blok bekler, sahibi append eder).

### 1.1 Mantralar — [K], ÇEVRİLMEZ

| id | metin |
|---|---|
| `interchange.mantra` | **"Every fork costs a road. Choose, and the other one is gone. — The Reader"** |
| `interchange.mantra.toll` | **"The toll here is not paid. It is passed. — The Reader"** |
| `atlas.mantra` | **"A list tells you what you did. A map tells you where you stand. — The Reader"** |

İlk cümle ilkenin kendisidir (seçmek vazgeçmektir); ikincisi gişenin
(toll — oyunun kendi sözcüğü) parayla değil kayıtla geçildiğini söyler;
üçüncüsü Atlas'ın varoluş sebebidir.

### 1.2 Adlar ve durumlar

| şey | EN | TR gövde |
|---|---|---|
| sistem | THE INTERCHANGE | kavşak |
| kalıcı harita | THE ATLAS | kalıcı harita |
| yollar | GOLD ROAD (varsayılan) · RELIC ROAD · P1X ROAD | GOLD YOLU · RELIC YOLU · P1X YOLU |
| sınav biçimleri | PEAK APS · CHAIN · STREAK | TEPE APS · ZİNCİR · STREAK |
| durumlar | NOT YET · TRIAL OPEN · ROAD CHOICE · ROUTED · DROVE THROUGH | HENÜZ DEĞİL · SINAV AÇIK · YOL SEÇİMİ · ROTALANDI · DÜZ GEÇİLDİ |

**IDENTITY ROAD üretilmedi** — kanalı yok (F06 kostüm/karakter kodda yok;
isim rengi / vitrin slotu başka hattın elinde). Kartı çizilmez: "Coming Soon"
boş slotu üretilmiş kıtlıktır. Çatal **2 seçenek + varsayılan** sunar; görev
"2-3 daldan biri" diyordu, 2 dürüst olanıdır.

### 1.3 Sınav (gişe) — biçim KESİN, sayı ÖLÇÜME BORÇLU

| çatal | biçim | okunan sütun | kalıcılık |
|---|---|---|---|
| 1 · 4 · 7 | PEAK APS | `bestPeakAps` | monotonik — bir kez geçilen tepe oyuncunundur |
| 2 · 5 · 8 | CHAIN | `longestChainCount` | monotonik (AchievementsViewModel'in 2026-08-12 kararıyla aynı alan) |
| 3 · 6 · 9 | STREAK | `currentStreak` | CANLI — gün kaçırılınca düşer; kapı geçildiği anda değerlendirilir, ROUTED sonrası düşüş rotayı geri almaz |

Kurallar: sınav **bedava ve sınırsız** (her normal LFA koşusu bir denemedir —
kapı KAYDI okur, koşuyu değil; LFA'nın içine mod/jest EKLENMEZ); düşmenin
cezası **yalnız zaman**; sınav ödeyene kolaylaşmaz; tekrar satılmaz.
Eşik: `esik: null` + `esik_borcu` (dağılım yüzdelikleri) — öneri p40/p60/p80
merdiveni **hipotez** olarak yazıldı, sayı ölçümden gelir. **140 hiçbir yerde
geçmez** (hile eşiği ≠ başarı eşiği). Çekirdek `bar == nil` iken kapıyı
**yapısal olarak** kapalı tutar: uydurulmamış sayı, açılmamış kapı demektir.

### 1.4 Yollar — GÜÇ VERMEZ, yalnız ödemenin CİNSİ

| yol | ne öder | miktar | sınır |
|---|---|---|---|
| GOLD (varsayılan) | seed tablosu: 120 / kavşakta 300 + seed'li item'lar | koddan OKUNUR | çatal gerekmez; düz geçmek bu yoldur |
| RELIC | kesimin **beşinci** gişesi henüz sahip olunmayan bir doktrin parçası; diğer dört Gold. Hat: kuşanılan → en çok parçası olan → `allCases` sırası. Parça kalmadıysa yol SUNULMAZ ve sebebi yazılır | `relik_yolu_kotasi` ÖLÇÜM-BORCU — LFA düşüş duvarını (5/5 ≈ 772 Omegatsu) alt edemez; öneri 1–3 kesim/sezon | **ön koşul:** `SEASON_TIER.izYazar` UNKNOWN → EARNED_* (Y16) |
| P1X | kesimin beş gişesi Gold yerine P1X; item'lar kalır | gişe başına ÖLÇÜM-BORCU — çapa `DAILY_STREAK_P1X_PER_DAY = 1000`, tavan hipotezi ≤ bir streak-günü | yalnız ÜCRETSİZ şerit; premium P1X vermez (invariant) |

Her yol: `guc_etkisi/skora_etkisi/stat = yok` · `serit = FREE` ·
`premium_serit_etkisi = yok` · `satis = satilmaz`. Seed'li item'lar (tier
10/30/50 scroll) her yolda dokunulmaz — Boost Scroll ekonomisi başka hattın.

### 1.5 Durum makinesi (sunucu hükmü; iOS okur)

`LOCKED` (tier < 5k) → `OPEN` (varıldı, sınav kayda göre geçilmemiş) →
`READY` (geçildi, yol seçilmedi) → `ROUTED(yol)` (sezon boyu kalıcı) ·
`THROUGH` (kesim yolsuz tahsil edildi ya da bitiş).

- Kesimdeki gişeler bugünkü `claimable` kuralıyla toplanabilir; yol yalnız
  tahsil anında Gold bileşeninin cinsini çözer. **Hiçbir ödül rehin tutulmaz.**
- **Claim All yalnız READY'de durur** (görünür çatal; "Drive on" açıkça Gold'a
  devam eder). OPEN'da durmaz: oyuncu zaten seçemez, bekletmek yapay engeldir.
- Sezon dönünce rota bedava sıfırlanır; KAYIT sıfırlanmaz.

### 1.6 Kural cümleleri (oyuncuya, EN)

- fork: *One road for the next five tolls. The road you do not take is closed for this stretch, this season. Next season the map is clean.*
- power: *No road makes you stronger. A road changes what a toll pays, never what you hit for.*
- toll: *This fork opens on your LFA record — not on Gold, not on the clock. Every run is an attempt. Attempts are free and do not run out.*
- default: *A toll claimed before you cross pays Gold — the lane as it is. Cross first if you want it to pay something else.*
- premium: *The top lane is not part of this fork. It pays what it always paid.*
- gate.where: *Runs count in LFA. The clean record only — a flagged run writes nothing.*

**Ton:** sakinleştirme yok ("merak etme / yakında / az kaldı" YOK); mesafe
sayıyla söylenir (*"%@ short of the toll."* / *"Gişeye %@ kaldı."*).

### 1.7 THE ATLAS — kalıcı harita, üç bölüm

| bölüm | veri | imleç | ödül |
|---|---|---|---|
| CODEX ROADS | `IdentitySet.allCases × codes` (3×5), sahiplik `userVM.userItems`; yüzde owned/5 | YOU ARE HERE = bugünkü basamak · NEXT = sonraki basamak + kalan parça (ZeroLaw: 0/5 yerine hedef) | parça LFA'da düşer (`atlas.codex.channel`) |
| ACHIEVEMENT ROAD | STREAK 3→7→30→100→365 (`currentStreak`) · CHAIN 1→10→100→500→1000 (`longestChainCount`); adlar [K] kanon (`ach.*.title`) | YOU ARE HERE · <ad> · NEXT · <ad> · N TO GO · hiç yoksa "NOT YET · THE ROAD STARTS AT 3" | **yok** — *"Badges on this road are proof, not pay. Nothing is claimed here."* |
| THIS SEASON | `InterchangeState` tek satır; sezon yoksa `atlas.season.none` | Kavşak k · durum → Highway Pass'e götürür | — |

Basamak adları set-merdiveni'nin kendi anahtarlarıdır (2/5 · 3/5 · 5/5);
ikinci bir merdiven **yazılmadı**. Başarım adları [K] ve zaten kanon — yeni ad
**üretilmedi**. Kata merdiveni haritaya **çizilmedi** (karanlık kanal); bayrak
prod'da true ölçüldüğü gün `_cikarilanlar.kata_merdiveni` bloğu silinir ve
bölüm yazılır.

### 1.8 Kanalsız olduğu için ÜRETİLMEYENLER

kata merdiveni (FIGHTARENA karanlık) · haftalık sekme + sıfırlanmayan 800+
adımlık milestone hattı (`cadence @default('DAILY')`, motor yok) · Activity
puanı → sandık barı (sayaç yok) · başarım yolu ödülü (istemci-tarafı, ödülsüz)
· IDENTITY ROAD (F06 kodda yok).

---

## 2 · HAREKET — 🅿 **PARK-OLCUM**

**Sevk hâlinde yeni animasyon yoktur ve bu bir karar.** Dayanak
`karne/perf-taban-2026-08-22/OLCUM.md`: build 360 · iPhone Air · Release ·
min **107 fps** (kapı ≥110 ✗) · hitch **14,5 ms/s** (kapı ≤5 ✗) ⇒ taban KIRMIZI;
park efektleri BLOK B'de "önce/sonra" cihaz örnekleriyle iner (set-merdiveni ve
KanitRafi emsalleriyle aynı hüküm).

| tasarlanan | RDLMotion yolu | özellik | ship |
|---|---|---|---|
| Çatal sayfası varışı | sistem `.sheet` (`.panel` sınıfı; OS sunumu) | — | OS sheet, yeni maliyet sınıfı yok |
| Üç yol kartının varışı | `RDLMotion.reveal` + `staggerDelay(0/1/2)` = 0/35/70 ms | opacity + 6pt offset | **PARK** — durağan gelir |
| ROUTED çipi | `RDLMotion.state` (0.14 s, travel:false) | opacity | **PARK** — durağan basılır |
| Raydaki kavşak dairesi | YOK | — | ODA yasası: giriş töreni kotası `HeroXPBar` shimmer'ında dolu; auto-scroll animasyonsuz |
| Sınav geçildi (OPEN→READY) | mevcut host `.achievementUnlocked` → `AchievementCelebrationHost` | headerLabel "◇ INTERCHANGE k ◇" · `isMilestone: false` · icon `arrow.triangle.branch` | host canlı; izole ses YOK |
| Yol seçildi (ROUTED) | YOK | — | **KUTLAMA YOK** — seçim bir vazgeçiştir; kutlamak vazgeçişi yalanlar |

**Kare bütçesi:** ms rakamı **iddia edilmiyor**. Tasarlanan tek sınıf
(opacity + 6pt offset, 3 alt ağaç) sevk edilmiş KanitRafi varışıyla aynı sınıf
ve yeni maliyet sınıfı açmaz; ama taban kırmızı ⇒ ölçülmemiş maliyet eklenmez.
**Reduce Motion:** kapalıyken görünen şey boşluk DEĞİL — aynı sayfa, aynı
kartlar, aynı sınav satırı; hareketin içinde bilgi yok. Park kalkarsa offset
sıfırlanır, opaklık `RDLMotion.honest` kapısında 120 ms çapraz-geçişe iner,
`disablesAnimations` ile snap. **Yaşam döngüsü:** `repeatForever` / `Timer` /
`TimelineView` / `Canvas` YOK; sheet kapanınca `onDisappear` sıfırlar.
**LFA:** tap zone'a jest eklenmedi; çekirdek `LFAViewModel`/`LFAStore` okumaz.

---

## 3 · UX

### 3.1 THE INTERCHANGE (HighwayPassView — ODA)

- **Yüzey:** mevcut `tollMarker` (tier % 5 == 0) DÜĞME olur → kavşak sayfası
  (`.sheet`). Daire 30pt çizilir, **vuruş alanı ≥44×44pt** (`contentShape`).
  `.accessibilityAddTraits(.isButton)` + etiket `interchange.a11y.node`.
- **Dokunuş:** yan menü → Highway Pass (2) → daire (3) · Profil → Highway Pass
  satırı (2) → daire (3) · deep link `highwaypass` (1) → daire (2).
- **Sayfa:** ① INTERCHANGE k · TIER 5k + durum çipi · ② sınav satırı (biçim ·
  çubuk `%d` sunucudan · YOUR RECORD · mesafe) · ③ beş kural satırı · ④ üç yol
  kartı (GOLD varsayılan · RELIC · P1X), her biri ≥44pt ve VoiceOver'a düğme ·
  ⑤ "Take this road" → onay *"Take X? The other road closes for this stretch."*
  (taahhüt-öncesi önizleme).
- **Boş durum:** tier < 5 — *"No fork on this lane yet. The first one stands at
  tier five. Nothing here is sold, and nothing here runs out."*
- **Kazanılan ≠ satın alınan (token):** ROUTED çipi · geçilen sınav satırı ·
  seçilen kart çerçevesi **`brandGold`**; OPEN çubuğu ve CLOSED THIS STRETCH
  etiketi **`colorTextMutedDark2`**; GOLD ROAD kartı **`colorTextDark`** (nötr —
  düz geçmek şeridin kendisidir, brandGold çip almaz); **`tierPremium` bu
  sayfada KULLANILMAZ** — premium şerit çatalın parçası değildir.
- **Sahte aciliyet:** geri sayım YOK · "son şans" YOK · perde YOK.
  "Seçilmeyen yol kapanır" bir KURALDIR ve şeffaftır.

### 3.2 THE ATLAS (yeni sayfa `AtlasView`, rota `pushAtlas`)

- **Dokunuş:** Profil sekmesi (1) → THE ATLAS satırı (2) — Achievements /
  Inventory satırlarının komşusu.
- **Sayfa:** CODEX ROADS (hat adı hat accent'i · owned/5 · yüzde · YOU ARE HERE
  · NEXT) → ACHIEVEMENT ROAD (STREAK ROAD · CHAIN ROAD; açılan düğüm brandGold,
  kilitli nötr; `atlas.ach.proof`) → THIS SEASON (tek satır → Highway Pass).
- **Boş durum:** *"The map is blank until the first run. Nothing here is
  sold."*; ZeroLaw: 0/5 yerine hedef, "NOT YET · THE ROAD STARTS AT 3".
- **Erişilebilirlik:** her satır ≥44pt ve DÜĞME (codex satırı → Envanter CODEX,
  başarım yolu → Achievements, sezon satırı → Highway Pass); etiketler
  `atlas.a11y.*`; yüzde `%%` ile biçimlenir (EN `%4$d%%` / TR `%%%4$d`).

---

## 4 · NÖBET — `tools/numbers/kavsak_haritasi_icerik_guard.py` (17 yasa + vakum)

Y1 KANALSIZ İÇERİK YOK · Y2 KANAL KANITI CANLI (rol regex'i; sunucu kökü iki
adaydan **okuduğu her dosyaya** göre seçilir — ilk koşuda `kanal-haritasi.ts`
yalnız worktree'de olduğu için yanlış alarm verdi, skor genişletildi) ·
Y3 KAZANILAN ≠ SATIN ALINAN · Y4 ÖLÜ VARIŞ YOK · Y5 LFA DONUK · Y6 DALLAR GÜÇ
VERMEZ (+ çekirdek `InterchangeRoad` case'leri JSON yol kümesiyle birebir,
`identity` yok) · Y7 SATILMAZ (sözlük + çekirdek jetonları) · Y8 SAHTE ACİLİYET
YOK · Y9 SAKİNLEŞTİRME / ZIMNİ VAAT YOK · Y10 DİL PARİTESİ + [K] + biçim
jetonları · Y11 HAREKET KAPISI (PARK-OLCUM ⇒ dayanak dosyası) · Y12 SINAV SAYISI
UYDURULMAZ (esik null, 140 yasak, `%d` sunucudan) · Y13 KAVŞAK ARİTMETİĞİ TEK
KAYNAK (JSON ↔ HighwayPassView literali ↔ çekirdek `step` ↔ season.config.ts) ·
Y14 KARANLIK KANAL REKLAM EDİLMEZ · Y15 MÜHÜR ↔ ÇAĞRI · Y16 İZSİZ TESLİMAT YOK
(iki yönlü: UNKNOWN iken CANLI olamaz; EARNED olunca park cümlesi bayat
kalamaz) · Y17 ÇEKİRDEK DERLENİR VE SINAV GEÇER (swiftc + 34 iddia).

**M0:** 🟢 — kalem 12 · dize 122 · probe iddia 34 · dış çağrı 0.
**Koşucu keşfi:** guard `sys.exit(main())` deseniyle keşfedilir; mutasyon
betiği deseni taşımaz (YARDIMCI). ⚠ İlk koşuda mutasyon betiğinin YORUMU
deseni harfiyen alıntılıyordu ve koşucu onu nöbet sandı — düzeltildi.
Aynı koşuda **başka iki hattın** betiği de yakalandı (`hat_ocagi_mutasyon.py`
· `unvan_muhru_mutasyon.py`) — onlara dokunulmadı, sahiplerine rapor.

---

## 5 · MUTASYON KARNESİ — `karne/kavsak-haritasi/mutasyon-2026-09-11.txt` (17/17)

| # | mutasyon | kırdığı yasa | sonuç |
|---|---|---|---|
| MA1 | P1X yolundan `kanal` silinir | Y1 | 🔴 ✅ |
| MA2 | RELIC yoluna `guc_etkisi='+5% APS'` | Y6 | 🔴 ✅ |
| MA3 | `acik` mantraya brandGold | Y3 | 🔴 ✅ |
| MA4 | PARK edilen bölüm yüzeyde kalır | Y4 | 🔴 ✅ |
| MA5 | EN kuralı "Last chance … expires … Hurry" | Y8 | 🔴 ✅ |
| MA6 | sınav eşiği 140 yazılır | Y12 | 🔴 ✅ |
| MA7 | TR'den bir anahtar silinir | Y10 | 🔴 ✅ |
| MA8 | JSON adım 5→4 | Y13 | 🔴 ✅ |
| MA9 | EN atlas "kata ladder … arena" | Y14 | 🔴 ✅ |
| MA10 | çekirdeğe `withAnimation(.easeInOut)` girer | Y11 | 🔴 ✅ |
| MA11 | çekirdek SwiftUI + `LFAViewModel`'e uzanır | Y5 | 🔴 ✅ |
| MA12 | mühür silinir, çağıran bağlanmaz | Y15 | 🔴 ✅ |
| MA13 | RELIC ROAD UNKNOWN izle CANLI ilan edilir | Y16 | 🔴 ✅ |
| MA14 | çekirdek `step` 5→4 | Y13 (+Y17 probe düşer) | 🔴 ✅ |
| MA15 | dedektör körleştirilir | VAKUM | 🔴 ✅ |
| MK1 | meşru metin düzeltmesi | — | 🟢 ✅ |
| MK2 | Swift YORUMUNA `withAnimation(` / `LFAViewModel` | — | 🟢 ✅ |

Yedek DİSKE mutasyondan önce (`karne/kavsak-haritasi/yedek/*.orijinal`);
rapor artımlı; geri yükleme sonrası taban 🟢. Kalıcı kopya
`ContentPacks/kavsak-haritasi/mutasyon-karnesi-2026-09-11.txt`. Derleme kanıtı
`karne/kavsak-haritasi/typecheck-2026-09-11.txt` (derleme exit 0 · probe exit 0
· 34 ✓).

---

## 6 · SATIŞ — SATILMAZ (dört maddenin kesişimi)

1. **Kavşağı para AÇMAZ** — premium şeridin `pushPurchase` davranışı çatala
   taşınmaz; çatal yalnız ücretsiz hatta, yalnız HXP + geçilen sınavla doğar.
2. **Dallar GÜÇ VERMEZ** — yalnız ödülün türü; aksi "pay-to-win yapısal
   imkânsız" ile "skor satın alınamaz"ı aynı anda çürütürdü. P1X dalı satış
   değil ödül kanalıdır.
3. **Sınav ödeyene kolaylaşmaz, tekrarı satılmaz** — atlama jetonu · kademe
   satın alma · "sınavı geç" paketi · ekstra deneme · streak dondurma YOK.
4. **Kademe tahsili ödemenin arkasına konmadı** — referansın en açık deseni
   (IMG_3278/3279) alınmadı.

Premium şeridin bugünkü satışı (season_X__premium_pass) aynen devam eder;
kavşak ona hiçbir yeni satış yüzeyi eklemez.

---

## 7 · ALMADIKLARIMIZ (kopyalama değil ilke-çıkarma)

(a) `Claim` satın alma arkasında — ALINMADI · (b) kavşak parayla — ALINMADI ·
(c) güç veren dal — ALINMADI · (d) atlama jetonu / sınavı geç — ALINMADI ·
(e) takvim kilidi (Wind Pzt/Per/Paz, Flame Çar/Cmt/Paz) — ALINMADI, kilit GÜN
değil KAZANIM · (f) "Coming Soon" boş slot + geri sayan perde — ALINMADI ·
(g) IP: Inverse World / Trial Grounds / Supreme Fist / Shadaloo* · uzay-düğüm
görselliği · WANTED afişi — ALINMADI · (h) Trial Chest'in zamanlayıcılı sandık
tablosu (24h/8h) — ALINMADI (üretilmiş bekleme); alınan ilke yalnız "seçim =
ilerleme sahipliği" ve o ilke çatalda yaşıyor.

Alınan MEKANİZMA: çatal + vazgeçiş + kayıtla açılan gişe + kalıcı harita
imleci ("buradasın → sıradaki").

---

## 8 · KALAN ve ÖLÇÜM BORÇLARI

**Kalan (bu paketin dışı):**
1. SUNUCU — `UserSeasonRoute` (userId · seasonId · fork · road · routedAt) +
   sınav hükmü (`InterchangeGate.judge`'ın TS ikizi) + tahsil anında yol çözümü
   (`applyMutationTx`ten ÖNCE deltaGold → P1X / relic) + Claim All'un READY'de
   durması. İskelet burada; kod sunucu hattında.
2. SUNUCU — `SEASON_TIER.izYazar` UNKNOWN → EARNED_* (Y16 ön koşulu).
3. iOS — `tollMarker` düğme + kavşak sayfası + `AtlasView` + `pushAtlas` +
   yuzeyler.json kayıtları. Mühür kalkınca Y15 iki yönlü ölçer.

**Ölçüm borçları:** sınav eşikleri (üç sütunun yüzdelikleri) · medyan HXP hızı
· `relik_yolu_kotasi` · P1X gişe miktarı · kare bütçesi (BLOK B). Eşikler
yazılmadan hiçbir kapı AÇILMAZ — çekirdek `bar == nil` iken yapısal kapalı.

**Reader'a giden soru YOK:** eşik/miktar ÖLÇÜM kararı, ad/copy SKILL kararı
(Reader veto). Arena bayrağının açılışı Reader kararıdır ama bu paket ona
bağlı değildir — açılınca kata bölümü eklenir.
