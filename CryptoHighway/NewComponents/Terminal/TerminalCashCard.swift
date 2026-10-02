//
//  TerminalCashCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import Kingfisher
import SwiftUI

struct TerminalCashCard: View {
    @EnvironmentObject var userVM: UserViewModel
    @Binding var isBuyMode: Bool
    var pair: PairData?
    var userItem: UserItem?
    var valueText: String
    var estimatedText: String?

    var isLoading: Bool = false
    /// 2026-07-10 BUG FIX — bu kart "Select Pair" gösteriyordu ama HİÇBİR
    /// aksiyona bağlı değildi (kullanıcı 3 build boyunca buna basıp "açılmıyor"
    /// dedi; wired olan yalnız üstteki sticky TerminalMerchantsCard'dı).
    /// Kart gövdesine tap → pair seçim sheet'i. Swap toggle overlay'i üstte
    /// ayrı Button olduğundan önceliğini korur.
    var onSelectPair: (() -> Void)? = nil

    private var quoteUnit: String {
        // PARA İŞARETİ (P1XSymbol.swift) — yumuşak para kodu ekranda P1X.
        // Ham `== "USD"` mandalı buradaydı; bugün kaza eseri doğru sonuç
        // veriyordu (else dalı zaten 'P1X' basıyor), ama mandal ölüydü.
        guard let pair = pair else { return P1XSymbol.code }
        if P1XSymbol.isSoftCurrency(pair.quoteAsset) {
            return P1XSymbol.code
        } else {
            return pair.quoteItemName ?? pair.quoteAsset
        }
    }

