//
//  SKP15GenislikParcalari.swift
//  CryptoHighway · Satoshi's Keyboard · I-P15b 375 pt sığma ölçümünün parçaları — P15 karne + defter (YALNIZ DEBUG)
//
//  `SKP11GenislikOlcumu` (`-sk_p11_375`) bu parçaları kendi listesinin sonuna ekler (P11a emsali); ölçüm döngüsü,
//  cihaz tablosu (mini · SE · 402 kıyas) ve kareler orada. Parçalar GERÇEK bileşenlerdir: `SKP15Karnesi` (kare 4
//  akış + seçim tabloları · kare 5 üçlü + tur karnesi · bekleme) ve `SKDefter` (P15 olay satırları); veri
//  `SKP15GenislikFiksturu` (üretilmiş, Server `sikismaKarnesi` + `sikismaKalibi` turları). Ağ yok, yazım yok, hesap yok.
//  Riskli yerler (devir notu): seçim tablosu 4 sütun (TR «SEÇİLMEDİ», «NET K/Z») · akış satırı TR «KISMEN ÖLÇÜLDÜ».
//

#if DEBUG
import SwiftUI

enum SKP15GenislikParcalari {
    static func karne(_ js: String) -> [String: SKHamJSON] {
        guard let h = try? JSONDecoder().decode(SKHamJSON.self, from: Data(js.utf8)), case .nesne(let o) = h else { return [:] }
        return o
    }

    static func parcalar() -> [SKP11GenislikOlcumu.Parca] {
        typealias P = SKP11GenislikOlcumu.Parca
        typealias F = SKP15GenislikFiksturu
        let oran = (try? JSONDecoder().decode(Double.self, from: Data(F.ucretOrani.utf8)))
        let s = (try? JSONDecoder().decode([String: [String]].self, from: Data(F.voidSebepleri.utf8))) ?? [:]
        var p: [P] = [
            P(ad: "p15KarneBos", kap: .kart, gorunum: AnyView(SKP15Karnesi(karne: karne(F.karneBos), seferAcik: true, ucretOrani: oran,
                                                                            voidSebepleri: s["bos"]))),
            P(ad: "p15KarneAra", kap: .kart, gorunum: AnyView(SKP15Karnesi(karne: karne(F.karneAra), seferAcik: true, ucretOrani: oran,
                                                                            voidSebepleri: s["ara"]))),
            P(ad: "p15KarneBitti", kap: .kart, gorunum: AnyView(SKP15Karnesi(karne: karne(F.karneBitti), seferAcik: false, ucretOrani: oran,
                                                                              voidSebepleri: s["bitti"]))),
            P(ad: "p15KarneHepsiYok", kap: .kart, gorunum: AnyView(SKP15Karnesi(karne: karne(F.karneHepsiYok), seferAcik: false, ucretOrani: oran,
                                                                                 voidSebepleri: s["hepsiYok"]))),
        ]
        if let turlar = try? JSONDecoder().decode([SKTrainTurDTO].self, from: Data(F.defterTurlari.utf8)) {
            p.append(P(ad: "p15Defter", kap: .oynatici, gorunum: AnyView(SKDefter(turlar: turlar))))
        }
        return p
    }
}
#endif
