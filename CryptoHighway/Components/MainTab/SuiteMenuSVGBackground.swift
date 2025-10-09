//
//  SuiteMenuSVGBackground.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct SuiteMenuSVGBackground: Shape {
    var depthFactor: CGFloat = 1.0
    func path(in rect: CGRect) -> Path {
        // Orijinal SVG boyutları: width=253, height=107
        let w: CGFloat = 253
        let h: CGFloat = 107

        func sx(_ x: CGFloat) -> CGFloat { rect.minX + (x / w) * rect.width }
        func sy(_ y: CGFloat) -> CGFloat { rect.minY + (y / h) * rect.height }

        // Derinliği kontrol etmek için alt bölümdeki y değerlerini harmanlayacağız.
        // SVG'de alt kenar y=107. Dip yapan noktalar: (126,80.4912) ve simetriği.
        // 80.4912 ↔ 107 arasındaki farkı depthFactor ile harmanlıyoruz.
        func interpolateDepth(_ y: CGFloat) -> CGFloat {
            let baseY: CGFloat = 107
            let clamped = max(0, min(1, depthFactor))
            return baseY - (baseY - y) * clamped
        }

        var p = Path()

        // M253 95
        p.move(to: CGPoint(x: sx(253), y: sy(95)))

        // C253 101.627 247.627 107 241 107
        p.addCurve(
            to: CGPoint(x: sx(241), y: sy(107)),
            control1: CGPoint(x: sx(253), y: sy(101.627)),
            control2: CGPoint(x: sx(247.627), y: sy(107))
        )

        // H183
        p.addLine(to: CGPoint(x: sx(183), y: sy(107)))

        // C146 107 160.115 80.4912 126 80.4912
        p.addCurve(
            to: CGPoint(x: sx(126), y: sy(interpolateDepth(80.4912))),
            control1: CGPoint(x: sx(146), y: sy(107)),
            control2: CGPoint(x: sx(160.115), y: sy(interpolateDepth(80.4912)))
        )

        // C91.885 80.4912 105.999 107 66.5 107
        p.addCurve(
            to: CGPoint(x: sx(66.5), y: sy(107)),
            control1: CGPoint(x: sx(91.885), y: sy(interpolateDepth(80.4912))),
            control2: CGPoint(x: sx(105.999), y: sy(107))
        )

        // H12
        p.addLine(to: CGPoint(x: sx(12), y: sy(107)))

        // C5.37258 107 0 101.627 0 95
        p.addCurve(
            to: CGPoint(x: sx(0), y: sy(95)),
            control1: CGPoint(x: sx(5.37258), y: sy(107)),
            control2: CGPoint(x: sx(0), y: sy(101.627))
        )

        // V12
        p.addLine(to: CGPoint(x: sx(0), y: sy(12)))

        // C0 5.37258 5.37258 0 12 0
        p.addCurve(
            to: CGPoint(x: sx(12), y: sy(0)),
            control1: CGPoint(x: sx(0), y: sy(0)),
            control2: CGPoint(x: sx(5.37258), y: sy(0))
        )

        // H241
        p.addLine(to: CGPoint(x: sx(241), y: sy(0)))

        // C247.627 0 253 5.37258 253 12
        p.addCurve(
            to: CGPoint(x: sx(253), y: sy(12)),
            control1: CGPoint(x: sx(247.627), y: sy(0)),
            control2: CGPoint(x: sx(253), y: sy(5.37258))
        )

        // V95
        p.addLine(to: CGPoint(x: sx(253), y: sy(95)))

        p.closeSubpath()

        return p
    }
}
