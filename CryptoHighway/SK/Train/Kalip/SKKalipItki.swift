//
//  SKKalipItki.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `itki` (P16 «Impulse: four paths»)
//
//  I-P16a-0 iskeleti (ad çifti, plan P16 §3 Dalga 0 · S-P16-0 ile aynı saat); dosyanın sahibi I-P16a dilimi.
//  Dilim yalnız bu gövdeyi doldurur; kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipItki: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .itki
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
