//
//  TerminalNumpad.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

// Helper Model for Keypad
enum KeypadItem: Identifiable {
    case text(String)
    case icon(String)

    var id: String {
        switch self {
        case .text(let str): return str
        case .icon(let str): return str
        }
    }
}

struct TerminalNumpad: View {
    @Binding var input: String
    /// Allowed max value for numpad input (integer-only).
    var maxValue: Int = 0

    // Grid Columns
    private let columns = [
        GridItem(.flexible(), spacing: normalizeWidth(10)),
        GridItem(.flexible(), spacing: normalizeWidth(10)),
        GridItem(.flexible(), spacing: normalizeWidth(10)),
        GridItem(.flexible(), spacing: normalizeWidth(10)),
    ]

    // Data
    private let keypadData: [[KeypadItem]] = [
        [.text("MAX"), .text("1"), .text("2"), .text("3")],
        [.text("%75"), .text("4"), .text("5"), .text("6")],
        [.text("%50"), .text("7"), .text("8"), .text("9")],
        [.text("CLEAR"), .text(","), .text("0"), .icon("delete.left.fill")],
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: normalizeHeight(8)) {
            ForEach(keypadData.flatMap { $0 }, id: \.id) { item in
                Button {
                    handleTap(item)
                } label: {
                    ZStack {
                        RoundedRectangle(
                            cornerRadius: normalize(getItemRadius(item))
                        )
                        .fill(getBackgroundColor(for: item))
//                        .frame(
//                            maxHeight: .infinity
//                        )

                        switch item {
                        case .text(let str):
                            Text(str)
                                .font(
                                    .inter(
                                        isActionBtn(str) ? 14 : 32,
                                        weight: isActionBtn(str) ? .semibold : .medium
                                    )
                                )
                                .foregroundStyle(textColor(for: str))

                        case .icon(let iconName):
                            Image(systemName: iconName)
                                .font(
                                    .system(
                                        size: 18,
                                        weight: .semibold
                                    )
                                )
                                .foregroundStyle(Color(hex: "20FFEA"))
                        }
                    }
                }
                .disabled(isDisabled(item))
                .opacity(isDisabled(item) ? 0.35 : 1)
            }
        }
    }

    // MARK: - Helpers

    private func isActionBtn(_ str: String) -> Bool {
        return ["MAX", "%75", "%50", "CLEAR"].contains(str)
    }

    private func getItemRadius(_ item: KeypadItem) -> CGFloat {
        switch item {
        case .text( _):
            return 12
        case .icon:
            return 16
        }
    }

    private func isDisabled(_ item: KeypadItem) -> Bool {
        // Decimal input is disabled for now.
        if case .text(let str) = item, str == "," { return true }
        return false
    }

    private func textColor(for str: String) -> Color {
        if str == "," { return Color(hex: "FFFFFF") }
        return isActionBtn(str) ? Color(hex: "#20FFEA") : Color(hex: "FFFFFF")
    }

    private func getBackgroundColor(for item: KeypadItem) -> Color {
        // Ortak kullanılan özel renk (Cyan/Teal benzeri renk ve opacity)
        let actionColor = Color(hex: "20FFEA").opacity(0.05)

        switch item {
        case .text(let str):
            // Eğer aksiyon butonuysa (MAX, %75 vs.) renkli, değilse şeffaf
            if isActionBtn(str) {
                return actionColor
            } else {
                return .clear
            }

        case .icon:
            // Silme butonu (Icon) her zaman renkli olacak
            return actionColor
        }
    }

    private func handleTap(_ item: KeypadItem) {
        switch item {
        case .text(let str):
            handleTextTap(str)
        case .icon:
            backspace()
        }
    }

    private func handleTextTap(_ str: String) {
        switch str {
        case "MAX":
            setValue(maxValue)
        case "%75":
            setValue(Int(Double(maxValue) * 0.75))
        case "%50":
            setValue(Int(Double(maxValue) * 0.50))
        case "CLEAR":
            input = "0"
        case ",":
            // disabled
            break
        default:
            // digits only
            if let digit = Int(str), (0...9).contains(digit) {
                appendDigit(str)
            }
        }
    }

    private func appendDigit(_ digit: String) {
        var next = input
        if next == "0" { next = "" }
        next.append(digit)

        // avoid empty -> treat as 0
        let candidate = Int(next) ?? 0
        setValue(candidate)
    }

    private func backspace() {
        guard input != "0" else { return }
        if input.count <= 1 {
            input = "0"
            return
        }
        input.removeLast()
        clampToMax()
    }

    private func setValue(_ value: Int) {
        let clamped = min(max(value, 0), max(maxValue, 0))
        input = String(clamped)
    }

    private func clampToMax() {
        setValue(Int(input) ?? 0)
    }
}

#Preview {
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()
        VStack {
            NewActionButton(name: "Test")
            TerminalNumpad(input: .constant("123"))
               
        }
        .padding(.horizontal, normalizeWidth(16))
    }

}
