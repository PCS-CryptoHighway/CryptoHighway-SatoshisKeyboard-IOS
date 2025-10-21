import SwiftUI
import Charts

struct PriceLineChart: View {
    let symbol: String
    let interval: String
    let backfillLimit: Int
    
    @EnvironmentObject private var vm: BinanceViewModel
    @State private var hoveredIndex: Int? = nil
    @State private var annotationAlignment: Alignment = .leading
    
    var body: some View {
        let closes = vm.candles.map(\.close)
        let yMin   = (closes.min() ?? 0)
        let yMax   = (closes.max() ?? 1)
        let pad    = max((yMax - yMin) * 0.05, yMax * 0.0001)
        
        let endDate   = vm.candles.last?.day ?? Date()
        let span      = visibleSeconds(for: interval)
        let startDate = endDate.addingTimeInterval(-span)
        let ticks     = fixedTicks(start: startDate, end: endDate, count: 6)
        let fmt       = labelFormat(for: interval)

        // Y ekseni ve tooltip için sayı formatı
        let frac = priceFractionDigits(min: yMin, max: yMax)
        let yNumberFormat: FloatingPointFormatStyle<Double> =
            .number.precision(.fractionLength(frac)).grouping(.never)
        
        HStack {
            if vm.candles.count < 2 {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.colorBackgroundDark.opacity(0.6))
                    .frame(width: normalizeWidth(360), height: normalizeHeight(260))
            } else {
                Chart(vm.candles, id: \.openTime) { item in
                    // Çizgi
                    LineMark(
                        x: .value("Time", item.day),
                        y: .value("Close", item.close)
                    )
                    .interpolationMethod(.catmullRom) // istersen .linear yapabilirsin
                    .lineStyle(.init(lineWidth: 2))
                    .foregroundStyle(Color.colorPrimary2)
                    
                    // Alan dolgusu
                    AreaMark(
                        x: .value("Time", item.day),
                        yStart: .value("Base", yMin - pad),
                        yEnd: .value("Close", item.close)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.colorPrimary2.opacity(0.28), .clear],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    
                    // Hover göstergeleri (index tabanlı)
                    if let i = hoveredIndex, i < vm.candles.count {
                        let h = vm.candles[i]
                        RuleMark(x: .value("Time", h.day))
                            .lineStyle(.init(lineWidth: 1, dash: [2,2]))
                            .foregroundStyle(Color.colorTextDark.opacity(0.5))
                        
                        PointMark(
                            x: .value("Time", h.day),
                            y: .value("Close", h.close)
                        )
                        .symbolSize(22)
                        .foregroundStyle(Color.colorPrimary1)
                        .annotation(position: .automatic, alignment: annotationAlignment) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(h.close, format: yNumberFormat).font(.caption).bold()
                                Text(h.day, format: labelFormat(for: interval)).font(.caption2).opacity(0.8)
                            }
                            .padding(6)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
                .chartXScale(domain: startDate...endDate)
                .chartYScale(domain: (yMin - pad)...(yMax + pad))
                .transaction { $0.animation = nil }
                .chartXAxis {
                    AxisMarks(values: ticks) { v in
                        AxisGridLine()
                        AxisTick().foregroundStyle(Color.colorTextDark)
                        AxisValueLabel {
                            if let d = v.as(Date.self) { Text(d, format: fmt) }
                        }.foregroundStyle(Color.colorTextDark)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .trailing, values: .automatic(desiredCount: 6)) { v in
                        AxisGridLine()
                        AxisTick().foregroundStyle(Color.colorTextDark)
                        if let val = v.as(Double.self) {
                            AxisValueLabel { Text(val, format: yNumberFormat) }
                                .foregroundStyle(Color.colorTextDark)
                                .font(.caption2)
                        }
                    }
                }
                .chartOverlay { proxy in
                    GeometryReader { geo in
                        let plot = geo[proxy.plotAreaFrame]
                        
                        Rectangle()
                            .fill(.clear)
                            .contentShape(Rectangle())
                            .gesture(
                                DragGesture(minimumDistance: 0)
                                    .onChanged { value in
                                        guard plot.contains(value.location) else {
                                            hoveredIndex = nil
                                            return
                                        }
                                        // X -> Date
                                        if let date: Date = proxy.value(atX: value.location.x),
                                           let idx = nearestIndex(to: date, in: vm.candles) {
                                            hoveredIndex = idx
                                            // Tooltip hizası
                                            let xPos = proxy.position(forX: vm.candles[idx].day) ?? value.location.x
                                            annotationAlignment = (xPos > plot.midX) ? .trailing : .leading
                                        }
                                    }
                                    .onEnded { _ in
                                        hoveredIndex = nil
                                    }
                            )
                    }
                }
                .frame(width: normalizeWidth(360), height: normalizeHeight(260))
            }
        }
        .task(id: "\(symbol)|\(interval)|\(backfillLimit)") {
            hoveredIndex = nil
            vm.stop()
            vm.start(symbol: symbol, interval: interval, backfillLimit: backfillLimit)
        }
        .onDisappear { vm.stop() }
    }
}

