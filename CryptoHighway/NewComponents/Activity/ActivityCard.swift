//
//  ImplementSignals.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.02.2026.
//

import SwiftUI

struct ActivityCard: View {
    @EnvironmentObject private var router: MainFlowRouter

    var title: String = ""
    var description: String = ""
    var openString: String = ""
    var openValue: String = ""
    var imageName: String = ""
    var bgColor: Color = Color(hex: "009EA7")
    @State private var isPremium: Bool = true
    var body: some View {
        
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(title)
                    .font(.inter(normalize(17), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.horizontal, normalizeWidth(20))

                Text(description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.horizontal, normalizeWidth(20))

                (Text("\(openString): ")
                    .font(.inter(normalize(12), weight: .bold))
                 + Text(openValue)
                    .font(.inter(normalize(12), weight: .regular)))
                .foregroundStyle(.colorTextDark) 
                .padding(.top, normalizeHeight(25))
                .padding(.horizontal, normalizeWidth(20))
            }

            Spacer()

        }
        .padding(.vertical, normalizeHeight(20))
        // 2026-05-07 — Liquid Glass: solid bgColor → ultraThinMaterial +
        // bgColor tint overlay. Continuous corner radius (Apple oval dili).
        .liquidGlassCard(
            cornerRadius: normalize(14),
            tint: bgColor,
            tintOpacity: 0.45
        )
        .overlay(alignment: .top) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.1))
                .padding(.top, normalizeHeight(96))
        }
        .overlay(alignment: .topTrailing) {
            Image(imageName)
                .resizable()
                .frame(width: normalizeWidth(160), height: normalizeHeight(96))
                .zIndex(-1)
        }
        .overlay {
            if !isPremium {
                ZStack {
                    Image("noiseActivityCard")
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                    VStack {
                        HStack{
                            Image("LockKey")
                                 .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                .foregroundStyle(.white)

                            Text("Unlock Streak\nwith Premium")
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.leading)
                        }

                        Button {
                            router.pushPurchase()
                        } label: {
                            Text("Go Premium")
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.black)
                                .padding(.horizontal, normalizeWidth(20))
                                .padding(.vertical, normalizeHeight(8))
                                .background(Color.white)
                                .clipShape(Capsule())
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: normalize(14)))
            }
        }
    }
}

#Preview {
    ActivityCard()
        .environmentObject(MainFlowRouter())
}
