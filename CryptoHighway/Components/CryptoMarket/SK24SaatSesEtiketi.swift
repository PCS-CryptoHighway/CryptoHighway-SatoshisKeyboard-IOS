//
//  SK24SaatSesEtiketi.swift
//  CryptoHighway · Onay 291 kalem 2 (2026-11-17)
//
//  GEÇİCİ bilinmeyen 24 saatlik değişimin «—»su VoiceOver'da ne olduğunu söyler: «24 saatlik değişim bekleniyor» /
//  «Waiting for 24h change» (`market.change24h.waiting.a11y`; baytlar `DENETIM-TR-ONAY-291.md` › «Kesin baytlar», HÜKÜM A).
//  Bilinen değer görünen metniyle okunur (etiket = görünen bayt; bilinen yüzdenin sesli hâli bu kalemin dışı).
//  Kaynağı olmayan KALICI «—» (eşya bağlamı · `CoinStatsCard` 5m / 1h / 6h) bu etiketi ALMAZ: «bekleniyor» orada yanlış
//  bilgi olur (DERSTEN KARAR GEREK 1). Çağıran hâli bilir ve `bekleniyor` ile verir. Görünen hiçbir bayt değişmez.
//  Nöbet: tools/numbers/x358_piyasa_kalan_guard.py (S yüzeyleri).
//

import SwiftUI

extension View {
    func sk24SaatSesi(_ gorunen: String, bekleniyor: Bool) -> some View {
        accessibilityLabel(bekleniyor ? Text(AppLocale.t("market.change24h.waiting.a11y")) : Text(verbatim: gorunen))
    }
}
