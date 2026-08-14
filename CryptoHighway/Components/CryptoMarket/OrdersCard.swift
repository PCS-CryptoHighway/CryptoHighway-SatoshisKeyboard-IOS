//
//  OrdersCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 29.10.2025.
//

import SwiftUI

struct OrdersCard: View {
    var coinName: String = "PEPEUSDT"
    var leverage: Int = 100
    var side: String = "Long" // Plan §60 — Apple-safe terminology
    var sideColor: Color = .colorPrimary1
    var sizeUsd: String = "10000"
    var marginUsd: String = "100"
    var limitPrice: String = "90000"
    var tpSl: () -> Void = {}
    var cancelOrder: () -> Void = {}
    /// ENGRAVE tek-atış ikon morph state'i (repeatForever YOK; snap-back Transaction'lı).
    @State private var etched = false

    var body: some View {
        VStack(spacing: 0) {

            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Text("\(prettySymbol(coinName))")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.colorTextDark)

                // Authenticity — pill sideColor'ı yok sayıp hardcoded yeşil
                // basıyordu: Short order YEŞİL görünüyordu. PositionsCard D1
                // dürüstlüğü buraya geldi: renk = yön.
                Text("\(leverage)x \(side)")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(sideColor)
                    .padding(.vertical, normalizeHeight(3.5))
                    .padding(.horizontal, normalizeWidth(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(sideColor.opacity(0.1))
                    )

                // Apple 3.1.5(a) — simüle order işareti.
                Text("SIM")
                    .font(.inter(normalize(9), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.vertical, normalizeHeight(3))
                    .padding(.horizontal, normalizeWidth(6))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorTextDark.opacity(0.08))
                    )

                Spacer()

                // İŞLEV — ölü export tuşu → ENGRAVE: bekleyen SIMULATED emir sicili
                // panoya kazınır; tek-atış checkmark morph, Transaction snap-back.
                Button {
                    hapticFeedback()
                    UIPasteboard.general.string =
                        // PARA İŞARETİ (P1XSymbol.swift) — LIMIT bir kripto
                        // KOTASYONU (dolar), SIZE ise P1X. Panoya giden metin
                        // birleştirici karakter taşımaz: birimin adı yazılır.
                        "\(prettySymbol(coinName)) · \(leverage)x \(side.uppercased()) · LIMIT $\(formattedPrice(limitPrice)) · SIZE \(P1XSymbol.plain(formattedPrice(sizeUsd))) · RESTING · SIMULATED — CryptoHighway"
                    HapticManager.fire(.success)
                    withAnimation(.easeInOut(duration: 0.18)) { etched = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        var t = Transaction()
                        t.disablesAnimations = true
                        withTransaction(t) { etched = false }
                    }
                } label: {
                    if etched {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.brand)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    } else {
                        Image("export")
                            .resizable()
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }
                }

            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Value")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    // PARA İŞARETİ (P1XSymbol.swift) — teminat P1X'tir.
                    Text(P1XSymbol.mark(formattedPrice(marginUsd)))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .p1xVoice(P1XSymbol.mark(formattedPrice(marginUsd)))

                    Text("Limit Price")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(limitPrice))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .contentTransition(.numericText())

                    Text("Size")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(12))

                    // PARA İŞARETİ (P1XSymbol.swift) — pozisyon büyüklüğü P1X'tir.
                    Text(P1XSymbol.mark(formattedPrice(sizeUsd)))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .p1xVoice(P1XSymbol.mark(formattedPrice(sizeUsd)))

                }
                .padding(.top, normalizeHeight(16))

                Spacer()

                // RESTING kimliği — bekleyen emir "post tutan kervan": boş sağ
                // kolon bekleme karakteri kazanır. Amber = geçici pencere anayasası
                // (pending order tam olarak budur). Statik.
                VStack(alignment: .trailing) {
                    Text("Status")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                    Text("RESTING")
                        .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                        .tracking(1)
                        .foregroundStyle(Color.brandAmber)

                    Text(AppLocale.t("trade.order.waitsForPrice"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(2))
                }
                .padding(.top, normalizeHeight(16))

            }

            HStack {
                Spacer()
                
                // KAPI KAPANDI, ODA DEĞİL (2026-08-12).
                //
                // Bu buton bir EYLEM vaat ediyor ama açtığı form baştan sona
                // kapalı: `TpSlSheet` içinde Take Profit alanı, Stop Loss
                // alanı ve Save'in ÜÇÜ de `.disabled(true)` — dosyanın kendi
                // başlığı da bunu yazıyor ("GEÇİCİ OLARAK KAPALI", çünkü
                // backend `editOrder` gövdeyi okumuyor ve `Deployment`ta TP/SL
                // kolonu yok). Yani basılabilir bir giriş, kullanılamaz bir
                // hedefe götürüyordu (Apple 4.2 / 2.1).
                //
                // Sheet, servis ve `tpSl()` bağlantısı YERİNDE kalır
                // ([[feedback-transform-dont-delete]]); backend kolonu +
                // `editOrder` gövdesi yazıldığı gün bayrak `true` olur.
                if FeatureGate.orderTpSlEnabled {
                    Button {
                        hapticFeedback()
                        tpSl()
                    } label: {
                        Text(AppLocale.t("pro.position.addTpsl"))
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
                }

                Button {
                    hapticFeedback()
                    cancelOrder()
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
                // Bekleme rimi — living-edge ailesine katılım: statik amber
                // hairline (shadow yok, heat yok, repeatForever YOK).
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(Color.brandAmber.opacity(0.14), lineWidth: normalize(0.8))
                )
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    OrdersCard()
}

/*
 
*/
