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

// (K26 raf mühürleri K28'de kalktı: birleşik plan "her şeyi durmadan yap"
//  emriyle LivingGlassLayer FocusChamber'a, AwakeningHost NewTerminalView'a
//  yeniden bağlandı — artık oyun yolundan çağrılıyorlar.)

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
                // K23 — zemin-vuruş bağı SÖKÜLDÜ (kakofoni yasası): zemin
                // sakin nefesinde kalır; vuruş yalnız sayıda yaşar.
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

/// Uyanış kapısı — uygulama açılışı başına BİR kez bayrağı (cihaza yazılmaz;
/// her sabah yeni uyanış). View struct'ının DIŞINDA: K17 tanı artığı olarak
/// @MainActor static üyenin View gövdesiyle etkileşim şüphesi sıfırlanır.
enum AwakeningGate {
    @MainActor static var hasAwakenedThisLaunch = false
}

struct AwakeningOverlay: View {
    @State private var litCount = 0
    @State private var curtain: Double = 1.0
    @State private var mantraOpacity: Double = 1.0
    @State private var finished = false

    /// Kanon metin — taban mantra (yeni oyuncunun ilk teması; EN+TR lock-step).
    private let mantra = Array(AppLocale.t("lfa.mantra.base"))

    /// K17 kapanışı — v3 (Text concat) ve v4 (AttributedString) SESSİZCE hiç
    /// çizmedi (vitrin kanıtlı); tek KANITLI çizim yolu v2'nin per-harf
    /// HStack'iydi (vitrin 14:26 karesi). v5: o iskelet AYNEN + tek kusuru
    /// olan tek-satır taşması kelime-korumalı İKİ SATIRLA çözüldü.
    private var lines: [[(ch: String, idx: Int)]] {
        let words = String(mantra).split(
            separator: " ", omittingEmptySubsequences: false)
        let half = mantra.count / 2
        var firstLine: [Substring] = []
        var secondLine: [Substring] = []
        var used = 0
        for w in words {
            if used <= half {
                firstLine.append(w)
                used += w.count + 1
            } else {
                secondLine.append(w)
            }
        }
        var out: [[(ch: String, idx: Int)]] = []
        var g = 0
        for lineWords in [firstLine, secondLine] where !lineWords.isEmpty {
            let line = lineWords.joined(separator: " ")
            var row: [(ch: String, idx: Int)] = []
            for c in line {
                row.append((ch: String(c), idx: g))
                g += 1
            }
            out.append(row)
            g += 1   // satırlar arasındaki (görünmeyen) boşluk da sayılır
        }
        return out
    }

    var body: some View {
        if !finished {
            ZStack {
                // K16-a: "ben sadece siyah zeminden bahsetmiştim" — perde düz
                // siyah; beğenilen HARF-HARF yakma DOKUNULMAZ (v2 iskeleti).
                Color.black.opacity(curtain).ignoresSafeArea()

                // Yakma dili (K15-a onarımı): yanan uç BEYAZ AKKOR, yerleşen
                // Matrix yeşili; sönük harf görünmez.
                // 🔴 K17 KÖK BULGU: 42 per-harf .shadow = 42 offscreen yüzey
                // × ~14 tick/sn → render sunucusu DONUYOR (chamber'ın blur
                // dersinin kuzeni). Glow BLOKA TEK shadow olarak iner; akkor
                // vurgusu salt renkle (beyaz zaten baskın).
                VStack(spacing: normalizeHeight(8)) {
                    ForEach(0..<lines.count, id: \.self) { li in
                        HStack(spacing: 0) {
                            ForEach(lines[li], id: \.idx) { item in
                                let lit = item.idx < litCount
                                let ember = item.idx == litCount - 1
                                Text(verbatim: item.ch)
                                    .font(.system(
                                        size: normalize(19), weight: .black,
                                        design: .monospaced))
                                    .foregroundStyle(
                                        ember ? Color.white
                                            : Color.brandTunes400
                                                .opacity(lit ? 0.92 : 0))
                            }
                        }
                    }
                }
                // K17 nöbet dersi (offscreen_census): blok shadow da BÜYÜK
                // offscreen yüzeydir — kalktı. Akkor beyazı yeterli vurgu;
                // cihazda da bedavaya akıcılık.
                .padding(.horizontal, normalizeWidth(16))
                .opacity(mantraOpacity)

                // ATLAMA YÜZEYİ — jest DEĞİL DÜĞME (tap_jesti yasası: bir
                // KUMANDA ise `Button` olmalı; basılı-durum, odak merdiveni ve
                // VoiceOver düğme rolü onunla bedava gelir). Görünmez ama
                // TAM yüzey: perde nereye dokunursan kalkar.
                Button { finish(skipped: true) } label: {
                    Color.clear.contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .ignoresSafeArea()
                // ÜÇ DUYUNUN GÖZSÜZ HALİ — perde kör oyuncuya SESSİZ kalamaz:
                // mantra okunur, atlanabilir olduğu duyulur ve VoiceOver kaçışı
                // dokunmanın erişilebilir ikizidir (voiceover_kumanda Y1/Y2).
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(AppLocale.t("lfa.mantra.base")))
                .accessibilityHint(Text(AppLocale.t("a11y.awakening.skip")))
                .accessibilityAddTraits(.isButton)
                .accessibilityAction(.escape) { finish(skipped: true) }
            }
            .onAppear { start() }
        }
    }

    private func start() {
        // K17 tanı zinciri: sim'de ses/haptik/DisplayLink dokunuşları SwiftUI
        // render'ını DONDURUYOR (kanıt: DenemePerde saf-SwiftUI akarken tören
        // donuk). Simülatörde ÜÇ DUYUNUN yalnız GÖZÜ çalışır; cihazda tam set.
        #if !targetEnvironment(simulator)
        // Kalp atışı — perde karanlıkken iki vuruş (uyanışın nabzı).
        PulseHaptics.shared.heartbeat(beats: 2)
        // ÜÇ DUYU yasası: kulak mantranın dub bas vuruşunu alır (kanon ses);
        // ARKA kuyruktan (CoreAudio main'i rehin almasın).
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.55) {
            SFXManager.shared.playEnhanced(ActionSound.mantra, haptic: .light)
        }
        #endif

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
        // ÜÇ DUYU: atlamak bir KARARDIR ve karar parmakta da hissedilir.
        // Kendiliğinden bitişte YOK (oyuncu bir şey yapmadı, cevap verilmez).
        #if !targetEnvironment(simulator)
        if skipped { HapticManager.fire(.soft) }
        #endif
        // Perde + mantra birlikte söner — Terminal altından ışıldar.
        // Sim'de akici'nin FrameRatePump'ı (CADisplayLink) atlanır (K17 tanısı).
        #if targetEnvironment(simulator)
        // KAPI: perde YOL ALMAZ, SÖNER — sınıf `travel: false`. Yine de kapıdan
        // geçer: ayarı okuyup çağrı yolunda yok saymak, ayarı hiç sunmamaktan
        // kötüdür (reduce_motion_kapisi Y1).
        withAnimation(RDLMotion.honest(RDLMotion.ceremony, travel: false)) {
            curtain = 0
            mantraOpacity = 0
        }
        #else
        RDLMotion.akici(RDLMotion.ceremony) {
            curtain = 0
            mantraOpacity = 0
        }
        #endif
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
            guard !AwakeningGate.hasAwakenedThisLaunch,
                  EffectsSettings.celebrationsOn
            else { return }
            AwakeningGate.hasAwakenedThisLaunch = true
            show = true
        }
    }
}
