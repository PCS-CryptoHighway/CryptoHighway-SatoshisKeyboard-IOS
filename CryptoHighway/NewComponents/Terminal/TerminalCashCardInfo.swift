import SwiftUI

struct TerminalCashCardInfo: View {
    var pair: PairData?
    var snapshot: PairSnapshotData?
    var overridePriceText: String? = nil
    var onMarketTap: () -> Void = {}
    var onSetTap: (() -> Void)
    var isLoading: Bool = false
    var lastTimerTriggerDate: Date
    /// 2026-05-03 — User direktifi: order type kilit mantığı.
    ///   BUY action  → sadece Market buy (active ✓), Limit kilitli (🔒)
    ///   SELL action → sadece Limit sell (active ✓), Market kilitli (🔒)
    /// Plan §28 semantic korunur (BUY=Market, SELL=Limit). Yeni: iki satır
    /// birden görünür — biri tik biri kilit; kullanıcı her iki seçeneği
    /// görür ama hangisinin geçerli olduğu net.
    var isBuyMode: Bool = true

    // MARK: - Derived Values

    private var lastPriceText: String {
        if let overridePriceText {
            return overridePriceText
        }
        if let pair,
            let snapshot,
            snapshot.tradePairId == pair.id
        {
            return snapshot.lastPrice ?? "0"
        }
        if let pair {
            return pair.lastPrice ?? ""
        }
        return "-"
    }

    /// İŞLEV #2 (görünür yüz) — bayatlık türetilir (prop plumbing YOK):
    /// taze snapshot seçili pair'e ait değilse fiyat "son bilinen"dir.
    /// override (limit fiyatı) bayat sayılmaz; pair yoksa rozet yok.
    private var isStalePrice: Bool {
        guard overridePriceText == nil, let pair else { return false }
        return snapshot == nil || snapshot?.tradePairId != pair.id
    }

    private var baseName: String {
        pair?.baseItemName ?? "-"
    }

    /// "1 X = Y" satırının kota tarafı (dalga-8, h.34): yumuşak para
    /// SANAL $ (÷100, "$12.34"); ITEM kotası adet + adı. Eski hâl P1X sayısını
    /// "P1X" etiketiyle basıyordu (ondan önce "USD").
    private func kotaTutari(_ ham: String) -> String {
        guard let pair else { return P1XSymbol.dolar(ham, dil: AppLocale.paraDili) }
        if P1XSymbol.isSoftCurrency(pair.quoteAsset) {
            return P1XSymbol.dolar(ham, dil: AppLocale.paraDili)
        }
        return "\(formattedPrice(ham, dil: AppLocale.paraDili)) \(pair.quoteItemName ?? pair.quoteAsset)"
    }

    /// Oran satırı (dil-rol K9): sunucunun son fiyatı > 0 ise "1 X = Y";
    /// fiyat yoksa ya da 0 ise UYDURULMAZ — "henüz fiyat yok" (eski hâl
    /// "= 0 Gold" basıyordu). Sondaki "· sim" eki KARAR 24 gereği kalktı
    /// (prototip sözcüğü üründe kalmaz; sanallık `sim.badge` künyesinde).
    private var oranMetni: String {
        guard let v = Double(lastPriceText), v.isFinite, v > 0 else {
            return AppLocale.t("terminal.price.none")
        }
        return "1 \(baseName) = \(kotaTutari(lastPriceText))"
    }

    // MARK: - View Pieces

    @ViewBuilder
    private var content: some View {
        VStack(spacing: normalizeHeight(8)) {
            // 2026-05-03 — Aktif satır + kilitli satır:
            //   BUY  → Market (active ✓), Limit (locked 🔒)  — sadece market buy
            //   SELL → Limit  (active ✓), Market (locked 🔒) — sadece limit sell
            if isBuyMode {
                marketRow
                lockedRow(label: AppLocale.t("terminal.limitPrice"), reasonKey: "trade.locked.limitOnBuy")
            } else {
                limitRow
                lockedRow(label: AppLocale.t("terminal.marketPrice"), reasonKey: "trade.locked.marketOnSell")
            }
        }
        // X60: yatay iç boşluk üstteki kartlarla aynı (12) — ✓ ve kilit ikonları kart ikonlarıyla aynı dikeyde.
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .frame(maxWidth: .infinity)
        .background(backgroundView)
    }

    /// Kilitli order-type satırı — BUY'da Market, SELL'de Limit. Tap no-op,
    /// lock.fill icon + 0.3 opacity grayed out (görünür ama tıklanamaz).
    private func lockedRow(label: String, reasonKey: String) -> some View {
        // ADIM-6 [2] — kilit artık SESSİZ değil: görünüm aynen (0.3 opacity +
        // lock.fill), tap sebebini söyler (uyarı haptiği + toast; keyboardMissing
        // guard deseninin kardeşi). Çıkmaz yok: her kilit nedenini isimlendirir.
        HStack(spacing: 0) {
        Button {
            HapticManager.fire(.warning)
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": AppLocale.t("trade.locked.title"),
                    "message": AppLocale.t(reasonKey),
                    "icon": "lock.fill",
                    "color": "8AA0AA",
                ]
            )
        } label: {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "lock.fill")
                .font(.system(size: normalize(12), weight: .semibold))
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                .foregroundStyle(Color.rdlSolukIkincil)

