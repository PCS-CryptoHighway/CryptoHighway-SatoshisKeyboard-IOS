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
                                .fill(selection == i ? .colorSurfaceDark4 : .clear)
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
