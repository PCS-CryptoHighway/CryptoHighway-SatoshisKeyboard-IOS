//
//  InterchangeCore.swift
//  CryptoHighway
//
//  THE INTERCHANGE — kavşağın SAF çekirdeği (2026-09-10 · 21.6, LFA'nın
//  ETRAFINA kurulur, İÇİNE değil).
//
//  ═══ NEDEN VAR ══════════════════════════════════════════════════════════
//  `HighwayPassView.tollMarker` her beşinci gişeyi büyük çizer
//  (`let isInterchange = tier % 5 == 0`) ve bu değişkenin TEK kullanımı üç
//  görsel özelliktir (lineWidth · width/height · font). Ardında karar yok.
//  Bu dosya o boş dairenin arkasına KARARI koyar:
//
//    · Gişe parayla değil KAYITLA geçilir (bestPeakAps · longestChainCount ·
//      currentStreak — üçü de sunucuda canlı ve SALT OKUNUR).
//    · Geçilen gişede bir YOL seçilir; seçilmeyen yol o kesim için kapanır.
//    · Yol GÜÇ vermez; yalnız sonraki beş gişenin NE ÖDEDİĞİNİ değiştirir.
//      Bu yüzden bu dosyada hiçbir çarpan/stat alanı YOKTUR — olmayan alan
//      yanlışlıkla doldurulamaz.
//
//  ═══ NEDEN SAF ══════════════════════════════════════════════════════════
//  Yalnız Foundation. Ne SwiftUI, ne LFAViewModel, ne ağ. Girdi olarak SAYI
//  alır, çıktı olarak HÜKÜM verir. Üç sebep, üçü de bu deponun ödediği
//  kusurlardan:
//   1. `HighwayPassView.swift` ve iki `Localizable.strings` başka hatların
//      elinde olabilir; saf çekirdek o dosyaları beklemeden yaşar ve çakışma
//      üretmez.
//   2. Saf fonksiyon MUTASYONLA sınanabilir (`tools/numbers/
//      kavsak_haritasi_probe.swift` swiftc'e verilip GERÇEKTEN koşturulur —
//      derlenmeyen kanıt kanıt değildir).
//   3. LFA mekaniği DONUK. Bu dosya combo/drop/tier/sıralama/quantum/pasif
//      hesabına DOKUNMAZ; yalnız ZATEN var olan kayıt sütunlarını okur.
//
//  ═══ SAYI ÖLÇÜME BORÇLU — VE BU YAPISALDIR ══════════════════════════════
//  Sınav çubuğu (`InterchangeGate.bar`) `nil` doğar. Nil çubuk HİÇBİR kaydı
//  geçirmez: dağılım ölçülmeden hiçbir kavşak açılamaz. Kodda tek referans
//  sayı 140 APS'dir ve o bir HİLE eşiğidir (lfa.flag-sebep.ts), başarı
//  eşiği değil — buraya kopyalanmaz.
//
//  ⚠ HAREKET YOK. Bu dosyada tek bir animasyon satırı bulunmaz — hareket
//    sözleşmesi `ContentPacks/kavsak-haritasi/kavsak-haritasi-icerik.json`
//    içinde yazılı ve PARK-OLCUM (taban KIRMIZI: karne/perf-taban-2026-08-22).
//
//  ⚠ TAP ZONE'A SIFIR TEMAS. Kavşak bir RAY seçimidir, oyun içi jest değil
//    (iki revert emsali). Her normal LFA koşusu bir denemedir çünkü kapı
//    KAYDI okur, koşuyu değil.
//

import Foundation

// ⚠️ MÜHÜRLÜ — KARAR ULAŞILAMAZ (2026-09-11'de DARALDI)
//
// Mühür KALKMADI, KAPSAMI daraldı. Çekirdeğin KARAR yüzeyi — durum
// (`state`), rota (`InterchangeRoad`), ödeme sınıfı (`payKind`) — hâlâ
// hiçbir yerden çağrılmıyor ve ÇAĞRILMAMALI: rota seçimi sunucunun ödül
// yolunu gerektiriyor, o inmeden seçim sunmak tamamlanamayan bir vaat olur
// (oyuncu çatalı görür, seçer, hiçbir şey değişmez).
//
// TEK CANLI ÜYE: `isInterchange(tier:)`. `HighwayPassView` her beşinci
// gişeyi büyük çizerken artık kendi `tier % 5` literalini taşımıyor,
// kararı buraya soruyor — sayı TEK yerde durur (nöbet Y13).
//
// AÇILIŞ: sunucu ödül yolu `payKind`i uygularsa karar da canlanır.
// MÜHÜR 2026-09-10 — `InterchangeCore` kendi klasörü dışında HİÇBİR yerden
// çağrılmıyor (nöbet Y15: dış çağrı = 0 ⇔ mühür durur). Açılış üç adımdır ve
// üçü de bu dosyanın DIŞINDADIR: (1) sunucu `UserSeasonRoute` + sınav hükmü
// + tahsil anında yol çözümü, (2) `SEASON_TIER.izYazar` UNKNOWN → EARNED_*,
// (3) iOS `tollMarker` düğme + kavşak sayfası + AtlasView. Çağıran bağlanınca
// mühür KALKAR; mühür kalkıp çağıran bağlanmazsa nöbet kırmızı yanar.
// SİLİNMEZ ([[feedback_transform_dont_delete]]).

