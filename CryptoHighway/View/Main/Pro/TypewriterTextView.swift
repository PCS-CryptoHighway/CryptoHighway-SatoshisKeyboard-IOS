import SwiftUI

struct TypewriterTextView: View {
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
