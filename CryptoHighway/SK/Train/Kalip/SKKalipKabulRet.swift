//
//  SKKalipKabulRet.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `kabul-ret` (P17)
//
//  I-P17a-0 iskeleti (ad çifti, S-P17-0 ile aynı saat); dosyanın sahibi I-P17a dilimi.
//  Dilim yalnız bu gövdeyi doldurur; kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipKabulRet: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .kabulRet
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
