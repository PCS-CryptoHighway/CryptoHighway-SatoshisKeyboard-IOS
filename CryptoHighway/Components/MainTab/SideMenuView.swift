//
//  SideMenuView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 7.01.2026.
//

import SwiftUI

// MARK: - Main Side Menu View
struct SideMenuView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @Binding var isShowing: Bool
    @Binding var activePage: PageContext
    @Binding var selectedTab: BottomTab
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false

    var body: some View {
        ZStack(alignment: .leading){
            // Background Dimming
            if isShowing {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isShowing = false
                        }
                    }
                    .zIndex(1)
            }

            // Menu Content
            if isShowing {
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {

                        // User Header Profile Section
                        headerSection

                        // Account Section
                        MenuSectionHeader(title: "Account")
                            .padding(.top, normalizeHeight(40))
                        MenuRowButton(
                            icon: "side-wallet",
                            title: "Wallet",
                            action: {
                                handleAction {
                                    router.pushWallet()
                                }
                            }
                        )
                        .padding(.top, normalizeHeight(12))
                        MenuRowButton(
                            icon: "flash-icon",
                            title: "Signals",
                            action: {
                                handleAction(page: .signal, tab: .main) {
                                    router.popToRoot()
                                }
                            }
                        )
                        .padding(.top, normalizeHeight(24))
                        MenuRowButton(
                            icon: "chart-three-line",
                            title: "Activity",
                            action: {
                                handleAction(tab: .activity)
                            }
                        )
                        .padding(.top, normalizeHeight(24))

                        // Train Section
                        MenuSectionHeader(title: "Train")
                            .padding(.top, normalizeHeight(32))
                        MenuRowButton(
                            icon: "swap-vertical",
                            title: "CryptoMarket",
                            action: {
                                handleAction(page: .cryptoMarket, tab: .main) {
                                    router.popToRoot()
                                }
                            }
                        )
                        .padding(.top, normalizeHeight(12))
                        MenuRowButton(
                            icon: "chart-circle",
                            title: "LFA",
                            isLocked: true,
                            action: {
                                //MARK: LFA Açıldığında burası aktif edilecek.
//                                handleAction(page: .lfa) {
//                                    router.popToRoot()
//                                }
                            }
                        )
                        .padding(.top, normalizeHeight(24))

                        // Games Section
                        MenuSectionHeader(title: "Games")
                            .padding(.top, normalizeHeight(32))
                        MenuRowButton(
                            icon: "side-wallet",
                            title: "Terminal",
                            action: {
                                handleAction(page: .terminal, tab: .main) {
                                    router.popToRoot()
                                }
                            }
                        )
                        .padding(.top, normalizeHeight(12))
                        MenuRowButton(
                            icon: "flash-icon",
                            title: "Rift",
                            isLocked: true,
                            action: {}
                        )
                        .padding(.top, normalizeHeight(24))
                        MenuRowButton(
                            icon: "chart-three-line",
                            title: "Fall",
                            isLocked: true,
                            action: {}
                        )
                        .padding(.top, normalizeHeight(24))
                        // Inventory Section
                        MenuSectionHeader(title: "Inventory")
                            .padding(.top, normalizeHeight(32))
                        MenuRowButton(
                            icon: "side-wallet",
                            title: "Items",
                            action: {
                                handleAction {
                                    router.pushInventory()
                                }
                            }
                        )
                        .padding(.top, normalizeHeight(12))
                        MenuRowButton(
                            icon: "flash-icon",
                            title: "NFTs",
                            isLocked: true,
                            action: {}
                        )
                        .padding(.top, normalizeHeight(24))
                        
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .safeAreaInset(edge: .bottom, content: {
                        bottomActionButtons
                    })
                    .frame(width: normalizeWidth(314))
                    .background(Color(hex: "031822"))
                    .offset(x: dragOffset)
                    .simultaneousGesture(
                        DragGesture()
                            .onChanged { value in
                                if value.translation.width < 0 {
                                    dragOffset = value.translation.width
                                    if abs(dragOffset) > 5 {
                                        isDragging = true
                                    }
                                }
                            }
                            .onEnded { value in
                                DispatchQueue.main.asyncAfter(
                                    deadline: .now() + 0.1
                                ) {
                                    isDragging = false
                                }

                                if -dragOffset > 100 {
                                    isShowing = false
                                    dragOffset = 0
                                } else {
                                    withAnimation(.spring) {
                                        dragOffset = 0
                                    }
                                }
                            }
                    )

                    Spacer()
                }
                .transition(.move(edge: .leading))
                .zIndex(2)
            }
        }
        .animation(
            .spring(response: 0.4, dampingFraction: 0.8, blendDuration: 0),
            value: isShowing
        )
    }

    /// Menüyü kapatır ve varsa sayfa değişimi veya router işlemi yapar.
    func handleAction(
        page: PageContext? = nil,
        tab: BottomTab? = nil,
        extraAction: (() -> Void)? = nil
    ) {
        hapticFeedback()
        guard !isDragging else { return }

        if let page = page {
            activePage = page
        }
        if let tab = tab {
            selectedTab = tab
        }
        extraAction?()
        closeMenu()
    }

    /// Sadece menüyü kapatır (Animasyonlu)
    private func closeMenu() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isShowing = false
        }
    }

    // MARK: - Subviews

    private var headerSection: some View {
        HStack {
            Avatar(
                imageName: authVM.user?.avatarUrl ?? "",
                frame: 36,
                showBadge: true
            )
            VStack(alignment: .leading) {
                Text(authVM.user?.username ?? "Unknown")
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(Color(hex: "B9C7C7"))
                Text(authVM.user?.email ?? "email@example.com")
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color(hex: "B9C7C7"))
            }
            Spacer()
            Button {
                handleAction {
                    router.pushProfile(context: activePage)
                }
            } label: {
                Text("Profile")
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(Color.colorPrimary1)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .frame(
                                width: normalizeWidth(66),
                                height: normalizeHeight(26)
                            )
                            .foregroundStyle(Color(hex: "0E7471").opacity(0.5))
                    )
                    .padding(.trailing, normalizeWidth(16))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .onTapGesture {
            handleAction {
                router.pushProfile(context: activePage)
            }
        }
    }

    private var bottomActionButtons: some View {
        HStack(spacing: 0) {
            LargeActionButton(
                icon: "comet",
                title: "Purchase",
                iconColor: Color(hex: "00FFE6"),
                textColor: Color(hex: "00FFE6"),
                backgroundColor: Color(hex: "20FFEA").opacity(0.1),
                paddingEdge: .leading
            ) {
                // Purchase Action
            }

            Spacer()

            LargeActionButton(
                icon: "GearSix",
                title: "Settings",
                iconColor: Color(hex: "B9C7C7"),
                textColor: Color(hex: "B9C7C7"),
                backgroundColor: Color(hex: "000304").opacity(0.26),
                paddingEdge: .trailing
            ) {
                // Settings Action
                handleAction {
                    router.pushSettings()
                }
            }
        }
    }
}

