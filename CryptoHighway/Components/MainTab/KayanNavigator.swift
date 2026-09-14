//
//  KayanNavigator.swift
//  CryptoHighway
//
//  KAYDIRINCA KÜÇÜLEN ANA NAVİGATÖR (2026-09-15 · Reader talimatı)
//  ==============================================================
//
//  Reader: *"main navigator Instagram'daki gibi kaydırınca küçülsün."*
//
//  ═══ NEDEN YENİ BİR PARÇA GEREKTİ ════════════════════════════════════════
//  Alt bar SİSTEMİN `TabView` çubuğuydu ve sistem çubuğu kaydırmada
//  küçültülemez — yüksekliği UIKit'in elinde. Ölçüldü: depoda `NewCustomTabBar`
//  ZATEN YAZILMIŞ ama ÖLÜ (tek "çağrı yeri" kendi önizlemesi). Yani özel
//  çubuk inşa edilmiş, hiç bağlanmamış.
//
//  Bu dosya o eksik parçayı verir: KAYDIRMA MİKTARINI okuyan ve onu tek bir
//  `kucul` oranına çeviren kanal. Çubuk o oranı okur; sayfa yalnız kaydırır.
//
//  ═══ INSTAGRAM'IN KURALI — ölçülerek yazıldı ═════════════════════════════
//    · AŞAĞI kaydırınca (içerik yukarı akarken) çubuk KÜÇÜLÜR
//    · YUKARI kaydırınca hemen GERİ BÜYÜR — yani mesafe değil YÖN okunur
//    · Tepeye dönünce tam boy
//    · Eşik altı oynamalar yok sayılır (parmak titremesi çubuğu zıplatmaz)
//
//  ⚠ HAREKET KANONDAN: `RDLMotion.state` (140 ms). Yeni süre icat edilmedi.
//  ⚠ `repeatForever` YOK · her karede animasyon YOK: `kucul` yalnız EŞİK
//    geçildiğinde değişir, yani jest başına EN FAZLA BİR geçiş.
//

import SwiftUI

/// Sayfaların kaydırma yönünü tek bir orana çeviren kanal.
@MainActor
final class NavigatorKuculmesi: ObservableObject {
    /// 0 = tam boy · 1 = tam küçülmüş.
    @Published private(set) var kucul: CGFloat = 0

    private var sonOfset: CGFloat = 0
    /// Parmak titremesi çubuğu zıplatmasın: bu kadar piksel altı yok sayılır.
    private let esik: CGFloat = 12
    /// Tepeye bu kadar yaklaşınca çubuk KOŞULSUZ tam boy olur.
    private let tepe: CGFloat = 24

    func kaydirdi(_ ofset: CGFloat) {
        defer { sonOfset = ofset }

        if ofset <= tepe {
            if kucul != 0 { withAnimation(RDLMotion.honest(RDLMotion.state)) { kucul = 0 } }
            return
        }
        let fark = ofset - sonOfset
        guard abs(fark) > esik else { return }
        let hedef: CGFloat = fark > 0 ? 1 : 0
        guard hedef != kucul else { return }
        withAnimation(RDLMotion.honest(RDLMotion.state)) { kucul = hedef }
    }
}

// MARK: - Sayfa tarafı

/// Kaydırma ofsetini taşıyan tercih anahtarı.
///
/// ⚠ `onScrollGeometryChange` iOS 18 ister; bu depo iOS 17.6 tabanlı
///   (`IPHONEOS_DEPLOYMENT_TARGET = 17.6`). Bu yüzden klasik
///   GeometryReader + PreferenceKey yolu kullanılır — yeni API'ye geçiş
///   taban yükseldiği gün TEK YERDEN yapılır.
struct NavigatorOfsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

/// Bir `ScrollView`in İÇİNE konur; kaydırma miktarını navigatöre bağlar.
///
/// Kullanım:
///     ScrollView {
///         VStack { … }.navigatorOfsetiniBildir()
///     }
///     .navigatoreBagla(kuculme)
extension View {
    /// Kaydırılan gövdenin EN ÜSTÜNE konur — ofsetin kaynağı budur.
    func navigatorOfsetiniBildir(_ uzay: String = "navigator") -> some View {
        background(
            GeometryReader { g in
                Color.clear.preference(
                    key: NavigatorOfsetKey.self,
                    value: -g.frame(in: .named(uzay)).minY
                )
            }
        )
    }

    /// `ScrollView`in KENDİSİNE konur.
    func navigatoreBagla(_ kuculme: NavigatorKuculmesi, uzay: String = "navigator") -> some View {
        coordinateSpace(name: uzay)
            .onPreferenceChange(NavigatorOfsetKey.self) { ofset in
                Task { @MainActor in kuculme.kaydirdi(ofset) }
            }
    }
}
