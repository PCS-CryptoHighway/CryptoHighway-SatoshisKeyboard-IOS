//
//  VerificationStore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.09.2025.
//

import Foundation

/// Kullanıcıların e-posta doğrulama durumunu yerel olarak saklayan servis
struct VerificationStatus {
    let email: String
    let verified: Bool
    let timestamp: Date
}

final class VerificationStore {
    static let shared = VerificationStore()
    
    private let userDefaults = UserDefaults.standard
    private let verificationKey = "EmailVerificationStatus"
    
    private init() {}
    
    /// Belirli bir email için doğrulama durumunu kaydet
    func save(_ status: VerificationStatus) {
        var allStatuses = loadAll()
        allStatuses[status.email.lowercased()] = status
        
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(allStatuses) {
            userDefaults.set(encoded, forKey: verificationKey)
        }
    }
    
    /// Belirli bir email için doğrulama durumunu yükle
    func load(email: String) -> VerificationStatus? {
        let allStatuses = loadAll()
        return allStatuses[email.lowercased()]
    }
    
    /// Belirli bir email için doğrulama durumunu sil
    func remove(email: String) {
        var allStatuses = loadAll()
        allStatuses.removeValue(forKey: email.lowercased())
        
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(allStatuses) {
            userDefaults.set(encoded, forKey: verificationKey)
        }
    }
    
    /// Tüm doğrulama durumlarını temizle
    func clearAll() {
        userDefaults.removeObject(forKey: verificationKey)
    }
    
    /// Tüm kayıtlı doğrulama durumlarını yükle
    private func loadAll() -> [String: VerificationStatus] {
        guard let data = userDefaults.data(forKey: verificationKey),
              let decoded = try? JSONDecoder().decode([String: VerificationStatus].self, from: data) else {
            return [:]
        }
        return decoded
    }
}

// MARK: - VerificationStatus Codable
extension VerificationStatus: Codable {}

