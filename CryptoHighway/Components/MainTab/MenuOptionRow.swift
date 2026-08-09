//
//  MenuOptionRow.swift
//  CryptoHighway
//
//  MÜHÜR (Chrome Dalga 6, 2026-08-09) — ÇAĞRISIZ, SİLİNMEZ (transform-don't-
//  delete). Akordiyonsuz düz menü satırının kanonik hâli; SideMenu akordiyon
//  deneyi geri alınırsa dönülecek yer. Korunan şey render yolu değil BİLGİ.
//
import SwiftUI
struct MenuOptionRow: View {
    let title: String
    let icon: String?
    var lockIcon: String?
    let selected: Bool
    let action: () -> Void
   
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: normalizeWidth(10)) {
                if icon != nil {
                    Image(icon ?? "Joystick")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: normalizeWidth(22), height: normalizeHeight(22))
                        .foregroundStyle(.colorTextDark)
                }
                
                Text(title)
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                Spacer()
                
                if lockIcon != nil {
                    Image(lockIcon ?? "LockKey")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: normalizeWidth(16), height: normalizeHeight(16))
                        .foregroundStyle(.colorTextMutedDark)
                }
            }
            .padding(.vertical, normalizeHeight(10))
            .padding(.horizontal, normalizeWidth(10))
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: normalize(10), style: .continuous)
                    .fill(selected ? Color.white.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(LFAPressStyle())
    }
}

#Preview {
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
        
        MenuOptionRow(title: "CryptoHighway", icon: "cryptohighway",lockIcon: "LockKey", selected: false, action: {})
    }

}
