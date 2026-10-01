//
//  SKArenaRoyaleKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · PVP ROYALE kökü (I5-0 iskelet → I5-d ekran)
//
//  Çekmecenin PVP ROYALE satırı. Kök yalnız ekranı koyar: royale
//  `SKArenaRoyaleEkrani` (lobi · canlı · sonuç · iptal); servis yoksa ekran
//  dürüst OFFLINE satırını yazar.
//

import SwiftUI

struct SKArenaRoyaleKoku: View {
    var body: some View {
        ScrollView {
            SKArenaRoyaleEkrani()
        }
        .skM3KokZemini()
    }
}
