//
//  OrganicButtonStyle.swift
//  CryptoHighway
//
//  Reader Design Language (RDL) — DEPRECATED button style.
//  ========================================================
//  Bu stil RDL konsolidasyonunda **emekli** edildi (2026-05-10). Tüm primary
//  press feedback `LFAPressStyle` ile tek dilden veriliyor (scale 0.92 +
//  opacity 0.82, easeOut 0.08s + spring 0.22/0.7). Mevcut tek call-site
//  (`MerchantItems.swift`) `LFAPressStyle()`'a migrate edildi.
//
//  Dosya pbxproj target membership'i koruma amacıyla yerinde tutuluyor —
//  silmek Xcode build referans hatası riski (bkz. feedback_xcode_new_files.md).
//  Yeni call-site EKLEME; bunun yerine `LFAPressStyle()` kullan.
//
//  Trigger: "RDL'de aç" → primary action için `LFAPressStyle()`, secondary
//  için `ScaleButtonStyle()`. Organic artık RDL'de değil.
//

import SwiftUI

@available(*, deprecated, message: "RDL'de emekli — primary action için LFAPressStyle, secondary için ScaleButtonStyle kullan.")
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
    @available(*, deprecated, message: "RDL'de emekli — LFAPressStyle() kullan.")
    static var organic: OrganicButtonStyle { OrganicButtonStyle() }

    @available(*, deprecated, message: "RDL'de emekli — LFAPressStyle() + action içinde HapticManager.fire(.heavy) kullan.")
    static var organicHeavy: OrganicButtonStyle {
        OrganicButtonStyle(pressedScale: 0.92, haptic: .heavy)
    }

    @available(*, deprecated, message: "RDL'de emekli — LFAPressStyle() + action içinde HapticManager.fire(haptic) kullan.")
    static func organic(haptic: HapticManager.Event?) -> OrganicButtonStyle {
        OrganicButtonStyle(haptic: haptic)
    }
}
