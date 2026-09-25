//
//  TimeSelect.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct TimeSelect: View {
    @Binding var selectedTime: String
    /// 2026-05-03 — User direktifi: 5 sekmeli set.
    ///   Time(1s) — Redis tick history (son 10 dk, her 30s tick)
    ///   1m       — Redis tick history (son 2 saat, her 30s tick)
    ///   1D       — CoinGecko 1 day
    ///   1w (7D)  — CoinGecko 7 day
    ///   All      — CoinGecko max
    /// Display label "7D" → "1w" TimeButtons.displayLabel'da map'lenir.
    /// ⚠ BU BEŞLİ ÖLÇÜLDÜ VE DOĞRUYDU — beşi de sunucunun bildiği aralık.
    ///   (Terminal/Pro yolu bu yüzden kusursuzdu; kusur yalnız Piyasa
    ///   ekranındaydı. Ölçüm beni "dört saat yalan söylüyor" diye YANLIŞ bir
    ///   iddiadan döndürdü.) Yine de elle yazılı bırakılmadı: tek kaynak
    ///   `MarketIntervals`, yoksa sunucu kümesi değişince liste bayatlar.
    ///   Reader'ın 2026-05-03 direktifi olan BEŞ SEKMELİ set korunuyor.
    @State private var selectedIntervals: Set<String> =
        Set(MarketIntervals.bilinen.filter { ["1s", "1m", "1D", "7D", "ALL"].contains($0) })
    var body: some View {
        HStack {
            TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime)
            Spacer()
            // KAYNAK İZİ — beş aralık ve "1s"in gerçek dilimi (30 sn) · sunucunun
            // tick aralıkları · uzun aralıklarda 365 günlük CoinGecko sınırı.
            // Üçü aralık satırının sağında; düğmeler ~121 pt, kodlar ~196 pt,
            // kartın içi ~345 pt (karede ölçüldü).
            SKIzKodu("MAG4JXT2")
            SKIzKodu("FK24X5TE")
            SKIzKodu("MADCXY2M")
        }
    }
}
