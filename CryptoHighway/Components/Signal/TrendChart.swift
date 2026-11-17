//
//  TrendChart.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct TrendChart: View {
    /// `nil` = veri yok (X251): dolgu çizilmez, 0 değeri uydurulmaz.
    var trendValue: Double? = 0.5
    /// `signalArrow.svg` çentik aralığı (pt; görsel 323 pt, normalize edilmez). Nöbet: `x384_signal_rol_guard` E.
    static let eksenAdimi: CGFloat = 80
    var body: some View {
        ZStack(alignment: .center) {
            Image("signalArrow")
            if let trendValue {
                CenterZeroBar(
                    width: normalizeWidth(321),
                    height: normalizeHeight(3),
                    amount: abs(trendValue),
                    direction: trendValue >= 0 ? .right : .left
                )
            }
            // X384 · eksen sayıları iki boydaydı (V3 Parça S Y1): `skTekSatir` kaba
            // verilince HER Text kendi `minimumScaleFactor`ıyla küçülüyordu; 64 pt
            // aralıklı satır (≈ 400 pt) karta sığmayınca HStack eksi işaretli iki
            // sayıyı ve dolgulu «0    »ı ayrı ayrı sıkıştırdı, «0,5 · 1,0» tam boyda
            // kaldı. Şimdi her sayı okun KENDİ çentiğinin altında (`signalArrow.svg`
            // çentikleri x = 81 · 161 · 241, uçlar 1 · 322 → adım 80 pt, görsel
            // normalize edilmez) ve hepsi rolün tam boyunda — aynı rolün onaylı
            // ekseni `Probabilities.swift` dikey ölçeği gibi (satirMetni, ölçeksiz).
            // `offset` yerleşimi değiştirmez: satır kartı genişletmez, sıkıştırılmaz.
            ZStack {
                // Eksen sayıları oyuncunun diliyle (EN `0.5` · TR `0,5`); sabit
                // TR literali EN'de de virgül basıyordu. Probabilities ile tek biçim.
                // Nöbet: `sunucu_tr_alani_guard` S3.
                Text(verbatim: SKSayi.sayi(-1.0, hane: 1, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: -2 * Self.eksenAdimi)
                Text(verbatim: SKSayi.sayi(-0.5, hane: 1, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: -1 * Self.eksenAdimi)
                Text(verbatim: "0")
                    .fixedSize()
                Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: 1 * Self.eksenAdimi)
                Text(verbatim: SKSayi.sayi(1.0, hane: 1, dil: AppLocale.paraDili))
                    .fixedSize().offset(x: 2 * Self.eksenAdimi)
            }
            // X276: sayılar GÖVDE ailesindedir (§0.3); etiket rolünün 2,2 pt aralığı «-1.0»ı iki satıra kırıyordu.
            // X384: tek satır `fixedSize` ile; kendi başına küçülen sayı yok.
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetin.opacity(0.6))
            .padding(.top, normalizeHeight(40))
        }
    }
}

#Preview {
    ZStack{
        Color.rdlDerinlik.ignoresSafeArea()
        TrendChart()
    }
    
}
