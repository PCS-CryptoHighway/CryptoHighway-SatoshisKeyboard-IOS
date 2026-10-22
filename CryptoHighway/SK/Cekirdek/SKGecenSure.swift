//
//  SKGecenSure.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · geçen süre (dil-rol, 2026-10-07)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  "Ne kadar önce" metninin TEK biçimleyicisi. Önceden dört kopya vardı ve
//  hepsi İngilizce birim basıyordu: `SKPiyasaBicim.once` (Manipulation ·
//  Launch), `SKZamanYazisi.once` (canlı akış · LFK), `SKMergeFallBicim.once`
//  ve üst şeridin "SYNCED just now / 5m ago"su (`TopNavigatorBar`).
//  TR oyuncu "EŞİTLENDİ JUST NOW" okuyordu (orkestra 10-07, SK-m1c karesi).
//
//  ═══ KURAL ════════════════════════════════════════════════════════════════
//  Prototip `fmtAgo` kademeleri (`sk-prototype/src/core/format.ts` · web
//  `fmtAgoT` · RN `yasYazisi`): < 1 dk saniye · < 1 sa dakika · sonra saat +
//  iki haneli dakika, saat SINIRSIZ — gün kademesi yok. Birim dili seçili
//  dilden (KARAR 58 d: TR süre birimi sn · dk · sa; tek harf "s" TR'de yok):
//  EN `12s · 5m · 2h 05m · 31h 05m` · TR `12 sn · 5 dk · 2 sa 05 dk · 31 sa 05 dk`.
//  Blok 383 (KARAR 97, denetim onay 80 §D): eski dördüncü kademe «1 gün»
//  24:00–47:59 arasını tek söze katlıyor, yaşın 23 sa 59 dk'sını gizliyordu.
//  Nöbet: `dil_rol_guard` Z1 · `yas_parite_383_guard` (üç platform sınır tablosu).
//

import Foundation

enum SKGecenSure {
    /// Geçen saniyeden kısa metin (negatif → 0).
    static func kisa(_ sn: TimeInterval, dil: SKParaDili) -> String {
        let s = max(0, Int(sn.isFinite ? sn : 0))
        let tr = dil == .tr
        if s < 60 { return tr ? "\(s) sn" : "\(s)s" }
        let dk = s / 60
        if dk < 60 { return tr ? "\(dk) dk" : "\(dk)m" }
        let kalan = String(format: "%02d", dk % 60)
        return tr ? "\(dk / 60) sa \(kalan) dk" : "\(dk / 60)h \(kalan)m"
    }
}
