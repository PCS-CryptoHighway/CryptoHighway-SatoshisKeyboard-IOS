//
//  AuthGuardLine.swift
//  CryptoHighway
//
//  VİTRİN — GİRİŞ ZİNCİRİ (THE THRESHOLD) · T2
//

import SwiftUI

/// Auth ağacının guard dili. Toast host'u YOKTUR (MainTabView'de kalır) —
/// bu yüzden gramer aynı (`NewTerminalViewModel` guard-toast'u: amber `FFB86C`
/// = yol gösterme, `colorError` = arıza), taşıyıcı satır-içi. Kutlama dili
/// DEĞİL (o RealizePop); bu yalnız "sessiz no-op yasak" dilidir.
///
/// View SAF tutulur — haptic çağıran tarafta ateşlenir (render döngüsünde
/// haptic yasak).
struct AuthGuardLine: View {
    enum Kind {
        case guidance   // yol gösterme — azar değil (amber)
        case fault      // arıza / reddedilen giriş (error)

        var color: Color {
            switch self {
            case .guidance: return Color(hex: "FFB86C")
            case .fault:    return Color.colorError
            }
        }
        var icon: String {
            switch self {
            case .guidance: return "scalemass.fill"
            case .fault:    return "exclamationmark.triangle.fill"
            }
        }
    }

    let kind: Kind
    let text: String

    init(_ kind: Kind, _ text: String) { self.kind = kind; self.text = text }

    var body: some View {
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            Image(systemName: kind.icon)
                .font(.system(size: normalize(11)))
            Text(LocalizedStringKey(text))
                .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                .tracking(0.5)
                // 2 satıra sarılan hata kırpılmaz.
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(kind.color)
        .frame(maxWidth: .infinity, alignment: .leading)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
}
