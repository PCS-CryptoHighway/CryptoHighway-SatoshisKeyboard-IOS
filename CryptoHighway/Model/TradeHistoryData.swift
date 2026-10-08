//
//  TradeHistoryData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Foundation
 
struct TradeHistoryData: Decodable {
    let id: String
    let price: String
    let quantity: Int
    let totalAmount: String
    let executedAt: String
    let baseItemName: String
    let baseItemImageUrl: String
    let quoteItemName: String
    let quoteItemImageUrl: String
    let role: String
}

extension TradeHistoryData {
    var dateObject: Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: self.executedAt)
    }
}

struct HistoryDetailParams: Hashable {
    let baseName: String
    let baseImage: String
    let quoteName: String
    let quoteImage: String
    let totalAmount: String
    let price: String
    let quantity: String
    let date: String
}

/// Takas geçmişinin PARA gösterimi — kart ve ayrıntı aynı kuraldan okur.
///
/// Server `market.trade.service.ts` `quoteItemName: quoteItem?.name ?? 'P1X'`:
/// ağın kotası yumuşak paraysa ad "P1X" gelir ve `price`/`totalAmount` P1X
/// birimindedir. P1X adı oyuncuya görünmez (C8 · h.34: 100 P1X = 1 $) →
/// ad "$", sayı ÷100 (`SKCoinPara`). Eşya-eşya ağında hiçbir şeye dokunulmaz.
/// Satıcıda adlar yer değiştirdiği için iki taraf da sınanır.
enum HistoryPara {
    static func ad(_ ham: String) -> String {
        P1XSymbol.isSoftCurrency(ham) ? "$" : ham
    }

    static func dolarli(_ a: String, _ b: String) -> Bool {
        P1XSymbol.isSoftCurrency(a) || P1XSymbol.isSoftCurrency(b)
    }

    /// Birim fiyat: dolarlı ağda "$119.63", değilse eski biçim.
    static func fiyat(_ price: String, dolarli: Bool) -> String {
        guard dolarli, let d = SKCoinPara.fiyatMetni(p1xMetni: price, dil: AppLocale.paraDili) else { return formattedPrice(price, dil: AppLocale.paraDili) }
        return d
    }

    /// Toplam tutar: dolarlı ağda "$1,196.30", değilse sunucu metni.
    static func tutar(_ totalAmount: String, dolarli: Bool) -> String {
        guard dolarli, let d = SKCoinPara.dolarMetni(p1xMetni: totalAmount, dil: AppLocale.paraDili) else { return totalAmount }
        return d
    }

    /// Ayrıntı oran satırı: dolarlı ağda "1 BTC = $119.63" (eşya tarafının
    /// birim fiyatı); değilse eski satır.
    static func oranSatiri(quoteName: String, baseName: String, price: String) -> String {
        guard dolarli(quoteName, baseName) else {
            return "1 \(quoteName) = \(formattedPrice(price, dil: AppLocale.paraDili)) \(baseName)"
        }
        let esya = P1XSymbol.isSoftCurrency(quoteName) ? baseName : quoteName
        return "1 \(esya) = \(fiyat(price, dolarli: true))"
    }
}
