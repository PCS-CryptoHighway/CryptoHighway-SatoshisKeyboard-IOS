//
//  RecordHallReading.swift
//  CryptoHighway
//
//  THE RECORD HALL — kayıt salonunun SAF çekirdeği (2026-09-10).
//
//  ═══ NİYE SAF ════════════════════════════════════════════════════════════
//  Bu dosya bilerek BAĞIMLILIKSIZ: yalnız `Foundation`. Ne SwiftUI, ne
//  ViewModel, ne ağ, ne router, ne UserDefaults. Üç sebep, üçü de bu deponun
//  ödediği kusurlar:
//
//   1. Salonun bağlanacağı yüzeyler (`Profile.swift`, iki `Localizable.strings`)
//      aynı gün üç kardeş paket tarafından değiştiriliyor. Saf çekirdek onları
//      beklemeden yaşar, çakışma üretmez.
//   2. Saf fonksiyon MUTASYONLA sınanabilir; bir `View` gövdesine gömülmüş
//      `if` sınanamaz. Kural sınanamıyorsa kural değildir.
//   3. LFA mekaniği DONUK. Bu dosya combo/drop/tier/sıralama/quantum/pasif
//      hesabına DOKUNMAZ; yalnız sunucunun ZATEN yazdığı satırları okur
//      (`LFAScoreEntry` · `ActiveMission`) ve onlardan HÜKÜM türetir.
//
//  ═══ SAATSİZ TÜRETME (mülk taşınabilir) ══════════════════════════════════
//  Bu dosyada `Date()` YOKTUR: "şimdi" bir GİRDİDİR. Aynı satırlar iki cihazda
//  aynı deseni, aynı mührü verir. LESSON TAKEN mührü hiçbir yere YAZILMAZ —
//  kapanmış satırların saf fonksiyonudur; bu yüzden geri alınamazlığı bir söz
//  değil bir YAPIDIR: fonksiyon yalnız atamadan sonraki İLK pencereye bakar,
//  daha sonraki bir düşüş mührü değiştiremez.
//
//  ═══ YAPISAL YASAKLAR (olmayan alan yanlışlıkla doldurulamaz) ════════════
//  · ÖDÜL YOK. Bu tiplerde puan, çarpan, P1X, rozet alanı yoktur. Salon bir
//    ayna, bir kasa değil ("Rekor satılmaz, rekorla ödül verilmez").
//  · MAĞAZAYA YOL YOK. URL, route, ürün kimliği, satın alma tipi yoktur.
//  · HEDEF ÜRETİLMEZ. Günün zincir hedefi sunucunun rotasyonudur
//    (`getModifierForDate`); burada YENİDEN HESAPLANMAZ, girdi olarak gelir.
//    Hedef yoksa ikinci geçiş "bilinmiyor" der, uydurmaz.
//  · TÖREN YOK. Animasyon, haptik, ses yoktur — hareket sözleşmesi
//    `ContentPacks/kayit-salonu/kayit-salonu-icerik.json` içinde yazılı.
//
//  ⚠ ÇAĞIRANI YOK (bilerek yazılı). Çağıran `Profile › Record Hall` yüzeyidir;
//    o yüzeyin doğuşu kardeş-hat kararına bağlı (aynı JSON, `komsu_hat`).
//    AnteroomGate dersi: kapı ölü doğarsa mühürlenir — bu çekirdek yüzeyi
//    beklerken kuralı taşır, yüzey yerine geçmez.
//
//  Tek gerçek kaynak: ContentPacks/kayit-salonu/kayit-salonu-icerik.json
//  Nöbet:            tools/numbers/kayit_salonu_icerik_guard.py
//

import Foundation

// MARK: - ① Satır (LFAScoreEntry aynası)

