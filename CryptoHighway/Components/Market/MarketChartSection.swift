//
//  MarketChartSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct MarketChartSection: View {
    @EnvironmentObject var marketVM: MarketViewModel
    let selectedSymbol: String
    let selectedTime: String
    /// X321 · Y2 — çağıran kaydırma penceresine sığan boyu verebilir (Piyasa: beyan şeridinin üstünde biter).
    /// `nil` = tasarım boyu (ProView aynen).
    var yukseklik: CGFloat? = nil
    /// X354 sahiplik yolu (denetim tur 10 delta 2) — grafik isteğinin sahibi. Fun › Piyasa `"piyasa"` verir ve ekrandan
    /// çıkarken yalnız KENDİ isteğini keser (`Market.handleOnDisappear` → `stop(sahip: "piyasa")`); `nil` = sahipsiz.
    var sahip: String? = nil

    private var boy: CGFloat { yukseklik ?? normalizeHeight(250) }

    var body: some View {
        Group {
            if let error = marketVM.lastError, marketVM.candles.isEmpty {
                ChartErrorView(
                    message: error,
                    onRetry: { startFetching() }
                )
                .frame(height: boy)
            } else if marketVM.isLoading && marketVM.candles.isEmpty {
                // ⚠ KANAL ŞARTI (`grafik_hali_guard`): bekleme dalı MUMUN KENDİ
                //   kanalını test etmeli. Yalnız `isLoading` bakan bir dal,
                //   nöbetin deyişiyle "bekleme cevabı var diye AKLANIR" ama
                //   kanalla ilgisi yoktur.
                // ⚠ Ve bu semantik olarak da DOĞRUSU: mum ZATEN varken tazeleme
                //   olurken oyuncuya çark değil GRAFİK gösterilir; grafiği
                //   söküp çark koymak bilgi KAYBIDIR.
                ZStack {
                    Color.clear.frame(height: boy)
                    ProgressView()
                        .tint(Color.rdlKazancCH)
                }
            } else if marketVM.candles.isEmpty {
                // 🔴 SONSUZ ÇARK (2026-09-14, Market dirilişinde ekranda görüldü).
                //
                // Eski koşul `isLoading || candles.isEmpty` İKİ AYRI HÂLİ
                // birleştiriyordu:
                //   · yükleniyor              → çark DOĞRU
                //   · yüklendi, veri GELMEDİ  → çark YALAN
                // İkincisinde oyuncu sonsuza kadar dönen bir çark görüyordu ve
                // "birazdan gelir" sanıyordu. Aracın BAŞARISIZLIĞI, başarısıyla
                // AYNI ŞEKLE sahipti — bu deponun 1 numaralı dersi.
                //
                // ⚠ `lastError` boş olabilir: sunucu 200 dönüp BOŞ liste
                //   verdiğinde hata yoktur, veri de yoktur. O hâlin kendi
                //   cümlesi olmalı; hata ekranı yeniden-dene düğmesini zaten
                //   taşıyor ve mesaj uydurma değil, DURUMU söylüyor.
                ChartErrorView(
                    message: AppLocale.t("chart.empty.noData"),
                    onRetry: { startFetching() }
                )
                .frame(height: boy)
            } else {
                PriceLineChart(
                    symbol: "\(selectedSymbol)USDT",
                    interval: selectedTime,
                    yukseklik: yukseklik
                )
                .frame(height: boy)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(6))
        .task(id: "\(selectedSymbol)|\(selectedTime)") {
            startFetching()
        }
    }

    private func startFetching() {
        marketVM.start(
            symbol: "\(selectedSymbol)USDT",
            interval: selectedTime,
            forceRefresh: true,
            sahip: sahip
        )
    }
}
