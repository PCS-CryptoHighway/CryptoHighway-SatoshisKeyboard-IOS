//
//  WanderingEye.swift
//  CryptoHighway
//
//  K41 — GEZGİN GÖZ: "eğitimden kaçtığın sayfalarda göz seni izlemeye
//  devam eder — nereye gidersen git, peşindeyim." (Yönetmen onayı K40/2.)
//  ------------------------------------------------------------------
//  Seans (LFA) odak anıdır: orada göz DİSİPLİNLİ (figürün kuyusunda,
//  ReaderPresence). Diğer sayfalarda bu kök katman yaşar: yalnız GÖZ —
//  mevcut dil AYNEN (flu-ışıklı halo + yumuşak beyaz çekirdek; K39
//  "görünüş evrilmez" yasası) — jiroskop yamukluğuna milimetrik-ters,
//  ekranın tamamında süzülür.
//
//  Görünürlük: MainTabView yalnız LFA-dışı tablarda kurar; figürlü bir
//  ekran (Dōjō, seans) açıksa `WanderingEyeGate.figureOnScreen` kapısı
//  gözü söndürür (çift göz olmaz). Ambient kapalı / Reduce Motion →
//  paused (statik, jiroskop kapalı). Dokunuşa görünmez.
//

import SwiftUI
import UIKit

/// Figürlü ekran (ReaderPresence) sahnedeyken kök göz kendini gizler.
/// Statik bayrak — observe yok (MainTabView build-214 mührü ihlal edilmez).
@MainActor
enum WanderingEyeGate {
    static var figureOnScreen = false
    /// K45 — GERÇEK-KONUM KÖPRÜSÜ: figürlü sahnedeki gözün taban noktası
    /// (ölçek + kaldırma + çerçeve farkları uygulanmış GLOBAL ekran
    /// koordinatı). ReaderPresence her karede yazar; gezgin göz diğer
    /// sayfalarda TAM bu noktaya konar — hesap kopyası değil, gerçeğin
    /// kendisi. nil = figürlü sahne henüz hiç açılmadı (fallback hesap).
    static var eyeBaseGlobal: CGPoint?

    // K46 — ATTENTION = GAIN (yönetmen: "sürekli baskı vermesi normal
    // değil; aksiyon alırken attention kazanacak"): LFA'da baskıyı FAZ
    // sürer; seans-dışında dikkatin kaynağı OYUNCUNUN AKSİYONUDUR. Her
    // primer buton basışı (LFAPressStyle/PrimaryCTAStyle kancası) dikkati
    // besler; aksiyon kesilince üstel söner (≈4sn yarı-düşüş) — göz
    // idle'ın tembel süzülmesine döner.
    private static var attentionPeak: CGFloat = 0
    private static var lastActionAt = Date.distantPast

    static func noteAction() {
        attentionPeak = min(1, currentAttention(at: Date()) + 0.22)
        lastActionAt = Date()
    }

    static func currentAttention(at now: Date) -> CGFloat {
        let dt = now.timeIntervalSince(lastActionAt)
        guard dt >= 0, dt < 16 else { return 0 }
        return attentionPeak * CGFloat(exp(-dt / 4.0))
    }
}

struct WanderingEye: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan
    }

    @StateObject private var gazeMotion = GazeMotion()
    private var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    var body: some View {
        let paused = !EffectsSettings.ambientOn || reduceMotion
        TimelineView(.animation(
            minimumInterval: EffectsSettings.ambientMinInterval(
                maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 30.0),
            paused: paused)
        ) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            // K49 — TABAN LFA-SEANS ŞİDDETİ (yönetmen: "LFA'dakinin
            // aynısını istiyorum, takip bile etmiyor"): K46'nın 0.6 idle
            // tabanı kaymayı 2-3 piksele düşürüyordu — görünmez. Yönetmenin
            // LFA'da sevdiği his SEANS halidir (active 1.0/0.16): göz artık
            // HER AN o şiddette izler; attention üstüne binince omegatsu'ya
            // (1.6/0.30) tırmanır. K46 attention mekaniği korunur.
            let att = WanderingEyeGate.currentAttention(at: tl.date)
            let _ = {
                gazeMotion.gain = 1.0 + att * 0.6
                gazeMotion.lockSpeed = 0.16 + att * 0.14
            }()
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                // K45 — KONUM HESAP DEĞİL, GERÇEĞİN KENDİSİ (yönetmen:
                // "LFA'daki yeri doğru olan; diğer sayfaları yine yanlış
                // yapmışsın"): K44'ün formül kopyası iki yerden kayıyordu —
                // LFA sahnesi tam-ekran çerçevede + figür faz ölçeğiyle
                // (%90 idle) çizili. Artık LFA'daki göz GERÇEK global
                // koordinatını köprüye yazar; gezgin göz TAM oraya konar.
                // Köprü boşsa (figürlü sahne hiç açılmadı) idle-sahne
                // hesabı: aynı formül, %90 ölçek dahil.
                let gf = geo.frame(in: .global)
                let wf = min(w * 0.52, h * 0.48)
                let hf = wf * 1.077
                let base: CGPoint = {
                    if let g = WanderingEyeGate.eyeBaseGlobal {
                        return CGPoint(x: g.x - gf.minX, y: g.y - gf.minY)
                    }
                    return CGPoint(
                        x: w * 0.5 + wf * 0.035 * 0.90,
                        y: (h * 0.12 + hf * 0.37) * 0.90)
                }()
                let bob = CGFloat(sin(t * 2.5) * 2.0)
                let gozC = CGPoint(
                    x: base.x + gazeMotion.gaze.dx * wf * 0.022,
                    y: base.y + bob + gazeMotion.gaze.dy * hf * 0.014)
                // Mevcut göz dili — ReaderFigure kuyu-gözüyle AYNI değerler
                // (K39: görünüş evrilmez), nabız da aynı tempoda.
                let pulse = 0.55 + 0.45 * (0.5 + 0.5 * sin(t * 1.3))
                let haloR = normalize(9.5)
                Canvas(rendersAsynchronously: false) { ctx, _ in
                    let halo = Path(ellipseIn: CGRect(
                        x: gozC.x - haloR, y: gozC.y - haloR,
                        width: haloR * 2, height: haloR * 2))
                    ctx.fill(halo, with: .radialGradient(
                        Gradient(colors: [
                            accent.opacity(0.5 * pulse), accent.opacity(0),
                        ]),
                        center: gozC, startRadius: 0, endRadius: haloR))
                    let core = Path(ellipseIn: CGRect(
                        x: gozC.x - normalize(3.8),
                        y: gozC.y - normalize(1.5),
                        width: normalize(7.6), height: normalize(3)))
                    ctx.fill(core, with: .color(
                        .white.opacity(0.9 * pulse)))
                }
                .opacity(WanderingEyeGate.figureOnScreen ? 0 : 1)
            }
        }
        // K45 — LFA sahnesi (FocusChamberEnvironment) tam-ekran çerçevede
        // yaşar; gezgin gözün çerçevesi de AYNI olmalı ki koordinatlar
        // birebir örtüşsün (safe-area farkı K44 kaymasının yarısıydı).
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { gazeMotion.start() }
        .onDisappear { gazeMotion.stop() }
    }
}
