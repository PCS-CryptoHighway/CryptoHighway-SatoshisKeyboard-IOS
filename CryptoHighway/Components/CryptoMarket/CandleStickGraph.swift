import Charts
import SwiftUI

// MARK: - Public Chart

struct PriceLineChart: View {
    let symbol: String
    let interval: String
    /// X321 · Y2 — çizim boyu çağıranın çerçevesine eşit olabilir (Piyasa: pencereye sığan boy). `nil` = 260 (ProView aynen).
    /// Sabit 260 Piyasa'nın 250'lik çerçevesinden taşıyordu; küçülen çerçevede eksen etiketleri sonraki içeriğin altında kalırdı.
    var yukseklik: CGFloat? = nil

    private var cizimBoyu: CGFloat { yukseklik ?? normalizeHeight(260) }

    @EnvironmentObject private var marketVM: MarketViewModel

    // Domain kontrolü
    @State private var domainStart: Date = Date().addingTimeInterval(-15)
    @State private var domainEnd: Date = Date()
    @State private var isLiveFollowing: Bool = true

    // Inspect (uzun basılı tut)
    @State private var isInspecting: Bool = false
    @State private var hoveredIndex: Int? = nil
    @State private var annotationAlignment: Alignment = .leading
    @State private var annPos: AnnotationPosition = .automatic

    // Pan / zoom state
    @State private var lastDragX: CGFloat = 0

