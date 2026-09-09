import SwiftUI

struct ProView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var authVM: AuthViewModel

    /// Default coin — kullanıcı sembol değiştirmek için tap'lar (CoinSelectSheet).
    /// "BTC" first-paint'te lokal state, REST fetch ondan sonra gerçek price set eder.
    @State private var selectedSymbol: String = "BTC"
    @State private var selectedInterval: String = "1D"
    @State private var showCoinSelectSheet: Bool = false

    private var wsSymbol: String { selectedSymbol + "USDT" }

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // 1) Selected coin card — Terminal'in TerminalMerchantsCard
                    // hizasında (sol üst, .padding.top 12, horizontal 16).
                    ProCoinCard(
                        symbol: selectedSymbol,
                        price: marketVM.lastPrice,
                        dayChangePct: marketVM.dayChangePct,
                        action: {
                            hapticFeedback()
                            showCoinSelectSheet = true
                        }
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))

                    // 2) Time interval seçici
                    TimeSelect(selectedTime: $selectedInterval)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))

                    // 3) Çizgi grafik — Terminal'deki TerminalValueCard pozisyonunda.
                    TradingChart(
                        candles: marketVM.candles,
                        symbol: wsSymbol,
                        interval: selectedInterval
                    )
                    .frame(height: normalizeHeight(280))
                    // Apple 3.1.5(a) — yüzey bugün yalnız preview'dan çağrılıyor
                    // ama canlanırsa filigransız doğmasın (reçete tek satır).
                    .simulatedChartWatermark()
                    .padding(.top, normalizeHeight(8))

                    Spacer(minLength: normalizeHeight(40))
                }
            }

            // Disclaimer — Apple-safe inline footer korunur
            TradingDisclaimerFooter()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { DoctrineAtmosphere() }
        .sheet(isPresented: $showCoinSelectSheet) {
            CoinSelectSheet(selectedSymbol: $selectedSymbol)
        }
        .onAppear {
            loadChart()
            if marketVM.allTickers.isEmpty {
                marketVM.fetchAllTickers()
            }
        }
        .onChange(of: selectedSymbol) { _, _ in
            loadChart()
        }
        .onChange(of: selectedInterval) { _, _ in
            loadChart()
        }
    }

    private func loadChart() {
        marketVM.start(
            symbol: wsSymbol,
            interval: selectedInterval,
            forceRefresh: true
        )
    }
}

// MARK: - Coin Select Sheet

private struct CoinSelectSheet: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @Binding var selectedSymbol: String
    @Environment(\.dismiss) private var dismiss
    @State private var searchText: String = ""

    private var filtered: [Ticker24h] {
        let base = searchText.isEmpty
            ? marketVM.allTickers
            : marketVM.allTickers.filter { $0.symbol.localizedCaseInsensitiveContains(searchText) }
        return base.sorted {
            (Double($0.quoteVolume) ?? 0) > (Double($1.quoteVolume) ?? 0)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppLocale.t("pro.coinSelect.title"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                Spacer()
                Button {
                    hapticFeedback()   // 12.0
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
            .padding(.bottom, normalizeHeight(8))

            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search coins…", text: $searchText)
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: 100)
                    .fill(Color(UIColor.secondarySystemBackground))
            )
            .padding(.horizontal, normalizeWidth(16))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(filtered, id: \.symbol) { ticker in
                        let baseSymbol = ticker.symbol.hasSuffix("USDT")
                            ? String(ticker.symbol.dropLast(4))
                            : ticker.symbol
                        Button {
                            hapticFeedback()
                            selectedSymbol = baseSymbol
                            dismiss()
                        } label: {
                            CryptoTickerRow(ticker: ticker)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(16))
            }
        }
        .background { DoctrineAtmosphere() }
        .onAppear {
            if marketVM.allTickers.isEmpty {
                marketVM.fetchAllTickers()
            }
        }
    }
}

#Preview {
    ProView()
}
