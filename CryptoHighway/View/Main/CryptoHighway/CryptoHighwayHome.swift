//
//  CryptoHighwayHome.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoHighwayHome: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var userVM = UserViewModel()
    var pageName: String = "CryptoHighway"
    var pageTitle: String = "Time Machine"
    
    @State private var currentTime = Date()
    @State private var selection: Int = 0
    
    
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }
    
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
                        .environmentObject(userVM)
                    
                    VStack {
                        PageTitle(title: pageTitle, colors: [.colorPrimary2, .colorTextDark], horizontal: true)
                        
                        HStack{
                            Text("Daily USDT: 348/625")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                            
                            Image("ClockClockwise")
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                                .foregroundStyle(.colorTextDark)
                            
                            Text(timeFormatter.string(from: currentTime))
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                        }
                        .padding(.top, normalizeHeight(6))
                        
                        ZStack {
                            Image("cta3")
                                .padding(.top, normalizeHeight(9))
                            
                            VStack{
                                Text("SELL")
                                    .font(.dmSans(normalize(12), weight: .medium))
                                    .foregroundStyle(LinearGradient(colors: [.colorPrimary2, .colorTextDark], startPoint: .leading, endPoint: .trailing))
                                
                                Text("P1XUSDT")
                                    .font(.dmSans(normalize(8), weight: .medium))
                                    .foregroundStyle(LinearGradient(colors: [.colorPrimary2, .colorTextDark], startPoint: .leading, endPoint: .trailing))
                            }
                            .padding(.top, normalizeHeight(3))
                        }
                        
                        Text("Total Shared: 40.000 USDT")
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                            .padding(.top, normalizeHeight(9))
                        
                        HStack (spacing: 0){
                            Text("System P1X:")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeHeight(9))
                            
                            Text(" 2.800.000.000 / 2.8B")
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(LinearGradient(colors: [.colorPrimary2, .colorTextDark], startPoint: .leading, endPoint: .trailing))
                                .padding(.top, normalizeHeight(9))
                        }
                        
                        PageTitle(title: "HighwayStores", colors: [.colorTextDark])
                            .padding(.top, normalizeHeight(26))
                          
                        HStack{
                            Avatar(imageName: "human_1", width: 25, height: 25)
                                .background(
                                    Circle()
                                        .frame(width: normalizeWidth(35), height: normalizeWidth(35))
                                        .foregroundStyle(.colorSurfaceDark4)
                                )
                            
                            UnderlineSegmentedPicker(selection: $selection, items: ["USD", "PCS", "USDT", "P1X"])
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
                
                Button {
                    //
                } label: {
                    Image("PlusIcon")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorBackgroundDark)
                        .background(
                            Circle()
                                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                                .foregroundStyle(.colorPrimary2)
                        )
                }
                .padding()
            }
        }
        .onAppear {
            Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                currentTime = Date()
            }
        }
    }
}

#Preview {
    CryptoHighwayHome()
}
