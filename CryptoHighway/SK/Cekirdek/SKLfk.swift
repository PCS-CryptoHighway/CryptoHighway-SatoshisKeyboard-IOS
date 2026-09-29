//
//  SKLfk.swift
//  CryptoHighway · SK çekirdeği (M4 · I5-0)
//
//  LFK — LASER (refleks) + LSA (odak seansı) + LFK eşyaları
//  ========================================================
//
//  Tek çekirdek, iki ekran, bir sayfa (M4-MIMARI-NOTU §2.1): LASER'da hedefler
//  klavye tuşlarında yanar ve sönmeden basılmalıdır; art arda vuruş kombo
//  penceresini açık tutar ve uzatır. LSA tek coine kilitli, süreli bir odak
//  seansıdır. Kombo ne kadar iyiyse düşme şansı o kadar yüksek: gold ve LFK
//  eşyaları düşer. Eşya güçleri yalnız LFK içinde çalışır.
//
//  Kaynak: `sk-prototype/src/sim/lfa.ts` (REFLEX 15-29 · FOCUS 31-36 ·
//  eşya/affix/reforge/+ 78-187 · drop 189-210 · not 217-257) — sayılar
//  AYNEN (KARAR 10: ayar kolaylaştırmak için değişmez). Sunucu eşi
//  `Server/src/features/sk-arena/lfa.rules.ts`.
//
//  ⚠ ÖNİZLEME (M4 §4.6): kesin puan/not/gold sunucudan gelir; bu dosya
//    ekranın aynı sayıyı önceden göstermesi içindir. Fark = `sk_cekirdek_guard`
//    Y2 eşlik ihlali.
//  ⚠ BOARD YOK (`lfaBoard`): prototipin 1.200 sahte oyuncusu taşınmaz; günlük
//    tablo sunucudaki gerçek koşulardan okunur (KARAR "kurgusal oyuncu yok").
//  ⚠ METİN YOK: eşya adları, güç açıklamaları `SKLfk.strings` tablosunda
//    (`SKLfkMetin`); burada yalnız kimlikler ve sayılar.
//
import Foundation

/// Prototipin `Math.round`u: yarım YUKARI (negatifte de +∞ yönüne).
@inline(__always) private func jsYuvarla(_ x: Double) -> Double { (x + 0.5).rounded(.down) }

public enum SKLfkMod: String, Sendable {
    case reflex
    case focus
    case both
}

/// LASER sabitleri (prototipte `REFLEX`).
public enum SKLaserSabitleri {
    public static let kosuMs: Double = 45_000
    public static let omurBaslangicMs: Double = 1_500
    public static let omurBitisMs: Double = 700
    public static let aralikMs: Double = 150
    public static let pencereBaslangicMs: Double = 1_700
    public static let pencereAdimMs: Double = 40
    public static let pencereTavaniMs: Double = 2_800
    /// Vurulmadan sönen hedef kombo penceresinden bu kadar yer.
    public static let iskaCezasiMs: Double = 450
    public static let komboTavani: Double = 40
    /// Zar her onuncu komboda, koşu başına en çok dört kez atılır.
    public static let dusmeAraligi: Int = 10
    public static let enCokZar: Int = 4
}

/// LSA sabitleri (prototipte `FOCUS`).
public enum SKLsaSabitleri {
    public static let stake: Double = 1_000
    public static let surelerMs: [Int] = [60_000, 180_000, 300_000]
    public static let kazancPuani: Double = 250
    public static let pnlYuzdeBasinaPuan: Double = 1_000
}

public enum SKLfkNadirlik: String, CaseIterable, Sendable {
    case common, rare, epic, relic

    /// Nadirlik gücü — pasif değerin çarpanı.
    public var guc: Double {
        switch self {
        case .common: return 1
        case .rare:   return 1.25
        case .epic:   return 1.5
        case .relic:  return 2
        }
    }
}

