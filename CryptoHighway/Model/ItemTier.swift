//
//  ItemTier.swift
//  CryptoHighway
//

import SwiftUI

// MARK: - Tier Constants

struct TierConstants {
    static let standardMax = 10       // 0-9 = Standard
    static let paragonMax  = 1010     // 10-1009 = Paragon
    static let ancientMax  = 11010    // 1010-11009 = Ancient
    // 11010 = Primal Ancient (single level, no sub-levels)
}

// MARK: - Item Tier

enum ItemTier: String, Codable {
    case standard = "STANDARD"
    case paragon = "PARAGON"
    case ancient = "ANCIENT"
    case primalAncient = "PRIMAL_ANCIENT"
}

// MARK: - Tier Display Info

struct TierDisplayInfo {
    let tier: ItemTier
    let prefix: String
    let displayLevel: Int?
    let color: Color
    let glowColor: Color
    let borderWidth: CGFloat

    var isPrimalAncient: Bool { tier == .primalAncient }

    /// Sunucunun DROP RARITY dizesinden tier bilgisi — tek kaynak köprüsü.
    ///
    /// 🔴 NEDEN VAR (2026-08-24): LFA drop töreni kendi renk merdivenini
    /// taşıyordu (`tierColor(_ tier: String)`) ve dört basamağın BİRİ
    /// ayrışmıştı (Normal: `.white` ↔ `.brandMuted`). İki merdiven aynı
    /// seviye uzayını kullanıyor — sunucu `TIER_LEVEL_MAP`i
    /// (Normal 0 · Paragon 10 · Ancient 1010 · Primal 11010) aşağıdaki
    /// `TierConstants` ile BİREBİR hizalı. Yani ayrışma bir domain farkı
    /// değil, iki kopyanın kaçınılmaz sonucuydu.
    ///
    /// ⚠ Eşikler SİHİRLİ SAYI DEĞİL: sunucunun haritası `TierConstants`in
    /// aynısı olduğu için sabitler doğrudan kullanılır. Sunucu haritası
    /// değişirse burası da değişmeli — ve nöbet o hizayı çiviler.
    ///
    /// nil dönüşü BİLİNÇLİ: `"Basic"` bir consumable (item tier'ı değil),
    /// `"None"` ise drop olmadığı anlamına gelir. İkisi de bu merdivende
    /// yaşamaz; çağıran kendi dalını kullanır.
    static func from(dropTier: String) -> TierDisplayInfo? {
        switch dropTier {
        case "Primal":  return from(internalLevel: TierConstants.ancientMax)
        case "Ancient": return from(internalLevel: TierConstants.paragonMax)
        case "Paragon": return from(internalLevel: TierConstants.standardMax)
        case "Normal":  return from(internalLevel: 0)
        default:        return nil
        }
    }

    static func from(internalLevel: Int) -> TierDisplayInfo {
        let level = max(0, internalLevel)

        if level < TierConstants.standardMax {
            return TierDisplayInfo(
                tier: .standard,
                prefix: "",
                displayLevel: level == 0 ? nil : level,
                // 🔴 `.white` → `.brandMuted` (2026-08-24) — ÖLÇÜLMÜŞ AYRIŞMA.
                // Aynı item iki yüzeyde iki farklı renk taşıyordu: envanterde
                // ham `.white`, LFA drop töreninde `Color.brandMuted` ("refined
                // silver"). Ve ikisi AYNI seviye uzayında — sunucunun
                // `TIER_LEVEL_MAP`i (Normal 0 · Paragon 10 · Ancient 1010 ·
                // Primal 11010) `TierConstants` ile birebir hizalı, yani
                // "farklı domain" savunması yok.
                //
                // Dört tier'ın ÜÇÜ zaten aynıydı (Paragon/Ancient/Primal);
                // ayrışan tek basamak buydu.
                //
                // Neden `.brandMuted` kazandı: token, ve seçim gerekçesi
                // yazılı. `.white` bir SEÇİM değil, bir VARSAYILANdı — ham
                // renk (RDL'nin hex/ham-renk yasağının aynı ailesi).
                color: Color.brandMuted,
                glowColor: .clear,
                borderWidth: 2
            )
        } else if level < TierConstants.paragonMax {
            let dl = level - TierConstants.standardMax
            return TierDisplayInfo(
                tier: .paragon,
                prefix: "Paragon",
                displayLevel: dl == 0 ? nil : dl,
                color: Color.tierParagon,
                glowColor: Color.tierParagon.opacity(0.4),
                borderWidth: 3
            )
        } else if level < TierConstants.ancientMax {
            let dl = level - TierConstants.paragonMax
            return TierDisplayInfo(
                tier: .ancient,
                prefix: "Ancient",
                displayLevel: dl == 0 ? nil : dl,
                color: Color.tierAncient,
                glowColor: Color.tierAncient.opacity(0.5),
                borderWidth: 3
            )
        } else {
            return TierDisplayInfo(
                tier: .primalAncient,
                prefix: "Primal Ancient",
                displayLevel: nil,
                color: Color.brandRed,
                glowColor: Color.brandRed.opacity(0.6),
                borderWidth: 4
            )
        }
    }
}

