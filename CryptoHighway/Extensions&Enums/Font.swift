import SwiftUI

// Apple App Store tipografisi — San Francisco (SF Pro). Kullanıcı direktifi
// (2026-07-20): "tüm yazı karakterlerini harflerden rakamlara kadar orijinal
// Apple App Store'daki gibi yap." Inter (746 çağrı) ve DM Sans (283 çağrı)
// helper'ları tek noktadan sistem fontuna yönlendirildi — call-site'lar
// değişmeden 1029 yüzey SF Pro'ya geçer. SF Pro boyuta göre optik varyantı
// (Display/Text) otomatik seçer; rakamlar SF Pro proportional (App Store dili).
// Not: mono HUD'lar (`.system(design: .monospaced)`) zaten Apple SF Mono —
// RDL kimliğinin parçası, dokunulmaz.
extension Font {
    static func dmSans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }

    static func inter(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }
}
