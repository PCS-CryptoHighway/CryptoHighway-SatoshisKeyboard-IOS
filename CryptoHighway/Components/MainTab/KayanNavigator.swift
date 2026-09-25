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

    /// ÇAPA — eşik bu noktadan beri BİRİKEN kaymaya uygulanır. `nil` = çapa
    /// yok: `sifirla()` sonrası ilk okuma yalnız çapa olur (başka bir yığının
    /// ofseti yeni sayfada sıçrama sanılmaz).
    ///
    /// 🔴 ÖLÇÜLEN KUSUR (2026-09-25, SK kabuğuna ilk bağlanışta): ilk hâl
    ///   eşiği ARDIŞIK İKİ OKUMANIN farkına uyguluyordu. Simülatörde 250 pt'lik
    ///   bir kaydırmada en büyük kare farkı 10 pt çıktı, 12'yi geçen kare 0 —
    ///   çubuk HİÇ gizlenmedi; 120 Hz'de kare farkı yarıya iner. Dosya o gün
    ///   hiçbir yere bağlı olmadığı için kusur görünmemişti. Kural aynı (yön
    ///   okunur, 12 pt, tepe 24); değişen yalnız farkın NEREDEN ölçüldüğü.
    private var capa: CGFloat?
    /// Parmak titremesi çubuğu zıplatmasın: bu kadar piksel altı yok sayılır.
    private let esik: CGFloat = 12
    /// Tepeye bu kadar yaklaşınca çubuk KOŞULSUZ tam boy olur.
    private let tepe: CGFloat = 24

    func kaydirdi(_ ofset: CGFloat) {
        if ofset <= tepe {
            capa = ofset
            if kucul != 0 { withAnimation(RDLMotion.honest(RDLMotion.state)) { kucul = 0 } }
            return
        }
        guard let c = capa else { capa = ofset; return }
        let fark = ofset - c
        // Çubuğun ZATEN durduğu yöndeki hareket çapayı uca taşır: dönüş o
        // uçtan ölçülür (gizliyken aşağı, açıkken yukarı).
        if (kucul != 0 && fark > 0) || (kucul == 0 && fark < 0) {
            capa = ofset
            return
        }
        guard abs(fark) > esik else { return }
        capa = ofset
        withAnimation(RDLMotion.honest(RDLMotion.state)) { kucul = fark > 0 ? 1 : 0 }
    }

    /// Koşulsuz tam boy + taban silinir. Dünya değişince ve bir ekran
    /// itilince çağrılır: gizli çubukla yeni sayfaya düşülmez.
    func sifirla() {
        capa = nil
        guard kucul != 0 else { return }
        withAnimation(RDLMotion.honest(RDLMotion.state)) { kucul = 0 }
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

    /// iOS 18+ yolu (SK kabuğu, 2026-09-25): içeriğe DOKUNMADAN, bu görünümün
    /// altındaki ilk `ScrollView`in ofsetini okur. Dünya kökleri paylaşılan CH
    /// ekranlarıdır (`CryptoView`, `Signal`); onlara `navigatorOfsetiniBildir`
    /// serpmek Classic'in de dosyasına girmek olurdu.
    /// Ofset tepeye göre ölçülür (`contentOffset.y + contentInsets.top` → tepede 0).
    /// ⚠ iOS 17.6 tabanında okuma yok: çubuklar sabit kalır — KAYIP YOK, yalnız
    ///   kazanç yok (`KuculenSekmeCubugu` ile aynı sürüm doktrini).
    @ViewBuilder
    func navigatoreGeometriyleBagla(_ kuculme: NavigatorKuculmesi) -> some View {
        if #available(iOS 18.0, *) {
            onScrollGeometryChange(for: CGFloat.self) { g in
                g.contentOffset.y + g.contentInsets.top
            } action: { _, ofset in
                MainActor.assumeIsolated { kuculme.kaydirdi(ofset) }
            }
        } else {
            self
        }
    }

    /// `ScrollView`in KENDİSİNE konur.
    func navigatoreBagla(_ kuculme: NavigatorKuculmesi, uzay: String = "navigator") -> some View {
        coordinateSpace(name: uzay)
            .onPreferenceChange(NavigatorOfsetKey.self) { ofset in
                Task { @MainActor in kuculme.kaydirdi(ofset) }
            }
    }
}
