import SwiftUI
import UIKit

enum SliderMode {
    case coin(min: Double, max: Double)  // lineer
}

struct LinearDotsSlider: View {
    @Binding var value: Double

    var mode: SliderMode = .coin(min: 1, max: 1000)
    var tickCount: Int = 5
    var trackHeight: CGFloat = 4
    var thumbSize: CGFloat = 10
    var dotSize: CGFloat = 10

    var fillColor: Color = Color.rdlAmberCH
    var trackColor: Color = Color.rdlSolukIkincil
    var trackFillColor: Color = Color.rdlAmberCH
    var dotStrokeColor: Color = Color.rdlSolukIkincil
    var dotFillColor: Color = Color.rdlZemin

    var snapToTicks: Bool = false
    var onEditingChanged: ((Bool) -> Void) = { _ in }

    var showBubbleOnlyWhileDragging: Bool = true
    // 33-delta ŞE1: çıplak `Int(v)` dev / NaN değerde tuzak (a11y değeri her karede okunur); kesin sınır dışı → «—».
    var valueLabel: (Double) -> String = { v in SKTusTakimiGirdisi.kesinTam(v).map { String($0) } ?? "—" }
    /// VoiceOver etiketi (yerelleştirme anahtarı) — çağıran yüzey ne kaydırıldığını söyler.
    var accessibilityLabelKey: String = "a11y.slider.value"

    @GestureState private var isDraggingState = false
    @State private var isInteracting = false

    @State private var lastTickIndex: Int? = nil
    @State private var selectionFeedback = UISelectionFeedbackGenerator()
    @State private var continuousImpact = UIImpactFeedbackGenerator(style: .light)
    @State private var lastHapticTime: CFTimeInterval = 0
    @State private var lastHapticValue: CGFloat = -1

    private var minValue: Double {
        switch mode { case .coin(let min, _): return min }
    }
    private var maxValue: Double {
        switch mode { case .coin(_, let max): return max }
    }
    private var useLogScale: Bool {
        switch mode { case .coin: return false }
    }

    private func positionFromValue(_ v: Double) -> CGFloat {
        // X401: tavan tabana eşit / altında (serbest bakiye < $2) → bölme sıfıra / NaN konum yok; düğme başta durur.
        guard maxValue > minValue else { return 0 }
        let v1 = max(minValue, min(maxValue, v))
        if useLogScale {
            let a = log(max(minValue, 1)); let b = log(maxValue)
            let t = (log(max(v1, 1)) - a) / (b - a)
            return CGFloat(max(0, min(1, t)))
        } else {
            let t = (v1 - minValue) / (maxValue - minValue)
            return CGFloat(max(0, min(1, t)))
        }
    }

