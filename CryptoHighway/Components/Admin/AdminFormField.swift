import SwiftUI

struct AdminFormField: View {
    let label: String
    @Binding var text: String
    var placeholder: String = ""
    var error: String? = nil
    var keyboardType: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(label)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.7))

            TextField("", text: $text)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(.never)
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(error != nil ? Color.red : Color.colorTextDark.opacity(0.15), lineWidth: 1)
                        .fill(Color.colorTextDark.opacity(0.05))
                )
                .overlay(alignment: .leading) {
                    if text.isEmpty {
                        Text(placeholder.isEmpty ? label : placeholder)
                            .font(.inter(normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.3))
                            .padding(.leading, normalizeWidth(14))
                            .allowsHitTesting(false)
                    }
                }

            if let error {
                Text(error)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.red)
            }
        }
    }
}
