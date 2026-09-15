---
name: Reader Design Language (RDL)
description: CryptoHighway iOS'un kanonik tasarım dili adı; renk + animasyon + kart + buton dilini tek isimde toplar. Trigger phrases: "RDL'de aç", "RDL'ye uygun"
type: glossary
originSessionId: 7f1a393c-7522-418b-9142-3cc9da0b8e3a
modified: 2026-09-10T14:01:19.744Z
---
**Reader Design Language (RDL)** — CryptoHighway iOS'un resmi tasarım dili adı (2026-05-10).

User "The Reader" kanonik kimliği merkezde; Apple HIG / Google Material pattern'ine paralel. Kısaltma **RDL**, kod ve dokümanda kullanılır.

---

## Trigger Phrases (kullanıcı bunları söylediğinde aktif)

- *"RDL'de aç"*, *"RDL'ye uygun"*, *"RDL ekle"* — yeni element/feature'a tasarım dilini uygula
- *"main navigator style maximinimalist design"* — eski trigger, RDL ile özdeş
- *"buradan bahsediyorum"* + screenshot — gösterilen elementi RDL'e migrate et

---

## Felsefe — Maximinimalist

**Max dopamin + minimal noise.** Her etkileşim "kayda alındı" hissi vermeli ama:
- Yeni overlay screen yok (mevcut UI nefes alır)
- Particle bombardımanı yok
- Repeat-forever yok (tek seferlik veya yavaş cycle, sustained warning istisna)
- SFX gürültüsü yok (mikro `.tap` / `.combo` / `selectionChange`)
- Mevcut UI elementlerinin **kendisi** nefes alır — yeni element yerine

---

## Token Sistemi (production'da)

**Dosya:** `/Users/ustareader/Documents/CryptoHighwayIOS/CryptoHighway/Extensions&Enums/Color.swift`

### Color tokens
```
Brand:    brandCyan (#2DD4A8 dominant), brandBlue, brandPurple, brandAmber,
          brandGold, brandMuted, deepNavy
Semantic: brandGreen (#10B981 buy/long), brandRed (#EF4444 sell/short/loss)
Tier:     tierParagon (#3B82F6), tierAncient (#F97316), tierPrimal (#EF4444)
Coin:     coinBTC (#F7931A), coinETH (#627EEA), coinSOL (#9945FF)
```

### Opacity helpers
```
.accentFill()   = 0.10  (badge bg, subtle highlight)
.accentBorder() = 0.18  (hairline stroke)
.glowShadow()   = 0.40  (shadow / glow halo)
.dimmed()       = 0.60  (secondary text)
.ghost()        = 0.04  (subtle decorative overlay)
```

### View modifiers
```
.cardStyle(cornerRadius: 12, accent: .brandCyan, fill: .colorSurfaceDark)
.hairlineDivider(accent: .colorTextDark)
```

### Animation tokens (inline literal — yeni dosya açma yasağı, pbxproj)
```
microPop      = spring(0.18, damping 0.55)   tab tap, button feedback
popSpring     = spring(0.35, damping 0.70)   celebration
subtleSpring  = spring(0.45, damping 0.78)   UI state
quickFade     = easeOut(0.18)                flash, color transition
medExit       = easeOut(0.25)                dismiss
slowReveal    = easeOut(0.45)                orchestrated entry
```

### Glow specs
```
micro = 4pt radius, opacity 0.40
med   = 12pt radius, opacity 0.50
hero  = 22pt radius, opacity 0.70
```

### Feedback level (haptic + SFX)
```
acknowledge → light haptic, sound yok        (tab tap)
medium      → medium + .tap SFX              (double-tap)
win         → successPop + .success SFX      (profit close)
rare        → heavy + .rare SFX              (Primal drop)
```

---

## Production'da (2026-05-10)

