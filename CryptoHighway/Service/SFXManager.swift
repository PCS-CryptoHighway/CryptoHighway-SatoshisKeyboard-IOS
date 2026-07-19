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

/// Kütüphaneden seçilmiş AUTHENTIC aksiyon sesleri (SOUNDS OF THE READER,
/// 2026-07-17). Her aksiyonun kendi kimliği — jenerik tık devri bitti.
/// YALNIZ yeni yüzeyler kullanır; eski yüzeylerin orijinal sistem sesleri
/// (SFX enum + play()) değişmeden kalır.
enum ActionSound: String, CaseIterable {
    case buy = "sfx_buy"               // kasa (Cash Register)
    case sell = "sfx_sell"             // bozuk para
    case win = "sfx_win"               // kazanç coin yağmuru
    case loss = "sfx_loss"             // ahşap gümbürtü
    case tradeOpen = "sfx_trade_open"  // neon lazer atışı
    case attack = "sfx_attack"         // hava yumruğu
    case harvest = "sfx_harvest"       // hava yumruğu v2
    case select = "sfx_select"         // balon pop
    case tab = "sfx_tab"               // fare kliki
    case action = "sfx_action"         // mekanik buton
    case equip = "sfx_equip"           // şarjör kliki
    case unequip = "sfx_unequip"       // fermuar
    case login = "sfx_login"           // enerji sting'i
    case error = "sfx_error"           // taşlama çıtırtısı
    case mantra = "sfx_mantra"         // dub bas vuruşu (STOP COUNTING)
    case step = "sfx_step"             // yumuşak kapama kliki
    // LFA atakları (rapid-fire; playAttackThrottled ile çalınır)
    case lfaHit = "sfx_lfa_hit"        // yumruk (Normal tap)
    case lfaDash = "sfx_lfa_dash"      // swish whoosh (Dash)
    // Tier'lı equip seremonisi (Standard = .equip şarjör kliki)
    case equipParagon = "sfx_equip_paragon"   // endüstriyel vuruş
    case equipAncient = "sfx_equip_ancient"   // derin metal çınlama
    case equipPrimal = "sfx_equip_primal"     // basınç patlaması — NİRVANA
    // BUSHIDŌ hattı sting'leri (Ryu Etkisi — kimlik leitmotif katmanı)
    case bushidoZanshin = "sfx_bushido_zanshin" // kılıç çekişi (Sword 1)
    case bushidoMushin = "sfx_bushido_mushin"   // tek temiz metal nota (Metal Hit FX 02)
    case bushidoEnso = "sfx_bushido_enso"       // fırça darbesi (Wipe 01)
    case bushidoEmber = "sfx_bushido_ember"     // kor çıtırtısı (Fire 2)
    case bushidoTaiko = "sfx_bushido_taiko"     // derin tek vuruş (Impact Hit Reverb 01)
    // TEMPEST hattı sting'leri (öfke yüzü — elektrik ailesi)
    case tempestFang = "sfx_tempest_fang"       // keskin elektrik vuruşu (Electronic Hit FX 01)
    case tempestKeys = "sfx_tempest_keys"       // elektrik vuruşu (Electronic Hit FX 03)
    case tempestDrum = "sfx_tempest_drum"       // derin LFE gövde (LFE Hit Impact 03)
    case tempestCoil = "sfx_tempest_coil"       // akım çıtırtısı (Electronic Flutter FX 01)
    case tempestBanner = "sfx_tempest_banner"   // hava yarma + vuruş (Electronic Air Hit FX)
    // TETSU hattı sting'leri (KURAL #1 — demir/örs ailesi)
    case tetsuAnvil = "sfx_tetsu_anvil"     // örs çarpması (Crash Metal 1)
    case tetsuHammer = "sfx_tetsu_hammer"   // çekiç vuruşu (Hammer FX)
    case tetsuChain = "sfx_tetsu_chain"     // zincir/yük metali (Auto Crash Metal 2)
    case tetsuBrand = "sfx_tetsu_brand"     // dağlama teması (Metal Hit FX 01)
    case tetsuCore = "sfx_tetsu_core"       // derin dövme gövdesi (LFE Hit Impact 05)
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

        private let baseVolume: Float

        init?(url: URL, voices: Int, volume: Float = 1.0) {
            baseVolume = volume
            var built: [AVAudioPlayer] = []
            for _ in 0..<voices {
                guard let p = try? AVAudioPlayer(contentsOf: url) else { break }
                p.volume = volume
                p.prepareToPlay()
                built.append(p)
            }
            guard !built.isEmpty else { return nil }
            players = built
        }

