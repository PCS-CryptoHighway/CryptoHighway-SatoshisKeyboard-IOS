//
//  PhantomLinkManager.swift
//  CryptoHighway
//
//  Phantom connect + sign akışı (TweetNaCl kullanır)
//
import Foundation
import Combine
import UIKit
import TweetNacl

final class PhantomLinkManager {
    static let shared = PhantomLinkManager()
    
    // Ephemeral dApp keypair (aynı akış boyunca sabit kalmalı)
    private(set) var dappPrivateKey: Data?
    private(set) var dappPublicKeyBase58: String?
    
    // Connect çıktıları
    private(set) var session: String?
    private(set) var walletEncryptionPublicKey: Data?
    
    // Akış eventleri
    let publicKeySubject = PassthroughSubject<String, Never>()
    let signResultSubject = PassthroughSubject<(signatureBase58: String, publicKeyBase58: String), Never>()
    
    private let phantomSchemeURL = URL(string: "phantom://")!
    private let phantomAppStoreURL = URL(string: "itms-apps://itunes.apple.com/app/id1598432977")!
    
    private init() {}
    
    func openConnectOrStore() {
        guard let connectURL = buildConnectURL() else {
            print("Connect URL üretilemedi")
            return
        }
        let app = UIApplication.shared
        if app.canOpenURL(phantomSchemeURL) {
            app.open(connectURL, options: [:], completionHandler: nil)
        } else {
            app.open(phantomAppStoreURL, options: [:], completionHandler: nil)
        }
    }
    
    // MARK: - Keypair
    func prepareEphemeralKeys() {
        if dappPrivateKey != nil { return }
        do {
            let kp = try NaclBox.keyPair()
            self.dappPrivateKey = kp.secretKey
            self.dappPublicKeyBase58 = Base58.encode(kp.publicKey)
        } catch {
            print("Failed to generate ephemeral keys: \(error)")
            self.dappPrivateKey = nil
            self.dappPublicKeyBase58 = nil
        }
    }
    
    // MARK: - Connect
    func buildConnectURL() -> URL? {
        if dappPublicKeyBase58 == nil { prepareEphemeralKeys() }
        guard let dappPubB58 = dappPublicKeyBase58 else { return nil }
        
        let appUrl = "https://cryptohighway.app"
        let redirect = "cryptohighway://phantom/connect"
        let cluster = "mainnet-beta"
        let scope = "signMessage"
        
        guard let appUrlEnc = appUrl.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let redirectEnc = redirect.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let dappEnc = dappPubB58.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        else { return nil }
        
        // phantom:// veya universal link kullanılabilir. Burada phantom:// kullanıyoruz.
        let urlStr = "phantom://v1/connect?app_url=\(appUrlEnc)&dapp_encryption_public_key=\(dappEnc)&redirect_link=\(redirectEnc)&cluster=\(cluster)&scope=\(scope)"
        print("connect using dappPubB58:", dappPubB58)
        return URL(string: urlStr)
    }
    
    // MARK: - Sign Message
    func requestSignMessage(message: String) {
        guard let session = session,
              let walletPub = walletEncryptionPublicKey,
              let dappPubB58 = dappPublicKeyBase58,
              let dappSk = dappPrivateKey else {
            print("Missing session/keys to sign")
            return
        }
        
        let messageBytes = Data(message.utf8)
        let messageB58 = Base58.encode(messageBytes)
        
        // Dokümana göre payload JSON'u
        let payload: [String: Any] = [
            "session": session,
            "message": messageB58,
            "display": "utf8" // optional ama stabilite için iyi
        ]
        guard let payloadData = try? JSONSerialization.data(withJSONObject: payload, options: []) else { return }
        
        guard let nonce = try? NaclUtil.randomBytes(count: 24) else { return }
        guard let cipher = try? NaclBox.box(message: payloadData, nonce: nonce, publicKey: walletPub, secretKey: dappSk) else {
            print("Encrypt failed")
            return
        }
        
        let payloadB58 = Base58.encode(cipher)
        let nonceB58 = Base58.encode(nonce)
        
        let redirect = "cryptohighway://phantom/sign"
        guard let redirectEnc = redirect.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let dappEnc = dappPubB58.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let payloadEnc = payloadB58.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let nonceEnc = nonceB58.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else { return }
        
        // Universal link kullan
        let urlStr = "https://phantom.app/ul/v1/signMessage?payload=\(payloadEnc)&nonce=\(nonceEnc)&dapp_encryption_public_key=\(dappEnc)&redirect_link=\(redirectEnc)"
        print("sign URL length:", urlStr.count)
        print("using dappPubB58:", dappPubB58)
        if let url = URL(string: urlStr) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    // MARK: - Callback handler
    func handleCallback(url: URL) {
        print("------- PHANTOM CALLBACK -------")
        print("Gelen URL: \(url.absoluteString)")
        print("--------------------------------")
        
        guard url.host == "phantom",
              let comps = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return }
        
        // Hata kontrolü
        if let items = comps.queryItems, items.contains(where: { $0.name == "errorCode" || $0.name == "errorMessage" || $0.name == "error" }) {
            let code = comps.queryItems?.first(where: { $0.name == "errorCode" })?.value
            let msg = comps.queryItems?.first(where: { $0.name == "errorMessage" || $0.name == "error" })?.value
            print("Phantom error: code=\(code ?? "n/a"), message=\(msg ?? "n/a")")
            return
        }
        
        switch url.path {
        case "/connect":
            handleConnectCallback(comps: comps)
        case "/sign":
            handleSignCallback(comps: comps)
        default:
            break
        }
    }
    
