//
//  AmbientNabizEsi.swift
//  CryptoHighway
//
//  `AmbientNabiz` sürücüsünün EŞİ (547-b) — ayrıntı aşağıdaki tip belgesinde.
//

import SwiftUI
import UIKit

/// SÜRÜCÜNÜN EŞİ (547-b, 2026-11-01) — ekranın kayıtlı nabız sürücüsüyle (LIVE rozeti) AYNI `period`
/// ve AYNI duvar saati fazında atan ikinci TÜKETİCİ. `AmbientGate` kaydı AÇMAZ (sürücü değil, eş):
/// fazı `AmbientNabizGorunumu.nabizAnimasyonu` fabrikasından alır, zamanlayıcı ya da @State yok.
/// Kapılar sürücünün beşlisi + SÜRÜCÜ ATIYOR (`AmbientNabizDurumu`, 547-b d1): rozet OFFLINE/CONNECTING'de
/// nabız kurmaz, eş de atmaz. Kapalıyken animasyon kurulmaz, daire tam opak (pilotun statiği).
/// Çizim: dolgu `renk × dolgu` + `cizgi` pt çerçeve; nabız bütün dairenin opaklığı `dip ↔ 1`.
/// Tüketici: P01 açık tur dairesi (pilot `.dots i.o` · `@keyframes nabiz 1.4s{50%{opacity:.25}}`).
struct AmbientNabizEsi: View {
    /// İzlenen sürücünün `screenKey`i (ekranın kayıtlı nabzı).
    let surucu: String
    let period: Double
    let renk: Color
    var dolgu: Double = 1
    var cizgi: CGFloat = 0
    var dip: Double = 0.25

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var onde = UIApplication.shared.applicationState == .active
    @State private var gorunur = false
    @ObservedObject private var durum = AmbientNabizDurumu.ortak

    /// Sürücünün beşlisi (`AmbientNabiz.nabizAcik`) + sürücü atıyor — eş, sürücü atmıyorken atmaz.
    private var nabizAcik: Bool {
        EffectsSettings.ambientOn && !reduceMotion && !ProcessInfo.processInfo.isLowPowerModeEnabled && onde && gorunur
            && durum.atan.contains(surucu)
    }

    var body: some View {
        AmbientNabizEsiKatmani(acik: nabizAcik, period: period, renk: UIColor(renk), dolgu: dolgu, cizgi: cizgi, dip: dip)
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
            .onAppear { gorunur = true }
            .onDisappear { gorunur = false }
    }
}

private struct AmbientNabizEsiKatmani: UIViewRepresentable {
    let acik: Bool
    let period: Double
    let renk: UIColor
    let dolgu: Double
    let cizgi: CGFloat
    let dip: Double

    func makeUIView(context: Context) -> AmbientNabizEsiGorunumu { AmbientNabizEsiGorunumu() }

    func updateUIView(_ v: AmbientNabizEsiGorunumu, context: Context) {
        v.ciz(renk: renk, dolgu: dolgu, cizgi: cizgi)
        v.ayarla(period: period, dip: dip, acik: acik)
    }
}

final class AmbientNabizEsiGorunumu: UIView {
    override class var layerClass: AnyClass { CAShapeLayer.self }
    private var sekil: CAShapeLayer { layer as! CAShapeLayer }
    private var period: Double = 0
    private var dip: Double = 0.25
    private var acik = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) yok") }

    override func layoutSubviews() {
        super.layoutSubviews()
        // SwiftUI `Circle().stroke` gibi yola ORTALI çizgi.
        sekil.path = UIBezierPath(ovalIn: bounds).cgPath
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        tazele()
    }

    func ciz(renk: UIColor, dolgu: Double, cizgi: CGFloat) {
        sekil.fillColor = renk.withAlphaComponent(dolgu).cgColor
        sekil.strokeColor = cizgi > 0 ? renk.cgColor : nil
        sekil.lineWidth = cizgi
    }

    func ayarla(period: Double, dip: Double, acik: Bool) {
        guard period != self.period || dip != self.dip || acik != self.acik else { return }
        self.period = period
        self.dip = dip
        self.acik = acik
        layer.removeAnimation(forKey: AmbientNabizGorunumu.anahtar)
        tazele()
    }

    private func tazele() {
        guard acik, window != nil, period > 0 else {
            layer.removeAnimation(forKey: AmbientNabizGorunumu.anahtar)
            layer.opacity = 1
            return
        }
        guard layer.animation(forKey: AmbientNabizGorunumu.anahtar) == nil else { return }
        let a = AmbientNabizGorunumu.nabizAnimasyonu(period: period, katman: layer, bicim: .nokta(dip: dip, tepe: 1.0))
        layer.add(a, forKey: AmbientNabizGorunumu.anahtar)
    }
}