        /// scale: endgame ses evrimi çarpanı (1.0 = taban miks).
        func play(scale: Float = 1.0) {
            lock.lock()
            let p = players[index]
            index = (index + 1) % players.count
            lock.unlock()
            p.volume = min(1.0, baseVolume * scale)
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
    private var actionPools: [ActionSound: PlayerPool] = [:]
    private let poolLock = NSLock()
    private var lastPlayed: [SFX: CFTimeInterval] = [:]

    private init() {
        prepare()
        buildPools()
        installSessionObservers()
    }

    /// AUTHENTIC MİKS TABLOSU — ses ailesine göre yükseklik katmanları:
    ///   fısıltı (UI dokusu) 0.28 · alçak (gezinme) 0.38 · orta (aksiyon) 0.55
    ///   yüksek (ödül/duygu) 0.72 · zirve (nadir seremoni) 0.88
    /// LFA atakları: çok voice + kısık (saniyede ~10 üst üste binme).
    private static func mixProfile(for sound: ActionSound) -> (voices: Int, volume: Float) {
        switch sound {
        // Fısıltı — sürekli duyulan UI dokusu asla yormaz.
        case .step, .tab:
            return (3, 0.28)
        // Alçak — seçim/gezinme geri bildirimi.
        case .select, .action, .unequip:
            return (3, 0.38)
        // Atak katmanı — kısık ama kalabalık (throttle + 5 voice).
        case .lfaHit, .lfaDash:
            return (5, 0.35)
        // Orta — oyun aksiyonları.
        case .buy, .sell, .tradeOpen, .harvest, .attack, .login, .error:
            return (3, 0.55)
        // Yüksek — ödül/duygu anları.
        case .win, .loss, .equip, .mantra:
            return (3, 0.72)
        // Zirve — nadir seremoniler (tier kuşanma kaskadının tepesi).
        case .equipParagon, .equipAncient, .equipPrimal:
            return (2, 0.88)
        // Kimlik hattı sting'leri — leitmotif katmanı, taban sesin altında (-6dB hissi).
        case .bushidoZanshin, .bushidoMushin, .bushidoEnso, .bushidoEmber, .bushidoTaiko,
             .tempestFang, .tempestKeys, .tempestDrum, .tempestCoil, .tempestBanner,
             .tetsuAnvil, .tetsuHammer, .tetsuChain, .tetsuBrand, .tetsuCore:
            return (2, 0.6)
        }
    }

    /// Kimlik hatları — itemCode → sting eşlemesi (leitmotif katmanı).
    static func identitySting(for itemCode: String?) -> ActionSound? {
        switch itemCode {
        // BUSHIDŌ (sükûnet yüzü)
        case "BUSHIDO_ZANSHIN_BLADE": return .bushidoZanshin
        case "BUSHIDO_MUSHIN_KEYS":   return .bushidoMushin
        case "BUSHIDO_ENSO_BRUSH":    return .bushidoEnso
        case "BUSHIDO_FUDO_EMBER":    return .bushidoEmber
        case "BUSHIDO_IKKEN_TAIKO":   return .bushidoTaiko
        // TEMPEST (öfke yüzü — STOP COUNTING / JUST ATTACK)
        case "TEMPEST_RAIKO_FANG":     return .tempestFang
        case "TEMPEST_ARASHI_KEYS":    return .tempestKeys
        case "TEMPEST_KAMINARI_DRUM":  return .tempestDrum
        case "TEMPEST_DENKO_COIL":     return .tempestCoil
        case "TEMPEST_SUSANOO_BANNER": return .tempestBanner
        // TETSU (KURAL #1 — IT IS GOING TO HURT MORE)
        case "TETSU_ANVIL":      return .tetsuAnvil
        case "TETSU_HAMMER":     return .tetsuHammer
        case "TETSU_CHAIN":      return .tetsuChain
        case "TETSU_BRAND":      return .tetsuBrand
        case "TETSU_CORE":       return .tetsuCore
        default: return nil
        }
    }

    /// Bushidō equip seremonisi: mevcut tier kaskadı AYNEN + hat sting'i
    /// gecikmeli ikinci katman (pack koreografi spec'i). Bushidō-dışı
    /// item'larda davranış birebir playEquip(tier:).
    func playEquip(tier: ItemTier, itemCode: String?) {
        playEquip(tier: tier)
        guard let sting = Self.identitySting(for: itemCode) else { return }
        let delay: TimeInterval = (tier == .ancient || tier == .primalAncient) ? 0.40 : 0.30
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self else { return }
            self.playEnhanced(sting)
            if tier == .ancient { self.haptic(.light) }
        }
        if tier == .primalAncient {
            // Nirvana kapanışı — sting bitişinde tek successPop.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { [weak self] in
                self?.haptic(.successPop)
            }
        }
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
            // Bundle'daki authentic aksiyon sesleri (SOUNDS OF THE READER).
            // AUTHENTIC MİKS HİYERARŞİSİ (2026-07-19 — kullanıcı direktifi:
            // "her tuşun sesi aynı seviyede olmasın"): UI tıkları fısıltı,
            // aksiyonlar orta, ödüller yüksek, nadir seremoniler zirve.
            var actions: [ActionSound: PlayerPool] = [:]
            for sound in ActionSound.allCases {
                let mix = Self.mixProfile(for: sound)
                guard let url = Bundle.main.url(forResource: sound.rawValue, withExtension: "caf"),
                      let pool = PlayerPool(url: url, voices: mix.voices, volume: mix.volume)
                else { continue }
                actions[sound] = pool
            }
            self.poolLock.lock()
            self.pools = built
            self.actionPools = actions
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
    ///
    /// ⚠️ KARAKTER SÖZLEŞMESİ (kullanıcı direktifi 2026-07-17): Ses dalgası
    /// ÖNCESİNDE var olan tüm çağrı noktaları BU fonksiyonu kullanır ve
    /// ORİJİNAL SystemSoundID tınısıyla çalar — asla havuza yönlendirilmez.
    /// Yeni eklenen yüzeyler `playEnhanced` kullanır.
    func play(_ sfx: SFX) {
        guard sfxEnabled else { return }
        AudioServicesPlaySystemSound(SystemSoundID(sfx.rawValue))
    }

