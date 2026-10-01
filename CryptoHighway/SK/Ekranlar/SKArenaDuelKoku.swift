//
//  SKArenaDuelKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · PVP kökü (I5-0 iskelet → I5-d ekran)
//
//  Terminal › Ranked rayının PVP çipi DÜNYA İÇİNDE açılır (`SKRayKoku`). Kök
//  yalnız ekranı koyar: düello `SKArenaDuelEkrani` (hazırlık · kuyruk · düello ·
//  sonuç); servis yoksa ekran dürüst OFFLINE satırını yazar.
//  Kabuk dışında itildiğinde başlığı kök yazar (I5-0 iskeletinin `itilen &&
//  !kabukIcinde → .pageTitle` kuralı; emsal `SKBtcFallKoku`).
//

import SwiftUI

struct SKArenaDuelKoku: View {
    static let dilAnahtari = "sk.cip.pvp"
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
            SKArenaDuelEkrani()
        }
        .skM3KokZemini()
    }
}
