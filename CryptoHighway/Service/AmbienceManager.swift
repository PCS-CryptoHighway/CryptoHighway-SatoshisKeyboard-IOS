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
    // Dojo ambiyans temaları (Ryu Etkisi) — kimlik hattı kuşanınca LFA
    // atmosferi hattın dünyasına döner (kozmetik; mekanik etkisi sıfır).
    case dojo = "amb_dojo"   // Bushidō — dojo rüzgârı (Wind 3)
    case storm = "amb_storm" // Tempest — yağmur yatağı (Rain 2)
    case forge = "amb_forge" // Tetsu — demirhane derinliği (Cave and Wind)
}

final class AmbienceManager {
    static let shared = AmbienceManager()

    private static let enabledKey = "ambienceEnabled"
    private static let crossfade: TimeInterval = 1.2
    /// 20.27 — dosya açma + `prepareToPlay` bu kuyrukta; ana thread yalnız `play()`.
    private static let hazirlikKuyrugu = DispatchQueue(label: "ambience.hazirlik", qos: .userInitiated)

    /// AUTHENTIC parça-başına seviyeler (2026-07-19 — "her yer aynı yükseklikte
    /// olmasın"): banka uzak vızıltı, LFA enerjik nabız, Pro gergin ama alçak
    /// drone, menü en sakin yatak.
    private static func baseVolume(for track: AmbienceTrack) -> Float {
        switch track {
        case .terminal: return 0.18
        case .lfa:      return 0.26
        case .pro:      return 0.20
        case .menu:     return 0.15
        case .dojo:     return 0.14 // sükûnet — en sakin yatak
        case .storm:    return 0.20 // fırtına — mevcut ama bağırmayan
        case .forge:    return 0.16 // demirhane — derin, sabırlı uğultu
        }
    }

    /// Kimlik ambiyans tercihi (LFAViewModel equip'te yazar) — .lfa istenince
    /// hattın atmosferine çözümlenir. UserDefaults imperatif okuma; observation yok.
    private static func resolved(_ track: AmbienceTrack) -> AmbienceTrack {
        guard track == .lfa else { return track }
        switch UserDefaults.standard.string(forKey: "identityAmbienceLine") {
        case "bushido": return .dojo
        case "tempest": return .storm
        case "tetsu": return .forge
        default: return .lfa
        }
    }

    /// Endgame ses evrimi: max tier yükseldikçe ambiyans hafifçe derinleşir
    /// (SFXManager.progressionScale'in yarısı kadar — yatak asla bağırmaz).
    private static func targetVolume(for track: AmbienceTrack) -> Float {
        let evolution = 1.0 + (SFXManager.shared.progressionScale - 1.0) * 0.5
        return min(0.32, baseVolume(for: track) * evolution)
    }

