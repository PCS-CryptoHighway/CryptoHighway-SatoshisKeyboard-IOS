//
//  SKKalipCagri.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `cagri` (P03)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3c dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipCagri: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .cagri
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
