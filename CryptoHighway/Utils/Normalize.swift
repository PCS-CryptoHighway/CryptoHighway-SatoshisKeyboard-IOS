import UIKit

public enum ContentAreaMode { case safe, full }

@MainActor // ← TÜM type ana aktöre izole
public struct Normalize {
    private static let baseWidth: CGFloat  = 393
    private static let baseHeight: CGFloat = 852
    private static var mode: ContentAreaMode = .safe

    public static func configure(contentArea: ContentAreaMode) {
        self.mode = contentArea
        cached = nil // mod değişti → ölçek yeniden türetilir
    }

    // ══ ÖLÇEK ÖNBELLEĞİ (2026-08-12, §4.11-T6) ═══════════════════════════
    //
    // `scale` = `min(scaleWidth, scaleHeight)` idi ve İKİSİ DE ayrı ayrı
    // `currentUsableSize()` çağırıyordu: yani her `normalize()` çağrısı
    // sahne→pencere→bounds+insets zincirini İKİ KEZ yürüyordu. Bu fonksiyonun
    // repoda ~6.900 çağrı YERİ var ve çoğu sıcak view gövdelerinde.
    //
    // Önbellek ANAHTARLIDIR (kör değil) — `AppLocale.swift:51-54` emsali:
    // girdi (ölçü + mod) değişince farklı girdi kullanılır, bayat kalmaz.
    // Böylece dönme/split-view/mod değişimi doğru sonucu verir.
    //
    // KALAN MALİYET (dürüst not): `currentUsableSize()` çağrı başına HÂLÂ
    // BİR KEZ koşar. Onu da kaldırmak sahne-değişim bildirimiyle geçersiz
    // kılma ister; o adım YAPILMADI. Buradaki kazanç iki taramanın bire
    // inmesi + bölme/`min` işlemlerinin memoize edilmesidir.
    // Piksel farkı SIFIR: aynı girdiden aynı sayı üretilir.
    private struct ScaleKey: Equatable {
        let size: CGSize
        let mode: ContentAreaMode
    }
    private static var cached: (key: ScaleKey, w: CGFloat, h: CGFloat, s: CGFloat)?

    private static func scales() -> (w: CGFloat, h: CGFloat, s: CGFloat) {
        let size = currentUsableSize()
        let key = ScaleKey(size: size, mode: mode)
        if let c = cached, c.key == key { return (c.w, c.h, c.s) }
        let w = size.width / baseWidth
        let h = size.height / baseHeight
        let s = min(w, h)
        cached = (key, w, h, s)
        return (w, h, s)
    }

    private static func currentUsableSize() -> CGSize {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        let window = scene?.windows.first { $0.isKeyWindow }
        let bounds = window?.bounds.size ?? UIScreen.main.bounds.size
        let insets = window?.safeAreaInsets ?? .zero

        switch mode {
        case .safe:
            return .init(width: bounds.width,
                         height: bounds.height - (insets.top + insets.bottom))
        case .full:
            return bounds
        }
    }

    public static func normalizeHorizontal(_ size: CGFloat) -> CGFloat { size * scales().w }
    public static func normalizeVertical(_ size: CGFloat) -> CGFloat { size * scales().h }
    public static func normalize(_ size: CGFloat) -> CGFloat { size * scales().s }
}

// Global kısayollar da ana aktörde çağrılsın:
@MainActor public func normalize(_ size: CGFloat) -> CGFloat { Normalize.normalize(size) }
@MainActor public func normalizeWidth(_ size: CGFloat) -> CGFloat { Normalize.normalizeHorizontal(size) }
@MainActor public func normalizeHeight(_ size: CGFloat) -> CGFloat { Normalize.normalizeVertical(size) }
