//
//  AuthService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.09.2025.
//

import Combine
import Foundation

//MARK: Send Verification Code
struct SendVerificationCodeRequest: Encodable {
    let email: String
    /// T0-8 kayıt kapısı — 'signup' niyeti. Optional + encodeIfPresent:
    /// nil'de anahtar gövdeye HİÇ girmez, eski sunucu sözleşmesi bozulmaz.
    /// YALNIZ kayıt hunisinin İLK adımı gönderir; ForgotPassword ve
    /// SignIn-doğrulanmamış yolları göndermez (onlar kayıtlı e-postaya
    /// kod GÖNDERMEK zorundadır).
    let intent: String?
}

struct SendVerificationCodeResponse: Decodable {
    let message: String
    /// 'registered' | 'sent'. Eski sunucu bu alanı dönmez → nil = 'sent'
    /// varsayılır (kapı yalnız yeni sunucuyla çalışır, asla yanlış pozitif
    /// üretmez).
    let status: String?
}

//MARK: Confirm Code
struct ConfirmVerificationCodeRequest: Encodable {
    let code: String
    let type: String
    let email: String
}

struct ConfirmVerificationCodeResponse: Decodable {
    let resetToken: String?
    let expiresIn: Int?
    let message: String
}

//MARK: Create Auth User
struct CreateAuthUserRequest: Encodable {
    let platform: String
    /// SÖZLEŞME DÜZELTMESİ (denetim BLOKER 1) — non-optional `String` idi ve
    /// "Later" (avatarsız) yolu buraya BOŞ STRING sokuyordu. Sunucu şeması:
    ///   user.schema.ts:18 → `avatarUrl: z.string().url().optional()`
    /// `""` bir URL DEĞİLDİR → `validator(createUserSchema)` (user.route.ts:76)
    /// isteği `400 body.avatarUrl: Invalid url` ile reddeder; kayıt akışı ölür.
    /// Anahtar HİÇ gönderilmezse sunucu kendi varsayılanını yazar:
    ///   user.service.ts:29 → `avatarUrl: data.avatarUrl ?? getDefaultAvatar`
    /// Swift'in sentezlediği Encodable, Optional alan için `encodeIfPresent`
    /// üretir → `nil` olduğunda anahtar JSON gövdesine HİÇ girmez.
    let avatarUrl: String?
    let username: String
    let name: String
    let birthDate: String
}

struct CreateAuthUserResponse: Decodable {
    let data: AppUser
}

//MARK: Get Auth User
struct GetAuthUserResponse: Decodable {
    let data: AppUser
}

//MARK: Reset Password Request
struct ResetPasswordRequest: Encodable {
    let password: String
    let email: String
    let resetToken: String
}

//MARK: Update Auth User
struct UpdateAuthUserRequest: Encodable {
    let avatarUrl: String
}

//MARK: Check Username Response
struct CheckUsernameResponse: Decodable {
    let data: CheckUsernameData
    
    struct CheckUsernameData: Decodable {
        let exists: Bool
    }
}

//MARK Check username request
struct CheckUsernameRequest: Encodable {
    let username: String
}

final class AuthService {
    static let shared = AuthService()
    private let client = APIClient()
    private init() {}

    //MARK: Send Verification Code
    func sendVerificationCode(email: String, intent: String? = nil) -> AnyPublisher<
        SendVerificationCodeResponse, APIError
    > {
        let endpoint = Endpoint(path: "/auth/verifications", method: .POST)
        let body = SendVerificationCodeRequest(email: email, intent: intent)
        return client.send(endpoint, body: body)
    }

    //MARK: ConfirmVerificationCode
    func confirmVerificationCode(code: String, type: String, email: String)
        -> AnyPublisher<ConfirmVerificationCodeResponse, APIError>
    {
        let endpoint = Endpoint(
            path: "/auth/verifications/confirm",
            method: .POST
        )
        let body = ConfirmVerificationCodeRequest(
            code: code,
            type: type,
            email: email
        )
        return client.send(endpoint, body: body)
    }

    //MARK: Create Auth User
    func createAuthUser(
        platform: String,
        avatarUrl: String,
        username: String,
        name: String,
        birthDate: Date,
        bearerToken: String
    ) -> AnyPublisher<CreateAuthUserResponse, APIError> {
        let endpoint = Endpoint(path: "/users", method: .POST)
        let formatter = ISO8601DateFormatter()
        // "Later" yolu `router.selectedAvatarUrl`'i "" bırakır
        // (AvatarSelection.swift:41). Boş/whitespace = "avatar seçilmedi":
        // anahtarı GÖNDERME, sunucu `getDefaultAvatar` koysun. Akış mantığı
        // değişmedi — yalnız gövde sözleşmesi düzeltildi (çağıran imza aynı).
        let trimmedAvatarUrl = avatarUrl.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        let body = CreateAuthUserRequest(
            platform: platform,
            avatarUrl: trimmedAvatarUrl.isEmpty ? nil : trimmedAvatarUrl,
            username: username,
            name: name,
            birthDate: formatter.string(from: birthDate)
        )
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //MARK: Get Auth User
    func getAuthUser(userId: String, bearerToken: String) -> AnyPublisher<
        GetAuthUserResponse, APIError
    > {
        let endpoint = Endpoint(path: "/users/\(userId)", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }

    //Reset Password
    func resetPassword(password: String, email: String, resetToken: String)
        -> AnyPublisher<EmptyResponseBody, APIError>
    {
        let endpoint = Endpoint(path: "/auth/reset-password", method: .POST)
        let body = ResetPasswordRequest(
            password: password,
            email: email,
            resetToken: resetToken
        )
        return client.send(endpoint, body: body)
    }
    
    func updateAuthUser(avatarUrl: String, userId: String, bearerToken: String) -> AnyPublisher<GetAuthUserResponse, APIError>{
        let endpoint = Endpoint(path: "/users/\(userId)", method: .PUT)
        let body = UpdateAuthUserRequest(avatarUrl: avatarUrl)
        return client.send(
            endpoint,
            body: body,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
    
    func checkUsername(username: String) -> AnyPublisher<CheckUsernameResponse, APIError>{
        let endpoint = Endpoint(path: "/auth/check-username", method: .POST)
        let body = CheckUsernameRequest(username: username)
        return client.send(endpoint, body: body)
    }
}
