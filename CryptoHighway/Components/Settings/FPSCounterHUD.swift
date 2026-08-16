//
//  FPSCounterHUD.swift
//  CryptoHighway
//
//  Canlı kare-hızı sayacı — Settings → Graphics & Performance'tan aç/kapa.
//  CADisplayLink native tavanda (Info.plist CADisableMinimumFrameDurationOnPhone
//  açık → ProMotion 120) frame timestamp'lerini sayar; ekrana yansıyan metin
//  0.5 sn'de bir güncellenir → sayacın kendisi 8.33ms bütçesinden pay almaz.
//
//  KRİTİK MİMARİ (build 214 kök-neden dersi — İKİ aşamada kanıtlandı):
//  Sayaç MainTabView'ın SwiftUI hiyerarşisine MONTE EDİLEMEZ. Build 212'de
//  @AppStorage'lı kabuk NavigationStack push render'ını sessizce kırdı
//  ("Activity açılmıyor"); kabuk @State+notification'a çevrilince de sayaç
//  AÇIKKEN canlı gövde (@StateObject, 2Hz @Published) aynı kırılmayı üretti.
//  Simülatör bisect'i: overlay içeriği boş placeholder → pushlar çalışır;
//  HUD view'i → pushlar ölür. Ders, cihaz-donması kuralının genişlemesi:
//  MainTabView kök hiyerarşisine reaktif/sürekli-güncellenen kaynak EKLENMEZ.
//
//  Çözüm: AAA oyunlardaki debug-HUD deseni — sayaç SwiftUI ağacının tamamen
//  DIŞINDA, dokunuşa kapalı ayrı bir UIWindow'da yaşar (windowLevel statusBar+1).
//  Ana uygulamanın render/navigasyon akışına temas etmesi fiziken imkânsız.
//  Aç/kapa: FPSCounterWindow.sync() — panel toggle'ı + app açılışı çağırır.
//
//  Renk dili: yeşil = native tavanın %92'si+ (tam akıcı), amber = 55+ fps,
//  kırmızı = altı (bütçe aşımı — hangi ekranda düştüğü canlı görülür).
//

import SwiftUI

// MARK: - Ayrı pencere yöneticisi (SwiftUI ağacının dışı)

@MainActor
enum FPSCounterWindow {
    private static var window: UIWindow?

    /// Ayar durumunu pencereye yansıt — Graphics paneli toggle'ı ve app
    /// açılışı (MainTabView.onAppear, statik çağrı — reaktif bağ değil) çağırır.
    static func sync() {
        if EffectsSettings.fpsCounterOn {
            show()
        } else {
            hide()
        }
    }

    private static func show() {
        guard window == nil else { return }
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first else { return }
        let w = UIWindow(windowScene: scene)
        w.windowLevel = .statusBar + 1
        w.backgroundColor = .clear
        w.isUserInteractionEnabled = false   // dokunuşa tamamen görünmez
        let host = UIHostingController(rootView: FPSCounterOverlayRoot())
        host.view.backgroundColor = .clear
        w.rootViewController = host
        w.isHidden = false
        window = w
    }

    private static func hide() {
        window?.isHidden = true
        window = nil
    }
}

/// Pencere kökü — sayacı sağ üstte, page-title şeridinin altına hizalar.
private struct FPSCounterOverlayRoot: View {
    var body: some View {
        VStack {
            HStack {
                Spacer()
                FPSCounterBody()
                    .padding(.trailing, normalizeWidth(10))
                    .padding(.top, normalizeHeight(48))
            }
            Spacer()
        }
    }
}

// MARK: - Ölçüm

/// CADisplayLink sarmalayıcı — frame sayımı + 0.5s pencerede fps/frame-time.
@MainActor
final class FPSMonitor: ObservableObject {
    @Published var fps: Double = 0
    @Published var frameMs: Double = 0
    /// Denetim fix (MEDIUM) — anlık NOMİNAL kadans (sistemin o an verdiği tavan).
    /// Low Power Mode / termal kısıtlamada panel 60Hz'e kilitlenir; sabit
    /// UIScreen tavanına (120) karşı ölçmek kusursuz 60fps'i AMBER gösterirdi.
    /// targetTimestamp-timestamp'ten türetilir, yalnız 0.5s flush'ında yayınlanır.
    @Published var expectedFPS: Double = 0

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
        expectedFPS = 1.0 / max(l.targetTimestamp - l.timestamp, 1e-6)
        frames = 0
        windowStart = now
    }
}

// MARK: - Görsel gövde (yalnız ayrı pencerede yaşar)

private struct FPSCounterBody: View {
    @StateObject private var monitor = FPSMonitor()

    private var maxHz: Double { Double(UIScreen.main.maximumFramesPerSecond) }

    private var statusColor: Color {
        // Anlık nominal kadansa göre ölç (Low Power Mode 60Hz kilidi = 60'ta
        // YEŞİL; sabit panel tavanına karşı değil). Fallback: UIScreen tavanı.
        let nominal = monitor.expectedFPS > 0 ? monitor.expectedFPS : maxHz
        if monitor.fps >= nominal * 0.92 { return Color.statusOk }         // tam akıcı
        if monitor.fps >= nominal * 0.75 { return Color.brandAmberBright }  // orta
        // `statusAlarm`, `ItemTier.primalAncient.nameColor` ile AYNI hex'i
        // taşır (F87171) ama aynı şey DEĞİLDİR: burada anlamı "kare bütçesi
        // aşıldı", orada "eşyanın en üst basamağı". Bir denetim bu ikisini
        // aynı token'da birleştirmeye kalkarsa: REDDEDİLİR.
        return Color.statusAlarm                                          // bütçe aşımı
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
        .onAppear { monitor.start() }
        .onDisappear { monitor.stop() }
        // Arka planda link'i durdur (minimum enerji) — ayrı pencerede scenePhase
        // güvenilmez; UIApplication lifecycle notification'ları kullanılır.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didEnterBackgroundNotification)) { _ in
            monitor.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            monitor.start()
        }
    }
}
