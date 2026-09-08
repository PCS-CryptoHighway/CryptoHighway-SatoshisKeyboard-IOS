import SwiftUI

struct ActionButton: View {
    var shortAction: () -> Void = {}
    var action: () -> Void = {}
    var longAction: () -> Void = {}
    
    var body: some View {
        ZStack {
            HStack(spacing: 0) {
                Color.colorError
                
                LinearGradient(
                    colors: [Color.colorError, Color.colorPrimary1],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                
                Color.colorPrimary1
            }
            
            HStack(spacing: 0) {
                // 🔴 PARA YOLUNDAKİ ÜÇLÜ SESSİZDİ (2026-09-08, indeks:12.1).
                // `MarketBottomControls`ün çağırdığı bu bileşen Short/Action/
                // Long tuşlarını taşıyor — yani oyuncunun POZİSYON AÇTIĞI yer —
                // ve üçünde de ne haptik ne görsel basılma vardı. Üç-duyu
                // yasasının iki sütunu birden boştu.
                Button {
                    hapticFeedback()
                    shortAction()
                } label: {
                    // FIX (audit LOW): anlamsız 'R' → shortAction'a uygun 'Short' (compliance LONG/SHORT).
                    Text("Short")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Button {
                    //Action Button
                    hapticFeedback()
                    action()
                } label: {
                    Text("Action")
                        .frame(maxWidth: .infinity)
                }
                
                Button {
                    hapticFeedback()
                    longAction()
                } label: {
                    // FIX (audit LOW): anlamsız 'A' → longAction'a uygun 'Long' (compliance LONG/SHORT).
                    Text("Long")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
            // Görsel basılma üçüne birden: `.buttonStyle` KAPSAYICIYA
            // uygulandığında SwiftUI environment üzerinden içerideki tüm
            // butonlara miras kalır — üç ayrı satır yerine tek doğru yer.
            .buttonStyle(ScaleButtonStyle())
            .font(.dmSans(normalize(14), weight: .semibold))
            .foregroundStyle(.colorBackgroundDark)
            .padding(.vertical, normalizeHeight(7))
            .padding(.horizontal, normalizeWidth(10))
            
        }
        .frame(height: normalizeHeight(36))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ActionButton()
}
