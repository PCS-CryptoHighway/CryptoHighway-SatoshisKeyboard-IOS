# VİTRİN-5 — LFA ÇERÇEVESİ

_Üç lensin (DŌJŌ sahnesi · eşik isimlendirmeleri · 6. Kural sayım denetimi) tek
uygulanabilir spec'e sentezi. Kaynak doktrin: `Doctrine/TRUE_MIND_EDUCATION.md`.
Tüm yollar `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/` köküne
görelidir. Her anchor gerçek dosyada okunarak BİREBİR + BENZERSİZ doğrulandı._

---

## 0. Karar özeti

LFA bugün bir **dojo değil, güzel bir duvar kâğıdının önüne dizilmiş bir HUD**.
Üç lens bağımsız çalıştı, aynı üç kök nedende buluştu:

1. **Odanın merkezinde 72pt bir `0` duruyor.** Doktrinin 2. Kuralı (`ZeroLaw.swift`
   tek geçit olarak zaten var, `StreakHubView` 80pt'de uyguluyor) LFA'nın kalbinde
   uygulanmamış. Vazgeçmenin glifi oyunun en büyük harfi.
2. **Aynı combo değeri oyunda üç biçimde basılıyor; ham olan tek yer sahnenin
   merkezi.** 6. Kural birebir "10 bin dolar yerine 10K demek gibi" diyor. Hero
   kısaltmıyor, üstelik `minimumScaleFactor(0.35)` ile okunmaz bir şeride
   düşüyor — tam da limitin aşılması istenen anda oyuncuya **saymayı** dayatıyor.
3. **Oda ağırlıksız.** Zemin yok (4 dünyanın 3'ünde), giriş kadansı yok, aksiyon
   rayı boşlukta asılı, kimlik plakası ilk tap'te odayı terk ediyor, karşılama
   töreni yalnız kimlik item'ı olana açık — yani odaya en muhtaç kişi içeri
   alınmıyor.

Buna **eşik anlarının sessizliği** eklenir: pencere kaçırmak ile pencere tüketmek
aynı cümleyi konuşuyor (ekran kaçırana zinciri tebrik ediyor), 1M bedeli yalnız
hata mesajı olarak var, faz bitişinin (birim hareketin) adı yok.

**Karar:** LFA'nın sayısal mekaniği bir mikron değişmez. Değişen üç şey:
**yasa** (0 gitti), **ölçek** (hero 6. Kural'ı konuşuyor), **oda** (zemin, ışık,
kadans, plaka, ray). Ve eşik anları kendi adlarını söylüyor — öğretmeden,
**yaşananı isimlendirerek** (§0: "metnin işi öğretmek değil, isimlendirmek").

**26 dokunuş, 3 faz.** Faz 1 (V1–V17) tek oturumda land edilebilir: 15'i tek
satır / tek string, 1'i yeni 20 satırlık saf yardımcı dosya, 1'i tek `@State`.
Yeni gesture YOK · yeni celebration host YOK · yeni `repeatForever` YOK ·
yeni `Canvas` YOK · yeni `AchievementCTA` case YOK · yeni gate YOK.

| Faz | Kapsam | Dokunuş | Karakter |
|---|---|---|---|
| **1** | Yasa + ölçek + eşik isimlendirmeleri | V1–V17 | copy/tek-satır, tek oturum |
| **2** | Oda (zemin, kadans, ray, lento, karşılama, ışık) | V18–V24 | sahne, orta risk |
| **3** | Faz şeridi taşıması + hijyen | V25–V26 | denetim/sim gerektirir |

---

## 1. Bugünkü LFA ve zayıf halkalar

**Yüzey:** 11.006 satır / 26 dosya. Asıl ekran `View/Main/Game/LFAPlayView.swift`
(1664 satır); dünya `Components/LFAGame/FocusChamberEnvironment.swift`; ikinci
oynanabilir yüzey `NewComponents/Activity/InstantComboView.swift`; hüküm ekranı
`Components/LFAGame/LFAOmegatsuResultHost.swift`.

**Zayıf halkalar (kanıtlı):**

| # | Halka | Kanıt |
|---|---|---|
| Z1 | Merkezde `0` | `LFAPlayView.swift:800` `Text(lfaStore.rawCombo)` idle'da literal `"0"` basar; `ZeroLaw.swift` kapsamı efor/ilerleme sayaçları — combo tam da bu. |
| Z2 | Hero kısaltmıyor | `:804` `minimumScaleFactor(0.35)`; oysa `InstantComboView.swift:395` `13.2KX`, `LFAButton.swift:324` `\(displayCombo)X`. |
| Z3 | Yuvarlama yönü | `LFAStore.swift:193-198` `formatCombo` `String(format:"%.1fK")` → **yukarı yuvarlar**. Doktrin: "Sayı kaybedince aşağı yuvarlıyorum." Oyuncuya sahip olmadığı sayı gösteriliyor. |
| Z4 | Zemin yok | `FocusChamberEnvironment.swift:400` yalnız `.forge` için taban çizgisi var; `.enso`/`.storm`/`.chamber` gradient→vinyet→boşluk. |
| Z5 | Giriş kadansı yok | `LFAPlayView.swift:398` `heavyHaptic.prepare()` — `onAppear`'da hiçbir sahne kademesi yok; her şey aynı frame'de belirir. |
| Z6 | Karşılama earned-only | `FocusChamberEnvironment.swift:205` `guard activeWorn != nil else { return }` + `LFAPlayView.swift:412` `guard ownsIdentityLine else { return }` → ilk oturum oyuncusu hiç karşılanmıyor. |
| Z7 | Plaka odayı terk ediyor | `LFAPlayView.swift:846` `if comboValue == 0` → ilk tap'te unvan siliniyor, oyun boyunca dönmüyor. Ayrıca layout'tan çıkması jitter üretiyor. |
| Z8 | Ray zeminsiz | `LFAPlayView.swift:869` `private var actionButtons: some View {` — 3 `.ultraThinMaterial` kapsül `padding(.bottom, 40)` ile boşlukta. `TierFrameView`'in `.display` oturma-gölgesi + bevel dili LFA'ya hiç uğramamış. |
| Z9 | Kapıda ayar satırı | `LFAPairSelectCard.swift:48` `"Tap chains. Earn drops."` oyunu loop'uyla tanımlıyor; §10 "LFA doktrinin **birinci disiplinidir**". Bileşen Pro coin seçici ile aynı slab. |
| Z10 | Kaçırma = tüketme | `LFAPlayView.swift:625` `if old {` tek havuz → pencereyi KAÇIRAN oyuncu `"Chain completed. so how about you?"` okuyor. |
| Z11 | 1M yalnız hatada | `LFAStore.swift:156-158` reject toast; `rightButton` ONE/OMEG afordansı birebir aynı. Ertelenmiş ödülün fiyatı yalnız hata mesajı. |
| Z12 | Faz bitişinin adı yok | `:547-548` düşen kenar boş; overlay 0.15s'de söner, modal sunucu turu kadar gecikir. §2'nin **birim hareketi** isimsiz. |
| Z13 | Kayıpta bağırma | `:528` `showCoachPrompt("where?", intensity: .hard, holdSec: 2.5)` — oyundaki tek "başarısızlık için azarlama". Doktrin cezalandırmaz, yeniden sorar. |
| Z14 | Doktrinin en yüksek sesi zarda | `:130-131` `"IT WILL HURT MORE."` boş 1s tick'te %18 zarla patlıyor → hiçbir şeyi isimlendirmiyor, duvar kâğıdı oluyor. |
| Z15 | TAP butonu sessiz | `:890` yalnız haptik; aynı `sendNormal()` ekran tap'inde `:260` ses çalıyor. Aynı hareket iki farklı duyusal dünya. |
| Z16 | SCORE odanın ışığını reddediyor | `:753` `Color.brandCyan` sabit; sahnedeki her şey `wornAccent` alıyor. |
| Z17 | Performans anında 7 sayısal yüzey | hero + APS + SCORE + `+N` pop + tier kelimesi + `×N combo` + **3 tier drop yüzdesi** (`DropMultiplierLockedOverlayHost.swift:206-212`, 6.0s boyunca, 4 ondalık). |
| Z18 | Faz şeridi görünmüyor | `:713` `omegatsuPhaseStrip` tab içeriğinde; `LFAOnegetsuOverlayHost` MainTabView:419'da ÜSTTE, `bgOpacity` 1→0 fade 0.5s gecikmeli 3.2s → şerit yıkanıyor. Üstelik `paused:` sayesinde **sadece görünmediği anda** 60Hz tick atıyor. |
| Z19 | Aura ayara esir + boşa dönen sürücü | `:351` `.background { if EffectsSettings.ambientOn { focusChamberAura } }`; `:475-480` iki `repeatForever` `ambientOn`'a hiç bakmıyor → ayar kapalıyken hiçbir şeyi sürmeyen kalıcı döngü. |
| Z20 | İki merkez | `chwEmblem` `y: h*0.4` (tam ekran kesri) vs aura+hero `gameArea` merkezi (aspectRatio(1) akışı) → farklı koordinat sistemleri, "az ıskalamış hizalama". |
| Z21 | Ölü kod | `:20` `tycoonVM` + `:387-395` iki tetikleyicisiz sheet + `:1096-1116` `subHeaderIcon` + `LFASlashFX:28-36` tema + `LFAButton:494-561` ripple/shake. |

---

## 2. DOKUNULMAZLAR (mekanik envanteri — neye neden dokunulmadı)

**A. Sayısal mekanik — hiç dokunulmaz.** `LFAStore.swift:169-296` tüm aksiyon/
pencere/combo katmanı · `ComboTier.forCombo` eşikleri (`LFAPlayView.swift:1514-1528`)
· `recordTap`/`refreshAPS` (`:1344-1363`) · `DropMultiplierLockedOverlayHost.swift:272-294`
backend formül aynası + 1.000.000 cap · `StreakHubView.swift:527-533` BASE_DROP_RATES
aynası · 1.9s / 3.7s / 4.0s sabitleri · Onegetsu 1M P1X · APS 35 tavanı.
**Bu spec'te tek bir sayısal sabit, eşik, oran ya da süre değişmiyor.**

**B. Gesture stack — iki kez revert edilmiş, yaklaşılmadı.**
`LFAPlayView.swift:255-273` (`MultiTouchTapView(maxTouches:4, swipeThresholdPt:30)`)
· `LFAButton.swift:418-421, 434-472` · `OnegetsuOverlay.swift:86-91` ·
`InstantComboView.swift:112-136` · `MultiTouchTapView.swift` · `LFAMultiTouchSurface.swift`.
**Yeni gesture EKLENMEDİ. Tap-frekansına bağlı hiçbir `@State` animasyonu
EKLENMEDİ.** V19 (giriş kadansı) tap zone'u kadansın DIŞINDA bırakır — 0. frame'den
itibaren canlıdır, varış hiçbir tap'i yemez.

**C. Kullanıcı kararıyla mühürlü — REJECTED-by-design.**
`InstantComboView.swift:143-148` unseeded remount **toplam-pop**'u KALICI; spawn
asla no-op yapılmaz. `DamageBurstEmitter.window = 0.28` coalesce KALICI (throttle'sız
kanal build 210'da feel-test'te reddedildi). Bu spec bunların ikisine de dokunmuyor
ve bunları "bug" olarak raporlayan hiçbir denetim maddesi içermiyor.

**D. Gövde bütünlüğü.** `LFAStore.swift`, `LFADamageBurst.swift`/`DamageBurstEmitter`
gövdeleri DEĞİŞMİYOR. Bu yüzden V2'nin floor-yuvarlama düzeltmesi `formatCombo`'yu
düzenlemek yerine **view katmanında yeni saf bir yardımcı** ile yapılır (bkz. V2).

**E. Kök hiyerarşi.** `MainTabView` kök/overlay ağacına sürekli-reaktif kaynak
EKLENMİYOR. `AchievementCTA` enum'una case EKLENMİYOR (iki default'suz switch).
`overlayPreferenceValue` + `Anchor` deseni kullanılmıyor (cihaz donması dersi).

**F. Çift-post yasağı.** Tier ilanı yalnız `TierAnnouncerWatcher`'da kalır.
Yeni kutlama eklenmiyor; V7'nin coach satırı `lfaStore.omegatsuResult == nil`
ile gate'li, V17'nin banner değişimi `!lfaStore.isOmegatsuActive` ile gate'li.

**G. Erişim.** Hiçbir dokunuş yeni gate açmıyor ve hiçbir bilgiyi erişilmez
kılmıyor. V22 **var olan bir gate'i gevşetiyor** (erişim kaybı değil, kazancı).
V17 hiçbir sayıyı silmiyor — aynı sayıyı 3.0s geciktiriyor.

---

## 3. Dokunuşlar

> Her madde: **dosya · anchor (BİREBİR literal) · değişen · kod · mekaniğe
> dokunuyor mu**. Anchor'ların tümü gerçek dosyada `grep` ile benzersiz doğrulandı.

### FAZ 1 — YASA, ÖLÇEK, EŞİK (tek oturum)

#### V1 — Hero ZERO LAW geçidinden geçer

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `let numeralFont = Font.system(size: normalize(72), weight: .black, design: .monospaced)` (:790, benzersiz)
**İkinci anchor:** `Text(lfaStore.rawCombo)` — dosyada **İKİ** kez geçer (:800 hero, :818 sheen mask ikizi). **İkisi de aynı ifadeye çevrilir**, yoksa foil süpürme maskesi hizadan çıkar.

**Değişen:** hero, `comboValue == 0` iken rakam değil kelime basar (`ZeroLaw.notYet` = `"NOT YET"`), punto `ZeroLaw.wordScale` (0.42 → ~30pt) ile düşer, `contentTransition` kelimede `.opacity`'ye geçer.

```swift
let comboValue = Int(lfaStore.rawCombo) ?? 0
let tier = ComboTier.forCombo(comboValue)
// DOKTRİN 2. Kural — ZeroLaw tek geçit: efor sayacı ekranda 0 basmaz.
// DOKTRİN 6. Kural — sayarak limit aşılmaz: >0'da görsel ölçeklendirme (V2).
let heroText  = comboValue > 0 ? ComboScale.short(comboValue) : ZeroLaw.notYet
let heroIsWord = ZeroLaw.isWord(heroText)
let numeralFont = Font.system(size: normalize(72) * (heroIsWord ? ZeroLaw.wordScale : 1.0),
                              weight: .black, design: .monospaced)
```
`Text(lfaStore.rawCombo)` → `Text(heroText)` (her iki yerde).
`.contentTransition(.numericText())` → `.contentTransition(heroIsWord ? .opacity : .numericText())`.

**ZORUNLU layout kapı:** hero `ZStack`'ine sabit yükseklik. Kelime↔rakam takası
(30pt↔72pt) yoksa oyunun ilk tap'inde Spacer'lar zıplar.
`}` (ZStack kapanışı, `:839`) sonrası `.frame(maxWidth: .infinity)` satırı
`.frame(maxWidth: .infinity, minHeight: normalize(80), maxHeight: normalize(80))` olur.

**Mekaniğe dokunuyor mu: HAYIR.** `rawCombo` salt okunur, yazılmaz. `ComboTier.forCombo`
ham `comboValue`'yu okumaya devam eder — hiçbir eşik/pencere/oran etkilenmez.
Sahte sayı basılmaz (kelime dürüsttür: hiçbir ilerleme iddiası yok).

---

#### V2 — Hero 6. Kural'ı konuşur + yuvarlama AŞAĞI

> **KARAR (2026-08-05) — bu tasarım KISMEN GEÇERSİZ (§9 soru 1).** Yeni dosya
> `ComboScale.swift` **açılmaz**; iki formatter yan yana yaşamaz. Yuvarlama
> yönü `LFAStore.formatCombo` içinde floor'a çevrildi (landed) — üç çağrı yeri
> dokunulmadan doğru yönü aldı, `displayCombo` tek gerçek kaynak olarak kaldı.
> Aşağıdaki bölüm tarihsel kayıttır.

**Yeni dosya:** `Extensions&Enums/ComboScale.swift`
**Değiştirilen çağrı yerleri:** `LFAPlayView.swift:800/:818` (V1 ile birlikte),
`NewComponents/Activity/InstantComboView.swift` anchor `Text("\(lfaStore.displayCombo)X")` (:395),
`Components/Signal/LFAButton.swift` anchor `\(displayCombo)X` (:324).

**Neden yeni dosya:** doktrin "**Sayı kaybedince aşağı yuvarlıyorum**" diyor;
`LFAStore.formatCombo` (`:193-198`) `String(format:"%.1fK")` ile **yukarı**
yuvarlıyor — 12.999 combo `13.0K` görünüyor, yani oyuncuya sahip olmadığı bir
sayı gösteriliyor. `LFAStore` gövdesi DOKUNULMAZ olduğu için düzeltme view
katmanında, saf (state'siz, import'suz) bir yardımcıyla yapılır.

```swift
//  ComboScale.swift — DOKTRİN 6. KURAL: sayma yok, görsel ölçeklendirme var.
//  "10 bin dolar yerine 10K demek gibi." + "Sayı kaybedince aşağı yuvarlıyorum."
//  Saf gösterim yardımcısı. Mekanik okumaz, mekanik yazmaz.
enum ComboScale {
    static func short(_ value: Int) -> String {
        if value >= 1_000_000_000 { return floored(Double(value) / 1_000_000_000) + "B" }
        if value >= 1_000_000     { return floored(Double(value) / 1_000_000) + "M" }
        if value >= 1_000         { return floored(Double(value) / 1_000) + "K" }
        return "\(value)"
    }
    /// Bir ondalığa FLOOR — asla yukarı yuvarlamaz.
    private static func floored(_ v: Double) -> String {
        String(format: "%.1f", (v * 10).rounded(.down) / 10)
    }
}
```
Üç çağrı yeri `ComboScale.short(Int(lfaStore.rawCombo) ?? 0)` / `ComboScale.short(lfaStore.localCombo)`
kullanır. `lfaStore.displayCombo` computed'ı **silinmez** (geriye uyum; başka
tüketicisi çıkarsa kırılmasın), yalnız bu üç yüzey kanonik dile geçer.

