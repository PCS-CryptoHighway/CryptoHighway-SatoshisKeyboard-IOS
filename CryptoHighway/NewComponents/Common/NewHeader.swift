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
                    .foregroundStyle(Color.rdlMetin)
                    .onTapGesture {
                        withAnimation(
                            .spring(response: 0.4, dampingFraction: 0.8)
                        ) {
                            hapticFeedback()
                            openSidebar()
                        }
                    }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                
                Spacer()

                CircularStrokeImageButton(imageName: "ClockClockwise")
                    .padding(.trailing, normalizeWidth(12))

                CircularStrokeImageButton(imageName: "Users")
                    .padding(.trailing, normalizeWidth(12))

                CircularStrokeImageButton(imageName: "ArrowsDownUp2")

            }
            .padding(.leading, normalizeWidth(32))
            .padding(.trailing, normalizeWidth(16))
        }
        .padding(.top, normalizeHeight(12))
    }
}

