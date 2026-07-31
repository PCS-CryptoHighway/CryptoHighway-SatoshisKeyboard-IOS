//
//  InsufficientBalanceSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.10.2025.
//

import SwiftUI

struct InsufficientBalanceSheet: View {
    var itemPrice: String = "5200 P1X"
    var yourBalance: String = "3800 P1X"
    @Binding var bidAskText: String
    var action: () -> Void = {}
    var addFunds: () -> Void = {}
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
                
                Text("Insufficient Balance")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(45))
                
                Text("Not enough balance for this purchase.")
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(32))
                
                // Mono ledger satırı — ASKING künyesi (kervan defter dili).
                Text("ASKING  \(itemPrice)")
                    .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(24))
                
                Text("YOUR PURSE  \(yourBalance)")
                    .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(4))

                Text("Virtual content only — no real-world value.")
                    .font(.dmSans(normalize(9), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(16))
                    .padding(.horizontal, normalizeWidth(24))

                if let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
                    (
                        Text("The Order stocks the Vault for the ")
                            .foregroundColor(.colorTextMutedDark2)
                        + Text(worn.title)
                            .foregroundColor(worn.accent)
                        + Text(" — provision your path.")
                            .foregroundColor(.colorTextMutedDark2)
                    )
                    .font(.dmSans(normalize(10), weight: .medium))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .padding(.top, normalizeHeight(16))
                    .padding(.horizontal, normalizeWidth(24))
                    .allowsHitTesting(false)
                }

                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(454))])
        .scrollDismissesKeyboard(.immediately)
        .safeAreaInset(edge: .bottom) {
            HStack{
                BidAskButton(bidAskText: $bidAskText)
                Spacer()
                let isAddFunds: Bool = bidAskText
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .isEmpty
                let wornAccent: Color? = IdentitySet(
                    rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
                )?.accent
                Button {
                    //MARK: BUY / Add Funds Button
                    if isAddFunds {
                        addFunds()
                    } else {
                        action()
                    }
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(148), height: normalizeHeight(42))
                            .foregroundStyle(isAddFunds ? (wornAccent ?? Color.colorSurfaceDark3) : Color.colorSurfaceDark3)

                        Text(isAddFunds ? "Add Funds" : "BID/ASK")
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
