//
//  DailyReturnGoldBurst.swift
//  CryptoHighway
//
//  FAZ-2 — claim anı altın parçacık patlaması. TAMAMEN STATELESS
//  (Canvas Stateless Kuralı): parçacık konfigürasyonu index-hash'ten,
//  konum saf zaman fonksiyonundan türetilir; per-frame @State yok,
//  repeatForever yok. Süre dolunca Canvas hiçbir şey çizmez (ölü maliyet
//  sıfıra yakın). intensity milestone kademesiyle yükselir — gün 28'de
//  ekranı yıkayan nirvana yağmuru.
//

import SwiftUI

struct DailyReturnGoldBurst: View {
    /// VM.claimedAt — patlamanın zaman referansı.
    let startedAt: Date
    /// 1 normal · 2 paragon (7/14) · 3 ancient (21) · 4 primal (28).
    let intensity: Int

    private static let duration: TimeInterval = 1.4

    private static let goldShades: [Color] = [
        Color(hex: "FFD700"),
        Color(hex: "FBBF24"),
        Color(hex: "F59E0B"),
        Color(hex: "FFF3B0"),
    ]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSince(startedAt)
                guard t >= 0, t < Self.duration else { return }
                let progress = t / Self.duration

                let count = 24 + intensity * 14
                let origin = CGPoint(x: size.width / 2, y: size.height * 0.55)
                let speedScale = 0.8 + 0.25 * CGFloat(intensity)

                for i in 0..<count {
                    let angle = 2 * .pi * Self.rand01(i, 1) - .pi / 2 * 3 // yukarı ağırlıklı
                    let speed = (110 + 240 * Self.rand01(i, 2)) * speedScale
                    let gravity: CGFloat = 420
                    let x = origin.x + cos(angle) * speed * t
                    let y = origin.y + sin(angle) * speed * t + gravity * t * t / 2
                    guard y < size.height + 10, x > -10, x < size.width + 10 else { continue }

                    let radius = 1.5 + 3 * Self.rand01(i, 3)
                    let fade = max(0, 1 - progress) * (0.55 + 0.45 * Self.rand01(i, 4))
                    let shade = Self.goldShades[i % Self.goldShades.count]

                    let rect = CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(shade.opacity(fade)))
                }
            }
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    /// Deterministik [0,1) — allocation'sız, kare başına ucuz.
    private static func rand01(_ a: Int, _ b: Int) -> CGFloat {
        var h = UInt64(bitPattern: Int64(a)) &* 0x9E3779B97F4A7C15
        h ^= UInt64(bitPattern: Int64(b)) &* 0xBF58476D1CE4E5B9
        h = (h ^ (h >> 31)) &* 0x94D049BB133111EB
        return CGFloat((h >> 33) & 0x7FFF_FFFF) / CGFloat(0x7FFF_FFFF)
    }
}
