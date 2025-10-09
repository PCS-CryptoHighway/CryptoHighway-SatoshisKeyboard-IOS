//
//  AnimatedStoryPages.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//

import SwiftUI

struct AnimatedStoryPages: View {
    @State private var storyStep = 0
    var body: some View {
        
        HStack {
            Spacer()
            Text("Skip")
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextDark)
                .underline()
                .padding(.top, normalizeHeight(8))
        }
        
        VStack {
            HStack {
                if storyStep >= 1 {
                    Image("story1")
                        .resizable()
                        .frame(width: normalizeWidth(175), height: normalizeHeight(160))
                        .transition(.opacity)
                }
                if storyStep >= 2 {
                    Image("story2")
                        .resizable()
                        .frame(width: normalizeWidth(175), height: normalizeHeight(160))
                        .transition(.opacity)
                }
            }
            
            if storyStep >= 3 {
                Image("story3")
                    .resizable()
                    .frame(height: normalizeHeight(160))
                    .transition(.opacity)
            }
            
            if storyStep >= 4 {
                Image("story4")
                    .resizable()
                    .frame(height: normalizeHeight(290))
                    .transition(.opacity)
            }
        }
        .padding(.top, normalizeHeight(21))
        .animation(.easeInOut, value: storyStep)
        .task {
            if storyStep == 0 {
                for i in 1...4 {
                    try? await Task.sleep(nanoseconds: 800_000_000)
                    withAnimation {
                        storyStep = i
                    }
                }
            }
        }
        
//        if (storyStep == 4){
//            CustomButton(title: "Continue", bgColor: .colorPrimary1, textColor: .colorSurfaceDark) {
//                //MARK: Next Page
//            }
//            .padding(.top, normalizeHeight(22))
//        }
    }
}

#Preview {
    AnimatedStoryPages()
}
