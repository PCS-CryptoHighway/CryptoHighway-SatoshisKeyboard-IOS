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

    // Plan §16 — "Dönüştür, silme" prensibi.
    // Crypto (§16.2), Item-Terminal (§16.5), Fun-Games (v1.1+) launch'ta
    // tıklanmaz AMA kullanıcı modülleri GÖRÜR — locked state ("Coming
    // Soon" badge). Silme/gizleme yok. Showcase, plan'daki post-launch
    // dönüşüm yol haritasını user'a transparan iletmek için.
    // Bu modüller post-launch transformation hazır olduğunda isLocked=false
    // ile activate edilir.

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
                            // 2026-05-02 — Kullanıcı direktifi: kategori
                            // tıklayınca alt itemler açılır (accordion).
                            // İsimler aynen korunur, minimalist görsel akış.
                            // Default: hepsi collapsed → tek bakışta tüm
                            // kategoriler görünür, kalabalık yok.
                            VStack(alignment: .leading, spacing: 0) {
                                CollapsibleMenuSection(title: "Activity-Hub") {
                                    MenuRowButton(icon: "Logo", title: "Activity") {
                                        handleAction { router.pushActivity() }
                                    }
                                }

                                CollapsibleMenuSection(title: "Account-Management") {
                                    MenuRowButton(icon: "ClockClockwise", title: "History") {
                                        handleAction { router.pushHistoryView() }
                                    }
                                    MenuRowButton(icon: "side-wallet", title: "Inventory") {
                                        handleAction { router.pushInventory() }
                                    }
                                    MenuRowButton(icon: "cup", title: "Leaderboards") {
                                        handleAction { router.pushLeaderBoard(context: .lfa) }
                                    }
                                    MenuRowButton(icon: "flash-icon", title: "Notifications") {
                                        handleAction { router.pushNotificationsScreen() }
                                    }
                                    MenuRowButton(icon: "side-wallet", title: "Wallet") {
                                        handleAction { router.pushWallet() }
                                    }
                                }

                                CollapsibleMenuSection(title: "Try-Train") {
                                    MenuRowButton(icon: "chart-circle", title: "Laser Focus Again") {
                                        handleAction { router.pushLFA() }
                                    }
                                    MenuRowButton(icon: "side-wallet", title: "LFA Equipment") {
                                        handleAction { router.pushLFACoreSettings() }
                                    }
                                    MenuRowButton(icon: "flash-icon", title: "LFA Laser") {
                                        handleAction { router.pushLFALaser() }
                                    }
                                    MenuRowButton(icon: "flash-icon", title: "LFA Hub") {
                                        handleAction { router.pushStreakHub() }
                                    }
                                    MenuRowButton(icon: "swap-vertical", title: "Crypto") {
                                        handleAction {
                                            router.selectedBottomTab = .pro
                                            router.activeTab = .pro
                                        }
                                    }
                                }

                                CollapsibleMenuSection(title: "Trade-Forge") {
                                    MenuRowButton(icon: "flash-icon", title: "Quantum-Forge") {
                                        handleAction { router.pushQuantumForge() }
                                    }
                                    MenuRowButton(icon: "side-wallet", title: "Item-Terminal") {
                                        handleAction { router.navigateToTerminal(.item) }
                                    }
                                }

                                CollapsibleMenuSection(title: "Fun-Games") {
                                    MenuRowButton(icon: "chart-three-line", title: "Merge-Fall", isLocked: true) {}
                                    MenuRowButton(icon: "flash-icon", title: "Mine-Rift", isLocked: true) {}
                                    MenuRowButton(icon: "chart-circle", title: "Fight-Arena", isLocked: true) {}
                                }

                                CollapsibleMenuSection(title: "Daily") {
                                    MenuRowButton(icon: "flash-icon", title: "Daily-Challenge") {
                                        handleAction { router.pushDailyChallenge() }
                                    }
                                    MenuRowButton(icon: "cup", title: "Achievements") {
                                        handleAction { router.pushAchievements() }
                                    }
                                }

                                CollapsibleMenuSection(title: "Marketplace") {
                                    MenuRowButton(icon: "cup", title: "Gold-Auction", isLocked: true) {}
                                }

                                CollapsibleMenuSection(title: "Help") {
                                    MenuRowButton(icon: "Logo", title: "Tutorials") {
                                        handleAction { router.pushTutorials() }
                                    }
                                }
                            }
                            .padding(.top, normalizeHeight(12))
                        }

                        
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    .safeAreaInset(edge: .bottom, content: {
                        bottomActionButtons
                    })
                    .frame(width: normalizeWidth(314))
                    // 2026-05-02 — App'in geri kalanıyla görsel dil
                    // tutarlılığı: LFALaser bgDeep gradient (Activity, LFA
                    // Hub, Quantum Forge, Equipment slotları aynı palette).
                    // Sağ kenarda ince accent çizgisi sayfayı arkadaki
                    // overlay'den ayırır — minimalist depth cue.
                    .background(
                        LinearGradient(
                            colors: [Color(hex: "0A1128"), Color(hex: "1A2345")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(alignment: .trailing) {
                        Rectangle()
                            .fill(Color(hex: "2DD4A8").opacity(0.18))
                            .frame(width: 0.5)
                            .ignoresSafeArea()
                    }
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

/// 2026-05-02 — Side-Navigator collapsible kategori (accordion).
/// LFALaser görsel diliyle tutarlı: kapanıkken muted, açıkken cyan accent
/// title + chevron + sol-kenar 1pt accent çizgisi (visual hierarchy).
/// Default: collapsed. Minimalist = nefesli ve okunaklı, küçük değil.
struct CollapsibleMenuSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @State private var isExpanded: Bool = false

    private let accent = Color(hex: "2DD4A8")
    private let mutedTitle = Color(hex: "6D7E82")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                hapticFeedback()
                withAnimation(.easeInOut(duration: 0.25)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Text(title)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(isExpanded ? accent : mutedTitle)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(11), weight: .semibold))
                        .foregroundStyle(isExpanded ? accent : mutedTitle)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))
                .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())

            if isExpanded {
                HStack(spacing: 0) {
                    Rectangle()
                        .fill(accent.opacity(0.25))
                        .frame(width: 1)
                        .padding(.leading, normalizeWidth(16))

                    VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                        content
                    }
                    .padding(.leading, normalizeWidth(8))
                }
                .padding(.top, normalizeHeight(4))
                .padding(.bottom, normalizeHeight(16))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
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
        // Plan §52 — Side-Navigator menu row tactile feedback. 9+ menu
        // entry tek tactile language; user "Side-Navigator açtım, tap'liyorum"
        // her seferinde aynı feel. iPhone Air 120fps GPU-only.
        .buttonStyle(LFAPressStyle())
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
        // Plan §52 — Side-Navigator large action button tactile feedback.
        .buttonStyle(LFAPressStyle())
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
