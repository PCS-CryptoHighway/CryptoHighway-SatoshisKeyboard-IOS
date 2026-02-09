//
//  ActivityHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
//

import SwiftUI

struct ActivityHeader: View, Equatable {
    @EnvironmentObject var router: MainFlowRouter
    @Environment(\.pageContext) private var activeContext
    @Environment(\.openSidebar) var openSidebar
    @Binding var selectedTab: Int
    @State private var onlineCount: Int = 0
    
    let avatarUrl: String

    var onLineChartTap: () -> Void = {}
    var onCupTap: () -> Void = {}
    var onClockTap: () -> Void = {}

    static func == (lhs: ActivityHeader, rhs: ActivityHeader) -> Bool {
        return lhs.selectedTab == rhs.selectedTab
            && lhs.avatarUrl == rhs.avatarUrl
            && lhs.onlineCount == rhs.onlineCount  // State kontrolü zordur ama internal state olduğu için SwiftUI halleder genelde.
    }

    var body: some View {
        HStack {

            Avatar(
                imageName: avatarUrl,
                frame: 36,
                showBadge: true
            )
            .onTapGesture {
                openSidebar()
            }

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
                withAnimation(.smooth(duration: 0.2)) {
                    selectedTab = (selectedTab == 0 ? 1 : 0)
                }
            }

            Spacer()

            HStack {
                CircularBlurButton(icon: "line_chart", action: onLineChartTap)

                CircularBlurButton(
                    icon: "cup",
                    action: {
                        router.pushLeaderBoard(context: activeContext)
                    }
                )
                .overlay(alignment: .bottom) {
                    Text("\(onlineCount)")
                        .foregroundStyle(.colorBackgroundDark)
                        .font(.inter(normalize(8), weight: .semibold))
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(4))
                        .background {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .foregroundStyle(Color(hex: "20FFEA"))
                        }
                        .fixedSize()
                        .offset(y: normalizeHeight(5))
                }

                CircularBlurButton(
                    icon: "ClockClockwise",
                    isTemplate: true,
                    color: .colorTextDark,
                    action: onClockTap
                )
            }
        }
        .padding(.leading, normalizeWidth(19))
        .padding(.trailing, normalizeWidth(16))
        .onReceive(
            RealTimeCenter.shared.service.onlineCount
                .receive(on: DispatchQueue.main)
        ) { count in
            onlineCount = count
        }
    }

    @ViewBuilder
    private func TabVisual(icon: String, index: Int) -> some View {
        Image(icon)
            .resizable()
            .frame(width: normalizeWidth(18), height: normalizeWidth(18))
            .background {
                if selectedTab == index {
                    Circle()
                        .foregroundStyle(.white.opacity(0.2))
                        .frame(
                            width: normalizeWidth(32),
                            height: normalizeHeight(32)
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
                .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                .padding(normalize(9))
                .background(
                    TransparentBlurView(removeAllFilters: true)
                        .blur(radius: 4, opaque: true)
                        .background(.white.opacity(0.05))
                )
                .clipShape(Circle())
        }
    }
}