/// Bir Omegatsu = bir zincir = bir satır. Üç alan da sunucunun kapalı
/// masasında BUGÜN duran kolonlardır (`score` · `mr` · `scoredAt`); tepe
/// combo / drop / günün mantrası o masada YOKTUR ve burada da yoktur
/// (PARK-SEMA — bkz. JSON `satir_alanlari`).
public struct RecordHallRun: Equatable, Sendable, Identifiable {
    public let id: String
    /// `LFAScoreEntry.scoredAt` — sunucu saati.
    public let scoredAt: Date
    /// `LFAScoreEntry.score` — o zincirin çiğ tık sayısı.
    public let score: Int
    /// `LFAScoreEntry.mr` — o zincirin tepe APS'i.
    public let peakAps: Double

    public init(id: String, scoredAt: Date, score: Int, peakAps: Double) {
        self.id = id
        self.scoredAt = scoredAt
        self.score = score
        self.peakAps = peakAps
    }
}

/// Gün satırı — streak kanalının birimi (UTC gün, `isFirstChainOfDay`).
public struct RecordHallDay: Equatable, Sendable, Identifiable {
    /// `yyyy-MM-dd` (UTC). Kimlik ve sıralama anahtarı.
    public let dayKey: String
    public let runs: [RecordHallRun]

    public var id: String { dayKey }
    /// O gün kapanan zincir sayısı — `dailyChainCount` ile aynı sayım kuralı.
    public var chains: Int { runs.count }
    public var bestScore: Int { runs.map(\.score).max() ?? 0 }
    public var peakAps: Double { runs.map(\.peakAps).max() ?? 0 }
}

// MARK: - ② Dosya (ActiveMission aynası)

/// Sunucunun `ActiveMissionCloseReason` enum'u. Bilinmeyen ham kod `nil`
/// döner — ham kod ASLA ekrana basılmaz.
public enum RecordHallCloseReason: String, Sendable, Equatable {
    case takeProfit = "TAKE_PROFIT"
    case stopLoss = "STOP_LOSS"
    case liquidation = "LIQUIDATION"
    case manual = "MANUAL"
    case signalClose = "SIGNAL_CLOSE"

    public static func from(raw: String?) -> RecordHallCloseReason? {
        guard let raw else { return nil }
        return RecordHallCloseReason(rawValue: raw.buyukHarf(.kod))
    }
}

/// Bir pozisyon satırı. Alanların tamamı `model ActiveMission` kolonlarıdır;
/// hiçbiri istemcide üretilmez. Fiyat yolu YOKTUR (PARK-KAYNAK): saklanmayan
/// şeyin alanı da yoktur.
public struct RecordHallPosition: Equatable, Sendable, Identifiable {
    public let id: String
    /// `ActiveMission.symbol`
    public let symbol: String
    /// `ActiveMission.powerMultiplier`
    public let power: Int
    /// `ActiveMission.deploymentIndex`
    public let entry: Decimal
    /// `ActiveMission.failureThreshold` — likidasyon çizgisi.
    public let liquidationLine: Decimal?
    /// `ActiveMission.takeProfit` — kurduğun hedef, ya da kurmadığını söyleyen nil.
    public let targetLine: Decimal?
    /// `ActiveMission.stopLoss` — kurduğun çizgi, ya da kurmadığını söyleyen nil.
    public let stopLine: Decimal?
    /// `ActiveMission.closePrice` — seni alan tick.
    public let closePrice: Decimal?
    /// `ActiveMission.closeReason`
    public let closeReason: RecordHallCloseReason?
    /// `ActiveMission.openedAt`
    public let openedAt: Date
    /// `ActiveMission.closedAt` — açık pozisyonda nil.
    public let closedAt: Date?

    public init(
        id: String,
        symbol: String,
        power: Int,
        entry: Decimal,
        liquidationLine: Decimal?,
        targetLine: Decimal?,
        stopLine: Decimal?,
        closePrice: Decimal?,
        closeReason: RecordHallCloseReason?,
        openedAt: Date,
        closedAt: Date?
    ) {
        self.id = id
        self.symbol = symbol
        self.power = power
        self.entry = entry
        self.liquidationLine = liquidationLine
        self.targetLine = targetLine
        self.stopLine = stopLine
        self.closePrice = closePrice
        self.closeReason = closeReason
        self.openedAt = openedAt
        self.closedAt = closedAt
    }

