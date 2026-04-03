import SwiftUI

struct AdminDashboardCard: View {
    let title: String
    let subtitle: String
    let iconName: String
    let accentColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: {
            hapticFeedback()
            action()
        }) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack {
                    Image(systemName: iconName)
                        .font(.system(size: normalize(22), weight: .semibold))
                        .foregroundStyle(accentColor)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                }

                Text(title)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text(subtitle)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .lineLimit(2)
            }
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.colorTextDark.opacity(0.05))
            )
        }
    }
}
