//
//  Onboarding.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct Onboarding: View {
    var firstTitle: String = "Welcome to"
    var secondTitle: String = "CryptoHighway"
    var description: String = "Ready to explore the world of investing through simulation?"
    var buttonTitle: String = "Get Started"
    var onFinished: () -> Void = { }
    var body: some View {
        ZStack {
            Color(Color.colorBackgroundDark)
            VStack{
                Image("cryptohighway")
                    .resizable()
                    .frame(width: normalizeHeight(250), height: normalizeHeight(250))
                    .scaledToFit()
                
                VStack{
                    HStack {
                        Text(LocalizedStringKey(firstTitle))
                            .font(.dmSans(32, weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                    }
                    HStack {
                        Text(LocalizedStringKey(secondTitle))
                            .font(.dmSans(32, weight: .bold))
                            .foregroundStyle(.colorPrimary1)
                        Spacer()
                    }
                    
                    HStack {
                        Text(LocalizedStringKey(description))
                            .font(.dmSans(20, weight: .medium))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(41))
                }
                .padding(.top, normalizeHeight(74))
                
                GradientButton(title: buttonTitle, gradientColors: [.colorPrimary1, .colorTextDark]) {
                    //Get Started
                    onFinished()
                }
                .padding(.top, normalizeHeight(60))
              
            }
            .padding(.horizontal, normalizeWidth(20))
        }
        .ignoresSafeArea()
    }
}

#Preview {
    Onboarding()
}
