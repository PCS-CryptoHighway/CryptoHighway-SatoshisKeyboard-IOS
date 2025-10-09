//
//  BuyItemSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.09.2025.
//  Refactored to sheet with safeAreaInset + keyboard toolbar
//

import SwiftUI

struct BuyItemSheet: View {
    @Binding var bidAskText: String
    var itemText: String
    var itemPrice: String
    var itemCurrency: String
    var description: String
    @Binding var note: String
    var action: () -> Void
    var onCancel: () -> Void = {}

    var body: some View {
        ZStack {
            Color.colorSurfaceDark.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                contentCard
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))

                Spacer(minLength: 0)
            }
        }
        // Sheet davranışı
        .presentationDetents([.height(normalizeHeight(454))])
        .presentationDragIndicator(.visible)
        .scrollDismissesKeyboard(.interactively)

        // Alt buton barı — klavye açılınca otomatik üstte kalır
        .safeAreaInset(edge: .bottom) {
            actionBar
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(10))
                .background(Color.colorSurfaceDark.opacity(0.98))
                .overlay(
                    Rectangle()
                        .fill(Color.colorSurfaceDark3)
                        .frame(height: 1),
                    alignment: .top
                )
        }

        // Klavye üstü toolbar — aynı butonları burada da göster
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                compactActionBar
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        Text("Buy Item")
            .font(.dmSans(normalize(16), weight: .semibold))
            .foregroundStyle(.colorTextDark)
            .padding(.top, normalizeHeight(18))
            .padding(.bottom, normalizeHeight(10))
            .overlay(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 100)
                    .frame(width: normalizeWidth(120), height: normalizeHeight(1))
                    .foregroundStyle(.colorPrimary1)
            }
    }

    // MARK: - Content Card (eski BuyItemModal içeriği)
    private var contentCard: some View {
        VStack {
            VStack {
                Image("joystick")
                    .resizable()
                    .frame(width: normalizeWidth(70), height: normalizeHeight(75))
                    .padding(.top, normalizeHeight(12))

                HStack(spacing: normalizeWidth(6)) {
                    Text(itemText)
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Text("\(itemPrice) \(itemCurrency)")
                        .font(.dmSans(normalize(14), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                }
                .padding(.top, normalizeHeight(8))

                Text(description)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .padding(.top, normalizeHeight(8))

                HStack {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .frame(width: normalizeWidth(110), height: normalizeHeight(36))
                            .foregroundStyle(.colorSurfaceDark)
                        TextField(
                            "",
                            text: $bidAskText,
                            prompt: Text("BID/ASK")
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                        )
                        .font(.dmSans(normalize(14), weight: .bold))
                        .keyboardType(.numberPad)
                        .foregroundStyle(.colorTextDark)
                        .textFieldStyle(.plain)
                        .multilineTextAlignment(.center)
                        .frame(width: normalizeWidth(110), height: normalizeHeight(36))
                    }

                    Button {
                        action()
                    } label: {
                        ZStack {
                            // İSTEK: BUY button background .colorPrimary1
                            RoundedRectangle(cornerRadius: normalize(8))
                                .frame(width: normalizeWidth(110), height: normalizeHeight(36))
                                .foregroundStyle(.colorPrimary1)

                            let actionTitle: String = bidAskText
                                .trimmingCharacters(in: .whitespacesAndNewlines)
                                .isEmpty ? "BUY" : "BID/ASK"

                            Text(actionTitle)
                                .font(.dmSans(normalize(14), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                        }
                    }
                    .accessibilityIdentifier("InlineBuyButton")
                }
                .padding(.top, normalizeHeight(24))
                .padding(.bottom, normalizeHeight(21))

                TextField(
                    "",
                    text: $note,
                    prompt: Text("Add a short note for the seller (optional).")
                        .italic()
                        .foregroundStyle(.colorTextMutedDark2)
                )
                .font(.dmSans(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextDark)
                .textFieldStyle(.plain)
                .padding(.top, normalizeHeight(8))
                .padding(.bottom, normalizeHeight(20))
                .padding(.leading, normalizeWidth(10))
                .background(
                    RoundedRectangle(cornerRadius: normalize(2))
                        .foregroundStyle(.colorSurfaceDark3)
                )
                .padding(.bottom, normalizeHeight(22))
                .padding(.horizontal, normalizeWidth(27))
            }
        }
        .frame(width: normalizeWidth(284))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorSurfaceDark4)
        )
        .overlay(alignment: .topTrailing) {
            Image("Info")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(normalize(8))
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    // MARK: - Bottom Action Bar
    private var actionBar: some View {
        HStack {
            Button {
                onCancel()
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
                action()
            } label: {
                Text("Buy")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(Color.colorPrimary1)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            }
            .accessibilityIdentifier("BottomBuyButton")
        }
    }

    // MARK: - Keyboard Compact Bar (Toolbar)
    private var compactActionBar: some View {
        HStack(spacing: normalizeWidth(10)) {
            Button("Cancel", action: onCancel)
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.colorSurfaceDark3)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            Button("Buy", action: action)
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorBackgroundDark)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.colorPrimary1)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}
