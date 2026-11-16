//
//  ReckoningCore.swift
//  CryptoHighway
//
//  THE RECKONING — düşüş defterinin SAF çekirdeği (2026-09-10).
//
//  ═══════════════════════════════════════════════════════════════════════════
//  🗄 İKİZ MÜHRÜ (2026-09-12) — BU DEFTER **THE PROVING** TARAFINDAN KAPSANDI.
//  ═══════════════════════════════════════════════════════════════════════════
//
//  ÖLÇÜM: iki içerik paketi BİR GÜN ARAYLA doğmuş ve AYNI defteri anlatıyor:
//
//    dusus-defteri (09-10) THE RECKONING : FALLS · ROLLS · SHOWN AGAINST YOURS
//    deneme-ve-dusus-defteri (09-11) THE PROVING : satir.fall · satir.attempt
//                                                  · SHOWN AND YOURS
//
//  Aynı üç parça, aynı sıra, İKİ AD. İkisini de ekrana koymak, bu deponun
//  adını koyduğu kusuru yeniden üretirdi: *tek yerde kapatılan kusur
//  İKİZİNDE yaşar* ([[feedback_ikiz_ekran]]). Ve bu ikizde bedel daha ağır
//  olurdu — iki defter aynı olayı farklı sayarsa oyuncu HANGİSİNE inanacağını
//  bilemez, üstelik defterin tek işi zaten "sayı değişmedi" demektir.
//
//  SEÇİM VE SEBEBİ: THE PROVING kazandı çünkü sunucu zemini ONUN adına indi
//  (2026-09-12: `UserReforgeAttempt` + `GET /refinement/proving`) ve iki
//  ölçeğin (ORAN ↔ EŞİK) ayrımını YAPISAL taşıyor — RECKONING'in `bantlar`
//  kurgusu bu ayrımı bir bant adıyla anlatıyordu, tiple değil.
//
//  BU DOSYA SİLİNMEDİ ([[feedback_transform_dont_delete]]): çekirdeğin düşüş
//  yarısı (LIQUIDATION/STOP_LOSS kapsamı, MANUAL'ın dışlanması, marj tavanı)
//  ÖLÇÜLMÜŞ ve DOĞRU bir iştir. THE PROVING düşüş satırlarını ekrana
//  aldığında kaynak BURASIDIR — yeniden yazılmaz, buradan okunur.
//
//  ⚠ ÇAĞRISI SIFIR VE ÖYLE KALMALI: bu çekirdeğe bir `View` bağlanırsa ikiz
//    canlanır. Nöbet bunu sayar (`proving_yuzey_guard.py` → Y10).
//
//
//  ═══ NİYE SAF ════════════════════════════════════════════════════════════
//  Bu dosya bilerek BAĞIMLILIKSIZ: yalnız `Foundation`. Ne SwiftUI, ne
//  ViewModel, ne ağ, ne router. Üç sebep, üçü de bu deponun ödediği kusurlar:
//
//   1. Defterin bağlanacağı yüzeyler (`Profile.swift`, `Localizable.strings`,
//      Terminal ailesi) ŞU AN başka hatlarca değiştirilmiş durumda
//      (git status ` M`). Saf çekirdek onları beklemeden yaşar, çakışma
//      üretmez.
//   2. Saf fonksiyon MUTASYONLA sınanabilir; bir `View` gövdesine gömülmüş
//      `if` sınanamaz. Kural sınanamıyorsa kural değildir.
//   3. LFA mekaniği DONUK. Bu dosya combo/drop/tier/sıralama/quantum/pasif
//      hesabına DOKUNMAZ; yalnız KAPANMIŞ pozisyonun ZATEN var olan
//      kolonlarını (closeReason · closePrice · liquidationPrice ·
//      stopLossPrice) okur.
//
//  ═══ YAPISAL YASAKLAR (olmayan alan yanlışlıkla doldurulamaz) ════════════
//  · MAĞAZAYA YOL YOK. Bu dosyada URL, route, paywall, ürün kimliği ya da
//    satın alma tipi YOKTUR. Bir kayıp defterinin ucundaki satın alma
//    düğmesi whale-avının tanımıdır; burada o düğmenin bağlanacağı bir tip
//    bulunmaz.
//  · ÖDÜL YOK. Satır yazmak hiçbir şey KAZANDIRMAZ: bu tipte puan, çarpan,
//    rozet, para alanı yoktur. Defter bir ayna, bir skor tahtası değil.
//  · TÖREN YOK. Burada animasyon, haptik, ses YOKTUR — bu sistem 19 ıskayı
//    alkışlayamaz ("Nothing here applauds").
//  · KÜÇÜK N'DE ÖZET YOK. `typicalDistance` 19 satırın altında NIL döner;
//    yani erken bir "genelde şu kadar" cümlesi teknik olarak kurulamaz.
//
//  Tek gerçek kaynak: ContentPacks/dusus-defteri/dusus-defteri-icerik.json
//  Nöbet:            tools/numbers/dusus_defteri_guard.py
//

