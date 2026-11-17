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
    var sideColor: Color = Color.rdlKazancCH
    /// 2026-05-11 — Pozisyon açıldığı andaki keyboard internal level snapshot.
    /// Backend (deployment.service.ts) cap'lenmemiş gerçek level'ı DB'ye
    /// kaydediyor. UI tier/level'i bundan derive eder. Legacy pozisyonlarda
    /// (schema migration öncesi açılmış) null → fallback `"<leverage>x <side>"`.
    var keyboardLevel: Int? = nil
    /// Snapshot varsa formatItemName ile tier+level üretir
    /// ("Ancient +3 Keyboard" / TR "Ancient +3 Klavye"). Yoksa fallback düz leverage+side ("1014x Long").
    /// Eski "level = leverage - 1" reverse-derive YASAK — cap'lenmiş eski
    /// pozisyonlarda sahte tier (Paragon +989) üretiyordu.
    private var derivedKeyboardLabel: String {
        if let level = keyboardLevel {
            return formatItemName(AppLocale.t("item.cins.keyboard"), level: level)   // cins adı Server CINS_AD (TR Klavye)
        }
        return "\(leverage)x \(side)"
    }
    var sizeUsd: String = "2381.52"
    var marginUsd: String = "2381.52"
    var pnlUsd: String = "999.16"
    /// X165: `pnlUsd`'nin fiyat anı (ISO); `nil` → yaş katmanı yok.
    var pnlAsOf: String? = nil
    var entryPrice: String = "114300.01"
    var liquidationPrice: String = "118000"
    var isButtonVisible: Bool = true
    var isActioned: Bool = false
    var tpSl: () -> Void = {}
    var closePosition: () -> Void = {}

    private var isLoss: Bool {
        pnlUsd.hasPrefix("-")
    }

    /// SAYI POLİTİKASI §7b.2 FACT-3 — PnL bir KARAR sayısıdır: asla kısaltılmaz.
    /// Eski hâli `"$\(formatToShortNumber(pnlUsd))"` idi ve iki ayrı bug taşıyordu:
    /// (1) $12,340.50 → "$12.3K" (40 dolar ekrandan siliniyordu),
    /// (2) <1000 dalında ham Double sızıntısı ("$12.340000000000002").
    /// Artık tam, gruplu, 2 hane. Aynı string ENGRAVE panosuna da gider (FACT-7).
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

    /// X364 (TF 2017 doğrulama 5cedb065, `tr/2-pro-satir-b`): tutar «$0,00» basılırken renk ham işaretten KIRMIZIYDI.
    /// Tutarın rengi basılan (cent'e yuvarlanmış) tutarın, yüzdeninki yüzdenin kendi iki haneli değerinin yönünden
    /// (KARAR 160 c · `SKSanalDolar` K3): «$0,00» nötr, yanındaki «−%0,10» kırmızı kalır. Tek kural `skYonRengi`.
    private var pnlValueColor: Color {
        skYonRengi(P1XSymbol.yon(pnlUsd), kar: Color.brandGreen, zarar: Color.brandRed)
    }

    private var pnlPercentColor: Color {
        skYonRengi(SKSanalDolar.yuzdeYonu(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd)), kar: Color.brandGreen, zarar: Color.brandRed)
    }

    // Living Position Card — açık pozisyon canlı bir savaşçı: PnL%'e göre kenar
    // aurası parlar. Kâr = kuşandığın doktrinin rengi (kimliğinle komuta ediyorsun),
    // zarar = kırmızı (likidasyona yaklaştıkça güçlenir). +240% pozisyon bir KUPA
    // gibi ışır, tablo hücresi değil. Continuous (heat-derived) — list'te güvenli,
    // repeatForever YOK.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var pnlHeat: CGFloat {
        let pct = abs(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd))
        // Zarar skalası düzeltmesi — likidasyon ~%100 margin kaybında gelir;
        // /300 skalasında zarar rimi ASLA dolmuyordu (max ~0.33, silik).
        // Zarar: /100 → likidasyona yaklaştıkça rim gerçekten dolar.
        // Kâr: /300 KUPA davranışı BİREBİR korunur. Continuous, repeatForever YOK.
        if isLoss { return min(1.0, CGFloat(pct) / 100.0) }
        return min(1.0, CGFloat(pct) / 300.0)   // 0→1, ~+300%'te dolu
    }
    /// Margin Burn — zararda yanan teminat yüzdesi (0-100). Dürüst gerçek veri.
    private var marginBurn: Int {
        min(100, Int(abs(pnlPercent(pnlUsd: pnlUsd, marginUsd: marginUsd))))
    }
    /// ENGRAVE tek-atış ikon morph state'i (repeatForever YOK; snap-back Transaction'lı).
    @State private var etched = false
    private var edgeAccent: Color {
        if isLoss { return Color.brandRed }
        return IdentitySet(rawValue: wornRaw)?.accent ?? Color.rdlKazancCH
    }


    var body: some View {
        VStack(spacing: 0) {

            HStack {
                CoinIconView(symbol: coinName, size: normalizeWidth(20))

                Text("\(prettySymbol(coinName))")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)

                // Authenticity D1 (yasa 1,4) — pozisyonun yönü kartta HİÇ
                // görünmüyordu ve sideColor hiç kullanılmıyordu: pill'e
                // '· LONG/SHORT' soneki + rengi sideColor'dan (Short artık
                // yeşil pill'de durmaz — TradesCard dürüstlüğü buraya geldi).
                Text("\(derivedKeyboardLabel) · \(side.buyukHarf(.kod))")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(sideColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, normalizeHeight(4))
                    .padding(.horizontal, normalizeWidth(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(sideColor.opacity(0.1))
                    )

                // Apple 3.1.5(a) — simüle pozisyon işareti.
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

                // İŞLEV — ölü export tuşu → ENGRAVE ("Dönüştür, Silme"): SIMULATED
                // sicil panoya kazınır; 1.2s checkmark morph tek atış, Transaction
                // snap-back. SIMULATED ibaresi metnin İÇİNDE (Apple 3.1.5(a)).
                Button {
                    hapticFeedback()
                    UIPasteboard.general.string =
                        // PARA İŞARETİ (P1XSymbol.swift) — ENTRY bir kripto
                        // KOTASYONU (dolar), PNL ise P1X (pano için sade ad).
                        "\(prettySymbol(coinName)) · \(derivedKeyboardLabel) · \(side.buyukHarf(.kod)) · ENTRY $\(formattedPrice(entryPrice, dil: AppLocale.paraDili)) · PNL \(pnlValuePlain) (\(pnlPercentText)) · IN-GAME — CryptoHighway"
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
                    // KAYNAK İZİ — tutar P1X (1 P1X = 1 USDT) olarak basılır.
                    HStack(spacing: normalizeWidth(6)) {
                        Text("Value")
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                        SKIzKodu("BK6RHSEH")
                    }

                    // teminat P1X → sanal $ (÷100, h.34; P1XSymbol.dolar).
                    Text(P1XSymbol.dolar(marginUsd, dil: AppLocale.paraDili))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                    // Authenticity D1 (yasa 1,4) — etiket iki değer vaat edip
                    // yalnız entry basıyordu; gerçeğe hizalandı: 'Entry Price'.
                    Text(AppLocale.t("pro.position.entryPrice"))
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.top, normalizeHeight(12))

                    Text("$\(formattedPrice(entryPrice, dil: AppLocale.paraDili))")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)

                    Text("Size")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.top, normalizeHeight(12))

                    // pozisyon büyüklüğü P1X → sanal $ (÷100, h.34; P1XSymbol.dolar).
                    Text(P1XSymbol.dolar(sizeUsd, dil: AppLocale.paraDili))
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color.rdlSoluk)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)

                }
                .padding(.top, normalizeHeight(16))

                Spacer()

                VStack(alignment: .trailing) {
                    // KAYNAK İZİ — kod etiketin yanında (sütun sağa hizalı;
                    // değer satırı tek satır kalır).
                    HStack(spacing: normalizeWidth(6)) {
                        SKIzKodu("MJBX6HJ8")
                        SKIzKodu("MJEZEG9C")
                        Text("PnL")
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }

                    HStack {
                        Text("\(pnlValueText)")
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(pnlValueColor)
                            // Tam sayı artık daha uzun — kısaltmak yerine ölçekle
                            // (§7b: rakam gizlenmez, sığdırılır).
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
                    // X165 K3: satırın PnL'i fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
                    .skPnlYasi(an: PnlYas.an(pnlAsOf))

                    HStack(spacing: normalizeWidth(6)) {
                        SKIzKodu("FK24X5TE")
                        Text(AppLocale.t("market.liqPrice"))
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .padding(.top, normalizeHeight(12))

                    Text("\(formattedPrice(liquidationPrice, dil: AppLocale.paraDili))")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.likidasyonTuruncu)
                        .contentTransition(.numericText())

                    // Margin Burn — ölü dolgu gerçek veriye döndü: zararda yanan
                    // teminat yüzdesi (likidasyon ~%100'de). Kârda iskelet aynen
                    // boş kalır — layout/hiza sıfır risk. Dürüst veri, ceza estetiği yok.
                    if isLoss {
                        HStack(spacing: normalizeWidth(6)) {
                            SKIzKodu("LKJJH18R")
                            Text(AppLocale.t("pro.position.marginBurn"))
                                .font(.inter(normalize(10), weight: .regular))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }
                        .padding(.top, normalizeHeight(12))

                        Text(verbatim: SKSayi.bps(Double(marginBurn) * 100, dil: AppLocale.paraDili, hane: 0...0))   // EN 60% · TR %60
                            .font(.inter(normalize(11), weight: .semibold))
                            .monospacedDigit()
                            .foregroundStyle(marginBurn >= 60 ? Color.rdlZararCH : Color.likidasyonTuruncu)
                            .contentTransition(.numericText())
                    } else {
                        Text("")
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .padding(.top, normalizeHeight(12))

                        Text("")
                            .font(.inter(normalize(11), weight: .semibold))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
            }

            HStack {
                Spacer()
                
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

                Button {
                    hapticFeedback()
                    closePosition()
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
                // Living edge — PnL%'e göre kenar rimi (kâr doktrin rengi / zarar
                // kırmızı); +240% pozisyon KUPA gibi ışır, likidasyona yakın zarar
                // güçlü kırmızı. Continuous, repeatForever YOK.
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .strokeBorder(
                            edgeAccent.opacity(0.14 + 0.52 * Double(pnlHeat)),
                            lineWidth: normalize(0.8 + 1.6 * pnlHeat)
                        )
                )
                .shadow(color: edgeAccent.opacity(0.45 * Double(pnlHeat)), radius: normalize(4 + 12 * pnlHeat))
                .animation(.easeInOut(duration: 0.5), value: pnlHeat)
        )
        .padding(.top, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
    }

}

#Preview {
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()

        PositionsCard(isButtonVisible: true)
    }
}
