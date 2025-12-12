//
//  PageTitle.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct PageTitle: View {
    var title: String
    var fontSize: CGFloat = 16
    var colors: [Color] = []
    var horizontal: Bool = false
    var body: some View {
        Text(LocalizedStringKey(title))
            .font(.dmSans(normalize(fontSize), weight: .semibold))
            .foregroundStyle(LinearGradient(colors: colors, startPoint: horizontal ? .leading : .top, endPoint: horizontal ? .trailing : .bottom))
    }
}
