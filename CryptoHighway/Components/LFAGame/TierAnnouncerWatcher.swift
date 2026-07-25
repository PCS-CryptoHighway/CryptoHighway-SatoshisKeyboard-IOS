//
//  TierAnnouncerWatcher.swift
//  CryptoHighway
//
//  MLBB ANNOUNCER LADDER — GLOBAL (build 207). Denetim bulgusu (HIGH): tier
//  ilanı yalnız LFAPlayView'de yaşıyordu; Activity'deki LFACore yüzeyi
//  (InstantComboView) tam combo döngüsünü oynatıyor ama announcer'sızdı, üstelik
//  Activity'de aşılan tier'lar LFAPlayView açılış-baseline'ı tarafından
//  yutuluyordu. Bu sıfır-boyutlu leaf HER İKİ yüzeyi de kapsar: lfaStore.rawCombo
//  değer-türevi tier-UP geçişlerinde ses/haptik merdiveni + MASSIVE+ merkez
//  proklamasyon bannerı (.realizePop) üretir.
//
//  Kurallar:
//  - LFA MEKANİK-DONUK: tap-zone/gesture/combo/drop hesabına SIFIR dokunuş —
//    yalnız değer-türevi KUTLAMA ÇIKTISI (tierRing/numeralSheen ile aynı sınıf;
//    per-tap DEĞİL, coarse eksponansiyel tier sınırları).
//  - SESSİZ-SEED: ilk gözlemde mevcut combo baseline alınır (launch/foreground
//    false-positive ilanı yok — baseline sessiz-seed kanonu).
//  - ÇİFT-POST YASAK: LFAPlayView'deki lokal ilan katmanı build 207'de KALDIRILDI;
//    tek ilan kaynağı burası. View-local görseller (pulse/ring/sheen) orada kaldı.
//  - Omegatsu RESULT MODALI açıkken sus (worn.sting çakışması); FAZ sırasında
//    serbest (1K+'ya tek pratik yol faz — build 206 dersi).
//  - Banner postunda DamageBurstEmitter.suppressUntil → tap-pop'lar banner'ı
//    ezemez (tek-slot RealizePopHost; trailing coalesce dahil).
//  - RealizePopHost zaten omegatsuResult'ta pendingSpec kuyruklar + EffectsSettings
//    gate'leri uygular. Tek-atış; repeatForever YOK. Leaf — MainTabView gövdesine
//    yüksek-frekans observation EKLENMEZ (RealizePopHost emsali: leaf kendi observe eder).
//

import SwiftUI

