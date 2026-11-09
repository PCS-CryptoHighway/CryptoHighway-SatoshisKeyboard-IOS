//
//  ReaderPresence.swift
//  CryptoHighway
//
//  THE READER — usta SEANSTA yaşar (Görsel Devrim · Yama 2 · VIZYON §2).
//  ------------------------------------------------------------------
//  K28 birleşik plan: "Odaklandığında yaklaşır, dağıldığında uzaklaşır."
//  Kapüşonlu usta (ReaderFigure .kapuson — stüdyo seçimi V2; yönetmen
//  değiştirirse varyant tek satırdan döner) FocusChamber'ın arka duvarında
//  durur; ChamberPhase yükseldikçe YAKLAŞIR (opaklık + ölçek + hafif öne
//  eğilme). Nadir onay/RITUAL davranışları sonraki teslim.
//
//  Disiplin: kendi saatini LivingGlassLayer deseniyle taşır (ambientOn
//  kapalı ya da Reduce Motion → paused, statik tek kare); dokunuşa görünmez;
//  renkler kanondan (doktrin accent'i chamber'dan gelir); shadow/blur YOK.
//

import CoreMotion
import SwiftUI
import UIKit

// MARK: - K32 · RITUAL sinyali

extension Notification.Name {
    /// Zincir UZADIĞINDA (günün doktrini tamamlandı) post edilir —
    /// usta NADİR onayını verir. Tek-atış; nadir onay değerli onaydır.
    static let readerNod = Notification.Name("readerNod")
    /// K36 · THE GATE — kapı durumu DEĞİŞİNCE post edilir (object: Bool —
    /// true=dünya renkli). Kök yalnız bu olayda güncellenir (build 214).
    static let gateChanged = Notification.Name("gateChanged")
}

// MARK: - K29 · Bakış motoru (MLBB kostüm-kartı paralaksı)

/// Telefonun eğimini ustanın BAKIŞINA çevirir. Ekrana girişteki tutuş NÖTR
/// referanstır (MLBB hissi: nasıl tutarsan tut, oradan sapma takip edilir).
/// Cihaz-only (K17 sim-duyarlılığı: sim'de donanım dokunuşu yok → gaze=0,
/// mevcut görünüm birebir). Ekrandan çıkınca durur (pil); reduceMotion'da
/// hiç başlamaz. 30Hz + üstel yumuşatma — sarsak değil, süzülen bakış.
@MainActor
final class GazeMotion: ObservableObject {
    /// K50 — TEK GÖZ, TEK BAKIŞ: yönetmen "ikisini neden farklı yaptın,
    /// sadece The Reader'ın gözünü her yere koyacaktın" — figür gözü ve
    /// gezgin göz artık AYNI motoru paylaşır. Nötr referans, süzülme ve
    /// bakış vektörü sayfalar arasında KOPMAZ: göz kaldığı yerden sürer.
    static let shared = GazeMotion()

    @Published private(set) var gaze: CGVector = .zero
    /// K37-a — BASKI: takip şiddeti (menzil çarpanı) ve kilitlenme hızı
    /// dışarıdan (faz) sürülür — seans derinleştikçe bakış YAPIŞKANLAŞIR.
    var gain: CGFloat = 1.0
    var lockSpeed: CGFloat = 0.14
    private let manager = CMMotionManager()
    private var neutral: (roll: Double, pitch: Double)?
    /// K50 — kaç yüzey bakışı kullanıyor. Geçişlerde (LFA→Terminal)
    /// onAppear/onDisappear sırası belirsizdir; sayaç + gecikmeli durdurma
    /// motoru hiç kesmez — bakış hafızası yaşar. 0'a düşüp 0.6sn dolunca
    /// durur (pil disiplini korunur).
    private var kullanan = 0

    func edin() {
        kullanan += 1
        if kullanan == 1 { start() }
    }

