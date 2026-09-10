import SwiftUI

// The Reader tipografisi — TEK tutarlı gövde fontu: Inter (modern, nötr,
// sessiz; tasarımın önüne geçmez, görsel şölenleri/bağ katmanını bozmaz).
// DM Sans karışıklığı Inter'e toplandı (tek dil). HUD/eyebrow/rakam mono
// (`.system(design: .monospaced)` = SF Mono) RDL kimliğinin çekirdeği,
// ayrı katman — bu helper'a girmez, dokunulmaz.
extension Font {
    // 13.7 (2026-09-10): `dmSans()` aliası KALDIRILDI — 431 çağrı `.inter(`e taşındı,
    // 7 DMSans .ttf ve Info.plist kayıtları paketten çıktı (kodda hiç yüklenmiyordu).
    // Nöbet: tools/numbers/olu_font_guard.py (plist ↔ disk ↔ Font.custom).

    /// Dynamic Type ile ÖLÇEKLENEN Inter (anayasa R12 'Dynamic Type desteklenmeli').
    /// `inter()` sabit puntodur ve `dinamik_tip_guard` onu borç sayar; yeni metin BUNU kullanır:
    /// `size` tasarım puntosu, `relativeTo` oyuncunun "Daha Büyük Metin" ayarıyla büyüyen stil.
    /// İlk kullanıcı: omurga inişi (EV · HalkaBar · EscMedallion · EVProbeCover, 2026-09-11).
    static func interOlcekli(_ size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        return .custom(interAdi(weight), size: size, relativeTo: style)
    }

    /// Ağırlık → paketteki Inter dosya adı (tek kaynak; `inter()` ve `interOlcekli()` buradan okur).
    private static func interAdi(_ weight: Font.Weight) -> String {
        switch weight {
        case .bold: return "Inter18pt-Bold"
        case .heavy: return "Inter18pt-ExtraBold"
        case .black: return "Inter18pt-Black"
        case .ultraLight: return "Inter18pt-ExtraLight"
        case .light: return "Inter18pt-Light"
        case .thin: return "Inter18pt-Thin"
        case .medium: return "Inter18pt-Medium"
        case .regular: return "Inter18pt-Regular"
        case .semibold: return "Inter18pt-SemiBold"
        default: return "Inter18pt-Regular"
        }
    }

    static func inter(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold:
            return .custom("Inter18pt-Bold", size: size)
        case .heavy:
            return .custom("Inter18pt-ExtraBold", size: size)
        case .black:
            return .custom("Inter18pt-Black", size: size)
        case .ultraLight:
            return .custom("Inter18pt-ExtraLight", size: size)
        case .light:
            return .custom("Inter18pt-Light", size: size)
        case .thin:
            return .custom("Inter18pt-Thin", size: size)
        case .medium:
            return .custom("Inter18pt-Medium", size: size)
        case .regular:
            return .custom("Inter18pt-Regular", size: size)
        case .semibold:
            return .custom("Inter18pt-SemiBold", size: size)
        default:
            return .custom("Inter18pt-Regular", size: size)
        }
    }
}
