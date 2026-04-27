//
//  LFAPressStyle.swift
//  CryptoHighway
//
//  Plan §47 (2026-04-27) — Ortak press feedback ButtonStyle. LFAButton +
//  LFAPlayView'daki 3 büyük action button (normal/ultimate/right) hep
//  aynı tactile cevabı versin.
//
//  Apple HIG aligned:
//   • Touch-down: scale 0.92 + opacity 0.82, easeOut 0.08s
//   • Release:    spring response 0.22 dampingFraction 0.7
//   • GPU-only `.scaleEffect`/`.opacity` modifier'lar — main thread
//     maliyet 0; iPhone Air 120fps korumalı.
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
