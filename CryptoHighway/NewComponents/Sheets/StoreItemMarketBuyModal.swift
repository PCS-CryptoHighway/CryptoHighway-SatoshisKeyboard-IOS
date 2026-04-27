//
//  StoreItemMarketBuyModal.swift
//  CryptoHighway
//
//  Per-order tap UX — kullanıcı bir sell order card'ına tıkladığında açılır.
//  BuyItemModal'ın yerine gelen info-only + market-buy entry:
//    - Tapped order info-only (seller fiyat + quantity gösterilir, aksiyon yok)
//    - Alt kısımda "Market Buy" section: quantity input + cheapest cascading fill
//    - Backend: storeItemsVM.marketBuy(referenceStoreItemId: item.id, quantity: N)
//      server tapped order'ın itemCode+level'ini resolve eder, en ucuz order'lardan
//      istenen quantity'yi cascading fill eder (bu tapped order'ın kendisi en ucuz
//      olmayabilir — market-buy daima fiyat sıralamasından başlar).
//
//  Kullanıcının öğrenmesi istenen UX (plan §28):
//    Specific order tıklayıp alamaz → fiyatları görür → kendi sattığında
//    piyasa fiyatını öğrenmiş olur (satmayı öğrenmek önce gelir).
//

import SwiftUI

struct StoreItemMarketBuyModal: View {
    let item: StoreItem  // tapped order (info context)
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel

    let onDismiss: () -> Void

    @State private var quantityInput: String = "1"
    @State private var isProcessing: Bool = false
    @State private var resultMessage: String? = nil
    @State private var resultIsError: Bool = false

    private var requestedQuantity: Int {
        max(1, Int(quantityInput) ?? 1)
    }

    private var tappedOrderTotal: String {
        let price = Double(item.price) ?? 0
        return String(format: "%.0f", price * Double(requestedQuantity))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: normalizeHeight(20)) {
                // MARK: Close button
                HStack {
                    Spacer()
                    Button { onDismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: normalize(16), weight: .semibold))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                            .padding(normalize(8))
                    }
                }
                .padding(.trailing, normalizeWidth(8))

                // MARK: Item image + name
                VStack(spacing: normalizeHeight(8)) {
                    AsyncImage(url: URL(string: item.imageUrl)) { image in
                        image.resizable().scaledToFit()
                    } placeholder: {
                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: normalize(48)))
                            .foregroundStyle(.colorTextDark.opacity(0.3))
                    }
                    .frame(width: normalize(88), height: normalize(88))

                    Text(item.name)
                        .font(.inter(normalize(18), weight: .black))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)

                    if !item.description.isEmpty {
                        Text(item.description)
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(24))
                    }
                }

                // MARK: Tapped order info (display-only, no action)
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    Text("THIS ORDER")
                        .font(.dmSans(normalize(10), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .tracking(1.5)

                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("PRICE")
                                .font(.dmSans(normalize(9), weight: .bold))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                            HStack(spacing: 4) {
                                Text(item.price)
                                    .font(.inter(normalize(18), weight: .black))
                                    .foregroundStyle(Color(hex: "F59E0B"))
                                Text("GOLD")
                                    .font(.dmSans(normalize(10), weight: .bold))
                                    .foregroundStyle(.colorTextDark.opacity(0.5))
                            }
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 2) {
                            Text("AVAILABLE")
                                .font(.dmSans(normalize(9), weight: .bold))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                            Text("\(item.quantity)")
                                .font(.inter(normalize(18), weight: .black))
                                .foregroundStyle(.colorTextDark)
                        }
                    }
                }
                .padding(normalizeWidth(14))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color(hex: "0A1128").opacity(0.5))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .strokeBorder(.colorTextDark.opacity(0.1), lineWidth: 1)
                        )
                )
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Market-buy explanation
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: normalize(11), weight: .semibold))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                    Text("Market buy picks the cheapest orders. This price is reference only.")
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                }
                .padding(.horizontal, normalizeWidth(24))

                // MARK: Market-buy quantity input
                VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    Text("BUY FROM MARKET")
                        .font(.dmSans(normalize(10), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.5))
                        .tracking(1.5)

                    HStack(spacing: normalizeWidth(10)) {
                        Text("Quantity")
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(.colorTextDark.opacity(0.7))

                        TextField("1", text: $quantityInput)
                            .keyboardType(.numberPad)
                            .font(.inter(normalize(18), weight: .black))
                            .foregroundStyle(.colorTextDark)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: .infinity)
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalizeHeight(10))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .fill(Color(hex: "0A1128").opacity(0.4))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: normalize(10))
                                            .strokeBorder(Color(hex: "2DD4A8").opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Buy button
                Button {
                    guard !isProcessing else { return }
                    hapticFeedback()
                    triggerMarketBuy()
                } label: {
                    HStack(spacing: normalizeWidth(8)) {
                        if isProcessing {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .colorBackgroundDark))
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "bag.fill")
                                .font(.system(size: normalize(14), weight: .bold))
                        }
                        Text(isProcessing ? "PROCESSING…" : "BUY \(requestedQuantity) FROM MARKET")
                            .font(.inter(normalize(14), weight: .black))
                            .tracking(1.5)
                    }
                    .foregroundStyle(.colorBackgroundDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(14))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: "FACC15"), Color(hex: "F59E0B")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: Color(hex: "F59E0B").opacity(0.4), radius: 10)
                    )
                }
                .disabled(isProcessing || requestedQuantity <= 0)
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Result toast (inline)
                if let msg = resultMessage {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: resultIsError ? "exclamationmark.triangle.fill" : "checkmark.seal.fill")
                            .font(.system(size: normalize(13), weight: .semibold))
                            .foregroundStyle(resultIsError ? .colorError : Color(hex: "2DD4A8"))
                        Text(msg)
                            .font(.dmSans(normalize(12), weight: .semibold))
                            .foregroundStyle(.colorTextDark.opacity(0.9))
                            .multilineTextAlignment(.leading)
                    }
                    .padding(normalizeWidth(12))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill((resultIsError ? Color.red : Color(hex: "2DD4A8")).opacity(0.12))
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .transition(.scale.combined(with: .opacity))
                }

                Spacer(minLength: normalizeHeight(24))
            }
            .padding(.top, normalizeHeight(8))
        }
        .background(Color.colorTabBar.ignoresSafeArea())
    }

    private func triggerMarketBuy() {
        isProcessing = true
        resultMessage = nil
        storeItemsVM.marketBuy(referenceStoreItemId: item.id, quantity: requestedQuantity) { result in
            isProcessing = false
            withAnimation(.spring(response: 0.3)) {
                resultIsError = false
                let spent = Int(Double(result.totalGoldSpent) ?? 0)
                if result.partial {
                    resultMessage = "Filled \(result.filledQuantity)/\(requestedQuantity) — spent \(spent) GOLD (partial, insufficient supply or balance)."
                } else {
                    resultMessage = "Bought \(result.filledQuantity) — spent \(spent) GOLD across \(result.orderCount) order(s)."
                }
            }
            // wallet refresh (gold balance changed)
            userVM.getUserWallet(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
        }
        // Error path via published marketBuyError
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
            // fallback: if still processing after 8s, stop spinner
            if isProcessing { isProcessing = false }
        }
    }
}
