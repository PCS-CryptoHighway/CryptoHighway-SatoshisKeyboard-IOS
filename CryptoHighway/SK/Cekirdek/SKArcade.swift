//
//  SKArcade.swift
//  CryptoHighway · SK çekirdeği
//
//  ARCADE — ödeme ve çözüm (tur, havuz, uzlaşma)
//  ============================================
//
//  Yukarı/aşağı turları: bir turdaki herkes TEK havuzu paylaşır; kaybedenlerin
//  ortaya koyduğu, kazananlara koydukları oranında gider. Giriş kilitte kapanır.
//
//  Kaynak: `sk-prototype/src/sim/arcade.ts`.
//
//  ⚠ KALABALIK HAVUZU (`crowdPools`) ve BOT TABLOSU (`arcadeBoard`) BURADA YOK:
//    biri kurgusal kalabalık, öteki sahte oyuncu. 2.0'da havuzlar gerçek
//    oyuncuların koyduğundan doğar; o yüzden çözüm fonksiyonları havuzu
//    DIŞARIDAN alır. Bu, portun en anlamlı farkı: matematik aynı, kaynağı
//    gerçek.
//
import Foundation

public enum SKArcadeTaraf: String, Sendable { case up, down }

public struct SKArcadeTuru: Equatable, Sendable {
    public let id: String
    public let piyasa: String
    public let acilisAn: Int
    public let kilitAn: Int
    public let kapanisAn: Int
}

public struct SKArcadeHavuzu: Equatable, Sendable {
    public let up: Double
    public let down: Double
    public init(up: Double, down: Double) { self.up = up; self.down = down }
    public var toplam: Double { up + down }
}

public enum SKArcadeSonucu: String, Sendable { case win, loss, refund }

public struct SKArcadeUzlasmasi: Equatable, Sendable {
    public let sonuc: SKArcadeSonucu
    public let kazananTaraf: SKArcadeTaraf?
    public let odeme: Double
    public let kar: Double
    public let ikramiye: Bool
}

public enum SKArcadeTurSonucu: String, Sendable { case up, down, flat }

public enum SKArcade {

    public static func tur(piyasa: String, kilitAn: Int, turMs: Int) -> SKArcadeTuru {
        let saniye = Int((Double(turMs) / 1000).rounded(.toNearestOrAwayFromZero))
        return SKArcadeTuru(id: "\(piyasa)-\(saniye)s-\(kilitAn)", piyasa: piyasa,
                            acilisAn: kilitAn - turMs, kilitAn: kilitAn, kapanisAn: kilitAn + turMs)
    }

    /// Saatte oturan turlar: 1 dakikalıklar dakikanın başında.
    public static func yuruyenTur(piyasa: String, turMs: Int, simdi: Int) -> SKArcadeTuru {
        tur(piyasa: piyasa, kilitAn: (simdi / turMs) * turMs, turMs: turMs)
    }

    /// Girilebilecek TEK tur: yürüyen tur kapanınca kilitlenen.
    public static func sonrakiTur(piyasa: String, turMs: Int, simdi: Int) -> SKArcadeTuru {
        tur(piyasa: piyasa, kilitAn: (simdi / turMs) * turMs + turMs, turMs: turMs)
    }

    public static func katilimla(_ havuz: SKArcadeHavuzu, taraf: SKArcadeTaraf, miktar: Double) -> SKArcadeHavuzu {
        taraf == .up
            ? SKArcadeHavuzu(up: havuz.up + miktar, down: havuz.down)
            : SKArcadeHavuzu(up: havuz.up, down: havuz.down + miktar)
    }

    /// Kazanırsa 1 $ ne döner (kendi koyduğu dâhil).
    public static func odemeKati(_ havuz: SKArcadeHavuzu, taraf: SKArcadeTaraf) -> Double {
        let tarafHavuzu = taraf == .up ? havuz.up : havuz.down
        return tarafHavuzu > 0 ? havuz.toplam / tarafHavuzu : 0
    }

    /// ⚠ `sonHavuz` oyuncunun KENDİ katılımını İÇERMELİ (prototipin sözleşmesi).
    public static func uzlas(sonHavuz: SKArcadeHavuzu, taraf: SKArcadeTaraf, miktar: Double,
                             kilitFiyati: Double, kapanisFiyati: Double) -> SKArcadeUzlasmasi {
        if kapanisFiyati == kilitFiyati {
            return SKArcadeUzlasmasi(sonuc: .refund, kazananTaraf: nil, odeme: miktar, kar: 0, ikramiye: false)
        }
        let kazanan: SKArcadeTaraf = kapanisFiyati > kilitFiyati ? .up : .down
        if taraf != kazanan {
            return SKArcadeUzlasmasi(sonuc: .loss, kazananTaraf: kazanan, odeme: 0, kar: -miktar, ikramiye: false)
        }
        let toplam = sonHavuz.toplam
        let kazananHavuz = kazanan == .up ? sonHavuz.up : sonHavuz.down
        let odeme = miktar * (toplam / kazananHavuz)
        return SKArcadeUzlasmasi(sonuc: .win, kazananTaraf: kazanan, odeme: odeme,
                                 kar: odeme - miktar, ikramiye: kazananHavuz < toplam / 2)
    }

    /// "UP x3": son sonuçlardan kaçı üst üste aynı yöne gitti.
    public static func seri(_ sonuclar: [SKArcadeTurSonucu]) -> (taraf: SKArcadeTurSonucu, sayi: Int)? {
        guard let son = sonuclar.last, son != .flat else { return nil }
        var sayi = 0
        var i = sonuclar.count - 1
        while i >= 0 && sonuclar[i] == son { sayi += 1; i -= 1 }
        return (son, sayi)
    }

    /// Sunum zorlaması: seçilen taraf küçük olan olur, kazanç ikramiye sayılır.
    public static func ikramiyeHavuzu(_ havuz: SKArcadeHavuzu, taraf: SKArcadeTaraf) -> SKArcadeHavuzu {
        let toplam = havuz.toplam
        let kucuk = toplam * 0.12
        return taraf == .up
            ? SKArcadeHavuzu(up: kucuk, down: toplam - kucuk)
            : SKArcadeHavuzu(up: toplam - kucuk, down: kucuk)
    }
}