    /// Dosyayı AÇAN değer — yalnız gerçek LIQUIDATION (`DUSUS_SEBEBI`).
    public var isFall: Bool { closeReason == .liquidation }

    /// Kıyas tarafı: LIQUIDATION dışı bir sebeple KAPANMIŞ pozisyon.
    public var isClose: Bool {
        guard let closeReason else { return false }
        return closeReason != .liquidation
    }

    /// Açık kaldığı süre (sn). Kapanmamışsa nil — süre uydurulmaz.
    public var openDuration: TimeInterval? {
        guard let closedAt else { return nil }
        return closedAt.timeIntervalSince(openedAt)
    }
}

// MARK: - ③ Desen

/// Yedi dosyadan okunan alışkanlık. Kanonik adlar ve metinler sunucu
/// bildiriminden (`DESENLER`); burada yalnız OKUMA KURALI yaşar.
///
/// ⚠ `LINE TOO CLOSE` (dar-cizgi) BU ENUM'DA YOKTUR: "sıradan gürültü" bandı
/// için yayınlanmış bir sayı bulunmadı (JSON `desenler/dar-cizgi`). Okuma
/// kuralı olmayan desen bir case olarak doğamaz — olmayan alan yanlışlıkla
/// doldurulamaz.
public enum RecordHallPattern: Equatable, Sendable {
    case noLine
    case noTarget
    case heldTooLong
    case heavyHand
    case samePair(symbol: String)

    public var localizationKey: String {
        switch self {
        case .noLine:      return "recordhall.pattern.noLine"
        case .noTarget:    return "recordhall.pattern.noTarget"
        case .heldTooLong: return "recordhall.pattern.heldTooLong"
        case .heavyHand:   return "recordhall.pattern.heavyHand"
        case .samePair:    return "recordhall.pattern.samePair"
        }
    }
}

/// Desen kapısı — kilitli kapı "LOCKED" demez, kalan mesafeyi söyler.
public enum RecordHallPatternGate: Equatable, Sendable {
    /// Dosya yetmiyor: `have` / 7.
    case needFiles(have: Int)
    /// Dönüş serisi yetmiyor: `have` / 7 (ember eşiği).
    case needDays(have: Int)
    /// Yedi dosya var, yedi gün var; okuma yapıldı. Boş dizi = "desen yok"
    /// (bu da bir okumadır: kayıp dağılmış, tekrarlanmamış).
    case read([RecordHallPattern])
}

public enum RecordHallReading {

    /// Bir desen için gereken dosya sayısı — sunucu bildirimi `ESIKLER`
    /// (`desen`, GUN 7) ve `bos-desen` metni ("A pattern needs seven").
    /// Yedi satırdan az veriyle "desen" demek uydurma bir iddiadır.
    public static let filesRequired = 7
    /// Desen katmanını açan dönüş serisi — `MantraVault.earnable` `ember`,
    /// earnedBy "a 7-day return streak".
    public static let returnDaysRequired = 7

    // MARK: Gün gruplama

