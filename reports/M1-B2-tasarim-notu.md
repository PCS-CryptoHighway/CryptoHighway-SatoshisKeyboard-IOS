# M1-B2 · Tasarım notu — SK kabuğu (üst çubuk · ray satırı · beş dünya · çekmece)

> Dal: `sk-b2` (`sk` @ `1f6c6085`'ten). **`sk`ye birleştirme yok** — hükmü Reader verir.
> Bu belge KOD DEĞİL, karar belgesidir. "İlerle" gelmeden ürün kodu yazılmaz.

## 0 · Girdi ve sınır

**Girdi:** plan §0.3 (alt navigatör · her tabda pil + ray · raylar · terminoloji · rol
kuralları), M0 taslağı (`M0/build/parts/chrome.js`, `rails.js`, `notebook.js` ve
`M0/m0/ch-sk-m0.html` içindeki CSS; yerel sunucu `M0/README-M0.md`), B1'in token
katmanı (`SKTema` · `TemaYonetici` · `RDLYaziRolu` · `RDLOlcu`), bugünkü kök
(`View/MainTabView.swift` 2.054 satır · `Components/MainTab/SideMenuView.swift` 1.125 ·
`Coordinators/AppCoordinator.swift` 597).

**Girdi DEĞİL:** eski ajanın anatomi ve yerleşim belgeleri (CLAUDE.md, 2026-09-21).
Ölçüler taslaktan ve bugünkü koddan okundu; hiçbir sayı hatırlanarak yazılmadı.

## 1 · Bugünkü kök — ölçüldü, iddia edilmedi

| ölçü | bugün | nereden |
|---|---|---|
| `MainTabView` gövdesi | tek ifade değil; Xcode 27 tip denetleyicisi vazgeçtiği için **`let` duraklarına** bölünmüş (`kok` → `katman1` → …) | dosya başlığı, hüküm 21.259 |
| kökteki `@EnvironmentObject` | **2** (`router`, `disclaimerVM`); üçü 2026-08-22'de söküldü | `kok_gozlem_guard` her birinin **en az bir property** okumasını şart koşuyor |
| görünür sekme | **3** (`.streak` = LFA · `.main` = Activity · `.pro`), `showLfaTab`/`showActivityTab` false | `MainTabView:230-240` |
| çekmece | `SideMenuView`, kök `ZStack`'in **kardeşi**, `@State showSidebar` + `.environment(\.openSidebar)` kapanışı | `MainTabView:574`, `:~560` |
| yasak | kökte **yeni reaktif kaynak yok** (build 214); `overlayPreferenceValue`/`anchorPreference` **kökte yasak** — cihazda AttributeGraph donması, simülatör tolere ediyor | `tools/perf/root_purity_guard.py` |
| perf tabanı | **cihaz kapısı**: min fps ≥ 110, hitch ≤ 5 ms/s; bugünkü taban **kırmızı** (min 107 · 14,5 ms/s) | `karne/perf-taban-2026-08-22/OLCUM.md` |

Son satır bu adımın en sert kısıtıdır: **taban zaten kırmızı.** Yeni kabuk onu
kötüleştirirse bunu ölçüyle görmek zorundayız.

## 2 · M0 taslağından çıkarılan sözleşme (sayılar taslaktan okundu)

**Üst çubuk** (`chrome.js` SEMBOL `topbar()`): yükseklik `h-12`, iç boşluk `px-2.5`,
aralık `gap-2`. Soldan sağa: `≡` (çekmece) · avatar 24 px yuvarlak · sonra sağa
yaslı, yatay kaydırılabilir şerit: `GUIDE ✓` (ince çerçeve) · `$` · `gold` · `H2O`
(veri rengi) · streak (alev + `Day 1`) · sohbet (**`ranked-terminal`de yok** — "Ranked
sessiz") · zil + sayı rozeti. Her kalem kendi `data-info-id`'sini taşıyor (ⓘ hattı B3).

**Ray satırı** (`rails.js` SEMBOL `modePill` + `rail pill`): `border-t`, `px-3 py-1`,
`flex items-center gap-0.5`, yatay kaydırma. İçerik sırası **pil → ⓘ → 1 px ayraç →
çipler**:
- **pil**: `role="radiogroup"`, `rounded-md border border-line p-0.5`; her seçenek
  `px-2 py-0.5`, **10 px · 700 · 0,20 em · büyük harf**, seçili olan dolu (`bg-amber
  text-ink`), öteki soluk. → `RDLYaziRolu.rozet`/`.tus` ailesiyle birebir örtüşüyor.
- **ⓘ**: 16 px daire, soluk çerçeve, mono 10 px, **opaklık %40** (§0.3 rol tablosu).
- **çip**: `px-2 py-1`, **11 px · 0,15 em**, seçili olan `bg-amber/10 text-amber`.

**Alt navigatör** (`ch-sk-m0.html` CSS `.tabbar.five`): `position:absolute; left/right
10px; bottom 20px; height 62px; border-radius 32px; backdrop-blur 16px`, ikon 20 px,
etiket 10 px. **Bu şekil iOS 26'nın kendi yüzen tab bar'ıdır** — taslak onu taklit
ediyor. Yani native `TabView` bunu bedavaya veriyor; ikinci bir çubuk yazılmaz.

**Pil seçenekleri** (`rails.js` SEMBOL `PILL`): `left` FUN | RANKED · `mid` LESSONS |
DŌJŌ · `kb` WORKSHOP | LEGEND · `sig` SIGNALS | SK·AI · `right` BTC | ETH | SOL.
⚠ Bunların dördü plan §0.4'te **h.43 · ÖNERİ**, KARAR değil (§3.4'e bak).

**Raylar** (§0.3 + `rails.js`): Fun `TERMINAL · ARCADE · MANIPULATION · EVENTS` ·
Ranked `TERMINAL · PVP · LSA` · Lessons 7 çip · Dōjō 5 · Workshop 6 · Legend 4 ·
Signals 3 · SK·AI 3 · Pro 26.

**Tuş davranışı** (`chrome.js` SEMBOL `tabPress`): başka dünyanın tuşu → o dünyanın
kökü. Kendi tuşu → (1) tepede değilsen **tepeye**, (2) tepedeysen: `left` çekmece,
`mid` train↔lfa geçişi, `right` Pro'daysan **coin döngüsü**.

## 3 · Kararlar

### 3.1 KARAR — SK kabuğu `MainTabView`in içinde bir dal DEĞİL, **ayrı bir kök**

**Alternatif A — `MainTabView` içinde dal.** Kök gövdeye `if kabuk == .sk { … }
else { … }` konur; beş sekme, ikinci çekmece kardeşi ve SK üst çubuğu aynı dosyada
yaşar.
- *Artı:* tek kök, tek `@State`, ortak overlay/tören zinciri (≈50 halka) bedava gelir.
- *Eksi 1 — tip denetleyicisi:* bu gövde bugün **zaten** `let` duraklarıyla ayakta
  duruyor; Xcode 27 aynı dosyada bir kez pes etti. İki sekme + bir kardeş + bir dal
  eklemek o bütçeyi ikinci kez zorlar ve hata **eklediğim satırda çıkmaz**, zincirin
  rastgele bir yerinde çıkar (kayıtlı ders: hata 834'ten 906'ya kaydı).
- *Eksi 2 — "Classic değişmemiş" iddiası ölçüme kalır:* dosya değişir, yapı değişir;
  Classic'in aynı kaldığını ancak kare karşılaştırmasıyla *umut ederiz*.
- *Eksi 3:* kökü okuyan nöbetler (`kok_gozlem_guard`, `root_purity_guard`,
  `sayfa_kenari`, `kok_kabuk_normalize_guard`) hepsi bu dosyayı ölçüyor; dal ikisini
  birden ölçmek zorunda kalır, yani **nöbetlerin kendisi bulanır**.

**Alternatif B (SEÇİLDİ) — `SKKokKabuk` ayrı bir kök; seçici `AppCoordinator`.**
`startMainFlow()` bugün `MainTabView()`i kurup 25 `environmentObject` enjekte ediyor.
Aynı enjeksiyon listesi ile `KabukModu.aktif == .sk` ise `SKKokKabuk()` kurulur.
- *Artı 1:* **`MainTabView.swift`da tek satır değişmez.** "Pro temasında Classic kabuk
  değişmemiş" iddiası bir ümit değil, `git diff --stat`tir. Kabul ölçütü yapısal olarak
  karşılanır.
- *Artı 2:* SK kökü kendi tip denetleme bütçesine doğar; Classic'in bütçesine hiç
  dokunmaz.
- *Artı 3:* kökü ölçen nöbetler ikiye ayrılabilir; SK kökü için aynı kuralların **kendi
  nöbeti** yazılır (`sk_kok_saflik_guard`), Classic'inki bozulmaz.
- *Eksi (bilerek kabul edildi):* ortak tören/overlay host'ları (LFA Onegetsu, Achievement,
  Drop, AccountLink, Coachmark köprüsü…) SK kökünde **B2'de YOK**. B2'nin teslimi
  kabuktur; törenlerin iki kökte paylaşılması M1-E'nin işi ve ayrı bir karardır. Bu
  eksiklik raporda ve DURUM'da adıyla yazılır — "yapıldı" denmez.
