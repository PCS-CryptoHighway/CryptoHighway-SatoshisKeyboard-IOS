//
//  SKProListeVitrini.swift
//  CryptoHighway · Pro arama/coin listesi satırı (`CryptoTickerRow`) — görsel kabul vitrini (X232 · YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  `CryptoTickerRow` yalnız `ProSearchView` (`.signal`) ve `ProView.CoinSelectSheet`te çizilir; ikisi de ölü yüzeydir
//  (75ecea78: canlı Pro sekmesi `CryptoView`, onun coin seçicisi fiyat basmaz) ve hiçbir rotadan açılmaz. Satırın fiyat
//  kaynağını simde göstermek için bu vitrin satırı GERÇEK veriyle çizer: liste `MarketViewModel.fetchAllTickers`
//  (sunucunun `/market/tickers` yanıtı), fiyat satırın kendi yolundan; yedek yoklama Pro görünürken olduğu gibi açılır
//  (`PriceTickService.setProTabVisible`). `-sk_pro_liste_vitrini` ile kabuğun üstüne açılır. Yazım yok. Release'te yok.
//

#if DEBUG
import SwiftUI

struct SKProListeVitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_pro_liste_vitrini") }

    @EnvironmentObject private var marketVM: MarketViewModel

    private var satirlar: [Ticker24h] {
        marketVM.allTickers.sorted { (Double($0.quoteVolume) ?? 0) > (Double($1.quoteVolume) ?? 0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(verbatim: "pro-liste-vitrini · \(marketVM.allTickers.count)")
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(8))
                .accessibilityIdentifier("pro.liste.vitrini")
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(satirlar, id: \.symbol) { ticker in
                        CryptoTickerRow(ticker: ticker)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(16))
            }
            // Satırın gerçek hostları gibi fiyat yüzeyi işaretli (GEREK-0137); kaydırılan içeriğin DIŞINDA (GEREK-0159).
            TradingDisclaimerFooter()
                .padding(.bottom, normalizeHeight(16))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.rdlZemin)
        .onAppear {
            if marketVM.allTickers.isEmpty { marketVM.fetchAllTickers() }
            PriceTickService.shared.setProTabVisible(true)
        }
    }
}
#endif
