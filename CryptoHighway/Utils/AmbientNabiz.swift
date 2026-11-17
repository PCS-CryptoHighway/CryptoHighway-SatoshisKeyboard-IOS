//
//  AmbientNabiz.swift
//  CryptoHighway
//
//  `AmbientBreath`in KATMAN kipi (543-b) — ayrıntı aşağıdaki tip belgesinde.
//

import SwiftUI
import UIKit

/// NABIZ NOKTASI — aynı sürücünün KATMAN kipi (543-b, 2026-11-01).
///
/// Ölçüldü (548 P02 oynatıcı · 544-b Terminal, ana iş parçacığı yığınları):
/// `AmbientBreath { faz in nokta.opacity(…) }` her 20 fps karesinde içeriği
/// yeniden değerlendiriyordu — `TimelineView` + `AmbientBreath.body` +
/// `SKCanliRozeti.nokta` her biri ~6–7 ms/s, içlerinde her karede
/// `Normalize.computeUsableSize` ~5–6 ms/s. İçerik yalnız opaklıksa
/// SwiftUI'nin kare başına işi gereksizdir: bu kip opaklığı Core Animation'a
/// verir (render sunucusu sürer, uygulama iş parçacığında kare başına iş 0).
/// Tüketiciler: LIVE rozeti noktası · sunum ⓘ nabzı (dolgu + halka, `SKSunumPaneli`) · Activity hero halkası
/// (X361, `.cember`: `AmbientBreath` 20 fps gövdesi Activity boştayken ana iş parçacığının tek kare sürücüsüydü).
///
/// Aynı kurallar: kapılar (`ambientOn` · Hareketi Azalt · Düşük Güç · önde ·
/// görünür) kapalıyken animasyon KURULMAZ, nokta dinlenmede (faz 0.5 =
/// opaklık 0.75; ⓘ halkası ölçek 1,175 · opaklık 0.5) durur · `AmbientGate` tekilliği aynı anahtarla · faz duvar
/// saatinden türetilir (eski `sin(2πt/P)` ile aynı an, @State tohumu yok) ·
/// kare hızı 20 fps tabanı (`preferredFrameRateRange`).
struct AmbientNabiz: View {
    /// Çizim biçimi; ikisi de aynı faz `faz ∈ [0,1]` (eski `AmbientBreath` kapanışının `faz`ı).
    enum Bicim: Equatable {
        /// Dolu daire, opaklık `dip + (tepe − dip) × faz` (LIVE noktası: 0.5 ↔ 1.0 · ⓘ dolgusu: 0.18 ↔ 0.40).
        case nokta(dip: Double, tepe: Double)
        /// Çizgili daire, ölçek `1 + olcek × faz`, opaklık `1 − faz` (ⓘ halkası: 1 pt · 0.35).
        case halka(cizgi: CGFloat, olcek: Double)
        /// X361 · KENARA YASLI çizgili daire, ölçek sabit, opaklık `dip + (tepe − dip) × faz` — SwiftUI
        /// `Circle().strokeBorder(renk.opacity(…), lineWidth: cizgi)` ile aynı çizim (çizgi çerçevenin İÇİNDE; tek renkli
        /// tek çizgide `renk.opacity(x)` ≡ katman opaklığı x). Tüketici: Activity hero halkası (0.05 ↔ 0.15, 3 pt).
        case cember(cizgi: CGFloat, dip: Double, tepe: Double)

        /// Kapı kapalıyken faz 0.5 (eski `content(0.5)`).
        var dinlenme: (opaklik: Float, olcek: CGFloat) {
            switch self {
            case let .nokta(dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1)
            case let .halka(_, olcek): return (0.5, CGFloat(1 + olcek * 0.5))
            case let .cember(_, dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1)
            }
        }
    }

