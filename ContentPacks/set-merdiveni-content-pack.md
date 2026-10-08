# SET MERDİVENİ — içerik paketi (2026-09-10 · indeks 21.6)

> **Tez:** Set tamamlama bir ANAHTAR değil bir MERDİVENDİR. Koleksiyonun her
> kademesi kendi kilidini açar ve bir sonraki kilit, **şartıyla birlikte
> görünür** durur. Tek bir 5/5 ödülü, ilk dört parçayı anlamsız kılar.
>
> **Kazanım kanalı:** LFA düşüşü (tiered drop). Tek kanal, canlı, bayrak yok.
>
> ⚠ **2026-10-08 · birlesim-6 tur 13 — bu satır ve §0 eğrisi, §1.3 `channel` /
> `empty` / `effect.named` satırları TARİHLİ KAYITTIR, geçerli değildir.** Kanal
> LFA düşüşü DEĞİL, tablo kapanışıdır (RANK_SLICE; düşüş havuzu relikleri
> `NOT: RELIK_DISLAMA` ile dışlar). Kanonik metin, kanal çapaları ve gün
> cinsinden eğri tek kaynakta: Server `src/content/set-merdiveni/set-merdiveni.icerik.ts`
> (`METINLER` · `SEVK_BORCU`); sevk reçetesi `ContentPacks/set-merdiveni/rank-slice/SEVK-NOTU.md`.
> Tablo burada ikinci kez yazılmaz (çift kaynak); nöbet Y14/Y15 canlıyı Server'a çiviler.
> **Satış:** yok. Hiçbir basamak bir SKU'ya, pakete, jetona ya da
> hızlandırıcıya bağlı değildir ve nöbet (Y6) bunu kapıda tutar.
>
> **2. TUR (2026-09-10 akşamı):** 1. tur kod + nöbet + mutasyonu sevk etmişti
> (TestFlight 347/362) ama üç çürütme merceği bütçe yüzünden koşmamıştı
> (commit `37205a26` bunu açıkça yazar). Bu tur o mercekler koştu ve üç
> kusur çıktı — hepsi bu kalemin kendi sınırında, hepsi kapandı: **§8**.

---

## 0 · Neyi ölçtüm, neye dayanarak

