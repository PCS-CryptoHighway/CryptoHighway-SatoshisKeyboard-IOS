import SwiftUI

struct LivePriceText: View {
    let symbol: String
    var font: Font = .dmSans(normalize(14), weight: .bold)
    var forcedColor: Color? = nil
    var onColorChange: ((Color) -> Void)? = nil

    // Global Store'u dinliyoruz
    @ObservedObject private var store = PriceStore.shared

    private var normalizedSymbol: String {
        let uppercased = symbol.uppercased()
        if uppercased.hasSuffix("USDT") {
            return uppercased
        } else {
            return "\(uppercased)USDT"
        }
    }

    var body: some View {
        let data = store.tickers[normalizedSymbol]
        let price = data?.price ?? 0
        let direction = data?.direction ?? .neutral

        Text("$\(formattedPrice(price))")
            .font(font)
            .foregroundStyle(forcedColor ?? color(for: direction))
            //            .id(price)
            .transition(.opacity.animation(.easeInOut(duration: 0.2)))
            .onChange(of: direction) { _, newDirection in
                DispatchQueue.main.async {
                    onColorChange?(color(for: newDirection))
                }
            }
            .onAppear {
                DispatchQueue.main.async {
                    onColorChange?(color(for: direction))
                }
            }
    }

    private func color(for direction: PriceDirection) -> Color {
        switch direction {
        case .up: return .colorPrimary1  // Yeşil
        case .down: return .colorError  // Kırmızı
        case .neutral: return .colorTextDark  // Beyaz
        }
    }
}
