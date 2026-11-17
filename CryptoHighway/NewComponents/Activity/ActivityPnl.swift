//
//  ActivityPnl.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.02.2026.
//

import SwiftUI

struct ActivityPnl: View, Equatable {
    @EnvironmentObject var router: MainFlowRouter

    let pnl24h: Double
    let pnl7d: Double
    let isLoading: Bool

    // Skeleton animasyon state'i söküldü — loading artık statik placeholder
    // (repeatForever yasağı; veri gelince contentTransition zaten canlandırır).

    static func == (lhs: ActivityPnl, rhs: ActivityPnl) -> Bool {
        return lhs.pnl24h == rhs.pnl24h
            && lhs.pnl7d == rhs.pnl7d
            && lhs.isLoading == rhs.isLoading
    }

    var body: some View {
        Button {
            hapticFeedback()
            router.pushPnlAnalysisView()
        } label: {
            HStack {
                Image("pnl_chart")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(16), height: normalizeHeight(16))
                    .foregroundStyle(Color.rdlVurgu)

                Text("PNL")
                    .foregroundStyle(Color.rdlVurgu)
                    .font(.inter(normalize(14), weight: .bold))

                // MARK: - 24h Section
                Text("24h")
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .font(.inter(normalize(12), weight: .medium))
                    .padding(.leading, normalizeWidth(24))

                // Yardımcı view kullanımı
                PnlValueView(value: pnl24h)

                Circle()
                    .frame(width: normalizeWidth(4), height: normalizeWidth(4))
                    .foregroundStyle(Color.rdlMetin.opacity(0.2))

                // MARK: - 7d Section
                Text("7d")
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .font(.inter(normalize(12), weight: .medium))

                // Yardımcı view kullanımı — 7d için ayrı değer (pnl7d).
                PnlValueView(value: pnl7d)

                Spacer()

                Image("CaretRight")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(Color.rdlMetin.opacity(0.4))

            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                // RDL kart reçetesi — bölgedeki son blur zemin söküldü
                // (120Hz scroll bütçesi + kardeş kartlarla tek kap dili).
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.44))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(Color.brandCyan.opacity(0.15), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

    }

    // MARK: - Helper View (Değer veya Loading Gösterir)
    @ViewBuilder
    func PnlValueView(value: Double) -> some View {
        if isLoading {
            // Tasarlanmış sessiz placeholder — repeatForever yok; veri gelince
            // contentTransition(.numericText) geçişi zaten canlandırır.
            Text("--.--")
                .foregroundStyle(Color.rdlSolukIkincil.opacity(0.5))
                .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
        } else {
            // X381 · Onay 292 Kalem 1: renk basılan sanal $'ın (cent) yönünden; «$0.00» nötr (`rdlSoluk`, satır rolü).
            let color: Color = skYonRengi(P1XSymbol.yon(value), kar: Color.brandGreen, zarar: Color.brandRed)
            // 🔴 PnL ARTIK KISALTILMIYOR — FACT-BALANCE (2026-08-21).
            //
            // Buradaki çip 2026-05-02'de `formatToShortNumber`a bağlanmıştı
            // (1128421.27 → "1.1M") ve gerekçesi "R1 özet çip; tam değer bir
            // dokunuş ötede" idi. Ama SAYI POLİTİKASI §7b.5'in FACT listesi
            // PnL'i ADIYLA sayıyor: *"bakiye · fiyat/kotasyon · **PnL** ·
            // maliyet … FACT'tir; ASLA ölçeklenmez, ASLA gizlenmez, ASLA
            // kısaltılmaz."* Spesifik kural genel register kuralını yener.
            //
            // Ve register yasasının kendi şartı da tutmuyordu: R1'in hakkı
            // "performans SÜRERKEN"dir; bu çip bir özet kartıdır, performans
            // penceresi değil. `TrueScale.exactMoney`in kendi başlığı zaten
            // "FACT — PARA (PnL / bakiye / değer)" diyor — doğru yardımcı
            // yerinde duruyordu, çip onu kullanmıyordu.
            //
            // ⚠ Kısaltmanın GERÇEK gerekçesi TAŞMAYDI ("eski %.2f taşan büyük
            // sayıları olduğu gibi gösteriyordu") ve o sorun gerçekti. Çözümü
            // sayıyı kesmek değil: TME yasası "sayma yok, GÖRSEL ÖLÇEKLENDİRME
            // var" der → tam değer + `minimumScaleFactor`. Aynı desen bu
            // oturumda `HeaderCoin`/`WalletCoin`e uygulandı.
            //
            // dalga-8 (h.34 + KARAR 52): değer P1X'tir → sanal $ (÷100, dil
            // zorunlu): "-$12.50" / "-$12,50". X⃒ işareti oyuncuya görünmez.
            Text(P1XSymbol.dolar(value, dil: AppLocale.paraDili))
                .foregroundStyle(color)
                .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                // VoiceOver ile EKRAN aynı sayıyı söyler (sanal $; P1X adı
                // görünmez/duyulmaz, h.34).
                .accessibilityValue(P1XSymbol.dolar(value, dil: AppLocale.paraDili))
                .contentTransition(
                    .numericText(countsDown: value < 0)
                )
                .animation(.default, value: value)
        }
    }
}
