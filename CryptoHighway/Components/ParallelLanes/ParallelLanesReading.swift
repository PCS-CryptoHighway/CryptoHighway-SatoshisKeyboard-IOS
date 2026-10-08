//
//  ParallelLanesReading.swift
//  CryptoHighway
//
//  HIGH WATER + BOARD DISTANCE — paralel kulvarın SAF çekirdeği (2026-09-11).
//
//  ═══ NİYE SAF ════════════════════════════════════════════════════════════
//  Bu dosya bilerek BAĞIMLILIKSIZ: yalnız `Foundation`. Ne SwiftUI, ne
//  ViewModel, ne ağ, ne router, ne `UserDefaults`. Üç sebep, üçü de bu deponun
//  ödediği kusurlar:
//
//   1. Bağlanacağı iki yüzey (`Profile.swift`, `LeaderBoard.swift`) aynı gün
//      kardeş paketlerin elinde. Saf çekirdek onları beklemeden yaşar.
//   2. Saf fonksiyon MUTASYONLA sınanabilir; bir `View` gövdesine gömülmüş
//      `if` sınanamaz. Kural sınanamıyorsa kural değildir.
//   3. LFA mekaniği DONUK. Burada combo/drop/tier/sıralama/quantum/pasif
//      hesabı YOKTUR: çekirdek sunucunun ZATEN yazdığı sayıları okur ve
//      onlardan yalnız MESAFE türetir.
//
//  ═══ İKİ OKUMA ═══════════════════════════════════════════════════════════
//  ① `distanceLines(_:)`  — bir tahtada oyuncunun satırı: hangi cümleler
//     ÇİZİLİR. Bir tahta sunucunun BUGÜN üretmediği bir katmanı iddia
//     edemez; katman yoksa cümle de yoktur (uydurma mesafe yasak).
//  ② `rung(for:)`         — bir ölçünün merdiveni: şimdi · sonraki · kalan.
//
//  ═══ YAPISAL YASAKLAR (olmayan alan yanlışlıkla doldurulamaz) ════════════
//  · `UserDefaults` İTHAL EDİLMEZ. Merdiven KUTLAMA MUHASEBESİNİ
//    (`records.rung.*`) okumaz; yalnız DEĞERDEN türetir. Bu yüzden salon
//    telefon değişince doğru gelir: muhasebe sıfırlansa bile merdiven aynı
//    yeri gösterir. Söz değil, derleyicinin tuttuğu bir yapı.
//  · `Date()` YOK — bu çekirdekte "şimdi" diye bir şey yoktur; hiçbir cümle
//    zamana bağlı değildir (geri sayım yasak).
//  · ÖDÜL/FİYAT ALANI YOK. `P1X`, `Gold`, ürün kimliği, satın alma tipi
//    yoktur: rekor satılmaz, rekorla ödül verilmez.
//  · TÖREN YOK. Animasyon/haptik/ses yoktur — hareket sözleşmesi
//    `ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json` içinde yazılı.
//
//  ⚠ ÇAĞIRANI YOK (bilerek yazılı). Çağıranlar `Profile › HIGH WATER` ve
//    `Leaderboard › mesafe satırı`; ikisinin de doğuşu ana oturum kararına
//    bağlı (JSON `kalan`). Çekirdek yüzeyi BEKLERKEN kuralı taşır, yüzeyin
//    yerine geçmez.
//
//  Tek gerçek kaynak: ContentPacks/paralel-kulvar/paralel-kulvar-icerik.json
//  Nöbet:            tools/numbers/paralel_kulvar_icerik_guard.py
//  Sunucu aynası:    src/content/paralel-kulvar/paralel-kulvar.icerik.ts
//

import Foundation

// MARK: - ① Mesafe katmanı

/// Bir tahtanın oyuncuya SUNABİLDİĞİ mesafe katmanları. Bu liste bir dilek
/// listesi değil, sunucunun BUGÜN ürettiğinin aynasıdır:
/// `above` (ve dolayısıyla `rival`) YALNIZ LFA'da üretilir — kardeş üç
/// `*Siram` fonksiyonu `above: nil` döndürür ve bu KASITLIDIR.
public enum LaneDistanceLayer: String, Sendable, CaseIterable {
    case rank = "SIRA"
    case score = "SKOR"
    case above = "USTUNDEKI"
    case rival = "RAKIP"
    case reward = "ODUL"
}

