//
//  ControllersItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 19.09.2025.
//

// ─────────────────────────────────────────────────────────────────────────────
// i18n:[ÖLÜ] — 2026-08-16, ÖLÇÜLDÜ (rota taraması, tahmin değil)
//
// Bu yüzeye giden ROTA YOK. `GamesHubView` MINERIFT ve MERGEFALL'ı
// `forgingCard(...)` ile çiziyor (GamesHubView.swift:44-53) — o kart bir
// `Button` DEĞİL, dövülme hâlindeki modülün ilanı. Canlı tek modül DŌJŌ
// (`pushFightArenaGate`). `MainFlowRouter`da `pushMineRift`/`pushMergeFall`
// yok; repo genelinde bu tipe giden tek referans zinciri kendi içinde kapalı.
//
// NE ANLAMA GELİR: buradaki hiçbir dize bir oyuncuya ULAŞMIYOR. Bu yüzden
// `strings_doctor` dil cırcırları (C8-C12) bu dosyayı SAYMAZ — ölü yüzeyin
// çevirisi, sürüme giren `.strings` tablosunu hiç okunmayacak satırlarla
// şişirir ve GERÇEK borcu gizler.
//
// SİLİNMEZ ([[feedback-transform-dont-delete]]): korunan şey render yolu
// değil BİLGİ. Modül gerçekten açılırsa bu mühür kaldırılır ve dosya aynı
// turda dil kapısından geçirilir — mühürün kalkması dilin borcunu da açar.
// ─────────────────────────────────────────────────────────────────────────────
import SwiftUI

struct ControllersItem: View {
    // Props (BodiesItem ile aynı düzen)
    let imageName: String
    let title: String
    let subtitle: String
    var cornerRadius: CGFloat = normalize(10)
    var onTap: (String) -> Void = { _ in }

    // Opsiyonel: Info ikonuna özel aksiyon
    var onInfoTap: (() -> Void)? = nil
    var infoIconName: String = "Info"
    
    var body: some View {
        Button {
            onTap(imageName)
        } label: {
            ZStack(alignment: .topTrailing){

                HStack(alignment: .top, spacing: normalizeWidth(12)){
                    Image(imageName)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorTextDark)

                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        Text(title)
                            .font(.dmSans(normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextDark)

                        Text(subtitle)
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextMutedDark2)
                    }

                    Spacer(minLength: 0)
                }
                .padding(normalizeWidth(16))

                // Sağ üst Info ikonu (ayrı aksiyon opsiyonel)
                Group {
                    if let onInfoTap {
                        Button(action: onInfoTap) {
                            Image(infoIconName)
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(10), height: normalizeWidth(10))
                                .foregroundStyle(.colorTextMutedDark2)
                        }
                        .buttonStyle(LFAPressStyle())
                    } else {
                        Image(infoIconName)
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(10), height: normalizeWidth(10))
                            .foregroundStyle(.colorTextMutedDark2)
                    }
                }
                .padding(.top, normalizeHeight(8))
                .padding(.trailing, normalizeWidth(8))

            }
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .foregroundStyle(.colorSurfaceDark3)
            )
            .contentShape(RoundedRectangle(cornerRadius: cornerRadius))
        }
        .buttonStyle(LFAPressStyle())
        .padding(.horizontal, normalizeWidth(16))
    }
}

// MARK: - Dummy data for testing and previews
extension ControllersItem {
    static func controllersItems(onTap: @escaping (String) -> Void = { _ in }) -> [ControllersItem] {
        [
            ControllersItem(imageName: "arrow2", title: "Controller 1", subtitle: "Item description", onTap: onTap),
            ControllersItem(imageName: "arrow3",           title: "Controller 2", subtitle: "Item description", onTap: onTap),
            ControllersItem(imageName: "buff1",          title: "Controller 3", subtitle: "Item description", onTap: onTap),
            ControllersItem(imageName: "buff2",         title: "Controller 4", subtitle: "Item description", onTap: onTap),
            ControllersItem(imageName: "controller-star",            title: "Controller 5", subtitle: "Item description", onTap: onTap),
            ControllersItem(imageName: "shield",           title: "Controller 6", subtitle: "Item description", onTap: onTap),
        ]
    }

    /// Convenience for previews/tests
    static var previewControllers: [ControllersItem] { controllersItems() }
}

#Preview {
    ScrollView {
        VStack(spacing: normalizeHeight(12)) {
            ForEach(Array(ControllersItem.previewControllers.enumerated()), id: \.offset) { _, item in
                item
            }
        }
        .padding(.vertical, normalizeHeight(16))
        .background(Color.colorSurfaceDark)
    }
}
