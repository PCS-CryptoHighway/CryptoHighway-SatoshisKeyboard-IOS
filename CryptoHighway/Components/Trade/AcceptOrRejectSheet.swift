//
//  AcceptSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.11.2025.
//

import SwiftUI

struct AcceptOrRejectSheet: View {
    var text: String = "Do you want to accept this request?"
    var cancelAction: () -> Void = {}
    var mainAction: () -> Void = {}
    var body: some View {
        ZStack{
            Color.colorBackgroundDark
                .ignoresSafeArea()
            
            VStack(spacing: 0){
                Text(LocalizedStringKey(text))
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(32))
                
                Spacer()
                
                HStack{
                    Button {
                        hapticFeedback()
                        cancelAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorTextMutedDark2)

                            Text(AppLocale.t("trade.offer.cancel"))
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                        }
                    }
                    Spacer()
                    Button {
                        hapticFeedback()
                        mainAction()
                    } label: {
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .frame(
                                    width: normalizeWidth(160),
                                    height: normalizeHeight(40)
                                )
                                .foregroundStyle(.colorPrimary1)

                            Text(AppLocale.t("trade.offer.accept"))
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }

                }
                .padding(.horizontal, normalizeWidth(16))
                
            }
        }
        .presentationDetents([.height(normalizeHeight(140))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    AcceptOrRejectSheet()
}