    func birak() {
        kullanan = max(0, kullanan - 1)
        guard kullanan == 0 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            guard let self, self.kullanan == 0 else { return }
            self.stop()
        }
    }

    private func start() {
        #if !targetEnvironment(simulator)
        guard manager.isDeviceMotionAvailable,
              !UIAccessibility.isReduceMotionEnabled else { return }
        manager.deviceMotionUpdateInterval = 1.0 / 30.0
        manager.startDeviceMotionUpdates(to: .main) { [weak self] dm, _ in
            guard let self, let a = dm?.attitude else { return }
            if self.neutral == nil { self.neutral = (a.roll, a.pitch) }
            guard let n = self.neutral else { return }
            // ±0.5 rad (~29°) sapma tam bakış sayılır; ötesi kırpılır.
            // K31 — YÖN TERS: telefon sağa yatınca BAKAN ekrana göre sola
            // kayar; göz ONA döner ("bakanı izliyor" illüzyonu, sıfır ek
            // şarj — yönetmen: "hangisi şarjı az yiyorsa o").
            // K37-a — gain: baskı bakışının menzili (faz sürer).
            let hedef = CGVector(
                dx: max(-1, min(1, -(a.roll - n.roll) / 0.5 * self.gain)),
                dy: max(-1, min(1, -(a.pitch - n.pitch) / 0.5 * self.gain)))
            // Üstel yumuşatma — av izleyen bakış: acele etmez, bırakmaz.
            // lockSpeed fazla artar: yüksek fazda kilitlenme hızlanır.
            self.gaze = CGVector(
                dx: self.gaze.dx + (hedef.dx - self.gaze.dx) * self.lockSpeed,
                dy: self.gaze.dy + (hedef.dy - self.gaze.dy) * self.lockSpeed)
        }
        #endif
    }

    private func stop() {
        #if !targetEnvironment(simulator)
        manager.stopDeviceMotionUpdates()
        #endif
        neutral = nil
        gaze = .zero
    }
}

struct ReaderPresence: View {
    /// X107: fazın ölçeği TEK KAYNAK — çizim ve LFA koç satırı (`coachUstPay`) aynı sayıyı okur.
    static func olcek(_ phase: ChamberPhase) -> CGFloat {
        switch phase {
        case .idle: return 0.90
        case .active: return 1.00
        case .ultimate: return 1.07
        case .omegatsu: return 1.12
        }
    }
    var phase: ChamberPhase
    /// Doktrin rengi — chamber verir (kuşanılmamışta nötr cyan).
    var accent: Color = .brandCyan
    /// K33 — ZİNCİR KIRIĞI SOĞUMASI (VIZYON §4: "zincir kırılırsa The
    /// Reader'ın ekranı soğur"): true iken usta buz tonuna çekilir ve
    /// varlığı kısılır — yeni gün tamamlanana dek. Default false.
    var cold: Bool = false
    /// X60-E (C16) — kapüşon tepesinin tuvaldeki y'si (`nil` → özgün oran). Verilince
    /// faz ölçeği bu noktadan büyür: yaklaşan usta lentoya doğru UZAMAZ.
    var ustY: CGFloat? = nil

    private var reduceMotion: Bool { UIAccessibility.isReduceMotionEnabled }

    // K29 — bakış motoru: usta telefonun eğimiyle SENİ takip eder.
    // K50 — TEK GÖZ: paylaşılan motor; gezgin gözle aynı bakış hafızası.
    @ObservedObject private var gazeMotion = GazeMotion.shared
    // K32 — NADİR ONAY: zincir uzayınca ustanın tek-atış baş eğmesi.
    // K30 asalet yasasıyla çelişmez: bu SÜREKLİ oynama değil, kazanılmış
    // TEK seferlik törendir (VIZYON: "nadiren onaylar — nadir onay
    // değerli onaydır"); 0.9s'de biter, repeatForever YOK.
    @State private var nod: CGFloat = 0

    /// Faz → varlık eşlemesi: usta uzaktan gelir, doruğa doğru karşına diker.
    private var presence: (opacity: Double, scale: CGFloat, lift: CGFloat) {
        switch phase {
        case .idle: return (0.30, Self.olcek(phase), 0)        // arka duvarda, sessiz
        case .active: return (0.55, Self.olcek(phase), -4)     // seans başladı — yaklaşır
        case .ultimate: return (0.75, Self.olcek(phase), -8)   // omuzunun dibinde
        case .omegatsu: return (0.90, Self.olcek(phase), -10)  // tam karşında
        }
    }