import Foundation

// MARK: - Sonuç

/// Defterin kabul ettiği kapanış sebepleri.
///
/// KAPSAM BİLEREK DAR: bir "düşüş", piyasanın SENİN YERİNE yaptığı
/// kapanıştır. `MANUAL` (kendin kapattın), `TAKE_PROFIT` ve `SIGNAL_CLOSE`
/// bir düşüş DEĞİLDİR ve deftere girmez — kapsam ekranda da yazılıdır
/// (`reckoning.notice.scope`). Kapsamı geniş tutup "kayıp" saymak, kendi
/// kararını bir kaza gibi göstermek olurdu.
public enum ReckoningOutcome: String, Sendable, Equatable {
    /// `closeReason == LIQUIDATION` — kartın gösterdiği seviyeye ulaşıldı.
    case market
    /// `closeReason == STOP_LOSS` — oyuncunun KENDİ koyduğu seviye tuttu.
    case stop

    public var localizationKey: String {
        switch self {
        case .market: return "reckoning.line.outcome.liquidation"
        case .stop:   return "reckoning.line.outcome.stop"
        }
    }

    /// Sunucunun ham `closeReason` kodunu okur. Bilinmeyen/kapsam dışı sebep
    /// `nil` döner — ham kod ASLA ekrana basılmaz.
    public static func from(closeReason raw: String?) -> ReckoningOutcome? {
        switch raw?.buyukHarf(.kod) {
        case "LIQUIDATION": return .market
        case "STOP_LOSS":   return .stop
        default:            return nil
        }
    }
}

// MARK: - Satır

/// Defterin BİR satırı. Alanların tamamı sunucunun KAPALI pozisyon satırında
/// bugün duran kolonlardır; hiçbiri istemcide üretilmez.
///
///  · `declaredLevel` ← `liquidationPrice` — O AN GÖSTERİLEN sayı. Pozisyon
///    açıkken kart bunu yazıyordu; defter onu satırın yanında SAKLAR.
///  · `closePrice`    ← gerçekleşen kapanış = DOLUM (KARAR 162: köprü `Position.kapanisFiyati`
///    okur — `exitPrice`, alan yoksa `closePrice` kolonu). Mark tiki DEĞİL: para dolumdan hesaplanır.
///  · `took`          ← `marginUsd` — ne gitti.
///  · `hasStop`       ← `stopLossPrice != nil`.
public struct ReckoningRow: Equatable, Sendable, Identifiable {
    public let id: String
    public let symbol: String
    public let leverage: Int
    public let closedAt: Date
    public let isLong: Bool
    public let entryPrice: Decimal
    public let declaredLevel: Decimal
    public let closePrice: Decimal
    public let took: Decimal
    public let hasStop: Bool
    public let outcome: ReckoningOutcome

    public init(
        id: String,
        symbol: String,
        leverage: Int,
        closedAt: Date,
        isLong: Bool,
        entryPrice: Decimal,
        declaredLevel: Decimal,
        closePrice: Decimal,
        took: Decimal,
        hasStop: Bool,
        outcome: ReckoningOutcome
    ) {
        self.id = id
        self.symbol = symbol
        self.leverage = leverage
        self.closedAt = closedAt
        self.isLong = isLong
        self.entryPrice = entryPrice
        self.declaredLevel = declaredLevel
        self.closePrice = closePrice
        self.took = took
        self.hasStop = hasStop
        self.outcome = outcome
    }

