//
//  PulseKit.swift
//  CryptoHighway
//
//  PULSE — SAYILARIN FİZİĞİ (Görsel Devrim · Yama 1 · VIZYON-GORSEL.md §1)
//  ------------------------------------------------------------------
//  Kanonik feedback dili (RealizePop) OLAY anlarını konuşturur: kapanış,
//  ödül, likidasyon. PULSE ise AKIŞI konuşturur: değerin KENDİSİ yaşar —
//  numpad'e her dokunuş, her quote güncellemesi sayıya kan pompalar.
//  RealizePop'un yerine geçmez, ALTINA döşenir (o dosyadaki $+5 referans
//  efekti DOKUNULMAZDIR — HUKUM-DEFTERI.md).
//
//  Üç enstrüman:
//   1. ValueHeat      — delta → yön/şiddet/renk matematiği (saf, testlenebilir)
//   2. PulseHaptics   — CHHapticEngine desenleri (tick/crescendo/heartbeat/freeze);
//                       HapticManager'ın UIKit tek-vuruşlarının yapamadığı
//                       SÜREKLİ desenler. hapticEnabled toggle'ına saygılı.
//   3. SparkField     — tek-atış kıvılcım parçacıkları (Canvas + TimelineView;
//                       parçacık bitince timeline DURAKLAR — repeatForever YOK,
//                       boşta CPU sıfır).
//
//  Gate disiplini: görsel yoğunluk EffectsSettings'e tabidir (flashesOn /
//  intensity); reduceMotion'da parçacık üretilmez. Renk sözlüğü: ısı =
//  amber→köz (kazanç/artış), don = buz mavisi (azalış). brandRed ASLA —
//  kırmızı THE HURT'ın dilidir, akış canlılığına sızmaz (RealizePop kanunu).
//

import CoreHaptics
import SwiftUI
import UIKit

// MARK: - 1 · ValueHeat — delta matematiği

/// Akış nabzının tonu. `heat` = artış (ısınır), `frost` = azalış (soğur).
/// Kayıp draması DEĞİL — numpad silmek de frost'tur; yargı yok, sıcaklık var.
enum PulseTone {
    case heat
    case frost

    /// Nabız rengi — RealizePop renk kanununa uyumlu: kazanç tarafı doktrin
    /// sıcaklığı (amber→köz), azalış tarafı nötr buz. Kırmızı YASAK.
    /// Renkler KANONDAN gelir (RDL token yasası): pulseEmber / pulseIce çifti.
    func color(magnitude: Double) -> Color {
        switch self {
        case .heat:
            // amber (ılık) → pulseEmber (köz, UNSTOPPABLE dili) arası ısınma.
            return Color.brandAmber.mixCompat(
                with: .pulseEmber, by: magnitude)
        case .frost:
            // buz çifti: açık → derin. (brandRed değil — bkz. başlık.)
            return Color.pulseIceLight.mixCompat(
                with: .pulseIceDeep, by: magnitude * 0.8)
        }
    }
}

/// Delta → (ton, şiddet 0…1). Şiddet logaritmik: 1'lik değişimle 1M'lik
/// değişim aynı nabzı atmaz, ama 1M sonsuz da değildir (tavan 1.0).
enum ValueHeat {
    static func measure(old: Double, new: Double) -> (tone: PulseTone, magnitude: Double)? {
        let delta = new - old
        guard delta != 0 else { return nil }
        // Oransal + mutlak karışım: küçük tabanda oran, büyük tabanda log ölçek.
        let base = max(abs(old), 1)
        let ratio = min(abs(delta) / base, 1.0)
        let logPart = min(log10(1 + abs(delta)) / 6.0, 1.0)   // 10^6 → tavan
        let magnitude = min(max(ratio * 0.6 + logPart * 0.6, 0.12), 1.0)
        return (delta > 0 ? .heat : .frost, magnitude)
    }
}

// MARK: - 2 · PulseHaptics — Core Haptics desen motoru

