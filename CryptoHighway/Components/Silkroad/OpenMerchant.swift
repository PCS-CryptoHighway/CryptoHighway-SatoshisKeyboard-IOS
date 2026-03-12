//
//  OpenMerchant.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import Kingfisher
import SwiftUI

struct OpenMerchant: View {
    var item: UserItem
    @Binding var price: String
    @Binding var quantity: String
    @Binding var total: String
    @Binding var note: String
    var cancelAction: () -> Void = {}
    var listForSaleAction: () -> Void = {}

    // sonsuz döngüyü önleyen kilit
    @State private var isUpdating = false
    @State private var isFailed: Bool = false

    var body: some View {
        ZStack {
            Color.colorSurfaceDark.ignoresSafeArea()

            // İçerik
            VStack(spacing: 0) {
                header

                itemSummary
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(32))

                // MARK: Text Fields
                OpenMerchantTextField(title: "Price", text: $price)
                    .padding(.top, normalizeHeight(24))

                OpenMerchantTextField(title: "Quantity", text: $quantity)
                    .padding(.top, normalizeHeight(20))

                OpenMerchantTextField(title: "Total", text: $total)
                    .padding(.top, normalizeHeight(20))

                TextField(
                    "",
                    text: $note,
                    prompt: Text("Add a note for buyer (optional)")
                        .foregroundStyle(.colorTextDark)
                )
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(12))
                .background(Color.colorSurfaceDark3)
                .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

                actionBar
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(10))
                    .padding(.bottom, normalizeHeight(16))

            }
        }
        // Sheet davranışı
        .presentationDetents([.height(normalizeHeight(480))])
        .presentationDragIndicator(.visible)
        .endEditingOnDrag()
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: price) { _, _ in recalcFromPriceAndAmount() }
        .onChange(of: quantity) { _, _ in recalcFromPriceAndAmount() }
        .onChange(of: total) { _, _ in recalcFromTotalAndAmount() }
    }

    // MARK: - Parçalar

    private var header: some View {
        Text("Open Merchant")
            .font(.dmSans(normalize(16), weight: .semibold))
            .foregroundStyle(.colorTextDark)
            .padding(.top, normalizeHeight(30))
            .padding(.bottom, normalizeHeight(10))
            .overlay(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 100)
                    .frame(
                        width: normalizeWidth(170),
                        height: normalizeHeight(1)
                    )
                    .foregroundStyle(.colorPrimary1)
            }
    }

    private var itemSummary: some View {
        HStack {
            if isFailed {
                Image("bodies-circle")
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: normalizeWidth(42),
                        height: normalizeWidth(46)
                    )
                    .padding(normalize(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(.colorSurfaceDark)
                    )
                    .padding(.leading, normalizeWidth(16))
            } else {
                KFImage(URL(string: item.imageUrl))
                    .placeholder {
                        ProgressView()
                            .frame(
                                width: normalizeWidth(30),
                                height: normalizeWidth(30)
                            )
                    }
                    .onFailure { _ in
                        isFailed = true
                    }
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: normalizeWidth(30),
                        height: normalizeWidth(30)
                    )
                    .padding(normalize(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(.colorSurfaceDark2)
                    )
                    .padding(.leading, normalizeWidth(16))
            }

            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)

                Text(item.description)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(.vertical, normalizeHeight(13))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: normalize(6))
                .foregroundStyle(.colorSurfaceDark3)
        )
    }

    private var actionBar: some View {
        HStack {
            Button {
                // Cancel action
                cancelAction()
            } label: {
                Text("Cancel")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(Color.colorSurfaceDark3)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            }

            Spacer().frame(width: normalizeWidth(12))

            Button {
                // List for Sale action
                listForSaleAction()
            } label: {
                Text("List for Sale")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(Color.colorPrimary1)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            }
            .disabled(
                price.isEmpty || quantity.isEmpty || quantity.hasPrefix("0")
            )
            .opacity(
                price.isEmpty || quantity.isEmpty || quantity.hasPrefix("0")
                    ? 0.5 : 1.0
            )
        }
    }

    // MARK: - Hesap fonksiyonları

    private func recalcFromPriceAndAmount() {
        guard !isUpdating else { return }
        isUpdating = true
        let p = Double(price) ?? 0
        let a = Double(quantity) ?? 0
        if p > 0 && a > 0 {
            total = String(format: "%.0f", p * a)
        }
        isUpdating = false
    }

    private func recalcFromTotalAndAmount() {
        guard !isUpdating else { return }
        isUpdating = true
        let t = Double(total) ?? 0
        let a = Double(quantity) ?? 0
        if t > 0 && a > 0 {
            price = String(format: "%.0f", t / a)
        }
        isUpdating = false
    }
}

#if DEBUG
    import SwiftUI

    extension UserItem {
        static var preview: UserItem {
            .init(
                id: "preview-1",
                userId: "aaaaa",
                itemId: "previewItem-1",
                itemCode: "previewCode",
                quantity: 1,
                availableQuantity: 5,
                level: 1,
                consumable: false,
                name: "Ancient Relic",
                description: "A rare artifact from the old empire.",
                imageUrl:
                    "https://images.unsplash.com/photo-1549880338-65ddcdfd017b",
                createdAt: "aaaa"
            )
        }
    }

    #Preview("OpenMerchant – SafeAreaInset Bar") {
        @Previewable @State var price = "1000"
        @Previewable @State var quantity = "1000"
        @Previewable @State var total = "0"
        @Previewable @State var note: String = ""
        @Previewable @State var show = true
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()
        }
        .sheet(isPresented: $show) {
            OpenMerchant(
                item: .preview,
                price: $price,
                quantity: $quantity,
                total: $total,
                note: $note
            )
            .preferredColorScheme(.dark)
        }

    }
#endif
