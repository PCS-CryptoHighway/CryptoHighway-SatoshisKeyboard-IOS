//
//  SKTutarGirdisi.swift
//  CryptoHighway · X401 (orkestra 1116a9d7 ek kalem 5, Z2b gözlemi, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Piyasa'nın teminat kutusu (`LeverageLimitMarket` › `CustomRoundedTextField`) yazılan metni `Double(newValue)` ile
//  okuyordu: Swift `Double(String)` yalnız NOKTALI ondalığı tanır. TR'de oyuncu «5,5» yazınca `nil` → kaydırıcı
//  (`coinValue`) eski değerde kalıyor, emir de o eski değeri yolluyordu (`MarketScreenViewModel.createOrder`
//  `coinValue`dan gönderir); kutu «5,5», giden tutar başka. EN'de «5.5» okunuyordu (dil ayrımı).
//  Emsal X386 (`TerminalNumpad`, 35d017b3): ayraç sabit literal değil, uygulama dilinin ayracı
//  (`AppLocale.paraDili.ondalik`, KARAR 52 b: TR «,» · EN «.»). Aynı kaynak burada okumaya uygulanır.
//
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x401_grafik_emir_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKTutarGirdisi {
    /// Klavyeden yazılan tutar → sayı. Uygulama dilinin ondalık ayracı noktaya çevrilir; nokta da okunur (EN klavyesiyle
    /// yazan TR oyuncu). Boşluk kırpılır. Okunamayan metin `nil` (kaydırıcı yerinde kalır).
    static func sayi(_ metin: String, ondalik: String) -> Double? {
        let kirpik = metin.trimmingCharacters(in: .whitespaces)
        guard !kirpik.isEmpty else { return nil }
        let sayi = Double(kirpik.replacingOccurrences(of: ondalik, with: "."))
        return sayi.flatMap { $0.isFinite ? $0 : nil }
    }
}
