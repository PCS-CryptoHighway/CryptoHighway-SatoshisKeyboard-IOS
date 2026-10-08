//
//  SKKalipSinyal.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `sinyal-seferi` (P02)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3b dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipSinyal: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .sinyalSeferi
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
