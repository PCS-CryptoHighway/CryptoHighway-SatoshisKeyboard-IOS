//
//  AuthOptions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct AuthOptions: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()
    var title: String = "CryptoHighway"
    var orWith: String = "or with"
    var firstText: String = "By using CryptoHighway, you agree to the"
    var secondText: String = "Terms and Privacy Policy."
    var terms: String = "Terms"
    var and: String = " and "
    var privacyPolicy: String = "Privacy Policy"
    var signIn: String = "Sign in"
    var createAccount: String = "Create a new account"
    @State private var showTermsSheet: Bool = false
    @State private var showPrivacyPolicySheet: Bool = false
    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()
            VStack {
                Image("cryptohighway")
                    .resizable()
                    .frame(
                        width: normalizeWidth(100),
                        height: normalizeWidth(100)
                    )
                    .padding(.top, normalizeHeight(127))

                Text(LocalizedStringKey(title))
                    .font(.dmSans(20, weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(54))

                CustomButton(title: signIn) {
                    router.pushSignIn()
                }
                .padding(.top, normalizeHeight(22))

                CustomButton(title: createAccount) {
                    router.pushCreateAccount()
                }
                .padding(.top, normalizeHeight(22))

                orText()
                    .padding(.top, normalizeHeight(46))

                AppleAndGoogleSquare(
                    appleAction: {
                        authVM.handleAppleSignIn(
                            onSuccess: { router.onSignedIn() },
                            onNewUser: { email, name in
                                router.createEmail = email
                                router.createName = name
                                router.pushStoryPages()
                            },
                            onError: { _ in }
                        )
                    },
                    googleAction: {
                        authVM.handleGoogleSignIn(
                            onSuccess: { router.onSignedIn() },
                            onNewUser: { email, name in
                                router.createEmail = email
                                router.createName = name
                                router.pushStoryPages()
                            },
                            onError: { _ in }
                        )
                    }
                )
                .padding(.top, normalizeHeight(42))

                TermsAndPrivacyPolicy(
                    termsAction: {
                        showTermsSheet = true
                    },
                    privacyAction: { showPrivacyPolicySheet = true }
                )
            }
            .padding(.horizontal, normalizeWidth(20))
        }
        .sheet(isPresented: $showTermsSheet) {
            TermsOfUseSheet()
        }
        .sheet(isPresented: $showPrivacyPolicySheet) {
            PrivacyPolicySheet()
        }
    }
}

#Preview {
    AuthOptions()
}
