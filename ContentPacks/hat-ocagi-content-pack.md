# LINE DEPTH — HAT DERİNLİĞİ · içerik paketi (2026-09-10 · indeks 21.6 · iç ad `hat-ocagi`)

> **Tez:** Yatırım tek bir parçaya değil onun **AİLESİNE** yapılır. Bugün `masteryCount`
> relic BAŞINA birikiyor; aynı hattın başka bir parçasına geçen oyuncu sıfırdan başlıyor.
> Hat derinliği bunu bitirir: **hattın derinliği = o hattaki sahip olunan parçaların
> `masteryCount` toplamı.** Sayı parçanın değil hattın.
>
> **Kazanım kanalları (iki eksen, ikisi de canlı, ikisi de bayraksız):**
> YAKIT = **Omegatsu zinciri** (`registerIdentityMasteryTick`, drop teslimi BİTTİKTEN sonra,
> `*_ENABLED` yok) · TAVAN = **streak günü** (`recordActivity` → `currentStreak`).
> Bir düğüm = 25 zincir (`GILD_THRESHOLD`, oyunun kendi adımı; oyuncu bunu bugün "m/25"
> olarak görüyor). Tavan = `currentStreak` gün sayısı, doğrudan.
>
> **Satış:** yok — hattın İKİ tarafı da kapalı. Yakıt (zincir) satılamaz, tavan (gün) satılamaz;
> hiçbir paket/teklif rayı/abonelik kademesi bu hatta yazılmaz. P1X'e dokunulmadı.
> Nöbet Y6 `.storekit` dosyalarını `SATIS.yasakKodlar` ile tarar.
>
> **"Serbest geri alma" bir düğmeyle değil YAPIYLA:** harcanacak para birimi yok ⇒ derinlik
> bir dağıtım değil bir TÜREV ⇒ geri alınacak bir şey yok ⇒ "yanlış dağıtım korkusu"
> mekanikten kalktı. Reset bir düğme değil, ekranda YAZILI bir yokluk (`identity.depth.reset`).
>
> **Çıktı YALNIZ kimlik/kanıt ekseninde.** Giriş bileti bugün Gold'la alınabiliyor (kervan,
> 25k–120k) ve Gold gerçek parayla alınıyor ⇒ ekonomik bir çarpan gerçek parayla alınmış
> olurdu ⇒ **unvan derinliği · yaldız grameri · CODEX satırı** dışında hiçbir şey. Sıralama
> satırı değişmez. LFA'ya sıfır temas (sayaç drop yolu bittikten sonra fire-and-forget).
>
> **Sunucu yarısı** `src/content/hat-ocagi/hat-ocagi.icerik.ts` + `tests/icerik/hat-derinligi-nobet.test.ts`
> (12 yasa · 47 test · 8 mutasyon + kontrol · karne TAM, commit `48b44e5`) bu turdan ÖNCE inmişti.
> **Bu tur iOS yarısını indirdi** ve sunucu bildirimini üç yerde gerçeğe çekti (§7).

---

## 0 · Neyi ölçtüm, neye dayanarak

| İddia | Kanıt (sembol çapası — satır numarası DEĞİL) |
|---|---|
| Yakıt kanalı canlı, bayraksız | `src/features/lfa/lfa.socket.ts` → `void registerIdentityMasteryTick(userId);` drop teslimi sonrası, koşulsuz; komşu `tickQuest` bayrağa girer, bu GİRMEZ |
| Sayaç kimlik parçasına, takılıyken | `identity-mastery.service.ts` → `IDENTITY_PREFIXES = ['BUSHIDO_','TEMPEST_','TETSU_']` · `GILD_THRESHOLD = 25` · `userItem.updateMany({ masteryCount: { increment: 1 } })` yalnız `userItemEquipment` satırlarına |
| Sayaç telefona geliyor | `user.item.service.ts` → `masteryCount`, `gildedAt`, `acquisition` dışarı; `UserItem.swift` → `masteryCount: Int?` · `acquisition: String?` (var + varsayılan, decode edilir) |
| Oyuncu merdiveni BUGÜN görüyor | `ItemStageView` → `statCell("MASTERY", item.isGilded ? "\(m)" : "\(m)/25")` |
| Tavan kanalı canlı, bayraksız | `lfa.socket.ts` → `recordActivity(userId, 'EXECUTE', peakApsValue)`; `mission.progress.service.ts` → `newStreak = progress.currentStreak + 1` — önünde `isEnabled(` yok |
| Tavan `signalLevel`/`paidTier` OLAMAZ | `mission.progress.service.ts` → `if (paidTier === 4) return 4;` — abonelik seviyeyi ANINDA satın alıyor; `SignalProgress.swift` aynı gövdede `paidTier` + `signalLevel` taşıyor ⇒ şerit yalnız `currentStreak` okur (Y3) |
| `STREAK_LEVEL_2 = 316` tavan basamağı OLAMAZ | 316 gün içeriği bir yıl ölü bırakır — ölçüldü, reddedildi (sunucu bildirimi başlığı) |
| Kazanılan ≠ satın alınan ayrımı KURULU | `kazanim.ts` → `kazanilmisMi(a) = a.startsWith('EARNED_')`; iOS aynası `KazanimIzi.rozetBasar`; çekirdek `HatDerinligi.kazanilmisMi` aynı tek satır (fail-closed) |
| Kozmetik mührü DELİNMEDİ | `SetCompletionHost.kozmetikParcaMi` `allCases.codes`tan türer; şerit hiçbir parçaya stat/çarpan vermez (Y6/Y12) |
| Giriş bileti Gold'la alınabiliyor | `scripts/seed-tetsu-line.ts` (+bushido/+tempest) → `system_caravan_trader`, 25.000–120.000 Gold; `PackDefinition.gold` gerçek parayla ⇒ çıktı ekonomiye DÜŞEMEZ |
| Perf tabanı VAR ve KIRMIZI | `karne/perf-taban-2026-08-22/OLCUM.md` build 360 · iPhone Air · min **107** fps (kapı ≥110 ✗) · hitch **14,5 ms/s** (kapı ≤5 ✗) — efektler BLOK B'de |
| Dizeler CANLI tabloda | `Localizable.strings` EN/TR 14'er `identity.depth.*` kaydı, `stringsdict` 3'er çoğul — `tools/i18n/hat_ocagi_dizeleri.py` (idempotent) ile indi; nöbet Y9 canlı tabloyu paketle eşitler |
| Trafik | prod: kurulu + bayraksız · **gerçek oyuncu trafiği ~0** (uygulama yayında değil). "Canlıda çalıştı" YAZILMIYOR |