    var body: some View {
        // -- Basit sabitler: type-check rahatlatır
        let items: [Candle] = marketVM.candles
        let closes: [Double] = items.map(\.close)
        let yMin: Double = (closes.min() ?? 0)
        let yMax: Double = (closes.max() ?? 1)
        let pad: Double = max((yMax - yMin) * 0.05, yMax * 0.0001)
        // K6-b (I-K6-9): eksende hane GRAFİK BAŞINA sabit — son kapanışın
        // `fiyatBasamagi`; etiket başına değişmez. Ayraç dilden, `$` yok (K6-a).
        let eksenHane: Int = SKSanalDolar.fiyatBasamagi(items.last?.close ?? 0)
        let dil: SKParaDili = AppLocale.paraDili

        // 🔴 YÖN RENGİ (2026-09-14, Reader talebi: "yükseliş/düşüş rengi ve dolgu").
        //
        // Eski hâlde çizgi de dolgu da TEK renkti (`colorTextDark`) ve fiyatın
        // yönü grafikten OKUNMUYORDU. Üstelik renk mantığı zaten vardı:
        // `LivePriceText.color(for:)` yönü renge çeviriyor — ama bu grafik onu
        // `forcedColor: .colorTextDark` ile EZİYORDU.
        //
        // ⚠ RENK İCAT EDİLMEDİ: kanon `Color.swift`te yazılı —
        //   brandGreen #10B981 (buy/long/profit) · brandRed #EF4444 (sell/short/loss).
        // ⚠ YÖN GÖRÜNEN PENCEREDEN TÜRER, tüm seriden değil: oyuncu neye
        //   bakıyorsa onun yönünü okur. Düz ise nötr kalır — uydurma yön yok.
        let gorunen: [Candle] = items.filter { $0.day >= domainStart && $0.day <= domainEnd }
        let yonSerisi: [Candle] = gorunen.count >= 2 ? gorunen : items
        let yonRenk: Color = {
            guard let ilk = yonSerisi.first?.close, let son = yonSerisi.last?.close,
                  ilk != son else { return Color.rdlMetin }
            return son > ilk ? .brandGreen : .brandRed
        }()

        // 🔴 VERİ HAREKETİ — `RDLMotion` tek kapısından geçer, yani oyuncunun
        //    "Varış hareketi" düğmesi ve sistemin "Hareketi Azalt" ayarı
        //    ikisi de BU grafiği de yönetir. Ayrı bir anahtar İCAT EDİLMEDİ.
        let veriHareketi: Animation? = RDLMotion.honest(RDLMotion.reveal)

        let latest: Date = items.last?.day ?? Date()
        let defaultWindow: TimeInterval = defaultWindowSeconds(for: interval)
        let initialStart: Date = latest.addingTimeInterval(-defaultWindow)

        // Önceden hesapla
        let xLabelFormat: Date.FormatStyle = labelFormat(for: interval)
        
        let ticks: [Date] = fixedTicks(
            start: domainStart,
            end: domainEnd,
            count: 6
        )
        let domain: ClosedRange<Date> = domainStart...domainEnd
        let yDomain: ClosedRange<Double> = (yMin - pad)...(yMax + pad)

        return Group {
            // FIX (audit MEDIUM): 'items.count < 0' hiçbir zaman doğru olamaz → boş-durum
            // placeholder'ı asla gösterilmiyordu. Niyet boş veri durumu: items.isEmpty.
            if items.isEmpty {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.rdlKart)
                    .frame(
                        width: normalizeWidth(360),
                        height: cizimBoyu
                    )
            } else {
                Chart {
                    seriesContent(items: items, yMin: yMin, pad: pad, renk: yonRenk)
                    if let lastItem = items.last {
                            currentPriceIndicator(symbol: symbol, item: lastItem)
                        }
                    inspectContent(
                        items: items,
                        isInspecting: isInspecting,
                        hoveredIndex: hoveredIndex,
                        annotationAlignment: annotationAlignment,
                        xLabelFormat: xLabelFormat,
                        annPos: annPos
                    )
                }
                .chartXScale(domain: domain)
                .chartYScale(domain: yDomain)
                // 🔴 ANİMASYON AYRIMI (2026-09-14). Eski hâl
                // `.transaction { $0.animation = nil }` ile HER ŞEYİ
                // donduruyordu — ve bunun HAKLI bir yarısı vardı:
                // parmakla kaydırma/yakınlaştırma sırasında ölçek animasyonlu
                // olursa hareket parmağın ARDINDAN gelir ve gecikme gibi
                // okunur. Ama aynı satır veri değişimini de donduruyordu:
                // fiyat geldiğinde çizgi akmıyor, ZIPLIYORDU.
                //
                // ⇒ İki değişim AYRILDI:
                //     · etki alanı (pan/zoom)  → animasyon YOK, 1:1 parmak
                //     · veri (yeni kapanış)    → akar
                .animation(nil, value: domainStart)
                .animation(nil, value: domainEnd)
                .animation(veriHareketi, value: items.count)
                .animation(veriHareketi, value: items.last?.close)
                // 🔴 SIMULATED FİLİGRANI (2026-09-14, Apple 3.1.5(a)).
                //    Market ekranı diriltilince `simulated_kapsam_guard` bu
                //    yaprağı yakaladı: canlı fiyat çizen bir grafik, işlemin
                //    SİMÜLE olduğunu söylemeden gösterilemez. Kanonik yardımcı
                //    zaten vardı (`SimulatedChartWatermark`), grafik onu
                //    çağırmıyordu — ölü yüzeyken kimse görmüyordu.
                .simulatedChartWatermark()
                .chartXAxis {
                    AxisMarks(values: ticks) { v in
                        AxisGridLine()
                        AxisTick().foregroundStyle(Color.rdlMetin)
                        if let d: Date = v.as(Date.self) {
                            AxisValueLabel { Text(verbatim: xLabelFormat.format(d)) }   // X360: hazır metin — `Text(_:format:)` biçimin yerelini ortamın (cihaz) yereliyle ezer
                                .foregroundStyle(Color.rdlMetin)
                        }
                    }
                }
                .chartYAxis {
                    AxisMarks(
                        position: .trailing,
                        values: .automatic
                    ) { v in
                        AxisGridLine()
                        AxisTick().foregroundStyle(Color.rdlMetin)
                        if let val: Double = v.as(Double.self) {
                            AxisValueLabel { Text(SKSayi.eksen(val, dil: dil, hane: eksenHane))
                            }
                                .foregroundStyle(Color.rdlSoluk)
                                .font(.caption2)
                        }
                    }
                }
                .chartOverlay { proxy in
                    OverlayGestureView(
                        proxy: proxy,
                        isInspecting: $isInspecting,
                        hoveredIndex: $hoveredIndex,
                        annotationAlignment: $annotationAlignment,
                        domainStart: $domainStart,
                        domainEnd: $domainEnd,
                        isLiveFollowing: $isLiveFollowing,
                        lastDragX: $lastDragX,
                        items: items,
                        dataBounds: marketVM.candlesBounds,
                        interval: interval,
                        onAnnotationPositionChange: { pos in self.annPos = pos }
                    )
                }
                .overlay(alignment: .topTrailing) {
                    if !isLiveFollowing {
                        Button {
                            hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
                            snapToLive(
                                latest: items.last?.day,
                                window: defaultWindow
                            )
                        } label: {
                            Text("LIVE")
                                .font(.caption).bold()
                                .padding(.horizontal, 8).padding(.vertical, 4)
                                .background(.ultraThinMaterial, in: Capsule())
                                .skTekSatir()
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                        .padding(8)
                    }
                }
                .frame(width: normalizeWidth(360), height: cizimBoyu)
                .onChange(of: marketVM.candles.count) { _, _ in
                    guard isLiveFollowing, let last = items.last?.day else {
                        return
                    }
                    domainEnd = last
                    domainStart = last.addingTimeInterval(
                        -defaultWindowSeconds(for: interval)
                    )
                }
                .task(id: "\(symbol)|\(interval)") {
                    // reset
                    hoveredIndex = nil
                    isInspecting = false
                    isLiveFollowing = true

                    // X310 · G25 — mum çekmenin TEK sahibi `MarketChartSection`.
                    // Burada da `marketVM.start` vardı: `start` mumları boşaltır →
                    // bölüm çarka döner, bu grafik söküldü → cevap gelince grafik
                    // yeniden doğar → `.task` yine `start` → sonsuz döngü (sunucu
                    // günlüğü 23:08 · 23:18: saniyede ~20 `/market/chart`, sonra
                    // 429; ekranda hiç bitmeyen çark).

                    domainEnd = latest
                    domainStart = initialStart
                }
                //                .onDisappear { marketVM.stop() }
            }
        }
    }

