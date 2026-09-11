//
//  gorunum_slotu_probe_stub.swift
//  GÖRÜNÜM SLOTU fikstürünün STUB'ları — `IdentityAppearanceSlot.swift`in
//  ihtiyaç duyduğu üç arayüz, uygulamanın geri kalanı olmadan.
//
//  ⚠ BU DOSYA UYGULAMA KODU DEĞİLDİR ve Xcode hedefinde değildir; yalnız
//  `gorunum_slotu_fikstur_guard.py` tarafından `swiftc`ye verilir.
//
//  ⚠ STUB GERÇEK MANTIĞI TAKLİT ETMEZ. `refreshSetCompleteBridge` köprünün
//  ne YAPTIĞINI değil, ne zaman ÇAĞRILDIĞINI ve o an yürürlükte ne gördüğünü
//  kaydeder — sözleşme "köprü, yürürlük çözüldükten SONRA çağrılır"dır.
//  Gerçek köprü `SetCompletionHost.swift`te yaşar; o dosya SwiftUI/ses/
//  haptik bağımlılıkları yüzünden buraya alınmaz. Arayüz ayrışırsa (alan adı
//  değişirse) bunu yakalayan ayrı katman `xcodebuild`dir; bu fikstürün
//  kapsamı KURAL MANTIĞIDIR ([[feedback_arac_kapsami]] — kapsam varlıktan
//  ayrıdır, buraya yazıldı).
//

import Foundation

enum IdentitySet: String, CaseIterable {
    case bushido
    case tempest
    case tetsu

    /// Gerçek kodlar (`SetCompletionHost.swift` aynası) — fikstür bunları
    /// SEMBOLLE kullanır (`codes[0]`), dizeye bağlı bir iddia yoktur.
    var codes: [String] {
        switch self {
        case .bushido:
            return ["BUSHIDO_ZANSHIN_BLADE", "BUSHIDO_ENSO_BRUSH", "BUSHIDO_MUSHIN_KEYS",
                    "BUSHIDO_FUDO_EMBER", "BUSHIDO_IKKEN_TAIKO"]
        case .tempest:
            return ["TEMPEST_RAIKO_FANG", "TEMPEST_ARASHI_KEYS", "TEMPEST_KAMINARI_DRUM",
                    "TEMPEST_DENKO_COIL", "TEMPEST_SUSANOO_BANNER"]
        case .tetsu:
            return ["TETSU_ANVIL", "TETSU_HAMMER", "TETSU_CHAIN", "TETSU_BRAND", "TETSU_CORE"]
        }
    }

    // ── Köprü kaydedicisi ────────────────────────────────────────────────
    static var kopruCagrisi = 0
    static var koprununGordugu: String? = nil

    static func refreshSetCompleteBridge(items: [UserItem]) {
        kopruCagrisi += 1
        koprununGordugu = UserDefaults.standard.string(forKey: "identityAmbienceLine")
    }
}

/// `UserItem`in slotun dokunduğu alanları (`Model/UserItem.swift` aynası).
struct UserItem {
    let itemCode: String
    let quantity: Int
    let masteryCount: Int?
    let gildedAt: String?
    var origin: String? = nil

    var isGilded: Bool { gildedAt != nil }
}

extension Notification.Name {
    static let doctrineInvested = Notification.Name("doctrineInvested")
}
