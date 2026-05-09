//
//  ReaderLoadingView.swift
//  CryptoHighway
//
//  "The Reader on The Keyboard" — navigation loading animasyonu.
//  Siyah ekran + back-chevron race condition penceresini doldurur.
//  120Hz ProMotion bütçesine uygun: TimelineView(.animation) + Canvas
//  tek GPU-accelerated draw, SwiftUI implicit animation chain yok.
//

import SwiftUI

struct ReaderLoadingView: View {
    // Maximinimalist subtle dopamine: kart bir kez nefes alır (border shimmer
    // sweep), text altında bir caret blink. Tek seferlik, repeat-forever yok —
    // 450ms loading view süresi içinde minimal prestige hissi.
    @State private var shimmerProgress: CGFloat = -0.3
    @State private var caretOpacity: Double = 0

    var body: some View {
        ZStack {
            // Matrix Rain backdrop — "The Reader" kod akışını okuyor metaforu.
            // Soft minimalism: brandTunes400 + binary glyph (0/1), 30fps bütçe,
            // ~16 sütun, opacity 0.08–0.30 — sakin code-stream hissi.
            MatrixRainView()
                .ignoresSafeArea()
                .opacity(0.85)

            // Reader card'ı okunur tutmak için dim layer (matrix sakinleştiği
            // için 0.55 → 0.40, daha az kompansasyon yetiyor)
            Color.black.opacity(0.40)
                .ignoresSafeArea()

            VStack(spacing: normalizeHeight(16)) {
                TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    ReaderCanvas(time: t)
                        .frame(
                            width: normalize(180),
                            height: normalize(160)
                        )
                }

                VStack(spacing: normalizeHeight(6)) {
                    Text("The Reader on The Keyboard")
                        .font(.inter(normalize(10.5), weight: .regular))
                        .tracking(3.5)
                        .foregroundStyle(Color(hex: "2DD4A8").opacity(0.65))

                    // Maximinimalist caret blink: 8pt × 1pt çizgi, ekran
                    // açılışında tek bir kez yumuşak yanıp söner. Typing
                    // cursor metaforu, 1px width.
                    Rectangle()
                        .fill(Color(hex: "2DD4A8"))
                        .frame(width: 8, height: 1)
                        .opacity(caretOpacity * 0.65)
                }
            }
            .padding(.horizontal, normalizeWidth(32))
            .padding(.vertical, normalizeHeight(24))
            .background(
                RoundedRectangle(cornerRadius: normalize(20))
                    .fill(Color(hex: "0A1128").opacity(0.92))
                    .overlay(
                        // Statik hairline (mevcut) — kartın temel kenarı
                        RoundedRectangle(cornerRadius: normalize(20))
                            .strokeBorder(
                                Color(hex: "2DD4A8").opacity(0.35),
                                lineWidth: 1
                            )
                    )
                    .overlay(
                        // Maximinimalist shimmer sweep — entrance'la tek bir
                        // kez kart kenarı boyunca soldan sağa cyan dalga
                        // geçer. Repeat yok, 0.5s linear.
                        RoundedRectangle(cornerRadius: normalize(20))
                            .strokeBorder(
                                LinearGradient(
                                    stops: [
                                        .init(color: .clear, location: max(0, shimmerProgress - 0.18)),
                                        .init(color: Color(hex: "2DD4A8").opacity(0.55), location: shimmerProgress),
                                        .init(color: .clear, location: min(1, shimmerProgress + 0.18))
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                            .allowsHitTesting(false)
                    )
            )
        }
        .transition(.opacity)
        .onAppear {
            // Tek seferlik shimmer sweep (entrance senkronlu)
            withAnimation(.linear(duration: 0.5)) {
                shimmerProgress = 1.3
            }
            // Caret blink — entrance sonrası kısa fade in/out
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.35)) { caretOpacity = 1 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    withAnimation(.easeInOut(duration: 0.35)) { caretOpacity = 0 }
                }
            }
        }
    }
}

// MARK: - Canvas

/// Reader silüeti + statik klavye + sakin breathing.
/// Tek Canvas draw → SwiftUI diff cost'u sıfır, GPU layer.
private struct ReaderCanvas: View {
    let time: TimeInterval

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let w = size.width
            let h = size.height

            // MARK: Layout constants
            let keyboardTopY = h * 0.60
            let keyboardBottomY = h * 0.92
            let keyboardLeftX = w * 0.10
            let keyboardRightX = w * 0.90

            // MARK: Breathing scale (tek kalan motion — head bob kaldırıldı,
            // identity'nin nefesi olarak sadece bu kalır)
            let breathe = 1.0 + 0.02 * sin(time * 2.0)

            // MARK: Reader silhouette
            drawReader(
                context: context,
                centerX: w * 0.5,
                baseY: keyboardTopY,
                scale: breathe
            )

