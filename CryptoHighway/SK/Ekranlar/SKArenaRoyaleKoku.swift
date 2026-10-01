//
//  SKArenaRoyaleKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · PVP ROYALE kökü (I5-0 iskelet → I5-d ekran)
//
//  Çekmecenin PVP ROYALE satırı. Kök yalnız ekranı koyar: royale
//  `SKArenaRoyaleEkrani` (lobi · canlı · sonuç · iptal); servis yoksa ekran
//  dürüst OFFLINE satırını yazar.
//  Kabuk dışında itildiğinde başlığı kök yazar (I5-0 iskeletinin `itilen &&
//  !kabukIcinde → .pageTitle` kuralı; emsal `SKBtcFallKoku`).
//

import SwiftUI

struct SKArenaRoyaleKoku: View {
    static let dilAnahtari = "sk.cekmece.pvp.royale"
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t(Self.dilAnahtari))
        }
    }

    private var govde: some View {
        ScrollView {
            SKArenaRoyaleEkrani()
        }
        .skM3KokZemini()
    }
}
