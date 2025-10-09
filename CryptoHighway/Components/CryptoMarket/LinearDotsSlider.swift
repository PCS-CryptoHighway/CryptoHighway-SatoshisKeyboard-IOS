import SwiftUI
import UIKit

enum SliderMode {
    case coin(min: Double, max: Double) // lineer
}

struct LinearDotsSlider: View {
    // ARTIK gerçek değeri tutuyoruz (Double)
    @Binding var value: Double

    var mode: SliderMode = .coin(min: 1, max: 1000)
    var tickCount: Int = 5                 // 0%..100% eşit aralıklı tick sayısı (görsel)
    var trackHeight: CGFloat = 4
    var thumbSize: CGFloat = 10
    var dotSize: CGFloat = 10

    var fillColor: Color = .colorPrimary2
    var trackColor: Color = .colorTextMutedDark2
    var trackFillColor: Color = .colorTextDark
    var dotStrokeColor: Color = .colorTextMutedDark2
    var dotFillColor: Color = .colorBackgroundDark

    var showBubbleOnlyWhileDragging: Bool = true
    /// Değer etiketini dışarıdan formatlayabilirsin. (Örn. coin: "%.2f", kaldıraç: "\(Int(v))x")
    var valueLabel: (Double) -> String = { v in "\(Int(v))" }

    @GestureState private var isDragging = false
    @State private var lastTickIndex: Int? = nil
    @State private var selectionFeedback = UISelectionFeedbackGenerator()
    @State private var continuousImpact = UIImpactFeedbackGenerator(style: .light)
    @State private var lastHapticTime: CFTimeInterval = 0
    @State private var lastHapticValue: CGFloat = -1

    // MARK: - Domain helpers
    private var minValue: Double {
        switch mode {
        case .coin(let min, _): return min
        }
    }
    private var maxValue: Double {
        switch mode {
        case .coin(_, let max): return max
        }
    }
    private var useLogScale: Bool {
        switch mode {
        case .coin: return false
        }
    }

    /// value (min..max) -> progress (0..1)
    private func positionFromValue(_ v: Double) -> CGFloat {
        let v1 = max(minValue, min(maxValue, v))
        if useLogScale {
            let a = log(max(minValue, 1))
            let b = log(maxValue)
            let t = (log(max(v1, 1)) - a) / (b - a)
            return CGFloat(max(0, min(1, t)))
        } else {
            let t = (v1 - minValue) / (maxValue - minValue)
            return CGFloat(max(0, min(1, t)))
        }
    }

    /// progress (0..1) -> value (min..max)
    private func valueFromPosition(_ p: CGFloat) -> Double {
        let t = Double(max(0, min(1, p)))
        if useLogScale {
            let a = log(max(minValue, 1))
            let b = log(maxValue)
            let v = exp(a + t * (b - a))
            return max(minValue, min(maxValue, v))
        } else {
            return max(minValue, min(maxValue, minValue + t * (maxValue - minValue)))
        }
    }

