//
//  OrganicButtonStyle.swift
//  CryptoHighway
//
//  "Biyolojik his" — Spring fizik motoruna bağlı scale + opsiyonel haptic.
//  Mevcut ScaleButtonStyle (easeInOut, no haptic) korunur; bu stil yeni
//  Terminal akışında kullanılır ve her butona organik nefes alma + tık verir.
//

import SwiftUI

struct OrganicButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 0.94
    var haptic: HapticManager.Event? = .tap

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1.0)
            .animation(
                .spring(response: 0.32, dampingFraction: 0.55, blendDuration: 0),
                value: configuration.isPressed
            )
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed, let haptic { HapticManager.fire(haptic) }
            }
    }
}

extension ButtonStyle where Self == OrganicButtonStyle {
    /// Default: scale 0.94, light tap haptic.
    static var organic: OrganicButtonStyle { OrganicButtonStyle() }

    /// Heavy press (Buy/Sell main action) — daha derin scale + heavy haptic on press start.
    static var organicHeavy: OrganicButtonStyle {
        OrganicButtonStyle(pressedScale: 0.92, haptic: .heavy)
    }

    /// Custom — explicit haptic varyantı.
    static func organic(haptic: HapticManager.Event?) -> OrganicButtonStyle {
        OrganicButtonStyle(haptic: haptic)
    }
}