    private func handleConnectCallback(comps: URLComponents) {
        var dataB58: String?
        var nonceB58: String?
        var phantomPubB58: String?
        for q in comps.queryItems ?? [] {
            if q.name == "data" { dataB58 = q.value }
            if q.name == "nonce" { nonceB58 = q.value }
            if q.name == "phantom_encryption_public_key" { phantomPubB58 = q.value }
        }
        guard let dataB58, let nonceB58, let phantomPubB58 else {
            print("Missing required query params (connect)")
            return
        }
        guard let cipher = Base58.decode(dataB58),
              let nonce = Base58.decode(nonceB58),
              let walletPub = Base58.decode(phantomPubB58),
              let dappSk = dappPrivateKey else {
            print("Base58 decode failed (connect)")
            return
        }
        do {
            let plain = try NaclBox.open(message: cipher, nonce: nonce, publicKey: walletPub, secretKey: dappSk)
            guard let json = try JSONSerialization.jsonObject(with: plain, options: []) as? [String: Any] else { return }
            if let pk = json["public_key"] as? String { publicKeySubject.send(pk) }
            if let sess = json["session"] as? String { self.session = sess }
            self.walletEncryptionPublicKey = walletPub
        } catch {
            print("Decrypt failed (connect): \(error)")
        }
    }
    
    private func handleSignCallback(comps: URLComponents) {
        if let url = comps.url { print("Sign callback URL: \(url.absoluteString)") }
        
        var dataB58: String?
        var nonceB58: String?
        for q in comps.queryItems ?? [] {
            if q.name == "data" { dataB58 = q.value }
            if q.name == "nonce" { nonceB58 = q.value }
        }
        guard let dataB58, let nonceB58 else {
            print("Missing required query params (sign)")
            return
        }
        guard let cipher = Base58.decode(dataB58),
              let nonce = Base58.decode(nonceB58),
              let walletPub = walletEncryptionPublicKey,
              let dappSk = dappPrivateKey else {
            print("Base58/keys missing (sign)")
            return
        }
        do {
            let plain = try NaclBox.open(message: cipher, nonce: nonce, publicKey: walletPub, secretKey: dappSk)
            guard let json = try JSONSerialization.jsonObject(with: plain, options: []) as? [String: Any] else { return }
            if let sig = json["signature"] as? String,
               let pk = json["publicKey"] as? String {
                signResultSubject.send((signatureBase58: sig, publicKeyBase58: pk))
            } else {
                print("signature/public_key not found (sign): \(json)")
            }
        } catch {
            print("Decrypt failed (sign): \(error)")
        }
    }
}

// MARK: - Utilities
fileprivate enum NaclUtil {
    static func randomBytes(count: Int) throws -> Data {
        var data = Data(count: count)
        let status = data.withUnsafeMutableBytes { buf in
            SecRandomCopyBytes(kSecRandomDefault, count, buf.baseAddress!)
        }
        if status != errSecSuccess { throw NSError(domain: "Random", code: Int(status)) }
        return data
    }
}

// Minimal Base58 (Bitcoin alphabet)
enum Base58 {
    private static let alphabet = Array("123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz")
    
    static func encode(_ data: Data) -> String {
        let bytes = [UInt8](data)
        var zeros = 0
        var i = 0
        while i < bytes.count && bytes[i] == 0 { zeros += 1; i += 1 }
        var encoded: [UInt8] = []
        var num = bytes.map { Int($0) }
        var startAt = i
        while startAt < num.count {
            var div = 0
            var newNum: [Int] = []
            for n in num[startAt...] {
                let t = (div << 8) + n
                let q = t / 58
                div = t % 58
                if !(newNum.isEmpty && q == 0) { newNum.append(q) }
            }
            encoded.append(UInt8(alphabet[div].utf8.first!))
            num = newNum
            startAt = 0
            while startAt < num.count && num[startAt] == 0 { startAt += 1 }
        }
        for _ in 0..<zeros { encoded.append(UInt8(alphabet[0].utf8.first!)) }
        encoded.reverse()
        return String(bytes: encoded, encoding: .utf8) ?? ""
    }
    
    static func decode(_ string: String) -> Data? {
        var map = [UInt8?](repeating: nil, count: 128)
        for (i, ch) in alphabet.enumerated() { if let v = ch.utf8.first, v < 128 { map[Int(v)] = UInt8(i) } }
        var input: [UInt8] = []
        input.reserveCapacity(string.count)
        for c in string.utf8 {
            if c == 32 { continue }
            if c >= 128 { return nil }
            guard let v = map[Int(c)] else { return nil }
            input.append(v)
        }
        var zeros = 0
        var i = 0
        while i < input.count && input[i] == 0 { zeros += 1; i += 1 }
        var decoded: [UInt8] = []
        var num = input.map { Int($0) }
        var startAt = i
        while startAt < num.count {
            var div = 0
            var newNum: [Int] = []
            for n in num[startAt...] {
                let t = div * 58 + n
                let q = t >> 8
                div = t & 0xff
                if !(newNum.isEmpty && q == 0) { newNum.append(q) }
            }
            decoded.append(UInt8(div))
            num = newNum
            startAt = 0
            while startAt < num.count && num[startAt] == 0 { startAt += 1 }
        }
        for _ in 0..<zeros { decoded.append(0) }
        decoded.reverse()
        return Data(decoded)
    }
}

