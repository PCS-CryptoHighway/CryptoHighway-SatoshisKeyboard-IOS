//
//  LeverageLimitMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.11.2025.
//

import SwiftUI

struct LeverageLimitMarket: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaVM: LFAViewModel

    @Binding var value: Double
    @Binding var limitInput: String
    @Binding var selection: Int
    @Binding var marginUsdInput: String
    @Binding var coinValue: Double
    
    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    // Frame-mog entry: top hairline scan-sweep (one-shot, 0.45s easeOut).
    @State private var topStripScaleX: CGFloat = 0

    var onSliderTouch: () -> Void = {}

    private var keyboardAccent: Color {
        lfaVM.isKeyboardEquipped ? Color.brandCyan : .colorError
    }

    var body: some View {
        VStack{
            keyboardStatusRow
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(10))

            HStack(alignment: .top) {
                VStack {
                    CustomRoundedTextField(
                        value: $limitInput,
                        placeholder:
                            "\(formattedPrice(marketVM.lastPrice))",
                        isFocused: $isLimitFocused
                    )
                    .disabled(selection == 0 ? false : true)

                    LimitMarketPicker(
                        items: ["Limit", "Market"],
                        selection: $selection
                    )
                    .onChange(of: selection) {
                        _,
                        newValue in
                        if newValue == 0 {
                            DispatchQueue.main.async {
                                isLimitFocused = true
                            }
                        } else {
                            isLimitFocused = false
                        }
                    }
                }

                Spacer()

                VStack {
                    CustomRoundedTextField(
                        value: $marginUsdInput,
                        placeholder: "\(Int(coinValue))",
                        isFocused: $isCoinFocused,
                        // PARA İŞARETİ (P1XSymbol.swift) — girilen teminat
                        // P1X'tir (slider max = wallet.usdBalance = P1X).
                        suffix: P1XSymbol.symbol
                    )
                    .onChange(of: marginUsdInput) {
                        _,
                        newValue in
                        if let num = Double(newValue),
                            num != coinValue
                        {
                            coinValue = num
                        }
                    }

                    LinearDotsSlider(
                        value: $coinValue,
                        mode: .coin(
                            min: 1,
                            max: Double(userVM.wallet?
                                .usdBalance ?? "0") ?? 0
                        ),
                        tickCount: 5,
                        trackHeight: 1,
                        thumbSize: 6,
                        dotSize: 4,
                        snapToTicks: true,
                        accessibilityLabelKey: "a11y.slider.margin"
                    )
                    .frame(width: normalizeWidth(140))
                    .onChange(of: coinValue) {
                        _,
                        newValue in
                        let textValue = String(
                            Int(newValue)
                        )
                        if textValue != marginUsdInput {
                            marginUsdInput = textValue
                        }
                    }
                }
            }
            .padding(.top, normalizeHeight(17))
            .padding(.horizontal, normalizeWidth(16))
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.45).delay(0.05)) {
                topStripScaleX = 1
            }
        }
    }

    // MARK: - Keyboard status row (frame-mog dili)

    /// Equipped state:  ◆ KEYBOARD              +N · Nx
    /// Unequipped state: ◆ NO KEYBOARD     EQUIP TO TRADE
    /// Geometri ikisinde aynı; renk + içerik state'e göre değişir.
    /// Üstte tier-color hairline scan-sweep (one-shot entry).
    private var keyboardStatusRow: some View {
        VStack(spacing: normalizeHeight(6)) {
            // Top hairline scan-sweep — frame-mog signature
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [keyboardAccent.opacity(0.0), keyboardAccent, keyboardAccent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: normalizeWidth(60), height: 1)
                .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, normalizeWidth(2))

            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(keyboardAccent)
                    .frame(width: normalize(5), height: normalize(5))

                Text(lfaVM.isKeyboardEquipped ? "KEYBOARD" : "NO KEYBOARD")
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(keyboardAccent)
                    .tracking(2.5)

                Spacer()

                if lfaVM.isKeyboardEquipped, let level = lfaVM.cryptoKeyboardLevel {
                    HStack(spacing: normalizeWidth(8)) {
                        Text("+\(level)")
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(keyboardAccent.opacity(0.85))
                            .tracking(1)

                        Rectangle()
                            .fill(keyboardAccent.opacity(0.30))
                            .frame(width: 0.5, height: normalize(10))

                        Text("\(lfaVM.keyboardLeverage)x")
                            .font(.system(size: normalize(15), weight: .black, design: .monospaced))
                            .foregroundStyle(.colorTextDark)
                            .tracking(0.5)
                            .contentTransition(.numericText())
                    }
                } else {
                    Text(AppLocale.t("trade.leverage.equipToTrade"))
                        .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                        .foregroundStyle(keyboardAccent.opacity(0.6))
                        .tracking(2)
                }
            }
        }
    }
}
