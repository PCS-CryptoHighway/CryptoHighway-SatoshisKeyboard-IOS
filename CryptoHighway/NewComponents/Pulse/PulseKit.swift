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

// MARK: - 2.5 · PulseWorld — vuruşun dünyaya yayılması (K18-c)

/// Rakamın vuruşu yalnız SAYIDA kalmaz — DÜNYA duyar. Vizyon §1'in aslı
/// buydu: "kazanç büyürken EKRAN ısınır" (yalnız sayı değil). K18 formülü:
/// vay, dokunuşa KİŞİSEL cevaptan doğar — zemin de cevap verir.
///
/// Mimari (K17 dersleriyle): timer YOK, state YOK, observation YOK.
/// TerminalValueCard her vuruşta buraya YAZAR; LivingGlassLayer zaten akan
/// TimelineView karesinde OKUR ve sönümü matematikle hesaplar. Kayıt + her
/// karede hesap — sıfırlanacak zamanlayıcı, donacak schedule yok.
@MainActor
enum PulseWorld {
    struct Vurus {
        var tone: PulseTone
        var magnitude: Double
        var at: TimeInterval   // timeIntervalSinceReferenceDate
    }

    private(set) static var son: Vurus?

    static func hit(tone: PulseTone, magnitude: Double) {
        son = Vurus(
            tone: tone, magnitude: magnitude,
            at: Date().timeIntervalSinceReferenceDate)
    }

