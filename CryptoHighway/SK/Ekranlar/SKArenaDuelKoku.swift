//
//  SKArenaDuelKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · PVP kökü (I5-0 iskelet → I5-d ekran)
//
//  Terminal › Ranked rayının PVP çipi DÜNYA İÇİNDE açılır (`SKRayKoku`). Kök
//  yalnız ekranı koyar: düello `SKArenaDuelEkrani` (hazırlık · kuyruk · düello ·
//  sonuç); servis yoksa ekran dürüst OFFLINE satırını yazar.
//

import SwiftUI

struct SKArenaDuelKoku: View {
    var body: some View {
        ScrollView {
            SKArenaDuelEkrani()
        }
        .skM3KokZemini()
    }
}
