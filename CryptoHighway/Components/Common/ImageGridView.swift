import Kingfisher
// ImageGridView.swift
import SwiftUI

struct ImageGridView: View {
    // String yerine AvatarData dizisi alıyoruz
    var avatars: [AvatarData]

    // Seçilen avatarın URL'sini tutacağız
    @Binding var selectedAvatarUrl: String

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeWidth(16)) {
            // FIX (audit HIGH): her hücre KENDİ isFailed state'ini tutar. Önceden tek
            // paylaşılan @State vardı; bir avatarın KFImage.onFailure'ı TÜM grid'i xmark'a
            // çeviriyordu. Hücre alt-view'a çıkarıldı → izole hata.
            ForEach(avatars) { avatar in
                AvatarGridCell(avatar: avatar, selectedAvatarUrl: $selectedAvatarUrl)
            }
        }
    }
}

private struct AvatarGridCell: View {
    let avatar: AvatarData
    @Binding var selectedAvatarUrl: String
    @State private var isFailed: Bool = false

    var body: some View {
        Button {
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
            selectedAvatarUrl = avatar.url
        } label: {
            ZStack {
                // Arkaplan Çemberi
                Circle()
                    .frame(width: normalizeWidth(105), height: normalizeWidth(105))
                    .foregroundStyle(Color.rdlGirdi)

                // URL'den Resim Yükleme
                if isFailed {
                    Image(systemName: "xmark.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: normalizeWidth(105), height: normalizeWidth(105))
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
                        .frame(width: normalizeWidth(105), height: normalizeWidth(105))
                        .clipShape(Circle())
                        .overlay {
                            // Seçili ise etrafına border koy
                            if selectedAvatarUrl == avatar.url {
                                Circle().stroke(
                                    LinearGradient(
                                        colors: [Color.rdlKazancCH, Color.rdlMetin],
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
