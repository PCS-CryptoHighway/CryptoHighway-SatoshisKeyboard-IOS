import SwiftUI
import UIKit

// The Reader tipografisi — TEK tutarlı gövde fontu: Inter (modern, nötr,
// sessiz; tasarımın önüne geçmez, görsel şölenleri/bağ katmanını bozmaz).
// DM Sans karışıklığı Inter'e toplandı (tek dil). HUD/eyebrow/rakam mono
// (`.system(design: .monospaced)` = SF Mono) RDL kimliğinin çekirdeği,
// ayrı katman — bu helper'a girmez, dokunulmaz.
extension Font {
    // 13.7 (2026-09-10): `dmSans()` aliası KALDIRILDI — 431 çağrı `.inter(`e taşındı,
    // 7 DMSans .ttf ve Info.plist kayıtları paketten çıktı (kodda hiç yüklenmiyordu).
    // Nöbet: tools/numbers/olu_font_guard.py (plist ↔ disk ↔ Font.custom).

    /// Dynamic Type ile ÖLÇEKLENEN Inter (anayasa R12 'Dynamic Type desteklenmeli').
    /// `inter()` de büyür: `Font.custom(_:size:)` GÖVDE stiliyle ölçeklenir (Apple belgesi; Onay 294 · 1.j —
    /// eski «sabit punto» yorumu yanlıştı). Borcu: rolün kendi stiline (`relativeTo`) bağlı olmaması;
    /// `dinamik_tip_guard` onu bu yüzden sayar. Yeni metin BUNU kullanır: `size` tasarım puntosu,
    /// `relativeTo` oyuncunun "Daha Büyük Metin" ayarıyla büyüyen stil.
    static func interOlcekli(_ size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        return .custom(interAdi(weight), size: size, relativeTo: style)
    }

    /// Dynamic Type ile ÖLÇEKLENEN MONO — RDL'nin HUD/eyebrow/rakam katmanı.
    ///
    /// Mono katmanı `interOlcekli`ye giremez (ayrı tipografi kimliği) ve bu
    /// yüzden 2026-09-11'e kadar ölçekli bir karşılığı YOKTU: `dinamik_tip_guard`
    /// azaltılmasını istiyordu ama azaltılacak bir yol bırakılmamıştı. Araç
    /// olmadan istenen borç erimez.
    ///
    /// `size` tasarım puntosudur ve DEĞİŞMEZ; `UIFontMetrics` onu oyuncunun
    /// metin boyu ayarına göre ölçekler. `design: .monospaced` yerinde kalır,
    /// yani rakam hizası ve HUD kimliği bozulmaz.
    ///
    /// ⚠ Çağıran görünüm `@Environment(\.dynamicTypeSize)` OKUMALIDIR; yoksa
    ///   ayar değişince SwiftUI gövdeyi yeniden çizmez ve punto donar.
    static func monoOlcekli(_ size: CGFloat,
                            relativeTo style: Font.TextStyle = .caption2,
                            weight: Font.Weight = .regular) -> Font {
        let olcek = sinirliOlcek(size, style)
        return .system(size: olcek, weight: weight, design: .monospaced)
    }

    /// Sistem sans'ının (SF Pro) ölçekli hâli — Simple/Focus'un tek ailesi
    /// (`SKYaziAilesi.sistem`, #18). `monoOlcekli`nin ikizi, tasarımsız.
    /// X415: `design` — sistem ailesinin tasarımı (ör. `.rounded`) ölçekle birlikte taşınır (varsayılan `.default`).
    static func sistemOlcekli(_ size: CGFloat,
                              relativeTo style: Font.TextStyle = .body,
                              weight: Font.Weight = .regular,
                              design: Font.Design = .default) -> Font {
        let olcek = sinirliOlcek(size, style)
        return .system(size: olcek, weight: weight, design: design)
    }

    /// SF Symbol glifinin ölçekli hâli — metin büyürken ikon sabit kalırsa
    /// hiza bozulur; bu bir erişilebilirlik kusurudur, bir tercih değil.
    static func glifOlcekli(_ size: CGFloat,
                            relativeTo style: Font.TextStyle = .caption2,
                            weight: Font.Weight = .regular) -> Font {
        let olcek = sinirliOlcek(size, style)
        return .system(size: olcek, weight: weight)
    }

    /// Onay 294 · 1.c — UIKit ölçeği pencerenin `maximumContentSizeCategory`sine bağlı mı, belgede
    /// yazmıyor (ölçülemedi); o yüzden KOŞULSUZ aynı sınır: oyuncunun boyu ile
    /// `SKMetinSozlesmesi.enBuyukMetinBoyu`nun (AX1) küçüğü. Emsal `KanitTip.olcekli`.
    static func sinirliOlcek(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        let kategori = min(UIApplication.shared.preferredContentSizeCategory, SKMetinSozlesmesi.enBuyukMetinBoyu)
        return UIFontMetrics(forTextStyle: uiStili(style))
            .scaledValue(for: size, compatibleWith: UITraitCollection(preferredContentSizeCategory: kategori))
    }