    /// K37-a — BASKI eşlemesi ("staring at you — feel the pressure"):
    /// seans derinleştikçe bakış hem UZAR (gain) hem YAPIŞKANLAŞIR
    /// (lockSpeed). Idle'da tembel süzülme; Omegatsu'da kaçış yok.
    private var baski: (gain: CGFloat, lock: CGFloat) {
        switch phase {
        case .idle: return (0.6, 0.10)
        case .active: return (1.0, 0.16)
        case .ultimate: return (1.35, 0.24)
        case .omegatsu: return (1.6, 0.30)
        }
    }

    var body: some View {
        let paused = !EffectsSettings.ambientOn || reduceMotion
        // K37-a — faz her çizimde baskı ayarlarını motora işler (COARSE:
        // değerler yalnız faz değişince farklılaşır; atama ucuz).
        let _ = {
            gazeMotion.gain = baski.gain
            gazeMotion.lockSpeed = baski.lock
        }()
        TimelineView(.animation(
            minimumInterval: EffectsSettings.ambientMinInterval(
                maxFPS: EffectsSettings.maxFPS, floor: 1.0 / 30.0),
            paused: paused)
        ) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                ReaderFigure(
                    variant: .kapuson, time: t,
                    accent: cold
                        ? accent.mixCompat(with: .pulseIceDeep, by: 0.7)
                        : accent,
                    gaze: gazeMotion.gaze,
                    // K42 — SEANS DİSİPLİNİ (yönetmen: "LFA'da hâlâ dışarı
                    // çıkıyor — olmamış"): figürün gözü seans yüzeylerinde
                    // DAİMA kuyu içindedir (eski milimetrik hal). Sabit false.
                    eyeFree: false,
                    ustY: ustY)
                    // K39 — EKRAN-BOYU TUVAL: figür kendi içinde üst-merkez
                    // sabit boyda çizilir; gözün gezinme alanı TAM ekran.
                    .frame(width: w, height: h)
                    // X60-E (C16): tepe verilmişse ölçek ORADAN (tepe sabit kalır).
                    .scaleEffect(presence.scale, anchor: ustY.map { UnitPoint(x: 0.5, y: h > 0 ? $0 / h : 0) } ?? .top)
                    .opacity(presence.opacity * (cold ? 0.7 : 1))
                    .offset(y: presence.lift)
                    // K30 — figür paralaksı SÖKÜLDÜ (yönetmen: "sadece gözünü
                    // oynatmanı istemiştim… eskiden asil dururdu"): usta bir
                    // heykel gibi SABİT durur, yalnız GÖZBEBEĞİ takip eder.
                    // K32 — nadir onay: baş hafifçe öne eğilir (tabandan).
                    .rotationEffect(
                        .degrees(Double(nod) * 4), anchor: .bottom)
                    // Yaklaşma geçişi — faz değişiminde yumuşak yay
                    // (COARSE, faz frekansı; per-tap değil).
                    // KAPI: usta faz değişiminde YAKLAŞIR (ölçek + yükselti)
                    // — bu YOL ALMAKTIR, sınıf travel (reduce_motion_kapisi Y1).
                    .animation(RDLMotion.honest(RDLMotion.panel), value: phase)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        // K29 — bakış yalnız usta sahnedeyken yaşar (pil disiplini).
        // K41 — figür sahnedeyken KÖK gezgin göz söner (çift göz olmaz).
        .onAppear { gazeMotion.edin() }
        .onDisappear { gazeMotion.birak() }
        // K32 — RITUAL onayı: zincir uzadı sinyali gelince tek-atış eğilme.
        .onReceive(NotificationCenter.default.publisher(for: .readerNod)) { _ in
            guard !reduceMotion else { return }
            RDLMotion.akici(RDLMotion.reveal) { nod = 1 }
            RDLMotion.akici(RDLMotion.arrive.delay(0.45)) { nod = 0 }
        }
    }
}
