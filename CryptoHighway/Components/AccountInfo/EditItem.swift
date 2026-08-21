//
//  EditItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct EditItem: View {
    var title: String
    var info: String
    var body: some View {
        HStack{
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
            Spacer()
            
            // ⚠ `info` VERİDİR (e-posta adresi), anahtar DEĞİL. `LocalizedStringKey`e
            // sarmak deponun kayıtlı tuzağı: bir gün "History" adlı bir değer
            // TR'de "Geçmiş" olur ve `%` içeren dize format'ı çökertir.
            // `title` anahtar olduğu için LSK kalır — ikisi AYNI tip değildir.
            Text(verbatim: info)
                .font(.dmSans(normalize(12), weight: .medium))
                .tint(.colorTextDark)
        }
    }
}

#Preview {
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
        EditItem(title: "Registration Info", info: "sefades@icloud.com")
            .padding(.horizontal)
    }
}
