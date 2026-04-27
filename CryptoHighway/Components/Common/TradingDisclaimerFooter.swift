//
//  TradingDisclaimerFooter.swift
//  CryptoHighway
//
//  Plan §60 PASS 6 (2026-04-27) — Apple-safe inline disclaimer footer.
//
//  Pro tab activation (Plan §60.11) ile birlikte CryptoMarket-related her
//  sayfada bu footer reachable olmak ZORUNDA — Apple Guideline 1.4.1
//  (Misleading Financial) + 3.1.5(a) (Crypto sim virtual-only) compliance.
//
//  Plan §15.5 — "every simulated price surface uses inline disclaimer".
//  Reusable component sayesinde CryptoView, CoinDetailView, ProView,
//  PnlAnalysisView, Market.swift hepsi tek edit ile aligned.
//
//  Backend `disclaimerVM.tradingFooterText` döndürüyor; fallback
//  (`disclaimer.config.ts` DEFAULT_DISCLAIMERS.tradingFooter.text):
//    "Simulated prices from public data. No real trading occurs."
//

import SwiftUI

struct TradingDisclaimerFooter: View {
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    var body: some View {
        if !disclaimerVM.tradingFooterText.isEmpty {
            Text(disclaimerVM.tradingFooterText)
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(6))
        }
    }
}
