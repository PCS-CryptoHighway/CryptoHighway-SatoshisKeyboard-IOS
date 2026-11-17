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
    /// Yüzde sunucudan geldi mi; gelmediyse `—` (uydurma `0.00%` yok).
    /// X346: varsayılan YOK — her çağıran kapıyı açıkça verir (varsayılan `true` ProView'da bilinmeyeni 0 basıyordu).
    let degisimBilinen: Bool
    var action: () -> Void = {}

    /// X353: kartın TEK kapısı — metin de renk de bunu okur. Yüzde bilinmiyorsa ya da fiyat yoksa «—» ve SOLUK
    /// (eskiden fiyat 0 + yüzde ≠ 0 iken «—» yön renginde kalıyordu: renk kapıyı okumuyordu).
    private var yuzdeBilinen: Bool { degisimBilinen && price > 0 }

    private var changeColor: Color {
        guard yuzdeBilinen else { return .rdlSoluk }
        // X353 (KARAR 163: liste = Piyasa başlığı = Pro başlığı): bilinen tam 0 bir SAYIDIR. X381 · Onay 292 Kalem 1:
        // renk basılan (2 haneye yuvarlanmış) yüzdenin yönünden — sıfır görünen «%0,00» işaretsiz + nötr (`skYonRengi`).
        return skYonRengi(SKSayi.yuzdeYonu(dayChangePct), kar: Color.brandCyan, zarar: Color.brandRed.opacity(0.85))
    }

    private var changeText: String {
        // K6 (I-K6-9): EN `+1.20%` · TR `+%1,20`; sıfır işaretsiz (`0.00%`).
        // Değer bilinmiyorsa (ticker gelmedi / fiyat yok) `—`: eski `+0.00%`
        // gelmemiş veriyi "değişmedi" diye okutuyordu.
        guard yuzdeBilinen else { return "—" }
        return SKSayi.yuzde(dayChangePct, dil: AppLocale.paraDili)
    }

    private var priceText: String {
        guard price > 0 else { return "—" }
        // Görsel tur 2 — "$65145" ham format, aynı ekrandaki büyük fiyatın
        // "65,145.00" biçimiyle çelişiyordu; tek kaynak: CoinValue ile aynı
        // formattedPrice (SymbolFormatting) helper'ı.
        return "$\(formattedPrice(price, dil: AppLocale.paraDili))"
    }

    // Canlı nabız — CoinValue "Live Pulse" grameriyle aynı (kanıtlı desen):
    // PriceTickService 500ms tick'inde yön saptanır, tek-atış glow söner.
    // Sticky kart scroll'da chart'ı kaybetsen de "piyasa canlı" der.
    // Tick-driven → repeatForever YOK.
    @State private var tickFlash: CGFloat = 0
    @State private var tickUp: Bool = true
    @State private var lastTickPrice: Double = 0
    private var tickColor: Color {
        tickUp ? Color.brandCyan : Color.rdlZararCH.opacity(0.85)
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
                        Text(symbol.buyukHarf(.kod))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)

                        Image("CaretRight")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.rdlSoluk)
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }

                    HStack(spacing: normalizeWidth(6)) {
                        Text(priceText)
                            .font(.system(size: normalize(12), weight: .medium, design: .monospaced))
                            .foregroundStyle(Color.rdlSoluk)
                            .contentTransition(.numericText())
                            // Roll — contentTransition animasyonsuz değişimde
                            // ÇALIŞMAZ; 500ms tick'te rakamlar artık yuvarlanır.
                            .animation(RDLMotion.honest(RDLMotion.reveal), value: price)
                            .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                            // Tek-atış tick glow — yön renginde ışır, söner (X256: `SKTikIsiltisi`, sabit gölge + opaklık).
                            .skTikIsiltisi(tickColor, guc: 0.45, yaricap: normalize(4), flash: tickFlash)

                        Text(changeText)
                            .font(.system(size: normalize(11), weight: .semibold, design: .monospaced))
                            .foregroundStyle(changeColor)
                            .contentTransition(.numericText())
                            .animation(RDLMotion.honest(RDLMotion.reveal), value: dayChangePct)
                            .skKendiKatmani()   // X256: yuvarlanan rakam kendi katmanında (kart her karede yeniden çizilmez)
                            .sk24SaatSesi(changeText, bekleniyor: !yuzdeBilinen)   // Onay 291 kalem 2: Pro başlık kartı, geçici «—»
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
            .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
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