    /// İLAN EDİLEN ile GERÇEKLEŞEN arasındaki mesafe — oran (0.0012 = %0,12).
    ///
    /// SIFIR OLMAK ZORUNDA DEĞİLDİR ve sıfır olmaması bir kusur değildir:
    /// dolum, seviyenin KENDİSİNİ değil seviyeyi GEÇEN tick'i alır (kural
    /// yayınlı — `TpSlBand.fillIsTickPrice`). Defter o kuralı DOĞRULAR;
    /// suçlamaz.
    public var distanceFromDeclared: Decimal? {
        guard declaredLevel != 0 else { return nil }
        let fark = closePrice - declaredLevel
        return (fark < 0 ? -fark : fark) / declaredLevel
    }

    /// Giriş ile ilan edilen seviye arasındaki mesafe — pozisyonun BÜTÜN alanı.
    public var roomFromEntry: Decimal? {
        guard entryPrice != 0 else { return nil }
        let fark = entryPrice - declaredLevel
        return (fark < 0 ? -fark : fark) / entryPrice
    }

    /// Dolum, ilan edilen seviyenin ÖTESİNE mi düştü? (Yön duyarlı.)
    /// LONG'da seviye girişin ALTINDADIR; ötesi = daha aşağısı.
    public var landedPastLevel: Bool {
        isLong ? closePrice < declaredLevel : closePrice > declaredLevel
    }
}

// MARK: - Ses (n eşiği)

/// Alt toplamın KONUŞMA HAKKI. Eşikler uydurulmadı — hesaplandı.
///
/// Binom %95 aralığı yarım genişliği 1,96·√(p(1−p)/n), p = 0,25 (Quantum
/// Reforge'un Ancient/Primal tabanı):
///   ≤20 puan → n ≥ 19 · ≤15 puan → n ≥ 33 · ≤10 puan → n ≥ 73 · ≤5 → n ≥ 289.
///
/// NİYE ÖNEMLİ: p = 0,25'te 4 denemede 0 başarı olasılığı 0,3164 — yani
/// DÜRÜST bir sistemde her üç oyuncudan biri. Küçük N'de çizilen bir özet
/// satırı "oyun kazık atıyor" diye okunur ve defterin kendi gerekçesini
/// ("kayıp adil hissedilir") TERSİNE çevirir.
///
/// ⚠ Kapanan şey SATIRLAR DEĞİL, yalnız ÖZET DİLİDİR. Satır-satır defter ilk
/// satırdan itibaren açıktır ve hiçbir zaman kilitlenmez.
public enum ReckoningVoice: Sendable, Equatable {
    /// n < 19 — yalnız ham sayı. Özet sıfatı ("genelde", "tipik") YASAK.
    case raw
    /// n ≥ 19 — özet serbest, ±20 puan uyarısıyla.
    case summary
    /// n ≥ 73 — "kanıt" kelimesi serbest (±10 puan).
    case evidence

    /// Özet dilinin doğduğu satır sayısı.
    public static let summaryThreshold = 19
    /// "Kanıt" dilinin doğduğu satır sayısı.
    public static let evidenceThreshold = 73

    public static func of(lineCount: Int) -> ReckoningVoice {
        if lineCount >= evidenceThreshold { return .evidence }
        if lineCount >= summaryThreshold { return .summary }
        return .raw
    }
}

// MARK: - Alt toplam

/// "SHOWN AGAINST YOURS" bandının TAMAMI. Tek kaynağı üstteki satırlardır;
/// ikinci bir sorgu, ikinci bir defter YOKTUR.
public struct ReckoningAccount: Equatable, Sendable {
    public let lineCount: Int
    /// En GENİŞ mesafe — her n'de meşrudur (tek bir satırın ölçümüdür, örneklem
    /// tahmini değil).
    public let widestDistance: Decimal?
    /// TİPİK (medyan) mesafe — bir ÖRNEKLEM özetidir, bu yüzden n < 19'da
    /// yapısal olarak `nil`'dir. Olmayan alan yanlışlıkla doldurulamaz.
    public let typicalDistance: Decimal?
    public let voice: ReckoningVoice
    /// Özet diline kalan satır. n ≥ 19 iken 0.
    public let linesUntilSummary: Int

