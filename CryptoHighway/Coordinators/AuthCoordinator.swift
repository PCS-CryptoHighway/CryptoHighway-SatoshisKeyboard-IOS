import UIKit
import SwiftUI
import Combine

final class AuthCoordinator: Coordinator {
    let navigationController: UINavigationController
    public let router = AuthFlowRouter()
    private let session = SessionManager.shared
    
    var onAuthSucceeded: (() -> Void)?

    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }

    func start() {
        router.onSignIn = { [weak self] pushOrRoot in
            self?.showSignIn(pushOrRoot: pushOrRoot)
        }
        router.onCreateAccount = { [weak self] in
            self?.showCreateAccount()
        }
        router.onVerifyEmail = { [weak self] in
            self?.showVerifyEmail()
        }
        router.onSignInWithApple = { [weak self] in
            self?.handleApple()
        }
        router.onSignInWithGoogle = { [weak self] in
            self?.handleGoogle()
        }
        
        router.onSignedIn = { [weak self] in
            self?.notifyAuthSuccess()
        }
        
        router.onForgotPassowrd = { [weak self] in
            self?.handleForgotPassword()
        }
        
        router.onForgotPasswordVerify = { [weak self] in
            self?.handleForgotPasswordVerify()
        }
        
        router.onResetPassword = { [weak self] in
            self?.handleResetPassword()
        }
        
        router.onCreatePassword = { [weak self] in
            self?.handleCreatePassword()
        }
        
        router.onStoryPages = { [weak self] in
            self?.handleStoryPages()
        }

        let rootView = RootView()
            .environmentObject(router)
        let hosting = UIHostingController(rootView: rootView)
        navigationController.setViewControllers([hosting], animated: false)
    }

    private func showSignIn(pushOrRoot: Bool) {
        let hosting = UIHostingController(rootView: SignIn().environmentObject(router))
        if (pushOrRoot){
            navigationController.pushViewController(hosting, animated: true)
        }else{
            navigationController.setViewControllers( [hosting], animated: true)
        }
      
    }

    private func showCreateAccount() {
        let hosting = UIHostingController(rootView: CreateAccount().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }
    
    private func showVerifyEmail(){
        let hosting = UIHostingController(rootView: VerifyEmail().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }

    private func handleApple() {
        // TODO: Implement Sign in with Apple
    }

    private func handleGoogle() {
        // TODO: Implement Sign in with Google
    }
    
    private func handleForgotPassword(){
        let hosting = UIHostingController(rootView: ForgotPassword().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }
    
    private func handleForgotPasswordVerify(){
        let hosting = UIHostingController(rootView: ForgotPasswordVerify().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }
    
    private func handleResetPassword(){
        let hosting = UIHostingController(rootView: ResetPassword().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }
    
    private func handleCreatePassword(){
        let hosting = UIHostingController(rootView: CreatePassword().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }
    
    private func handleStoryPages(){
        let hosting = UIHostingController(rootView: StoryPages().environmentObject(router))
        navigationController.pushViewController(hosting, animated: true)
    }
    
    func notifyAuthSuccess() {
           onAuthSucceeded?()
       }
}


