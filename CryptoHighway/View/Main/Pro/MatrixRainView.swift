import SwiftUI

struct MatrixColumn: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
    var characters: [String]
    var opacity: Double
    var fontSize: CGFloat
}

struct MatrixRainView: View {
    @State private var columns: [MatrixColumn] = []

    // Soft minimalism: tek glyph tipi (binary). Karakter shuffle hala kod akışı
    // hissini verir ama görsel gürültü düşer.
    private let matrixChars: [String] = ["0", "1"]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                for column in columns {
                    for (index, char) in column.characters.enumerated() {
                        let charY = column.y - CGFloat(index) * column.fontSize * 1.2
                        guard charY > -column.fontSize && charY < size.height + column.fontSize else { continue }

                        // Head character is brighter (yumuşatıldı: full white → 0.55)
                        let fade = index == 0
                            ? 0.55
                            : max(0.04, column.opacity - Double(index) * 0.04)

                        let text = Text(char)
                            .font(.system(size: column.fontSize, weight: .regular, design: .monospaced))
                            .foregroundColor(
                                index == 0
                                    ? Color.white.opacity(fade)
                                    : Color.brandTunes400.opacity(fade)
                            )

                        context.draw(
                            context.resolve(text),
                            at: CGPoint(x: column.x, y: charY),
                            anchor: .center
                        )
                    }
                }
            }
            .onChange(of: timeline.date) { _, _ in
                updateColumns()
            }
        }
        .onAppear { setupColumns() }
    }

    private func setupColumns() {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        // Soft minimalism: ~50 sütun → ~16 sütun (genişlik / 56).
        let columnCount = max(8, Int(screenWidth / 56))

        columns = (0..<columnCount).map { i in
            let fontSize = CGFloat.random(in: 11...14)
            let trailLength = Int.random(in: 4...10)
            return MatrixColumn(
                x: CGFloat(i) * (screenWidth / CGFloat(columnCount)) + CGFloat.random(in: -4...4),
                y: CGFloat.random(in: -screenHeight...screenHeight),
                speed: CGFloat.random(in: 1...3),
                characters: (0..<trailLength).map { _ in matrixChars.randomElement()! },
                opacity: Double.random(in: 0.08...0.30),
                fontSize: fontSize
            )
        }
    }

    private func updateColumns() {
        let screenHeight = UIScreen.main.bounds.height

        for i in columns.indices {
            columns[i].y += columns[i].speed

            // Karakter shuffle — daha seyrek (her 4 frame'de bir) ki sakin kalsın
            if Int.random(in: 0..<4) == 0 {
                let idx = Int.random(in: 0..<columns[i].characters.count)
                columns[i].characters[idx] = matrixChars.randomElement()!
            }

            // Reset column when it goes off screen
            let trailHeight = CGFloat(columns[i].characters.count) * columns[i].fontSize * 1.2
            if columns[i].y - trailHeight > screenHeight {
                columns[i].y = -CGFloat.random(in: 50...300)
                columns[i].speed = CGFloat.random(in: 1...3)
                columns[i].opacity = Double.random(in: 0.08...0.30)
            }
        }
    }
}