    /// SwiftUI stili → UIKit stili. `UIFontMetrics` yalnız UIKit stilini bilir.
    private static func uiStili(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title:      return .title1
        case .title2:     return .title2
        case .title3:     return .title3
        case .headline:   return .headline
        case .subheadline: return .subheadline
        case .body:       return .body
        case .callout:    return .callout
        case .footnote:   return .footnote
        case .caption:    return .caption1
        case .caption2:   return .caption2
        @unknown default: return .body
        }
    }

    /// Ağırlık → paketteki Inter dosya adı (tek kaynak; `inter()` ve `interOlcekli()` buradan okur).
    private static func interAdi(_ weight: Font.Weight) -> String {
        switch weight {
        case .bold: return "Inter18pt-Bold"
        case .heavy: return "Inter18pt-ExtraBold"
        case .black: return "Inter18pt-Black"
        case .ultraLight: return "Inter18pt-ExtraLight"
        case .light: return "Inter18pt-Light"
        case .thin: return "Inter18pt-Thin"
        case .medium: return "Inter18pt-Medium"
        case .regular: return "Inter18pt-Regular"
        case .semibold: return "Inter18pt-SemiBold"
        default: return "Inter18pt-Regular"
        }
    }


    // MARK: - TEMA AİLELERİ (M1-B1, 2026-09-21)
    //
    // Bir rol bir AİLE ister ("etiket ailesi"), bir dosya adı değil. Hangi
    // ailenin hangi fonta düştüğünü TEMA söyler (`SKTema.yazi`); bu helper
    // o kararı fonta çevirir. Pro teması bugünkü karışımdır (Inter gövde ·
    // mono etiket), yani bugünkü ekranlarda hiçbir punto/aile oynamaz.
    //
    // ⚠ PAKETTE İKİ AİLE VAR: Inter (18 kesim, `Info.plist`) + sistem mono.
    //   Taslağın `forge`/`crt`/`tech`/`serif` presetleri sekiz ayrı font
    //   daha istiyor ve YOKLAR (`SKTema.yazi.eksikAile` onları ADIYLA
    //   taşır). Font eklemek bir boyut ve telif kararıdır; sessizce
    //   yapılmaz. Bugün en yakın mevcut aileye düşülür ve eksik YAZILI kalır.
    static func rdlAile(_ aile: SKYaziAilesi,
                        _ size: CGFloat,
                        relativeTo style: Font.TextStyle = .caption2,
                        weight: Font.Weight = .regular) -> Font {
        switch aile {
        case .sfMono:
            return .monoOlcekli(size, relativeTo: style, weight: weight)
        case .inter:
            return .interOlcekli(size, relativeTo: style, weight: weight)
        case .sistem:
            return .sistemOlcekli(size, relativeTo: style, weight: weight)
        }
    }

    /// Gövde ailesi — sayılar ve akıp giden metin (plan §0.3 aile üçlüsü).
    static func rdlGovde(_ size: CGFloat,
                         relativeTo style: Font.TextStyle = .body,
                         weight: Font.Weight = .regular) -> Font {
        rdlAile(TemaYonetici.yazi.govde, size, relativeTo: style, weight: weight)
    }

    /// Başlık ailesi — kart ve ekran başlıkları.
    static func rdlBaslik(_ size: CGFloat,
                          relativeTo style: Font.TextStyle = .headline,
                          weight: Font.Weight = .bold) -> Font {
        rdlAile(TemaYonetici.yazi.baslik, size, relativeTo: style, weight: weight)
    }

    /// Etiket ailesi — büyük harfli aralıklı yazı: etiket, rozet, düğme, tuş.
    static func rdlEtiket(_ size: CGFloat,
                          relativeTo style: Font.TextStyle = .caption2,
                          weight: Font.Weight = .regular) -> Font {
        rdlAile(TemaYonetici.yazi.etiket, size, relativeTo: style, weight: weight)
    }

    static func inter(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        switch weight {
        case .bold:
            return .custom("Inter18pt-Bold", size: size)
        case .heavy:
            return .custom("Inter18pt-ExtraBold", size: size)
        case .black:
            return .custom("Inter18pt-Black", size: size)
        case .ultraLight:
            return .custom("Inter18pt-ExtraLight", size: size)
        case .light:
            return .custom("Inter18pt-Light", size: size)
        case .thin:
            return .custom("Inter18pt-Thin", size: size)
        case .medium:
            return .custom("Inter18pt-Medium", size: size)
        case .regular:
            return .custom("Inter18pt-Regular", size: size)
        case .semibold:
            return .custom("Inter18pt-SemiBold", size: size)
        default:
            return .custom("Inter18pt-Regular", size: size)
        }
    }
}
