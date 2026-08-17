import Foundation

/// Oyuncunun KENDİ açık emri — "EMİRLERİM" yüzeyinin satırı.
///
/// ─────────────────────────────────────────────────────────────────────────
/// 🔴 NEDEN VAR (2026-08-17)
///
/// Oyuncunun varlığını kilitleyen iki şey var ve İKİSİ DE görünmezdi:
///   • açık TEKLİF (BUY emri) → P1X'i rezerve eder
///   • açık İLAN  (SELL emri) → item'ı rezerve eder
///
/// Prod ölçümü: 91 BUY emrinin **91'inde `expiresAt` YOK** — yani emir
/// kendiliğinden de sönmüyor. Bid-yönetim ekranı (`Trade.swift`) ise
/// `Profile.swift:125-129` kararıyla ulaşılamaz ölü koda düşmüştü. Sonuç:
/// oyuncunun parası kilitli, göremiyor, iptal edemiyor, süresi dolmuyor.
///
/// Motor kararı (`referans/24` §7 karar yükü · §3.1 zincir bütünlüğü ·
/// §3.3 ürün≠çözüm): tek yüzey, tek zihinsel model — **"kilitli olan her
/// şey burada"**. Oyuncunun sorusu *"teklifim ne oldu"* değil, **"param
/// nerede"**; yüzey o soruya cevap verir.
///
/// `baseItem*` alanları sunucunun `listUserOrders` yolundan gelir (aynı gün
/// eklendi): satır UUID değil ITEM ADI konuşur.
struct MarketOrder: Decodable, Identifiable {
    let id: String
    let side: String            // "BUY" | "SELL"
    let type: String            // "LIMIT" | "MARKET"
    let status: String          // OPEN | PARTIAL | FILLED | CANCELLED
    let price: String?
    let quantity: Int
    let filledQuantity: Int
    let remainingQty: Int
    let createdAt: String
    let expiresAt: String?
    let baseItemName: String?
    let baseItemImageUrl: String?
    let baseItemCode: String?

    /// Yalnız AÇIK emir geri çekilebilir; kapanmışın rezervi zaten iade edilmiştir.
    var isOpen: Bool { status == "OPEN" || status == "PARTIAL" }

    /// Emrin KİLİTLEDİĞİ şey — satırın tek cümlelik gerçeği.
    /// BUY P1X tutar, SELL item tutar. Oyuncuya bu ayrım söylenir.
    var isBuy: Bool { side == "BUY" }
}

struct MarketOrdersResponse: Decodable {
    let data: [MarketOrder]
    let cursor: String?
}