public enum SKLfkBirim: String, Sendable {
    case yuzde = "%"
    case ms
}

public struct SKLfkAralik: Equatable, Sendable {
    public let birim: SKLfkBirim
    public let min: Double
    public let max: Double
}

/// Beş taban eşya (prototipte `LFA_BASES`; ad ve açıklama `SKLfk.strings`).
public enum SKLfkTaban: String, CaseIterable, Sendable {
    case lens, diode, sigil, heatsink, scope

    public var mod: SKLfkMod {
        switch self {
        case .lens, .diode, .heatsink: return .reflex
        case .sigil: return .both
        case .scope: return .focus
        }
    }

    public var pasif: SKLfkAralik {
        switch self {
        case .lens:     return SKLfkAralik(birim: .yuzde, min: 4, max: 8)
        case .diode:    return SKLfkAralik(birim: .ms, min: 60, max: 120)
        case .sigil:    return SKLfkAralik(birim: .yuzde, min: 5, max: 10)
        case .heatsink: return SKLfkAralik(birim: .yuzde, min: 5, max: 10)
        case .scope:    return SKLfkAralik(birim: .yuzde, min: 0.5, max: 1)
        }
    }

    /// Etkin gücün kimliği ve süresi (0 = süresiz, tek kullanımlık).
    public var aktif: (id: String, sureMs: Int) {
        switch self {
        case .lens:     return ("slow-glow", 6_000)
        case .diode:    return ("overcharge", 0)
        case .sigil:    return ("lucky-strike", 0)
        case .heatsink: return ("cool-head", 0)
        case .scope:    return ("lock-on", 30_000)
        }
    }
}

/// İkincil güç (prototipte `LFA_AFFIXES`; sıra = `AFFIX_IDS`, reforge zarı buna bağlı).
public enum SKLfkEk: String, CaseIterable, Sendable {
    case gold, points, drop, window

    public var aralik: SKLfkAralik {
        switch self {
        case .gold:   return SKLfkAralik(birim: .yuzde, min: 5, max: 15)
        case .points: return SKLfkAralik(birim: .yuzde, min: 3, max: 8)
        case .drop:   return SKLfkAralik(birim: .yuzde, min: 3, max: 8)
        case .window: return SKLfkAralik(birim: .ms, min: 30, max: 80)
        }
    }
}

public struct SKLfkEsya: Equatable, Sendable {
    public let taban: SKLfkTaban
    public let nadirlik: SKLfkNadirlik
    public let arti: Int
    public let zar: Double
    public let ek: SKLfkEk
    public let ekZar: Double
    public init(taban: SKLfkTaban, nadirlik: SKLfkNadirlik, arti: Int, zar: Double, ek: SKLfkEk, ekZar: Double) {
        self.taban = taban; self.nadirlik = nadirlik; self.arti = arti
        self.zar = zar; self.ek = ek; self.ekZar = ekZar
    }
}

/// Donanımın toplam etkisi (prototipte `LfaEffects`).
public struct SKLfkEtkiler: Equatable, Sendable {
    public var omurYuzde: Double = 0
    public var pencereMs: Double = 0
    public var dusmeYuzde: Double = 0
    public var erimeYuzde: Double = 0
    public var puanYuzde: Double = 0
    public var goldYuzde: Double = 0
    public var kayipKorumaYuzde: Double = 0
}

public enum SKLfkDusus: Equatable, Sendable {
    case yok(sans: Double)
    case gold(gold: Int, sans: Double)
    case esya(sans: Double, taban: SKLfkTaban, nadirlik: SKLfkNadirlik, zar: Double, ek: SKLfkEk, ekZar: Double)
}

/// Zorlanmış düşüş: ilk LFK düşüşü (eşya garantisi) ya da sunum emaneti.
public enum SKLfkZorlama: String, Sendable {
    case item, relic
}

public enum SKLfkNot: String, CaseIterable, Sendable {
    case S, A, B, C

