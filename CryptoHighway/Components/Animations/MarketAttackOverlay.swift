import SwiftUI

extension Notification.Name {
    static let tradeExecuted = Notification.Name("tradeExecuted")
}

struct TradeExecutedPayload {
    let isShort: Bool
    let leverage: Int
}

enum AttackType {
    case bull  // Long
    case bear  // Short
}

struct MarketAttackOverlay: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    // Bool yerine Trigger ID (Her değiştiğinde animasyon patlar)
    var triggerID: UUID?
    let type: AttackType
    let leverage: Int

    // Animasyon State'leri
    @State private var flashOpacity: Double = 0
    @State private var textScale: CGFloat = 0.1
    @State private var textOpacity: Double = 0
    @State private var slashProgress: CGFloat = 0
    @State private var shakeAmount: CGFloat = 0

    // Doctrine Signature Strike — kuşandığın doktrin trade darbesini KENDİ
    // rengine boyar (flash + slash + NX shadow). Böylece her fill kimliğini
    // giyer (Tempest cyan / Bushidō altın / Tetsu turuncu). Yoksa mevcut
    // leverage-RGB tint korunur. (Ses değişmez — mevcut trade sesi çift olmasın.)
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    /// Vuruş künyesi — kademe bilgisi mevcut merdivenden (TierDisplayInfo) türetilir;
    /// payload zaten server'ın EFEKTİF leverage'ını taşır (trial dahil).
    private var stageInfo: TierDisplayInfo {
        TierDisplayInfo.from(internalLevel: max(0, leverage - 1))
    }

    // Renk Hesaplama
    private var themeColor: Color {
        if let worn = IdentitySet(rawValue: wornRaw) { return worn.accent }
        let rgb = calculateRGB(leverage: leverage, isBull: type == .bull)
        return Color(red: rgb.0/255, green: rgb.1/255, blue: rgb.2/255)
    }
    
    var body: some View {
        ZStack {
            // 1. Arka Plan (Karanlık)
            // Hit Testing false olduğu için buraya dokunulsa bile arkaya geçer
            Color.rdlOrtu.opacity(flashOpacity * 0.65)
                .edgesIgnoringSafeArea(.all)
            
            // 2. Shake Container
            ZStack {
                // A. Impact Flash
                RadialGradient(
                    gradient: Gradient(colors: [themeColor.opacity(flashOpacity), .clear]),
                    center: .center, startRadius: 0, endRadius: 200
                )
                .opacity(flashOpacity * 0.75)
                .blur(radius: 30)
                
                // B. Slashes
                if type == .bull {
                    BullSlashes(color: themeColor, progress: slashProgress)
                } else {
                    BearClaws(color: themeColor, progress: slashProgress)
                }
                
                // C. Text
                VStack(spacing: 0) {
                    Spacer().frame(height: 40)
                    Text(verbatim: SKSayi.carpan(Double(leverage), dil: AppLocale.paraDili, hane: 0...0))   // KARAR 62 b: `250x`, sonda küçük x
                        .font(.inter(normalize(40), weight: .bold))
                        .foregroundColor(Color.rdlMetin)
                        .shadow(color: themeColor.opacity(0.75), radius: 16)
                        .scaleEffect(textScale)
                        .opacity(textOpacity)
                    // Vuruş künyesi — "bu his ANCIENT'tı": NX altında kademe adı.
                    // Aynı textScale/textOpacity state'leri paylaşılır — YENİ state/
                    // animasyon yok. Standard'da stageTag boş → satır çizilmez.
                    if !stageInfo.stageTag.isEmpty {
                        Text(stageInfo.stageTag)
                            .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                            .tracking(2)
                            .foregroundStyle(stageInfo.tier.nameColor)
                            .shadow(color: stageInfo.tier.nameColor.opacity(0.5), radius: 8)
                            .scaleEffect(textScale)
                            .opacity(textOpacity)
                            .padding(.top, normalizeHeight(2))
                    }
                    Spacer().frame(height: 40)
                }
            }
            .modifier(ShakeEffect(amount: shakeAmount, shakesPerUnit: 4))
        }
        // ÖNEMLİ: Bu view dokunmaları engellemez, arkadaki butonlara basılabilir!
        .allowsHitTesting(false)
        // Trigger ID her değiştiğinde animasyonu sıfırlayıp başlat
        .onChange(of: triggerID) {
            runAnimation()
        }
    }
    
    private func runAnimation() {
        // Önceki animasyonları sıfırla (Reset State)
        // withoutAnimation bloğu sayesinde anında sıfırlanır
        var transaction = Transaction(animation: .none)
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            flashOpacity = 0
            textScale = 0.1
            textOpacity = 0
            slashProgress = 0
            shakeAmount = 0
        }

        // Yeni Animasyon Başlat
        
        // 1. Flash & Shake
        withAnimation(.easeOut(duration: 0.1)) { flashOpacity = 1.0 }
        withAnimation(RDLMotion.honest(.linear(duration: 0.3).delay(0.1))) { flashOpacity = 0.0 }
        
        // 2. Text Pop
        withAnimation(RDLMotion.honest(.spring(response: 0.3, dampingFraction: 0.6))) {
            textScale = 1.8
            textOpacity = 1
        }
        withAnimation(RDLMotion.honest(.spring(response: 0.3, dampingFraction: 0.5).delay(0.15))) {
            textScale = 1.3
        }
        
        // 3. Slash
        withAnimation(RDLMotion.honest(RDLMotion.arrive)) { slashProgress = 1.0 }
        
        // 4. Shake Logic
        withAnimation(RDLMotion.honest(.linear(duration: 0.05))) { shakeAmount = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { shakeAmount = -1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) { shakeAmount = 0.8 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { shakeAmount = -0.6 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) { shakeAmount = 0 }
        
        // 5. Exit
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.15), travel: false)) {
                textOpacity = 0
                textScale = 2.0
            }
        }
    }
    
    // Helper function (Aynı kalacak)
    func calculateRGB(leverage: Int, isBull: Bool) -> (Double, Double, Double) {
        let lev = Double(leverage)
        if isBull {
            if lev <= 100 { let t = (lev - 1) / 99; return (255 - (27) * t, 255 - (139) * t, 255 - (214) * t) }
            else if lev <= 500 { return (135, 255, 100) }
            else { return (50, 255, 200) }
        } else {
            if lev <= 100 { return (255, 100, 100) }
            else if lev <= 500 { return (255, 50, 0) }
            else { return (255, 0, 0) }
        }
    }
}

