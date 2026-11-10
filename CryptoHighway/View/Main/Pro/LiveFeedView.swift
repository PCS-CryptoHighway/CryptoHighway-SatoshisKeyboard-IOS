import SwiftUI

struct LiveFeedView: View {
    let trades: [AggTrade]
    let symbol: String  // e.g. "SOL"

    var body: some View {
        VStack(spacing: normalizeHeight(6)) {
            // Header
            HStack(spacing: 0) {
                Text("Time")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("Price")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text("Volume")
                    .frame(maxWidth: .infinity, alignment: .center)
                Text(symbol)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .font(.inter(normalize(11), weight: .regular))
            .foregroundStyle(Color.rdlSolukIkincil)
            .padding(.bottom, normalizeHeight(2))

            ForEach(trades) { trade in
                tradeRow(trade)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    @ViewBuilder
    private func tradeRow(_ trade: AggTrade) -> some View {
        let color: Color = trade.isBuy ? Color.rdlKazancCH : Color.rdlZararCH
        let label = trade.isBuy ? "B" : "S"
        let elapsed = elapsedString(since: trade.time)

        HStack(spacing: 0) {
            // Time + B/S badge
            HStack(spacing: normalizeWidth(4)) {
                Text(elapsed)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                Text(label)
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(color)
                    .padding(.horizontal, normalizeWidth(4))
                    .padding(.vertical, normalizeHeight(2))
                    .background(Circle().foregroundStyle(color.opacity(0.1)))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Price
            Text(formatPrice(trade.price))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .center)

            // Volume (USDT)
            Text(formatShort(trade.quoteQty))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .center)

            // Qty (coin adet)
            Text(formatQty(trade.qty))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    // MARK: - Helpers

    private func elapsedString(since time: TimeInterval) -> String {
        let diff = Int(Date().timeIntervalSince1970 - time)
        // KARAR 58 (d): EN 12s · 5m · 4h · TR 12 sn · 5 dk · 4 sa
        if diff < 60  { return SureBirimi.saniye(diff) }
        if diff < 3600 { return SureBirimi.dakika(diff / 60) }
        return SureBirimi.saat(diff / 3600)
    }

    private func formatPrice(_ value: Double) -> String {
        // K6 (I-K6-9): tek hane tablosu `fiyatBasamagi` (KARAR 52 i; eski
        // kendi 1/2/4/6 tablosu kalktı), ayraç dilden: EN `$84,409.80` · TR `$84.409,80`.
        SKSayi.fiyat(value, dil: AppLocale.paraDili)
    }

    /// SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX (piyasa verisi, R1).
    /// `$%.1fK` half-up yuvarlıyordu; kanonik `formatToShortNumber` floor uygular.
    private func formatShort(_ value: Double) -> String {
        "$\(formatToShortNumber(value, dil: AppLocale.paraDili))"
    }

    private func formatQty(_ value: Double) -> String {
        // Coin ADEDİ (fiyat değil): hane büyüklükle 0/2/4 kalır; ayraç ve
        // gruplama dilden (K6 · KARAR 52 i "adet").
        let hane = value >= 1_000 ? 0 : (value >= 1 ? 2 : 4)
        return SKSayi.sayi(value, hane: hane, dil: AppLocale.paraDili)
    }
}
