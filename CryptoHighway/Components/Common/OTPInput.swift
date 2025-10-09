import SwiftUI

enum OTPStatus { case none, success, error }

struct OTPInput: View {
    @Binding var code: String
    @Binding var status: OTPStatus
    let length: Int = 4
    var onComplete: (String) -> Void = { _ in }

    @FocusState private var focused: Bool
    @State private var prevCount: Int = 0

    private var cellW: CGFloat { normalizeWidth(70) }
    private var cellH: CGFloat { normalizeHeight(70) }
    private var gap: CGFloat  { normalizeWidth(18) }

    var body: some View {
        ZStack {
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($focused)
                .frame(width: 1, height: 1)
                .opacity(0.01)
                .onChange(of: code) { _, newValue in
                    let filtered = newValue.filter { $0.isNumber }
                    let trimmed = String(filtered.prefix(length))
                    if trimmed != code { code = trimmed }

                    // error'dan geri silince resetle
                    let newCount = trimmed.count
                    if status == .error, newCount < prevCount { status = .none }
                    prevCount = newCount

                    // 4 hane dolunca odağı kapat (full stroke kaybolur)
                    if code.count == length {
                        focused = false   // klavyeyi kapatır, aktif hücreyi kaldırır
                        onComplete(code)
                    }
                }

            HStack(spacing: gap) {
                ForEach(0..<length, id: \.self) { i in
                    let ch: String = i < code.count ? String(Array(code)[i]) : ""
                    let isActive = ((i == code.count) && focused && code.count < length)
                                 || ((i == length - 1) && code.count == length && focused)

                    let strokeColor: Color = {
                        switch status {
                        case .none:    return .colorPrimary1
                        case .success: return .green
                        case .error:   return .colorError
                        }
                    }()

                    ZStack {
                        Text(ch.isEmpty ? " " : ch)
                            .font(.dmSans(24, weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    .frame(width: cellW, height: cellH)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .fill(Color.colorSurfaceDark)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { focused = true }
                    .overlay {
                        switch status {
                        case .none, .success:
                            if isActive {
                                RoundedRectangle(cornerRadius: normalize(4))
                                    .stroke(strokeColor, lineWidth: normalize(2))
                            } else {
                                Rectangle()
                                    .frame(height: normalize(2))
                                    .foregroundStyle(strokeColor)
                                    .frame(maxHeight: .infinity, alignment: .bottom)
                            }
                        case .error:
                            RoundedRectangle(cornerRadius: normalize(4))
                                .stroke(strokeColor, lineWidth: normalize(2))
                        }
                    }
                }
            }
        }
    }
}
