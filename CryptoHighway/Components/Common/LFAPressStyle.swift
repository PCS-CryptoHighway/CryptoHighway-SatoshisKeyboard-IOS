//
//  LFAPressStyle.swift
//  CryptoHighway
//
//  Reader Design Language (RDL) — primary press feedback (2026-05-10).
//  ====================================================================
//  RDL button ladder:
//    • `LFAPressStyle`     → **primary** (bu dosya). Game/action button
//                            kabuğu: Buy/Sell, LFA Tap/Ultimate, ProAction,
//                            Terminal numpad commit, header CTA.
//    • `ScaleButtonStyle`  → secondary (subtle list/card press).
//    • `OrganicButtonStyle`→ DEPRECATED, RDL'de yok.
//
//  Plan §47 (2026-04-27) — Ortak press feedback. LFAButton + LFAPlayView'daki
//  3 büyük action button (normal/ultimate/right) hep aynı tactile cevabı
//  versin; RDL konsolidasyonunda tüm primary action'lara genişletildi.
//
//  Apple HIG aligned + ProMotion 120Hz korumalı:
//   • Touch-down: scale 0.92 + opacity 0.82, easeOut 0.08s
//   • Release:    spring response 0.22, dampingFraction 0.7
//   • GPU-only `.scaleEffect`/`.opacity` modifier'lar — main thread maliyet 0;
//     iPhone Air baseline 8.33ms bütçesinde rahat.
//   • Haptic style'da YOK; her call-site action içinde HapticManager.fire ile
//     anlamı seçer (acknowledge/medium/win/rare → FeedbackLevel mapping).
//
//  Maximinimalist: tek katman scale + opacity, particle yok, repeat yok.
//  Trigger: "RDL'de aç" → primary action için bu stil.
//

import SwiftUI

struct LFAPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.92 : 1.0)
            .opacity(configuration.isPressed ? 0.82 : 1.0)
            .animation(
                configuration.isPressed
                    ? .easeOut(duration: 0.08)
                    : .spring(response: 0.22, dampingFraction: 0.7),
                value: configuration.isPressed,
            )
            // K46 — ATTENTION KANCASI: her primer aksiyon ustanın dikkatini
            // besler (attention = gain; gezgin gözün baskısını sürer).
            // Basış-frekansı, per-frame değil; tap bütçesine yük yok.
            .onChange(of: configuration.isPressed) { _, pressed in
                if pressed { WanderingEyeGate.noteAction() }
            }
    }
}

// MARK: - Primer CTA stili (2026-07-19 görsel sentez P10)

/// RDL button ladder'ına yeni basamak: **primer para/karar CTA'ları**
/// (Store satın alma, Forge FORGE, Merchant BUY). LFAPressStyle fiziği +
/// bırakış anında TEK diyagonal sheen geçişi — parmak hiyerarşiyi hisseder,
/// ikincil butonlar parlamaz (WR buton grameri).
///
/// SERT SINIR: LFA tap zone'ları (InstantComboView/LFAPlayView/LFAButton)
/// ve CryptoMarket/Pro tab bu stili KULLANMAZ. Haptic yine stil'de YOK —
/// RDL kanonu: anlamı call-site seçer.
struct PrimaryCTAStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PrimaryCTABody(configuration: configuration)
    }

    private struct PrimaryCTABody: View {
        let configuration: Configuration
        @State private var sheenX: CGFloat = -0.5
        @State private var sheenVisible = false
        // Denetim fix — rapid-tap glitch'i: 0.4s penceresi içinde ikinci
        // bırakışta ilk asyncAfter yeni sheen'i orta-uçuşta söndürüyordu.
        // Pending hide DispatchWorkItem'da tutulur, yeni bırakış cancel eder.
        @State private var hideWorkItem: DispatchWorkItem? = nil

        var body: some View {
            configuration.label
                .overlay(
                    Group {
                        if sheenVisible {
                            LinearGradient(
                                colors: [.clear, .white.opacity(0.25), .clear],
                                startPoint: UnitPoint(x: sheenX - 0.15, y: 0.2),
                                endPoint: UnitPoint(x: sheenX + 0.15, y: 0.8)
                            )
                            // Sheen buton siluetinin dışına taşmasın —
                            // label'ın alfa kanalıyla maskele (şekil-agnostik).
                            .mask(configuration.label)
                            .allowsHitTesting(false)
                        }
                    }
                )
                .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
                .opacity(configuration.isPressed ? 0.92 : 1.0)
                .animation(
                    configuration.isPressed
                        ? .easeOut(duration: 0.12)
                        : .spring(response: 0.3, dampingFraction: 0.6),
                    value: configuration.isPressed
                )
                .onChange(of: configuration.isPressed) { _, pressed in
                    // K46 — para/karar CTA'sı da attention besler.
                    if pressed { WanderingEyeGate.noteAction() }
                    if !pressed {
                        hideWorkItem?.cancel()
                        var t = Transaction()
                        t.disablesAnimations = true
                        withTransaction(t) { sheenX = -0.5 }
                        sheenVisible = true
                        withAnimation(.easeInOut(duration: 0.35)) { sheenX = 1.5 }
                        let work = DispatchWorkItem { sheenVisible = false }
                        hideWorkItem = work
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: work)
                    }
                }
        }
    }
}