/// Çizilecek cümlenin KİMLİĞİ. Metnin kendisi burada YOKTUR: çekirdek hangi
/// cümlenin hakkı olduğunu söyler, cümleyi sözlük verir (tek gerçek kaynak
/// ayrışmasın diye).
public enum LaneDistanceLine: Equatable, Sendable {
    /// Oyuncu bu dönem tahtada değil — kapı cümlesi kulvara özgüdür.
    case notOnBoard
    /// `rank == 1`. ⚠ `above == nil` TEK BAŞINA zirve DEĞİLDİR.
    case summit
    case rankAndScore(rank: Int, score: String)
    case aboveHuman(name: String, gap: Int)
    case rival(name: String, days: Int)
    case insideReward
    case placesToReward(Int)
    case ticksToLine(Int)
    case noReward
    case boardDark
}

/// Bir tahtanın ANLIK gerçeği. Alanların tamamı sunucu zarfından gelir
/// (`SiraDurumu`); hiçbiri istemcide üretilmez.
public struct LaneFacts: Equatable, Sendable {
    public let slug: String
    public let layers: Set<LaneDistanceLayer>
    public let isDark: Bool
    /// `me` yoksa (oyuncu tahtada değil) `nil` — uydurma sıra yok.
    public let rank: Int?
    /// Listenin `score` metniyle BİREBİR aynı dize (ölçek sessiz yuvarlamasın).
    public let scoreText: String?
    public let aboveName: String?
    public let gap: Int?
    public let rivalDays: Int?
    /// Ödül aralığının SON sırası (`tiers[].maxRank` en büyüğü). Konfigürasyon
    /// yoksa `nil` — ve o zaman ödül cümlesi ÇİZİLMEZ, "0" YAZILMAZ.
    public let rewardMaxRank: Int?
    /// Ödül çizgisini tutan satırın skoru — YALNIZ o satır ekranda YÜKLÜYSE.
    /// Yoksa TIK mesafesi çizilmez: yeni uç açılmaz, yeni sorgu koşulmaz.
    public let lineRowScore: Int?

    public init(
        slug: String,
        layers: Set<LaneDistanceLayer>,
        isDark: Bool = false,
        rank: Int? = nil,
        scoreText: String? = nil,
        aboveName: String? = nil,
        gap: Int? = nil,
        rivalDays: Int? = nil,
        rewardMaxRank: Int? = nil,
        lineRowScore: Int? = nil
    ) {
        self.slug = slug
        self.layers = layers
        self.isDark = isDark
        self.rank = rank
        self.scoreText = scoreText
        self.aboveName = aboveName
        self.gap = gap
        self.rivalDays = rivalDays
        self.rewardMaxRank = rewardMaxRank
        self.lineRowScore = lineRowScore
    }
}

// MARK: - ② Merdiven

/// Bir ölçünün basamak okuması.
public enum RungReading: Equatable, Sendable {
    /// Değer 0 — ölçü henüz hiç ölçülmedi. "0" bir başarı değil, bir boşluktur.
    case notMeasured
    /// Değer OKUNMADI (sunucu cevabı yok). `notMeasured` ile AYNI ŞEY DEĞİL:
    /// orada sunucu "0" dedi; burada hiçbir şey demedi — "—" (okunamaz rolü).
    case bilinmiyor
    /// Şimdiki değer · sonraki basamak · kalan mesafe.
    case next(now: Int, next: Int, toGo: Int)
    /// Tepe basamak geçildi — bu ölçüde bir sonraki sayı YOK.
    case top(now: Int)
}

/// Bir ölçü: anahtar · basamaklar · şimdiki değer.
public struct HighWaterMeasure: Equatable, Sendable {
    public let key: String
    public let rungs: [Int]
    public let value: Int
    /// Değer sunucudan OKUNDU mu. `false` ise `value` anlamsızdır ve okuma
    /// `.bilinmiyor` döner — okunmamış ölçü 0 sayılmaz (okunamaz rolü).
    public let bilinen: Bool

    public init(key: String, rungs: [Int], value: Int, bilinen: Bool = true) {
        self.key = key
        self.rungs = rungs
        self.value = value
        self.bilinen = bilinen
    }
}

// MARK: - ③ Okuma

public enum ParallelLanesReading {

