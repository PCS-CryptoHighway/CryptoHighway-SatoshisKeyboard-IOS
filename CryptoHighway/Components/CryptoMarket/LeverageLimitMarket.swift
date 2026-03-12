//
//  LeverageLimitMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.11.2025.
//

import SwiftUI

struct LeverageLimitMarket: View {
    @EnvironmentObject var binanceVM: BinanceViewModel
    @EnvironmentObject var userVM: UserViewModel
    
    @Binding var value: Double
    @Binding var limitInput: String
    @Binding var selection: Int
    @Binding var marginUsdInput: String
    @Binding var coinValue: Double
    
    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool
    
    var onSliderTouch: () -> Void = {}
    
    var body: some View {
        VStack{
            HStack {
                Text("1x")
                    .font(
                        .dmSans(
                            normalize(14),
                            weight: .medium
                        )
                    )
                    .foregroundStyle(.colorTextMutedDark2)

                LinearDotsSlider(
                    value: $value,
                    tickCount: 5,
                    trackHeight: 2,
                    thumbSize: 8,
                    dotSize: 6,
                    onEditingChanged: { isEditing in
                        if isEditing {
                            onSliderTouch()
                        }
                    },
                    valueLabel: { v in "\(Int(v))x" },
                )
                .padding(.horizontal)

                Text("1000x")
                    .font(
                        .dmSans(
                            normalize(14),
                            weight: .medium
                        )
                    )
                    .foregroundStyle(.colorTextMutedDark2)
            }
            .padding(.horizontal)
            .padding(.top, normalizeHeight(13))
            
            HStack(alignment: .top) {
                VStack {
                    CustomRoundedTextField(
                        value: $limitInput,
                        placeholder:
                            "\(formattedPrice(binanceVM.lastPrice))",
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
                        suffix: "USD"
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
                        snapToTicks: true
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
    }
}