// MARK: - Reusable Components

struct MenuSectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.inter(normalize(11), weight: .medium))
            .foregroundStyle(Color(hex: "6D7E82"))
            .padding(.horizontal, normalizeWidth(16))
    }
}

struct MenuRowButton: View {
    let icon: String
    let title: String
    var isLocked: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: normalizeWidth(13)) {
                Image(icon)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .frame(
                        width: normalizeWidth(20),
                        height: normalizeWidth(20)
                    )

                Text(title)
                    .font(.inter(normalize(20), weight: .semibold))
                    .foregroundStyle(.colorTextDark)

                if isLocked {
                    Text("Coming Soon")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color(hex: "#00FFE6"))
                        .padding(.vertical, normalizeHeight(4))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(Color(hex: "20FFEA").opacity(0.2))
                        )
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .disabled(isLocked)
    }
}

struct LargeActionButton: View {
    let icon: String
    let title: String
    var iconColor: Color? = nil
    var textColor: Color? = nil
    var backgroundColor: Color? = nil
    var gradient: LinearGradient? = nil
    var isStroked: Bool = false
    var paddingEdge: Edge.Set
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                if isStroked {
                    RoundedRectangle(cornerRadius: normalize(10))
                        .stroke(
                            gradient
                                ?? LinearGradient(
                                    colors: [.white],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                            lineWidth: 2
                        )
                        .frame(
                            width: normalizeWidth(136),
                            height: normalizeHeight(43)
                        )
                } else {
                    RoundedRectangle(cornerRadius: normalize(10))
                        .foregroundStyle(
                            gradient != nil
                                ? AnyShapeStyle(gradient!)
                                : AnyShapeStyle(backgroundColor ?? .black)
                        )
                        .frame(
                            width: normalizeWidth(136),
                            height: normalizeHeight(43)
                        )
                }

                HStack {
                    Image(icon)
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(
                            isStroked && gradient != nil
                                ? AnyShapeStyle(gradient!)
                                : AnyShapeStyle(iconColor ?? .white)
                        )

                    Text(LocalizedStringKey(title))
                        .font(.inter(normalize(15), weight: .semibold))
                        .foregroundStyle(
                            isStroked && gradient != nil
                                ? AnyShapeStyle(gradient!)
                                : AnyShapeStyle(textColor ?? .white)
                        )
                }
            }
        }
        .padding(paddingEdge, normalizeWidth(16))
    }
}

// MARK: - Preview
#Preview {
    @Previewable @State var isShowing: Bool = true
    @Previewable @State var activePage: PageContext = .terminal
    @Previewable @State var selectedTab: BottomTab = .main
    SideMenuView(
        isShowing: $isShowing,
        activePage: $activePage,
        selectedTab: $selectedTab
    )
    .environmentObject(AuthViewModel())
    .environmentObject(UserViewModel())
}
