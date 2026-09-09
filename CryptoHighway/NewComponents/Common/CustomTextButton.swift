// i18n:[ÖLÜ] — 2026-09-09, ÖLÇÜLDÜ (rota taraması, tahmin değil):
// `CustomTextButton` tipine deponun tamamında TEK atıf var, o da bu
// dosyanın kendi tanımı — yani ÇAĞRISIZ. `ArrowLeft` ile aynı sınıf
// (o dosyanın başlığı da 'tip ÇAĞRISIZ: bu dokunuş hiç yaşanmıyor'
// diyor). Ölü tipi tamir etmek kazanç değildir.
//
//  CustomTextButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.02.2026.
//

import SwiftUI

struct CustomTextButton: View {
    var text: String = ""
    var fontSize: CGFloat = 13
    var fontWeight: Font.Weight = .medium
    var textColor: Color = .colorTextDark
    var iconColor: Color = .colorTextDark
    var imageWidth: CGFloat = 16
    var action: () -> Void = { }
    
    var body: some View {
        Button {
            action()
        } label: {
            HStack {
                Text(text)
                    .font(.inter(normalize(fontSize), weight: fontWeight))
                    .foregroundStyle(textColor)

                Image("CaretRight")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(iconColor)
                    .frame(
                        width: normalizeWidth(imageWidth),
                        height: normalizeWidth(imageWidth)
                    )
            }
        }
    }
}

#Preview {
    CustomTextButton()
}