    var body: some View {
        HStack {
            let imageUrl =
                isBuyMode
                ? (userItem?.imageUrl ?? pair?.baseItemImageUrl ?? "")
                : (userItem?.imageUrl ?? pair?.quoteItemImageUrl ?? "")

            ItemIcon(
                itemCode: isBuyMode
                    ? (userItem?.itemCode ?? pair?.baseItemCode)
                    : (userItem?.itemCode ?? pair?.quoteItemCode),
                imageUrl: imageUrl,
                size: normalizeWidth(32)
            )
            .clipShape(Circle())

            VStack(alignment: .leading) {
                HStack(spacing: 0) {
                    Text(
                        isBuyMode
                            ? (pair?.baseItemName ?? AppLocale.t("terminal.selectPair"))
                            // PARA İŞARETİ — ham "USD" kodu başlığa sızıyordu.
                            : P1XSymbol.displayCode(
                                pair?.quoteItemName ?? pair?.quoteAsset
                                    ?? AppLocale.t("terminal.selectPair"))
                    )
                    .font(.inter(13, weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                }
                HStack {
                    Image("Wallet")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(
                            width: normalizeWidth(10),
                            height: normalizeWidth(10)
                        )
                    if let pair = pair {
                        let assetToShow =
                            isBuyMode
                            ? pair.baseItemName
                            : (pair.quoteItemName ?? pair.quoteAsset)

                        // 🔴 İKİZ (2026-09-09) — TerminalMerchantsCard'daki
                        // aynı cüzdan satırının SATIŞ modundaki hâli. Ham
                        // `== "USD"` mandalı tutmuyordu ⇒ cüzdan 0 yazıyordu.
                        // Birini kapatıp ötekini bırakmak bu turun ana riski;
                        // ikisi de aynı geçitten geçer.
                        if P1XSymbol.isSoftCurrency(assetToShow) {
                            // Cüzdan satırı birimsizdi — yanındaki dal ITEM
                            // ADEDİ basıyor; hangi kap olduğu ancak işaretle
                            // ayrılır (P1XSymbol.swift).
                            let bal = formattedPrice(
                                userVM.wallet?.usdBalance ?? "-")
                            Text(P1XSymbol.mark(bal))
                                .font(.inter(11, weight: .regular))
                                .foregroundStyle(Color.rdlMetin)
                                .p1xVoice(P1XSymbol.mark(bal))
                        } else {
                            // Tek sayı lehçesi — `Text("\(Int)")` cihaz
                            // locale'inde gruplar (tr_TR "1.575.962"), kur
                            // satırı en_US konuşur; formattedQuantity hizalar.
                            // Gold bakiyesi TEK kaynaktan (K3): `userItems`
                            // ilk sayfası GOLD'u taşımayabilir — "0" uydurulmaz.
                            let goldMu = (isBuyMode ? pair.baseItemCode : pair.quoteItemCode) == "GOLD"
                            Text(goldMu ? userVM.goldMetni
                                        : formattedQuantity(userItem?.availableQuantity ?? 0))
                                .font(.inter(11, weight: .regular))
                                .foregroundStyle(Color.rdlMetin)
                        }
                    } else {
                        Text(AppLocale.t("terminal.selectPair"))
                            .font(.inter(11, weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                }
            }

            Spacer()

            VStack {
                // Canlı binlik ayraç — TerminalValueCard ile aynı gösterim.
                Text(formattedQuantity(valueText))
                    .font(.inter(13, weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .contentTransition(.numericText())

                // GERÇEK fix (görsel tur 2) — input doluyken satır asla
                // kaybolmaz/0 basmaz: quote yoksa skeleton (ValueCard ile
                // birebir aynı kural).
                let hasEstimate = !(estimatedText ?? "").isEmpty
                let awaitingQuote = (Int(valueText) ?? 0) > 0 && !hasEstimate
                if isLoading || awaitingQuote || hasEstimate {
                    let text = hasEstimate
                        // Boşluk eksikti — "12,340.00P1X" birimi rakama
                        // yapıştırıyordu; placeholder dalı zaten boşlukluydu.
                        ? "\(formattedPrice(estimatedText)) \(quoteUnit)"
                        : "0000.00 \(quoteUnit)"
                    let showSkeleton = isLoading || awaitingQuote

                    Text(text)
                        .font(
                            .inter(11, weight: .regular)
                        )
                        .foregroundStyle(
                            Color.celikSoluk
                        )
                        .redacted(reason: showSkeleton ? .placeholder : [])
                        .shimmering(active: showSkeleton)
                }
            }
        }
        .padding(.vertical, normalizeHeight(12))
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap numunesi ③ · hüküm 21.222)
        //    Dolgu ZATEN `Color.kartZemini` idi — `.colorBlack.opacity(0.2)`
        //    diye ELLE yazılmış hâli. Yorumun kendi sözü zaten "4 kart
        //    standalone parite" diyor: parite ELLE TAŞINIYORDU, kanonla
        //    değil. Şimdi tek kaynaktan geliyor — dövülmüş bizote dahil.
        .padding(.horizontal, normalizeWidth(16))
        .cardStyle()
        .contentShape(Rectangle())
        // 12.0 · İKİZ: hemen aşağıdaki BUY/SELL tuşu `hapticFeedback()`
        // çağırıyor, bu değildi — aynı kartta bir kumanda dokunuşu
        // onaylıyor, öteki sessiz kalıyordu.
        .onTapGesture {
            hapticFeedback()
            onSelectPair?()
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        .overlay(alignment: .top) {
            Button(action: {
                hapticFeedback()
                withAnimation {
                    isBuyMode.toggle()
                }
            }) {
                ZStack {
                    Circle()
                        .foregroundStyle(Color.rdlDerinlik)   // tuş dairesi (E-1: opak panel → derinlik)
                        .frame(
                            width: normalizeWidth(44),
                            height: normalizeWidth(44)
                        )

                    Circle()
                        .foregroundStyle(.colorTextDark.opacity(0.05))
                        .frame(
                            width: normalizeWidth(34),
                            height: normalizeWidth(34)
                        )

                    Circle()
                        .foregroundStyle(.brand.opacity(0.2))
                        .frame(
                            width: normalizeWidth(32),
                            height: normalizeWidth(32)
                        )

                    Image("ArrowsDownUp2")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                        .foregroundStyle(.brand)
                }
                // Coachmark spotlight'ın toggle'ı TAM çerçevelemesi için anchor
                // burada; .offset yerine negatif padding — offset yalnız render
                // kaydırır, GeometryReader/anchor LAYOUT frame'i okur (spotlight
                // yanlış yeri gösterirdi). Negatif top padding aynı görseli
                // layout seviyesinde üretir.
                .coachmarkAnchor("terminal.swap")
                .padding(.top, -normalizeHeight(25))
            }
            .buttonStyle(LFAPressStyle())
        }
    }
}

#Preview {
    NewTerminalView()
        .environmentObject(UserViewModel())
        .environmentObject(RealTimeViewModel())
        .environmentObject(MarketPlaceViewModel())
}
