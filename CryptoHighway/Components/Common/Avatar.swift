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

    var body: some View {

        ZStack(alignment: .topTrailing) {

            Group {
                if isFailed {
                    Image("human_1")
                        .resizable()
                        .scaledToFill()
                } else {
                    KFImage(URL(string: imageName))
                        .placeholder {
                            ProgressView()
                                .frame(
                                    width: normalizeWidth(frame),
                                    height: normalizeWidth(frame)
                                )
                        }
                        .onFailure { _ in isFailed = true }
                        .cacheMemoryOnly()
                        .fade(duration: 0.25)
                        .resizable()
                        .scaledToFill()
                }
            }
            .frame(width: normalizeWidth(frame), height: normalizeWidth(frame))
            .clipShape(Circle())

            if showBadge {
                if userVM.unreadNotificationCount > 0 {
                    Text("\(userVM.unreadNotificationCount)")
                        .font(.inter(frame * 0.2, weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(5)
                        .background(.colorError)
                        .clipShape(Circle())
                        .offset(x: frame * 0.2, y: -frame * 0.2)
                }
            }
        }
        .frame(width: normalizeWidth(frame), height: normalizeWidth(frame))
        .onAppear {
            userVM.getUnreadNotificationCount()
        }
    }
}
