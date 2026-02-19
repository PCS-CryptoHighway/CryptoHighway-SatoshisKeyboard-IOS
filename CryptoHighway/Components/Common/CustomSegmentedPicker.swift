import SwiftUI

struct CustomSegmentedPicker: View {
    @Binding var selection: Int
    let items: [String]
    var maxWidth: CGFloat = .infinity
    var backgroundColor: Color = .colorSurfaceDark

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    selection = i
                } label: {
                    Text(LocalizedStringKey(items[i]))
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .frame(maxWidth: maxWidth)
                        .padding(.vertical, normalizeHeight(4))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(2))
                                .fill(
                                    selection == i ? .colorSurfaceDark4 : .clear
                                )
                        )
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(2))
                .fill(backgroundColor)
        )
    }
}

struct RoundedSegmentedPicker: View {
    @Binding var selection: Int
    let items: [String]
    var maxWidth: CGFloat = .infinity
    var backgroundColor: Color = .colorBackgroundDark.opacity(0.2)

    @Namespace private var animation

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.75))
                    {
                        selection = i
                    }
                } label: {
                    Text(LocalizedStringKey(items[i]))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(
                            selection == i
                                ? Color(hex: "20FFEA")
                                : .colorTextDark.opacity(0.6)
                        )
                        .frame(maxWidth: maxWidth)
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            ZStack {
                                if selection == i {
                                    RoundedRectangle(
                                        cornerRadius: normalize(12)
                                    )
                                    .fill(Color(hex: "20FFEA").opacity(0.2))
                                    .padding(.vertical, normalizeHeight(2))
                                    .padding(.horizontal, normalizeWidth(2))
                                    .matchedGeometryEffect(
                                        id: "SlideBackground",
                                        in: animation
                                    )
                                }
                            }
                        )
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(backgroundColor)
        )
    }
}

#Preview {
    @Previewable @State var selection: Int = 0
    ZStack {
        Color.colorTabBar
            .ignoresSafeArea()

        RoundedSegmentedPicker(
            selection: $selection,
            items: ["Robotik", "İnsan", "Hayvan"]
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}
