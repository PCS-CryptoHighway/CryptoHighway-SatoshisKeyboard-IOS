//
//  Friends.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct Friends: View {
    @EnvironmentObject private var router: MainFlowRouter
    @State private var showDeleteSuccess: Bool = true
    var body: some View {
        GeometryReader { geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: "Friends") {
                        router.pop()
                    }
                    
                    ScoreHeading()
                    
                    ArrowLeft {
                        router.pop()
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                    
                    ScrollView(showsIndicators: false){
                        LazyVStack(spacing: normalizeHeight(8)){
                            ForEach(0..<3, id: \.self) { _ in
                                FriendsDetailItem {
                                    showDeleteSuccess = true
                                }
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(16))
                    
                    Spacer()
                    
                }
            }
            .sheet(isPresented: $showDeleteSuccess) {
                ZStack{
                    Color.colorSurfaceDark
                        .ignoresSafeArea()
                    
                    VStack(spacing: 0) {
                        Image("success-2")
                            .resizable()
                            .frame(width: normalizeWidth(48), height: normalizeWidth(48))
                            .padding(.top, normalizeHeight(52))
                        
                        Text("Removed from your friends list.")
                            .font(.dmSans(normalize(16), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.top, normalizeHeight(12))
                        Spacer()
                    }
                }
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(212))])
            }
        }
    }
}

#Preview {
    Friends()
}
