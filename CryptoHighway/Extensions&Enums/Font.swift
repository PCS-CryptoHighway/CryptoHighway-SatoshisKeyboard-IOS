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
