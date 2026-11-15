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
            HStack(spacing: normalizeWidth(64)){
                // Eksen sayıları oyuncunun diliyle (EN `0.5` · TR `0,5`); sabit
                // TR literali EN'de de virgül basıyordu. Probabilities ile tek biçim.
                // Nöbet: `sunucu_tr_alani_guard` S3.
                Text(verbatim: SKSayi.sayi(-1.0, hane: 1, dil: AppLocale.paraDili))
                Text(verbatim: SKSayi.sayi(-0.5, hane: 1, dil: AppLocale.paraDili))
                Text(verbatim: "0    ")
                Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))
                Text(verbatim: SKSayi.sayi(1.0, hane: 1, dil: AppLocale.paraDili))
                   
            }
            // X276: sayılar GÖVDE ailesindedir (§0.3); etiket rolünün 2,2 pt aralığı «-1.0»ı iki satıra kırıyordu.
            .rdlYazi(.satirMetni)
            .skTekSatir()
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
