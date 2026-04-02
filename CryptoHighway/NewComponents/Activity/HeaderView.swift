//
//  ActivityHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
//

import SwiftUI

struct HeaderView: View, Equatable {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @Environment(\.pageContext) private var activeContext
    @Environment(\.openSidebar) var openSidebar
    @Binding var selectedTab: Int

    let avatarUrl: String
    var isHidden: Bool = false
    var showHistory: Bool = true
    var onLineChartTap: () -> Void = {}
    var onCupTap: () -> Void = {}
    var onClockTap: () -> Void = {}

    static func == (lhs: HeaderView, rhs: HeaderView) -> Bool {
        return lhs.selectedTab == rhs.selectedTab
            && lhs.avatarUrl == rhs.avatarUrl
    }

    var body: some View {
        HStack {

            Avatar(
                imageName: avatarUrl,
                frame: 36,
                showBadge: true
            )
            .onTapGesture {
                hapticFeedback()
                openSidebar()
            }

            if !isHidden {
                HStack {
                    TabVisual(icon: "inbox", index: 0)
                    TabVisual(icon: "bank_card", index: 1)
                }
                .padding(.vertical, normalizeHeight(9))
                .padding(.horizontal, normalizeWidth(9))
                .background {
                    Capsule()
                        .fill(.clear)
                        .background(
                            TransparentBlurView(removeAllFilters: true)
                                .blur(radius: 4, opaque: true)
                                .background(.white.opacity(0.05))
                        )
                        .clipShape(Capsule())
                }
                .onTapGesture {
                    hapticFeedback()
                    withAnimation(.smooth(duration: 0.2)) {
                        selectedTab = (selectedTab == 0 ? 1 : 0)
                    }
                }
            }

            Spacer()

            HStack {
                if showHistory {
                    CircularBlurButton(
                        icon: "ClockClockwise",
                        isTemplate: true,
                        color: .colorTextDark,
                        action: {
                            hapticFeedback()
                            router.pushHistoryView()
                            onClockTap()
                        }
                    )
                }

                CircularBlurButton(
                    icon: "line_chart",
                    action: {
                        hapticFeedback()
                        onLineChartTap()
                    }
                )

                CircularBlurButton(
                    icon: "cup",
                    action: {
                        hapticFeedback()
                        router.pushLeaderBoard(context: activeContext)
                    }
                )
                .overlay(alignment: .bottom) {
                    Text("\(realTimeVM.onlineCount)")
                        .foregroundStyle(.colorBackgroundDark)
                        .font(.inter(8, weight: .semibold))
                        .padding(.vertical, 2)
                        .padding(.horizontal, 4)
                        .background {
                            RoundedRectangle(cornerRadius: 16)
                                .foregroundStyle(.brand)
                        }
                        .fixedSize()
                        .offset(y: 5)
                }
            }
        }
        .padding(.leading, 19)
        .padding(.trailing, 16)
    }

    @ViewBuilder
    private func TabVisual(icon: String, index: Int) -> some View {
        Image(icon)
            .resizable()
            .frame(width: 18, height: 18)
            .background {
                if selectedTab == index {
                    Circle()
                        .foregroundStyle(.white.opacity(0.2))
                        .frame(
                            width: 32,
                            height: 32
                        )
                        .transition(.opacity)
                }
            }
    }

    @ViewBuilder
    private func CircularBlurButton(
        icon: String,
        isTemplate: Bool = false,
        color: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(icon)
                .resizable()
                .renderingMode(isTemplate ? .template : .original)
                .foregroundStyle(color ?? .white)
                .frame(width: 20, height: 20)
                .frame(width: 36, height: 36)
                .background(
                    TransparentBlurView(removeAllFilters: true)
                        .blur(radius: 4, opaque: true)
                        .background(.white.opacity(0.05))
                        .clipShape(Circle())
                )
                .clipShape(Circle())
        }
    }
}
