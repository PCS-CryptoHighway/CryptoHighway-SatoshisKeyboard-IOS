//
//  SKOranTablosu.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  ODDS — paketin her sonucu ve ihtimali, açmadan ÖNCE ve HER ZAMAN görünür
//  (M2 §9 D4: "oranlar açılıştan önce hep görünür"). Prototip
//  `screens/Packs.tsx` ODDS bloğu: çerçeveli kutu · p-2 · başlık 10 px
//  0,2 em · satır 12 px, nokta 8 px, aralık 4.
//
//  ⚠ Yüzde yalnız `weightBps`ten türetilir; bu dosyada oran sayısı YOKTUR
//    (`sk_paket_oran_guard`). Satır toplamı 10 000 bps değilse tablo bunu
//    SÖYLER — eksik ya da fazla bir tablo "tamam" görünmez.
//

import SwiftUI

extension SKPaketNadirligi {
    /// Prototip `RARITY_COLOR` rolleri kanonun mevcut tonlarına oturur
    /// (yeni hex yok): common soluk · rare veri · epic kor · relic amber.
    var renk: Color {
        switch self {
        case .common: return .rdlSoluk
        case .rare: return .rdlVeri
        case .epic: return .rdlKor
        case .relic: return .rdlAmber
        }
    }

    var etiketAnahtari: String { "sk.paket.nadirlik.\(rawValue)" }
}

enum SKOranBicimi {
    /// 5 500 → EN "55%" · "4.5%" · "0.5%" · TR "%55" · "%4,5" · "%0,5"
    /// (prototip `toFixed` kuralı; tam yüzde kesirsiz, değilse 1 hane). Dil
    /// uygulamanın SEÇİLİ dili — eskiden cihaz bölgesini okuyordu (KARAR 52 b).
    static func yuzde(_ bps: Int, dil: SKParaDili) -> String {
        let h = bps % 100 == 0 ? 0 : 1
        return SKSayi.bps(Double(bps), dil: dil, hane: h...h)
    }

    static func toplam(_ oranlar: [SKPaketOranDTO]) -> Int { oranlar.reduce(0) { $0 + $1.weightBps } }
}

struct SKOranTablosu: View {
    /// Satır etiketinin anahtarı `sk.paket.oran.<paketId>.<oran>`.
    let paketId: String
    let oranlar: [SKPaketOranDTO]
    /// Tam tablo = 10 000 bps. Sayı sunucudan gelen oranların kendi ölçeği;
    /// bir oran değeri değil, baz puanın tanımıdır.
    private static let tamTablo = 10_000

    var body: some View {
        VStack(alignment: .leading, spacing: normalize(4)) {
            HStack {
                Text(AppLocale.t("sk.paket.oranlar", value: "ODDS"))
                    .rdlYazi(.etiket)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlSoluk)
                Spacer(minLength: 0)
                SKBilgiDugmesi(kimlik: "packs.odds")
            }
            ForEach(oranlar) { satir in
                HStack(spacing: normalize(8)) {
                    Circle()
                        .fill(satir.nadirlik?.renk ?? Color.rdlSoluk)
                        .frame(width: normalize(8), height: normalize(8))
                    Text(verbatim: satir.etiket(paket: paketId))
                        .rdlYazi(.satirMetni)
                        .skTekSatir()
                        .foregroundStyle(Color.rdlMetin)
                    Spacer(minLength: normalize(8))
                    Text(SKOranBicimi.yuzde(satir.weightBps, dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(Color.rdlSoluk)
                }
                .accessibilityElement(children: .combine)
            }
            if SKOranBicimi.toplam(oranlar) != Self.tamTablo {
                Text(AppLocale.t("sk.paket.oranEksik", value: "Odds from the server do not add up to 100%."))
                    .rdlYazi(.satirMetni)
                    .skTekSatir()
                    .foregroundStyle(Color.rdlZarar)
            }
        }
        .padding(normalize(8))
        .overlay(
            RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi)
                .stroke(Color.rdlCizgi, lineWidth: 1)
        )
    }
}
