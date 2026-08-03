# TRUE POWER CHAIN — LFA( ItemTerminal( CryptoMarket ) )

_Baş mimar sentezi. Kaynak direktif: The Reader, 2026-08-03 —
**"LFA( ItemTerminal( CryptoMarket ) ) — authenticity is True Power."**
Doktrin çapası: `Doctrine/TRUE_MIND_EDUCATION.md` §11 "ZİNCİRİN YAPISI".
Bu belge üç bağımsız merceğin (kapsama mimarisi / kazanılmış giriş / anlatı ve
yüzey) tek uygulanabilir tasarıma indirgenmiş hâlidir. Her kod iddiası
Read/grep ile doğrulanmıştır; doğrulanmayan hiçbir satır yoktur._

---

## 0. Karar özeti

**Teşhis:** Zincir **ekonomide zaten tam**. Kırık olan **okuma**dır.

Üç mercek birbirinden bağımsız çalıştı ve aynı yere vardı: kapsama kodda
literal olarak yaşıyor (aşağıda üç kanıt), ama oyuncunun gördüğü yüzey üç düz
ada gösteriyor — üç kardeş `NavigationStack`, her geçişte `popToRoot()`, aynı
`ActionSound.tab`, hiçbir yerde "bunun içindesin" demeyen tek bir satır yok.

**Karar: kapsama GÜÇ GRADYANI olarak ifade edilir, KAPI olarak değil.**

Bu formülasyon kilitleme tuzağını yapısal olarak imkânsız kılar: hiçbir yüzey
geri alınmaz, hiçbir gate eklenmez, hiçbir erişim koşullanmaz — dolayısıyla
grandfathering sorusu **hiç doğmaz** (Faz 1–3). Yalnız Faz 4'te server-truth
halka damgası gelir ve orada grandfathering **varsayılan**, istisna değildir
(§3.4).

**Zinciri taşıyan üç yasa (belgenin omurgası):**

| Yasa | Ne yapar | Pay |
|---|---|---|
| **L1 — TÜREV (Derivation)** | İçteki katmanın her güç sayısı, dıştakinin imzasını yanında taşır | %40 |
| **L2 — EŞİK (Threshold)** | Eşikler zaten ekonomik olgu; icat edilmez, **isimlendirilir** ve **kutlanır** | %25 |
| **L3 — OKUMA (Reading)** | Breadcrumb, sigil, renk, ses, tören: kapsama ekranda okunur | %25 |
| **L4 — TEK SAYAÇ (One Counter)** | Üç eğitim tek MOVEMENT defterine yazar (TME) | %10 |

Navigasyon hiyerarşisi **en az** payı alır ve **v1'de reddedilmiştir** (§8, D-1).

**Ek yasa — ZERO LAW (2. Kural'ın kod hâli):** bir sayaç 0 okuyacaksa **rakam
değil KELİME basılır**; sahte 1 de basılmaz. Bugün ihlal var (§1.5).

---

## 1. Bugünkü yapı ve neden zincir kırık

### 1.1 Zincir ekonomide TAM — üç doğrulanmış kanıt

**(a) LFA → Terminal göbek bağı, drop anında kurulur.**
`CryptoHighwayServer/src/features/lfa/lfa.drop.ts:32-59` — `ensureTradePairForItem`
her non-GOLD drop'ta `techNetwork.upsert({ baseItemId, quoteAsset:'ITEM', quoteItemId: GOLD })`
çalıştırır. Bu satır yoksa drop, Terminal'in Owned listesinde **hiç görünmez**.
Kapsama tek satır kod olarak zaten canlı.

**(b) Terminal/LFA → CryptoMarket gücü, tek bir eşyadan türer.**
`CryptoHighwayServer/src/features/leverage/deployment/deployment.service.ts:33-95` —
`KEYBOARD_ITEM_CODE = 'KEYBOARD'`, `CRYPTO_GAME_SLUG = 'crypto'`;
`resolveKeyboardMultiplier` klavye yoksa **403 `KEYBOARD_REQUIRED`** atar,
varsa `leverage = min(level, 11010) + 1` döner. Kullanıcı kaldıracı **elle
seçemez** — kaldıraç tamamen dış halkaların ürünüdür.

**(c) İlk 10k kohortu tam **1x** ile doğar; 1x'in üstündeki her basamak
LFA-türevidir.**
`CryptoHighwayServer/src/features/reward/early-user-reward.service.ts:147-172` —
`KEYBOARD` grant + `userItemEquipment.upsert({ gameSlug:'crypto', slot:1 })`
auto-equip. Kapı doğuştan açık, güç doğuştan **taban**.

Halka kapanıyor: `refinement.service.ts` P1X + GOLD yakar; P1X'in asıl kaynağı
`ActiveMission.craftedP1x` (CryptoMarket PnL) → en iç katman ortadakini besler.

### 1.2 Kırığın tam şekli — ASİMETRİ

| Yön | Canlı rota | Dosya |
|---|---|---|
| İçeriden dışarı (Market acısı → dōjō) | **2 host** | `Components/DojoReturn/DojoReturnCardHost.swift` · `Components/Animations/DojoHandoffHost.swift` |
| Dışarıdan içeri (LFA → Terminal → Market) | **0** | — |

`DojoHandoffHost.swift:114-123` `route()` → `router.streakPath.removeAll(); selectedBottomTab = .streak`.
Auto-present host'ların **hepsi** (`MainTabView.swift:495-538`: FounderPeak,
DojoReturn, DailyReturnScene, IdentityReveal, WelcomeCarousel, SetCompletion,
DoctrineInvestiture) LFA'ya ya da kendi yüzeyine iter; **hiçbiri dışarı çıkarmaz.**

**Zincir zaten geri dönüyor; hiç yola çıkmıyor.** Manşet budur.

### 1.3 Üç sekme yapısal olarak KARDEŞ

`View/MainTabView.swift:283-350` — üç görünür sekme:
`.streak` "LFA" → `LFAPlayView` · `.main` "Terminal" → `NewTerminalView` ·
`.pro` "Pro" → `CryptoView`. Her biri kendi `NavigationStack`/path'ine sahip
(`Routing/MainFlowRouter.swift`), sekme değişiminde `router.popToRoot()`
(`MainTabView.swift:209`). Aralarında prerequisite, breadcrumb, "sonraki
aşama" işareti **yok**.

`MainTabView.swift:115` — varsayılan iniş `.main` (Terminal).
`MainTabView.swift:674-679` — **ömürde bir kez** istisna: `welcomeCarouselPending
&& !firstSessionLanded` → `.streak`. 2. oturumdan itibaren Terminal.

### 1.4 Zaten var olan eşikler (icat edilmeyecek olanlar)