| İddia | Kanıt (sembol çapası — satır numarası DEĞİL) |
|---|---|
| Kanal canlı | `src/features/lfa/lfa.drop.ts` → `resolveTieredDrop`; havuz `status:'ACTIVE', consumable:false`, `itemCode notIn BASIC_CONSUMABLE_CODES` |
| Parçalar havuzun içinde | `scripts/seed-bushido-line.ts` item upsert'ünde `status:'ACTIVE'` + `consumable:false` açıkça yazılı |
| Rozet hakkı sahici | düşen satır `origin:'EARNED', acquisition:'EARNED_DROP'`; `kazanim.ts:kazanilmisMi → startsWith('EARNED_')` |
| Bayrak yok | `feature-flag.service.ts` içinde IDENTITY_SET/DROP bayrağı yok (yalnız `IDENTITY_CLAIM_ENABLED` var — o isim töreni, alakasız) |
| Kozmetik kilidi | `SetCompletionHost.swift:IdentitySet.kozmetikParcaMi` cevabı `allCases`in `codes`undan **türetiyor**; 15 kodun hiçbirinde stat/effect config'i yok |
| 5/5 mührü | `SetCompletionHost.isComplete(in:)` + `REJECTED-BY-DESIGN` literali — `tools/numbers/muhur_sozlugu_guard.py` ölçüyor, **değiştirilmedi** |
| 3/5 eşiği TEK kaynak (2. tur) | `KimlikBasamagi.esik` `.durus` → `IdentityAppearanceSlot.acikEsik` (komşu slotun `static let acikEsik = 3`); iki literal aynı ekranda yaşamaz — Y12 |
| Basamak vaatleri MEKANİZMA (2. tur) | `DojoHomeView.hatlarSeridi` → `cevap` (≥2/5 hattın adı accent) · `durus` (≥3/5 `Text(verbatim: set.doctrineLine)`) — Y10/Y11 |
| Perf tabanı (2. tur) | `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min 107 fps · hitch 14,5 ms/s — **KIRMIZI**, efekt park adresi BLOK B |

### Kazanım eğrisi (combo cinsinden — takvim cinsinden DEĞİL)

Kupon toplayıcı (N≈38 havuz, belirli 5 parça) × tiered düşüş sıklığı
(`lfa.waterfall.ts` + `BASE_DROP_RATES`, tiered taban %0,11079; çarpan
`1 + combo×0,0001`):

| basamak | gereken tiered düşüş | 1M combo'da Omegatsu | 10M combo'da |
|---|---|---|---|
| 1/5 | 7,6 | ~68 | ~8 |
| **2/5** | **17,1** | **~152** | **~17** |
| **3/5** | **29,8** | **~265** | **~30** |
| 4/5 | 48,8 | ~434 | ~49 |
| **5/5** | **86,8** | **~772** | **~87** |

Düşük combo'da (10k) 2/5 bile ~7.700 Omegatsu ister. **Duvar sahici ve duvarı
zaman değil ODAK aşıyor** — bu, [[user_zorluk_gece_bekcisi]] ile birebir:
zorluk hem "doğru yoldasın" sinyali hem kazanılanı koruyan duvardır.

> **Bugünkü kusur, tek cümleyle:** oyuncunun ilk ~150 Omegatsu'su hiçbir şey
> AÇMIYOR. Merdiven o görünmez emeği basamağa çevirir.

---

## 1 · İÇERİK (EN kanonik · TR pariteli)

### 1.1 Merdivenin mantrası — [K], ÇEVRİLMEZ

> **"A ladder is not a door. Every rung is a room you already earned. — The Reader"**

`IdentityLadder.mantra` içinde `Text(verbatim:)` ile yaşar. `doctrineLine` ve
MantraVault ile aynı sınıf (F3.1): imzalı doktrin satırı çevrilmez.

### 1.2 Üç basamak

| # | Eşik | Ad (EN) | Ad (TR) | NE AÇAR | Renk |
|---|---|---|---|---|---|
| ① | 2/5 | THE LINE ANSWERS | HAT CEVAP VERİR | Hattın **adı** odada kendi rengini alır; parçayı bir slota takmış olman gerekmez — mekanizma `hatlarSeridi` → `cevap` (2. tur) | hat accent'i |
| ② | 3/5 | THE LINE STANDS | HAT AYAKTA DURUR | Hâl **kuşanılabilir** olur (`IdentityAppearanceSlot`, komşu hattın canlı slotu; eşik oradan türer) **VE** oda hattın **kendi cümlesini** ([K] doktrin satırı) tutar — sen yokken de; mekanizma `hatlarSeridi` → `durus` (2. tur) | hat accent'i |
| ③ | 5/5 | THE LINE IS NAMED | HAT ADINI ALIR | Unvan + **brandGold** + kabul töreni (zaten canlı: `SetCompletionHost`) | **brandGold** |

Kilitli basamak: **nötr gri** + şart cümlesi. Gizlenmez.

### 1.3 Dizeler (11 anahtar · kanonik kaynak `ContentPacks/set-merdiveni-strings.*.strings`)

| anahtar | EN | TR |
|---|---|---|
| `identity.ladder.header` | WHAT OPENS | NE AÇILIR |
| `identity.ladder.rung.answers` | THE LINE ANSWERS | HAT CEVAP VERİR |
| `identity.ladder.rung.stands` | THE LINE STANDS | HAT AYAKTA DURUR |
| `identity.ladder.rung.named` | THE LINE IS NAMED | HAT ADINI ALIR |
| `identity.ladder.effect.answers` | Its colour is yours in this room — carried into the game or not. | Rengi bu odada senin — oyuna taşısan da taşımasan da. |
| `identity.ladder.effect.stands` | Its state can be worn from here on — and the room keeps the line's own sentence while you are away. | Hâli artık kuşanılabilir — ve oda hattın kendi cümlesini sen yokken de tutar. |
| `identity.ladder.effect.named` | The title is yours, in gold. Gold here is never bought. | Unvan senin, altın renginde. Buradaki altın satın alınmaz. |
| `identity.ladder.remain.one` | %1$d/%2$d · ONE MORE PIECE | %1$d/%2$d · BİR PARÇA KALDI |
| `identity.ladder.remain.many` | %1$d/%2$d · %3$d MORE PIECES | %1$d/%2$d · %3$d PARÇA KALDI |
| `identity.ladder.channel` | Pieces fall in LFA. The deeper the combo, the denser the fall. | Parçalar LFA'da düşer. Combo ne kadar derinse düşüş o kadar sık. |
| `identity.ladder.empty` | No piece of this line yet. The first step opens at two. Nothing here is sold, and nothing here runs out. | Bu hattan henüz parça yok. İlk basamak ikide açılır. Burada hiçbir şey satılmaz ve hiçbir şey tükenmez. |

**Ton kararı:** hiçbir dizede "merak etme / yakında / az kaldı" yok.
Sakinleştirme dili YASAK. Şart bir teselli değil bir **ölçüdür**: *"BİR PARÇA
KALDI"* mesafeyi söyler, acıyı yumuşatmaz.

**"Gold here is never bought"** cümlesi bilerek 5/5'te duruyor: brandGold'un
neden yalnız orada olduğunu oyuncuya **ödülün kendi satırında** söyler.

**"state" sözcüğü (2. tur):** komşu şeridin kanonik sözcüğü ("WEAR YOUR STATE",
`dojo.worn.*`). Aynı ekranda hâl için ikinci bir sözcük ("form", "mode")
kullanmak iki sözlük üretirdi; o yüzden rung ② aynı sözcüğü alır. Nöbet Y6
bunu ilk koşuda GÜÇ vaadi sandı (`state` ⊃ `stat`, alt-dize) — nöbetin kendi
gürültüsüydü, sözcük sınırıyla kapandı (§5).

### 1.4 Hat başına lore — YENİ İSİM ÜRETİLMEDİ, bilerek

Her hattın kendi cümlesi zaten kanon (`IdentitySet.doctrineLine`) ve rung ②
tam olarak **onu** kalıcı kılar:

- **BUSHIDŌ** → *"Stillness is speed."* — merdiveni tırmanmak hızlanmak değil,
  aynı yerde durabilmektir. 3/5'te oda bunu senin yerine söylemeye başlar.
- **TEMPEST** → *"Don't measure the storm. Be the storm."* — sayacı izlemeyi
  bırakınca basamak gelir; [[user_sinav_cekme_doktrini]]'nin 6. kuralı
  ("SAYMA YOK") bu hatta harfiyen okunur.
- **TETSU** → *"It is going to hurt more."* — 772 Omegatsu bir bedel değil bir
  **mülkiyet kanıtıdır**; TETSU'nun merdiveni bunu en açık söyleyen olandır.

Üç hat için dokuz ayrı basamak adı ÜRETİLMEDİ. Sebep: basamağın şekli her
hatta aynıdır; farklı olan **sestir** ve o ses zaten diskte. Dokuz ad üretmek,
tek bir gerçeği üç kez yazmak olurdu.

---

## 2 · HAREKET — 🅿 **PARK-OLCUM**

**Sevk edilen hâlde tek bir animasyon yoktur ve bu bir eksiklik değil bir
karardır.**

### Tasarlanan efekt (park edildi)
Basamak dolduğunda 7pt'lik işaretin `opacity` + `scaleEffect` ile bir kez
oturması: `RDLMotion.akici(.reveal)` (0.22 s easeOut — repoda zaten yaşayan,
`PulseMark` varışıyla hizalı token). Tek atış, `repeatForever` yok, sürücü
yok, yerleşim oynatmaz.

### Niye yine de PARK
**(a) Kare bütçesi — veremiyorum.** 1. turda taban yoktu. 2. turda
(2026-09-10 akşamı) taban **var ve KIRMIZI**: `karne/perf-taban-2026-08-22/
OLCUM.md` → build 360 · iPhone Air · Release · uzun oturum 69 örnek ·
min **107 fps** (kapı ≥110 ✗) · hitch **14,5 ms/s** (kapı ≤5 ✗). Belge park
efektlerini **BLOK B**'ye bağlıyor: yalnız "önce/sonra" cihaz örnekleriyle
iner ve önce BLOK A (piksel değiştirmeyen performans işi — `MainTabView`
kökü dört ViewModel'i gözlüyor) gelir. Cihaz Reader'da; bu oturum "sonra"
örneğini üretemez. Cihazda koşulmadan "ana iş parçacığında kaç ms" sorusunun
cevabı bir tahmindir. *Ölçemediğin bir maliyeti "muhtemelen ucuz" diye eklemek
bu deponun yasak listesindedir* — ve bu depo bugün üç ayrı kalemde aynı kararı
verdi.

Verebildiğim tek dürüst şey **maliyet SINIFI**:
`tools/perf/offscreen_baseline.txt` sözlüğüne göre şerit hiçbir kovaya
girmiyor — gölge yok · blur/material yok · gradyan yok · `GeometryReader` yok ·
`Canvas`/`TimelineView` yok · parçacık yok. Çizilen şey üç `Circle` (7pt) ve
düz metindir. **Sınıf ucuz görünüyor; sayı yok. Sayı olmadan efekt girmez.**

**(b) Reduce Motion hâli = BUGÜNKÜ SEVKİYAT HÂLİ.** Basamak dolduğunda snap
eder. Yani "kapalıyken ne görünür?" sorusunun cevabı boşluk değil, **şu an
canlı olan dürüst hâldir**. Ölçüm indiğinde yalnız *hareketli* hâl eklenir.

**(c) Yaşam döngüsü.** `repeatForever` yok ⇒ durdurulacak ömür yok ⇒
`onDisappear` gerekmez. Efekt indiğinde de tek atış kalır (yasa Y7 bunu
güncelleme anında zorlar).

**(d) Nöbet bu borcu koruyor.** `Y7 · ÖLÇÜLMEMİŞ HAREKET GİRMEZ`: dosyada
`ÖLÇÜM BORCU` literali varken herhangi bir animasyon sembolü (`withAnimation`,
`.animation(`, `repeatForever`, `RDLMotion`, `Animation.`) belirirse nöbet
kırmızıya döner. Ham `withAnimation(.easeInOut…)` kaçağı ise **koşulsuz**
yasak (Reduce Motion kapısını atlar).

### Kutlama grameri
Yeni kutlama ÜRETİLMEDİ. 5/5 töreni zaten `SetCompletionHost` içinde ve
exclusion gate'lerine bağlı. İzole ses konmadı, achievement host'a ikinci bir
kanal açılmadı. **Merdiven mührün ETRAFINA kuruldu, İÇİNE değil.**

---

## 3 · UX

| soru | cevap |
|---|---|
| Hangi yüzey | `DojoHomeView` → `hatlarSeridi`; üç hattın **her birinin** satırının altında |
| Kaç dokunuş | **0** — merdiven zaten açık ekranda. Dōjō'ya varış yolu değişmedi |
| Boş durum | 0 parçada: *"Bu hattan henüz parça yok. İlk basamak ikide açılır. Burada hiçbir şey satılmaz ve hiçbir şey tükenmez."* + kanal cümlesi + üç kilitli basamak şartıyla |
| Kuşanmamış oyuncu | Üç hat da çizilir (B0 fakirleşmez — doğrulanmış hesapların %92'si hiç doktrin kuşanmamış) |
| Dokunma hedefi | **YOK, bilerek.** Şerit bir okumadır. Kaydırılan bir satırın içine ikinci hedef koymak `olu_tap_guard`ın kayıtlı kusur sınıfı. Yasa Y9 bir tap eklenirse kırmızıya döner ve ≥44pt + DÜĞME rolünü zorunlu kılar |
| VoiceOver | Şerit **tek öğe**, tek cümle: `<n>/<toplam> · <unvan> · üç basamak (adı + etkisi ya da şartı) · kanal cümlesi`. Üç sessiz nokta yerine tam hikâye |
| Kazanılan ≠ satın alınan | **brandGold YALNIZ 5/5** (`rozetRengi` `.ad` dalı — dosyada tek kullanım). 2/5–3/5 hat accent'i (`D9A441` / `35E0FF` / `E0562B`). Kilitli basamak `colorTextMutedDark2.opacity(0.35)` — satın alınabilir olanla aynı nötr sessizlik |
| Sahte aciliyet | Sıfır. Geri sayım yok, "son şans" yok, süre yok. `empty` dizesi bunu **açıkça** söyler: *"hiçbir şey tükenmez"* |
| **44pt (2. tur)** | Odanın iki dokunma hedefi HIG altındaydı: `envanterKoprusu` 9pt mono + chevron (≈12pt yüksek, minHeight yok) · nötr oda kapsülü ≈29pt. İkisi `.frame(minHeight: 44)` + `.contentShape(Rectangle())` aldı — görsel AYNEN, dokunma çerçevesi büyüdü; `44` bilerek `normalize(44)` değil (HIG eşiği mutlaktır). Native `Button` ⇒ VoiceOver rolü DÜĞME. Yasa Y13 |
| **Vaat = mekanizma (2. tur)** | 1. tur basamakların METNİNİ sevk etmişti; oda yalnız kuşanılan hattı boyuyor, yalnız onun cümlesini tutuyordu ("kod canlıda ≠ canlıda çalıştı"). Şimdi: 2/5'te hattın adı odada kendi rengini alır (`cevap`) · 3/5'te oda hattın [K] cümlesini çizer (`durus`) — kuşanılsın kuşanılmasın. Sıfır parçada ikisi kapalı ⇒ B0 eşit sessizlik korunur. Yasa Y10–Y11 |

### Yan kazanç — sessiz bir ayrışma kapatıldı
`DojoHomeView.sahiplenilen(_:)` `quantity > 0` süzgecini **atlıyordu**;
`SetCompletionHost.isComplete(in:)` atlamıyor. Miktarı sıfıra düşmüş bir satır
odada "sahip" sayılıyordu ⇒ oda **"5 / 5"** derken 5/5 töreni asla oynamazdı.
Sayım artık merdivenin tek kaynağından (`IdentityLadder.sahiplenilen`) gelir.

---

## 4 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

1. **Yıldız kademesinin STAT vermesi** (ref. Crit Rate 5.5% → 5 yıldızda %25
   Crit DMG). Bizim parçalar stat vermez ve **veremez**: `kozmetikParcaMi`
   cevabı `codes`tan türetiyor, 15 kodun hiçbirinde effect config'i yok.
   Merdiven yalnız GÖRÜNÜRLÜK açar.
2. **Set parçasının paketle satılması** (ref. "T1 Engraving Gift Pack").
   Parça yalnız düşüşten gelir.
3. **"I → II → III" kademe ekiyle aynı kozmetiği yeniden satmak**
   (ref. "Unrivaled Hunter I"). Kazanılmış olanı yeniden fiyatlamaktır.
   ⇒ Bu yüzden basamaklar **numaralanmadı bile**: adları fiildir
   (ANSWERS / STANDS / IS NAMED), rütbe eki değil.
4. ~~**ADAYIN KENDİ 3/5'İ — "hâl kalıcı olarak KUŞANILABİLİR olur".**~~
   **🔴 GERİ ÇEKİLDİ (2. tur, 2026-09-10).** 1. tur bunu P2W gerekçesiyle
   reddetmişti (*atmosfer bir ekipman slotu karşılığında alınıyor; 3/5'te
   slotsuz yapmak slot geri verir = dolaylı güç; parça kervanda Gold, Gold
   IAP'den ⇒ USD → güç*). Aynı commit'te komşu hat (`IdentityAppearanceSlot`,
   `acikEsik = 3`) hâli 3/5'te kuşanılabilir yaptı ve TestFlight 347/362 onu
   taşıyor — yani iki karar aynı ekrana indi ve şerit "yalnız cümle" derken
   üstündeki şerit "OPENS AT 3" diyordu. Zincir yeniden ölçüldü, iddia DÜŞTÜ:
   ① **güç tavanı değişmiyor** — atmosfer istemeyen oyuncu hiçbir slotu
   kozmetiğe harcamıyordu, bütün slotları zaten stat'taydı; slot bir kozmetik
   VERGİSİYDİ, güç değil · ② **skor çiğ APS** — sıralamada item çarpanı yok
   (`project_lfacore_score_truth`), "boşalan slot" rakibe karşı değil kendi
   P1X'ine çalışır · ③ **USD → Gold → relic yolu eski ve ayrı bir karar**;
   slot ona yeni bir halka eklemiyor, ödemeyen oyuncu aynı 3/5'e LFA
   düşüşüyle varıyor (~265 Omegatsu · 1M combo). ⇒ Bu madde artık
   ALMADIĞIMIZ listesinde değil: rung ② gerçeği söyler, eşik tek kaynaktan
   türer (Y12), merdiven slotu OKUR yazmaz (Y8). Yetki: SKILL (copy/eşik);
   Reader vetosu açık — hüküm gelirse `effect.stands` + şerit başlığı döner.
5. **Yeni bir "merdiven/ladder" sözcüğü oyuncu diline sokmak.**
   `tier.tut.ladder.header` = "THE LADDER" zaten tier hattının adı. İkinci bir
   merdiven sözlüğü iki gerçek üretirdi; başlık bu yüzden **"WHAT OPENS"**.

---

## 5 · NÖBET ve MUTASYON

**Nöbet:** `tools/numbers/set_merdiveni_guard.py` — **13 yasa** (2. turda +4)
(0 yeşil · 1 ihlal · 2 vakum; 7 çapa + boş-küme kapısı + 7 gövde ayrıştırma
kapısı). `SET_MERDIVENI_KOK=<dizin>` ile kopya ağaçta koşabilir (mutasyon
sınavı bunu kullanır — canlı ağaca yazmaz).

| yasa | ne çiviler |
|---|---|
| Y1 | KANALSIZ İÇERİK YOK — kanal cümlesi hem **çizilir** hem **okunur** (VoiceOver), ve kanal sunucuda canlı (3 çapa) |
| Y2 | KAZANILAN ≠ SATIN ALINAN — `brandGold` tam 1 kez, yalnız `rozetRengi` `.ad` dalında; kilitli dal nötr |
| Y3 | MERDİVEN GÖRÜNÜR — `allCases` üzerinde döner, `EmptyView()` yok, şart anahtarları var |
| Y4 | İKİNCİ LİSTE YOK — son eşik `toplam`dan türer, parça kodları elle yazılmaz |
| Y5 | SAHTE ACİLİYET YOK — 19 sözcüklük geri sayım/son-şans sözlüğü, EN+TR |
| Y6 | SATILMAZ, GÜÇ VERMEZ — satış sembolleri yok, dizelerde fiyat deseni ve güç kökü yok |
| Y7 | ÖLÇÜLMEMİŞ HAREKET GİRMEZ — borç kayıtlı + animasyon sıfır; ham `easeInOut` kaçağı koşulsuz yasak |
| Y8 | MÜHÜR SAĞLAM — `SetCompletionHost` çapaları yerinde, şeritte ikinci `isComplete` yok, kuşanma/slot ekseni yok |
| Y9 | OKUMA, KAPI DEĞİL — tap yok, erişilebilirlik çapaları var |
| **Y10** | VAAT = MEKANİZMA (2/5) — `hatlarSeridi` `IdentityLadder.acik(.cevap` hesaplar ve hattın adı `(aktif \|\| cevap) ? set.accent` ile boyanır |
| **Y11** | VAAT = MEKANİZMA (3/5) — `if durus { … doctrineLine … }` bloğu var; blok `if aktif`e kayarsa kırmızı |
| **Y12** | TEK EŞİK — `.durus` eşiği `IdentityAppearanceSlot.acikEsik`ten türer; slot dosyasında `static let acikEsik = <n>` bildirimi vakum çapası |
| **Y13** | 44pt — `envanterKoprusu` ve `nötrOda` gövdelerinde `minHeight: 44` + `contentShape(Rectangle())` |
| Y6 (düzeltme) | güç sözcükleri artık TAM SÖZCÜK (EN) / sözcük başı (TR): `state` ⊃ `stat` sahte ihlali kapandı; M13 kırmızı, K3 yeşil |
| Y8 (ek) | `IdentityAppearanceSlot.<eşik dışı üye>` şeritte geçemez — slot salt-okur (M11b) |

**Mutasyon karnesi (2. tur, 2026-09-10):** `tools/numbers/set_merdiveni_mutasyon.py`
(yedek `.orijinal` + karne diske: `reports/set-merdiveni-mutasyon/karne.txt`).
**Canlı ağaca YAZMAZ:** dosyalar geçici bir ağaca kopyalanır, orada bozulur,
nöbet `SET_MERDIVENI_KOK` ile oraya bakar; canlı dosyaların SHA-256'sı koşu
öncesi/sonrası karnede birebir (`serit=6475… oda=5d7f… en=10a0… tr=218b…`).

```
M0  (temiz, CANLI ağaç)                         → 0  ✅
M0  (temiz, SAHNE kopyası)                      → 0  ✅
M1  Y2  · brandGold YALNIZ 5/5                  → 1  ✅   swiftc -parse OK
M2  Y1  · kanalsız içerik yok                   → 1  ✅   swiftc -parse OK
M2b Y1  · kanal VoiceOver'da da geçer           → 1  ✅   swiftc -parse OK
M3  Y3  · kilitli basamak GÖRÜNÜR               → 1  ✅   swiftc -parse OK
M4  Y7  · ölçülmemiş hareket girmez             → 1  ✅   swiftc -parse OK
M5  Y4  · son eşik codes.count'ten türetilir    → 1  ✅   swiftc -parse OK
M6  Y5  · sahte aciliyet yok                    → 1  ✅   swiftc -parse OK
M7  Y8  · ikinci `isComplete` doğmaz            → 1  ✅   swiftc -parse OK
M8  Y9  · şerit bir OKUMADIR                    → 1  ✅   swiftc -parse OK
M9  Y10 · 2/5 vaadi mekanizmasız kalamaz        → 1  ✅   swiftc -parse OK
M10 Y11 · 3/5 cümlesi sahiplikten (if aktif ✕)  → 1  ✅   swiftc -parse OK
M11 Y12 · 3/5 eşiği literal olamaz              → 1  ✅   swiftc -parse OK
M11b Y8 · slottan yalnız eşik okunur (`.secim`) → 1  ✅   swiftc -parse OK
M12 Y13 · köprü 44pt çerçevesini kaybeder       → 1  ✅   swiftc -parse OK
M13 Y6  · "+5 stats" (tam sözcük)               → 1  ✅   swiftc -parse OK
K1  KONTROL · şerit boşluk değişikliği          → 0  ✅
K2  KONTROL · yorumdaki yasak sözcükler         → 0  ✅
K3  KONTROL · "In this state" (`state` ≠ `stat`)→ 0  ✅
K4  KONTROL · oda aralık değişikliği            → 0  ✅
SON (canlı ağaç)                                → 0  ✅   SHA önce == sonra
```

### 🔴 M0 İKİNCİ TURDA KIRMIZI ÇIKTI — nöbetin ikinci gürültüsü
Rung ② dizesine "state" girince Y6 `GÜÇ vaat ediyor (stat)` dedi. Alt-dize
araması `state`, `statue`, `station`u da güç sayıyordu — nöbet koruduğu şeyi
değil kendi gürültüsünü ölçüyordu (ilk gürültüsü `%1$d`i fiyat sanmasıydı,
1. turda kapanmıştı). Sözcük sınırı kondu; **iki yönlü** sınandı: M13 tam
sözcük `stats` → kırmızı, K3 `state` → yeşil.

### 🔴 KEŞİF DESENİ YORUMA YAZILDI — dördüncü ısırış, bu kez kendi elimden
Mutasyon betiğinin kuyruk yorumu keşif desenini "açıklamak için" harfiyen
yazıyordu; `nobetler.sh` grep'i yorumu okur ve betiği nöbet listesine soktu
(süit kapıda kırmızı). Yorum düzeltildi ([[feedback_yorum_kodu_taklit_eder]]).
Aynı hata bana ait olmayan `tools/numbers/unvan_muhru_mutasyon.py`de de
(23:15, başka ajan) — DOKUNULMADI, §6'da raporlandı.

### 🔴 M2 İLK TURDA YEŞİL KALDI — ve yasa bu yüzden değişti
Mutasyon çizilen kanal cümlesini sildi, nöbet **yeşil** kaldı: anahtar
VoiceOver etiketinde de geçiyordu ve tek isabet yasayı doyuruyordu. Yani kanal
cümlesi **gören oyuncudan** kaldırılabilirdi ve hiçbir şey kırmızıya dönmezdi
— [[feedback_varlik_sorgusu_kordur]]'ün tam tarifi: *"X dosyada geçiyor mu"*
bir süstür. Yasa yeniden yazıldı: kanal **hangi yolda** geçiyor —
`body` gövdesi ve `sesliCumle` gövdesi **ayrı ayrı** ölçülür. İkiz mutasyon
(M2b) da eklendi.

### K2 niye bir kontrol değil, bir SINAV
K2 yasak sözcüklerin hepsini (`LAST CHANCE`, `withAnimation(.easeInOut…)`,
`EmptyView()`, `BUSHIDO_ZANSHIN_BLADE`, `priceGold`) tek satırlık bir **yoruma**
yazar. Nöbet yeşil kalmalıdır — çünkü yorum kod değildir. Bu depoda o kusur
tek oturumda üç kez ısırdı ([[feedback_yorum_kodu_taklit_eder]]); nöbet
`tools/ortak/kaynak.py:yorumsuz` üzerinden okuyarak bağışık.

---

## 6 · ⚠ AYNI TURDA ÇAKIŞMA — RAPOR

**(a) `Localizable.strings` eşzamanlı TAM DOSYA yazımıyla siliniyor.**
Ölçüldü (00:19 ve 00:20): eklediğim 11 anahtar **iki kez**, komşu hattın
`dojo.worn.*` anahtarları **bir kez** eklendikten saniyeler sonra kayboldu.
Kayıp SESSİZ: `AppLocale.t` bulamadığı anahtarı aynen döndürür, yani ekranda
ham anahtar adı görünür ve hiçbir kapı kırmızıya dönmez.
⇒ Çözüm yarışı kazanmak değil **tekrarlanabilir** kılmak:
kanonik blok `ContentPacks/set-merdiveni-strings.*.strings` (yarışa girmiyor),
uygulayıcı `tools/i18n/set_merdiveni_dizeleri.py` **idempotent**.
**Hatlar oturduktan sonra bir kez koşulmalı.** Nöbetin vakum kapısı (çıkış 2)
kaybı yakalar — "ihlal yok" ile "tabloyu bulamadım" ayrı çıkışlardır.

**(b) Komşu hat aynı indeks numarasında (21.6) bitişik bir yüzey kuruyor:**
`CryptoHighway/NewComponents/Common/WornStateRail.swift` + `IdentityAppearanceSlot`
(nöbeti `tools/numbers/gorunum_slotu_guard.py`, dizesi `dojo.worn.locked` =
`"%1$d/%2$d RELICS · OPENS AT %3$d"`). **O dosyalara DOKUNMADIM.** İki iş
birbirini tamamlıyor (benimki *ne açılır* okuması, onlarınki *kuşanma* fiili)
ama **iki uyarı var**:
1. Aynı ekranda iki ilerleme grameri doğabilir (`3/5 · BİR PARÇA KALDI` ↔
   `3/5 RELICS · OPENS AT 3`). Tek gramer seçilmeli — ana oturumun kararı.
2. Onların 3/5 açılışı bir **görünüm slotu** açıyorsa, benim §4.4'te
   reddettiğim P2W sızıntısı orada yeniden doğabilir: hattı **ekipman slotu
   harcamadan** kuşanmak, harcanan slotu stat'a serbest bırakır ve o slot Gold
   ile — yani USD ile — açılmış olur. Ölçülmesi gereken tek soru:
   *görünüm slotu, `syncWornDoctrine`ın ekipman şartını KALDIRIYOR MU?*

**(c) Ad sürüklenmesi (bu hattın işi değil, raporluyorum):**
`tests/community/orders.test.ts` `TEMPEST_RAIJIN_KEYS`,
`tests/community/orders-odul-havuzu.test.ts` `BUSHIDO_BLADE` kullanıyor; kanon
kodlar `TEMPEST_ARASHI_KEYS` ve `BUSHIDO_ZANSHIN_BLADE`. `orders.service.ts`
`startsWith` ile eşlediği için testler yeşil kalıyor — sürüklenme **sessiz**.

**(d) 44pt borcu — 2. TURDA KAPANDI (Y13):**
`DojoHomeView.envanterKoprusu` 9pt mono metin + chevron, `minHeight` yok
(≈12pt hedef); nötr oda kapsülü ≈29pt. İkisi `.frame(minHeight: 44)` +
`.contentShape(Rectangle())` aldı; görsel değişmedi. Komşu hattın dosyalarına
(`WornStateRail` · `IdentityAppearanceSlot`) yine dokunulmadı.

**(e) Bu worktree'de eşzamanlı yazan başka eller (2. tur, ölçüldü):**
`git diff --stat` bana ait olmayan değişiklikler gösterdi — `View/Auth/
AuthOptions.swift` · `View/Auth/GuestEntryView.swift` · `tools/numbers/
esik_atmosferi_taban.txt`; ayrıca `tools/numbers/unvan_muhru_mutasyon.py`
(23:15) ve görev listesinde "sefer" hattının kalemleri. Hiçbirine dokunulmadı.
Bu yüzden mutasyon sınavı canlı ağaca yazmayan hâle getirildi (§5).

**(f) `bash tools/nobetler.sh` KAPIDA KIRMIZI — yabancı dosya yüzünden:**
keşif kapısı `unvan_muhru_mutasyon.py`nin kuyruk yorumundaki harfiyen
keşif desenini görüp süiti durduruyor (`MUTASYON KOŞUSU NÖBET SANILDI`).
Kendi betiğimdeki aynı hata düzeltildi; yabancı dosya sahibine kalır. Süit
o düzelene kadar koşamaz; bu kalemi ölçen nöbetler tek tek koşuldu ve yeşil:
`set_merdiveni_guard` · `gorunum_slotu_guard` · `muhur_sozlugu_guard` ·
`b0_dusus_guard` · `strings_doctor --strict` (exit 0).

**(g) Ad sürüklenmesi (c) hâlâ açık** — sunucu testleri (`TEMPEST_RAIJIN_KEYS`,
`BUSHIDO_BLADE`) bu turda da dokunulmadı; sunucu hattının kalemi.


---

## 7 · İTEM AİLESİ — VERİ TABLOSU (2. tur; koddan üretildi, elle yazılmadı)

Merdivenin tırmandığı 15 parça. **Yeni ad/lore üretilmedi** (§1.4'ün gerekçesi
geçerli): adlar sunucu seed'inde (`scripts/seed-*-line.ts`), lore iOS
`RelicLore.swift`te [K] olarak zaten kanon. Tablo `tools/…/yama2_pack.py`
tarafından üç kaynaktan regex'le ÜRETİLDİ; bir kod üç kaynaktan birinde yoksa
üretim durur (vakum). Kervan sütunu **kanal değildir** — kalem metninin kendi
ölçümü: fiyat ölçeği (25k–120k Gold) yüzünden o yarı ÖLÜ, merdiven ona
bağlanmaz; sütun yalnız "satın alınan ≠ kazanılan" ayrımının nereden geldiğini
görünür kılmak için var. Havuz payı: 15 / ≈38 = **%39,5**.

| hat | kod | ad (sunucu `Item.name`) | lore [K] (`RelicLore`, çevrilmez) | ikon (`ItemIcon`) | kervan (eski karar, Gold) |
|---|---|---|---|---|---|
| BUSHIDŌ | `BUSHIDO_ZANSHIN_BLADE` | Zanshin Blade | *The cut ends. The awareness does not.* | `item-bushido-zanshin-blade` | 90.000 |
| BUSHIDŌ | `BUSHIDO_ENSO_BRUSH` | Ensō Brush | *One stroke. unclosed — tomorrow enters there.* | `item-bushido-enso-brush` | 25.000 |
| BUSHIDŌ | `BUSHIDO_MUSHIN_KEYS` | Mushin Keys | *Hands that move before the mind can flinch.* | `item-bushido-mushin-keys` | 120.000 |
| BUSHIDŌ | `BUSHIDO_FUDO_EMBER` | Fudō Ember | *The immovable flame does not flicker for news.* | `item-bushido-fudo-ember` | 40.000 |
| BUSHIDŌ | `BUSHIDO_IKKEN_TAIKO` | Ikken Taiko | *One strike. One drum. One heart.* | `item-bushido-ikken-taiko` | 60.000 |
| TEMPEST | `TEMPEST_RAIKO_FANG` | Raikō Fang | *Thunder does not ask permission.* | `item-tempest-raiko-fang` | 90.000 |
| TEMPEST | `TEMPEST_ARASHI_KEYS` | Arashi Keys | *Typed in the eye of the storm.* | `item-tempest-arashi-keys` | 120.000 |
| TEMPEST | `TEMPEST_KAMINARI_DRUM` | Kaminari Drum | *The sky keeps the beat. You keep striking.* | `item-tempest-kaminari-drum` | 60.000 |
| TEMPEST | `TEMPEST_DENKO_COIL` | Denkō Coil | *Charge held is charge wasted.* | `item-tempest-denko-coil` | 25.000 |
| TEMPEST | `TEMPEST_SUSANOO_BANNER` | Susanoo Banner | *Raised where the storm was loudest.* | `item-tempest-susanoo-banner` | 40.000 |
| TETSU | `TETSU_ANVIL` | Tetsu Anvil | *Everything that lands here leaves harder.* | `item-tetsu-anvil` | 25.000 |
| TETSU | `TETSU_HAMMER` | Kaji Hammer | *It is going to hurt more. Swing anyway.* | `item-tetsu-hammer` | 40.000 |
| TETSU | `TETSU_CHAIN` | Kusari Weight | *Every link. a session that did not break.* | `item-tetsu-chain` | 60.000 |
| TETSU | `TETSU_BRAND` | Yakiin Brand | *Not decoration. Proof.* | `item-tetsu-brand` | 90.000 |
| TETSU | `TETSU_CORE` | Tanren Core | *Iron remembers the fire that made it.* | `item-tetsu-core` | 120.000 |

Her hattın kendi cümlesi (`IdentitySet.doctrineLine`, [K]) rung ②'de odada
tutulur: BUSHIDŌ *"Stillness is speed."* · TEMPEST *"Don't measure the storm.
Be the storm."* · TETSU *"It is going to hurt more."* — The Reader.

---

## 8 · 2. TUR ÖZETİ — üç mercek koştu, üç kusur çıktı, üçü kapandı

| mercek | bulgu | kapanış |
|---|---|---|
| **İddia doğruluğu** (ağırlık 2) | Rung ①/② birer METİNDİ: oda yalnız kuşanılan hattı boyuyor, yalnız onun cümlesini tutuyordu. TestFlight 362 bunu taşıyordu. | `hatlarSeridi` → `cevap`/`durus` mekanizması · Y10/Y11 · M9/M10 |
| **Para etiği / kanal** | 3/5 için iki karar aynı ekranda: şerit "yalnız cümle", komşu slot "kuşanılabilir". P2W iddiası yeniden ölçüldü ve düştü (tavan · çiğ APS · eski yol). Eşik iki literal. | rung ② gerçeği söyler · `.durus` ← `acikEsik` · Y12 · Y8 ek (slot salt-okur) · M11/M11b |
| **Perf / RDL / erişilebilirlik** | Efekt: taban artık var ve KIRMIZI (107 fps · 14,5 ms/s) ⇒ PARK kalır, adresi BLOK B. 44pt: odanın iki tuşu HIG altı. | Y7 borç metni güncel · Y13 44pt ×2 · M12 |
| **Nöbet hijyeni** | Y6 `state` ⊃ `stat` gürültüsü · mutasyon canlıya yazıyordu (paralel eller var) · keşif deseni yorumda | sözcük sınırı (M13/K3) · kopya-ağaç sınavı (SHA kanıtı) · yorum düzeltildi |

**Durum:** içerik ✅ · UX ✅ · nöbet ✅ (13 yasa) · mutasyon ✅ (15 + 4 kontrol,
canlı ağaç el değmedi) · `strings_doctor --strict` 0 · efekt 🅿 PARK-OLCUM
(cihaz Reader'da, taban kırmızı). Commit ana oturumun.
