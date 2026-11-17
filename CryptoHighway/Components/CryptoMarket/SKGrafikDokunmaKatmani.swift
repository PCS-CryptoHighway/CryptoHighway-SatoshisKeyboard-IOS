//
//  SKGrafikDokunmaKatmani.swift
//  CryptoHighway
//
//  X365 — grafiğin dokunma katmanı (`CandleStickGraph` › `OverlayGestureView`). Eski SwiftUI
//  `DragGesture(minimumDistance: 0)` dokunuşun ilk anında başlıyor, kaydırma görünümünün sürüklemesini hiç başlatmıyordu
//  (`.simultaneousGesture` de yetmedi — cihazda ölçüldü, `TF-2017-kanit/x365-piyasa-liste/`). Burada aynı üç hareket
//  UIKit tanıyıcılarıyla, KAYDIRMA GÖRÜNÜMÜYLE AÇIK BİR SÖZLEŞMEYLE kurulur:
//    · YATAY sürükleme → grafik kayar. Sayfanın sürüklemesi grafiğinkinin düşmesini bekler (`shouldBeRequiredToFailBy`);
//      grafiğinki yalnız ilk hareketi yatay seçilirse başlar (`SKGrafikSuruklemeYonu`) → DİKEY sürükleme sayfayı kaydırır.
//    · 0,4 sn basılı tutma (< 15 pt) → inceleme; parmak gezdikçe nokta izlenir (tanınınca sayfa kaymaz).
//    · iki parmak → yakınlaştırma (yatay sürüklemeyle birlikte olabilir, eskisi gibi).
//  Görünüm çizmez; yalnız dokunuş. iOS 17.6'da da çalışır (UIViewRepresentable).
//

import SwiftUI
import UIKit

struct SKGrafikDokunmaKatmani: UIViewRepresentable {
    /// Yatay sürükleme: başlangıçtan bu yana x çevirisi (pt). `bitti` gelene dek artarak.
    var kaydir: (CGFloat) -> Void
    /// İnceleme: parmağın katmandaki konumu.
    var incele: (CGPoint) -> Void
    /// Yakınlaştırma: başlangıçtan bu yana ölçek (MagnificationGesture değeriyle aynı anlam).
    var yakinlastir: (CGFloat) -> Void
    /// Sürükleme / inceleme bitti (ya da iptal).
    var bitti: () -> Void
    /// Yakınlaştırma bitti.
    var yakinlastirmaBitti: () -> Void

    func makeCoordinator() -> Koordinator { Koordinator(self) }

    func makeUIView(context: Context) -> UIView {
        let v = UIView()
        v.backgroundColor = .clear
        let k = context.coordinator
        let pan = UIPanGestureRecognizer(target: k, action: #selector(Koordinator.panla(_:)))
        pan.maximumNumberOfTouches = 1
        pan.delegate = k
        let uzun = UILongPressGestureRecognizer(target: k, action: #selector(Koordinator.uzunBas(_:)))
        uzun.minimumPressDuration = 0.4
        uzun.allowableMovement = 15
        uzun.delegate = k
        let cimdik = UIPinchGestureRecognizer(target: k, action: #selector(Koordinator.cimdikle(_:)))
        cimdik.delegate = k
        [pan, uzun, cimdik].forEach(v.addGestureRecognizer)
        k.pan = pan
        k.cimdik = cimdik
        return v
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.katman = self
    }

    final class Koordinator: NSObject, UIGestureRecognizerDelegate {
        var katman: SKGrafikDokunmaKatmani
        weak var pan: UIPanGestureRecognizer?
        weak var cimdik: UIPinchGestureRecognizer?

        init(_ katman: SKGrafikDokunmaKatmani) { self.katman = katman }

        // Evre kararı saf (`SKGrafikDokunmaKarari.evre`, nöbet x365 T): parmak kalkınca / iptalde `bitti`.
        @objc func panla(_ g: UIPanGestureRecognizer) {
            switch SKGrafikDokunmaKarari.evre(hamDurum: g.state.rawValue) {
            case .suruyor: katman.kaydir(g.translation(in: g.view).x)
            case .bitti: katman.bitti()
            case .yok: break
            }
        }

        @objc func uzunBas(_ g: UILongPressGestureRecognizer) {
            switch SKGrafikDokunmaKarari.evre(hamDurum: g.state.rawValue) {
            case .suruyor: katman.incele(g.location(in: g.view))
            case .bitti: katman.bitti()
            case .yok: break
            }
        }

        @objc func cimdikle(_ g: UIPinchGestureRecognizer) {
            switch SKGrafikDokunmaKarari.evre(hamDurum: g.state.rawValue) {
            case .suruyor: katman.yakinlastir(g.scale)
            case .bitti: katman.yakinlastirmaBitti()
            case .yok: break
            }
        }

        /// Grafiğin sürüklemesi yalnız ilk hareketi YATAYSA başlar; dikeyde düşer, sayfa kayar.
        func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
            guard g === pan, let p = g as? UIPanGestureRecognizer else { return true }
            let t = p.translation(in: p.view)
            let h = p.velocity(in: p.view)
            return SKGrafikDokunmaKarari.panBaslar(dx: t.x, dy: t.y, vx: h.x, vy: h.y)   // saf karar (nöbet x365 T)
        }

        /// Sayfanın (kaydırma görünümünün) sürüklemesi grafiğinkinin düşmesini bekler: yatayda grafik, dikeyde sayfa.
        func gestureRecognizer(_ g: UIGestureRecognizer, shouldBeRequiredToFailBy diger: UIGestureRecognizer) -> Bool {
            g === pan && diger.view is UIScrollView && diger is UIPanGestureRecognizer
        }

        /// Yakınlaştırma yatay sürüklemeyle birlikte tanınabilir (eski `simultaneousGesture(MagnificationGesture())`).
        func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith diger: UIGestureRecognizer) -> Bool {
            (g === cimdik && diger === pan) || (g === pan && diger === cimdik)
        }
    }
}
