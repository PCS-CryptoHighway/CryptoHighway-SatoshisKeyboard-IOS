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
    
    var onSliderTouch: () -> Void = {}

    var body: some View {
        VStack{
            HStack(spacing: normalizeWidth(6)) {
                if lfaVM.isKeyboardEquipped {
                    Image(systemName: "keyboard.fill")
                        .font(.system(size: normalize(11)))
                        .foregroundStyle(.colorPrimary1)
                    Text(lfaVM.keyboardLeverageDisplay)
                        .font(.dmSans(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                } else {
                    Image(systemName: "keyboard")
                        .font(.system(size: normalize(11)))
                        .foregroundStyle(.colorError)
                    Text("No Keyboard Equipped")
                        .font(.dmSans(normalize(13), weight: .medium))
                        .foregroundStyle(.colorError.opacity(0.8))
                }
                Spacer()
            }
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
                        suffix: "$"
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
