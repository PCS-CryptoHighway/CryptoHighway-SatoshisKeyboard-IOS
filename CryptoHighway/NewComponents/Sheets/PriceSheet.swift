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
    var baseItemCode: String? = nil
    var quoteItemCode: String? = nil
    let onConfirm: (String, String) -> Void

    @State private var priceText: String

    @State private var selectedExpiry: ExpiryType = .never
    @State private var selectedDays: Int = 0
    @State private var selectedHours: Int = 0
    @State private var selectedMinutes: Int = 0
    @State private var scrollDays: Int? = nil
    @State private var scrollHours: Int? = nil
    @State private var scrollMinutes: Int? = nil
    @State private var isNumpadVisible: Bool = false
    @State private var showExpiryActionSheet: Bool = false
    @State private var expiryPickerY: CGFloat = 0

    // Seçenekler için Enum (Yönetimi kolaylaştırır)
    enum ExpiryType: String, CaseIterable {
        case never = "Never"
        case tenMin = "10 minutes"
        case oneHour = "1 hour"
        case oneDay = "1 day"
        case threeDays = "3 days"
        case sevenDays = "7 days"
        case custom = "Custom"
    }

    init(
        isBuyMode: Bool,
        triggerTitle: String,
        quoteAssetName: String,
        currentPrice: String,
        initialPrice: String,
        baseImageUrl: String?,
        quoteImageUrl: String?,
        baseItemCode: String? = nil,
        quoteItemCode: String? = nil,
        onConfirm: @escaping (String, String) -> Void
    ) {
        self.isBuyMode = isBuyMode
        self.triggerTitle = triggerTitle
        self.quoteAssetName = quoteAssetName
        self.currentPrice = currentPrice
        self.initialPrice = initialPrice
        self.baseImageUrl = baseImageUrl
        self.quoteImageUrl = quoteImageUrl
        self.baseItemCode = baseItemCode
        self.quoteItemCode = quoteItemCode
        self.onConfirm = onConfirm
        _priceText = State(initialValue: initialPrice)
    }

    var body: some View {

        VStack(spacing: 0) {

            Arrow_Header(title: AppLocale.t("market.editLimitOrder")) {
                dismiss()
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
                        .foregroundStyle(.colorBlack.opacity(0.2))
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(.brandTunes500, lineWidth: 1)

                }
            )

            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))

            VStack {
                HStack {
                    Text("Expiry")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                    Spacer()

                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showExpiryActionSheet.toggle()
                        }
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
                                .rotationEffect(
                                    .degrees(showExpiryActionSheet ? 180 : 0)
                                )
                        }
                        .contentShape(Rectangle())
                    }
                    .background(
                        GeometryReader { geo in
                            Color.clear
                                .onAppear {
                                    expiryPickerY =
                                        geo.frame(in: .named("sheetCoord")).maxY
                                }
                        }
                    )
                }

                if selectedExpiry == .custom {
                    expiryDatePickerView
                        .padding(.top, normalizeHeight(8))
                }
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorBlack.opacity(0.2))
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
                    let firstCode = isBuyMode ? quoteItemCode : baseItemCode
                    let secondCode = isBuyMode ? baseItemCode : quoteItemCode

                    buildImageView(code: firstCode, url: firstUrl)

                    Image(systemName: "arrow.right")
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                    buildImageView(code: secondCode, url: secondUrl)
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
                        .foregroundStyle(.brandTunes500))

                    Spacer()
                }
                .padding(.top, normalizeHeight(16))
            }
            .padding(normalize(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
            .padding(.top, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))

            Spacer()

            HStack {
                NewActionButton(
                    name: "Save",
                    backgroundColor: .brandTunes500
                ) {
                    // Limit-order commit — kararlı mekanik onay (feeling).
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    onConfirm(priceText, expiryISOString)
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
                        .foregroundStyle(.brandTunes500)
                        .rotationEffect(.degrees(!isNumpadVisible ? 0 : 180))
                        .padding(normalize(12))
                        .background(
                            Circle()
                                .foregroundStyle(
                                    .brandTunes500.opacity(0.2)
                                )
                        )
                }

            }
            .padding(.top, normalizeHeight(24))
            .padding(.bottom, normalizeHeight(16))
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
                .padding(.horizontal, normalizeWidth(16))
                .safeAreaPadding(.bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .coordinateSpace(name: "sheetCoord")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Doktrin atmosferi — fiyat/numpad sheet'i de kuşanılan dünyaya döner.
        .background { DoctrineAtmosphere() }
        .overlay {
            if showExpiryActionSheet {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showExpiryActionSheet = false
                        }
                    }
                    .ignoresSafeArea()
            }
        }
        .overlay(alignment: .topTrailing) {
            if showExpiryActionSheet {
                expiryPickerView
                    .padding(.top, expiryPickerY + 4)
                    .padding(.trailing, normalizeWidth(32))
                    .transition(
                        .opacity.combined(
                            with: .scale(scale: 0.95, anchor: .topTrailing)
                        )
                    )
            }
        }
    }

    @ViewBuilder
    private var expiryDatePickerView: some View {
        let itemH = normalizeHeight(44)

        ZStack {
            HStack(spacing: normalizeWidth(8)) {
                VStack(spacing: normalizeHeight(8)) {
                    drumColumn(
                        items: Array(0...30),
                        unit: "days",
                        selection: $selectedDays,
                        scrollPosition: $scrollDays
                    )
                    Text(drumLabel(value: selectedDays, unit: "days"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }

                VStack(spacing: normalizeHeight(8)) {
                    drumColumn(
                        items: Array(0...23),
                        unit: "hrs",
                        selection: $selectedHours,
                        scrollPosition: $scrollHours
                    )
                    Text(drumLabel(value: selectedHours, unit: "hours"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }

                VStack(spacing: normalizeHeight(8)) {
                    drumColumn(
                        items: Array(0...59),
                        unit: "min",
                        selection: $selectedMinutes,
                        scrollPosition: $scrollMinutes
                    )
                    Text(drumLabel(value: selectedMinutes, unit: "min"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
            }
        }
        .frame(height: itemH * 3 + normalizeHeight(30))
    }

    private var expiryISOString: String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        let now = Date()
        var components = DateComponents()
        switch selectedExpiry {
        case .never:
            return "2099-12-31T23:59:59Z"
        case .tenMin:
            components.minute = 10
        case .oneHour:
            components.hour = 1
        case .oneDay:
            components.day = 1
        case .threeDays:
            components.day = 3
        case .sevenDays:
            components.day = 7
        case .custom:
            components.day = selectedDays
            components.hour = selectedHours
            components.minute = selectedMinutes
        }
        let date = Calendar.current.date(byAdding: components, to: now) ?? now
        return formatter.string(from: date)
    }

    private func drumLabel(value: Int, unit: String) -> String {
        switch unit {
        case "days":
            return value == 0
                ? "0 day" : (value == 1 ? "1 day" : "\(value) days")
        case "hours":
            return value == 1
                ? "1 hour" : (value == 0 ? "0 hour" : "\(value) hours")
        default: return "\(value) min"
        }
    }

    @ViewBuilder
    private func drumColumn(
        items: [Int],
        unit: String,
        selection: Binding<Int>,
        scrollPosition: Binding<Int?>
    ) -> some View {
        let itemH = normalizeHeight(44)
        let isSelected: (Int) -> Bool = { selection.wrappedValue == $0 }

        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                ForEach(items, id: \.self) { item in
                    HStack(spacing: normalizeWidth(4)) {
                        Text("\(item)")
                            .font(
                                .inter(
                                    normalize(15),
                                    weight: isSelected(item)
                                        ? .semibold : .medium
                                )
                            )
                            .foregroundStyle(
                                isSelected(item)
                                    ? .colorTextDark
                                    : .colorTextDark.opacity(0.35)
                            )
                    }
                    .frame(height: itemH)
                    .id(item)
                }
            }
            .scrollTargetLayout()
        }
        .safeAreaPadding(.vertical, itemH)
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: scrollPosition)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(23))
        .background(
            RoundedRectangle(cornerRadius: normalize(20))
                .stroke(.colorTextDark.opacity(0.05))
        )
        .frame(height: itemH * 3 + normalizeHeight(24))
        .onChange(of: scrollPosition.wrappedValue) { _, newValue in
            if let v = newValue {
                selection.wrappedValue = v
            }
        }
        .onAppear {
            scrollPosition.wrappedValue = selection.wrappedValue
        }
    }

    @ViewBuilder
    var expiryPickerView: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(ExpiryType.allCases.enumerated()), id: \.element) {
                index,
                option in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedExpiry = option
                        showExpiryActionSheet = false
                    }
                } label: {
                    Text(option.rawValue)
                        .font(.inter(normalize(15), weight: .medium))
                        .foregroundStyle(
                            selectedExpiry == option
                            ? .brand
                                : .colorTextDark
                        )
                        .padding(.vertical, normalizeHeight(12))
                        .padding(.horizontal, normalizeWidth(16))
                }

                if index < ExpiryType.allCases.count - 1 {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }
            }
        }
        .fixedSize()
        .background(
            RoundedRectangle(cornerRadius: normalize(20))
                .foregroundStyle(Color(hex: "#072736"))
        )
    }

    @ViewBuilder
    private func buildImageView(code: String?, url: String?) -> some View {
        // Tek kaynak: ItemIcon (yerel pixel-art → URL → item-default).
        ItemIcon(itemCode: code, imageUrl: url, size: normalizeWidth(20))
            .clipShape(Circle())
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
        quoteAssetName: "P1X",
        currentPrice: "123",
        initialPrice: "123",
        baseImageUrl: nil,
        quoteImageUrl: nil,
        onConfirm: { newPrice, expiresAt in
            // confirmed
        }
    )
}