struct TierAnnouncerWatcher: View {
    @EnvironmentObject var lfaStore: LFAStore
    /// Son ilan edilen tier — nil = henüz seed edilmedi (ilk gözlem SESSİZ).
    @State private var lastTier: ComboTier? = nil
    /// Denetim fix (HIGH) — tap-pop delta'sının TEK kaynağı da burası: iki yüzey
    /// (LFAPlayView + InstantComboView) kendi delta'larını basınca pop 2× şişiyordu
    /// + Activity unseeded ilk delta tüm combo'yu basıyordu. nil = sessiz-seed bekliyor.
    @State private var lastTotal: Int? = nil
    /// Homecoming Combo Pop (deneme b208) — oturumda BİR kez (süreç-ömürlü).
    fileprivate static var homecomingComboShown = false

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onAppear {
                // SESSİZ-SEED — YALNIZ gerçek değer varsa (denetim fix: cold-start'ta
                // rawCombo henüz "0" iken 0-seed edersek İLK WS snapshot'ı [ör. 12K]
                // idle→LEGENDARY sahte ilanı patlatırdı). "0" ise nil bırak → ilk
                // onChange (WS gerçek değeri) sessiz-seed olur.
                let v = Int(lfaStore.rawCombo) ?? 0
                if v > 0 {
                    lastTier = ComboTier.forCombo(v)
                    lastTotal = v
                    // Warm-seed yolunda da homecoming (deneme b208) — cold yol
                    // onChange'te; iki yol da oturum-tekil flag ile korunur.
                    if !Self.homecomingComboShown {
                        Self.homecomingComboShown = true
                        if CelebrationExclusion.quietForAutoPresent,
                           !CelebrationExclusion.purchaseAscensionActive,
                           !CelebrationExclusion.achievementActive {
                            NotificationCenter.default.post(
                                name: .realizePop,
                                object: RealizePayload(
                                    heroText: "+\(DamageBurstEmitter.formatBurst(v))",
                                    subtitle: "YOUR CHAIN",
                                    amount: v,
                                    tone: .gain,
                                    sound: .silent
                                )
                            )
                        }
                    }
                }
            }
            .onChange(of: lfaStore.rawCombo) { _, newValue in
                let v = Int(newValue) ?? 0

                // TAP-POP delta (tek kaynak) — ilk gözlem SESSİZ seed (unseeded
                // dev pop yok); sonrası gerçek geçiş delta'sı → emitter throttle.
                if let prev = lastTotal {
                    let delta = v - prev
                    if delta > 0 { DamageBurstEmitter.emit(amount: delta) }
                } else if v > 0, !Self.homecomingComboShown {
                    // HOMECOMING COMBO POP (deneme, build 208) — VARYANT B: eskinin
                    // (≤206 unseeded ilk-pop) BİREBİR hissi, ama kasıtlı/oturum-tekil/
                    // deterministik: ilk gerçek combo gözleminde TOPLAM bir kez basılır.
                    // Gerçek forAmount ladder → 1M+ .massive → world-shake doğal;
                    // loading (Reader-Keyboard) geçişiyle combine WS timing'den doğal gelir.
                    Self.homecomingComboShown = true
                    if CelebrationExclusion.quietForAutoPresent,
                       !CelebrationExclusion.purchaseAscensionActive,
                       !CelebrationExclusion.achievementActive {
                        NotificationCenter.default.post(
                            name: .realizePop,
                            object: RealizePayload(
                                heroText: "+\(DamageBurstEmitter.formatBurst(v))",
                                subtitle: "YOUR CHAIN",
                                amount: v,
                                tone: .gain,
                                sound: .silent
                            )
                        )
                    }
                }
                lastTotal = v

                let newTier = ComboTier.forCombo(v)
                guard let old = lastTier else { lastTier = newTier; return }
                guard newTier != old else { return }
                lastTier = newTier
                // Yalnız YUKARI geçiş + anlamlı eşik (COMBO 10+; spark/ilk-tap
                // tap sesiyle çakışmasın) + result modalı kapalıyken.
                guard newTier.rawValue > old.rawValue,
                      newTier.rawValue >= ComboTier.combo.rawValue,
                      lfaStore.omegatsuResult == nil else { return }
                announce(newTier)
            }
    }

    /// Ses/haptik merdiveni + MASSIVE+ banner — LFAPlayView'den devralınan
    /// birebir ilan mantığı (tek kaynak burası).
    private func announce(_ tier: ComboTier) {
        switch tier {
        case .massive:
            SFXManager.shared.playEnhanced(.success, haptic: .successPop)
        case .legendary, .primal, .mythic, .godlike, .transcendent, .absolute:
            SFXManager.shared.playEnhanced(.rare, haptic: .heavy)
            // Zirve ilanı kuşanılan kimlik davulu/örsüyle mühürlenir (leitmotif).
            if let sting = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                    SFXManager.shared.playEnhanced(sting)
                }
            }
        default: // combo / high — alçak ilan tıkı
            SFXManager.shared.playEnhanced(.combo, haptic: .medium)
        }
        // MASSIVE+ (1K+) → merkez tier PROKLAMASYON bannerı (kanonik .realizePop;
        // SES YOK — merdiven zaten çaldı). primal+ = .massive → RealizePopView
        // otomatik world-shake + worn finisher biner.
        if tier.rawValue >= ComboTier.massive.rawValue {
            let mag: RealizeMagnitude = tier.rawValue >= ComboTier.primal.rawValue ? .massive : .strong
            // Banner'ı tap-pop'lardan KORU (1.5s emitter suppress — her iki yüzey).
            DamageBurstEmitter.suppressUntil = Date().addingTimeInterval(1.5)
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: tier.label,
                    magnitude: mag,
                    tone: .gain,
                    accent: tier.glow,
                    sound: .silent
                )
            )
        }
    }
}
