//
//  SKP12aGenislikParcalari.swift
//  CryptoHighway · Satoshi's Keyboard · I-P12a 375 pt sığma ölçümünün parçaları — P12 kare 2–3 (YALNIZ DEBUG)
//
//  `SKP12GenislikOlcumu` (I-P12b, `-sk_p12_375`) bu parçaları kendi listesinin sonuna ekler (P11a emsali); ölçüm döngüsü,
//  cihaz tablosu ve kareler orada. Parçalar `SKP12Parcalari`nın GERÇEK bileşenleridir: TP/SL kartı (dolu · OFFLINE · ATR
//  yok) · bilet + TUTMA + CANLI SONUÇ (açık · kapanıyor [ara hâl 6] · OFFLINE) · kapanan tur bileti (ELLE KAPANDI) · ŞİMDİ KAPAT / TUT çifti · «Son tur, sonrası»
//  (izleniyor · vardı · okunamadı · henüz yok). Veri `SKP12aGenislikFiksturu` (üretilmiş, Server). TUTMA sabit anla
//  (giriş + 1 sa 2 dk, en uzun süre metni). Ağ yok, yazım yok, hesap yok.
//

#if DEBUG
import SwiftUI

enum SKP12aGenislikParcalari {
    static func onizleme(_ js: String) -> SKTrainP12OnizlemeDTO? {
        try? JSONDecoder().decode(SKTrainP12OnizlemeDTO.self, from: Data(js.utf8))
    }

    static func tur(_ js: String) -> SKTrainTurDTO? {
        try? JSONDecoder().decode(SKTrainTurDTO.self, from: Data(js.utf8))
    }

    static func sonTur(_ js: String) -> SKP12Sunum.SonTur {
        let h = SKP10GenislikOlcumu.cozumle(js) ?? [:]
        return SKP12Sunum.sonTur(i: h["i"]?.sayi, res: h["res"]?.metinDegeri, cikis: h["cikis"]?.sayi, tp: h["tp"]?.sayi,
                                 sl: h["sl"]?.sayi, sonra: h["sonra"]?.metinDegeri, sonraMs: h["sonraMs"]?.sayi, t1Ms: h["t1"]?.sayi)
    }

    static func parcalar() -> [SKP11GenislikOlcumu.Parca] {
        typealias P = SKP11GenislikOlcumu.Parca
        typealias F = SKP12aGenislikFiksturu
        var p: [P] = []
        for (ad, js) in [("p12aOnizlemeDolu", F.onizlemeDolu), ("p12aOnizlemeOffline", F.onizlemeOffline),
                         ("p12aOnizlemeAtrYok", F.onizlemeAtrYok)] {
            p.append(P(ad: ad, kap: .kart, gorunum: AnyView(
                SKP12OnizlemeSatirlari(onizleme: onizleme(js), fee: 0.001, atrN: 14))))
        }
        for (ad, js, hal) in [("p12aBiletAcik", F.turAcik, SKP12Sunum.AcikHal.acik),
                              ("p12aBiletKapaniyor", F.turKapatIstegi, .kapaniyor),
                              ("p12aBiletOffline", F.turOffline, .cevrimdisi),
                              ("p12aBiletKayit", F.turOffline, .kayitOkunuyor)] {
            if let t = tur(js) {
                let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum)
                p.append(P(ad: ad, kap: .kart, gorunum: AnyView(
                    SKP12Bileti(gorunur: g, dolum: t.dolumlar.first, hal: hal, sabitSimdiMs: (g?.girisMs ?? 0) + 3_720_000))))
            }
        }
        if let t = tur(F.turKapanan), let s = t.sonuc, let net = t.netP1x {
            p.append(P(ad: "p12aBiletKapanan", kap: .kart, gorunum: AnyView(SKP12KapananBilet(sonuc: s, netP1x: net, dolum: t.dolumlar.first))))
        }
        p.append(P(ad: "p12aKararCifti", kap: .kart, gorunum: AnyView(SKP12KararCifti(acik: true, kapat: {}, tut: {}))))
        p.append(P(ad: "p12aKararCiftiKilitli", kap: .kart, gorunum: AnyView(SKP12KararCifti(acik: false, kapat: {}, tut: {}))))
        for (ad, s) in [("p12aSonTurIzleniyor", sonTur(F.sonTurIzleniyor)), ("p12aSonTurVardi", sonTur(F.sonTurCozuldu)),
                        ("p12aSonTurVoid", sonTur(F.sonTurVoid)), ("p12aSonTurYok", SKP12Sunum.SonTur.yok)] {
            p.append(P(ad: ad, kap: .kart, gorunum: AnyView(SKP12SonTurKarti(son: s))))
        }
        return p
    }
}
#endif