// MARK: - Yardımcılar

private func nearestIndex(to date: Date, in series: [Candle]) -> Int? {
    guard !series.isEmpty else { return nil }
    var lo = 0, hi = series.count
    while lo < hi {
        let mid = (lo + hi) >> 1
        if series[mid].day < date { lo = mid + 1 } else { hi = mid }
    }
    if lo == 0 { return 0 }
    if lo == series.count { return series.count - 1 }
    let a = series[lo-1], b = series[lo]
    return abs(a.day.timeIntervalSince(date)) <= abs(b.day.timeIntervalSince(date)) ? (lo-1) : lo
}

private func fixedTicks(start: Date, end: Date, count: Int = 5) -> [Date] {
    guard count > 1 else { return [end] }
    let total = end.timeIntervalSince(start)
    let step = total / Double(count - 1)
    return (0..<count).map { i in start.addingTimeInterval(Double(i) * step) }
}

private func visibleSeconds(for interval: String) -> TimeInterval {
    switch interval {
    case "1s":  return 5 * 60
    case "1m":  return 30 * 60
    case "3m":  return 1.5 * 60 * 60
    case "5m":  return 2.5 * 60 * 60
    case "30m": return 15 * 60 * 60
    case "1h":  return 2 * 24 * 60 * 60
    case "2h":  return 4 * 24 * 60 * 60
    case "6h":  return 12 * 24 * 60 * 60
    case "8h":  return 16 * 24 * 60 * 60
    case "12h": return 24 * 24 * 60 * 60
    case "3d":  return 3 * 24 * 24 * 60 * 60
    case "1w":  return 4 * 24 * 24 * 60 * 60
    case "1M":  return 16 * 24 * 24 * 60 * 60
    default:    return 5 * 60
    }
}

private extension Date.FormatStyle {
    static var HHmm24: Date.FormatStyle {
        .dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits)
    }
    static var ddMMM: Date.FormatStyle {
        .dateTime.day().month(.abbreviated)
    }
    static var MMMYYYY: Date.FormatStyle {
        .dateTime.month(.abbreviated).year()
    }
}

private func labelFormat(for interval: String) -> Date.FormatStyle {
    switch interval {
    case "1s","1m","3m","5m","30m": return .HHmm24
    case "1h","2h","6h","8h","12h": return .ddMMM
    case "3d","1w":                 return .ddMMM
    case "1M":                      return .MMMYYYY
    default:                        return .HHmm24
    }
}

private func priceFractionDigits(min: Double, max: Double) -> Int {
    if max < 0.0001 { return 8 }
    if max < 0.01   { return 6 }
    if max < 1      { return 4 }
    return 4
}

//#Preview {
//    PriceLineChart(symbol: "XRPUSDT", interval: "1s", backfillLimit: 100)
//        .preferredColorScheme(.dark)
//}
