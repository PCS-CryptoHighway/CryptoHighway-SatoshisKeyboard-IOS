//
//  SKOlcekCubugu.swift
//  CryptoHighway · Satoshi's Keyboard · ölçek çubuğu (R3 I1 · Brif 543)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Pilotun iki çubuğu tek bileşende:
//   · `.sayac` (P03-T014:24-25) — 4 pt, zemin çizgi rengi, amber dolgu,
//     `transition: width .2s linear` → geri sayım (3.1, dilim 549).
//   · `.olcek` (P04-T013:32-36) — 6 pt, zemin %10 parıltı, dolgu veri /
//     kazanç (`.m`) / amber (`.a`); `.buyuk` 10 pt → yakınlık (4.9, dilim 545),
//     P05 ölçerleri (5.1, dilim 546).
//  Oran DIŞARIDAN gelir (0…1, sunucunun sayısından — KARAR 146 · §3.11):
//  bileşen HESAP YAPMAZ, yalnız sınırlar (NaN/nil → boş, taşma → 0…1).
//  İsteğe bağlı eşik işareti (ör. tutma eşiği) aynı ölçekte dikey çizgi.
//  Erişilebilirlik: değer yanındaki metinde yazılıdır; çubuk süstür, gizli.
//
//  ═══ HAREKET ══════════════════════════════════════════════════════════════
//  Pilot genişliği `.2s linear` geçirir; RDL sözlüğünde 0,2 sn doğrusal token
//  yok ve yeni süre çağrı yerinde icat edilmez (`rdl_benimseme` ham animasyon
//  mandalı) → durum değişiminin tokeni `RDLMotion.state` (0,14 sn). Pilotun
//  0,2 sn'si gerekirse sözlüğe (`RDLMotion.swift`) eklenir. Reduce Motion /
//  oyuncunun hareket düğmesi `RDLMotion.honest` kapısından geçer.
//

import SwiftUI

// MARK: - Saf ölçü kuralı (Foundation; nöbet kesip derler)

enum SKOlcekOlcusu {
    /// Pilot sınıfları: `ince` = `.sayac` · `orta` = `.olcek` · `buyuk` = `.olcek.buyuk`.
    enum Boyut: String, CaseIterable {
        case ince, orta, buyuk

        /// Pilot yükseklikleri (px = pt).
        var yukseklik: Double {
            switch self {
            case .ince: return 4
            case .orta: return 6
            case .buyuk: return 10
            }
        }

        /// `.sayac` zemini çizgi rengi (`var(--line)`); `.olcek` zemini %10 parıltı.
        var cizgiZemini: Bool { self == .ince }
    }

    /// Dışarıdan gelen oranı çizilebilir aralığa sınırlar; sayı yoksa boş çubuk.
    static func oran(_ deger: Double?) -> Double {
        guard let deger, deger.isFinite else { return 0 }
        return min(1, max(0, deger))
    }

    /// Eşik işaretinin konumu (0…1); sayı yoksa işaret yok.
    static func esik(_ deger: Double?) -> Double? {
        guard let deger, deger.isFinite else { return nil }
        return min(1, max(0, deger))
    }
}

// MARK: - Görünüm

struct SKOlcekCubugu: View {
    /// Renk rolü — pilot dolguları.
    enum Rol {
        case veri, amber, kazanc

        var renk: Color {
            switch self {
            case .veri: return .rdlVeri
            case .amber: return .rdlAmber
            case .kazanc: return .rdlKazanc
            }
        }
    }

    /// 0…1, dışarıdan (sunucunun sayısından); `nil` = boş.
    let oran: Double?
    var rol: Rol = .veri
    var boyut: SKOlcekOlcusu.Boyut = .ince
    /// İsteğe bağlı eşik işareti, aynı ölçekte (0…1).
    var esik: Double? = nil
    /// Oran değişiminin geçişi (Orkestra eki 546-d1 K-b): içteki `.animation(_, value:)` dışarıdan
    /// `.transaction { $0.animation = nil }` ile kapanmaz → «animasyon yok» isteyen çağıran `nil` verir
    /// (P05 ölçeri: son kapanış değeri). Varsayılan bugünkü davranış birebir (`RDLMotion.state`).
    var gecis: Animation? = RDLMotion.state

    var body: some View {
        let o = SKOlcekOlcusu.oran(oran)
        let y = normalizeHeight(boyut.yukseklik)
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(zemin)
                Capsule().fill(rol.renk).frame(width: g.size.width * o)
                if let e = SKOlcekOlcusu.esik(esik) {
                    Rectangle().fill(Color.rdlMetin)
                        .frame(width: 1.5)
                        .offset(x: min(max(0, g.size.width * e - 0.75), g.size.width - 1.5))
                }
            }
            .animation(RDLMotion.honest(gecis), value: o)
        }
        .frame(height: y)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }

    private var zemin: Color {
        // `.olcek` zemini %10 parıltı = çizgi rengi (parıltı %25) × 0,4; `.sayac` zemini çizgi rengi.
        boyut.cizgiZemini ? .rdlCizgi : Color.rdlCizgi.opacity(0.4)
    }
}

#if DEBUG
// MARK: - Fikstür önizlemesi (yalnız DEBUG · `-sk_543_olcek_onizleme`)

/// Brif 543 «bu dilimde yalnız bileşen + fikstür»: çağıran dilimler (545/546/549) inene kadar çubuğun ve vurgu
/// kenarının sim karesi bu önizlemeden alınır. Satırlar nöbet fikstürünün (`sk_ortak_roller_543_fikstur.json`)
/// oran örnekleridir; etiketler teknik (oyuncu metni değil, Release'te yok).
struct SKOlcekOnizleme: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_543_olcek_onizleme") }

    private static let ornekler: [(String, Double?, SKOlcekCubugu.Rol, SKOlcekOlcusu.Boyut, Double?)] = [
        ("ince · amber · 0.70 (P03 sayac)", 0.70, .amber, .ince, nil),
        ("orta · veri · 0.325 (P04 1.3/4 ATR)", 0.325, .veri, .orta, nil),
        ("orta · amber · 0.50 · esik 0.25", 0.50, .amber, .orta, 0.25),
        ("buyuk · veri · 0.90", 0.90, .veri, .buyuk, nil),
        ("buyuk · kazanc · 1.75 → 1", 1.75, .kazanc, .buyuk, 1.0),
        ("orta · veri · nil → bos", nil, .veri, .orta, nil),
        ("orta · veri · -0.3 → 0", -0.3, .veri, .orta, nil),
    ]

    var body: some View {
        SKYuzeyKarti(baslik: "543 · FIXTURE", vurgu: .rdlAmber) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                ForEach(Array(Self.ornekler.enumerated()), id: \.offset) { _, o in
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        Text(verbatim: o.0).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        SKOlcekCubugu(oran: o.1, rol: o.2, boyut: o.3, esik: o.4)
                    }
                }
            }
        }
    }
}
#endif
