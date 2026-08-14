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
    // T14 — perdenin üçüncü satırı kuşanılan doktrinin UNVANIdır; nötr
    // oyuncuda (worn == nil) hiç çizilmiyordu, yani markanın imza perdesi ilk
    // görüldüğü an en zayıf hâlinde. `note` o boşluğu doldurur ve unvan
    // kazanılınca yerini unvana bırakır. Default nil → GlobalLoadingOverlayHost
    // çağrısı bit-for-bit aynı, sıfır regresyon.
    var note: String? = nil
    // Doctrine threads the chrome — loading duraklaması kuşandığın doktrinin
    // rengiyle çizilir (silüet + klavye ışığı). Yoksa brandCyan (nötr).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    // Kuşanılan doktrin — accent hem de kazanılmış unvan (title) buradan türer.
    // Yoksa nötr: title yok, accent brandCyan (sıfır ek iz).
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var accent: Color { worn?.accent ?? .brandCyan }

    var body: some View {
        ZStack {
            // Zemin — yağmur harflerinin kontrast tabanı.
            Color.black
                .ignoresSafeArea()

            // Matrix Rain = perdenin KAHRAMANI. Kolonların yarısı
            // "THE READER ON THE KEYBOARD" cümlesini okunur akıtır.
            // Üzerine dim YOK — önceki 0.55/0.22 karartmalar yağmuru
            // yutuyordu ('sadece ışık dönüyor' şikâyetinin kökü).
            MatrixRainView()
                .ignoresSafeArea()

            // Reader silüeti — küçük, kartsız, glow'suz. Yağmurdan ayrışması
            // için sadece yumuşak radyal karartma (kenarlıklı kutu değil).
            VStack(spacing: normalizeHeight(12)) {
                // Graphics ayarı — kendi 60fps tabanı + kullanıcının Frame Rate
                // Limit'i (hangisi gevşekse o). Perde transient — statik okuma yeterli.
                TimelineView(.animation(minimumInterval: EffectsSettings.ambientMinInterval(
                    maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 60.0
                ))) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    ReaderCanvas(time: t, accent: accent)
                        .frame(
                            width: normalize(128),
                            height: normalize(114)
                        )
                }

                Text(LocalizedStringKey("reader.loading.title"))
                    .font(.inter(normalize(12), weight: .bold))
                    .tracking(2)
                    .foregroundStyle(Color.white.opacity(0.92))
                    .shadow(color: .black.opacity(0.9), radius: 4)

                // Eve dönüş — kuşanılan doktrinin kazanılmış unvanı, dünyanın
                // seni bildiği ad, geçiş duraklamasında worn accent ile fısıldar.
                // Nötr oyuncuda hiç çizilmez (sıfır ek iz). Statik metin: yeni
                // animasyon efekti yok, overlay'in mevcut .transition(.opacity)'sini miras alır.
                if let worn {
                    Text(worn.title)
                        .font(.inter(normalize(9), weight: .heavy))
                        .tracking(4)
                        .foregroundStyle(accent.opacity(0.85))
                        .shadow(color: .black.opacity(0.85), radius: 3)
                } else if let note {
                    Text(note)
                        .font(.system(size: normalize(9), weight: .heavy, design: .monospaced))
                        .tracking(3)
                        .foregroundStyle(Color.brandCyan.opacity(0.7))
                        .shadow(color: .black.opacity(0.85), radius: 3)
                }
            }
            .padding(normalize(28))
            .background(
                RadialGradient(
                    colors: [Color.black.opacity(0.72), Color.black.opacity(0)],
                    center: .center,
                    startRadius: normalize(20),
                    endRadius: normalize(150)
                )
            )
        }
        .transition(.opacity)
    }
}

// MARK: - Canvas

/// Reader silüeti + klavye + typing wave.
/// Tek Canvas draw → SwiftUI diff cost'u sıfır, GPU layer.
private struct ReaderCanvas: View {
    let time: TimeInterval
    // Doctrine threads the chrome — loading duraklaması da kuşandığın doktrinin
    // rengiyle çizilir (silüet gözü + klavye ışığı). Canvas-stateless: accent
    // param olarak gelir, parent @AppStorage'dan türetir. Yoksa brandCyan.
    var accent: Color = .brandCyan

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let w = size.width
            let h = size.height

            // MARK: Layout constants
            let keyboardTopY = h * 0.60
            let keyboardBottomY = h * 0.92
            let keyboardLeftX = w * 0.10
            let keyboardRightX = w * 0.90

            // MARK: Breathing scale
            let breathe = 1.0 + 0.02 * sin(time * 2.0)
            let headBob = sin(time * 2.5) * 2.0

