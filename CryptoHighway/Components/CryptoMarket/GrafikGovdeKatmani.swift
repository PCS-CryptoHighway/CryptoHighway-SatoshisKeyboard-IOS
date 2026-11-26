import Charts
import SwiftUI

/// #440 ikinci aşama — serinin GÖVDESİ: canlı tikin değiştirmediği noktalar ve ızgara çizgileri, ayrı bir `Chart`ta,
/// canlı grafiğin (`PriceLineChart`) tam altında. Tik animasyonu (`.animation(veriHareketi, value: son kapanış)`) bu
/// katmana UZANMAZ: tikte gövde bir kez kurulur, 0,22 sn boyunca her karede yeniden kurulmaz. Gövdeyi GERÇEKTEN değiştiren
/// olaylar (yeni mum, ölçek, yön rengi, dolgunun başı) burada da aynı hareketle akar; pencere değişimi animasyonsuz.
/// Eksenler canlı grafiğin İKİZİ (aynı işaretler, aynı sözler — burada görünmez): iki `Chart`ın çizim alanı üst üste oturur.
struct GrafikGovdeKatmani: View {
    let govde: [Candle]
    let mumSayisi: Int
    let sonKapanis: Double?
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
    let sozlu: Set<Date>
    let xLabelFormat: Date.FormatStyle
    let bantEni: CGFloat
    let dil: SKParaDili
    let eksenHane: Int
    let cizimAlaniBoyu: CGFloat
    let eksenSozMurekkebi: CGFloat
    let eksenSozBoyu: CGFloat
    let sozsuzCentik: CGFloat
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
            AxisMarks(values: ticks) { v in
                AxisGridLine()
                if let d: Date = v.as(Date.self), sozlu.contains(d) {
                    AxisTick().foregroundStyle(Color.clear)
                    AxisValueLabel { Text(verbatim: xLabelFormat.format(d)).fixedSize().hidden().frame(width: 0) }
                } else {
                    AxisTick(length: sozsuzCentik).foregroundStyle(Color.clear)
                }
            }
        }
        .chartYAxis {
            AxisMarks(position: .trailing, values: .automatic) { v in
                AxisGridLine()
                AxisTick().foregroundStyle(Color.clear)
                if let val: Double = v.as(Double.self) {
                    let ortulu: Bool = SKGrafikEksenIsaretleri.fiyatEtiketiOrter(deger: val, fiyat: sonKapanis, aralik: yDomain.upperBound - yDomain.lowerBound,
                                                                                 cizimBoyu: Double(cizimAlaniBoyu), sozBoyu: Double(eksenSozMurekkebi),
                                                                                 etiketBoyu: Double(eksenSozBoyu + 2 * PriceLineChart.fiyatEtiketiDikeyPayi))
                    AxisValueLabel {
                        ZStack(alignment: .leading) {
                            Color.clear
                                .frame(width: bantEni, height: 0)
                            if !ortulu {
                                Text(SKSayi.eksen(val, dil: dil, hane: eksenHane)).hidden()
                            }
                        }
                        .accessibilityHidden(true)
                    }
                        .font(.caption2)
                }
            }
        }
        .frame(width: en, height: boy)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
