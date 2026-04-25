//
//  TerminalItemView.swift
//  CryptoHighway
//
//  Plan §28 — Marketplace Buy Redesign — Market-Buy Only.
//  Item-Tab is StoreItem-based. Quote currency is always GOLD.
//
//   • BUY  → Market-Buy: server fills cheapest available orders.
//   • SELL → Sell-Order: user picks price-per-unit + quantity.
//
//  Decoupled from MarketPlaceViewModel/PairData (legacy /marketplace/* gated).
//

import Kingfisher
import SwiftUI

struct TerminalItemView: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @StateObject private var vm = NewTerminalViewModel()

    var body: some View {
        applySheetListeners(
            to: applyDataListeners(to: rootLayout)
        )
        .onAppear {
            setupView()
            vm.startTimer()
        }
        .onDisappear {
            vm.stopTimer()
            vm.reset()
        }
    }

    var rootLayout: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(12)) {
                        modeToggle
                        itemCard
                        if !vm.isBuyMode { priceField }
                        quantityRow
                        if vm.isBuyMode { buyHint }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))
                    .padding(.bottom, normalizeHeight(20))
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 0) {
                        actionButtonSection
                            .padding(.bottom, normalizeHeight(10))

                        TerminalNumpad(
                            input: $vm.numpadValue,
                            maxValue: vm.maxQty()
                        )
                        .padding(.horizontal, normalizeWidth(16))
                    }
                    .background(Color.colorTabBar)
                    .safeAreaPadding(.bottom)
                }
            }
        }
    }

    // MARK: - Modifier Helpers

    private func applyDataListeners<V: View>(to view: V) -> some View {
        view
            .onChange(of: vm.isBuyMode) { _, _ in
                vm.numpadValue = "0"
                vm.priceInput = ""
            }
            .onChange(of: userVM.userItems) { _, items in
                if vm.selectedItem == nil, !items.isEmpty {
                    if let restored = vm.restoreLastSelectedItem(availableItems: items) {
                        vm.selectedItem = restored
                    }
                }
            }
            .onChange(of: storeItemsVM.createStoreItemError) { _, val in
                handleError(val)
            }
            .onChange(of: storeItemsVM.marketBuyError) { _, val in
                handleError(val)
            }
    }

    private func applySheetListeners<V: View>(to view: V) -> some View {
        view
            .sheet(isPresented: $vm.showSelectPairSheet) {
                SelectPairSheet(isBuyMode: vm.isBuyMode) { item in
                    vm.handleItemSelection(item)
                }
            }
            .sheet(isPresented: $vm.showSuccessSheet) {
                statusSheet(
                    image: "success-2",
                    text: "Items bought!"
                )
            }
            .sheet(isPresented: $vm.showOrderSuccessSheet) {
                statusSheet(
                    image: "success-2",
                    text: "Sell order listed!"
                )
            }
            .sheet(isPresented: $vm.showErrorSheet) {
                statusSheet(image: "error", text: vm.errorText)
            }
    }
}

// MARK: - Content Components
extension TerminalItemView {

