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
    /// Eylemin RET sebebi — tuşların hemen altında (hata yerinde). `nil`
    /// iken hiçbir şey çizilmez; varsayılan davranış değişmez.
    var hata: String? = nil
    var action: () -> Void = {}
    var body: some View {
        ZStack {
            Color.rdlGirdi
                .ignoresSafeArea()

            VStack {
                Text(LocalizedStringKey(title))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(24))

                Text(LocalizedStringKey(description))
                    .font(.inter(normalize(12), weight: .semibold))
                    .foregroundStyle(Color.rdlSolukAcik)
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
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                            .padding(.vertical, normalizeHeight(8))
                            .frame(width: normalizeWidth(140))
                            .padding(.horizontal, normalizeWidth(8))
                            .background(
                                (buttonColors != nil
                                    && buttonColors!.indices.contains(0))
                                    ? buttonColors![0]
                                    : Color.rdlGirdi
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
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                            .padding(.vertical, normalizeHeight(8))
                            .frame(width: normalizeWidth(140))
                            .padding(.horizontal, normalizeWidth(8))
                            .background(
                                (buttonColors != nil
                                    && buttonColors!.indices.contains(1))
                                    ? buttonColors![1]
                                    : Color.rdlKazancCH
                            )
                            .clipShape(
                                RoundedRectangle(cornerRadius: normalize(16))
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

                if let hata {
                    Text(hata)
                        .font(.interOlcekli(normalize(12), relativeTo: .caption, weight: .medium))
                        .foregroundStyle(Color.rdlZararCH)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                }
            }
        }
        .presentationDetents([.height(normalizeHeight(sheetHeight + (hata == nil ? 0 : 44)))])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()
    }
    .sheet(
        isPresented: .constant(true),
        content: {
            DeleteItemSheet(title: "Delete Item", description: "Delete Item")
        }
    )

}
