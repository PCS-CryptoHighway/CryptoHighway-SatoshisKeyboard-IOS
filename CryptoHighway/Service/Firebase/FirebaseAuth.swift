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

    // MARK: - Boş sonuç koruması

    /// SESSİZ ASILMA (denetim bulgusu 2026-08-05): `createUser`/`signIn`
    /// callback'i `error == nil` VE `result == nil` ile de dönebilir (SDK'nın
    /// sözleşmesi ikisinin de opsiyonel olmasıdır). O dalda `promise` HİÇ
    /// çağrılmıyordu; `Future` sonsuza dek beklemede kalıyor, `sink`'in
    /// completion'ı gelmiyor ve `isLoading` sonsuza kadar `true` kalıyordu.
    /// Kullanıcı dönen spinner'a bakıyor, hata da görmüyor, ilerleyemiyor da —
    /// tek çıkış uygulamayı öldürmek. Artık her dal MUTLAKA bir sonuç üretir.
    ///
    /// NEDEN GENEL NSError: `ErrorMapper` bilinmeyen hatayı zaten
    /// "errors.auth.unknown" anahtarına düşürüyor (EN+TR mevcut) — yeni bir
    /// kullanıcı metni icat etmeye gerek yok, mevcut sözlük kullanılır.
    private static func emptyAuthResultError() -> NSError {
        NSError(
            domain: "FirebaseAuthService",
            code: 500,
            userInfo: [
                NSLocalizedDescriptionKey: "Auth result was empty."
            ]
        )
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
                } else {
                    // Sunucuya raporla: bu dal bugüne dek GÖRÜNMEZDİ; kaç kez
                    // olduğunu ancak ölçerek bilebiliriz.
                    AuthTelemetry.shared.report(
                        .firebaseSignUp,
                        code: "client.empty_auth_result",
                        provider: "password"
                    )
                    promise(.failure(Self.emptyAuthResultError()))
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
                } else {
                    AuthTelemetry.shared.report(
                        .firebaseSignIn,
                        code: "client.empty_auth_result",
                        provider: "password"
                    )
                    promise(.failure(Self.emptyAuthResultError()))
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

    /// ID token'ın TEK kaynağı — hem Combine hem completion sarmalayıcısı
    /// bunu çağırır. `completion` her dalda tam bir kez çalışır.
    private func fetchIDToken(
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        guard let user = Auth.auth().currentUser else {
            completion(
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
                completion(.failure(error))
                return
            }

            guard let token = token else {
                completion(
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

            completion(.success(token))
        }
    }

    /// Firebase ID Token'ını asenkron olarak alır (Combine ile)
    func getTokenAsync() -> Future<String, Error> {
        // `self` singleton (`shared`) — güçlü yakalama döngü üretmez.
        return Future { promise in
            self.fetchIDToken(completion: promise)
        }
    }

    /// Firebase ID Token'ını completion handler ile alır (mevcut kullanım için backward compatibility)
    ///
    /// KARA DELİK (denetim bulgusu 2026-08-05): burada `var cancellables =
    /// Set<AnyCancellable>()` YEREL bir değişkendi. Fonksiyon dönünce set yok
    /// oluyor, `AnyCancellable.deinit` abonelığı İPTAL ediyor ve `completion`
    /// hiç çağrılmayabiliyordu — çağıran taraf sonsuza dek bekler (sessiz
    /// kilit). Bugün kayıt hunisinde bu yol kullanılmıyor, ama ilk kullanan
    /// ekran aynı kilidi üretirdi. Çözüm sınıf düzeyinde bir abonelik tutmak
    /// DEĞİL (o da eşzamanlı çağrılarda birbirini ezerdi): Combine köprüsü
    /// tamamen kaldırıldı, doğrudan callback API'si çağrılıyor.
    func getIDToken(completion: @escaping (Result<String, Error>) -> Void) {
        fetchIDToken(completion: completion)
    }

    /// E-POSTA DOĞRULAMA DURUMUNU **SUNUCUNUN GÖRECEĞİ** HÂLE GETİRİR
    /// (2026-08-21, envanter [85]/[109]).
    ///
    /// `fetchIDToken` yukarıda BİLEREK `forceRefresh: false` kullanıyor (audit
    /// HIGH perf/quota fix'i) ve kendi yorumu şunu yazıyor: *"Rol/claim
    /// değişiminden sonra explicit force gerekirse **ayrı çağrı yapılır**."*
    /// O ayrı çağrı bugüne dek YAZILMAMIŞTI — ve onsuz doğrulama zinciri
    /// sessizce kopuyordu:
    ///
    ///   1. Oyuncu doğrulama bağlantısına tıklar → Firebase `email_verified`
    ///      claim'ini TRUE yapar.
    ///   2. Ama elimizdeki ID token hâlâ ESKİ claim'i taşır (1 saate kadar).
    ///   3. Sunucu `isVerified`i tam o claim'den türetiyor
    ///      (`user.mapper.ts`: `isVerified: user.email_verified ?? false`).
    ///   4. Sonuç: oyuncu tıklar, döner ve HÂLÂ "doğrulanmamış" görür.
    ///
    /// Bu fonksiyon zinciri kapatır: önce `reload()` (Firebase'in kendi
    /// kullanıcı kaydını tazeler), sonra **zorla** token yeniler ki bir
    /// sonraki istek yeni claim'le gitsin. Döndürdüğü değer Firebase'in
    /// TAZE `isEmailVerified`ıdır; backend `isVerified`i çağıran taraf
    /// `getAuthUser(forceRefresh: true)` ile ayrıca tazeler.
    ///
    /// ⚠ ÖLÇÜM SINIRI: e-postanın GERÇEKTEN teslim edildiği burada
    /// doğrulanamaz (SMTP tarafı; bkz. canlı raporun D1-D3 mail hattı).
    /// Bu fonksiyon yalnız "tıklandıysa uygulama görür"ü garanti eder.
    func refreshEmailVerification(completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let user = Auth.auth().currentUser else {
            completion(.failure(NSError(
                domain: "FirebaseAuthService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "You need to be signed in."]
            )))
            return
        }
        user.reload { error in
            if let error {
                completion(.failure(error))
                return
            }
            // ⚠ `forcingRefresh: true` ŞART — cache'li token eski claim'i taşır
            // ve sunucu tam o claim'i okur. `false` ile bu fonksiyon hiçbir
            // şey yapmamış olurdu (sessiz no-op).
            user.getIDTokenForcingRefresh(true) { _, tokenError in
                if let tokenError {
                    completion(.failure(tokenError))
                    return
                }
                completion(.success(Auth.auth().currentUser?.isEmailVerified ?? false))
            }
        }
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
    
    /// MİSAFİR S7 (§1 Adım 7) — anonim oturuma e-posta/parola kimliği bağlar.
    /// `link(with:)` uid'i KORUR: bearer-token yolu ve uid-anahtarlı önbellek
    /// bozulmaz (invalidateAll gerekmez, forceRefresh yeter).
    func linkEmailCredential(email: String, password: String) -> Future<Void, Error> {
        return Future { promise in
            guard let user = self.currentUser else {
                promise(.failure(NSError(domain: "Auth", code: -1, userInfo: [NSLocalizedDescriptionKey: "User not found"])))
                return
            }
            let credential = EmailAuthProvider.credential(withEmail: email, password: password)
            user.link(with: credential) { _, error in
                if let error = error {
                    promise(.failure(error))
                } else {
                    promise(.success(()))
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
