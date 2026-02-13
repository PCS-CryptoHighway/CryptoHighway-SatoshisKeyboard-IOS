//
//  ScaleButtonStyle.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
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
