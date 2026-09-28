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
//  ═══ NEDEN AYRI TABLO ═════════════════════════════════════════════════════
//  Çizim (`SKKlavyeSanati`) sayı TAŞIMAZ; her sayı burada, adıyla ve
//  prototipteki karşılığıyla durur. Renkler kademe tablosundan
//  (`SKKlavyeMalzemesi`) okunur; buradaki iki renk (dikiş, aşınma çizgisi)
//  prototipin kendi literal'idir.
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

    // ── Filtreler (`<filter>` stdDeviation) ───────────────────────────────
    /// `glow` — parlama/köz katmanı.
    static let parlamaBulanik: Double = 9
    /// `soft` — kazıma ve çatlak parıltısı.
    static let yumusakBulanik: Double = 2.4

    // ── Ancient aşınma (`<pattern id="wear">`) ───────────────────────────
    static let asinmaAdimi: Double = 18
    static let asinmaAcisi: Double = 28
    static let asinmaKalinlik: Double = 0.6
    static let asinmaOpaklik: Double = 0.05
    static let asinma = "FFFFFF"

    // ── Kazıma (Legendary · Ancient Legendary) ────────────────────────────
    /// Genesis bloğunun alanları — metal kasaya kazınmış kod satırları.
    /// Oyuncuya okunan METİN değil, malzemenin deseni (dil katmanına girmez).
    static let kazima = [
        "nVersion=1  hashPrevBlock=00000000  nTime=1231006505  nBits=0x1d00ffff  nNonce=2083236893",
        "hashMerkleRoot=4a5e1e4baab89f3a32518a88c31bc87f618f76673e2cc77ab2127b7afdeda33b  reward=50",
    ]
    static let kazimaPunto: Double = 11
    static let kazimaAralikEm: Double = 0.06
    /// İlk satırın taban çizgisi: `KEYS_BOTTOM + PAD + 14`, sonra `+ i·16`.
    static let kazimaIlkSatir: Double = 14
    static let kazimaSatirAraligi: Double = 16
    /// `.engrave-glow` opaklığı; Ancient Legendary'de 1.
    static let kazimaParilti: Double = 0.7
    static let kazimaPariltiAL: Double = 1

    // ── Çatlak (Primal · PAL) ─────────────────────────────────────────────
    /// `CRACKS` — SVG `d` dizeleri birebir (yalnız `M`/`L`).
    static let catlaklar = [
        "M118 348 L150 300 L138 262 L184 210 L174 168 L212 128",
        "M702 22 L690 72 L732 112 L716 162 L760 214 L748 250",
        "M428 364 L452 322 L438 292 L480 262 L472 232",
    ]
    /// Dış parıltı: kademe parlama rengi, `strokeWidth 7`, `soft` bulanık.
    static let catlakPariltiKalinlik: Double = 7
    /// Çekirdek çizgi: `#ffd27a`, `strokeWidth 2`. Aynı prototip literal'i
    /// kanonda flaş katmanının dolgusu — renk token'dan (`kanon_hex_guard`).
    static var catlakCekirdek: String { SKKlavyeMalzemesi.flas.katman }
    static let catlakCekirdekKalinlik: Double = 2

    // ── PAL dikişleri (`.seams`) ──────────────────────────────────────────
    static let dikis = "FF6A1F"
    /// `x = PAD − 2`, genişlik `COLS·U + 4`, `rx 10`.
    static let dikisTasma: Double = 2
    static let dikisKose: Double = 10

    // ── Nefes eğrileri (`app.css` keyframes; her aralıkta `ease-in-out`) ───
    static let kalpAtisiMs = 1_150
    static let kalpAtisi: [SKKareNoktasi] = [
        .init(0, 0.35), .init(0.12, 1), .init(0.24, 0.5), .init(0.36, 0.95), .init(0.60, 0.4), .init(1, 0.35),
    ]
    static let korTitremesiMs = 1_600
    static let korTitremesi: [SKKareNoktasi] = [
        .init(0, 0.75), .init(0.30, 1), .init(0.55, 0.6), .init(0.80, 0.95), .init(1, 0.75),
    ]

    // ── PAL köz sızıntısı (`KeyboardArt.tsx` `useEffect`) ─────────────────
    /// `setInterval(…, 380)` · `emit('ember', …, 1, 0.6)`.
    static let korSizintisiMs = 380
    static let korSizintisiGucu: Double = 0.6
    /// `r.width < 120` ise sızmaz (küçük önizleme).
    static let korSizintisiEnDar: Double = 120
}

/// Keyframe noktası: `oran` 0…1 (yüzde/100), `deger` opaklık.
struct SKKareNoktasi: Equatable, Sendable {
    let oran: Double
    let deger: Double
    init(_ oran: Double, _ deger: Double) { self.oran = oran; self.deger = deger }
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
