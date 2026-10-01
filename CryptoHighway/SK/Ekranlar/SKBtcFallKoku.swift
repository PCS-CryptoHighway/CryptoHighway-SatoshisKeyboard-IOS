//
//  SKBtcFallKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL kökü (I5-0 → I5-e)
//
//  Pro rayının BTC FALL çipi (ve Classic'te GamesHub'ın MERGEFALL kartı)
//  buraya iter. I5-0'da boş kökün iskeletiydi; I5-e ekranı koydu:
//  `SKBtcFallEkrani` (SK/BtcFall). Kaydırma bağlamı kökte kalır
//  (`kaydirma_baglami_guard`); koşu canlıyken kaydırma kapalıdır — sürükleme
//  kutuya gider. Başlık iskeletin kuralıyla: itilen ekran kendi başlığını
//  yazar, dünya içinde yazmaz.
//

import SwiftUI

struct SKBtcFallKoku: View {
    static let dilAnahtari = "sk.cip.btc.fall"
    @Environment(\.skKabukIcinde) private var kabukIcinde
    @State private var oyun = SKBtcFallOyunu()

    var body: some View {
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t(Self.dilAnahtari))
        }
    }

    private var govde: some View {
        ScrollView {
            SKBtcFallEkrani(oyun: oyun)
        }
        .scrollDisabled(oyun.asama == .canli)
        .skM3KokZemini()
    }
}
