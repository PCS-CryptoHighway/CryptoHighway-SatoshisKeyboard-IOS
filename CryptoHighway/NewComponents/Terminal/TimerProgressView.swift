//
//  TimerProgressView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.02.2026.
//

import SwiftUI

struct TimerProgressView: View {
    let triggerDate: Date
    let duration: TimeInterval
    let color: Color
    let lineWidth: CGFloat

    var body: some View {
        TimelineView(.animation) { context in
            let date = context.date
            let secondsElapsed = date.timeIntervalSince(triggerDate)
            let progress = max(0, 1.0 - (secondsElapsed / duration))

            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: lineWidth)

                Circle()
                    .trim(from: 0, to: CGFloat(progress))
                    .stroke(
                        color,
                        style: StrokeStyle(
                            lineWidth: lineWidth,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))
            }
        }
    }
}
