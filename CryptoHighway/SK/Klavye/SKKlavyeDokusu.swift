//
//  SKKlavyeDokusu.swift
//  CryptoHighway · Satoshi's Keyboard (M2 · I3-i)
//
//  KADEMENİN DOKUSU — renk DIŞINDA kalan malzeme: aşınma, kazıma, çatlak,
//  dikiş ve onların nefes eğrileri.
//  ======================================================================
//
//  ═══ KAYNAK (kilitli prototip, birebir) ═══════════════════════════════════
//    · `components/keyboard/KeyboardArt.tsx` — `ENGRAVED` (genesis bloğu
//      alanları), `CRACKS` (üç yol), `wear` deseni (Ancient), `seams` (PAL),
//      `soft` filtresi (stdDeviation 2,4), köz sızıntısı (PAL 380 ms · 0,6).
//    · `styles/keyboard.css` — `.engrave` (11 px · 0,06 em), `.engrave-glow`
//      (0,7; Ancient Legendary 1), `.cracks` → `heartbeat 1.15s ease-in-out`,
//      `.seams` → `ember-flicker 1.6s ease-in-out`.
//    · `styles/app.css` — `@keyframes heartbeat` · `@keyframes ember-flicker`.
//
//  ═══ NEDEN İKİ DOSYA ══════════════════════════════════════════════════════
//  SAYILAR çekirdekte (`SKKlavyeDokuVerisi`, SwiftUI'sız → `sk_cekirdek_guard`
//  prototiple alan alan eşler; hex'ler kanon). BURADA yalnız kademe kuralları
//  ve eğri/yol fonksiyonları (SwiftUI/CoreGraphics ister) + iki yerleşim
//  sayısı (kazıma satır konumu, sızıntı görünürlük eşiği).
//

import Foundation

enum SKKlavyeDokusu {

    // ── Hangi kademe neyi taşır (`KeyboardArt.tsx`) ─────────────────────────
    /// `engraved = legend || tier === 'legendary' || tier === 'ancient-legendary'`
    static func kazimali(_ k: SKKlavyeKademesi) -> Bool { k == .legendary || k == .ancientLegendary }
    /// `cracked = !legend && (tier === 'primal' || tier === 'pal')`
    static func catlakli(_ k: SKKlavyeKademesi) -> Bool { k == .primal || k == .pal }
    /// `tier === 'pal' && !legend` → `.seams`
    static func dikisli(_ k: SKKlavyeKademesi) -> Bool { k == .pal }
    /// `tier === 'ancient'` → `wear` deseni
    static func asinmali(_ k: SKKlavyeKademesi) -> Bool { k == .ancient }
    /// Nefes alan (sürekli canlı) malzeme: çatlak ya da dikiş.
    static func canli(_ k: SKKlavyeKademesi) -> Bool { catlakli(k) || dikisli(k) }
    /// `.kb.awake:is(.tier-standard, .tier-paragon)` — uyanış YALNIZ bu ikisini boyar.
    static func uyanir(_ k: SKKlavyeKademesi) -> Bool { k == .standard || k == .paragon }

    // ── Sayılar çekirdekten (`SKKlavyeDokuVerisi`, `sk_cekirdek_guard` `malzeme.doku`) ──
    typealias V = SKKlavyeDokuVerisi
    static let parlamaBulanik = V.parlamaBulanik
    static let yumusakBulanik = V.yumusakBulanik
    static let asinmaAdimi = V.asinmaAdimi, asinmaAcisi = V.asinmaAcisi
    static let asinmaKalinlik = V.asinmaKalinlik, asinmaOpaklik = V.asinmaOpaklik
    static let asinma = V.asinma
    static let kazima = V.kazima
    static let kazimaPunto = V.kazimaPunto, kazimaAralikEm = V.kazimaAralikEm
    /// İlk satırın taban çizgisi: `KEYS_BOTTOM + PAD + 14`, sonra `+ i·16`
    /// (`KeyboardArt.tsx` yerleşimi — düzen sayısı, malzeme değil).
    static let kazimaIlkSatir: Double = 14
    static let kazimaSatirAraligi: Double = 16
    static let kazimaParilti = V.kazimaParilti, kazimaPariltiAL = V.kazimaPariltiAL
    static let catlaklar = V.catlaklar
    static let catlakPariltiKalinlik = V.catlakPariltiKalinlik
    static let catlakCekirdek = V.catlakCekirdek, catlakCekirdekKalinlik = V.catlakCekirdekKalinlik
    static let dikis = V.dikis, dikisTasma = V.dikisTasma, dikisKose = V.dikisKose
    static let kalpAtisiMs = V.kalpAtisiMs, kalpAtisi = V.kalpAtisi
    static let korTitremesiMs = V.korTitremesiMs, korTitremesi = V.korTitremesi
    static let korSizintisiMs = V.korSizintisiMs, korSizintisiGucu = V.korSizintisiGucu
    /// `r.width < 120` ise sızmaz (küçük önizleme; görünürlük kapısı, malzeme değil).
    static let korSizintisiEnDar: Double = 120
}

extension SKKlavyeDokusu {
    /// CSS `@keyframes` değeri: `t` saniye, `periyotMs` döngü; her aralıkta
    /// `ease-in-out` = cubic-bezier(0.42, 0, 0.58, 1) (CSS'te zamanlama
    /// fonksiyonu keyframe ARALIĞINA uygulanır).
    static func kareDegeri(_ kareler: [SKKareNoktasi], periyotMs: Int, t: Double) -> Double {
        let p = Double(periyotMs) / 1000
        let x = (t.truncatingRemainder(dividingBy: p) + p).truncatingRemainder(dividingBy: p) / p
        for i in 1..<kareler.count where x <= kareler[i].oran {
            let a = kareler[i - 1], b = kareler[i]
            let u = (x - a.oran) / max(1e-9, b.oran - a.oran)
            return a.deger + (b.deger - a.deger) * SKKlavyeRenk.bezier(u, 0.42, 0, 0.58, 1)
        }
        return kareler.last?.deger ?? 1
    }

    /// Nefes kapalıyken (azaltılmış hareket · düşük güç · ambient kapalı)
    /// katmanın DURAN değeri: eğrinin zaman ortalaması. Rastgele bir kareye
    /// donmaz; her açılışta aynıdır.
    static func dinlenme(_ kareler: [SKKareNoktasi]) -> Double {
        let n = 400
        var toplam = 0.0
        for i in 0..<n { toplam += kareDegeri(kareler, periyotMs: 1_000, t: (Double(i) + 0.5) / Double(n)) }
        return toplam / Double(n)
    }

    static let kalpAtisiDinlenme = dinlenme(kalpAtisi)
    static let korTitremesiDinlenme = dinlenme(korTitremesi)

    /// `M x y L x y …` → nokta dizisi (viewBox). Yalnız mutlak `M`/`L`.
    static func noktalar(_ d: String) -> [CGPoint] {
        let s = d.split(whereSeparator: { $0 == " " || $0 == "M" || $0 == "L" }).compactMap { Double($0) }
        return stride(from: 0, to: s.count - 1, by: 2).map { CGPoint(x: s[$0], y: s[$0 + 1]) }
    }
}
