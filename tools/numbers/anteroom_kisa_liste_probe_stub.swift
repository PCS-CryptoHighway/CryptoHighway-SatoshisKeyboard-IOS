//
//  anteroom_kisa_liste_probe_stub.swift
//  THE ANTEROOM ② — kısa liste fikstürünün STUB'ları (2026-09-10, üçüncü dalga).
//
//  ⚠ BU DOSYA UYGULAMA KODU DEĞİLDİR ve Xcode hedefinde değildir; yalnız
//  `anteroom_kisa_liste_guard.py` tarafından `swiftc`ye verilir.
//
//  GERÇEK dosyalar (stub DEĞİL, olduğu gibi derlenir):
//    · CryptoHighway/Model/LFAEquipment.swift            → ItemBlueprint + UserGameItem
//    · CryptoHighway/Components/LFAGame/Anteroom/AnteroomShortlist.swift
//
//  Stub yalnız o iki dosyanın uygulamanın GERİ KALANINA uzanan uçlarını taşır.
//  Mantığı TAKLİT ETMEZ: `computeStat`, `motoraBagli`, `from(itemCode:)`,
//  `apply`, `kindsPresent` hepsi GERÇEK koddan gelir. Bir uç gerçek uygulamada
//  ad/imza değiştirirse bunu yakalayan katman `xcodebuild`dir, bu fikstür değil
//  ([[feedback_arac_kapsami]] — kapsam varlıktan ayrıdır). Bu fikstürün kapsamı
//  KURAL MANTIĞIDIR: süzgeç tür icat etmez · aynı birim içinde büyükten küçüğe ·
//  nil süzgeç kimlik · boş liste üretemez · nil seviye 0 okunur.
//

import SwiftUI

// MARK: - Model/LFAEquipment.swift'in dış uçları

func formatItemName(_ name: String, level: Int) -> String { name }

struct TierDisplayInfo {
    static func from(internalLevel: Int) -> TierDisplayInfo { TierDisplayInfo() }
}

enum AppLocale {
    /// Gerçek imza: anahtar yoksa `value` yedeğe düşer — stub tam olarak onu yapar.
    static func t(_ key: String, value: String) -> String { value }
    /// Gerçek uç `SKParaDili(kod: code)` (K6 · I-K6-8); fikstürde dil EN.
    static var paraDili: SKParaDili { .en }
}

/// `SK/Cekirdek/SKSanalDolar.swift` aynası — yalnız durumlar.
enum SKParaDili { case en, tr }

enum TrueScale {
    /// Gerçek imza `exact(_:dil:)` (K6 · I-K6-8); fikstürün kapsamı kural mantığı.
    static func exact(_ v: Int, dil: SKParaDili) -> String { String(v) }
}

enum SKSayi {
    /// Gerçek imza `sayi(_:hane:dil:)` (K6 · I-K6-9, `LFAEquipment.bicim`);
    /// fikstürün kapsamı kural mantığı, biçim değil.
    static func sayi(_ n: Double, hane: Int, dil: SKParaDili) -> String { String(format: "%.\(hane)f", n) }
}

// MARK: - AnteroomShortlist.swift'in dış uçları

/// `Service/SFXManager.swift` aynası — yalnız çipin çağırdığı üç uç.
enum HapticEvent {
    case light, medium, heavy, successPop, warning, selectionChange
}

final class SFXManager {
    static let shared = SFXManager()
    static var haptikSayaci = 0
    func haptic(_ event: HapticEvent) { Self.haptikSayaci += 1 }
}

/// `Utils/Normalize.swift` aynası — fikstür ölçek sormaz, birebir döner.
func normalizeWidth(_ size: CGFloat) -> CGFloat { size }
func normalizeHeight(_ size: CGFloat) -> CGFloat { size }

/// `Components/Common/LFAPressStyle.swift` aynası — fizik yok, yalnız tip.
struct LFAPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}

/// `Extensions&Enums/Color.swift` aynası — çipin okuduğu üç token.
extension Color {
    static let brandCyan = Color.cyan
    static let colorTextDark = Color.primary
    static let colorBlack = Color.black
    /// M1-E E1-7: kart malzemesi rolü (Pro'da `colorBlack` α0,2 — aynı değer).
    static var rdlKart: Color { Color.black.opacity(0.2) }
    /// X95 T5: çipin metni ve kenarı `colorTextDark`/beyaz yerine metin rolü (Pro'da aynı asset).
    static var rdlMetin: Color { Color.primary }
}