    /// DEBUG tekillik anahtarı — `AmbientBreath` ile aynı defter.
    let screenKey: String
    var period: Double = RDLMotion.breathPeriod
    let renk: Color
    var bicim: Bicim = .nokta(dip: 0.5, tepe: 1.0)
    /// Çap; `nil` = önerilen alanı doldurur (ⓘ'nin `.background` / `.overlay`ı).
    var cap: CGFloat? = nil

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var onde = UIApplication.shared.applicationState == .active
    @State private var gorunur = false
    /// X361 · denetim tur 17 madde 1 — Düşük Güç ve «ambient» ayarı GÖZLENİR. `AmbientBreath` iki değeri her 20 fps
    /// tikinde yeniden okuyordu: ekran açıkken Düşük Güç açılınca (ya da ayar kapanınca) nefes bir sonraki karede
    /// dinlenmeye inerdi. Katman kipinde tik yok; gövde bu iki değer değişince yeniden koşmalı ki kapı yeniden
    /// değerlendirilsin. Kapı hâlâ CANLI değeri okur (`nabizAcik`); bu iki kopya yalnız yeniden değerlendirmeyi tetikler.
    @State private var dusukGuc = ProcessInfo.processInfo.isLowPowerModeEnabled
    @AppStorage(EffectsSettings.kAmbient) private var ambientAyari: Bool = true

    private var nabizAcik: Bool {
        EffectsSettings.ambientOn
            && ambientAyari
            && !reduceMotion
            && !ProcessInfo.processInfo.isLowPowerModeEnabled
            && !dusukGuc
            && onde
            && gorunur
    }

    var body: some View {
        AmbientNabizKatmani(acik: nabizAcik, period: period, renk: UIColor(renk), bicim: bicim)
            .frame(width: cap, height: cap)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
            // X361 · tur 17 — güç durumu değişince kapı yeniden değerlendirilir (bildirim herhangi bir iş parçacığından gelir).
            .onReceive(NotificationCenter.default.publisher(for: Notification.Name.NSProcessInfoPowerStateDidChange)
                .receive(on: RunLoop.main)) { _ in
                dusukGuc = ProcessInfo.processInfo.isLowPowerModeEnabled
            }
            .onAppear { gorunur = true }
            .onDisappear { gorunur = false }
            #if DEBUG
            .onAppear { AmbientGate.register(screenKey) }
            .onDisappear { AmbientGate.unregister(screenKey) }
            #endif
            // 547-b d1: sürücünün o an atıp atmadığı deftere — eş (`AmbientNabizEsi`) bunu izler.
            .onChange(of: nabizAcik, initial: true) { _, a in AmbientNabizDurumu.ortak.bildir(screenKey, atiyor: a) }
            .onDisappear { AmbientNabizDurumu.ortak.bildir(screenKey, atiyor: false) }
    }
}

/// Hangi sürücü (`screenKey`) şu an atıyor — 547-b d1 (iniş denetimi Z1, KARAR 97). Sürücü yalnız LIVE
/// rozetinde kurulur; OFFLINE/CONNECTING'de rozet nabzı yok, eşi de atmaz (ekranın tek canlılık işareti
/// bağlantı yokken durur — pilot `_zemin.css:75`). Yazan yalnız `AmbientNabiz`, okuyan yalnız eşler.
final class AmbientNabizDurumu: ObservableObject {
    static let ortak = AmbientNabizDurumu()
    @Published private(set) var atan: Set<String> = []

    func bildir(_ anahtar: String, atiyor: Bool) {
        guard atan.contains(anahtar) != atiyor else { return }
        if atiyor { atan.insert(anahtar) } else { atan.remove(anahtar) }
    }
}

/// Gövde yalnız kapı, renk ya da biçim değişince güncellenir; kare başına SwiftUI işi yok.
private struct AmbientNabizKatmani: UIViewRepresentable {
    let acik: Bool
    let period: Double
    let renk: UIColor
    let bicim: AmbientNabiz.Bicim

    func makeUIView(context: Context) -> AmbientNabizGorunumu { AmbientNabizGorunumu() }

    func updateUIView(_ v: AmbientNabizGorunumu, context: Context) {
        v.renk = renk
        v.period = period
        v.bicim = bicim
        v.acik = acik
    }
}

/// Daire `CAShapeLayer`: nokta dolgu, halka yola ORTALI çizgi (SwiftUI `Circle().stroke` ile aynı).
final class AmbientNabizGorunumu: UIView {
    static let anahtar = "ambient.nabiz"

    override class var layerClass: AnyClass { CAShapeLayer.self }
    private var sekil: CAShapeLayer { layer as! CAShapeLayer }

