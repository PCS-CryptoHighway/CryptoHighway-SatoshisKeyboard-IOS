//
//  FirebaseAuth.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 03.09.2025.
//

import Combine
import FirebaseAuth
import FirebaseMessaging
import Foundation

/// Firebase Authentication servis sınıfı.
/// Uygulamanın geri kalanında sadece bu sınıf kullanılmalı, doğrudan Firebase çağrısı yapılmamalı.
final class FirebaseAuthService {

    static let shared = FirebaseAuthService()  // Singleton kullanım için
    private init() {}

    // Kullanıcı oturumunu Combine ile yayınlayalım
    private let authStateSubject = CurrentValueSubject<User?, Never>(
        Auth.auth().currentUser
    )
    var authStatePublisher: AnyPublisher<User?, Never> {
        authStateSubject.eraseToAnyPublisher()
    }

    // MARK: - Sign Up

    func signUp(email: String, password: String) -> Future<User, Error> {
        return Future { promise in
            Auth.auth().createUser(withEmail: email, password: password) {
                result,
                error in
                if let error = error {
                    promise(.failure(error))
                } else if let user = result?.user {
                    promise(.success(user))
                    //                    self.authStateSubject.send(user)
                }
            }
        }
    }

    // MARK: - Sign In

    func signIn(email: String, password: String) -> Future<User, Error> {
        return Future { promise in
            Auth.auth().signIn(withEmail: email, password: password) {
                result,
                error in
                if let error = error {
                    promise(.failure(error))
                } else if let user = result?.user {
                    promise(.success(user))
                    self.authStateSubject.send(user)
                }
            }
        }
    }

    // MARK: - Sign Out

    func signOut() throws {
        try Auth.auth().signOut()
        authStateSubject.send(nil)
    }

    // MARK: - Password Reset

    func resetPassword(email: String) -> Future<Void, Error> {
        return Future { promise in
            Auth.auth().sendPasswordReset(withEmail: email) { error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    promise(.success(()))
                }
            }
        }
    }

    // MARK: - Delete Account

    func deleteAccount() -> Future<Void, Error> {
        return Future { promise in
            Auth.auth().currentUser?.delete { error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    self.authStateSubject.send(nil)
                    promise(.success(()))
                }
            }
        }
    }

    // MARK: - Current User

    var currentUser: User? {
        return Auth.auth().currentUser
    }

    func reloadUser() -> Future<User, Error> {
        return Future { promise in
            guard let user = Auth.auth().currentUser else {
                return promise(
                    .failure(
                        NSError(
                            domain: "FirebaseAuthService",
                            code: -1,
                            userInfo: [
                                NSLocalizedDescriptionKey: "No user logged in."
                            ]
                        )
                    )
                )
            }
            user.reload { error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    promise(.success(user))
                    self.authStateSubject.send(user)
                }
            }
        }
    }

    // MARK: - Token Management

    /// Firebase ID Token'ını asenkron olarak alır (Combine ile)
    func getTokenAsync() -> Future<String, Error> {
        return Future { promise in
            guard let user = Auth.auth().currentUser else {
                promise(
                    .failure(
                        NSError(
                            domain: "FirebaseAuthService",
                            code: 401,
                            userInfo: [
                                NSLocalizedDescriptionKey:
                                    "You need to be signed in."
                            ]
                        )
                    )
                )
                return
            }

            // FIX (audit HIGH perf/quota): her çağrıda ZORLA refresh ediyordu (14 repo +
            // 5sn polling). Firebase cache'li token'ı verir, süresi dolmaya yakınsa kendi
            // otomatik yeniler → false. (Rol/claim değişiminden sonra explicit force gerekirse
            // ayrı çağrı yapılır.)
            user.getIDTokenForcingRefresh(false) { token, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }

                guard let token = token else {
                    promise(
                        .failure(
                            NSError(
                                domain: "FirebaseAuthService",
                                code: 500,
                                userInfo: [
                                    NSLocalizedDescriptionKey:
                                        "Failed to get ID token."
                                ]
                            )
                        )
                    )
                    return
                }

                promise(.success(token))
            }
        }
    }

    /// Firebase ID Token'ını completion handler ile alır (mevcut kullanım için backward compatibility)
    func getIDToken(completion: @escaping (Result<String, Error>) -> Void) {
        var cancellables = Set<AnyCancellable>()

        getTokenAsync()
            .sink(
                receiveCompletion: { completionResult in
                    if case .failure(let error) = completionResult {
                        completion(.failure(error))
                    }
                },
                receiveValue: { token in
                    completion(.success(token))
                }
            )
            .store(in: &cancellables)
    }

    func getDeviceToken() -> Future<String, Error> {
        return Future { promise in
            Messaging.messaging().token { token, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }
                if let token = token {
                    promise(.success(token))
                } else {
                    promise(
                        .failure(
                            NSError(
                                domain: "FCM",
                                code: -1,
                                userInfo: [
                                    NSLocalizedDescriptionKey:
                                        "FCM token not found"
                                ]
                            )
                        )
                    )
                }
            }
        }
    }
    
    //MARK: Update Password
    func updatePassword(currentPassword: String, newPassword: String) -> Future<Void, Error> {
        return Future { promise in
            guard let user = Auth.auth().currentUser, let email = user.email else {
                promise(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not found"])))
                return
            }
            
            let credantial = EmailAuthProvider.credential(withEmail: email, password: currentPassword)
            
            user.reauthenticate(with: credantial) { authResult, error in
                if let error = error {
                    promise(.failure(error))
                    return
                }
                
                user.updatePassword(to: newPassword) { error in
                    if let error = error {
                        promise(.failure(error))
                    }else{
                        promise(.success(()))
                    }
                }
            }
        }
    }
    
    func reauthenticateAsync(password: String) -> Future<Void, Error>{
        return Future { promise in
            guard let user = self.currentUser, let email = user.email else {
                promise(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not found"])))
                return
            }

            let credential = EmailAuthProvider.credential(withEmail: email, password: password)

            user.reauthenticate(with: credential) { authResult, error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    promise(.success(()))
                }
            }
        }
    }

    func reauthenticate(with credential: AuthCredential) -> Future<Void, Error> {
        return Future { promise in
            guard let user = self.currentUser else {
                promise(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not found"])))
                return
            }
            user.reauthenticate(with: credential) { _, error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    promise(.success(()))
                }
            }
        }
    }

    /// Mevcut kullanıcının bağlı provider ID'lerini döner.
    /// Örnek: ["password", "apple.com", "google.com"]
    var currentUserProviderIDs: [String] {
        Auth.auth().currentUser?.providerData.map { $0.providerID } ?? []
    }
}
