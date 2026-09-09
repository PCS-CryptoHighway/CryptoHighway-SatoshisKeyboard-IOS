    //
    //  AvatarCategory.swift
    //  CryptoHighway
    //
    //  Created by Mahmut Özkan on 10.09.2025.
    //

    import SwiftUI

    struct AvatarCategory: View {
        var name: String
        @Binding var selected: Bool
        var action: () -> Void
        var body: some View {
            Button {
                hapticFeedback()   // seçim hissi (indeks:12.0)
                action()
            } label: {
                ZStack{
                    RoundedRectangle(cornerRadius: normalize(2))
                        .frame(width: normalizeWidth(112), height: normalizeHeight(28))
                        .foregroundStyle(selected ? .colorSurfaceDark4 : .colorSurfaceDark)
                    
                    Text(LocalizedStringKey(name))
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                }
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
        }
    }
