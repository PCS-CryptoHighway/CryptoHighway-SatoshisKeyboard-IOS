//
//  SKTokenLaunchKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · TOKEN LAUNCH kökü (I4-K → I4-B)
//
//  Çekmece satırı → itilen ekran (orkestra KARARI 09-28). Kaydırma bağlamı
//  BURADA; ekran `SKTokenLaunchEkrani` (gerçek lansmanlar; OFFLINE / KAPALI
//  / BOŞ hâlleri ekranın kendi satırı).
//

import SwiftUI

struct SKTokenLaunchKoku: View {
    var body: some View {
        ScrollView {
            SKTokenLaunchEkrani(itilen: true)
        }
        .skM3KokZemini()
        // lansman formu girdileri: "Tamam" + dışarı dokunuş (`SKSayiKlavyesi`).
        .skSayiKlavyesiKapanisi()
    }
}
