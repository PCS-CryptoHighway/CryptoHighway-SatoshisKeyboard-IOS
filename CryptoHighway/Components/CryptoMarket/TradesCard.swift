//
//  TradesCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import SwiftUI
import Kingfisher

struct TradesCard: View {
    var coinName: String = "SOL"
    var leverage: Int = 1
    var side: String = "LONG" // Plan §57 PASS 2 — Apple-safe terminology
    var sideColor: Color = Color.rdlKazancCH
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "999.16"
    // Authenticity D1 (yasa 1) — sahte '1234' placeholder kaldırıldı; boş = satır gizli.
    var liquidationPrice: String = ""
    var entryPrice: String = "114300.01"
    /// KAPANIŞ = DOLUM (KARAR 162): çağıran `Position.kapanisFiyati` geçer (dolum, yoksa `closePrice`);
    /// mark tiki bu kartın hiçbir satırına girmez — giriş de dolumdur, satır tek tür sayı taşır.
    var closePrice: String = "118000"
    var closeReason: String = "MANUAL"
    var closedAt: String = "2025-11-04T10:18:09.509Z"
    var isActioned: Bool = false
    /// TP/SL ile kapanmış satırda oyuncunun KOYDUĞU seviye (ham sunucu metni).
    /// Dolum sapmasını yazabilmek için; yoksa satır hiç render edilmez.
    var triggerLevel: String? = nil

    private var isLoss: Bool {
        pnlUsd.hasPrefix("-")
    }

    /// SAYI POLİTİKASI §7b.2 FACT-3 — kapanmış trade'in PnL'i bitmiş bir OLGUDUR
    /// ve bir karar sayısıdır: asla kısaltılmaz. `PositionsCard` ile aynı bug'ın
    /// tarih kartındaki kopyasıydı (`$12,340.50` → `$12.3K` + ham Double sızıntısı).
    /// Aynı string ENGRAVE panosuna gider (FACT-7 → dışa aktarılan kayıt tam).
    /// PnL P1X cinsindendir → sanal $ (÷100, h.34; P1XSymbol.dolar). Eski not:
    /// değildir: "$" P1X'in kendi işaretiyle değişti. Sayı aynen TrueScale.
    private var pnlValueText: String {
        return P1XSymbol.dolar(pnlUsd, dil: AppLocale.paraDili)
    }

    /// ENGRAVE (pano) sürümü — dışa aktarılan metinde birleştirici karakter
    /// yok, birimin adı var. FACT-7 sayısı aynı kalır.
    private var pnlValuePlain: String {
        return P1XSymbol.dolar(pnlUsd, dil: AppLocale.paraDili)
    }

