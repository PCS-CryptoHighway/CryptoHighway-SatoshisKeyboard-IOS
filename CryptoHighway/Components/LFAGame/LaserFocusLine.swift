//
//  LaserFocusLine.swift
//  CryptoHighway
//
//  Laser-Focus-AGAIN — ambient decorative laser line for dark backgrounds
//

import SwiftUI

struct LaserFocusLine: View {
    var pulse: Bool = false

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width

            ZStack {
                // Outer dust shadow — wide soft glow
                Capsule()
                    .fill(Color.white.opacity(0.02))
                    .frame(width: w, height: 40)
                    .blur(radius: 20)
                    .opacity(pulse ? 0.8 : 0.4)

                // Mid glow
                Capsule()
                    .fill(Color.white.opacity(pulse ? 0.06 : 0.03))
                    .frame(width: w * 0.85, height: 12)
                    .blur(radius: 8)

                // Inner shadow
                Rectangle()
                    .fill(Color.white.opacity(pulse ? 0.12 : 0.06))
                    .frame(width: w * 0.9, height: 2)
                    .blur(radius: 2)

                // Core — single molecule line
                Rectangle()
                    .fill(Color.white.opacity(pulse ? 0.35 : 0.18))
                    .frame(width: w, height: 0.5)
                    .shadow(color: .white.opacity(pulse ? 0.3 : 0.1), radius: 3)
            }
            .frame(width: w, height: geo.size.height)
        }
        .frame(height: 40)
        .animation(.easeInOut(duration: 2), value: pulse)
    }
}
