import SwiftUI

// MARK: - LongShortSheet
//
// Plan §60 PASS 5 (2026-04-27) — Flag semantic clarification.
// Eski `isLong` flag adı yanıltıcıydı: aslında SHORT-semantik taşıyordu
// (Plan §57 PASS 2 not'u: "isLong → previously REINFORCE → now SHORT").
// Rename `isLong` → `isShort`, semantik açık:
//   isShort=true  → SHORT pozisyon → backend "REINFORCE" (legacy enum)
//   isShort=false → LONG pozisyon  → backend "ATTACK"    (legacy enum)
// CryptoView call site `tradeIsLong` → `tradeIsShort` parite ile rename.
struct LongShortSheet: View {
    let coinName: String

    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var orderVM = OrderViewModel()
    @Environment(\.dismiss) var dismiss

    @State private var isShort: Bool

    init(coinName: String, isShort: Bool = false) {
        self.coinName = coinName
        self._isShort = State(initialValue: isShort)
    }
    @State private var showLeveragePicker: Bool = false
    @State private var leverageValue: Int = 1
    @State private var usdAmountInput: String = "0"
    @State private var limitPriceInput: String = "0"
    @State private var isLimitPriceActive: Bool = false

    enum OrderType: String, CaseIterable {
        case market = "Market"
        case limit  = "Limit"
    }

    /// 2026-05-03 — Plan §28 kilit semantiği LongShortSheet'e taşındı.
    /// Order type kullanıcı seçimine kapalı; side'a göre türetilir:
    ///   isShort=false (Reinforce/Long/Buy)  → MARKET
    ///   isShort=true  (Attack/Short/Sell)    → LIMIT
    /// Bu, backend'e (LIMIT, BUY) veya (MARKET, SELL) gitmesini garanti eder.
    private var selectedOrderType: OrderType {
        isShort ? .limit : .market
    }

    private var backendSymbol: String {
        let up = coinName.uppercased()
        return up.hasSuffix("USD") ? up : up + "USD"
    }

