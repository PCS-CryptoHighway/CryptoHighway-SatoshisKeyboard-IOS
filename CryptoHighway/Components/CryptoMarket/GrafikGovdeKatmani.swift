import Charts
import SwiftUI

/// #440 ikinci aşama — serinin GÖVDESİ: canlı tikin değiştirmediği noktalar ve ızgara çizgileri, ayrı bir `Chart`ta,
/// canlı grafiğin (`PriceLineChart`) çizim alanının tam altında. Tik animasyonu (`.animation(veriHareketi, value: son
/// kapanış)`) bu katmana UZANMAZ ve katman son kapanışı hiç OKUMAZ: tikte girdileri aynı kalır (`Equatable`), gövde yeniden
/// kurulmaz. Gövdeyi GERÇEKTEN değiştiren olaylar (yeni mum, ölçek, yön rengi, dolgunun başı) burada da aynı hareketle
/// akar; pencere değişimi animasyonsuz. Eksen sözü / çentiği taşımaz (onlar canlı grafikte): çizim alanı çerçevesinin
/// tamamıdır, çerçeve canlı grafiğin ölçülen çizim alanıdır; ızgara aynı işaretlerden (`ticks`, fiyatta `.automatic`).
struct GrafikGovdeKatmani: View, Equatable {
    let govde: [Candle]
    let mumSayisi: Int
    let domain: ClosedRange<Date>
    let yDomain: ClosedRange<Double>
    let yMin: Double
    let pad: Double
    let renk: Color
    let dolguUstu: Double
    let maskeSolu: Date
    let govdeSonu: Date
    let veriHareketi: Animation?
    let ticks: [Date]
    let en: CGFloat
    let boy: CGFloat

    var body: some View {
        Chart {
            seriesContent(items: govde, yMin: yMin, pad: pad, renk: renk, dolguUstu: dolguUstu)
                .mask { RectangleMark(xStart: .value("Time", maskeSolu), xEnd: .value("Time", govdeSonu)) }
        }
        .chartXScale(domain: domain)
        .chartYScale(domain: yDomain)
        .animation(nil, value: domain)
        .animation(veriHareketi, value: mumSayisi)
        .animation(veriHareketi, value: yDomain)
        .animation(veriHareketi, value: renk)
        .animation(veriHareketi, value: dolguUstu)
        .chartXAxis {
            AxisMarks(values: ticks) { _ in
                AxisGridLine()
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic) { _ in
                AxisGridLine()
            }
        }
        .frame(width: en, height: boy)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
