//
//  SKPnlYasi.swift
//  CryptoHighway · PnL değerinin yaş katmanı (X165 · KARAR 153 K3)
//
//  Pozisyon satırının PnL'i ve üst bar uPnL'i (Classic pozisyon kartı, Pro uPnL
//  şeridi + realize sayfası, Wallet CryptoMarket kartı + realize sayfası, başlık
//  uPnL parası) aynı roldür: değer fiyatın anından (`asOf`) > 5 sn eskiyse SOLUK
//  (0.6, OFFLINE emsali) ve altında «son görülen · N sn» (grafiğin X150 satırının
//  rolü, `SKYuzeyDurumu`; yeni söz yok). An yoksa katman HİÇ yoktur: sayı aynen.
//  Zaman okuması yalnız bu yaprakta (kök yaprak kuralı); takvim taze iken tek uyanış (eşik anı),
//  soluk iken saniyelik (yaş satırı saniye yazar), an yoksa hiç.
//

import SwiftUI

struct SKPnlYasiKatmani: ViewModifier {
    let an: TimeInterval?
    var hiza: HorizontalAlignment = .leading

    // Tek ağaç (an var/yok aynı yapı; `kabuk_kimlik` Y1): an yokken takvim boştur, hâl `.yasYok` → içerik aynen.
    func body(content: Content) -> some View {
        TimelineView(PnlYasTakvimi(an: an)) { ctx in
            let hal = PnlYas.hal(an: an, simdi: ctx.date.timeIntervalSince1970)
            VStack(alignment: hiza, spacing: 2) {
                content
                    .opacity(hal.solukMu ? PnlYas.solukGorunurluk : 1)
                if case .soluk(let saniye) = hal {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.sonGorulenKisa", saniye))
                        .transition(.opacity)
                }
            }
            .animation(RDLMotion.honest(RDLMotion.state), value: hal.solukMu)
        }
    }
}

/// Yaşın takvimi (`countdown_kadans` ruhu: kalan duruma bakar): uyanışlar `PnlYas.sonrakiUyanis`ten.
/// Düşük frekans kipinde (Always-On) en az `CountdownCadence.coarse` (Apple sözleşmesi, `CountdownSchedule` emsali).
struct PnlYasTakvimi: TimelineSchedule {
    let an: TimeInterval?

    func entries(from startDate: Date, mode: TimelineScheduleMode) -> AnyIterator<Date> {
        let an = self.an
        var siradaki: Date? = startDate
        return AnyIterator {
            guard let simdi = siradaki else { return nil }
            var sonraki = PnlYas.sonrakiUyanis(an: an, simdi: simdi.timeIntervalSince1970)
            if let s = sonraki, case .lowFrequency = mode {
                sonraki = max(s, simdi.timeIntervalSince1970 + CountdownCadence.coarse)
            }
            siradaki = sonraki.map { Date(timeIntervalSince1970: $0) }
            return simdi
        }
    }
}

extension View {
    /// X165 K3: PnL değerinin yaşı. `an` = fiyatın anı (sn); `nil` → değişiklik yok.
    func skPnlYasi(an: TimeInterval?, hiza: HorizontalAlignment = .leading) -> some View {
        modifier(SKPnlYasiKatmani(an: an, hiza: hiza))
    }
}