    /// Bir tahtanın çizilecek mesafe satırları — SIRAYLA.
    ///
    /// Kurallar yapısaldır, üslup değil:
    ///  · Karanlık tahta TEK cümle basar ve başka hiçbir şey (sayılmaz).
    ///  · Katmanı olmayan cümle ÜRETİLMEZ.
    ///  · `rank == 1` ⇒ zirve; `above == nil` tek başına zirve değildir.
    ///  · RAKİP yalnız `rivalDays >= 2` ile — rakiplik KAZANILIR, atanmaz.
    ///  · Ödül cümlesi yalnız ödül konfigürasyonu OLAN tahtada; olmayanda
    ///    sessiz kalınmaz, "ödül yok" DENİR.
    public static func distanceLines(_ f: LaneFacts) -> [LaneDistanceLine] {
        if f.isDark { return [.boardDark] }

        guard let rank = f.rank else { return [.notOnBoard] }

        var cikti: [LaneDistanceLine] = []

        if rank == 1 {
            cikti.append(.summit)
        } else if f.layers.contains(.above), let ad = f.aboveName, let gap = f.gap {
            cikti.append(.aboveHuman(name: ad, gap: gap))
        }

        if f.layers.contains(.score), let skor = f.scoreText {
            cikti.append(.rankAndScore(rank: rank, score: skor))
        }

        if f.layers.contains(.rival), let ad = f.aboveName, let gun = f.rivalDays, gun >= 2 {
            cikti.append(.rival(name: ad, days: gun))
        }

        if f.layers.contains(.reward) {
            if let sinir = f.rewardMaxRank {
                if rank <= sinir {
                    cikti.append(.insideReward)
                } else {
                    cikti.append(.placesToReward(rank - sinir))
                    // TIK mesafesi: çizgiyi tutan satır EKRANDA yüklüyse ve
                    // skor çiğ tam sayıysa. Yoksa çizilmez — uydurma yok.
                    if let cizgiSkoru = f.lineRowScore,
                       let benimSkorum = hamSkor(f.scoreText),
                       cizgiSkoru > benimSkorum {
                        cikti.append(.ticksToLine(cizgiSkoru - benimSkorum))
                    }
                }
            }
        } else {
            cikti.append(.noReward)
        }

        return cikti
    }

    /// Oyuncu tahtada değilken çizilecek TEK satır + kulvarın kapı anahtarı.
    /// Kapısı olmayan (karanlık) tahtada kapı anahtarı `nil`dir.
    public static func entryKey(slug: String, isDark: Bool) -> String? {
        guard !isDark else { return nil }
        switch slug {
        case "lfa": return "boards.enter.lfa"
        case "market": return "boards.enter.market"
        case "streak": return "boards.enter.streak"
        default: return nil
        }
    }

    /// Bir ölçünün merdiven okuması.
    ///
    /// ⚠ Basamaklar KESİN ARTAN varsayılmaz, SIRALANIR: bozuk bir tablo
    ///   sessizce yanlış bir "sonraki" üretmesin. Ve `toGo` asla negatif
    ///   olamaz — geçilmiş bir basamak "kalan" göstermez.
    public static func rung(for m: HighWaterMeasure) -> RungReading {
        guard m.bilinen else { return .bilinmiyor }
        guard m.value > 0 else { return .notMeasured }
        let sirali = m.rungs.sorted()
        guard let sonraki = sirali.first(where: { $0 > m.value }) else {
            return .top(now: m.value)
        }
        return .next(now: m.value, next: sonraki, toGo: sonraki - m.value)
    }

    /// Beş ölçünün tamamı ölçülmüş mü — mantranın kazanım şartı
    /// ("One rung on every measure"). Tek eksende değil, hepsinde bir iz.
    public static func mantraEarned(_ olculer: [HighWaterMeasure]) -> Bool {
        guard !olculer.isEmpty else { return false }
        return olculer.allSatisfy { m in
            guard m.bilinen, let ilk = m.rungs.min() else { return false }
            return m.value >= ilk
        }
    }

    /// Salon boş mu — hiçbir ölçü ölçülmemiş. Okunmamış ölçü "boş" SAYILMAZ:
    /// boş durum "henüz ölçülmedi" der, okunmayan oyuncuya bu söylenemez.
    public static func hallIsEmpty(_ olculer: [HighWaterMeasure]) -> Bool {
        olculer.allSatisfy { $0.bilinen && $0.value <= 0 }
    }

    /// `"1234"` → 1234; ondalıklı/boş/metinsel skor `nil`. TIK mesafesi
    /// yalnız çiğ tam sayılı tahtada anlamlıdır (market `Decimal`dır).
    private static func hamSkor(_ metin: String?) -> Int? {
        guard let metin, !metin.isEmpty else { return nil }
        return metin.allSatisfy(\.isNumber) ? Int(metin) : nil
    }
}
