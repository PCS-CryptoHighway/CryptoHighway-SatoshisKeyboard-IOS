//
//  AvatarSelection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.09.2025.
//

import SwiftUI

struct StoryPages: View {
    @EnvironmentObject private var router: AuthFlowRouter
    
    @StateObject private var vm = AuthViewModel()
    
    @State private var selectedIndex = 0
    @State private var storyStep = 0
    @State private var username: String = ""
    
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack{
                    
                    ProgressView(value: selectedIndex == 0 ? 1 : selectedIndex == 1 ? 3 : 6, total: 6)
                        .progressViewStyle(SpacedLinearProgressStyle())
                    
                    if(selectedIndex == 0){
                        CreateUsername(username: $username)
                    }else if selectedIndex == 1{
                        AvatarSelection(username: $username, firstUserName: $username)
                    }else{
                        AnimatedStoryPages()
                    }
                    
                    
                    Spacer()
                    
                    CustomButton(title: "Continue", bgColor: .colorPrimary1, textColor: .colorBackgroundDark) {
                        //
                        if(selectedIndex == 0){
                            selectedIndex = 1
                        }else if selectedIndex == 1{
                            selectedIndex = 2
                        }else if selectedIndex == 2{
                            vm.createAuthUser(platform: "IOS", avatarUrl: "https://deneme.png", username: username){
                                let email = router.createEmail.lowercased()
                                SessionManager.shared.markEmailAsVerified(email: email)
                                // Signup flow tamamlandı
                                SessionManager.shared.completeSignupFlow()
                                router.onSignedIn()
                            } onError: { msg in
                                print("createAuthUser failed: ", msg)
                                // Hata durumunda da signup flow'u tamamla
                            }
                        }
                    }
                    .disabled(!validateUsername())
                    .opacity(!validateUsername() ? 0.5 : 1)
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
    
    private func validateUsername() -> Bool {
        if username.isEmpty {
            return false
        }
        if username.count < 6 {
            return false
        }
        return true
    }
}

#Preview {
    StoryPages()
}
