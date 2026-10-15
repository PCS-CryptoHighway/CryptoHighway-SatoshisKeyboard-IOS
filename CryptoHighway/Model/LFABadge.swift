//
//  LFABadge.swift
//  CryptoHighway
//

import Foundation

struct BadgeStatusResponse: Decodable {
    let data: BadgeStatus
}

struct BadgeStatus: Decodable {
    let setComplete: Bool
    let equippedCount: Int
    let setItems: [SetItem]
    let activeBadge: ActiveBadge?

    struct SetItem: Decodable, Identifiable {
        let itemCode: String
        let equipped: Bool
        /// Sunucu satıra katalog adını eklerse (add-only) o okunur; bugün
        /// `setItems` yalnız `{itemCode, equipped}` gönderir → `nil`.
        let name: String?

        var id: String { itemCode }

        /// KARAR 105 (Blok 296): eşya adı Server kataloğundan. Sabit tablo
        /// ("OmegatsuMaster", "AtackMaster" …) kalktı — aynı kartta pasif
        /// satırı sunucu adını okurken çip başka yazıyordu. Satırda ad yoksa
        /// oyuncunun envanter/kuşanılı listesindeki sunucu adı (`katalog`),
        /// o da yoksa kod olduğu gibi (uydurma ad yok).
        func displayName(katalog: (String) -> String?) -> String {
            EsyaAdi.goster(name ?? katalog(itemCode), kod: itemCode)
        }
    }

    struct ActiveBadge: Decodable {
        let setId: String?
        let itemCode: String?
        let displayName: String
        let description: String?
        let passives: [BadgePassive]?
        /// KARAR 67: pasifin çalıştığı seviye (sahip olunan en yüksek kopya).
        let passiveLevel: Int?
        /// `ACTIVE` | `DORMANT` (eski sunucu göndermez → `nil`).
        let passiveState: String?
        /// KARAR 105 · Server Blok 304 add-only: pasif eşyanın katalog adı
        /// (uyuyan pasifte de dolu; katalogda yoksa `null`). Eski sunucu
        /// göndermez → `nil`; çözüm kırılmaz (`decodeIfPresent`).
        let passiveName: String?

        private enum CodingKeys: String, CodingKey {
            case setId, itemCode, displayName, description, passives, passiveLevel, passiveState, passiveName
        }

        /// 🔴 ÇÖZÜM DÜŞÜYORDU (U2 10-08, Server kaynağıyla ölçüldü): sunucu
        /// `passives`ı `Record<string, number>` (SÖZLÜK) gönderir
        /// (`lfa/badge/badge.service.ts` `slot.passives ?? {}`); burası
        /// `[BadgePassive]` (DİZİ) bekliyordu → rozet seçili her oyuncuda
        /// bütün `BadgeStatus` çözümü düşer, Activity rozet kartı sessizce
        /// boş kalırdı. Sözlük okunur (anahtar sırasıyla); dizi gelirse o da.
        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            setId = try c.decodeIfPresent(String.self, forKey: .setId)
            itemCode = try c.decodeIfPresent(String.self, forKey: .itemCode)
            displayName = try c.decode(String.self, forKey: .displayName)
            description = try c.decodeIfPresent(String.self, forKey: .description)
            if let sozluk = try? c.decodeIfPresent([String: Double].self, forKey: .passives) {
                passives = sozluk
                    .map { BadgePassive(key: $0.key, value: $0.value) }
                    .sorted { $0.key < $1.key }
            } else {
                passives = try? c.decodeIfPresent([BadgePassive].self, forKey: .passives)
            }
            passiveLevel = try c.decodeIfPresent(Int.self, forKey: .passiveLevel)
            passiveState = try c.decodeIfPresent(String.self, forKey: .passiveState)
            passiveName = (try? c.decodeIfPresent(String.self, forKey: .passiveName)) ?? nil
        }

        /// Rozet pasif çipinin adı: `passiveName ?? katalog(itemCode) ?? itemCode`
        /// (KARAR 105); kod da yoksa sunucunun `displayName`i.
        func pasifAdi(katalog: (String) -> String?) -> String {
            guard let itemCode else { return displayName }
            return EsyaAdi.goster(passiveName ?? katalog(itemCode), kod: itemCode)
        }

        var uyuyor: Bool { passiveState == LFAPasifDurumu.uyuyor }
    }

    struct BadgePassive: Decodable, Identifiable {
        let key: String
        let value: Double

        var id: String { key }

        /// KARAR 66: `usdMultiplier` (kod adı KALIR) artık Gold bonusudur ve
        /// tek satırda okunur — etiket + değer ayrımı yok (`LFAGoldBonusu`).
        var goldBonusu: Bool { key == LFAGoldBonusu.statAnahtari }

        var displayLabel: String {
            switch key {
            case LFAGoldBonusu.statAnahtari: return LFAGoldBonusu.satir(yuzde: value)
            // Aynı rol (stat adı) tek sözlükten: `stat.<EŞYA>` EN+TR
            // (`ItemBlueprint.statLabel` ile aynı anahtarlar). Sabit EN idi.
            case "apsBonus": return AppLocale.t("stat.APS_MASTER", value: "APS Bonus")
            case "omegatsuMultiplier": return AppLocale.t("stat.OMEGATSU_MASTER", value: "Omegatsu Multiplier")
            case "fireStackLimit": return AppLocale.t("stat.FIRE_MASTER", value: "Fire Stack Limit")
            case "comboDamageBonus": return AppLocale.t("stat.ATACK_MASTER", value: "Combo Damage")
            default: return key
            }
        }
    }
}

/// Rozet pasifinin durumu — Server `v3-badge/pasif.sahiplik.ts` `PasifDurumu`.
enum LFAPasifDurumu {
    static let aktif = "ACTIVE"
    static let uyuyor = "DORMANT"
}

/// KARAR 66 + 68 — Ultimate bonusu sanal $ değil GOLD öder; oyuncu başına
/// UTC günde en çok 1.000 Gold (Server `ULTIMATE_GOLD_GUNLUK_TAVAN`; sayı
/// metnin içinde yazılı, `u2_ekonomi_guard` Server sabitiyle karşılaştırır).
/// Gold bonusunun oyuncuya söylendiği her yer bu tek kapıdan geçer.
enum LFAGoldBonusu {
    /// Sunucunun stat anahtarı (`item.blueprint.ts`); kod adı değişmedi.
    static let statAnahtari = "usdMultiplier"

    /// "Gold bonus +70% · up to 1,000 Gold a day" / "Gold bonusu +%70 · günde en çok 1.000 Gold".
    static func satir(yuzde: Double) -> String {
        let govde = yuzde == yuzde.rounded()
            ? TrueScale.exact(Int(yuzde), dil: AppLocale.paraDili)
            : SKSayi.sayi(yuzde, hane: 1, dil: AppLocale.paraDili)   // K6: TR `70,5`
        return AppLocale.t("lfa.gold.bonusLine", govde)
    }

    /// Ultimate sonucu: "+700 Gold · Ultimate bonus". Sunucu tamsayı dize yollar.
    static func kazanc(_ gold: String) -> String? {
        guard let n = Int(gold), n > 0 else { return nil }
        return AppLocale.t("lfa.gold.earned", TrueScale.exact(n, dil: AppLocale.paraDili))
    }
}
