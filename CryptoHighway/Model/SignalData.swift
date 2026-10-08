//
//  SignalData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Foundation

struct SignalData: Decodable, Identifiable {
    let id: String
    let truePositionLabel: String?
    let warningLabel: String?
    let reasoning: String?
    let currentMarket: String
    let marketTrend: String
    let trendValue: Double
    let mediumTermProbability: String
    let mtpiValue: Double
    let longTermProbability: String
    let ltpiValue: Double
    let description: String
    let executeAllowed: Bool?
    let executeCount: Int?
    let reactionCount: Int?
    let createdAt: String
    let updatedAt: String
    let assets: [SignalAsset]

    struct SignalAsset: Decodable, Identifiable {
        let id: String
        let symbol: String
        let percentage: Double
        let missionId: String
    }
}

/// Signal eğilim sözü — `currentMarket` / `marketTrend` kayıtlı enum değeridir
/// (BULLISH · UPTREND …); ekranda oyuncunun diliyle etiketlenir.
/// Server haritasının ikizi (`src/features/mission/egilim-etiketi.ts`, bildirim
/// gövdesi aynı sözü kullanır); sözler `signal.egilim.*`, eşitliği
/// `tools/i18n/sunucu_tr_alani_guard.py` S2 ölçer.
/// Boş değer → YOK / N/A · tanınmayan değer her dilde ham yazılır (veri değişmez).
enum SignalEgilim {
    static let bilinen: Set<String> = ["UPTREND", "DOWNTREND", "SIDEWAYS", "BULLISH", "BEARISH", "NEUTRAL"]

    static func etiket(_ deger: String) -> String {
        let d = deger.trimmingCharacters(in: .whitespacesAndNewlines)
        if d.isEmpty { return AppLocale.t("signal.egilim.yok") }
        let k = d.uppercased(with: UygulamaDili.kodYereli)
        return bilinen.contains(k) ? AppLocale.t("signal.egilim." + k) : d
    }
}
