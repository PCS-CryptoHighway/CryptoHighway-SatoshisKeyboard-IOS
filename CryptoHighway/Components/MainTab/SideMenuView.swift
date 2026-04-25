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
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false

    // LFA-only launch: Crypto (Pro tab), Item-Terminal (redundant with
    // Main-Navigator Terminal tab), and Fun-Games (post-launch v1.1+) stay
    // hidden behind showExtraModules. Streak (Main-Navigator tab) and
    // Quantum-Forge (launch-blocking forge UI per plan §35) are LIVE
    // experiences and exposed unconditionally below.
    // Post-launch re-enable için showExtraModules=true.
    private let showExtraModules = false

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

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 0) {
                                // Activity-Hub — Side-Navigator'ın en tepesi.
                                // Main-Navigator'dan çıkarıldı (3 tab: Streak/LFA/Terminal),
                                // Activity buradan push ediliyor.
                                MenuSectionHeader(title: "Activity-Hub")
                                    .padding(.top, normalizeHeight(20))
                                MenuRowButton(icon: "Logo", title: "Activity") {
                                    handleAction { router.pushActivity() }
                                }
                                .padding(.top, normalizeHeight(8))

                                // Account-Management
                                MenuSectionHeader(title: "Account-Management")
                                    .padding(.top, normalizeHeight(20))
                                MenuRowButton(icon: "ClockClockwise", title: "History") {
                                    handleAction { router.pushHistoryView() }
                                }
                                .padding(.top, normalizeHeight(8))
                                MenuRowButton(icon: "side-wallet", title: "Inventory") {
                                    handleAction { router.pushInventory() }
                                }
                                .padding(.top, normalizeHeight(14))
                                MenuRowButton(icon: "cup", title: "Leaderboards") {
                                    // LFA-only launch: default `.terminal` context'te
                                    // module = .market'a düşüyor — trading-pair leaderboard
                                    // post-launch §16. `.lfa` context'i seç → LeaderBoard
                                    // default modülü Laser Focus Again leaderboard'u.
                                    handleAction { router.pushLeaderBoard(context: .lfa) }
                                }
                                .padding(.top, normalizeHeight(14))
                                MenuRowButton(icon: "flash-icon", title: "Notifications") {
                                    handleAction { router.pushNotificationsScreen() }
                                }
                                .padding(.top, normalizeHeight(14))
                                MenuRowButton(icon: "side-wallet", title: "Wallet") {
                                    handleAction { router.pushWallet() }
                                }
                                .padding(.top, normalizeHeight(14))

                                // Try-Train
                                MenuSectionHeader(title: "Try-Train")
                                    .padding(.top, normalizeHeight(20))
                                MenuRowButton(icon: "chart-circle", title: "Laser Focus Again") {
                                    handleAction { router.pushLFACoreSettings() }
                                }
                                .padding(.top, normalizeHeight(8))
                                // Streak — Main-Navigator'daki BottomTab.streak'e quick-jump.
                                // Eski path navigateToTerminal(.signal) Signal-in-Terminal flow'u
                                // (post-launch §16.3). Düzeltildi: Streak artık dedicated tab.
                                MenuRowButton(icon: "flash-icon", title: "Streak") {
                                    handleAction {
                                        router.selectedBottomTab = .streak
                                        router.activeTab = .streak
                                    }
                                }
                                .padding(.top, normalizeHeight(14))

                                if showExtraModules {
                                    MenuRowButton(icon: "swap-vertical", title: "Crypto") {
                                        handleAction {
                                            router.selectedBottomTab = .pro
                                            router.activeTab = .pro
                                        }
                                    }
                                    .padding(.top, normalizeHeight(14))
                                }

                                // Trade-Forge — Quantum-Forge launch feature (plan §26 + §35).
                                // Item-Terminal redundant with Main-Navigator Terminal tab; gated.
                                MenuSectionHeader(title: "Trade-Forge")
                                    .padding(.top, normalizeHeight(20))
                                MenuRowButton(icon: "flash-icon", title: "Quantum-Forge") {
                                    handleAction { router.pushQuantumForge() }
                                }
                                .padding(.top, normalizeHeight(8))

                                if showExtraModules {
                                    MenuRowButton(icon: "side-wallet", title: "Item-Terminal") {
                                        handleAction {
                                            router.selectedBottomTab = .main
                                            router.activeTab = .main
                                            router.selectedTerminalTab = .item
                                        }
                                    }
                                    .padding(.top, normalizeHeight(14))

                                    // Fun-Games
                                    MenuSectionHeader(title: "Fun-Games")
                                        .padding(.top, normalizeHeight(20))
                                    MenuRowButton(icon: "chart-three-line", title: "Merge-Fall", isLocked: true) {}
                                    .padding(.top, normalizeHeight(8))
                                    MenuRowButton(icon: "flash-icon", title: "Mine-Rift", isLocked: true) {}
                                    .padding(.top, normalizeHeight(14))
                                    MenuRowButton(icon: "chart-circle", title: "Fight-Arena", isLocked: true) {}
                                    .padding(.top, normalizeHeight(14))
                                }
                            }
                        }

                        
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

    /// Menüyü kapatır ve varsa router işlemi yapar.
    func handleAction(extraAction: (() -> Void)? = nil) {
        hapticFeedback()
        guard !isDragging else { return }
        closeMenu()
        if let extraAction = extraAction {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3){
                extraAction()
            }
        }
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
                    router.pushProfile(context: .terminal)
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
                router.pushProfile(context: .terminal)
            }
        }
    }

    private var bottomActionButtons: some View {
        HStack(spacing: 0) {
            LargeActionButton(
                icon: "comet",
                title: "Purchase",
                iconColor: .brandTunes500,
                textColor: .brandTunes500,
                backgroundColor: .brand.opacity(0.1),
                paddingEdge: .leading
            ) {
                handleAction {
                    router.pushPurchase()
                }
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
            HStack(spacing: normalizeWidth(10)) {
                Image(icon)
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(.colorTextDark.opacity(isLocked ? 0.15 : 0.4))
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )

                Text(title)
                    .font(.inter(normalize(15), weight: .semibold))
                    .foregroundStyle(.colorTextDark.opacity(isLocked ? 0.25 : 0.9))

                if isLocked {
                    Text("Soon")
                        .font(.inter(normalize(9), weight: .medium))
                        .foregroundStyle(.brandTunes500.opacity(0.7))
                        .padding(.vertical, normalizeHeight(3))
                        .padding(.horizontal, normalizeWidth(6))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(6))
                                .foregroundStyle(.brand.opacity(0.15))
                        )
                }

                Spacer()
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(20))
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
    SideMenuView(isShowing: $isShowing)
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(MainFlowRouter())
}
