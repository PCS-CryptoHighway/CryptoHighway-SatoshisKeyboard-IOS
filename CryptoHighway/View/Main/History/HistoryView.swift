//
//  HistoryView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.02.2026.
//

import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var tradeVM: TradeViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @AppStorage("app_language") var currentLanguage: String = "en"

    // CR maç-geçmişi bağı (Ryu Etkisi) — kuşanılan doktrin history'nin
    // atmosferine sızar. accent kuşanılmamışsa brandCyan → mevcut renk
    // BİREBİR korunur; yeni kalıcı ışık YALNIZ hat kuşanınca doğar.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var accent: Color {
        IdentitySet(rawValue: identityLineRaw)?.accent ?? Color.brandCyan
    }
    private var isWorn: Bool { IdentitySet(rawValue: identityLineRaw) != nil }

    // History girişinde tek-atış reveal bayrağı (onAppear → animation).
    // repeatForever YOK; header + liste/boş-durum yalnız giriş anında canlanır.
    @State private var didReveal = false

    // Plan §15.4 — LFA-only launch'ta trading-pair concepts (Limit / Recurring /
    // Transfers) gated. 4-tab picker'ı tek bir "Marketplace History" başlığına
    // sadeleştirildi; post-launch trading açılınca picker geri eklenir.
    // Eski items array dead-icon ("") + non-functional filter'larla bug'lı idi.

    var groupedTrades: [(dateString: String, trades: [TradeHistoryData])] {
        let grouped = Dictionary(grouping: tradeVM.trades) { trade -> Date in
            let date = trade.dateObject ?? Date()
            return Calendar.current.startOfDay(for: date)
        }

        //Yeniden eskiye
        let sortedKeys = grouped.keys.sorted(by: >)

        return sortedKeys.map { date in
            let formatter = DateFormatter()
            formatter.dateFormat = "dd MMMM yyyy"
            formatter.locale = Locale(identifier: currentLanguage)

            return (
                dateString: formatter.string(from: date),
                trades: grouped[date] ?? []
            )
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser görsel diliyle hizalandı: starfield
            // backdrop + monospaced HUD title strip.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // HUD title strip (LFALaser dilinde)
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                        .shadow(
                            color: (didReveal && isWorn) ? Color.brandCyan.glowShadow() : .clear,
                            radius: normalize(3)
                        )
                    Text(AppLocale.t("history.marketplace"))
                        .foregroundStyle(Color.brandCyan)
                        .rdlYazi(.bolum)
                    Spacer()

                    // 🔴 Apple 3.1.5(a) — EKRAN DÜZEYİ SİMÜLE ÇERÇEVESİ (2026-08-22).
                    //
                    // KUSUR NEYDİ: bu ekran fiyat GÖSTERİYOR (kart `price`i
                    // basıyor, dokunuş `HistoryDetailParams.price`i taşıyor)
                    // ama üç dosyada da `SIMULATED|TradingDisclaimerFooter`
                    // isabeti SIFIRDI. Reviewer'ın gördüğü şey tarih · çift ·
                    // oran · miktar — yani gerçek bir işlem defteri.
                    //
                    // NİYE HUD ŞERİDİNE: şerit `ScrollView`un DIŞINDA, yani
                    // liste kaydırılsa da ibare ekranda KALIR. Kart-içi ibare
                    // tek başına bırakılsaydı ilk kaydırmada gözden kaybolurdu.
                    //
                    // ⚠ `TradingDisclaimerFooter()` BİLEREK KULLANILMADI —
                    // beş emsalin hepsi onu kullanıyor ama metni şunu diyor:
                    // "Price data via public market data feeds (e.g. Binance)."
                    // Burada basılan fiyat SANAL EŞYA takas oranıdır
                    // (`baseItemName`/`quoteItemName`), Binance'ten GELMEZ.
                    // Doğru bileşeni yanlış yüzeye koymak, uyumluluk metnini
                    // yanlış bir KÖKEN BEYANINA çevirirdi.
                    //
                    // Biçim TerminalValueCard'ın kanıtlanmış künye kapsülünden
                    // BİREBİR (7pt · tracking 2 · hairline). "SIMULATED"
                    // kanonik EN → yeni i18n anahtarı YOK.
                    Text(AppLocale.t("sim.badge"))
                        // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard` · `SelectPairSheet`).
                        .rdlYazi(.rozet)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .padding(.horizontal, normalizeWidth(6))
                        .padding(.vertical, normalizeHeight(2))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.rdlMetin.opacity(0.18), lineWidth: 0.5)
                        )
                        .skTekSatir()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(8))
                // CR bağı: HUD başlığı yolculuk günlüğünün kapağı gibi
                // soldan kayarak açılır (tek-atış; final durum BİREBİR mevcut).
                .opacity(didReveal ? 1 : 0)
                .offset(x: didReveal ? 0 : normalizeWidth(-10))
                .animation(RDLMotion.honest(RDLMotion.arrive), value: didReveal)

                if tradeVM.trades.isEmpty {
                    emptyState
                } else {
                    ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(16), pinnedViews: []) {

                        ForEach(groupedTrades, id: \.dateString) { section in

                            Section {
                                ForEach(section.trades, id: \.id) { trade in
                                    let isSeller =
                                        trade.role.lowercased() == "seller"

                                    let finalBaseName =
                                        isSeller
                                        ? trade.quoteItemName
                                        : trade.baseItemName
                                    let finalQuoteName =
                                        isSeller
                                        ? trade.baseItemName
                                        : trade.quoteItemName

                                    let finalBaseImage =
                                        isSeller
                                        ? trade.quoteItemImageUrl
                                        : trade.baseItemImageUrl
                                    let finalQuoteImage =
                                        isSeller
                                        ? trade.baseItemImageUrl
                                        : trade.quoteItemImageUrl

                                    HistoryCard(
                                        iconName: "flash",
                                        title: "Swap",
                                        date: formatTime(trade.executedAt),
                                        baseImage: finalBaseImage,
                                        quoteImage: finalQuoteImage,
                                        baseItemName: finalBaseName,
                                        quoteItemName: finalQuoteName,
                                        quantity: trade.quantity,
                                        price: trade.price,
                                        totalAmount: trade.totalAmount
                                    )
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.bottom, normalizeHeight(8))
                                    .onTapGesture {
                                        hapticFeedback()
                                        let params = HistoryDetailParams(baseName: finalBaseName, baseImage: finalBaseImage, quoteName: finalQuoteName, quoteImage: finalQuoteImage, totalAmount: trade.totalAmount, price: trade.price, quantity: "\(trade.quantity)", date: formatTime(trade.executedAt))
                                        router.pushHistoryDetailView(params: params)
                                    }
                                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                                    .onAppear {
                                        if trade.id == tradeVM.trades.last?.id {
                                            tradeVM.loadMore()
                                        }
                                    }
                                }
                            } header: {
                                HStack {
                                    Text(section.dateString)
                                        .font(
                                            .inter(
                                                normalize(13),
                                                weight: .semibold
                                            )
                                        )
                                        .foregroundStyle(
                                            Color.rdlMetin
                                        )
                                    Spacer()
                                }
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.vertical, normalizeHeight(8))
                            }
                        }
                        if tradeVM.isLoadingMore {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .padding(.bottom, normalizeHeight(64))
                }
                .refreshable {
                    tradeVM.loadFirstPage()
                }
                // CR bağı: girişte liste günlük sayfaları gibi hafifçe
                // yukarı süzülür (tek-atış; sayfalama/scroll'a dokunmaz).
                .opacity(didReveal ? 1 : 0)
                .offset(y: didReveal ? 0 : normalizeHeight(14))
                .animation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.10), value: didReveal)
                }

                Spacer()
            }
        }
        .onAppear {
            tradeVM.loadFirstPage()
            // Tek-atış giriş canlandırmasını tetikle (idempotent: zaten
            // açılmışsa yeniden animasyon yok).
            didReveal = true
        }
        .pageTitle(AppLocale.t("page.history"))
    }

    /// Plan §15.4 — LFA-only launch trade gated; History boş olur.
    /// Reviewer ve user için friendly empty state + Marketplace CTA.
    private var emptyState: some View {
        VStack(spacing: normalizeHeight(12)) {
            Spacer()

            Image(systemName: "tray")
                .font(.system(size: normalize(40), weight: .light))
                .foregroundStyle(Color.rdlSolukIkincil)
                .shadow(
                    color: (didReveal && isWorn) ? Color.brandCyan.glowShadow() : .clear,
                    radius: normalize(18)
                )

            Text(AppLocale.t("history.market.empty"))
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(Color.rdlMetin.opacity(0.75))

            Text(AppLocale.t("history.market.emptyBody"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(40))

            Button {
                hapticFeedback()
                router.selectedBottomTab = .main
                router.activeTab = .main
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: normalize(13), weight: .semibold))
                    Text(AppLocale.t("history.market.open"))
                        .font(.inter(normalize(13), weight: .black))
                        .skHarfAraligi(1)
                        .skTekSatir()
                }
                .foregroundStyle(Color.rdlVurguUstu)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule()
                        .fill(Color.brandCyan)
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(4))

            Spacer()
            Spacer()
        }
        .frame(maxWidth: .infinity)
        // CR bağı: boş günlük girişte yumuşakça yükselip yerine oturur
        // (tek-atış; final durum BİREBİR mevcut layout).
        .opacity(didReveal ? 1 : 0)
        .scaleEffect(didReveal ? 1 : 0.96, anchor: .center)
        .animation(RDLMotion.honest(RDLMotion.arrive), value: didReveal)
    }

    func formatTime(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [
            .withInternetDateTime, .withFractionalSeconds,
        ]
        if let date = formatter.date(from: dateString) {
            let timeFormatter = DateFormatter()
            timeFormatter.locale = Locale(identifier: currentLanguage)
            timeFormatter.dateFormat = "dd MMMM yyyy, HH:mm"
            return timeFormatter.string(from: date)
        }
        return ""
    }
}

#Preview {
    HistoryView()
        .environmentObject(TradeViewModel())
}
