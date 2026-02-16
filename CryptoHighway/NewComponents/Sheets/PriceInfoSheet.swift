//
//  PriceInfoSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.02.2026.
//

import SwiftUI

struct PriceInfoSheet: View {
    var rate: String = ""
    var priceImpact: String = ""
    var minReceived: String = ""
    var action: (() -> Void) = {}
    var body: some View {
        ZStack{
            Color.colorTabBar.ignoresSafeArea()
            
            VStack(spacing: 0){
                HStack{
                    Spacer()
                    Text("Price Info")
                        .foregroundStyle(.colorTextDark)
                        .font(.inter(normalize(20), weight: .bold))
                    Spacer()
                    Button {
                        action()
                    } label: {
                        Image("XThin")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextDark)
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                            .padding(normalize(8))
                            .background {
                                Circle()
                                    .foregroundStyle(Color(hex: "FFFFFF").opacity(0.05))
                            }
                    }

                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))
                
                HStack{
                    Text("Rate")
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    
                    Text(rate)
                        .foregroundStyle(.colorTextDark)
                        .font(.inter(normalize(13), weight: .semibold))
                    
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(40))
                
                HStack{
                    Text("Price Impact")
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    
                    Text(priceImpact)
                        .foregroundStyle(.colorTextDark)
                        .font(.inter(normalize(13), weight: .semibold))
                    
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text("Minimum Received")
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    
                    Text(minReceived)
                        .foregroundStyle(.colorTextDark)
                        .font(.inter(normalize(13), weight: .semibold))
                    
                }
                .padding(.horizontal, normalizeWidth(32))
                .padding(.top, normalizeHeight(16))
                
                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(216))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    PriceInfoSheet()
}
