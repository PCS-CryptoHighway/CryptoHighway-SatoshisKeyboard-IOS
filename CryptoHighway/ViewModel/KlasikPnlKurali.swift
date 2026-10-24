//
//  KlasikPnlKurali.swift
//  CryptoHighway · Classic pozisyon listesinin canlı PnL kuralı (Blok 455-b, K19-1 c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Classic listesinin `pnlUsd`'si Server'da SATIRIN kural sürümüyle hesaplanır
//  (`activeMission.service` › `getActiveMissionsWithPnl`):
//    · SK_1 — NET: açılış/kapanış ücreti, etki, kayma, ödünç düşülmüş
//      (`terminal.klasik.rules` › `sk1NetP1x`). İstemcide bu girdiler yok
//      (teminat, ödünç oranı, açılış maliyeti) ⇒ canlı tikte istemci YAZMAZ,
//      Server'ın sayısı kalır; liste yenilenince Server yeni neti yollar.
//      Ücret ekranda yumuşatılmaz (DERSLER KARAR 10).
//    · CH_13 — ÖDENECEK tutar: `calculatePnL` brütü − `settledP1x` (harvest ile
//      önceden ödenmiş kâr; `payablePnl`). Server worker'ının WS yayınıyla aynı
//      sayı, 2 hane. `rulesVersion`suz eski sunucu satırı CH_13'tür.
//  Nöbet: `tools/numbers/klasik_pnl_455_guard.py` (vektör swiftc'de koşar).
//

import Foundation

enum KlasikPnlKurali {
    /// Canlı fiyatla satırın göstereceği `pnlUsd` (P1X, 2 hane). `nil` = istemci
    /// yazmaz, Server değeri korunur (SK_1 ya da ölçülemeyen girdi).
    static func canliPnl(_ pos: Position, fiyat: Double) -> String? {
        guard pos.rulesVersion != "SK_1" else { return nil }
        guard let giris = Double(pos.entryPrice), giris > 0,
              let teminat = Double(pos.marginUsd) else { return nil }
        let kaldirac = Double(pos.leverage ?? 1)
        // Server `calculatePnL`: boyut = teminat · kaldıraç / giriş; yön çözülmüş
        // yönden (additive `direction`, yoksa donmuş `side`).
        let boyut = teminat * kaldirac / giris
        let fark = resolveDirection(direction: pos.direction, side: pos.side).isShort
            ? giris - fiyat
            : fiyat - giris
        let odenmis = pos.settledP1x.flatMap(Double.init) ?? 0
        return String(format: "%.2f", fark * boyut - odenmis)
    }
}
