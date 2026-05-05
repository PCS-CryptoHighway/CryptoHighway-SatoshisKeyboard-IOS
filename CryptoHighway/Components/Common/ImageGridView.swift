import Kingfisher
// ImageGridView.swift
import SwiftUI

struct ImageGridView: View {
    // String yerine AvatarData dizisi alıyoruz
    var avatars: [AvatarData]
    @State private var isFailed: Bool = false

    // Seçilen avatarın URL'sini tutacağız
    @Binding var selectedAvatarUrl: String

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeWidth(18)) {
            ForEach(avatars) { avatar in
                Button {
                    selectedAvatarUrl = avatar.url
                } label: {
                    ZStack {
                        // Arkaplan Çemberi
                        Circle()
                            .frame(
                                width: normalizeWidth(105),
                                height: normalizeWidth(105)
                            )
                            .foregroundStyle(.colorSurfaceDark)

                        // URL'den Resim Yükleme
                        if isFailed {
                            Image(systemName: "xmark.circle")
                                .resizable()
                                .scaledToFit()
                                .frame(
                                    width: normalizeWidth(105),
                                    height: normalizeWidth(105)
                                )
                                .clipShape(Circle())
                        } else {
                            KFImage(URL(string: avatar.url))
                                .placeholder {
                                    ProgressView()
                                }
                                .onFailure { _ in
                                    isFailed = true
                                }
                                .cacheMemoryOnly()
                                .resizable()
                                .scaledToFit()
                                .frame(
                                    width: normalizeWidth(105),
                                    height: normalizeWidth(105)
                                )
                                .clipShape(Circle())
                                .overlay {
                                    // Seçili ise etrafına border koy
                                    if selectedAvatarUrl == avatar.url {
                                        Circle().stroke(
                                            LinearGradient(
                                                colors: [
                                                    .colorPrimary1,
                                                    .colorTextDark,
                                                ],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            ),
                                            lineWidth: normalize(3)
                                        )
                                    }
                                }
                        }
                    }
                }
                .buttonStyle(LFAPressStyle())
            }
        }
    }
}
