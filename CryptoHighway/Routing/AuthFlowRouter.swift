import Combine
import SwiftUI

final class AuthFlowRouter: ObservableObject {
    @Published var path = NavigationPath()
    @Published var forgotEmail: String = ""
    @Published var verifyEmail: String = ""
    @Published var createName: String = ""
    @Published var createEmail: String = ""
    @Published var confirmType: String = ""
    @Published var resetToken: String = ""
    
    enum Screen: Hashable {
        case signIn
        case createAccount
        case verifyEmail
        case forgotPassword
        case forgotPasswordVerify
        case resetPassword
        case createPassword
        case storyPages
    }
    
    var onSignedIn: () -> Void = {}
    var onSignupStarted: () -> Void = {}
    
    func pushSignIn() { path.append(Screen.signIn) }
    func pushCreateAccount() { path.append(Screen.createAccount) }
    func pushVerifyEmail() { path.append(Screen.verifyEmail) }
    func pushForgotPassword() { path.append(Screen.forgotPassword) }
    func pushForgotPasswordVerify() { path.append(Screen.forgotPasswordVerify) }
    func pushResetPassword() { path.append(Screen.resetPassword) }
    func pushCreatePassword() {
        onSignupStarted()
        path.append(Screen.createPassword)
    }
    func pushStoryPages() { path.append(Screen.storyPages) }
    
    func pop() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path = .init() }
    
    func returnToSignIn(){
        var newPath = NavigationPath()
        newPath.append(Screen.signIn)
        
        var transaction = Transaction()
        transaction.disablesAnimations = true
        
        withTransaction(transaction) {
            self.path = newPath
        }
    }
    
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        switch screen {
        case .signIn:
            SignIn()
                .navigationBarBackButtonHidden()
        case .createAccount:
            CreateAccount()
                .navigationBarBackButtonHidden()
        case .verifyEmail:
            VerifyEmail()
                .navigationBarBackButtonHidden()
        case .forgotPassword:
            ForgotPassword()
                .navigationBarBackButtonHidden()
        case .forgotPasswordVerify:
            ForgotPasswordVerify()
                .navigationBarBackButtonHidden()
        case .resetPassword:
            ResetPassword()
                .navigationBarBackButtonHidden()
        case .createPassword:
            CreatePassword()
                .navigationBarBackButtonHidden()
        case .storyPages:
            StoryPages()
                .navigationBarBackButtonHidden()
        }
    }
}


