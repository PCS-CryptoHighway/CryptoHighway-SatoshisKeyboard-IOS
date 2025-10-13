// WalletLinkFlow.swift

import Foundation
import Combine

final class WalletLinkFlow {
    static let shared = WalletLinkFlow()
    private var cancellables = Set<AnyCancellable>()
    
    // ViewModel'e erişim için bir referans oluşturalım.
    // Bu, genellikle dependency injection ile yapılır ama şimdilik basit tutalım.
    private let walletViewModel = WalletViewModel()

    private init() {
        // 1) publicKey geldiğinde 'createChallenge' isteği at
        let challengePublisher = PhantomLinkManager.shared.publicKeySubject
            .flatMap { publicKey -> AnyPublisher<(CreateChallengeResponse, String), Error> in
                FirebaseAuthService.shared.getTokenAsync()
                    .mapError { $0 as Error }
                    .flatMap { token in
                        WalletService.shared.createChallenge(publicKey: publicKey, provider: "PHANTOM", bearerToken: token)
                            .map { response in (response, publicKey) } // public key'i de sonraki adıma taşı
                            .mapError { $0 as Error }
                    }
                    .eraseToAnyPublisher()
            }
            .share() // Bu publisher'ı birden fazla yerde kullanmak için

        // 2) 'createChallenge' cevabı geldiğinde mesajı imzalat
        challengePublisher
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case let .failure(err) = completion {
                    print("createChallenge failed: \(err.localizedDescription)")
                }
            } receiveValue: { (resp, _) in // publicKey'i burada kullanmıyoruz, sadece taşıdık
                let message = resp.data.message
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    PhantomLinkManager.shared.requestSignMessage(message: message)
                }
            }
            .store(in: &cancellables)
        
        // --- DEĞİŞİKLİK BURADA ---
        // 3) İmza sonucu geldiğinde, 'challenge' bilgisiyle birleştir ve 'link' fonksiyonunu çağır
        let signaturePublisher = PhantomLinkManager.shared.signResultSubject
            .receive(on: DispatchQueue.main)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
        
        Publishers.CombineLatest(challengePublisher, signaturePublisher)
            .sink { completion in
                if case let .failure(err) = completion {
                    print("CombineLatest (challenge & signature) failed: \(err.localizedDescription)")
                }
            } receiveValue: { (challengeResult, signResult) in
                
                let (challengeResponse, _) = challengeResult
                let (signature, publicKey) = signResult
                
                // Gerekli tüm bilgilere sahibiz!
                let challengeId = challengeResponse.data.challengeId // Modelinizde 'id' olmalı
              
                guard let signatureB64 = self.signatureBase58ToBase64(signature) else {
                    print("Bad signature base58 → base64 convert")
                    return
                }
                
                print("✅ İmza alındı, şimdi link fonksiyonu çağrılıyor...")
                print("Challenge ID: \(challengeId)")
                print("Public Key: \(publicKey)")
                print("Signature: \(signature)")

                // WalletViewModel'deki link fonksiyonunu çağır
                self.walletViewModel.link(
                    challengeId: challengeId,
                    publicKey: publicKey,
                    signature: signatureB64,
                    provider: "PHANTOM"
                ) {
                    print("🎉 Cüzdan bağlama akışı başarıyla tamamlandı!")
                    // Burada kullanıcıyı başarılı ekranına yönlendirebilirsiniz.
                }
            }
            .store(in: &cancellables)
    }
    
    fileprivate func signatureBase58ToBase64(_ sigB58: String) -> String? {
        guard let bytes = Base58.decode(sigB58) else { return nil }
        return bytes.base64EncodedString()
    }

}