/// HapticManager (UIKit) TEK vuruş çalar; PulseHaptics DESEN çalar:
/// crescendo (yükselen seri), heartbeat (uyanış kalbi), freeze (buz çatlaması),
/// tick (akış tıkı — şiddet parametreli, throttle'lı).
/// Donanım desteklemiyorsa (eski cihaz/iPad) sessizce HapticManager'a düşer.
@MainActor
final class PulseHaptics {
    static let shared = PulseHaptics()

    private var engine: CHHapticEngine?
    private let supportsHaptics = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    private var lastTick = Date.distantPast

    private init() {}

    /// K17 vitrin tanısı: simülatörde CHHapticEngine/CoreAudio zinciri SwiftUI
    /// render sunucusunu DONDURUYOR (ekran ilk karede kalıyor; loglar akmaya
    /// devam ediyor — sinsi). Simülatörde titreşim zaten yok: tüm desenler
    /// no-op. GERÇEK CİHAZ DAVRANIŞI BİREBİR AYNI.
    private var simulatorNoop: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    /// Toggle guard — SFXManager.hapticEnabled'a HapticManager.fire ile aynı saygı.
    private var enabled: Bool { !simulatorNoop && SFXManager.shared.hapticEnabled }

    private func runningEngine() -> CHHapticEngine? {
        guard supportsHaptics else { return nil }
        if let e = engine { return e }
        do {
            let e = try CHHapticEngine()
            e.playsHapticsOnly = true
            // Motor kesilirse (arka plan, ses kesintisi) bir sonraki desende
            // yeniden kurulur — burada state'i düşürmek yeterli.
            e.stoppedHandler = { [weak self] _ in
                Task { @MainActor in self?.engine = nil }
            }
            e.resetHandler = { [weak self] in
                Task { @MainActor in self?.engine = nil }
            }
            try e.start()
            engine = e
            return e
        } catch {
            engine = nil
            return nil
        }
    }

    private func play(_ events: [CHHapticEvent], curves: [CHHapticParameterCurve] = []) {
        guard enabled else { return }
        guard let e = runningEngine() else { return }
        do {
            let pattern = try CHHapticPattern(events: events, parameterCurves: curves)
            let player = try e.makePlayer(with: pattern)
            try player.start(atTime: CHHapticTimeImmediate)
        } catch {
            // Desen çalınamadıysa sessiz kal — his eksilir, oyun kırılmaz.
        }
    }

