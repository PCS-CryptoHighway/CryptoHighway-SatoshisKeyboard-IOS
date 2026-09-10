//
//  AnteroomGate.swift
//  CryptoHighway
//
//  THE ANTEROOM — kararın SAF çekirdeği (2026-09-10).
//
//  Oda LFA'nın ETRAFINDA kurulur, İÇİNDE değil. Bu dosya bilerek
//  BAĞIMLILIKSIZ: yalnız Foundation. Ne LFAViewModel, ne SwiftUI, ne ağ.
//  Girdi olarak SAYI ve BOOL alır, çıktı olarak HÜKÜM verir. Sebebi üç
//  tane ve üçü de bu deponun ödediği kusurlardan:
//
//   1. `LFAItemEquipSection.swift` ve iki `Localizable.strings` şu an BAŞKA
//      HATLARCA değiştirilmiş (git status ` M`). Saf çekirdek o dosyaları
//      beklemeden yaşayabilir ve çakışma üretmez.
//   2. Saf fonksiyon MUTASYONLA sınanabilir; view içine gömülmüş bir `if`
//      sınanamaz. ("Derlenmeyen mutasyon kanıt değildir" — ama sınanamayan
//      kural da kural değildir.)
//   3. LFA mekaniği DONUK. Bu dosya combo/drop/tier/sıralama/quantum/pasif
//      hesabına DOKUNMAZ; yalnız "hangi slot boş" / "kaç gün geldin" gibi
//      ZATEN var olan sayıları okur.
//
//  ⚠ HAREKET YOK. Bu dosyada tek bir animasyon satırı bulunmaz — hareket
//    sözleşmesi `ContentPacks/anteroom/anteroom-icerik.json` içinde yazılı
//    ve yalnız `RDLMotion.state` / `.reveal` token'larını kullanır.
//
//  ⚠ TAP ZONE'A SIFIR TEMAS. Kesik bir EKRAN-ÖNCESİ seçimdir, oyun içi
//    jest değil (iki revert emsali).
//

import Foundation

// ⚠️ MÜHÜRLÜ — ULAŞILAMAZ YÜZEY (2026-09-10, anatomi ölçümü)
// MÜHÜR 2026-09-10 — `AnteroomGate` kendi klasörü dışında HİÇBİR yerden
// çağrılmıyor (grep: dış=0). F21 içerik hattı bunu "ODA'nın önüne hazırlık
// odası" niyetiyle üretti; niyet omurgaya (anatomi-tuvali/SPEC.md §1 doğuş
// tablosu) işlenmedi ve kapı ölü doğdu. SİLİNMEZ ([[feedback_transform_dont_delete]]).
// AÇILIŞ: ODA'nın önüne bir halka koymak OMURGA kararıdır — spec'e satır
// yazılır (SKILL karar verir, Reader veto), sonra çağıran bağlanır ve
// yuzeyler.json'daki `halka: ULASILAMAZ` gerçek halkasına döner.

// MARK: - Kesik (THE CUT)

/// Oyuncunun PLAY'e basmadan ÖNCE kendine koyduğu kısıt.
///
/// ÜÇ KURAL — üçü de anayasadan gelir ve bu tip onları YAPISAL olarak taşır:
///  · Kesiğin skora/combo'ya/drop'a/sıralamaya etkisi YOKTUR. Bu yüzden bu
///    enum'da hiçbir çarpan/ödül alanı YOK: olmayan alan yanlışlıkla
///    doldurulamaz.
///  · Kesik SATILMAZ ve bir kapının arkasında DEĞİLDİR — ilk günden herkese
///    açıktır (`acik-herkese` kanalı).
///  · Kesik tutulmazsa CEZA YOKTUR. `AnteroomCut` bir SÖZ değil bir OKUMA'dır:
///    oyuncunun o anki kurulumu kesiğe uyuyor mu, uymuyor mu — o kadar.
public enum AnteroomCut: String, CaseIterable, Sendable {
    /// Üç slottan biri boş.
    case oneSlotEmpty
    /// Üç slotun üçü de boş.
    case allSlotsEmpty
    /// Rozet pasifi seçili değil.
    case noPassive

    /// Localizable anahtarının kökü. Başlık `.title`, gövde `.body` ekiyle.
    public var localizationRoot: String {
        switch self {
        case .oneSlotEmpty:  return "anteroom.cut.oneSlot"
        case .allSlotsEmpty: return "anteroom.cut.allSlots"
        case .noPassive:     return "anteroom.cut.noPassive"
        }
    }
}

/// Odanın ELİNDEKİ gerçek — kesik hükmü YALNIZ buradan verilir.
///
/// `equippedSlotCount` kaynağı: `lfaVM.equippedItem(forSlot:)` 1…3.
/// Sunucudaki karşılığı `UserItemEquipment` (userId, gameSlug) satırlarıdır;
/// `@@unique([userId, gameSlug, slot])` yüzünden slot başına EN FAZLA bir satır
/// vardır, yani sayım 0…3 aralığını AŞAMAZ.
///
/// `hasSelectedPassive` kaynağı: `BadgeSlot.selectedPassive != nil`.
public struct AnteroomLoadout: Equatable, Sendable {
    public let equippedSlotCount: Int
    public let hasSelectedPassive: Bool

    public init(equippedSlotCount: Int, hasSelectedPassive: Bool) {
        // Kaynak sözleşmesi 0…3. Dışarıdan gelen sayı kırpılır: bozuk bir
        // girdi sessizce "kesik tutuldu" hükmü ÜRETEMEZ.
        self.equippedSlotCount = min(max(equippedSlotCount, 0), 3)
        self.hasSelectedPassive = hasSelectedPassive
    }
}