    public var gold: Double {
        switch self {
        case .S: return 20
        case .A: return 10
        case .B: return 5
        case .C: return 2
        }
    }
}

public struct SKLsaKapanisi: Equatable, Sendable {
    public let kazanc: Bool
    public let kirildi: Bool
    public let komboSonra: Int
    public let puan: Int
}

public enum SKLfk {

    /// Bir eşyanın çıkabileceği en yüksek `+`.
    public static let artiTavani: Int = 10

    /// Hedef olabilen tuşlar: harf tuşları, QWERTY sırasıyla.
    public static let hedefKodlari: [String] = "QWERTYUIOPASDFGHJKLZXCVBNM".map { "Key\($0)" }

    // ── LASER ────────────────────────────────────────────────────────────

    /// `indeks`. hedefin tuşu; yanık bir tuşu yeniden yakmaz.
    public static func hedefKodu(tohum: UInt32, indeks: Int, kacin: [String]) -> String {
        for i in 0..<8 {
            let u = SKHash.birim(tohum, indeks &* 13 &+ i)
            let kod = hedefKodlari[Int((u * Double(hedefKodlari.count)).rounded(.down))]
            if !kacin.contains(kod) { return kod }
        }
        return hedefKodlari.first { !kacin.contains($0) } ?? hedefKodlari[0]
    }

    /// Koşu ilerledikçe hedefler daha kısa yanar.
    public static func hedefOmruMs(gecenMs: Double, bonusYuzde: Double = 0) -> Double {
        let t = min(1, max(0, gecenMs / SKLaserSabitleri.kosuMs))
        return (SKLaserSabitleri.omurBaslangicMs
                + (SKLaserSabitleri.omurBitisMs - SKLaserSabitleri.omurBaslangicMs) * t)
            * (1 + bonusYuzde / 100)
    }

    /// Önce bir hedef, sonra iki, sonra üç.
    public static func enCokHedef(gecenMs: Double) -> Int {
        let k = SKLaserSabitleri.kosuMs
        return gecenMs < k / 3 ? 1 : gecenMs < (2 * k) / 3 ? 2 : 3
    }

    public static func komboCarpani(_ kombo: Double) -> Double {
        1 + min(max(0, kombo), SKLaserSabitleri.komboTavani) * 0.1
    }

    /// Art arda her vuruş pencereyi biraz uzatır.
    public static func komboPenceresiMs(_ kombo: Double, bonusMs: Double = 0) -> Double {
        min(SKLaserSabitleri.pencereTavaniMs,
            SKLaserSabitleri.pencereBaslangicMs + max(0, kombo) * SKLaserSabitleri.pencereAdimMs) + bonusMs
    }

    /// Hedef yandığı an vurulursa son anda vurulandan yarısı kadar fazla eder.
    public static func vurusPuani(kombo: Double, tepkiMs: Double, omurMs: Double, bonusYuzde: Double = 0) -> Int {
        let hiz = 1 + 0.5 * max(0, 1 - tepkiMs / omurMs)
        return Int(jsYuvarla(100 * komboCarpani(kombo) * hiz * (1 + bonusYuzde / 100)))
    }

    public static func dusmeSansi(kombo: Double, bonusYuzde: Double = 0) -> Double {
        min(0.75, (0.1 + 0.01 * min(max(0, kombo), 50)) * (1 + bonusYuzde / 100))
    }

    private static let dusukAgirliklar: [Double] = [7_000, 2_200, 700, 100]
    private static let yuksekAgirliklar: [Double] = [4_000, 3_300, 2_000, 700]

    /// 10.000 üzerinden: iyi kombo oranları nadir eşyaya kaydırır.
    public static func nadirlikAgirliklari(kombo: Double) -> [Int] {
        let t = min(1, max(0, kombo / SKLaserSabitleri.komboTavani))
        return zip(dusukAgirliklar, yuksekAgirliklar).map { w, h in Int(jsYuvarla(w + (h - w) * t)) }
    }

