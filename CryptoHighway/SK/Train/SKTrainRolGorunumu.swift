//
//  SKTrainRolGorunumu.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · rol kurallarının çizim köprüsü (Blok 535-a)
//
//  `SKTrainRolSunum` (saf) → renk · grafik hex'i · ses. Kalıplar rengi/sesi
//  buradan alır; kendi eşiği, kendi `playEnhanced`ı yok (`sk_train_rol_535a_guard`).
//

import SwiftUI

extension SKDefterRol {
    /// Grafik çizgisi (WKWebView rol okuyamaz → temanın paletinden hex, `SKTemaHex`).
    @MainActor var hex: String {
        switch self {
        case .govde: return SKTemaHex.metin
        case .etiket, .soluk: return SKTemaHex.soluk
        case .veri: return SKTemaHex.veri
        case .zarar: return SKTemaHex.zarar
        case .amber, .vurgu: return SKTemaHex.amber
        }
    }
}

extension SKTrainRolSunum {
    static func renk(_ s: Seviye) -> Color { seviyeRolu(s).renk }

    static func geriSayimRengi(kalan: TimeInterval?) -> Color { geriSayimRolu(kalan: kalan).renk }

    static func bolgeSonucRengi(tuttu: Bool) -> Color { bolgeSonucRolu(tuttu: tuttu).renk }

    @MainActor static func fiyatCizgisi(_ c: Cizgi) -> SKFiyatCizgisi {
        SKFiyatCizgisi(id: c.id, fiyat: c.fiyat, renkHex: c.rol.hex, stil: stil(c.stil), baslik: baslik(c.baslik))
    }

    private static func stil(_ s: CizgiStili) -> SKFiyatCizgisi.Stil {
        switch s {
        case .duz: return .duz
        case .kesik: return .kesik
        case .noktali: return .noktali
        }
    }

    private static func baslik(_ b: CizgiBasligi) -> String {
        switch b {
        case .giris: return AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY")
        case .tp: return "TP"
        case .sl: return "SL"
        case .birak: return AppLocale.t("sk.train.p05.birak", value: "PASS")
        case .isaretKapanisi: return AppLocale.t("sk.train.p02.kural.kapanis", value: "SIGNAL CLOSE")
        }
    }

    /// Karar tuşunun TEK ses noktası (rol 4).
    @MainActor static func cal(_ s: KararSesi) {
        switch s {
        case .karar: SFXManager.shared.playEnhanced(ActionSound.action, haptic: .light)
        case .islemAcildi: SFXManager.shared.playEnhanced(ActionSound.tradeOpen, haptic: .medium)
        }
    }
}