- *Eksi 2:* iki kök arasında kod ikizleşmesi riski. Sınır: ikizleşen tek şey `TabView`
  iskeletidir; `NavigationStack` + `withRouterDestinations` + `MainFlowRouter` **aynen
  paylaşılır**, ekranların hiçbiri kopyalanmaz.

**Sorunun cevabı — çekmece köke nasıl bağlanır?** Bağlanacağı kök `SKKokKabuk`tur ve
oraya `MainTabView`in kendi kazandığı disiplinle bağlanır:

```
ZStack {
    TabView(selection: …) { beş dünya }      // her dünya: NavigationStack + SKKabuk
    SKCekmece(isShowing: $cekmeceAcik)       // KARDEŞ, overlay değil, sheet değil
}
.environment(\.skCekmeceAc, { cekmeceAcik = true })
```

Yani: **tek `@State Bool`**, açılış bir **Environment kapanışı** (gözlem değil),
çekmece bir **ZStack kardeşi**. Bu üçlü `SideMenuView`in bugünkü bağlanma biçiminin
birebir aynısıdır — kökte sıfır yeni reaktif kaynak.

**Reddedilen: `.sheet` / `.fullScreenCover`.** Üç sebep, üçü de yazılı: (1) kökün
gövdesine reaktif bir modifier ekler — `root_purity_guard` başlığındaki cihaz donması
tam olarak "TabView içindeki bir gövdeye reaktif modifier" desenidir; (2) sol kenardan
sürükleyerek kapatma geometrisi sheet'te yok; (3) sheet sistem kabuğu taşır ve yüzen
tab bar'ın üstünü örtme sırası bizim değil sistemin kararı olur.

