import Kingfisher
import SwiftUI

struct PriceSheet: View {
    @Environment(\.dismiss) private var dismiss

    let isBuyMode: Bool
    let triggerTitle: String
    let quoteAssetName: String
    let currentPrice: String
    let initialPrice: String
    let baseImageUrl: String?
    let quoteImageUrl: String?
    let onConfirm: (String) -> Void

    @State private var priceText: String

    @State private var selectedExpiry: ExpiryType = .never
    @State private var isNumpadVisible: Bool = false
    @State private var showExpiryActionSheet: Bool = false

    // Seçenekler için Enum (Yönetimi kolaylaştırır)
    enum ExpiryType: String, CaseIterable {
        case never = "Never"
        case fifteenMin = "15m later"
        case oneHour = "1h later"
    }

    init(
        isBuyMode: Bool,
        triggerTitle: String,
        quoteAssetName: String,
        currentPrice: String,
        initialPrice: String,
        baseImageUrl: String?,
        quoteImageUrl: String?,
        onConfirm: @escaping (String) -> Void
    ) {
        self.isBuyMode = isBuyMode
        self.triggerTitle = triggerTitle
        self.quoteAssetName = quoteAssetName
        self.currentPrice = currentPrice
        self.initialPrice = initialPrice
        self.baseImageUrl = baseImageUrl
        self.quoteImageUrl = quoteImageUrl
        self.onConfirm = onConfirm
        _priceText = State(initialValue: initialPrice)
    }

    var body: some View {

        VStack(spacing: 0) {

            HStack {
                Button {
                    hapticFeedback()
                    dismiss()
                } label: {
                    Image("ArrowLeft")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.colorTextDark)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                }

                Text("Edit limit order")
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Spacer()

            }
            .padding(.horizontal, normalizeWidth(16))

            HStack {
                VStack(alignment: .leading) {
                    Text("Trigger Price")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Text("Use Market")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }

                Spacer()

                (Text("\(formattedPrice(priceText)) ")
                    .font(.inter(normalize(15), weight: .semibold))
                    + Text("\(quoteAssetName)")
                    .font(.inter(normalize(11), weight: .regular)))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.vertical, normalizeHeight(13))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(16))
                        
                        .foregroundStyle(Color(hex: "#00000033").opacity(0.2))
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color(hex: "#00FFE6"), lineWidth: 1)
                        
                }
            )
            
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))

            HStack {
                Text("Expiry")
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))

                Spacer()

                Button {
                    showExpiryActionSheet = true
                } label: {
                    HStack {
                        Text(selectedExpiry.rawValue)
                            .font(.inter(normalize(15), weight: .medium))
                            .foregroundStyle(.colorTextDark)

                        Image("CaretDown")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                            .foregroundStyle(.colorTextDark)
                    }
                    .contentShape(Rectangle())
                }
            }
            .confirmationDialog(
                "Select Expiry",
                isPresented: $showExpiryActionSheet,
                titleVisibility: .visible
            ) {
                ForEach(ExpiryType.allCases, id: \.self) { option in
                    Button(option.rawValue) {
                        selectedExpiry = option
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color(hex: "#00000033").opacity(0.2))
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(8))

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.2))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(28))

            VStack {
                HStack {
                    Text("Order Summary")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                    Spacer()

                    let firstUrl = isBuyMode ? quoteImageUrl : baseImageUrl
                    let secondUrl = isBuyMode ? baseImageUrl : quoteImageUrl

                    buildImageView(url: firstUrl)

                    Image(systemName: "arrow.right")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                    buildImageView(url: secondUrl)
                }

                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.colorTextDark.opacity(0.2))
                    .padding(.top, normalizeHeight(16))

                HStack {
                    (Text("\(triggerTitle) ")
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        + Text(
                            "\(formattedPrice(priceText)) \(quoteAssetName)"
                        )
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color(hex: "#00FFE6")))

                    Spacer()
                }
                .padding(.top, normalizeHeight(16))
            }
            .padding(normalize(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(Color(hex: "#00000033").opacity(0.2))
            )
            .padding(.top, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))

            Spacer()

            HStack {
                NewActionButton(
                    name: "Save",
                    backgroundColor: Color(hex: "00FFE6")
                ) {
                    onConfirm(priceText)
                    dismiss()
                }

                Button {
                    withAnimation {
                        isNumpadVisible.toggle()
                    }
                } label: {
                    Image("CaretUp")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(24),
                            height: normalizeWidth(24)
                        )
                        .foregroundStyle(Color(hex: "#00FFE6"))
                        .rotationEffect(.degrees(!isNumpadVisible ? 0 : 180))
                        .padding(normalize(12))
                        .background(
                            Circle()
                                .foregroundStyle(
                                    Color(hex: "00FFE6").opacity(0.2)
                                )
                        )
                }

            }
            .padding(.top, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(16))

            if isNumpadVisible {
                TerminalNumpad(
                    input: $priceText,
                    maxValue: Int.max,
                    maxButton: TerminalNumpadAction(
                        title: "+%5",
                        action: {
                            applyPercent(5)
                        }
                    ),
                    percent75Button: TerminalNumpadAction(
                        title: "+%2",
                        action: {
                            applyPercent(2)
                        }
                    ),
                    percent50Button: TerminalNumpadAction(
                        title: "+%1",
                        action: {
                            applyPercent(1)
                        }
                    )
                )
                .padding(.top, normalizeHeight(16))
                .padding(.horizontal, normalizeWidth(16))
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colorTabBar.ignoresSafeArea())
    }

    @ViewBuilder
    private func buildImageView(url: String?) -> some View {
        if let urlString = url, let url = URL(string: urlString) {
            KFImage(url)
                .placeholder {
                    Circle().fill(Color.gray.opacity(0.3))
                }
                .resizable()
                .cacheOriginalImage()
                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                .clipShape(Circle())
        } else {
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
        }
    }

    private func toIntStringFromAnyPrice(_ raw: String) -> String {
        let normalized = raw.replacingOccurrences(of: ",", with: ".")
        guard let dbl = Double(normalized) else { return "0" }
        return String(Int(dbl.rounded()))
    }

    private func applyPercent(_ percent: Double) {
        let current =
            Double(priceText) ?? Double(toIntStringFromAnyPrice(currentPrice))
            ?? 0
        let next = current * (1.0 + percent / 100.0)
        priceText = String(max(0, Int(next.rounded())))
    }
}

#Preview {
    PriceSheet(
        isBuyMode: false,
        triggerTitle: "Buy when",
        quoteAssetName: "USD",
        currentPrice: "123",
        initialPrice: "123",
        baseImageUrl: nil,
        quoteImageUrl: nil,
        onConfirm: { newPrice in
            print("hello")
        }
    )
}