    /// YENİ yüzeyler için geliştirilmiş çalma (2026-07-17): AVAudioPlayer
    /// havuzu — rapid-fire'da yutulmaz, error gerçekten DUYULUR, tınılar
    /// havuz eşlemesinden. Yalnız ses dalgasında EKLENEN çağrı noktaları
    /// kullanır; eski yüzeylerin karakterine dokunmaz.
    func playEnhanced(_ sfx: SFX) {
        guard sfxEnabled else { return }
        poolLock.lock()
        let pool = pools[sfx]
        poolLock.unlock()
        if let pool {
            pool.play()
        } else {
            AudioServicesPlaySystemSound(SystemSoundID(sfx.rawValue))
        }
    }

    func playEnhanced(_ sfx: SFX, haptic event: HapticEvent) {
        playEnhanced(sfx)
        haptic(event)
    }

    // MARK: - Endgame ses evrimi (2026-07-19 — kullanıcı direktifi)
    //
    // Oyuncunun ulaştığı en yüksek item tier'ı yükseldikçe ÖDÜL/SEREMONİ
    // ailesi derinleşir (UI dokusu sabit kalır — miks hiyerarşisi bozulmaz).
    // Değer imperatif set edilir (equip/inventory yolları), observation yok.

    private(set) var progressionScale: Float = 1.0
    private var progressionRank = 0

    /// Endgame yakınlığını bildir — MONOTON (oturum içinde yalnız yükselir;
    /// düşük tier'lı bir item kuşanmak evrimi geriletmez).
    func setProgressionTier(_ tier: ItemTier) {
        let (rank, scale): (Int, Float) = {
            switch tier {
            case .standard:      return (0, 1.0)
            case .paragon:       return (1, 1.06)
            case .ancient:       return (2, 1.14)
            case .primalAncient: return (3, 1.22)
            }
        }()
        guard rank > progressionRank || progressionRank == 0 else { return }
        progressionRank = max(progressionRank, rank)
        if rank >= progressionRank { progressionScale = scale }
    }

    /// Evrim yalnız ödül/duygu/seremoni ailesine uygulanır.
    private static let progressionScaledSounds: Set<ActionSound> = [
        .win, .loss, .equip, .mantra, .equipParagon, .equipAncient, .equipPrimal,
    ]

    /// Authentic aksiyon sesi — dosya bundle'da yoksa sessizce atlar
    /// (feedback yine haptic'ten gelir; kritik yol asla bloklanmaz).
    func playEnhanced(_ sound: ActionSound) {
        guard sfxEnabled else { return }
        poolLock.lock()
        let pool = actionPools[sound]
        poolLock.unlock()
        let scale = Self.progressionScaledSounds.contains(sound) ? progressionScale : 1.0
        pool?.play(scale: scale)
    }

    func playEnhanced(_ sound: ActionSound, haptic event: HapticEvent) {
        playEnhanced(sound)
        haptic(event)
    }

    /// Tier'a göre yükselen equip seremonisi: Standard klik → Paragon vuruş
    /// → Ancient çınlama → Primal NİRVANA (patlama + üçlü titreşim kaskadı).
    func playEquip(tier: ItemTier) {
        switch tier {
        case .standard:
            playEnhanced(ActionSound.equip, haptic: .medium)
        case .paragon:
            playEnhanced(ActionSound.equipParagon, haptic: .heavy)
        case .ancient:
            playEnhanced(ActionSound.equipAncient, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.haptic(.successPop)
            }
        case .primalAncient:
            playEnhanced(ActionSound.equipPrimal, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                self?.haptic(.successPop)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) { [weak self] in
                self?.haptic(.heavy)
            }
        }
    }

    private var lastAttackAt: [ActionSound: CFTimeInterval] = [:]

    /// LFA rapid-fire atak sesi — min aralık throttle'ı (default 80ms →
    /// max ~12 ses/sn). CACurrentMediaTime karşılaştırması O(1), allocation
    /// yok; tap yolunun 8.33ms bütçesine ölçülebilir yük bindirmez.
    func playAttackThrottled(_ sound: ActionSound, minInterval: CFTimeInterval = 0.08) {
        guard sfxEnabled else { return }
        let now = CACurrentMediaTime()
        if let last = lastAttackAt[sound], now - last < minInterval { return }
        lastAttackAt[sound] = now
        playEnhanced(sound)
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
