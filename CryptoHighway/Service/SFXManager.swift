//
//  SFXManager.swift
//  CryptoHighway
//
//  Centralised sound + haptic feedback. Apple system sounds (royalty-free,
//  no asset bundle). Haptic generators pre-warmed singleton.
//
//  Tasarım: minimalist + decisive — tek tap için tek SFX, fazla zincirlemez.
//

import Foundation
import AVFoundation
import AudioToolbox
import UIKit

enum SFX: UInt32 {
    case tap        = 1104   // light keyboard tap
    case combo      = 1306   // soft tick (per-Normal tap)
    case success    = 1057   // positive chime (chain complete)
    case rare       = 1394   // payment success (Ancient/Primal drop)
    case error      = 1521   // negative
    case dismiss    = 1105   // soft pop
}

enum HapticEvent {
    case light
    case medium
    case heavy
    case successPop
    case warning
    case selectionChange
}

final class SFXManager {
    static let shared = SFXManager()

    /// User-toggleable SFX preference. Defaults to enabled.
    /// Settings → Audio toggle binds to this @AppStorage flag.
    private static let sfxEnabledKey = "sfxEnabled"
    private static let hapticEnabledKey = "hapticEnabled"

    var sfxEnabled: Bool {
        // Default true when key absent.
        UserDefaults.standard.object(forKey: Self.sfxEnabledKey) as? Bool ?? true
    }

    var hapticEnabled: Bool {
        UserDefaults.standard.object(forKey: Self.hapticEnabledKey) as? Bool ?? true
    }

    private let lightImpact = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpact = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpact = UIImpactFeedbackGenerator(style: .heavy)
    private let notification = UINotificationFeedbackGenerator()
    private let selection = UISelectionFeedbackGenerator()

    private init() {
        prepare()
    }

    /// Pre-warm haptic engines — main thread'de ilk çağrı stuttering yapmasın diye.
    func prepare() {
        lightImpact.prepare()
        mediumImpact.prepare()
        heavyImpact.prepare()
        notification.prepare()
        selection.prepare()
    }

    /// Apple system sound — async, no main thread block.
    /// Respects user's Settings → Audio toggle.
    func play(_ sfx: SFX) {
        guard sfxEnabled else { return }
        AudioServicesPlaySystemSound(SystemSoundID(sfx.rawValue))
    }

    /// Haptic-only (sessiz mod uyumlu — mute switch'e saygı duyar).
    /// Respects user's Settings → Haptic toggle.
    func haptic(_ event: HapticEvent) {
        guard hapticEnabled else { return }
        switch event {
        case .light:           lightImpact.impactOccurred()
        case .medium:          mediumImpact.impactOccurred()
        case .heavy:           heavyImpact.impactOccurred()
        case .successPop:      notification.notificationOccurred(.success)
        case .warning:         notification.notificationOccurred(.warning)
        case .selectionChange: selection.selectionChanged()
        }
    }

    /// Sound + haptic kombo — drop screen, milestone, başarı için.
    func play(_ sfx: SFX, haptic event: HapticEvent) {
        play(sfx)
        haptic(event)
    }
}
