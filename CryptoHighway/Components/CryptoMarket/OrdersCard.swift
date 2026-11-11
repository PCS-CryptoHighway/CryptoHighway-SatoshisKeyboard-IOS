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
    var sideColor: Color = Color.rdlKazancCH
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
                    .foregroundStyle(Color.rdlMetin)

                // Authenticity — pill sideColor'ı yok sayıp hardcoded yeşil
                // basıyordu: Short order YEŞİL görünüyordu. PositionsCard D1
                // dürüstlüğü buraya geldi: renk = yön.
                Text("\(leverage)x \(side)")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(sideColor)
                    .padding(.vertical, normalizeHeight(4))
                    .padding(.horizontal, normalizeWidth(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(sideColor.opacity(0.1))
                    )

                // Apple 3.1.5(a) — simüle order işareti.
                Text(AppLocale.t("sk.rozet.oyunIci"))  // canlı dil: veri kaynağı rozeti IN-GAME (plan §0.3)
                    .font(.inter(normalize(9), weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(6))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlMetin.opacity(0.08))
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
                        "\(prettySymbol(coinName)) · \(leverage)x \(side.buyukHarf(.kod)) · LIMIT $\(formattedPrice(limitPrice, dil: AppLocale.paraDili)) · SIZE \(P1XSymbol.dolar(sizeUsd, dil: AppLocale.paraDili)) · RESTING · IN-GAME — CryptoHighway"
                    HapticManager.fire(.success)
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.18))) { etched = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                        var t = Transaction()
                        t.disablesAnimations = true
                        withTransaction(t) { etched = false }
                    }
                } label: {
                    if etched {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.rdlVurgu)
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
                        .foregroundStyle(Color.rdlSolukIkincil)

                    // teminat P1X → sanal $ (÷100, h.34; P1XSymbol.dolar).
                    Text(P1XSymbol.dolar(marginUsd, dil: AppLocale.paraDili))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    Text(AppLocale.t("terminal.limitPrice"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(limitPrice, dil: AppLocale.paraDili))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())

                    Text("Size")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.top, normalizeHeight(12))

                    // pozisyon büyüklüğü P1X → sanal $ (÷100, h.34; P1XSymbol.dolar).
                    Text(P1XSymbol.dolar(sizeUsd, dil: AppLocale.paraDili))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlSoluk)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                }
                .padding(.top, normalizeHeight(16))

                Spacer()

                // RESTING kimliği — bekleyen emir "post tutan kervan": boş sağ
                // kolon bekleme karakteri kazanır. Amber = geçici pencere anayasası
                // (pending order tam olarak budur). Statik.
                VStack(alignment: .trailing) {
                    Text(AppLocale.t("etiket.status"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)

                    Text(AppLocale.t("etiket.resting"))
                        .rdlYazi(.bolum)
                        .foregroundStyle(Color.brandAmber)

                    Text(AppLocale.t("trade.order.waitsForPrice"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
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
                            .foregroundStyle(Color.rdlMetin)
                            .padding(.vertical, normalizeHeight(6))
                            .padding(.horizontal, normalizeWidth(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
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
                        .foregroundStyle(Color.rdlVurgu)
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(Color.rdlVurgu.opacity(0.1))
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
                .foregroundStyle(Color.rdlKart /* K6 (M1-E · E-2): mürekkep zemin → kart rolü; Pro pikseli oynar (020E14 ≠ rdlKart), gerekçeli */)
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
