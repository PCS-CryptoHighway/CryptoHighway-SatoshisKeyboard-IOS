//
//  EffectsSettings.swift
//  CryptoHighway
//
//  Görsel efekt kontrol merkezi — kullanıcı tüm animasyon/efektleri ayarlardan
//  yönetir: 5 kalite preset'i (Low Power → Ultra) + her efekt için tek tek aç/kapa.
//
//  Mimarî: fire-time efektler (shake/pop/slash) UserDefaults'ı senkron okur
//  (EffectsSettings.xxxOn); ayar ekranı @AppStorage ile aynı anahtarlara bağlanır
//  (reaktif). Getter'lar hiç set edilmemişse "hepsi açık, tam intensity" döner →
//  mevcut kullanıcılar için sıfır davranış değişimi (opt-in kısma).
//

import SwiftUI

// MARK: - Kalite Preset'i

enum EffectQuality: String, CaseIterable, Identifiable {
    case lowPower
    case balanced
    case medium
    case max
    case ultra

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lowPower: return "Low Power"
        case .balanced: return "Balanced"
        case .medium:   return "Medium"
        case .max:      return "Max"
        case .ultra:    return "Ultra"
        }
    }

    var subtitle: String {
        switch self {
        case .lowPower: return "Max battery — essential feedback only"
        case .balanced: return "Light — no screen shake"
        case .medium:   return "Full effects, moderate intensity"
        case .max:      return "Everything on, full intensity"
        case .ultra:    return "Boosted intensity"
        }
    }

    /// Efekt yoğunluk çarpanı (flash peak / glow radius / shake travel / slash).
    var intensity: Double {
        switch self {
        case .lowPower: return 0.5
        case .balanced: return 0.7
        case .medium:   return 0.85
        case .max:      return 1.0
        case .ultra:    return 1.3
        }
    }

    /// Preset seçilince yazılacak efekt aç/kapa kombinasyonu.
    var config: EffectsConfig {
        switch self {
        case .lowPower:
            // Yalnız merkez pop (metin) + kutlama anları. GPU-ağır (flash/glow/
            // shake/slash/ambient) KAPALI → maksimum şarj.
            return EffectsConfig(pops: true, flashes: false, screenShake: false,
                                 glow: false, slash: false, ambient: false, celebrations: true)
        case .balanced:
            // Shake dışında her şey açık (hafif).
            return EffectsConfig(pops: true, flashes: true, screenShake: false,
                                 glow: true, slash: true, ambient: true, celebrations: true)
        case .medium, .max, .ultra:
            return EffectsConfig(pops: true, flashes: true, screenShake: true,
                                 glow: true, slash: true, ambient: true, celebrations: true)
        }
    }
}

struct EffectsConfig {
    let pops: Bool
    let flashes: Bool
    let screenShake: Bool
    let glow: Bool
    let slash: Bool
    let ambient: Bool
    let celebrations: Bool
}

// MARK: - Ayar erişimi (fire-time senkron okuma)

enum EffectsSettings {
    // @AppStorage anahtarları (ayar ekranı ile paylaşımlı).
    static let kQuality      = "fx.quality"
    static let kPops         = "fx.pops"
    static let kFlashes      = "fx.flashes"
    static let kScreenShake  = "fx.screenShake"
    static let kGlow         = "fx.glow"
    static let kSlash        = "fx.slash"
    static let kAmbient      = "fx.ambient"
    static let kCelebrations = "fx.celebrations"
    static let kIntensity    = "fx.intensity"

    /// Set edilmemişse default TRUE (mevcut davranış = hepsi açık).
    private static func flag(_ key: String) -> Bool {
        let d = UserDefaults.standard
        return d.object(forKey: key) == nil ? true : d.bool(forKey: key)
    }

    static var quality: EffectQuality {
        EffectQuality(rawValue: UserDefaults.standard.string(forKey: kQuality) ?? "") ?? .max
    }
    static var popsOn: Bool         { flag(kPops) }
    static var flashesOn: Bool      { flag(kFlashes) }
    static var screenShakeOn: Bool  { flag(kScreenShake) }
    static var glowOn: Bool         { flag(kGlow) }
    static var slashOn: Bool        { flag(kSlash) }
    static var ambientOn: Bool      { flag(kAmbient) }
    static var celebrationsOn: Bool { flag(kCelebrations) }

    /// Yoğunluk çarpanı — set edilmemişse 1.0 (tam).
    static var intensity: Double {
        let d = UserDefaults.standard.double(forKey: kIntensity)
        return d <= 0 ? 1.0 : d
    }

    /// Kalite preset'ini uygula — tüm toggle'ları + intensity'yi yazar.
    static func apply(_ q: EffectQuality) {
        let c = q.config
        let d = UserDefaults.standard
        d.set(q.rawValue, forKey: kQuality)
        d.set(c.pops, forKey: kPops)
        d.set(c.flashes, forKey: kFlashes)
        d.set(c.screenShake, forKey: kScreenShake)
        d.set(c.glow, forKey: kGlow)
        d.set(c.slash, forKey: kSlash)
        d.set(c.ambient, forKey: kAmbient)
        d.set(c.celebrations, forKey: kCelebrations)
        d.set(q.intensity, forKey: kIntensity)
    }
}
