//
//  Image+TextSheet.swift
//  CryptoHighway
//
//  Status sheet (success/error) — Maximinimalist tasarım dili.
//  -----------------------------------------------------------
//  Mevcut kullanım: NewTerminalView "Order created successfully!" /
//  "Item bought!" / "Item sold!" / "error" mesajları + 7 başka call-site.
//  Hepsi aynı dilden faydalanır: image scale-pop entrance + cyan/red glow
//  halo + hairline accent + auto haptic+SFX (image name'den tone seçilir).
//
//  Minimalist prensibi:
//    - Yeni overlay screen yok (mevcut sheet kabuğu korunur)
//    - Particle yok, repeat-forever yok
//    - Tek glow halo + tek scale-pop + tek hairline line
//    - SFX/haptic: success → .success+successPop, error → .warning, default → light
//

import SwiftUI

struct Image_TextSheet: View {
    var imageName: String
    var text: String

    @State private var contentScale: CGFloat = 0.5
    @State private var contentOpacity: Double = 0
    @State private var glowOpacity: Double = 0
    @State private var hairlineWidth: CGFloat = 0

    /// Image name'den tone çıkarımı — success / error / info.
    /// "success-2", "success" → success; "error" → error; diğer → info.
    private enum Tone {
        case success, error, info
    }

    private var tone: Tone {
        let lower = imageName.lowercased()
        if lower.contains("error") || lower.contains("fail") { return .error }
        if lower.contains("success") { return .success }
        return .info
    }

    private var accentColor: Color {
        switch tone {
        case .success: return Color(hex: "2DD4A8")  // brand cyan
        case .error:   return Color(hex: "EF4444")  // colorError
        case .info:    return Color(hex: "60A5FA")  // accent blue
        }
    }

    var body: some View {
        ZStack {
            Color.colorSurfaceDark
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    // Maximinimalist accent halo — image arkasında soft glow
                    // burst, popSpring ile fade. Tek katmanlı, blur ile yumuşak.
                    Circle()
                        .fill(accentColor)
                        .frame(width: normalizeWidth(96), height: normalizeWidth(96))
                        .blur(radius: 24)
                        .opacity(glowOpacity)

                    Image(imageName)
                        .resizable()
                        .frame(width: normalizeWidth(48), height: normalizeWidth(48))
                }
                .padding(.top, normalizeHeight(40))

                Text(LocalizedStringKey(text))
                    .font(.dmSans(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(12))
                    .multilineTextAlignment(.center)

                // Maximinimalist hairline accent — text altında 1pt çizgi,
                // entrance'la birlikte soldan sağa açılır. Tek seferlik.
                Rectangle()
                    .fill(accentColor)
                    .frame(width: hairlineWidth, height: 1)
                    .padding(.top, normalizeHeight(14))
                    .opacity(0.55)
            }
            .scaleEffect(contentScale)
            .opacity(contentOpacity)
        }
        .onAppear {
            // Maximinimalist tokens inline — AnimationTokens.swift "+" karakter
            // içeren bu dosyadan referans alınamıyor, build hatası riskini
            // önlemek için literal değer. (AnimationTokens.popSpring/medExit/
            // slowReveal ile aynı sayılar.)
            // Entrance — popSpring scale + opacity fade-in
            withAnimation(.spring(response: 0.35, dampingFraction: 0.70)) {
                contentScale = 1.0
                contentOpacity = 1.0
            }
            // Glow burst — popSpring (peak), sonra medExit (fade)
            withAnimation(.spring(response: 0.35, dampingFraction: 0.70)) {
                glowOpacity = 0.55
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                withAnimation(.easeOut(duration: 0.25)) {
                    glowOpacity = 0
                }
            }
            // Hairline accent — soldan sağa açılır (slowReveal 0.45s easeOut)
            withAnimation(.easeOut(duration: 0.45).delay(0.12)) {
                hairlineWidth = normalizeWidth(56)
            }
            // Tone'a göre haptic + SFX
            switch tone {
            case .success:
                SFXManager.shared.play(.success, haptic: .successPop)
            case .error:
                SFXManager.shared.haptic(.warning)
            case .info:
                SFXManager.shared.haptic(.light)
            }
        }
    }
}

#Preview {
    Image_TextSheet(imageName: "success-2", text: "Order created successfully!")
}