    /// 547-b (543-b denetimi Z2): periyot değişince süren animasyon yeni periyotla yeniden kurulur.
    var period: Double = RDLMotion.breathPeriod {
        didSet { if period != oldValue { layer.removeAnimation(forKey: Self.anahtar); tazele() } }
    }
    var renk: UIColor = .clear { didSet { boya() } }
    var bicim: AmbientNabiz.Bicim = .nokta(dip: 0.5, tepe: 1.0) {
        didSet { if bicim != oldValue { boya(); setNeedsLayout(); layer.removeAnimation(forKey: Self.anahtar); tazele() } }
    }
    var acik = false { didSet { if acik != oldValue { tazele() } } }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        boya()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) yok") }

    override func layoutSubviews() {
        super.layoutSubviews()
        sekil.path = UIBezierPath(ovalIn: bounds).cgPath
        // X361 · `.cember` kenara yaslıdır (`strokeBorder`): yol çizginin yarısı kadar içeride, çizgi çerçeveyi aşmaz.
        if case let .cember(cizgi, _, _) = bicim {
            sekil.path = UIBezierPath(ovalIn: bounds.insetBy(dx: cizgi / 2, dy: cizgi / 2)).cgPath
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        tazele()
    }

    private func boya() {
        switch bicim {
        case .nokta:
            sekil.fillColor = renk.cgColor
            sekil.strokeColor = nil
        case let .halka(cizgi, _), let .cember(cizgi, _, _):
            sekil.fillColor = nil
            sekil.strokeColor = renk.cgColor
            sekil.lineWidth = cizgi
        }
        let d = bicim.dinlenme
        layer.opacity = d.opaklik
        layer.transform = CATransform3DMakeScale(d.olcek, d.olcek, 1)
    }

    /// Fazı DUVAR SAATİNDEN türetilen nabız — ikinci tüketici (547-b P01 iz dairesi) aynı `period` ile
    /// kendi katmanına eklerse sürücüyle AYNI fazda atar; zamanlayıcı, @State ya da ikinci `AmbientGate`
    /// kaydı gerekmez (ekranın tek sürücüsü kayıtlı olandır, eşi yalnız fazı paylaşır). Faz 0 → 1 yarım
    /// periyotta, geri dönüşle tam tur = `period`, sinüs eğrisi, ≤ 20 fps.
    static func nabizAnimasyonu(period: Double, katman: CALayer,
                                bicim: AmbientNabiz.Bicim = .nokta(dip: 0.5, tepe: 1.0)) -> CAAnimation {
        let a: CAAnimation
        switch bicim {
        case let .nokta(dip, tepe):
            let o = CABasicAnimation(keyPath: "opacity")
            o.fromValue = dip
            o.toValue = tepe
            a = o
        case let .halka(_, olcek):
            let o = CABasicAnimation(keyPath: "opacity")
            o.fromValue = 1.0
            o.toValue = 0.0
            let b = CABasicAnimation(keyPath: "transform.scale")
            b.fromValue = 1.0
            b.toValue = 1.0 + olcek
            let g = CAAnimationGroup()
            g.animations = [o, b]
            a = g
        case let .cember(_, dip, tepe):
            // X361 · yalnız opaklık (ölçek sabit) — eski `opacity(0.10 + (faz − 0.5) × 0.10)` ile aynı uçlar.
            let o = CABasicAnimation(keyPath: "opacity")
            o.fromValue = dip
            o.toValue = tepe
            a = o
        }
        a.duration = period / 2
        a.autoreverses = true
        a.repeatCount = .infinity
        a.timingFunction = CAMediaTimingFunction(controlPoints: 0.37, 0, 0.63, 1)   // sinüs (easeInOutSine)
        // Eski `(sin(2πt/P) + 1) / 2` fazı: en dip an t ≡ 3P/4 (mod P); animasyon
        // o dipten başlamış sayılır → her kurulumda aynı duvar saati fazı.
        let t = Date().timeIntervalSinceReferenceDate
        let gecen = (t - 0.75 * period).truncatingRemainder(dividingBy: period)
        a.beginTime = katman.convertTime(CACurrentMediaTime(), from: nil) - gecen
        a.isRemovedOnCompletion = false
        a.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 20, preferred: 20)
        return a
    }

    private func tazele() {
        guard acik, window != nil else {
            layer.removeAnimation(forKey: Self.anahtar)
            return
        }
        guard layer.animation(forKey: Self.anahtar) == nil else { return }
        let a = Self.nabizAnimasyonu(period: period, katman: layer, bicim: bicim)
        layer.add(a, forKey: Self.anahtar)
    }
}