**Kazanç:** 1000 altında çıktı BİREBİR aynı (yeni oyuncu için sıfır değişim).
Üstünde `12,430` → `12.4K`. `minimumScaleFactor(0.35)` ölümü biter (8 haneli
combo'da hero okunmaz bir şerit oluyordu). 72pt monospaced glif dizisinin
per-tap layout churn'ü düşer.

**Mekaniğe dokunuyor mu: HAYIR.** Salt gösterim. Kesin sayı kaybolmuyor —
Chain Complete'te count-up ile geliyor (`LFAOmegatsuResultHost.swift:479-514`),
yani doktrinin koyduğu yerde: **performans BİTİNCE**.

---

#### V3 — Kimlik plakası odanın duvarına asılır

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `IdentityTitleNameplate(size: 12)` (:847, benzersiz)

**Değişen:** kazanılmış unvan (`STILL HAND` / `STORMBORN` / `UNBROKEN`) bugün
**yalnız `comboValue == 0` iken** render ediliyor; ilk tap'te adın odadan siliniyor
ve oyunun tamamı boyunca dönmüyor. Bir dojoda plaka duvardadır — antrenman
başladı diye inmez. Plaka hero yığınından çıkar, sticky lento ile `gameArea`
arasına, sola dayalı, statik olarak asılır.

**Silinen** (`:846-851`, `comboDisplay` içinde):
```swift
if comboValue == 0 {
    IdentityTitleNameplate(size: 12)
        .opacity(min(1.0, idleSubtitleBreath + 0.15))
        .padding(.bottom, normalizeHeight(3))
        .transition(.opacity)
}
```
**Eklenen** (body VStack'inde, `LFAModeStickyHeader(currentMode: .core)` ile
`gameArea` arasına):
```swift
// Duvar plakası — usta seni TANIR, ve tanıma süreklidir (idle'a özel jest değil).
// Kuşanmamışta kendi kendini gizler. Statik, hit-test kapalı → tap zone'a temassız.
IdentityTitleNameplate(size: 10, showRules: true)
    .opacity(0.45)
    .frame(maxWidth: .infinity, alignment: .leading)
    .padding(.horizontal, normalizeWidth(20))
    .padding(.top, normalizeHeight(6))
    .allowsHitTesting(false)
```
**Yan kazanç:** hero VStack'inden koşullu bir view çıkar → ilk tap'teki layout
değişimi ortadan kalkar (V1'in sabit-yükseklik gereksinimiyle birleşir).

**Mekaniğe dokunuyor mu: HAYIR.** Statik, `@AppStorage`/`UserDefaults` okur,
`.allowsHitTesting(false)` — full-screen `MultiTouchTapView` tap'i aynen alır.

---

#### V4 — `TAP TO START` → `TAKE THE POSITION`

> **KARAR (2026-08-05) — string REDDEDİLDİ (§9 soru 6).** `TAKE THE POSITION`
> hiç dokunmamış oyuncuya kazanmadığı bir hâli atfeder, duruşu ucuzlatır.
> Etiket yine değişti ama başka bir yöne: EN `◇ BEGIN THE WORK ◇` /
> TR `◇ ÇALIŞMAYA BAŞLA ◇` (landed, `Localizable.strings` `lfa.tier.idle`) —
> çabayı çağırır, duruş iddiasında bulunmaz. Aşağıdaki bölüm tarihsel kayıttır.

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `case .idle:         return "◇  TAP TO START  ◇"` (:1532, benzersiz)

**Değişen:** `case .idle:         return "◇  TAKE THE POSITION  ◇"`

**Neden:** idle etiketi bugün bir **mekanik talimatı** ("tuşa bas") — atari kabini
dili. Oyuncu o an bir tuşa basmayı değil **pozisyon almayı** yaşıyor (§5b "durmak
da bir harekettir", §10b "orada sordukları 1 soru hareketin kralıdır"). Talimat
oyuncuyu kullanıcı yapar; isimlendirme onu öğrenci yapar.

**V1 ile birlikte tasarlanmak zorunda:** hero `NOT YET` (sayaç dürüstçe konuşur)
+ etiket `TAKE THE POSITION` (oda durumu isimlendirir). İkisi aynı şeyi söylemez;
biri **ölçü**, öteki **duruş**. Davet kaybolmuyor, yer değiştiriyor.

**Mekaniğe dokunuyor mu: HAYIR.** `ComboTier.forCombo` eşikleri ve `rawValue`'lar
aynen; yalnız `label` string'i.

---

#### V5 — Kaçırma ile tüketme aynı cümleyi konuşmayı bırakır

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `?? "Chain completed. so how about you?"` (:627, benzersiz)

**Değişen:** pencere ister TÜKETİLSİN (Omegatsu ateşlendi) ister KAÇSIN (1.9s doldu),
bugün aynı havuz konuşuyor — kaçıran oyuncu zinciri tebrik eden bir cümle okuyor.
Ekran ona **olmayan bir şeyi** tebrik ediyor; dalgınlığın bedeli (§11'de kayıtlı)
ekranda hiç iz bırakmıyor.

~~**Ayrım için yeni state gerekmez:** `sendOmegatsu()` senkron olarak
`isOverlayVisible = true` yazar; bayrak zaten orada.~~

> 🔴 **BU GEREKÇE ÇÜRÜDÜ — LAND ÖNCESİ ÜÇ ŞART (2026-08-17, koda karşı ölçüldü).**
>
> Bayrak gerçekten senkron yazılıyor, **ama SIRASI TERS**. `sendOmegatsu()`
> gövdesinde (`LFAStore.swift:256-261`):
>
> ```
> canOmegatsu = false        // :259  ← ÖNCE
> omegatsuTimer?.cancel()
> isOverlayVisible = true    // :261  ← SONRA
> ```
>
> `canOmegatsu`nun düşen kenarını gözleyen handler, `isOverlayVisible`ı **henüz
> yazılmamış** (`false`) görebilir → **tüketme, KAÇIRMA sanılır** ve V5 tam olarak
> önlemek istediği yanlış cümleyi kendisi üretir. Ayrım `@Published` yayın
> sıralamasına yaslanamaz; sıralama SwiftUI'ın güncelleme turuna bağlıdır ve
> sözleşme değildir.
>
> **ŞART 1 — AÇIK LATCH.** Ayrım `omegatsuConsumedAt` gibi bir **damgaya** bağlanır
> (`sendOmegatsu` içinde yazılır, tüketici zaman penceresiyle okur). Yeni state
> **gerekiyor**; "gerekmez" cümlesi kaldırıldı.
> *(Sıra takası — `isOverlayVisible`ı yukarı almak — daha küçük görünür ama
> `sendOmegatsu` gövdesi MEKANİK YÜZEYİDİR ve LFA MEKANİKLERİ DONUK; damga
> ADDITIVE olduğu için tercih edilir.)*
>
> **ŞART 2 — FAZ İÇİ DARALTMA (`küçük 2`).** Düşen-kenar dalı
> `&& !lfaStore.isOmegatsuActive` ile daraltılır. Yoksa boss fazı sürerken
> kaçırılan **yeni** bir Ultimate penceresi, oyuncuya *"Chain completed"* tebriği
> okutur — yani ikinci bir yanlış cümle.
>
> **ŞART 3 — TEK VURUŞ (`küçük 1`).** V7'nin coach satırı ile V8'in modal
> eyebrow'u **aynı cümleyi** (`THAT WAS ONE.`) taşıyor; ikisi birlikte inerse
> **eşzamanlı çift vuruş** olur. Kural: `omegatsuResult` gelince coach satırı
> DÜŞÜRÜLÜR (`.onChange(of: omegatsuResult) → coachVisible = false`), ya da
> eyebrow'a farklı bir cümle verilir.
> ✅ **2026-08-17'de V8 TEK BAŞINA indi ve V7 BİLEREK alınmadı** — tek vuruş bu
> yüzden bugün korunuyor. V7 land edileceği gün bu şart aynı turda uygulanır.

```swift
if old {
    let pool = lfaStore.isOverlayVisible ? coachOmegatsuConsumedPrompts
                                         : coachWindowClosedPrompts
    let p = pool.randomElement() ?? "the window closed."
    showCoachPrompt(p, intensity: .hard, holdSec: 3.4)
}
```
Yeni havuz (`coachOmegatsuConsumedPrompts`'ın hemen altına, aynı dil, aynı küçük harf):
```swift
/// canOmegatsu KAÇTI (1.9s doldu) — dalgınlığın bedeli. §11.
private let coachWindowClosedPrompts: [String] = [
    "the window closed.",
    "it was open.",
    "gone. ask again.",
    "you looked away. how?",
    "IT WILL HURT MORE.",          // V6: zardan eşiğe taşındı
]
```

**Mekaniğe dokunuyor mu: HAYIR.** Var olan `showCoachPrompt` çağrısının hangi
string dizisinden beslendiği değişiyor. Timer/pencere/gesture/`LFAStore` gövdesi
el değmez; `isOverlayVisible` salt okunur.

---

#### V6 — Doktrinin en yüksek sesi zar atışından eşiğe taşınır

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `"RULE 1: IT HURTS MORE.",` (:130, benzersiz)

**Değişen:** `coachHardPrompts` havuzundan `"IT WILL HURT MORE."` (:130) ve
`"RULE 1: IT HURTS MORE."` (:131) **çıkarılır**. Bugün boş bir 1s tick'te %18
zarla patlıyorlar — yani hiçbir şeyi isimlendirmiyor, duvar kâğıdı oluyorlar.

İki satır zaten var olan iki eşik handler'ına yerleşir:
- `"IT WILL HURT MORE."` → V5'in `coachWindowClosedPrompts` havuzu (bakmayı
  bırakmanın bedeli).
- `"RULE 1: IT HURTS MORE."` → `coachUltimatePrompts` (:145-151, biriktirdiğini
  yakmadan önceki an).

Rastgele havuzda "quitters / ask again / comfort = loss" ailesi kalır — o bir
**davet**tir, hüküm değil.

**Neden:** 1. Kural'ın operasyonel yarısı *"why wait, just attack, track the pain"*
**bedel anına** aittir. Eşiğe bağlanınca cümle öğretmez, o anı adlandırır.

**Mekaniğe dokunuyor mu: HAYIR.** Var olan `showCoachPrompt` çağrı yerleri
arasında copy yönlendirmesi.

---

#### V7 — Hüküm vuruşu: `THAT WAS ONE.`

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `if !active { omegatsuStartedAt = nil }` (:548, benzersiz)

**Değişen:** faz biter, overlay 0.15s'de söner, modal sunucu turu kadar gecikir —
**hükmün anı boş.** Düşen kenara tek satır, kısa tutuş konur:

```swift
if !active {
    omegatsuStartedAt = nil
    // §2 — birim hareket: 3.7 saniyelik patlama zihinde "1" olur (13×13'ü 1 saymak).
    // Overlay exclusion kanonu: modal geliyorsa sus.
    if lfaStore.omegatsuResult == nil {
        showCoachPrompt("THAT WAS ONE.", intensity: .hard, holdSec: 1.6)
    }
}
```
_(Faz 3'te `omegatsuStartedAt` silinince bu blok yalnız coach satırından ibaret kalır.)_

**Neden:** §2 birebir: *"bir 'sınav hareketi' = Omegatsu fazı… zinciri tamamlayan
aksiyon — LFA'da tek tıklama değil."* Üstelik 6. Kural'ın hipnozunu aynı cümleyle
kurar. Bu ekranda söylenebilecek en yoğun dört kelime.

**Mekaniğe dokunuyor mu: HAYIR.** Var olan coach sistemine var olan bir edge'den
çağrı. `omegatsuResult == nil` gating'i zorunlu ve kondu. `showCoachPrompt` zaten
görünür prompt varken no-op (`:1326`). Yeni celebration host YOK.

---

#### V8 — Modalde iki vuruş: önce hüküm, sonra davet

**Dosya:** `Components/LFAGame/LFAOmegatsuResultHost.swift`
**Anchor:** `Text("◇  TRY AGAIN  ◇")` (:724, çift boşluklu, benzersiz — `Text("TRY AGAIN")` :731 AYRI bir literal, dokunulmaz)

**Değişen:** `Text("◇  THAT WAS ONE  ◇")`

**Neden:** bugün eyebrow ve hero aynı şeyi söylüyor (`TRY AGAIN` / `TRY AGAIN`) —
bir vuruş iki kez. Eyebrow **olanı adlandırır** (§2'nin birim hareketi), hero
**sıradakini çağırır** (§10'un AGAIN'i). V7 ile aynı kelime → faz sonu ve modal
tek an, iki yüzey, çelişkisiz. Hero (`:731`), 15'li mantra rotasyonu (`:109-126`)
ve footer `LASER FOCUS AGAIN` (`:665`) AYNEN kalır.

**Mekaniğe dokunuyor mu: HAYIR.** Tek string literal; layout/zamanlama/tier akışı
el değmez.

---

#### V9 — Kayıp anında bağırma, soruyu geri getir

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `showCoachPrompt("where?", intensity: .hard, holdSec: 2.5)` (:528, benzersiz)

**Değişen:** `showCoachPrompt("again. how?", intensity: .soft, holdSec: 3.0)`

**Neden:** combo eridiğinde ekran `.hard` amber ile bağırıyor — oyundaki tek
"başarısızlık için azarlama" anı. Doktrin kaybı cezalandırmaz, **yeniden sorar**:
*"Vazgeçeyim mi diye düşünürken 'nasıl vazgeçmem?' sorusunu patlatıyorum."*
Ayrıca sert/kayıp register'ı bu oyunda THE HURT sözlüğüne aittir ve kazanç
tarafına sızması açıkça yasaklanmıştır (`PnLCelebrationOverlay.swift:481`) —
kaçırılmış bir pencere likidasyon değildir.

**Doğrulandı:** `fileprivate enum CoachIntensity { case soft, medium, hard }`
(`:92`) — `.soft` mevcut ve zaten kullanımda (`:1425`).

**Mekaniğe dokunuyor mu: HAYIR.** Tek çağrı yerinin argümanları.

#### V10 — Tutulan nefesin adı (akış penceresi açılışı)

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `"DO NOT QUIT. CHAIN.",` (:158, benzersiz)

**Değişen:** dünya nefesini zaten tutuyor (`anticipating` → `heldBreath`,
`FocusChamberEnvironment.swift:167-179`) — sözsüz, mükemmel bir vuruş. Eksik olan
tek şey **açılan şeyin adı**; havuz bugün emir veriyor. Havuz pencereyi
adlandıran, talimat vermeyen satırlarla değişir:

```swift
/// canOmegatsu açıldığı an — §11 "3,7 sn = akış penceresi". Emir değil, isim.
private let coachOmegatsuPrompts: [String] = [
    "+ + +",                 // KALIR — bu bir vuruş, cümle değil
    "the window.",
    "it is open.",
    "open. now.",
    "here. this is it.",
]
```

**Mekaniğe dokunuyor mu: HAYIR.** String havuzu.

**Karşı-öneri (kayda geçsin):** OMEG pill'ine 1.9s geri sayım halkası **EKLENMEZ**.
Performansın içine kronometre koymaktır — 6. Kural ihlali.

---

#### V11 — `AGAIN` bir etiket değil, bir soru

**Dosya:** `NewComponents/Activity/InstantComboView.swift`
**Anchor:** `Text("AGAIN.")` (:376, benzersiz)

**Değişen:** `Text("AGAIN. HOW?")` — font/weight/renk aynı; `.firstTap`
(`"Laser Focus! &"`) ve kart başlığı (:76) el değmez.

**Neden:** §10 birebir: *"AGAIN = tekrar sor… nasıl diye sordun, cevap gelmediyse
tekrar soracaksın."* Kart bugün kelimeyi söylüyor, **soruyu düşürüyor.**
Kimlik varyantı YAPILMAZ — laser focus tek sorudur, herkes için aynı kalır.

**Mekaniğe dokunuyor mu: HAYIR.** Switch case'inde string literal. `comboPhase`
türetimi, gesture stack (:112-136) ve **KORUNAN** unseeded remount toplam-pop'u
(:143-148) el değmez.

---

#### V12 — Aynı hareket her yerde aynı cevabı alır (ses asimetrisi)

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `SFXManager.shared.haptic(.medium)` (:890, benzersiz)

**Değişen:** ekrana dokunmak → `playAttackThrottled(.lfaHit)` + `.medium` haptik
(`:260-261`). **TAP butonuna** basmak → yalnız haptik, **ses yok**. Aynı
`sendNormal()`, iki farklı duyusal dünya. TAP butonunun gövdesi tap zone
reçetesinin birebir aynısı olur:

```swift
lfaStore.sendNormal()
SFXManager.shared.playAttackThrottled(.lfaHit)
SFXManager.shared.haptic(.medium)
triggerPump()
recordTap()
```

**Neden güvenli:** aynı **throttle kanalı** (`SFXManager:417`, `minInterval: 0.08`)
→ ekran+buton dönüşümlü basılsa bile ses spam'i olmaz; `sfxEnabled` global
anahtarına zaten tabi.

**Neden:** 3. Kural — *"bu evrende sadece hareket yalan söylemez."* Aynı hareket
bir yerde duyuluyor, öbüründe duyulmuyorsa yüzeylerden biri yalan söylüyor.

**Mekaniğe dokunuyor mu: HAYIR.** Var olan Button action gövdesinde çıktı kanalı;
`sendNormal()` el değmez, YENİ GESTURE EKLENMEZ (mevcut Button yolu).

**Aynı aile — Faz 2'ye ertelendi (feel-test gerektirir):** `LFAButton.swift:437-461`
ve `InstantComboView.swift:118-132` de sessiz. Activity kartı LFA Play'den farklı
bir akustik bağlamda (feed) yaşıyor; aynı reçete oraya körlemesine kopyalanmaz.

---

#### V13 — `SCORE` kapsülü odanın ışığını kabul eder

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `Text(lfaStore.displayScore)` (:751, benzersiz)

**Değişen:** `.foregroundStyle(Color.brandCyan)` → `.foregroundStyle(wornAccent)`
ve `Capsule().strokeBorder(Color.brandCyan.accentBorder(), lineWidth: 0.5)` (:767)
→ `wornAccent.accentBorder()`.

**Neden:** sahnedeki her şey kuşanılan doktrinin rengini alıyor (hero sayı, dünya,
lazer darbeleri, aura, plaka) — ama SCORE kapsülü `brandCyan` sabit kodlu.
BUSHIDŌ dünyasında (sıcak altın oda) tek bir cyan kapsül duruyor: eski dilden
kalma bir yama. Kuşanmamış oyuncuda `wornAccent` zaten `.brandCyan`'a düşer →
görünüm birebir aynı kalır.

**Kasıtlı ayrım:** `apsAccent` (:699-706) **DEĞİŞMEZ** — oradaki cyan→amber→red
merdiveni bir **ısı semantiği** (0 / 1-15 / 16-25 / 26+), doktrin rengi değil.
Anlamı olan rengi kimliğe boyamak bilgi kaybı olur.

**Mekaniğe dokunuyor mu: HAYIR.**

---

#### V14 — Skor performans sırasında geri çekilir, hükümde öne çıkar

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `.coachmarkAnchor("lfa.score")` (:359, benzersiz)

**Değişen:** body VStack'indeki `scoreBubble` çağrısına iki modifier eklenir
(kapsülün kendi `@ViewBuilder`'ı ve `rawScore != "0"` görünürlük koşulu el değmez):

```swift
scoreBubble
    .allowsHitTesting(false)
    .opacity(chainLive ? 0.28 : 1.0)
    .animation(.easeInOut(duration: 0.45), value: chainLive)
    .padding(.top, normalizeHeight(8))
    .coachmarkAnchor("lfa.score")
```
Yardımcı (computed, `wornAccent`'in yanına):
```swift
/// Zincirin İÇİNDE miyiz? (6. Kural — performans sırasında defter geri çekilir.)
private var chainLive: Bool { lfaStore.rawCombo != "0" }
```

**Neden:** *"Performans esnasında hesap kitap yok… Performansı tamamladıktan
sonra analiz yapılmalı, feedback alınmalı."* Skor defterdir; zincirin içindeyken
bir adım geri çekilir, çıkınca öne gelir.

**Erişim kaybı YOK:** kapsül ekranda kalır (okunur, %28'de), Chain Complete'te
tam güçle count-up eder.

**Perf:** `value:` **Bool** — animasyon zincir başına 2 kez tetiklenir, per-tap
ASLA. Tap-frekans yasağına girmez.

**Mekaniğe dokunuyor mu: HAYIR.** Yalnız opaklık.

---

#### V15 — Bedel yalnız başarısızlıkta telaffuz edilmesin

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `.coachmarkAnchor("lfa.omeg")` (:1070, benzersiz)

**Değişen:** `ONE` ve `OMEG` bugün birebir aynı afordans. 1M bedeli tek bir yerde
duyuluyor: reddedilme toast'ı `"Not enough P1X for Onegetsu (1M required)"`
(`LFAStore.swift:156-158`). Yani **ertelenmiş ödülün fiyatı yalnızca hata mesajı
olarak var.** `rightButton`'a duran fiyat künyesi eklenir — kapsül geometrisine
GİRMEZ (`matchedGeometryEffect` göstergesi bozulmasın diye `.overlay(alignment: .bottom)`):

```swift
.overlay(alignment: .bottom) {
    if !lfaStore.canOmegatsu {
        // §11 — Onegetsu 1M P1X = ertelenmiş ödül. Fiyat duruyor, ödeyene kadar.
        Text("\(P1XSymbol.symbol)1M")
            .font(.system(size: normalize(7), weight: .black, design: .monospaced))
            .foregroundStyle(Color.brandPurple.opacity(0.45))
            .tracking(1)
            .offset(y: normalizeHeight(11))
            .allowsHitTesting(false)
    }
}
.animation(.easeInOut(duration: 0.25), value: lfaStore.canOmegatsu)
.coachmarkAnchor("lfa.omeg")
```
`P1XSymbol.symbol` **ZORUNLU** (`Extensions&Enums/P1XSymbol.swift:78`) — oyun içi
para asla `$` ile yazılmaz. `TrueScale` gereği para ölçeklenmez; `1M` burada
ölçekleme değil **sabit fiyat etiketi**dir (backend sabiti, birebir literal).

**Mekaniğe dokunuyor mu: HAYIR.** Bakiye OKUNMAZ, buton devre dışı bırakılmaz,
yeni gate yok — 1M kontrolü backend'de kalır. Sıfır yeni reaktif kaynak
(statik literal + zaten observe edilen `canOmegatsu`).

---

#### V16 — Dōjō'nun kapısındaki tabela doğruyu söyler

**Dosya:** `Components/LFAGame/LFAPairSelectCard.swift`
**Anchor:** `case .core:        return "Tap chains. Earn drops."` (:48, benzersiz)

**Değişen:** `case .core:        return "The first discipline. Ask again."`

**Neden:** mevcut copy oyunu **loop'uyla** tanımlıyor: tıkla, düşsün. §10:
*"LFA bir oyun modülünün adı değil, **doktrinin birinci disiplinidir**."*
Odanın kapısındaki tabela odanın ne olduğunu yanlış söylüyor. Diğer 5 mode
subtitle'ı aynı sözlüğe çekilebilir ama **bu turun kapsamı yalnız `.core`**.

**Mekaniğe dokunuyor mu: HAYIR.** Navigasyon ve `LFAModeRouter` aynen; salt copy.

---

#### V17 — Performans anında 7 sayısal yüzey → 4

> **KARAR (2026-08-05) — bu tasarım GEÇERSİZ (§9 soru 4).** Erteleme değil,
> **kaldırma**: üç tier yüzdesi zincir sırasında hiç gösterilmez, yalnız
> `StreakHubView`'da yaşar. `ratesRevealed` state'i açılmadı; kolonlar,
> hairline ve ölü yardımcılar (`tierCol`/`tierDivider`/`formatRate` + snapshot
> oran alanları) silindi (landed). Aşağıdaki bölüm tarihsel kayıttır.

**Dosya:** `Components/LFAGame/DropMultiplierLockedOverlayHost.swift`
**Anchor:** `tierCol(label: "PRIMAL",  value: snap.primal,  color: Color.brandRed)` (:207, benzersiz)

**Değişen (yalnız NE ZAMAN render edildiği):** PRIMAL/ANCIENT/PARAGON drop
oranları — 4 ondalığa kadar (`<0.0001%` … `1M%`) — bugün 1.9s→3.7s do-or-die
zincirinin **ÜSTÜNDE**, banner'ın 6.0s ömrü boyunca duruyor. Banner zincir
sırasında `DROP LOCKED` + `×N combo`'yu tutar (kilidin GERÇEKLEŞTİĞİ olgusu —
bu bir **hüküm**, analiz değil); üç tier yüzdesi kararın çözülmesinden sonra
belirir.

```swift
@State private var ratesRevealed = false
```
Banner tetik bloğunda (mevcut `lastP1xEarned != "0"` yolunda, `snap` kurulduktan
sonra) tek-atış:
```swift
ratesRevealed = false
DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
    withAnimation(.easeOut(duration: 0.35)) { ratesRevealed = true }
}
```
Tier HStack (`:205-213`) sarılır:
```swift
// 6. KURAL — analiz performanstan SONRA. Ultimate→Omegatsu 1.9s penceresi
// T+3.0'da çoktan çözülmüştür; boss fazındaysak hâlâ susarız.
if ratesRevealed && !lfaStore.isOmegatsuActive {
    HStack(spacing: 0) { ...mevcut üç kolon aynen... }
        .transition(.opacity)
}
```
Banner kapanışında (`omegatsuResult` geldiğinde ya da 6.0s dolduğunda)
`ratesRevealed = false` ile sıfırlanır.

**Erişim kaybı YOK:** hiçbir sayı silinmiyor, aynı banner'da 3.0s sonra ve
`formatRate` ile birebir aynı biçimde beliriyor.

**Mekaniğe dokunuyor mu: HAYIR.** `computeComboMul` (:272-277), backend formül
aynası, 1.000.000 cap, `formatRate` (:286-294), 6.0s fade, tetik koşulu — hiçbiri
değişmez. Aynı `snap` değerleri bir beat sonra çizilir. `isOmegatsuActive` bu
leaf host'un zaten observe ettiği bir published property → kök hiyerarşiye yeni
reaktif kaynak eklenmez.

---

### FAZ 2 — ODA (sahne ağırlığı)

#### V18 — Zemin: dört dünyanın üçü havada duruyor

**Dosya:** `Components/LFAGame/FocusChamberEnvironment.swift`
**Anchor:** `// Sıcak taban çizgisi — demir ocağı ağzı.` (:400, benzersiz)
**İkinci anchor:** `// 3+4) İmza motif + ambient parçacıklar — "Ambient World" ayarına tabi` (:243, benzersiz)

**Değişen:** TETSU'nun bir zemini var (`:401-406`: alttan `LinearGradient` +
`h*0.22` bant + blur 12) — ve TETSU tek "yer" gibi okunan dünya. BUSHIDŌ (`.enso`),
TEMPEST (`.storm`) ve nötr oda (`.chamber`) için taban katmanı **hiç yok**:
gradient → vinyet → boşluk. Ensō ışık huzmeleri "üstten" iniyor ama indikleri bir
yer yok.

Forge tabanı `motif(...)` `switch`'inden çıkarılıp ortak, **statik** bir
`floor(cfg:w:h:energy:)` katmanına yükseltilir; her dünya kendi zeminini alır:

| Dünya | Zemin | Bileşim |
|---|---|---|
| bushido | tatami dikiş hattı | 2 hairline `Color(hex:"E8E0CD").opacity(0.05)`, `h*0.72` ve `h*0.78`, perspektif için farklı genişlik |
| tempest | ıslak zemin yansıması | accent'in aşağı doğru soluk `LinearGradient` yansıması |
| tetsu | **bugünkü kor hattı, birebir** | mevcut gradient + `h*0.22` + `blur(12)` |
| chamber (nötr) | tek soluk ufuk hairline | `brandCyan.opacity(0.06)` |

**Yerleşim:** `motif()` çağrısından ÖNCE, `particles()`'ın ARKASINDA — ve
`if fxAmbientOn` bloğunun **DIŞINDA**. Zemin bir *ambient hareket* değil, odanın
**yapısı**dır; "Ambient World" kapalı oyuncu da bir odada durmalıdır.
Sıfır `@State`, sıfır animasyon, sıfır yeni blur (tetsu'nun mevcut blur 12'si
korunur). `energy` yalnız opacity'yi ölçekler.

**Neden:** zemin, "duruş"un fiziksel ön şartı. §5b: ölçü **pozisyonla** tutulur —
pozisyon alacak bir yer olmalı.

**Mekaniğe dokunuyor mu: HAYIR.** Hit-test kapalı arka plan katmanı; `LFAStore`'a,
tap-zone'a, pencerelere temassız.

---

#### V19 — Giriş kadansı: `ItemStageView.enter()` emsali LFA'da hiç yok

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `heavyHaptic.prepare()` (:398, benzersiz)

**Değişen:** `ItemStageView.enter()` tek-atış bir **varış** kurar
(`lit`→`heroIn`→`bandIn`→`actionsIn`). LFA Play'de hiçbir şey yok: tüm ekran aynı
frame'de belirir. Yani sahne, oyuncu ODAYA GİRMEDEN önce zaten kurulmuş oluyor.

Üç tek-atış `@State` + `onAppear` kademesi:
```swift
@State private var floorLit    = false
@State private var heroSettled = false
@State private var railIn      = false
```
```swift
// SAHNE VARIŞI — "bir yere geldim" bir SIRALAMADIR: önce ışık, sonra sen,
// sonra araçların. Aynı anda gelirse hiçbiri gelmemiş olur. Tek atış.
withAnimation(.easeOut(duration: 0.35)) { floorLit = true }
withAnimation(.spring(response: 0.45, dampingFraction: 0.85).delay(0.12)) { heroSettled = true }
withAnimation(.easeOut(duration: 0.40).delay(0.28)) { railIn = true }
```
Uygulama: `gameArea` → `.opacity(heroSettled ? 1 : 0)` + `.offset(y: heroSettled ? 0 : normalizeHeight(10))`;
`actionButtons` → aynı dil `railIn` ile; V18 zemin katmanı `floorLit`.

**KRİTİK KISIT:** `MultiTouchTapView` ZStack'te ayrı bir kardeş — kadansa
**dahil edilmez**, 0. frame'den itibaren canlı kalır. Varış hiçbir tap'i yemez.

**ZORUNLU cleanup:** `onDisappear`'daki mevcut `Transaction(disablesAnimations)`
snap bloğuna (`:511-518`) üç bayrak da eklenir — hızlı tab geçişinde yarım kadans
kalmasın.

**Mekaniğe dokunuyor mu: HAYIR.** Salt opacity/offset; tap zone kadansın dışında.
`repeatForever` YOK (üçü de tek atış).

---

#### V20 — Aksiyon rayı zeminsiz: `.display` dili LFA'ya hiç uğramamış

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `private var actionButtons: some View {` (:869, benzersiz)

**Değişen:** üç `.ultraThinMaterial` kapsül boşlukta asılı. `TierFrameView`'in
`.display` sahneleme dili tam olarak bunu çözüyor ve LFA'da kullanılmıyor:
(1) **oturma gölgesi** — "relic havada asılı değil, sahnede DURUR";
(2) **dövülmüş-metal bevel** stroke.

HStack'in ARKASINA statik bir **ray plakası**:
```swift
.background {
    ZStack {
        RoundedRectangle(cornerRadius: normalize(34), style: .continuous)
            .fill(.black.opacity(0.22))
        RoundedRectangle(cornerRadius: normalize(34), style: .continuous)
            .strokeBorder(
                LinearGradient(colors: [.white.opacity(0.35), .clear, .black.opacity(0.45)],
                               startPoint: .top, endPoint: .bottom),
                lineWidth: 1
            )
    }
    .background(alignment: .bottom) {
        Ellipse().fill(.black.opacity(0.45))
            .frame(height: normalize(18))
            .blur(radius: normalize(14))
            .offset(y: normalizeHeight(18))
    }
    .allowsHitTesting(false)
}
```

**KRİTİK:** plaka arka planda ve `.allowsHitTesting(false)`; üç Button'un kendi
hit-region'ları ve altındaki full-screen `MultiTouchTapView` **birebir korunur**.
Yeni gesture YOK.

**Perf:** tek statik `blur(14)` (küçük ellips, animasyonsuz) — GPU'da bir kez
kompoze edilir, per-frame maliyeti yok.

**Neden:** silah rafı duvara monteli olur. Rafı monte edince aletler "UI" olmaktan
çıkıp **ekipman** olur.

**Mekaniğe dokunuyor mu: HAYIR.** Salt arka plan; hit-test topolojisi değişmez.

---

#### V21 — Kapıdaki slab, lento olur

**Dosya:** `Components/LFAGame/LFAPairSelectCard.swift`
**Anchor:** `struct LFAModeStickyHeader: View {` (:183, benzersiz)

**Değişen:** `LFAPairSelectCard` bugün Pro'nun coin seçicisi ve Terminal'in
tüccar satırıyla **birebir aynı bileşen ve aynı dolgu** (`.colorBlack.opacity(0.2)`
slab + caret). Dünya full-bleed, sahne ışıklı — ve üstte bir liste satırı: dojonun
içindeki en gürültülü chrome.

`LFAPairSelectCard` + `LFAModeStickyHeader`'a chrome varyantı eklenir:
```swift
enum Chrome { case card, lintel }
```
`LFAModeStickyHeader(currentMode:chrome:)` — **varsayılan `.card`** (diğer 5 mode
ve tüm mevcut çağrı yerleri birebir aynı kalır). Yalnız `.core` sahnesi `.lintel`
geçer: dolgu kalkar, yerine **alt hairline** (`wornAccent.opacity(0.18)`, 0.5pt) +
aynı ikon/başlık/caret.

**Tap davranışı, sheet, `LFAModeRouter` route'u BİREBİR aynı** — erişim kaybı yok,
yalnız ağırlık. Lento (kapı üstü kiriş) bir **mekânın** işaretidir; slab bir
listenin.

**Mekaniğe dokunuyor mu: HAYIR.** Salt chrome.

---

#### V22 — Karşılama earned-only olmaktan çıkar (gate GEVŞETİLİR)

> **KARAR (2026-08-05) — ONAYLANDI ve LANDED (§9 soru 2).** Kapı kazanılmadan
> da açık: kazanılmışlık kapıdan isim törenine taşındı. Uygulanan tek sapma —
> nötr tepe genliği 0.55 (belgedeki ~0.32 yerine) ve nötr accent `brandCyan`,
> nötr sting `ActionSound.mantra`; ritüel metni EN+TR'ye alındı çünkü artık yeni
> oyuncu görüyor.

**Dosya A:** `Components/LFAGame/FocusChamberEnvironment.swift`
**Anchor:** `guard activeWorn != nil else { return }` (:205, benzersiz)
**Dosya B:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `guard ownsIdentityLine else { return }` (:412, benzersiz)

**Değişen:** iki karşılama töreni de kimlik item'ı olmayana kapalı —
`igniteInvestiture()` kuşanmasızda sessizce dönüyor (arena eğilmiyor), dojo
ritüeli `ownsIdentityLine` şartına bağlı. Sonuç: **ilk oturumdaki oyuncu — "bir
yere geldim" hissine en muhtaç kişi — hiçbir karşılama almıyor.**

- **A.** `neutralWorld && activeWorn == nil` iken `igniteInvestiture()`
  `brandCyan` ile ve **azaltılmış genlikte** çalışır (0.62 → ~0.32 tepe, aynı
  1.6s easeOut).
- **B.** ritüel bloğu, kimliksiz oyuncuya **unvansız** sürüm gösterir:
  `◇ THE DŌJŌ ◇` + `MantraVault.baseMantra`, doktrin sting'i yerine mevcut nötr
  `ActionSound.mantra`; aynı 2.4s, aynı `lfaStore.omegatsuResult == nil` +
  `CelebrationExclusion.coachmarkActive` kapıları, aynı
  `dojoRitualShownThisSession` tek-atış kilidi.

**Kazanılmışlık çizgisi korunur:** unvan YOK, motif YOK, doktrin rengi YOK,
doktrin davulu YOK. Yalnız "buraya girdin" beyanı.

**Neden:** §1 — *"Özel değilim."* Kapı kazanılmadan önce de açıktır; kazanılan şey
odanın **rengidir**, odaya **girmek** değil.

**Mekaniğe dokunuyor mu: HAYIR.** Yeni gate yok; **var olan bir gate gevşiyor**
(erişim kaybı değil, kazancı).

---

#### V23 — Sahne ışığı "süs" sayılmayı bırakır + boşa dönen iki sürücü durur

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `.background { if EffectsSettings.ambientOn { focusChamberAura } }` (:351, benzersiz)
**İkinci anchor:** `glowBreath = 0.22` (:476, benzersiz)

**İki ayrı bulgu, tek dokunuş:**

**(a) Işık kaybı.** `focusChamberAura` — sayının **kendi ışık kaynağı**
(3 additive radial, blur YOK, bilinçle ucuz) — tümüyle `ambientOn`'a bağlı. Ayar
kapatılınca merkezde kaynak kalmıyor: 72pt hero düz metne düşüyor, sahne
düzleşiyor. Oysa panel "Ambient World" (**idle hareket**) diyor, "ışıksız oda"
demiyor.
→ Aura ikiye ayrılır: **statik çekirdek** (L2 gövde taban genliği + L3 tap flash'ı)
her zaman render edilir; yalnız **nefes terimi** (`glowBreath` çarpanı) ve
L1 skirt `ambientOn`'a bağlanır.

**(b) Boşa dönen sürücüler.** `onAppear`'daki iki `repeatForever`
(`glowBreath` 2.6s :475-477, `idleSubtitleBreath` 2.4s :478-480) `ambientOn`'a
**hiç bakmıyor** — ayar kapalıyken de başlıyorlar. `glowBreath`'in tükettiği tek
view o anda render edilmiyor → **hiçbir şeyi sürmeyen kalıcı animasyon döngüsü.**
→ İkisi `guard EffectsSettings.ambientOn` ile sarılır
(`FocusChamberEnvironment.startAmbient()`'in :476 zaten uyguladığı desenin
birebir aynısı). Mevcut `onDisappear` snap bloğu (:511-518) aynen kalır.

**Perf:** ayar AÇIKken bugünkünden **daha ucuz** (bir katman az); KAPALIyken
+1 statik radial ama **−2 `repeatForever`**. Net kazanç.

**Mekaniğe dokunuyor mu: HAYIR.**

---

#### V24 — İki merkez → net katman ayrımı (shōmen)

**Dosya:** `Components/LFAGame/FocusChamberEnvironment.swift`
**Anchor:** `private func chwEmblem(_ cfg: WorldConfig, w: CGFloat, h: CGFloat, energy: CGFloat) -> some View {` (:453, benzersiz)

**Değişen:** kodda üç ayrı yerde "**sayıyı çerçeveler**" yazıyor. Ama
`ChwWarpEmblem` `.position(x: w*0.5, y: h*0.4)` — **tam ekran yüksekliğinin**
kesri (`GeometryReader` + `ignoresSafeArea`); aura + hero sayı ise `gameArea`'nın
merkezi (`aspectRatio(1)` akışı). İkisi **farklı koordinat sistemlerinden**
geliyor; hizalanmaları kaza eseri ve cihaz yüksekliğine göre kayıyor. Bu
"kompozisyon" değil "az ıskalamış hizalama" olarak okunur ve gözün odağını böler.

**Seçilen çözüm (A — kasıtlı ayrım, ölçüm gerektirmez):** amblem `y: h * 0.34`'e
çekilir ve rolü **arka duvar arması (shōmen)** olarak sabitlenir; aura + sayı
ön plandaki ışık kalır. Yanlış yorumlanan üç yorum satırı ("sayıyı çerçeveler")
düzeltilir. Duvar (V24) + zemin (V18) + ön plan ışığı = **oda**.

**REDDEDİLEN (B — gerçek hizalama):** `GeometryReader`/`anchorPreference` ile
ölçmek YASAK bölgeye girer (kök `overlayPreferenceValue`+`Anchor` → AttributeGraph
donması dersi, build 71-78). Gerekirse yalnız düz `CGFloat` parametre ile yapılır,
asla ölçümle.

**Mekaniğe dokunuyor mu: HAYIR.** Konumlandırma sabiti; yeni reaktif kaynak yok.

---

### FAZ 3 — TAŞIMA + HİJYEN (sim doğrulaması gerektirir)

#### V25 — Faz şeridi beyaz duvarın arkasından çıkar

**Dosya A:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `private var omegatsuPhaseStrip: some View {` (:713, benzersiz)
**Dosya B:** `Components/Signal/OnegetsuOverlay.swift`
**Anchor:** `// 3. Dust particles — drifting from laser line` (:68 civarı, implementasyonda birebir teyit edilecek)

**Değişen:** `omegatsuPhaseStrip` `gameArea`'nın üstünde (tab içeriği);
`LFAOnegetsuOverlayHost` ise MainTabView:419'da `.overlay` — yani **tab
içeriğinin ÜSTÜNDE**. Overlay `Color.white.opacity(bgOpacity)` ile başlıyor,
fade **0.5s gecikmeli + 3.2s linear**. Yani do-or-die penceresinin ilk saniyeleri
boyunca şerit tamamen yıkanıyor — ve `paused: !isOmegatsuActive` sayesinde
**sadece görünmediği anda** 60Hz tick atıyor. Oyunun en kritik 3.7 saniyesinde
tek zaman göstergesi hem görünmez, hem de tam o anda per-frame ücret ödüyor.

**Tükeniş overlay'in kendi kompozisyonuna taşınır — SAYI OLARAK DEĞİL.**
`OnegetsuOverlay`'de bilinçli olarak hiç sayı yok (6. Kural'a birebir uygun);
bu korunur. Siyah lazer çizgisinin **kendi uzunluğu** kalan süreyle kısalır:
```swift
@State private var windowDrain: CGFloat = 1.0
// lazer grubuna:
.scaleEffect(x: windowDrain, anchor: .trailing)
// onAppear, mevcut giriş koreografisinin YANINDA (t=0 lazer 0.08s'i bozmadan):
withAnimation(.linear(duration: 3.7)) { windowDrain = 0.0 }
// onDisappear — ZORUNLU snap:
var snap = Transaction(); snap.disablesAnimations = true
withTransaction(snap) { windowDrain = 1.0 }
```
Çizgi kısalırken oyuncu "pencere kapanıyor"u **okumaz, görür.**

`LFAPlayView` tarafında `omegatsuPhaseStrip`, `omegatsuStartedAt` ve
`.onChange(of: lfaStore.isOmegatsuTriggered)` kaldırılır → bir `TimelineView` ve
bir `onChange` eksilir. (V7'nin coach satırı `isOmegatsuActive` düşen kenarında
kalır.)

**Neden:** 6. Kural — performans sırasında hesap kitap yok. Bar sayı değildir;
**acının nerede olduğunu gösteren istasyon işaretidir** (§8).

**Mekaniğe dokunuyor mu: HAYIR.** 3.7s sabiti (`lfa.config.ts OMEGATSU_PHASE_MS`)
değişmez. `MultiTouchTapView(maxTouches: 4, swipeThresholdPt: 30)` ve
`handleTap`/`handleSwipe` (`:86-91`, `:133-153`) **hiç ellenmez** — salt çizim.
`repeatForever` YOK (tek atış, süresi faz süresi kadar).

---

#### V26 — Hijyen: sahne yüzeyini küçültür

**Dosya:** `View/Main/Game/LFAPlayView.swift`
**Anchor:** `@StateObject private var tycoonVM = TycoonViewModel()` (:20, benzersiz)

**Silinen (hiçbirinin tetikleyicisi yok):** `tycoonVM` (:20) + `showTutorial`
(:24) + `showHarvestSheet` (:25) + iki `.sheet` bloğu (:387-395) +
`subHeaderIcon(...)` (:1096-1116, çağıran yok).

**Not:** `TycoonViewModel.init` ağ çağrısı yapmıyor — bu bir **perf iddiası değil,
denetim yüzeyi temizliği**: dojo sahnesinde bağlanmamış iki modal ve kullanılmayan
bir buton fabrikası duruyor. `LFATutorialView` ve `PassiveHarvestSheet` kendi
route'larından erişilebilir kalır → **erişim kaybı yok**.

**Kapsam dışı bırakılan ölü kod (ayrı tur):** `LFAStore.swift:38,70-73,308-321`
(gövde dokunulmazlığı), `LFASlashFX.swift:28-36,81-83`, `LFAButton.swift:494-561`.

**Mekaniğe dokunuyor mu: HAYIR.**

---

## 4. 6. Kural uygulaması — oyun sırasındaki sayılar

> *"Sayarak limitleri aşamazsın. Limit aşmak istiyorsan saymayacaksın. Sonradan,
> kontrol etmek ve öğrenmek için, performans tamamlanınca sayabilirsin."*

**Bu turda hiçbir sayı SİLİNMEDİ.** LFA'nın sayısal çıktısı donuk ve hero combo
oyunun kalbi. 6. Kural'ın bu spec'teki karşılığı **hiyerarşi ve zamanlama**dır.

### Ham sayım — canlı bir zincir sırasında ekranda EŞZAMANLI olabilenler

| # | Yüzey | Bugün | Bu spec'ten sonra |
|---|---|---|---|
| 1 | Hero combo (72pt) | **ham tam sayı**, `minimumScaleFactor(0.35)` | 0'da **BOŞ** (glif yok — `LFAPlayView:1052` `comboValue == 0 ? ""`) · >0'da **HAM TAM SAYI, ÖLÇEKLENMİYOR** — hero `rawCombo` basıyor, `displayCombo`'yu değil ⟨düzeltildi 2026-08-17, koda karşı ölçüldü⟩ |
| 2 | `N APS` (sağ üst) | tam sayı, 5Hz | **AYNEN** — biyolojik dürüstlük sinyali, ısı semantiği |
| 3 | `SCORE N` (kart altı) | tam güç | zincirin içinde **%28'e çekilir** (V14), çıkınca geri gelir |
| 4 | Merkez `+N` pop | K/M/B, 0.28s coalesce | **AYNEN** — KORUNAN kanal, dokunulmadı |
| 5 | Tier kelimesi | kelime (sayı değil) | idle etiketi `TAKE THE POSITION` (V4) |
| 6 | `×N combo` (DROP LOCKED) | count-up | **AYNEN** — kilidin gerçekleştiği **olgu**, analiz değil |
| 7-9 | **3 tier drop yüzdesi** (4 ondalık) | 6.0s boyunca, do-or-die zincirinin üstünde | **TAMAMEN KALDIRILDI** — erteleme DEĞİL. Bu dosyanın R7 satırı zaten *"reveal tasarımı iptal, yüzdeler zincirden tamamen kalktı"* diyor; `LFAPlayView`de yüzde/`ratesRevealed` yüzeyi YOK (grep 0) ⟨düzeltildi 2026-08-17⟩ |

**Eşzamanlı sayısal yüzey: 7-9 → 4.** Karar anında ekranda kalanlar: hero (**ham**),
APS, `+N` pop, `×N` kilit olgusu. Skor geri planda, oranlar **kalktı**.

> 🔴 **DÜRÜST MUHASEBE — bu tablo bir kez fazla güçlü göstermişti (düzeltme 2026-08-17,
> her satır koda karşı ölçüldü).** Üç iddia bayattı ve üçü de tabloyu olduğundan
> iyi gösteriyordu:
>
> 1. **Hero ÖLÇEKLENMİYOR.** V2 iptal edildi; `comboDisplay` (`LFAPlayView:1052`)
>    `lfaStore.rawCombo` basıyor — ölçekleyen `displayCombo`/`formatCombo`
>    (`LFAStore:215`) mevcut ama **hero onu kullanmıyor**. Tablo "12.4K" vaat
>    ediyordu; ekranda ham tam sayı var.
> 2. **Yüzdeler ERTELENMEDİ, KALDIRILDI.** Dosyanın kendi R7 satırı bunu söylüyor
>    ama tablo hâlâ "T+3.0'a ertelenir" diyordu — aynı dosyada iki gerçek.
> 3. **⟨1000 ALTINDA KISALTMA ETKİSİZ.** `formatCombo` (`LFAStore:225`) 1000'in
>    altında değeri **birebir** döndürüyor ("yeni oyuncu için sıfır değişim").
>    Yani ölçekleme yeni oyuncunun ekranında hiç devreye girmez — "7-9 → 4"
>    kazancının bir kısmı **hiç oyuncuya değmeyen** bir kazançtır.
>
> Ve hero'nun sıfır hâli **ZATEN** ZeroLaw'a uygun: kelime değil **boşluk**
> (`comboValue == 0 ? ""`). Bu, ZERO LAW kaleminin (`LFAButton:324` `0X` ·
> `LFAGame:76` `0`) doğru muamelesinin **kelime değil GİZLEME** olduğuna üçüncü
> emsaldir — diğer ikisi `scoreBubble` (`:993`) ve buradaki hero.

### Kalan / taşınan / ölçeklenen

- **KALAN (dokunulmadı):** APS (ölçüm dürüstlüğü), `+N` merkez pop (KORUNAN kanal),
  `×N combo` (hüküm), Chain Complete'in tüm count-up'ları (SCORE / PEAK APS /
  STREAK / `chain #N` / `+N P1X` günlük bonus / heat `×3-×8`).
- **TAŞINAN (zaman olarak):** 3 tier drop yüzdesi → banner içinde T+3.0 (V17).
  Yüzey değişmedi, **an** değişti.
- **ÖLÇEKLENEN:** hero combo → `ComboScale.short` (V2). Kesin sayı Chain
  Complete'te count-up ile geliyor — doktrinin koyduğu yerde, **performans bitince**.
- **YASALAŞAN:** hero `0` → `NOT YET` (V1). ZERO LAW LFA'nın kalbine indi.
- **YUVARLAMA YÖNÜ:** yukarı → **aşağı** (V2). *"Sayı kaybedince aşağı
  yuvarlıyorum."* Oyuncuya sahip olmadığı sayı gösterilmez.

### P1X sembol sınırı

Oyun içi para tek yerde beliriyor: V15'in fiyat künyesi →
`P1XSymbol.symbol` (`Extensions&Enums/P1XSymbol.swift:78`) **zorunlu**, `$` YASAK.
`TrueScale` gereği **para ölçeklenmez**: `1M` burada bir ölçekleme değil, backend
sabitinin birebir etiketi. `ComboScale` yalnız **efor** sayacına uygulanır, para
yüzeylerine ASLA.

### ZERO LAW kapsamı

Combo bir **efor/ilerleme** sayacıdır (para değil) → ZeroLaw kapsamındadır.
`StreakHubView.swift:265-332` bu yasayı 80pt'de zaten uyguluyor
(`ZeroLaw.dayOne`), `ItemStageView` `ZeroLaw.notYet` kullanıyor, `scoreBubble`
zaten `rawScore != "0"` ile kendini gizliyor — **yalnız LFA'nın kalbi yasadan
muaf kalmıştı.** V1 bunu kapatır. `apsReadout` (`liveAPS == 0` → opacity 0.25)
bu turda **kapsam dışı** bırakıldı: APS anlık bir **ölçüm**dür, birikim değil;
0 APS gerçek bir okumadır ve `UNMEASURED` yalanı olur. (Bkz. §9 soru 3.)

> **KARAR (2026-08-05):** kapsam dışı kalması KALICIDIR — *ZERO LAW ölçümleri
> kapsamaz.* Yasa iki cümlede: **canlı ölçüm = rakam** (`apsReadout`, Chain
> Complete PEAK APS), **alınmamış rekor = kelime** (`LFAGame` MR kutusu
> `UNMEASURED`). Kod bu ayrımı zaten uyguluyordu; hiçbir satır değişmedi.

---

## 5. Riskler

| # | Risk | Neden gerçek | Azaltma |
|---|---|---|---|
| R1 | **Hero layout sıçraması** | 30pt kelime ↔ 72pt rakam takası ilk tap'te Spacer'ları oynatır — oyunun İLK anı zıplar | V1'in ZORUNLU sabit-yükseklik kabı (`minHeight/maxHeight = normalize(80)`) + V3'ün plakayı hero yığınından çıkarması. İkisi birlikte land edilmezse R1 kesin gerçekleşir. |
| R2 | **`contentTransition(.numericText())` kelimede** | numericText sayısal olmayan string'de garip morph üretir | V1'de `heroIsWord ? .opacity : .numericText()` |
| R3 | **Sheen mask hizasızlığı** | `Text(lfaStore.rawCombo)` dosyada İKİ kez; yalnız biri değişirse foil süpürme sayının şeklinden kayar | İkisi de `heroText` + aynı `numeralFont` kullanır. Grep ile 0 kalıntı doğrulanır. |
| R4 | **Duvar plakası tap yiyor** | V3 plakayı outer VStack'e taşıyor; `gameArea`'nın `.allowsHitTesting(false)` şemsiyesi altında değil | Plakada **kendi** `.allowsHitTesting(false)` zorunlu |
| R5 | **Giriş kadansı ilk tap'i yiyor** | En pahalı olası hata: oyuncunun ilk dokunuşu kaybolursa oyun bozuk hissedilir | `MultiTouchTapView` ZStack kardeşi; kadans **yalnız** `gameArea` + `actionButtons` + zemin katmanına uygulanır. Sim'de 0.05s'de tap testi zorunlu. |
| R6 | **Ray plakası hit-region değiştiriyor** | `.background` + `Ellipse` üç Button'un dokunma alanını gölgeleyebilir | Plaka `.background` içinde ve `.allowsHitTesting(false)`; Button'ların kendi `LFAPressStyle` hit-region'ı ölçülür |
| R7 | ~~**V17 reveal timer banner ömrüyle çakışır**~~ — **DÜŞTÜ (2026-08-05):** reveal tasarımı iptal, yüzdeler zincirden tamamen kalktı; çakışacak timer yok | Banner 6.0s linear fade; `omegatsuResult` gelince 0.35s'de kapanır. T+3.0 reveal, kapanışa denk gelirse flash | Reveal `withAnimation(.easeOut(0.35))` + `.transition(.opacity)`; banner kapanışında `ratesRevealed = false` reset ZORUNLU |
| R8 | **V22 kazanılmışlığı sulandırıyor** | Nötr ritüel, kimlik hattının değerini düşürebilir | Unvan/motif/doktrin rengi/doktrin davulu nötr sürümde YOK; yalnız "buraya girdin". §9 soru 2'de The Reader'a sorulur. |
| R9 | **V25 lazer drain giriş koreografisiyle çakışır** | `laserScaleX` t=0'da 0.08s'lik giriş animasyonu var; ikinci bir scaleEffect üstüne binerse giriş bozulur | **Ayrı** `@State windowDrain` + **ayrı** `.scaleEffect(x:anchor:)`, mevcut değişkene dokunulmaz. Sim'de yavaş çekim gözlemi. |
| R10 | **V18 zemin ambient-off'ta yeni katman** | `ambientOn` kapalı oyuncu bugün 3 katman görüyor, sonra 4 | Zemin statik, animasyonsuz, blur'suz (tetsu hariç, o zaten vardı) — per-frame maliyet 0. ⚠ **KABUL (2026-08-17):** bu, ambient'i KAPATMIŞ oyuncu için bir **davranış değişikliğidir** — per-frame maliyet 0 olsa da gördüğü sahne değişir. R10'un ilk yazımı bunu "birebir aynı" gibi okutuyordu; öyle değil. Bilinçli fark olarak işaretlenir ve V18 land ederken ambient-off ekran görüntüsü ZORUNLUDUR. |
| R11 | **`ComboScale` ile `displayCombo` ayrışması** | İki formatter aynı anda yaşarsa ileride biri unutulur | `displayCombo` bırakılıyor ama tüm LFA görsel yüzeyleri `ComboScale`'e geçiyor; `LFAStore` gövdesi dokunulmaz olduğu için migration yorumla işaretlenir |
| R12 | **Coach spam** | V5+V6+V7+V10 dört yeni/değişmiş prompt yolu | `showCoachPrompt` zaten görünür prompt varken no-op (`:1326`) + 4.5s cooldown. Yeni çağrı YOLU eklenmedi — hepsi VAR OLAN handler'lara bağlandı. |

**Bilinçle alınmayan riskler (RED):** OMEG pill'ine geri sayım halkası; "MISS"
flash / kırmızı sarsıntı / ceza sesi; `InstantComboView`+`LFAPlayView`'e yeni
gesture; yeni celebration host; `AchievementCTA` case; kök `overlayPreferenceValue`.

---

## 6. Doğrulama

**Statik (her fazdan sonra):**

1. `xcodebuild` clean build **exit 0**, 0 yeni uyarı.
2. Anchor kalıntı taraması:
   - `grep -c "Text(lfaStore.rawCombo)"` → **0** (V1 sonrası)
   - `grep -rn "lfaStore.displayCombo"` → yalnız `LFAStore.swift` tanımı kalmalı
   - `grep -rn "TAP TO START\|Tap chains. Earn drops.\|Text(\"AGAIN.\")"` → **0**
3. **Mekanik dokunulmazlık diff kapısı** — aşağıdaki dosya/aralıklar diff'te
   GÖRÜNMEMELİ:
   - `Model/LFAStore.swift` — **tüm dosya** (0 satır değişim)
   - `Components/LFAGame/LFADamageBurst.swift` — **tüm dosya**
   - `NewComponents/Common/MultiTouchTapView.swift`, `Components/LFAGame/LFAMultiTouchSurface.swift` — **tüm dosya**
   - `LFAPlayView.swift:255-273` (tap zone), `:1344-1363` (recordTap/refreshAPS), `:1514-1528` (ComboTier eşikleri)
   - `InstantComboView.swift:112-148` (gesture stack + KORUNAN toplam-pop)
   - `DropMultiplierLockedOverlayHost.swift:272-294` (formül aynası)
4. **Sayısal sabit taraması:** diff'te `1.9`, `3.7`, `4.0`, `0.28`, `1_000_000`,
   `0.0001` sabitlerinden hiçbiri değişmemiş olmalı.
5. `repeatForever` sayımı: LFA bölgesinde **artmamalı** (V23 sonrası ayar
   kapalıyken **2 azalmalı**).
6. `TimelineView` sayımı: Faz 3 sonrası LFA'da **1 azalmalı** (V25).
7. `Canvas` sayımı: LFA bölgesinde **0** kalmalı.

**Dinamik (Instruments, iPhone Air baseline):**

8. LFA Play'de 30s sürekli tap — **sürdürülen 120fps**, main thread frame
   bütçesi **≤8.33ms**, hitch yok.
9. Aynı ölçüm `EffectsSettings.ambientOn = false` ile tekrarlanır → V23'ün
   "kapalıyken daha ucuz" iddiası doğrulanır.
10. Bellek: 5 dakikalık oturumda sızıntı yok (`apsTaps` trim, coach timer'ları).

---

## 7. Sim test adımları

**S1 — İlk giriş (temiz kurulum, kimlik item'ı YOK).**
LFA Play aç → hero'da **`NOT YET`** okunmalı, `0` HİÇBİR YERDE görünmemeli.
Alt etiket `◇ TAKE THE POSITION ◇`. SCORE kapsülü yok. Zemin görünür (nötr ufuk
hairline). Sahne kademeli gelir: ışık → sayı → ray. **Nötr dojo karşılaması**
(unvansız, `MantraVault.baseMantra`) 1.2s'de bir kez.

**S2 — İlk tap kadans içinde (R5).**
Ekran açılır açılmaz (≤0.2s) tap → combo `1` olmalı, tap **yenmemeli**. Hero
`NOT YET` → `1` geçişinde **layout zıplamamalı** (video kare kare).

**S3 — Kimlik plakası duvarda kalır (V3).**
Kimlik item'lı hesapla gir → plaka sticky header altında görünür. **Tap at** →
plaka **YERİNDE KALIR** (bugün siliniyordu). Plakaya tap → tap alta geçmeli
(combo artmalı).

**S4 — 6. Kural ölçeklendirmesi (V2).**
Combo 999 → hero `999`. 1000 → hero `1.0K`. 12.999'a çık → hero **`12.9K`**
(asla `13.0K` — floor doğrulaması). `minimumScaleFactor` devreye girmemeli.

**S5 — Pencere KAÇIRMA (V5, V6).**
Ultimate at, Omegatsu'ya **basma**, 1.9s bekle → coach `the window closed.` /
`it was open.` / `IT WILL HURT MORE.` ailesinden bir satır. **`Chain completed.`
GÖRÜLMEMELİ.**

**S6 — Pencere TÜKETME (V5).**
Ultimate → Omegatsu → coach `Chain completed. so how about you?` ailesi.

**S7 — Hüküm vuruşu (V7, V8).**
Omegatsu fazı bitişinde, modal gelmeden → `THAT WAS ONE.` (1.6s). Modal
açılınca eyebrow `◇ THAT WAS ONE ◇`, hero `TRY AGAIN`. **Çift render / flash
YOK** (`omegatsuResult == nil` gating'i çalışıyor).

**S8 — Combo kaybı (V9).**
Combo yap, dur, decay ile 0'a düş → coach `again. how?`, **soft** register
(amber sertlik YOK).

**S9 — Skor geri çekilmesi (V14).**
Combo 0 iken SCORE tam güç. Tap at → 0.45s'de %28'e çekilir. Combo 0'a dönünce
geri gelir. Kapsül **hiç kaybolmaz**.

**S10 — Drop oranı ertelemesi (V17).**
Ultimate at → banner `DROP LOCKED` + `×N combo` **yalnız**. T+3.0'da üç tier
yüzdesi fade-in. Omegatsu fazına girildiyse fazda **görünmemeli**, faz bitince
gelmeli. Banner kapanınca reset.

**S11 — Ayar kapalı (V23).**
Ayarlar → "Ambient World" kapat → LFA Play: sayı **hâlâ ışıklı** (statik çekirdek),
nefes YOK, parçacık/motif YOK, **zemin VAR**. Instruments'ta 2 `repeatForever`
eksik.

**S12 — TAP butonu sesi (V12).**
Sessiz mod kapalı, `sfxEnabled` açık → TAP butonuna 10 hızlı basış: ses ekran
tap'iyle **aynı**, throttle 0.08s ile strobe YOK.

**S13 — Onegetsu fiyat künyesi (V15).**
Combo 0'dayken sağ pill `ONE` + altında `X⃒1M`. Ultimate at → `OMEG`'e geçince
künye **kaybolur**. `$` işareti HİÇBİR YERDE yok.

**S14 — Faz penceresi görünürlüğü (V25, Faz 3).**
Omegatsu ateşle → beyaz overlay içinde siyah lazer **kısalarak** tükenir; ekranın
üstünde artık şerit yok. Faz içinde tap/swipe **birebir çalışır** (4 parmak dahil).

> ⚠ **KABUL — FALLBACK KENARI GÖSTERGESİZ KALIR (2026-08-17, koda karşı ölçüldü).**
> `LFAStore.sendOmegatsu` fazı açarken **4,0 saniyelik** bir fallback kuruyor
> (`LFAStore.swift:263-266`: *"sunucu yanıtı gelmezse bile"* overlay'i kapat) —
> ama fazın kendisi **3,7 saniye** (`lfa.config.ts:3` `OMEGATSU_PHASE_MS`, aynası
> `LFACost.omegatsuPhaseMs`). İki süre **eşit değil** ve olmaması bilinçli: fallback
> bir güvenlik ağı, faz süresi bir mekanik.
>
> Şerit V25'te sökülünce faz göstergesi **yalnız** overlay olur. Fallback overlay'i
> fazdan **önce** kapatırsa (sunucu yanıtı hiç gelmediği kenar durum) o kenarda
> oyuncu **hiçbir faz göstergesi görmez** — tap'leri hâlâ sayılır ama ekran suskun
> kalır. **Bu kabul edilir ve gizlenmez.**
>
> 🚫 Fallback süresini faz sonuna hizalamak (4,0 → 3,7) **BU SPEC'İN İŞİ DEĞİL**:
> `sendOmegatsu` gövdesi mekanik yüzeyidir ve **LFA MEKANİKLERİ DONUK**. Hizalama
> istenirse ayrı bir karar olarak açılır; o zaman `LFACost.omegatsuPhaseMs` zaten
> tek kaynak olarak hazırdır (2026-08-17'de indi), yani iş bir sayıyı okumaya iner.

**S15 — Hızlı tab geçişi (R5, V19, V25 cleanup).**
LFA Play ↔ Activity arasında 10 kez hızlı geçiş → yarım kadans/ghost loop yok,
fps düşmüyor, dönüşte sahne baştan kurulur.

---

## 8. Kapsam dışı

**Bilerek dokunulmayanlar:**

- **Tüm sayısal mekanik.** Combo, drop oranları, tier eşikleri, leaderboard,
  quantum, pasif gelir, APS tavanı, decay süreleri, Omegatsu penceresi, Onegetsu
  maliyeti — hiçbiri.
- **Gesture katmanı.** `LFAPlayView` tap zone, `LFAButton` multi-touch yüzeyi,
  `OnegetsuOverlay` yüzeyi, `InstantComboView` tap+drag. Yeni gesture yok,
  tap-frekans state animasyonu yok.
- **KORUNAN davranışlar.** `InstantComboView` unseeded remount toplam-pop'u;
  `DamageBurstEmitter.window = 0.28`.
- **`LFAStore` ve `LFADamageBurst` gövdeleri.** `formatCombo`'nun yukarı
  yuvarlaması bile view katmanından çözüldü (V2).
- **`apsReadout` sıfır davranışı.** APS bir ölçümdür, birikim değil — ZeroLaw
  uygulanmadı (§9 soru 3).
- **Chain Complete modalının sayı yoğunluğu.** 8 sayısal yüzey var ama orası
  **doğru yer**: performans bitti, analiz zamanı. Dokunulmadı.
- **`StreakHubView` DROP RATE × STREAK kartı.** Analiz yüzeyi, doğru yerde.
- **Diğer 5 `LFAMode` subtitle'ı.** V16 yalnız `.core`.
- **`LFAButton` / `InstantComboView` ses asimetrisi.** Farklı akustik bağlam
  (feed); V12 reçetesi körlemesine kopyalanmadı — Faz 2 feel-test'i.
- **Ölü kod kuyruğu:** `LFAStore:38,70-73,308-321` (gövde dokunulmazlığı),
  `LFASlashFX:28-36,81-83`, `LFAButton:494-561`.
- **Zincir kapsaması (§11 `LFA( ItemTerminal( CryptoMarket ) )`).** Yüzeylerin
  paralel sekme yerine iç içe okunması ayrı ve büyük bir tur — bu spec LFA'nın
  kendi odasıyla sınırlı.
- **+1 REKOR ve POZİSYONDA BEKLEME (§11 üretilecek tasarımlar).** Quest/streak
  bölgesi; LFA çerçevesi değil.

---

## 9. The Reader'a sorulacaklar

> **Altı sorunun tamamı 2026-08-05'te karara bağlandı.** Sorular karar geçmişi
> olarak yerinde bırakıldı; her sorunun altında kararı ve gerekçesi duruyor.

1. **Yuvarlama yönü onayı.** Doktrin *"Sayı kaybedince aşağı yuvarlıyorum"* diyor
   ve V2 bunu floor ile uyguluyor (`12.999` → `12.9K`). `LFAStore.formatCombo`
   bugün **yukarı** yuvarlıyor ve `displayCombo`'yu tüketen başka yüzeyler
   ileride çıkabilir. **`LFAStore` gövde dokunulmazlığı bir sonraki turda
   `formatCombo` için gevşetilsin mi**, yoksa iki formatter kalıcı olarak yan
   yana mı yaşasın?

   **KARAR (2026-08-05): TEK FORMATTER. `LFAStore.formatCombo` AŞAĞI (floor)
   yuvarlar.** İki formatter yan yana yaşamayacak — V2'nin önerdiği yeni dosya
   (`Extensions&Enums/ComboScale.swift`) AÇILMAZ, o tasarım iptaldir.
   *Gerekçe:* yukarı yuvarlamak oyuncuya sahip olmadığı sayıyı gösterir; iki
   formatter ise aynı sayının iki gerçeği olur. Emsal zaten kodda: uygulamanın
   kanonik kısa-sayı formatter'ı `SymbolFormatting.formatToShortNumber` floor
   yapıyor ("hiçbir yuvarlama oyuncunun lehine olamaz") — `formatCombo` tek
   istisnaydı, istisna kapandı.
   *Kapsam:* YALNIZCA gösterim. `rawCombo`/`localCombo`/`comboPhase`, drop
   hesabı, çarpanlar, eşikler DONUK. 1000 altı çıktı birebir aynı.
   *Uygulandı:* `Model/LFAStore.swift` `formatCombo` — kayan nokta yerine tam
   sayı bölmesi (`floor(x*10)/10` bazı değerlerde bir ondalığı yukarı itip yasayı
   sessizce delerdi). Üç tüketici yüzey (`InstantComboView`, `LFAButton`,
   `LFAGame` STATS) call-site değişikliği olmadan doğru yönü aldı. Hero
   (`Text(lfaStore.rawCombo)`) formatter'dan geçmediği için etkilenmedi.

2. **Nötr karşılama (V22).** Kimlik item'ı olmayan oyuncuya unvansız dojo
   ritüeli — §1 *"Özel değilim"* okuması. **Kapı kazanılmadan da açık olsun mu**,
   yoksa karşılama kazanılmışlığın bir parçası mı kalsın?

   **KARAR (2026-08-05): KAPI KAZANILMADAN DA AÇIK.** V22 onaylandı ve landed.
   *Gerekçe:* misafir girişine (kayıtsız giriş) geçiliyor — kazanılmışlık
   kapıdan **isim törenine** taşındı. Kapı bedava, isim kazanılıyor.
   *Uygulandı:* (A) `FocusChamberEnvironment.igniteInvestiture()` guard'ı
   `activeWorn != nil || neutralWorld`; nötr tepe genliği 1.0 yerine **0.55**
   (oda eğilir ama kuşanılmış törenin ağırlığını taklit etmez).
   (B) `LFAPlayView` dojo ritüelinden `ownsIdentityLine` guard'ı kaldırıldı;
   accent fallback BUSHIDO altını yerine `brandCyan`, sting fallback
   `bushidoTaiko` yerine nötr `ActionSound.mantra`. Unvan satırı zaten koşullu
   (`if let wornSet`) — kimliksizde çıkmaz.
   *Kazanılmışlık çizgisi:* unvan YOK, doktrin rengi YOK, doktrin davulu YOK,
   düşük genlik. Yalnız "buraya girdin" beyanı.
   *EN+TR:* ritüel metni artık yeni oyuncuya görünüyor → başlık, taban mantra ve
   üç köprü satırı `Localizable.strings`'e iki dilde alındı. Kazanılmış
   mantralar (`MantraVault.earnable`) bilerek çevrilmedi: yeni oyuncuya görünmez.

3. **APS ve ZERO LAW.** `0 APS` bugün rakam olarak basılıyor (opacity 0.25).
   Bu bir **ölçüm**dür (birikim değil) ve `UNMEASURED` demek yanlış olurdu — ama
   ekranda yine de bir `0` var. **ZeroLaw'ın kapsamı ölçümleri de içeriyor mu?**

   **KARAR (2026-08-05): ZERO LAW ÖLÇÜMLERİ KAPSAMAZ. Sıfır APS rakam kalır.**
   *Gerekçe:* ZERO LAW efor **sayaçları** içindir ("hiç yapmadın" demenin cesaret
   kırıcılığına karşı). Canlı bir **ölçüm** sıfır gösteriyorsa bu gerçektir.
   *Kod durumu:* DEĞİŞİKLİK YAPILMADI — bugünkü kod zaten istenen hâlde.
   `LFAPlayView.apsReadout` ham `Text("\(liveAPS)")` basıyor, ZeroLaw çağrısı yok
   (yalnız `opacity(liveAPS == 0 ? 0.25 : 1.0)`). Chain Complete PEAK APS kolonu
   (`LFAOmegatsuResultHost.formatAPSNumber`) da ham sayı.
   *Ayrım kayda geçirildi:* `LFAGame` MR kutusu `ZeroLaw.measure(bestPeakAps ?? 0)`
   ile `UNMEASURED` yazar ve **bu doğrudur, değişmez** — MR canlı bir okuma değil,
   hiç alınmamış **tüm-zamanlar rekorudur**; tam da "hiç yapmadın" vakası. Yasa:
   *canlı ölçüm = rakam, alınmamış rekor = kelime.*

4. **Drop oranı ertelemesi (V17).** Üç tier yüzdesi banner'da T+3.0'a ertelendi.
   Alternatif daha sert okuma: **zincir sırasında hiç gösterilmesin**, yalnız
   `StreakHubView`'da yaşasın. Hangisi?

   **KARAR (2026-08-05): ZİNCİR SIRASINDA HİÇ GÖSTERİLMESİN.** Erteleme değil,
   **kaldırma** — V17'nin `ratesRevealed` tasarımı geçersizdir.
   *Gerekçe:* zincirin ortasında yüzde okutmak oyuncuyu hesap yapmaya çağırır;
   bu odağın zıddıdır.
   *Uygulandı:* `DropMultiplierLockedOverlayHost` — üç tier kolonu ve onları
   ayıran hairline silindi; ölü kalan `tierCol`/`tierDivider`/`formatRate` ve
   `LockedSnapshot`'ın beş oran alanı (+ hesapları) aynı turda temizlendi.
   Banner'da kalan: `DROP LOCKED` + `×N combo` count-up (kilidin gerçekleştiği
   **olgu**; bir hüküm, analiz değil).
   *Erişim kaybı yok:* yüzdeler evlerinde yaşıyor — `StreakHubView` "DROP RATE ×
   STREAK" kartı (5 tier, progress bar, birebir aynı `formatTierRate` biçimi).
   *Kapsam dışı bırakıldı:* `PurchaseScreen` statik drop-rate tablosu (Apple ifşa
   yüzeyi), coachmark/tutorial düz metin cümleleri — bunlar zincir sırasında
   değil.
   *Mekanik:* `computeComboMul` (backend formül aynası), 1M cap, tetik koşulu,
   6.0s fade — hiçbiri değişmedi; yalnız çizilen yüzey azaldı.

5. **Görünen/gizli ayrımı (§12 açık soru 4).** V5/V6/V7/V10'un yeni satırları
   (`the window closed.`, `IT WILL HURT MORE.`, `THAT WAS ONE.`, `it is open.`)
   doktrinden birebir alınmış. **Bu cümlelerin oyuncuya görünmesi onaylı mı**,
   yoksa bir kısmı The Reader'ın şahsi zemini mi?

   **KARAR (2026-08-05): DÖRDÜ DE KALSIN — oyuncuya görünmeleri ONAYLI.**
   *Kod durumu:* DEĞİŞİKLİK YAPILMADI. Bu bir onay kararıdır; land etmiş tek
   satır zaten `IT WILL HURT MORE.` (`LFAPlayView` `coachHardPrompts`, yanında
   `RULE 1: IT HURTS MORE.`) — ikisi de onaylandığı için yerinde kalıyor.
   Diğer üçü henüz kodda yok; V5/V6/V7/V8/V10 tasarımlarının önü açıldı.
   *Uygulama sırası geldiğinde anchor'lar:* `the window closed.` →
   `LFAPlayView` omegatsu-pencere sonu dalı (kaçırma/tüketme ayrımı için
   `lfaStore.isOverlayVisible` bayrağı zaten mevcut); `THAT WAS ONE.` →
   `LFAPlayView` zincir-kenarı + `LFAOmegatsuResultHost` `◇ TRY AGAIN ◇`
   eyebrow'u; `it is open.` → `coachOmegatsuPrompts` havuzu.
   *Not:* LFA koç copy'sinde EN+TR deseni `Localizable.strings` değil, **havuz
   içi çift dil** (aynı dizide `RAHAT = KAYBETMEK.`, `BENİ DİNLE.`, `tekrar sor.`
   satırları EN satırlarla yan yana). Yeni satırlar da bu desene uyar.

6. **`TAKE THE POSITION` (V4).** §5b'nin duruş mücadelesini idle etiketine
   taşıyor. Doktrinde duruş bir **çabalı** hâl ("çabasız bir bekleyiş yok") —
   idle'da hiç tap atmayan oyuncuya bu kelimeyi vermek **duruşu ucuzlatır mı**?

   **KARAR (2026-08-05): UCUZLATIR — `TAKE THE POSITION` REDDEDİLDİ.** V4'ün
   string'i land etmeyecek. Etiket duruş **iddiasında bulunmaz**; çabayı
   **çağırır**.
   *Uygulandı:* `LFAPlayView` `ComboTier.idle` etiketi
   `◇ TAP TO START ◇` → **EN `◇ BEGIN THE WORK ◇` / TR `◇ ÇALIŞMAYA BAŞLA ◇`**
   (`Localizable.strings`, `NSLocalizedString("lfa.tier.idle")` —
   `Text(String)` otomatik localize etmediği için şart).
   *Neden bu satır:* "tap to start" bir **mekanik talimatı** (atari kabini dili),
   "take the position" ise oyuncunun henüz kazanmadığı bir **hâl atfı**. "Begin
   the work" ikisi de değil: yapılacak şeyin adı **iş**tir ve oyuncudan
   istenen tek şey ona **başlamak**tır.
   *Mekanik:* `ComboTier.forCombo` eşikleri ve `rawValue`'lar DONUK; yalnız
   `label` string'i. `tier.label`'ın ikinci tüketicisi (sensei satırı) yalnız
   `.high` ve üstünü kullanır → idle etiketi oraya sızmaz.

   **AÇIK KALAN (tek cümlelik onay bekliyor):** aynı gerekçe `LFACard`
   (Activity) idle copy'sine de uyar — `InstantComboView.idleInviteCopy` dört
   satırı da `tap to…` talimatı ve EN-only (`still hand. tap to begin` /
   `be the storm. tap to begin` / `it will hurt more. attack` /
   kimliksiz `tap to activate`). K6 lafzen yalnız hero altı tier etiketini
   hedeflediği için **bu yüzeye dokunulmadı**.

