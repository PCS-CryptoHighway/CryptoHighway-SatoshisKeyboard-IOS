import SwiftUI
import Combine

struct AdminSearchBar: View {
    @Binding var text: String
    var placeholder: String = "Search..."

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: normalize(14)))
                .foregroundStyle(.colorTextDark.opacity(0.4))

            TextField("", text: $text)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .textInputAutocapitalization(.never)
                .overlay(alignment: .leading) {
                    if text.isEmpty {
                        Text(placeholder)
                            .font(.inter(normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.3))
                            .allowsHitTesting(false)
                    }
                }

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: normalize(14)))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }
            }
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.colorTextDark.opacity(0.05))
        )
    }
}
