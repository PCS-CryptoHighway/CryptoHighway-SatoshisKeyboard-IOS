//
//  MÜHÜR 2026-08-30 — SIRASI GELMEMİŞ SAHNE (silme, dönüştür).
//  EV yeniden tuvale (anatomi-tuvali/Main.dc.html) göre kuruldu ve tuval EV'in
//  zemininde KLAVYE SAHNESİ değil, BUSHIDO ALTINI 3 HALKA AMBLEMİ + silüet
//  istiyor. Bu dosya o yüzden bugün çağrısız: yanlış olduğu için değil, EV'in
//  zemini tuvalde başka olduğu için. Amblem sahnesi yazılırken buradaki
//  120Hz deseni (TimelineView + tek Canvas + AmbientGate kapısı) taban alınacak.
//
//
//  ReaderStage.swift
//  CryptoHighway
//
//  EV ekranının zemini — "The Reader on the Keyboard", NEZARET EDEN hâli.
//
//  NEDEN AYRI BİR DOSYA (ReaderLoadingView'a dokunulmadı):
//    ReaderLoadingView perdenin malıdır: Matrix yağmuru onun KAHRAMANI, nefesi
//    hızlı (bekleyiş), tam ekran siyah zemin. EV bir perde değil, bir EŞİK —
//    usta beklemiyor, NEZARET EDİYOR. Aynı dosyayı iki his için parametreleyip
//    bozmak yerine kardeş bir sahne yazıldı. Perde dosyası bit-for-bit aynı
//    kaldı; sıfır regresyon.
//
//  EV ↔ PERDE farkları (bilinçli, hepsi his kararı):
//    · Matrix yağmuru YOK        → yağmur "yükleniyor" der; EV yüklemiyor.
//    · Nefes 2.0 → 0.7           → çalışan değil, izleyen ritim.
//    · Okuma huzmesi sabit-dim   → nabız atmaz (nabız bekleyiştir).
//    · Üstte scrim               → kartlar okunur kalsın; sahne geride durur.
//    · Zemin deepNavy gradyanı   → siyah perde değil, oda.
//
//  120Hz bütçesi: TimelineView(.animation) + tek Canvas — perdenin yöntemiyle
//  aynı; SwiftUI implicit animation zinciri yok. Grafik ayarı kapısı
//  EffectsSettings.ambientMinInterval üzerinden (ambient loop kuralı).
//

import SwiftUI

struct ReaderStage: View {
    /// Sahnenin genel yoğunluğu (0…1). Kartların altında kaldığı için
    /// varsayılan bilinçli olarak düşük — sahne ön plana çıkmaz.
    var intensity: Double = 1.0

    // Doktrin kuşanan oyuncuda sahne onun rengiyle çizilir; kuşanmamışta nötr
    // brandCyan (perdedeki kuralın aynısı — kimlik ekranın kromasını yönetir).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var accent: Color { worn?.accent ?? .brandCyan }

