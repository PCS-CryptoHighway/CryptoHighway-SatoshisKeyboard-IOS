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
//  Prototip `fmtAgo` kademeleri: < 1 dk saniye · < 1 sa dakika · < 1 gün
//  saat + iki haneli dakika · sonra gün. Birim dili seçili dilden (KARAR 58 d:
//  TR süre birimi sn · dk · sa · gün; tek harf "s" TR'de yok): EN `12s · 5m ·
//  2h 05m · 3d` · TR `12 sn · 5 dk · 2 sa 05 dk · 3 gün`. Nöbet: `dil_rol_guard` Z1.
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
        let sa = dk / 60
        if sa < 24 {
            let kalan = String(format: "%02d", dk % 60)
            return tr ? "\(sa) sa \(kalan) dk" : "\(sa)h \(kalan)m"
        }
        return tr ? "\(sa / 24) gün" : "\(sa / 24)d"
    }
}
