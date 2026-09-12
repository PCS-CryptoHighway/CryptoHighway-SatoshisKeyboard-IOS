//
//  FootingCore.swift
//  CryptoHighway
//
//  THE FOOTING — dizilim hafızasının SAF çekirdeği (2026-09-11 · 21.6,
//  LFA'nın ETRAFINA kurulur, İÇİNE değil).
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  Oyuncu bugün altı kuşanma konumunu (lfa 1-3 + crypto 1-3) her seansta
//  elleriyle yeniden kuruyor ve o emeğin hiçbir izi kalmıyor. Bu dosya o
//  emeği bir NESNEYE çevirir: oyuncunun kendi yazdığı, kendi adlandırdığı
//  bir dizilim.
//
//    · Dizilim HİÇBİR ŞEY VERMEZ — yalnız HATIRLAR. Bu yüzden bu dosyada
//      çarpan/stat ALANI YOKTUR; olmayan alan yanlışlıkla doldurulamaz.
//    · Dizilim SATILMAZ. Yuva da, yuva sayısı da, dizilimin kendisi de.
//      Bu yüzden burada `price/sku/purchase/StoreKit` jetonu YOKTUR.
//    · Eksik parça MAĞAZAYA çıkmaz. `MissingRoute` enum'unun TEK case'i
//      `.earnInLFA`'dır — ikinci bir yol YAZILAMAZ, sonradan eklense nöbet
//      kırmızı yanar.
//    · Oyun oyuncunun yerine YAZMAZ. Referansın "Auto Deploy"u ALINMADI;
//      burada hiçbir "öner/otomatik kur" fonksiyonu yoktur.
//
//  ═══ NEDEN SAF ══════════════════════════════════════════════════════════
//  Yalnız Foundation. Ne SwiftUI, ne LFAViewModel, ne ağ. Girdi olarak SAYI
//  ve KİMLİK alır, çıktı olarak HÜKÜM verir. Üç sebep:
//   1. Şeridin ineceği iki sayfa (LFA Core Settings · Crypto Equipment)
//      başka hatların elinde olabilir; saf çekirdek onları beklemeden yaşar.
//   2. Saf fonksiyon MUTASYONLA sınanabilir — `tools/numbers/
//      durus_hafizasi_probe.swift` swiftc'e verilip GERÇEKTEN koşturulur.
//      Derlenmeyen kanıt kanıt değildir.
//   3. LFA mekaniği DONUK. Bu dosya combo/drop/tier/sıralama/quantum/pasif
//      hesabına DOKUNMAZ; yalnız ZATEN var olan kuşanma konumlarını okur.
//
//  ═══ HAREKET YOK — VE BU BİR KARARDIR ═══════════════════════════════════
//  Bu dosyada tek bir animasyon satırı bulunmaz. Sebep ölçülü: taban ALINDI
//  ve KIRMIZI — `karne/perf-taban-2026-08-22/OLCUM.md` (BUILD: 360 · iPhone
//  Air · Release · 69 örnek): min fps 107 (kapı ≥110 ✗) · hitch 30 sn
//  ORTALAMASI medyan 14,5 ms/s (kapı ≤5 ms/s ✗). Kırmızı bir tabanın üstüne
//  ölçülmemiş görsel maliyet EKLENMEZ. Tasarlanan üç hareket
//  `ContentPacks/durus-hafizasi/durus-hafizasi-icerik.json` → `hareket`
//  altında yazılı ve PARK-OLCUM.
//
//  ⚠ TAP ZONE'A SIFIR TEMAS. Dizilim bir LİSTE işidir, oyun içi jest değil
//    (iki revert emsali).
//

import Foundation

// ⚠️ MÜHÜRLÜ — ULAŞILAMAZ YÜZEY (2026-09-11)
// MÜHÜR 2026-09-11 — `FootingCore` kendi klasörü dışında HİÇBİR yerden
// çağrılmıyor (nöbet Y14: dış çağrı = 0 ⇔ mühür durur). Açılış üç adımdır ve
// üçü de bu dosyanın DIŞINDADIR: (1) sunucu `footingChainCount` sayacı +
// eşik hükmü, (2) iki sayfaya (LFA Core Settings · Crypto Equipment) tek
// satırlık şerit, (3) mührün kaldırılması. Çağıran bağlanınca mühür KALKAR;
// mühür kalkıp çağıran bağlanmazsa nöbet kırmızı yanar.
// SİLİNMEZ ([[feedback_transform_dont_delete]]).

// MARK: - Alan (FIELD) — iki gameSlug, üçüncüsü YOK

/// Kuşanmanın iki alanı. Sunucudaki `gameSlug` ile BİREBİR
/// (`prisma/schema.prisma` → `UserItemEquipment.@@unique([userId, gameSlug, slot])`).
///
/// ⚠ KLAVYE ÜÇÜNCÜ BİR ALAN DEĞİLDİR. Klavye bir ITEM'dır ve `.crypto`
/// alanının slot 3'ünde yaşar (sunucu: `KEYBOARD_ITEM_CODE = 'KEYBOARD'`).
/// Üçüncü bir case yazmak sayıyı şişirir ve nöbeti yalana çevirirdi.
public enum FootingField: String, CaseIterable, Sendable {
    case lfa
    case crypto
}

