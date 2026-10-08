//
//  SKKalipTasfiye.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `tasfiye` (P08)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3g dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipTasfiye: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .tasfiye
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
