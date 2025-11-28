//
//  PositionCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.09.2025.
//

import SwiftUI

struct SignalPositionCard: View {
    var positionName: String
    var imageName: String
    var firstSpotPercentage: String
    var firstSpotText: String
    var secondSpotPercentage: String
    var secondSpotText: String
    var cashPercentage: String
    var cashText: String
    var applySignal: () -> Void = {}
    var body: some View {
        VStack(spacing: 0){
            HStack(spacing: normalizeWidth(16)){
                Text("True Position")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                HStack(spacing: 0) {
                    Text(positionName)
                        .font(.dmSans(normalize(14), weight: .regular))
                        .foregroundStyle(.colorPrimary1)
                    
                    Image(imageName)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                        .foregroundStyle(.colorPrimary1)
                }
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(60))
            .background(
                RoundedRectangle(cornerRadius: normalize(2))
                    .foregroundStyle(.colorSurfaceDark)
            )
            
            HStack(spacing: normalizeWidth(16)){
                Text(firstSpotPercentage)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                
                Text(firstSpotText)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.top, normalizeHeight(12))
            
            HStack(spacing: normalizeWidth(16)){
                Text(secondSpotPercentage)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                
                Text(secondSpotText)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.top, normalizeHeight(12))
            
            HStack(spacing: normalizeWidth(16)){
                Text(cashPercentage)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                
                Text(cashText)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(16))
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(2))
                .foregroundStyle(.colorSurfaceDark.opacity(0.5))
        )
        .overlay(alignment: .bottomTrailing) {
            Button {
                //Signal Apply
                applySignal()
            } label: {
                Image("Play")
                    .resizable()
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    .background{
                        Circle()
                            .frame(width: normalizeWidth(32), height: normalizeWidth(32))
                            .foregroundStyle(.colorPrimary1)
                    }
                    .padding()
            }

        }
    }
}

#Preview {
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
        SignalPositionCard(positionName: "Bull", imageName: "Check", firstSpotPercentage: "%22", firstSpotText: "Spot $BTC", secondSpotPercentage: "%18", secondSpotText: "Spot $ETH", cashPercentage: "%69", cashText: "Cash $")
    }
}
