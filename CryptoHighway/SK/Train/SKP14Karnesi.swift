//
//  SKP14Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P14 «Valuation pace» karnesi (kare 4–5) — İSKELET (I-P14b-0)
//
//  Sunucunun karnesi (`SeferDto.karne`, `P14KarnesiSemasi`, S-P14-2b) `SKTrainP14KarnesiDTO`ya çözülür (sözleşme probu
//  `sk_p14_gosterge_guard` G12, Server'ın gerçek `p14Karnesi` çıktısına karşı). ÇİZİM YOK: kare 4'ün satır sözleri (CHEAP STEPS ·
//  VOID STEPS · TWO PLANS · …) Server'da değil — S-P14-2d (Onay 233) gelince I-P14b (548) bu yüzeyi çizer; o dek boş (uydurma
//  söz yok). Bu yüzden `SKKalipKarnesi.varMi` P14'ü saymaz (boş bölüm için ayırıcı çizilmez). Hesap yok (T1): her sayı karneden.
//

import SwiftUI

struct SKP14Karnesi: View {
    let karne: [String: SKHamJSON]

    /// Karnenin P14 DTO'su; P14 değilse ya da çözülemezse `nil` (eski Server · başka kip).
    static func cozumle(_ karne: [String: SKHamJSON]) -> SKTrainP14KarnesiDTO? { SKTrainP14KarnesiDTO(.nesne(karne)) }

    var body: some View {
        // I-P14b: kare 4 tablosu (`SKIkiPlanTablosu`, `SKP14Plan.tabloBasliklari`) + UCUZ/VOID ADIM + cümle — S-P14-2d sözleriyle.
        EmptyView()
    }
}
