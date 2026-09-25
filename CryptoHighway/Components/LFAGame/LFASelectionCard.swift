//
//  LFASelectionCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

struct LFASelectionCard<T: Hashable>: View {
    // Component Parametreleri
    let title: String
    let options: [T]
    @Binding var selection: T
    let titleProvider: (T) -> String

    var body: some View {
        VStack(spacing: 0) {
            
            // BAŞLIK KISMI
            Text(title)
                .font(.inter(normalize(12), weight: .bold))
                .foregroundStyle(.colorTextMutedDark2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(16))
            
            // KART VE BUTONLAR KISMI
            VStack(spacing: 0) {
                ForEach(options, id: \.self) { option in
                    Button {
                        hapticFeedback()   // 12.0 · seçim
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selection = option
                        }
                    } label: {
                        HStack {
                            Text(titleProvider(option))
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(
                                    selection == option ? .colorPrimary1 : .colorTextDark
                                )
                            
                            Spacer()
                            
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.vertical, normalizeHeight(12))
                        .background(
                            selection == option
                            ? Color.colorPrimary1.opacity(0.15)
                            : Color.clear
                        )
                        .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    
            
                    if option != options.last {
                        Rectangle()
                            .frame(height: 1)
                            .foregroundStyle(.colorTextMutedDark.opacity(0.2))
                    }
                }
            }
            .background(Color.colorSurfaceDark.opacity(0.5))
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(12))
                    .stroke(.colorTextMutedDark.opacity(0.2), lineWidth: normalize(1))
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        .padding(.top, normalizeHeight(16))
    }
}

