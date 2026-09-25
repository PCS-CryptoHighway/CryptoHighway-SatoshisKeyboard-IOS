//
//  ProCoinCard.swift
//  CryptoHighway
//
//  Pro sayfasında "select coin" kartı — Terminal'deki TerminalMerchantsCard'ın
//  görsel hizasında (sol üst), symbol + canlı fiyat + 24h % değişim. Tap →
//  parent'taki coin select sheet'i açar (action callback).
//

import SwiftUI

struct ProCoinCard: View {
    let symbol: String
    let price: Double
    let dayChangePct: Double
    var action: () -> Void = {}

    private var changeColor: Color {
        if dayChangePct > 0 { return Color.brandCyan }
        if dayChangePct < 0 { return Color.brandRed.opacity(0.85) }
        return .colorTextMutedDark
    }

    private var changeText: String {
        let sign = dayChangePct >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", dayChangePct))%"
    }

    private var priceText: String {
        guard price > 0 else { return "—" }
        // Görsel tur 2 — "$65145" ham format, aynı ekrandaki büyük fiyatın
        // "65,145.00" biçimiyle çelişiyordu; tek kaynak: CoinValue ile aynı
        // formattedPrice (SymbolFormatting) helper'ı.
        return "$\(formattedPrice(price))"
    }

    // Canlı nabız — CoinValue "Live Pulse" grameriyle aynı (kanıtlı desen):
    // PriceTickService 500ms tick'inde yön saptanır, tek-atış glow söner.
    // Sticky kart scroll'da chart'ı kaybetsen de "piyasa canlı" der.
    // Tick-driven → repeatForever YOK.
    @State private var tickFlash: CGFloat = 0
    @State private var tickUp: Bool = true
    @State private var lastTickPrice: Double = 0
    private var tickColor: Color {
        tickUp ? Color.brandCyan : Color.colorError.opacity(0.85)
    }

    var body: some View {
        Button(action: action) {
            HStack {
                // 2026-05-03 — Local asset yerine CoinIconView (Kingfisher CDN).
                // Lokal Assets.xcassets'te BTC/ETH/SOL imageset yoktu → runtime
                // "No image named 'BTC' found" warning'leri. CoinIconService
                // remote URL ile aynı kalitede icon, asset bundle şişmiyor.
                CoinIconView(symbol: symbol, size: normalizeWidth(32))
                    .clipShape(Circle())
                    .background(
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(
                                width: normalizeWidth(32),
                                height: normalizeWidth(32)
                            )
                    )

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 0) {
                        Text(symbol.uppercased())
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(.colorTextDark)

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    HStack(spacing: normalizeWidth(6)) {
                        Text(priceText)
                            .font(.system(size: normalize(12), weight: .medium, design: .monospaced))
                            .foregroundStyle(.colorTextMutedDark)
                            .contentTransition(.numericText())
                            // Roll — contentTransition animasyonsuz değişimde
                            // ÇALIŞMAZ; 500ms tick'te rakamlar artık yuvarlanır.
                            .animation(RDLMotion.honest(RDLMotion.reveal), value: price)
                            // Tek-atış tick glow — yön renginde ışır, söner.
                            .shadow(color: tickColor.opacity(0.45 * tickFlash), radius: normalize(4))

                        Text(changeText)
                            .font(.system(size: normalize(11), weight: .semibold, design: .monospaced))
                            .foregroundStyle(changeColor)
                            .contentTransition(.numericText())
                            .animation(RDLMotion.honest(RDLMotion.reveal), value: dayChangePct)
                    }
                }

                Spacer()
            }
            // Tick yönü — fiyat her değişimde tek-atış nabız (CoinValue ile
            // birebir aynı guard zinciri; ilk değer nabız üretmez).
            .onChange(of: price) { old, new in
                guard new != old, old != 0 else { lastTickPrice = new; return }
                tickUp = new >= lastTickPrice
                lastTickPrice = new
                tickFlash = 1
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { tickFlash = 0 }
            }
            .onAppear { lastTickPrice = price }
            .padding(normalizeWidth(12))
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
            //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
            //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
            //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
            .cardStyle(cornerRadius: normalize(12))
        }
        .buttonStyle(LFAPressStyle())
        // KAYNAK İZİ — fiyat oyunun ara sunucusundan (`/market/prices`) gelir.
        // Kartın sağı boş (`Spacer`); kod kartın düğmesinin DIŞINDA durur ki
        // dokunuşu coin seçiciye gitmesin.
        .overlay(alignment: .trailing) {
            SKIzKodu("FK24X5TE")
                .padding(.trailing, normalizeWidth(12))
        }
    }
}