    var ambienceEnabled: Bool {
        UserDefaults.standard.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    private var activePlayer: AVAudioPlayer?
    private var activeTrack: AmbienceTrack?
    /// 20.42 (2026-09-06) — track başına TEK kurulum. Ölçüldü: her sekme geçişinde
    /// yeni bir `AVAudioPlayer` kuruluyordu (413 KB–2,35 MB CAF; `amb_pro`/`amb_menu`/
    /// `amb_lfa` 6 kanal 5.1 → her kurulumda downmix zinciri). Kurulum ㉒'de arka
    /// plana alınmıştı; iş artık TEKRARLANMIYOR da.
    /// ⚠ YALNIZ `hazirlikKuyrugu` üzerinden okunur/yazılır (⑲ dersi: alanın tek sahibi
    /// olur). En fazla 7 giriş; bellek uyarısında aktif olan dışındakiler bırakılır.
    private var onbellek: [AmbienceTrack: AVAudioPlayer] = [:]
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
    /// eski 1.2s fade-out + yenisi fade-in. .lfa istekleri kimlik temasına
    /// çözümlenir (dojo/storm).
    /// 20.27 (2026-09-06) — KURULUM ARTIK ANA THREAD'DE DEĞİL.
    ///
    /// Ölçüldü: ilk oturumun 21 donmasının 9'u coachmark/tören sahnesinde ve tur
    /// sekme sekme yürüyor; `MainTabView` `.onChange(of: selectedTab)` her sekme
    /// değişiminde burayı çağırıyordu. Gövde tamamen senkrondu: `isOtherAudioPlaying`
    /// (mediaserverd XPC) + `AVAudioPlayer(contentsOf:)` (413 KB–2,35 MB CAF; üçü
    /// 5.1 kanal → downmix zinciri kurulumu) + `prepareToPlay()` (audio queue +
    /// donanım tahsisi). Hepsi ana thread'de, sekme başına bir kez.
    ///
    /// Şimdi: dosya açma/hazırlama `hazirlikKuyrugu`'nda; ana thread'e yalnız
    /// `play()` + slot ataması döner. Crossfade süresi (1,2 s) ve seviyeler
    /// DEĞİŞMEDİ → işitsel fark yok. Hazırlık bitene kadar sekme değiştiyse
    /// (`activeTrack !== track`) gelen player sessizce atılır.
    func transition(to requested: AmbienceTrack) {
        let track = Self.resolved(requested)
        guard ambienceEnabled else { return }
        guard track != activeTrack else { return }
        // Niyet HEMEN yazılır: hazırlık uçarken ikinci bir çağrı aynı track için
        // ikinci bir player kurmasın.
        activeTrack = track

        let outgoing = activePlayer
        outgoing?.setVolume(0, fadeDuration: Self.crossfade)
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.crossfade + 0.1) {
            outgoing?.stop()
        }

        Self.hazirlikKuyrugu.async { [weak self] in
            guard let self else { return }
            // Kullanıcının kendi müziği çalıyorsa ambiyans başlamaz (XPC — arka planda).
            if AVAudioSession.sharedInstance().isOtherAudioPlaying {
                DispatchQueue.main.async { [weak self] in self?.stop(fade: 0.3) }
                return
            }
            // 20.42 — önbellekte varsa yeniden kurulmaz (dosya açma + prepareToPlay
            // + downmix zinciri bir kez). `stop()` sonrası `play()` başa sarar:
            // davranış eski hâlle aynı (her geçişte taze player da baştan başlıyordu).
            let incoming: AVAudioPlayer
            if let hazir = self.onbellek[track] {
                incoming = hazir
            } else {
                guard let url = Bundle.main.url(forResource: track.rawValue, withExtension: "caf"),
                      let yeni = try? AVAudioPlayer(contentsOf: url)
                else { return }
                yeni.numberOfLoops = -1
                yeni.prepareToPlay()
                self.onbellek[track] = yeni
                incoming = yeni
            }
            incoming.volume = 0

            DispatchQueue.main.async { [weak self] in
                guard let self, self.ambienceEnabled, self.activeTrack == track else { return }
                incoming.play()
                incoming.setVolume(Self.targetVolume(for: track), fadeDuration: Self.crossfade)
                self.activePlayer = incoming
            }
        }
    }

    /// 20.42 — bellek uyarısında: AKTİF olmayan ambiyans player'ları bırakılır
    /// (`EsikGorseli.birak()` ile aynı ilke — jetsam'a yem olmamak). Ana thread'den
    /// çağrılır; aktif track burada okunur, kuyruğa değer olarak geçer (⑲ dersi).
    func onbellegiBosalt() {
        let aktif = activeTrack
        Self.hazirlikKuyrugu.async { [weak self] in
            guard let self else { return }
            self.onbellek = self.onbellek.filter { $0.key == aktif }
        }
    }

    /// Kutlama overlay'leri sırasında kıs (Faz 3 cilası için hazır).
    func duck(to volume: Float, restoreAfter seconds: TimeInterval) {
        guard let player = activePlayer else { return }
        player.setVolume(volume, fadeDuration: 0.25)
        DispatchQueue.main.asyncAfter(deadline: .now() + seconds) { [weak self] in
            guard self?.ambienceEnabled == true else { return }
            let restoreTrack = self?.activeTrack
            player.setVolume(
                restoreTrack.map { Self.targetVolume(for: $0) } ?? 0.2,
                fadeDuration: 0.6
            )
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
