---
name: coachmark-tutorial-system-faz-1-landed-2026-06-17
description: Bağlamsal spotlight tutorial engine — CoachmarkEngine.swift; her ekrana ekleme reçetesi (anchor + step + trigger). Faz 1 = LFA Play; Faz 2-3 diğer ekranlar.
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
---

Kullanıcı isteği: "her yeni sayfada her tıklanacak tuşun üstünde tüm oyun fade out olup, adım adım tüm tuşları + oyun mantığını anlatan, her yere uygun tutorial." → klasik rehberli **coachmark/spotlight** turu. Plan: `~/.claude/plans/continue-nifty-pnueli.md`. İlgili kurallar: [[feedback_lfa_tapzone_gesture]] (anchor gesture EKLEMEZ), [[glossary_rdl]] (kart stili), [[feedback_overlay_exclusion]] (omegatsu gating), [[feedback_animation_lifecycle]] (pulse snap), [[feedback_performance_budget]].

## Engine — tek dosya `CryptoHighway/Components/Tutorial/CoachmarkEngine.swift` (commit `e3a88f0`)
- **`CoachmarkAnchorKey: PreferenceKey`** `[String: Anchor<CGRect>]` (reduce = merge son-yazan).
- **`.coachmarkAnchor(_ id:)`** = `anchorPreference(value:.bounds)` — YALNIZ frame okur, **gesture/hit-test EKLEMEZ** (LFA tap-zone kuralı güvende).
- **`TutorialCoordinator: ObservableObject @MainActor`** — `activeScreen`/`stepIndex`; `startIfNeeded(_:)` (done-flag guard + 0.45s layout gecikmesi), `start(_:)` (force/replay), `next/skip/complete`, `resetAllFlags()`. Persistence `UserDefaults` key `coach_<rawValue>_done`. AppCoordinator'da tek instance, `.environmentObject` ile inject (AppCoordinator ~43 + ~289).
- **`CoachmarkOverlayView`** — MainTabView'da `.overlayPreferenceValue(CoachmarkAnchorKey.self){ anchors in CoachmarkOverlayView(anchors:) }` ile root mount (disclaimer overlay'inden sonra). Dim scrim `deepNavy.opacity(0.9)` + `blendMode(.destinationOut)` cutout + `compositingGroup()`; glow ring `brandCyan` + pulse (reduceMotion guard + onDisappear `Transaction.disablesAnimations` snap); kart `.cardStyle(accent:.brandCyan, fill:.colorSurfaceDark)` + Next/Skip + nokta. Kart hedef üst-yarıdaysa altta/değilse üstte pinlenir (edge-pin, ölçümsüz, SE-safe). **Gating:** `coachmark.isActive && lfaStore.omegatsuResult == nil`; inactive iken `allowsHitTesting(false)` → oyun bit-for-bit tıklanır. İzole leaf → MainTabView re-render YOK.
- **`CoachmarkStep {anchorID,title,body}`** + **`enum CoachmarkScreen: String, CaseIterable`** (computed `var steps`). Şu an yalnız `.lfaPlay`.

## "i" Replay butonu (`72cc90e` + `cdc9f8b` subtle restyle)
`CoachmarkReplayButton(screen:)` (engine'de) — basınca `coachmark.start(screen)` ile turu BAŞTAN oynatır (done-flag yok sayılır; start scrollToken'ı da artırır). **Stil:** header'da SUBTLE — arka plan/daire YOK, `info.circle` soluk+ince (`colorTextDark %45`, `.light`), tap alanı 30pt (user "cyan daire tasarımı bozuyor" dedi → minimal'e çevrildi). Her tur ekranının `HeaderView`'ine `.overlay(alignment:.trailing){ CoachmarkReplayButton(screen:.X).padding(.trailing, normalizeWidth(12)) }`. LFA/Terminal/Pro'da var; Faz 3 ekranları da alacak.

## Anchor yerleşim DERSLERİ (swap "fade-only" bug'ı 2 turda çözüldü)
1. **İÇ İÇE anchor GÖLGELER (`ac85ec7` — ASIL neden):** Aynı PreferenceKey (CoachmarkAnchorKey) için bir view'a `.coachmarkAnchor("A")` koyup İÇİNDEKİ bir view'a `.coachmarkAnchor("B")` koyarsan, dıştaki içtekini GÖLGELER → içteki (B) root'a ulaşmaz → rect nil → sadece fade, spotlight yok. (Terminal: `terminal.items` ItemSectionContent container'ında + `terminal.swap` içindeki cash card'da → swap kayboldu.) **KURAL: anchor'ları KARDEŞ view'lara koy, asla iç içe coachmarkAnchor kullanma.** Container'a anchor koyma; alt elemanlara dağıt.
2. **`.offset`/`.overlay`-içi buton (`989155c`):** offset render-only → anchorPreference layout frame yakalar, spotlight kayık/yanlış olabilir. Anchor'ı temiz/layout-stabil frame'li parent'a koy.

