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
        // Perf: 5sn'lik kaba bir geri sayım halkası için 120Hz redraw israf —
        // 30fps yeter; süre dolunca (progress 0) tick tamamen durur.
        TimelineView(.animation(
            minimumInterval: 1.0 / 30.0,
            paused: Date().timeIntervalSince(triggerDate) >= duration
        )) { context in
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
