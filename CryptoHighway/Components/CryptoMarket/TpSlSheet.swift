//
//  TpSlSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import SwiftUI

struct TpSlSheet: View {
    @Environment(OrderViewModel.self) var orderVM
    @Binding var selectedOrder: Order?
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
                Text("Auto Rules")
                    .font(.dmSans(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalizeHeight(24))

                HStack {
                    VStack(alignment: .leading) {
                        Text("Auto-Collect")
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
                        Text("Safety Exit")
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
                        guard let order = selectedOrder else { return }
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

                        orderVM.editOrder(
                            id: order.id,
                            takeProfitPrice: tpPayload,
                            stopLossPrice: slPayload
                        ) {
                            selectedOrder = nil
                            takeProfit = ""
                            stopLoss = ""
                            orderVM.refreshOrders(
                                targetStatus: "PENDING",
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

                }
                .padding(.top, normalizeHeight(30))

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(24))
        }
        .onAppear(perform: {
            takeProfit = formattedPriceOrEmpty(
                selectedOrder?.takeProfitPrice ?? ""
            )
            stopLoss = formattedPriceOrEmpty(selectedOrder?.stopLossPrice ?? "")
        })
        .presentationDetents([.height(normalizeHeight(212))])
        .presentationDragIndicator(.visible)
    }
}
