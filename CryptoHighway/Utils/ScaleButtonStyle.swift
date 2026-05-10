//
//  ScaleButtonStyle.swift
//  CryptoHighway
//
//  Reader Design Language (RDL) — secondary press feedback.
//  =========================================================
//  RDL button ladder (2026-05-10):
//    • `LFAPressStyle`     → primary game/action button (scale 0.92 + opacity
//                            0.82, easeOut 0.08s + spring 0.22/0.7).
//                            Buy/Sell, LFA action, ProActionPanel, header CTA.
//    • `ScaleButtonStyle`  → secondary subtle press (scale 0.95, easeInOut
//                            0.10s, no opacity, no haptic). Card-like list
//                            buttons, equipment cells, modal dismiss.
//    • `OrganicButtonStyle`→ DEPRECATED (RDL'de yok), pbxproj membership için
//                            dosya tutuluyor — yeni call-site EKLEME.
//
//  Felsefe: Maximinimalist. Primary = dopamin tıkı (scale + opacity + spring),
//  secondary = sessiz onay (scale only, easeInOut). İki tier yeter.
//
//  Created by Mahmut Özkan on 5.02.2026 — RDL header eklendi 2026-05-10.
//

import SwiftUI

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

func hapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle? = nil) {
    let generator = UIImpactFeedbackGenerator(style: style ?? .light)
    generator.impactOccurred()
}
