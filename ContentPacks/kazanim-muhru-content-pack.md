# KAZANIM MÜHRÜ — THE EARNED SEAL · içerik paketi (2026-09-10 · indeks 21.6 · tür: yeni-sistem)

> **İlke:** referansın kozmetik ızgarası her karoya TEK bir durum satırı basar
> ("Unlocked / In Use") ve o satır kalemin NEREDEN geldiğini taşımaz — dükkân ile
> dolap KONUMDA ayrılır, DİLDE birleşir. Mekanizma alındı, körlüğü tersine çevrildi:
> **durum satırının kendisi kökeni taşır.**
>
> **Kanal:** üç KAZANIM kanalı, üçü bugün canlı, üçü aynı kafese yazıyor —
> `EARNED_EVENT` (İlk 10.000 oyuncu) · `EARNED_DROP` (Omegatsu düşüşü) ·
> `EARNED_RANK` (günlük/haftalık/aylık LFA tahtası ilk 100). Mühür bir eşya DEĞİL,
> bu üç kanalın bıraktığı izin EKRANDAKİ karşılığıdır. **Satılmaz — iki yönde de.**

---

## 0 · NEREDEN BAŞLADIM — ölçüm, varsayım değil

Görev metni istemciyi BOŞ sayıyordu (*"acquisition 0 · sourceLabel 0 ·
identityTitleEarned 0 isabet … RankUserScore.swift:238 kapsülü KOŞULSUZ brandGold"*).
O ölçüm **bayattı**: aynı gün 11:58'de `37205a26 feat(F21)` bu parçanın ilk kesimini
indirmişti. Ölçüm eksiltmez, **başlangıç noktasını değiştirir**
(THE_NEW_READER §1). Diskte bulduğum:

| katman | dosya | durum (bu tur ölçüldü) |
|---|---|---|
| kafes aynası | `CryptoHighway/Model/KazanimIzi.swift` | `KazanimIzi.rozetBasar` = `hasPrefix("EARNED_")`, sunucu `kazanilmisMi` ile birebir; `SicilHatti` üç hat + canlı yazar yolu |
| telden alan | `Model/UserItem.swift` (`acquisition` · `sourceLabel`, `var … = nil`) · `Model/LeaderBoardData.swift` (`identityTitleEarned: Bool?`) | decode ediliyor |
| tahta yarısı | `Components/LeaderBoard/UnvanMuhru.swift` + `RankUserScore.swift` + `LeaderBoardListView.swift` | kapsül kökeni taşıyor; koşulsuz altın YOK |
| envanter yarısı | `Components/Inventory/KokenMuhru.swift` + `InventoryPageItem.swift` + `Inventory.swift` | satır mührü, bakılır dokunulmaz |
| sahne hücresi | `Components/Inventory/KokenKapisi.swift` + `ItemStageView.swift` | ORIGIN hücresi, kapı açar |
| kanıt rafı | `View/Main/Profile/ProfileSubViews/KazanimSiciliView.swift` + `Components/Sicil/*` + `Localization/*/Sicil.strings` | üç kaide, boş kaide grameri |
| nöbet | `tools/numbers/unvan_muhru_guard.py` (Y1–Y7) · `koken_muhru_guard.py` (YASA-1..8) · `koken_kapisi_guard.py` (YASA-1..8) · `kazanim_sicili_guard.py` (Y0–Y6) | tur başında **M0 dördü de yeşil**; tur sonunda üçü yeşil, `kazanim_sicili_guard` 🔴 — eşzamanlı oturumun YARIM kalmış yeniden adlandırması (nöbet hâlâ `.zincir/.esik` arıyor, model `.dusus/.rutbe` oldu; §8). Bu parçanın üç nöbeti o değişiklikten etkilenmedi. |
| derleme | `git merge-base --is-ancestor 37205a26 4e11ce34` → **EVET** | dosyalar **build 362**'nin içinde (Release, TestFlight; Reader telefonda baktı) |

**Kanıt açığı (asıl iş):** ana plan (`selam-vast-kay.md` §Hat 3) bu parçayı
*"ÜRETİLDİ … çürütme 0/60 … kanıt SIFIR"* diye yazıyor. Envanter yarısının,
kapının ve rafın mutasyon karneleri `reports/` altındaydı; **tahta yarısının
karnesi yoktu** — nöbetin başlığı *"yedeği: /tmp/kazanim-muhru/"* diyordu ve
/tmp bir kanıt yeri değildir (depoda görünmeyen kanıt yok hükmündedir).
Ayrıca parça için **içerik paketi yoktu** (anteroom · set-merdiveni · bushido'nun
vardı). Bu tur ikisini kapatır; kodu yeniden yazmaz.

---

## 1 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Kaynak: `~/.claude/plans/piksel/derinlik-ham.json` (görsellere bakılmadı, analiz okundu).

| # | referansta ne var | almadık, çünkü |
|---|---|---|
| ① | **Dolap dili** — Player Settings ızgarası (IMG_3256 · IMG_3258): karo → ad → durum satırı **"Unlocked"** → eylem **"In Use"**. Tek kelime, köken yok. | "Unlocked" rozet parasıyla alınanla nakitle alınanı AYNI cümleye sokar — bizde bu doğrudan **zorluk gizlenemez** ihlali (T10). Durum satırı bizde kökeni TAŞIR ya da hiç doğmaz. |
| ② | **Geri sayımlı vitrin** — Accessory Shop (IMG_3391): "Limit 1/1", seri ekleri (…I → II, III ima), günlük yenilenen tezgâh; Player Settings'te yeni-içerik rozetleri. | Geri sayımlı kozmetik rotasyonu **sahte kıtlıktır**. Kıtlık ancak kural şeffafsa statüdür: bizde tek kıtlık "on bin koltuk"tur ve kuralı kaidede yazılıdır, sayaç yoktur. Nöbet: `kazanim_sicili_guard` Y4 (geri sayım / son şans sözlüğü iki dilde 0). |
| ③ | **Özel isim / ikonografi / harf-derece** (S/A/B çerçeveleri, nadirlik sinematiği, isimli karakter parçaları). | Hiç taşınmadı. Sözlük kendi evrenimizin: odak · sabır · **zincir** · **eşik** · döngünün ortası. Glifler sistem SF sembolleri (`link` · `chart.bar.fill` · `figure.walk.arrival` · `checkmark.seal.fill`). |
| ④ | **"How to Obtain" listesi** — Challenge (oynayarak) ile Shop (satın alarak) aynı satır tipinde, aynı görsel dilde: liste aynı zamanda bir SATIŞ HUNİSİ. | Kaynak etiketi bizde YALNIZ `EARNED_*` satırda basılır; köken hücresi hiçbir mağaza rotası açmaz (`koken_kapisi_guard` YASA-3: `pushPurchase`/`pushStore` 0). |
| ⑤ | **İÇERİDEN TUZAK** — iOS'ta zaten duran `origin` (`'EARNED'` \| `'PURCHASE'`). | Kullanılmadı ve nöbetle yasaklı (`unvan_muhru_guard` Y3, `\borigin\b` mühür dosyasında 0). `origin` PARA GÜVENLİĞİ kafesi (karışımda PURCHASE'a yapışır); `acquisition` MÜLKİYET KANITI kafesi (karışımda en güçlü EARNED'a yapışır). Zıt yönde kapanan iki kafes tek alanla taşınamaz: `origin` ile mühür basmak, rütbeyle kazanılmış kalemin Gold'la alınan ikinci kopyası geldiğinde **kanıtı silerdi**. Damga bu yüzden "EARNED" değil **PROVEN** — ekrandaki kelimeyi kodda arayan biri `origin`i bulup mührü yanlış kafese bağlamasın. |

---

## 2 · İÇERİK — EN kanonik ([K] damgalar çevrilmez)

### 2.1 Adlar

| ne | EN kanonik | nerede yaşar |
|---|---|---|
| sistem | **THE EARNED SEAL** | `UnvanMuhru.swift` başlığı · sunucu `kazanim-muhru.ts` |
| damga (tek kelime, mono, büyük harf) | **PROVEN** | `UnvanMuhruDili.damga` · sunucu `MUHUR_DAMGASI` · VoiceOver'da okunur |
| band etiketi | **ORIGIN** | `KokenSozlugu.HUCRE_ETIKETI` (sicil bandı mono şeridi) |
| kanal — TEK AD, her yüzeyde | **LFA DROP** · **LEADERBOARD** · **EVENT** | `KokenKanali.ad` (sahne bandı); raf `SicilHatti.kanal` üzerinden AYNISINI yankılar. ⚠ Rafın ilk yazımındaki "THE CHAIN / THE THRESHOLD / THE OPENING" üçlüsü aynı gün DÜŞÜRÜLDÜ (`KazanimIzi.swift` başlığı, eşzamanlı oturum): "THRESHOLD / EŞİK" bu depoda L2 ekonomik kapının adıdır (`Doctrine/TRUE_POWER_CHAIN_NESTING.md`, `esik_adlandirmasi_guard.py`) ve tek mekaniğe iki ad iki mekanik gibi okunur (T18 dersi). Bu satır yazılırken geçiş YARIMDI: model `sicil.line.drop/rank/event` diyor, `SicilMetin.swift` + `Sicil.strings` hâlâ `chain/threshold/opening` — o oturumun işi, dokunulmadı. |
| tanınmayan kazanım kanalı | **EARNED** (gövde) · glif `seal` (içi boş) | `KokenSozlugu.BILINMEYEN_AD` · `KokenMuhruSozlugu.BILINMEYEN_GLIF` — kanal adı UYDURULMAZ, kanıta güvenilir |

### 2.2 Mantralar — doktrin damgaları [K]

| mantra | dosya |
|---|---|
| A MOMENT BECOMES PROPERTY ONLY WHEN IT IS WRITTEN. | `Sicil.strings` `sicil.mantra` (raf altı) |
| EARNED LEAVES A RECORD. BOUGHT LEAVES NONE. | `KokenSozlugu.MANTRA` |
| THE PIECE KNOWS THE WAY BACK. | `KokenSozlugu.MANTRA_KAPI` |
| TWO OF THE SAME NAME. ONLY ONE CARRIES THE RECORD. | `KokenMuhruSozlugu.MANTRA_AILE` |
| THE FORGE KEEPS THE RECORD. | `KokenMuhruSozlugu.MANTRA_OCAK` (Reforge izi taşır: `refinement.service.ts` `acquisition: targetItem.acquisition`) |
| THE RECORD SAYS EARNED. THE ROAD IS NOT NAMED YET. | `KokenSozlugu.BILINMEYEN_SATIR` (tanınmayan `EARNED_*`) |
| PROOF IS NOT FOR SALE. AND NOTHING BOUGHT IS EVER SEALED. | sunucu `MUHUR_MANTRASI` — **telde tüketen yok** (bkz. 2.7) |

### 2.3 KANAL DEFTERİ — veri tablosu (tek gerçek kaynak sunucu kafesi; iOS yankılar)

| acquisition | mühür | glif (`SicilHatti.glif`) | band gövdesi | sicil satırı [K] | sunucu etiketi (verbatim, iOS üretmez) | kapı (`KokenKapisi`) | canlı yazar :: sembol | kim ALAMAZ |
|---|---|---|---|---|---|---|---|---|
| `EARNED_DROP` | ✅ | `link` | LFA DROP · `<TIER>` | IT FELL WHEN THE CHAIN CLOSED. | "LFA düşüşü" · "LFA düşüşü · \<tier\>" | `.lfa` → `router.pushLFA()` | `src/features/lfa/lfa.drop.ts` :: `kazanimIziniYukselt(…,'EARNED_DROP',…)`; tetik `lfa.socket.ts#resolveDrop` | kimse — anti-cheat bayraklı koşu bile düşüşünü alır |
| `EARNED_RANK` | ✅ | `chart.bar.fill` | LEADERBOARD · `<TIER>` | YOU HELD THE BOARD WHEN THE DAY CLOSED. | "Sıralama · \<tierName\>" (Primal · Ancient · Paragon · Normal · Basic) | `.siralamaTahtasi` → `pushLeaderBoard(context: .lfa)` | `src/workers/lfa-leaderboard-reward.worker.ts` :: `REWARD_TABLE` rank 1→100, cron `0 0 * * *` · `0 0 * * 1` · `0 0 1 * *` | bot ∪ misafir (`account-link.guard.ts#getExcludedRewardUserIds`) |
| `EARNED_EVENT` | ✅ | `figure.walk.arrival` | EVENT · FIRST 10,000 | YOU WERE INSIDE THE FIRST TEN THOUSAND. | "İlk 10.000 oyuncu" | `.yok` — kapı geride kaldı, rota açmak sahte vaat | `src/features/reward/early-user-reward.service.ts` :: `addUserItemByCode(…,'EARNED','EARNED_EVENT',…)` — `EARLY_USER_TOTAL_SLOTS = 10_000`, `process.env`/flag **0** | misafir (bağlanana kadar: `reward.service.ts#handleGuestLinked`) |

Kuyruk jetonu (`<TIER>`) sunucu cümlesinden **süzülerek** alınır
(`KokenSozlugu.ayrinti` → `jeton`: izinli alfabe + 16 karakter tavanı); tanınmayan
kuyruk düşer, ham sunucu metni ekrana ÇIKMAZ. "Sezon 3 · Rütbe 12" örneğinin
**canlı yazarı yoktur** (yalnız iki yorum satırında yaşıyor) — bu yüzden ne
tabloda ne ekranda vardır.

### 2.4 MÜHÜRSÜZ BASAMAKLAR — bir eksik listesi değil, kafesin kendisi

| acquisition | niye mühür yok | ekranda ne olur |
|---|---|---|
| `UNKNOWN` | göçte köken kayıtlı değildi; hepsine iz yazmak kanıt UYDURMAK olurdu | **sessiz** — satırda mühür yok, sahnede ORIGIN hücresi doğmaz, rafa düşmez |
| `PURCHASED_CASH` | gerçek parayla geldi; para bir kanıt değildir | sessiz (nötr kapsül / mühürsüz satır) |
| `PURCHASED_GOLD` | Gold da bir ödeme yoludur | sessiz |
| `GRANT_SUB` | ödenen bir hak, kazanılan bir iz değil ("Abonelik" etiketi gelir, rozet BASMAZ) | sessiz |

**Boş hâl dürüsttür, sessizdir, aşağılamaz:** gri mühür · üstü çizili mühür ·
"UNSEALED" rozeti · teselli cümlesi YOK (`koken_muhru_guard` YASA-3;
`unvan_muhru_guard` Y5: VoiceOver bile mühürsüz hâle "mühürsüz" demez, çıplak
unvanı okur). Nötr nüfus yalnız rafta TOPLU sayılır:
`sicil.neutral.count` "%d held" · `sicil.neutral.rule` "Held, not earned."

### 2.5 Oyuncuya görünen metinler — EN / TR paritesi

| anahtar | EN | TR | dosya |
|---|---|---|---|
| `koken.gate.hint.drop` | Opens LFA | LFA'yı açar | `Localizable.strings` (VoiceOver ipucu) |
| `koken.gate.hint.rank` | Opens the leaderboard | Liderlik tablosunu açar | " |
| `koken.gate.hint.none` | No destination — this gate is behind you | Gidilecek yer yok — bu kapı artık arkanda | " |
| `sicil.title` | PROOF SHELF | KAZANIM SİCİLİ | `Sicil.strings` (29 anahtar, EN↔TR küme eşit; `kazanim_sicili_guard` Y6) |
| `sicil.line.*` → hat adları | tablo bugün THE CHAIN / THE THRESHOLD / THE OPENING; model artık `sicil.line.drop/rank/event` istiyor = LFA DROP / LEADERBOARD / EVENT (`KokenKanali.ad` aynası) | ZİNCİR / EŞİK / AÇILIŞ → hedef: LFA DÜŞÜŞÜ / SIRALAMA / ETKİNLİK | `Sicil.strings` — **geçiş yarım** (eşzamanlı oturum, §8); "EŞİK" doktrin sözcüğü olduğu için düşürülüyor |
| `sicil.rule.chain` → `sicil.rule.drop` | Completed chains drop it. The longer the chain, the sooner the fall. | Tamamlanan zincirler düşürür. Zincir uzadıkça düşüş erken gelir. | " (kural cümleleri değişmiyor, anahtar adı değişiyor) |
| `sicil.rule.threshold` → `sicil.rule.rank` | Cross the board's slice; the next day writes the line. | Tablonun dilimine gir; satırı ertesi gün yazar. | " |
| `sicil.rule.opening` → `sicil.rule.event` | Ten thousand seats. Written at the door, once. | On bin koltuk. Kapıda, bir kez yazılır. | " |
| `sicil.empty.title` · `sicil.empty.opening.title` | NOTHING EARNED YET · THE DOOR IS BEHIND YOU | HENÜZ HİÇ KAZANILMADI · KAPI ARKANDA KALDI | " |
| `sicil.detail.noLabel` | This line predates the record. | Bu satır sicilden eskidir. | " |

Band gövdeleri (LFA DROP · LEADERBOARD · EVENT · ORIGIN) **EN-mono doktrin
şerididir** (OWNED · LEVEL · FORGED ile aynı şerit); TR sözcükleri hazır
(LFA DÜŞÜŞÜ · SIRALAMA · ETKİNLİK · KÖKEN) ve band bütünüyle anahtarlandığı gün
birlikte girer — yarısı anahtarlı yarısı ham bir şerit karışık-dilli tek panel
üretir (`KokenKanali.ad` yorumu, PK-gorsel-30 dersi). Bilinçli erteleme, §7'de.

### 2.6 KAZANIM EĞRİSİ — koddan hesaplandı, uydurulmadı

- **GÜN 0 — kayıt anı, 3 kalem.** İlk 10.000 kalıcı hesap: `FIRE_MASTER` ·
  `KEYBOARD` · `REFINE_MASTER` üçüne birden `EARNED_EVENT`, KEYBOARD takılı gelir.
  Launch kohortu mührü ilk oturumda görür, etiket hazır iner. ⚠ Kontenjan
  dolduğunda gün-0 kapısı KAPANIR (prod'da kalan slot buradan ölçülemez —
  `statistics.public.route.ts` sayıyor, prod DB'ye dokunulmadı). Misafirde gün-0
  yok; musluk bağlanma anında açılır.
- **İLK 00:00 UTC** (oyunun 1. gününün kapanışı): günlük tahtada ilk 100'e giren
  her insan oyuncuya `EARNED_RANK`. Erken kohortta tahtaya yazan insan sayısı
  100'ün altındayken "bir kez oynayan herkes" dilime girer; kaç kişi olduğu prod
  sayısıdır.
- **DÜŞÜŞ — mekanizma tek roll, kümülatif eşik** (`lfa.waterfall.ts`):
  `rate_i = min(base_i × (1 + combo × 0,0001), 100)` yüzde; `roll = random × 100`;
  eşikler yukarıdan aşağı toplanır, ilk geçen kazanır ⇒ **P(herhangi düşüş) =
  Σ rate_i** (100'e dayanana kadar). Σ base = 0,00009 + 0,0009 + 0,0099 + 0,0999
  + 1,00 = **%1,11079** (`lfa.config.ts`; yanındaki `// 100%` yorumu yanlış, DURUM.md
  "drop oranı 100 kat şişikti" kalemi).

  | combo | çarpan | P(düşüş) / Omegatsu | beklenen ilk düşüş |
  |---|---|---|---|
  | 0 | ×1 | %1,11 | ≈ 90 Omegatsu |
  | 10.000 | ×2 | %2,22 | ≈ 45 |
  | 100.000 | ×11 | %12,2 | ≈ 8 |
  | 440.200 | ×45 | %50,0 | 2 |
  | **≈ 890.300** | ×90 | **%100 — GARANTİ** | 1 |

  ⚠ İki sayı dolaşıyordu: görev metni "≈990.000'de Basic tek başına %100" diyor,
  `KokenKapisi.swift` "c ≥ 890.300'de %100" diyor. İkisi de doğru hesap, farklı
  soru: kümülatif eşikte TOPLAM 890.260'ta 100'e ulaşır ve düşüş orada garanti
  olur; Basic'in TEK BAŞINA tavana çarpması (990.000) artık sonucu değiştirmez.
  **Kanonik eşik: ≈ 890.300.** Koşu başına tipik combo dağılımı koddan ölçülemez
  ([[feedback_siklik_olcumdur]]) — "kaçıncı gün" iddiası bu yüzden drop'a değil,
  sayısı kayıtlı iki kanala dayanır. Drop, kapıyı gün-0'da açan değil, combo
  büyüdükçe kapıyı **kalıcı** tutan kanaldır.
- **İLK YALDIZ** (rafın ikinci ekseni, mühürden ayrı): 25. zincir, kimlik parçası
  TAKILIYKEN (`identity-mastery.service.ts` `GILD_THRESHOLD = 25`).

### 2.7 İKİ LORE KÜMESİ — sadeleştirme kalemi (rapor, düzeltme değil)

Sunucu `src/features/user/item/kazanim-muhru.ts` aynı üç kanal için AYRI bir
lore seti taşıyor (`FIRST TEN THOUSAND` · `THE LOOP ANSWERED` · `ONE OF A HUNDRED`
+ `MUHUR_BOS_HAL` "No record of how this arrived. We do not invent proof.") ve bu
modülü **kendi testi dışında hiçbir şey import etmiyor** (`grep` 0 tüketen, bu tur
ölçüldü). Oyuncunun gördüğü ve build 362'de gemiye binen küme iOS'takidir
(§2.2–2.3). **Kanonik = iOS.** Aynı içeriğin iki kaynağı bir gün ayrışır; ya
sunucu kümesi tüketilir (rota + iOS okur) ya da budanır. Sunucu kalemi, burada
dokunulmadı (bu oturumun klasörü iOS).

---

## 3 · HAREKET — 🅿 karar: **YOK**; aday efekt **PARK-OLCUM**

**Mühür bir DURUM işaretidir, bir OLAY değil.** Satır listenin kendi varışıyla
gelir, mühür onunla gelir. Bu bir eksiklik değil bir karardır ve üç ayrı dosya
aynı kararı yazıyor (`UnvanMuhru` · `KokenMuhru` · `KokenKapisi`).

| kalem | hâl |
|---|---|
| **RDLMotion yolu** | Kurulan travel animasyonu yok ⇒ ayrı `honest` kapısına ihtiyaç yok. Aday efekt tasarlandı: **tek atışlık 220 ms opaklık varışı**, `RDLMotion.honest(RDLMotion.reveal, travel: false)` üzerinden (yol almayan sınıf — Reduce Motion'ın KISALTMADIĞI sınıf; HIG ayrımı). Doğrudan `withAnimation(.easeInOut(duration: N))` **yazılmadı**; nöbet Y6/YASA-8 kaçağı kırmızıya çeker (MU7 kanıtı). |
| **Kare bütçesi (ms)** | **Verilemedi — ve bugün iki katı verilemez.** (1) Efekt bir `LazyVStack`/liste hücresinde doğar; hücre geri dönüşümünde her yeniden kullanımda bir opaklık interpolasyonu = kare başına ölçülmemiş iş. (2) Taban BUGÜN alındı ve **KIRMIZI**: `karne/perf-taban-2026-08-22/OLCUM.md` build 360 Release, prod `perf_sample` 69 örnek → **min fps 107 (kapı ≥110 ✗) · hitch 30 sn ORT 14,5 ms/s (kapı ≤5 ✗)**. Kırmızı tabana maliyet eklenmez; bütçe 8,33 ms zaten aşılıyor. |
| **Reduce Motion hâli** | Boşluk DEĞİL: aynı mühür, aynı yerde, hareketsiz. Mühür bir hareketle değil bir VARLIKLA konuşur — glif + altın (renk körü / gri ekran görüntüsünde şekil kaybolmaz). |
| **Yaşam döngüsü** | `repeatForever` YOK · `TimelineView` YOK · `Canvas` YOK · gölge yığını YOK ⇒ `onDisappear` borcu yok, `disablesAnimations` borcu yok. Nöbet: `unvan_muhru_guard` Y6 (`repeatForever` girerse `onDisappear` zorunlu) · `koken_muhru_guard` YASA-8. |
| **Üç duyu (ses + dokunuş)** | Ana planın D kalemi ("mühür varışına sfx + haptik") **çürütüldü** (`uc_duyu_guard.py` başlığı): olay `LFAOmegatsuResultHost`ta yaşıyor ve orada 12 ses + 21 haptik var; liste hücresine `onAppear` sesi her kaydırmada çalar — *izole ses = gürültü*. Mühre ses KONMAZ; kutlama grameri kanonda kalır (PnLCelebrationOverlay DNA, achievement host). Bu turun çakışma listesi kutlama tetiklerini zaten yasaklıyor. |
| **Park açma reçetesi** | 100 satırlık tahtada Instruments → Animation Hitches; kaydırma sırasında hitch oranı + commit süresi efektli/efektsiz. Fark ana iş parçacığında ≤ 0,2 ms **ve taban yeşil** ise efekt eklenir; değilse KALICI PARK. |

---

## 4 · UX

| yüzey | ne görünür | dokunuş | boş / nötr hâl |
|---|---|---|---|
| **Tahta satırı** (`RankUserScore` → `UnvanMuhruKapsulu`) | KAZANILMIŞ: altın kapsül + `checkmark.seal.fill` + unvan · NÖTR: `Color.clear` dolgu, `brandMuted.55` çizgi, glif YOK | 0 — satırda okunur; kapsül bir MARK, kontrol değil (jest yok; 44pt satıra ait) | mühürsüz kapsül yalnız unvanı söyler; VoiceOver: "STORMBORN, PROVEN" / "STORMBORN" |
| **Envanter satırı** (`InventoryPageItem` → `KokenMuhru`) | kanal glifi hairline altın kapsülde; aynı adın +11'i ile +0'ı komşu satırlarda (`@@unique([userId,itemId,level])` + `level` sıralaması) | 0 — bakılır, dokunulmaz (iç içe düğme YOK; satır zaten `Button`) | mühür HİÇ çizilmez; `HStack` boşluğu da doğmaz (`KokenMuhru.gorunur` çağrı yerinde sorulur) |
| **Sahne ORIGIN hücresi** (`ItemStageView` band → `KokenHucresi`) | ORIGIN · LFA DROP · ANCIENT · "IT FELL WHEN THE CHAIN CLOSED." · chevron | 1 — hücre `Button`, `LFAPressStyle`, `.isButton` + `accessibilityHint` (EN/TR); `.frame(minHeight: 44)` **normalize edilmez** (YASA-8); perde kapanır, 0,3 s sonra rota | hücre doğmaz (10pt sessiz delik de kalmaz — band da `gorunur` sorar); `EARNED_EVENT`te chevron yok, düğme değil ("kapı arkanda") |
| **Kanıt rafı** (Profil → `KazanimSiciliView`) | üç kaide — kanalın TEK adıyla (LFA DROP · LEADERBOARD · EVENT; `SicilHatti.kanal` → `KokenKanali.ad` aynası, geçiş §2.1), her satır kanıt + kanal + tarih; satıra dokun → `SicilDetaySheet` (PROOF · CHANNEL · WRITTEN) | 2 (Profil → raf) · +1 satır detayı | boş kaide KURAL SATIRINI yine yazar ("Cross the board's slice…"), çıkış kapısı: OPEN LASER FOCUS AGAIN / SEE THE BOARD; EVENT kaidesi boşsa "THE DOOR IS BEHIND YOU" — "yakında" YALANI yok |

**Token sözlüğü — kazanılan ≠ satın alınan, somut:**

| rol | KAZANILMIŞ | NÖTR |
|---|---|---|
| dolgu / aksan | `Color.brandGold` (`FFD700`, `altin_yasasi_guard` allow'unda kazanım rengi) | `Color.clear` |
| mürekkep | `Color.inkOnAccent` | `Color.brandMuted` |
| çizgi | yok (0 pt) | `Color.brandMuted.opacity(0.55)`, 1 pt |
| şekil | `checkmark.seal.fill` (tahta) · kanal glifi (envanter) | glif YOK |
| ses / haptik | yok (durum işareti) | yok |

Erişilebilirlik: mühür DEKORATİF DEĞİL, sesli okumaya katılır
(`accessibilityLabel`); yalnız gerçekten dokunulan hücre DÜĞME der. Sahte
aciliyet: geri sayım / "son şans" iki dil tablosunda 0 (`kazanim_sicili_guard` Y4).

---

## 5 · NÖBET — dört nöbet, yasaları adıyla

| nöbet | koruduğu yüzey | yasalar |
|---|---|---|
| `tools/numbers/unvan_muhru_guard.py` | tahta kapsülü | **Y1** iki dil ayrıdır (`notr*` altın taşıyamaz, dosyada `brandGold` TAM 1) · **Y2** koşulsuz altın yok + `kazanilmis:` sabit olamaz · **Y3** kafesler karışmaz (`origin`/`PURCHASE`/`"EARNED"` 0) · **Y4** mühür satılmaz (ödeme sözlüğü 0) · **Y5** sessizlik paritesi (VoiceOver else dalı çıplak unvan) · **Y6** ölçülmemiş maliyet yok (`RDLMotion`'sız hareket 0; `repeatForever` ⇒ `onDisappear`) · **Y7** kanalsız içerik yok (model çözer · liste geçer · bileşen çağrılır) |
| `tools/numbers/koken_muhru_guard.py` | envanter satırı | YASA-1 kanalsız mühür yok (canlı yazar diskte + ham değer yorumsuz gövdede + yazma işareti) · YASA-2 kafes tek yerde · YASA-3 satın alınan aşağılanmaz · YASA-4 ölü mühür yok · YASA-5 iç içe düğme yok · YASA-6 sessiz delik yok · YASA-7 aile çapası canlı (`AILE-CAPA:` iddiaları sunucuda açılır) · YASA-8 hareket borcu yok |
| `tools/numbers/koken_kapisi_guard.py` | sahne ORIGIN hücresi | YASA-1 kanalsız içerik yok · YASA-2 kafes tek yerde · YASA-3 satın alınan sessiz (mağaza rotası 0) · YASA-4 kapalı kapıya rota yok · YASA-5 ölü hücre yok · YASA-6 serbest metin kapı açmaz · YASA-7 decode olmadan içerik yok (`var … = nil`) · YASA-8 44 normalize edilmez |
| `tools/numbers/kazanim_sicili_guard.py` | kanıt rafı | Y0 aday kümesi diskten · Y1 kanalsız içerik yok (import edilen yazar) · Y2 kazanılan ≠ satın alınan (iki gövde) · Y3 etiketi sunucu yazar (canlı sözlük 5 cümle) · Y4 sahte aciliyet yok · Y5 hareket RDL'den geçer · Y6 EN yedek aynası |

İki bariz nöbetin adresi: **"kanalsız içerik yok"** = unvan Y7 · koken_muhru
YASA-1 · koken_kapisi YASA-1 · sicil Y1 (dördü de yazar dosyasını DİSKTE açar).
**"kazanılan ≠ satın alınan görsel dili"** = unvan Y1/Y2 · koken_muhru YASA-3 ·
sicil Y2 · depo geneli `altin_yasasi_guard`.
Hepsi `tools/nobetler.sh` ile diskten keşfedilir; koşucular (`*_mutasyon.py`)
keşif desenini bilerek taşımaz.

---

## 6 · MUTASYON KARNESİ — her mutasyon KENDİ yasasını kırdı, kontrol yeşil kaldı

### 6.1 Tahta yarısı — **bu tur** · `tools/numbers/unvan_muhru_mutasyon.py` → `reports/unvan-muhru-mutasyon-2026-09-10.txt`

Yöntem: geçici KOPYA (canlı ağaca dokunulmadı — başka bir oturum aynı anda
commit atıyor; `finally` öldürülen süreçte koşmaz, kopyada geri koyacak şey yok),
her satır ANINDA diske, her Swift mutasyonu `xcrun swiftc -parse`; **kırmızı
yetmez, DOĞRU yasadan kırmızı** (yanan `✕ Yn` etiketleri beklenen/izinli kümeyle
karşılaştırılır). M0 canlı ✅ · M0 kopya ✅ · kapanış M0 ✅.

| # | mutasyon | kırdığı | parse | sonuç |
|---|---|---|---|---|
| MU1 | `notrDolgu = Color.clear` → `Color.brandGold` | Y1 | ✓ | 🔴 Y1 ✅ |
| MU2 | koşulsuz altın kapsül geri gelir (eski hâl, `Capsule().fill(Color.brandGold)`) | Y2 (+Y7 aynı kök) | ✓ | 🔴 Y2·Y7 ✅ |
| MU3 | `kazanilmis: identityTitleEarned` → `kazanilmis: true` | Y2 | ✓ | 🔴 Y2 ✅ |
| MU4 | çağrı yeri `EmptyView()` — bileşen ölü içerik | Y7 (+Y2 aynı kök) | ✓ | 🔴 Y2·Y7 ✅ |
| MU5 | mühür dosyasına `let origin: String? = nil` | Y3 | ✓ | 🔴 Y3 ✅ |
| MU6 | VoiceOver else dalı `"\(unvan), unsealed"` | Y5 | ✓ | 🔴 Y5 ✅ |
| MU7 | `.animation(.easeInOut(duration: 0.3), value:)` RDLMotion'sız | Y6 | ✓ | 🔴 Y6 ✅ |
| MU8 | liste `identityTitleEarned:` satırını düşürür | Y7 | ✓ | 🔴 Y7 ✅ |
| MK1 | KONTROL: glif literal'i `checkmark.seal.fill` → `checkmark.seal` | — | ✓ | 🟢 KALDI ✅ |
| MK2 | KONTROL: YORUM eski altın kapsülü anlatır (yorum kodu taklit eder) | — | ✓ | 🟢 KALDI ✅ |

`LeaderBoardData.identityTitleEarned`ı SİLEN mutasyon bilerek listede yok:
parse geçer, build kırılır (`LeaderBoardListView` alanı okur) — derlenmeyen
mutasyon kanıt değildir.

### 6.2 Kardeş yarılar — diskte, bu tur okundu

| yüzey | koşucu | karne | sonuç |
|---|---|---|---|
| envanter satırı | `tools/numbers/koken_muhru_mutasyon.py` | `reports/koken-muhru-mutasyon-2026-09-10/karne.txt` | MB1–MB6 🔴 kendi yasasından · KONTROL 🟢 · M0 geri koyma sonrası ✅ |
| sahne hücresi | `reports/koken_kapisi_mutasyon.py` (kopya yöntemi) | `reports/koken-kapisi-mutasyon-2026-09-10.txt` | MB1–MB8 🔴 · KONTROL 🟢 |
| kanıt rafı | `tools/numbers/kazanim_sicili_mutasyon.py` | `reports/kazanim-sicili-mutasyon-2026-09-10/karne.txt` | M1–M6 🔴 `derlendi=True tek-yasa=True` · KONTROL 🟢 |

---

## 7 · KALAN — gizlenmiyor

| # | kalem | niye burada bitmedi | yol |
|---|---|---|---|
| a | **İkiz ekran** — `NewComponents/Common/IdentityTitleNameplate.swift` oyuncunun KENDİ unvanını basar; oradaki `earned` "5/5 set TAM" demek, "kazanıldı" değil → Gold'la toplanmış set orada BUGÜN de altın plaka alır (`unvan_muhru_guard` kapsam notu) | Tek çok-noktalı kapı `IdentitySet.refreshSetCompleteBridge` bir **kutlama host'u**; kutlama tetikleri bu turun ÇAKIŞMA listesinde | plakaya `identityTitleEarned` (sunucu 5/5 `EARNED_*`) taşınır; kendi satırı için `/leaderboard` gövdesi zaten alanı veriyor. Ayrı tur, çakışma kalkınca. |
| b | **Sunucu deliği** — `refinement.service.ts:555` hedef seviyede stack VARSA yalnız `quantity +1`; `kazanimIziniYukselt` dosyada 0 çağrı (bu tur `grep` ile doğrulandı) → kazanılmış parça satın alınmış stack'in üstüne dövülürse iz YUKARI ÇIKMAZ | sunucu kalemi; oturum klasörü iOS; Reforge ekonomisi ayrı hatta | `create` dalı gibi `update` dalı da `kazanimIziniYukselt(tx, destStack.id, targetItem.acquisition, targetItem.sourceLabel)` çağırır; test: `regalia-provenance` ailesine "dövme iz yükseltir" |
| c | **Sunucu içerik modülü tüketilmiyor** — `kazanim-muhru.ts` (§2.7) | var olmak ≠ anlamlı olmak | ya rota + iOS okur, ya budanır — tek lore kümesi |
| d | **Cihaz karesi YOK** — dört yüzeyin hiçbirinin telefon karesi yok; İNMİŞ damgası kare ister (HUKUM-DEFTERI YASAK-9) | ritüel adımı Reader-el (`device-deploy.sh` → "telefona attım, bak") | build 362 telefonda; LeaderBoard'da bir mühürlü satır + Envanter'de komşu iki seviye + Sahne ORIGIN + Raf kareleri `karne/f21/` altına |
| e | **Band TR paritesi** ertelenmiş (bilinçli, §2.5) | band bütünüyle anahtarlanmadan yarım çeviri karışık panel üretir | band anahtarlanınca `KokenKanali.ad` → `AppLocale.t` |
| f | **Tahta satırında kaynak etiketi yok** — görev metni "brandGold mühür + kaynak etiketi" istiyordu; sunucu satıra yalnız `identityTitleEarned` (bool) gönderiyor, cümle yok | etiket uydurulmaz; "Sezon 3 · Rütbe 12" cümlesinin canlı yazarı yok | etiket envanter/sahne/rafta var; tahtada istenirse sunucu satıra `sourceLabel` da koyar (leaderboard.service `unvanHesapla` çıktısı genişler) |

---

## 8 · ⚠ AYNI TURDA ÇAKIŞMA — rapor

Tur başında ağaç temizdi. Tur boyunca **iki dalga** başka oturumlardan geldi:
1. On dosya (`SideMenuView` · `ScoreHeading` · `MainFlowRouter` · `FunnelTelemetry`
   · `AuthOptions` · `GuestEntryView` · `Profile.swift` · `NewTerminalView` ·
   `MainTabView` · `esik_atmosferi_taban.txt`; yeni `ZoomGecisi.swift`) — tur
   bitmeden o oturum tarafından **commit'lendi**; `Profile.swift`teki değişiklik
   rafın girişine değmiyordu.
2. Kardeş F21 parçaları **hâlâ uçuşta**: `Model/KazanimIzi.swift` (raf hat adları
   `KokenKanali`ye aynalanıyor — §2.1) · `Localization/en.lproj/Sicil.strings` ·
   `Localizable.strings` (EN/TR) · `IdentityAppearanceSlot` · `IdentityLadderRail`
   · `LFAItemEquipSection` · `WornStateRail` · `DojoHomeView` · `UserViewModel` ·
   `set-merdiveni-strings.*` · `c14_baseline.txt`; yeni `Components/Kanit/` ·
   `Kanit.strings` · `kul-rafi/` · `AnteroomShortlist.swift` · `gorunum_slotu_probe*`
   · `kul_rafi_icerik_guard.py`. **Geçici tutarsızlık gözlendi ve dokunulmadı:**
   `KazanimIzi.adKey` yeni anahtarları (`sicil.line.drop/rank/event`) döndürürken
   `SicilMetin.enYedek` ve `Sicil.strings` eski anahtarları taşıyor; nöbet de
   henüz eski case adlarını (`.zincir` · `.esik` · `.acilis`) arıyor — o oturum
   bitirmeden `kazanim_sicili_guard` bu yüzden 🔴 (tur sonu ölçümü: Y1 ×3
   "kanalsız hat" — `.zincir` · `.esik` · `.acilis`; bu bir içerik ihlali değil,
   yarım kalmış bir yeniden adlandırmanın nöbete henüz taşınmamış olmasıdır). Bu parçanın üç nöbeti
   (`unvan` · `koken_muhru` · `koken_kapisi`) aynı anda ✅ — `koken_muhru_guard`
   `SicilHatti`yi sembolle (`var iz` / `var kanalKaynagi` / `var glif`) okuduğu
   için case adı değişiminden etkilenmedi.
Hiçbirine dokunulmadı. Bu turun dokunduğu dosyalar:
`tools/numbers/unvan_muhru_mutasyon.py` (YENİ) ·
`reports/unvan-muhru-mutasyon-2026-09-10.txt` (YENİ) ·
`ContentPacks/kazanim-muhru-content-pack.md` (YENİ, bu dosya) ·
`tools/numbers/unvan_muhru_guard.py` (yalnız başlık: "/tmp" kanıt işareti →
gerçek karne yolu; kural değişmedi, M0 yeşil). Commit atılmadı (ana oturum atar).