public enum AnteroomCutJudge {
    /// Kurulum bu kesiğe uyuyor mu?
    ///
    /// ⚠ Bu bir DOĞRULAMA değil bir OKUMA'dır ve sınırı açıkça yazılıdır:
    /// hüküm ODAYA GİRİŞ ANININ hâlini okur. Koşu SONUNDA aynı hâlin
    /// sürdüğünü kanıtlamak sunucuda yeni bir kayıt ister ve o kalem
    /// `PARK-DEPOLAMA` ile park edilmiştir. Oda bu sınırı oyuncuya da söyler
    /// (`anteroom.cut.notice` = "Nothing records this. That is the point.").
    public static func isMet(_ cut: AnteroomCut, in loadout: AnteroomLoadout) -> Bool {
        switch cut {
        case .oneSlotEmpty:
            // "BİR slot boş" = en az bir boş slot. Üçü de boşsa bu da tutar;
            // daha ağır kesik hafifini KAPSAR.
            return loadout.equippedSlotCount <= 2
        case .allSlotsEmpty:
            return loadout.equippedSlotCount == 0
        case .noPassive:
            return loadout.hasSelectedPassive == false
        }
    }
}

// MARK: - Duruş kapıları (THE STANDINGS)

/// Adlandırılmış düzen slotunun kapısı.
///
/// 🅿 **PARK-DEPOLAMA.** Bu tip BUGÜN HİÇBİR YÜZEYE BAĞLANMAZ ve bu bilinçli:
/// `UserItemEquipment @@unique([userId, gameSlug, slot])` slot başına tek satır
/// tutar, yani ikinci bir düzen KAYDEDİLEMEZ. Depolama yokken kapıyı ekrana
/// koysaydık 7. günde kilidi açılan oyuncu HİÇBİR ŞEYE varırdı —
/// `esik_adlandirmasi_guard.py` Y4: **ÖLÜ VARIŞ YOK**.
///
/// Kapı eşikleri UYDURULMADI; her biri repoda İKİ BAĞIMSIZ yerde yazılı
/// (`anteroom-icerik.json` → `durus_slotlari[].dayanak_a/b`).
public enum AnteroomStanding: Int, CaseIterable, Sendable {
    case first = 1
    case second = 2
    case third = 3

    /// Kilidi açan sayı.
    public var threshold: Int {
        switch self {
        case .first:  return 7    // gün — streak-7
        case .second: return 100  // ömür boyu zincir — combat-chains-100
        case .third:  return 30   // gün — streak-30
        }
    }

    /// Eşiğin okunduğu alan. İki slot streak'i, biri zincir sayısını okur.
    public var source: AnteroomStandingSource {
        switch self {
        case .first, .third: return .currentStreak
        case .second:        return .lifetimeChains
        }
    }
}

public enum AnteroomStandingSource: Sendable {
    /// `SignalProgress.currentStreak`
    case currentStreak
    /// `SignalProgress.longestChainCount`
    case lifetimeChains
}

public struct AnteroomProgress: Equatable, Sendable {
    public let currentStreak: Int
    public let lifetimeChains: Int

    public init(currentStreak: Int, lifetimeChains: Int) {
        self.currentStreak = max(currentStreak, 0)
        self.lifetimeChains = max(lifetimeChains, 0)
    }
}

public enum AnteroomStandingGate {
    public static func isUnlocked(_ standing: AnteroomStanding, with progress: AnteroomProgress) -> Bool {
        switch standing.source {
        case .currentStreak:  return progress.currentStreak >= standing.threshold
        case .lifetimeChains: return progress.lifetimeChains >= standing.threshold
        }
    }

    /// Kalan mesafe — kilitli kapının DÜRÜST hâli.
    ///
    /// Kilitli kapı "LOCKED" DEMEZ (D-5) ve geri sayım TAŞIMAZ; yalnız kaç
    /// birim kaldığını söyler. Açıksa 0 döner.
    public static func remaining(_ standing: AnteroomStanding, with progress: AnteroomProgress) -> Int {
        let have: Int
        switch standing.source {
        case .currentStreak:  have = progress.currentStreak
        case .lifetimeChains: have = progress.lifetimeChains
        }
        return max(standing.threshold - have, 0)
    }
}

// MARK: - Günün operasyonu (TODAY'S OPERATION)

/// Sunucunun ZATEN döndürdüğü `modifierId` → odanın okuma satırı anahtarı.
///
/// ⚠ YENİ MEKANİK YOK. `DAILY_CHALLENGE_MODIFIERS` id'lerinin bugün oyun
/// içinde MEKANİK ETKİSİ SIFIRDIR (yük yalnız `targetScore` + `bonusMultiplier`);
/// oda da onlara etki EKLEMEZ, yalnız hedefi ve keseyi kendi diliyle OKUR.
///
/// ⚠ Bilinmeyen id sessizce jenerik kutuya DÜŞMEZ — `nil` döner ve çağıran
/// yüzey boş-durum yolunu kullanır. (Bilinmeyen kodun sessizce jeneriğe
/// düşmesi bu depoda ayrıca ölçülmüş bir bağ kaybıdır.)
public enum AnteroomOperationLine {
    public static let knownModifierIds: [String] = [
        "FIRE_ONLY", "NO_DASH", "BOSS_RUSH", "DOUBLE_SPEED",
        "TIMED_FRENZY", "PRECISION", "STREAK_DAY",
    ]

    public static func localizationKey(forModifierId id: String) -> String? {
        guard knownModifierIds.contains(id) else { return nil }
        return "anteroom.op.line." + id
    }
}
