//
//  SignalView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct Signal: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var userVM = UserViewModel()
    var pageName: String = "Signal"
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: pageName){
                        router.pushProfile(from: .crypto)
                    }
                    
                    ScoreHeading()
                        .environmentObject(userVM)
                    
                    PositionCard(
                        positionName: "Bull",
                        imageName: "Check",
                        firstSpotPercentage: "%22",
                        firstSpotText: "Spot $BTC",
                        secondSpotPercentage: "%18",
                        secondSpotText: "Spot $ETH",
                        cashPercentage: "%60",
                        cashText: "Cash $"
                    )
                    .padding(.top, normalizeHeight(16))
                    
                    //MARK: Current Market and Charts
                    ScrollView(showsIndicators: false){
                        VStack(spacing: 0){
                            HStack(spacing: normalizeWidth(16)){
                                Text("Current Market")
                                    .font(.dmSans(normalize(16), weight: .bold))
                                    .foregroundStyle(.colorTextDark)
                                
                                HStack(spacing: normalizeWidth(4)) {
                                    Text("Mean Reverting")
                                        .font(.dmSans(normalize(14), weight: .regular))
                                        .foregroundStyle(.colorError)
                                    
                                    Image("XThin")
                                        .resizable()
                                        .renderingMode(.template)
                                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                                        .foregroundStyle(.colorError)
                                }
                                
                                Image("Info")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                    .foregroundStyle(.colorSurfaceDark4)
                                    .padding(.leading, normalizeWidth(11))
                            }
                            .padding(.trailing, normalizeWidth(10))
                            .padding(.leading, normalizeWidth(40))
                            .padding(.vertical, normalizeHeight(10))
                            
                            Text("NO TREND")
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeHeight(20))
                            
                            ZStack(alignment: .center){
                                Image("signalArrow")
                                CenterZeroBar(
                                    width: normalizeWidth(180),
                                    height: normalizeHeight(20),
                                    amount: 0.75,
                                    direction: .right
                                )
                                .padding(.bottom, normalizeHeight(20))
                                Image("arrowValues")
                            }
                            .padding(.top, normalizeHeight(24))
                            
                            HStack {
                                Text("Medium Term Probability: ")
                                    .font(.dmSans(normalize(14), weight: .bold))
                                    .foregroundStyle(.colorTextDark)
                                
                                Text("Positive & +ROC")
                                    .font(.dmSans(normalize(14), weight: .regular))
                                    .foregroundStyle(.colorTextMutedDark)
                            }
                            .padding(.top, normalizeHeight(35))
                            
                            ZStack{
                                // Visual ring
                                RingChart(rightProgress: 0.2, leftProgress: 0.0)
                                Text("MTPI")
                                    .font(.dmSans(normalize(12), weight: .regular))
                                    .foregroundStyle(.colorTextDark)
                            }
                            .padding(.top, normalizeHeight(24))
                            
                            HStack {
                                Text("Long Term Probability: ")
                                    .font(.dmSans(normalize(14), weight: .bold))
                                    .foregroundStyle(.colorTextDark)
                                
                                Text("Positive & Normal")
                                    .font(.dmSans(normalize(14), weight: .regular))
                                    .foregroundStyle(.colorTextMutedDark)
                            }
                            .padding(.top, normalizeHeight(35))
                            
                            ZStack(alignment: .center){
                                // Visual ring
                                RingChart(rightProgress: 0.0, leftProgress: 0.2)
                                Text("LTPI")
                                    .font(.dmSans(normalize(12), weight: .regular))
                                    .foregroundStyle(.colorTextDark)
                            }
                            .padding(.top, normalizeHeight(24))
                            .padding(.bottom, normalizeHeight(15))
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                        .padding(.top, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                    }
                  
                    Spacer()
                }
            }
        }
    }
}

#Preview {
    Signal()
}
