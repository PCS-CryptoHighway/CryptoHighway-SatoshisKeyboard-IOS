//
//  LFAEquipment.swift
//  CryptoHighway
//

import Foundation

// MARK: - Equipped Items Response
struct EquippedItemsResponse: Decodable {
    let data: [EquippedGameItem]
}

struct EquippedGameItem: Decodable, Identifiable, Equatable {
    let id: String
    let name: String
    let imageUrl: String
    let itemCode: String
    let equippedSlot: Int?
    let availableQuantity: Int
    let level: Int?

    var displayName: String {
        formatItemName(name, level: level ?? 0)
    }

    var tierInfo: TierDisplayInfo {
        TierDisplayInfo.from(internalLevel: level ?? 0)
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, imageUrl, itemCode, equippedSlot, availableQuantity
        case level, currentLevel, itemLevel
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        imageUrl = try c.decode(String.self, forKey: .imageUrl)
        itemCode = try c.decode(String.self, forKey: .itemCode)
        equippedSlot = try c.decodeIfPresent(Int.self, forKey: .equippedSlot)
        availableQuantity = (try? c.decode(Int.self, forKey: .availableQuantity)) ?? 1

        // Try multiple possible key names for level
        if let l = try? c.decode(Int.self, forKey: .level) {
            level = l
        } else if let l = try? c.decode(Int.self, forKey: .currentLevel) {
            level = l
        } else if let l = try? c.decode(Int.self, forKey: .itemLevel) {
            level = l
        } else if let s = try? c.decode(String.self, forKey: .level), let l = Int(s) {
            level = l
        } else {
            level = nil
        }
    }

    init(id: String, name: String, imageUrl: String, itemCode: String, equippedSlot: Int?, availableQuantity: Int, level: Int?) {
        self.id = id; self.name = name; self.imageUrl = imageUrl; self.itemCode = itemCode
        self.equippedSlot = equippedSlot; self.availableQuantity = availableQuantity; self.level = level
    }
}

// MARK: - Available Game Items Response
struct GameItemsResponse: Decodable {
    let data: [UserGameItem]
}

struct UserGameItem: Decodable, Identifiable {
    let id: String
    let name: String
    let imageUrl: String
    let itemCode: String
    let availableQuantity: Int
    let level: Int?

    var displayName: String {
        formatItemName(name, level: level ?? 0)
    }

    var tierInfo: TierDisplayInfo {
        TierDisplayInfo.from(internalLevel: level ?? 0)
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, imageUrl, itemCode, availableQuantity
        case level, currentLevel, itemLevel
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        imageUrl = try c.decode(String.self, forKey: .imageUrl)
        itemCode = try c.decode(String.self, forKey: .itemCode)
        availableQuantity = (try? c.decode(Int.self, forKey: .availableQuantity)) ?? 1

        // Try multiple possible key names for level
        if let l = try? c.decode(Int.self, forKey: .level) {
            level = l
        } else if let l = try? c.decode(Int.self, forKey: .currentLevel) {
            level = l
        } else if let l = try? c.decode(Int.self, forKey: .itemLevel) {
            level = l
        } else if let s = try? c.decode(String.self, forKey: .level), let l = Int(s) {
            level = l
        } else {
            level = nil
        }
    }

    init(id: String, name: String, imageUrl: String, itemCode: String, availableQuantity: Int, level: Int?) {
        self.id = id; self.name = name; self.imageUrl = imageUrl; self.itemCode = itemCode
        self.availableQuantity = availableQuantity; self.level = level
    }
}

// MARK: - Equip Request / Response
struct EquipItemRequest: Encodable {
    let userItemId: String
    let gameSlug: String
    let slot: Int
}

struct EquipItemResponse: Decodable {
    let data: EquippedGameItem
}

// MARK: - Item Stat Blueprints
enum ItemBlueprint: String, CaseIterable {
    case ultimateMaster = "ULTIMATE_MASTER"
    case apsMaster = "APS_MASTER"
    case omegatsuMaster = "OMEGATSU_MASTER"
    case fireMaster = "FIRE_MASTER"
    case atackMaster = "ATACK_MASTER"

