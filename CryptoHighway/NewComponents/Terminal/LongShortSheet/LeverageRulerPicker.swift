import SwiftUI

// MARK: - Leverage Ruler Picker
struct LeverageRulerPicker: View {
    @Binding var value: Int

    private let spacing: CGFloat   = normalizeWidth(8)
    private let minH: CGFloat      = normalizeHeight(10)
    private let maxH: CGFloat      = normalizeHeight(30)
    private let influenceSpan: CGFloat = 1.5

    @State private var scrolledID: Int? = nil

    var body: some View {
        GeometryReader { geo in
            let cx = geo.size.width / 2

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 0) {
                    ForEach(1...1000, id: \.self) { v in
                        GeometryReader { itemGeo in
                            let midX = itemGeo.frame(in: .named("ruler")).midX
                            let dist = abs(midX - cx)
                            let proximity = max(0.0, 1.0 - dist / (spacing * influenceSpan))
                            let isMajor = v % 10 == 0
                            let h = isMajor ? maxH : minH + (maxH - minH) * proximity
                            let isSelected = (scrolledID ?? value) == v

                            Rectangle()
                                .fill(isSelected ? Color.colorPrimary1 : Color.colorTextDark.opacity(0.4))
                                .frame(width: 1.5, height: h)
                                .frame(width: spacing, height: maxH, alignment: .bottom)
                        }
                        .frame(width: spacing, height: maxH)
                        .id(v)
                    }
                }
                .scrollTargetLayout()
            }
            .safeAreaPadding(.horizontal, cx - spacing / 2)
            .coordinateSpace(name: "ruler")
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $scrolledID)
            .onAppear {
                scrolledID = value
            }
            .onChange(of: scrolledID) { _, newID in
                guard let id = newID, id != value else { return }
                value = id
                UIImpactFeedbackGenerator(style: .light).impactOccurred()
            }
            .onChange(of: value) { _, newVal in
                guard scrolledID != newVal else { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    scrolledID = newVal
                }
            }
        }
        .frame(height: maxH)
    }
}
