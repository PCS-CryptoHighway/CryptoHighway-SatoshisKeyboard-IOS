//
//  MineRift.swift
//  CryptoHighway
//
//  Created by Assistant on 3.09.2025.
//

import SwiftUI

struct MineRift: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var userVM = UserViewModel()
    @State private var selectedIndex: Int = 0
    @State private var selection: Int = 0
    @State private var selectedBodyImageName: String? = nil
    @State private var selectedAvatarImageName: String? = nil
    @State private var selectedControllerName: String? = nil
    @State private var showBodiesAndChips = false
    
    var pageName: String = "MineRift"
    
    var body: some View {
        GeometryReader{ geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    Header(pageName: pageName){
                        router.pushProfile(from: .gaming)
                    }
                    
                    ScoreHeading()
                        .environmentObject(userVM)
                    
                    TabView(selection: $selectedIndex){
                        MineRiftFirstPage(
                            selectedBodyImageName: selectedBodyImageName,
                            selectedAvatarImageName: selectedAvatarImageName,
                            robotAction:{
                                selectedIndex = 1
                            },
                            gearAction: {
                                selectedIndex = 1
                            },
                            imageAction: {
                                selectedIndex = 2
                            }
                        )
                        .tag(0)
                        MineRiftSecondPage(
                            selectedBodyImageName: selectedBodyImageName,
                            selectedAvatarImageName: selectedAvatarImageName,
                            selectedControllerImageName: selectedControllerName,
                            arrowAction: {
                                selectedIndex = 0
                            },
                            onImageTap: {
                                showBodiesAndChips = true
                                selection = 0
                            },
                            onAvatarTap: {
                                showBodiesAndChips = true
                                selection = 1
                            }
                        )
                        .tag(1)
                        MineRiftGameOptions(
                            selectedBoydImageName: selectedBodyImageName,
                            selectedAvatarImageName: selectedAvatarImageName,
                            arrowAction: {
                            selectedIndex = 0
                        })
                        .tag(2)
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .onAppear {
                        UIScrollView.appearance().isScrollEnabled = false
                    }
                    Spacer()
                }
                .sheet(isPresented: $showBodiesAndChips) {
                    BodiesAndChips(selection: $selection, onImageSelect: { name in
                        selectedBodyImageName = name
                        withAnimation{
                            showBodiesAndChips = false
                            selectedIndex = 1
                        }
                    }, onAvatarSelect: { name in
                        selectedAvatarImageName = name
                        withAnimation{
                            showBodiesAndChips = false
                            selectedIndex = 1
                        }
                    }, onControllerSelect: { name in
                        selectedControllerName = name
                        withAnimation {
                            showBodiesAndChips = false
                            selectedIndex = 1
                        }
                    }
                    )
                }
                
            }
        }
    }
}

#Preview {
    MineRift()
}
