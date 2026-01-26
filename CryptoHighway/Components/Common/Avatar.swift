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

    // URL'in geçerli olup olmadığını basitçe kontrol edelim
    private var isValidUrl: Bool {
        return !imageName.trimmingCharacters(in: .whitespacesAndNewlines)
            .isEmpty
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Group {
                // Eğer URL boşsa YA DA yükleme hata verdiyse Placeholder göster
                if !isValidUrl || isFailed {
                    fallbackImage
                } else {
                    KFImage(URL(string: imageName))
                        .placeholder {
                            ProgressView()
                                .frame(
                                    width: normalizeWidth(frame),
                                    height: normalizeWidth(frame)
                                )
                        }
                        .onFailure { _ in
                            // Hata durumunda state'i güncelle
                            withAnimation {
                                isFailed = true
                            }
                        }
                        .cacheMemoryOnly()
                        .fade(duration: 0.25)
                        .resizable()
                        .scaledToFill()
                        // Kingfisher'ın aynı URL tekrar tetiklenirse algılaması için ID ekleyebilirsin
                        .id(imageName)
                }
            }
            .frame(width: normalizeWidth(frame), height: normalizeWidth(frame))
            .clipShape(Circle())

            // Badge Kısmı
            if showBadge && userVM.unreadNotificationCount > 0 {
                badgeView
            }
        }
        .frame(width: normalizeWidth(frame), height: normalizeWidth(frame))
        .onAppear {
            userVM.getUnreadNotificationCount()
        }
        // ÖNEMLİ: URL değiştiğinde hata durumunu sıfırla
        .onChange(of: imageName) { _, _ in
            isFailed = false
        }
    }

    // Kod temizliği için Fallback Image'ı ayırdım
    private var fallbackImage: some View {
        Image("human_1")  // Buraya projenin varsayılan "no-user" ikonu gelmeli
            .resizable()
            .scaledToFill()
    }

    // Kod temizliği için Badge View'ı ayırdım
    private var badgeView: some View {
        Text("\(userVM.unreadNotificationCount)")
            .font(.inter(frame * 0.2, weight: .bold))
            .foregroundStyle(.colorTextDark)
            .padding(5)
            .background(.colorError)
            .clipShape(Circle())
            .offset(x: frame * 0.2, y: -frame * 0.2)
    }
}