    var statName: String {
        switch self {
        case .ultimateMaster: return "Gold Bonus"   // KARAR 66 — kod adı usdMultiplier, ödeme Gold
        case .apsMaster: return "APS Bonus Limit"
        case .omegatsuMaster: return "Omegatsu Multiplier"
        case .fireMaster: return "Fire Stack Limit"
        case .atackMaster: return "Combo Damage Bonus"
        }
    }

    /// OMEGATSU taban 0 + `minStat` 1 (Blok 315, KARAR 109) — Server
    /// `item.blueprint.ts` aynası. Eski taban 1 gösterimi `1 + seviye`
    /// basıyordu; motor (`lfa.redis.ts`) `max(1, seviye)` uygular.
    var base: Double {
        switch self {
        case .ultimateMaster: return 20
        case .apsMaster: return 0
        case .omegatsuMaster: return 0
        case .fireMaster: return 0
        case .atackMaster: return 0
        }
    }

    var standardScaling: Double {
        switch self {
        case .ultimateMaster: return 5
        case .apsMaster: return 1
        case .omegatsuMaster: return 1
        case .fireMaster: return 1
        case .atackMaster: return 1
        }
    }

    var paragonScaling: Double {
        switch self {
        case .ultimateMaster: return 1
        case .apsMaster: return 1
        case .omegatsuMaster: return 1
        case .fireMaster: return 1
        case .atackMaster: return 1
        }
    }

    /// Stat TABANI — sonuç bundan aşağı inmez (Server `minStats` aynası,
    /// Blok 313/315 · KARAR 109). Motor bir büyüklüğü `max(taban, seviye)`
    /// okuyorsa gösterim aynı sayıyı basar. Yalnız gereken taslak taşır.
    var minStat: Double? {
        switch self {
        case .omegatsuMaster: return 1
        case .ultimateMaster, .apsMaster, .fireMaster, .atackMaster: return nil
        }
    }

    /// Final = Base + (min(level, 10) × standardScaling) + (max(0, level - 10) × paragonScaling),
    /// `minStat` varsa o tabandan aşağı inmez.
    func computeStat(level: Int) -> Double {
        let lvl = max(0, level)
        let standard = Double(min(lvl, 10)) * standardScaling
        let paragon = Double(max(0, lvl - 10)) * paragonScaling
        let deger = base + standard + paragon
        guard let taban = minStat else { return deger }
        return max(taban, deger)
    }

    static func from(itemCode: String) -> ItemBlueprint? {
        allCases.first { $0.rawValue == itemCode }
    }
}

// MARK: - Stat SUNUMU (salt-okur)
//
// 🔴 BURASI YALNIZ OKUR. `base` · `standardScaling` · `paragonScaling` ve
// `computeStat` MEKANİKTİR ve LFA mekaniği DONUKTUR: bu bölüm o sayılara
// ASLA dokunmaz, yalnız ekrana çevirir. "+1 az geliyor, çarpanı yükseltelim"
// refleksi doğrudan anayasa ihlalidir.
// Nöbet formülün sabitliğini de çiviler: tools/numbers/kazanc_beyani_guard.py
// Tek bilinçli hizalama (Blok 315, KARAR 109): OMEGATSU taslağı Server
// motoruna `max(1, seviye)` — motor DEĞİŞMEDİ, gösterim ona indi
// (tools/numbers/omegatsu_gosterim_guard.py Server blueprint'iyle eşitler).
//
// ═══ NİYE VAR ══════════════════════════════════════════════════════════
// Ölçüldü (2026-09-09): `statName` yorumlar ayıklanmış taramada TEK bir
// okuyucuya sahip değildi — tanımının kendisi dışında SIFIR çağrı. Yani
// oyuncu Quantum Reforge'da P1X'i kuruşuna kadar, Gold'u, yüzdeyi ve ıskalama
// hâlindeki tam kaybı görüyor; KAZANDIĞI şeyi hiçbir yerde görmüyordu.
// Bedel yazılı, getiri değil.

/// Statın OKUNUŞU — sayının ne anlama geldiği.
enum ItemStatBirimi {
    /// Çarpan: "×6".
    case carpan
    /// Sayılabilir tavan/limit: "6".
    case adet
}

extension ItemBlueprint {

