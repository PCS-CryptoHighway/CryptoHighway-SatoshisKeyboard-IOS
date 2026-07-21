//
//  FocusChamberEnvironment.swift
//  CryptoHighway
//
//  LFA KALBİ — görsel şölen (Ryu-skin doktrini). Kuşandığın doktrin, LFA oyun
//  ekranının TÜM ortamını dramatik bir dünyaya çevirir; Paquito'ya Ryu kostümü
//  gibi: renk + atmosfer + motif + hareket hep birden değişir. Mekanik/tap-zone'a
//  SIFIR temas — bu yalnız tam-ekran ARKA PLAN (MultiTouchTapView'in ALTINDA,
//  allowsHitTesting(false)); tap-frekansına bağlı DEĞİL, ambient.
//
//  Üç dünya:
//   • BUSHIDŌ  → "The Still Dōjō"  (altın): nefes alan ensō + sıcak kor + ışık
//   • TEMPEST  → "The Storm"       (cyan):  yüklü sis + şimşek titreşimi + yükselen enerji
//   • TETSU    → "The Forge"       (turuncu): örs ısısı (alttan) + yükselen köz
//
//  Güvenlik: StarfieldBackdrop dersi — ağır per-frame TimelineView Canvas YOK
//  (çok yüzeyde donma yapmıştı). Statik seeded parçacıklar (index-hash) + yalnız
//  2 ambient repeatForever (nefes + sürüklenme), onDisappear'da Transaction snap
//  ile temizlenir (focusChamberBg'nin mevcut deseni). Kuşanılmamışsa nötr zemin.
//

import SwiftUI

struct FocusChamberEnvironment: View {
    /// Kuşanılan doktrin (identityAmbienceLine). nil → nötr zemin (mevcut görünüm).
    let worn: IdentitySet?

    // Ambient (tap-frekansından bağımsız) — 2 repeatForever, cleanup'lı.
    @State private var breath: CGFloat = 0     // 0→1 nefes (motif + glow)
    @State private var drift: CGFloat = 0      // 0→1 parçacık sürüklenmesi
    @State private var flicker: CGFloat = 0    // TEMPEST şimşek titreşimi

    private var cfg: WorldConfig? { worn.map(WorldConfig.init) }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                if let cfg {
                    world(cfg, w: w, h: h)
                } else {
                    Color.colorTabBar // nötr — kuşanılmamış oyuncuda mevcut görünüm
                }
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear { startAmbient() }
        .onDisappear { stopAmbient() }
    }

    // MARK: - Dünya

    @ViewBuilder
    private func world(_ cfg: WorldConfig, w: CGFloat, h: CGFloat) -> some View {
        ZStack {
            // 1) Taban renk-derecelendirmesi — dünyanın rengi (dramatik).
            LinearGradient(
                colors: [cfg.top, cfg.mid, cfg.bottom],
                startPoint: .top, endPoint: .bottom
            )

            // 2) İmza glow — nefes alan büyük radial (dünyaya göre konumlu).
            RadialGradient(
                colors: [cfg.accent.opacity(0.10 + 0.16 * breath), cfg.accent.opacity(0.03), .clear],
                center: cfg.glowCenter,
                startRadius: 0,
                endRadius: max(w, h) * (0.55 + 0.08 * breath)
            )

            // 3) İmza motif — ensō / fırtına sisi / örs ısısı.
            motif(cfg, w: w, h: h)

            // 4) Ambient parçacıklar — köz/enerji/kıvılcım (statik seeded + drift).
            particles(cfg, w: w, h: h)

            // 5) Kenar vinyet — dünyanın odağını merkeze çeker.
            RadialGradient(
                colors: [.clear, .clear, Color.black.opacity(0.55)],
                center: .center,
                startRadius: min(w, h) * 0.25,
                endRadius: max(w, h) * 0.75
            )
        }
    }

    // MARK: - İmza motif

    @ViewBuilder
    private func motif(_ cfg: WorldConfig, w: CGFloat, h: CGFloat) -> some View {
        switch cfg.motif {
        case .enso:
            // Zen fırça halkası — hafif kırık (trim), nefesle ölçeklenir/parlar.
            Circle()
                .trim(from: 0.04, to: 0.97)
                .stroke(
                    cfg.accent.opacity(0.14 + 0.12 * breath),
                    style: StrokeStyle(lineWidth: normalize(3.5), lineCap: .round)
                )
                .frame(width: w * 0.72, height: w * 0.72)
                .rotationEffect(.degrees(-24))
                .scaleEffect(0.97 + 0.05 * breath)
                .position(x: w * 0.5, y: h * 0.4)
                .blur(radius: 0.5)

        case .storm:
            // İki şimşek kolu (statik polyline) — biri titreşerek parlar.
            ZStack {
                Bolt()
                    .stroke(cfg.accent.opacity(0.10 + 0.35 * flicker), lineWidth: normalize(2))
                    .frame(width: w * 0.5, height: h * 0.45)
                    .position(x: w * 0.26, y: h * 0.34)
                    .blur(radius: 0.6)
                Bolt()
                    .stroke(cfg.accent.opacity(0.08 + 0.20 * (1 - flicker)), lineWidth: normalize(1.5))
                    .frame(width: w * 0.4, height: h * 0.38)
                    .position(x: w * 0.78, y: h * 0.5)
                    .blur(radius: 0.6)
            }

        case .forge:
            // Örs ısısı — alttan güçlü turuncu radial, nefesle canlanır.
            RadialGradient(
                colors: [cfg.accent.opacity(0.16 + 0.20 * breath), cfg.accent.opacity(0.05), .clear],
                center: .bottom,
                startRadius: 0,
                endRadius: max(w, h) * (0.5 + 0.1 * breath)
            )
        }
    }

    // MARK: - Ambient parçacıklar (statik seeded — Canvas yok)

    @ViewBuilder
    private func particles(_ cfg: WorldConfig, w: CGFloat, h: CGFloat) -> some View {
        let motes = Mote.seed(cfg.moteCount)
        ZStack {
            ForEach(0..<motes.count, id: \.self) { i in
                let m = motes[i]
                Circle()
                    .fill(cfg.accent.opacity(m.alpha * (0.55 + 0.45 * breath)))
                    .frame(width: m.size, height: m.size)
                    .position(
                        x: m.x * w,
                        // Sürüklenme: yükselen köz (autoreverses drift). Hıza göre.
                        y: (m.y * h) - drift * normalize(26) * m.speed
                    )
                    .blur(radius: m.size > 2.4 ? 0.6 : 0)
            }
        }
    }

    // MARK: - Ambient yaşam döngüsü (repeatForever + cleanup)

    private func startAmbient() {
        guard worn != nil else { return }
        withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) {
            breath = 1
        }
        withAnimation(.easeInOut(duration: 5.2).repeatForever(autoreverses: true)) {
            drift = 1
        }
        if worn?.rawValue == "tempest" {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                flicker = 1
            }
        }
    }

    private func stopAmbient() {
        // focusChamberBg deseni: repeatForever'ları Transaction snap ile kes,
        // view kaybolduğunda asılı animasyon kalmasın (AttributeGraph hijyeni).
        var t = Transaction()
        t.disablesAnimations = true
        withTransaction(t) {
            breath = 0
            drift = 0
            flicker = 0
        }
    }
}

