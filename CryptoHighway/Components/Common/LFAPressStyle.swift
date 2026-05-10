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
    }
}
