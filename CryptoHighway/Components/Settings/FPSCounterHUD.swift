//
//  FPSCounterHUD.swift
//  CryptoHighway
//
//  Canlı kare-hızı sayacı — Settings → Graphics & Performance'tan aç/kapa.
//  CADisplayLink native tavanda (Info.plist CADisableMinimumFrameDurationOnPhone
//  açık → ProMotion 120) frame timestamp'lerini sayar; ekrana yansıyan metin
//  0.5 sn'de bir güncellenir → sayacın kendisi 8.33ms bütçesinden pay almaz.
//
//  Renk dili: yeşil = native tavanın %92'si+ (tam akıcı), amber = 55+ fps,
//  kırmızı = altı (bütçe aşımı — hangi ekranda düştüğünü kullanıcı görür).
//  allowsHitTesting(false) — dokunuşa tamamen görünmez; kapalıyken sıfır maliyet.
//

import SwiftUI

/// CADisplayLink sarmalayıcı — frame sayımı + 0.5s pencerede fps/frame-time.
@MainActor
final class FPSMonitor: ObservableObject {
    @Published var fps: Double = 0
    @Published var frameMs: Double = 0

    private var link: CADisplayLink?
    private var frames: Int = 0
    private var windowStart: CFTimeInterval = 0

    func start() {
        guard link == nil else { return }
        let l = CADisplayLink(target: self, selector: #selector(tick(_:)))
        // Native tavanı ölç — ProMotion'da 120'ye kadar gözlemlenir.
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 15, maximum: 120, preferred: 120)
        l.add(to: .main, forMode: .common)
        link = l
        frames = 0
        windowStart = CACurrentMediaTime()
    }

    func stop() {
        // invalidate şart — CADisplayLink target'ı güçlü tutar (retain döngüsü).
        link?.invalidate()
        link = nil
        fps = 0
        frameMs = 0
    }

    @objc private func tick(_ l: CADisplayLink) {
        frames += 1
        let now = l.timestamp
        let span = now - windowStart
        guard span >= 0.5 else { return }
        fps = Double(frames) / span
        frameMs = span * 1000.0 / Double(frames)
        frames = 0
        windowStart = now
    }
}

/// Ayar-kapılı dış kabuk — kapalıyken hiçbir alt view/link oluşmaz.
struct FPSCounterHUD: View {
    @AppStorage(EffectsSettings.kFPSCounter) private var enabled: Bool = false

    var body: some View {
        if enabled {
            FPSCounterBody()
        }
    }
}

private struct FPSCounterBody: View {
    @StateObject private var monitor = FPSMonitor()
    @Environment(\.scenePhase) private var scenePhase

    private var maxHz: Double { Double(UIScreen.main.maximumFramesPerSecond) }

    private var statusColor: Color {
        if monitor.fps >= maxHz * 0.92 { return Color(hex: "34D399") }   // tam akıcı
        if monitor.fps >= 55 { return Color(hex: "FBBF24") }             // orta
        return Color(hex: "F87171")                                      // bütçe aşımı
    }

    var body: some View {
        HStack(spacing: normalizeWidth(5)) {
            Circle()
                .fill(statusColor)
                .frame(width: normalize(5), height: normalize(5))
            Text("\(Int(monitor.fps.rounded()))")
                .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                .foregroundStyle(statusColor)
                .contentTransition(.numericText())
            Text("FPS")
                .font(.system(size: normalize(8), weight: .heavy, design: .monospaced))
                .foregroundStyle(.white.opacity(0.45))
            Text(String(format: "%.1f ms", monitor.frameMs))
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(
            Capsule()
                .fill(Color.black.opacity(0.55))
                .overlay(Capsule().stroke(statusColor.opacity(0.35), lineWidth: 1))
        )
        .allowsHitTesting(false)
        .onAppear { monitor.start() }
        .onDisappear { monitor.stop() }
        // Arka planda link'i durdur — boşa timestamp sayma (minimum enerji).
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { monitor.start() } else { monitor.stop() }
        }
    }
}
