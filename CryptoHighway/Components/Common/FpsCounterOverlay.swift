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
    /// HITCH ORANI (ms/s) — Dalga 0 ölçüm kafesi. Apple'ın kendi metriği:
    /// fps tek başına YANILTICIDIR (dinlenen ekranda 120 yazar, tek kötü
    /// kare gizlenir). Hitch = karenin kendi son teslim tarihini
    /// (targetTimestamp) KAÇIRDIĞI süre; saniye başına biriken kaçırma
    /// milisaniyesi raporlanır. Hedef ≤ 5 ms/s (Apple eşiği) — 5-yasa
    /// karnesinin KUSURSUZ sütunu bu sayıyla yazılır, iddiayla değil.
    @Published var hitchMsPerSec: Double = 0
    private var link: CADisplayLink?
    private var frames = 0
    private var last: CFTimeInterval = 0
    private var prevTarget: CFTimeInterval = 0
    private var hitchAccumMs: Double = 0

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
        prevTarget = 0
        hitchAccumMs = 0
    }

    @objc private func tick(_ l: CADisplayLink) {
        frames += 1
        // Bu kare, BİR ÖNCEKİ karenin vaat ettiği teslim tarihinden ne kadar
        // geç geldi? Pozitif fark = hitch. (İlk karede prevTarget yok — atla.)
        if prevTarget > 0 {
            let lateBy = l.timestamp - prevTarget
            if lateBy > 0 { hitchAccumMs += lateBy * 1000 }
        }
        prevTarget = l.targetTimestamp
        if last == 0 { last = l.timestamp; return }
        let dt = l.timestamp - last
        if dt >= 0.5 {
            fps = Int((Double(frames) / dt).rounded())
            hitchMsPerSec = hitchAccumMs / dt
            frames = 0
            hitchAccumMs = 0
            last = l.timestamp
        }
    }
}

struct FpsCounterOverlay: View {
    @StateObject private var tracker = FpsTracker()

    var body: some View {
        // "118 FPS · H 2.1" — H = hitch ms/s. Renk İKİ eşiğin kesişimi:
        // yeşil ancak fps ≥ 110 VE hitch ≤ 5 ms/s ise (Apple hedefi).
        Text("\(tracker.fps) FPS · H \(String(format: "%.1f", tracker.hitchMsPerSec))")
            .font(.system(size: 11, weight: .black, design: .monospaced))
            .foregroundStyle(
                (tracker.fps >= 110 && tracker.hitchMsPerSec <= 5)
                    ? Color.green
                    : ((tracker.fps >= 85 && tracker.hitchMsPerSec <= 10) ? Color.yellow : Color.red)
            )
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
