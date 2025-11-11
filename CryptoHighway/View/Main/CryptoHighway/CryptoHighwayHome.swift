//
//  CryptoHighwayHome.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoHighwayHome: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    var pageName: String = "CryptoHighway"
    @State private var selection: Int = 0
    
    
    
    
    
    var body: some View {
        GeometryReader{ geo in
            ZStack(alignment: .bottomTrailing){
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: pageName){
                        router.pushProfile(from: .crypto)
                    }
                    
                    ScoreHeading()
                    
                    VStack {
                        
                        PageTitle(title: "HighwayStores", colors: [.colorTextDark])
                            .padding(.top, normalizeHeight(12))
                          
                        HStack{
                            Avatar(imageName: "human_1", width: 25, height: 25)
                                .background(
                                    Circle()
                                        .frame(width: normalizeWidth(35), height: normalizeWidth(35))
                                        .foregroundStyle(.colorSurfaceDark4)
                                )
                            
                            UnderlineSegmentedPicker(selection: $selection, items: ["USD", "PCS"])
                                .padding(.horizontal, normalizeHeight(13))
                            
                            Button {
                                //
                            } label: {
                                Image("ArrowsDownUp")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                    .foregroundStyle(.colorTextDark)
                                    .padding(normalize(3))
                                    .background(
                                        RoundedRectangle(cornerRadius: normalize(4))
                                            .foregroundStyle(.colorSurfaceDark)
                                    )
                            }

                        }
                        .padding(.horizontal, normalizeWidth(16))
                        
                        ScrollView {
                            LazyVStack(spacing: normalizeHeight(12)) {
                                ForEach(0..<15, id: \.self) { index in
                                    Button {
                                        //MARK: Item Button
                                    } label: {
                                        HStack{
                                            Text("P1X / USDT = 1 USDT")
                                                .font(.dmSans(normalize(14), weight: .medium))
                                                .foregroundStyle(.colorTextDark)
                                            
                                            Spacer()
                                            
                                            Image("Link")
                                                .resizable()
                                                .renderingMode(.template)
                                                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                                .foregroundStyle(.colorTextDark)
                                        }
                                        .padding(.horizontal, normalize(11))
                                        .padding(.vertical, normalizeHeight(8))
                                        .background(
                                            RoundedRectangle(cornerRadius: normalize(4))
                                                .foregroundStyle(.colorSurfaceDark2)
                                        )
                                          
                                    }
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(16))
                        }
                    }
                    .padding(.top, normalizeHeight(26))
                    
                    Spacer()
                }
                
                FloatingPlusButton(color: .colorPrimary2) {
                    //MARK: Plus Action
                }
                .padding()
            }
        }
    }
}

#Preview {
    CryptoHighwayHome()
        .environmentObject(UserViewModel())
}
