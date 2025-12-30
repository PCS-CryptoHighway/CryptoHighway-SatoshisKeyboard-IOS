import SwiftUI

struct CenteredHScroll<Item: Identifiable, Content: View>: View {
    let items: [Item]
    @Binding var index: Int?  // Seçili indeks

    let itemWidth: CGFloat
    let height: CGFloat
    let spacing: CGFloat
    let content: (Item) -> Content

    private var containerWidth: CGFloat {
        (3 * itemWidth) + (2 * spacing)
    }

    private var edgeMargin: CGFloat {
        (containerWidth - itemWidth) / 2
    }

    var body: some View {
        ScrollViewReader { proxy in

            ZStack {

                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: spacing) {
                        ForEach(Array(items.enumerated()), id: \.element.id) {
                            i,
                            item in
                            content(item)
                                .frame(width: itemWidth, height: height)
                                .id(i)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .contentMargins(.horizontal, edgeMargin, for: .scrollContent)
                .scrollPosition(id: $index, anchor: .center)
                .frame(width: containerWidth, height: height)

                if items.count > 3 {
                    Group {
                        // Sol Ok
                        if let idx = index, idx > 0 {
                            Button {
                                scrollWithArrow(proxy: proxy, to: idx - 2)
                            } label: {
                                arrowImage(name: "CaretCircleLeft")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, -normalizeWidth(40))
                        }

                        // Sağ Ok
                        if let idx = index, idx < items.count - 1 {
                            Button {
                                scrollWithArrow(proxy: proxy, to: idx + 2)
                            } label: {
                                arrowImage(name: "CaretCircleRight")
                            }
                            .frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.trailing, -normalizeWidth(40))
                        }
                    }
                    .zIndex(1)
                }
            }
            .frame(width: containerWidth, height: height)
            .padding(.horizontal, normalizeWidth(40))
            .onAppear {
                scrollToInitialPosition(proxy: proxy)
            }
            .onChange(of: items.count) { _, _ in
                scrollToInitialPosition(proxy: proxy)
            }
        }
    }

    // MARK: - Yardımcılar

    private func scrollWithArrow(proxy: ScrollViewProxy, to targetIndex: Int) {
        withAnimation {
            // İndeksi güvenli aralıkta tut (0 ile son eleman arası)
            let newIndex = max(0, min(items.count - 1, targetIndex))
            index = newIndex
            proxy.scrollTo(newIndex, anchor: .center)
        }
    }

    private func scrollToInitialPosition(proxy: ScrollViewProxy) {
        if items.count >= 3 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                index = 1
                withAnimation {
                    proxy.scrollTo(1, anchor: .center)
                }
            }
        } else {
            index = 0
        }
    }

    private func arrowImage(name: String) -> some View {
        Image(name)
            .resizable()
            .renderingMode(.template)
            .frame(width: 32, height: 32)
            .foregroundStyle(.colorSurfaceDark4)
            .rotationEffect(name == "CaretCircleLeft" ? .degrees(180) : .zero)
    }
}
