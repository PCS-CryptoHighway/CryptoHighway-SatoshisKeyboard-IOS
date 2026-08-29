//
//  ReaderPresence.swift
//  CryptoHighway
//
//  THE READER — usta SEANSTA yaşar (Görsel Devrim · Yama 2 · VIZYON §2).
//  ------------------------------------------------------------------
//  K28 birleşik plan: "Odaklandığında yaklaşır, dağıldığında uzaklaşır."
//  Kapüşonlu usta (ReaderFigure .kapuson — stüdyo seçimi V2; yönetmen
//  değiştirirse varyant tek satırdan döner) FocusChamber'ın arka duvarında
//  durur; ChamberPhase yükseldikçe YAKLAŞIR (opaklık + ölçek + hafif öne
//  eğilme). Nadir onay/RITUAL davranışları sonraki teslim.
//
//  Disiplin: kendi saatini LivingGlassLayer deseniyle taşır (ambientOn
//  kapalı ya da Reduce Motion → paused, statik tek kare); dokunuşa görünmez;
//  renkler kanondan (doktrin accent'i chamber'dan gelir); shadow/blur YOK.
//

import SwiftUI
import UIKit

struct ReaderPresence: View {
    var phase: ChamberPhase
    /// Doktrin rengi — chamber verir (kuşanılmamışta nötr cyan).
    var accent: Color = .brandCyan

    private var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    /// Faz → varlık eşlemesi: usta uzaktan gelir, doruğa doğru karşına diker.
    private var presence: (opacity: Double, scale: CGFloat, lift: CGFloat) {
        switch phase {
        case .idle: return (0.30, 0.90, 0)        // arka duvarda, sessiz
        case .active: return (0.55, 1.00, -4)     // seans başladı — yaklaşır
        case .ultimate: return (0.75, 1.07, -8)   // omuzunun dibinde
        case .omegatsu: return (0.90, 1.12, -10)  // tam karşında
        }
    }

    var body: some View {
        let paused = !EffectsSettings.ambientOn || reduceMotion
        TimelineView(.animation(
            minimumInterval: EffectsSettings.ambientMinInterval(
                maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 30.0),
            paused: paused)
        ) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                ReaderFigure(variant: .kapuson, time: t, accent: accent)
                    .frame(width: w * 0.52, height: w * 0.56)
                    .scaleEffect(presence.scale)
                    .opacity(presence.opacity)
                    .position(
                        x: w * 0.5,
                        y: h * 0.30 + presence.lift)
                    // Yaklaşma geçişi — faz değişiminde yumuşak yay
                    // (COARSE, faz frekansı; per-tap değil).
                    .animation(RDLMotion.panel, value: phase)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
