//
//  LivingGlassLayer.swift
//  CryptoHighway
//
//  LIVING GLASS köprüsü + UYANIŞ töreni (Görsel Devrim · Yama 1 · VIZYON §5).
//  ------------------------------------------------------------------
//  LivingGlassLayer — nefes alan cam zemini (LivingGlass.metal) SwiftUI'a
//  bağlar. İş GPU'da; TimelineView yalnız saat taşır (30 fps yeter — bu bir
//  ZEMİN; 120 Hz talebi etkileşimin işidir, RDLMotion.akici oradan ister).
//  Nefes süresi RDLMotion.breathPeriod'dan gelir — metal sayı icat etmez.
//
//  AwakeningOverlay — "uyanış" açılışı: karanlık → kalp atışı (PulseHaptics)
//  → taban mantra harf harf yanar (MantraVault.base — kanon metin, yenisi
//  UYDURULMAZ) → perde kalkar. Uygulama açılışı başına BİR kez; dokunuş
//  atlar (25 yıllık oyuncuya zorla tören izletilmez). Ekran girişi başına
//  tek ceremony yasasına uyar (RDLMotion yasa 2 — buradaki TEK odur).
//

import SwiftUI
import UIKit

// MARK: - LIVING GLASS zemini

struct LivingGlassLayer: View {
    /// Dokunun canlılığı 0…1 — nötr oda düşük yaşar; faz/etkileşim yükseltebilir.
    var energy: Double = 0.5
    /// Doku rengi — kanondan gelir (varsayılan nötr oda: brandCyan).
    var tint: Color = .brandCyan

    // Graphics ayarı — Render Scale: tam-ekran shader'ın İÇ çözünürlüğü
    // (MatrixRainView deseni birebir; K15-d perf bağı). Kompozisyon world
    // uzayında kurulur, s×'te rasterize edilir, geriye büyütülür.
    @AppStorage(EffectsSettings.kRenderScale) private var renderScale: Double = 1.0

    private var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    var body: some View {
        // ambientOn kapalı ya da Reduce Motion → saat DURUR (statik tek kare:
        // doku yine güzel, hareket yok, pil maliyeti sıfır).
        let paused = !EffectsSettings.ambientOn || reduceMotion
        GeometryReader { geo in
            let s = CGFloat(Swift.max(0.5, Swift.min(1.0, renderScale)))
            // Zemin temposu: kendi 30fps tavanı + kullanıcının Frame Rate
            // Limit'i (hangisi gevşekse) — ReaderLoadingView kanonu (K15-d).
            TimelineView(.animation(
                minimumInterval: EffectsSettings.ambientMinInterval(
                    maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 30.0),
                paused: paused)
            ) { tl in
                let t = tl.date.timeIntervalSinceReferenceDate
                // Nefes fazı — RDL idle kanonu (breathPeriod=4.0 s ≈ 15/dk).
                let breath = 0.5 + 0.5 * sin(t * (2 * .pi / RDLMotion.breathPeriod))
                Rectangle()
                    .fill(ShaderLibrary.livingGlass(
                        .boundingRect,
                        .float(Float(t.truncatingRemainder(dividingBy: 86_400))),
                        .float(Float(energy * EffectsSettings.intensity)),
                        .float(Float(paused ? 0.5 : breath)),
                        .color(tint)
                    ))
            }
            .frame(width: geo.size.width * s, height: geo.size.height * s)
            .scaleEffect(1.0 / s, anchor: .topLeading)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - UYANIŞ töreni

struct AwakeningOverlay: View {
    /// Uygulama açılışı başına BİR kez — cihaza yazılmaz (her sabah yeni
    /// uyanış; UserDefaults çapası bilerek YOK, İLK-iddia mührü sınıfı değil).
    @MainActor static var hasAwakenedThisLaunch = false

    @State private var veil: Double = 1.0
    @State private var focusLineOpacity: Double = 0
    @State private var finished = false

    /// Kanon metin — taban mantra (yeni oyuncunun ilk teması; EN+TR lock-step).
    private var mantraText: String { AppLocale.t("lfa.mantra.base") }

    var body: some View {
        if !finished {
            ZStack {
                // K15-a — DÜZ HARF-YAKMA ÇÖPE. Uyanış, oyunun kanonik siyah
                // perdesiyle konuşur (ReaderLoadingView dili — "siyah ekranda
                // çıkan yazı muhteşem"): Matrix yağmuru MANTRAYI akıtır.
                Color.black.ignoresSafeArea()
                MatrixRainView(phrase: (mantraText.uppercased() + "  ").map { String($0) })
                    .ignoresSafeArea()

                // Odak satırı — perdenin tipografi kanonu BİREBİR
                // (ReaderLoadingView başlığı: inter bold + tracking + gölge).
                Text(mantraText)
                    .font(.inter(normalize(12), weight: .bold))
                    .tracking(2)
                    .foregroundStyle(Color.white.opacity(0.92))
                    .shadow(color: .black.opacity(0.9), radius: 4)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(28))
                    .padding(normalize(18))
                    .background(
                        // Yağmurdan ayrışma — kanondaki yumuşak radyal karartma
                        // (kenarlıklı kutu değil; ReaderLoadingView deseni).
                        RadialGradient(
                            colors: [Color.black.opacity(0.72), Color.black.opacity(0)],
                            center: .center,
                            startRadius: normalize(12),
                            endRadius: normalize(140)))
                    .opacity(focusLineOpacity)
            }
            .opacity(veil)
            .contentShape(Rectangle())
            .onTapGesture { finish(skipped: true) }   // oyuncu atlayabilir
            .onAppear { start() }
        }
    }

    private func start() {
        // Kalp atışı — perde karanlıkken iki vuruş (uyanışın nabzı).
        PulseHaptics.shared.heartbeat(beats: 2)
        // ÜÇ DUYU yasası (three_senses): göz yağmuru, parmak kalbi aldı —
        // kulak mantranın dub bas vuruşunu alır (sfx_mantra, kanon ses).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            SFXManager.shared.playEnhanced(ActionSound.mantra, haptic: .light)
        }
        // Odak satırı yağmur aktıktan bir nefes sonra belirir (reveal kanonu).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
            RDLMotion.akici(RDLMotion.reveal) { focusLineOpacity = 1 }
        }
        // Perde toplam ~3.6s yaşar (yağmur cümleyi okutur), sonra kalkar.
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
            guard !finished else { return }
            finish(skipped: false)
        }
    }

    private func finish(skipped: Bool) {
        guard !finished else { return }
        // Perde tek gövde hâlinde söner — Terminal altından ışıldar.
        RDLMotion.akici(RDLMotion.ceremony) {
            veil = 0
            focusLineOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + (skipped ? 0.3 : 0.95)) {
            finished = true
        }
    }
}

/// NewTerminalView kancası — açılış başına bir kez, celebrationsOn'a saygılı.
struct AwakeningHost: View {
    @State private var show = false

    var body: some View {
        ZStack {
            if show { AwakeningOverlay() }
        }
        .onAppear {
            guard !AwakeningOverlay.hasAwakenedThisLaunch,
                  EffectsSettings.celebrationsOn
            else { return }
            AwakeningOverlay.hasAwakenedThisLaunch = true
            show = true
        }
    }
}
