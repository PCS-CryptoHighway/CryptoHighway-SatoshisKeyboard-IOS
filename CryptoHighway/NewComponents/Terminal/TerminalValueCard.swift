//
//  TerminalValueCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalValueCard: View {
    var valueText: String
    var baseImageUrl: String?
    var baseItemCode: String? = nil
    var estimatedText: String?
    var quoteUnit: String
    var isLoading: Bool = false

    var body: some View {
        ZStack {
            Group {
                if baseItemCode != nil || !(baseImageUrl ?? "").isEmpty {
                    // Yerel pixel-art öncelikli — arka plan watermark'ı da
                    // item kimliğiyle tutarlı olsun.
                    ItemIcon(
                        itemCode: baseItemCode,
                        imageUrl: baseImageUrl,
                        contentMode: .fit
                    )
                } else {
                    Image("gold_icon")
                        .resizable()
                        .scaledToFit()
                        .padding(normalize(16))
                }
            }
            .frame(width: normalizeWidth(136), height: normalizeWidth(136))
            .opacity(0.12)
            .padding(.vertical, normalizeHeight(30))

            VStack {
                Text(valueText)
                    .font(.inter(28, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())
                    // Ölü fitil ateşlendi — contentTransition animasyonsuz
                    // değişimde ÇALIŞMAZ (MerchantsCard'daki kanıt); numpad'e
                    // her dokunuş artık yuvarlanarak cevap verir.
                    .animation(.easeOut(duration: 0.25), value: valueText)
                
                if isLoading || (estimatedText != nil && !estimatedText!.isEmpty) {
                    // Boşluk eksikti — "12,340.00P1X" birimi rakama yapıştırıyordu
                    // (placeholder dalı zaten boşlukluydu).
                    let text = (estimatedText == nil || estimatedText!.isEmpty) ? "0000.00 \(quoteUnit)" : "\(formattedPrice(estimatedText)) \(quoteUnit)"
                    
                    Text(text)
                        .font(.inter(12, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .contentTransition(.numericText())
                        .animation(.easeOut(duration: 0.25), value: text)
                        .redacted(reason: isLoading ? .placeholder : [])
                        .shimmering(active: isLoading)
                }

                // Apple 3.1.5(a) — simüle değer işareti.
                // Apple 3.1.5(a) etiketi — metin BİREBİR korunur; duruşu
                // dövülmüş künye mührüne çekildi (hairline kapsül + tracking).
                Text("SIMULATED")
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .overlay(
                        Capsule()
                            .strokeBorder(.colorTextDark.opacity(0.18), lineWidth: 0.5)
                    )
                    .padding(.top, normalizeHeight(4))
            }
            .padding(.vertical, normalizeHeight(40))
        }
        .frame(maxWidth: .infinity)
        // 2026-05-04 — Pro/LFA pair-card pattern parite (4 kart standalone).
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.colorBlack.opacity(0.2))
        )
    }
    }


#Preview {
    TerminalValueCard(
        valueText: "123",
        baseImageUrl: "",
        estimatedText: "123",
        quoteUnit: "P1X"
    )
}
