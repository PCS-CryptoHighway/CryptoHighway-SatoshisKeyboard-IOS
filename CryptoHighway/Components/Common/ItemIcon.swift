//
//  ItemIcon.swift
//  CryptoHighway
//
//  Item ikonu — tek nokta. Bilinen itemCode için elle yazılmış yerel vektör
//  (SVG) asset'i (`item-<x>`) gösterir; yoksa mevcut remote `imageUrl` (KFImage)
//  fallback. Geriye-uyumlu: bilinmeyen kod → eski davranış (imageUrl). Yeni ikon
//  eklemek = `Assets/Images/items/item-<x>.imageset` SVG + aşağıdaki switch'e satır.
//
//  Neden yerel SVG: prod item görselleri Firebase `items/`'ta raster; foto-AI
//  raster bu ortamda üretilemez, ama vektör ikon elle yazılır + app SVG'yi natif
//  render eder (chip'ler gibi). Tutarlı/temiz ikon seti.
//

import SwiftUI
import Kingfisher

struct ItemIcon: View {
    let itemCode: String?
    let imageUrl: String?
    /// nil → frame koyma (parent/TierFrameView boyutlandırır). Değer → sabit kare.
    var size: CGFloat? = nil
    var contentMode: ContentMode = .fit

    var body: some View {
        image
            .aspectRatio(contentMode: contentMode)
            .frame(width: size, height: size)
    }

    @ViewBuilder
    private var image: some View {
        if let asset = Self.localAsset(for: itemCode) {
            Image(asset).resizable()
        } else if let raw = imageUrl, let url = URL(string: raw) {
            KFImage(url)
                .placeholder { ProgressView() }
                .cacheMemoryOnly()
                .resizable()
        } else {
            Image(systemName: "cube.box.fill")
                .resizable()
                .foregroundStyle(.gray.opacity(0.4))
        }
    }

    /// itemCode → yerel SVG asset adı. YALNIZ asset'i mevcut olan kodlar döner;
    /// gerisi nil → imageUrl fallback. (Faz 1: fire/aps/omegatsu.)
    static func localAsset(for itemCode: String?) -> String? {
        switch itemCode {
        case "FIRE_MASTER": return "item-fire"
        case "APS_MASTER": return "item-aps"
        case "OMEGATSU_MASTER": return "item-omegatsu"
        // Faz 2: ULTIMATE_MASTER, ATACK_MASTER, REFINE_MASTER, KEYBOARD,
        //        PRISM_REFRACTOR, GOLD, REFINEMENT_BOOST_SCROLL, REFINEMENT_COPY_SCROLL
        default:
            return nil
        }
    }
}