**Aktif komponent'ler:**
- Color.swift token namespace + `cardStyle` + `hairlineDivider`
- Image+TextSheet enhanced — entrance scale-pop + glow halo + hairline accent + auto haptic+SFX (success/error/info tone)
- TerminalActionPanel + ProActionPanel + MainTabView trading renkleri token'a migrate
- 100+ dosyada hardcoded hex → token migration (~440 swap)
- MainTabView tabBinding setter haptic upgrade (.selectionChange / medium+combo)
- **Button ladder (2026-05-10):** `LFAPressStyle` (primary, scale 0.92 + opacity 0.82) + `ScaleButtonStyle` (secondary, scale 0.95) + `OrganicButtonStyle` DEPRECATED. MerchantItems migre.
- **Brand opacity → semantic helper (12 site, 2026-05-10):** stroke 0.18 → `.accentBorder()`, shadow 0.4 → `.glowShadow()`, fill 0.10 → `.accentFill()`. Sadece bağlam-doğru altküme; text/gradient literal kalır.
- **Chain Complete (LFAOmegatsuResultHost, 2026-05-10):** Image+TextSheet pattern parity — modal arkasında tier-color glow halo (Circle blur 40, peak 0.70 → sustained 0.22) + "CHAIN COMPLETE" altında 1pt soldan-sağa hairline accent (slowReveal 0.45s, opacity 0.55). `playTierCelebration` zaten 5-tier cinema-grade haptic+SFX (Primal triple-burst → Basic light) — RDL FeedbackLevel kanonik. Backdrop dim 0.45 + Omegatsu transparency modifier (alttaki UI 0.08 fade).
- **Bakım turu 2026-05-10** (project_bakim_2026_05_10.md): 13 bug audit → 8 commit landed (Achievement+PnL gating, Toast+Barbell FIFO queue, breath cleanup, Primal flash softening + sequential layering, particle budget, wallet debounce, liquidation epsilon, "USD (virtual)" + Binance attribution disclaimer). 4 false positive (zaten doğru), 1 deferred (multi-session). Tag: `pre-bakim-2026-05-10`.

**Aktif olmayan (revert edilmiş, ileride yeniden):**
- NewCustomTabBar visual scale-pop + glow halo + sweep
- ReaderLoadingView shimmer + caret blink
- PositionsCard real-time PnL hairline + open border pulse
- RankUserScore rank-up dopamine
- PnLCelebrationOverlay loss tweak (4-frame shake)

---

## Pointer Files

- **Plan:** `/Users/ustareader/.claude/plans/su-an-oyunda-fiyat-indexed-finch.md`
- **Felsefik trigger:** `glossary_maximinimalist.md` (Maximinimalist felsefenin detayı)
- **Landed kayıt:** `project_maximinimalist_landed.md` (production state'i)

---

## Yeni feature/element eklenirken (kanonik checklist)

1. **Color**: hardcoded hex YOK → `.brandCyan` / `.brandRed` / `.coinBTC` token kullan
2. **Opacity**: `.opacity(0.4)` YOK → `.glowShadow()` semantic helper
3. **Card**: `RoundedRectangle + fill + stroke` üçlüsü YOK → `.cardStyle()`
4. **Animation**: hardcoded spring değerleri YOK → `microPop`/`popSpring`/`subtleSpring` literal literal (tokens inline)
5. **Haptic+SFX**: keyfi seçim YOK → FeedbackLevel mapping (acknowledge/medium/win/rare)
6. **Yeni dosya açma**: pbxproj target membership riski → mevcut Color.swift gibi register'lı dosyaya inline ekle

## Hareket yasaları + okunabilirlik sözleşmesi (C-21, 2026-08-14 — koddan taşındı)

İki hareket yasası (kaynak: RDLMotion.swift başlığı — artık burada da bağlayıcı):
1. **Kalıcılık ile süre TERSTİR** — chrome (ŞERİT katmanı) `.state`(0.14)/
   `.reveal`(0.22) dışına çıkmaz; `.ceremony`(0.90) yalnız törenlere.
2. **Ekran girişinde `.ceremony` EN FAZLA BİR tanedir.**

Üst bar okunabilirlik sözleşmesi (kaynak: TopNavigatorBar yorumu):
- Başlık glifleri kımıldamaz · sayılar yol almaz (yalnız `.numericText()`)
- Üst barda GENİŞLİK değişmez (monospacedDigit + sabit/minWidth frame —
  emsal: metricCol minWidth 58, C-01 kompakt liveSegment minWidth 92)
- Üst barda ambient loop ASLA (%100 ekranda kalma = kalıcı pil vergisi)

## Renk rolü kanonu (2026-09-10, 13.1/13.3 — nöbet `renk_rolu_guard`)
- kâr/zarar · long/short · buy/sell → `Color.brandGreen` / `Color.brandRed` (RDL sözlüğü)
- hata metni/dolgusu → `.colorError` (asset, #FF3B30) · tier → tier token'ı · sistem `.red/.green` YASAK
- ⚠ Token'lar `foregroundStyle(...)`/`fill(...)` içinde **`Color.` ile nitelenir** — `.brandRed`
  ShapeStyle üzerinde çözülmez (arşiv 353 bununla düştü); asset sembolleri (`.colorError`) çözülür.
