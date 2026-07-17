//
//  AmbienceManager.swift
//  CryptoHighway
//
//  Ekran başına atmosfer loop'ları (SOUNDS OF THE READER kütüphanesi):
//  Terminal = gerçek banka ambiyansı, LFA = enerjik nabız, Pro = gergin
//  drone, Menü/diğer = sakin yatak.
//
//  Tasarım kuralları:
//  - 2 player slotu: aktif + gelen; crossfade 1.2s `setVolume(_:fadeDuration:)`
//    ile (timer'sız — main thread maliyeti sıfır; 120Hz bütçesi).
//  - Hedef ses 0.22 — SFX'in altında yatak; asla yarışmaz.
//  - Kullanıcı kendi müziğini çalıyorsa (isOtherAudioPlaying) ambiyans HİÇ
//    başlamaz (mixWithOthers felsefesi; SFX yine çalar).
//  - Background'a geçişte durur, dönüşte kaldığı track'ten devam eder.
//  - `ambienceEnabled` toggle'ı (default açık) anında sustur/başlat.
//  - Dosya yoksa sessizce atlar — kritik yol asla bloklanmaz.
//

import AVFoundation
import Foundation
import UIKit

enum AmbienceTrack: String {
    case menu = "amb_menu"
    case terminal = "amb_terminal"
    case lfa = "amb_lfa"
    case pro = "amb_pro"
}

final class AmbienceManager {
    static let shared = AmbienceManager()

    private static let enabledKey = "ambienceEnabled"
    private static let targetVolume: Float = 0.22
    private static let crossfade: TimeInterval = 1.2

    var ambienceEnabled: Bool {
        UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    private var activePlayer: AVAudioPlayer?
    private var activeTrack: AmbienceTrack?
    private var pausedByBackground = false

    private init() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            guard let self, self.activePlayer?.isPlaying == true else { return }
            self.pausedByBackground = true
            self.activePlayer?.pause()
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            guard let self, self.pausedByBackground else { return }
            self.pausedByBackground = false
            guard self.ambienceEnabled else { return }
            self.activePlayer?.play()
        }
    }

    /// Ekran/tab değişiminde çağrılır — aynı track ise no-op; farklıysa
    /// eski 1.2s fade-out + yenisi fade-in.
    func transition(to track: AmbienceTrack) {
        guard ambienceEnabled else { return }
        guard track != activeTrack else { return }
        // Kullanıcının kendi müziği çalıyorsa ambiyans başlamaz.
        if AVAudioSession.sharedInstance().isOtherAudioPlaying {
            stop(fade: 0.3)
            return
        }
        guard let url = Bundle.main.url(forResource: track.rawValue, withExtension: "caf"),
              let incoming = try? AVAudioPlayer(contentsOf: url)
        else { return }

        let outgoing = activePlayer
        outgoing?.setVolume(0, fadeDuration: Self.crossfade)
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.crossfade + 0.1) {
            outgoing?.stop()
        }

        incoming.numberOfLoops = -1
        incoming.volume = 0
        incoming.prepareToPlay()
        incoming.play()
        incoming.setVolume(Self.targetVolume, fadeDuration: Self.crossfade)

        activePlayer = incoming
        activeTrack = track
    }

    /// Kutlama overlay'leri sırasında kıs (Faz 3 cilası için hazır).
    func duck(to volume: Float, restoreAfter seconds: TimeInterval) {
        guard let player = activePlayer else { return }
        player.setVolume(volume, fadeDuration: 0.25)
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
            guard self?.ambienceEnabled == true else { return }
            player.setVolume(Self.targetVolume, fadeDuration: 0.6)
        }
    }

    func stop(fade: TimeInterval = 0.4) {
        let player = activePlayer
        player?.setVolume(0, fadeDuration: fade)
        DispatchQueue.main.asyncAfter(deadline: .now() + fade + 0.1) {
            player?.stop()
        }
        activePlayer = nil
        activeTrack = nil
    }

    /// Settings toggle'ı değişince çağrılır.
    func setEnabled(_ enabled: Bool, currentTrack: AmbienceTrack?) {
        UserDefaults.standard.set(enabled, forKey: Self.enabledKey)
        if enabled {
            if let track = currentTrack { transition(to: track) }
        } else {
            stop()
        }
    }
}
