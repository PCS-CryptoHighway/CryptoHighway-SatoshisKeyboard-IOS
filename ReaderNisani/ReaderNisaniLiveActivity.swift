//
//  ReaderNisaniLiveActivity.swift
//  ReaderNisani (widget extension)
//
//  K47 — ISLAND NİŞANI ada-yüzü. Göz K39 dilinin küçültülmüşü: flu-ışıklı
//  halo + yatık beyaz çekirdek — pupil/iris YOK ("görünüş evrilmez").
//  Üç HÂL (K40'ta söz verilen durum-nişanı):
//   0 AÇIK  — günün eğitimi tamam: göz tam parlak, doktrin cyan'ı
//   1 YARI  — eğitim bekliyor: göz kısık ve loş
//   2 SOĞUK — zincir kırık: buz tonu (K33 soğuma diliyle akraba)
//  Ada canlı sensör dinleyemez (K40 sınırı) — bu yüzü sadece hâl sürer.
//

import ActivityKit
import SwiftUI
import WidgetKit

private struct NisanGozu: View {
    var mod: Int
    /// Ada hücreleri küçük — boyut çağrı yerinden gelir.
    var cap: CGFloat = 22

    private var renk: Color {
        switch mod {
        case 2: return Color(red: 0.55, green: 0.75, blue: 0.95) // buz
        default: return Color(red: 0.21, green: 0.88, blue: 0.69) // doktrin
        }
    }
    private var guc: Double {
        switch mod {
        case 0: return 1.0
        case 1: return 0.45
        default: return 0.55
        }
    }
    /// YARI hâlde göz KISIK: çekirdek daha basık bir elips.
    private var kirpik: CGFloat { mod == 1 ? 0.55 : 1.0 }

    var body: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(
                    colors: [renk.opacity(0.55 * guc), .clear],
                    center: .center, startRadius: 0, endRadius: cap * 0.5))
            Ellipse()
                .fill(.white.opacity(0.9 * guc))
                .frame(width: cap * 0.42, height: cap * 0.17 * kirpik)
        }
        .frame(width: cap, height: cap)
    }
}

private func halSozu(_ mod: Int) -> String {
    switch mod {
    case 0: return "THE EYE IS OPEN."
    case 1: return "THE READER IS WAITING."
    default: return "THE CHAIN IS BROKEN."
    }
}

struct ReaderNisaniLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ReaderNisanAttributes.self) { ctx in
            // Kilit ekranı / bildirim yüzü.
            HStack(spacing: 12) {
                NisanGozu(mod: ctx.state.mod, cap: 30)
                VStack(alignment: .leading, spacing: 2) {
                    Text(halSozu(ctx.state.mod))
                        .font(.system(.footnote, design: .monospaced))
                        .fontWeight(.bold)
                    Text("STREAK \(ctx.state.streak)")
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.secondary)
                }
                Spacer()
            }
            .padding(14)
            .activityBackgroundTint(Color(red: 0.04, green: 0.08, blue: 0.13))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { ctx in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    NisanGozu(mod: ctx.state.mod, cap: 34)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("STREAK \(ctx.state.streak)")
                        .font(.system(.caption, design: .monospaced))
                        .fontWeight(.bold)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text(halSozu(ctx.state.mod))
                        .font(.system(.footnote, design: .monospaced))
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                }
            } compactLeading: {
                NisanGozu(mod: ctx.state.mod, cap: 20)
            } compactTrailing: {
                Text("\(ctx.state.streak)")
                    .font(.system(.caption2, design: .monospaced))
                    .fontWeight(.bold)
            } minimal: {
                NisanGozu(mod: ctx.state.mod, cap: 20)
            }
        }
    }
}
