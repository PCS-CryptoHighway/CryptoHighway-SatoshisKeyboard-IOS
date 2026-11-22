//
//  SKTrainGrafigi+Isaret.swift
//  CryptoHighway · Satoshi's Keyboard · Train grafiği — olay mumu işareti ▲/▼ (R3 I7 · Brif 549)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Pilot P03-T014:607-611: kırılım mumunun fitil ucunda amber ▲ (yukarı kırılım,
//  fitilin üstünde) / ▼ (aşağı kırılım, fitilin altında). Mum, sunucunun
//  `olayMumuMs`inin açtığı mumdur; fiyatı grafiğin KENDİ mumundan (high/low)
//  okunur — çağıranda mum yok. Mum görünen pencerede değilse işaret çizilmez.
//
//  ═══ ÖLÇÜM (orkestra ONAY 549) ═════════════════════════════════════════════
//  Yeni köprü YOK: işaretin fiyatı bantların toplu `yler` çağrısına eklenir,
//  yatay konum 545'in nokta yolundaki `x(zamanSn:)`. `isaretler` boşken ölçüm
//  listesi ve köprü çağrısı sayısı bugünküyle birebir (`sk_p03_parcalari_549_guard`
//  K (k) + mutant). `TradingChart`a dokunulmaz.
//
//  ═══ RENK ═════════════════════════════════════════════════════════════════
//  Rol rengi (`Color.rdlAmber` …), ham hex değil (rol kuralı).
//

import SwiftUI

/// Grafikte bir mumun fitil ucunda ▲/▼. `zamanSn` mumun açılışı (UTC sn).
struct SKTrainIsareti: Equatable, Identifiable {
    let id: String
    let zamanSn: TimeInterval
    /// `true` ▲ fitilin üstünde (high) · `false` ▼ fitilin altında (low).
    let yukari: Bool
    let renk: Color
}

// TRAIN-ISARET-SAF:BAS
/// İşaretin fiyatı: açılışı `zamanSn` olan mumun fitil ucu (yukarı → high, aşağı → low). Mum yoksa işaret yok.
enum SKTrainIsaretSunum {
    struct Mum: Equatable {
        let acilis: Double
        let high: Double
        let low: Double
    }

    static func fiyat(zamanSn: Double, yukari: Bool, mumlar: [Mum]) -> Double? {
        guard let m = mumlar.first(where: { $0.acilis == zamanSn }) else { return nil }
        return yukari ? m.high : m.low
    }

    /// Denetim K9 c (pilot P03-T014:596 `i0 = nClosed − N`): son `son` mumun ilki ve ondan önceki mum (açılış sn).
    /// Mum sayısı yetmezse `nil` (dolgu tam genişlik kalır); önceki yoksa dolgu sol kenardan.
    static func baslangicMumlari(son: Int, acilislar: [Double]) -> (ilk: Double, onceki: Double?)? {
        guard son > 0, acilislar.count >= son else { return nil }
        let i = acilislar.count - son
        return (acilislar[i], i > 0 ? acilislar[i - 1] : nil)
    }

    /// I-P09a (O6): sunucunun bar zamanını taşıyan mum ve öncekisi — eşitlikle bulunur (hesap yok). Bar görünen ilk
    /// mumdan eskiyse ya da görünmüyorsa `nil` → dolgu sol kenardan (tam genişlik).
    static func barMumlari(bar: Double, acilislar: [Double]) -> (ilk: Double, onceki: Double?)? {
        guard let i = acilislar.firstIndex(of: bar) else { return nil }
        return (acilislar[i], i > 0 ? acilislar[i - 1] : nil)
    }

    /// Denetim K3: işaretin y'si — fitil ucunun `pay` ötesi; bir fiyat çizgisinin etiketine (yükseklik `etiket`, çizgiye
    /// ortalı) binerse etiketin dışına itilir (▲ yukarı, ▼ aşağı). Çizgiler sırayla taranır, kaçış tekrar sınanır.
    static func isaretY(uc: Double, yukari: Bool, pay: Double, cizgiler: [Double], etiket: Double) -> Double {
        var y = yukari ? uc - pay : uc + pay
        let yari = etiket / 2 + pay / 2
        for _ in 0..<cizgiler.count {
            guard let c = cizgiler.first(where: { abs($0 - y) < yari }) else { break }
            y = yukari ? c - yari : c + yari
        }
        return y
    }
}
/// Brif 549 d5 (canlı 22:47): grafiğe verilecek mumlar — yüklenen anahtar («sembol|aralık») şimdiki değilse YOK.
/// Sembol değiştiği renderda eski sembolün mumları yeni sembole yazılmaz (P03 sekme · P02 teklif sembolü → SYM).
enum SKTrainSembolGecisi {
    static func mumlar<T>(_ m: [T], yukluAnahtar: String, anahtar: String) -> [T] {
        yukluAnahtar == anahtar ? m : []
    }
}
// TRAIN-ISARET-SAF:SON

/// İşaret katmanı — bant katmanının içinde, aynı çizim alanında (zaman ekseninin üstü).
struct SKTrainIsaretKatmani: View {
    let isaretler: [SKTrainIsareti]
    let konumlar: [String: CGPoint]
    let alan: CGFloat
    /// Fiyat çizgilerinin y'si (LWC çizgi etiketi çizginin üstüne ortalı; işaret onun dışına itilir).
    var cizgiYleri: [CGFloat] = []

    /// LWC çizgi başlığı etiketinin yüksekliği (ölçek ekseninin fiyat kutusu; karede ≈ 18 pt).
    static let etiketYuksekligi: CGFloat = 18

    /// Pilot `y(high)-4` (taban çizgisi) · `y(low)+11` — 10 px glifin merkezine çevrildi.
    static let pay: CGFloat = 8

    var body: some View {
        ForEach(isaretler) { s in
            if let p = konumlar[s.id], p.y >= 0, p.y <= alan {
                Text(verbatim: s.yukari ? "▲" : "▼")
                    .rdlYazi(.rozet)
                    .foregroundStyle(s.renk)
                    .skSatirSarar(dogalEn: true)
                    .position(x: p.x, y: SKTrainIsaretSunum.isaretY(uc: p.y, yukari: s.yukari, pay: Self.pay,
                                                                    cizgiler: cizgiYleri.map(Double.init), etiket: Self.etiketYuksekligi))
                    .accessibilityHidden(true)
            }
        }
    }
}
