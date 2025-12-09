//
//  HarvestSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.12.2025.
//

import SwiftUI

struct InfoCloseSheet: View {
    var action: () -> Void = { }
    var body: some View {
        ZStack{
            Color.colorBackgroundDark
                .ignoresSafeArea()
            
                VStack(spacing: 0){
                    Text("Harvest Profits")
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(32))
                    
                    Text("No profits available to harvest right now.")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(32))
                    
                    CustomButton(title: "Close", bgColor: .colorPrimary1, textColor: .colorBackgroundDark) {
                        action()
                    }
                    .padding(.top, normalizeHeight(30))
                    
                    Spacer()
                }
        }
        .presentationDetents([.height(normalizeHeight(200))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    @Previewable @State var show = true
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        InfoCloseSheet()
    }
}