    /// Akış tıkı — değer değişiminde şiddet-ölçekli tek mikro vuruş.
    /// 80ms throttle: numpad'de hızlı yazan parmak titreşim seline boğulmaz.
    func tick(magnitude: Double) {
        guard !simulatorNoop else { return }
        let now = Date()
        guard now.timeIntervalSince(lastTick) > 0.08 else { return }
        lastTick = now
        guard supportsHaptics else {
            HapticManager.fire(.soft)   // eski donanım: en yakın tek vuruş
            return
        }
        let m = Float(min(max(magnitude, 0), 1))
        play([
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.25 + m * 0.5),
                    .init(parameterID: .hapticSharpness, value: 0.3 + m * 0.4),
                ],
                relativeTime: 0)
        ])
    }

    /// Crescendo — kazanç serisinin yükselen nabzı (0.9s, yumuşak→tok).
    /// PULSE'ta büyük artışlarda; ileride LFA koşusu da kullanabilir.
    func crescendo(magnitude: Double) {
        guard !simulatorNoop else { return }
        guard supportsHaptics else {
            HapticManager.fire(.heavy)
            return
        }
        let m = Float(min(max(magnitude, 0), 1))
        let steps = 5
        var events: [CHHapticEvent] = []
        for i in 0..<steps {
            let t = Double(i) * 0.14
            let rise = Float(i) / Float(steps - 1)
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.2 + rise * (0.4 + m * 0.4)),
                    .init(parameterID: .hapticSharpness, value: 0.25 + rise * 0.45),
                ],
                relativeTime: t))
        }
        play(events)
    }

    /// Kalp atışı — LIVING GLASS "uyanış" açılışının nabzı. lub-DUB × vuruş.
    /// Süre kısa ve TEK ATIŞ (tören bitince biter; döngü yok).
    func heartbeat(beats: Int = 2, bpm: Double = 52) {
        guard !simulatorNoop else { return }
        guard supportsHaptics else {
            HapticManager.fire(.heavy)
            return
        }
        let period = 60.0 / bpm
        var events: [CHHapticEvent] = []
        for i in 0..<max(beats, 1) {
            let t = Double(i) * period
            // lub — tok, yumuşak
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.85),
                    .init(parameterID: .hapticSharpness, value: 0.18),
                ],
                relativeTime: t))
            // DUB — hafif gecikmeli, daha yumuşak
            events.append(CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.55),
                    .init(parameterID: .hapticSharpness, value: 0.12),
                ],
                relativeTime: t + 0.16))
        }
        play(events)
    }

    /// Buz çatlaması — sert düşüşün dokunuşu: keskin kırılma + sönen gerilim.
    /// (THE HURT'un dünyası değil — onun draması RealizePop'ta; bu yalnız
    /// akıştaki soğuma. Kısa, yargısız, tek atış.)
    func freeze(magnitude: Double) {
        guard !simulatorNoop else { return }
        guard supportsHaptics else {
            HapticManager.fire(.rigid)
            return
        }
        let m = Float(min(max(magnitude, 0), 1))
        let events = [
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.5 + m * 0.4),
                    .init(parameterID: .hapticSharpness, value: 0.9),
                ],
                relativeTime: 0),
            CHHapticEvent(
                eventType: .hapticContinuous,
                parameters: [
                    .init(parameterID: .hapticIntensity, value: 0.25 + m * 0.2),
                    .init(parameterID: .hapticSharpness, value: 0.6),
                ],
                relativeTime: 0.05,
                duration: 0.22),
        ]
        // Gerilim sönümü — continuous şiddeti 0'a akar (çatlak yerleşir).
        let curve = CHHapticParameterCurve(
            parameterID: .hapticIntensityControl,
            controlPoints: [
                .init(relativeTime: 0.05, value: 1.0),
                .init(relativeTime: 0.27, value: 0.0),
            ],
            relativeTime: 0)
        play(events, curves: [curve])
    }
}

// (K18-c'nin PulseWorld zemin-bağı K23'te söküldü — kakofoni yasası:
//  zemin sakin kalır, vuruş yalnız SAYIDA yaşar. HUKUM K23.)

// MARK: - 3 · SparkField — tek-atış kıvılcım parçacıkları

/// Tek kıvılcım tanesi. Ömrü bitince çizilmez; alan boşalınca timeline durur.
struct SparkParticle {
    var position: CGPoint
    var velocity: CGVector
    var birth: TimeInterval
    var lifetime: TimeInterval
    var size: CGFloat
    var tone: PulseTone
    var magnitude: Double
    var spin: CGFloat
    /// K16-b — rakam glifi: basılan/silinen rakamın KENDİSİ kopup uçar
    /// (sebep-sonuç bağı; yönetmenin spawn-yerinde fikrinin fantezi katmanı).
    var glyph: String? = nil
    /// K24 — KOPMA FLAŞI GERİ (yönetmen: "biraz vaybe olmuş … bu gidince
    /// ÜZÜLDÜM, demek ki bir şeyler hissettiriyordu" — yokluk testi geçti;
    /// K23 sökümünde silinmesi HATAYDI, hüküm sözlüğü dersi HUKUM K24).
    var isBirthFlash: Bool = false
    /// K24 — ŞOK ÇİZGİSİ GERİ ("biraz iyi" damgalıydı; K21 kuralları:
    /// sayısı rakam değerinden, boyu basamaktan).
    var isShockLine: Bool = false
    /// K24 — kor hikâyesi/buz ışıltısı tohumu (artık GLİFLERDE yaşar).
    var seed: CGFloat = 0
}

