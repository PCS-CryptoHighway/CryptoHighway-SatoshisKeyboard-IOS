//
//  TradingChart.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI
import LightweightCharts

private typealias LCLayoutOptions   = LayoutOptions
private typealias LCGridOptions     = GridOptions
private typealias LCGridLineOptions = GridLineOptions
private typealias LCPriceScaleOpts  = PriceScaleOptions
private typealias LCTimeScaleOpts   = TimeScaleOptions
private typealias LCChartOptions    = ChartOptions

private let tzOffset = TimeInterval(TimeZone.current.secondsFromGMT())

struct TradingChart: UIViewRepresentable {
    let candles: [Candle]
    let symbol: String
    let interval: String
    /// 2026-05-03 — Coin-specific tint. Pro tab tint'iyle uyumlu:
    /// BTC #F7931A (orange), ETH #627EEA (blue), SOL #9945FF (purple).
    /// Default brand teal — coin atanmamışsa eski renk korunur.
    var tintHex: String = "#33FFEB"

    /// Hex (#RRGGBB) → "rgba(r, g, b, a)" — Lightweight Charts color format.
    // i18n:[K-BLOK] — OYUNCU METNİ DEĞİL: döndürülen dizeler WKWebView'e
    // giden CSS renk değeridir (`rgba(...)`). Kapı "≥4 kelimelik ham cümle"
    // gördüğü için sayıyordu; çevrilecek tek kelime yok ve çevrilirse GRAFİK
    // BOZULUR. ⚠ Mühür fonksiyonun ÜSTÜNDE durur — içeriden konulduğunda blok
    // ilk `return`de kapanıyor ve ikinci dize kapsam dışı kalıyordu (ölçüldü).
    static func rgba(hex: String, alpha: Double) -> String {
        let h = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard h.count == 6,
              let r = UInt8(h.prefix(2), radix: 16),
              let g = UInt8(h.dropFirst(2).prefix(2), radix: 16),
              let b = UInt8(h.suffix(2), radix: 16) else {
            return "rgba(51, 255, 235, \(alpha))"
        }
        return "rgba(\(r), \(g), \(b), \(alpha))"
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> LightweightCharts {
        var options = LCChartOptions()
        options.layout = LCLayoutOptions(
            background: .solid(color: "#00000000"),
            textColor: "#4A5568"
        )
        options.grid = LCGridOptions(
            verticalLines: LCGridLineOptions(color: "#1E2030"),
            horizontalLines: LCGridLineOptions(color: "#1E2030")
        )
        options.rightPriceScale = LCPriceScaleOpts(
            autoScale: true,
            mode: .logarithmic,
            borderVisible: false
        )
        options.timeScale = LCTimeScaleOpts(borderVisible: false, timeVisible: true)

        let chart = LightweightCharts(options: options)
        chart.backgroundColor = .clear
        chart.clearWebViewBackground()
        chart.loadDelegate = context.coordinator
        context.coordinator.pendingCandles = candles
        context.coordinator.currentInterval = interval
        context.coordinator.pendingTint = tintHex

        return chart
    }

    func updateUIView(_ uiView: LightweightCharts, context: Context) {
        let coordinator = context.coordinator
        coordinator.currentInterval = interval

        guard coordinator.isLoaded else {
            coordinator.pendingCandles = candles
            coordinator.pendingTint = tintHex
            return
        }

        // 2026-05-03 — Tint diff: coin değişince series rengi de değişsin
        // (Pro tab tint'iyle uyumlu). applyOptions runtime'da renkleri günceller.
        if tintHex != coordinator.lastTint {
            coordinator.applyTint(tintHex)
            coordinator.lastTint = tintHex
        }

        let keyChanged = symbol != coordinator.lastSymbol || interval != coordinator.lastInterval
        if keyChanged {
            // 2026-05-07 — Coin geçişinde candles henüz fetch edilmediyse
            // (boş array) Lightweight Charts setData([]) çağrısında price
            // scale'i RESET ETMİYOR; eski coin'in Y-axis range'i korunuyor
            // (ETH $2300 axis BTC sayfasında görünüyor). Çözüm: candles
            // boşken lastSymbol/Interval'ı GÜNCELLEMEYIP setData skip et —
            // bir sonraki render'da (candles dolduğunda) keyChanged hâlâ
            // true olur, setData tetiklenir, autoScale yeni coin range'ine
            // snap eder.
            guard !candles.isEmpty else {
                return
            }
            coordinator.setData(candles: candles)
            coordinator.lastCount = candles.count
            coordinator.lastCandle = candles.last
            coordinator.lastSymbol = symbol
            coordinator.lastInterval = interval
            return
        }

        if candles.count != coordinator.lastCount {
            coordinator.setData(candles: candles)
            coordinator.lastCount = candles.count
        } else if let last = candles.last, last != coordinator.lastCandle {
            coordinator.updateLast(candle: last)
        }
        coordinator.lastCandle = candles.last
    }

    class Coordinator: LightweightChartsDelegate {
        var series: AreaSeries?
        var isLoaded = false
        var pendingCandles: [Candle] = []
        var pendingTint: String = "#33FFEB"
        var lastCount: Int = 0
        var lastCandle: Candle?
        var lastSymbol: String = ""
        var lastInterval: String = ""
        var lastTint: String = ""
        weak var chartRef: LightweightCharts?
        var currentInterval: String = ""

        func lightweightChartsDidLoad(_ lightweightCharts: LightweightCharts) {
            isLoaded = true
            chartRef = lightweightCharts

            series = lightweightCharts.addAreaSeries(options: AreaSeriesOptions(
                topColor: ChartColor(rawValue: TradingChart.rgba(hex: pendingTint, alpha: 0.3)),
                bottomColor: ChartColor(rawValue: TradingChart.rgba(hex: pendingTint, alpha: 0.0)),
                lineColor: ChartColor(rawValue: pendingTint),
                lineWidth: .two
            ))
            lastTint = pendingTint

            setData(candles: pendingCandles)
            lastCount = pendingCandles.count
            lastCandle = pendingCandles.last
        }

        func applyTint(_ hex: String) {
            var opts = AreaSeriesOptions()
            opts.topColor = ChartColor(rawValue: TradingChart.rgba(hex: hex, alpha: 0.3))
            opts.bottomColor = ChartColor(rawValue: TradingChart.rgba(hex: hex, alpha: 0.0))
            opts.lineColor = ChartColor(rawValue: hex)
            series?.applyOptions(options: opts)
        }

        func setData(candles: [Candle]) {
            series?.setData(data: candles.map {
                AreaData(time: .utc(timestamp: $0.openTime + tzOffset), value: $0.close)
            })
            // Interval değişince yeni candle aralığı eski zoom'a sığmıyordu;
            // sadece "ALL"da fitContent yapılıyordu. Her setData çağrısında
            // zoom yeni veriye uyarlanır → kullanıcı interval seçer seçmez
            // chart anlık görsel olarak yenilenir.
            chartRef?.timeScale().fitContent()
        }

        func updateLast(candle: Candle) {
            series?.update(bar: AreaData(
                time: .utc(timestamp: candle.openTime + tzOffset),
                value: candle.close
            ))
        }

        func lightweightCharts(_ lightweightCharts: LightweightCharts, didFailLoadWithError error: Error) {
            // TradingChart load error
        }
    }
}
