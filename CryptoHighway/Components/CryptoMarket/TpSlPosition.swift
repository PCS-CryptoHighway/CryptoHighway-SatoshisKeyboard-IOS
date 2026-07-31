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

                        positionsVM.updateTpSl(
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
                                .foregroundStyle(.colorPrimary1)

                            Text("Save")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }
                    // Çift-submit kapısı — istek uçarken Save kilitli (rollback
                    // penceresi kapanır); server yine son otorite.
                    .disabled(positionsVM.isAddingPosition)
                    .opacity(positionsVM.isAddingPosition ? 0.5 : 1)

                }
                .padding(.top, normalizeHeight(30))

                // Apple 3.1.5(a) — simüle ticaret işareti (TpSlSheet paritesi;
                // pozisyon TP/SL formunda sim işareti eksikti).
                Text("Simulated — no real trading or money.")
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(16))

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(24))
        }
        .onAppear(perform: {
            takeProfit = formattedPriceOrEmpty(
                selectedPosition?.takeProfitPrice ?? ""
            )
            stopLoss = formattedPriceOrEmpty(
                selectedPosition?.stopLossPrice ?? ""
            )
        })
        // Sim satırı eklendi — TpSlSheet ile aynı detent (252).
        .presentationDetents([.height(normalizeHeight(252))])
        .presentationDragIndicator(.visible)
    }
}
