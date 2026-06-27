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
                Button {
                    shortAction()
                } label: {
                    // FIX (audit LOW): anlamsız 'R' → shortAction'a uygun 'Short' (compliance LONG/SHORT).
                    Text("Short")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                
                Button {
                    //Action Button
                    action()
                } label: {
                    Text("Action")
                        .frame(maxWidth: .infinity)
                }
                
                Button {
                    longAction()
                } label: {
                    // FIX (audit LOW): anlamsız 'A' → longAction'a uygun 'Long' (compliance LONG/SHORT).
                    Text("Long")
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            }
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