    public static func nadirlikSec(kombo: Double, u: Double) -> SKLfkNadirlik {
        let agirliklar = nadirlikAgirliklari(kombo: kombo)
        var x = u * Double(agirliklar.reduce(0, +))
        for (i, w) in agirliklar.enumerated() {
            x -= Double(w)
            if x < 0 { return SKLfkNadirlik.allCases[i] }
        }
        return .common
    }

    // ── EŞYALAR ──────────────────────────────────────────────────────────

    private static func duzelt(_ v: Double, _ birim: SKLfkBirim) -> Double {
        birim == .ms ? jsYuvarla(v) : jsYuvarla(v * 100) / 100
    }

    /// Her `+` iki güce de %4 ekler.
    public static func pasifDeger(_ e: SKLfkEsya) -> Double {
        let p = e.taban.pasif
        return duzelt((p.min + (p.max - p.min) * e.zar) * e.nadirlik.guc * (1 + 0.04 * Double(e.arti)), p.birim)
    }

    public static func ekDegeri(ek: SKLfkEk, ekZar: Double, arti: Int) -> Double {
        let a = ek.aralik
        return duzelt((a.min + (a.max - a.min) * ekZar) * (1 + 0.04 * Double(arti)), a.birim)
    }

    private static let artiSansiBps: [Int] = [9_000, 8_500, 8_000, 7_000, 6_000, 5_000, 4_200, 3_500, 2_800, 2_200]

    public static func artiSansiBps(_ arti: Int) -> Int {
        arti >= artiTavani ? 0 : artiSansiBps[max(0, arti)]
    }

    public static func artiBedeliGold(_ arti: Int) -> Int {
        Int(jsYuvarla(15 * pow(1.5, Double(arti))))
    }

    public static func yenidenDovmeBedeliGold(_ nadirlik: SKLfkNadirlik) -> Int {
        Int(jsYuvarla(25 * nadirlik.guc))
    }

    /// Reforge: iki zar ikincil gücü ve aralıktaki yerini seçer.
    public static func ekYenidenDov(ekBps: Int, zarBps: Int) -> (ek: SKLfkEk, ekZar: Double) {
        let i = Int(((Double(ekBps) / 10_000) * Double(SKLfkEk.allCases.count)).rounded(.down))
        return (SKLfkEk.allCases[i], Double(zarBps) / 9_999)
    }

    public static func donanimEtkileri(_ esyalar: [SKLfkEsya]) -> SKLfkEtkiler {
        var e = SKLfkEtkiler()
        for it in esyalar {
            let v = pasifDeger(it)
            switch it.taban {
            case .lens:     e.omurYuzde += v
            case .diode:    e.pencereMs += v
            case .sigil:    e.dusmeYuzde += v
            case .heatsink: e.erimeYuzde += v
            case .scope:    e.kayipKorumaYuzde = max(e.kayipKorumaYuzde, v)
            }
            let a = ekDegeri(ek: it.ek, ekZar: it.ekZar, arti: it.arti)
            switch it.ek {
            case .gold:   e.goldYuzde += a
            case .points: e.puanYuzde += a
            case .drop:   e.dusmeYuzde += a
            case .window: e.pencereMs += a
            }
        }
        e.erimeYuzde = min(60, e.erimeYuzde)
        return e
    }

    // ── DÜŞÜŞ ────────────────────────────────────────────────────────────

