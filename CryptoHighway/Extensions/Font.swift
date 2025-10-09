import SwiftUI

extension Font {
    static func dmSans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold:
            return .custom("DMSans-Bold", size: size)
        case .medium:
            return .custom("DMSans-Medium", size: size)
        case .ultraLight:
                return .custom("DMSans-ExtraLight", size: size)
        case .light:
            return .custom("DMSans-Light", size: size)
        case .regular:
            return .custom("DMSans-Regular", size: size)
        case .semibold:
            return .custom("DMSans-SemiBold", size: size)
        case .thin:
            return .custom("DMSans-Thin", size: size)

        default:
            return .custom("DMSans-Regular", size: size)
        }
    }
}