## Yeni EKRAN ekleme reçetesi (Faz 2-3)
1. `CoachmarkScreen`'e case ekle + `steps` switch'ine step listesi (copy: ilgili static TutorialView'den). Scrollable hedeflere `scrollID` ver.
2. Hedef tuşlara `.coachmarkAnchor("<screen>.<key>")` ekle (modifier chain SONUNA — gesture eklemez). Scrollable hedeflere ayrıca `.id("<scrollID>")` + ekranı ScrollViewReader'a sar + `.onChange(of: coachmark.scrollToken)` ile `proxy.scrollTo(currentStep.scrollID)`.
3. Ekranın `onAppear`'ına `if !disclaimerVM.showFirstLaunchModal { coachmark.startIfNeeded(.<screen>) }` + disclaimer onChange(false) tekrar-dene. `@EnvironmentObject var coachmark: TutorialCoordinator` + `disclaimerVM` ekle.
4. HeaderView'e `CoachmarkReplayButton(screen:.<screen>)` trailing overlay.

## KRİTİK copy ayrımı (`ec36da2` — user uyardı): **Terminal = oyun ITEM takası** (item çiftleri, USD/item quote); **Pro (CryptoView) = kripto** (BTC/ETH/SOL). Terminal copy'sinde ASLA "crypto/kripto" deme → "oyun item". Pro'da BTC/ETH/SOL/Binance doğru.

## Engine geliştirmesi (Faz 2'de eklendi — scrollable ekran desteği)
- `CoachmarkStep.scrollID: String?` + `TutorialCoordinator.scrollToken` (@Published, start/next'te artar). Scrollable ekran `.onChange(of: coachmark.scrollToken)` ile `proxy.scrollTo(currentStep.scrollID)` yapar → tur dim'i user scroll'unu bloke ettiği için fold-altı hedefler programatik kaydırmayla görünür olur. Hedef hem `.id("x")` hem `.coachmarkAnchor("x")` taşır.

## Faz durumu
- **Faz 1 LANDED** (`e3a88f0`): engine + LFA Play 5 step (game/tap/ulti/omeg/score). Tek-ekran.
- **Faz 2 LANDED** (`ca045ba` + `f1751c7` refinement): scroll-to engine + **Terminal 5 step** (pair/swap/items/action/store) + **Pro 6 step** (coin/chart/attack/action/reinforce/tabs). Tutorial sim-notice'tan SONRA başlar (Pro); numpad tur boyunca görünür tutuldu (Terminal); uPnL/positions atlandı. Mevcut ScrollViewReader proxy'leri reuse.
  - **`f1751c7` user-test düzeltmeleri:** Terminal BUY/SELL swap toggle eksikti → dedicated `terminal.swap` step + anchor (TerminalCashCard ↕ button, `.offset(y:-25)` render-only → anchor layout frame yakalar, spotlight ~25pt aşağı düşebilir, gerekirse nudge). Pro action paneli tek step'ti → 3 zone step (Attack A/short, Action orta/realize, Reinforce R/long); ProActionPanel her zoneButton'a ayrı anchor, panel-level kaldırıldı, CryptoView `.id("proAction")` scroll için kaldı.
  - swiftc-parse temiz; **full build = user Cmd+B**.
- **Faz 3 LANDED** (`e46151d` Streak+Forge, `d9b7f4c` Activity, `779d66d` Profile+Wallet+reduce-motion): 8 ekranın hepsi turlu artık → **LFA, Terminal, Pro, Streak, Forge, Activity/LFACore, Profile, Wallet**; her birinde subtle ⓘ replay + (scrollable'larda) scroll-to. Activity InstantComboView'e SADECE frame anchor (gesture yok). Forge orientation-only (içerik koşullu). reduce-motion: pulse + step-geçiş animasyonu kapalı.
- **Kasıtlı ATLANDI:** Market.swift (Pro/CryptoView ile aynı işlev = tekrar); MainTabs intro (sistem TabView tab'a anchor konulamaz, anchorless kart düşük değer + ilk-launch tur sıralamasını bozar); derin settings alt-ekranları (Friends/Notifications/Subscription/Inventory — standart nav).
- **Türkçe LANDED** (`11974af`): disclaimer pattern'i (app_language=="tr"). Step tanımları EN tek-kaynak; tüm TR çeviriler `CoachmarkText.tr` sözlüğünde (anchorID→title/body), eksikse EN fallback. `CoachmarkStep.displayTitle/displayBody` dili seçer; buton etiketleri İleri/Atla/Anladım. 28/28 anchorID TR karşılıklı (script-doğrulandı). Yeni step eklerken `CoachmarkText.tr`'ye de TR ekle (lock-step).
- **Build 66** ayarlı (`f3c3936`, CURRENT_PROJECT_VERSION) — tutorial'lı TestFlight build'i.
- **Follow-up (yapılmadı):** skip-all · screen preview'lerine coachmark/disclaimerVM env inject (dev-only, ship'i etkilemez).
- iOS branch `feat/simulated-framing-compliance`, push'suz/merge'siz.

## Doğrulanan altyapı
- pbxproj **auto-sync** ([[feedback_xcode_new_files]]) → yeni dosya manuel kayıt gerektirmedi.
- Metinler şimdilik İngilizce (kullanıcı kararı); Türkçe Faz 3.
