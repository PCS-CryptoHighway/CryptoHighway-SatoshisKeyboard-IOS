//
//  View+Shimmer.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.01.2026.
//

import SwiftUI

extension View {
    @ViewBuilder
    func shimmering(
        active: Bool = true,
        duration: Double = 1.5,
        bounce: Bool = false
    ) -> some View {
        if active {
            modifier(
                Shimmer(
                    active: active,
                    duration: duration,
                    bounce: bounce
                )
            )
        } else {
            self
        }
    }
}

fileprivate struct Shimmer: ViewModifier {
    var active: Bool
    var duration: Double
    var bounce: Bool

    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { proxy in
                    let width = proxy.size.width
                    let height = proxy.size.height
                    let maxSide = max(width, height)
                    let offset = maxSide * 2 // Gradient width

                    Rectangle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    .clear,
                                    .white.opacity(0.9),
                                    .clear,
                                    .white.opacity(0.9)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: offset, height: height)
                        .offset(x: -offset + (phase * (width + offset)))
                }
            )
            .mask(content)
            .onAppear {
                withAnimation(
                    .linear(duration: duration)
                        .repeatForever(autoreverses: bounce)
                ) {
                    phase = 1
                }
            }
            // R1 — skeleton hâlâ yüklenirken kullanıcı ekrandan ayrılırsa
            // shimmer döngüsü ekran dışında yaşamaya devam etmesin.
            .onDisappear {
                var t = Transaction()
                t.disablesAnimations = true
                withTransaction(t) { phase = 0 }
            }
    }
}
