//
//  SureBirimi.swift
//  CryptoHighway · iOS 4. dalga (K6 sonrası TR düzeltme dilimi, 2026-10-08)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Sayı + süre birimi, seçili dilde: EN `4h · 3d · 5m · 12s` · TR `4 sa ·
//  3 gün · 5 dk · 12 sn` (KARAR 58 d: TR süre birimi sa · sn · dk · gün; tek
//  harf "s" ve gün için "g" TR'de yok). `SKGecenSure.kisa` geçen süreyi tek
//  metne çevirir; bu dosya sayısı zaten hesaplanmış yerler içindir (Sefer yolu
//  "4h", Omegatsu "3d", lazer tavanı "8h"…).
//
//  Nöbet: `tools/i18n/tr_k6_etiket_guard.py` Y4.
//

import Foundation

enum SureBirimi {
    static func saat(_ n: CustomStringConvertible, dil: SKParaDili = AppLocale.paraDili) -> String {
        dil == .tr ? "\(n) sa" : "\(n)h"
    }

    static func gun(_ n: CustomStringConvertible, dil: SKParaDili = AppLocale.paraDili) -> String {
        dil == .tr ? "\(n) gün" : "\(n)d"
    }

    static func dakika(_ n: CustomStringConvertible, dil: SKParaDili = AppLocale.paraDili) -> String {
        dil == .tr ? "\(n) dk" : "\(n)m"
    }

    static func saniye(_ n: CustomStringConvertible, dil: SKParaDili = AppLocale.paraDili) -> String {
        dil == .tr ? "\(n) sn" : "\(n)s"
    }
}
