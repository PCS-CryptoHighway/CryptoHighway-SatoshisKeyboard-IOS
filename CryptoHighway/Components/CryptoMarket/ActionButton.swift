import SwiftUI

struct ActionButton: View {
    var shortAction: () -> Void = {}
    var action: () -> Void = {}
    var longAction: () -> Void = {}
    
    var body: some View {
        ZStack {
            // --- KATMAN 1: ARKA PLAN ---
            // Bu HStack, butonların arkasındaki görseli oluşturur.
            HStack(spacing: 0) {
                Color.colorError
                
                LinearGradient(
                    colors: [Color.colorError, Color.colorPrimary1],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                
                Color.colorPrimary1
            }
            
            // --- KATMAN 2: BUTONLAR (ETKİLEŞİM) ---
            // Bu HStack, görünür olmayan tıklanabilir alanları oluşturur.
            HStack(spacing: 0) {
                // "S" Butonu
                Button {
                    // Sol buton eylemi
                    shortAction()
                } label: {
                    Text("S")
                        .frame(maxWidth: .infinity, alignment: .leading) // Alanı doldur
                }
                
                // "Action" Butonu
                Button {
                    action()
                } label: {
                    Text("Action")
                        .frame(maxWidth: .infinity) // Alanı doldur
                }
                
                // "L" Butonu
                Button {
                    // Sağ buton eylemi
                    longAction()
                } label: {
                    Text("L")
                        .frame(maxWidth: .infinity, alignment: .trailing) // Alanı doldur
                }
            }
            // Tüm butonlar için ortak stil
            .font(.dmSans(normalize(14), weight: .semibold))
            .foregroundStyle(.colorBackgroundDark)
            .padding(.vertical, normalizeHeight(7))
            .padding(.horizontal, normalizeWidth(10))
            
        }
        .frame(height: normalizeHeight(32)) // Bütün ZStack'e bir yükseklik verelim
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal, normalizeWidth(24))
    }
}

#Preview {
    ActionButton()
}
