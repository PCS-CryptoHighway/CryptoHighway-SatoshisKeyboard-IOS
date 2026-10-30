//
//  SKBolgeSunum.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P04 bölge durumunun rolü (Blok 536-i)
//
//  Saf (yalnız Foundation): `sk_train_bolge_536i_guard` swiftc'de derler ve her durumu
//  elle yazılmış beklenen tabloyla karşılaştırır. Renk köprüsü `SKDefterRol.renk`.
//

import Foundation

extension SKTrainBolgeDurumu {
    /// Durumun rolü (plan §0.3): puanlanan amber · TUTTU/KIRILDI bölge sonucu rolü · VOID turun VOID
    /// rozetiyle AYNI rol (`SKDefterSunum.durumRolu(.void)`; oyuncu hatası değil, KARAR 9b) · öteki soluk.
    var rol: SKDefterRol {
        switch self {
        case .wait, .flat, .expired: return .soluk
        case .eval: return .amber
        case .held: return SKTrainRolSunum.bolgeSonucRolu(tuttu: true)
        case .broken: return SKTrainRolSunum.bolgeSonucRolu(tuttu: false)
        case .void: return SKDefterSunum.durumRolu(.void)
        }
    }
}
