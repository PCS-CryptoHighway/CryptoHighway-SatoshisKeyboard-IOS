import SwiftUI

struct PriceSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let isBuyMode: Bool
    let quoteAssetName: String
    let currentPrice: String
    let initialPrice: String
    let onConfirm: (String) -> Void
    
    @State private var priceText: String

    init(isBuyMode: Bool, quoteAssetName: String, currentPrice: String, initialPrice: String, onConfirm: @escaping (String) -> Void) {
        self.isBuyMode = isBuyMode
        self.quoteAssetName = quoteAssetName
        self.currentPrice = currentPrice
        self.initialPrice = initialPrice
        self.onConfirm = onConfirm
        _priceText = State(initialValue: initialPrice)
    }

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Set Limit Price")
                    .font(.inter(normalize(24), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(24))

                Text("Price (\(quoteAssetName))")
                    .font(.inter(normalize(18), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(24))

                TextField("0", text: $priceText)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.inter(normalize(48), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(24))
                    .onChange(of: priceText) { _, newValue in
                        let filtered = newValue.filter { $0.isNumber }
                        if filtered != newValue { priceText = filtered }
                    }

                Text("Market Price: \(currentPrice) \(quoteAssetName)")
                    .font(.inter(normalize(18), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(24))

                percentageButtons
                    .padding(.top, normalizeHeight(24))

                CustomButton(
                    title: "Confirm Price",
                    bgColor: Color(hex: "0E7471"),
                    textColor: .colorBackgroundDark,
                    action: {
                        onConfirm(priceText)
                        dismiss()
                    }
                )
                .padding(.top, normalizeHeight(24))

                Spacer()
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    
    // View'i bölerek okumayı kolaylaştır
    var percentageButtons: some View {
        HStack {
            CustomBorderButton(title: "Last Price") {
                priceText = toIntStringFromAnyPrice(currentPrice)
            }
            CustomBorderButton(title: "+1%") { applyPercent(1) }
            CustomBorderButton(title: "+5%") { applyPercent(5) }
            CustomBorderButton(title: "-1%") { applyPercent(-1) }
            CustomBorderButton(title: "-5%") { applyPercent(-5) }
        }
    }

    private func toIntStringFromAnyPrice(_ raw: String) -> String {
        let normalized = raw.replacingOccurrences(of: ",", with: ".")
        guard let dbl = Double(normalized) else { return "0" }
        return String(Int(dbl.rounded()))
    }

    private func applyPercent(_ percent: Double) {
        let current = Double(priceText) ?? Double(toIntStringFromAnyPrice(currentPrice)) ?? 0
        let next = current * (1.0 + percent / 100.0)
        priceText = String(max(0, Int(next.rounded())))
    }
}
