import UIKit

public enum ContentAreaMode { case safe, full }

@MainActor // ← TÜM type ana aktöre izole
public struct Normalize {
    private static let baseWidth: CGFloat  = 393
    private static let baseHeight: CGFloat = 852
    private static var mode: ContentAreaMode = .safe

    public static func configure(contentArea: ContentAreaMode) {
        self.mode = contentArea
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

    private static var scaleWidth: CGFloat  { currentUsableSize().width  / baseWidth }
    private static var scaleHeight: CGFloat { currentUsableSize().height / baseHeight }
    private static var scale: CGFloat { min(scaleWidth, scaleHeight) }

    public static func normalizeHorizontal(_ size: CGFloat) -> CGFloat { size * scaleWidth }
    public static func normalizeVertical(_ size: CGFloat) -> CGFloat { size * scaleHeight }
    public static func normalize(_ size: CGFloat) -> CGFloat { size * scale }
}

// Global kısayollar da ana aktörde çağrılsın:
@MainActor public func normalize(_ size: CGFloat) -> CGFloat { Normalize.normalize(size) }
@MainActor public func normalizeWidth(_ size: CGFloat) -> CGFloat { Normalize.normalizeHorizontal(size) }
@MainActor public func normalizeHeight(_ size: CGFloat) -> CGFloat { Normalize.normalizeVertical(size) }
