//
//  InsufficientBalanceSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.10.2025.
//

import SwiftUI

struct InsufficientBalanceSheet: View {
    var itemPrice: String = "5200 USD"
    var yourBalance: String = "3800 USD"
    @Binding var bidAskText: String
    var action: () -> Void = {}
    var body: some View {
        ZStack{
            Color.colorSurfaceDark
                .ignoresSafeArea()
            
            VStack{
                Image("Warning")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(72), height: normalizeWidth(72))
                    .foregroundStyle(.colorError)
                    .padding(.top, normalizeHeight(35))
                
                Text("Insuficient Balance")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(45))
                
                Text("You don't have enough balance to complete this purchase.")
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(32))
                
                Text("Item Price: \(itemPrice)")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(24))
                
                Text("Your Balance: \(yourBalance)")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)

                Text("All purchases are for virtual content only and carry no real-world monetary value.")
                    .font(.dmSans(normalize(9), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(16))
                    .padding(.horizontal, normalizeWidth(24))

                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(454))])
        .scrollDismissesKeyboard(.immediately)
        .safeAreaInset(edge: .bottom) {
            HStack{
                BidAskButton(bidAskText: $bidAskText)
                Spacer()
                Button {
                    //MARK: BUY Button
                    action()
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(148), height: normalizeHeight(42))
                            .foregroundStyle(.colorSurfaceDark3)

                        let actionTitle: String = bidAskText
                            .trimmingCharacters(in: .whitespacesAndNewlines)
                            .isEmpty ? "Add Funds" : "BID/ASK"

                        Text(actionTitle)
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(30))
            .padding(.bottom, normalizeHeight(10))
        }
    }
}

#Preview {
    @Previewable @State var show: Bool = true
    @Previewable @State var bidAskText: String = ""
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        InsufficientBalanceSheet(bidAskText: $bidAskText)
            .presentationDragIndicator(.visible)
    }
}
