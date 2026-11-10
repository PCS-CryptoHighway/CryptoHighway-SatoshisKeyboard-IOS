import SwiftUI

enum OTPStatus { case none, success, error }

struct OTPInput: View {
    @Binding var code: String
    @Binding var status: OTPStatus
    let length: Int = 4
    var onComplete: (String) -> Void = { _ in }

    @FocusState private var focused: Bool
    @State private var prevCount: Int = 0

    private var cellW: CGFloat { normalizeWidth(85) }
    private var cellH: CGFloat { normalizeHeight(64) }
    private var gap: CGFloat  { normalizeWidth(4) }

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
                        case .none:    return .brandTunes500.opacity(0.2)
                        case .success: return Color.brandGreen
                        case .error:   return Color.rdlZararCH
                        }
                    }()

                    ZStack {
                        Text(ch.isEmpty ? " " : ch)
                            .font(.inter(24, weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                    .frame(width: cellW, height: cellH)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(!ch.isEmpty || isActive ? strokeColor : Color.rdlMetin.opacity(0.1))
                            .fill(!ch.isEmpty || isActive ? Color.rdlMetin.opacity(0.05) : .clear)
                    )
                    .contentShape(Rectangle())
                    // his:[YOK] — kutucuğa odaklanma; ALTI kutu var ve her geçişte titremek kod girerken sürekli gürültü üretir — klavyenin açılması zaten geri bildirim.
                    .onTapGesture { focused = true }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                }
            }
        }
    }
}

#Preview {
    ZStack{
        Color.rdlDerinlik.ignoresSafeArea()
        OTPInput(code: .constant(""), status: .constant(.none), onComplete: { _ in
            //
        })
    }
}