// MARK: - Konum (BERTH) — 2 alan × 3 slot = 6

/// Bir kuşanma konumu. Slot kapısı sunucununkiyle AYNI: 1...3
/// (`user.item.service.ts` → `if (slot < 1 || slot > 3)`).
public struct FootingBerth: Hashable, Sendable {
    public let field: FootingField
    public let slot: Int

    /// Geçersiz slot NESNE OLARAK DOĞMAZ — kapı burada, çağrı yerinde değil.
    public init?(field: FootingField, slot: Int) {
        guard (1...3).contains(slot) else { return nil }
        self.field = field
        self.slot = slot
    }
}

/// Altı konumun tamamı, sabit sırayla. Yedinci bir konum YOKTUR.
public enum FootingLayout {
    public static let slotRange: ClosedRange<Int> = 1...3
    public static let berthCount: Int = FootingField.allCases.count * slotRange.count

    public static var allBerths: [FootingBerth] {
        FootingField.allCases.flatMap { field in
            slotRange.compactMap { FootingBerth(field: field, slot: $0) }
        }
    }
}

// MARK: - Kayıt (FOOTING) — çarpan alanı YOK

/// Oyuncunun yazdığı dizilim.
///
/// 🔴 BU YAPIDA ÇARPAN/STAT/BONUS ALANI YOKTUR VE OLMAYACAKTIR. Dizilim
/// yalnız HATIRLAR. Bir alan eklenseydi "düzeni satın al, skoru al" kapısı
/// açılırdı; alan olmadığı için o kapı YAPISAL OLARAK kapalıdır.
public struct Footing: Sendable {
    /// Oyuncunun yazdığı ad. Oyun ASLA yazmaz — yalnız dürüst bir varsayılan
    /// önerir ve oyuncu onu onaylar ya da değiştirir.
    public let name: String
    /// Konum → userItemId. Boş bırakılan konum haritada YOKTUR.
    public let pieces: [FootingBerth: String]

    public init(name: String, pieces: [FootingBerth: String]) {
        self.name = name
        self.pieces = pieces
    }

    public var writtenCount: Int { pieces.count }
}

// MARK: - Eksik parçanın yolu — TEK case

/// Elden çıkmış parçanın oyuncuya gösterilen yolu.
///
/// 🔴 TEK CASE. Mağaza yolu YOKTUR ve eklenemez: `.store` diye bir case
/// yazan kişi nöbeti kırar. Boş yuva KAZANIMA çıkar, satışa değil.
public enum MissingRoute: String, Sendable {
    case earnInLFA
}

// MARK: - Kilit (GATE) — kanal adıyla doğar

/// Bir yuvanın kilidi. `channel` BOŞ OLAMAZ: kanalsız içerik üretilmez.
public struct FootingGate: Sendable {
    public let channel: String
    public let threshold: Int
    /// ÖLÇÜLEN ilerleme — `nil` ise ÖLÇÜLEMİYOR demektir, SIFIR demek DEĞİL.
    ///
    /// 🔴 NİYE OPSİYONEL (2026-09-12): FOOTING II'nin ilerlemesi ÇAĞRI
    ///   YERİNDE `0` OLARAK ÇAKILIYDI ve ekran herkese `0 / 100` gösteriyordu
    ///   — dünyanın birincisine de (`karne/probe/equip.png`). İlerliyormuş
    ///   gibi duran sabit bir sayı, olmayan bir sayıdan KÖTÜDÜR: oyuncu
    ///   çabasının sayıldığını sanır. Haftalık sıra ucu bu yüzeye bağlı
    ///   değil (aynı tespit GÜN DEFTERİ'nde de yazılı), yani doğru davranış
    ///   sayıyı düzeltmek değil OLMAYAN sayıyı BASMAMAKTIR.
    public let progress: Int?

    public init?(channel: String, threshold: Int, progress: Int?) {
        // Kanalsız kilit doğmaz; eşiksiz kilit doğmaz.
        guard !channel.trimmingCharacters(in: .whitespaces).isEmpty else { return nil }
        guard threshold > 0 else { return nil }
        if let progress, progress < 0 { return nil }
        self.channel = channel
        self.threshold = threshold
        self.progress = progress
    }

    /// ÖLÇÜLEMEYEN ilerleme kilidi AÇMAZ — bilinmeyen bir sayı "yeter" diyemez.
    public var isOpen: Bool { (progress ?? 0) >= threshold }

    /// Kalan mesafe — yalnız ÖLÇÜLDÜYSE vardır. NEGATİF DÖNMEZ.
    public var remaining: Int? { progress.map { max(0, threshold - $0) } }
}

