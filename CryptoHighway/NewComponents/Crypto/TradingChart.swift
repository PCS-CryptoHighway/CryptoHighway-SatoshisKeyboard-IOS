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
    let isLineChart: Bool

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
        context.coordinator.pendingIsLine = isLineChart
        context.coordinator.currentInterval = interval

        return chart
    }

    func updateUIView(_ uiView: LightweightCharts, context: Context) {
        let coordinator = context.coordinator
        coordinator.currentInterval = interval

        guard coordinator.isLoaded else {
            coordinator.pendingCandles = candles
            coordinator.pendingIsLine = isLineChart
            return
        }

        if isLineChart != coordinator.currentIsLine {
            coordinator.switchSeries(on: uiView, isLine: isLineChart, candles: candles)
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
        enum ActiveSeries {
            case candle(CandlestickSeries)
            case area(AreaSeries)
        }

        var activeSeries: ActiveSeries?
        var currentIsLine: Bool = false
        var pendingIsLine: Bool = false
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
            addSeries(on: lightweightCharts, isLine: pendingIsLine)
            setData(candles: pendingCandles)
            lastCount = pendingCandles.count
            lastCandle = pendingCandles.last
        }

        func addSeries(on chart: LightweightCharts, isLine: Bool) {
            if isLine {
                let series = chart.addAreaSeries(options: AreaSeriesOptions(
                    topColor: "rgba(51, 255, 235, 0.3)",
                    bottomColor: "rgba(51, 255, 235, 0.0)",
                    lineColor: "#33FFEB",
                    lineWidth: .two
                ))
                activeSeries = .area(series)
            } else {
                let series = chart.addCandlestickSeries(options: CandlestickSeriesOptions(
                    upColor: "#4CAF50",
                    downColor: "#F44336",
                    borderVisible: false,
                    wickUpColor: "#4CAF50",
                    wickDownColor: "#F44336"
                ))
                activeSeries = .candle(series)
            }
            currentIsLine = isLine
        }

        func switchSeries(on chart: LightweightCharts, isLine: Bool, candles: [Candle]) {
            switch activeSeries {
            case .candle(let s): chart.removeSeries(seriesApi: s)
            case .area(let s):   chart.removeSeries(seriesApi: s)
            case nil: break
            }
            activeSeries = nil
            addSeries(on: chart, isLine: isLine)
            setData(candles: candles)
            lastCount = candles.count
            lastCandle = candles.last
        }

        func setData(candles: [Candle]) {
            switch activeSeries {
            case .candle(let s):
                s.setData(data: candles.map {
                    CandlestickData(time: .utc(timestamp: $0.openTime + tzOffset), open: $0.open, high: $0.high, low: $0.low, close: $0.close)
                })
            case .area(let s):
                s.setData(data: candles.map {
                    AreaData(time: .utc(timestamp: $0.openTime + tzOffset), value: $0.close)
                })
            case nil: break
            }
            if currentInterval == "ALL" {
                chartRef?.timeScale().fitContent()
            }
        }

        func updateLast(candle: Candle) {
            switch activeSeries {
            case .candle(let s):
                s.update(bar: CandlestickData(
                    time: .utc(timestamp: candle.openTime + tzOffset),
                    open: candle.open, high: candle.high, low: candle.low, close: candle.close
                ))
            case .area(let s):
                s.update(bar: AreaData(
                    time: .utc(timestamp: candle.openTime + tzOffset),
                    value: candle.close
                ))
            case nil: break
            }
        }

        func lightweightCharts(_ lightweightCharts: LightweightCharts, didFailLoadWithError error: Error) {
            print("TradingChart load error: \(error)")
        }
    }
}