    private var pnlPercentText: String {
        let percent = pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)
        // K6 (I-K6-9): işaretli, dilli — EN `+1.20%` · TR `+%1,20` (SKSayi).
        return SKSayi.yuzde(percent, dil: AppLocale.paraDili)
    }

    /// X364 — `PositionsCard` ile aynı kural (tek kapı `skYonRengi`): kapanmış işlemin «$0,00» tutarı nötr, yüzde
    /// kendi iki haneli değerinin yönünden (KARAR 160 c).
    private var pnlValueColor: Color {
        skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)
    }

    private var pnlPercentColor: Color {
        skYonRengi(SKSanalDolar.yuzdeYonu(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)), kar: Color.brandGreen, zarar: Color.brandRed)
    }

    /// 2026-05-11 — History card closeReason badge. Backend
    /// ActiveMissionCloseReason enum'undan: USER / LIQUIDATION / TPSL.
    /// Sahte tier üretmek yerine dürüst kapanma sebebi gösterimi.
    ///
    /// DÜZELTME: backend enum'u `TAKE_PROFIT` / `STOP_LOSS` üretir; `"TPSL"`
    /// bu backend'de ASLA üretilmez. Eşleşme hiç tutmadığı için TP/SL ile
    /// kapanan her trade rozetsiz kalıyordu. Legacy `"TPSL"` dalı tolerans
    /// olarak korunur (eski satırlar).
    private var closeReasonBadge: (text: String, color: Color)? {
        switch closeReason {
        case "LIQUIDATION":
            return ("Liquidated", Color.brandRed)
        case "TAKE_PROFIT":
            return ("TP", .brandAmber)
        case "STOP_LOSS":
            return ("SL", .brandAmber)
        case "TPSL":
            return (isLoss ? "SL" : "TP", .brandAmber)
        case "USER", "MANUAL":
            return nil  // Manual close — badge gereksiz noise
        default:
            return nil
        }
    }

    /// DOLUM DÜRÜSTLÜĞÜ — tetik seviyesi ile GERÇEKLEŞEN dolum arasındaki
    /// sapma. Seviye bir eşiktir: boşluklu bir tick'te dolum seviyenin
    /// ötesinde olur (lehe de olabilir, aleyhe de). Sapmayı İSTEYEREK
    /// gösteriyoruz; slippage'ı gizleyen bir simülasyon gerçek piyasaya yanlış
    /// hazırlar. %0,1'in altındaki fark gürültüdür, basılmaz.
    /// KARAR 162: «Filled at» sayısı DOLUMDUR (`closePrice` parametresi = `kapanisFiyati`), tik değil.
    private var fillDeviationLine: String? {
        guard closeReason == "TAKE_PROFIT" || closeReason == "STOP_LOSS" || closeReason == "TPSL"
        else { return nil }
        guard !closePrice.isEmpty,
              let level = triggerLevel, !level.isEmpty,
              let fillValue = Double(closePrice),
              let levelValue = Double(level),
              levelValue != 0
        else { return nil }
        let deviation = abs(fillValue - levelValue) / abs(levelValue) * 100
        guard deviation >= 0.1 else { return nil }
        return String(format: AppLocale.t("market.filledAt"), formattedPrice(closePrice, dil: AppLocale.paraDili), formattedPrice(level, dil: AppLocale.paraDili))
    }

    // Living record — kapanan trade kimliğinin mührünü taşır. Kâr = kuşandığın
    // doktrinin rengi, zarar = kırmızı; heat final realize PnL%'ten türer
    // (0→1, ~+300%'te dolu). Kuşanılmamışsa (worn=nil) rim çizilmez → BİREBİR
    // mevcut nötr kart. Static (heat-derived), repeatForever YOK.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    /// ENGRAVE tek-atış ikon morph state'i (repeatForever YOK; snap-back Transaction'lı).
    @State private var etched = false
    private var pnlHeat: CGFloat {
        let pct = abs(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd))
        return min(1.0, CGFloat(pct) / 300.0)   // 0→1, ~+300%'te dolu
    }
    /// Kuşanılmamışsa nil → rim görünmez (sıfır regresyon). Kuşanılmışsa
    /// kâr = doktrin accent'i, zarar = kırmızı.
    private var edgeAccent: Color? {
        guard let worn = IdentitySet(rawValue: wornRaw)?.accent else { return nil }
        return isLoss ? Color.brandRed : worn
    }


    var body: some View {
        VStack(spacing: 0) {
            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Text(coinName)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)

                Text("\(leverage)x \(side)")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlKazancCH)
                    .padding(.vertical, normalizeHeight(4))
                    .padding(.horizontal, normalizeWidth(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlKazancCH.opacity(0.1))
                    )

                // Apple 3.1.5(a) — simüle trade işareti.
                Text(AppLocale.t("sk.rozet.oyunIci"))  // canlı dil: veri kaynağı rozeti IN-GAME (plan §0.3)
                    .font(.inter(normalize(9), weight: .bold))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(6))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlMetin.opacity(0.08))
                    )

                if let badge = closeReasonBadge {
                    Text(badge.text)
                        .font(.inter(normalize(10), weight: .bold))
                        .tracking(0.5)
                        .foregroundStyle(badge.color)
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(6))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(6))
                                .fill(badge.color.accentFill())
                                .overlay(
                                    RoundedRectangle(cornerRadius: normalize(6))
                                        .stroke(badge.color.accentBorder(), lineWidth: 0.5)
                                )
                        )
                    // KAYNAK İZİ — likidasyon = zarar teminata eşit (%100).
                    if closeReason == "LIQUIDATION" {
                        SKIzKodu("LKJJH18R")
                    }
                }

                Spacer()

                Text(formattedLocalDate(closedAt))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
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

                    // Authenticity D1 (yasa 1,4) — 'Entry / Mark' etiketi tek değer
                    // basıyordu; kapanmış trade'de gerçek olan Entry / Close ikilisidir.
                    // closePrice boşsa (legacy veri) yalnız 'Entry Price' + tek değer.
                    Text(AppLocale.t(closePrice.isEmpty ? "market.trade.entryPrice" : "market.trade.entryClose"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.top, normalizeHeight(12))

                    Text(
                        closePrice.isEmpty
                            ? "$\(formattedPrice(entryPrice, dil: AppLocale.paraDili))"
                            : "$\(formattedPrice(entryPrice, dil: AppLocale.paraDili)) / $\(formattedPrice(closePrice, dil: AppLocale.paraDili))"
                    )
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
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }

                Spacer()
                
                VStack(alignment: .trailing){
                    Text("PnL")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                    
                    HStack {
                        Text("\(pnlValueText)")
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(pnlValueColor)
                            // Tam sayı daha uzun — kısaltmak yerine ölçekle.
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .contentTransition(.numericText())

                        Text("\(pnlPercentText)")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(pnlPercentColor)
                            .contentTransition(.numericText())
                            .padding(.vertical, normalizeHeight(2))
                            .padding(.horizontal, normalizeWidth(4))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(6))
                                    .foregroundStyle(
                                        pnlPercentColor.opacity(0.1)
                                    )
                            )
                    }
                    
                    // Authenticity D1 (yasa 1) — Liq. Price yalnız GERÇEK veri varsa
                    // basılır; placeholder'lı sahte '$1,234' satırı tamamen gitti.
                    if !liquidationPrice.isEmpty {
                        Text(AppLocale.t("market.liqPrice"))
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .padding(.top, normalizeHeight(12))

                        Text("$\(formattedPrice(liquidationPrice, dil: AppLocale.paraDili))")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(Color.likidasyonTuruncu)
                            .contentTransition(.numericText())
                    }
                    
                    Text("")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.top, normalizeHeight(12))
                    
                    Text("")
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(Color.rdlSoluk)
                        
                }
            }
            .padding(.top, normalizeHeight(16))
            
            if let fillDeviationLine {
                Text(fillDeviationLine)
                    .font(.inter(normalize(9), weight: .regular))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalizeHeight(8))
            }

            HStack{
                // The Ledger Remembers — yalnız LIQUIDATION kaydı sessiz ağırlık taşır
                // (seremoni kapanış ANINDA RealizePop'ta yaşandı; kayıt anıt dili taşır,
                // ceza estetiği değil). Statik — animasyon yok, ses yok.
                if closeReason == "LIQUIDATION" {
                    Text(AppLocale.t("trade.ledger.remembers"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlSolukIkincil)
                }

                Spacer()
                
                // İŞLEV — ölü export tuşu → ENGRAVE: kapanmış SIMULATED sicil
                // panoya kazınır; tek-atış checkmark morph, Transaction snap-back.
                Button {
                    hapticFeedback()
                    UIPasteboard.general.string =
                        // PARA İŞARETİ (P1XSymbol.swift) — ENTRY/CLOSE kripto
                        // KOTASYONU (dolar), PNL ise P1X (pano için sade ad).
                        // Sözcükler uygulama dilinde (GİRİŞ · KAPANIŞ · OYUN İÇİ);
                        // LONG/SHORT · PNL iki dilde aynı.
                        AppLocale.t("trades.engrave.line",
                                    coinName, "\(leverage)", side.buyukHarf(.kod),
                                    formattedPrice(entryPrice, dil: AppLocale.paraDili),
                                    closePrice.isEmpty ? "" : AppLocale.t("trades.engrave.close", formattedPrice(closePrice, dil: AppLocale.paraDili)),
                                    pnlValuePlain, pnlPercentText)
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
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    } else {
                        Image("export")
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }

        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(16)).foregroundStyle(
                Color.rdlKart /* K6 (M1-E · E-2): mürekkep zemin → kart rolü; Pro pikseli oynar (020E14 ≠ rdlKart), gerekçeli */
            )
            // Living record — kapanan trade kuşanılan doktrinin mührünü taşır:
            // kâr = doktrin rengi / zarar = kırmızı, yoğunluk final PnL%'ten.
            // Kuşanılmamışsa rim görünmez (BİREBİR mevcut nötr kart, sıfır
            // regresyon). Static (heat-derived), repeatForever YOK; uzun geçmiş
            // listesinde perf için shadow/blur yok — sadece strokeBorder.
            .overlay(
                RoundedRectangle(cornerRadius: normalize(16))
                    .strokeBorder(
                        (edgeAccent ?? .clear).opacity(0.14 + 0.52 * Double(pnlHeat)),
                        lineWidth: normalize(0.8 + 1.6 * pnlHeat)
                    )
            )
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        TradesCard()
    }
}