/// İki kanal ve iki eşik — sunucu ölçümünden ödünç alındı, uydurulmadı.
public enum FootingChannels {
    /// `identity-mastery.service.ts` → `GILD_THRESHOLD = 25`.
    public static let chainChannel = "omegatsu-zinciri"
    public static let chainThreshold = 25

    /// `lfa-leaderboard-reward.worker.ts` → `REWARD_TABLE` 26-100 bandı.
    public static let rankChannel = "siralama-dilimi"
    public static let rankThreshold = 100
}

// MARK: - Kurma hükmü (SET PLAN)

/// Kurmanın oyuncuya SÖYLENECEK hâli.
///
/// 🔴 KISMİ KURULUM SESSİZ OLAMAZ: `setCount` ve `missing` ayrı ayrı taşınır
/// ki "kuruldu" deyip 4/6 kurmak imkânsız olsun.
public struct FootingSetPlan: Sendable {
    /// Kurulacak konumlar (oyuncunun HÂLÂ sahip olduğu parçalar).
    public let toSet: [FootingBerth: String]
    /// Kurulamayacak konumlar — parça elden çıkmış.
    public let missing: [FootingBerth]
    /// Kurma, kaç YAZILMAMIŞ parçanın yerini alacak.
    public let replacesUnwritten: Int
    /// Eksik parçanın yolu. `missing` boşsa `nil`.
    public let missingRoute: MissingRoute?

    public var setCount: Int { toSet.count }
    public var missingCount: Int { missing.count }
    public var isComplete: Bool { missing.isEmpty }

    /// 🔴 SESSİZ KAYIP KAPISI. Kurmak tek dokunuştur — ANCAK üzerindeki
    /// mevcut dizilim YAZILI DEĞİLSE araya onay girer. Yazılmamış bir emeği
    /// tek dokunuşla silmek ağırlık merdiveni #1'dir (hak SÖYLENMEDEN
    /// kaybediliyor). Yazılı dizilimin üstüne kurmak her zaman tek dokunuş.
    public var needsConfirm: Bool { replacesUnwritten > 0 }

    public var tapCount: Int { needsConfirm ? 2 : 1 }
}

// MARK: - Çekirdek hüküm

public enum FootingCore {

    /// Kurma hükmünü verir.
    ///
    /// - Parameters:
    ///   - footing: oyuncunun yazdığı dizilim
    ///   - owned: oyuncunun ŞU AN sahip olduğu userItemId kümesi
    ///   - currentlyEquipped: şu an kuşanılmış konum → userItemId
    ///   - writtenElsewhere: başka bir dizilimde YAZILI userItemId kümesi
    ///
    /// Sahiplik kapısı burada: elden çıkmış parça KURULMAZ, yerine satın alma
    /// ÖNERİLMEZ, yuva BOŞ görünür.
    public static func plan(
        footing: Footing,
        owned: Set<String>,
        currentlyEquipped: [FootingBerth: String],
        writtenElsewhere: Set<String>
    ) -> FootingSetPlan {
        var toSet: [FootingBerth: String] = [:]
        var missing: [FootingBerth] = []

        for berth in FootingLayout.allBerths {
            guard let itemId = footing.pieces[berth] else { continue }
            if owned.contains(itemId) {
                toSet[berth] = itemId
            } else {
                missing.append(berth)
            }
        }

        // Üzerinde olan ve HİÇBİR dizilimde yazılı olmayan parçalar: kurma
        // onlarının yerini alır ve bu SÖYLENİR.
        var replaced = 0
        for (berth, currentId) in currentlyEquipped {
            guard toSet[berth] != nil else { continue }
            guard toSet[berth] != currentId else { continue }
            if !writtenElsewhere.contains(currentId) && footing.pieces[berth] != currentId {
                replaced += 1
            }
        }

        return FootingSetPlan(
            toSet: toSet,
            missing: missing,
            replacesUnwritten: replaced,
            missingRoute: missing.isEmpty ? nil : .earnInLFA
        )
    }

    /// Yuvanın açık olup olmadığı. Kanal adı kilidin İÇİNDE taşındığı için
    /// kanalsız bir yuva bu fonksiyona GİREMEZ (`FootingGate.init?`).
    public static func isUnlocked(_ gate: FootingGate) -> Bool { gate.isOpen }

    /// Dürüst varsayılan ad — oyuncu onaylar ya da değiştirir.
    ///
    /// ⚠ Bu bir ÖNERİ MOTORU DEĞİLDİR: hangi parçaların kurulacağına dair
    /// hiçbir şey söylemez, yalnız yuvayı adlandırır. Ad alanı BOŞ doğmaz —
    /// boş alan "bir şey yapman lazım" der ve oyuncu ne yapacağını bilmez.
    public static func defaultName(forOrdinal ordinal: Int) -> String {
        switch ordinal {
        case 1: return "FOOTING I"
        case 2: return "FOOTING II"
        default: return "FOOTING"
        }
    }
}
