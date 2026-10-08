//
//  KanonikYuzde.swift
//  CryptoHighway · iOS 4. dalga (K6 sonrası TR düzeltme dilimi, 2026-10-08)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Kaynakta EN KANONİK yazımla duran oran dizesini ("98.9%", "0.00009%",
//  "<0.00001%") oyuncunun diline çevirir: TR `%98,9` · `%0,00009` ·
//  `<%0,00001` (KARAR 52 i, CLDR tr'de `%` önde, ondalık virgül).
//
//  ═══ NEDEN AYRI ════════════════════════════════════════════════════════════
//  Paywall drop tablosu ve Streak Hub kademe oranları `drop_merdiveni_aynasi_
//  guard`ın sunucuyla HANE HANE karşılaştırdığı kaynak dizelerdir; onları
//  `SKSayi`ya geçirmek oranı yuvarlar ya da nöbeti kör eder. Kaynak aynen
//  kalır, yalnız GÖSTERİM dile göre çevrilir — sayı değişmez, yuvarlanmaz.
//

import Foundation

enum KanonikYuzde {
    /// EN kanonik oran dizesi → seçili dilin yazımı. Yuvarlama yok.
    static func yerel(_ en: String, dil: SKParaDili = AppLocale.paraDili) -> String {
        guard dil == .tr, en.hasSuffix("%") else { return en }
        var govde = String(en.dropLast())
        var onEk = ""
        if govde.hasPrefix("<") { onEk = "<"; govde.removeFirst() }
        if govde == "1M" { return onEk + "%1 Mn" }   // KARAR 52 (f) TR kısa harf
        return onEk + "%" + govde.replacingOccurrences(of: ".", with: ",")
    }
}