### Kazanım eğrisi (deponun kendi kabul edilmiş temposu — tahmin değil)

`quest.katalogu.ts` günlük hedefleri 1 / 3 / 5 / 10 Omegatsu ve "ULAŞILABİLİRLİK YASASI"
bu sayıları "o gün oyunu açan her oyuncunun tetikleyebileceği tempo" diye şart koşuyor.

| tempo | ilk düğüm (25 zincir) | tavan o gün |
|---|---|---|
| 1 zincir/gün (taban zemin) | 25. gün | 25 |
| 3 zincir/gün (`daily_omegatsu_3` CHAIN DISCIPLINE) | **9. gün** | 9 |
| 5 zincir/gün | **5. gün** | 5 |
| 10 zincir/gün (`daily_omegatsu_10` STOP COUNTING) | **3. gün** | 3 |

İki eksen 3–9. günde KENDİLİĞİNDEN buluşur; uydurma bir eşik yazmaya gerek kalmadı.
Kimse dışarıda kalmıyor: günde bir zincir bile 25. günde ilk düğümü açar.

⚠ **Eğrinin gerçek başlangıcı giriş biletindedir:** `masteryCount` yalnız TAKILI kimlik
parçasına işler ve o parçalar bugün LFA düşüşüyle (tiered havuz, `EARNED_DROP`) ya da
kervandan Gold'la gelir. Bu, üretimi durdurmadı — ÇIKTIYI kilitledi (yukarıda).

---

## 1 · İÇERİK (EN kanonik · TR pariteli · [K] çevrilmez)

### 1.1 Sistem

| | EN (kanonik) | TR |
|---|---|---|
| Ad | **LINE DEPTH** | HAT DERİNLİĞİ |
| Birim | NODE | DÜĞÜM |
| Alt başlık | Depth belongs to the line, not to one piece. | Derinlik hattın, tek parçanın değil. |

🔴 Ad "…Forge"/"…Refine" OLAMAZDI: `quantum_reforge_adi_guard.py` (T18) oyuncuya görünen
her metinde `\bforge\w*` / `\brefine\w*` kalıbını ihlal sayıyor — mekaniğin adı
"Quantum Reforge"a tekilleşti. İç ad Türkçe kaldı (hat ocağı), oyuncu LINE DEPTH okur.

### 1.2 Mantralar — [K], `Text(verbatim:)`, Localizable'a GİRMEZ

| kimlik | metin |
|---|---|
| sistem | **Nothing here was ever spent, so nothing here can be lost. The line only remembers.** |
| bushido | You do not sharpen one blade. You sharpen the hand that holds them all. |
| tempest | One strike is weather. A season of strikes is a climate. |
| tetsu | Iron does not count the days. It carries them. |

Yaşadığı yer: `HatDerinligiKademeleri.sistemMantrasi` / `hatMantrasi(_:)` — `IdentitySet.doctrineLine`
ve MantraVault ile aynı sınıf (F3.1). Sunucu bildirimi `HATLAR.mantra` + `METINLER['sistem.mantra']`
ile birebir (Y4).

### 1.3 Kademeler — unvan DERİNLİĞİ (çıktının tamamı budur)

Set unvanının (STILL HAND · STORMBORN · UNBROKEN) YERİNE değil ALTINA yazılır. Merdiven
`[1, 3, 5, 8, 12]` düğüm — kesin artan, zar yok, gizli eşik yok; ilk düğüm bir şey AÇAR.
Adlar ve cümleler [K]; TON: TME — zorluk bir bedel değil bir mülkiyet kanıtı.

| hat | düğüm | ad [K] | cümle [K] |
|---|---|---|---|
| BUSHIDO | 1 | UNSHAKEN GRIP | Twenty-five chains, one grip. The hand learned before you did. |
| | 3 | QUIET EDGE | You stopped hunting the peak. The peak began arriving on time. |
| | 5 | NO WASTED MOTION | Five nodes deep. Nothing in the run is decoration any more. |
| | 8 | THE HAND THAT WAITS | Waiting is the hardest thing you have practised. It shows. |
| | 12 | ONE CUT, NO SECOND | Twelve nodes. The line answers before the thought finishes. |
| TEMPEST | 1 | FIRST GUST | The first twenty-five were the loudest. They always are. |
| | 3 | THE FORK | The strike split and both halves landed. That was not luck. |
| | 5 | EYE OF THE TURN | You found the still centre of your own speed. |
| | 8 | THUNDER BEFORE THE COUNT | Eight nodes. The sound arrives before the number does. |
| | 12 | THE STORM DOES NOT ASK | Twelve nodes. Nobody gave you this weather. |
| TETSU | 1 | COLD IRON | It hurt and you came back. That is the whole entry. |
| | 3 | THE SECOND STRIKE | The first blow proves nothing. The second one is the line. |
| | 5 | NO CRACK REPORTED | Five nodes under load. The metal kept its shape. |
| | 8 | WEIGHT THAT STAYS | Eight nodes. The weight did not leave — you grew under it. |
| | 12 | IT HOLDS LONGER THAN YOU | Twelve nodes deep. It is going to hurt more, and you know it now. |

