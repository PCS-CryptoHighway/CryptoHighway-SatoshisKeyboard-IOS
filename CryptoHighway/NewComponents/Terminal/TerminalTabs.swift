//
//  TerminalTabs.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

enum TerminalTab: String, CaseIterable {
    case merchants = "Merchants"
    case time = "Time"
    case camel = "Camel"
}

struct TerminalTabs: View {
    @EnvironmentObject var router: MainFlowRouter
    @State private var selectedTab: TerminalTab = .merchants
    var body: some View {
        HStack(spacing: 0) {

            // MARK: - Merchants Button
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .merchants
                }
            } label: {
                Text("Merchants")
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(
                        textGradient(isSelected: selectedTab == .merchants)
                    )
                    .modifier(
                        TerminalTabBackground(
                            isSelected: selectedTab == .merchants
                        )
                    )
            }

            // MARK: - Time Button
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    selectedTab = .time
                }
            } label: {
                HStack(spacing: normalizeWidth(4)) {
                    Image("LockKey")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hex: "32D77E"), Color(hex: "0E7471"),
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: normalizeWidth(10),
                            height: normalizeWidth(10)
                        )

                    Text("Time")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(
                            textGradient(isSelected: selectedTab == .time)
                        )
                }
                .modifier(
                    TerminalTabBackground(isSelected: selectedTab == .time)
                )
            }

            // MARK: - Camel Button
            Button {
//                withAnimation(.easeInOut(duration: 0.2)) {
//                    selectedTab = .camel
//                }
                router.pushOldTerminal()
            } label: {
                Text("Camel")
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(
                        textGradient(isSelected: selectedTab == .camel)
                    )
                    .modifier(
                        TerminalTabBackground(isSelected: selectedTab == .camel)
                    )
            }
        }
        .padding(.vertical, normalizeHeight(2.5))
        .padding(.horizontal, normalizeWidth(3.5))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .stroke(
                    Color(hex: "FFFFFF").opacity(0.05),
                    style: StrokeStyle(lineWidth: 0.5)
                )
                .fill(Color(hex: "020E14"))
        )
    }

    func textGradient(isSelected: Bool) -> LinearGradient {
        if isSelected {
            return LinearGradient(
                colors: [Color(hex: "0E7471"), Color(hex: "FFFFFF")],
                startPoint: .leading,
                endPoint: .trailing
            )
        } else {
            return LinearGradient(
                colors: [Color(hex: "6D7E82"), Color(hex: "6D7E82")],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
}

#Preview {
    TerminalTabs()
}

struct TerminalTabBackground: ViewModifier {
    var isSelected: Bool

    func body(content: Content) -> some View {
        content
            .padding(.vertical, normalizeHeight(7.5))
            .frame(maxWidth: .infinity)
            .background(
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .stroke(
                                Color(hex: "32D77E").opacity(0.05),
                                style: .init(lineWidth: 0.5)
                            )
                            .fill(Color(hex: "031822"))
                    } else {
                        Color.clear
                    }
                }
            )
    }
}
