//
//  NewHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct NewHeader: View {
    @Environment(\.openSidebar) var openSidebar
    var pageName: String
    var body: some View {
        //NEW HEADER
        VStack {
            HStack {
                Text(pageName)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color(hex: "FFFFFF"))
                    .onTapGesture {
                        withAnimation(
                            .spring(response: 0.4, dampingFraction: 0.8)
                        ) {
                            hapticFeedback()
                            openSidebar()
                        }
                    }
                
                Spacer()

                CircularStrokeImageButton(imageName: "ClockClockwise")
                    .padding(.trailing, normalizeWidth(12))

                CircularStrokeImageButton(imageName: "Users")
                    .padding(.trailing, normalizeWidth(12))

                CircularStrokeImageButton(imageName: "ArrowsDownUp2")

            }
            .padding(.leading, normalizeWidth(32))
            .padding(.trailing, normalizeWidth(18))
        }
        .padding(.top, normalizeHeight(12))
    }
}