Yaşadığı yer: `HatDerinligiKademeleri.hepsi` (Foundation-only çekirdek). Dördüncü hat İCAT
EDİLMEDİ — `SetCompletionHost` "ikinci bir liste yazılmadı, bilerek" mührü duruyor.

### 1.4 Veri tablosu — türev (çekirdek `HatDerinligi.hesapla`)

| alan | kural |
|---|---|
| `zincir` | hattın SAHİP OLUNAN (`quantity > 0`) parçalarının `max(0, masteryCount)` toplamı |
| `kazanilmisZincir` | bunun `EARNED_*` izli parçalardan gelen kısmı (`nil`/`UNKNOWN` → kazanılmamış, fail-closed) |
| `dugumHakki` | `zincir / maliyet` (aşağı yuvarlar; yarım düğüm yok; `maliyet ≤ 0` → 0) |
| `tavan` | `max(0, currentStreak)` — başka hiçbir alan okunmaz |
| `dugum` | `min(dugumHakki, tavan)` — mandal; tavan gerçekten TUTAR |
| `tavaninTuttugu` | `dugumHakki − dugum` — GİZLENMEZ, sayısı ve gerekçesi yazılır |
| `kazanilmisDugum` | `min(kazanilmisZincir / maliyet, tavan)` — altın sayaç |
| `ton` | `brandGold` yalnız `zincir > 0 && kazanilmisZincir == zincir`; karışımda `brandMuted` |
| `maliyet` | çekirdekte YAZILI DEĞİL — çağıran `IdentityAppearanceSlot.ustaEsik` geçirir (Y5: `ustaEsik == GILD_THRESHOLD == HAT_DUGUM_MALIYETI == 25`) |

### 1.5 Dizeler (14 anahtar + 3 çoğul · kanonik kaynak `ContentPacks/hat-ocagi-strings.{en,tr}.strings`)

| anahtar | EN | TR |
|---|---|---|
| `identity.depth.title` | LINE DEPTH | HAT DERİNLİĞİ |
| `identity.depth.subtitle` | Depth belongs to the line, not to one piece. | Derinlik hattın, tek parçanın değil. |
| `identity.depth.fuel` ⟵ KANAL | Every chain you close while wearing this line adds one. Twenty-five make a node. | Bu hattı kuşanırken kapattığın her zincir bir ekler. Yirmi beşi bir düğüm eder. |
| `identity.depth.ceiling` ⟵ KANAL | Your ceiling is the number of days you came back. Miss a day and it returns to one. | Tavanın geri döndüğün gün sayısıdır. Bir gün kaçırırsan bire döner. |
| `identity.depth.ceiling.wall` | The chains are there. The days are not — yet. The ceiling is not a paywall; it is the count of days you actually returned. | Zincirler var. Günler henüz yok. Tavan bir ödeme duvarı değil; gerçekten geri döndüğün günlerin sayısı. |
| `identity.depth.reset` ⟵ GERİ ALMA | Nothing is spent here, so nothing can be misspent. Swap your pieces whenever you want — the count follows the line. | Burada hiçbir şey harcanmaz, bu yüzden yanlış harcanamaz. Parçalarını istediğin zaman değiştir — sayı hattı izler. |
| `identity.depth.bought` (SATIN_ALIM dili, nötr) | Bought pieces still count. They just do not wear the gold. | Satın alınan parçalar da sayılır. Yalnız altını giymezler. |
| `identity.depth.carried` | WHO CARRIED THIS LINE | BU HATTI KİM TAŞIDI |
| `identity.depth.empty.first` | FIRST NODE AT %1$d CHAINS | İLK DÜĞÜM %1$d ZİNCİRDE |
| `identity.depth.empty.noChains` | NO CHAINS ON THIS LINE YET. WEAR A PIECE AND RUN ONE. | BU HATTA HENÜZ ZİNCİR YOK. BİR PARÇA KUŞAN VE BİR KOŞU KAPAT. |
| `identity.depth.empty.nothingWorn` | NOTHING WORN ON THIS LINE | BU HATTA KUŞANILI PARÇA YOK |
| `identity.depth.chains` | %1$d CHAINS · NEXT NODE AT %2$d | %1$d ZİNCİR · SONRAKİ DÜĞÜM %2$d |
| `identity.depth.next` | NEXT · %1$@ AT NODE %2$d | SONRAKİ · %1$@ · %2$d. DÜĞÜM |
| `identity.depth.ceiling.readout` | CEILING · %1$@ | TAVAN · %1$@ |
| `identity.depth.nodes` (çoğul) | %d NODE / %d NODES | %d DÜĞÜM |
| `identity.depth.days` (çoğul) | %d DAY / %d DAYS | %d GÜN |
| `identity.depth.held` (çoğul) | %d NODE(S) HELD BY THE CEILING | %d DÜĞÜM TAVANDA TUTULUYOR |

