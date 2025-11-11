//
//  TimeMachine.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.11.2025.
//

import SwiftUI

struct TimeMachine: View {
    @State private var currentTime = Date()
    var pageTitle: String = "Time Machine"
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }

    var body: some View {
        VStack {
            PageTitle(
                title: pageTitle,
                colors: [.colorPrimary2, .colorTextDark],
                horizontal: true
            )

            HStack {
                Text("Daily USDT: 348/625")
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)

                Image("ClockClockwise")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(18),
                        height: normalizeWidth(18)
                    )
                    .foregroundStyle(.colorTextDark)

                Text(timeFormatter.string(from: currentTime))
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.top, normalizeHeight(6))

            ZStack {
                Image("cta3")
                    .padding(.top, normalizeHeight(9))

                VStack {
                    Text("SELL")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.colorPrimary2, .colorTextDark],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("P1XUSDT")
                        .font(.dmSans(normalize(8), weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.colorPrimary2, .colorTextDark],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                .padding(.top, normalizeHeight(3))
            }

            Text("Total Shared: 40.000 USDT")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(9))

            HStack(spacing: 0) {
                Text("System P1X:")
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(9))

                Text(" 2.800.000.000 / 2.8B")
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.colorPrimary2, .colorTextDark],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .padding(.top, normalizeHeight(9))
            }
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                currentTime = Date()
            }
        }
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()
        TimeMachine()
    }
}
