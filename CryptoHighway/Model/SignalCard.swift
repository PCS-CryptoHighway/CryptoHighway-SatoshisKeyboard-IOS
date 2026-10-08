//
//  SignalCard.swift
//  CryptoHighway
//

import Foundation

struct SignalCardsResponse: Decodable {
    let data: [SignalCard]
    let cursor: String?
    let limit: Int?
}

struct SignalCard: Decodable, Identifiable {
    let id: String
    let status: String              // OPEN, CLOSED
    let entryAt: String?
    let exitAt: String?
    let officialEntryAt: String?
    let officialExitAt: String?
    let officialPnlPercent: String?
    let playerPnlPercent: String?
    let cycleId: String?
    let assets: [CardAsset]

    struct CardAsset: Decodable, Identifiable {
        let symbol: String
        let percentage: Double

        var id: String { symbol }
    }

    // Helpers
    var isOpen: Bool { status == "OPEN" }

    /// Rozet metni — sunucunun HAM durum kodu ekrana çıkmaz (A5).
    ///
    /// `status` sunucudan gelir ve sözleşmesi yalnız yorumda yazılıdır
    /// (`// OPEN, CLOSED`). Rozet onu doğrudan basıyordu: bugün okunabilir,
    /// ama sunucu bir gün `PARTIALLY_FILLED` ya da `open` gönderirse
    /// oyuncu makinenin kelimesini okur. Tanınmayan durumda ZERO LAW'ın
    /// `unknown`ı basılır — bilmediğimizi söylemek, uydurmaktan dürüsttür.
    var statusLabel: String {
        switch status.buyukHarf(.kod) {
        case "OPEN":   return AppLocale.t("signal.status.open", value: "OPEN")
        case "CLOSED": return AppLocale.t("signal.status.closed", value: "CLOSED")
        default:       return ZeroLaw.unknown
        }
    }

    var assetsSummary: String {
        assets.map { "\($0.symbol) " + SKSayi.bps(Double(Int($0.percentage)) * 100, dil: AppLocale.paraDili, hane: 0...0) }.joined(separator: " · ")
    }

    var officialPnlDouble: Double? {
        guard let s = officialPnlPercent else { return nil }
        return Double(s)
    }

    var playerPnlDouble: Double? {
        guard let s = playerPnlPercent else { return nil }
        return Double(s)
    }
}
