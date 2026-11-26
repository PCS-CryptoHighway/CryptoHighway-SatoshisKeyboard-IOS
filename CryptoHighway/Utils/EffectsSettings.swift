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
    /// 🔴 120 HEDEFLİ MOD (Reader talebi 2026-08-24: "öyle bir ayar istiyorum
    /// ki 120 fixed verebilmeli").
    ///
    /// GARANTİ DEĞİL, HEDEF — ve fark önemli: kare hızını bir ayar VAAT
    /// EDEMEZ, ancak onu mümkün kılan yükü kaldırabilir. Bu preset 120Hz'i
    /// yiyen üç kalemi birden keser:
    ///   · `glow`   → offscreen render pass (GPU'da ayrı geçiş)
    ///   · `ambient`→ kalıcı TimelineView sürücüleri (ana thread her karede)
    ///   · `shake`  → layout hareketi
    /// `renderScale 0.75` ambient tuvalin iç çözünürlüğünü düşürür; ambient
    /// tavanı 20 fps'e iner (±%2 genlikte 120'den piksel-altı fark — plan
    /// §0 DALGA 4'ün ölçümü).
    ///
    /// ⚠ Sonucu İDDİA ETMEZ, ÖLÇER: HUD açıkken `perf_sample` telemetrisi
    /// min fps + hitch'i prod'a yazar (`npm run perf:taban`, KAPI-1:
    /// min ≥110 VE hitch ≤5 ms/s).
    case performance
    case balanced
    case medium
    case max
    case ultra

    var id: String { rawValue }

    /// Elle değiştirilmiş konfigürasyonun kQuality raw değeri — preset DEĞİL.
    /// Graphics panelinde herhangi bir bireysel kontrol oynadığında yazılır.
    static let customRaw = "custom"

    // DİL (2026-08-16): ön ayar adı/alt başlığı/döküm satırları TR cihazda
    // İngilizce basıyordu. Ad ve alt başlık BETİMLEYİCİ (F3.1 [Ç]) — kazanılmış
    // ad değil, kalite kademesi. `Ultra` iki dilde de aynı ([K]: marka gibi
    // okunur, TR karşılığı bilgi katmaz).
    var title: String {
        switch self {
        case .lowPower:    return AppLocale.t("settings.graphics.preset.lowPower")
        case .performance: return AppLocale.t("settings.graphics.preset.performance")
        case .balanced: return AppLocale.t("settings.graphics.preset.balanced")
        case .medium:   return AppLocale.t("settings.graphics.preset.medium")
        case .max:      return AppLocale.t("settings.graphics.preset.max")
        case .ultra:    return AppLocale.t("settings.graphics.preset.ultra")
        }
    }

    var subtitle: String {
        switch self {
        case .lowPower:    return AppLocale.t("settings.graphics.preset.sub.lowPower")
        case .performance: return AppLocale.t("settings.graphics.preset.sub.performance")
        case .balanced: return AppLocale.t("settings.graphics.preset.sub.balanced")
        case .medium:   return AppLocale.t("settings.graphics.preset.sub.medium")
        case .max:      return AppLocale.t("settings.graphics.preset.sub.max")
        case .ultra:    return AppLocale.t("settings.graphics.preset.sub.ultra")
        }
    }

    /// AAA panel detayı — preset'in TAM spec dökümü (Graphics ekranı kartları).
    var detailLines: [String] {
        // Döküm satırları dizidir — kapı (C8/C10/C12) dizi elemanını GÖRMEZ.
        // Bu yüzden 23 satır ham İngilizce kalmıştı ve hiçbir sayaçta
        // görünmüyordu. Anahtarlar sıralı: `…preset.d.<ad>.<n>`.
        func d(_ ad: String, _ adet: Int) -> [String] {
            (1...adet).map { AppLocale.t("settings.graphics.preset.d.\(ad).\($0)") }
        }
        switch self {
        case .lowPower:    return d("lowPower", 6)
        case .performance: return d("performance", 5)
        case .balanced: return d("balanced", 5)
        case .medium:   return d("medium", 4)
        case .max:      return d("max", 4)
        case .ultra:    return d("ultra", 4)
        }
    }

    /// Efekt yoğunluk çarpanı (flash peak / glow radius / shake travel / slash).
    var intensity: Double {
        switch self {
        case .lowPower:    return 0.5
        case .performance: return 0.45
        case .balanced:    return 0.7
        case .medium:   return 0.85
        case .max:      return 1.0
        case .ultra:    return 1.3
        }
    }

    /// Ambient katman FPS tavanı — 0 = cihaz native (ProMotion'da 120'ye kadar).
    var maxFPS: Int {
        switch self {
        case .lowPower:      return 30
        case .performance:   return 20   // ambient tavanı — oyun 120 koşar
        case .balanced:      return 60
        case .medium:        return 60
        case .max, .ultra:   return 0
        }
    }

    /// Tam-ekran ambient canvas iç çözünürlüğü (1.0 = native).
    var renderScale: Double {
        switch self {
        case .lowPower:    return 0.5
        case .performance: return 0.75
        case .balanced:    return 0.75
        default:        return 1.0
        }
    }

    /// Bu preset'in HEDEFLEDİĞİ kare hızı — `nil` = cihaz neyi verirse.
    /// ⚠ Bir hedef, bir GARANTİ değildir. Burada yazılı olması yalnız
    /// ayarın NİYETİNİ söyler; gerçekleşip gerçekleşmediğini `perf_sample`
    /// telemetrisi ve `npm run perf:taban` KAPI-1'i söyler.
    var hedefKareHizi: Int? {
        switch self {
        case .performance: return 120
        case .lowPower:    return 30
        default:           return nil
        }
    }

    /// Enerji tüketim sırası (1 = en tasarruflu, 5 = en yüksek) — panel göstergesi.
    var energyRank: Int {
        switch self {
        case .lowPower:    return 1
        case .performance: return 2
        case .balanced:    return 3
        case .medium:   return 4
        case .max:      return 5
        case .ultra:    return 6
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
        case .performance:
            // 120 HEDEFİ: kare hızını yiyen üç kalem kapalı (glow = offscreen
            // pass · ambient = kalıcı TimelineView · shake = layout hareketi).
            // Oyunun okunurluğu KORUNUR: pop, flash ve slash açık kalır —
            // "efekt kesme değil, aynı görüntüyü daha ucuza üretme"
            // ([[feedback-minimalist-perf]]). Kutlamalar dokunulmaz.
            return EffectsConfig(pops: true, flashes: true, screenShake: false,
                                 glow: false, slash: true, ambient: false, celebrations: true)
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
    /// Bool: default AÇIK. Varış/oturma hareketleri (RDLMotion) — kapatınca
    /// her şey ANINDA olur, hiçbir bilgi kaybolmaz.
    static let kMotion       = "fx.motion"

    /// Set edilmemişse default TRUE (mevcut davranış = hepsi açık).
    ///
    /// BELLEKTE ÖNBELLEK (#476, 2026-11-26; emsal `UygulamaDili.kod` #478): bayraklar gövdelerde okunur
    /// (`AmbientNabiz.nabizAcik`, `RDLMotion.honest` …) ve her okuma bir `UserDefaults` sorgusuydu. SK Terminal
    /// FUN ↔ RANKED geçişinin ağır karesinde (Release izi) TEK `AmbientNabiz` gövdesindeki `ambientOn` okuması
    /// geçiş başına 2–4 ms tuttu — o karedeki uygulama işinin en büyük tek kalemi. Değer bellekte tutulur ve süreç
    /// içi HER `UserDefaults` yazımında bayatlar (`@AppStorage` anahtarlı ayar ekranı, `removeObject`, başka örnek):
    /// `UserDefaults.didChangeNotification` yazanın iş parçacığında EŞZAMANLI gelir — yazma döndüğünde önbellek
    /// zaten bayattır, ayar düğmesi aynı karede geçerlidir. Okuma ile bayatlama yarışı nesil sayacıyla kapanır.
    /// (Anahtarlar noktalı — `fx.ambient` — olduğu için KVO ile gözlenemez; bu anahtarları süreç dışından yazan yok.)
    private static func flag(_ key: String) -> Bool {
        _ = bayrakGozcusu
        bayrakKilidi.lock()
        if let b = bayrakBellegi[key] {
            bayrakKilidi.unlock()
            return b
        }
        let okunan = bayrakNesli
        bayrakKilidi.unlock()
        // Kilit dışında okunur (yazım bildirimi kilidi beklerken UserDefaults kendi kilidini tutuyor olabilir).
        let d = UserDefaults.standard
        let b = d.object(forKey: key) == nil ? true : d.bool(forKey: key)
        bayrakKilidi.lock()
        if bayrakNesli == okunan { bayrakBellegi[key] = b }
        bayrakKilidi.unlock()
        return b
    }

    private static let bayrakKilidi = NSLock()
    nonisolated(unsafe) private static var bayrakBellegi: [String: Bool] = [:]
    nonisolated(unsafe) private static var bayrakNesli: UInt64 = 0
    /// Gözcü ilk okumada BİR KEZ kurulur (önbellek gözcüsüz dolmaz).
    private static let bayrakGozcusu: NSObjectProtocol = NotificationCenter.default.addObserver(
        forName: UserDefaults.didChangeNotification, object: nil, queue: nil
    ) { _ in bayraklariBayatla() }

    /// Bayrak önbelleğini düşürür; sıradaki okuma `UserDefaults`tan tazeler.
    static func bayraklariBayatla() {
        bayrakKilidi.lock()
        bayrakNesli &+= 1
        bayrakBellegi.removeAll(keepingCapacity: true)
        bayrakKilidi.unlock()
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

    /// Varış/oturma hareketi — `RDLMotion`un TEK düğmesi (2026-09-14, Reader
    /// talebi: *"kapatma düğmesi olsun"*).
    ///
    /// 🔴 NİYE VARDI BİR BOŞLUK: sekiz efekt ailesinin (pops · flashes ·
    /// shake · glow · slash · ambient · celebrations) HEPSİNİN düğmesi vardı;
    /// `RDLMotion` ile gelen varış/oturma ailesinin YOKTU. Düğmesiz gönderilen
    /// bir efekt, oyuncunun reddedemediği bir efekttir.
    ///
    /// ⚠ PRESET'E DAHİL DEĞİL — emsal `fpsCounterOn`un gerekçesi: kalite
    ///   merdiveni bir MALİYET eksenidir (GPU/CPU), bu ise bir TERCİH ekseni.
    ///   Kimi oyuncu güçlü telefonda da kıpırdayan arayüz istemez. Maliyet
    ///   tarafı zaten `FrameRatePump.iste`de üç kapıyla korunuyor.
    ///
    /// ⚠ SİSTEM AYARINDAN AYRIDIR: iOS'un "Hareketi Azalt"ı ayrı bir kapı
    ///   (`RDLMotion.honest`); bu, oyunun KENDİ düğmesi.
    static var motionOn: Bool       { flag(kMotion) }

    /// Yoğunluk çarpanı — set edilmemişse 1.0 (tam).
    static var intensity: Double {
        let d = UserDefaults.standard.double(forKey: kIntensity)
        return d <= 0 ? 1.0 : d
    }

    /// Ambient FPS tavanı — 0 = cihaz native (sınırsız).
    static var maxFPS: Int {
        UserDefaults.standard.integer(forKey: kMaxFPS)
    }

    /// Ambient render scale — set edilmemişse 1.0; [0.5, 1.0] aralığına sabitlenir.
    static var renderScale: Double {
        let v = UserDefaults.standard.double(forKey: kRenderScale)
        guard v > 0 else { return 1.0 }
        return Swift.min(1.0, Swift.max(0.5, v))
    }

    /// FPS sayacı HUD'u — default KAPALI (diğer flag'lerin aksine opt-in).
    ///
    /// TANI KAPISI (2026-09-11): sayaç açılış ORTAMINDAN da açılabilir
    /// (`CHW_FPS=1`). Sebep ölçülmüş bir tıkanıklık: perf tabanı 2026-08-22'den
    /// beri dokuz satır BOŞ ve tek engeli "önce ayarlardan sayacı aç" adımıydı —
    /// ölçüm aleti, ölçtüğü işi zorlaştırıyordu. Ortam değişkeni YOKSA davranış
    /// BİREBİR eskisi (oyuncunun ayarı tek yetki); değişkeni ancak cihaza
    /// doğrudan komut veren biri set edebilir, mağaza binary'sinde kimse.
    static var fpsCounterOn: Bool {
        // Tanı koşumu bir DEFA açar ve açık KALIR: env yalnız o koşumda
        // yaşar, oyuncu uygulamayı ana ekrandan yeniden açınca kaybolurdu
        // ve sayaç kapalı doğardı. Yazım tek yönlü (kapatmaz) ve idempotent;
        // kapatmak her zaman Graphics ayarında, oyuncunun elinde.
        if ProcessInfo.processInfo.environment["CHW_FPS"] == "1" {
            if !UserDefaults.standard.bool(forKey: kFPSCounter) {
                UserDefaults.standard.set(true, forKey: kFPSCounter)
            }
            return true
        }
        return UserDefaults.standard.bool(forKey: kFPSCounter)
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
