//
//  SKPerpsKotasyon.swift
//  CryptoHighway · SK çekirdeği
//
//  KOTASYON — pozisyon AÇILMADAN ÖNCE gösterilen sayılar
//  =====================================================
//
//  Sanal perp pozisyonları Jupiter Perps gibi fiyatlanır: açılış ve kapanış
//  ücreti, fiyat etkisi, saatlik ödünç ücreti ve swap tarzı kayma. Prototipin
//  kuralı net: **her maliyet pozisyon açılmadan ÖNCE gösterilir.** Bu dosya o
//  gösterimin saf hesabıdır.
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  `sk-prototype/src/sim/perps.ts` (`quote`, `liqPriceOf`, `MAINTENANCE_RATE`)
//  ve `tests/perps.test.ts` vektörleri.
//
//  ⚠ BU DOSYA POZİSYON AÇMAZ. Açma, işaretleme (`markPosition`), tetikler ve
//    kapanış M1-D'nin (CryptoTerminal) işidir. Burada yalnız ÖNİZLEME var —
//    çünkü uyanışın strike sahnesi ve terminalin emir paneli aynı sayıyı
//    göstermek zorunda ve o sayının tek bir kaynağı olmalı.
//
//  ⚠ LİKİDASYON FİYATI BİR TAHMİN DEĞİL, BİR DENKLEMİN KÖKÜDÜR: öz sermaye
//    bakım oranına (`bakimOrani`, pozisyon büyüklüğünün %0,2'si) düştüğü
//    fiyat. Prototipin testi bunu tersinden de doğruluyor: o fiyatta
//    işaretlenen pozisyonun öz sermayesi tam olarak bakım seviyesine eşit.
//

import Foundation

public enum SKYon: String, Sendable {
    case long, short

    var yonKatsayisi: Double { self == .long ? 1 : -1 }
}

/// Bir piyasanın ücret ve derinlik parametreleri (`config/markets.ts`).
public struct SKPiyasa: Sendable {
    public let id: String
    public let sembol: String
    public let acilisUcretiBps: Double
    public let kapanisUcretiBps: Double
    /// Bir baz puanlık fiyat etkisi için gereken pozisyon büyüklüğü (USD).
    public let etkiUsdPerBps: Double
    public let odunçYuzdeSaatlik: Double
    public let kaymaBps: Double

    public init(id: String, sembol: String, acilisUcretiBps: Double, kapanisUcretiBps: Double,
                etkiUsdPerBps: Double, odunçYuzdeSaatlik: Double, kaymaBps: Double) {
        self.id = id
        self.sembol = sembol
        self.acilisUcretiBps = acilisUcretiBps
        self.kapanisUcretiBps = kapanisUcretiBps
        self.etkiUsdPerBps = etkiUsdPerBps
        self.odunçYuzdeSaatlik = odunçYuzdeSaatlik
        self.kaymaBps = kaymaBps
    }
}

/// Pozisyon açılmadan önce gösterilen her sayı.
public struct SKKotasyon: Equatable, Sendable {
    public let buyukluk: Double
    public let miktar: Double
    public let girisFiyati: Double
    public let acilisUcreti: Double
    public let etkiUcreti: Double
    public let kaymaUsd: Double
    public let kapanisUcreti: Double
    public let saatlikOdunc: Double
    public let teminat: Double
    public let likidasyonFiyati: Double
    /// Açılışta hemen ödenen toplam.
    public let acilisMaliyetleri: Double
}

public enum SKPerpsKotasyon {

    /// Öz sermaye pozisyon büyüklüğünün bu oranına inince likidasyon.
    public static let bakimOrani: Double = 0.002

    private static func bps(_ n: Double) -> Double { n / 10_000 }

    /// Öz sermayenin bakım seviyesine düştüğü fiyat.
    static func likidasyonFiyati(yon: SKYon, buyukluk: Double, miktar: Double,
                                 teminat: Double, girisFiyati: Double,
                                 kayma: Double, kapanisUcreti: Double,
                                 odunc: Double) -> Double {
        let hedef = buyukluk * bakimOrani
        let fiyat: Double
        if yon == .long {
            fiyat = (hedef - teminat + miktar * girisFiyati + odunc)
                / (miktar * (1 - kayma) * (1 - kapanisUcreti))
        } else {
            fiyat = (teminat + miktar * girisFiyati - odunc - hedef)
                / (miktar * (1 + kayma) * (1 + kapanisUcreti))
        }
        return max(0, fiyat)
    }

    /// Önizleme. Hiçbir şey açmaz, hiçbir şey yazmaz.
    public static func kotasyon(piyasa: SKPiyasa, yon: SKYon, marj: Double,
                                kaldirac: Double, isaretFiyati: Double) -> SKKotasyon {
        let kayma = bps(piyasa.kaymaBps)
        let girisFiyati = isaretFiyati * (1 + yon.yonKatsayisi * kayma)
        let buyukluk = marj * kaldirac
        let miktar = buyukluk / girisFiyati
        let acilisUcreti = buyukluk * bps(piyasa.acilisUcretiBps)
        let etkiUcreti = buyukluk * bps(buyukluk / piyasa.etkiUsdPerBps)
        let kaymaUsd = miktar * abs(girisFiyati - isaretFiyati)
        let teminat = marj - acilisUcreti - etkiUcreti
        return SKKotasyon(
            buyukluk: buyukluk,
            miktar: miktar,
            girisFiyati: girisFiyati,
            acilisUcreti: acilisUcreti,
            etkiUcreti: etkiUcreti,
            kaymaUsd: kaymaUsd,
            kapanisUcreti: buyukluk * bps(piyasa.kapanisUcretiBps),
            saatlikOdunc: (buyukluk * piyasa.odunçYuzdeSaatlik) / 100,
            teminat: teminat,
            likidasyonFiyati: likidasyonFiyati(
                yon: yon, buyukluk: buyukluk, miktar: miktar, teminat: teminat,
                girisFiyati: girisFiyati, kayma: kayma,
                kapanisUcreti: bps(piyasa.kapanisUcretiBps), odunc: 0),
            acilisMaliyetleri: acilisUcreti + etkiUcreti + kaymaUsd)
    }
}