### 3.2 KARAR — pil/dünya durumu kökte değil, dar bir store'da

**Alternatif A:** durumu `@State` olarak SK köküne koymak. Ray satırı yaprak olduğu
için her pil dokunuşunda **kök gövdesi** yeniden değerlendirilir; bu, build 214'te
ödenmiş bedelin aynısıdır.

**Alternatif B (SEÇİLDİ):** `SKKabukDurumu: ObservableObject` — `mod` (fun/ranked),
`altPil[.train/.keyboard/.signal]`, `coin`. `AppCoordinator`da bir kez enjekte edilir
ve **yalnız yapraklar okur**: `SKRaySatiri`, `SKCekmece`, `SKUstBar`. **SK kökü bu
nesneyi okumaz.** Emsal aynı depodan: `CoachmarkBridge` ve `OmegatsuTransparencyModifier`
kendi `@EnvironmentObject`unu modifier gövdesinde okur, kök gövdesi ellenmez.
Kalıcılık `UserDefaults`tan **senkron** okunur (kökün `@AppStorage` sayısı artmaz).

Sekme seçimi zaten var olan `MainFlowRouter.activeTab` / `selectedBottomTab` üzerinden
yürür; ikinci bir gerçeklik yaratılmaz.

### 3.3 KARAR — kabuk her dünyanın **kök ekranına** takılır, TabView'ın üstüne değil