    var body: some View {
        VStack(spacing: 0) {

            // MARK: Reinforce / Attack toggle
            // 2026-05-03 — User direktifi: UI label "Long" → "Reinforce",
            // "Short" → "Attack" (Pro sayfası ProActionPanel A/R nomenklatür
            // uyumu). Internal state (isShort) ve backend payload (ATTACK /
            // REINFORCE legacy enum) AYNEN korunur — sadece display rename.
            // Reinforce (green) sol = isShort=false; Attack (red) sağ = isShort=true.
            HStack(spacing: normalizeWidth(6)) {
                ForEach(
                    [
                        (label: "Reinforce", sideIsShort: false),
                        (label: "Attack",    sideIsShort: true)
                    ],
                    id: \.label
                ) { entry in
                    let selected = entry.sideIsShort == isShort
                    let accentColor = entry.sideIsShort ? Color.colorError : Color.colorPrimary1
                    Button {
                        isShort = entry.sideIsShort
                    } label: {
                        Text(entry.label)
                            .font(.inter(normalize(15), weight: .bold))
                            .foregroundStyle(
                                selected
                                    ? accentColor
                                    : Color.colorTextDark.opacity(0.4)
                            )
                            .padding(.horizontal, normalizeWidth(14))
                            .padding(.vertical, normalizeHeight(9))
                            .background(
                                Group {
                                    if selected {
                                        RoundedRectangle(cornerRadius: normalize(32))
                                            .stroke(accentColor.opacity(0.1))
                                            .fill(accentColor.opacity(0.05))
                                    } else {
                                        RoundedRectangle(cornerRadius: normalize(32))
                                            .fill(.colorTextDark.opacity(0.05))
                                    }
                                }
                            )
                    }
                }

                Spacer()
            }
            .padding(.top, normalizeHeight(24))

            // MARK: Order Type + Coin Row
            orderTypeCoinRow
                .padding(.top, normalizeHeight(20))

            // MARK: USD Amount
            usdAmountCard
                .padding(.top, normalizeHeight(24))

            // MARK: Order Info
            orderInfoPanel
                .padding(.top, normalizeHeight(20))

            // MARK: Action Button
            // 2026-05-03 — Display rename: "LONG"→"REINFORCE", "SHORT"→"ATTACK".
            // Trading-standard color preserved: Reinforce (green) / Attack (red).
            CustomButton(
                title: orderVM.isLoadingCreate ? "..." : (isShort ? "ATTACK" : "REINFORCE"),
                bgColor: isShort ? .colorError : .colorPrimary1,
                textColor: .colorTextDark,
                cornerRadius: 12
            ) {
                guard !orderVM.isLoadingCreate else {
                    return
                }
                let price = selectedOrderType == .limit
                    ? limitPriceInput.replacingOccurrences(of: ",", with: ".")
                    : nil
                orderVM.createOrder(
                    symbol: backendSymbol,
                    // Plan §60 PASS 5 — Backward-compat: ATTACK/REINFORCE legacy
                    // enum hem legacy backend (z.nativeEnum) hem yeni backend
                    // (z.preprocess) tarafından kabul edilir. Display "Long"/
                    // "Short" SideFormatter ile unified — backend response form
                    // bağımsız. Semantik: isShort=true → SHORT → REINFORCE.
                    side: isShort ? "REINFORCE" : "ATTACK",
                    type: selectedOrderType == .limit ? "LIMIT" : "MARKET",
                    mode: "MARKET",
                    marginUsd: usdAmountInput,
                    price: price
                ) {
                    hapticFeedback()
                    userVM.refreshAfterAction()
                    usdAmountInput = "0"
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        dismiss()
                    }
                }
            }
            .padding(.top, normalizeHeight(14))
            .disabled(usdAmountInput == "0")
            .opacity(usdAmountInput == "0" ? 0.5 : 1)

            // MARK: Numpad
            TerminalNumpad(
                input: (selectedOrderType == .limit && isLimitPriceActive) ? $limitPriceInput : $usdAmountInput,
                maxValue: Int(userVM.wallet?.marketAvailableBalance ?? 0)
            )
            .padding(.top, normalizeHeight(16))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(16))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colorTabBar.ignoresSafeArea())
        .onAppear {
            if isShort {
                limitPriceInput = String(Int(marketVM.lastPrice))
            }
        }
        .onChange(of: isShort) { _, newIsShort in
            isLimitPriceActive = false
            if newIsShort {
                limitPriceInput = String(Int(marketVM.lastPrice))
            }
        }
        .sheet(isPresented: $showLeveragePicker) {
            LeverageSheet(leverageValue: $leverageValue, isPresented: $showLeveragePicker)
        }
        .alert("Error", isPresented: Binding(
            get: { orderVM.createError != nil },
            set: { if !$0 { orderVM.createError = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(orderVM.createError?.localizedMessage ?? "Unknown error")
        }
    }

    // MARK: - Subviews

    private var orderTypeCoinRow: some View {
        HStack {
            // 2026-05-03 — Order type display: non-interactive, side'a bağlı
            // türetilir. Lock icon + label TerminalCashCardInfo lockedRow
            // pattern'iyle birebir hizalı.
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "lock.fill")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(.colorTextDark.opacity(0.6))

                Text(selectedOrderType.rawValue)
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.vertical, normalizeHeight(10))
            .padding(.horizontal, normalizeWidth(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(6))
                    .foregroundStyle(.colorBlack.opacity(0.3))
            )

            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Spacer()

                if selectedOrderType == .limit {
                    Text("$\(formattedPrice(Double(limitPriceInput) ?? 0))")
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(isLimitPriceActive ? .colorTextDark : .colorTextDark.opacity(0.4))
                        .onTapGesture {
                            isLimitPriceActive = true
                        }
                } else {
                    Text("$\(formattedPrice(marketVM.lastPrice))")
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }
            }
            .padding(.vertical, normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(6))
                    .foregroundStyle(.colorBlack.opacity(0.3))
            )
        }
    }

    private var usdAmountCard: some View {
        VStack(spacing: 0) {
            Text("Pay in USD")
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.4))

            Text("$\(formattedPrice(Double(usdAmountInput) ?? 0))")
                .font(.inter(normalize(30), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(8))

            Spacer()

            HStack {
                Image("Cardholder")
                    .resizable()
                    .frame(width: normalizeWidth(12), height: normalizeWidth(12))

                Text("$\(formattedPrice(userVM.wallet?.marketAvailableBalance ?? 0))")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
            }
            .padding(.vertical, normalizeHeight(4))
            .padding(.horizontal, normalizeWidth(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(40))
                    .foregroundStyle(.colorTextDark.opacity(0.1))
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeWidth(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            if selectedOrderType == .limit { isLimitPriceActive = false }
        }
    }

    private var orderInfoPanel: some View {
        VStack {
            HStack {
                Text("Entry")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                Spacer()
                Text("$\(formattedPrice(marketVM.lastPrice))")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
            }

            HStack {
                Text("Leverage Cost")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                Spacer()
                Text("\(leverageValue / 100) Gold")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
            }

            HStack {
                Text("Liq. Price")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                Spacer()
                Text("Null")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
            }
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorTextDark.opacity(0.05))
        )
    }

}

#Preview {
    ZStack {}
        .sheet(isPresented: .constant(true)) {
            LongShortSheet(coinName: "BTC")
                .environmentObject(MarketViewModel())
                .environmentObject(UserViewModel())
                
                .presentationDragIndicator(.visible)
        }
}
