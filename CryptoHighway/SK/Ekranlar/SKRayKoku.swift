//
//  SKRayKoku.swift
//  CryptoHighway · Satoshi's Keyboard · ray çipinin DÜNYA İÇİNDE açılan kökü (M3 · I4-A)
//
//  ═══ KARAR (orkestra 2026-09-28; kaynak plan §0.3 + M0 anatomisi) ═════════
//  M0 taslağında bir ray çipine (ARCADE · MANIPULATION · EVENTS · COUNCIL ·
//  VOTE · HALL OF CHAMPIONS) dokununca sayfa DÜNYANIN İÇİNDE değişir: üst
//  çubuk + FUN/RANKED pili + ray yerinde kalır, çip seçili çizilir
//  (`rails.js` çip tıklaması). I4-K'nın karesi farkı ölçtü: bizde `.yol`
//  ekranı İTİYORDU, ray ve üst çubuk kayboluyordu, geri tuşu yoktu.
//  Çekmece satırları itilen ekran KALIR (kendi başlığıyla).
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `SKYol → içeride açılan kök görünüm` tablosu — TEK yer. `SKRaySatiri`
//  dokunuşta buraya sorar; `SKDunyaSekmesi` kökü buradan çizer; `-sk_yol`
//  kare kapısı da aynı tabloyu okur. Kabuk sözleşmesi (`SKDunya` · `SKYol`
//  · `SKCekmeceIcerigi`) DEĞİŞMEDİ: çipin hedefi yine `.yol(.arcade)`,
//  nöbet yine aynı satırı ölçer; değişen şey varışın NEREDE çizildiğidir.
//
//  ⚠ I4-B/C/D bu dosyaya DOKUNMAZ: altı M3 çipinin kökü zaten buradadır
//    (I4-K'nın boş kökleri); her dilim kendi `SK<Ad>Koku`sunu doldurur.
//  ⚠ Kök bayrağı: içeride açılan kök `skKabukIcinde = true` alır
//    (`SKDunyaKoku` ile aynı), yani `pageTitle` çizmez ve paylaşılan
//    ekranlar ikinci üst çubuk doğurmaz (A8). Aynı görünüm çekmeceden
//    İTİLİRSE bayrak yoktur ve başlığını kendi yazar.
//

import SwiftUI

enum SKRayKoku {
    /// Dünya İÇİNDE açılan altı ray çipi (M3 notu §2: Fun rayı 3 · Legend
    /// rayı 3). Saf küme — görünüm kurmadan sorulur (nöbet ve kare kapısı).
    static let icerideAcilanlar: Set<SKYol> = [.arcade, .manipulation, .events, .council, .vote, .hallOfChampions]

    /// Bu yol bir ray çipi olarak DÜNYA İÇİNDE açılır mı.
    static func icindeAcilir(_ yol: SKYol) -> Bool {
        icerideAcilanlar.contains(yol)
    }

    /// Verilen dünyanın verilen pil tarafındaki rayında, bu yola giden ve
    /// içeride açılan çip — kare kapısı (`-sk_yol`) bunu sorar.
    static func cip(_ yol: SKYol, dunya: SKDunya, pilDegeri: String) -> SKCip? {
        guard icindeAcilir(yol) else { return nil }
        return dunya.ray(pilDegeri).first {
            if case .yol(let y) = $0.hedef { return y == yol }
            return false
        }
    }

    /// Dünya sekmesinin KÖKÜ: seçili çip içeride açılıyorsa onun kökü,
    /// yoksa dünyanın kendi kökü (`SKDunyaKoku`).
    @MainActor
    @ViewBuilder
    static func icerik(dunya: SKDunya, pilDegeri: String, cip: String?) -> some View {
        if let cip,
           let hedef = dunya.ray(pilDegeri).first(where: { $0.ad == cip })?.hedef,
           case .yol(let yol) = hedef,
           let kok = gorunum(yol) {
            kok
                // SK KÖKÜ bayrağı — `SKDunyaKoku` ile aynı sebep (A8).
                .environment(\.skKabukIcinde, true)
        } else {
            SKDunyaKoku(dunya: dunya, pilDegeri: pilDegeri)
        }
    }

    /// Tablo. `nil` = bu yol itilir (CH ekranı ya da çekmece varışı).
    /// ⚠ `icerideAcilanlar` ile birebir; ayrışırsa çip seçilir ama kök
    ///   dünyanın kendi köküne düşer — DEBUG'da yakalanır.
    @MainActor
    static func gorunum(_ yol: SKYol) -> AnyView? {
        assert(icerideAcilanlar.contains(yol) == ([SKYol.arcade, .manipulation, .events, .council, .vote, .hallOfChampions].contains(yol)))
        switch yol {
        case .arcade:          return AnyView(SKArcadeKoku())
        case .manipulation:    return AnyView(SKManipulationKoku())
        case .events:          return AnyView(SKEventsKoku())
        case .council:         return AnyView(SKCouncilKoku())
        case .vote:            return AnyView(SKVoteKoku())
        case .hallOfChampions: return AnyView(SKHallOfChampionsKoku())
        default:               return nil
        }
    }
}
