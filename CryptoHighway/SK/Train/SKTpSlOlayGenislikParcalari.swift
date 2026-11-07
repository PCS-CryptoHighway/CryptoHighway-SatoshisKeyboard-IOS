//
//  SKTpSlOlayGenislikParcalari.swift
//  CryptoHighway · Satoshi's Keyboard · X56 375 pt sığma ölçümünün parçaları — tp-sl-tur olay tostu (YALNIZ DEBUG)
//
//  `SKP11GenislikOlcumu` (`-sk_p11_375`) bu parçaları listesinin sonuna ekler. Parça GERÇEK `SKTrainToast`'tur; metin
//  `SKCumleSatiri.metin` ile i18n aynasından (oyuncu yolunun aynısı), cümle `SKTpSlOlayGenislikFiksturu` (Server'ın kendi
//  `tpSlKapanisCumlesi` çıktısı, üretilmiş). Kap: oynatıcı (tost grafiğin üstünde, grafik oynatıcı genişliğinde). Ağ yok.
//

#if DEBUG
import SwiftUI

enum SKTpSlOlayGenislikParcalari {
    static func parcalar() -> [SKP11GenislikOlcumu.Parca] {
        guard let ham = try? JSONDecoder().decode([SKHamJSON].self, from: Data(SKTpSlOlayGenislikFiksturu.cumleler.utf8)) else { return [] }
        return ham.compactMap { v -> SKP11GenislikOlcumu.Parca? in
            guard case .metin(let ad) = v["ad"], let c = SKCumleSatiri(v["cumle"]), let m = c.metin([:]) else { return nil }
            return SKP11GenislikOlcumu.Parca(ad: "olay-" + ad, kap: .oynatici, gorunum: AnyView(
                SKTrainToast(icerik: .constant(SKTrainToastIcerigi(id: ad, metin: m)))))
        }
    }
}
#endif
