//
//  SettingsSectionTitle.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct SettingsSectionTitle: View {
    var title: String
    // Ryu Etkisi — kuşanılan doktrin accent'i başlıkta hairline present eder
    // (WR hesap paneli kimlikle çerçevelenir). nil = nötr (mevcut davranış).
    var accent: Color? = nil
    var body: some View {
        HStack{
            if let accent {
                RoundedRectangle(cornerRadius: 1)
                    .fill(accent.opacity(0.55))
                    .frame(width: 2, height: normalize(10))
                    .padding(.trailing, normalizeWidth(2))
            }
            Text(LocalizedStringKey(title))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
            Spacer()
        }
    }
}
