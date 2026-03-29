import SwiftUI

// MARK: - Pro View
struct ProView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // Matrix rain background
            MatrixRainView()
                .ignoresSafeArea()

            // Dark gradient overlay for readability
            RadialGradient(
                colors: [
                    Color.black.opacity(0.85),
                    Color.black.opacity(0.4),
                    Color.clear
                ],
                center: .center,
                startRadius: 0,
                endRadius: 400
            )
            .ignoresSafeArea()

            // Center typewriter text
            TypewriterTextView()
        }
    }
}

// MARK: - Matrix Rain

private struct MatrixColumn: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var speed: CGFloat
    var characters: [String]
    var opacity: Double
    var fontSize: CGFloat
}

private struct MatrixRainView: View {
    @State private var columns: [MatrixColumn] = []

    private let matrixChars: [String] = {
        var chars: [String] = []
        // Katakana
        for scalar in 0x30A0...0x30FF {
            if let u = Unicode.Scalar(scalar) {
                chars.append(String(u))
            }
        }
        // Digits
        chars += (0...9).map { String($0) }
        // Crypto / code symbols
        chars += ["$", "₿", "Ξ", "{", "}", "<", ">", "/", "=", ";", "#", "@", "&", "%"]
        return chars
    }()

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                for column in columns {
                    for (index, char) in column.characters.enumerated() {
                        let charY = column.y - CGFloat(index) * column.fontSize * 1.2
                        guard charY > -column.fontSize && charY < size.height + column.fontSize else { continue }

                        // Head character is brighter
                        let fade = index == 0
                            ? 1.0
                            : max(0.05, column.opacity - Double(index) * 0.06)

                        var text = Text(char)
                            .font(.system(size: column.fontSize, weight: .medium, design: .monospaced))
                            .foregroundColor(Color.brandTunes400.opacity(fade))

                        if index == 0 {
                            text = Text(char)
                                .font(.system(size: column.fontSize, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }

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
        let columnCount = Int(screenWidth / 18)

        columns = (0..<columnCount).map { i in
            let fontSize = CGFloat.random(in: 10...16)
            let trailLength = Int.random(in: 8...22)
            return MatrixColumn(
                x: CGFloat(i) * (screenWidth / CGFloat(columnCount)) + CGFloat.random(in: -4...4),
                y: CGFloat.random(in: -screenHeight...screenHeight),
                speed: CGFloat.random(in: 2...8),
                characters: (0..<trailLength).map { _ in matrixChars.randomElement()! },
                opacity: Double.random(in: 0.2...0.7),
                fontSize: fontSize
            )
        }
    }

    private func updateColumns() {
        let screenHeight = UIScreen.main.bounds.height

        for i in columns.indices {
            columns[i].y += columns[i].speed

            // Randomly swap a character in the trail
            if Bool.random() {
                let idx = Int.random(in: 0..<columns[i].characters.count)
                columns[i].characters[idx] = matrixChars.randomElement()!
            }

            // Reset column when it goes off screen
            let trailHeight = CGFloat(columns[i].characters.count) * columns[i].fontSize * 1.2
            if columns[i].y - trailHeight > screenHeight {
                columns[i].y = -CGFloat.random(in: 50...300)
                columns[i].speed = CGFloat.random(in: 2...8)
                columns[i].opacity = Double.random(in: 0.2...0.7)
            }
        }
    }
}

// MARK: - Typewriter Text

private struct TypewriterTextView: View {
    private let messages = [
        "PCS Warriors are fighting...",
        "The Reader on The Keyboard"
    ]

    @State private var displayedText: String = ""
    @State private var sequentialIndex: Int = 0
    @State private var cursorVisible: Bool = true

    var body: some View {
        VStack(spacing: normalize(12)) {
            // Status dots
            HStack(spacing: 4) {
                Circle()
                    .fill(Color.brandTunes400)
                    .frame(width: 8, height: 8)
                    .opacity(displayedText.isEmpty ? 0.3 : 1.0)
                Circle()
                    .fill(Color.brandTunes400.opacity(0.4))
                    .frame(width: 6, height: 6)
                Circle()
                    .fill(Color.brandTunes400.opacity(0.2))
                    .frame(width: 4, height: 4)
            }

            // Main typewriter text + cursor
            HStack(spacing: 0) {
                Text(displayedText)
                    .font(.dmSans(normalize(22), weight: .bold))
                    .foregroundStyle(Color.colorTextDark)
                    .multilineTextAlignment(.center)

                Text("|")
                    .font(.dmSans(normalize(22), weight: .light))
                    .foregroundStyle(Color.brandTunes400)
                    .opacity(cursorVisible ? 1 : 0)
            }
        }
        .padding(.horizontal, normalize(32))
        .task { await startCursorBlink() }
        .task { await typewriterLoop() }
    }

    private func startCursorBlink() async {
        while !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(500))
            cursorVisible.toggle()
        }
    }

    private func nextMessage() -> String {
        let shouldBeRandom = Double.random(in: 0...1) < 0.3
        if shouldBeRandom {
            return messages.randomElement()!
        } else {
            let msg = messages[sequentialIndex % messages.count]
            sequentialIndex += 1
            return msg
        }
    }

    private func typewriterLoop() async {
        while !Task.isCancelled {
            let message = nextMessage()

            // Type in
            for i in 1...message.count {
                let idx = message.index(message.startIndex, offsetBy: i)
                displayedText = String(message[..<idx])
                try? await Task.sleep(for: .milliseconds(50))
            }

            // Hold
            try? await Task.sleep(for: .milliseconds(1800))

            // Delete
            while !displayedText.isEmpty {
                displayedText = String(displayedText.dropLast())
                try? await Task.sleep(for: .milliseconds(30))
            }

            // Pause before next
            try? await Task.sleep(for: .milliseconds(600))
        }
    }
}
