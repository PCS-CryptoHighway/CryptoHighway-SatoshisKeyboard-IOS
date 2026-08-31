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
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                // K43 — GEOMETRİ LFA'DAKİYLE BİREBİR (yönetmen: "geometrisi
                // bozuk, LFA'daki gibi olsun"): dev ekran-menzili ÇÖPE;
                // izleyen göz KÜÇÜK ve KARARLI kayar — figür kuyusundaki
                // oranların aynısı (w_fig*0.022 / h_fig*0.014 → ekran
                // cinsinden w*0.0114 / w*0.0078). Taban üst-orta (beğenilen
                // konum) sabit.
                let gozC = CGPoint(
                    x: w * 0.5 + gazeMotion.gaze.dx * w * 0.0114,
                    y: h * 0.12 + gazeMotion.gaze.dy * w * 0.0078)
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
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onAppear { gazeMotion.start() }
        .onDisappear { gazeMotion.stop() }
    }
}
