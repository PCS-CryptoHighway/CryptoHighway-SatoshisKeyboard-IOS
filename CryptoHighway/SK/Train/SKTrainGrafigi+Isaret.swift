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
}
// TRAIN-ISARET-SAF:SON

/// İşaret katmanı — bant katmanının içinde, aynı çizim alanında (zaman ekseninin üstü).
struct SKTrainIsaretKatmani: View {
    let isaretler: [SKTrainIsareti]
    let konumlar: [String: CGPoint]
    let alan: CGFloat

    /// Pilot `y(high)-4` (taban çizgisi) · `y(low)+11` — 10 px glifin merkezine çevrildi.
    static let pay: CGFloat = 8

    var body: some View {
        ForEach(isaretler) { s in
            if let p = konumlar[s.id], p.y >= 0, p.y <= alan {
                Text(verbatim: s.yukari ? "▲" : "▼")
                    .rdlYazi(.rozet)
                    .foregroundStyle(s.renk)
                    .skTekSatir()
                    .position(x: p.x, y: s.yukari ? p.y - Self.pay : p.y + Self.pay)
                    .accessibilityHidden(true)
            }
        }
    }
}
