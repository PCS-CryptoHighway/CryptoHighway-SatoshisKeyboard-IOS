//
//  ZoomGecisi.swift
//  CryptoHighway
//
//  indeks:26.6 (2026-09-10) — push/pop ZOOM geçişi, ÜÇ yerde, sürüm kapılı.
//
//  NE: iOS 18'in `.navigationTransition(.zoom(sourceID:in:))` geçişi — kart
//  büyüyerek detaya açılır, geri basınca aynı karta küçülerek döner. Sistem
//  geçişidir: UIKit sürer, kendi `withAnimation` yolumuzdan geçmez, Reduce
//  Motion açıkken sistem kendisi çapraz-solmaya düşer (RDL kapısı bu yüzden
//  burada YOK — kapı `withAnimation(.easeInOut(duration:` içindir).
//
//  NİYE BU ŞEKİL: kaynak (kart) ve varış (ekran) AYRI dosyalarda, sekme başına
//  ayrı `NavigationStack`te yaşıyor. İkisinin aynı `Namespace`i görmesi
//  gerekir; o yüzden `MainTabView` kökünde TEK `@Namespace` doğar ve
//  Environment'tan iner. Namespace SABİTTİR — kökte yeni bir gözlem açmaz.
//
//  SINIR (bilerek): üç yer bir NUMUNEDİR (kalemin kendi tarifi "3 yer ·
//  if #available"). Süpürme değil. iOS 17'de iki modifier de HİÇBİR ŞEY
//  yapmaz (kimlik değişmez, görünüm aynı).
//
//  ÖLÇÜM: "önce" = build 360 tabanı (OLCUM.md); "sonra" = bu build'in
//  otomatik `perf_sample` örnekleri (T22). Geçiş yalnız push/pop anında
//  çalışır; sürekli maliyeti yoktur.
//
import SwiftUI

private struct ZoomNamespaceKey: EnvironmentKey {
    static let defaultValue: Namespace.ID? = nil
}

extension EnvironmentValues {
    /// Kökte doğan tek zoom ad-uzayı; yoksa geçiş SESSİZCE standart push kalır.
    var zoomNamespace: Namespace.ID? {
        get { self[ZoomNamespaceKey.self] }
        set { self[ZoomNamespaceKey.self] = newValue }
    }
}

/// KAYNAK — dokunulan kart. `id` varışla birebir aynı olmalı.
private struct ZoomKaynagi: ViewModifier {
    let id: String
    @Environment(\.zoomNamespace) private var ns

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *), let ns {
            content.matchedTransitionSource(id: id, in: ns)
        } else {
            content
        }
    }
}

/// VARIŞ — açılan ekran. `id` kaynakla birebir aynı olmalı.
private struct ZoomVarisi: ViewModifier {
    let id: String
    @Environment(\.zoomNamespace) private var ns

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *), let ns {
            content.navigationTransition(.zoom(sourceID: id, in: ns))
        } else {
            content
        }
    }
}

extension View {
    /// Kartın kendisine: `.zoomKaynagi("coin-BTC")`
    func zoomKaynagi(_ id: String) -> some View { modifier(ZoomKaynagi(id: id)) }
    /// Detay ekranına: `.zoomVarisi("coin-BTC")`
    func zoomVarisi(_ id: String) -> some View { modifier(ZoomVarisi(id: id)) }
}

/// Üç numune yerin kimlikleri — kaynak ve varış AYNI sabiti okur ki bir
/// tarafta yazım hatası geçişi sessizce öldürmesin.
enum ZoomYeri {
    static func coin(_ symbol: String) -> String { "zoom.coin.\(symbol)" }
    static let inventory = "zoom.inventory"
    static let leaderBoard = "zoom.leaderBoard"
}
