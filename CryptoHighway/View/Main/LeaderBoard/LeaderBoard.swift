//
//  LeaderBoard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct LeaderBoard: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var userVM = UserViewModel()
    let source: MainTabView.SuiteMode
    
    @State private var selectRange: String = "Select Range"
    private var selectRangeOptions: [PickerOption] {
        [
            .init(title: "Daily", action: {
                print("Daily Tapped")
                selectRange = "Daily"
                silkroadIconVisibility = false
                cryptoIconVisibility = false
            }),
            .init(title: "Weekly", action: {
                print("Weekly Tapped")
                selectRange = "Weekly"
                silkroadIconVisibility = false
                cryptoIconVisibility = false
            }),
            .init(title: "Mounthly", action: {
                print("Mounthly Tapped")
                selectRange = "Mounthly"
                silkroadIconVisibility = false
                cryptoIconVisibility = false
            })
            
        ]
    }
    
    @State private var module: String = "Module"
    @State private var silkroadIconVisibility: Bool = true
    @State private var cryptoIconVisibility: Bool = true
    private var silkroadModuleOptions: [PickerOption] {
        [
            .init(title: "MineRift", action: {
                print("MineRift tapped")
                module = "MineRift"
                silkroadIconVisibility = false
            }),
            .init(title: "FightArena", action: {
                print("FightArena tapped")
                module = "FightArena"
                silkroadIconVisibility = false
            }),
            .init(title: "Merge Fall", action: {
                print("Merge Fall tapped")
                module = "Merge Fall"
                silkroadIconVisibility = false
            }),
            .init(title: "Market PNL", action: {
                print("Market PNL tapped")
                module = "Market PNL"
                silkroadIconVisibility = false
            })
        ]
    }
    
    private var cryptoModuleOptions: [PickerOption]{
        [
            .init(title: "CryptoMarket", action: {
                print("CryptoMarket tapped")
                module = "CryptoMarket"
                cryptoIconVisibility = false
            })
        ]
    }
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                // ... Header ve ScoreHeading'den sonraki kod ...
                
                VStack(spacing: 0){
                    Header(pageName: "Leaderboard") {
                        router.pushProfile(from: source)
                    }
                    
                    ScoreHeading(leaderBoardButton: true)
                        .environmentObject(userVM)
                    
                    ZStack(alignment: .top) {
                        
                        // --- KATMAN 1: ALTTAKİ İÇERİK (LİSTE) ---
                        VStack(spacing: 0) {
                            HStack{
                                Text("Rank")
                                    .font(.dmSans(normalize(14), weight: .medium))
                                    .foregroundStyle(.colorTextMutedDark)
                                Spacer()
                                Text("Username")
                                    .font(.dmSans(normalize(14), weight: .medium))
                                    .foregroundStyle(.colorTextMutedDark)
                                Spacer()
                                Text("Score")
                                    .font(.dmSans(normalize(14), weight: .medium))
                                    .foregroundStyle(.colorTextMutedDark)
                            }
                            .padding(.top, normalizeHeight(20))
                            .padding(.bottom, normalizeHeight(10))
                            .padding(.leading, normalizeWidth(40))
                            .padding(.trailing, normalizeWidth(35))
                            
                            ScrollView(showsIndicators: false){
                                VStack(spacing: 0) {
                                    RankUserScore()
                                    RankUserScore(rank: "2")
                                    RankUserScore(rank: "3")
                                }
                                
                            }
                            .background(Color.colorSurfaceDark2)
                            .padding(.bottom, normalizeHeight(35))
                            .padding(.horizontal, normalizeWidth(16))
                        }
                        .padding(.top, normalizeHeight(60))
                        
                        
                        // --- KATMAN 2: ÜSTTEKİ FİLTRELER ---
                        HStack(alignment: .top){
                            ExpandablePicker(
                                title: selectRange,
                                iconName: "Calendar",
                                iconVisibility: $silkroadIconVisibility,
                                options: selectRangeOptions
                            )
                            
                            ExpandablePicker(
                                title: module,
                                iconName: "DiamondsFour",
                                iconVisibility: $cryptoIconVisibility,
                                options: source == .crypto ? cryptoModuleOptions : silkroadModuleOptions
                            )
                            Spacer()
                            Image(source == .crypto ? "cryptohighway" : "CaretDownFill")
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                                .foregroundStyle(.colorTextMutedDark2)
                                .padding(.vertical, normalizeHeight(7))
                                .padding(.horizontal, normalizeWidth(12))
                                .overlay(alignment: .bottom) {
                                    Rectangle()
                                        .frame(height: 1)
                                        .foregroundStyle(source == .crypto ? .colorPrimary2 : .colorPrimary1)
                                }
                        }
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
    LeaderBoard(source: .crypto)
}
