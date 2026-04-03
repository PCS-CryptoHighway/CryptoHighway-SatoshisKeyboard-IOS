import SwiftUI

struct AdminListRow: View {
    let title: String
    var subtitle: String? = nil
    var status: String? = nil
    var onTap: (() -> Void)? = nil
    var onDelete: (() -> Void)? = nil

    @State private var showDeleteConfirm = false

    var body: some View {
        Button(action: {
            hapticFeedback()
            onTap?()
        }) {
            HStack(spacing: normalizeWidth(12)) {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(title)
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)

                    if let subtitle {
                        Text(subtitle)
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                            .lineLimit(1)
                    }
                }

                Spacer()

                if let status {
                    AdminStatusBadge(status: status)
                }

                if onDelete != nil {
                    Button {
                        showDeleteConfirm = true
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: normalize(14)))
                            .foregroundStyle(.red.opacity(0.6))
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.3))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(14))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.colorTextDark.opacity(0.05))
            )
        }
        .alert("Delete", isPresented: $showDeleteConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) { onDelete?() }
        } message: {
            Text("Are you sure you want to delete this item?")
        }
    }
}
