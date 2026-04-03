import SwiftUI

struct AdminStatusBadge: View {
    let status: String

    private var color: Color {
        switch status.uppercased() {
        case "ACTIVE", "COMPLETED", "SENT", "DELIVERED":
            return .green
        case "INACTIVE", "CANCELED", "CANCELLED", "EXPIRED", "FAILED":
            return .red
        case "DRAFT", "SCHEDULED", "QUEUED":
            return .orange
        case "RUNNING", "SENDING", "GRACE_PERIOD", "PAST_DUE":
            return .yellow
        default:
            return .gray
        }
    }

    var body: some View {
        Text(status)
            .font(.inter(normalize(10), weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
            .background(
                RoundedRectangle(cornerRadius: normalize(6))
                    .fill(color.opacity(0.15))
            )
    }
}