**Alternatif A:** üst çubuk + ray `TabView`in dışında, kök `VStack`te tek örnek.
- *Artı:* tek örnek, tek abonelik.
- *Eksi:* her sekmenin kendi `NavigationStack`i var; kökte duran çubuk **itilen derinlik
  ekranlarında da kalır**. Bugünkü CH'de üst çubuk ekranın içindedir (`HeaderView`
  `ActivityView`in ilk bloğu) ve M0'ın katman dili de öyle: üst çubuk + ray **dünyanın
  kökünün** parçası, gövde kartları altında kayar.

**Alternatif B (SEÇİLDİ):** `SKKabuk` bir `ViewModifier`; her dünyanın kök ekranına
`.safeAreaInset(edge: .top) { SKUstBar(); SKRaySatiri() }` olarak takılır. Beş örnek.
- *Artı:* native `TabView` hiç bozulmaz, `KuculenSekmeCubugu` (tab bar küçülmesi) olduğu
  gibi çalışır, derinlik ekranı kendi başlığını taşır, ray o dünyanın rayıdır.
- *Eksi:* beş örnek = beş abonelik → §5'teki 120 Hz kapısı. Çare orada.

### 3.4 Tuş sözleşmesi — plan ile taslak çelişiyor, plan esas alındı

| dünya | sol etiket | kök ekran | kendi tuşu |
|---|---|---|---|
| `fun/ranked` | **modun adı** (FUN ↔ RANKED) | Fun/Ranked Terminal | çekmece |
| `train` | Train | Train | çekmece |
| `keyboard` | Keyboard | Inventory (klavye = karakter) | çekmece |
| `signal` | Signal | Signal | çekmece |
| `pro` | Pro | Pro | **coin döngüsü** BTC → ETH → SOL |

Çelişki ve hükmü: M0 taslağının `tabPress`i `mid` tuşunu train↔lfa **geçişi** yapıyor;
§0.3 ise "bulunduğun dünyanın tuşuna basınca çekmece açılır" diyor. §0.3 KARAR,
taslak resimdir → **çekmece.** Train'in LFA'ya geçişi zaten Dōjō pilinin ve `LFA`
çipinin işi; bir davranışı iki yere koymayız.

### 3.5 Kabuk anahtarı B2'de oyuncuya görünmez

