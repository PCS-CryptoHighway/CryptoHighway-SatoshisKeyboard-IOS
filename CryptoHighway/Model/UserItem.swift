//
//  UserItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import Foundation

struct UserItem: Codable, Identifiable {
    let id: String
    let userId: String
    let itemId: String
    let itemCode: String
    let quantity: Int
    let availableQuantity: Int
    let level: Int
    let consumable: Bool
    let name: String
    let description: String
    let imageUrl: String
    let createdAt: String?
    /// Veteran yaldızlama — item takılıyken tamamlanan Omegatsu chain sayısı
    /// (kozmetik; kullanımla kazanılır, satılamaz).
    let masteryCount: Int?
    let gildedAt: String?

    /// Kopyanın KÖKENİ — `"EARNED"` | `"PURCHASE"` (sunucu: GEREK-1353).
    ///
    /// ⚠ OPSİYONEL ve bu KASITLI: alan sunucuya 2026-08-27'de eklendi;
    /// zorunlu yapılsaydı eski bir cevap gövdesi decode'u KOMPLE düşürür ve
    /// envanter boş görünürdü. Eksik alan "bilinmiyor"dur, "yok" değil.
    /// 🔴 `var` — ve bu bir DÜZELTMENİN sonucu, tercih değil.
    ///
    /// Önce `let origin: String? = nil` yazdım: BUILD SUCCEEDED verdi ama
    /// derleyici uyardı — *"immutable property will not be decoded because
    /// it is declared with an initial value which cannot be overwritten"*.
    /// Yani alan sunucudan **HİÇ OKUNMAYACAKTI**: `origin` daima `nil`
    /// kalır, `giftable` daima `true` döner ve tüm görünürlük özelliği
    /// SESSİZCE ölürdü. Build yeşil, özellik yok — [[feedback_vakum_basari]].
    ///
    /// `var` + varsayılan: memberwise init'i kırmaz (elle `UserItem(...)`
    /// kuran çağrı yerleri var — ör. `ItemStageView`) **ve** `Codable`
    /// çözümlemesi alanı gerçekten okur.
    var origin: String? = nil

    var isGilded: Bool { gildedAt != nil }

    /// Hediye/takas edilebilir mi — GÖRÜNÜRLÜK, yetki DEĞİL.
    ///
    /// 🔴 Karar SUNUCUDA (`transferUserItem` kapısı). Bu özellik yalnız
    /// oyuncunun kuralı ÇARPMADAN ÖNCE görmesi için var: gerçek parayla
    /// alınmış bir kopya taşınamaz.
    ///
    /// ⚠ `origin == nil` ise **ENGELLENMEZ**: köken bilinmiyorsa oyuncunun
    /// LEHİNE yorumlanır (sunucu zaten reddeder). Tersi olsaydı, alanı
    /// göndermeyen bir sunucu sürümünde oyuncunun tüm envanteri sessizce
    /// hediye edilemez görünürdü — kapı olmayan yerde kilit.
    var giftable: Bool { origin != "PURCHASE" }

    var displayName: String {
        formatItemName(name, level: level)
    }

    var tierInfo: TierDisplayInfo {
        TierDisplayInfo.from(internalLevel: level)
    }
}