// MARK: - Visual Components

struct BullSlashes: View {
    let color: Color
    var progress: CGFloat // 0.0 -> 1.0

    var body: some View {
        GeometryReader { geo in
            ForEach(0..<2) { i in
                Path { path in
                    let offset = CGFloat(i == 0 ? -40 : 40)
                    let startPoint = CGPoint(x: -100 + offset, y: geo.size.height + 100)
                    
                    let endPoint = CGPoint(x: geo.size.width + 100 + offset, y: -100)

                    path.move(to: startPoint)
                    path.addLine(to: endPoint)
                }
                .trim(from: 0, to: progress)
                .stroke(color.opacity(0.75), style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .shadow(color: color.opacity(0.6), radius: 8)
                .opacity(0.75 * (1.0 - progress))
            }
        }
    }
}


struct BearClaws: View {
    let color: Color
    var progress: CGFloat

    var body: some View {
        GeometryReader { geo in
            // Yukarıdan aşağı 3 pençe izi
            ForEach(0..<3) { i in
                Path { path in
                    let offset = CGFloat(i - 1) * 70
                    let startPoint = CGPoint(x: -200 + offset, y: -200)
                    let endPoint = CGPoint(
                        x: geo.size.width + 200 + offset,
                        y: geo.size.height + 200
                    )
                    path.move(to: startPoint)
                    path.addLine(to: endPoint)
                }
                .trim(from: 0, to: progress)
                .stroke(
                    color.opacity(0.75),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round)
                )
                .shadow(color: color.opacity(0.6), radius: 6)
                .opacity(0.75 * (1.0 - progress))
            }
        }
    }
}

// MARK: - Shake Modifier
struct ShakeEffect: GeometryEffect {
    var amount: CGFloat = 0
    var shakesPerUnit: CGFloat = 3

    // Animasyonun işlemesi için gerekli
    var animatableData: CGFloat {
        get { amount }
        set { amount = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let x = amount * 10  // Şiddet çarpanı
        let y = amount * 5
        return ProjectionTransform(CGAffineTransform(translationX: x, y: y))
    }
}
