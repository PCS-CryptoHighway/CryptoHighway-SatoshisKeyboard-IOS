//
//  ActivityBackgroundImage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.02.2026.
//

import SwiftUI

struct ActivityBackgroundImage: View {
    var body: some View {
        Image("activity_background")
            .resizable()
            .scaledToFit()
            .ignoresSafeArea()
            .overlay(alignment: .bottom) {
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color.colorTabBar,
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
    }
}

#Preview {
    ActivityBackgroundImage()
}
