//
//  SKKalipRejim.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `rejim` (P09 «Trend or Range»)
//
//  I-P09a-0 iskeleti (ad çifti, plan P09 §3 Dalga 0); dosyanın sahibi I-P09a dilimi.
//  Dilim yalnız bu gövdeyi doldurur; kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipRejim: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .rejim
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