`KabukModu` (`classic` | `sk`), **varsayılan `.classic`** — yani bu adım bittiğinde
uygulamayı açan hiç kimse için hiçbir şey değişmez. SK kabuğu `-sk_kabuk sk` başlatma
argümanı ve `UserDefaults` anahtarıyla açılır (B1'in `-sk_tema` emsali). Oyuncuya
görünen üç anahtar (Ayarlar › Mode · 2.0 ilk açılış kartı · çekmece tepesi) **M1-B4'ün
işi**. Bu, "Classic değişmemiş" kabulünün ikinci güvencesi.

## 4 · Tip denetleyicisi riski

**Risk nerede:** Xcode 27 bu depoda bir kez pes etti ve hata *eklenen satırda değil*
zincirin toplam yükünde çıktı. Beş sekmeli bir `TabView`, her biri `NavigationStack` +
`tabItem` + `badge` + `tag` + `toolbar` taşıyor; tek gövdede yazılırsa aynı duvar.

**Önlem (kuralın kendisi, umut değil):**
1. Her dünya **kendi `struct`ı**: `SKDunyaSekmesi` bir `SKDunya` alır, `NavigationStack`,
   `tabItem`, `tag`, `badge` onun içinde. SK kökünün gövdesinde `ForEach(SKDunya.allCases)`
   tek satır kalır.
2. Kabuk bir `ViewModifier`; gövdesi ayrı `struct`larda (`SKUstBar`, `SKRaySatiri`).
3. Çekmece tek kardeş; içeriği `SKCekmece` dosyasında.
4. Gerekirse B1'in `let` durağı deseni aynen uygulanır.

**Ölçü:** her alt adımda `swiftc -Xfrontend -warn-long-expression-type-checking=300`
ile derleme; 300 ms'yi aşan ifade **uyarı olarak görünür** ve rapora yazılır. "Derlendi"
bir ölçü değildir; **ne kadar sürede** derlendiği ölçüdür. Taban B2.1'de alınır.

## 5 · 120 Hz riski

| risk | neden | önlem | nasıl ölçülür |
|---|---|---|---|
| **beş üst çubuk canlı** | `TabView` bütün sekme yığınlarını canlı tutar | animasyonlu parçalar (streak alevi) **yalnız seçili dünyada** koşar; `FrameRatePump.iste` kapısından geçer | `CHW_FPS=1` HUD · `hitchYuzeySay` alanı hangi yüzeyde takıldığını yazar |
| **bakiye yayını × 5** | `$ · gold · H2O` `userVM`den gelirse her tik beş çubuğu birden geçersiz kılar | üst çubuk dar bir store'dan okur; yalnız **değer değişince** yayın (emsal: `lfaLastChainTs`, `PriceStore.yayinSayaci`) | yayın sayacı önce/sonra |
| **ray = yatay ScrollView × 5** | beş kaydırma görünümü | ray içerikleri **saf değer** (`[String]`), gövde hafif; ölçülene kadar `LazyHStack` kullanılmaz | HUD hitch adresi |
| **çekmece sürükleme** | her karede `@State` yazımı kök zincirini geçersiz kılabilir | `SideMenuView`in kanıtlanmış deseni: `.animation(nil, value: dragOffset)` + **yayınsız** bayrak sınıfı | HUD, çekmece açık/kapalı |
| **AttributeGraph** | kökte preference/anchor deseni cihazda donduruyor, **simülatörde görünmüyor** | SK kökünde aynı yasak; `root_purity_guard`ın ikizi SK kökü için yazılır | nöbet + mutasyon |

**Dürüst sınır — `perf_sample` hakkında.** `perf_sample` HUD açıkken 30 sn'de bir
düşen bir telemetri örneğidir ve **KAPI-1 bir CİHAZ kapısıdır**: `OLCUM.md`nin kendi
hükmü "Debug/simülatör örnekleri hükümden DÜŞÜLDÜ" diyor. Yani bu oturumda
alabileceğim şey **simülatörde, aynı sahnede, önce ve sonra** okunan `min fps` /
`hitch ms/s` çiftidir; bu bir **fark ölçüsüdür**, kapı değil. Kapının cihaz yarısı
Reader'ın telefonunda alınır (reçete `OLCUM.md`de yazılı, değişmiyor). Rapor iki sayıyı
da **ayrı başlıklar altında** yazar; simülatör sayısı "kapı yeşil" diye sunulmaz.

## 6 · Kare kapısı — bir engel ve önerilen çözüm

Kabul "beş dünya × pil tarafı simülatör kareleri" istiyor. Ölçülen engel:
`startMainFlow()` yalnız `SessionManager.phase == .signedIn` olunca koşar; yani kök
kabuk **oturum arkasındadır**. B1'de `scripts/tema-kare.sh` bu yüzden yalnız auth
zincirinin 13 rotasını çekebildi, `sim-probe.sh`ın token yolu ise bu oturuma kapalı
(`secrets/` yasağı, `.claude/settings.json`).

**Öneri (Reader onayına):** DEBUG-only `-kabukProbe` — `AppCoordinator` oturum
beklemeden `SKKokKabuk`u monte eder. Ağa yazmaz, sahte oturum üretmez, sahte veri
üretmez: gövdeler **verisiz** doğar ve "her şey gerçek" kuralı gereği boş/OFFLINE
görünür. Ölçülen şey **kabuktur**; gövde için rapora "ölçülemedi + sebebi" yazılır.
Release'e derlenmez.
Onay gelmezse kareler M1-B5'e kalır ve B2 "kabul yarım" diye kapanır — yeşil yazılmaz.

**Taslak yanı:** aynı kesitler `M0/m0/ch-sk-m0.html` üzerinden (`localhost:8765`,
başsız Chrome, `domtest/` emsali) 393×852'de alınır; rapor yan yana koyar.

## 7 · Açık hükümler (Reader'a)

- **h.43** (açık): `train` / `keyboard` / `signal` / `pro` pil seçenekleri. Taslaktaki
  öneriyle inşa edilecek (LESSONS|DŌJŌ · WORKSHOP|LEGEND · SIGNALS|SK·AI · BTC|ETH|SOL);
  KARAR gelince tek sözlükten değişir.
- **h.44** (açık): ⓘ görünür mü, uzun basış mı. Taslak **görünür** (%40 opaklık) —
  öyle inşa edilecek.
- **h.49 (yeni):** Pro'nun kendi tuşu doğrudan coin döngüsü mü (§0.3 okuması, seçilen),
  yoksa önce çekmece sonra coin mi?
- **h.50 (yeni):** kendi tuşu ilk basışta **tepeye** mi gitsin (M0 `atTop/toTop`),
  yoksa doğrudan çekmece mi (§0.3'ün harfi)? Öneri: M0'ın iki kademesi kalsın —
  liste dibindeyken çekmece açmak oyuncunun beklediği şey değil.
- **h.51 (yeni):** `-kabukProbe` (§6) onaylanıyor mu?

## 8 · Alt adımlar (her biri commit + DURUM satırı)

| adım | iş | kabul |
|---|---|---|
| **B2.1** | `SKDunya` · `SKKabukDurumu` · `KabukModu` · tuş sözleşmesi + nöbet (`sk_kabuk_sozlesme_guard`) | nöbet mutasyonla kanıtlı; tip denetimi tabanı alındı |
| **B2.2** | `SKUstBar` | taslakla ölçü karşılaştırması; rol tablosu (`RDLYaziRolu`) dışında ham değer yok |
| **B2.3** | `SKRaySatiri` (pil + ⓘ + ayraç + çipler) | beş dünyanın ray listesi §0.3 ile birebir; pil rayı değiştiriyor |
| **B2.4** | `SKKokKabuk` (beş dünyalı native TabView) + `AppCoordinator` seçici | BUILD SUCCEEDED; `MainTabView.swift` diff **0 satır** |
| **B2.5** | `SKCekmece` (not defteri; §0.3 rayları + arşiv Ek D yerleşimi, yalnız o başlık grep'lenir) | "rayda olmayan her şey çekmecede" ölçülür: sayım raporu |
| **B2.6** | kareler + perf önce/sonra + rapor | §5 ve §6'daki kanıtlar; eksik kalan her şey adıyla "ölçülemedi" |

## 9 · Dokunulmayacaklar

LFA mekaniği · PnL töreni DNA'sı · dokunulmaz listesi · `MainTabView.swift`
(tek satır bile — §3.1'in hem bedeli hem kazancı budur) · `SideMenuView.swift` ·
bugünkü tema varsayılanı (`.pro`).