    /// Buy/Sell segment toggle.
    private var modeToggle: some View {
        HStack(spacing: 0) {
            modeButton(title: "Buy", isSelected: vm.isBuyMode) {
                if !vm.isBuyMode { vm.isBuyMode = true }
            }
            modeButton(title: "Sell", isSelected: !vm.isBuyMode) {
                if vm.isBuyMode { vm.isBuyMode = false }
            }
        }
        .padding(normalize(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: "031822"))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
                )
        )
    }

    private func modeButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: {
            hapticFeedback()
            action()
        }) {
            Text(title)
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(isSelected ? Color(hex: "020E14") : .colorTextDark.opacity(0.7))
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(10))
                .background(
                    RoundedRectangle(cornerRadius: normalize(9))
                        .fill(isSelected ? Color(hex: "2DD4A8") : Color.clear)
                )
        }
        .buttonStyle(.plain)
    }

    /// Item picker card.
    private var itemCard: some View {
        Button {
            hapticFeedback()
            vm.showSelectPairSheet = true
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                if let item = vm.selectedItem {
                    KFImage(URL(string: item.imageUrl))
                        .placeholder {
                            Circle()
                                .fill(Color.gray.opacity(0.18))
                                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        }
                        .resizable()
                        .fade(duration: 0.25)
                        .cacheOriginalImage()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.displayName)
                            .font(.inter(normalize(15), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .lineLimit(1)

                        Text("Owned: \(item.availableQuantity)")
                            .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.55))
                    }
                } else {
                    Circle()
                        .fill(Color.white.opacity(0.05))
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .overlay(
                            Image(systemName: "shippingbox")
                                .font(.system(size: normalize(16), weight: .light))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                        )

                    Text("Select item")
                        .font(.inter(normalize(15), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
            .padding(.horizontal, normalize(14))
            .padding(.vertical, normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color(hex: "031822"))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    /// SELL-mode price input.
    private var priceField: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text("PRICE PER UNIT")
                .font(.dmSans(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .tracking(1.5)

            HStack(spacing: normalizeWidth(8)) {
                TextField(
                    "",
                    text: $vm.priceInput,
                    prompt: Text("0").foregroundStyle(.colorTextDark.opacity(0.35))
                )
                .keyboardType(.decimalPad)
                .font(.system(size: normalize(20), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark)

                Text("GOLD")
                    .font(.dmSans(normalize(11), weight: .bold))
                    .foregroundStyle(Color(hex: "F59E0B"))
                    .tracking(1.0)
            }
            .padding(.horizontal, normalize(14))
            .padding(.vertical, normalize(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color(hex: "031822"))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
                    )
            )
        }
    }

    /// Quantity readout (current numpad value + max).
    private var quantityRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("QUANTITY")
                    .font(.dmSans(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .tracking(1.5)

                Text(vm.numpadValue)
                    .font(.system(size: normalize(28), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
            }

            Spacer()

            if !vm.isBuyMode, let item = vm.selectedItem {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("MAX")
                        .font(.dmSans(normalize(10), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .tracking(1.5)
                    Text("\(item.availableQuantity)")
                        .font(.system(size: normalize(16), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                }
            } else if vm.isBuyMode, sellTotal != nil {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("EST. COST")
                        .font(.dmSans(normalize(10), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .tracking(1.5)
                    HStack(spacing: 4) {
                        Text("—")
                            .font(.system(size: normalize(16), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                        Text("GOLD")
                            .font(.dmSans(normalize(10), weight: .bold))
                            .foregroundStyle(Color(hex: "F59E0B"))
                    }
                }
            }
        }
        .padding(.horizontal, normalize(14))
        .padding(.vertical, normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: "031822"))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.white.opacity(0.05), lineWidth: 0.5)
                )
        )
    }

    /// Sell-side preview total (qty × priceInput).
    private var sellTotal: String? {
        guard !vm.isBuyMode,
              let qty = Int(vm.numpadValue), qty > 0,
              let price = Double(vm.priceInput), price > 0
        else { return nil }
        return String(format: "%.0f", Double(qty) * price)
    }

    /// Buy-mode info hint.
    private var buyHint: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "info.circle")
                .font(.system(size: normalize(12), weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.5))
            Text("Market-buy fills the cheapest available orders.")
                .font(.dmSans(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.55))
            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalize(12))
        .padding(.vertical, normalize(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(Color.white.opacity(0.02))
        )
    }

    var actionButtonSection: some View {
        NewActionButton(
            name: actionButtonTitle,
            backgroundColor: vm.isBuyMode ? Color(hex: "2DD4A8") : .colorPrimary2,
            isLoading: vm.isTrading,
            action: { performAction() }
        )
        .padding(.horizontal, normalizeWidth(16))
        .opacity(isActionEnabled ? 1.0 : 0.45)
        .disabled(!isActionEnabled || vm.isTrading)
    }

    private var actionButtonTitle: String {
        if vm.isBuyMode {
            return "Market Buy"
        } else {
            if let total = sellTotal {
                return "List for \(total) GOLD"
            }
            return "List Sell Order"
        }
    }

    private var isActionEnabled: Bool {
        guard vm.selectedItem != nil else { return false }
        guard let qty = Int(vm.numpadValue), qty > 0 else { return false }
        if vm.isBuyMode { return true }
        guard let price = Double(vm.priceInput), price > 0 else { return false }
        guard let item = vm.selectedItem, qty <= item.availableQuantity else { return false }
        return true
    }

    private func performAction() {
        guard isActionEnabled else { return }
        if vm.isBuyMode {
            vm.submitMarketBuy(
                storeItemsVM: storeItemsVM,
                userVM: userVM
            ) {
                // Refresh listings post-fill.
                storeItemsVM.refresh()
            }
        } else {
            vm.submitSell(
                storeItemsVM: storeItemsVM,
                userVM: userVM
            ) {
                storeItemsVM.refresh()
            }
        }
    }

    private func statusSheet(image: String, text: String) -> some View {
        Image_TextSheet(imageName: image, text: text)
            .presentationDetents([.height(200)])
            .presentationDragIndicator(.visible)
            .onDisappear {
                vm.numpadValue = "0"
            }
    }
}

// MARK: - Logic & Actions
extension TerminalItemView {

    private func setupView() {
        userVM.getUserWallet(forceRefresh: true) {
            userVM.getUserItems(forceRefresh: true)
        }

        // Marketplace listings (Buy mode availability inference / general state).
        storeItemsVM.loadFirstPage()

        // Restore previously selected item once items are present.
        if vm.selectedItem == nil, !userVM.userItems.isEmpty {
            if let restored = vm.restoreLastSelectedItem(availableItems: userVM.userItems) {
                vm.selectedItem = restored
            }
        }

        vm.onRefresh = {
            storeItemsVM.refresh()
            userVM.getUserItems(forceRefresh: false)
        }
    }

    private func handleError(_ msg: String?) {
        vm.isTrading = false
        if let msg = msg, !msg.isEmpty {
            vm.errorText = msg
            vm.showErrorSheet = true
        }
    }
}
