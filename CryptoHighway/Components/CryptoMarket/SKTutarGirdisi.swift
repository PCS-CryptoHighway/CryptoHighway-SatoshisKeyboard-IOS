//
//  SKTutarGirdisi.swift
//  CryptoHighway · X401 (orkestra 1116a9d7 ek kalem 5, Z2b gözlemi, 2026-11-17)
//
//  ═══ NEDEN ═══════════════════════════════════════════════════════════════════
//  Piyasa'nın teminat kutusu (`LeverageLimitMarket` › `CustomRoundedTextField`) yazılan metni `Double(newValue)` ile
//  okuyordu: Swift `Double(String)` yalnız NOKTALI ondalığı tanır. TR'de oyuncu «5,5» yazınca `nil` → kaydırıcı
//  (`coinValue`) eski değerde kalıyor, emir de o eski değeri yolluyordu (`MarketScreenViewModel.createOrder`
//  `coinValue`dan gönderir); kutu «5,5», giden tutar başka. EN'de «5.5» okunuyordu (dil ayrımı).
//  33. denetim Ş1: X386 emsali (uygulama dilinin ayracı) burada YETMEZ — kutu sistem `decimalPad`'idir ve sistem
//  klavyesinin ayraç tuşu CİHAZ BÖLGESİNİ izler, uygulama dilini değil: EN uygulama + TR bölgede oyuncu «5,5» yazar.
//  Okuma iki ayracı da ondalık sayar (decimalPad'de binlik tuşu yok, kayıp yok); aynı ekranın limit kutusu
//  (`MarketScreenViewModel.payloadString`) ve emir sayfası (`LongShortSheet`) zaten iki ayracı da okuyor.
//
//  Saf blok: Foundation dışında bağımlılık yok (nöbet `x401_grafik_emir_guard` swiftc altında KOŞAR).
//

import Foundation

enum SKTutarGirdisi {
    /// Klavyeden yazılan tutar → sayı. Virgül de nokta da ondalık ayracı (uygulama dili ve cihaz bölgesi ne olursa olsun).
    /// Boşluk kırpılır. Okunamayan metin `nil` (kaydırıcı yerinde kalır).
    static func sayi(_ metin: String) -> Double? {
        let kirpik = metin.trimmingCharacters(in: .whitespaces)
        guard !kirpik.isEmpty else { return nil }
        let sayi = Double(kirpik.replacingOccurrences(of: ",", with: "."))
        return sayi.flatMap { $0.isFinite ? $0 : nil }
    }
}