            // MARK: Reader silhouette
            drawReader(
                context: context,
                centerX: w * 0.5,
                baseY: keyboardTopY + CGFloat(headBob),
                scale: breathe,
                time: time,
                accent: accent
            )

            // MARK: Keyboard frame
            let keyboardRect = CGRect(
                x: keyboardLeftX,
                y: keyboardTopY,
                width: keyboardRightX - keyboardLeftX,
                height: keyboardBottomY - keyboardTopY
            )
            drawKeyboard(
                context: context,
                rect: keyboardRect,
                time: time,
                accent: accent
            )
        }
    }

    // MARK: - Reader

    private func drawReader(
        context: GraphicsContext,
        centerX: CGFloat,
        baseY: CGFloat,
        scale: Double,
        time: TimeInterval,
        accent: Color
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
                accent.opacity(0.9),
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
                    accent.opacity(0.6),
                    Color(hex: "0F4D3E").opacity(0.4),
                ]),
                startPoint: CGPoint(x: centerX, y: shoulderTop),
                endPoint: CGPoint(x: centerX, y: shoulderBottom)
            )
        )

        // Reading beam — dim beam from head to keyboard (focus metaphor)
        let beamAlpha = 0.15 + 0.1 * (0.5 + 0.5 * sin(time * 3.0))
        var beam = Path()
        beam.move(to: CGPoint(x: centerX - 4, y: headCenter.y + headRadius * 0.7))
        beam.addLine(to: CGPoint(x: centerX + 4, y: headCenter.y + headRadius * 0.7))
        beam.addLine(to: CGPoint(x: centerX + 22, y: baseY + 32))
        beam.addLine(to: CGPoint(x: centerX - 22, y: baseY + 32))
        beam.closeSubpath()
        context.fill(beam, with: .color(Color.brandBlue.opacity(beamAlpha)))
    }

    // MARK: - Keyboard

    private func drawKeyboard(
        context: GraphicsContext,
        rect: CGRect,
        time: TimeInterval,
        accent: Color
    ) {
        let rows = 3
        let keysPerRow = 10
        let rowHeight = rect.height / CGFloat(rows + 1) // son satır space bar
        let keyWidth = rect.width / CGFloat(keysPerRow) - 2
        let keyHeight = rowHeight * 0.75

        // Typing wave parametresi: her saniye 1 tam tur
        let wavePhase = time.truncatingRemainder(dividingBy: 1.5) / 1.5
        let waveX = CGFloat(wavePhase) * rect.width + rect.minX
        let waveWidth: CGFloat = 32

        // Klavye arka plan
        let backing = Path(
            roundedRect: rect,
            cornerRadius: 6
        )
        context.fill(backing, with: .color(Color(hex: "0F1D3A").opacity(0.8)))
        context.stroke(
            backing,
            with: .color(accent.opacity(0.3)),
            lineWidth: 0.8
        )

        // Tuş satırları
        for row in 0..<rows {
            let offsetX = CGFloat(row) * 3.0 // stagger
            for col in 0..<keysPerRow {
                let x = rect.minX + CGFloat(col) * (keyWidth + 2) + offsetX + 4
                let y = rect.minY + CGFloat(row) * rowHeight + 4
                let keyRect = CGRect(x: x, y: y, width: keyWidth, height: keyHeight)
                let keyPath = Path(roundedRect: keyRect, cornerRadius: 2)

                // Wave aktivasyonu: mesafeye göre parlaklık
                let keyCenterX = keyRect.midX
                let distance = abs(keyCenterX - waveX)
                let waveActivation = max(0, 1.0 - Double(distance / waveWidth))
                let brightness = 0.15 + 0.7 * waveActivation

                context.fill(
                    keyPath,
                    with: .color(accent.opacity(brightness))
                )

                if waveActivation > 0.3 {
                    context.stroke(
                        keyPath,
                        with: .color(Color.white.opacity(waveActivation * 0.5)),
                        lineWidth: 0.5
                    )
                }
            }
        }

        // Space bar
        let spaceY = rect.minY + CGFloat(rows) * rowHeight + 4
        let spaceRect = CGRect(
            x: rect.minX + rect.width * 0.20,
            y: spaceY,
            width: rect.width * 0.60,
            height: keyHeight * 0.6
        )
        let spacePath = Path(roundedRect: spaceRect, cornerRadius: 2)

        let spaceDistance = abs(spaceRect.midX - waveX)
        let spaceActivation = max(0, 1.0 - Double(spaceDistance / (waveWidth * 1.5)))
        let spaceBrightness = 0.18 + 0.5 * spaceActivation
        context.fill(
            spacePath,
            with: .color(Color.brandBlue.opacity(spaceBrightness))
        )
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.deepNavy.ignoresSafeArea()
        ReaderLoadingView()
    }
}
