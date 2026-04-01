//
//  Wallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI
import Combine

struct Wallet: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel

    @State private var isBarbellOn: Bool = false
    @State private var showBarbellConfirm: Bool = false
    @State private var isProgrammaticChange: Bool = false
    @State private var showItems: Bool = false
    @State private var showRealizeSheet: Bool = false
    @State private var showBarbellInfo: Bool = false

    /// Set toggle value programmatically without triggering API calls.
    private func syncBarbell(_ value: Bool) {
        guard isBarbellOn != value else { return }
        isProgrammaticChange = true
        isBarbellOn = value
    }

    // MARK: - Computed Values

    private var totalBalance: Double {
        userVM.wallet?.totalBalanceDouble ?? 0
    }

    /// Terminal (Signal) pool — uses distribution-based allocation
    private var terminalBalance: Double {
        userVM.wallet?.signalPoolAllocation ?? totalBalance
    }

    /// Crypto (Market) pool — uses distribution-based allocation
    private var cryptoBalance: Double {
        userVM.wallet?.marketPoolAllocation ?? 0
    }

    /// Total item quantity across all user items
    private var totalItemCount: Int {
        userVM.userItems.reduce(0) { $0 + $1.quantity }
    }

    /// User items sorted by quantity descending
    private var sortedItems: [UserItem] {
        userVM.userItems.sorted { $0.quantity > $1.quantity }
    }

    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    // Header
                    Header(pageName: "Wallet") {
                        router.pop()
                    }

                    // Hero Balance Card
                    heroBalanceCard
                        .padding(.horizontal, normalizeWidth(16))

                    // Barbell Strategy Toggle
                    barbellStrategyCard
                        .padding(.horizontal, normalizeWidth(16))

                    // Category Cards
                    categoryCard(
                        title: "ActivityTerminal",
                        balance: totalBalance,
                        subtitle: "ReaderSignals + CryptoMarket + Item"
                    )
                    .padding(.horizontal, normalizeWidth(16))

                    categoryCard(
                        title: "ReaderSignals",
                        balance: terminalBalance,
                        subtitle: isBarbellOn ? "90%" : "100%"
                    )
                    .padding(.horizontal, normalizeWidth(16))

                    // Crypto Card — tappable realize sheet
                    cryptoMarketCard
                        .padding(.horizontal, normalizeWidth(16))

                    // Item Card
                    itemCategoryCard
                        .padding(.horizontal, normalizeWidth(16))

                    Spacer()
                        .frame(height: normalizeHeight(32))
                }
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            syncBarbell(userVM.wallet?.isBarbellActive ?? false)
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: nil,
                forceRefresh: false
            )
        }
        .onChange(of: userVM.wallet?.strategyMode) { _, newValue in
            syncBarbell(newValue == "BARBELL")
        }
        .refreshable {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: nil,
                forceRefresh: true
            )
        }
        .alert(
            "Barbell Strategy",
            isPresented: $showBarbellConfirm
        ) {
            Button("Cancel", role: .cancel) {
                syncBarbell(true)
            }
            Button("Continue", role: .destructive) {
                userVM.updateStrategyMode("SIGNAL_FOLLOW") {
                    // success - toggle stays OFF
                } onFailure: {
                    syncBarbell(true)
                }
            }
        } message: {
            Text("Barbell Strategy'yi kapatmak açık market pozisyonlarınızı otomatik kapatacaktır. Devam etmek istiyor musunuz?")
        }
        .sheet(isPresented: $showBarbellInfo) {
            barbellInfoSheet
        }
        .sheet(isPresented: $showRealizeSheet) {
            cryptoMarketRealizeSheet
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.colorTabBar)
        }
    }

    // MARK: - Barbell Info Sheet

    private var barbellInfoSheet: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: normalizeHeight(20)) {

                // Header
                HStack {
                    Spacer()
                    VStack(spacing: normalizeHeight(8)) {
                        Image(systemName: "scalemass.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(Color(hex: "2DD4A8"))

                        Text("Barbell Strategy")
                            .font(.inter(normalize(22), weight: .bold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                }
                .padding(.top, normalizeHeight(8))

                // What is it?
                infoSection(
                    icon: "questionmark.circle.fill",
                    title: "What is Barbell Strategy?",
                    body: "The Barbell Strategy is an investment approach popularized by Nassim Nicholas Taleb. The idea is simple: put most of your capital into extremely safe, low-risk assets, and allocate a small portion to high-risk, high-reward bets. You avoid the \"middle ground\" entirely — no mediocre, moderate-risk investments."
                )

                // Why in CryptoHighway?
                infoSection(
                    icon: "lightbulb.fill",
                    title: "Why Does CryptoHighway Use It?",
                    body: "CryptoHighway is designed to teach you real-world financial strategy through practice. The Barbell Strategy teaches you one of the most important lessons in finance: risk management. Instead of gambling everything on one bet, you learn to protect your capital while still having skin in the game for big opportunities."
                )

                // How it works
                infoSection(
                    icon: "gearshape.2.fill",
                    title: "How Does It Work?",
                    body: "When Barbell Strategy is ON, you can open manual trading positions in the Crypto Market — but with a 10% risk cap. This means you can never risk more than 10% of your total balance on manual trades. The remaining 90% stays protected through signal-based and automated strategies.\n\nWhen it's OFF, manual trading is disabled entirely. Your portfolio follows signals only, and any open market positions are automatically closed."
                )

                // What it teaches
                infoSection(
                    icon: "graduationcap.fill",
                    title: "What Will You Learn?",
                    body: "• Discipline — You can't over-trade or over-leverage.\n• Risk Management — Every position you open forces you to think about capital allocation.\n• Asymmetric Thinking — Small bets with huge upside, while your core stays safe.\n• Portfolio Strategy — You learn to balance safety and opportunity, just like professional fund managers."
                )

                // Real world
                infoSection(
                    icon: "globe.americas.fill",
                    title: "Real-World Application",
                    body: "This isn't just a game mechanic. The Barbell Strategy is used by hedge funds, venture capitalists, and sophisticated investors worldwide. By practicing it here, you build intuition that applies to real crypto trading, stock markets, and even life decisions — always protect the downside, then swing for the fences with what you can afford to lose."
                )

                Spacer()
                    .frame(height: normalizeHeight(32))
            }
            .padding(.horizontal, normalizeWidth(20))
        }
        .background(Color.colorTabBar)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.colorTabBar)
    }

    private func infoSection(icon: String, title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: icon)
                    .font(.system(size: normalize(16)))
                    .foregroundStyle(Color(hex: "2DD4A8"))

                Text(title)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.white)
            }

            Text(body)
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(.white.opacity(0.75))
                .lineSpacing(4)
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.white.opacity(0.05))
        )
    }

    // MARK: - Hero Balance Card

    private var heroBalanceCard: some View {
        ZStack(alignment: .bottom) {
            // Aurora background
            RoundedRectangle(cornerRadius: normalize(20))
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: "0A2A1F"),
                            Color(hex: "0D3B2E"),
                            Color(hex: "061A12")
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(20))
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color(hex: "2DD4A8").opacity(0.4),
                                    Color(hex: "1A8870").opacity(0.2),
                                    Color(hex: "2DD4A8").opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )

            // Aurora glow effect
            Circle()
                .fill(Color(hex: "2DD4A8").opacity(0.08))
                .frame(width: normalizeWidth(200), height: normalizeWidth(200))
                .blur(radius: 60)
                .offset(y: -normalizeHeight(30))

            VStack(spacing: 0) {
                // Cat placeholder
                Image(systemName: "cat.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(height: normalizeHeight(80))
                    .foregroundStyle(Color(hex: "2DD4A8").opacity(0.6))
                    .padding(.top, normalizeHeight(20))

                Spacer()

                // Balance
                Text("$\(formattedPrice(totalBalance))")
                    .font(.inter(normalize(32), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.bottom, normalizeHeight(4))

                // Change
                Text("+$2.18  +%2.53")
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color(hex: "2DD4A8"))
                    .padding(.bottom, normalizeHeight(20))
            }
        }
        .frame(height: normalizeHeight(220))
    }

    // MARK: - Barbell Strategy Card

    private var barbellStrategyCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text("Barbell Strategy")
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Image(systemName: "star.fill")
                        .font(.system(size: normalize(12)))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                }

                Text(isBarbellOn ? "Aktif" : "Pasif")
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color(hex: "2DD4A8"))
            }

            Spacer()

            Button {
                showBarbellInfo = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: normalize(20)))
                    .foregroundStyle(Color(hex: "2DD4A8").opacity(0.7))
            }
            .padding(.trailing, normalizeWidth(8))

            if userVM.isTogglingStrategy {
                ProgressView()
                    .tint(Color(hex: "2DD4A8"))
            } else {
                Toggle("", isOn: $isBarbellOn)
                    .toggleStyle(SwitchToggleStyle(tint: Color(hex: "2DD4A8")))
                    .labelsHidden()
                    .onChange(of: isBarbellOn) { oldValue, newValue in
                        guard oldValue != newValue else { return }
                        if isProgrammaticChange {
                            isProgrammaticChange = false
                            return
                        }
                        // User tapped the toggle
                        if !newValue {
                            showBarbellConfirm = true
                        } else {
                            userVM.updateStrategyMode("BARBELL") {
                                // success - toggle stays ON
                            } onFailure: {
                                syncBarbell(false)
                            }
                        }
                    }
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color(hex: "0C1E27"))
        )
    }

    // MARK: - Category Card

    private func categoryCard(
        title: String,
        balance: Double,
        subtitle: String
    ) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(Color(hex: "2DD4A8"))
                    .frame(width: normalize(8), height: normalize(8))

                Text(title)
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.7))

                Text(subtitle)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color(hex: "2DD4A8").opacity(0.6))
            }

            Text("\(formattedPrice(balance))$")
                .font(.inter(normalize(28), weight: .bold))
                .foregroundStyle(.colorTextDark)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - Item Category Card

    private var itemCategoryCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(spacing: normalizeWidth(6)) {
                    Circle()
                        .fill(Color(hex: "2DD4A8"))
                        .frame(width: normalize(8), height: normalize(8))

                    Text("Item")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.7))
                }

                Text("\(totalItemCount) Items")
                    .font(.inter(normalize(28), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.bottom, normalizeHeight(12))

            // Expandable Items Section
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showItems.toggle()
                }
            } label: {
                HStack {
                    Text("Sahip Olduğunuz Item'ler")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    Text(showItems ? "Gizle" : "Göster")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                }
            }

            if showItems {
                VStack(spacing: normalizeHeight(12)) {
                    if sortedItems.isEmpty {
                        Text("Henüz item'iniz yok")
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                    } else {
                        ForEach(sortedItems) { item in
                            walletItemRow(
                                imageUrl: item.imageUrl,
                                name: item.name,
                                quantity: item.quantity
                            )
                        }
                    }
                }
                .padding(.top, normalizeHeight(12))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - CryptoMarket Card (Tappable)

    private var cryptoMarketCard: some View {
        let pnl = realTimeVM.unrealizedPnl
        let isPositive = pnl >= 0
        let pnlColor: Color = pnl == 0 ? .colorTextDark.opacity(0.5) : (isPositive ? .colorPrimary1 : .colorError)
        let hasPositions = !positionsVM.openPositions.isEmpty

        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(Color(hex: "2DD4A8"))
                    .frame(width: normalize(8), height: normalize(8))

                Text("CryptoMarket")
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.7))

                Text(isBarbellOn ? "10%" : "0%")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color(hex: "2DD4A8").opacity(0.6))

                Spacer()

                if hasPositions {
                    HStack(spacing: normalizeWidth(4)) {
                        Text("\(positionsVM.openPositions.count) open")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.4))

                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(10), weight: .semibold))
                            .foregroundStyle(.colorTextDark.opacity(0.3))
                    }
                }
            }

            Text("\(formattedPrice(cryptoBalance))$")
                .font(.inter(normalize(28), weight: .bold))
                .foregroundStyle(.colorTextDark)

            // uPNL mini bar if positions exist
            if hasPositions {
                let pnlSign = isPositive && pnl != 0 ? "+" : ""
                let pnlString = String(format: "%@$%.2f", pnlSign, NSDecimalNumber(decimal: abs(pnl)).doubleValue)

                HStack(spacing: normalizeWidth(6)) {
                    Text("uPNL")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Text(pnlString)
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(pnlColor)
                        .contentTransition(.numericText(countsDown: pnl < 0))
                        .animation(.easeInOut(duration: 0.3), value: pnl)
                }
                .padding(.top, normalizeHeight(2))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
        .onTapGesture {
            if hasPositions {
                showRealizeSheet = true
            }
        }
    }

    // MARK: - CryptoMarket Realize Sheet

    private var cryptoMarketRealizeSheet: some View {
        let pnl = realTimeVM.unrealizedPnl
        let isPositive = pnl >= 0
        let pnlColor: Color = pnl == 0 ? .colorTextDark.opacity(0.5) : (isPositive ? .colorPrimary1 : .colorError)
        let pnlSign = isPositive && pnl != 0 ? "+" : ""
        let pnlString = String(format: "%@$%.2f", pnlSign, NSDecimalNumber(decimal: abs(pnl)).doubleValue)
        let count = positionsVM.openPositions.count

        return VStack(spacing: normalizeHeight(20)) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: 52))
                .foregroundStyle(pnlColor)
                .padding(.top, normalizeHeight(8))

            Text("Realize All Positions")
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(.white)

            VStack(spacing: normalizeHeight(12)) {
                HStack {
                    Text("Open Positions")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    Text("\(count)")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.white)
                }

                Divider().background(.colorTextDark.opacity(0.1))

                HStack {
                    Text("CryptoMarket Balance")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    Text("\(formattedPrice(cryptoBalance))$")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.white)
                }

                Divider().background(.colorTextDark.opacity(0.1))

                HStack {
                    Text("Unrealized PNL")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    Text(pnlString)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(pnlColor)
                }
            }
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.white.opacity(0.05))
            )
            .padding(.horizontal, normalizeWidth(24))

            Text("This will close all \(count) open position\(count == 1 ? "" : "s") at current market prices. Your realized profit or loss will be reflected in your wallet balance.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            CustomButton(
                title: positionsVM.isClosingAllPositions ? "Realizing..." : "Yes, Realize All",
                bgColor: pnlColor,
                textColor: .white,
                cornerRadius: 12
            ) {
                positionsVM.closeAllPositions {
                    showRealizeSheet = false
                    userVM.getUserWallet(forceRefresh: true)
                    positionsVM.refreshPositions(
                        targetStatus: "OPEN",
                        mode: nil,
                        forceRefresh: true
                    )
                }
            }
            .disabled(positionsVM.isClosingAllPositions)
            .opacity(positionsVM.isClosingAllPositions ? 0.6 : 1)
            .padding(.horizontal, normalizeWidth(32))

            Spacer()
        }
        .padding(.top, normalizeHeight(24))
    }

    // MARK: - Item Row

    private func walletItemRow(
        imageUrl: String,
        name: String,
        quantity: Int
    ) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            CustomAsyncImage(
                imageName: imageUrl,
                frame: 36
            )
            .clipShape(Circle())

            Text(name)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark)

            Spacer()

            Text("x\(quantity)")
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(.colorTextDark)
        }
    }

}

#Preview {
    Wallet()
        .environmentObject(UserViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
