//
//  SKKalipBolge.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `bolge` (P04)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3d dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipBolge: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .bolge
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
