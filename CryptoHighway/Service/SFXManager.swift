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

    // MARK: - AVAudioPlayer havuzu (2026-07-16)
    //
    // AudioServicesPlaySystemSound iki bilinen kısıtla "bazen ses yok"
    // yaratıyordu: (1) hızlı ardışık çağrıda ses yutulur (kuyruk yok),
    // (2) SFX.error=1521 çoğu cihazda haptik-only'dir (hiç ses üretmez).
    // Çözüm: aynı sistem CAF dosyalarını (cihaz içi, royalty-free)
    // AVAudioPlayer havuzundan çalmak — ses karakteri birebir aynı kalır.
    // Dosya çözülemezse ESKİ SystemSoundID yolu devrede kalır; hiçbir
    // durumda mevcut davranıştan geri düşmeyiz. (.ambient oturum kategorisi
    // korunur — sessiz anahtara saygı bilinçli ürün kararı.)
    private final class PlayerPool {
        private let players: [AVAudioPlayer]
        private var index = 0
        private let lock = NSLock()

        init?(url: URL, voices: Int) {
            var built: [AVAudioPlayer] = []
            for _ in 0..<voices {
                guard let p = try? AVAudioPlayer(contentsOf: url) else { break }
                p.prepareToPlay()
                built.append(p)
            }
            guard !built.isEmpty else { return nil }
            players = built
        }

        func play() {
            lock.lock()
            let p = players[index]
            index = (index + 1) % players.count
            lock.unlock()
            p.currentTime = 0
            p.play()
        }
    }

    /// SFX → cihaz içi sistem CAF adayları (ilk bulunan kullanılır).
    private static let systemSoundCandidates: [SFX: [String]] = [
        .tap: ["Tock.caf", "key_press_click.caf"],
        .combo: ["key_press_click.caf", "Tock.caf"],
        .success: ["SIMToolkitPositiveACK.caf", "sms-received5.caf"],
        .rare: ["payment_success.caf", "SIMToolkitPositiveACK.caf"],
        // 1521 haptik-only idi — error artık gerçekten DUYULUR.
        .error: ["SIMToolkitNegativeACK.caf", "jbl_cancel.caf"],
        .dismiss: ["key_press_delete.caf", "Tock.caf"],
    ]

    private var pools: [SFX: PlayerPool] = [:]
    private let poolLock = NSLock()
    private var lastPlayed: [SFX: CFTimeInterval] = [:]

    private init() {
        prepare()
        buildPools()
        installSessionObservers()
    }

    private func buildPools() {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self else { return }
            var built: [SFX: PlayerPool] = [:]
            let base = URL(fileURLWithPath: "/System/Library/Audio/UISounds")
            for (sfx, names) in Self.systemSoundCandidates {
                for name in names {
                    let url = base.appendingPathComponent(name)
                    guard FileManager.default.fileExists(atPath: url.path),
                          let pool = PlayerPool(url: url, voices: 3)
                    else { continue }
                    built[sfx] = pool
                    break
                }
            }
            self.poolLock.lock()
            self.pools = built
            self.poolLock.unlock()
        }
    }

    /// Arama/Siri kesintisi sonrası oturum ölü kalıyordu ("ses gitti,
    /// app'i yeniden açınca geldi") — kesinti bitince oturumu geri al.
    private func installSessionObservers() {
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.interruptionNotification,
            object: nil, queue: .main
        ) { note in
            guard let raw = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                  AVAudioSession.InterruptionType(rawValue: raw) == .ended
            else { return }
            try? AVAudioSession.sharedInstance().setActive(true)
        }
        NotificationCenter.default.addObserver(
            forName: AVAudioSession.mediaServicesWereResetNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            self?.buildPools()
        }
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
        // Havuz çözüldüyse AVAudioPlayer (rapid-fire yutmaz, error DUYULUR);
        // havuz yoksa/dosya çözülemediyse eski SystemSoundID yolu.
        poolLock.lock()
        let pool = pools[sfx]
        poolLock.unlock()
        if let pool {
            pool.play()
        } else {
            AudioServicesPlaySystemSound(SystemSoundID(sfx.rawValue))
        }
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
