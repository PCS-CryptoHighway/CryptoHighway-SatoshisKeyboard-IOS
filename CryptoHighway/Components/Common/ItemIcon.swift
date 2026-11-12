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
import UIKit
import Kingfisher

struct ItemIcon: View {
    let itemCode: String?
    let imageUrl: String?
    /// nil → frame koyma (parent/TierFrameView boyutlandırır). Değer → sabit kare.
    var size: CGFloat? = nil
    // SwiftUI.ContentMode olarak nitele — Kingfisher de ContentMode tanımlar (ambiguous).
    var contentMode: SwiftUI.ContentMode = .fit
    /// B6 forge merdiveni — tier verilirse ve kimlik hattı varyantı mevcutsa
    /// ikon tier'la birlikte evrilir (Standard sade → Primal altın nirvana).
    /// Zirve görseli satın alınmaz, yalnız forge ile kazanılır.
    var tier: ItemTier? = nil
    /// Veteran yaldızı — kullanımla KAZANILIR (25 Omegatsu chain takılıyken),
    /// asla satılmaz. brandGold yıldız = kazanılan dil (kanon).
    var gilded: Bool = false

    var body: some View {
        content
            .frame(width: size, height: size)
            .overlay(alignment: .bottomLeading) {
                if gilded {
                    Image(systemName: "star.fill")
                        .font(.system(size: normalize(9), weight: .black))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .shadow(color: Color.rdlKazima(0.9), radius: 1)
                        .offset(x: -normalize(2), y: normalize(2))
                        .allowsHitTesting(false)
                        // KULLANIM YALDIZI a11y (2026-09-11): yıldız VoiceOver'da
                        // SESSİZDİ — sembol adı okunuyordu, kazanım değil.
                        // Kazanılmış bir işaretin duyurulmaması bir kayıptır.
                        // JEST EKLENMEZ (yıldız düğme değildir); yalnız etiket.
                        // Metin sunucu bildirimi METINLER['a11y-yildiz'] aynası
                        // (`Worn.strings`, EN+TR; nöbet Y2/Y5).
                        .accessibilityLabel(WornMetin.t("worn.a11y.gilded"))
                }
            }
    }

    /// Tier varyantı: yalnız BUSHIDO_ hattında ve asset gerçekten bundle'da
    /// varsa (UIImage kontrolü) — yoksa base ikona düşer (kırılmaz).
    private var resolvedAsset: String? {
        guard let base = Self.localAsset(for: itemCode) else { return nil }
        let isIdentityLine =
            itemCode?.hasPrefix("BUSHIDO_") == true || itemCode?.hasPrefix("TEMPEST_") == true
                || itemCode?.hasPrefix("TETSU_") == true
        guard let tier, isIdentityLine else { return base }
        let suffix: String?
        switch tier {
        case .standard:      suffix = nil
        case .paragon:       suffix = "paragon"
        case .ancient:       suffix = "ancient"
        case .primalAncient: suffix = "primal"
        }
        guard let suffix else { return base }
        let candidate = "\(base)-\(suffix)"
        return UIImage(named: candidate) != nil ? candidate : base
    }

    @ViewBuilder
    private var content: some View {
        if let asset = resolvedAsset {
            // Bilinen item → elle yazılmış pixel-art SVG.
            Image(asset)
                .resizable()
                .aspectRatio(contentMode: contentMode)
        } else if let raw = imageUrl, !raw.isEmpty, let url = URL(string: raw) {
            // Bilinmeyen ama URL'li → item-default ARKADA durur (spinner YOK),
            // KFImage yüklenince üstüne biner; URL yavaş/başarısız olursa default kalır.
            ZStack {
                Image("item-default")
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                KFImage(url)
                    .cacheMemoryOnly()
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            }
        } else {
            // URL yok → jenerik pixel item ikonu (boş görünmesin).
            Image("item-default")
                .resizable()
                .aspectRatio(contentMode: contentMode)
        }
    }

    /// itemCode → yerel SVG asset adı. YALNIZ asset'i mevcut olan kodlar döner;
    /// gerisi nil → imageUrl fallback. (Faz 1: fire/aps/omegatsu.)
    static func localAsset(for itemCode: String?) -> String? {
        switch itemCode {
        case "FIRE_MASTER": return "item-fire"
        case "APS_MASTER": return "item-aps"
        case "OMEGATSU_MASTER": return "item-omegatsu"
        case "ULTIMATE_MASTER": return "item-ultimate"
        case "ATACK_MASTER": return "item-atack"
        case "REFINE_MASTER": return "item-refine"
        case "KEYBOARD": return "item-keyboard"
        case "PRISM_REFRACTOR": return "item-prism"
        case "GOLD": return "item-gold"
        case "REFINEMENT_BOOST_SCROLL": return "item-boost-scroll"
        case "REFINEMENT_COPY_SCROLL": return "item-copy-scroll"
        // 2026-07-16 — koleksiyon silahları (Merchant Zone vitrini): her item'ın
        // ismine uygun el yazımı pixel-art ikon. DB imageUrl'leri placeholder
        // olduğu için (temizlendi, boş) yerel ikonlar TEK görsel kaynak.
        case "ITM_001": return "item-chaos-blade"
        case "ITM_002": return "item-monkey-sword"
        case "ITM_003": return "item-kebab-knife"
        case "ITM_004": return "item-bulldozer"
        case "ITM_005": return "item-money-lifter"
        case "ITM_006": return "item-bug-cleaner"
        case "ITM_007": return "item-item-magnet"
        case "ITM_008": return "item-shield"
        case "ITM_009": return "item-eraser"
        case "ITM_010": return "item-impaler"
        case "ITM_011": return "item-dawn-spear"
        case "ITM_013": return "item-iosifier"
        case "ITM_015": return "item-androidifier"
        case "CRITICAL_OVERDRIVE": return "item-critical-overdrive"
        case "MOMENTUM_LENS": return "item-momentum-lens"
        // BUSHIDŌ hattı — Ryu Etkisi kimlik koleksiyonu (pixel-art kanon)
        case "BUSHIDO_ZANSHIN_BLADE": return "item-bushido-zanshin-blade"
        case "BUSHIDO_ENSO_BRUSH": return "item-bushido-enso-brush"
        case "BUSHIDO_MUSHIN_KEYS": return "item-bushido-mushin-keys"
        case "BUSHIDO_FUDO_EMBER": return "item-bushido-fudo-ember"
        case "BUSHIDO_IKKEN_TAIKO": return "item-bushido-ikken-taiko"
        // TEMPEST hattı — doktrin ikilisinin öfke yüzü (STOP COUNTING / JUST ATTACK)
        case "TEMPEST_RAIKO_FANG": return "item-tempest-raiko-fang"
        case "TEMPEST_ARASHI_KEYS": return "item-tempest-arashi-keys"
        case "TEMPEST_KAMINARI_DRUM": return "item-tempest-kaminari-drum"
        case "TEMPEST_DENKO_COIL": return "item-tempest-denko-coil"
        case "TEMPEST_SUSANOO_BANNER": return "item-tempest-susanoo-banner"
        // TETSU hattı — KURAL #1: IT IS GOING TO HURT MORE (demir/örs)
        case "TETSU_ANVIL": return "item-tetsu-anvil"
        case "TETSU_HAMMER": return "item-tetsu-hammer"
        case "TETSU_CHAIN": return "item-tetsu-chain"
        case "TETSU_BRAND": return "item-tetsu-brand"
        case "TETSU_CORE": return "item-tetsu-core"
        default:
            return nil
        }
    }
}