    // Canlıya dön
    private func snapToLive(latest: Date?, window: TimeInterval) {
        guard let last = latest else { return }
        domainEnd = last
        domainStart = last.addingTimeInterval(-window)
        isLiveFollowing = true
    }
}

// --- ChartContent helper'ları: (View değil!) ---

@ChartContentBuilder
private func currentPriceIndicator(
    symbol: String,
    item: Candle
) -> some ChartContent {
    // 1. Yatay Kesikli Çizgi
    RuleMark(y: .value("Current Price", item.close))
        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
        .foregroundStyle(Color.rdlSoluk)
        
        .annotation(position: .trailing, alignment: .leading) {
            LivePriceText(
                symbol: symbol,
                font: .caption2.bold(),
                forcedColor: Color.rdlMetin
            )
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.rdlGirdi)
            )
        }

    PointMark(
        x: .value("Time", item.day),
        y: .value("Close", item.close)
    )
    .symbolSize(8)
    .foregroundStyle(Color.rdlMetin.opacity(0.5 ))
}

@ChartContentBuilder
private func seriesContent(
    items: [Candle],
    yMin: Double,
    pad: Double,
    /// Serinin YÖNÜ — çağıran türetir (görünen pencereden). Grafik rengi
    /// icat etmez, kanondan (`brandGreen`/`brandRed`) gelir; düzde nötr.
    renk: Color
) -> some ChartContent {
    ForEach(items, id: \.openTime) { item in
        LineMark(
            x: .value("Time", item.day),
            y: .value("Close", item.close)
        )
        .interpolationMethod(.catmullRom)
        .lineStyle(.init(lineWidth: 2))
        .foregroundStyle(renk)

        AreaMark(
            x: .value("Time", item.day),
            yStart: .value("Base", yMin - pad),
            yEnd: .value("Close", item.close)
        )
        .interpolationMethod(.catmullRom)
        .foregroundStyle(
            LinearGradient(
                colors: [
                    renk.opacity(0.22),
                    renk.opacity(0),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

@ChartContentBuilder
private func inspectContent(
    items: [Candle],
    isInspecting: Bool,
    hoveredIndex: Int?,
    annotationAlignment: Alignment,
    xLabelFormat: Date.FormatStyle,
    annPos: AnnotationPosition
) -> some ChartContent {
    if isInspecting, let i = hoveredIndex, i < items.count {
        let h = items[i]

        RuleMark(x: .value("Time", h.day))
            .lineStyle(.init(lineWidth: 1, dash: [2, 2]))
            .foregroundStyle(Color.rdlSoluk)

        PointMark(
            x: .value("Time", h.day),
            y: .value("Close", h.close)
        )
        .symbolSize(22)
        .foregroundStyle(Color.rdlAmberCH)
        .annotation(position: annPos, alignment: annotationAlignment) {
            VStack(alignment: .leading, spacing: 2) {
                // X360: uygulama dilinde (TR «16.11.2026» · EN «11/16/2026»); hazır metin, ortamın yereli ezmez.
                Text(verbatim: SKGrafikEksenBicimi.notTarihi(SKEksenJS.yerel(AppLocale.paraDili)).format(h.day))
                    .font(.caption).bold()
                Text(formattedPrice(h.close, dil: AppLocale.paraDili))  // close
                    .font(.caption)
                Text(
                    // K6 (I-K6-9): sayı cihaz bölgesinden değil uygulama dilinden;
                    // "Volume:" sabit EN etiketi yerine mevcut dizgi anahtarı.
                    String(format: AppLocale.t("market.vol"),
                           SKSayi.sayi(h.volume, hane: 0...2, dil: AppLocale.paraDili))
                )  // volume
                .font(.caption2).opacity(0.85)
            }
            .padding(6)
            .background(
                RoundedRectangle(cornerRadius: 6).foregroundStyle(
                    Color.rdlSolukIkincil
                )
            )
        }
    }
}

// MARK: - Overlay & Gestures (ayrı bir View, generics sade)

private struct OverlayGestureView: View {
    let proxy: ChartProxy

    @Binding var isInspecting: Bool
    @Binding var hoveredIndex: Int?
    @Binding var annotationAlignment: Alignment
    @Binding var domainStart: Date
    @Binding var domainEnd: Date
    @Binding var isLiveFollowing: Bool
    @Binding var lastDragX: CGFloat
    @GestureState private var dragStartTime: Date? = nil
    @State private var dragStartLocation: CGPoint = .zero

    let items: [Candle]
    let dataBounds: ClosedRange<Date>?
    let interval: String

    var onAnnotationPositionChange: ((AnnotationPosition) -> Void)?

    var body: some View {
        GeometryReader { geo in
            let plot: CGRect = geo[proxy.plotFrame!]

            Rectangle()
                .fill(.clear)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            // İlk dokunuş - zamanı ve konumu kaydet
                            if dragStartTime == nil {
                                dragStartLocation = drag.startLocation
                            }

                            // Kullanıcı ne kadar süre basılı tutuyor?
                            let pressDuration = Date().timeIntervalSince(
                                dragStartTime ?? Date()
                            )

                            // Başlangıçtan ne kadar hareket etti?
                            let totalMovement = sqrt(
                                pow(drag.location.x - dragStartLocation.x, 2)
                                    + pow(
                                        drag.location.y - dragStartLocation.y,
                                        2
                                    )
                            )

                            // Long press koşulu: 0.4+ saniye basılı VE az hareket (<15px)
                            let isLongPress =
                                pressDuration >= 0.4 && totalMovement < 15

                            if isLongPress || isInspecting {
                                // === INSPECT MODE ===
                                if !isInspecting {
                                    isInspecting = true
                                }

                                guard plot.contains(drag.location) else {
                                    hoveredIndex = nil
                                    return
                                }

                                if let date: Date = proxy.value(
                                    atX: drag.location.x
                                ),
                                    let idx = nearestIndex(to: date, in: items)
                                {
                                    hoveredIndex = idx
                                    let xPos =
                                        proxy.position(forX: items[idx].day)
                                        ?? drag.location.x
                                    annotationAlignment =
                                        (xPos > plot.midX)
                                        ? .trailing : .leading

                                    if let yPos = proxy.position(
                                        forY: items[idx].close
                                    ) {
                                        let isTopHalf = yPos < plot.midY
                                        onAnnotationPositionChange?(
                                            isTopHalf ? .bottom : .top
                                        )
                                    }
                                }
                            } else {
                                // === PAN MODE (normal kaydırma) ===
                                let tiny =
                                    abs(drag.translation.width) < 6
                                    && abs(drag.translation.height) < 6
                                guard !tiny else { return }

                                let width: CGFloat = max(plot.width, 1)
                                let windowSec: TimeInterval =
                                    domainEnd.timeIntervalSince(domainStart)
                                let secPerPoint: TimeInterval =
                                    windowSec / Double(width)
                                let dx: CGFloat =
                                    (drag.translation.width - lastDragX)
                                lastDragX = drag.translation.width
                                shiftDomain(
                                    bySeconds: -Double(dx) * secPerPoint,
                                    dataBounds: dataBounds
                                )
                            }
                        }
                        .updating($dragStartTime) { _, state, _ in
                            if state == nil {
                                state = Date()
                            }
                        }
                        .onEnded { _ in
                            hoveredIndex = nil
                            lastDragX = 0
                            isInspecting = false
                            isLiveFollowing = nearRightEdge(
                                latest: items.last?.day,
                                end: domainEnd
                            )
                        }
                )
                .simultaneousGesture(
                    MagnificationGesture()
                        .onChanged { scale in
                            guard !isInspecting else { return }
                            zoomDomain(
                                scale: scale,
                                anchor: plot.midX,
                                proxy: proxy,
                                plot: plot,
                                dataBounds: dataBounds
                            )
                        }
                        .onEnded { _ in
                            isLiveFollowing = nearRightEdge(
                                latest: items.last?.day,
                                end: domainEnd
                            )
                        }
                )
        }
    }

    // MARK: - Domain helpers (burada local kopyaları var)

    private func shiftDomain(
        bySeconds delta: TimeInterval,
        dataBounds: ClosedRange<Date>?
    ) {
        var start = domainStart.addingTimeInterval(delta)
        var end = domainEnd.addingTimeInterval(delta)

        if let b = dataBounds {
            if start < b.lowerBound {
                let diff = b.lowerBound.timeIntervalSince(start)
                start.addTimeInterval(diff)
                end.addTimeInterval(diff)
            }
            if end > b.upperBound {
                let diff = end.timeIntervalSince(b.upperBound)
                start.addTimeInterval(-diff)
                end.addTimeInterval(-diff)
            }
        }
        domainStart = start
        domainEnd = end
        isLiveFollowing = false
    }

    private func zoomDomain(
        scale: CGFloat,
        anchor: CGFloat,
        proxy: ChartProxy,
        plot: CGRect,
        dataBounds: ClosedRange<Date>?
    ) {
        let window = domainEnd.timeIntervalSince(domainStart)
        let maxWindow: TimeInterval = defaultWindowSeconds(for: interval)
        let minWindow = maxWindow / 4.0
        var newWindow = window / scale
        newWindow = max(minWindow, min(newWindow, maxWindow))

        if newWindow == window {
            return  // Değişiklik yoksa veya sınıra takıldıysa çık
        }

        let anchorDate: Date = (proxy.value(atX: anchor) as Date?) ?? domainEnd
        let half = newWindow / 2
        var start = anchorDate.addingTimeInterval(-half)
        var end = anchorDate.addingTimeInterval(+half)

        if let b = dataBounds {
            if start < b.lowerBound {
                let diff = b.lowerBound.timeIntervalSince(start)
                start.addTimeInterval(diff)
                end.addTimeInterval(diff)
            }
            if end > b.upperBound {
                let diff = end.timeIntervalSince(b.upperBound)
                start.addTimeInterval(-diff)
                end.addTimeInterval(-diff)
            }
        }
        domainStart = start
        domainEnd = end
    }

    private func nearRightEdge(latest: Date?, end: Date) -> Bool {
        guard let last = latest else { return true }
        return abs(end.timeIntervalSince(last)) < 0.9
    }
}

// MARK: - Utilities

private func nearestIndex(to date: Date, in series: [Candle]) -> Int? {
    guard !series.isEmpty else { return nil }
    var lo = 0
    var hi = series.count
    while lo < hi {
        let mid = (lo + hi) >> 1
        if series[mid].day < date { lo = mid + 1 } else { hi = mid }
    }
    if lo == 0 { return 0 }
    if lo == series.count { return series.count - 1 }
    let a = series[lo - 1]
    let b = series[lo]
    return abs(a.day.timeIntervalSince(date))
        <= abs(b.day.timeIntervalSince(date)) ? (lo - 1) : lo
}

private func fixedTicks(start: Date, end: Date, count: Int = 6) -> [Date] {
    guard count > 1 else { return [end] }
    let total = end.timeIntervalSince(start)
    let step = total / Double(count - 1)
    return (0..<count).map { i in start.addingTimeInterval(Double(i) * step) }
}

private func defaultWindowSeconds(for interval: String) -> TimeInterval {
    switch interval {
    case "1s": return 10 * 60                   // 10 dakika
    case "1m": return 2 * 60 * 60               // 2 saat
    case "1h": return 7 * 24 * 60 * 60          // 7 gün
    case "1D": return 24 * 60 * 60              // 1 gün
    case "7D": return 7 * 24 * 60 * 60          // 7 gün
    case "1M": return 30 * 24 * 60 * 60         // 30 gün
    case "3M": return 90 * 24 * 60 * 60         // 90 gün
    case "1Y": return 365 * 24 * 60 * 60        // 1 yıl
    case "ALL": return 5 * 365 * 24 * 60 * 60   // 5 yıl
    default: return 24 * 60 * 60
    }
}

private func priceNumberFormat(min: Double, max: Double)
    -> FloatingPointFormatStyle<Double>
{
    .number.precision(.fractionLength(priceFractionDigits(min: min, max: max)))
        .grouping(.never)
}

private func priceFractionDigits(min: Double, max: Double) -> Int {
    if max < 0.0001 { return 8 }
    if max < 0.01 { return 6 }
    if max < 1 { return 4 }
    return 2
}

/// X360 (denetim tur 11 § 5) — biçimler uygulama dilinde ve saat 24 saatlik; aynı rolün öteki ekseni `TradingChart`ın
/// kalıbı (LWC `hour12: false` + `SKEksenJS.yerel`). Eskiden yerelsizdi: 12 saatlik cihaz bölgesinde 21:34 «09:34» (AM / PM
/// yok), ay adı cihaz bölgesine göre. Biçimin kendisi saf dosyada (`SKGrafikEksenBicimi`; nöbet swiftc altında koşar).
extension Date.FormatStyle {
    fileprivate static var HHmm24: Date.FormatStyle {
        SKGrafikEksenBicimi.saat(SKEksenJS.yerel(AppLocale.paraDili))
    }
    fileprivate static var ddMMM: Date.FormatStyle {
        SKGrafikEksenBicimi.gunAy(SKEksenJS.yerel(AppLocale.paraDili))
    }
    fileprivate static var MMMYYYY: Date.FormatStyle {
        SKGrafikEksenBicimi.ayYil(SKEksenJS.yerel(AppLocale.paraDili))
    }
}

/// X357 (TF 2017 doğrulama 0be0d890 · Y4) — eksen sözü PENCEREDEN türer (`defaultWindowSeconds`, işaretler de o
/// pencereye dağılır: `fixedTicks`). Eskiden ayrı bir aralık listesiydi ve pencere listesiyle ayrışmıştı: 7GÜN (7 gün)
/// · 3AY (90 gün) · Tümü (5 yıl) `default` saate düşüyor, eksen «21:34 · 07:10 · 16:46» yazıyordu (tarih yok); 1AY
/// (30 gün) altı işarette aynı «Kas 2026»yı yineliyordu. Pencere ≤ 1 gün → saat · ≤ 90 gün → gün + ay · üstü → ay + yıl.
private func labelFormat(for interval: String) -> Date.FormatStyle {
    let pencere = defaultWindowSeconds(for: interval)
    if pencere <= 24 * 60 * 60 { return .HHmm24 }
    if pencere <= 90 * 24 * 60 * 60 { return .ddMMM }
    return .MMMYYYY
}

extension MarketViewModel {
    fileprivate var candlesBounds: ClosedRange<Date>? {
        guard let f = candles.first?.day, let l = candles.last?.day, f <= l
        else { return nil }
        return f...l
    }
}

// MARK: - Preview

#Preview {
    PriceLineChart(symbol: "BTCUSDT", interval: "1D")
        .environmentObject(MarketViewModel())
        .preferredColorScheme(.dark)
}