/// Kıvılcım alanı — burst üretir, Canvas her karede çizer.
/// DİSİPLİN: parçacık yokken `isActive=false` → TimelineView DURAKLAR
/// (repeatForever yasağının akış hâli: boşta sıfır iş).
@MainActor
final class SparkField: ObservableObject {
    @Published private(set) var isActive = false
    private(set) var particles: [SparkParticle] = []
    private var lastBurst = Date.distantPast

    /// Kıvılcım patlaması. `origin` birim-uzayda (0…1 × 0…1, view'a ölçeklenir).
    /// Gate: flashesOn kapalıysa hiç üretilmez; intensity sayıyı ölçekler;
    /// reduceMotion'da üretilmez (hareket hassasiyeti). 90ms throttle.
    func burst(
        at origin: CGPoint,
        tone: PulseTone,
        magnitude: Double,
        digits: Int = 1,
        glyph: String? = nil,
        now: TimeInterval = CACurrentMediaTime()
    ) {
        guard EffectsSettings.flashesOn else { return }
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        let wall = Date()
        guard wall.timeIntervalSince(lastBurst) > 0.09 else { return }
        lastBurst = wall

        let m = min(max(magnitude, 0), 1)
        // K24 — SAHNE YÖNETMEN KÜRASYONUDUR: yalnız damga almış öğeler.
        // Uçan rakamlar (İLK VAY) + kopma flaşı ("biraz vaybe" + yokluk
        // testi) + şok çizgileri ("biraz iyi"). Damgasızlar sahnede yok.
        let glifSayisi = Int(
            Double(2 + (m > 0.5 ? 1 : 0)) * EffectsSettings.intensity)
        guard glifSayisi > 0, glyph != nil else { return }

        // K24 — KOPMA FLAŞI GERİ: rakamın değiştiği an, değişen uçta tek
        // köşeli yıldız (K18-e değerleri aynen).
        particles.append(SparkParticle(
            position: origin,
            velocity: .zero,
            birth: now,
            lifetime: 0.14,
            size: 5.5 + 5.0 * m,
            tone: tone,
            magnitude: m,
            spin: 0,
            isBirthFlash: true))

        // K24 — ŞOK ÇİZGİLERİ GERİ (K21 kuralları — yönetmen fikirleri):
        // sayısı basılan/silinen RAKAMIN DEĞERİNDEN (0-2→1 … 9→4),
        // boyu BASAMAKTAN (tek hanede kısa, yedi hanede uzun).
        let rakamDegeri = glyph.flatMap { Int($0) } ?? Int(m * 9)
        let shockCount = 1 + min(3, rakamDegeri / 3)
        let upward = tone == .heat
        for k in 0..<shockCount {
            let base: CGFloat = upward ? -.pi / 2 : .pi / 2
            let fan: CGFloat = (CGFloat(k) - CGFloat(shockCount - 1) / 2) * 0.48
            particles.append(SparkParticle(
                position: origin,
                velocity: .zero,
                birth: now,
                lifetime: 0.22,
                size: 44 + 20 * CGFloat(min(digits, 8)) + 60 * m,
                tone: tone,
                magnitude: m,
                spin: base + fan + CGFloat.random(in: -0.08...0.08),
                isShockLine: true))
        }
        for _ in 0..<glifSayisi {
            // Isı yukarı fışkırır, don aşağı dökülür — sıkı koni.
            let angleCenter: CGFloat = upward ? -.pi / 2 : .pi / 2
            let angle = angleCenter + CGFloat.random(
                in: upward ? -0.45...0.45 : -0.35...0.35)
            let speed = CGFloat.random(in: 55...(110 + 170 * m))
            // K16-b — glif parçacığı: basılan/silinen rakamın KENDİSİ uçar.
            let carriesGlyph = glyph != nil
            particles.append(SparkParticle(
                position: origin,
                velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                birth: now,
                lifetime: TimeInterval.random(in: 0.5...(0.75 + 0.35 * m)),
                size: CGFloat.random(in: 2.6...(3.6 + 2.0 * m)),
                tone: tone,
                magnitude: m,
                spin: CGFloat.random(in: -1.1...1.1),
                glyph: carriesGlyph ? glyph : nil,
                seed: CGFloat.random(in: 0...(2 * .pi))))
        }
        isActive = true
    }

