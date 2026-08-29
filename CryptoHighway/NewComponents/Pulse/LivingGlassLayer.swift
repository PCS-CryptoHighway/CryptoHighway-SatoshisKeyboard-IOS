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
    /// Yakın plan rengi — kanondan (nötr oda: brandCyan).
    var tint: Color = .brandCyan
    /// Ufuk rengi — retrowave iki-tonunun uzak ucu (K16-c; kanondan).
    var tint2: Color = .brandPurple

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
                        .color(tint),
                        .color(tint2)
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

    @State private var litCount = 0
    @State private var veil: Double = 1.0
    @State private var mantraOpacity: Double = 1.0
    @State private var finished = false

    /// Kanon metin — taban mantra (yeni oyuncunun ilk teması; EN+TR lock-step).
    private let mantra = Array(AppLocale.t("lfa.mantra.base"))

    var body: some View {
        if !finished {
            ZStack {
                // K16-a — yönetmen hükmü: "ben sadece siyah zeminden bahsetmek
                // istemiştim... eski hali daha iyiydi." Matrix yağmuru ÇIKTI;
                // beğenilen HARF-HARF YAKMA animasyonu GERİ (DOKUNULMAZ).
                // Perdenin atmosferi: düz siyah + merkez odak derinliği.
                Color.black.ignoresSafeArea()

                // Odak derinliği — harflerin arkasında yumuşak karanlık çukur
                // (ReaderLoadingView'un radyal dili; "derinlik" hükmüne cevap).
                RadialGradient(
                    colors: [Color.black.opacity(0.0),
                             Color.black.opacity(0.85)],
                    center: .center,
                    startRadius: normalize(30),
                    endRadius: normalize(240)
                )
                .ignoresSafeArea()

                // Mantra — harf harf YANAR (K16-a: animasyon dokunulmaz).
                // Harf görseli yenilendi (K15-a "iğrenç" hükmü): yanma ANI
                // Matrix baş-karakteri gibi BEYAZ parlar, yerleşince yağmurun
                // yeşiline (brandTunes400) döner; geniş tracking nefes verir.
                HStack(spacing: 0) {
                    ForEach(mantra.indices, id: \.self) { i in
                        let lit = i < litCount
                        let isEmber = i == litCount - 1   // en son yanan — akkor
                        Text(String(mantra[i]))
                            .font(.system(
                                size: normalize(19), weight: .black,
                                design: .monospaced))
                            .tracking(normalize(3))
                            .foregroundStyle(
                                isEmber ? Color.white
                                    : Color.brandTunes400.opacity(lit ? 0.92 : 0))
                            .shadow(
                                color: (isEmber ? Color.white : Color.brandTunes400)
                                    .opacity(lit ? 0.55 : 0),
                                radius: normalize(isEmber ? 10 : 5))
                            .animation(RDLMotion.state, value: litCount)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(20))
                .opacity(mantraOpacity)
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
        // ÜÇ DUYU yasası (three_senses): göz harfleri, parmak kalbi aldı —
        // kulak mantranın dub bas vuruşunu alır (sfx_mantra, kanon ses).
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            SFXManager.shared.playEnhanced(ActionSound.mantra, haptic: .light)
        }

        let rm = UIAccessibility.isReduceMotionEnabled
        // Harf yakma temposu RDL stagger sözlüğünden (K16-a: zamanlama eski).
        let step = rm ? 0 : RDLMotion.stagger * 2
        for i in 0..<mantra.count {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55 + Double(i) * step) {
                litCount = i + 1
            }
        }
        // Cümle tam yanıp bir nefes durduktan sonra perde kalkar.
        let dwell = 0.55 + Double(mantra.count) * step + 1.1
        DispatchQueue.main.asyncAfter(deadline: .now() + dwell) {
            guard !finished else { return }
            finish(skipped: false)
        }
    }

    private func finish(skipped: Bool) {
        guard !finished else { return }
        // Perde + mantra birlikte söner — Terminal altından ışıldar.
        RDLMotion.akici(RDLMotion.ceremony) {
            veil = 0
            mantraOpacity = 0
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