            // MARK: Keyboard frame (typing wave kaldırıldı, statik render)
            let keyboardRect = CGRect(
                x: keyboardLeftX,
                y: keyboardTopY,
                width: keyboardRightX - keyboardLeftX,
                height: keyboardBottomY - keyboardTopY
            )
            drawKeyboard(
                context: context,
                rect: keyboardRect
            )
        }
    }

    // MARK: - Reader

    private func drawReader(
        context: GraphicsContext,
        centerX: CGFloat,
        baseY: CGFloat,
        scale: Double
    ) {
        // Head — circle
        let headRadius: CGFloat = 14 * scale
        let headCenter = CGPoint(x: centerX, y: baseY - 36 - headRadius)

        let headPath = Path(
            ellipseIn: CGRect(
                x: headCenter.x - headRadius,
                y: headCenter.y - headRadius,
                width: headRadius * 2,
                height: headRadius * 2
            )
        )

        let headGradient = GraphicsContext.Shading.radialGradient(
            Gradient(colors: [
                Color(hex: "2DD4A8").opacity(0.9),
                Color(hex: "0F4D3E").opacity(0.6),
            ]),
            center: headCenter,
            startRadius: 0,
            endRadius: headRadius
        )
        context.fill(headPath, with: headGradient)

        // Eye glint — one pixel highlight
        let eyePath = Path(
            ellipseIn: CGRect(
                x: headCenter.x - 2,
                y: headCenter.y - 2,
                width: 4,
                height: 3
            )
        )
        context.fill(eyePath, with: .color(.white.opacity(0.85)))

        // Shoulders — trapezoid
        var shoulders = Path()
        let shoulderTop = baseY - 30
        let shoulderBottom = baseY
        shoulders.move(to: CGPoint(x: centerX - 10, y: shoulderTop))
        shoulders.addLine(to: CGPoint(x: centerX + 10, y: shoulderTop))
        shoulders.addLine(to: CGPoint(x: centerX + 26, y: shoulderBottom))
        shoulders.addLine(to: CGPoint(x: centerX - 26, y: shoulderBottom))
        shoulders.closeSubpath()
        context.fill(
            shoulders,
            with: .linearGradient(
                Gradient(colors: [
                    Color(hex: "2DD4A8").opacity(0.6),
                    Color(hex: "0F4D3E").opacity(0.4),
                ]),
                startPoint: CGPoint(x: centerX, y: shoulderTop),
                endPoint: CGPoint(x: centerX, y: shoulderBottom)
            )
        )

        // Reading beam — statik dim glow (pulse kaldırıldı, sakin focus metaforu)
        let beamAlpha = 0.18
        var beam = Path()
        beam.move(to: CGPoint(x: centerX - 4, y: headCenter.y + headRadius * 0.7))
        beam.addLine(to: CGPoint(x: centerX + 4, y: headCenter.y + headRadius * 0.7))
        beam.addLine(to: CGPoint(x: centerX + 22, y: baseY + 32))
        beam.addLine(to: CGPoint(x: centerX - 22, y: baseY + 32))
        beam.closeSubpath()
        context.fill(beam, with: .color(Color(hex: "60A5FA").opacity(beamAlpha)))
    }

    // MARK: - Keyboard

    private func drawKeyboard(
        context: GraphicsContext,
        rect: CGRect
    ) {
        let rows = 3
        let keysPerRow = 10
        let rowHeight = rect.height / CGFloat(rows + 1) // son satır space bar
        let keyWidth = rect.width / CGFloat(keysPerRow) - 2
        let keyHeight = rowHeight * 0.75

        // Klavye arka plan
        let backing = Path(
            roundedRect: rect,
            cornerRadius: 6
        )
        context.fill(backing, with: .color(Color(hex: "0F1D3A").opacity(0.8)))
        context.stroke(
            backing,
            with: .color(Color(hex: "2DD4A8").opacity(0.3)),
            lineWidth: 0.8
        )

        // Tuş satırları — statik render (typing wave kaldırıldı)
        let keyBrightness: Double = 0.22
        for row in 0..<rows {
            let offsetX = CGFloat(row) * 3.0 // stagger
            for col in 0..<keysPerRow {
                let x = rect.minX + CGFloat(col) * (keyWidth + 2) + offsetX + 4
                let y = rect.minY + CGFloat(row) * rowHeight + 4
                let keyRect = CGRect(x: x, y: y, width: keyWidth, height: keyHeight)
                let keyPath = Path(roundedRect: keyRect, cornerRadius: 2)
                context.fill(
                    keyPath,
                    with: .color(Color(hex: "2DD4A8").opacity(keyBrightness))
                )
            }
        }

        // Space bar — statik
        let spaceY = rect.minY + CGFloat(rows) * rowHeight + 4
        let spaceRect = CGRect(
            x: rect.minX + rect.width * 0.20,
            y: spaceY,
            width: rect.width * 0.60,
            height: keyHeight * 0.6
        )
        let spacePath = Path(roundedRect: spaceRect, cornerRadius: 2)
        context.fill(
            spacePath,
            with: .color(Color(hex: "60A5FA").opacity(0.22))
        )
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color(hex: "0A1128").ignoresSafeArea()
        ReaderLoadingView()
    }
}
