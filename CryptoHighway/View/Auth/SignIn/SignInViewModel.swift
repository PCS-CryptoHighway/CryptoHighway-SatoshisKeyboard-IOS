//
//  SignInViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.12.2025.
//

import Foundation
import SwiftUI

@MainActor
final class SignInViewModel: ObservableObject {

    @Published var authRememberMe: Bool = false
    @Published var showAlert: Bool = false

    var navigationTitle: String = "CryptoHighway"
    var emailPlaceholder: String = "Email"
    var rememberMe: String = "Remember Me"
    var forgotPassword: String = "Forgot Password?"
    var signIn: String = "Sign In"

}