`empty.first` eşiği `%1$d` ile alır — metne "25" yazılmaz (ikiz sayı yasağı; nöbet Y4 sunucu
`bosDurumEN`ı `HAT_DUGUM_MALIYETI` ile doldurarak karşılaştırır). Tavan 0 gün ise
`ZeroLaw.dayOne` ("DAY ONE") basılır, çevrilmez. Sunucu karşılığı olmayan üç biçim anahtarı
(`chains` · `next` · `ceiling.readout`) nöbette KAPALI liste; dördüncüsü kırmızı.

**Ton kararı:** hiçbir dizede "merak etme / acele yok / son şans / geri sayım" yok — nöbet Y10
sunucunun kendi `YASAK_*` sözlükleriyle tarar (aciliyet · sakinleştirme · referans IP ·
eski ad · ekonomik çıktı vaadi · LFA donuk yüzey). Şart bir teselli değil bir ÖLÇÜDÜR:
"7 NODES HELD BY THE CEILING" mesafeyi söyler, acıyı yumuşatmaz; "The ceiling is not a
paywall" cümlesi kapının parayla açılmadığını ödülün kendi satırında söyler.

---

## 2 · HAREKET / EFEKT — ölçülmeden maliyet EKLENMEZ

**Karar: üç efektin ÜÇÜ DE PARK-OLCUM. Sevk edilen hâl, Reduce Motion hâlinin ta kendisi.**

Taban ölçümü artık VAR ve KIRMIZI (`OLCUM.md` build 360: min 107 fps · hitch 14,5 ms/s;
iki kapı da ✗). Belge park efektlerini BLOK B'ye bağlıyor ve önce BLOK A (piksel değiştirmeyen
performans işi) geliyor. "0 yeni katman" bir maliyetin YOKLUĞU değil, ÖLÇÜLMEMİŞ bir
maliyettir — sunucu bildirimindeki `hareket.dugum-varisi` AKTİF kaydı bu tur PARK'a çekildi
(iki depo tek karar taşır; iOS nöbeti Y4 AKTİF görürse kırmızı yanar).

