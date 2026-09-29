//
//  SKManipulationKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · MANIPULATION kökü (I4-K → I4-B)
//
//  Kök: kaydırma bağlamı BURADA (`kaydirma_baglami_guard`), ekran
//  `SKManipulationEkrani` (gerçek oyuncu piyasası; OFFLINE / KAPALI / BOŞ
//  hâlleri ekranın kendi satırı). Ray çipi dünya içinde açıldığında
//  (`SKRayKoku` `.manipulation` satırı) kök bayrağı `skKabukIcinde` gelir ve
//  `SKPiyasaBaslik` başlığı çizmez — başlığı ray taşır (M3 birleşimi).
//

import SwiftUI

struct SKManipulationKoku: View {
    var body: some View {
        ScrollView {
            SKManipulationEkrani(itilen: true)
        }
        .skM3KokZemini()
        // piyasa emri: fiyat · adet (sayı klavyesi): "Tamam" + dışarı dokunuş (`SKSayiKlavyesi`).
        .skSayiKlavyesiKapanisi()
    }
}