    /// Sönümlü dünya-şiddeti: vuruş anında magnitude, ~2 sn'de yerleşir.
    /// `now` çağıranın saatinden gelir (LivingGlass'ın TimelineView karesi) —
    /// iki ayrı saat icat edilmez. (İlk vitrin karesi dersi: 0.55s sönüm +
    /// lineer karışım bu solgun zeminde GÖRÜNMEZ kalıyordu; sönüm uzadı.)
    static func spike(now: TimeInterval) -> (tone: PulseTone, level: Double)? {
        guard let v = son else { return nil }
        let age = now - v.at
        guard age >= 0, age < 3.0 else { return nil }
        let level = v.magnitude * exp(-age / 0.9)
        return level > 0.015 ? (v.tone, level) : nil
    }
}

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
    /// K18-e — DOĞUŞ FLAŞI: kopma ANININ kendisi (4 kollu köşeli yıldız,
    /// ~0.14s). "Doğuş yeri vay değil"in kökü doğuşun GÖRÜNMEMESİYDİ —
    /// parçalar beliriveriyordu; artık sayıdan KOPTUĞU an patlar.
    /// K19: yönetmen "biraz vaybe olmuş" dedi — DOKUNULMADI.
    var isBirthFlash: Bool = false
    /// K19 — ŞOK ÇİZGİSİ: vuruş anında rakam ucundan çakan uzun keskin ışık
    /// (flaşın "biraz vay" OLAY dilinin büyütülmesi; K19 idrak-testi dersi:
    /// vay olaydan gelir, doku cilasından değil).
    var isShockLine: Bool = false
    /// K18-e — türbülans tohumu: her kor dili kendi yalpasını taşır.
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
        // K19 — İDRAK TESTİ DERSİ: soyut kıymık İKİNCİL (sahne tozu); enerji
        // OLAY diline kaydı (flaş + şok çizgileri + uçan rakamlar).
        let count = Int((3 + m * 5) * EffectsSettings.intensity)
        guard count > 0 else { return }

        // K18-e — KOPMA ANI görünür olur: doğuşta tek köşeli flaş (yıldız).
        // K19: "biraz vaybe olmuş" — dokunulmadı.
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

        // K19 — ŞOK ÇİZGİLERİ: rakam ucundan çakan keskin ışıklar (~0.2s).
        // K21 (K20'nin "auto mod" düzeltmesi — iki YÖNETMEN FİKRİ):
        //  • çizgi SAYISI basılan/silinen RAKAMIN DEĞERİNDEN gelir
        //    (0-2→1, 3-5→2, 6-8→3, 9→4): rakamın kimliği efekte işler
        //  • çizgi BOYU BASAMAKLA uzar: tek haneli sayıda kısa, yedi
        //    hanede uzun — "en başından büyütme" yok, sayı büyüdükçe büyür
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

        for i in 0..<count {
            // Isı yukarı fışkırır (kıvılcım), don aşağı dökülür (kırık buz).
            let angleCenter: CGFloat = upward ? -.pi / 2 : .pi / 2
            // K18-e — koni SIKILDI (±0.85 her yöne püskürtüyordu; kopma
            // yönü okunmuyordu): ısı dar fıskiye, buz dökülme.
            let angle = angleCenter + CGFloat.random(
                in: upward ? -0.45...0.45 : -0.35...0.35)
            let speed = CGFloat.random(in: 55...(110 + 170 * m))
            // K16-b — glif parçacığı: basılan/silinen rakamın KENDİSİ uçar.
            // K19 — "sayıdan kopan şey yine SAYIDIR": glif sayısı şiddetle
            // ölçeklenir (küçük vuruşta 2, devde 5) — vay olan öğe büyüdü,
            // soyut kıymık küçülüp geriye çekildi.
            let carriesGlyph = glyph != nil && i < 2 + Int(m * 3)
            particles.append(SparkParticle(
                position: origin,
                velocity: CGVector(dx: cos(angle) * speed, dy: sin(angle) * speed),
                birth: now,
                lifetime: TimeInterval.random(in: 0.45...(0.7 + 0.4 * m))
                    * (carriesGlyph ? 1.2 : 1.0),
                size: CGFloat.random(in: 2.2...(3.4 + 2.0 * m)),
                tone: tone,
                magnitude: m,
                spin: CGFloat.random(in: -3...3) * (carriesGlyph ? 0.35 : 1.0),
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

/// K21 — YUVARLAK/KRİSTAL karşılaştırma anahtarı (yönetmenin açık sorusu:
/// "en baştaki yuvarlak mı daha iyi şu anki kristaller mi — netleştirmedin").
/// OYUN YOLU DAİMA .kristal; yalnız vitrin, CHW_SPARK_STIL=yuvarlak ortam
/// değişkeniyle en baştaki yuvarlak-nokta dilini kurar ki iki kare yan yana
/// çekilip hüküm verilebilsin. Glif/flaş/çizgi her iki modda aynı kalır —
/// soru yalnız PARÇA ŞEKLİ hakkındadır.
enum SparkStil {
    case kristal, yuvarlak
    @MainActor static var aktif: SparkStil = .kristal
}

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

                    // K18-e — DOĞUŞ FLAŞI: kopma anının 4 kollu köşeli
                    // yıldızı; hızla açılır (scale↑) ve söner. Halka/yuvarlak
                    // YASAK (K15-b) — bu keskin bir çatlaktır.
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

                    // K19 — ŞOK ÇİZGİSİ: origin'den yönde ÇAKAN keskin şerit.
                    // Boy hızla açılır (easeOut), genişlik/opaklık söner —
                    // yıldırım hissi. spin alanı YÖN taşır, size AZAMİ BOY.
                    if p.isShockLine {
                        let pr = CGFloat(progress)
                        let reach = p.size * (1 - (1 - pr) * (1 - pr))
                        // K20: kalınlık büyüdü — çizgi artık ekranda VARLIK.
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
                        bolt.addLine(to: CGPoint(x: reach, y: 0))       // sivri uç
                        bolt.addLine(to: CGPoint(x: reach * 0.55, y: thick))
                        bolt.closeSubpath()
                        let boltColor = p.tone.color(magnitude: p.magnitude)
                            .mixCompat(with: .white, by: 0.35)
                        line.fill(bolt, with: .color(boltColor))
                        continue
                    }

                    // K18-e — KOR TÜRBÜLANSI: ateş dili süzülürken yalpalar
                    // (her parçanın kendi tohumu); buz dümdüz sert düşer.
                    let sway: CGFloat = p.tone == .heat
                        ? sin(CGFloat(age) * 7 + p.seed) * 9 * CGFloat(age)
                        : 0
                    let x = p.position.x * size.width + p.velocity.dx * age + sway
                    let y = p.position.y * size.height + p.velocity.dy * age
                        + 0.5 * gravity * age * age
                    let fade = 1 - progress
                    // K18-e — KOR SÖNERKEN KARARIR (gerçek köz hikâyesi):
                    // ömrün son %40'ında renk köz→kömüre çöker, boy çekilir.
                    let dimming = p.tone == .heat
                        ? max(0, (progress - 0.6) / 0.4) : 0
                    let color = p.tone.color(magnitude: p.magnitude)
                        .mixCompat(with: .black, by: Double(dimming) * 0.7)

                    // Kıymık UÇUŞ YÖNÜNE bakar (anlık hız vektörü) + spin:
                    // kor süzülürken az döner, kırık buz takla atar.
                    let vy = p.velocity.dy + gravity * age
                    let heading = atan2(vy, p.velocity.dx)
                    let spinRate: CGFloat = p.tone == .heat ? 0.35 : 1.6
                    let angle = heading + p.spin * spinRate * age

                    var shard = context
                    shard.translateBy(x: x, y: y)
                    shard.rotate(by: .radians(Double(angle)))
                    shard.opacity = fade

                    // K16-b — GLİF PARÇACIĞI: rakamın kendisi kopup uçar.
                    // Kıymık yerine monospace rakam çizilir (MatrixRain'in
                    // context.draw(Text) tekniği); hafif salınır, takla atmaz.
                    if let g = p.glyph {
                        let glyphText = Text(g)
                            .font(.system(
                                size: p.size * 4.6, weight: .black,
                                design: .monospaced))
                            .foregroundColor(color)
                        shard.draw(shard.resolve(glyphText), at: .zero, anchor: .center)
                        continue
                    }

                    // K21 — vitrin karşılaştırması: yuvarlak modda en baştaki
                    // dil (düz daire) çizilir; oyun yolunda bu dal ÖLÜDÜR.
                    if SparkStil.aktif == .yuvarlak {
                        let r = p.size * 1.1
                        let dot = Path(ellipseIn: CGRect(
                            x: -r, y: -r, width: r * 2, height: r * 2))
                        shard.fill(dot, with: .color(color))
                        continue
                    }

                    // Gövde — uca sivrilen, kuyruğu ÇENTİKLİ şerit (kırık dil):
                    // ısıda uzun kor izi, buzda kısa keskin cam kırığı.
                    // K18-e — kor sönerken BOY da çekilir (köz küçülür).
                    let shrink = 1 - dimming * 0.45
                    let len = p.size * (p.tone == .heat ? 6.0 : 3.6) * shrink
                    let wid = p.size * (p.tone == .heat ? 1.0 : 1.35) * shrink
                    var body = Path()
                    body.move(to: CGPoint(x: len / 2, y: 0))          // sivri uç
                    body.addLine(to: CGPoint(x: -len / 2, y: -wid / 2))
                    body.addLine(to: CGPoint(x: -len * 0.28, y: 0))   // kuyruk çentiği
                    body.addLine(to: CGPoint(x: -len / 2, y: wid / 2))
                    body.closeSubpath()
                    shard.fill(body, with: .color(color))

                    // Uç çekirdeği — küçük beyaz elmas (en sıcak/en keskin nokta).
                    // K18-e — BUZ IŞIK YAKALAR: düşen cam kırığının ucu ara ara
                    // parlar (dönüş fazına bağlı glint); kor'da elmas kararmayla
                    // birlikte söner (köz ucu da soğur).
                    let glint: CGFloat = p.tone == .frost
                        ? 0.55 + 0.45 * max(0, sin(CGFloat(age) * 11 + p.seed))
                        : 1 - dimming * 0.85
                    let c = wid * 0.9
                    var tip = Path()
                    tip.move(to: CGPoint(x: len / 2, y: 0))
                    tip.addLine(to: CGPoint(x: len / 2 - c * 1.6, y: -c / 2))
                    tip.addLine(to: CGPoint(x: len / 2 - c * 2.4, y: 0))
                    tip.addLine(to: CGPoint(x: len / 2 - c * 1.6, y: c / 2))
                    tip.closeSubpath()
                    shard.fill(tip, with: .color(.white.opacity(0.95 * Double(glint))))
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
