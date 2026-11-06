//
//  SKKalipSikisma.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `sikisma` (P15 «Forced exits feed the move»)
//
//  I-P15a-0 iskeleti (ad çifti, plan P15 §3 Dalga 0 · S-P15-0 ile aynı saat); dosyanın sahibi I-P15a dilimi.
//  Dilim yalnız bu gövdeyi doldurur; kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipSikisma: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .sikisma
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
