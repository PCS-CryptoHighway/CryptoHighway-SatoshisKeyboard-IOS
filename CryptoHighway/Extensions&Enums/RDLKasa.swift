//
//  RDLKasa.swift
//  CryptoHighway
//
//  KASALI ROLDE ÇARPAN — tek yol (K6 · I-K6-7, KARAR 62 b)
//
//  Kaldıraç ve çarpan sonda KÜÇÜK ASCII x taşır: `1,0x` · `12.5x` · `250x`.
//  Kasası büyük rollerde (`RDLYaziRolu.kasa == .uppercase`: `.etiket`
//  `.rozet` `.dugme` `.tus` `.bolum` `.satir` `.eylem` `.istem`) ya da kap
//  üstündeki `.textCase(.uppercase)` metnin TAMAMINI büyütür → `1,0X`
//  (TF karesinde ölçüldü).
//
//  ÖLÇÜLDÜ (2026-10-08, ImageRenderer, macOS SwiftUI): `.textCase(.uppercase)`
//  `Text(verbatim:)`, `Text(AttributedString)` ve `Text + Text` üçünde de
//  x'i büyütür — SwiftUI parça başına kasa tanımaz. İçteki `.textCase(nil)`
//  dıştaki rolün ya da kabın kasasını YENER (Text üstünde de, Group içinde
//  de). Tek çıkış: metni ÖNCEDEN uygulama diliyle büyütüp o metinde kasayı
//  kapatmak — `.appBuyukHarf(nil)` (BuyukHarf.swift: tek kasa yardımcısı).
//
//  ROL DEĞİŞMEZ: punto, aralık, ağırlık, aile `rdlYazi(rol)`dan gelir;
//  `RDLCarpanliMetin` yalnız büyütmeyi üstlenir. Büyütme `.textCase` ile
//  AYNIDIR (uygulama dilinin yereli, `buyukHarf(.dil)`: TR i → İ) — çarpan
//  taşımayan metinde çıktı bayt bayt aynı; tek fark `sayı + X` → `sayı + x`.
//
//  ⚠ YALNIZ kasası büyük yerde kullanılır: kasasız rolde (`.satirMetni`,
//    `.ad`, `.mantra` …) metni büyütürdü. Nöbet: `carpan_kasa_guard`.
//  ⚠ Bağımsız dosya (Foundation + SwiftUI + `BuyukHarf.swift`): nöbet probu
//    `swiftc` ile tek başına derler.
//

import Foundation
import SwiftUI

enum RDLKasa {
    /// Büyütülmüş metinde çarpan parçası: rakamla başlayıp rakamla biten
    /// sayı (ayraçlı) + `X`, ardından harf ya da rakam YOK (`0X1F` değil,
    /// `MAX` değil). Yakalanan `X` küçültülür.
    static let carpanParcasi = try! NSRegularExpression(
        pattern: #"(?<![\p{L}\p{N}])\d(?:[\d.,]*\d)?X(?![\p{L}\p{N}])"#)

    /// Uygulama diliyle büyütür (`.textCase(.uppercase)` + uygulama yereli
    /// ile aynı) ve çarpan parçalarının x'ini küçük bırakır:
    /// EN `combo 12.5x` → `COMBO 12.5x` · TR `kombo 1,0x` → `KOMBO 1,0x`.
    static func buyut(_ s: String) -> String {
        let b = NSMutableString(string: s.buyukHarf(.dil))
        // Parçanın SON karakteri X'tir; yalnız o küçülür (sondan başa, aralık kaymaz).
        for e in carpanParcasi.matches(in: b as String, range: NSRange(location: 0, length: b.length)).reversed() {
            b.replaceCharacters(in: NSRange(location: NSMaxRange(e.range) - 1, length: 1), with: "x")
        }
        return b as String
    }
}

/// Kaldıraç/çarpan taşıyan metin, KASASI BÜYÜK bir rolün ya da kabın
/// içinde: büyük harfi kendisi yapar, `sayı + x` küçük kalır; ortamın kasası
/// bu metne işlemez. Rol modifier'ı (`.rdlYazi(.etiket)` …) aynen dışarıda
/// kalır — punto/aralık/ağırlık rolden gelir.
struct RDLCarpanliMetin: View {
    let metin: String
    init(_ metin: String) { self.metin = metin }
    var body: some View {
        Text(verbatim: RDLKasa.buyut(metin)).appBuyukHarf(nil)
    }
}

/// Sunucu/katalog ADI taşıyan metin, KASASI BÜYÜK bir rolün içinde (iOS Blok
/// 328 · KARAR 110 (e) eki): `.textCase(.uppercase)` metne erişmez, kelime
/// düzeyi olamaz → TR'de «FİRE MASTER» · «BİTCOİN» · «PRİMAL VIP». Metin
/// rolden ÖNCE `buyukHarf(.dil)` ile büyür (İngilizce kalan söz yerelsiz,
/// Türkçe söz Türkçe kuralla: «FIRE MASTER» · «KİLİTLİ · BITCOIN»), rolün
/// kasası bu metinde kapanır. Rol modifier'ı aynen dışarıda kalır.
/// Nöbet: `ingilizce_soz_323_guard` T1/T2.
struct RDLBuyukMetin: View {
    let metin: String
    init(_ metin: String) { self.metin = metin }
    var body: some View {
        Text(verbatim: metin.buyukHarf(.dil)).appBuyukHarf(nil)
    }
}
