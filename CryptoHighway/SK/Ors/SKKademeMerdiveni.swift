//
//  SKKademeMerdiveni.swift
//  CryptoHighway · Satoshi's Keyboard · Quantum Reforge klavye motoru (M2 · I3-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  THE LADDER · SEVEN TIERS (prototip `TierLadder.tsx`): yedi kademe bandı
//  yan yana — ad · kaldıraç aralığı · seviye sayısı · kuşanılmış klavyenin
//  işareti. Sayılar `SKKlavyeMerdiveni.bantlar`dan (prototip `keyboard.ts`,
//  `sk_cekirdek_guard` ile birebir); burada sayı yazılmaz.
//
//  Klavye sanatı (7 kademe malzemesi) I3-i'nin işidir (`SK/Klavye`); bu kart
//  onu beklemez: her bandın rengi kademenin KENDİ parlama rengidir
//  (`SKKlavyeMalzemesi.gorunum(_:).parlama`) — tek nokta, statik çizim.
//  Prototipin "gerçek borsa" satırları (Hyperliquid/Binance/Jupiter tavanları)
//  kaynak izi ister; M2'de o izler yok → çizilmez (yapılmamış anlatılmaz).
//

import SwiftUI

struct SKKademeMerdiveni: View {
    /// Kuşanılmış (yoksa ilk trial olmayan) klavyenin kademesi.
    let sizinki: SKKademe?

    var body: some View {
        SKOrsKart(baslik: AppLocale.t("sk.ors.merdiven.baslik", value: "THE LADDER · SEVEN TIERS"),
                  bilgi: "terminal.leverage") {
            VStack(spacing: normalize(6)) {
                ForEach(SKKlavyeMerdiveni.bantlar, id: \.id) { b in satir(b) }
            }
        }
    }

    private func satir(_ b: SKKademeBandi) -> some View {
        let benim = b.id == sizinki
        return HStack(spacing: normalize(8)) {
            Circle()
                .fill(SKKademeRengi.parlama(b.id))
                .frame(width: normalize(8), height: normalize(8))
            VStack(alignment: .leading, spacing: normalize(2)) {
                Text(verbatim: b.ad)
                    .rdlYazi(.satirMetni).skTekSatir()
                    .foregroundStyle(benim ? Color.rdlVurgu : Color.rdlMetin)
                RDLCarpanliMetin(araligi(b))   // `1,0x–2,0x`: kasa x'i büyütmez
                    .rdlYazi(.etiket).skTekSatir().monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
            }
            Spacer(minLength: normalize(8))
            if benim {
                SKOrsRozet(metin: AppLocale.t("sk.ors.merdiven.sizinki", value: "YOUR KEYBOARD"), renk: Color.rdlVurgu)
            }
        }
        .padding(.horizontal, normalize(8))
        .frame(minHeight: normalize(40))
        .background(benim ? Color.rdlVurgu.opacity(0.10) : Color.clear,
                    in: RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi))
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
            .stroke(benim ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
    }

    private func araligi(_ b: SKKademeBandi) -> String {
        if b.seviye == 0 {
            return SKKlavyeMerdiveni.kaldiracYazisi(b.baslangic, dil: AppLocale.paraDili) + " · "
                + AppLocale.t("sk.ors.merdiven.artiyok", value: "no + levels")
        }
        return SKKlavyeMerdiveni.kaldiracYazisi(b.baslangic, dil: AppLocale.paraDili) + "–" + SKKlavyeMerdiveni.kaldiracYazisi(b.bitis, dil: AppLocale.paraDili)
            + " · " + String(format: AppLocale.t("sk.ors.merdiven.seviye", value: "%d levels"), b.seviye)
    }
}

/// Kademenin kendi rengi — tören halkası ve merdiven noktası aynı kaynaktan.
enum SKKademeRengi {
    static func parlama(_ k: SKKademe) -> Color {
        let m = SKKlavyeKademesi(rawValue: k.rawValue) ?? .standard
        return Color(hex: SKKlavyeMalzemesi.gorunum(m).parlama)
    }
}