| Halka | Bugünkü doğal eşik | Kanıt |
|---|---|---|
| **I — LFA** | eşik **yok, olamaz** (2. Kural'ın kod hâli) | girişte sıfır koşul |
| **II — ItemTerminal** | ilk non-consumable drop'a kadar Owned listesi **yapısal olarak boş** | `lfa.drop.ts:32-59` |
| **III — CryptoMarket** | BARBELL duruşu + KEYBOARD eşyası | `View/Main/Terminal/CryptoView.swift:183-206` · `deployment.service.ts:69-76` |

CryptoMarket'te iki eşik iki **farklı cinsten**: BARBELL bir **duruş**
(doktrin §5b), KEYBOARD bir **kazanılmış alet**. Bugün ikisi seri hâlde iki
ayrı ekrana fırlatıyor (`CryptoView.swift:452` → `pushWallet()`;
`NewComponents/Terminal/LongShortSheet/LongShortSheet.swift:84-92` →
`pushCryptoEquipment()`), sıfır anlatı ile.

### 1.5 Doğrulanmış üç kusur (v1'de düzelir)

1. **ZERO LAW ihlali, oyunun en görünür chrome'unda.**
   `NewComponents/Activity/HeaderView.swift:50-59`:
   ```swift
   let streak = p?.currentStreak ?? 0
   Text("\(title) · \(online) ONLINE · STREAK \(streak)d")
   ```
   Yeni oyuncu her ekranın tepesinde **`STREAK 0d`** okur. Doktrin: *"0 yok,
   asla yok… Zihinleri yontulmalı: 0'ı — yani vazgeçmeyi — kafalarında bir
   daha var etmemeleri gerekiyor."* (§4, 2. Kural).

2. **PULSE'ın kırık rotası.** `Model/PulseLedger.swift:41-44` —
   `.dailyReturn`/`.questBoard` → `router.activeTab = .activity`. Bu sekme
   `MainTabView.swift:146` `showActivityTab = false` ile kapalı → **sessiz
   no-op**. Defterin işaret ettiği yüzeyi kabuğun kaldırmış olması tam olarak
   bir kapsama arızasıdır.

3. **Bayat toast copy'si.** `MainTabView.swift` Early Supporter toast'ı
   *"Open the Streak tab to begin."* diyor; bar'da "Streak" adlı sekme **yok**
   (`:292` etiketi `"LFA"`).

---

## 2. Kapsama mimarisi (navigasyon + hiyerarşi)

### 2.1 KAPSAMA YASASI (yazıya geçirilen invariant)

> **İçteki katman, dıştakinin ÜRÜNÜNÜ harcar. Erişim serbesttir; GÜÇ değildir.**

Oyuncu 1. saniyede CryptoMarket'e girebilir. **1x** ile girer
(`LFAViewModel.swift:601-603` — `keyboardLeverage = (cryptoKeyboardLevel ?? 0) + 1`),
ve ekran ona 1011x'in kimin ürünü olduğunu söyler.

### 2.2 L1 — TÜREV: CryptoMarket'in gücü LFA imzalı

Kapsamayı hissettiren **en ağır** kaldıraç, sıfır erişim değişikliği.

**Yeni leaf:** `NewComponents/Terminal/MarketProvenanceLine.swift`
DNA birebir `NewComponents/Terminal/ReforgeTrialBridge.swift` (doğrulandı:
9pt mono, `.colorTextDark.opacity(0.35)`, `tracking(2)`, `allowsHitTesting(false)`,
leaf kendi VM'ini observe eder — CryptoView gövdesi observation ALMAZ).

Kaynak: `ViewModel/LFAViewModel.swift:593` `cryptoKeyboardLevel` +
`SignalViewModel.signalProgress?.currentChainCount`.

```
YOUR EDGE · KEYBOARD +{level} · {level+1}× — EARNED IN {chains} CHAINS
```
Klavye yokken (level nil → leverage 1):
```
YOUR EDGE · 1× — THE DŌJŌ DECIDES THE REST
```

**Mount:** `View/Main/Terminal/CryptoView.swift:215` — `ReforgeTrialBridgeLine()`
satırının hemen altı (doğrulandı: o satır tam orada, aynı dilde).

**Sayı politikası:** keyboard level ve kaldıraç **tam** (kısaltma yok);
`chains` bir efor sayacıdır → ölçeklenebilir.

### 2.3 L3 — OKUMA: kapsama breadcrumb'ı

`NewComponents/Activity/HeaderView.swift:52`:
```swift
let title = router.pageTitle.isEmpty ? "TERMINAL" : router.pageTitle.uppercased()
```
`router.pageTitle` 40 `.pageTitle("X")` callsite + 6 doğrudan set ile
besleniyor (`Components/Common/PageTitleModifier.swift`). Doğrulanmış
başlıklar: `NewTerminalView.swift:232` `"Terminal"`, `CryptoView.swift:513`
`"Crypto Market"`, `LFAPlayView.swift:469` `"LFA Play"`.

**Tek düzenleme, sıfır yeni observation** (`router` zaten `@EnvironmentObject`):
`router.activeTab`'dan kapsama öneki türetilir —

| activeTab | Okunan |
|---|---|
| `.streak` | `LFA` |
| `.main` | `LFA › TERMINAL` |
| `.pro` | `LFA › TERMINAL › MARKET` |
| derin push | `LFA › TERMINAL › MARKET › COIN DETAIL` |

Bu, oyundaki **en ucuz ve en yüksek getirili** kapsama beyanıdır: 40+ ekran,
tek satır.

**Dar ekran kuralı:** tek satır `minimumScaleFactor` ile sıkışacaksa önek
kısalır (`L › T › MARKET`), asla sarmaz. Mevcut `· N ONLINE · STREAK Xd`
kuyruğu korunur.

### 2.4 L3 — Üç yay derinlik sigili

`NewComponents/Activity/HeaderView.swift:394-415` `CompactTitleSigil` —
doğrulandı: private struct, tek `Capsule` 24×1.5, `worn?.accent ?? .brandCyan`,
`onAppear` tek-atış `drawn` sweep-in, `repeatForever` **yok**.

Bu kapsül **3 eşmerkezli yay** olur: dış = LFA bugün hareket etti, orta =
Terminal, iç = Market. Her yay kendi halkasının renginde (§5.2). Mevcut
tek-atış draw-in korunur, yeni animasyon eklenmez.

- **Taban 1:** dış yay **her zaman** çizilir (istemek sıfırlanamaz).
- Hiçbir yayda rakam basılmaz — yay ya yanar ya sönük durur (6. Kural:
  performans sırasında sayma yok).
- Kaynak Faz 1'de: `@AppStorage("lfaLastChainTs")` (zaten `MainTabView.swift:67`'de
  var) + iki düşük-frekans gün bayrağı. Faz 3'te TME `TmeDay`'e taşınır.

### 2.5 L3 — Renk içeri doğru teslim edilir

`View/MainTabView.swift:159-173` `currentTabTint` bunu **zaten yapıyor ama
isimlendirmiyor** (doğrulandı):
- `.pro` → `coinBTC`/`coinETH`/`coinSOL` = **pazarın rengi**
- `.main` → `brandGreen`/`brandRed` = **senin kararının rengi**
- default (LFA) → `brandTunes400` = nötr chrome

Tek düzeltme: LFA dalı **kuşanılan doktrin aksanı** olsun
(`@AppStorage("identityAmbienceLine")` → `IdentitySet.accent`, `CompactTitleSigil`
ile aynı kaynak), fallback `brandTunes400`. Okunan merdiven:
**senin rengin → kararının rengi → pazarın rengi.**

**Kural uyumu:** okuma `currentTabTint` computed property'sinin İÇİNDE
imperatif `UserDefaults` ile yapılır — `MainTabView`'e yeni `@AppStorage`
property **eklenmez** (build 214 kuralı korunur).

### 2.6 Sıralama: günün ilk inişi (kilit değil, iniş noktası)

`MainTabView.swift:665-679` — mevcut `firstSessionLanded` bloğunun İÇİ.
Yeni koşul, **yeni reaktif kaynak olmadan** (`lastChainTs` zaten `:67`'de):

> Bugünün zinciri henüz tamamlanmadıysa **ve** bugün henüz dōjō'ya
> inilmediyse (`@AppStorage("dojoLandedDayKey")`) → `selectedTab = .streak`.

- Günde **bir** iniş, exactly-once bayraklı (force-quit'e karşı).
- Tab bar ilk saniyeden itibaren **tam açık**; tek tap'le çıkılır.
- Bugün zaten antrenman yapmış oyuncu **asla** yönlendirilmez.
- Zincir tamamlanınca davranış tamamen bugünküne döner (`.main`).

Doktrin çapası: §11 *"önce odak, sonra ticaret"* + §3 protokol (gün dōjō'da
başlar). **Kilit değil — iniş noktası.** Geri alma yok, erişim kaybı yok.

### 2.7 Yön-ölçekli geçiş hissi

`MainTabView.swift:175-213` `tabBinding` — `hapticFeedback()` ve
`SFXManager.shared.playEnhanced(ActionSound.tab)` zaten orada. Yön,
`:366-374`'teki `order = [.streak, .main, .pro]` mantığından türetilir:
**içeri `.medium`, dışarı `.light`.** İçeri gitmek daha çok tutar.
Yeni ses assetı **yok** (MONEY IN).

### 2.8 Sekme sözlüğü: `Pro` → `MARKET`

`MainTabView.swift:346` `Text("Pro")` → `Text("MARKET")`. Enum tag (`.pro`),
`showProTab`, router alanları, swipe order **hiç değişmez** — tek string.

Gerekçe: "Pro" zincirdeki tek yanlış kelime. Bir ürün katmanı/paywall ima
eder (Apple-review komşuluğu) ve üç sekme içinde **ne olduğunu söylemeyen tek
etiket**. Doktrin adı CryptoMarket; `CryptoView.swift:513` pageTitle'ı zaten
`"Crypto Market"`. → §11 Soru 2 (kanonik isim sözlüğü onayı).

---

## 3. Kazanılmış giriş (hazır-olma kanıtı, yeni/mevcut oyuncu, grandfathering)

### 3.1 Halka sözlüğü — KANONİK

| # | Ad | Katman | Mühür metriği |
|---|---|---|---|
| I | **THE HAND** | LFA (dōjō) | `OMEGATSU_COMPLETE` |
| II | **THE LEDGER** | ItemTerminal | `TRADE_COMPLETE` |
| III | **THE DEEP** | CryptoMarket | `POSITION_CLOSE` (yalnız `MANUAL`) |

Durum sözlüğü: **`OPEN` / `READY` / `NOT_YET`.**
**`LOCKED` kelimesi sözlükte YOKTUR** — hiçbir stringde, hiçbir yorumda.

### 3.2 Hazır-olma sunucuda hangi kanıta bakar

**Demir kural:** hazır-olma sinyali, kapının kendisiyle **aynı predicate**
olmak zorundadır. Bu projede iki kaynak bir kez ayrıştı ve UI yalan söyledi —
`highestEquippedCryptoLeverage` tam bu yüzden kaldırıldı
(`ViewModel/LFAViewModel.swift:606-611`: *"iki kaynak arasında uyumsuzluk
vardı → UI yalan söylüyordu"*). Bu ders bağlayıcıdır.

| Halka | Predicate | Doğrulanmış kaynak |
|---|---|---|
| **I — HAND** | kanıt **aranmaz**; daima `OPEN`, `openedAt = User.createdAt` | 2. Kural: sorgu yok = yanlış-negatif imkânsız |
| **II — LEDGER** | `userItem.findFirst({ userId, item: { consumable: false } }, orderBy: createdAt asc )` | `prisma/schema.prisma:322-344` — `UserItem.createdAt` **var** (`:333`) |
| **III — DEEP** | `userItemEquipment.findFirst({ userId, gameSlug: CRYPTO_GAME_SLUG, userItem:{item:{itemCode: KEYBOARD_ITEM_CODE}} })` | `schema.prisma:347-361` — `createdAt` **var** (`:353`); sabitler `deployment.service.ts:33-34`'ten **import edilir, kopyalanmaz** |

Ring III alt durumları:
- `OPEN` = kuşanılı
- `READY` = KEYBOARD `UserItem` **var ama takılı değil** — tek dokunuş uzakta
- `NOT_YET` = klavye yok

**BARBELL ayrı cinstendir.** `Model/UserWallet.swift` `isBarbellActive =
strategyMode == "BARBELL"`, tüketimi `CryptoView.swift:183-206`. Bir eşya
değil, bir **duruş** (doktrin §5b). Ring III'ün iki ayağı ayrı sunulur:
```
I.  THE STANCE  — Barbell    (duruşa geç)
II. THE HAND    — Keyboard   (kazanılmış aleti kuşan)
```

### 3.3 Eşik kartı — 403 reddi DAVETE dönüşür

Hedef: `NewComponents/Terminal/LongShortSheet/LongShortSheet.swift`
(doğrulandı: `:79-81` `keyboardMissing`, `:84-92` `goToEquipScreen()`,
`:98-106` gövde dalı, `:340-385` `keyboardRequiredCard` + THE ROAD OF THE
KEYBOARD merdiveni `1x/11x/1011x/11011x`).

**(a) Dil.** `:348` `"Keyboard required to trade"` → **`"THE THRESHOLD OF THE DEEP"`**.
Alert başlığı `"Keyboard Required"` → **`"THE HAND IS EMPTY"`**.
`"required"` / `"locked"` sözlükten çıkar. Doktrin kelimesi: **NOT YET.**
`:356` mekanik doğruluk (*"Leverage = Keyboard level + 1 (level 0 = 1x)"*)
**aynen kalır** — dürüstlük + Apple. Üstüne tek isimlendirme satırı:
> *"The Deep does not refuse you. It asks for the hand you trained."*

**(b) Merdiven poster olmaktan çıkıp POZİSYON olur.** `:369-381` bugün 4 durağı
statik çiziyor. Oyuncunun durağı yanar, diğerleri söner — `cryptoKeyboardLevel`
index'inden **her karede türetilir**, yeni `@State` yok, animasyon yok
(Canvas-stateless yasası + idle `repeatForever` yasağı korunur).
Klavye yokken **0 değil 1 yanar**: `YOU ARE HERE · 1`.

**(c) Eksik I. adım karta gelir.** Barbell satırı klavye satırının ÜSTÜNE,
her biri kendi CTA'sıyla (`router.pushWallet()` / `router.pushCryptoEquipment()` —
ikisi de doğrulandı: `MainFlowRouter.swift:209`, `:335`).

**(d) ERİŞİM ARTAR, azalmaz.** `CryptoView.swift:183-206` bugün Barbell
kapalıyken sheet'in **açılmasını** engelliyor (`showBarbellWarning`). Yeni
davranışta sheet **açılır**, içinde iki-adımlı eşik kartı görünür. Bu
bugünden **daha fazla** erişimdir.

**(e) İKİNCİ RET DİYE BİR ŞEY YOKTUR.** `deepOpenedAt != nil && !equipped` →
copy değişir: *"YOUR HAND IS DOWN — pick the keyboard back up."* + tek CTA.
Altındaki 403 (`deployment.service.ts:69-76`) **birebir aynı kalır**; yalnız
anlamı değişir. *"Kimse dışarıda bırakılmaz, en fazla 'henüz değil'"* kuralının
dönen oyuncuya uygulanmış hâli.

### 3.4 Grandfathering — istisna değil, VARSAYILAN

**Yasa: kanıt aranır, asla ŞART KOŞULMAZ.** Dört bağımsız garanti:

**(a) Faz 1–3'te grandfathering sorusu HİÇ DOĞMAZ.** Bu fazlarda tek bir
gate eklenmiyor, tek bir yüzey geri alınmıyor, tek bir erişim koşullanmıyor.
Yalnız okuma, sıralama ve isimlendirme değişiyor.

**(b) Halka durumu asla gerilemez — high-water mark.** Faz 4'teki
`UserRingState.deepestIndex` yalnız `GREATEST(...)` ile yazılır. Emsal DNA
projede zaten var: `tme.service.ts` *"lig YALNIZ YÜKSELİR (GREATEST)"*;
`UserVipStatus` lifetime rank; `UserItem.gildedAt` *"asla geri alınmaz"*
(`schema.prisma:331`).

**(c) İlk okumada geriye dönük damgalama.** `getRingState` mevcut oyuncu için
ilk çağrıda kanıtı geçmişten hesaplar ve `openedAt`'i **gerçek tarihî
damgayla** yazar (`UserItem.createdAt`, `UserItemEquipment.createdAt`).
Hiçbir mevcut oyuncu, aylar önce yaptığı bir şey için `NOT_YET` görmez.
**Grandfathering budur: geçmişleri kanıtın kendisidir.**

**(d) İlk 10.000 zaten Ring III'te doğuyor — bu TANINIR.**
`early-user-reward.service.ts:147-172` (doğrulandı) → `grandfathered = true`,
`deepOpenedAt = UserItemEquipment.createdAt` (kayıt anı). Onlara tören
*"sen geçtin"* demez:
> **"THE ROAD WAS OPENED FOR YOU."** — alt satır: merdiven ve başkalarının onu
> nasıl yürüdüğü.

Grant, atlanmış bir tutorial değil **miras** olarak çerçevelenir: daha güçlü
bir bağ ve tek satır yalan içermez.

**(e) Anlatı ile operasyon iki ayrı büyüklüktür.** Klavye çıkarılırsa Ring III
**anlatıda AÇIK kalır**; 403 bugünkü gibi çalışmaya devam eder. Anlatı geçişi
operasyonel gerekliliği **asla ezmez** — `resolveKeyboardMultiplier` by-pass
edilmez.

### 3.5 Yeni oyuncu için sıralı açılış (sekme kaldırmadan)

1. **İniş** — §2.6 (gün dōjō'da başlar, günde bir, tek tap'le çıkış).
2. **Coachmark motora dokunmadan halka-sıralı olur.** `Components/Tutorial/CoachmarkEngine.swift`
   — coachmark **asla navigasyon yapmaz** (tap = `next()`), yalnız
   **isimlendirebilir**; doktrinin metin kuralı tam budur.
   - `.lfaPlay` son adım (`lfa.score`) body → *"What drops here is traded at the Terminal."*
   - `.terminal` son adım (`terminal.store`) body → *"What you trade here funds the Deep."*
   Motor değişmez; `CoachmarkText.tr` girdileri eklenir. Sıfır risk.
3. **Terminal Owned boş-durumu Ring II eşiğini söyler:**
   `NOTHING OWNED YET — THE LEDGER OPENS ON YOUR FIRST DROP.` +
   *"Complete one Omegatsu."* Hiçbir şey disable edilmez; boş bir listeyi
   tarif etmek ret değildir.
4. **Pro boş-durumu eşik kartı olur, yeni host yok.** `CryptoView.swift:238-243`
   zaten `"No positions found." / "Open a trade position now!"` slot'unu
   tutuyor (doğrulandı; hemen üstünde `:224-234` dürüst hata dalı var —
   **korunur**). Ring III `NOT_YET` iken aynı slot eşik kartını gösterir;
   Ring III açıkken bugünkü metin aynen kalır.

---

## 4. Geçiş seremonileri

### 4.1 Demir kısıtlar (tasarım bunlara göre kuruldu)

- **`AchievementCTA` enum'una case EKLENMEZ.** Doğrulandı: `MainTabView.swift`
  içinde **iki** `switch route { case .orderHub: ... }` bloğu var ve
  **ikisinde de `default` yok** — yeni case ikisini birden kırar.
  → Tüm halka törenlerinde **`ctaRoute: nil`**.
  Doğrulandı: `Components/Animations/AchievementCelebrationOverlay.swift:45-49`
  — *"nil → CONTINUE aynen kalır (tüm diğer achievement'lar sıfır regresyon)"*.
- **Yeni host YOK, yeni pop sistemi YOK.** Kanonik feedback dili RealizePop
  (`Components/Animations/PnLCelebrationOverlay.swift:33` `.realizePop`,
  `:188-198` `RealizePayload`).
- **MainTabView kökene sürekli-reaktif kaynak eklenmez.**

### 4.2 İki vuruş — his, sonra mühür

**1. an — RealizePop (kanonik his).** `RealizePayload` ile `.realizePop` post:
```swift
RealizePayload(
    heroText: "RING II",           // "RING III"
    subtitle: "THE LEDGER",        // "THE DEEP"
    header:   "YOU WENT IN",
    magnitude: .massive,
    tone: .gain,
    accent: <girilen halkanın rengi>,
    sound: .reward,
    duration: 2.0
)
```
`.massive` → `showFinisher` (worn çapraz süpürme) + `titleStamp` (worn unvan
damgası) yolları; doğrulandı `PnLCelebrationOverlay.swift:212-213`.

**2. an — Achievement host (mühür).** `AchievementUnlockPayload` ile
`.achievementUnlocked` post (doğrulandı `AchievementCelebrationOverlay.swift:31-61`):
- `headerLabel: "◇  THE SECOND RING  ◇"` — alan tam bunun için var
  (`:37-40`: *"farklı kategoriler aynı overlay infra'sını reuse ediyor; sadece
  header label değişir"*)
- `isMilestone: true` → milestone yolu (şiddet-ölçekli ses+haptik, uzun dwell)
- `categoryColor:` girilen halkanın hex'i
- `ctaRoute: nil, ctaLabel: nil`
- tagline otomatik worn doktrin sesi → **doktrin kendi kendini konuşur**

Sıralama mevcut `CelebrationExclusion` + `pendingPayload` kuyruğuyla halloluyor;
yeni gate gerekmez. `lfaStore.omegatsuResult` gating kuralı korunur.

### 4.3 Tetik ve DÜRÜSTLÜK KAPISI

| Halka | Tetik | Server kanıtı |
|---|---|---|
| II | LFA drop'undan gelen item'ın ilk MARKET satışı | `market.deployment.service.ts:320-325` — `result.type === 'MARKET'` bloğu (doğrulandı; `tickQuest` yanı) |
| III | `keyboardLevel > 0` ile açılan ilk pozisyon | `ActiveMission.keyboardLevel` snapshot |

**Dürüstlük kapısı (zorunlu, pazarlık dışı):** tören **YALNIZ server-truth
`crossedNow` sinyaliyle** oynar (Faz 4). Faz 1–3'te **hiçbir tören yoktur.**
Cihaz-yerel `@AppStorage` bayrağı bir "ilk" iddiası taşıyamaz: yeniden kurulum
sahte tören doğurur ve aylar önce trade yapmış bir oyuncuya *"ilk"* demek
yalandır. Mevcut oyuncular breadcrumb'ı, sigil'i ve provenance satırını alır —
sahte tören almaz.

### 4.4 Ring II için ayrı tam tören YOK (v1)

İki tören arka arkaya = clutter. Ring II yalnız **İŞARET** alır
(`ItemDropPopup` satırı, §5.3); tam sting yalnız Ring III'te.

### 4.5 Dış-halka dönüşü — ZATEN DOĞRU, DOKUNMA

`Components/DojoReturn/DojoReturnCardHost.swift` (likidasyon → dōjō) ve
`Components/Animations/DojoHandoffHost.swift` (teslim → dōjō). Bunlar
kapsamanın hâlihazırda onurlandırıldığı **tek** yer: iç halkanın acısı seni
dış halkaya götürüyor. Desenin kanıtı budur; **değiştirilmez.**
Tek copy eklentisi §5.5'te (orta basamak).

---

## 5. Anlatı ve yüzey dili

### 5.1 Dört yazım yasası

- **N-1 — Metin öğretmez, İSİMLENDİRİR.** Doktrin §0: *"Metnin işi öğretmek
  değil, oyuncunun yaşadığı şeyi isimlendirmektir."* Tüm halka copy'si geçmiş
  zaman ve oyuncunun YAPTIĞI şey.
- **N-2 — Copy uzunluğu derinlik ölçeridir.** Halka I olayı 1 cümlecik,
  Halka II 2, Halka III 3.
- **N-3 — İçeri işaret eden satırlar SESSİZDİR.** Kanonik lehçe
  `ReforgeTrialBridge.swift` (doğrulandı): 9pt mono, `%35` opacity,
  `tracking 2`, `allowsHitTesting(false)`, buton yok, baskı yok, geri sayım
  yok, koşul sağlanınca **kendiliğinden söner**.
- **N-4 — ZERO LAW.** Bir sayaç 0 okuyacaksa **kelime** basılır, rakam değil;
  sahte 1 de basılmaz.

### 5.2 Üç halkanın kimliği

| | **I — THE HAND** | **II — THE LEDGER** | **III — THE DEEP** |
|---|---|---|---|
| Root view | `LFAPlayView` | `NewTerminalView` | `CryptoView` |
| Tab tag | `.streak` | `.main` | `.pro` |
| Renk | worn `IdentitySet.accent`, fallback `brandTunes400` | `brandGreen`/`brandRed` — **senin tarafın** | `coinBTC/ETH/SOL` — **pazarın tarafı** |
| Ses/haptik | worn sting (seansta bir kez) | `ActionSound.tab` + `.light` | `ActionSound.tab` + `.medium` |
| Mühür | `OMEGATSU_COMPLETE` | `TRADE_COMPLETE` | `POSITION_CLOSE` (`MANUAL`) |

### 5.3 Geçiş cümleleri

**Halka II** (2 cümlecik):
```
◇  THE SECOND RING  ◇
PRICED
You trained the hand. You set the price.
```

**Halka III** (3 cümlecik):
```
◇  THE THIRD RING  ◇
TYPED IN
You trained the hand. You earned the keyboard. You typed it in here.
```
Süreklilik kanıtı: `Components/Inventory/RelicLore.swift` KEYBOARD lore'u zaten
*"Every fortune here was typed, not wished."* — **"typed" kanondur.**

### 5.4 İçeri işaret eden sessiz satırlar

| Yön | Satır | Yer |
|---|---|---|
| I → II | `OWNED · TRADE AT TERMINAL` | `Components/Animations/ItemDropPopup.swift:311` — **zaten doğru, birebir korunur** (doğrulandı) |
| I → II (ilk kez) | `THE LEDGER OPENS · TRADE AT TERMINAL` | aynı slot, `ringCrossed` server sinyali ile (Faz 4) |
| II → III | `KEYBOARD OWNED · NOT YET TYPED` | yeni leaf, `NewTerminalView` mount; kaynak `LFAViewModel.swift:617-618` `isKeyboardEquipped`; takınca **kendiliğinden söner** |
| III | `YOUR EDGE · KEYBOARD +N · N+1× — EARNED IN M CHAINS` | `CryptoView.swift:215` (§2.2) |

### 5.5 Geri dönüş yoluna ORTA BASAMAK (copy-only)

`DojoReturnCardHost` bugün Market acısı → **doğrudan** LFA; ortadaki katman
atlanıyor. Oyuncunun satılabilir item'ı VARSA ikincil çıkış:
*"or restock at the Terminal"* → `router.navigateToTerminal(.item)`
(doğrulandı `MainFlowRouter.swift:438-445`).
**Uygulama öncesi zorunlu:** üç mevcut çıkıştan hangisinin dismissive ("Not
now") olduğu okunup doğrulanır — o çıkış **korunur**, repurpose edilmez.

### 5.6 "I track the pain so I go near to money"

**(a) Sayaç satırı** — `CryptoView.swift:215`, provenance satırının altında,
aynı lehçe:
```
FALLS TRACKED 7 · REALIZED $412.80
```
- N = `closeReason == 'LIQUIDATION'` sayısı — **efor sayacı**, ölçeklenebilir
- $ = realize edilen — **para yüzeyi, DAİMA tam rakam**
- N == 0 iken: `NO FALLS YET · REALIZED $412.80` — **ZERO LAW**: rakam değil kelime

İki olgu yan yana, iddia yok. Bağlantıyı oyuncu kurar.

**(b) Kazanılan cümle — asıl çözüm.** `MantraVault` `earnable` dizisine:
```
"I track the pain so I go near to money. — The Reader"
earnedBy: "a fall survived and a profit realized"
```
Unlock: likidasyon dalı **VE** kârlı kapanış — ikisi de olunca açılır.
Açılınca cümle mantra havuzuna girer → achievement tagline'ı, Omegatsu
rotasyonu, dōjō ritüeli.

**Oyuncu doktrinin merkez cümlesini onu YAŞAYARAK kazanır.**
Bu, *"feedback makes them good at things, not practice; also they need to
practice to have a feedback"* maddesinin birebir uygulamasıdır.

### 5.7 ZERO LAW düzeltmesi (Faz 1)

`HeaderView.swift:50-59` — `STREAK 0d` yerine, `streak == 0` iken **rakamsız**:
```
LFA › TERMINAL · 412 ONLINE · STREAK DAY ONE
```
`streak >= 1` iken bugünkü `STREAK Nd` biçimi **aynen** korunur. Sahte 1
basılmaz; 0 da basılmaz.

---

## 6. Sunucu tarafı (hangi veri, hangi endpoint, idempotency)

### 6.1 Faz 3 — TME kablolaması: üç eğitim TEK sayaç (L4)

Kapsamanın en derin katmanı. Kod **hazır**, çağrı **yok**.

Doğrulandı `CryptoHighwayServer/src/features/tme/tme.service.ts:102-107`:
```ts
export const TME_MOVEMENT_METRICS = ['OMEGATSU_COMPLETE','TRADE_COMPLETE','POSITION_CLOSE'] as const;
```
Üç eğitim **tanım seviyesinde zaten birleşmiş.** `:118-120`
`isMovementCloseReason` yalnız `'MANUAL'` sayar.
`:581-590` `tickTme(userId, metric, opts, now)` — try/catch ile hata **yutulur**,
`tmeEnabled(userId)` flag kapısı içeride.

Üç `void tickTme(...)` çağrısı (yerleri `Doctrine/TME_STREAK_DESIGN_V5.md:1172-1173`'te
satır-satır yazılı):

| Metric | Çağrı yeri |
|---|---|
| `OMEGATSU_COMPLETE` | `src/features/lfa/lfa.socket.ts` — biyolojik (`else`) bloğunun **sonu** |
| `TRADE_COMPLETE` | `src/features/marketplace/deployment/market.deployment.service.ts:320-325` — `result.type === 'MARKET'` bloğu, `tickQuest` yanı (doğrulandı) |
| `POSITION_CLOSE` | `src/features/mission/activeMission.service.ts` post-commit; `processBulkClose` tx **sonrası** tek çağrı `{volume:N, crestSteps:1}` |

**Garantiler:** `TME_ENABLED` flag'i → çift karanlık; hata yutulur → oyun
yoluna sıfır etki; `TmeDay @@unique([userId, dayKeyUtc])` → idempotent;
`tickTme` LFA state'ini **ne okur ne yazar** → LFA donukluğu korunur.
**Faz 3'te iOS yüzeyi YOK** — önce gerçek gün birikir.

### 6.2 Faz 4 — `GET /rings/state` (yeni, tek okuma ucu)

Yeni dosyalar:
- `src/features/rings/rings.service.ts`
- `src/features/rings/rings.route.ts`

Desen **birebir** `src/features/offer-engine/offer-engine.service.ts:118-137`'den
kopyalanır (doğrulandı): *"Segment sinyalleri — rail başında TEK toplama
(per-template fetch yok)"* → tek `Promise.all`, per-ring fetch yok.

```ts
export type RingKey = 'HAND' | 'LEDGER' | 'DEEP';
export type RingStatus = 'OPEN' | 'READY' | 'NOT_YET';   // 'LOCKED' yok

export interface RingState {
  available: boolean;              // RINGS_ENABLED kapalı → false, sıfır satır
  rings: Array<{
    key: RingKey; index: 1|2|3;
    status: RingStatus;
    openedAt: Date | null;
    grandfathered: boolean;
    proof: string | null;          // "FIRST DROP · 12 MAR" — isimlendirme
    nextMovement: string | null;   // NOT_YET ise TEK cümle
  }>;
  deepest: RingKey;
  crossedNow: RingKey | null;      // bu istekte İLK KEZ açıldı → tören tetiği
}
```

Sabitler `deployment.service.ts:33-34`'ten **import edilir** (`KEYBOARD_ITEM_CODE`,
`CRYPTO_GAME_SLUG`) — yeniden tanımlanmaz (§3.2 iki-kaynak dersi).

**Şema:**
```prisma
model UserRingState {
  userId         String    @id
  deepestIndex   Int       @default(1)   // GREATEST(...) — yalnız yükselir
  handOpenedAt   DateTime?
  ledgerOpenedAt DateTime?
  deepOpenedAt   DateTime?
  grandfathered  Boolean   @default(false)
  user User @relation(fields: [userId], references: [id], onDelete: Cascade)
}
```
`@id` = `userId` → yazma doğal idempotent; `deepestIndex` yalnız `GREATEST`
ile yazılır → **geriye gitmesi yapısal olarak imkânsız.**

**Drop payload'ı:** `lfa.socket.ts` `resolveDrop` yanıtına
`ringCrossed: 'LEDGER' | 'DEEP_READY' | null` eklenir; kaynağı
`UserRingState` geçişidir → idempotent, istemci **dumb-render**.

**Çift karanlık:** `RINGS_ENABLED` kapalıyken `available: false`, iOS sıfır
satır yaratır (`getTmeHome` emsali).

---

## 7. FAZ planı (her faz tek oturumda land edilebilir)

### FAZ 1 — OKUMA (iOS-only, backend YOK, tören YOK) ✱ tek oturum

| # | İş | Dosya:satır | Tip |
|---|---|---|---|
| 1.1 | Kapsama breadcrumb'ı `LFA › TERMINAL › MARKET` | `NewComponents/Activity/HeaderView.swift:52` | 1 computed |
| 1.2 | **ZERO LAW** — `STREAK 0d` → `STREAK DAY ONE` | `NewComponents/Activity/HeaderView.swift:50-59` | 1 koşul |
| 1.3 | 3-yay derinlik sigili | `NewComponents/Activity/HeaderView.swift:394-415` | private struct |
| 1.4 | LFA tab tint = worn accent (imperatif okuma) | `View/MainTabView.swift:159-173` | ~6 satır |
| 1.5 | Yön-ölçekli geçiş haptiği | `View/MainTabView.swift:175-213` | 3 satır |
| 1.6 | Sekme etiketi `Pro` → `MARKET` | `View/MainTabView.swift:346` | 1 string |
| 1.7 | Günün ilk inişi (günde bir, tek tap çıkış) | `View/MainTabView.swift:665-679` | 1 koşul + 1 AppStorage |
| 1.8 | **BUG** — PULSE ölü rotası → `router.pushActivity()` | `Model/PulseLedger.swift:41-44` | 1 satır |
| 1.9 | **BUG** — bayat toast: *"Open LFA. Everything else is inside it."* | `View/MainTabView.swift` (Early Supporter toast) | 1 string |
| 1.10 | `MarketProvenanceLine` (L1 bayrak gemisi) | **yeni** `NewComponents/Terminal/MarketProvenanceLine.swift` + mount `View/Main/Terminal/CryptoView.swift:215` | yeni leaf |
| 1.11 | Coachmark son adım body'leri bir sonraki halkayı isimlendirir + `tr` | `Components/Tutorial/CoachmarkEngine.swift` | copy |

**Faz 1 net etkisi:** sıfır yeni gate, sıfır erişim kaybı, sıfır yeni reaktif
kaynak, sıfır backend, sıfır tören. İki gerçek bug kapanır.

### FAZ 2 — EŞİK ve YÖN (iOS) ✱ tek oturum

| # | İş | Dosya |
|---|---|---|
| 2.1 | Eşik kartı: dil + pozisyonlu merdiven + THE STANCE satırı | `NewComponents/Terminal/LongShortSheet/LongShortSheet.swift:308-385` |
| 2.2 | Barbell kapalıyken sheet **açılsın** (erişim artar) | `View/Main/Terminal/CryptoView.swift:183-206` |
| 2.3 | Pro boş-durumu Ring III `NOT_YET` eşik kartı (aynı slot; hata dalı korunur) | `View/Main/Terminal/CryptoView.swift:224-243` |
| 2.4 | Terminal Owned boş-durumu Ring II eşik satırı | `View/Main/Terminal/NewTerminalView.swift` |
| 2.5 | `KeyboardBridgeLine` — `KEYBOARD OWNED · NOT YET TYPED` | **yeni** leaf + `NewTerminalView` mount |
| 2.6 | **THE DEPARTURE CARD** — asimetriyi kapatan tek yeni host | **yeni** `Components/Animations/LFADepartureCardHost.swift`; DNA `DojoHandoffHost.swift`; tetik `LFAOmegatsuResultHost` drop-dismiss İÇİ; rota: KEYBOARD/REFINE_MASTER → `pushCryptoEquipment()`, diğer → `navigateToTerminal(.item)` + `pendingPairItemCode`; günde 1 |
| 2.7 | `FALLS TRACKED N · REALIZED $X.XX` (ZERO LAW uygulu) | `View/Main/Terminal/CryptoView.swift:215` |
| 2.8 | `nearmoney` earnable mantra | `MantraVault` |
| 2.9 | DojoReturn orta basamak (önce dismissive çıkışı OKU) | `Components/DojoReturn/DojoReturnCardHost.swift` |

### FAZ 3 — TEK SAYAÇ (backend, çift karanlık) ✱ tek oturum
3 satır `void tickTme(...)` + regresyon testleri. iOS yüzeyi yok. §6.1.

### FAZ 4 — SERVER-TRUTH HALKALAR + TÖREN ✱ tek oturum + migration
`UserRingState` + `GET /rings/state` + `ringCrossed` drop alanı + geriye dönük
damgalama; iOS: iki vuruşlu tören (`ctaRoute: nil`) + Side-Navigator başında
THREE RINGS SEAL (3 glif; asla eksik sayı, asla 0). §3.2, §4, §6.2.

### FAZ 5 — ZİHİNSEL SEVİYE GÖRÜNÜR (Reader kararı bekler)
`getTmeHome` (`state/today/league/debt/forecast/askLine/namingLine/evidence/seals`)
üzerinden Mind League rozeti. Doktrin §12 açık soru 3 ve 4 cevaplanmadan
başlamaz. §11 Soru 5–6.

---

## 8. Kapsam dışı

**D-1 · GERÇEK İÇ İÇE NAVIGATION STACK — v1'de RED.**
Market'i Terminal stack'inin push destination'ı yapmak direktifin birebir
okuması ve regresyon bombasıdır: 45 route, 5 ayrı path, `activePath` switch,
swipe order, her geçişte `popToRoot()`, `navigateToTerminal`, 9 ekran × 30
coachmark anchor, ve **build 71-78 AttributeGraph donma geçmişi**
(`project_device_freeze_fix`). Kapsama türev + sıralama + tek sayaç ile ifade
edilir, **view hiyerarşisiyle değil.**

**D-2 · YENİ GATE — KALICI RED (erteleme değil, reddedilmiş tasarım).**
"Bugünün zincirini bitir, sonra işlem aç" **tam olarak kilitleme tuzağıdır**:
ödemiş oyuncudan yüzey geri alır. Kayda geçsin.

**D-3 · Pro sekmesini yeni oyuncudan gizlemek** — görünmezlikle geri alma =
geri alma; ayrıca swipe order'ı kırar. RED.

**D-4 · Sekme sırası değişikliği / yeni sekme / Activity sekmesini geri açmak** — RED
(4. sekme zinciri daha da düzleştirir; PULSE rotası §1.5-2 ile düzelir).

**D-5 · `"LOCKED"` stringi, eşiğe geri sayım, kıtlık/aciliyet dili** — RED.

**D-6 · `resolveKeyboardMultiplier` by-pass'ı** — RED (§3.4e).

**D-7 · Cihaz-yerel bayrakla "ilk" töreni** — RED (§4.3).

**D-8 · Deep link / URL scheme** — `onOpenURL` grep'te sıfır; tek push deeplink
`daily_return`. Gerçek kaldıraç ama scheduler + payload işi. Ertelendi.

**D-9 · Server-tarafı ders ilerleyişi** (`UserLessonProgress`) — coachmark /
onboarding / achievements üçü de `UserDefaults`; sunucu bir oyuncunun hangi
dersi gördüğünü **bilmiyor**. Tüm kapsama kararları davranış tablolarından
türetilir. Ertelendi.

**D-10 · Ölü kod (üzerine iş yapılmaz):** `View/Main/CryptoHighway/CryptoMarket.swift`,
`View/Main/Market/Market.swift` (yalnız `#Preview`'da referanslı, router'da
yok) → `Components/CryptoMarket/LeverageLimitMarket.swift` ve
`Components/Market/MarketBottomControls.swift` gate yüzeyleri de ulaşılamaz.

**D-11 · "+1 REKOR" günlük plan** (doktrin §11 madde 1) — ilerleyiş tasarımı,
kapsama değil. Ayrı mercek.

**D-12 · Quantum Forge'un dördüncü halka olması** — doktrinsel olarak Ring
II'nin **içi**, ayrı halka değil.

---

## 9. Riskler

| # | Risk | Önlem |
|---|---|---|
| R1 | **AttributeGraph döngüsü / cihaz donması** (build 71-78 emsali) | Faz 1'in hiçbir maddesi `overlayPreferenceValue`+`Anchor` kullanmaz; tint/sigil imperatif `UserDefaults` okur; `MainTabView`'e yeni `@AppStorage` property eklenmez. Simülatör **ve** gerçek cihazda doğrulama zorunlu (§10). |
| R2 | **`AchievementCTA` switch kırılması** | Enum'a case eklenmez; tüm törenlerde `ctaRoute: nil`. `MainTabView`'deki iki default'suz switch derleme-zamanı kanıt olarak korunur. |
| R3 | **Sahte "ilk" töreni** (mevcut oyuncuya yalan) | Tören yalnız server `crossedNow` ile (Faz 4); Faz 1–3'te tören yok; geriye dönük damgalama gerçek tarihi yazar. |
| R4 | **Günün ilk inişi bir "huni" gibi hissedilir** | Günde bir, tek tap'le çıkış, zincir bitince otomatik kapanır, tab bar tam açık. Revert = 1 koşul. §11 Soru 1. |
| R5 | **Breadcrumb tek satırı taşırır** | `minimumScaleFactor` + kısa önek fallback (`L › T › MARKET`); asla sarmaz. Dar cihazda screenshot doğrulaması. |
| R6 | **Provenance satırı yanlış rakam gösterir** | Tek source-of-truth `LFAViewModel.keyboardLeverage` (`highestEquippedCryptoLeverage` dersi); `badgeSlots` cache boşken satır render **edilmez** (`keyboardMissing` defansif deseni). |
| R7 | **TME tick'i oyun yolunu bozar** | `void` fire-and-forget + servis içi try/catch + `TME_ENABLED` flag; `tickQuest` kardeşiyle birebir aynı desen. |
| R8 | **Etiket değişimi kanonik isim sözlüğünü kırar** | §11 Soru 2'de Reader onayına bağlandı; revert = 1 string. |
| R9 | **120Hz bütçesi** | 3-yay sigili = 3 statik shape + mevcut tek-atış draw-in; yeni `repeatForever` yok; tüm köprü satırları `allowsHitTesting(false)` statik `Text`. |
| R10 | **Apple review / SIMULATED çerçeve** | `CryptoView` watermark ve `SimulationNoticeSheet`'e dokunulmaz. "TYPED IN" pozisyon maruziyetidir; hiçbir copy pazarın ödeme yaptığını ima etmez; para yüzeylerinde rakam **tam**. |

---

## 10. Doğrulama

**Her faz için zorunlu:**
1. `xcodebuild` exit 0 + `tsc` temiz (backend fazları).
2. **Gerçek cihaz** build + kur + **ZORLA YENİDEN BAŞLAT**
   (`project_ios_device_build` kuralı — yoksa eski build görünür).
3. Simülatör screenshot ile **gözle** doğrulama (Canvas-stateless yasası).

**Faz 1 kabul listesi:**
- [ ] Üç sekmede breadcrumb doğru okunuyor; derin push'ta 4. seviye görünüyor.
- [ ] Dar cihazda (iPhone SE genişliği) başlık satırı **sarmıyor**.
- [ ] Yeni hesapta hiçbir ekranda `STREAK 0d` **yok**; streak 3'te `STREAK 3d` var.
- [ ] Sigil: LFA'da dış yay yanık, Terminal/Market yayları sönük; hiçbir rakam yok.
- [ ] LFA sekmesinde tint = kuşanılan doktrin aksanı; kuşanılmamışta `brandTunes400`.
- [ ] PULSE claim işareti tıklandığında Activity ekranı **gerçekten açılıyor**.
- [ ] `MarketProvenanceLine`: klavye yokken `1×` satırı; +N klavyede tam rakam.
- [ ] Bugün zincir yapmış oyuncu açılışta **Terminal'e** iniyor (yönlendirme yok).
- [ ] Bugün zincir yapmamış oyuncu **bir kez** LFA'ya iniyor; tek tap'le çıkıyor;
      aynı gün ikinci açılışta **yönlendirilmiyor**.
- [ ] FPS: LFA tap hot-path'inde ölçülen kare süresi değişmemiş (120Hz).
- [ ] `git diff` taraması: `AchievementCTA` dokunulmamış, `InstantComboView` /
      `LFAPlayView` tap-zone dokunulmamış, yeni `repeatForever` yok,
      `"LOCKED"` stringi yok.

**Faz 3 kabul:** `TME_ENABLED` kapalıyken bir Omegatsu + bir MARKET trade + bir
manuel kapanış → `TmeDay` satırı **oluşmaz**, oyun akışı tam. Flag açıkken
`TmeDay.movements` 3 artar; aynı aksiyon tekrarında `@@unique` idempotency
korunur.

**Faz 4 kabul:** İlk-10k hesabı → `grandfathered: true`, `deepOpenedAt` = kayıt
anı, tören **"THE ROAD WAS OPENED FOR YOU."**; aylık eski hesap → tören
**oynamaz**, `proof` gerçek tarihi okur.

---

## 11. The Reader'a sorulacaklar

1. **GÜNÜN İLK İNİŞİ (Faz 1.7) — onay.** Bugünün zinciri yapılmamışken uygulama
   günde bir kez LFA'ya insin mi? Tab bar tam açık, tek tap'le çıkış var,
   zincir bitince kapanıyor. Kapsamanın en ucuz yapısal ifadesi — ama mevcut
   oyuncunun alışkanlığını değiştiren tek madde bu. **EVET / HAYIR.**

2. **SEKME ETİKETİ.** `Pro` → `MARKET` (tek string; enum/route değişmiyor).
   Kanonik isim sözlüğünde CryptoMarket'in tab etiketi ne olacak:
   `MARKET` mi, `CRYPTO` mu, `PRO` mu kalsın?

3. **HALKA ADLARI.** `THE HAND / THE LEDGER / THE DEEP` — doktrin sesiyle
   uyumlu mu, yoksa Reader'ın kendi adlandırması mı gelecek? Bu adlar 40+
   yüzeye yayılacağı için Faz 1'den önce sabitlenmeli.

4. **BREADCRUMB DİLİ.** `LFA › TERMINAL › MARKET` — İngilizce büyük harf,
   `›` ayıracı. Alternatif: `LFA / TERMINAL / MARKET` veya halka adlarıyla
   `HAND › LEDGER › DEEP`. Hangisi?

5. **DOKTRİN §12 SORU 3 — hâlâ açık, Faz 5 blokeri.** Ligler ve rozetler neyi
   ölçecek: süre mi, +1 zinciri mi, borçsuzluk mu, tek-sefer kapasitesi mi?
   Ve düşüş neye bağlı? TME `MIND_LEAGUES` 9 kademesi kodda hazır ama
   yüzeye çıkarma kararı buna bağlı.

6. **DOKTRİN §12 SORU 4 — hangi cümleler oyuncuya görünecek?** §5.3/§5.6'daki
   halka cümleleri ve `nearmoney` mantrası öğreti tarafında mı, yoksa The
   Reader'ın şahsi zemininde mi? Özellikle
   *"I track the pain so I go near to money"* — oyuncunun kazanacağı bir mantra
   olarak mı yayınlanacak?

7. **TME MOVEMENT LİSTESİ (S4, hâlâ kod-bloklayıcı).**
   `TME_MOVEMENT_METRICS` üç metrikle sabit. LIMIT emrinin dolması MOVEMENT
   **değil** (bir sonuçtur), FightArena da **değil**. Bu üçlü kesin mi?

8. **RING II TÖRENİ.** v1'de Ring II yalnız sessiz İŞARET alıyor, tam sting
   yalnız Ring III'te (iki tören arka arkaya = clutter). Ring II de tam tören
   hak ediyor mu?

---

_Bu belge Faz 1 land edilene kadar tasarım otoritesidir. Her faz sonunda
"land edilenler" bölümü eklenir; kapsam dışı listesi (§8) yalnız The
Reader'ın açık kararıyla küçültülebilir._

---

## 12. FAZ 1 — LAND EDİLENLER (iOS-only, backend YOK, tören YOK)

Denetim blokerleri (F1–F6) uygulanmış hâliyle. Dokunulan dosyalar:
`NewComponents/Activity/HeaderView.swift` ·
`NewComponents/Terminal/MarketProvenanceLine.swift` (yeni) ·
`View/Main/Terminal/CryptoView.swift` (tek mount) ·
`Model/PulseLedger.swift`. Build: `xcodebuild … BUILD SUCCEEDED`.

| # | İş | Durum |
|---|---|---|
| 1.1 | Kapsama okuması — `LFA(TERMINAL(MARKET))` | **LANDED (F3 ile daraltıldı)** |
| 1.2 | ZERO LAW | **ÖNCEDEN LANDED** (commit `4492eaa` + `689d4dc`); doğrulandı, tekrar edilmedi |
| 1.3 | Derinlik sigili — 3 segment | **LANDED (yeniden temellendirildi)** |
| 1.4 | LFA tab tint = worn accent | **ERTELENDİ** — `MainTabView` koruma listesinde |
| 1.5 | Yön-ölçekli geçiş haptiği | **ERTELENDİ** — aynı sebep |
| 1.6 | Sekme etiketi `Pro` → `MARKET` | **ERTELENDİ** — aynı sebep + §11 Soru 2 açık |
| 1.7 | Günün ilk inişi | **ERTELENDİ** — aynı sebep + §11 Soru 1 açık |
| 1.8 | **BUG** — PULSE ölü rotası | **LANDED** |
| 1.9 | **BUG** — bayat toast | **ERTELENDİ** — string `MainTabView` içinde (koruma listesi) |
| 1.10 | `MarketProvenanceLine` | **LANDED (F1/F2/F4 ile yeniden kuruldu)** |
| 1.11 | Coachmark son adım copy'si | **ERTELENDİ** — F6 didaktik duvar yasağı |

### 12.1 F1 — provenance satırı ÜÇ imzalı

Taslak satır gücü yalnız LFA'ya yazıyordu; L1'in kendi tanımı gereği Market'in
dıştakisi **Terminal**'dir. Satır iki whisper'a çıkarıldı ve üç halka da imzalı:

```
YOUR EDGE · KEYBOARD +12 · 13×
DŌJŌ DROPS IT · TERMINAL RAISES IT · +13 COSTS 13 GOLD · 13B P1X
```
- **MARKET** imzası: `13×` — `LFAViewModel.keyboardLeverage` (tek
  source-of-truth; `highestEquippedCryptoLeverage` dersi korunur).
- **DŌJŌ** imzası: klavyeyi düşüren yer (`lfa.drop.ts` `resolveTieredDrop`).
- **TERMINAL** imzası: bir üst basamağın GOLD bedeli
  (`refinement.service.ts:53-61`; istemci aynası `RefinementViewModel.swift:204-210`).

Diğer daller: klavye yokken
`YOUR EDGE · NOT YET` / `THE DEEP ASKS FOR A KEYBOARD · THE DŌJŌ DROPS THEM`;
Primal'de `… PRIMAL · NO RUNG ABOVE`; REFORGE TRIAL yükseltmişken
`YOUR EDGE · N× ON TRIAL` (server `max(klavye, trial)` ile hizalı).

### 12.2 F2 — uydurma sayı yok

`SignalProgress.currentChainCount` **terk edildi** (`SignalProgress.swift:20-22`:
streak bozulunca 1'e reset → +1010 klavyeli oyuncu "1 CHAINS" okurdu).
Lifetime sayaç sunucudan gelmediği için **"EARNED IN" ibaresi tümüyle
çıkarıldı**.

Aynı disiplin GOLD'a da uygulandı ve taslağın önerdiği "yakılan GOLD"
**reddedildi**: `lfa.drop.ts` `TIER_LEVEL_MAP` bir klavyeyi doğrudan Ancient
(1010) veya Primal (11010) seviyesinde düşürebilir → **klavye seviyesi yakılan
GOLD'un kanıtı değildir.** Satır oyuncunun geçmişi hakkında hiçbir toplam
iddia etmez; yalnız merdivenin kesin ve bilinen bedelini okur.

Bayrak gemisi ölü doğmasın diye leaf-local, tek-atış, yalnız-cache-boşken
`fetchAllBadgeSlots()` eklendi (`LongShortSheet.swift:289-290` emsali); cache
boşken satır **hiç render edilmez** (R6).

### 12.3 F3 — breadcrumb duvar kâğıdı olmuyor

İki daraltma:
1. **Whitelist.** `ChainNesting.surface(for:)` yalnız zincir yüzeylerini tanır
   (LFA Play / LFA / LFA Equipment · Terminal / Item Detail / Quantum Forge ·
   Crypto Market / Crypto Equipment / BTC-ETH-SOL Detail). Tanınmayan başlıkta
   `nil` döner → Settings, ChooseLanguage, UpdatePassword, Leaderboard,
   Profile, Friends, Rewards ve diğer ~29 mount'ta **mevcut tek başlık aynen
   korunur.** Güvenli düşüş: başlık değişirse breadcrumb kaybolur, yanlış
   basmaz.
2. **Yürünmemiş yol iddiası kaldırıldı.** `›` ayıracı (güzergâh) yerine
   doktrinin **kendi parantez notasyonu** kullanılıyor:
   `LFA(TERMINAL(MARKET))` bir rota değil bir **kapsama** ifadesidir — yandan
   tek tap ile gelen oyuncuya "içinden geldin" demez. Dar ekran fallback'i
   `LFA(T(M(KEYBOARD)))` (26 karakter bütçesi, asla sarmaz — R5).

Sigil de aynı sebeple yeniden temellendirildi: taslağın "bugün hangi halka
hareket etti" yayları için **yazan yoktu** (denetim Engel 3) ve uydurma gün
bayrağı üretmek F2 ihlali olurdu. Üç segment artık **bulunduğun yüzeyin
derinliğini** okur: dış segment her zaman yanar (Taban 1), rakam yok
(6. Kural), ayak izi 24pt ile birebir aynı, yeni animasyon yok.

### 12.4 F4 — copy dürüstleşti

`resolveTieredDrop` düzgün rastgele seçim yapıyor; klavye **kura** ile gelir.
"It asks for the hand you trained" **yazılmadı**; yerine
`THE DEEP ASKS FOR A KEYBOARD · THE DŌJŌ DROPS THEM`.
Terminal GOLD'u ile klavyeye deterministik yol → **FAZ 2** (§13).

### 12.5 F5 — PULSE rotası + CharacterHeroCard

`PulseKey.route` `.dailyReturn`/`.questBoard` dalı bar'dan kaldırılmış
`.activity` tab'ına geçiyordu (sessiz no-op) → `router.pushActivity()`
(canlı kullanıcının yolu ile aynı varış, idempotent, yeni gesture yok).
Varış ekranındaki `CharacterHeroCard.swift:236` sıfırı ZERO LAW süpürmesinde
zaten kapanmış (`0 DAYS` → `DAY ONE`) — **doğrulandı, tekrar edilmedi.**

### 12.6 F6 — didaktik duvar yok

Faz 1'de tek bir öğretici cümle eklenmedi. `1.11` (coachmark son adım
body'leri) **uygulanmadı**: geniş zaman + ikinci tekil + oyuncu henüz hiç drop
almamışken tutorial içinde veriliyordu. Zincirin isimlendirilmesi olayın
kendi anında kalır — `ItemDropPopup.swift:311` `OWNED · TRADE AT TERMINAL`
kanondur ve zaten doğrudur.

---

## 13. FAZ 2 — ERTELENDİ

**(a) Terminal GOLD'u ile klavyeye DETERMİNİSTİK yol** — F4'ün ikinci yarısı ve
zincirin en ağır maddesi. Bugün Ring II → Ring III nedenselliği **kura**
üzerinden kuruluyor; Terminal'den kazanılan GOLD ile klavyeye garantili bir
yol açmak bu nedenselliği GERÇEK yapar ve tüm zincir anlatısını kurtarır.
Yeni gate DEĞİL — mevcut rastgele yola **ek** bir kazanım yolu (erişim artar).
Backend işi (yeni satın-alma/craft ucu + ekonomi dengesi) → Faz 2+.

**(b) Tören / server-truth halka damgası** — `UserRingState`, `GET /rings/state`,
`ringCrossed` drop alanı, geriye dönük damgalama, iki vuruşlu tören
(`ctaRoute: nil`). Cihaz-yerel bayrakla "ilk" iddiası RED (§8 D-7); tören
yalnız server `crossedNow` ile. Faz 1'de tören **yok** — kural korundu.

**(c) Halka adları tablosu (`THE HAND` / `THE LEDGER` / `THE DEEP`)** —
40+ yüzeye yayılmadan önce iki çakışma çözülmeli: `THE HAND` hem Ring I hem
Ring III'ün klavye adımı; `THE LEDGER` canlı kodda zaten Market'in pozisyon
listesini anlatıyor (`CryptoView.swift` `"The ledger is out of reach."`).
Faz 1 bu adları **hiç kullanmadı** — sözlük kilitlenmeden yüzeye çıkmaz.
§11 Soru 3 açık.

**(d) `MainTabView` maddeleri** — 1.4 (LFA tint = worn accent), 1.5 (yön-ölçekli
haptik; `hapticFeedback()` şu an `set`'in en başında koşulsuz → davranış
değişikliği, tek satır değil), 1.6 (`Pro` → `MARKET`; §11 Soru 2 + SIMULATED
maruziyet notu), 1.7 (günün ilk inişi; §11 Soru 1 + açık-pozisyon muafiyeti +
timezone çapası), 1.9 (bayat toast: *"Open the Streak tab to begin."* →
*"Open LFA. Everything else is inside it."*). Hepsi tek dosyada toplanır ve
tek turda, cihaz doğrulamasıyla gider.

**(e) Faz 2 gövdesi (§7 tablosu)** — eşik kartı dili + pozisyonlu merdiven,
Barbell kapalıyken sheet'in açılması, Ring II/III boş-durum eşik satırları,
`KeyboardBridgeLine`, `FALLS TRACKED N · REALIZED $X`, `nearmoney` mantrası,
DojoReturn orta basamağı. **2.6 THE DEPARTURE CARD RED** (§8'e D-13 olarak
geçer): seansın tepe anında dōjō'dan çıkışı teklif etmek balanced focus
üretir — ürünün adı LASER FOCUS AGAIN iken imza mekaniğin inkârıdır.

**(f) POZİSYONDA BEKLEME (doktrin §5b) — ayrı mercek, ERTELENDİ.** Doktrinin en
özgün maddesi ("beceremediği hâlde becerememeye devam etmek") bu belgenin
kapsama merceğinde hiç geçmiyor. Sessizce düşmemesi için buraya kaydedildi.
