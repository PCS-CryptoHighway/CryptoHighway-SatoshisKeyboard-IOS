//
//  MultiTouchTapView.swift
//  CryptoHighway
//
//  LFA gameplay'inde 4 parmağa kadar simultaneous multi-touch destekler.
//  SwiftUI .onTapGesture + .gesture(DragGesture) single-touch + exclusive
//  davranır; bu UIKit view her parmağı bağımsız olarak takip eder:
//
//  - Bir parmak gameArea'da kayarken (swipe → Dash) başka parmak tap atabilir (Normal).
//  - Aynı anda 4 parmak farklı tap'ler atabilir; hepsi sırayla işlenir.
//  - Hareket eşiği `swipeThresholdPt` üstüne çıkarsa o touch swipe sayılır,
//    altındaysa tap. `touchesEnded` anında ayrım yapılır → race-free.
//
//  Performans (120Hz ProMotion bütçesi):
//  - touch state per-touch dictionary; main thread'de O(1) start/end lookup.
//  - touchesMoved override edilmez (gerek yok), sadece begin + end + cancel.
//  - View'ın kendisi backgroundColor=.clear → render maliyeti sıfır.
//

import SwiftUI
import UIKit

struct MultiTouchTapView: UIViewRepresentable {
    /// Aynı anda işlenecek max parmak sayısı. Fazlası ignore edilir (cooldown yok).
    var maxTouches: Int = 4
    /// Bu pt mesafesinden fazlası swipe (Dash), altı tap (Normal).
    var swipeThresholdPt: CGFloat = 30
    var onTap: () -> Void
    var onSwipe: () -> Void
    /// 🔴 KONUMLU TAP — dokunuşun yatay ORANI (0 = sol kenar, 1 = sağ kenar).
    ///
    /// Verilirse `onTap` YERİNE çağrılır. Opsiyonel olmasının sebebi
    /// geriye uyumluluk değil, KAPSAM: `LFAPlayView` bölge ayrımı istemiyor
    /// ve imzasını değiştirmek onun sıcak yolunu gereksiz yere elden geçirirdi.
    ///
    /// Neden gerekti: boss fazında (Omegatsu) HER dokunuş `.onegetsu`
    /// gönderiliyordu ve Onegetsu 1.000.000 P1X istiyor. Prod ölçümü
    /// (2026-08-24): medyan oyuncunun P1X'i **3.000** — yani 43 oyuncunun
    /// 38'i fazın TAMAMINDA tek bir aksiyon bile kaydettiremiyordu.
    /// Reader kararı K-LFA-1: sağ = Onegetsu (seçenek), orta = Normal.
    var onTapAt: ((CGFloat) -> Void)? = nil
    /// 2026-05-08 — Press-down/press-up bridge (opt-in). iPhone-native press
    /// feedback için tap-DOWN anında scale depress, tap-UP'ta spring back.
    /// Default nil → mevcut callsite'lar etkilenmez. State değişimi UIView'da
    /// `Set<UITouch>` count > 0 olduğunda fire eder; tek parmak first-down,
    /// son parmak last-up için tetiklenir (multi-finger overlap'ta toggle yok).
    var onTouchDown: (() -> Void)? = nil
    var onTouchUp: (() -> Void)? = nil

    final class TouchView: UIView {
        var maxTouches: Int = 4
        var swipeThresholdPt: CGFloat = 30
        var onTap: (() -> Void)?
        var onSwipe: (() -> Void)?
        var onTapAt: ((CGFloat) -> Void)?
        var onTouchDown: (() -> Void)?
        var onTouchUp: (() -> Void)?

        /// Her aktif touch'ın başlangıç pozisyonu — touchesEnded'da swipe/tap ayrımı için.
        private var touchStartLocations: [ObjectIdentifier: CGPoint] = [:]

        override init(frame: CGRect) {
            super.init(frame: frame)
            commonInit()
        }

        required init?(coder: NSCoder) {
            super.init(coder: coder)
            commonInit()
        }

        private func commonInit() {
            isMultipleTouchEnabled = true
            backgroundColor = .clear
            isUserInteractionEnabled = true
            isExclusiveTouch = false
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            super.touchesBegan(touches, with: event)
            // 2026-05-05 — Faz 2.4: 5+ parmak silently drop ediliyordu.
            // Şimdi DEBUG'da log atılır, production'da etkisiz. Telemetri /
            // diagnostic için audit trail.
            #if DEBUG
            if touches.count + touchStartLocations.count > maxTouches {
                let dropped = (touches.count + touchStartLocations.count) - maxTouches
                print("⚠️ MultiTouchTapView: \(dropped) finger(s) dropped (cap \(maxTouches))")
            }
            #endif
            // 2026-05-08 — Press-down: ilk parmak değdiği an fire (overlap
            // sırasında 2-3-4. parmak için tekrar fire YOK). State çoklu tap'te
            // tek toggle → animation thrash YOK.
            let wasEmpty = touchStartLocations.isEmpty
            for touch in touches {
                if touchStartLocations.count >= maxTouches { break }
                touchStartLocations[ObjectIdentifier(touch)] = touch.location(in: self)
            }
            if wasEmpty && !touchStartLocations.isEmpty {
                onTouchDown?()
            }
        }

        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            super.touchesEnded(touches, with: event)
            for touch in touches {
                let key = ObjectIdentifier(touch)
                guard let startLoc = touchStartLocations[key] else { continue }
                let endLoc = touch.location(in: self)
                let dx = endLoc.x - startLoc.x
                let dy = endLoc.y - startLoc.y
                let distance = (dx * dx + dy * dy).squareRoot()
                touchStartLocations.removeValue(forKey: key)

                if distance >= swipeThresholdPt {
                    onSwipe?()
                } else if let onTapAt {
                    // Oran, dokunuşun BAŞLANGIÇ noktasından okunur: parmak
                    // kalkarken birkaç puan kayabilir ve bir sınır dokunuşu
                    // sessizce öbür bölgeye düşerdi. Niyet, temasın başladığı
                    // yerdedir.
                    let w = max(bounds.width, 1)
                    onTapAt(min(max(startLoc.x / w, 0), 1))
                } else {
                    onTap?()
                }
            }
            // 2026-05-08 — Press-up: tüm parmaklar kalktığında fire. Multi-
            // finger arasında toggle YOK; sadece son parmak kalktığında.
            if touchStartLocations.isEmpty {
                onTouchUp?()
            }
        }

        override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
            super.touchesCancelled(touches, with: event)
            for touch in touches {
                touchStartLocations.removeValue(forKey: ObjectIdentifier(touch))
            }
            // Cancel'da da press-up fire et — kart depress'te kalmasın.
            if touchStartLocations.isEmpty {
                onTouchUp?()
            }
        }
    }

    func makeUIView(context: Context) -> TouchView {
        let view = TouchView()
        view.maxTouches = maxTouches
        view.swipeThresholdPt = swipeThresholdPt
        view.onTap = onTap
        view.onTapAt = onTapAt
        view.onSwipe = onSwipe
        view.onTouchDown = onTouchDown
        view.onTouchUp = onTouchUp
        return view
    }

    func updateUIView(_ uiView: TouchView, context: Context) {
        uiView.maxTouches = maxTouches
        uiView.swipeThresholdPt = swipeThresholdPt
        uiView.onTap = onTap
        uiView.onTapAt = onTapAt
        uiView.onSwipe = onSwipe
        uiView.onTouchDown = onTouchDown
        uiView.onTouchUp = onTouchUp
    }
}
