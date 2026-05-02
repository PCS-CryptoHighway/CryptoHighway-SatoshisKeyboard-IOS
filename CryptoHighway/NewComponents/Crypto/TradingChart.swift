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

        return chart
    }

    func updateUIView(_ uiView: LightweightCharts, context: Context) {
        let coordinator = context.coordinator
        coordinator.currentInterval = interval

        guard coordinator.isLoaded else {
            coordinator.pendingCandles = candles
            return
        }

        let keyChanged = symbol != coordinator.lastSymbol || interval != coordinator.lastInterval
        if keyChanged {
            coordinator.lastCount = 0
            coordinator.lastSymbol = symbol
            coordinator.lastInterval = interval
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
        var lastCount: Int = 0
        var lastCandle: Candle?
        var lastSymbol: String = ""
        var lastInterval: String = ""
        weak var chartRef: LightweightCharts?
        var currentInterval: String = ""

        func lightweightChartsDidLoad(_ lightweightCharts: LightweightCharts) {
            isLoaded = true
            chartRef = lightweightCharts

            series = lightweightCharts.addAreaSeries(options: AreaSeriesOptions(
                topColor: "rgba(51, 255, 235, 0.3)",
                bottomColor: "rgba(51, 255, 235, 0.0)",
                lineColor: "#33FFEB",
                lineWidth: .two
            ))

            setData(candles: pendingCandles)
            lastCount = pendingCandles.count
            lastCandle = pendingCandles.last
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
