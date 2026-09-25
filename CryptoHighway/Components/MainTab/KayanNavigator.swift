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
//  Reader'ın ekran kaydıyla ÖLÇÜLDÜ (2026-09-25, 736 kare · 59,98 fps ·
//  iPhone Air 420×912 pt; tablo `IOS/DURUM.md`, eğri `karne/chrome/
//  instagram-olcum/`): kapsül 373 → 313 pt (×0,84), 57 → 49 pt (×0,86),
//  MERKEZİ SABİT (858,5 ↔ 858,75); küçülme kaydırmanın İLK karesinde başlar
//  (ofset ≤ 9 pt), 0,23 sn'de yolun %93'ü, 0,35 sn'de en küçük (300 pt,
//  aşım ≈ yolun %20'si), 0,65 sn'de oturur → yay; büyüme yukarı kaydırmanın
//  ilk karesinde başlar, 0,18 sn'de tam boy — tepeye varmayı BEKLEMEZ.
//  Beş ikon da kalır, hiçbir şey kaybolmaz. Kanal 2026-09-25'te SK kabuğuna
//  BAĞLANDI: `SKAltNavigator` bu oranı okur.
//
//  ⚠ HAREKET KANONDAN: `RDLMotion.panel` (yay, response 0,34 · damping 0,86)
//    — videodaki 0,35 sn'lik yaya EN YAKIN kanon değer (`state` 0,14 sn
//    ölçülen yayın yarısından kısaydı). Yeni süre icat edilmedi.
//    İlk hâl `state`ti; eşik 12 pt'ten ölçülen ≤ 9 pt'e: `esik` 8.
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
    /// Ölçüldü (Instagram kaydı): küçülme kaydırmanın ilk karesinde, ofset ≤ 9 pt.
    private let esik: CGFloat = 8
    /// Tepeye bu kadar yaklaşınca çubuk KOŞULSUZ tam boy olur.
    private let tepe: CGFloat = 24

    /// Parmak ekranda mı (`ScrollPhase.interacting`). Yön DEĞİŞİMİ yalnız
    /// parmakla sayılır: sayfa sonundaki zıplama (bounce) ya da parmak
    /// kalkarken 12 pt'lik geri sıçrama çubuğu geri büyütmez (ölçüldü:
    /// Signal kökünde 266 → 240 pt zıplama çubuğu açıp kapattı). Aynı yönde
    /// süren kayma (flick) parmaksız da sayılır; tepe kuralı her zaman.
    private var parmakta = false

    func faz(parmakta: Bool) { self.parmakta = parmakta }

    func kaydirdi(_ ofset: CGFloat) {
        if ofset <= tepe {
            capa = ofset
            if kucul != 0 { withAnimation(RDLMotion.honest(RDLMotion.panel)) { kucul = 0 } }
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
        // Parmaksız (bounce/kalkış) dönüş sayılmaz; çapa yerinde kalır.
        guard parmakta else { return }
        guard abs(fark) > esik else { return }
        capa = ofset
        withAnimation(RDLMotion.honest(RDLMotion.panel)) { kucul = fark > 0 ? 1 : 0 }
    }

    /// Koşulsuz tam boy + taban silinir. Dünya değişince ve bir ekran
    /// itilince çağrılır: gizli çubukla yeni sayfaya düşülmez.
    func sifirla() {
        capa = nil
        guard kucul != 0 else { return }
        withAnimation(RDLMotion.honest(RDLMotion.panel)) { kucul = 0 }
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