    private static let utcCalendar: Calendar = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? TimeZone(secondsFromGMT: 0)!
        return c
    }()

    /// UTC gün anahtarı (`yyyy-MM-dd`) — `mission.progress.service.ts`
    /// `utcMidnight` ile aynı kesim.
    public static func dayKey(_ date: Date) -> String {
        let p = utcCalendar.dateComponents([.year, .month, .day], from: date)
        let y = p.year ?? 0, m = p.month ?? 0, d = p.day ?? 0
        return String(format: "%04d-%02d-%02d", y, m, d)
    }

    /// Satırları UTC güne gruplar; yeni gün üstte, gün içinde yeni zincir üstte.
    public static func days(from runs: [RecordHallRun]) -> [RecordHallDay] {
        var kova: [String: [RecordHallRun]] = [:]
        for r in runs { kova[dayKey(r.scoredAt), default: []].append(r) }
        return kova
            .map { RecordHallDay(dayKey: $0.key, runs: $0.value.sorted { $0.scoredAt > $1.scoredAt }) }
            .sorted { $0.dayKey > $1.dayKey }
    }

    // MARK: Desen okuma

    /// Yedi (ya da daha çok) dosyayı ÇAPRAZ okur. Her ölçüt yalnız
    /// `ActiveMission` kolonlarıdır; hiçbir ölçüt yeni bir sayı üretmez.
    ///
    /// - Parameters:
    ///   - positions: oyuncunun KENDİ kapalı pozisyonları (başka oyuncu YOK).
    ///   - returnStreakLongest: sunucu-otoriter `longestStreak`.
    public static func readPattern(
        positions: [RecordHallPosition],
        returnStreakLongest: Int
    ) -> RecordHallPatternGate {
        let falls = positions.filter(\.isFall).sorted { $0.closedAt ?? $0.openedAt < $1.closedAt ?? $1.openedAt }
        guard falls.count >= filesRequired else { return .needFiles(have: falls.count) }
        guard returnStreakLongest >= returnDaysRequired else { return .needDays(have: max(0, returnStreakLongest)) }

        // Desen, en son YEDİ dosyadan okunur: yedi bir eşik, pencere de yedi.
        let window = Array(falls.suffix(filesRequired))
        let closes = positions.filter(\.isClose)
        var bulunan: [RecordHallPattern] = []

        // ÇOĞUNLUK: yedinin dördü. "Yedisinde de" deseni imkânsız kılar,
        // "birinde bile" hikâyeye döner (SKILL kararı, Reader veto).
        let cogunluk = window.count / 2 + 1

        if window.filter({ $0.stopLine == nil }).count >= cogunluk {
            bulunan.append(.noLine)
        }
        if window.filter({ $0.targetLine == nil }).count >= cogunluk {
            bulunan.append(.noTarget)
        }
        // Kıyas kapanışı yoksa iki kıyas deseni OKUNMAZ — kıyassız iddia uydurmadır.
        if let fallDur = median(window.compactMap(\.openDuration)),
           let closeDur = median(closes.compactMap(\.openDuration)),
           fallDur > closeDur {
            bulunan.append(.heldTooLong)
        }
        if let fallPow = median(window.map { Double($0.power) }),
           let closePow = median(closes.map { Double($0.power) }),
           fallPow > closePow {
            bulunan.append(.heavyHand)
        }
        if let symbol = majoritySymbol(window, threshold: cogunluk) {
            bulunan.append(.samePair(symbol: symbol))
        }
        return .read(bulunan)
    }

    /// Tek bir parite çoğunluğu taşıyor VE en az iki ayrı UTC güne yayılıyor mu.
    static func majoritySymbol(_ window: [RecordHallPosition], threshold: Int) -> String? {
        var sayim: [String: Int] = [:]
        for p in window { sayim[p.symbol, default: 0] += 1 }
        guard let (symbol, n) = sayim.max(by: { $0.value < $1.value }), n >= threshold else { return nil }
        let gunler = Set(window.filter { $0.symbol == symbol }.map { dayKey($0.closedAt ?? $0.openedAt) })
        return gunler.count >= 2 ? symbol : nil
    }

    static func median(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        let s = values.sorted()
        let orta = s.count / 2
        return s.count % 2 == 1 ? s[orta] : (s[orta - 1] + s[orta]) / 2
    }

    // MARK: Seans ve mühür

    /// Bir desene karşı yazılan seansın hâli. Mühür hiçbir yere YAZILMAZ;
    /// `assignedAt`ten sonra AÇILAN pozisyonların saf fonksiyonudur.
    public enum LessonState: Equatable, Sendable {
        /// Seans açık; `positionsSince` = atamadan beri açılan pozisyon sayısı.
        case open(positionsSince: Int)
        /// LESSON TAKEN — `onAttempt`. pozisyonda alındı, `at` anında.
        /// Geri alınamaz: fonksiyon ilk uyan pencereyi bulur ve durur.
        case taken(at: Date, onAttempt: Int)
    }

    public struct Lesson: Equatable, Sendable {
        public let pattern: RecordHallPattern
        /// Deseni yazan yedinci dosyanın kapanış anı — seans o an yazılır.
        public let assignedAt: Date
        public let state: LessonState
    }

    /// Seansı yazar ve mührü türetir.
    ///
    /// `assignedAt` = pencereyi tamamlayan yedinci dosyanın kapanış anı
    /// (saat GİRDİDİR, `Date()` yoktur). Seans, atamadan sonra AÇILAN
    /// pozisyonlara `openedAt` sırasıyla uygulanır.
    public static func lesson(
        for pattern: RecordHallPattern,
        assignedAt: Date,
        positions: [RecordHallPosition]
    ) -> Lesson {
        let sonrasi = positions
            .filter { $0.openedAt > assignedAt }
            .sorted { $0.openedAt < $1.openedAt }

        let durum: LessonState
        switch pattern {
        case .noLine:
            durum = firstMatch(sonrasi) { $0.stopLine != nil }
        case .noTarget:
            durum = firstMatch(sonrasi) { $0.targetLine != nil }
        case .samePair(let symbol):
            durum = firstMatch(sonrasi) { $0.symbol != symbol }
        case .heldTooLong:
            // "Close it at your line, early or not at all": çizgide (STOP/TP),
            // erken (MANUAL) ya da sinyalle — LIQUIDATION dışı her kapanış.
            // Hâlâ açık pozisyon seansı KAPATMAZ, açık bırakır.
            durum = firstMatch(sonrasi) { $0.closedAt != nil && $0.isClose }
        case .heavyHand:
            // Üst üste ÜÇ pozisyon aynı güç: üçüncüsünün açılışında alınır.
            durum = tripleSamePower(sonrasi)
        }
        return Lesson(pattern: pattern, assignedAt: assignedAt, state: durum)
    }

    /// İlk uyan pozisyonda durur — sonraki hiçbir pozisyon sonucu değiştiremez.
    static func firstMatch(_ sonrasi: [RecordHallPosition], _ uyar: (RecordHallPosition) -> Bool) -> LessonState {
        for (i, p) in sonrasi.enumerated() where uyar(p) {
            return .taken(at: p.closedAt ?? p.openedAt, onAttempt: i + 1)
        }
        return .open(positionsSince: sonrasi.count)
    }

    static func tripleSamePower(_ sonrasi: [RecordHallPosition]) -> LessonState {
        guard sonrasi.count >= 3 else { return .open(positionsSince: sonrasi.count) }
        for i in 2..<sonrasi.count {
            let a = sonrasi[i - 2].power, b = sonrasi[i - 1].power, c = sonrasi[i].power
            if a == b && b == c {
                return .taken(at: sonrasi[i].openedAt, onAttempt: i + 1)
            }
        }
        return .open(positionsSince: sonrasi.count)
    }

    // MARK: ④ İkinci geçiş

    /// Bir günün ikinci geçiş okuması. Hedef SUNUCUDAN gelir; yoksa
    /// `.targetUnknown` — hesaplanmaz, uydurulmaz.
    public enum SecondPass: Equatable, Sendable {
        case targetUnknown(chains: Int)
        case notFinished(chains: Int, target: Int)
        /// Gün bitti; `extra` = hedefin ÜSTÜNDEKİ zincirler = ikinci geçiş satırları.
        case finished(chains: Int, target: Int, extra: Int)
    }

    /// - Parameter target: o UTC günün `targetScore`u (sunucu rotasyonu).
    public static func secondPass(day: RecordHallDay, target: Int?) -> SecondPass {
        guard let target, target > 0 else { return .targetUnknown(chains: day.chains) }
        if day.chains >= target {
            return .finished(chains: day.chains, target: target, extra: day.chains - target)
        }
        return .notFinished(chains: day.chains, target: target)
    }
}
