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
    
    static func inter(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold:
            return .custom("Inter18pt-Bold", size: size)
        case .heavy:
            return .custom("Inter18pt-ExtraBold", size: size)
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
