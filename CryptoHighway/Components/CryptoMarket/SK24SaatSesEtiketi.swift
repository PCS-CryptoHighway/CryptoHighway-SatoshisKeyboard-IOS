//
//  SK24SaatSesEtiketi.swift
//  CryptoHighway · Onay 291 kalem 2 (2026-11-17)
//
//  GEÇİCİ bilinmeyen 24 saatlik değişimin «—»su VoiceOver'da ne olduğunu söyler: «24 saatlik değişim bekleniyor» /
//  «Waiting for 24h change» (`market.change24h.waiting.a11y`; baytlar `DENETIM-TR-ONAY-291.md` › «Kesin baytlar», HÜKÜM A).
//  Bilinen değer görünen metniyle okunur (etiket = görünen bayt; bilinen yüzdenin sesli hâli bu kalemin dışı).
//  Kaynağı olmayan KALICI «—» «bekleniyor» ALMAZ (yanlış bilgi olur). Onay 292 Kalem 2 (üçüncü hâl): çağıran `kalici`
//  derse adsız «—» onaylı ad + `ZeroLaw.unknown` okunur: «24 saatlik değişim BİLİNMİYOR» / «24h change UNKNOWN»
//  (`a11y.noun.change24h`; «BİLİNMİYOR» tabloya yazılmaz, YASA-12). Çağıran hâli bilir. Görünen hiçbir bayt değişmez.
//  Nöbet: tools/numbers/x358_piyasa_kalan_guard.py (S yüzeyleri).
//

import SwiftUI

extension View {
    func sk24SaatSesi(_ gorunen: String, bekleniyor: Bool, kalici: Bool = false) -> some View {
        let gorunen = kalici && gorunen == ZeroLaw.unknownTight ? AppLocale.t("a11y.noun.change24h") + " " + ZeroLaw.unknown : gorunen
        return accessibilityLabel(bekleniyor ? Text(AppLocale.t("market.change24h.waiting.a11y")) : Text(verbatim: gorunen))
    }
}
