//
//  TpSlPosition.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.11.2025.
//

import SwiftUI

struct TpSlPosition: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    @Binding var selectedPosition: Position?
    @Binding var takeProfit: String
    @FocusState private var takeProfitFocused: Bool
    @Binding var stopLoss: String
    @FocusState private var stopLossFocused: Bool
    var cancelAction: () -> Void = {}
    var saveAction: () -> Void = {}
    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Text("TP/SL")
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalizeHeight(24))

                HStack {
                    VStack(alignment: .leading) {
                        Text("Take Profit")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark)

                        CustomRoundedTextField(
                            value: $takeProfit,
                            placeholder: "Price",
                            isFocused: $takeProfitFocused,
                            alignment: .leading,
                            textAlignment: .leading,
                            height: 32
                        )
                    }

                    Spacer(minLength: normalizeWidth(40))

                    VStack(alignment: .leading) {
                        Text("Stop Loss")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark)

                        CustomRoundedTextField(
                            value: $stopLoss,
                            placeholder: "Price",
                            isFocused: $stopLossFocused,
                            alignment: .leading,
                            textAlignment: .leading,
                            width: 152,
                            height: 32
                        )
                    }
                }
                .padding(.top, normalizeHeight(20))

                HStack {
                    Button {
                        cancelAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.clear)

                            Text("Cancel")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                        }
                    }

                    Spacer(minLength: normalizeWidth(40))

                    Button {
                        guard let position = selectedPosition else {
                            return
                        }
                        let tpPayload: String? =
                            takeProfit.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                            ? nil
                            : payloadString(from: takeProfit)

                        let slPayload: String? =
                            stopLoss.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                            ? nil
                            : payloadString(from: stopLoss)

                        positionsVM.addPosition(
                            id: position.id,
                            takeProfitPrice: tpPayload,
                            stopLossPrice: slPayload
                        ) {
                            selectedPosition = nil
                            takeProfit = ""
                            stopLoss = ""
                            positionsVM.refreshPositions(
                                targetStatus: "OPEN",
                                forceRefresh: true
                            )
                        }
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorPrimary2)

                            Text("Save")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }

                }
                .padding(.top, normalizeHeight(30))

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(24))
        }
        .onAppear(perform: {
            DispatchQueue.main.async {
                takeProfit = formattedPriceOrEmpty(
                    selectedPosition?.takeProfitPrice ?? ""
                )
                stopLoss = formattedPriceOrEmpty(
                    selectedPosition?.stopLossPrice ?? ""
                )
            }
        })
        .presentationDetents([.height(normalizeHeight(212))])
        .presentationDragIndicator(.visible)
    }
}
