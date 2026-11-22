//
//  ActivityKartAltSatiri.swift
//  CryptoHighway
//
//  #470 (TF 2017 son tarama 11, 402 pt TR AX1): Classic › Activity kartlarının alt satırı (durum çipi · Spacer ·
//  eylem kapsülü) tek `HStack`ti; AX1'de çip sıkışıp «AÇIK · HENÜZ D…» diye kesiliyordu (Piyasa Operasyonları).
//  Üç kart (Günlük Görev · Piyasa Operasyonları · LFA) aynı rolü taşır → TEK bileşen: `ViewThatFits` — ikisi doğal
//  eninde yan yana sığarsa tek satır; sığmazsa çip üstte, eylem altında sağa dayalı. Çip yazısı `skSatirSarar()`:
//  yığında da sığmazsa SÖZCÜK arasından alt satıra iner. Kesme yok, küçültme yok, sözcük bölünmez.
//  Nöbet: tools/numbers/x443_ax1_train_guard.py R17.
//

import SwiftUI

struct ActivityKartAltSatiri<Cip: View, Eylem: View>: View {
    @ViewBuilder let cip: () -> Cip
    @ViewBuilder let eylem: () -> Eylem

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: normalizeWidth(8)) {
                cip()
                Spacer(minLength: 0)
                eylem()
            }
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                cip()
                eylem()
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }
}