// MARK: - Yol (ROAD)

/// Çatalda seçilen yol. Yol yalnız sonraki beş gişenin ÖDEME CİNSİNİ
/// değiştirir; güç, skor, stat, drop — hiçbirine dokunmaz.
///
/// ⚠ IDENTITY ROAD bilerek YOK: kanalı yok (F06 kostüm/karakter kodda yok;
///   isim rengi / vitrin slotu başka hattın elinde). Kanalı belirlenmeden
///   dal üretilmez — enum'a girmeyen yol ekrana da giremez.
public enum InterchangeRoad: String, CaseIterable, Sendable {
    /// Varsayılan — şerit neyse o (seed tablosu: 120 / kavşakta 300 Gold).
    case gold
    /// Kesimin BEŞİNCİ gişesi bir doktrin hattı parçası öder; diğer dört Gold.
    case relic
    /// Kesimin beş gişesi Gold yerine P1X öder. Yalnız ÜCRETSİZ şerit.
    case p1x

    /// Localizable anahtar kökü (`.body`, `.full` ekleriyle).
    public var localizationRoot: String { "interchange.road.\(rawValue)" }
}

// MARK: - Sınav biçimi (GATE)

/// Kavşak sınavının BİÇİMİ. Üçü de sunucuda canlı, kalıcı ve salt okunur
/// bir sütundur; kapı KAYDI okur, koşuyu değil.
public enum InterchangeGateKind: String, CaseIterable, Sendable {
    /// `UserMissionProgress.bestPeakAps` — monotonik.
    case peakAps
    /// `UserMissionProgress.longestChainCount` — monotonik.
    case chain
    /// `UserMissionProgress.currentStreak` — CANLI (gün kaçırılınca düşer).
    case streak

    /// k. çatalın biçimi — sabit rotasyon, kişiye özel değil, herkes için aynı.
    /// 1 PEAK · 2 CHAIN · 3 STREAK · 4 PEAK · … (streak en geç 3. çatalda:
    /// takvim günü cinsinden bir eşik, tier 5'te haksız duvar olurdu).
    public static func kind(forFork k: Int) -> InterchangeGateKind {
        precondition(k >= 1, "çatal 1'den başlar")
        switch (k - 1) % 3 {
        case 0: return .peakAps
        case 1: return .chain
        default: return .streak
        }
    }

    /// Localizable anahtarı (`%d` ile çubuk sunucudan gelir).
    public var localizationKey: String {
        switch self {
        case .peakAps: return "interchange.gate.peak"
        case .chain:   return "interchange.gate.chain"
        case .streak:  return "interchange.gate.streak"
        }
    }
}

// MARK: - Kayıt (RECORD) — salt okunur girdi

/// Sunucunun `/intel/progress` aynası. Bu tip YAZMAZ; yalnız taşır.
public struct InterchangeRecord: Sendable, Equatable {
    public let bestPeakAps: Int
    public let longestChainCount: Int
    public let currentStreak: Int

    public init(bestPeakAps: Int, longestChainCount: Int, currentStreak: Int) {
        self.bestPeakAps = bestPeakAps
        self.longestChainCount = longestChainCount
        self.currentStreak = currentStreak
    }

    /// Biçime göre okunan tek sayı.
    public func value(for kind: InterchangeGateKind) -> Int {
        switch kind {
        case .peakAps: return bestPeakAps
        case .chain:   return longestChainCount
        case .streak:  return currentStreak
        }
    }
}

// MARK: - Sınav (GATE)

public struct InterchangeGate: Sendable, Equatable {
    public let kind: InterchangeGateKind
    /// Çubuk. `nil` = ÖLÇÜM BORCU. Nil çubuk hiçbir kaydı geçirmez —
    /// sayı uydurulmadan kapı açılamaz; bu bir yorum değil bir kuraldır.
    public let bar: Int?

    public init(kind: InterchangeGateKind, bar: Int?) {
        self.kind = kind
        self.bar = bar
    }

    public enum Verdict: Sendable, Equatable {
        /// Kayıt çubuğu geçiyor.
        case clears
        /// Kayıt çubuğun altında — kalan mesafe (tesellisiz, sayı olarak).
        case short(Int)
        /// Çubuk ölçülmemiş: kapı yapısal olarak kapalı.
        case unmeasured
    }

    /// Sınav bedava ve sınırsızdır: bu fonksiyon HİÇBİR ŞEY HARCAMAZ,
    /// yalnız okur ve hüküm verir. Düşmenin cezası yalnız zamandır.
    public func judge(_ record: InterchangeRecord) -> Verdict {
        guard let bar else { return .unmeasured }
        let have = record.value(for: kind)
        return have >= bar ? .clears : .short(bar - have)
    }
}

// MARK: - Durum (STATE)

