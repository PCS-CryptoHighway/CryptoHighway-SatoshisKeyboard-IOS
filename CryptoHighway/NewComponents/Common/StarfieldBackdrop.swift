//
//  StarfieldBackdrop.swift
//  CryptoHighway
//
//  Static starfield + radial cyan/blue glow for hero sections. Gives
//  page tops the deep-space "operations from the bridge" feel.
//
//  Earlier version used TimelineView + Canvas at 30fps to twinkle
//  stars. With 8+ surfaces using StarfieldBackdrop simultaneously,
//  the per-frame redraws stacked up and froze the UI on simulator.
//
//  Stripped to pure static geometry — visual identity preserved,
//  zero animation cost.
//

import SwiftUI

struct StarfieldBackdrop: View {
    var starCount: Int = 60
    var height: CGFloat = 180
    /// Cosmic accent — cyan for default ops, orange for daily challenge,
    /// purple for forge, etc. Drives the radial glow tint.
    var accent: Color = Color.brandCyan

    // 2026-07-21 — Doktrin-farkında zemin: hero backdrop'u sayfa atmosferiyle
    // AYNI sıcaklığa boya (kullanıcı: hero soğuk kalıp sıcak sayfayla çakışıyor,
    // "tema kırık"). Worn varsa DoctrineAtmosphere paleti; yoksa soğuk deep-space.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    // M1-E K3: kuşanmasız zemin temaya BAĞLI. Pro dalı bugünkü değerleri okur
    // (zeminBosluk · deepNavy — Classic piksel 0); öteki temalar derinlik ↔ zemin.
    private var pro: Bool { TemaYonetici.ortak.etkinTema == .pro }
    private var gradTop: Color { worn.map { DoctrineAtmosphere.palette($0).top } ?? (pro ? Color.zeminBosluk : Color.rdlDerinlik) }
    private var gradMid: Color { worn.map { DoctrineAtmosphere.palette($0).mid } ?? (pro ? Color.deepNavy : Color.rdlZemin) }
    private var gradBottom: Color { worn.map { DoctrineAtmosphere.palette($0).bottom } ?? (pro ? Color.zeminBosluk : Color.rdlDerinlik) }
    /// Yıldız: koyu temada beyaz, açık temada mürekkep (beyaz yıldız beyaz gökte görünmez).
    private var yildizRengi: Color { TemaYonetici.ortak.etkinTema.acik ? Color.rdlMetin : Color.rdlMetin }
    private var glowAccent: Color { worn?.accent ?? accent }

    /// Pre-computed star geometry — stable across renders, no per-frame
    /// state. Seeded once via `init`, never mutates.
    private let stars: [Star]

    init(
        starCount: Int = 60,
        height: CGFloat = 180,
        accent: Color = Color.brandCyan,
    ) {
        self.starCount = starCount
        self.height = height
        self.accent = accent
        var seeded: [Star] = []
        seeded.reserveCapacity(starCount)
        // 2026-07-18 (denetim bulgusu #5): .random yerine index-hash —
        // View struct'ı parent'ın HER body değerlendirmesinde yeniden
        // init olur; rastgele üretim yıldızları her re-render'da zıplatıyordu
        // (Daily Return claim akışında zemin titremesi). Deterministik hash
        // aynı görsel rastgelelik dokusunu verir ama kararlıdır
        // (Canvas Stateless kuralının init karşılığı).
        for i in 0..<starCount { seeded.append(Star(index: i)) }
        self.stars = seeded
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Zemin gradyanı — worn varsa sıcak doktrin dünyası, yoksa deep-space.
                LinearGradient(
                    colors: [gradTop, gradMid, gradBottom],
                    startPoint: .top,
                    endPoint: .bottom,
                )

                // Radial accent glow (subtle, sets the page mood) — doktrin accent'i.
                RadialGradient(
                    colors: [glowAccent.opacity(0.18), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: max(geo.size.width, geo.size.height) * 0.55,
                )

                // Static stars — placed once, no animation
                ForEach(0..<stars.count, id: \.self) { i in
                    let star = stars[i]
                    Circle()
                        .fill(yildizRengi.opacity(star.alpha))
                        .frame(width: star.size, height: star.size)
                        .position(
                            x: star.x * geo.size.width,
                            y: star.y * geo.size.height,
                        )
                }

                // Bottom edge fade — sayfa atmosferiyle kaynaşsın (doktrin bottom).
                LinearGradient(
                    colors: [.clear, gradBottom],
                    startPoint: .top,
                    endPoint: .bottom,
                )
                .frame(height: 60)
                .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .frame(height: height)
        // X60 (550 bulgusu) — bandın üst ve alt kenarı sayfa zemininden SERT bir dikişti: kaydırınca
        // kartların ortasından geçen ayrık bir dikdörtgen (Settings · Purchase · Wallet · Inventory;
        // 24 çağrı yeri). İki kenarlı alfa maskesi tek yerden hepsini zemine eritir.
        .mask(
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0.00),
                    .init(color: .black, location: 0.15),   // maske yalnız alfayı okur
                    .init(color: .black, location: 0.75),
                    .init(color: .clear, location: 1.00),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .allowsHitTesting(false)
    }

    private struct Star {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let alpha: Double

        /// Index'ten deterministik "rastgele" — re-render'da kararlı.
        init(index: Int) {
            func rand01(_ salt: Int) -> CGFloat {
                var h = UInt64(bitPattern: Int64(index)) &* 0x9E3779B97F4A7C15
                h ^= UInt64(bitPattern: Int64(salt)) &* 0xBF58476D1CE4E5B9
                h = (h ^ (h >> 31)) &* 0x94D049BB133111EB
                return CGFloat((h >> 33) & 0x7FFF_FFFF) / CGFloat(0x7FFF_FFFF)
            }
            x = rand01(1)
            y = rand01(2)
            size = 0.6 + 1.8 * rand01(3)
            alpha = 0.4 + 0.5 * Double(rand01(4))
        }
    }
}