// MARK: - Tier Name Colors

extension ItemTier {
    // 🔴 EN DEĞERLİ EŞYA, "BİR ŞEY BOZUK" RENGİYLE ÇİZİLİYORDU
    //    (2026-09-14 · indeks:21.198 · kare `karne/probe/equip-alt.png`)
    //
    // `Color.swift`in KENDİ yorumu şunu yazıyor:
    //     "statusAlarm ile brandRed ayrı işlerdir: brandRed 'short/zarar'
    //      demek — bir OYUN olayı; statusAlarm 'BİR ŞEY ÇALIŞMIYOR' demek.
    //      Aynı yüzeyde ikisi birden görünebilir, KARIŞMAMALARI GEREKİR."
    //
    // Ama bu satır tam o karışmayı yapıyordu: `statusAlarm` oyunda YALNIZ
    // üç yerde kullanılıyor — FPS bütçe aşımı uyarısı, satın alma hata
    // yüzeyi, ve BURASI. Yani oyuncunun düşürdüğü en nadir parça,
    // "kare bütçesi aşıldı" ile AYNI rengi taşıyordu.
    //
    // ⇒ Kademe merdiveninin sonu artık `brandRed` — ÇÜNKÜ `frameBorderColor`
    //   zaten primal için `brandRed` döndürüyor: ad ile çerçeve nihayet
    //   AYNI ŞEYİ söylüyor. Hata rengi eşya merdiveninden tamamen çıktı.
    var nameColor: Color {
        switch self {
        case .standard:      return .white
        case .paragon:       return Color.brandBlue
        case .ancient:       return Color.kademeAncientAd
        case .primalAncient: return Color.brandRed
        }
    }

    var frameBorderColor: Color {
        switch self {
        // Motif ikizi TierFrameView:163 ile aynı hex — kanon ham kopyayı yasaklar.
        case .standard:      return Color.demirGri
        case .paragon:       return Color.tierParagon
        case .ancient:       return Color.tierAncient
        case .primalAncient: return Color.brandRed
        }
    }

    var backgroundColor: Color {
        switch self {
        case .standard:      return Color.kademeZeminStandart
        case .paragon:       return Color.kademeZeminParagon
        case .ancient:       return Color.kademeZeminAncient
        case .primalAncient: return Color.kademeZeminPrimal
        }
    }
}

// MARK: - Stage Tag (Vitrin-1 — RDL monospaced künye)

extension TierDisplayInfo {
    /// RDL monospaced künye: "PARAGON +3" / "ANCIENT +12" / "PRIMAL ANCIENT · MAX".
    /// Standard'da boş string — Standard sahnede sessizdir (künye takmaz).
    /// Tek kaynak: satır mikro-etiketi + vitrin banner'ı buradan okur.
    var stageTag: String {
        // i18n:[K] — TIER ADI (F3.1). "MAX" merdivenin tepesi, çevrilmez.
            if isPrimalAncient { return "PRIMAL ANCIENT · MAX" }
        guard !prefix.isEmpty else { return "" }
        var tag = prefix.buyukHarf(.kod)
        if let dl = displayLevel { tag += " +\(dl)" }
        return tag
    }
}

// MARK: - Item Name Formatting

func formatItemName(_ name: String, level: Int) -> String {
    let info = TierDisplayInfo.from(internalLevel: level)
    var parts: [String] = []
    if !info.prefix.isEmpty { parts.append(info.prefix) }
    if let dl = info.displayLevel { parts.append("+\(dl)") }
    parts.append(name)
    return parts.joined(separator: " ")
}
