//
//  AmbientBreath.swift
//  CryptoHighway
//
//  CHROME DALGA 4 — ambient nefesin TEK sürücüsü.
//
//  İlke: idle = dünyanın açık olduğunun EN UCUZ kanıtı. Sorun canlılığın
//  yokluğu değil DAĞINIKLIĞI idi (dağınık repeatForever'lar, kapatma
//  anahtarı yok). Bu sürücü kuralı tekilleştirir:
//
//  - TimelineView 20fps TABAN: ±%2 genlikte 120fps'ten piksel-altı fark —
//    en büyük pil kazancı burada. Periyot RDLMotion.breathPeriod (4.0s,
//    sakin nefes kanonu).
//  - KAPILAR: EffectsSettings.ambientOn · ReduceMotion · LowPower · scene
//    aktif değil → TimelineView HİÇ KURULMAZ (gizlenmez, kurulMAZ; sıfır
//    kare maliyeti). Kapalıyken içerik dinlenme değeriyle (0.5) statik.
//  - EKRAN BAŞINA BİR (DEBUG assert): iki sürücü aynı ekranda yaşayamaz —
//    dağınıklığın geri sızma kapısı budur.
//
//  NEREDE VAR (yalnız 3 — tasarım kararı): LFA idle dōjō (mevcut nefes
//  KAPILANDI, sürücü eklenmedi) · çekmece avatar halkası (yalnız açıkken) ·
//  Activity hero. NEREDE YASAK: top nav, tab bar, sheet'ler, scroll satırı,
//  LFA tap zone. NEREDE BİLEREK YOK: Terminal/Pro/Settings/Leaderboard —
//  canlılıkları GERÇEK VERİDEN gelir; dekoratif nefes orada DÜRÜST ihlalidir.
//

import SwiftUI

struct AmbientBreath<Content: View>: View {
    /// DEBUG tekillik anahtarı — aynı ekranda iki sürücü assert'le yakalanır.
    let screenKey: String
    var period: Double = RDLMotion.breathPeriod
    /// breath ∈ [0,1] — 0.5 dinlenme; okuyucu ±%2 genlikte kullanmalı.
    @ViewBuilder let content: (Double) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    private var gatesOpen: Bool {
        EffectsSettings.ambientOn
            && !reduceMotion
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
            && scenePhase == .active
    }

    var body: some View {
        Group {
            if gatesOpen {
                TimelineView(.periodic(from: .now, by: 1.0 / 20.0)) { ctx in
                    // Konfigürasyon zamandan TÜRETİLİR (Canvas-stateless
                    // kuralıyla aynı damar): @State tohumlama zinciri yok.
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    let phase = (sin(2 * .pi * t / period) + 1) / 2
                    content(phase)
                }
            } else {
                content(0.5)
            }
        }
        #if DEBUG
        .onAppear { AmbientGate.register(screenKey) }
        .onDisappear { AmbientGate.unregister(screenKey) }
        #endif
    }
}

/// Generic-dışı yardımcı: DEBUG tekillik defteri + eski-nefes kapısı.
/// (Generic tipte static stored property yaşayamaz — defterin evi burası.)
enum AmbientGate {
    #if DEBUG
    @MainActor private static var activeKeys: [String: Int] = [:]

    @MainActor static func register(_ key: String) {
        activeKeys[key, default: 0] += 1
        assert(
            activeKeys[key] == 1,
            "AmbientBreath: '\(key)' ekranında İKİNCİ sürücü — ekran başına BİR (Dalga 4 kuralı)"
        )
    }

    @MainActor static func unregister(_ key: String) {
        activeKeys[key] = max(0, (activeKeys[key] ?? 1) - 1)
    }
    #endif

    /// Sürücü DIŞI eski nefesler için statik kapı (LFA idle dōjō'nun mevcut
    /// withAnimation-repeatForever çifti buradan sorar; scenePhase o view'ın
    /// kendi yaşam döngüsünde zaten var — onAppear/onDisappear).
    @MainActor static var legacyLoopAllowed: Bool {
        EffectsSettings.ambientOn
            && !UIAccessibility.isReduceMotionEnabled
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
    }
}
