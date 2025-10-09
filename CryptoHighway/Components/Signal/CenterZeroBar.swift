//
//  ArrowInfo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.09.2025.
//
import SwiftUI

enum BarDirection { case left, right }

struct CenterZeroBar: View {
    var width: CGFloat          // ör: normalizeWidth(240)
    var height: CGFloat         // ör: normalizeHeight(8)
    var amount: CGFloat         // 0...1  (ne kadar dolsun)
    var direction: BarDirection // .right veya .left

    var body: some View {
        Canvas { ctx, size in
            let midY = size.height / 2
            let centerX = size.width / 2

            // Fill (her zaman merkezden başlar)
            let clamped = max(0, min(1, amount))
            let w = (size.width / 2) * clamped
            guard w > 0 else { return }

            let fillX = (direction == .right) ? centerX : (centerX - w)
            let fillRect = CGRect(
                x: fillX,
                y: midY - height/2,
                width: w,
                height: height
            )
            let fillPath = RoundedRectangle(cornerRadius: normalize(4)).path(in: fillRect)
            switch direction {
            case .right:
                ctx.fill(
                    fillPath,
                    with: .linearGradient(
                        Gradient(colors: [
                            .colorBackgroundDark,
                            .colorPrimary1.opacity(0.5)
                        ]),
                        startPoint: CGPoint(x: fillRect.minX, y: fillRect.midY),
                        endPoint: CGPoint(x: fillRect.maxX, y: fillRect.midY)
                    )
                )
            case .left:
                ctx.fill(
                    fillPath,
                    with: .linearGradient(
                        Gradient(colors: [
                            .colorError.opacity(0.5),
                            .colorBackgroundDark
                        ]),
                        startPoint: CGPoint(x: fillRect.maxX, y: fillRect.midY),
                        endPoint: CGPoint(x: fillRect.minX, y: fillRect.midY)
                    )
                )
            }
        }
        .frame(width: width, height: height)
        .allowsHitTesting(false)
    }
}

#Preview {
    ZStack{
        Color.colorSurfaceDark
            .ignoresSafeArea()
        CenterZeroBar(
            width: normalizeWidth(180),
            height: normalizeHeight(20),
            amount: 0.75,
            direction: .right
        )
    }

}
