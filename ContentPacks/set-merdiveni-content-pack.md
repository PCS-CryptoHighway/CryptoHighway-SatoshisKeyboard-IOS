# SET MERDİVENİ — içerik paketi (2026-09-10 · indeks 21.6)

> **Tez:** Set tamamlama bir ANAHTAR değil bir MERDİVENDİR. Koleksiyonun her
> kademesi kendi kilidini açar ve bir sonraki kilit, **şartıyla birlikte
> görünür** durur. Tek bir 5/5 ödülü, ilk dört parçayı anlamsız kılar.
>
> **Kazanım kanalı:** LFA düşüşü (tiered drop). Tek kanal, canlı, bayrak yok.
> **Satış:** yok. Hiçbir basamak bir SKU'ya, pakete, jetona ya da
> hızlandırıcıya bağlı değildir ve nöbet (Y6) bunu kapıda tutar.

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
| ① | 2/5 | THE LINE ANSWERS | HAT CEVAP VERİR | Hat bu odada **kendi rengiyle** durur; parçayı bir slota takmış olman gerekmez | hat accent'i |
| ② | 3/5 | THE LINE STANDS | HAT AYAKTA DURUR | Oda hattın **kendi cümlesini** ([K] doktrin satırı) kalıcı tutar — sen yokken de | hat accent'i |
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
| `identity.ladder.effect.stands` | The room keeps the line's own sentence, and keeps it while you are away. | Oda hattın kendi cümlesini tutar, sen yokken de tutmaya devam eder. |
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
**(a) Kare bütçesi — veremiyorum.** Bu depoda taban FPS/hitch ölçümü yok
(Reader'da park). Cihazda koşulmadan "ana iş parçacığında kaç ms" sorusunun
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
4. **🔴 ADAYIN KENDİ 3/5'İ — "hâl kalıcı olarak KUŞANILABİLİR olur".**
   Ölçüldü ve reddedildi: `LFAViewModel.syncWornDoctrine()` kuşanılan doktrini
   YALNIZ `equippedSlot != nil` olan kimlik eşyasından türetiyor. Yani atmosfer
   bugün bir **ekipman slotu** karşılığında alınıyor. 3/5'te onu "slotsuz"
   yapmak oyuncuya bir slot geri verir = dolaylı güç; ve o güç **satın
   alınabilir** olurdu (parça kervanda 25k–120k Gold, Gold IAP TOPUP ile
   geliyor ⇒ USD → Gold → 3 parça → boşalan slot → stat). Pay-to-win yapısal
   imkânsızlığı delinirdi. ⇒ 3/5 bir **duruş** hakkıdır, kuşanma hakkı değil.
5. **Yeni bir "merdiven/ladder" sözcüğü oyuncu diline sokmak.**
   `tier.tut.ladder.header` = "THE LADDER" zaten tier hattının adı. İkinci bir
   merdiven sözlüğü iki gerçek üretirdi; başlık bu yüzden **"WHAT OPENS"**.

---

## 5 · NÖBET ve MUTASYON

**Nöbet:** `tools/numbers/set_merdiveni_guard.py` — 9 yasa
(0 yeşil · 1 ihlal · 2 vakum; 5 çapa + boş-küme kapısı).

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

**Mutasyon karnesi:** `tools/numbers/set_merdiveni_mutasyon.py`
(yedek + karne diske: `reports/set-merdiveni-mutasyon/`)

```
M0 (temiz)                                  → 0  ✅
M1  Y2 · brandGold YALNIZ 5/5               → 1  ✅   swiftc -parse OK
M2  Y1 · kanalsız içerik yok                → 1  ✅   swiftc -parse OK
M2b Y1 · kanal VoiceOver'da da geçer        → 1  ✅   swiftc -parse OK
M3  Y3 · kilitli basamak GÖRÜNÜR            → 1  ✅   swiftc -parse OK
M4  Y7 · ölçülmemiş hareket girmez          → 1  ✅   swiftc -parse OK
M5  Y4 · son eşik türetilir                 → 1  ✅   swiftc -parse OK
M6  Y5 · sahte aciliyet yok                 → 1  ✅   swiftc -parse OK
M7  Y8 · ikinci `isComplete` doğmaz         → 1  ✅   swiftc -parse OK
M8  Y9 · şerit bir OKUMADIR                 → 1  ✅   swiftc -parse OK
K1  KONTROL · boşluk değişikliği            → 0  ✅
K2  KONTROL · yorumdaki yasak sözcük        → 0  ✅
```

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

**(d) 44pt borcu (park, bu hattın yasası değil):**
`DojoHomeView.envanterKoprusu` düğmesi 9pt mono metin + chevron; açık bir
`minHeight` taşımıyor, yani hedef alanı ≥44pt **görünmüyor**. Ölçmedim
(cihaz koşusu gerekir) ve komşu hattın yüzeyine yakın olduğu için
dokunmadım. Ayrı bir kalem.
