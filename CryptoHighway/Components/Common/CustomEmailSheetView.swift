//
//  CustomSheetView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.09.2025.
//

import SwiftUI

struct CustomEmailSheetView: View {
    
    var firstText: String = "Check your email"
    @Binding var email: String
    var onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()
            VStack{
                HStack{
                    Spacer()
                    Button {
                        onDismiss()
                    } label: {
                        Image("XThin")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                            .foregroundStyle(.colorTextDark)
                    }
                }
                .padding(.bottom, normalizeHeight(17))
                Image("sendMail")
                    .resizable()
                    .frame(width: normalizeWidth(150), height: normalizeWidth(150))
                
                Text(LocalizedStringKey(firstText))
                    .font(.dmSans(normalize(20), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(40))
                
                Text("We've sent a verification code to")
                    .font(.dmSans(normalize(20), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(40))
                
                Text(email)
                    .font(.dmSans(normalize(20), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.height(normalizeHeight(510))])
    }
}
