import SwiftUI

struct AdminEmptyState: View {
    var icon: String = "tray"
    var title: String = "No Data"
    var subtitle: String = "Nothing to show here yet."

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(40), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.2))

            Text(title)
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.5))

            Text(subtitle)
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.3))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(60))
    }
}
