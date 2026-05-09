//
//  PositionsCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI
import Kingfisher

struct PositionsCard: View {
    var coinName: String = "BTCUSDT"
    var leverage: Int = 1
    var side: String = "Long"
    var sideColor: Color = .colorPrimary1
    /// 2026-05-03 — User direktifi: pozisyon kartında "Long/Short" yerine
    /// kullanıcının equipped en yüksek tier'lı CryptoMarket item adı
    /// gösterilir ("Ancient +9000 Keyboard" / "Primal Ancient Keyboard").
    /// Equipped item yoksa nil → fallback `side`.
    var keyboardLabel: String? = nil
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "999.16"
    var entryPrice: String = "114300.01"
    var liquidationPrice: String = "118000"
    var isButtonVisible: Bool = true
    var isActioned: Bool = false
    var tpSl: () -> Void = {}
    var closePosition: () -> Void = {}

    // Maximinimalist real-time PnL tick — her değişimde hairline yanıp söner.
    // Yön bilgisi taşır: artarsa cyan, azalırsa red. Tek 1pt çizgi, glow yok.
    @State private var pnlFlashOpacity: Double = 0
    @State private var pnlFlashColor: Color = .clear
    @State private var lastPnlUsd: String = ""

    // Maximinimalist open success — kart ilk göründüğünde border tek seferlik
    // 0pt → 2pt → 0pt nefesi alır + medGlow 0.4s fade. List reload'larda
    // tekrar tetiklenir (hasPlayedPulse flag yok); her görünme "kart yaşıyor"
    // hissini verir. Repeat-forever yok, tek seferlik nefes.
    @State private var openPulseStrokeWidth: CGFloat = 0
    @State private var openPulseGlow: Double = 0

    private var isLoss: Bool {
        pnlUsd.hasPrefix("-")
    }

    private var pnlValueText: String {
        return "$\(formatToShortNumber(pnlUsd))"
    }

    private var pnlPercentText: String {
        let percent = pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)
        return String(format: "%.2f%%", percent)
    }

    private var pnlPercentColor: Color {
        isLoss ? .colorError : .colorPrimary1
    }


    var body: some View {
        VStack(spacing: 0) {

            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Text("\(prettySymbol(coinName))")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.colorTextDark)

                Text(keyboardLabel ?? "\(leverage)x \(side)")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorPrimary1)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, normalizeHeight(3.5))
                    .padding(.horizontal, normalizeWidth(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorPrimary1.opacity(0.1))
                    )

                Spacer()

                Button {
                    hapticFeedback()
                } label: {
                    Image("export")
                        .resizable()
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                }

            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Value")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Text("$\(formattedPrice(marginUsd))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)

                    Text("Entry / Mark Price")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(entryPrice))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)

                    Text("Size")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(sizeUsd))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                }
                .padding(.top, normalizeHeight(16))

                Spacer()

                VStack(alignment: .trailing) {
                    Text("PnL")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    HStack {
                        Text("\(pnlValueText)")
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(pnlPercentColor)
                            .contentTransition(.numericText())

                        Text("\(pnlPercentText)")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(pnlPercentColor)
                            .contentTransition(.numericText())
                            .padding(.vertical, normalizeHeight(1.5))
                            .padding(.horizontal, normalizeWidth(4))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(6))
                                    .foregroundStyle(
                                        pnlPercentColor.opacity(0.1)
                                    )
                            )
                    }
                    .overlay(alignment: .bottom) {
                        // Maximinimalist real-time tick: 1pt hairline, value
                        // değiştiğinde quickFade ile yanıp söner. Yön bilgisi
                        // rengiyle taşınır (cyan = artış, red = düşüş).
                        Rectangle()
                            .fill(pnlFlashColor)
                            .frame(height: 1)
                            .opacity(pnlFlashOpacity)
                            .offset(y: 2)
                    }

                    Text("Liq. Price")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("\(formattedPrice(liquidationPrice))")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color(hex: "FF8900"))
                        .contentTransition(.numericText())

                    Text("")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
            }

            HStack {
                Spacer()
                
                Button {
                    hapticFeedback()
                    tpSl()
                } label: {
                    Text("Add TPSL")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.colorTextDark.opacity(0.1))
                        )
                }
                .buttonStyle(LFAPressStyle())

                Button {
                    hapticFeedback()
                    closePosition()
                } label: {
                    Text("Close")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.brand)
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.brand.opacity(0.1))
                        )
                }
                .buttonStyle(LFAPressStyle())
            }
            .padding(.top, normalizeHeight(16))
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .foregroundStyle(Color(hex: "020E14"))
                .overlay(
                    // Maximinimalist open pulse border — yeni mount'ta cyan
                    // strokeBorder 0 → 2pt → 0 spring nefes alır, sonra
                    // sessizleşir. Repeat yok.
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(
                            Color(hex: "2DD4A8"),
                            lineWidth: openPulseStrokeWidth
                        )
                )
                .shadow(
                    color: Color(hex: "2DD4A8").opacity(openPulseGlow),
                    radius: 12
                )
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .onAppear {
            // Maximinimalist open pulse — popSpring ile 2pt zirvesine, sonra
            // medExit ile geri 0'a. Aynı anda medGlow shadow fade.
            lastPnlUsd = pnlUsd
            withAnimation(Anim.popSpring) {
                openPulseStrokeWidth = 2
                openPulseGlow = 0.5
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(Anim.medExit) {
                    openPulseStrokeWidth = 0
                    openPulseGlow = 0
                }
            }
        }
        .onChange(of: pnlUsd) { _, newValue in
            // Maximinimalist real-time PnL tick. İlk render'da (lastPnlUsd
            // boş) tetiklenmez — sadece gerçek ardışık değişimlerde flash.
            guard !lastPnlUsd.isEmpty, lastPnlUsd != newValue else {
                lastPnlUsd = newValue
                return
            }
            let isIncrease = directionIsIncrease(prev: lastPnlUsd, next: newValue)
            pnlFlashColor = isIncrease ? Color(hex: "2DD4A8") : .colorError
            withAnimation(Anim.quickFade) { pnlFlashOpacity = 0.45 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
                withAnimation(Anim.quickFade) { pnlFlashOpacity = 0 }
            }
            lastPnlUsd = newValue
        }
    }

    /// Decimal-comparison ile yön belirleme — string parse fail olursa false
    /// döner (red flash güvenli default).
    private func directionIsIncrease(prev: String, next: String) -> Bool {
        let prevNum = Double(prev.replacingOccurrences(of: ",", with: ".")) ?? 0
        let nextNum = Double(next.replacingOccurrences(of: ",", with: ".")) ?? 0
        return nextNum > prevNum
    }

}

#Preview {
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()

        PositionsCard(isButtonVisible: true)
    }
}
