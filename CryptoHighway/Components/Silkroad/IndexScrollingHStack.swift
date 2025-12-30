import SwiftUI

/// Merkeze kilitli, 3 öğe pencere. Oklar 2'şer adım atlar.
struct CenteredHScroll<Item, Content: View>: View {
    let items: [Item]
    @Binding var index: Int?                 // ⬅️ Optional olmalı (scrollPosition istiyor)
    let itemWidth: CGFloat
    let height: CGFloat
    let spacing: CGFloat
    var lockTripleView: Bool = true // 3 kart hep tam görünsün
    let content: (Item) -> Content
         

    // Türetilmişler
    private var containerWidth: CGFloat { 3*itemWidth + 2*spacing }
    private var edgeMargin: CGFloat { (containerWidth - itemWidth) / 2 }

    private var minIndex: Int { (lockTripleView && items.count >= 3) ? 1 : 0 }
    private var maxIndex: Int { (lockTripleView && items.count >= 3) ? max(1, items.count - 2) : max(0, items.count - 1) }
    private var initialIndex: Int { items.count >= 3 ? minIndex : 0 }
    private var idx: Int { index ?? initialIndex }   // güvenli okuma

    var body: some View {
        ZStack {
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: spacing) {
                    ForEach(items.indices, id: \.self) { i in
                        content(items[i])
                            .frame(width: itemWidth, height: height)
                            .id(i)
                    }
                }
                .scrollTargetLayout()
            }
            .frame(width: containerWidth, height: height)
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $index, anchor: .center)                 // ⬅️ Artık uyumlu
            .contentMargins(.horizontal, edgeMargin, for: .scrollContent)
            .onAppear {
                DispatchQueue.main.async {
                    // İlk konumu animasyonsuz ve geçerli aralığa sabitle
                    var t = Transaction(); t.disablesAnimations = true
                    withTransaction(t) {
                        index = clamp(index ?? initialIndex, minIndex, maxIndex)
                    }
                }
            }

            // Sol ok
            if idx > minIndex {
                Button { step(-2) } label: {
                    Image("CaretCircleLeft")
                        .resizable().renderingMode(.template)
                        .frame(width: 32, height: 32)
                        .foregroundStyle(.colorSurfaceDark4)
                        .rotationEffect(.degrees(180))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 8)
            }

            // Sağ ok
            if idx < maxIndex {
                Button { step(+2) } label: {
                    Image("CaretCircleRight")
                        .resizable().renderingMode(.template)
                        .frame(width: 32, height: 32)
                        .foregroundStyle(.colorSurfaceDark4)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, 8)
            }
        }
    }

    private func step(_ delta: Int) {
        guard !items.isEmpty else { return }
        let target = clamp(idx + delta, minIndex, maxIndex)
        guard target != idx else { return }
        withAnimation(.easeInOut) { index = target }                     // ⬅️ Optional’a atıyoruz
    }

    private func clamp(_ v: Int, _ lo: Int, _ hi: Int) -> Int { max(lo, min(v, hi)) }
}
