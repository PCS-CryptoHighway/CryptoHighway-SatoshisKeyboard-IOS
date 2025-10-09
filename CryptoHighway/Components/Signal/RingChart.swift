import SwiftUI

struct RingChart: View {
    let size = normalizeWidth(100.0)
    let line = normalizeWidth(10.0)
    
    var rightProgress: CGFloat = 0.0 // yeşil (sağ)
    var leftProgress:  CGFloat = 0.0  // kırmızı (sol)
    
    var body: some View {
        ZStack {
            
            if leftProgress > rightProgress {
                // SAĞ YARIM (referans): tepe noktasından sağa doğru
                halfRing(progress: 0.40, color: .colorSurfaceDark2)   // gri zemin
                halfRing(progress: rightProgress, color: .colorPrimary1) // yeşil dolu
                
                // SOL YARIM = SAĞIN AYNA SİMETRİSİ
                halfRing(progress: 0.40, color: .colorSurfaceDark2)   // gri zemin
                    .scaleEffect(x: -1, y: 1) // ayna
                halfRing(progress: leftProgress, color: .colorError) // kırmızı dolu
                    .scaleEffect(x: -1, y: 1) // ayna
            }else{
                // SOL YARIM = SAĞIN AYNA SİMETRİSİ
                halfRing(progress: 0.40, color: .colorSurfaceDark2)   // gri zemin
                    .scaleEffect(x: -1, y: 1) // ayna
                halfRing(progress: leftProgress, color: .colorError) // kırmızı dolu
                    .scaleEffect(x: -1, y: 1) // ayna
                
                // SAĞ YARIM (referans): tepe noktasından sağa doğru
                halfRing(progress: 0.40, color: .colorSurfaceDark2)   // gri zemin
                halfRing(progress: rightProgress, color: .colorPrimary1) // yeşil dolu
            }
          
        }
    }
    
    /// Tepe noktasından (12 yönü) SAĞA doğru çizen yarım ring
    @ViewBuilder
    private func halfRing(progress: CGFloat, color: Color) -> some View {
        Circle()
            .trim(from: 0, to: max(0, min(progress, 0.5))) // yarım daire sınırı (0...0.5)
            .stroke(color, style: StrokeStyle(lineWidth: line, lineCap: .round))
            .frame(width: size, height: size)
            .rotationEffect(.degrees(-90)) // başlangıç = tepe
    }
}

#Preview {
    RingChart()
}