    /// 🔴 MOTORA BAĞLI MI — beş taslağın hepsi bir şey YAPMIYOR.
    ///
    /// Ölçüm: `computeStat` yorumlar ayıklanmış taramada 3 yerde okunuyor ve
    /// üçü de `LFAViewModel` (`cpsMaxLimit` · `mugetsuMultiplier` ·
    /// `cpsPerTrigger`) → `LFAStore.configureEquipmentStats`. `ultimateMaster`
    /// ve `atackMaster` hiçbir yerde okunmuyor.
    ///
    /// Bağlı olmayan bir taslağın statını ekrana basmak, OLMAYAN bir gücü
    /// vaat etmek olurdu — sessizlikten daha kötü. Bu yüzden liste bir
    /// TERCİH değil bir ÖLÇÜMÜN aynasıdır ve nöbet onu motorun gerçek
    /// okuyucularından TÜRETEREK doğrular: liste ile motor ayrışırsa KIRMIZI.
    var motoraBagli: Bool {
        switch self {
        case .apsMaster, .omegatsuMaster, .fireMaster: return true
        case .ultimateMaster, .atackMaster: return false
        }
    }

    var statBirimi: ItemStatBirimi {
        switch self {
        case .ultimateMaster, .omegatsuMaster: return .carpan
        case .apsMaster, .fireMaster, .atackMaster: return .adet
        }
    }

    /// Statın OYUNCU DİLİNDEKİ adı.
    ///
    /// ⚠ `statName` HAM İNGİLİZCE'dir ("Omegatsu Multiplier") ve doğrudan
    /// ekrana basılamaz: karışık dilli bir karar yüzeyi, o yüzeyin bütün
    /// dürüstlük kredisini harcar (`ItemStageView` kuşanma diyaloğunda aynı
    /// kusur yaşandı ve `kusanma_dili_guard.py` ile çivilendi).
    /// Anahtar yoksa `statName` yedeğe düşer — çeviri gecikmesi ekranı
    /// boş bırakmaz.
    var statLabel: String {
        AppLocale.t("stat." + rawValue, value: statName)
    }

    /// Seviyedeki stat DEĞERİ — motorun okuduğu sayının aynısı.
    /// Motora bağlı olmayan taslakta `nil`: olmayan güç yazılmaz.
    func statMetni(level: Int) -> String? {
        guard motoraBagli else { return nil }
        return Self.bicim(computeStat(level: level), birim: statBirimi)
    }

    /// "Omegatsu Multiplier  ×6" — tek satır sunum.
    func statSatiri(level: Int) -> String? {
        guard let deger = statMetni(level: level) else { return nil }
        return statLabel + "  " + deger
    }

    /// SAYISAL fark. Sunumdan bağımsız ölçülebilsin diye ayrı durur
    /// (motora bağlı olmayan taslakta da hesaplanır; basılmaz).
    func statFarki(from: Int, to: Int) -> Double {
        computeStat(level: to) - computeStat(level: from)
    }

    /// "6x → 7x" — Reforge'un ÖNCE/SONRA bloğuna giren kazanç cümlesi.
    /// Fark sıfırsa `nil`: değişmeyen bir sayıyı ok ile göstermek, olmayan
    /// bir kazancı varmış gibi çizmektir.
    func statDeltaMetni(from: Int, to: Int) -> String? {
        guard motoraBagli else { return nil }
        guard statFarki(from: from, to: to) != 0 else { return nil }
        let birim = statBirimi
        return Self.bicim(computeStat(level: from), birim: birim)
            + " → " + Self.bicim(computeStat(level: to), birim: birim)
    }

    /// Sayı → metin. Kısaltma YOK (FACT-4 dili: kazanç da bedel gibi tam
    /// yazılır); tam sayı ise gruplanır, değilse tek hane ondalık.
    private static func bicim(_ v: Double, birim: ItemStatBirimi) -> String {
        let govde: String
        if v == v.rounded() {
            govde = TrueScale.exact(Int(v), dil: AppLocale.paraDili)
        } else {
            govde = SKSayi.sayi(v, hane: 1, dil: AppLocale.paraDili)   // K6: TR `1,5`
        }
        switch birim {
        // KARAR 62 c (I-K6-9): çarpan sonda küçük `x` — `6x`, TR `1,5x`; `×` yok.
        case .carpan: return govde + "x"
        case .adet: return govde
        }
    }
}
