//
//  SKP11aGenislikParcalari.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11a 375 pt sığma ölçümünün parçaları — P11 kart 2–3 (YALNIZ DEBUG)
//
//  `SKP11GenislikOlcumu` (I-P11b, `-sk_p11_375`) bu parçaları kendi listesinin sonuna ekler; ölçüm döngüsü, cihaz
//  tablosu ve kareler orada. Parçalar `SKKalipTpSlTur`'un GERÇEK `static` bileşenleridir (mum satırı · önizleme
//  satırları · aynı ücret tablosu · tur bileti); veri `SKP11aGenislikFiksturu` (üretilmiş, Server/gerçek ölçüm).
//  Ağ yok, yazım yok, hesap yok. Ölçülmeyen: stop kaydırıcısı (`katSatiri`, P01 ile ortak; 547'de ölçüldü). Bilet SIZE
//  değeri ve dolum ücreti satırı X15'ten beri Server'ın gerçek dolum fikstüründen (`p11-dolum-fikstur.json` › acik).
//

#if DEBUG
import SwiftUI

enum SKP11aGenislikParcalari {
    static func onizleme(_ js: String) -> SKTrainP11OnizlemeDTO? {
        try? JSONDecoder().decode(SKTrainP11OnizlemeDTO.self, from: Data(js.utf8))
    }

    static func parcalar() -> [SKP11GenislikOlcumu.Parca] {
        typealias P = SKP11GenislikOlcumu.Parca
        typealias K = SKKalipTpSlTur
        var p: [P] = []
        let dolu = onizleme(SKP11aGenislikFiksturu.onizlemeDolu)
        let araliklar = (try? JSONDecoder().decode([String].self, from: Data(SKP11aGenislikFiksturu.mumAraliklari.utf8))) ?? []
        p.append(P(ad: "mumSatiri", kap: .kart, gorunum: AnyView(
            K.p11MumSatiri(araliklar, secili: dolu?.iv ?? "", acik: true) { _ in })))
        p.append(P(ad: "onizlemeDolu", kap: .kart, gorunum: AnyView(VStack(alignment: .leading) {
            K.p11OnizlemeSatirlari(dolu, ham: dolu, hata: nil)
        })))
        let offline = onizleme(SKP11aGenislikFiksturu.onizlemeOffline)
        p.append(P(ad: "onizlemeOffline", kap: .kart, gorunum: AnyView(VStack(alignment: .leading) {
            K.p11OnizlemeSatirlari(offline, ham: offline, hata: nil)
        })))
        let atrYok = onizleme(SKP11aGenislikFiksturu.onizlemeAtrYok)
        p.append(P(ad: "onizlemeAtrYok", kap: .kart, gorunum: AnyView(VStack(alignment: .leading) {
            K.p11OnizlemeSatirlari(atrYok, ham: atrYok, hata: nil)
        })))
        p.append(P(ad: "ayniUcret", kap: .kart, gorunum: AnyView(K.p11AyniUcret(dolu?.ayniUcret))))
        if let t = try? JSONDecoder().decode(SKTrainTurDTO.self, from: Data(SKP11aGenislikFiksturu.biletTuru.utf8)) {
            p.append(P(ad: "bilet", kap: .kart, gorunum: AnyView(K.p11Bileti(t))))
        }
        return p
    }
}
#endif
