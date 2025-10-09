import Combine

final class AuthFlowRouter: ObservableObject {
    @Published var forgotEmail: String = ""
    @Published var verifyEmail: String = ""
    @Published var createName: String = ""
    @Published var createEmail: String = ""
    @Published var confirmType: String = ""
    
    var onSignIn: ((Bool) -> Void)?
    var onCreateAccount: () -> Void = {}
    var onSignInWithApple: () -> Void = {}
    var onSignInWithGoogle: () -> Void = {}
    var onVerifyEmail: () -> Void = {}
    var onSignedIn: () -> Void = {}
    var onForgotPassowrd: () -> Void = {}
    var onForgotPasswordVerify: () -> Void = {}
    var onResetPassword: () -> Void = {}
    var onCreatePassword: () -> Void = {}
    var onStoryPages: () -> Void = {}
}


