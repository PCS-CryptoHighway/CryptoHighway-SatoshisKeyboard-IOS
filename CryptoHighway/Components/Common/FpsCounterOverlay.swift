//
//  FpsCounterOverlay.swift
//  CryptoHighway
//
//  DEV-ONLY — gerçek fps'i ekranda gösterir (CADisplayLink). Kullanıcı perf
//  doğrulaması istiyor ("Release build alıp gerçek fps'i göster"). `FpsDebug.on`
//  ile açılır/kapanır; perf işi bitince false yapılır / kaldırılır. leaf, hit-test off.
//

import SwiftUI

enum FpsDebug {
    /// Ekranda fps sayacını göster. Perf doğrulaması bitince false yap / dosyayı sil.
    static let on = false
}

final class FpsTracker: ObservableObject {
    @Published var fps: Int = 0
    private var link: CADisplayLink?
    private var frames = 0
    private var last: CFTimeInterval = 0

    func start() {
        guard link == nil else { return }
        let l = CADisplayLink(target: self, selector: #selector(tick))
        // 120 İSTE — aksi halde sistem display-link'i 60'a throttle eder (yanlış ölçüm).
        // Bu, ekranı 120'ye sürer; app içeriği yetişemezse sayaç gerçek düşüşü gösterir.
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 120, preferred: 120)
        l.add(to: .main, forMode: .common)
        link = l
    }

    func stop() {
        link?.invalidate()
        link = nil
        frames = 0
        last = 0
    }

    @objc private func tick(_ l: CADisplayLink) {
        frames += 1
        if last == 0 { last = l.timestamp; return }
        let dt = l.timestamp - last
        if dt >= 0.5 {
            fps = Int((Double(frames) / dt).rounded())
            frames = 0
            last = l.timestamp
        }
    }
}

struct FpsCounterOverlay: View {
    @StateObject private var tracker = FpsTracker()

    var body: some View {
        Text("\(tracker.fps) FPS")
            .font(.system(size: 11, weight: .black, design: .monospaced))
            .foregroundStyle(tracker.fps >= 110 ? Color.green : (tracker.fps >= 85 ? Color.yellow : Color.red))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(.black.opacity(0.55), in: Capsule())
            .padding(.top, 52)
            .padding(.trailing, 12)
            .allowsHitTesting(false)
            .onAppear { tracker.start() }
            .onDisappear { tracker.stop() }
    }
}