    var body: some View {
        ZStack {
            // Zemin — oda. Perdenin saf siyahı DEĞİL: EV bir mekân.
            LinearGradient(
                colors: [Color.deepNavy, Color.bgDeepEnd.opacity(0.85), Color.deepNavy],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Doktrin tonlaması — üstten sıcak bir iniş, altta oda karanlığı.
            RadialGradient(
                colors: [accent.opacity(0.10 * intensity), .clear],
                center: .init(x: 0.5, y: 0.02),
                startRadius: 0,
                endRadius: 420
            )
            .ignoresSafeArea()

            // Usta. Ambient kapalıysa (düşük güç / ReduceMotion) tek kare çizilir —
            // sahne kaybolmaz, yalnız nefes durur. "Boş ekran" asla olmaz.
            Group {
                if AmbientGate.legacyLoopAllowed {
                    TimelineView(.animation(minimumInterval: EffectsSettings.ambientMinInterval(
                        maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 60.0
                    ))) { timeline in
                        ReaderStageCanvas(
                            time: timeline.date.timeIntervalSinceReferenceDate,
                            accent: accent,
                            intensity: intensity
                        )
                    }
                } else {
                    ReaderStageCanvas(time: 0, accent: accent, intensity: intensity)
                }
            }
            .allowsHitTesting(false)

            // Scrim — sahne geri çekilir, kartlar okunur. EV'in metni her zaman
            // sahnenin önündedir (okunurluk > atmosfer).
            LinearGradient(
                colors: [
                    Color.deepNavy.opacity(0.10),
                    Color.deepNavy.opacity(0.45),
                    Color.deepNavy.opacity(0.80),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        }
    }
}

// MARK: - Canvas (stateless — perdedeki ReaderCanvas'ın kardeşi)

private struct ReaderStageCanvas: View {
    let time: TimeInterval
    var accent: Color = .brandCyan
    var intensity: Double = 1.0

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let w = size.width
            let h = size.height

            // Usta ekranın üst-orta üçlüsünde durur: kartlar altta yaşar,
            // sahne onların ARKASINDA ve YUKARISINDA kalır.
            let keyboardTopY = h * 0.42
            let keyboardBottomY = h * 0.60
            let keyboardLeftX = w * 0.22
            let keyboardRightX = w * 0.78

            // NEFES — perdede 2.0, burada 0.7. Çalışan değil, izleyen ritim.
            let breathe = 1.0 + 0.015 * sin(time * 0.7)
            let headBob = sin(time * 0.55) * 1.2

            drawReader(
                context: context,
                centerX: w * 0.5,
                baseY: keyboardTopY + CGFloat(headBob),
                scale: breathe,
                accent: accent,
                intensity: intensity
            )

            drawKeyboard(
                context: context,
                rect: CGRect(
                    x: keyboardLeftX,
                    y: keyboardTopY,
                    width: keyboardRightX - keyboardLeftX,
                    height: keyboardBottomY - keyboardTopY
                ),
                accent: accent,
                intensity: intensity
            )
        }
    }

    // MARK: Usta

    private func drawReader(
        context: GraphicsContext,
        centerX: CGFloat,
        baseY: CGFloat,
        scale: Double,
        accent: Color,
        intensity: Double
    ) {
        let a = intensity

        // Baş
        let headRadius: CGFloat = 13 * scale
        let headCenter = CGPoint(x: centerX, y: baseY - 34 - headRadius)
        let headPath = Path(ellipseIn: CGRect(
            x: headCenter.x - headRadius,
            y: headCenter.y - headRadius,
            width: headRadius * 2,
            height: headRadius * 2
        ))
        context.fill(headPath, with: .radialGradient(
            Gradient(colors: [
                accent.opacity(0.55 * a),
                Color.deepNavy.opacity(0.55 * a),
            ]),
            center: headCenter, startRadius: 0, endRadius: headRadius
        ))

        // Göz — tek parıltı. Sahne izliyor; bu nokta onun kanıtı.
        context.fill(
            Path(ellipseIn: CGRect(x: headCenter.x - 2, y: headCenter.y - 2, width: 4, height: 3)),
            with: .color(.white.opacity(0.60 * a))
        )

        // Omuzlar
        var shoulders = Path()
        let shoulderTop = baseY - 28
        shoulders.move(to: CGPoint(x: centerX - 9, y: shoulderTop))
        shoulders.addLine(to: CGPoint(x: centerX + 9, y: shoulderTop))
        shoulders.addLine(to: CGPoint(x: centerX + 24, y: baseY))
        shoulders.addLine(to: CGPoint(x: centerX - 24, y: baseY))
        shoulders.closeSubpath()
        context.fill(shoulders, with: .linearGradient(
            Gradient(colors: [
                accent.opacity(0.34 * a),
                Color.deepNavy.opacity(0.40 * a),
            ]),
            startPoint: CGPoint(x: centerX, y: shoulderTop),
            endPoint: CGPoint(x: centerX, y: baseY)
        ))

        // Okuma huzmesi — SABİT dim. Perdede nabız atar (bekleyiş); burada
        // atmaz: nezaret dalgalanmaz.
        var beam = Path()
        beam.move(to: CGPoint(x: centerX - 4, y: headCenter.y + headRadius * 0.7))
        beam.addLine(to: CGPoint(x: centerX + 4, y: headCenter.y + headRadius * 0.7))
        beam.addLine(to: CGPoint(x: centerX + 20, y: baseY + 26))
        beam.addLine(to: CGPoint(x: centerX - 20, y: baseY + 26))
        beam.closeSubpath()
        context.fill(beam, with: .color(Color.brandBlue.opacity(0.10 * a)))
    }

    // MARK: Klavye

    private func drawKeyboard(
        context: GraphicsContext,
        rect: CGRect,
        accent: Color,
        intensity: Double
    ) {
        let a = intensity
        let rows = 3
        let keysPerRow = 10
        let rowHeight = rect.height / CGFloat(rows + 1)
        let keyWidth = rect.width / CGFloat(keysPerRow) - 2

        for row in 0..<rows {
            for key in 0..<keysPerRow {
                let x = rect.minX + CGFloat(key) * (keyWidth + 2)
                let y = rect.minY + CGFloat(row) * rowHeight
                let keyRect = CGRect(x: x, y: y, width: keyWidth, height: rowHeight - 2)
                context.fill(
                    Path(roundedRect: keyRect, cornerRadius: 1.5),
                    with: .color(.white.opacity(0.05 * a))
                )
            }
        }

        // Space bar
        let spaceY = rect.minY + CGFloat(rows) * rowHeight
        let spaceRect = CGRect(
            x: rect.minX + rect.width * 0.22,
            y: spaceY,
            width: rect.width * 0.56,
            height: rowHeight - 2
        )
        context.fill(
            Path(roundedRect: spaceRect, cornerRadius: 1.5),
            with: .color(.white.opacity(0.06 * a))
        )

        // Klavye altı ışıması — odanın tek sıcak kaynağı.
        context.fill(
            Path(ellipseIn: CGRect(
                x: rect.minX - 20, y: rect.maxY - 8,
                width: rect.width + 40, height: 26
            )),
            with: .radialGradient(
                Gradient(colors: [accent.opacity(0.14 * a), .clear]),
                center: CGPoint(x: rect.midX, y: rect.maxY + 4),
                startRadius: 0, endRadius: rect.width * 0.55
            )
        )
    }
}

#Preview {
    ReaderStage()
        .background(Color.deepNavy)
}
