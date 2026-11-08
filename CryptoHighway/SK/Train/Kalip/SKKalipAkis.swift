//
//  SKKalipAkis.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `akis` (P18)
//
//  I-P18a-0 iskeleti (ad çifti, S-P18-0 ile aynı saat); dosyanın sahibi I-P18a dilimi.
//  Dilim yalnız bu gövdeyi doldurur; kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipAkis: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .akis
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
