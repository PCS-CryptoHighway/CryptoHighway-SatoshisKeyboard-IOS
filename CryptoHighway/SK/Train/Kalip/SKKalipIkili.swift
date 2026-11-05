//
//  SKKalipIkili.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `ikili` (P10 «Correlation: moving together»)
//
//  I-P10a-0 iskeleti (ad çifti, plan P10 §3 Dalga 0); dosyanın sahibi I-P10a dilimi.
//  Dilim yalnız bu gövdeyi doldurur; kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipIkili: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .ikili
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
