//
//  LivingGlassLayer.swift
//  CryptoHighway
//
//  LIVING GLASS köprüsü + UYANIŞ töreni (Görsel Devrim · Yama 1 · VIZYON §5).
//  ------------------------------------------------------------------
//  LivingGlassLayer — nefes alan cam zemini (LivingGlass.metal) SwiftUI'a
//  bağlar. İş GPU'da; TimelineView yalnız saat taşır (30 fps yeter — bu bir
//  ZEMİN; 120 Hz talebi etkileşimin işidir, RDLMotion.akici oradan ister).
//  Nefes süresi RDLMotion.breathPeriod'dan gelir — metal sayı icat etmez.
//
//  AwakeningOverlay — "uyanış" açılışı: karanlık → kalp atışı (PulseHaptics)
//  → taban mantra harf harf yanar (MantraVault.base — kanon metin, yenisi
//  UYDURULMAZ) → perde kalkar. Uygulama açılışı başına BİR kez; dokunuş
//  atlar (25 yıllık oyuncuya zorla tören izletilmez). Ekran girişi başına
//  tek ceremony yasasına uyar (RDLMotion yasa 2 — buradaki TEK odur).
//

import SwiftUI
import UIKit

// MARK: - LIVING GLASS zemini

struct LivingGlassLayer: View {
    /// Dokunun canlılığı 0…1 — nötr oda düşük yaşar; faz/etkileşim yükseltebilir.
    var energy: Double = 0.5
    /// Doku rengi — kanondan gelir (varsayılan nötr oda: brandCyan).
    var tint: Color = .brandCyan

    private var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    var body: some View {
        // ambientOn kapalı ya da Reduce Motion → saat DURUR (statik tek kare:
        // doku yine güzel, hareket yok, pil maliyeti sıfır).
        let paused = !EffectsSettings.ambientOn || reduceMotion
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: paused)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            // Nefes fazı — RDL idle kanonu (breathPeriod=4.0 s ≈ 15/dk).
            let breath = 0.5 + 0.5 * sin(t * (2 * .pi / RDLMotion.breathPeriod))
            Rectangle()
                .fill(ShaderLibrary.livingGlass(
                    .boundingRect,
                    .float(Float(t.truncatingRemainder(dividingBy: 86_400))),
                    .float(Float(energy * EffectsSettings.intensity)),
                    .float(Float(paused ? 0.5 : breath)),
                    .color(tint)
                ))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - UYANIŞ töreni

struct AwakeningOverlay: View {
    /// Uygulama açılışı başına BİR kez — cihaza yazılmaz (her sabah yeni
    /// uyanış; UserDefaults çapası bilerek YOK, İLK-iddia mührü sınıfı değil).
    @MainActor static var hasAwakenedThisLaunch = false

    @State private var litCount = 0
    @State private var curtain: Double = 1.0
    @State private var mantraOpacity: Double = 1.0
    @State private var finished = false

    /// Kanon metin — taban mantra (yeni oyuncunun ilk teması; EN+TR lock-step).
    private let mantra = Array(AppLocale.t("lfa.mantra.base"))

    var body: some View {
        if !finished {
            ZStack {
                Color.black.opacity(curtain).ignoresSafeArea()

                // Mantra — harf harf yanar (kademe: RDL stagger sözlüğünden).
                HStack(spacing: 0) {
                    ForEach(mantra.indices, id: \.self) { i in
                        Text(String(mantra[i]))
                            .font(.system(
                                size: normalize(17), weight: .black,
                                design: .monospaced))
                            .foregroundStyle(Color.brandCyan)
                            .opacity(i < litCount ? 1 : 0)
                            .shadow(
                                color: Color.brandCyan.opacity(i < litCount ? 0.7 : 0),
                                radius: normalize(9))
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
                .opacity(mantraOpacity)
            }
            .contentShape(Rectangle())
            .onTapGesture { finish(skipped: true) }   // oyuncu atlayabilir
            .onAppear { start() }
        }
    }

    private func start() {
        // Kalp atışı — perde karanlıkken iki vuruş (uyanışın nabzı).
        PulseHaptics.shared.heartbeat(beats: 2)
        // ÜÇ DUYU yasası (three_senses): göz harfleri, parmak kalbi aldı —
        // kulak mantranın dub bas vuruşunu alır (sfx_mantra, kanon ses).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            SFXManager.shared.playEnhanced(ActionSound.mantra, haptic: .light)
        }

        let rm = UIAccessibility.isReduceMotionEnabled
        // Harf yakma zamanlaması RDL stagger'ından türetilir (sayı icadı yok):
        // stagger(0.035) × 2 kademe hissi; RM'de topluca yanar.
        let step = rm ? 0 : RDLMotion.stagger * 2
        for i in 0..<mantra.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55 + Double(i) * step) {
                litCount = i + 1
            }
        }
        // Cümle tam yanıp bir nefes durduktan sonra perde kalkar.
        let dwell = 0.55 + Double(mantra.count) * step + 1.1
        DispatchQueue.main.asyncAfter(deadline: .now() + dwell) {
            guard !finished else { return }
            finish(skipped: false)
        }
    }

    private func finish(skipped: Bool) {
        guard !finished else { return }
        // Perde + mantra birlikte söner — Terminal'in camı altından ışıldar.
        RDLMotion.akici(RDLMotion.ceremony) {
            curtain = 0
            mantraOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + (skipped ? 0.3 : 0.95)) {
            finished = true
        }
    }
}

/// NewTerminalView kancası — açılış başına bir kez, celebrationsOn'a saygılı.
struct AwakeningHost: View {
    @State private var show = false

    var body: some View {
        ZStack {
            if show { AwakeningOverlay() }
        }
        .onAppear {
            guard !AwakeningOverlay.hasAwakenedThisLaunch,
                  EffectsSettings.celebrationsOn
            else { return }
            AwakeningOverlay.hasAwakenedThisLaunch = true
            show = true
        }
    }
}