    private func valueFromPosition(_ p: CGFloat) -> Double {
        guard maxValue > minValue else { return minValue }
        let t = Double(max(0, min(1, p)))
        if useLogScale {
            let a = log(max(minValue, 1)); let b = log(maxValue)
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
            let progress = positionFromValue(value)

            ZStack(alignment: .leading) {
                // Track
                Capsule().fill(trackColor).frame(height: trackHeight)

                // Filled
                Capsule().fill(trackFillColor)
                    .frame(width: max(thumbSize / 2, progress * W), height: trackHeight)

                // Ticks
                tickDots(totalWidth: W, totalHeight: H, progress: progress)

                // Value Bubble
                Group {
                    let bubbleW: CGFloat = 56
                    let bubbleH: CGFloat = 28
                    let bubbleY = (H / 2) - (thumbSize / 2) - 10 - (bubbleH / 2)
                    let safeX = max(bubbleW / 2, min(W - bubbleW / 2, progress * W))

                    if !showBubbleOnlyWhileDragging || isDraggingState {
                        ValueBubble(
                            text: valueLabel(value),
                            bgColor: .rdlGirdi,
                            textColor: Color.rdlMetin
                        )
                        .frame(width: bubbleW, height: bubbleH)
                        .position(x: safeX, y: bubbleY)
                        .transition(.opacity.combined(with: .scale))
                        .animation(.easeOut(duration: 0.12), value: isDraggingState)
                        .zIndex(3)
                    }
                }

                // Thumb & Gesture
                Circle()
                    .fill(fillColor)
                    .frame(width: thumbSize, height: thumbSize)
                    .position(x: progress * W, y: H / 2)
                    .shadow(color: Color.rdlGolge(0.15), radius: 2, x: 0, y: 1)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .updating($isDraggingState) { _, s, _ in
                                s = true
                                continuousImpact.prepare()
                            }
                            .onChanged { g in
                                if !isInteracting {
                                    isInteracting = true
                                    onEditingChanged(true)
                                }
                                
                                let x = max(0, min(W, g.location.x))
                                let rawProgress = x / W

                                if snapToTicks {
                                    let steps = max(tickCount - 1, 1)
                                    let stepSize = 1.0 / CGFloat(steps)
                                    let closestIndex = round(rawProgress / stepSize)
                                    let snappedProgress = closestIndex * stepSize
                                    value = valueFromPosition(snappedProgress)
                                } else {
                                    value = valueFromPosition(rawProgress)
                                }

                                // Haptic Logic
                                let step = 1.0 / CGFloat(max(tickCount - 1, 1))
                                let idx = Int(round((x / W) / step))
                                if lastTickIndex != idx {
                                    if SFXManager.shared.hapticEnabled { selectionFeedback.selectionChanged() }
                                    selectionFeedback.prepare()
                                    lastTickIndex = idx
                                }
                                fireContinuousHaptic(progress: x / W)
                            }
                            .onEnded { _ in
                                isInteracting = false
                                onEditingChanged(false)
                                
                                lastTickIndex = nil
                                lastHapticValue = -1
                            }
                    )
                    .zIndex(2)
            }
            .frame(height: H)
            .contentShape(Rectangle())
            .onTapGesture { loc in
                onEditingChanged(true)
                
                let x = max(0, min(W, loc.x))
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.15))) {
                    value = valueFromPosition(x / W)
                }
                if SFXManager.shared.hapticEnabled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
            }
            // 15.4 · VoiceOver: KAYDIRICI `.isButton` değil AYARLANABİLİR — kaydırma aralığın %10'u
            // (UISlider varsayılanı); değer sesli okunur. Eylem zincirin BAŞINDA (tap_a11y_guard penceresi).
            .accessibilityAdjustableAction { direction in
                let adim = (maxValue - minValue) / 10
                switch direction {
                case .increment: value = min(maxValue, value + adim)
                case .decrement: value = max(minValue, value - adim)
                @unknown default: break
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(AppLocale.t(accessibilityLabelKey))
            .accessibilityValue(valueLabel(value))
        }
        .frame(height: max(thumbSize, dotSize, trackHeight))
    }

    private func fireContinuousHaptic(progress: CGFloat) {
        let now = CACurrentMediaTime()
        let minInterval: CFTimeInterval = 0.01
        let minDelta: CGFloat = 0.01
        let deltaOK = (lastHapticValue < 0) || (abs(progress - lastHapticValue) >= minDelta)
        if deltaOK && (now - lastHapticTime) >= minInterval {
            if SFXManager.shared.hapticEnabled { continuousImpact.impactOccurred(intensity: 0.9) }
            continuousImpact.prepare()
            lastHapticTime = now
            lastHapticValue = progress
        }
    }

    @ViewBuilder
    private func tickDots(totalWidth W: CGFloat, totalHeight H: CGFloat, progress: CGFloat) -> some View {
        let steps = max(tickCount - 1, 1)
        ForEach(0..<tickCount, id: \.self) { i in
            let t = CGFloat(i) / CGFloat(steps)
            let domainVal = valueFromPosition(t)
            let tickX = positionFromValue(domainVal) * W
            let isPassed = tickX <= progress * W
            let currentFill = isPassed ? Color.rdlMetin : dotFillColor
            let currentStroke = isPassed ? Color.rdlMetin : dotStrokeColor

            Circle()
                .stroke(currentStroke, lineWidth: 2)
                .background(Circle().fill(currentFill))
                .frame(width: dotSize * 0.7, height: dotSize * 0.7)
                .position(x: tickX, y: H / 2)
                .zIndex(1)
        }
    }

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
                    .font(.inter(normalize(12), weight: .bold))
                    .foregroundStyle(textColor)
            )
        }
    }
}
