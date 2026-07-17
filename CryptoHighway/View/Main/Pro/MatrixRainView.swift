import SwiftUI

/// Matrix yağmuru — 2026-07-17 refactor: per-frame @State mutasyonu KALDIRILDI.
/// Eski yapı `.onChange(of: timeline.date)` ile saniyede 30 kez `columns`
/// @State'ini yazıyordu → 30 view-invalidation/sn (loading overlay'de gereksiz
/// main-thread yükü). Yeni yapı: kolon konfigürasyonları bir kez üretilir
/// (immutable), her kare Canvas içinde SAF ZAMAN FONKSİYONU olarak çizilir —
/// konum = f(elapsed), karakter değişimi = deterministik pseudo-random(seed,
/// index, zaman-adımı). Görsel davranış birebir: akan sütunlar, parlak baş
/// karakter, kuyruk solması, rastgele karakter değişimi, ekran-altında sarma.
struct MatrixRainView: View {
    /// Bir kez üretilen değişmez kolon konfigürasyonu.
    private struct ColumnConfig {
        let x: CGFloat
        let initialOffset: CGFloat
        let speed: CGFloat // pt/sn (eski: pt/frame × 30fps)
        let trailLength: Int
        let baseOpacity: Double
        let fontSize: CGFloat
        let seed: Int
    }

    @State private var configs: [ColumnConfig] = []
    @State private var startDate = Date()

    /// Marka akışı — kolonların yarısı rastgele glif yerine bu cümleyi
    /// dikey akıtır (baş karakter parlak; kolonu takip eden okur).
    private static let brandPhrase: [String] =
        "THE READER ON THE KEYBOARD ".map { String($0) }

    private static let matrixChars: [String] = {
        var chars: [String] = []
        for scalar in 0x30A0...0x30FF {
            if let u = Unicode.Scalar(scalar) {
                chars.append(String(u))
            }
        }
        chars += (0...9).map { String($0) }
        chars += ["$", "₿", "Ξ", "{", "}", "<", ">", "/", "=", ";", "#", "@", "&", "%"]
        return chars
    }()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let elapsed = CGFloat(timeline.date.timeIntervalSince(startDate))
                // Karakter değişim temposu: ~2 adım/sn (eski Bool.random hissi).
                let charStep = Int(elapsed * 2)

                for config in configs {
                    let trailHeight = CGFloat(config.trailLength) * config.fontSize * 1.2
                    // Sarmal döngü: ekran + kuyruk + tampon kadar yol alıp başa döner.
                    let cycle = size.height + trailHeight + 300
                    let headY = -trailHeight
                        + (config.initialOffset + config.speed * elapsed)
                            .truncatingRemainder(dividingBy: cycle)

                    for index in 0..<config.trailLength {
                        let charY = headY - CGFloat(index) * config.fontSize * 1.2
                        guard charY > -config.fontSize && charY < size.height + config.fontSize else { continue }

                        // Deterministik karakter — state yazmadan değişim.
                        // Çift seed'li kolonlar marka cümlesini akıtır (charStep
                        // ilerledikçe yazı kolon boyunca kayar), tekler matrix
                        // glifleriyle doku verir.
                        let char: String
                        if config.seed % 2 == 0 {
                            let phrase = Self.brandPhrase
                            let idx = ((charStep + index) % phrase.count + phrase.count) % phrase.count
                            char = phrase[idx]
                        } else {
                            let charIdx = Self.pseudoRandom(config.seed, index, charStep)
                                % Self.matrixChars.count
                            char = Self.matrixChars[charIdx]
                        }

                        let text: Text
                        if index == 0 {
                            text = Text(char)
                                .font(.system(size: config.fontSize, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        } else {
                            let fade = max(0.05, config.baseOpacity - Double(index) * 0.06)
                            text = Text(char)
                                .font(.system(size: config.fontSize, weight: .medium, design: .monospaced))
                                .foregroundColor(Color.brandTunes400.opacity(fade))
                        }

                        context.draw(
                            context.resolve(text),
                            at: CGPoint(x: config.x, y: charY),
                            anchor: .center
                        )
                    }
                }
            }
        }
        .onAppear { setupColumns() }
    }

    /// Hızlı deterministik karma — allocation'sız, frame başına ucuz.
    private static func pseudoRandom(_ a: Int, _ b: Int, _ c: Int) -> Int {
        var h = UInt64(bitPattern: Int64(a)) &* 0x9E3779B97F4A7C15
        h ^= UInt64(bitPattern: Int64(b)) &* 0xBF58476D1CE4E5B9
        h ^= UInt64(bitPattern: Int64(c)) &* 0x94D049BB133111EB
        h = (h ^ (h >> 31)) &* 0xBF58476D1CE4E5B9
        return Int(truncatingIfNeeded: h >> 33) & 0x7FFF_FFFF
    }

    private func setupColumns() {
        guard configs.isEmpty else { return }
        startDate = Date()
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let columnCount = Int(screenWidth / 18)

        configs = (0..<columnCount).map { i in
            ColumnConfig(
                x: CGFloat(i) * (screenWidth / CGFloat(columnCount)) + CGFloat.random(in: -4...4),
                initialOffset: CGFloat.random(in: 0...(screenHeight * 2)),
                // Eski hız pt/frame (2-8) × 30fps → pt/sn (60-240).
                speed: CGFloat.random(in: 60...240),
                trailLength: Int.random(in: 8...22),
                baseOpacity: Double.random(in: 0.4...0.85),
                fontSize: CGFloat.random(in: 10...16),
                // Çift index = marka cümlesi kolonu, tek = matrix dokusu
                // (seed pariteyi taşır; +2× random pariteyi bozmaz).
                seed: i &+ 2 &* Int.random(in: 0...4999)
            )
        }
    }
}