public enum InterchangeState: Sendable, Equatable {
    /// tier < 5k — henüz varılmadı (ZeroLaw: rakam değil kelime).
    case locked
    /// Varıldı, sınav kayda göre geçilmemiş; her koşu bir denemedir.
    case open(InterchangeGate)
    /// Sınav geçildi, yol seçilmedi — Claim All burada DURUR.
    case ready(InterchangeGate)
    /// Yol seçildi; sezon boyu kalıcı, geri alınmaz.
    case routed(InterchangeRoad)
    /// Kesim yol seçilmeden tahsil edildi (Gold) ya da bitiş çizgisi.
    case through

    /// Localizable anahtarı.
    public var localizationKey: String {
        switch self {
        case .locked:  return "interchange.state.locked"
        case .open:    return "interchange.state.open"
        case .ready:   return "interchange.state.ready"
        case .routed:  return "interchange.state.routed"
        case .through: return "interchange.state.through"
        }
    }
}

// MARK: - Çekirdek

public enum InterchangeCore {
    /// Kavşak adımı. `HighwayPassView.tollMarker` içindeki `tier % 5 == 0`
    /// literaliyle AYNI sayı — nöbet Y13 ikisini birbirine eşit tutar.
    public static let step = 5

    /// Bu tier bir kavşak düğümü mü (bitiş dahil).
    public static func isInterchange(tier: Int) -> Bool {
        tier > 0 && tier % step == 0
    }

    /// Kavşak düğümü sayısı (bitiş dahil): 50 / 5 = 10.
    public static func interchangeCount(maxTier: Int) -> Int {
        max(0, maxTier / step)
    }

    /// ÇATAL sayısı: son kavşak bitiş çizgisidir, önünde kesim yoktur ⇒ 9.
    public static func forkCount(maxTier: Int) -> Int {
        max(0, interchangeCount(maxTier: maxTier) - 1)
    }

    /// tier → çatal indeksi (1…forkCount). Bitiş (maxTier) ve ara gişeler nil.
    public static func forkIndex(tier: Int, maxTier: Int) -> Int? {
        guard isInterchange(tier: tier), tier < maxTier else { return nil }
        return tier / step
    }

    /// k. çatalın önündeki kesim: "sonraki beş gişe" = (5k+1)…(5k+5).
    public static func stretch(fork k: Int) -> ClosedRange<Int> {
        precondition(k >= 1, "çatal 1'den başlar")
        return (step * k + 1)...(step * k + step)
    }

    /// İlk çatalın HXP bedeli: 5 × xpPerTier (400 ⇒ 2.000).
    public static func firstForkHxp(xpPerTier: Int) -> Int {
        step * xpPerTier
    }

    /// Kavşak durumu. Karar sırası KASITLI:
    ///  1. varılmadıysa LOCKED (kayıt ne olursa olsun),
    ///  2. yol seçildiyse ROUTED (kayıt sonradan düşse de rota kalır),
    ///  3. kesim yolsuz tahsil edildiyse THROUGH,
    ///  4. sınav kayda göre geçtiyse READY, geçmediyse OPEN.
    ///     `unmeasured` çubuk OPEN'da kalır — ölçülmemiş kapı açılmaz.
    public static func state(
        fork k: Int,
        currentTier: Int,
        gate: InterchangeGate,
        record: InterchangeRecord,
        choice: InterchangeRoad?,
        stretchFullyClaimed: Bool
    ) -> InterchangeState {
        precondition(k >= 1, "çatal 1'den başlar")
        if currentTier < step * k { return .locked }
        if let choice { return .routed(choice) }
        if stretchFullyClaimed { return .through }
        switch gate.judge(record) {
        case .clears:            return .ready(gate)
        case .short, .unmeasured: return .open(gate)
        }
    }

    /// Claim All'un durduğu ilk çatal: READY olan ilk kavşak. OPEN'da durmaz
    /// (oyuncu zaten seçemez; bekletmek yapay engel olurdu). Yoksa nil.
    public static func claimAllHalt(_ forks: [(fork: Int, state: InterchangeState)]) -> Int? {
        for f in forks.sorted(by: { $0.fork < $1.fork }) {
            if case .ready = f.state { return f.fork }
        }
        return nil
    }

    /// Kesimdeki bir gişe bu rotayla NE öder. Yol yalnız Gold bileşenini
    /// dönüştürür; seed'li item'lar (tier 10/30/50 scroll) HER yolda kalır ve
    /// bu fonksiyonun konusu değildir.
    ///  · rota yok / gold → Gold
    ///  · p1x → kesimin beş gişesi de P1X
    ///  · relic → yalnız kesimin BEŞİNCİ gişesi (bir sonraki kavşak düğümü)
    ///    parça öder; ilk dördü Gold. Kesim dışı tier'lar rotadan etkilenmez.
    public static func payKind(tier: Int, fork k: Int, route: InterchangeRoad?) -> InterchangeRoad {
        guard let route, stretch(fork: k).contains(tier) else { return .gold }
        switch route {
        case .gold:  return .gold
        case .p1x:   return .p1x
        case .relic: return tier == stretch(fork: k).upperBound ? .relic : .gold
        }
    }
}
