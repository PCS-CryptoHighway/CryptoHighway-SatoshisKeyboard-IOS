//
//  WalletCoin.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct WalletCoin: View {
    var coinName: String
    var coinValue: String
    var color: Color? = nil
    var body: some View {
        // 🔴 PLAKA İÇERİKLE BÜYÜR — SABİT DEĞİL (2026-09-14, `primer` karesi).
        //
        // Eskiden zemin `Rectangle().frame(width: 40, height: 30)` idi ve
        // sayı ZStack'in İÇİNDE, plakanın DIŞINA taşıyordu:
        //   · "1,046,368"             ≈ 45pt → plakayı 5pt aşıyor
        //   · "4,067,990,958,340,273" ≈ 95pt → plakayı 55pt aşıyor
        // Karede (`karne/probe/primer.png`) iki sayı BİRBİRİNE DEĞİYORDU ve
        // sağdaki ekrandan TAŞIYORDU. `minimumScaleFactor(0.5)` bunu
        // kurtarmıyor: ölçekleme ancak metne bir GENİŞLİK SINIRI verilirse
        // çalışır — burada sınır yoktu, metin serbestçe büyüyordu.
        //
        // ⚠ HÜKÜM 21.144 İLE AYNI YASA, BAŞKA YÜZEY: para hanesi asla
        //   kırpılmaz. O tur `HeaderView`de kapanmıştı; bu şerit AYRI bir
        //   bileşendir ve KENDİ yolundan aynı kusura düşmüştü.
        //   (Strip 4 ekranda yaşıyor: Profile · Market · Home · MineRift.)
        VStack(spacing: 0) {
            Text(coinName)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            Text(coinValue)
                .font(.inter(normalize(10), weight: .medium))
                // 🔴 FACT-BALANCE SIĞDIRMASI (2026-08-21) — bkz. HeaderCoin.
                // Bakiye TAM gösterilir; sığmazsa KISALMAZ, ÖLÇEKLENİR.
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .foregroundStyle(color ?? .colorTextMutedDark2)
        }
        .padding(.horizontal, normalizeWidth(6))
        .frame(minWidth: normalizeWidth(40), minHeight: normalizeHeight(30))
        .background(Color.colorSurfaceDark)
    }
}

