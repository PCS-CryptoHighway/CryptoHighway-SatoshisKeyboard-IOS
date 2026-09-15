# THE ASH SHELF (KÜL RAFI) — İÇERİK PAKETİ (2026-09-11 · tür: yeni-sistem · kanal: LFA DROP)

> **DURUM: PARK-OLCUM.** İçerik ①, hareket sözleşmesi ②, UX ③, üç katlı nöbet ④
> ve üç mutasyon karnesi ⑤ ÜRETİLDİ. Yüzey KODU yazılmadı ve yazılmaz: brief'in
> hükmü *"①②③ kapanmadan tek satır kod yazılmamalı"* yürürlükte. Bugünkü ölçüm
> üçünün DURUMUNU değiştirdi: **③ KAPANDI** (ana hat, 0j R2 · 2026-09-11),
> **①** sink ÜCRETLİ MALA bağlanmayarak yapısal olarak kapatıldı (kül hiçbir
> itemCode'a akmaz), **②** hâlâ AÇIK (şema kopya başına köken vermiyor) ve SPLIT
> kapısı bu yüzden PARK — park edilmiş kapı oyuncuya SEBEBİNİ yazar, gizlenmez.
> Hareket: RDLMotion token'lı üç an PARK-OLCUM (taban KIRMIZI, yüzey yok ⇒
> ÖNCE/SONRA ölçülemez); token'sız ve host'lu beş an yeni maliyet sınıfı açmaz.
>
> İlke tek cümle: **Hiçbir düşüş ölü değildir — raf enderliği ödemez, DÖNÜŞÜ öder.**

Üç kat, üç dosya, üç nöbet:

| kat | tek gerçek | nöbet | mutasyon |
|---|---|---|---|
| İÇERİK (metin · tablo · eşik · kapı · sink · muafiyet · sözlük) | `<sunucu>/src/content/kul-rafi/kul-rafi.icerik.ts` | `tests/icerik/kul-rafi-nobet.test.ts` — 8 yasa · 31 iddia | `tools/nobet/kul-rafi-mutasyon.sh` — M0 + M1-M10 + KONTROL (izole DB) |
| AYNA (iOS dize blokları, üreteçten) | `ContentPacks/kul-rafi/AshShelf.{en,tr}.strings.pending` · `MantraVault.ash.swift.pending` | `tools/numbers/kul_rafi_icerik_guard.py` — Y0-Y7 + vakum | `tools/numbers/kul_rafi_mutasyon.py` — MA1-MA9 + MK1-2 (11/11, 2026-09-10) |
| YÜZEY (hareket · UX · kopyalanmayanlar · eğri) | `ContentPacks/kul-rafi/kul-rafi-icerik.json` | `tools/numbers/kul_rafi_yuzey_guard.py` — Z0-Z8 + vakum | `tools/numbers/kul_rafi_yuzey_mutasyon.py` — MZ1-MZ14 + MK1-3 (17/17, 2026-09-11) |

`<sunucu>` = `/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0`.

---

## 0 · NEREDEN BAŞLADIM — ölçüm, varsayım değil

2026-09-10 turu içeriği ve iki nöbeti bırakmıştı; bugün üç şeyi ÖLÇTÜM ve üçü de
kaydı değiştirdi:

