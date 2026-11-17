//
//  SKEmirTusuGorunumu.swift
//  CryptoHighway · X401 (TF 2017 aday 290c27f2 · V3 Parça A'2a gözlem G-A6, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Emir sayfasında (`LongShortSheet`, Pro + Classic) tutar serbest bakiyenin üstündeyken LONG / SHORT tuşu tam parlaktı
//  («$2.000,00» · «$12,77 serbest», kare `TF-2017-kanit/son-dogrulama-290c27f2/akis2a/tr/3-x369-limit-long-parlak`). Aynı
//  tuşun öteki «gönderilemez» hâlleri (tutar 0 · klavye yok) %50 soluktur (T16 + ADIM-6 [7]). Davranış doğru: basınca
//  istek gider, sunucu reddeder (`deployment.service.ts` `BARBELL_RISK_EXCEEDED` 409 → sayfanın hata uyarısı). Kusur
//  yalnız görünümdü → yalnız görünüm onarılır: aynı soluk kural, mantık temassız.
//
//  Bakiye bilinmiyorsa (cüzdan okunmadı, sözü «—») soluk DEĞİL: bilinmeyen bakiye «aştı» sayılmaz (ZeroLaw).
//  Karşılaştırma P1X'te, gönderilen sayıyla (`P1XSymbol.p1x(dolarGirdisi:)` × 100, en yakın cent) ve tavanla
//  (`UserWallet.marketAvailableBalance`, sunucunun `getAvailableMarketMargin`i) aynı birimde.
//
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x401_grafik_emir_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKEmirTusuGorunumu {
    /// Tutar (P1X) serbest bakiyeyi (P1X) aşıyor mu. Bakiye bilinmiyorsa `false`.
    static func bakiyeyiAsiyor(tutarP1x: Double, serbestP1x: Double?) -> Bool {
        guard let serbestP1x, serbestP1x.isFinite, tutarP1x.isFinite else { return false }
        return tutarP1x > serbestP1x
    }

    /// X401 (orkestra, 33. denetim Ş2 ölçümü): Piyasa teminat kaydırıcısının TAVANI (sanal $, tam dolara AŞAĞI) = serbest
    /// market bakiyesi. Eskiden toplam bakiyeydi (`usdBalance`): test hesabında $127'ye gidiyor, sunucu ($12,76 serbest)
    /// üstünü 409 ile reddediyordu. Emsal emir sayfasının MAX'ı (`LongShortSheet` `TerminalNumpad(maxValue:)`, aynı formül).
    /// Bakiye bilinmiyorsa / sonlu değilse 0.
    static func kaydiriciTavani(serbestP1x: Double?) -> Double {
        guard let serbestP1x, serbestP1x.isFinite, serbestP1x > 0 else { return 0 }
        return (serbestP1x / 100).rounded(.down)
    }

    /// Tuş soluk mu (%50): tutar 0 · klavye yok · tutar serbest bakiyenin üstünde. Hiçbiri tuşu KAPATMAZ (basış konuşur).
    static func soluk(tutarSifir: Bool, klavyeYok: Bool, tutarP1x: Double, serbestP1x: Double?) -> Bool {
        tutarSifir || klavyeYok || bakiyeyiAsiyor(tutarP1x: tutarP1x, serbestP1x: serbestP1x)
    }
}