            // Görsel tur 2 — String parametreli Text lokalize ETMEZ (literal
            // "Market Price" → "Piyasa Fiyatı" olurken "Limit Price" ham EN
            // kalıyordu); NSLocalizedString mevcut anahtarlardan geçirir.
            Text(AppLocale.t(label))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)

            Spacer()
        }
        .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
        }
        .buttonStyle(.plain)
        // KAYNAK İZİ — BUY yalnız Market, SELL yalnız Limit (satırın sağı).
        SKIzKodu("EKZ5NPQ1")
        }
    }

    /// BUY mode için Market Price satırı — tek seçenek olarak.
    private var marketRow: some View {
        HStack(spacing: normalizeWidth(8)) {
            HStack {
                Image("checkGreen")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(Color.rdlVurgu)

                Text(AppLocale.t("terminal.marketPrice"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin)
            }

            Spacer()

            Button {
                hapticFeedback()
                onMarketTap()
            } label: {
                TimerProgressView(
                    triggerDate: lastTimerTriggerDate,
                    duration: 5.0,
                    color: .white,
                    lineWidth: 2
                )
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))

                HStack(spacing: 0) {
                    if isLoading {
                        Text(AppLocale.t("terminal.priceLoading"))
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(Color.rdlMetin.opacity(0.3))
                    } else {
                        Text(oranMetni)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(
                            Color.rdlSoluk
                        )

                        // İŞLEV #2 (görünür yüz) — bayat fiyat BAYAT diye
                        // künyelenir ("LAST KNOWN"): dürüst mikro-rozet.
                        if isStalePrice {
                            Text(AppLocale.t("terminal.price.lastKnown"))
                                .rdlYazi(.satir)
                                .foregroundStyle(Color.brandAmber.opacity(0.7))
                                .padding(.horizontal, normalizeWidth(4))
                                .padding(.vertical, 0)
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.brandAmber.opacity(0.35), lineWidth: 0.5)
                                )
                                .padding(.leading, normalizeWidth(4))
                                .skTekSatir()
                        }
                    }
                }
                .redacted(reason: isLoading ? .placeholder : [])
                .shimmering(active: isLoading)
            }
        }
    }

    /// SELL mode için Limit Price satırı — tek seçenek olarak (kullanıcı kendi fiyatını koyar).
    private var limitRow: some View {
        HStack {
            HStack {
                Image("checkGreen")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(Color.rdlVurgu)

                Text(AppLocale.t("terminal.limitPrice"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlMetin)
            }

            Spacer()

            Button {
                hapticFeedback()
                onSetTap()
            } label: {
                HStack {
                    Text("Set")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlSoluk)

                    Image("CaretRight")
                        .resizable()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(Color.rdlSoluk)
                }
            }
            // 🔴 BASIŞ EKSİKTİ (2026-09-15 · hüküm 21.234) — limit fiyat
            //    satırının 'Set' kapısı para yolunda ve sessizdi.
            .buttonStyle(ScaleButtonStyle())
        }
    }

    // ⚖ KANONA ÇEKİLMEDİ — SEBEBİ BU: `cardStyle` bir MODIFIER'dır, bir
    //   ŞEKİL değil. Burada zemin ayrı bir `some View` değişkeni olarak
    //   üretilip başka yerde `.background(backgroundView)` ile takılıyor;
    //   kabuk bu biçime doğrudan oturmaz. Dönüşüm, çağrı yerinin yeniden
    //   yazılmasını ister — ayrı bir karar, bu turda yapılmadı.
    //   ⚠ Ama dolgu ZATEN `Color.kartZemini`: elle yazılmış hâli duruyor.
    private var backgroundView: some View {
        // 2026-05-04 — Pro/LFA pair-card pattern parite (4 kart standalone).
        RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)   // X60: köşe belirteçten, ölçeksiz (üstteki kartlarla aynı)
            .fill(.colorBlack.opacity(0.2))
    }

    // MARK: - Body

    var body: some View {

        content

    }
}

#Preview {
    let pair = PairData(
        id: "pair-1",
        baseItemId: "btc",
        baseItemName: "BTC",
        baseItemImageUrl: "",
        baseItemCode: nil,
        quoteAsset: "P1X",  // sunucu kodu (önizleme verisi)
        quoteItemId: nil,
        quoteItemName: nil,
        quoteItemImageUrl: nil,
        quoteItemCode: nil,
        status: "ACTIVE",
        minQuantity: 1,
        lastPrice: "96000",
        volume24h: "1200000",
        priceChange24h: "2.5",
        high24h: "97500",
        low24h: "94000",
        // [54] — preview mock'u: taze bir çift (bayat değil).
        lastPriceStale: false
    )

    VStack(spacing: 16) {
        // Normal tab - buy mode
        TerminalCashCardInfo(
            pair: pair,
            snapshot: nil,
            onSetTap: {},
            lastTimerTriggerDate: Date()
        )

        // Time tab
        TerminalCashCardInfo(
            pair: pair,
            snapshot: nil,
            onSetTap: {},
            lastTimerTriggerDate: Date()
        )

        // Loading state
        TerminalCashCardInfo(
            pair: pair,
            snapshot: nil,
            onSetTap: {},
            isLoading: true,
            lastTimerTriggerDate: Date()
        )
    }
    .padding()
    .background(Color.rdlDerinlik)
}