    public static func make(rows: [ReckoningRow]) -> ReckoningAccount {
        let mesafeler = rows.compactMap { $0.distanceFromDeclared }.sorted { $0 < $1 }
        let ses = ReckoningVoice.of(lineCount: rows.count)
        let enGenis = mesafeler.last
        let tipik: Decimal? = {
            guard ses != .raw, !mesafeler.isEmpty else { return nil }
            let orta = mesafeler.count / 2
            if mesafeler.count % 2 == 1 { return mesafeler[orta] }
            return (mesafeler[orta - 1] + mesafeler[orta]) / 2
        }()
        return ReckoningAccount(
            lineCount: rows.count,
            widestDistance: enGenis,
            typicalDistance: tipik,
            voice: ses,
            linesUntilSummary: max(0, ReckoningVoice.summaryThreshold - rows.count)
        )
    }

    /// Bandın basacağı dize anahtarı — dil kapısı TEK yerde.
    public var localizationKey: String {
        switch voice {
        case .raw:      return lineCount == 0 ? "reckoning.falls.empty.body" : "reckoning.account.raw"
        case .summary:  return "reckoning.account.percent"
        case .evidence: return "reckoning.account.evidence"
        }
    }
}

// MARK: - Reçete

/// Satırın ÖĞRETTİĞİ şey. Hepsi YALNIZ oyuncunun KENDİ satırlarından türer;
/// başka oyuncunun verisi bu sistemde hiç okunmaz.
///
/// ⚠ Reçete bir EMİR değildir ve bir SATIŞ hiç değildir: eksik olanın nereden
/// alınacağını YAZMAZ. Bu tipte ürün/route alanı yoktur (Y5).
public enum ReckoningPrescription: Equatable, Sendable {
    /// Bu satırda stop seviyesi yoktu.
    case noStop
    /// Kendi satırlarının sayımı — HAM sayı, yüzde değil (her n'de).
    case noStopCensus(without: Int, total: Int)
    /// Bu satırın kaldıracı, düşüşlerinin en sık kaldıracı.
    case leverageCluster(room: Decimal?)
    /// Giriş, ilan edilen seviyeye çok yakındı.
    case roomThin(room: Decimal)

    public var localizationKey: String {
        switch self {
        case .noStop:          return "reckoning.rx.noStop"
        case .noStopCensus:    return "reckoning.rx.noStop.census"
        case .leverageCluster: return "reckoning.rx.leverageCluster"
        case .roomThin:        return "reckoning.rx.roomThin"
        }
    }

    /// İNCE ALAN TETİĞİ (%2). Bu bir TAVSİYE eşiği değildir — cümlenin ne
    /// zaman GÖRÜNECEĞİNİ belirler; cümlenin kendisi satırın KENDİ sayısını
    /// basar, yeni sayı üretmez.
    public static let thinRoomTrigger = Decimal(string: "0.02")!

    public static func all(for row: ReckoningRow, in rows: [ReckoningRow]) -> [ReckoningPrescription] {
        var sonuc: [ReckoningPrescription] = []

        if !row.hasStop {
            sonuc.append(.noStop)
            let stopsuz = rows.filter { !$0.hasStop }.count
            if rows.count > 1 {
                sonuc.append(.noStopCensus(without: stopsuz, total: rows.count))
            }
        }

        if rows.count > 1, enSikKaldirac(rows) == row.leverage {
            sonuc.append(.leverageCluster(room: row.roomFromEntry))
        }

        if let alan = row.roomFromEntry, alan < thinRoomTrigger {
            sonuc.append(.roomThin(room: alan))
        }

        return sonuc
    }

    /// En sık kaldıraç. Beraberlikte BÜYÜK olan seçilmez, KÜÇÜK olan seçilmez —
    /// beraberlik varsa küme yoktur ve cümle çizilmez (`nil`).
    static func enSikKaldirac(_ rows: [ReckoningRow]) -> Int? {
        var sayim: [Int: Int] = [:]
        for r in rows { sayim[r.leverage, default: 0] += 1 }
        guard let enBuyuk = sayim.values.max() else { return nil }
        let adaylar = sayim.filter { $0.value == enBuyuk }
        guard adaylar.count == 1, let tek = adaylar.first else { return nil }
        return tek.key
    }
}
