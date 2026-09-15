---
name: device-freeze-attributegraph-fix
description: "Build 71-78 'Select Pair telefonda açılmıyor' KÖK NEDENİ + fix (04388d1/79): MainTabView overlayPreferenceValue senkron coachmark host'u cihazda AttributeGraph döngüsü → Terminal body kalıcı donma; async onPreferenceChange desenine geçildi"
metadata: 
  node_type: memory
  type: project
  originSessionId: a2aea522-2e62-4948-9cc7-76012cc628c0
  modified: 2026-07-25T21:23:49.165Z
---

**KÖK NEDEN (2026-07-15, iPhone Air iOS 26.5.1 kablolu console ile kanıtlı):** MainTabView'daki coachmark spotlight host `.overlayPreferenceValue(CoachmarkAnchorKey /* Anchor<CGRect> */)` SENKRON okuması gerçek cihazda açılışta **2 sabit AttributeGraph döngüsü** yaratıyordu (`cycle detected` attr 106296+106040 — Terminal kodu değişse de numaralar sabitti = döngü Terminal DIŞINDA ipucusu). TabView içindeki bir ekran gövdesine HERHANGİ bir reaktif modifier (.sheet, .onChange zinciri) eklenince o ekran zehirli update transaction'a katılıp **ilk çizimden sonra sonsuza dek donuyordu**: haptic çalışır, @Published/@State değişir, ama body ASLA re-eval olmaz → sheet'ler hiç sunulmaz. Simülatör (26.3) aynı grafı tolere ediyor → "simde çalışıyor, telefonda çalışmıyor" haftalarca yanılttı. Build 78'in sheet(item:) konsolidasyonu, @State fix'i, toolbar-çifti teorisi vs. hepsi SEMPTOM avıydı.

**FIX (iOS commit 04388d1 + build 79 = 3d644df, feat/simulated-framing-compliance):**
- `CoachmarkAnchorKey`: `[String: Anchor<CGRect>]` → `[String: CGRect]` (global); `coachmarkAnchor` = görünmez `background(GeometryReader)` preference.
- MainTabView: `overlayPreferenceValue` → **ASENKRON** `.onPreferenceChange { coachmark.updateAnchorFrames($0) }` + düz `.overlay { CoachmarkOverlayView() }`.
- `TutorialCoordinator.anchorFrames` **YAYINSIZ** saklanır (scroll her karede frame üretir; @Published olsaydı 120Hz re-render fırtınası); tutorial aktifken `updateAnchorFrames` manuel `objectWillChange.send()` yapar. Overlay global→local çeviri: `rect.offsetBy(-overlayGlobal.minX, -overlayGlobal.minY)`.
- NewTerminalView: Select Pair sunumu view-local `@State showSelectPairState` ile DE tetiklenir (binding get'te `||`, kapanışta ikisi de false).

**Doğrulama:** Kablolu cihaz console'unda donma dedektörü (3sn'de otomatik @State flip + body print) canlı + otomatik sheet-açma → `SelectPairSheet APPEARED pairs=26`. Kalan 1 zararsız döngü var (canlılığı bozmuyor; kaynağı araştırılmadı — muhtemel aday DisableTabSwipeKey/badge). Kullanıcının "geçen hafta çalışıyordu" izlenimi büyük ihtimal yanlış anıydı: pattern build 64'ten beri kodda.

**TEŞHİS ALTYAPISI (tekrar lazım olursa):** `xcrun devicectl device install app` + `device process launch --console --terminate-existing` → stdout dosyaya; **donma dedektörü** = onAppear'da `asyncAfter(3){ diagTick += 1 }` + rootLayout'ta `let _ = print("BODY re-eval tick=")` → tick sonrası print yoksa view donuk; **otomatik sunum testi** = asyncAfter(6){ showSelectPairState = true } + sheet onAppear print. Cihaz iOS sürümü: `devicectl device info details` → osVersionNumber. AttributeGraph attr numaraları build'ler arası SABİTSE döngü değişmeyen (dış) katmandadır.

**⚠️ REPO KURALI:** TabView/kök seviyesinde `.overlayPreferenceValue` + `Anchor` SENKRON okuma YASAK — cihazda AG döngüsü riski. Anchor toplamak gerekiyorsa: global CGRect preference + `.onPreferenceChange` + yayınsız depo + düz `.overlay` deseni kullan (CoachmarkEngine.swift'teki uygulama referans).

**⚠️ KURAL GENİŞLEMESİ (build 212→214, 2026-07-26, sim bisect ile kanıtlı):** MainTabView'ın overlay zincirine **@AppStorage'lı VEYA sürekli-güncellenen (@StateObject + yüksek frekans @Published) HERHANGİ bir view monte etmek** NavigationStack push render'ını SESSİZCE kırar — path'e append olur (log'landı) ama ekran değişmez ("Activity açılmıyor, tıklıyorum açmıyor"; TÜM pushlar ölür: Gold row, LFA Core, (i), same-tab Activity). Sim'de de reproduce olur (donma bug'ının aksine). İki aşamada kanıtlandı: FPSCounterHUD @AppStorage kabuğu sayaç KAPALIYKEN bile kırıyor; kabuk @State+notification yapılınca sayaç AÇIKKEN canlı gövde kırıyor; içerik boş placeholder → pushlar çalışıyor. **Çözüm deseni (FPSCounterHUD.swift referans):** böyle HUD'lar SwiftUI ağacının tamamen DIŞINA — passthrough ayrı `UIWindow` (statusBar+1, isUserInteractionEnabled=false, UIHostingController) + statik `FPSCounterWindow.sync()` aç/kapa. RealizePopHost-sınıfı event-driven leaf'ler (bildirimle tek-atış) serbest; SÜREKLİ reaktif kaynak yasak.
