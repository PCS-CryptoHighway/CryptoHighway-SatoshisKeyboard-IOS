//
//  DeleteItemSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 7.10.2025.
//

import SwiftUI

struct DeleteItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    var title: String
    var description: String
    var buttonColors: [Color]? = nil
    var cancelButtonName: String = "Cancel"
    var cancelAction: (() -> Void)? = nil
    var actionButtonName: String = "Delete"
    // Uzun açıklamalar (ör. hesap silme + abonelik uyarısı) 212'ye sığmaz;
    // çağıran yer ihtiyacına göre yükseltir, varsayılan davranış değişmez.
    var sheetHeight: CGFloat = 212
    var action: () -> Void = {}
    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()

            VStack {
                Text(LocalizedStringKey(title))
                    .font(.dmSans(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(24))

                Text(LocalizedStringKey(description))
                    .font(.dmSans(normalize(12), weight: .semibold))
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.top, normalizeHeight(24))
                    .multilineTextAlignment(.center)

                HStack {
                    Button {
                        hapticFeedback()
                        if let cancelAction {
                            cancelAction()
                        } else {
                            dismiss()
                        }
                    } label: {
                        Text(cancelButtonName)
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.vertical, normalizeHeight(10))
                            .frame(width: normalizeWidth(140))
                            .padding(.horizontal, normalizeWidth(10))
                            .background(
                                (buttonColors != nil
                                    && buttonColors!.indices.contains(0))
                                    ? buttonColors![0]
                                    : Color.colorSurfaceDark4
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: normalize(16))
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                    Spacer()

                    Button {
                        hapticFeedback()
                        action()
                    } label: {
                        Text(LocalizedStringKey(actionButtonName))
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.vertical, normalizeHeight(10))
                            .frame(width: normalizeWidth(140))
                            .padding(.horizontal, normalizeWidth(10))
                            .background(
                                (buttonColors != nil
                                    && buttonColors!.indices.contains(1))
                                    ? buttonColors![1]
                                    : Color.colorPrimary1
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: normalize(16))
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

            }
        }
        .presentationDetents([.height(normalizeHeight(sheetHeight))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()
    }
    .sheet(
        isPresented: .constant(true),
        content: {
            DeleteItemSheet(title: "Delete Item", description: "Delete Item")
        }
    )

}
