//
//  EffectsSettings.swift
//  CryptoHighway
//
//  Görsel efekt + performans kontrol merkezi — kullanıcı tüm animasyon/efektleri
//  Graphics & Performance panelinden yönetir: 5 kalite preset'i (Low Power → Ultra),
//  her efekt için tek tek aç/kapa, ambient FPS tavanı, render scale ve FPS sayacı.
//
//  Mimarî: fire-time efektler (shake/pop/slash) UserDefaults'ı senkron okur
//  (EffectsSettings.xxxOn); ayar ekranı @AppStorage ile aynı anahtarlara bağlanır
//  (reaktif). Getter'lar hiç set edilmemişse "hepsi açık, tam intensity, native
//  FPS, %100 scale" döner → mevcut kullanıcılar için sıfır davranış değişimi.
//
//  FPS tavanı SÜREKLİ çalışan ambient katmanları kapsar (dojo warp amblemi,
//  arena sahnesi, Reader loading canvas'ı) — tek-atış kutlamalar ve UI
//  geçişleri sistem zamanlayıcısındadır. Render scale tam-ekran rasterize
//  ambient canvas'ların İÇ çözünürlüğüdür (Matrix perdesi).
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

    /// Elle değiştirilmiş konfigürasyonun kQuality raw değeri — preset DEĞİL.
    /// Graphics panelinde herhangi bir bireysel kontrol oynadığında yazılır.
    static let customRaw = "custom"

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

    /// AAA panel detayı — preset'in TAM spec dökümü (Graphics ekranı kartları).
    var detailLines: [String] {
        switch self {
        case .lowPower: return [
            "Center reward pops & milestone celebrations stay on — you never miss a win",
            "Full-screen flash, glow, slash and ambient world layers disabled",
            "Ambient animation capped at 30 fps",
            "Ambient canvases render at 50% internal resolution (~25% of the pixels)",
            "Effect intensity 50%",
            "Longest battery life for marathon sessions",
        ]
        case .balanced: return [
            "Every effect enabled except screen shake",
            "Softened intensity (70%)",
            "Ambient animation capped at 60 fps",
            "Ambient canvases at 75% internal resolution (~56% of the pixels)",
            "Best battery / feel compromise",
        ]
        case .medium: return [
            "All effects enabled at moderate intensity (85%)",
            "Ambient animation capped at 60 fps",
            "Full internal resolution",
            "Recommended on non-ProMotion devices",
        ]
        case .max: return [
            "All effects at full intensity (100%)",
            "Ambient animation at the display's native rate (up to 120 Hz ProMotion)",
            "Full internal resolution",
            "The intended CryptoHighway experience",
        ]
        case .ultra: return [
            "Everything from Max, plus a +30% intensity boost",
            "Stronger flashes, deeper shakes, wider glows",
            "Native frame rate, full internal resolution",
            "Highest energy draw — best on ProMotion with a full charge",
        ]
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

    /// Ambient katman FPS tavanı — 0 = cihaz native (ProMotion'da 120'ye kadar).
    var maxFPS: Int {
        switch self {
        case .lowPower:      return 30
        case .balanced:      return 60
        case .medium:        return 60
        case .max, .ultra:   return 0
        }
    }

    /// Tam-ekran ambient canvas iç çözünürlüğü (1.0 = native).
    var renderScale: Double {
        switch self {
        case .lowPower: return 0.5
        case .balanced: return 0.75
        default:        return 1.0
        }
    }

    /// Enerji tüketim sırası (1 = en tasarruflu, 5 = en yüksek) — panel göstergesi.
    var energyRank: Int {
        switch self {
        case .lowPower: return 1
        case .balanced: return 2
        case .medium:   return 3
        case .max:      return 4
        case .ultra:    return 5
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
    static let kMaxFPS       = "fx.maxFPS"       // Int: 0 = native, 60, 30
    static let kRenderScale  = "fx.renderScale"  // Double: 1.0 / 0.75 / 0.5
    static let kFPSCounter   = "fx.fpsCounter"   // Bool: default KAPALI (tanı HUD'u)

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

    /// Ambient FPS tavanı — 0 = cihaz native (sınırsız).
    static var maxFPS: Int {
        UserDefaults.standard.integer(forKey: kMaxFPS)
    }

    /// Ambient render scale — set edilmemişse 1.0; [0.1, 1.0] aralığına
    /// sabitlenir. Taban 0.5→0.1'e indirildi (kullanıcı direktifi, build 232):
    /// %10 iç çözünürlük = pikselin %1'i — aşırı pil koruması. Yalnız ambient
    /// canvas'ları etkiler (Matrix perdesi sınıfı); UI/metin katmanları asla.
    static var renderScale: Double {
        let v = UserDefaults.standard.double(forKey: kRenderScale)
        guard v > 0 else { return 1.0 }
        return Swift.min(1.0, Swift.max(0.1, v))
    }

    /// FPS sayacı HUD'u — default KAPALI (diğer flag'lerin aksine opt-in).
    static var fpsCounterOn: Bool {
        UserDefaults.standard.bool(forKey: kFPSCounter)
    }

    /// TimelineView(.animation) minimumInterval yardımcısı — fps tavanından
    /// aralık üretir; `floor` view'in kendi tabanıdır (ör. 1/60 capli loop'lar
    /// tavan daha gevşekse kendi tabanında kalır). 0 tavan → floor (0 ise nil).
    static func ambientMinInterval(maxFPS: Int, floor: Double = 0) -> Double? {
        let cap = maxFPS > 0 ? 1.0 / Double(maxFPS) : 0
        let interval = Swift.max(cap, floor)
        return interval > 0 ? interval : nil
    }

    /// Kalite preset'ini uygula — tüm toggle'ları + intensity + FPS + scale yazar.
    /// FPS sayacı preset'e DAHİL DEĞİL (bağımsız tanı tercihi).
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
        d.set(q.maxFPS, forKey: kMaxFPS)
        d.set(q.renderScale, forKey: kRenderScale)
    }
}
