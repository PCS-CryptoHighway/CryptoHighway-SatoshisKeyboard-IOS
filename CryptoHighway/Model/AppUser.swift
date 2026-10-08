import Foundation

struct AppUser: Decodable, Identifiable {
    let id: String
    let username: String
    // CANLI FIX (2026-08-10): misafir satırında email NULL — zorunlu String
    // decode'u patlatıyordu (get_auth_user client.decoding ×12, S9 açılış
    // günü). Misafir gerçeği: e-posta ancak bağlanınca doğar.
    let email: String?
    let name: String?
    let createdAt: Date
    let updatedAt: Date
    let lastLoginAt: Date
    let identities: [String: [String]]?
    let provider: String
    let platform: String
    let avatarUrl: String?
    let status: Status
    let isVerified: Bool

    enum Status: String, Decodable {
        case active = "ACTIVE"
        case inactive = "INACTIVE"
        case banned = "BANNED"
    }
}



extension AppUser {
    /// Oyuncunun GÖRÜNEN adı (dil-rol K12): `name` boş/yoksa kullanıcı adı.
    /// Ayarlar profil başlığı "—" basıyordu (ad hesapta yok, kullanıcı adı var).
    var gorunenAd: String {
        let ad = name?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return ad.isEmpty ? username : ad
    }
}