1. **③ kusur (kimlik hattı havuzda) ana hat tarafından KAPATILMIŞ.** `lfa.drop.ts`
   `kademeliDropHavuzu()` artık `NOT: RELIK_DISLAMA` taşıyor; `RELIK_DISLAMA`
   `DOKTRIN_RELIK_ONEKLERI` (`src/features/lfa/relik-onekleri.ts`, saf modül:
   `BUSHIDO_ · TEMPEST_ · TETSU_`) üzerinden `itemCode startsWith` yüklemi
   (commit d551fa8 + e5e02f5, T23 · 0j R2). Kimlik relikleri düşmüyor ⇒
   mükerrer olamıyor ⇒ raf onlara ulaşamıyor. Bildirimin §8 MUAFİYET bloğu
   `metadata.line = 'IDENTITY'` diyordu — **o alanı hiçbir tohum yazmıyordu**
   (`scripts/seed-bushido-line.ts` `metadata` 0 isabet): ölü bildirim. Ve sunucu
   nöbeti YASA-7 *"kimlik hattı BUGÜN havuzda"* derken yalnız `consumable: false`
   VARLIĞINA bakıyordu — dışlama indikten sonra da yeşil kalıyordu
   ([[feedback_varlik_sorgusu_kordur]]). Düzeltildi: MUAFİYET canlı mekanizmayı
   anlatır (tip = itemCode öneki, tek kaynak saf modül, kod listesi yok); YASA-7
   artık ROL sorar ("`kademeliDropHavuzu` gövdesi `NOT: RELIK_DISLAMA` taşıyor mu,
   RELIK_DISLAMA önek modülünden `startsWith` ile mi türüyor"). Üç yeni mutasyon
   (M8 · M9 · M10) bunu kırıp yeşil kalmadığını kanıtlıyor.
2. **Nötr token adları iOS'ta YOKTU.** Bildirim SATIN_ALIM tarafını
   `textSecondary`/`surfaceNeutral` diye adlandırmıştı; iOS'ta ikisi de tanımsızdı
   (**2026-09-11 · KAPANDI**: `textSecondary` 19 dosyada 77 geçişle canlı
   `brandMuted` jetonuna bağlandı; `jeton_hayaleti_guard` sınıfı kapıyor)
   (Color.swift `static let` 0 · Assets.xcassets colorset 0). Sunucu nöbeti iOS
   deposunu OKUMAZ (kendi gerekçesiyle: iki repoyu bağlayan test yanlış sebeple
   kırılır) — ölü ad ancak iOS tarafında görülebilirdi ve görülmemişti. Gerçek nötr
   kanon: `colorTextMutedDark2` (Assets.xcassets/Colors/color-text-muted-dark2.colorset,
   Xcode üretilmiş sembol, 336 kullanım; WornStateRail: *"nötr → Color.colorTextMutedDark2
   (köken sorulmadı)"*) ve `brandMuted` (Color.swift `94A3B8`, 86 kullanım).
   SACRIFICE kapısı → `colorTextMutedDark2`. Küme iki gerçek adla GENİŞLETİLDİ;
   ölü adlar SÖKÜLMEDİ çünkü üç kardeş bildirim (`agirlik-kapisi` 6 · `kullanim-yaldizi` 1 ·
   `asili-tabela` 1; toplam 29 `token: 'textSecondary'`) onları taşıyordu ve **2026-09-11'de
   hepsi `brandMuted`e bağlandı**; o gün orada
   başka hatlar çalışıyor — sökmek üç süiti bu hattın dışında kırardı. Kardeş süitler
   ekleme sonrası izole koşuldu: **3/3 · 101/101 yeşil**. Yeni iOS yasası Z2 bu
   bildirimin KULLANDIĞI her token'ın iOS'ta var olduğunu sınar (mutasyon MZ3 bugünün
   kusurunu birebir yeniden üretir ve KIRMIZI alır); kümedeki ölü adları `⚠ BULGU`
   olarak basar.
3. **Havuz N=24, N=22 değil.** Prod ölçümü (lfa.drop.ts başlığı, 2026-09-10): 39 eşyanın
   15'i relikti; dışlamadan sonra 24. Yerel tohum MASTER_ITEMS 22. Eğri N=24 ile
   yeniden hesaplandı (§3).

Değişmeyen: prod LFA drop telemetrisi SIFIR (src/logs 668 `DROP ROLLED` satırının hepsi
test koşumu, `🎁 … granted` 0). Gün/seans uydurulmadı.

## 1 · ALMADIĞIMIZ — ve niye (KOPYALANMAYACAKLAR)

Referansın IP'sinden hiçbir ad, şehir, hamle, ikon alınmadı. Alınan şey MEKANİZMA:
*"fazlalığın bir çıkışı olsun"*. Reddedilen altı parça (`kopyalanmayanlar`, nöbet
Z1 aynı JSON'u okur):

| kod | referanstaki hâl | niye almadık |
|---|---|---|
| DISMISSAL_SHOP_DONGUSU | IMG_3386/3388 'Dismissal Shop': fazlayı dağıt, parasıyla YENİ parça al | Çekiliş besleyicisi. Kül HİÇBİR itemCode'a akmaz (`KUL_SINKI.sarfKodu = null`); kimlik/koleksiyon parçasına ASLA. |
| SAHTE_KITLIK_TEZGAHI | '22 gün 6 saatte bir yenilenen tezgâh' · 'Daily Purchase Limit 0/1' · 'SOLD OUT' · refresh | Kıtlık ancak kurallar şeffafsa statüdür. Kül oranı sabit, ilan edilmiş, kotasız; raf yenilenmez, dolmaz, tükenmez. Geri sayım/'son şans' YASAK (sözlük nöbetle taranır). |
| TERS_YON | sandık ver → kristal al; kristalle sandık aç | Dönüşüm TEK YÖNLÜ (`tersYon = false`): çift yön arbitraj rayıdır, nakit→emek aklamasının kapısı. |
| KIMLIK_PARCASI_BOZULMASI | IMG_3349/3355: tekrar karakteri malzeme yap, yak | Kimlik hattı parçası bozulamaz. 0j R2 ile relikler havuz DIŞI: mükerrer olamazlar. Muafiyet TİPE (önek, tek kaynak) yazılı. |
| GERI_ALMA_MENUSU | Awakened / Reset / Dismiss / Return / Substitute — yatırım geri alınır, taşınır | Erteleme/geri-alma kolaylığı verilmez: KEEP hiçbir şey harcamaz, SPLIT ve SACRIFICE geri alınmaz. Son kopya zaten korunur. |
| TAM_EKRAN_VFX_PATLAMASI | IMG_3356: tam ekran beyaz silüet + turuncu patlama karesi | Ölçülmeden maliyet eklenmez (taban KIRMIZI). Eşik törenleri MEVCUT achievement host'tan geçer; yeni efekt sınıfı, yeni ses, parçacık YOK. |

## 2 · ① İÇERİK — EN kanonik ([K] damgalar çevrilmez)

Kaynak `kul-rafi.icerik.ts`; iOS aynası üreteçten (`gen_kul_rafi_strings.py`), elle yazılmaz.

### 2.1 Adlar
- **ASH SHELF** / KÜL RAFI — `ash.title`
- Alt başlık `ash.subtitle`: *"Every duplicate you own, counted. Nothing here is dead."*
- Ara madde: **ash** (kül) — para birimi DEĞİL: alınamaz, satılamaz, takas edilemez, başka parçaya taşınamaz (`ash.info.body`).

### 2.2 Kül tablosu — ilan edilmiş · SABİT · zar YOK (bozulan BİR kopya)
| kademe | kül |
|---|---|
| Normal | 1 |
| Paragon | 2 |
| Ancient | 3 |
| Primal | 4 |

Oranın gerekçesi ÖLÇÜM değil BEYANDIR ve öyle damgalı: düşüş tabanları 10'ar kat
ayrışır (Normal .0999 → Primal .00009), tablo o ayrımı BİLEREK taşımaz. 40× bir Primal
katsayısı rafı "şanslıysan atla" düğmesine çevirirdi; düz tablo mükerrer Primal'ın
gerçekten daha pahalıya geldiğini inkâr ederdi. Kademe başına +1 en küçük dürüst kabul.
Kalibrasyon PARK-OLCUM.

### 2.3 Eşikler — PARÇA BAŞINA (hesap geneli DEĞİL) · brandGold · satın ALINAMAZ
| eşik | kül | EN | TR |
|---|---|---|---|
| **MARKED** / İŞARETLİ | 3 | You have held this piece more than once. | Bu parçayı birden fazla kez elinde tuttun. |
| **TEMPERED** / SU VERİLMİŞ | 9 | It stopped surprising you. You kept going anyway. | Artık seni şaşırtmıyor. Yine de devam ettin. |
| **KEPT** / KALAN | 27 | You never needed another one. You never let this one go. | Bir yenisine hiç ihtiyacın olmadı. Bunu da hiç bırakmadın. |

Kilit taşı: eşik parçaya bağlıdır. Hesap geneli bir sayaç fungible olurdu, fungible
olan şey para birimidir, para birimi bir ray açar.

### 2.4 Üç kapı — seans sonu kararı
| kapı | durum | token | ücretli kaynak | EN |
|---|---|---|---|---|
| **KEEP** / SAKLA | CANLI | brandGold | hayır | The row stays. Nothing is spent. This is the default and it always is. |
| **SPLIT** / BÖL | **PARK** | brandGold | hayır | One duplicate becomes ash of this piece. Never the last copy. |
| **SACRIFICE** / KUR | CANLI | **colorTextMutedDark2** (nötr) | **evet — Gold** | Feed the duplicate to the same piece at the altar. Same type only. |

SPLIT park cümlesi (`ash.gate.split.parked`, oyuncuya YAZILIR): *"SPLIT is not open. We
cannot yet tell which copy in a stack came from a purchase and which one you earned, and
we will not burn a copy we cannot name."* SACRIFICE bugün CANLI: refinement.service.ts
`'Sacrifice must be the same item type'` · aynı-yığın `quantity < 2` reddi · `'Cannot
sacrifice an equipped item'` · `burnItem(tx, userGold.id, goldCost)` (Gold harcar ⇒ nakit
komşusu ⇒ altın giyemez).

### 2.5 Yakma kuralı · sink · muafiyet
- **Son kopya ASLA** (`minKalanKopya 1 · minYiginBoyutu 2`): `burnItem` son kopyada satırı
  siler, satırla `gildedAt`/`masteryCount` gider — "asla geri alınmaz". Kuşanılı ve yaldızlı
  yığın yakma listesine hiç girmez.
- **Sink:** külün gittiği tek yer o parçanın KENDİ kozmetik izi (`ASH_MARK`,
  `KOZMETIK_KAZANIM_IZI`); `sarfKodu = null` ZORUNLU — bir itemCode yazıldığı an musluk olur
  (YASA-3 ücretli ray kodlarını packdefinition + tier-grant + grant servisinden toplayıp sınar).
- **Muafiyet:** tip = itemCode öneki (`DOKTRIN_RELIK_ONEKLERI`), uygulama `kademeliDropHavuzu`,
  kod listesi YOK.

### 2.6 Lore + mantra
- `ash.lore`: *"The shelf was not built for treasures. It was built for the second one, and the
  third, and the ninth: the pieces that arrive after you already know their weight. A first drop
  teaches you what a thing is. Every one after teaches you what you are, which is someone who
  was still at the keyboard. The shelf keeps no secrets and offers no shortcuts. It only counts,
  and counting is enough."*
- Mantra **[K-BLOK — çevrilmez]**, MantraVault.earnable, kilit: tek parçada 27 kül (KEPT):
  *"You did not get it again. You came back again. — The Reader"*
- Yasak sözlükler (kaynakta, nöbetle taranır): sahte aciliyet (last chance · sold out · countdown ·
  daily limit …) · zar (chance · random · odds · luck · şans …) · sakinleştirme (don't worry ·
  relax · merak etme …). Ton TME: zorluk bedel değil MÜLKİYET KANITI.

## 3 · KAZANIM KANALI — CANLI, BAYRAKSIZ; eğri zincirle

- `lfa.drop.ts` `resolveTieredDrop` → `userItem.upsert({ update: { quantity: { increment: 1 } } })`:
  aynı item + aynı seviye ikinci kez düşerse satır değil `quantity` artar. Çağrı `lfa.socket.ts`
  `resolveDrop(userId, dropTier)` — `isOmegatsuTriggered` bloğunda, flag yok (feature-flag
  tohumunda DROP/LFA_ anahtarı yok; nöbet Y2 + YASA-1 rolle sınar).
- **Ölçü GÜN DEĞİL Omegatsu zinciri** (telemetri sıfır). Sabitler: Normal 0,0999 % · m = 1 + combo×0,0001 ·
  P(Normal+0 / zincir) = 0,000999 × m.
- **İlk mükerrer** (doğum günü, N=24): medyan **7 Normal düşüş** (N=22: 6) →
  combo 1.000 ≈ 6.400 zincir · 10.000 ≈ 3.500 · 100.000 ≈ 640 · 1.000.000 ≈ 69.
- **Eşik tahmini** (Poisson, HESAP — ölçüm değil): MARKED ≈ 28 Normal düşüş (≈25k zincir @m1,1 ·
  ≈270 @m101) · TEMPERED ≈ 120 (≈110k · ≈1,2k) · KEPT ≈ 470 (≈430k · ≈4,6k).
- **Hüküm:** geç-oyun yüzeyi ve bu KUSUR DEĞİL TANIMDIR — mükerrer kopyan yokken rafa gidemezsin.
  Onboarding'de sıfır değer; "yeni oyuncuya derinlik" diye satılamaz.

## 4 · ② HAREKET / EFEKT — sekiz an, hepsi sözleşmeli (nöbet Z4)

Dayanak: `karne/perf-taban-2026-08-22/OLCUM.md` — build 360 · iPhone Air · min 107 fps (kapı ≥110 ✗) ·
hitch 14,5 ms/s (kapı ≤5 ✗) = **TABAN KIRMIZI**. Raf bir süzgeçtir (Inventory'nin zaten çizdiği
satırların alt kümesi): per-frame yeni iş 0 ms. Yeni geçişler ölçülmeden AÇILMAZ.

| an | token | travel | Reduce Motion | yaşam döngüsü | bütçe | durum |
|---|---|---|---|---|---|---|
| raf-girisi | yok | – | aynı; raf kendi geçişini eklemez | yok | 0 | URETILDI |
| kul-sayaci-belirisi | RDLMotion.reveal | false | aynen (yalnız opaklık; honest(travel:false) dokunmaz) | 220 ms tek-atış, satır girince | ≤220 ms tek-atış | **PARK-OLCUM** |
| esik-rozeti-statik | yok | – | aynı; rozet açılışta zaten orada | nefes/parıltı/repeatForever YOK | 0 | URETILDI |
| esik-toreni (3/9/27) | host:AchievementCelebrationHost | true | host'un kendi davranışı (tören mührü) | dwell 3,5 s (KEPT milestone 5 s) · one-shot · quietForAutoPresent · tek payload | yeni sınıf yok | URETILDI |
| kapi-secimi | RDLMotion.state | false | aynen (renk/opaklık) | 140 ms tek-atış | ≤140 ms | **PARK-OLCUM** |
| split-park-hali | yok | – | aynı; devre dışı düğme + sebep aynen görünür | Timer/TimelineView/'yakında' nefesi YOK | 0 | URETILDI |
| bol-teyidi (kapı açılınca) | RDLMotion.reveal | false | aynen; sayı değişimi RM açıkken de görünür | 220 ms tek-atış; RealizePop DEĞİL (kül para değil) | ≤220 ms | **PARK-OLCUM** |
| sacrifice-yonlendirme | yok | – | sistem push | rota push dışında hiçbir şey | 0 | URETILDI |

Tören payload'ı: `AchievementUnlockPayload(id: 'ash-<itemId>-<esik>', title: ash.threshold.<esik>,
description: ash.threshold.<esik>.body, categoryColor: Color.brandGoldHex, icon: 'flame.fill',
headerLabel: ash.title, isMilestone: esik == kept, ctaRoute: nil)`. KEPT aynı anda MantraVault
kilidini açar; İKİNCİ tören yok (ekran girişi başına ceremony ≤1 — RDL yasa 2, nöbet Z4 toplar).
Ses yalnız host'tan; izole ses YOK. **Tap zone: SIFIR TEMAS.** Ölçüm reçetesi JSON'da
(`hareket.olcum_receti`): aynı cihaz, HUD açık, çip seçili 60 sn kaydırma, ÖNCE/SONRA `perf_sample`.

## 5 · ③ UX — yüzey, dokunuş, boş durum, erişilebilirlik

- **Yüzey:** `Profile › Inventory › Ash Shelf`. Rota: Profile sekmesi → Profil kartı →
  `router.pushInventory()` → `filterChips` satırına **ASH SHELF** çipi (`TierFilter` kardeşi;
  seçili brandGold, değil brandMuted) → yalnız `quantity >= 2` satırlar → satır →
  ItemStageView `statCell("OWNED", "×N")` komşuluğuna ÜÇ KAPI bloğu (yalnız quantity ≥ 2).
- **Dokunuş sayısı:** raf 3 · boş durum 3 · satır 4 · kapı 5 · KÜL NEDİR 4.
- **Boş durum:** `ash.empty.body` — *"NOTHING DOUBLED YET. The shelf fills from LFA drops … There is
  nothing you can buy that makes this happen sooner."* CTA MEVCUT canlı dize + mevcut rota:
  `inventory.unforged.winLfa` ("Win it in LFA") → `router.pushLFA()`. 'Kilitli' değil, 'satın al'
  değil, teaser değil.
- **Yedi dokunuş hedefi** (JSON `ux.dokunus_hedefleri`, nöbet Z5): çip · satır · bilgi · KEEP ·
  SPLIT (devre dışı + sebep) · SACRIFICE · ENTER LFA — hepsi ≥44pt, VoiceOver düğme, jest yalnız
  tap; etiket/ipucu CÜMLE değil ANAHTAR (ayna `ash.*` ya da canlı tablo).
- **Kazanılan ≠ satın alınan (somut token):** kanıt = `brandGold` + glif `flame.fill` + KELİME
  (renk tek kanal değil); nakit komşusu SACRIFICE = `colorTextMutedDark2`, altın glif YOK.
  Kaynak kapı token'ıyla birebir (Z3).
- **Erişilebilirlik:** Button / `.accessibilityAddTraits(.isButton)`; SPLIT `.disabled(true)` +
  `.accessibilityHint` sebebi okur; bilgi sheet'i `.accessibilityAction(.escape)`; sayılar
  `.monospacedDigit()`; metin `fixedSize(horizontal: false, vertical: true)`; punto elle yazılmaz.
- **Sahte aciliyet YOK:** geri sayım, 'son şans', 'tükendi', kota, kırmızı nokta, 'yakında' rozeti yok.

## 6 · ④ NÖBET — üç kat

**Sunucu** `tests/icerik/kul-rafi-nobet.test.ts` (8 yasa · 31 iddia · izole koşum 31/31):
YASA-1 kanalsız içerik yok (kanal rolü + çağrı + bayraksızlık) · YASA-2 kazanılan ≠ satın alınan
(kümeler kesişmez, ücretli kapı altın giyemez) · YASA-3 sink ücretli mala akmaz (kod kümesi
packdefinition + tier-grant + grant servisinden; vakum kapılı) · YASA-4 son kopya yakılmaz
(`burnItem` canlı) · YASA-5 ilan edilmiş sabit tablo (tam sayı, kesin artan, zar dili yok) ·
YASA-6 sahte aciliyet + sakinleştirme yok · **YASA-7 muafiyet TİPE yazılır VE havuzda UYGULANIR
(bugün yeniden yazıldı: tip kaynağı saf modül ≥3 önek, `kademeliDropHavuzu` gövdesi
`NOT: RELIK_DISLAMA`, RELIK_DISLAMA önek modülünden `startsWith`)** · YASA-8 park sebepsiz olmaz.

**iOS içerik** `tools/numbers/kul_rafi_icerik_guard.py` (Y0-Y7 + vakum, 36 anahtar, yeşil):
Y0 kanalsız içerik yok · Y1 ayna ≡ kaynak · Y2 kanal canlı · Y3 dil paritesi + [K] · Y4 yasak
sözlük · Y5 ad çakışması · Y6 hareket kapısı (AshShelf*.swift doğunca) · Y7 park ≡ metin.

**iOS yüzey** `tools/numbers/kul_rafi_yuzey_guard.py` (Z0-Z8 + vakum, yeni, yeşil — 7 hedef · 8 an):
- **Z0 KANALSIZ İÇERİK YOK** — her hedef ve her an sunucu KANALLAR'dan kanal taşır (küme burada yazılmaz).
- **Z1 AYNA ≡ KAYNAK** — tablo · eşikler · kapı durum/token/ücretli · KAZANIM kümesi · sink · muafiyet.
- **Z2 TOKEN GERÇEK** — kul-rafi'nin kullandığı her token Color.swift `static let` ya da xcassets
  colorset'inin Xcode sembolü olarak VAR; paylaşılan kümedeki ölü adlar `⚠ BULGU`.
- **Z3 KAZANILAN ≠ SATIN ALINAN** — dil ↔ token kümesi; kapıya bağlı hedef kaynağın kapısıyla birebir.
- **Z4 HAREKET KAPISI** — `honest`/`akici` var; token 'yok' | 'host:<Struct var>' | 'RDLMotion.<t var>';
  RDLMotion token'lı an ölçüm kanıtı olmadan URETILDI olamaz; RM hâli + yaşam döngüsü yazılı;
  repeatForever ⇒ onDisappear + disablesAnimations; ses yalnız host; ceremony ≤ 1.
- **Z5 DOKUNUŞ** — ≥44pt · düğme · yalnız tap · etiket ANAHTAR (ayna `ash.*` / canlı tablo) · üç kapı
  birer hedef · devre dışı hedef sebep anahtarı taşır.
- **Z6 LFA DOKUNULMAZ** — kök kaynak yüzeylerinin öneki, 'LFA' içermez; lfa_temas/tap_zone 'SIFIR'.
- **Z7 PARK ≡ UX** — PARK kapı devre dışı + `ash.gate.<id>.parked`; CANLI kapı devre dışı değil.
- **Z8 ÖLÇÜM DÜRÜSTLÜĞÜ** — park varsa üst durum PARK-OLCUM; taban dosyası diskte var ve anılıyor;
  eğri GÜN DEĞİL.
- **VAKUM** — 0 hedef / an / token / ayna anahtarı / kanal ⇒ yeşil yalan.

## 7 · ⑤ MUTASYON — üç karne, hepsi diskte

- **Sunucu** `tools/nobet/kul-rafi-mutasyon-karnesi.txt` (izole DB, 2026-09-11): M0 31/31 · M1 YASA-3 ·
  M2 YASA-4 · M3 YASA-7 · M4 YASA-5 · M5 YASA-6 · M6 YASA-1 · M7 YASA-2 · **M8 YASA-7 tip kaynağı
  canlı değil** · **M9 YASA-7 ölü alan `metadata.line` geri gelir** · **M10 YASA-7 uygulama sembolü
  havuz seçicisi değil** — hepsi KIRMIZI, KONTROL (TR metin) YEŞİL, ağaç TEMİZ. (İlk koşumda M0
  kendi yeni testimde kırmızıydı: gövde dilimi ilk `}`'de kesiliyordu — `notIn: {…}` kapanışı —
  düzeltildi, yeniden koşuldu.)
- **iOS içerik** `ContentPacks/kul-rafi/mutasyon-karnesi-2026-09-10.txt`: 11/11 (MA1-MA9 kırmızı,
  MK1-MK2 yeşil).
- **iOS yüzey** `ContentPacks/kul-rafi/yuzey-mutasyon-karnesi-2026-09-11.txt` · yedek
  `karne/kul-rafi/yuzey-yedek/`: **17/17** — MZ1 Z0 · MZ2 Z1 · **MZ3 Z2 (bugünün kusuru:
  SACRIFICE 'surfaceNeutral')** · MZ4 Z3 · MZ5/MZ6/MZ7 Z4 · MZ8/MZ9 Z5 · MZ10 Z6 · MZ11 Z7 ·
  MZ12/MZ13 Z8 · MZ14 VAKUM — hepsi KIRMIZI ve **hepsi TEK YASA**; MK1 (sıra + `_not`) · MK2
  (serbest metin) · MK3 (kaynakta TR eşik adı) YEŞİL; geri yükleme sonrası taban yeşil, ağaç yedekle birebir.

Süit: `tools/nobetler.sh` bugün İLK KAPIDA çıkıyor — `tools/numbers/unvan_muhru_mutasyon.py`
(başka hattın, git `??`) keşif desenini taşıyor ("MUTASYON KOŞUSU NÖBET SANILDI"). Dokunulmadı.
Suit eşdeğeri (`karne/kul-rafi/suite_kosucu.py`, aynı keşif, mutasyon koşucuları hariç):
**276 nöbet koştu, 15 kırmızı — hiçbiri kul-rafi dosyalarını anmıyor** (yedi şüpheli nöbet tek tek
grep'lendi: 0 isabet); `kul_rafi_icerik_guard` ✅ · `kul_rafi_yuzey_guard` ✅.

## 8 · PARK GEREKÇELERİ + KALAN — Reader onayı değil, ÖLÇÜM/UÇ gerekiyor

| kalem | durum | sebep / kapanış yolu |
|---|---|---|
| SPLIT kapısı | ✅ KAPSAMLI AÇIK 2026-09-11 (b24ee52) · ⚠ eylem YOK | Ödeme rayı olmayan parçalarda açık — karar `kul-kaynagi.ts#splitKapisi` (fails-closed), nöbet `tests/item/kul-kaynagi-nobeti.test.ts`. **2026-09-15 ölçümü:** SPLIT **eylemi** (uç) ve **kül sayacı** (şema alanı) HENÜZ YOK — kapının kararı var, kapıdan geçen yol yok. *(Aşağıdaki cümle 2026-09-11 öncesi park gerekçesidir, tarihçe:)* ② şema: kopya başına köken yok. **Kapanış önerisi (kod yok):** satır düzeyi `origin` "karışımda EN KISITLAYICI olana kapanır" (varsayılan EARNED; tek PURCHASE kopya satırı PURCHASE yapar, geri dönmez) ⇒ `origin === 'EARNED'` satırın HER kopyası kazanılmıştır — fail-closed. SPLIT yalnız `origin==='EARNED' && gildedAt==null && quantity>=2` satırlarda açılabilir; karışık satırlar park cümlesini korur. Prod drop telemetrisi sıfırken açılmaz. |
| Kül sinki | PARK-OLCUM | ① Copy/Boost Scroll ücretli mal; bedava musluk SKU'ya akardı. `sarfKodu = null`; kül yalnız parçanın kendi kozmetik izi. Bir sarf hedefi seçmek ÖLÇÜM kararı: daily-return.config.ts şartı ("aylık ücretsiz toplam < en küçük ücretli tier") telemetri olmadan hesaplanamaz. |
| Hareket (.reveal/.state anları) | PARK-OLCUM | Taban KIRMIZI; yüzey yok ⇒ ÖNCE/SONRA yok. Reçete JSON'da. |
| Eşik kalibrasyonu 3/9/27 | PARK-OLCUM | Gerçek oyuncuda seans karşılığı ölçülemez; ilk telemetride yeniden bakılır. |
| Yüzey kodu | YAZILMADI | ①② kapanmadan tek satır yazılmaz; Y6/Z4 doğduğu gün hareket kapısını sınar. |
| Kül mantrası (`MantraVault.ash.swift.pending`) | ⛔ TEK BAŞINA UYGULANMAZ (2026-09-15 · 21.268) | Profil kartı `MANTRAS EARNED x/N` paydasını `MantraVault.earnable.count`tan okur — kilit yolu olmadan eklenen satır her oyuncuya kazanılamayan 6. mantrayı vaat eder (`MantraVault` kilidi yalnız `register*` yollarıyla açar; `ash` için yol yok). Kilit sunucunun kül sayacından okunur; sayaç SPLIT eylemiyle doğar ve ikisi de yok ⇒ mantra zincirin SON halkası. Nöbet `kul_rafi_icerik_guard` **Y8** (MA10 · MA11 kırmızı, MK3 · MK4 yeşil). |
| Ölü nötr adlar kardeşlerde | ✅ KAPANDI 2026-09-11 | `textSecondary` ×29 → `brandMuted` (agirlik-kapisi · kullanim-yaldizi · asili-tabela); ana hat tek süpürmeyle `colorTextMutedDark2`/`brandMuted`a çevirince kul-rafi kümesindeki iki uyumluluk satırı silinir. |
| `tools/nobetler.sh` ilk kapıda | HAT DIŞI | `unvan_muhru_mutasyon.py` keşif deseni taşıyor; sahibi deseni kırmalı. |
| `nobet_vakum_kapisi` mandal | HAT DIŞI | kör 4 < taban 5 — mandal yalnız düşer, `nobet_vakum_taban.txt` sahibi güncellemeli. |

## 9 · DOSYALAR

iOS (`/Users/ustareader/Documents/CryptoHighwayIOS`):
- `ContentPacks/kul-rafi/kul-rafi-icerik.json` — YENİ · yüzey sözleşmesi (hareket · UX · kopyalanmayanlar · eğri · ayna kontrolü)
- `tools/numbers/kul_rafi_yuzey_guard.py` — YENİ · Z0-Z8 + vakum
- `tools/numbers/kul_rafi_yuzey_mutasyon.py` — YENİ · MZ1-MZ14 + MK1-3 (koşucu deseni taşımaz)
- `ContentPacks/kul-rafi/yuzey-mutasyon-karnesi-2026-09-11.txt` — YENİ · kalıcı karne
- `karne/kul-rafi/yuzey-yedek/` · `karne/kul-rafi/yuzey-mutasyon-2026-09-11.txt` · `karne/kul-rafi/suite_kosucu.py` — git dışı
- `ContentPacks/kul-rafi-content-pack.md` — YENİ · bu dosya
- (2026-09-10'dan, değişmedi: `ContentPacks/kul-rafi/gen_kul_rafi_strings.py` · `AshShelf.{en,tr}.strings.pending` · `MantraVault.ash.swift.pending` · `mutasyon-karnesi-2026-09-10.txt` · `tools/numbers/kul_rafi_icerik_guard.py` · `tools/numbers/kul_rafi_mutasyon.py`)

Sunucu (`/Users/ustareader/Documents/CryptoH1/CryptoHighwayServer/.claude/worktrees/kusak-0`):
- `src/content/kul-rafi/kul-rafi.icerik.ts` — DEĞİŞTİ · nötr token'lar (küme +2 gerçek ad; SACRIFICE → colorTextMutedDark2) · MUAFİYET canlı mekanizmaya (önek tipi) · satır referansları sembole
- `tests/icerik/kul-rafi-nobet.test.ts` — DEĞİŞTİ · YASA-7 rol sorgusu (3 iddia; 30 → 31)
- `tools/nobet/kul-rafi-mutasyon.sh` — DEĞİŞTİ · izole koşum · M7 yeni token · M8-M10 eklendi
- `tools/nobet/kul-rafi-mutasyon-karnesi.txt` — koşum çıktısı

Dokunulmayan (çakışma listesi): storefront-guard.ts · teklif rayı · tests/store · tests/purchase · tests/faz1 ·
Boost Scroll ekonomisi · Reforge ekranları · Inventory.swift · ItemStageView.swift · canlı Localizable.strings.
Commit atılmadı.