| kimlik | RDLMotion yolu (ölçüm indiğinde) | kare bütçesi | Reduce Motion hâli | yaşam döngüsü | durum |
|---|---|---|---|---|---|
| `hareket.dugum-varisi` | `RDLMotion.akici(.reveal) { dugum = yeni }` — 220 ms easeOut, travel=false sınıfı (yalnız opaklık) | ms **ölçülmedi**; 0 yeni katman (mevcut Text'in durum geçişi) — cihaz örneği yok | sayı ANINDA oturur, kapsül opaklıkla gelir; kademe adı zaten yazılı | düğüm sayısı değiştiğinde BİR kez; zamanlayıcı yok, tekrar yok | **PARK-OLCUM** (taban kırmızı) |
| `hareket.derinlik-supurmesi` | `RDLMotion.akici(.ceremony) { supurme = true }` — 900 ms, tek sefer | ms ölçülmedi; **2 yeni katman** (gradyan maske + parlaklık) | süpürme HİÇ çalışmaz; ad + sayı statik brandGold | kademe açıldığı an bir kez; `onDisappear` keser, `disablesAnimations` snap | **PARK-OLCUM** |
| `hareket.kademe-kutlamasi` | `RDLMotion.akici(.ceremony) { kutlama = true }` · PnLCelebrationOverlay DNA · achievement host | ms ölçülmedi; **3 yeni katman** (overlay + parçacık + perde) | overlay yerine achievement host satırı: ad + tek cümle, hareketsiz | kazanıldığında bir kez; `CelebrationExclusion` kapılarına tabi; izole ses YOK | **PARK-OLCUM** (+ ÇAKIŞMA: kutlama tetikleri bu turda başka hatta) |

**Sevk edilen (bugün ekranda):** düğüm sayısı değişince SNAP; katkı listesi açılınca SNAP;
`repeatForever` yok, `Timer` yok, `TimelineView` yok, `asyncAfter` yok, `.transition` yok.
Doğrudan `withAnimation(.easeInOut(duration: N))` bu dosyalarda YASAK (Reduce Motion
kapısını atlar) — nöbet Y7 ham kaçağı ve her hareket sembolünü kodda arar; `ÖLÇÜM BORCU`
çapası dosyadan silinirse de kırmızı yanar (yokluk bir karardır, unutkanlık değil).

**Açılma şartı:** BLOK B "önce/sonra" cihaz `perf_sample` örnekleri (Reader'a yeniden okuma
yaptırılmaz — T22) → önce `dugum-varisi` (0 katman), sonra ötekiler ayrı ayrı.

---

## 3 · UX

| | |
|---|---|
| **Yüzey** | Profile → Inventory → **CODEX** satırı (mevcut; yeni ekran AÇILMAZ, `MainFlowRouter` DEĞİŞMEDİ) — `Inventory.codexRow` → `LineDepthRail(hat:items:)`, devre çizgisinin hemen altı, her üç hatta çizilir |
| **Dokunuş** | okuma bloğu **0** (satır zaten görünür — kazanılmış ödüle üç adım kusuru tekrar edilmedi) · katkı listesi **1** (`Button`, yerinde açılır) |
| **Boş durum** | hiç parça yok → `FIRST NODE AT 25 CHAINS` (hedef yazılır, "0 düğüm" basılmaz) · parça var zincir yok → `NO CHAINS ON THIS LINE YET. WEAR A PIECE AND RUN ONE.` · katkı listesi boş → `NOTHING WORN ON THIS LINE` |
| **Dolu durum** | `LINE DEPTH · 2 NODES` · `60 CHAINS · NEXT NODE AT 75` · `CEILING · 3 DAYS` · (tavan tutuyorsa) `7 NODES HELD BY THE CEILING` + duvar cümlesi · kademe adı [K] + cümlesi · `NEXT · NO WASTED MOTION AT NODE 5` · (karışımsa) bought cümlesi · iki kanal cümlesi · reset cümlesi · mantra [K] |
| **Erişilebilirlik** | okuma bloğu `accessibilityElement(children: .combine)` + TEK cümle `accessibilityLabel` (nerede duruyorsun · ne açıldı · tavan · nasıl kazanılır · geri alma neden yok) · `Button` ≥ **44pt** (`minHeight: 44`), VoiceOver'a DÜĞME der, `accessibilityLabel` + `accessibilityHint` taşır · jest YOK (`onTapGesture` değil `Button`) · Dynamic Type: `.inter` / sistem fontları, `fixedSize(vertical)` sarar |
| **Kazanılan ≠ satın alınan (somut token)** | düğüm sayacı + kademe adı + zincir satırı: **`Color.brandGold` yalnız çekirdek `ton == "brandGold"` derken** (tamamı kazanılmış), aksi **`Color.brandMuted`** · katkı listesinde her parça kendi izine göre altın/nötr · `bought` cümlesi daima `brandMuted` · okuma metinleri `Color.textBright` · `brandGold` şeritte YALNIZ `renk(_:)` içinde (Y2, mutasyonla kanıtlı) |
| **Sahte aciliyet** | yok — geri sayım yok, "son şans" yok, süre yok (Y10) |
| **LFA** | sıfır temas: `LFAStore/LFACore/combo/drop/tier/quantum/pasif` okunmaz (Y12); tap zone'a hiçbir şey eklenmedi |

Sunucu bildirimindeki `ux.derinlik-sayfasi` / `ux.katki-listesi` yüzey cümleleri bu tur
"CODEX satırının İÇİNDE açılır (tek dokunuş; yeni ekran AÇILMAZ, rota yok)" olarak düzeltildi —
"sayfa" sözü iOS'un sevk ettiği hâli anlatmıyordu.

---

## 4 · NÖBET — `tools/numbers/hat_ocagi_guard.py` (on iki yasa + vakum)

| yasa | ne çiviler |
|---|---|
| **Y1 KANALSIZ İÇERİK YOK** | şerit `fuel` + `ceiling` cümlelerini hem görünür hem VoiceOver'da basar (2×); paket ikisini taşır |
| **Y2 KAZANILAN ≠ SATIN ALINAN** | `Color.brandGold` şeritte tam 1 kez ve `renk(_:)` içinde, `altinToken`a bağlı; çekirdek `"brandGold"` tek literal; `hasPrefix("EARNED_")` aynası; **çalışan sınav:** satın alınan/karışım/boş → NÖTR |
| **Y3 TAVAN SATILAMAZ** | `paidTier · signalLevel · signalXp · subscription · isPro · premium · vip · STREAK_LEVEL_n` kodda YOK; şerit `currentStreak` okur; **sınav:** taban yok, mandal işler (300 zincir + 5 gün → 5 düğüm, 7 tavanda) |
| **Y4 AYNA ≡ KAYNAK** | 8 metin + 3 boş durum EN/TR, 15 kademe (ad+cümle), 4 mantra, merdiven `[1,3,5,8,12]` sunucu bildirimiyle birebir; bilinmeyen anahtar/kimlik kırmızı; sunucu hareketi AKTİF derse kırmızı (taban kırmızı); bildirim yoksa kırmızı (bakılmayan yer yeşil sayılmaz) |
| **Y5 EŞİK TEK KAYNAK** | çekirdek/şerit kodunda literal `25` YOK; şerit `IdentityAppearanceSlot.ustaEsik` geçirir ve slottan başka üye okumaz; `ustaEsik == GILD_THRESHOLD == HAT_DUGUM_MALIYETI`; `registerIdentityMasteryTick` tanımı yerinde |
| **Y6 SATILMAZ** | `SATIS.yasakKodlar` + "LINE DEPTH" hiçbir `.storekit`te yok; kodda `StoreKit/Product./purchase(` yok |
| **Y7 ÖLÇÜSÜZ HAREKET GİRMEZ** | `ÖLÇÜM BORCU` çapası iki dosyada; `withAnimation · .animation( · repeatForever · RDLMotion · Animation. · TimelineView · Timer. · asyncAfter · .transition(` kodda YOK; ham `withAnimation(.easeInOut…)` ASLA |
| **Y8 YÜZEY BAĞLI + DOKUNUŞ** | `LineDepthRail(` `Inventory.codexRow` gövdesinde; `Button` + `minHeight: 44` + `accessibilityHint` + 2 etiket + `.combine`; jest yok; `router/NavigationLink/.sheet/fullScreenCover` yok |
| **Y9 DİL PARİTESİ + [K]** | EN/TR anahtar kümesi eşit, yer tutucu dizilimi eşit; canlı tablolar paketi birebir taşır, yabancı `identity.depth.` anahtarı yok; 3 çoğul iki stringsdict'te ve şeritte kullanılıyor; [K] metinler `Text(verbatim:)` ile basılır ve pakete sızmaz |
| **Y10 YASAK SÖZLÜK** | sunucunun `YASAK_ACILIYET · YASAK_SAKINLESTIRME · YASAK_REFERANS_IP · YASAK_ESKI_AD · YASAK_CIKTI_SOZLUGU · LFA_DONUK_SOZLUGU` listeleri (69 kelime, elle kopyalanmaz) EN/TR + [K] metinlerde 0 isabet (tam sözcük) |
| **Y11 MERDİVEN DÜRÜST** | 5 kademe, ilk düğüm 1, kesin artan; 15 kayıt, 15 tekil ad, her hat merdivenle birebir (+ sınav) |
| **Y12 LFA DONUK** | `LFAStore · LFACore · LFALaser · comboMultiplier · dropRate · scoreBN · omegatsuCombo · quantum · tapZone` kodda yok; çekirdek yalnız `Foundation` içe aktarır |
| **VAKUM** | paket < 10 anahtar · kademe ≠ 15 · yasak < 20 · iddia < 30 · bildirim ayrıştırılamadı (METINLER/KADEMELER/UX/HAREKETLER/HATLAR boş) ⇒ yeşil YALAN |

Çekirdek sınavı: `tools/hat-ocagi/hat_derinligi_sinav.swift` — nöbet her koşumda
`xcrun swiftc -O` ile derler ve çalıştırır (**80 iddia**, her biri yasa etiketli). Derlenmeyen
çekirdek "DERLENMEDİ" basar ve kanıt sayılmaz.

Nöbetin kendi kusuru, aynı gün: ilk sürümde TS nesne ayrıştırıcı `{ }` içeren dize
literallerinde (`cagri: 'RDLMotion.akici(.reveal) { dugum = yeni }'`) `HAREKETLER`i sessizce
BOŞ okudu ve Y4 hareket çelişkisi görülmedi — M0 yeşil, kapı süstü. Ayrıştırıcı dize-farkında
yazıldı, `HAREKETLER` vakum kapısına alındı; ardından çelişki gerçekten yandı ve kaynakta
kapatıldı (§7).

---

## 5 · MUTASYON — `tools/numbers/hat_ocagi_mutasyon.py` → `reports/hat-ocagi-mutasyon-2026-09-11/karne.txt`

Sahne kopyası **depo DIŞINDA** (`mkdtemp`, /var/folders altı — M11 sahnesi `LINE_DEPTH_NODE_PACK`
taşıyan bir `.storekit`, M8 sahnesi ham `withAnimation` üretir; depo içinde kalsalar repo-geneli bir
tarayıcı onları canlı sanırdı) + ÖRTÜ (canlı ağaca yazılmaz; sha256 önce/sonra); her Swift sahnesi
`xcrun swiftc -parse`; çekirdek mutasyonlarını nöbet kendisi derler ("DERLENMEDİ" = kanıt değil).

| # | yasa | mutasyon | beklenen |
|---|---|---|---|
| M1 | Y2 | çekirdek: satın alınan katkı da altın giyer | 🔴 Y2 (sınav) |
| M2 | Y2 | şerit: bought cümlesi `brandGold` (ikinci altın) | 🔴 Y2 |
| M3 | Y3 | çekirdek: `max(paidTierTabani, currentStreak)` | 🔴 Y3 (+ sınav) |
| M4 | Y3 | çekirdek: mandal kalkar `let acik = hak` (ad değişmez) | 🔴 Y3 (yalnız sınav) |
| M5 | Y4 | EN paketi: reset cümlesi sapar | 🔴 Y4 |
| M6 | Y10 | çekirdek: COLD IRON → COLD FORGE | 🔴 Y10 + Y4 |
| M7 | Y5 | şerit: `maliyet { 25 }` | 🔴 Y5 |
| M8 | Y7 | şerit: `withAnimation(.easeInOut(duration: 0.3))` | 🔴 Y7 |
| M9 | Y8 | şerit: `minHeight: 30` | 🔴 Y8 |
| M10 | Y1 | şerit: görünür `fuel` cümlesi silinir | 🔴 Y1 |
| M11 | Y6 | `.storekit` sahnesine `LINE_DEPTH_NODE_PACK` | 🔴 Y6 |
| M12 | Y11 | çekirdek: `[1,3,5,8,8]` | 🔴 Y11 (+ Y4, sınav) |
| M13 | Y9 | TR paketinden anahtar silinir | 🔴 Y9 |
| M14 | Y8 | Inventory: şerit sökülür | 🔴 Y8 |
| M15 | Y12 | çekirdek: `"LFAStore"` sembolü | 🔴 Y12 |
| K1 | — | çekirdek yerel ad değişir (davranış aynı) | 🟢 kalır |
| K2 | — | şerit YORUMUNDA yasak sözcükler | 🟢 kalır |

**Sonuç:** bkz. §5.1 (karne özeti, koşum çıktısından yapıştırıldı).

### 5.1 Karne özeti (2026-09-11 koşumu — sahne depo dışında, `reports/hat-ocagi-mutasyon-2026-09-11/karne.txt`)

```
M0 (temiz, CANLI ağaç) → çıkış 0  [✅ yeşil]
✅ M1  Y2  · kırılan=['Y2']            ✅ M9  Y8  · kırılan=['Y8']
✅ M2  Y2  · kırılan=['Y2']            ✅ M10 Y1  · kırılan=['Y1']
✅ M3  Y3  · kırılan=['Y2','Y3']       ✅ M11 Y6  · kırılan=['Y6']
✅ M4  Y3  · kırılan=['Y3']            ✅ M12 Y11 · kırılan=['Y11','Y4']
✅ M5  Y4  · kırılan=['Y4','Y9']       ✅ M13 Y9  · kırılan=['Y4','Y9']
✅ M6  Y10 · kırılan=['Y10','Y4']      ✅ M14 Y8  · kırılan=['Y8']
✅ M7  Y5  · kırılan=['Y5']            ✅ M15 Y12 · kırılan=['Y12']
✅ M8  Y7  · kırılan=['Y7']
✅ K1 KONTROL · çıkış 0   ✅ K2 KONTROL · çıkış 0
hepsi swiftc -parse OK · CANLI SHA-256 önce = sonra · SON (canlı ağaç) → çıkış 0
✅ MUTASYON SINAVI TAM: 15 mutasyon kendi yasasını kırdı, 2 kontrol yeşil kaldı,
   hepsi geçerli Swift, canlı ağaç el değmedi.
```

M4 dikkate değer: mandal `let acik = hak` olunca hiçbir metin/sembol değişmiyor — yalnız
ÇALIŞAN sınav yakalıyor ("300 zincir + 5 gün → 5 düğüm" düşer). Regex nöbeti bunu göremezdi.

**Sunucu karnesi (bu tur yeniden koşuldu, bildirim değiştiği için):**
`tools/nobet/hat-ocagi-mutasyon-karnesi.txt` — M0 47/47 · M1–M8 kendi §'ünde kırmızı ·
KONTROL yeşil · sha `8bef033405b192fc` önce = sonra · **KARNE ✅ TAM**.

---

## 6 · ALMADIKLARIMIZ — kopyalama değil ilke-çıkarma

| referansta | almadık, çünkü |
|---|---|
| "Fighting Heart" adı · pentagram düzeni · Conqueror/Sheltered/Vicious/Harmonious · element ikonografisi | IP taşınmaz; alınan tek şey **aileye yatırım + tavanı açan merkez + bedelsiz geri alma** mekanizmasıdır (nöbet Y10 `YASAK_REFERANS_IP` ile tarar) |
| Düğüm doğrudan HP/ATK/DEF/Crit verir | bizde bu donuk mekaniğe (combo/drop/tier/sıralama/quantum/pasif) dokunmak olurdu ve sıralamayı çiğ APS olmaktan çıkarırdı ⇒ çıktı yalnız kimlik/kanıt; sıralama satırı değişmez |
| Düğüm parası üst barda satın alınabilir | yakıt yalnız oynayarak akar — pakete konmaz, teklif rayında görünmez, abonelik kademesine yazılmaz (Y6) |
| Ücretli Recall/respec | "yanlış yapma korkusu"nu paraya çevirmek sahte kıtlıktır; ayrıca respec satışı reforge'u pay-to-win kapısına çevirirdi ⇒ geri alma bedava VE yapısal (türev), ekranda yazılı |
| Tavan paketi / seviye satın alma | tavan yalnız streak günü; `signalLevel` abonelikle 4 döndüğü için tavan OLAMAZ (`paidTier === 4`) |
| Asimetrik giriş bedeli (50 ↔ 280 — "geri kalmış hattı ucuzlat") | sahte kıtlığın yumuşak hâli; üç hat aynı kuralla |
| Dördüncü/beşinci hat | 3 hat kodda kayıtlı ("ikinci bir liste yazılmadı, bilerek" mührü); yeni hat yeni relic ailesi = ayrı karar |
| Adayın önerdiği ekonomik ödüller (sefer hasat oranı · market dağıtım bandı · günlük görev kesesi) | giriş bileti Gold'la alınıyor → Gold gerçek parayla → çarpan gerçek parayla alınmış olurdu; kozmetik mührü ("o parça 'stat vermez' cümlesini görmeden satılırdı") delinirdi ⇒ REDDEDİLDİ, `YASAK_CIKTI_SOZLUGU` ile taranır |
| Kademe kutlaması overlay'i (şimdilik) | taban kırmızı + kutlama tetikleri bu turda başka hatta — gramer yazıldı, tetik bağlanmadı (PARK) |

---

## 7 · Dürüstlük notları

- **Trafik ~0.** Kanallar prod'da kurulu ve bayraksız ama uygulama yayında değil; "canlıda
  çalıştı" yazılmıyor. Bu her kanal için aynıdır, ayırt edici değildir.
- **Üçüncü kopya duruyor:** `ItemStageView` "\(m)/25" dizesini ELLE basıyor (bilinen ayrışma
  riski, sunucu bildiriminde de yazılı). Bu tur dokunulmadı — o dosyaya başka bir hat
  (`kunye-uc-blok`) aynı anda montaj yapıyor; sıra o hatta.
- **Sunucu bildirimi bu tur üç yerde değişti** (kural iki yerde durmasın diye kaynakta):
  ① `hareket.dugum-varisi` AKTİF → **PARK-OLCUM** (taban kırmızı, sebep yazılı);
  ② `derinlik-supurmesi` / `kademe-kutlamasi` park sebepleri "taban ölçümü YOK" diyordu —
  taban artık VAR ve KIRMIZI, sebepler sayısıyla güncellendi (M7 çapası da);
  ③ `ux.derinlik-sayfasi` / `ux.katki-listesi` "sayfa" → "CODEX satırının içinde".
- **Sunucu testi iki yerde düzeltildi:** §9 "en az bir AKTİF" şartı, **her park sebebi ölçülmüş
  bir sayı (fps / ms/s) taşıyorsa** hepsi-park hâline izin verir ("ölçmedim" ile "ölçtüm,
  kırmızı" aynı şekle sahip olamaz); §1 `/STREAK/` ALT DİZESİ komşu hattın
  `STREAK_MILESTONES_ENABLED` bayrağında (F04 THE ROAD, `59950f2`) yanlış sebeple kırmızı
  yanıyordu — o bayrak basamak törenini kapatır, `currentStreak + 1`i değil. Regex kanal
  kapısı ADLARINA daraltıldı ve çağrı yerinin bayrak sarmalında olmadığı ROL olarak eklendi.
  Her iki düzeltme sonrası 47/47 ve sunucu mutasyon karnesi yeniden TAM.
- **Derleme kanıtı:** çekirdek + sınav `xcrun swiftc -O` ile derlenip koştu (80/80); şerit
  `swiftc -parse` OK; **tam Xcode derlemesi `** BUILD SUCCEEDED **`** — Xcode 26.6 (17F113),
  scheme `CryptoHighway`, Debug, `generic/platform=iOS Simulator`, ayrık derived data
  `build/HatOcagiDD` (2026-09-11 gecesi; komşu hattın eşzamanlı `Inventory.swift` değişiklikleri
  de o derlemenin içindeydi). Bu makinede `xcodebuild` yalnız
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer` ile erişilebiliyor; aktif
  geliştirici dizini CommandLineTools — global seçim DEĞİŞTİRİLMEDİ. Cihaz karesi YOK
  (sim/cihaz kurulumu Reader ritmi: "telefona attım, bak" ⏸).
- **Dizeler:** 14+3 anahtar canlı tablolara önceki geçişte inmişti (`hat_ocagi_dizeleri.py`,
  idempotent); bu tur nöbet Y9 canlı tabloyu paketle eşitledi. Kanonik kaynak paket dosyasıdır;
  `Localizable.strings` bu turda başka hatlar tarafından TAM DOSYA yazılıyor — kayıp olursa
  uygulayıcı yeniden koşulur, elle yazılmaz.
- **`Inventory.swift` eşzamanlı düzenleniyor:** ben `codexRow`a 7 satırlık tek bir blok ekledim; sonraki ölçümde aynı dosyada F21.6 ENVANTER HARİTASI hattının değişiklikleri de belirdi (`harita.oku()`, `remainingCatalogSection` → `lockedCatalogGrid`). Beklenmedik değişiklik kuralı gereği DOKUNULMADI; toplu commit atan ana oturum iki hattın satırlarını aynı dosyada bulacak. Nöbet Y8 yalnız `LineDepthRail(`in `codexRow` gövdesinde olmasını ölçer.
- **Nöbet suiti (`tools/nobetler.sh`) bu turda KAPIDA:** keşif, düz metinde `sys.exit(main())`
  arayıp `*_mutasyon.py` adlı dosyada bulursa suiti kırmızıya çeker. İlk sürümümün
  DOCSTRING'i deseni "taşımıyorum" diye anıyordu — yorum kodu taklit etti, yakalandı, cümle
  desensiz yazıldı (0 isabet). Aynı kapıda **komşu hattın** `tools/numbers/unvan_muhru_mutasyon.py`
  (satır 297, yorum) hâlâ deseni tek parça taşıyor; o dosya benim değil, dokunulmadı — suit o
  düzelene kadar hiçbir nöbeti koşturmuyor. Bu nöbet tek başına koşuldu: ✅ 12 yasa · 14 anahtar ·
  80 iddia.
- **Reader'a giden soru yok.** Copy/ton/eşik/adlandırma SKILL yetkisinde; tavan/ödül kararı
  ölçümle verildi. Veto açık: hüküm gelirse kademe adları ve `identity.depth.*` dizeleri
  pakette tek yerden döner.

---

## 8 · Dosyalar

| dosya | rol |
|---|---|
| `CryptoHighway/Components/Identity/HatDerinligiCekirdegi.swift` | YENİ — saf çekirdek (Foundation), [K] kademeler + mantralar |
| `CryptoHighway/Components/Identity/LineDepthRail.swift` | YENİ — CODEX okuma şeridi (hareket yok, tek Button) |
| `CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift` | 1 çağrı + yorum: `LineDepthRail(hat: set, items: userVM.userItems)` (`codexRow`, devre çizgisinin altı) — ⚠ aynı dosya bu turda **başka bir hat** (F21.6 ENVANTER HARİTASI: `EnvanterHaritasiStore`, `lockedCatalogGrid`) tarafından da düzenleniyor; diff'teki öteki satırlar onların, dokunulmadı |
| `tools/hat-ocagi/hat_derinligi_sinav.swift` | YENİ — çalışan sınav (80 iddia, yasa etiketli) |
| `tools/numbers/hat_ocagi_guard.py` | YENİ — nöbet (12 yasa + vakum, ÖRTÜ'lü) |
| `tools/numbers/hat_ocagi_mutasyon.py` | YENİ — 15 mutasyon + 2 kontrol, sahne kopyası |
| `reports/hat-ocagi-mutasyon-2026-09-11/karne.txt` | karne (diskte, artımlı) |
| `ContentPacks/hat-ocagi-strings.{en,tr}.strings` · `tools/i18n/hat_ocagi_dizeleri.py` | önceki geçişten (kanonik blok + uygulayıcı) — bu tur dokunulmadı |
| `ContentPacks/hat-ocagi-content-pack.md` | bu belge |
| sunucu `src/content/hat-ocagi/hat-ocagi.icerik.ts` · `tests/icerik/hat-derinligi-nobet.test.ts` · `tools/nobet/hat_ocagi_mutasyon.py` · `tools/nobet/hat-ocagi-mutasyon-karnesi.txt` | §7'deki düzeltmeler (kusak-0 worktree, commit ATILMADI) |
