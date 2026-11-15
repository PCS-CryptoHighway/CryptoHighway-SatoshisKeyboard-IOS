//
//  Avatar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import Kingfisher
import SwiftUI

struct Avatar: View {
    @EnvironmentObject var userVM: UserViewModel

    var imageName: String
    var frame: CGFloat
    var showBadge: Bool = false

    @State private var isFailed: Bool = false

    private var isValidUrl: Bool {
        return !imageName.trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                if !isValidUrl || isFailed {
                    fallbackImage
                } else {
                    KFImage(URL(string: imageName))
                        .placeholder {
                            ProgressView()
                                .frame(
                                    width: frame,
                                    height: frame
                                )
                        }
                        .onFailure { _ in
                            withAnimation {
                                isFailed = true
                            }
                        }
                        .cacheMemoryOnly()
                        .fade(duration: 0.25)
                        .resizable()
                        .scaledToFill()
                        .id(imageName)
                }
            }
            .frame(width: frame, height: frame)
            .clipShape(Circle())
        }
        .frame(width: frame, height: frame)
        .overlay(alignment: .topTrailing) {
            if showBadge && userVM.unreadNotificationCount > 0 {
                badgeView
            }
        }
        .onAppear {
            if showBadge {
                userVM.getUnreadNotificationCount()
            }
        }
        .onChange(of: imageName) { _, _ in
            isFailed = false
        }
    }

    private var fallbackImage: some View {
        Image("human_1")
            .resizable()
            .frame(
                width: frame,
                height: frame
            )
    }

    private var badgeView: some View {
        let badgeSize = frame * 0.35
        let offsetAmount = frame * 0.05

        return ZStack {
            Circle()
                .fill(Color.rdlZararCH)
            Text(verbatim: RozetSayisi.metin(userVM.unreadNotificationCount, tavan: RozetSayisi.bildirimTavani))
                .font(.inter(frame * 0.2, weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
        }
        .frame(
            width: badgeSize,
            height: badgeSize
        )
        .offset(
            x: offsetAmount,
            y: -offsetAmount
        )
    }
}
