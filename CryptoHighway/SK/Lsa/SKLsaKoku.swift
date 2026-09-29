//
//  SKLsaKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LSA kökü (I5-0 iskelet → I5-b ekran)
//
//  Terminal › Ranked rayının LSA çipi DÜNYA İÇİNDE açılır (`SKRayKoku`; üst
//  çubuk + pil + ray yerinde). Kök yalnız ekranı koyar: odak seansı
//  `SKLsaEkrani` (hazırlık · seans · sonuç); servis yoksa aynı kart dürüst
//  OFFLINE satırını yazar (I5-0 iskeletinin dizesi).
//

import SwiftUI

struct SKLsaKoku: View {
    var body: some View {
        ScrollView {
            SKLsaEkrani()
        }
        .skM3KokZemini()
    }
}
