//
//  SKKalipTpSlTur.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `tp-sl-tur` (P01 · P05)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3a dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipTpSlTur: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .tpSlTur
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