    /// Aynı koşu, zar ve kombo her zaman aynı düşüşü verir.
    public static func dususAt(tohum: String, kosuId: String, indeks: Int, kombo: Double,
                               bonusYuzde: Double, zorla: SKLfkZorlama? = nil) -> SKLfkDusus {
        let s = SKHash.tohum("\(tohum):lfa-drop:\(kosuId):\(indeks)")
        let u = { (i: Int) in SKHash.birim(s, i) }
        let sans = dusmeSansi(kombo: kombo, bonusYuzde: bonusYuzde)
        if zorla == nil && u(1) >= sans { return .yok(sans: sans) }
        if zorla == nil && u(2) < 0.45 {
            let g = jsYuvarla(3 + 9 * min(1, kombo / SKLaserSabitleri.komboTavani) + u(3) * 3)
            return .gold(gold: Int(g), sans: sans)
        }
        let tabanlar = SKLfkTaban.allCases
        let ekler = SKLfkEk.allCases
        return .esya(
            sans: zorla != nil ? 1 : sans,
            taban: tabanlar[Int((u(4) * Double(tabanlar.count)).rounded(.down))],
            nadirlik: zorla == .relic ? .relic : nadirlikSec(kombo: kombo, u: u(5)),
            zar: u(6),
            ek: ekler[Int((u(7) * Double(ekler.count)).rounded(.down))],
            ekZar: u(8))
    }

    /// n'lik odak kombosu, 5n'lik refleks kombosu gibi zar atar.
    public static func odakDusmeKombosu(_ odakKombo: Int) -> Int { odakKombo * 5 }

    // ── NOT · LSA ────────────────────────────────────────────────────────

    public static func not(kalite: Double) -> SKLfkNot {
        kalite >= 0.85 ? .S : kalite >= 0.7 ? .A : kalite >= 0.5 ? .B : .C
    }

    /// Kombo kalitesi: en iyi kombonun yarısı, isabetin onda üçü, hızın beşte biri.
    public static func laserKalitesi(enIyiKombo: Double, isabet: Double, iska: Double,
                                     yanlis: Double, ortTepkiOrani: Double) -> Double {
        let deneme = isabet + iska + yanlis
        let dogruluk = deneme > 0 ? isabet / deneme : 0
        let hiz = isabet > 0 ? max(0, min(1, 1 - ortTepkiOrani)) : 0
        return 0.5 * min(1, enIyiKombo / SKLaserSabitleri.komboTavani) + 0.3 * dogruluk + 0.2 * hiz
    }

    public static func lsaKalitesi(enIyiKombo: Double, kazanc: Double, islem: Double, pnlYuzde: Double) -> Double {
        let oran = islem > 0 ? kazanc / islem : 0
        return 0.5 * min(1, enIyiKombo / 6) + 0.3 * oran + 0.2 * max(0, min(1, pnlYuzde / 2))
    }

    public static func kosuGold(not: SKLfkNot, goldYuzde: Double) -> Double {
        jsYuvarla(not.gold * (1 + goldYuzde / 100) * 10) / 10
    }

    /// Kârlı kapanış odak kombosunu büyütür; kayıp, Steady Scope payı örtmedikçe kırar.
    public static func lsaKapanisi(kombo: Int, pnlNet: Double, oncekiBakiye: Double,
                                   kayipKorumaYuzde: Double, kilitli: Bool, puanYuzde: Double) -> SKLsaKapanisi {
        if pnlNet > 0 {
            let sonra = kombo + (kilitli ? 2 : 1)
            let puan = jsYuvarla(SKLsaSabitleri.kazancPuani * komboCarpani(Double(sonra)) * (1 + puanYuzde / 100))
            return SKLsaKapanisi(kazanc: true, kirildi: false, komboSonra: sonra, puan: Int(puan))
        }
        let kayipYuzde = (-pnlNet / max(1, oncekiBakiye)) * 100
        let korundu = kayipKorumaYuzde > 0 && kayipYuzde <= kayipKorumaYuzde
        return SKLsaKapanisi(kazanc: false, kirildi: !korundu, komboSonra: korundu ? kombo : 0, puan: 0)
    }

    public static func lsaBitisPuani(pnlYuzde: Double, puanYuzde: Double) -> Int {
        Int(jsYuvarla(max(0, pnlYuzde) * SKLsaSabitleri.pnlYuzdeBasinaPuan * (1 + puanYuzde / 100)))
    }
}
