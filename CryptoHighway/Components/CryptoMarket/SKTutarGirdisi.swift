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
// Kural `SKAjanKomut.swift`te (`SKMiktarOkuma`, saf; nöbet ikisini swiftc'de birlikte koşar).

enum SKTutarGirdisi {
    /// Klavyeden yazılan tutar / fiyat → okunuş. 33-delta ŞD3: kural uygulamada oyuncu sayısının TEK kuralı
    /// (`SKAjanKomut.miktarOkuma`, X404 KARAR B): virgül de nokta da ondalık (`5,5` · `5.5` · `0,05`), aynı ayraç çok
    /// kez = binlik, iki ayraç = sondaki ondalık; tek ayraç + tam 3 hane (`1,500` · `1.500`) BELİRSİZ — iki dilde iki
    /// değer, istek çıkmaz, söz Onay 296 `sk.terminal.hata.sayi`. Boşluk kırpılır.
    static func okuma(_ metin: String) -> SKMiktarOkuma {
        SKAjanKomut.miktarOkuma(metin.trimmingCharacters(in: .whitespaces))
    }

    /// Okunan değer; boş, belirsiz ve okunamayan → `nil` (kaydırıcı yerinde kalır, istek çıkmaz).
    static func sayi(_ metin: String) -> Double? { okuma(metin).deger }

    /// Yazılı ama okunamıyor mu (belirsiz ya da geçersiz)? Boş alan okunamaz SAYILMAZ (eksik ayrı söz).
    static func okunamaz(_ metin: String) -> Bool {
        !metin.trimmingCharacters(in: .whitespaces).isEmpty && sayi(metin) == nil
    }
}
