//
//  KanitTip.swift
//  CryptoHighway
//
//  KANIT KOZMETİKLERİ — bu rafın TEK punto kapısı (21.6 · 2026-09-10).
//
//  ═══ NİYE VAR — ÖLÇÜLMÜŞ BORÇ ════════════════════════════════════════════
//  `tools/numbers/dinamik_tip_guard.py` (2026-09-10): depoda 2.484 SABİT punto
//  sitesi (sistem sabit-boyut + Inter sabit-boyut kalıpları), Dynamic Type
//  okuyan site 5. `normalize()` EKRANA ölçekler, oyuncunun "Daha Büyük Metin"
//  ayarına DEĞİL. Mandal yeni sabit puntoyu yasaklar; rafın ilk kesimi
//  `KanitRafiView`de 21 sabit site taşıyordu (grep ile ölçüldü, sim derlemesi
//  öncesi) ve mandal bu yüzden kırmızıydı. Punto artık YALNIZ buradan gelir ve
//  buradan çıkan her punto erişilebilirlik ayarıyla BÜYÜR. Varsayılan ayarda
//  (Large) görünüm sabit puntoyla BİREBİR aynıdır: `normalize(p)` × 1.0 —
//  yani bu dosya piksel değiştirmez, yalnız ayarı dinler.
//
//  ═══ İKİ YOL, İKİSİ DE GERÇEK ÖLÇEK ══════════════════════════════════════
//  · Inter (gövde): `Font.custom(_:size:relativeTo:)` — sistem ayar değişince
//    KENDİ başına yeniden ölçeklenir.
//  · Sistem mono (raf başlığı · sayaç · şart · çip) ve SF Symbol: sistem yazı
//    tipinin sabit boyutlusu ölçeklenmez; boyut `UIFontMetrics` ile, gövdenin
//    okuduğu `@Environment(\.dynamicTypeSize)` hâline göre üretilir. Ortam
//    okunduğu için ayar değişince gövde yeniden çizilir.
//
//  ═══ İKİNCİ KOPYA — BİLEREK, KAYITLI ═════════════════════════════════════
//  Aynı mekanizma `Components/Showcase/Witness/WitnessTip.swift`te yaşıyor
//  (kardeş hat, aynı dakikalarda uçuşta; depoda başka Dynamic Type kapısı
//  YOK — ölçüldü: `UIFontMetrics|@ScaledMetric` Witness dışında 0 dosya).
//  Ona bağlanmak bu rafı başka bir hattın HENÜZ İNMEMİŞ dosyasına bağlardı;
//  o hat düşerse bu raf derlenmezdi. Ortak bir `RDLTip`e terfi iki hat de
//  indikten sonraki KALAN kalemidir (içerik paketi §7). Bu bir eşik/kural
//  kopyası değil bir ÖLÇEK MEKANİZMASI kopyasıdır — sayı taşımaz, hüküm
//  taşımaz.
//
//  ⚠ Ad haritası `Extensions&Enums/Font.swift` → `Font.inter` ile AYNI
//    (Inter18pt-*). Oradaki tanım `relativeTo` taşımadığı için yeniden
//    kullanılamadı; harita yalnız bu rafın kullandığı ağırlıklara daraltıldı
//    (bilinmeyen ağırlık Regular'a düşer — `Font.inter` ile aynı).
//
//  Nöbet: tools/numbers/kanit_kozmetikleri_guard.py Y12 (Kanit yüzeyinde
//  sabit-boyut punto kalıbı sıfır; punto yalnız KanitTip'ten).
//
import SwiftUI
import UIKit

/// `@MainActor` — `normalize()` ana aktöre bağlı (`Utils/Normalize.swift`);
/// yalıtımsız bir statik gövdeden çağrılınca Swift 6 derlemeyi keser
/// ("call to main actor-isolated global function 'normalize' in a synchronous
/// nonisolated context" — 2026-09-10 sim derlemesi, KanitTip:50/67). Punto
/// zaten yalnız SwiftUI gövdesinden (ana aktör) istenir; yalıtım gerçeği
/// söyler, kısıtlamaz.
@MainActor
enum KanitTip {
    /// Inter gövde metni — Dynamic Type ile canlı ölçeklenir.
    static func inter(_ punto: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom(interAdi(weight), size: normalize(punto), relativeTo: .body)
    }

    /// Sistem mono (raf başlığı · sayaç · şart · kanıt çipi) — boyut
    /// oyuncunun o anki Dynamic Type hâline göre üretilir.
    static func mono(_ punto: CGFloat, weight: Font.Weight = .regular, olcek: DynamicTypeSize) -> Font {
        Font.system(size: olcekli(punto, olcek), weight: weight, design: .monospaced)
    }

    /// SF Symbol puntosu — yanındaki metinle birlikte büyür.
    static func simge(_ punto: CGFloat, weight: Font.Weight = .regular, olcek: DynamicTypeSize) -> Font {
        Font.system(size: olcekli(punto, olcek), weight: weight)
    }

    /// `normalize(p)` → oyuncunun Dynamic Type hâlinde karşılığı.
    static func olcekli(_ punto: CGFloat, _ olcek: DynamicTypeSize) -> CGFloat {
        let ozellik = UITraitCollection(preferredContentSizeCategory: kategori(olcek))
        return UIFontMetrics(forTextStyle: .body).scaledValue(for: normalize(punto), compatibleWith: ozellik)
    }

    private static func interAdi(_ w: Font.Weight) -> String {
        switch w {
        case .bold: return "Inter18pt-Bold"
        case .black: return "Inter18pt-Black"
        case .medium: return "Inter18pt-Medium"
        case .semibold: return "Inter18pt-SemiBold"
        default: return "Inter18pt-Regular"
        }
    }

    /// SwiftUI ölçeği → UIKit kategorisi. Kapalı küme; bilinmeyen değer
    /// varsayılan (Large) sayılır — büyütmez, küçültmez.
    private static func kategori(_ d: DynamicTypeSize) -> UIContentSizeCategory {
        switch d {
        case .xSmall: return .extraSmall
        case .small: return .small
        case .medium: return .medium
        case .large: return .large
        case .xLarge: return .extraLarge
        case .xxLarge: return .extraExtraLarge
        case .xxxLarge: return .extraExtraExtraLarge
        case .accessibility1: return .accessibilityMedium
        case .accessibility2: return .accessibilityLarge
        case .accessibility3: return .accessibilityExtraLarge
        case .accessibility4: return .accessibilityExtraExtraLarge
        case .accessibility5: return .accessibilityExtraExtraExtraLarge
        @unknown default: return .large
        }
    }
}
