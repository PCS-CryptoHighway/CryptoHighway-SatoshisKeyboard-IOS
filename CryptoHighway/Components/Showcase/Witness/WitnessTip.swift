//
//  WitnessTip.swift
//  CryptoHighway
//
//  THE WITNESS — bu yaprağın TEK punto kapısı (F21.6 · 2026-09-10).
//
//  ═══ NİYE VAR — ÖLÇÜLMÜŞ BORÇ ═══════════════════════════════════════════
//  `tools/numbers/dinamik_tip_guard.py` (2026-09-10): depoda 2.484 SABİT punto
//  sitesi (sistem sabit-boyut + Inter sabit-boyut kalıpları), Dynamic Type
//  okuyan site 5. `normalize()` EKRANA ölçekler, oyuncunun "Daha Büyük Metin" ayarına
//  DEĞİL. Mandal yeni sabit puntoyu yasaklar; bu yaprak o borca TEK SİTE
//  eklemez — puntonun tamamı buradan gelir ve buradan çıkan her punto
//  erişilebilirlik ayarıyla BÜYÜR. Varsayılan ayarda (Large) görünüm sabit
//  puntoyla birebir aynıdır: `normalize(p)` × 1.0.
//
//  ═══ İKİ YOL, İKİSİ DE GERÇEK ÖLÇEK ══════════════════════════════════════
//  · Inter (gövde): `Font.custom(_:size:relativeTo:)` — sistem ayar değişince
//    KENDİ başına yeniden ölçeklenir.
//  · Sistem mono (doktrin şeridi) ve SF Symbol: sistem yazı tipinin sabit
//    boyutlusu ölçeklenmez; boyut `UIFontMetrics` ile, gövdenin okuduğu
//    `@Environment(\.dynamicTypeSize)` hâline göre üretilir. Ortam okunduğu
//    için ayar değişince gövde yeniden çizilir (SwiftUI ortam bağımlılığı).
//
//  ⚠ Ad haritası `Extensions&Enums/Font.swift` → `Font.inter` ile AYNI
//    (Inter18pt-*). Oradaki tanım `relativeTo` taşımadığı için yeniden
//    kullanılamadı; harita burada YALNIZ bu yaprağın kullandığı ağırlıklara
//    daraltıldı (bilinmeyen ağırlık Regular'a düşer — `Font.inter` ile aynı).
//  Nöbet: tools/numbers/vitrin_seyirci_guard.py (Y13 — Witness/*.swift içinde
//  sabit-boyut punto kalıbı sıfır; punto yalnız WitnessTip'ten).
//
import SwiftUI
import UIKit

/// `@MainActor`: `normalize()` ana-aktör izolelidir ve punto yalnız `body`
/// içinden istenir; izolasyon burada da açıkça yazılır (tur-3 derleme dersi:
/// "call to main actor-isolated global function 'normalize' in a synchronous
/// nonisolated context").
@MainActor
enum WitnessTip {
    /// Inter gövde metni — Dynamic Type ile canlı ölçeklenir.
    static func inter(_ punto: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.custom(interAdi(weight), size: normalize(punto), relativeTo: .body)
    }

    /// Sistem mono (RANK · USERNAME · SCORE kardeşleriyle aynı şerit) — boyut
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
