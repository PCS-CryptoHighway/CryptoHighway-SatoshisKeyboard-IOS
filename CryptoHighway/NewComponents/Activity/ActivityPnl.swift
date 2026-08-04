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
                    .foregroundStyle(.brand)

                Text("PNL")
                    .foregroundStyle(.brand)
                    .font(.inter(normalize(14), weight: .bold))

                // MARK: - 24h Section
                Text("24h")
                    .foregroundStyle(.colorTextMutedDark2)
                    .font(.inter(normalize(12), weight: .medium))
                    .padding(.leading, normalizeWidth(24))

                // Yardımcı view kullanımı
                PnlValueView(value: pnl24h)

                Circle()
                    .frame(width: normalizeWidth(4), height: normalizeWidth(4))
                    .foregroundStyle(.colorTextDark.opacity(0.2))

                // MARK: - 7d Section
                Text("7d")
                    .foregroundStyle(.colorTextMutedDark2)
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
                    .foregroundStyle(.colorTextDark.opacity(0.4))

            }
            .padding(.vertical, normalizeHeight(14))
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

    }

    // MARK: - PnL Short Format
    /// SAYI POLİTİKASI §7b.5 — HALF-UP İHLALİ FIX.
    /// Eski gövde `String(format: "%.1fK", abs/1000)` ile HALF-UP yuvarlıyor **ve**
    /// bunu MUTLAK değer üzerinde yapıyordu: −1.250,00 zarar ekranda "−1.2K"
    /// görünüyordu (kayıp oyuncunun LEHİNE hafifletilmiş). Kanonik
    /// `formatToShortNumber` floor'u İŞARETLİ değer üzerinde uygular:
    /// −1.250 → "−1.3K" (zarar asla küçük görünmez), +1.250 → "1.2K".
    /// Bu satır R1'dir (özet çip); TAM değer bir dokunuş ötede
    /// `PnlAnalysisView`'da (R2) ve `accessibilityValue`'da daima tamdır.
    private func formatPnlShort(_ v: Double) -> String {
        formatToShortNumber(v)
    }

    // MARK: - Helper View (Değer veya Loading Gösterir)
    @ViewBuilder
    func PnlValueView(value: Double) -> some View {
        if isLoading {
            // Tasarlanmış sessiz placeholder — repeatForever yok; veri gelince
            // contentTransition(.numericText) geçişi zaten canlandırır.
            Text("--.--")
                .foregroundStyle(.colorTextMutedDark2.opacity(0.5))
                .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
        } else {
            let color: Color =
                value < 0
                ? .colorError
                : (value > 0 ? .colorPrimary1 : .colorTextMutedDark2)
            // 2026-05-02 — Number short format (1128421.27 → 1.1M).
            // Eski %.2f format taşan büyük sayıları olduğu gibi gösteriyordu.
            // PARA İŞARETİ (P1XSymbol.swift) — bu çip P1X kâr/zararıdır ve
            // birimsiz basıyordu; işaret ± önekinin ARDINA girer ("-X⃒1.3K").
            Text(P1XSymbol.markSigned(formatPnlShort(value)))
                .foregroundStyle(color)
                .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
                .monospacedDigit()
                // §7b.3 — R1 yüzeyi TAM değeri taşımak ZORUNDA
                // ("gizleme değil, basmama"). VoiceOver daima tam okur.
                // Birim düzeltildi: değer P1X'tir, USD DEĞİL.
                .accessibilityValue(P1XSymbol.plain(TrueScale.exactMoney(value)))
                .contentTransition(
                    .numericText(countsDown: value < 0)
                )
                .animation(.default, value: value)
        }
    }
}
