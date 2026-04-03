import SwiftUI

struct AdminFormSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(title)
                .font(.inter(normalize(13), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .textCase(.uppercase)

            VStack(spacing: normalizeHeight(16)) {
                content
            }
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.colorTextDark.opacity(0.03))
            )
        }
    }
}