    /// Kare güncellemesi — Canvas çizmeden önce çağırır. Ölüler ayıklanır;
    /// alan boşalınca isActive düşer (timeline uyur).
    func prune(now: TimeInterval) {
        particles.removeAll { now - $0.birth > $0.lifetime }
        if particles.isEmpty && isActive {
            isActive = false
        }
    }
}

// MÜHÜR 2026-08-29 — `SparkCanvas` K26 RAFINDA: PULSE sahne bağı yönetmen
// hükmüyle söküldü (PBE = canlı görünüm; eklemeler tek tek, adıyla).
// Çağıransız durması karardır; "uçan rakamları ekle" emriyle geri bağlanır.
/// Kıvılcım tuvali — kapsayan view'ın ÜSTÜNE overlay olarak konur.
/// Dokunuşa görünmez (allowsHitTesting false), yerleşimi etkilemez.
struct SparkCanvas: View {
    @ObservedObject var field: SparkField

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: !field.isActive)) { timeline in
            Canvas { context, size in
                let now = timeline.date.timeIntervalSinceReferenceDate
                // Not: burst CACurrentMediaTime tabanlı; iki saat farklı akar.
                // Çizimde tek eksen kullan — parçacık yaşını kendi doğumundan ölç.
                _ = now
                let t = CACurrentMediaTime()
                field.prune(now: t)
                guard !field.particles.isEmpty else { return }

                context.blendMode = .plusLighter
                for p in field.particles {
                    let age = t - p.birth
                    let life = max(p.lifetime, 0.01)
                    let progress = min(age / life, 1)
                    // Fizik AYNEN (K15-b: his DOKUNULMAZ — "çok zevkli").
                    // Yalnız ŞEKİL değişti: yuvarlak YASAK (HUKUM K15-b) —
                    // kor kıymığı ve kırık buz KÖŞELİDİR. Blur yok, halka yok.
                    let gravity: CGFloat = p.tone == .heat ? 45 : 220

                    // K24 — KOPMA FLAŞI (geri): kopma anının 4 kollu köşeli
                    // yıldızı; hızla açılır, söner. Yuvarlak YASAK (K15-b).
                    if p.isBirthFlash {
                        let grow = 0.35 + 0.65 * CGFloat(progress)
                        let r = p.size * 2.2 * grow
                        let thin = r * 0.22
                        var star = Path()
                        for k in 0..<4 {
                            let a = CGFloat(k) * .pi / 2
                            star.move(to: CGPoint(
                                x: cos(a - 0.35) * thin, y: sin(a - 0.35) * thin))
                            star.addLine(to: CGPoint(x: cos(a) * r, y: sin(a) * r))
                            star.addLine(to: CGPoint(
                                x: cos(a + 0.35) * thin, y: sin(a + 0.35) * thin))
                            star.closeSubpath()
                        }
                        var flash = context
                        flash.translateBy(
                            x: p.position.x * size.width,
                            y: p.position.y * size.height)
                        flash.opacity = (1 - progress) * 0.95
                        flash.fill(star, with: .color(.white))
                        let tintStar = star.applying(
                            CGAffineTransform(scaleX: 0.62, y: 0.62))
                        flash.fill(tintStar, with: .color(
                            p.tone.color(magnitude: p.magnitude)))
                        continue
                    }

                    // K24 — ŞOK ÇİZGİSİ (geri): uçtan ÇAKAN keskin şerit;
                    // boy easeOut açılır, incelip söner. spin YÖN taşır.
                    if p.isShockLine {
                        let pr = CGFloat(progress)
                        let reach = p.size * (1 - (1 - pr) * (1 - pr))
                        let thick = max(1.0, 4.2 * (1 - pr))
                        var line = context
                        line.translateBy(
                            x: p.position.x * size.width,
                            y: p.position.y * size.height)
                        line.rotate(by: .radians(Double(p.spin)))
                        line.opacity = pow(1 - pr, 1.5)
                        var bolt = Path()
                        bolt.move(to: CGPoint(x: reach * 0.12, y: 0))
                        bolt.addLine(to: CGPoint(x: reach * 0.55, y: -thick))
                        bolt.addLine(to: CGPoint(x: reach, y: 0))
                        bolt.addLine(to: CGPoint(x: reach * 0.55, y: thick))
                        bolt.closeSubpath()
                        let boltColor = p.tone.color(magnitude: p.magnitude)
                            .mixCompat(with: .white, by: 0.35)
                        line.fill(bolt, with: .color(boltColor))
                        continue
                    }

                    // K24 — KOR HİKÂYESİ artık GLİFTE yaşar ("anlamlı"
                    // damgası — silinmez, taşınır): ısı glifi süzülürken
                    // hafif yalpalar, ömrünün sonunda közleşip KARARIR.
                    let sway: CGFloat = p.tone == .heat
                        ? sin(CGFloat(age) * 7 + p.seed) * 9 * CGFloat(age)
                        : 0
                    let x = p.position.x * size.width + p.velocity.dx * age + sway
                    let y = p.position.y * size.height + p.velocity.dy * age
                        + 0.5 * gravity * age * age
                    let dimming = p.tone == .heat
                        ? max(0, (progress - 0.6) / 0.4) : 0
                    let color = p.tone.color(magnitude: p.magnitude)
                        .mixCompat(with: .black, by: Double(dimming) * 0.7)
                    // K24 — BUZ IŞILTISI da GLİFTE ("anlamlı"): düşen rakam
                    // ara ara ışık yakalar (parlaklık nabzı).
                    let glint: Double = p.tone == .frost
                        ? 0.7 + 0.3 * Double(max(0, sin(CGFloat(age) * 11 + p.seed)))
                        : 1
                    let fade = Double(1 - progress) * glint

                    // Glif UÇUŞ YÖNÜNE bakar (anlık hız vektörü) + hafif spin.
                    let vy = p.velocity.dy + gravity * age
                    let heading = atan2(vy, p.velocity.dx)
                    let spinRate: CGFloat = p.tone == .heat ? 0.35 : 1.6
                    let angle = heading + p.spin * spinRate * age

                    var shard = context
                    shard.translateBy(x: x, y: y)
                    shard.rotate(by: .radians(Double(angle)))
                    shard.opacity = fade

                    // K16-b — GLİF PARÇACIĞI: rakamın kendisi kopup uçar
                    // (MatrixRain'in context.draw(Text) tekniği).
                    if let g = p.glyph {
                        let glyphText = Text(g)
                            .font(.system(
                                size: p.size * 4.6, weight: .black,
                                design: .monospaced))
                            .foregroundColor(color)
                        shard.draw(shard.resolve(glyphText), at: .zero, anchor: .center)
                        continue
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Renk yardımcıları

extension Color {
    /// iOS 17 uyumlu renk karışımı (Color.mix iOS 18+ olduğu için elde).
    /// by: 0 → self, 1 → other.
    func mixCompat(with other: Color, by fraction: Double) -> Color {
        let f = min(max(fraction, 0), 1)
        let a = UIColor(self)
        let b = UIColor(other)
        var (ar, ag, ab_, aa): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        var (br, bg, bb, ba): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        a.getRed(&ar, green: &ag, blue: &ab_, alpha: &aa)
        b.getRed(&br, green: &bg, blue: &bb, alpha: &ba)
        return Color(
            red: Double(ar + (br - ar) * f),
            green: Double(ag + (bg - ag) * f),
            blue: Double(ab_ + (bb - ab_) * f),
            opacity: Double(aa + (ba - aa) * f))
    }
}
