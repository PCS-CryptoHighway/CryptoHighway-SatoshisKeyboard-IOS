//
//  AuthService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.09.2025.
//

import Foundation
import Combine


//MARK: Send Verification Code
struct SendVerificationCodeRequest: Encodable {
    let email: String
}

struct SendVerificationCodeResponse: Decodable {
    let message: String
}

//MARK: Confirm Code
struct ConfirmVerificationCodeRequest: Encodable{
    let code: String
    let type: String
    let email: String
}

struct ConfirmVerificationCodeResponse: Decodable{
    let message: String
}

//MARK: Create Auth User
struct CreateAuthUserRequest: Encodable{
    let platform: String
    let avatarUrl: String
    let username: String
}

struct CreateAuthUserResponse: Decodable{
    let message: String
    let resetToken: String?
}

final class AuthService {
    static let shared = AuthService()
    private let client = APIClient()
    private init () {}
    
    func sendVerificationCode(email: String) -> AnyPublisher<SendVerificationCodeResponse, APIError>{
        let endpoint = Endpoint(path: "/auth/verifications", method: .POST)
        let body = SendVerificationCodeRequest(email: email)
        return client.send(endpoint, body: body)
    }
    
    func confirmVerificationCode(code: String, type: String, email: String) -> AnyPublisher<ConfirmVerificationCodeResponse, APIError>{
        let endpoint = Endpoint(path: "/auth/verifications/confirm", method: .POST)
        let body = ConfirmVerificationCodeRequest(code: code, type: type, email: email)
        return client.send(endpoint, body: body)
    }
    
    func createAuthUser(platform: String, avatarUrl: String, username: String, bearerToken: String) -> AnyPublisher<AppUser, APIError>{
        let endpoint = Endpoint(path: "/users", method: .POST)
        let body = CreateAuthUserRequest(platform: platform, avatarUrl: avatarUrl, username: username)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