// MARK: - Dünya konfigürasyonu

private struct WorldConfig {
    enum Motif { case enso, storm, forge }

    let top: Color
    let mid: Color
    let bottom: Color
    let accent: Color
    let motif: Motif
    let glowCenter: UnitPoint
    let moteCount: Int

    init(_ set: IdentitySet) {
        self.accent = set.accent
        switch set {
        case .bushido: // The Still Dōjō — sıcak altın sükûnet
            top = Color(hex: "0A0700"); mid = Color(hex: "1A1206"); bottom = Color(hex: "050300")
            motif = .enso; glowCenter = UnitPoint(x: 0.5, y: 0.4); moteCount = 16
        case .tempest: // The Storm — yüklü cyan
            top = Color(hex: "00060A"); mid = Color(hex: "04121C"); bottom = Color(hex: "00040A")
            motif = .storm; glowCenter = UnitPoint(x: 0.5, y: 0.42); moteCount = 20
        case .tetsu: // The Forge — molten turuncu
            top = Color(hex: "0A0300"); mid = Color(hex: "1A0A04"); bottom = Color(hex: "160600")
            motif = .forge; glowCenter = UnitPoint(x: 0.5, y: 0.82); moteCount = 22
        }
    }
}

// MARK: - Parçacık (index-hash seeded — StarfieldBackdrop deseni, deterministik)

private struct Mote {
    let x: CGFloat, y: CGFloat, size: CGFloat, alpha: Double, speed: CGFloat

    static func seed(_ count: Int) -> [Mote] {
        var out: [Mote] = []
        out.reserveCapacity(count)
        for i in 0..<count {
            // Deterministik pseudo-random (Canvas Stateless kuralının init karşılığı).
            let a = frac(sin(Double(i) * 12.9898) * 43758.5453)
            let b = frac(sin(Double(i) * 78.233) * 12345.6789)
            let c = frac(sin(Double(i) * 39.425) * 24634.1234)
            let d = frac(sin(Double(i) * 51.017) * 98765.4321)
            out.append(Mote(
                x: CGFloat(a),
                y: CGFloat(0.15 + b * 0.8),
                size: CGFloat(1.4 + c * 2.4),
                alpha: 0.25 + d * 0.5,
                speed: CGFloat(0.6 + c * 1.2)
            ))
        }
        return out
    }

    private static func frac(_ v: Double) -> Double { v - v.rounded(.down) }
}

// MARK: - Şimşek şekli (TEMPEST)

private struct Bolt: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w * 0.55, y: 0))
        p.addLine(to: CGPoint(x: w * 0.30, y: h * 0.42))
        p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.46))
        p.addLine(to: CGPoint(x: w * 0.22, y: h))
        p.addLine(to: CGPoint(x: w * 0.62, y: h * 0.5))
        p.addLine(to: CGPoint(x: w * 0.40, y: h * 0.46))
        p.addLine(to: CGPoint(x: w * 0.70, y: h * 0.04))
        return p
    }
}