    var body: some View {
        GeometryReader { geo in
            let W = geo.size.width
            let H = max(thumbSize, dotSize, trackHeight)
            let progress = positionFromValue(value) // 0..1

            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(trackColor)
                    .frame(height: trackHeight)

                // Filled
                Capsule()
                    .fill(trackFillColor)
                    .frame(width: max(thumbSize/2, progress * W), height: trackHeight)

                // Ticks
                tickDots(totalWidth: W, totalHeight: H, progress: progress)

                // === Value Bubble ===
                Group {
                    let bubbleW: CGFloat = 56
                    let bubbleH: CGFloat = 28
                    let bubbleY = (H/2) - (thumbSize/2) - 10 - (bubbleH/2)
                    let safeX = max(bubbleW/2, min(W - bubbleW/2, progress * W))

                    if !showBubbleOnlyWhileDragging || isDragging {
                        ValueBubble(
                            text: valueLabel(value),
                            bgColor: .colorSurfaceDark4,
                            textColor: .colorTextDark
                        )
                        .frame(width: bubbleW, height: bubbleH)
                        .position(x: safeX, y: bubbleY)
                        .transition(.opacity.combined(with: .scale))
                        .animation(.easeOut(duration: 0.12), value: isDragging)
                        .zIndex(3)
                    }
                }

                // Thumb
                Circle()
                    .fill(fillColor)
                    .frame(width: thumbSize, height: thumbSize)
                    .position(x: progress * W, y: H/2)
                    .shadow(color: .black.opacity(0.15), radius: 2, x: 0, y: 1)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .updating($isDragging) { _, s, _ in
                                s = true
                                continuousImpact.prepare()
                            }
                            .onChanged { g in
                                let x = max(0, min(W, g.location.x))
                                let newValue = valueFromPosition(x / W)
                                value = newValue

                                // Tick-index haptic (görsel tick sayısına göre)
                                let step = 1.0 / CGFloat(max(tickCount - 1, 1))
                                let idx = Int(round((x / W) / step))
                                if lastTickIndex != idx {
                                    selectionFeedback.selectionChanged()
                                    selectionFeedback.prepare()
                                    lastTickIndex = idx
                                }

                                // Sürekli haptic
                                fireContinuousHaptic(progress: x / W)
                            }
                            .onEnded { _ in
                                lastTickIndex = nil
                                lastHapticValue = -1
                            }
                    )
                    .zIndex(2)
            }
            .frame(height: H)
            .contentShape(Rectangle())
            .onTapGesture { loc in
                let x = max(0, min(W, loc.x))
                withAnimation(.easeOut(duration: 0.15)) {
                    value = valueFromPosition(x / W)
                }
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
        }
        .frame(height: max(thumbSize, dotSize, trackHeight))
    }

    // MARK: - Continuous Haptic
    private func fireContinuousHaptic(progress: CGFloat) {
        let now = CACurrentMediaTime()
        let minInterval: CFTimeInterval = 0.01
        let minDelta: CGFloat = 0.01
        let deltaOK = (lastHapticValue < 0) || (abs(progress - lastHapticValue) >= minDelta)
        if deltaOK && (now - lastHapticTime) >= minInterval {
            continuousImpact.impactOccurred(intensity: 0.9)
            continuousImpact.prepare()
            lastHapticTime = now
            lastHapticValue = progress
        }
    }

    // MARK: - Ticks (geçilenler doldurulur)
    @ViewBuilder
    private func tickDots(totalWidth W: CGFloat, totalHeight H: CGFloat, progress: CGFloat) -> some View {
        let steps = max(tickCount - 1, 1)
        ForEach(0..<tickCount, id: \.self) { i in
            // Görsel tick’ler eşit aralık (0..1). Domain farkı olsa da doğru pozisyona map edelim:
            let t = CGFloat(i) / CGFloat(steps)              // 0..1
            let domainVal = valueFromPosition(t)             // min..max
            let tickX = positionFromValue(domainVal) * W     // kesin konum
            let isPassed = tickX <= progress * W
            let currentFill = isPassed ? Color.colorTextDark : dotFillColor
            let currentStroke = isPassed ? Color.colorTextDark : dotStrokeColor

            Circle()
                .stroke(currentStroke, lineWidth: 2)
                .background(Circle().fill(currentFill))
                .frame(width: dotSize * 0.7, height: dotSize * 0.7)
                .position(x: tickX, y: H/2)
                .zIndex(1)
        }
    }

    // MARK: - Bubble
    private struct ValueBubble: View {
        let text: String
        let bgColor: Color
        let textColor: Color
        var cornerRadius: CGFloat = 7

        var body: some View {
            ZStack(alignment: .top) {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(bgColor)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(bgColor.opacity(0.9), lineWidth: 0.5)
                    )
            }
            .overlay(
                Text(text)
                    .font(.dmSans(normalize(12), weight: .bold))
                    .foregroundStyle(textColor)
            )
        }
    }
}
