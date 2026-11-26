//
//  PositionCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 30.09.2025.
//

import SwiftUI

struct TruePositionRow: Identifiable {
    let id = UUID()
    let percentage: String
    let label: String
}

struct TruePositionCard: View {
    var positionName: String
    var imageName: String
    var rows: [TruePositionRow]
    var description: String
    var isExecuteBlocked: Bool = false
    var executeCount: Int = 0
    var applySignal: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: normalizeWidth(16)) {
                Text(AppLocale.t("signal.truePosition"))
                    .rdlYazi(.kartBasligi)
                    .foregroundStyle(Color.rdlMetin)

                Spacer()
                
                Button {
                    if !isExecuteBlocked {
                        SFXManager.shared.playEnhanced(.action, haptic: .medium)
                        applySignal()
                    }
                } label: {
                    HStack(spacing: normalizeWidth(6)) {
                        if isExecuteBlocked {
                            Image(systemName: "lock.fill")
                                .resizable()
                                .frame(
                                    width: normalizeWidth(12),
                                    height: normalizeWidth(14)
                                )
                                .foregroundStyle(Color.rdlVurguUstuMetin.opacity(0.5))
                        }
                        // #473: düğme sözü uygulama dilinden (AppLocale), cihaz dilinden değil — TR «Uygula» (tablo `"Execute"`; KARAR 58 b, Onay 285 d).
                        Text(AppLocale.t("Execute"))
                            .rdlYazi(.dugme)
                            .foregroundStyle(isExecuteBlocked ? Color.rdlVurguUstuMetin.opacity(0.5) : Color.rdlVurguUstuMetin)
                        if !isExecuteBlocked {
                            // X127-1: ▶ varlığı #000000 PDF — yazıyla aynı rol; şablon olarak `rdlVurguUstuMetin` (Pro'da aynı siyah).
                            Image("Play")
                                .renderingMode(.template)
                                .resizable()
                                .foregroundStyle(Color.rdlVurguUstuMetin)
                                .frame(
                                    width: normalizeWidth(16),
                                    height: normalizeWidth(16)
                                )
                        }
                    }
                    .padding(.vertical, normalizeHeight(12))
                    .padding(.horizontal, normalizeWidth(12))
                    .background {
                        RoundedRectangle(cornerRadius: normalize(100))
                            // X127-1: zemin yazının çifti — `rdlVurgu` (Pro/Default'ta `.brand` ile aynı #2DD4A8).
                            .foregroundStyle(isExecuteBlocked ? Color.rdlVurgu.opacity(0.4) : Color.rdlVurgu)
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                if executeCount > 0 {
                    Text(verbatim: SKSayi.sayi(Double(executeCount), hane: 0, dil: AppLocale.paraDili))
                        .rdlYazi(.rozet)
                        .skSatirSarar(dogalEn: true)
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                        .contentTransition(.numericText())
                }
            }
            
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.1))
                .padding(.vertical, normalizeHeight(12))

            // Satırlar (BTC, ETH, CASH vs.)
            Grid(alignment: .leading, horizontalSpacing: normalizeWidth(16), verticalSpacing: normalizeHeight(12)) {
                ForEach(rows) { row in
                    GridRow {
                        Text(row.percentage)
                            .rdlYazi(.satirMetni).bold()
                            .foregroundStyle(Color.rdlMetin)

                        Text(row.label)
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlVurgu)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.1))
                .padding(.vertical, normalizeHeight(12))
            
            HStack {
                Image("checkGreen")
                    .resizable()
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                Text(description)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                Spacer()
            }
        }
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color.rdlKart)
        )
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()

        TruePositionCard(
            positionName: "Bull",
            imageName: "Check",
            rows: [
                TruePositionRow(percentage: "%22", label: "Spot $BTC"),
                TruePositionRow(percentage: "%18", label: "Spot $ETH"),
                // Üretimdeki etiketle hizalı — '$' kaldırıldı (P1XSymbol.swift).
                TruePositionRow(percentage: "%60", label: "CASH")
            ],
            description: "Streak Description"
        )
    }
}
