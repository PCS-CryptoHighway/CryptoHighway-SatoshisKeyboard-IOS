//
//  LFAMultiTouchSurface.swift
//  CryptoHighway
//
//  Plan §60 PASS 28 — Mobile rhythm game multi-touch input.
//
//  SwiftUI standart Button SADECE tek tap algılar — 4 parmakla atan kullanıcı
//  3 tap'i kaybeder. User'ın "tap loss" raporunun gerçek root-cause'u: iOS UI
//  multi-touch eksikliği (network/backend değil).
//
//  Çözüm: Cytus II / Phigros / Arcaea / Beatstar pattern'i — UIViewRepresentable
//  wrapper'ı altında UIView subclass, `isMultipleTouchEnabled = true`,
//  `touchesBegan(Set<UITouch>)` ile her parmağı ayrı işle.
//
//  Surface zone-agnostic — callback'te `location` ve `viewSize` verilir,
//  çağıran view kendi zone classification'ını yapar (Left/Right/Center).
//  Swipe (Dash) detection: touchesMoved'de mesafe threshold'u (>30pt).
//
//  Multi-touch garanti: 4 parmak aynı anda tap atarsa 4 ayrı onTap callback
//  tetiklenir, her biri WS message olarak backend'e gönderilir → LFA score
//  4 raw input olarak işlenir.
//

import SwiftUI
import UIKit

/// Internal UIView — raw multi-touch handler.
/// Apple WWDC standardı: touchesBegan/Moved/Ended override + isMultipleTouchEnabled.
final class LFAMultiTouchUIView: UIView {

    /// Tap callback — touchesEnded (no significant movement). Location surface coordinates.
    var onTap: ((CGPoint) -> Void)?

    /// Swipe callback — touchesMoved (>SWIPE_THRESHOLD). Start point + delta vector.
    var onSwipe: ((CGPoint, CGSize) -> Void)?

    /// Per-touch start tracking (UITouch is hashable).
    private var touchStartPoints: [UITouch: CGPoint] = [:]
    /// Touch'lar swipe olduğunda işaretle ki touchesEnded'de tap olarak tekrar tetiklenmesin.
    private var consumedAsSwipe: Set<UITouch> = []

    /// Pixel threshold — bu mesafeyi aşan touch movement Dash sayılır. Apple HIG
    /// touchSlop default 10pt, biz biraz daha yüksek tutuyoruz (yanlışlıkla
    /// kaymalar tap olarak kalsın).
    private static let SWIPE_THRESHOLD: CGFloat = 30

    override init(frame: CGRect) {
        super.init(frame: frame)
        // Multi-touch ÖZEL — default false'tur, açmak şart.
        isMultipleTouchEnabled = true
        // Surface tap'leri yakalar ama görsel render etmez (üstündeki content
        // görünür kalır, surface allowsHitTesting=true ile en üst layer).
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) { fatalError() }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        for touch in touches {
            touchStartPoints[touch] = touch.location(in: self)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        for touch in touches {
            // Zaten swipe olarak işaretlenmiş veya start point'i tracked değilse skip.
            guard !consumedAsSwipe.contains(touch),
                  let start = touchStartPoints[touch] else { continue }
            let cur = touch.location(in: self)
            let dx = cur.x - start.x
            let dy = cur.y - start.y
            let dist = hypot(dx, dy)
            if dist >= LFAMultiTouchUIView.SWIPE_THRESHOLD {
                // Dash tetiklendi.
                consumedAsSwipe.insert(touch)
                onSwipe?(start, CGSize(width: dx, height: dy))
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        for touch in touches {
            defer {
                touchStartPoints.removeValue(forKey: touch)
                consumedAsSwipe.remove(touch)
            }
            // Swipe olmadıysa = tap.
            guard !consumedAsSwipe.contains(touch),
                  let start = touchStartPoints[touch] else { continue }
            onTap?(start)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        for touch in touches {
            touchStartPoints.removeValue(forKey: touch)
            consumedAsSwipe.remove(touch)
        }
    }
}

/// SwiftUI wrapper — LFA gameplay area'sının üstüne mount edilir.
/// Visual content (button image'ları, glow halo'lar) altta `.allowsHitTesting(false)`
/// modifier ile pasif kalır; tüm tap detection bu surface'ten gelir.
///
/// Usage:
/// ```swift
/// ZStack {
///     // ... visual buttons (allowsHitTesting false)
///     LFAMultiTouchSurface(
///         onTap: { location, viewSize in
///             // location → zone classify → action
///         },
///         onSwipe: { start, delta, viewSize in
///             // dash
///         }
///     )
/// }
/// ```
struct LFAMultiTouchSurface: UIViewRepresentable {

    /// Tap event — location (surface coords) + viewSize (zone classification için).
    let onTap: (CGPoint, CGSize) -> Void

    /// Swipe event — start point + delta vector + viewSize.
    let onSwipe: (CGPoint, CGSize, CGSize) -> Void

    func makeUIView(context: Context) -> LFAMultiTouchUIView {
        let view = LFAMultiTouchUIView()
        return view
    }

    func updateUIView(_ uiView: LFAMultiTouchUIView, context: Context) {
        // Closure'ları her update'te yeniden bind et (state capture refresh).
        uiView.onTap = { [weak uiView] location in
            guard let view = uiView else { return }
            onTap(location, view.bounds.size)
        }
        uiView.onSwipe = { [weak uiView] start, delta in
            guard let view = uiView else { return }
            onSwipe(start, delta, view.bounds.size)
        }
    }
}
