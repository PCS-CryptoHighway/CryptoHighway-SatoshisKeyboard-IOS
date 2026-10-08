//
//  TimerProgressView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.02.2026.
//
//  iOS Item Terminal perf onarımı (2026-10-02): geri sayım halkası artık
//  CORE ANIMATION'da. Eski gövde `TimelineView(.animation(minimumInterval:
//  1/30, paused: …))` idi; `paused` yalnız gövde değerlendirilirken
//  hesaplandığından (tetik her 5 sn yenilenir) halka fiilen HEP açıktı ve
//  her tik SwiftUI görünüm grafiğini uyandırıp KÖK yerleşimini yeniden
//  kuruyordu (`sample`, Item Terminal OFFERS: ana thread tikinin 755/950
//  örneği; COINS'te — halka yok — 12 ms/s, OFFERS'ta 145 ms/s).
//  Şimdi: iki `CAShapeLayer` (iz + ilerleme), `strokeEnd` tetik anından
//  süre sonuna DOĞRUSAL iner (render server; ana thread 0). Görsel aynı:
//  aynı renkler/opaklık, aynı çizgi, 12'den başlayıp saat yönünde.
//

import SwiftUI
import UIKit

struct TimerProgressView: View {
    let triggerDate: Date
    let duration: TimeInterval
    let color: Color
    let lineWidth: CGFloat

    var body: some View {
        TimerProgressKoprusu(
            triggerDate: triggerDate, duration: duration,
            color: UIColor(color), lineWidth: lineWidth
        )
        .allowsHitTesting(false)
    }
}

private struct TimerProgressKoprusu: UIViewRepresentable {
    let triggerDate: Date
    let duration: TimeInterval
    let color: UIColor
    let lineWidth: CGFloat

    func makeUIView(context: Context) -> TimerProgressHalkasi {
        let v = TimerProgressHalkasi(frame: .zero)
        v.uygula(color: color, lineWidth: lineWidth, triggerDate: triggerDate, duration: duration)
        return v
    }

    func updateUIView(_ v: TimerProgressHalkasi, context: Context) {
        v.uygula(color: color, lineWidth: lineWidth, triggerDate: triggerDate, duration: duration)
    }
}

private final class TimerProgressHalkasi: UIView {
    private let iz = CAShapeLayer()
    private let ilerleme = CAShapeLayer()
    private var triggerDate = Date.distantPast
    private var duration: TimeInterval = 1
    private var observer: NSObjectProtocol?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear
        for l in [iz, ilerleme] {
            l.fillColor = nil
            l.contentsScale = UIScreen.main.scale
            layer.addSublayer(l)
        }
        ilerleme.lineCap = .round
        // SwiftUI: `.rotationEffect(.degrees(-90))` — halka 12'den başlar.
        ilerleme.transform = CATransform3DMakeRotation(-.pi / 2, 0, 0, 1)
        // Arka plana inince CA animasyonu düşer; öne gelince kalan süreden kurulur.
        observer = NotificationCenter.default.addObserver(
            forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main
        ) { [weak self] _ in self?.animasyonuKur() }
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    deinit { if let observer { NotificationCenter.default.removeObserver(observer) } }

    func uygula(color: UIColor, lineWidth: CGFloat, triggerDate: Date, duration: TimeInterval) {
        CATransaction.begin(); CATransaction.setDisableActions(true)
        iz.strokeColor = color.withAlphaComponent(0.2 * color.cgColor.alpha).cgColor
        ilerleme.strokeColor = color.cgColor
        iz.lineWidth = lineWidth
        ilerleme.lineWidth = lineWidth
        CATransaction.commit()
        let yeniTetik = triggerDate != self.triggerDate || duration != self.duration
        self.triggerDate = triggerDate
        self.duration = max(0.001, duration)
        if yeniTetik { animasyonuKur() }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let r = bounds
        CATransaction.begin(); CATransaction.setDisableActions(true)
        iz.frame = r; ilerleme.frame = r
        let yol = UIBezierPath(ovalIn: r).cgPath
        iz.path = yol; ilerleme.path = yol
        CATransaction.commit()
        if ilerleme.animation(forKey: "geriSayim") == nil { animasyonuKur() }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { animasyonuKur() }
    }

    /// `progress = max(0, 1 − elapsed/duration)` — eski formül, doğrusal; kalan
    /// süre boyunca `strokeEnd` o değerden 0'a iner, sonra durur (eski
    /// `paused` niyeti: süre dolunca tik yok).
    private func animasyonuKur() {
        let gecen = Date().timeIntervalSince(triggerDate)
        let ilerlemeDegeri = max(0, 1.0 - gecen / duration)
        CATransaction.begin(); CATransaction.setDisableActions(true)
        ilerleme.removeAnimation(forKey: "geriSayim")
        ilerleme.strokeEnd = 0
        CATransaction.commit()
        guard ilerlemeDegeri > 0, window != nil, bounds.width > 0 else { return }
        let a = CABasicAnimation(keyPath: "strokeEnd")
        a.fromValue = ilerlemeDegeri
        a.toValue = 0
        a.duration = ilerlemeDegeri * duration
        a.timingFunction = CAMediaTimingFunction(name: .linear)
        ilerleme.add(a, forKey: "geriSayim")
    }
}
