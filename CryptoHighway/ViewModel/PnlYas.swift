//
//  PnlYas.swift
//  CryptoHighway · PnL'in yaşı (X165 · KARAR 153 K3)
//
//  Server SK_1 net PnL'ini gözcüden WS `pnlUpdate` ile yayar (pozisyon başına
//  ≤ 1/sn, yalnız değer değişince) ve her yayına, her liste satırına FİYATIN
//  ANINI (`asOf` · `pnlAsOf`, Binance tikinin anı, ISO) koyar. Fiyat akışı
//  kesikken yayın HİÇ gelmez; o zaman ekrandaki sayı son gerçek değerdir ve
//  yaşını istemci kendisi büyütür (KARAR 97: yaşı bilinen veri, soluk).
//  Kural tek eşik: `şimdi − asOf > 5 sn` (terminalin eşiği, Server `TAZE_MS`)
//  → soluk + «son görülen · N sn». `asOf` yoksa (CH_13 satırı, eski sunucu)
//  sayı aynen kalır, yaş satırı yazılmaz, «—» yapılmaz.
//  İstemci PnL HESAPLAMAZ (455 yasası); burada yalnız an okunur.
//
//  Yalnız Foundation (`x165_pnl_yas_guard` swiftc'de derler).
//

import Foundation

enum PnlYas {
    /// Değerin ekrandaki hâli.
    enum Hal: Equatable {
        /// An bilinmiyor (CH_13 · eski sunucu): sayı aynen, yaş satırı yok.
        case yasYok
        /// Fiyatın anı ≤ 5 sn önce: düz.
        case taze
        /// Fiyatın anı > 5 sn önce: soluk + «son görülen · N sn» (N tam saniye).
        case soluk(saniye: Int)

        var solukMu: Bool { if case .soluk = self { return true }; return false }
    }

    /// Son görülen değer bu kadar görünür kalır (OFFLINE emsali `SKGrafikCanlilikKatmani` 0.6).
    static let solukGorunurluk = 0.6

    private static let kesirli: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let tam: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    /// ISO anı (Server `new Date(metaTs).toISOString()`) → saniye. Okunamayan an = an yok.
    static func an(_ iso: String?) -> TimeInterval? {
        guard let iso, !iso.isEmpty else { return nil }
        guard let d = kesirli.date(from: iso) ?? tam.date(from: iso) else { return nil }
        return d.timeIntervalSince1970
    }

    static func hal(an: TimeInterval?, simdi: TimeInterval) -> Hal {
        guard let an, an.isFinite else { return .yasYok }
        let yasMs = Int(((simdi - an) * 1000).rounded())
        guard SKTerminalTazelik.bayat(yasMs: yasMs) else { return .taze }
        return .soluk(saniye: yasMs / 1000)
    }

    static func hal(asOf: String?, simdi: TimeInterval) -> Hal {
        hal(an: an(asOf), simdi: simdi)
    }

    /// Üst bar uPnL'inin anı (KARAR 153 Ek 2 ii · B1): açık pozisyon yokken yaşlanacak canlı değer yoktur → an YOK
    /// (hangi yol yazarsa yazsın; «0 · son görülen · 57 sn» olmaz). Varken equity'nin `asOf`u.
    static func baslikAni(equityAn: TimeInterval?, acikPozisyon: Int) -> TimeInterval? {
        acikPozisyon > 0 ? equityAn : nil
    }

    /// X189 (KARAR 153 K2 + Ek: başlığın TEK kaynağı Server'ın toplamı; istemci satır toplamaz). Başlık parası Server
    /// `equityUpdate.projectedP1x`'inin kendisi (1.3 RN/iOS ile aynı anlam). Server toplamı yoksa "0" → başlık «-»
    /// çizer (yokluk sayı değil).
    static func baslikDegeri(projected: Decimal?) -> String {
        projected.map { NSDecimalNumber(decimal: $0).stringValue } ?? "0"
    }

    /// X189: Server açık pozisyon 0'a inince equity yayınını keser → son toplam donup kalmasın diye silinir. YALNIZ
    /// bilinen bir düşüşte (önceki > 0 → 0): listeyi hiç yüklememiş ekran (Activity) sayıyı 0 bilir ama Server
    /// toplamını silmez.
    static func equitySilinir(onceki: Int, simdi: Int) -> Bool {
        onceki > 0 && simdi == 0
    }

    /// Yaprağın bir sonraki yeniden çizim anı (`SKPnlYasiKatmani` takvimi; sabit 1 sn kadans değil):
    /// an yok → hiç uyanılmaz · taze → yalnız eşiğin aşıldığı ilk an (`an + 5,001 sn`) · soluk → bir sonraki
    /// tam yaş saniyesi (yaş satırı saniye yazar). Yeni yayın `an`ı değiştirir, takvim baştan kurulur.
    static func sonrakiUyanis(an: TimeInterval?, simdi: TimeInterval) -> TimeInterval? {
        guard let an, an.isFinite else { return nil }
        let esik = an + Double(SKTerminalTazelik.tazeMs + 1) / 1000
        if simdi < esik { return esik }
        return an + (simdi - an).rounded(.down) + 1
    }
}
