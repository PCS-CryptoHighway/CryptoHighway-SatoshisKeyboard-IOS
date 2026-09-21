//
//  SKSesSentezi.swift
//  CryptoHighway · SK çekirdeği
//
//  ON ALTI SES — DOSYA YOK, SENTEZ VAR
//  ===================================
//
//  Prototipin ses kiti tek bir `.caf`/`.wav` taşımaz: her ses ilk kullanıcı
//  dokunuşundan sonra BİR KEZ üretilir ve sonra anında çalınır. Bu dosya o
//  üretimin saf karşılığıdır: girdi sample rate + tohum, çıktı `[Float]`.
//  Ses ÇALMAZ — `AVAudioEngine` bağlantısı M1-C'de ayrı doğar.
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  `sk-prototype/src/fx/audio.ts`. Matematik satır satır taşındı ve
//  `tools/numbers/sk_cekirdek_guard.py` iki tarafı da KOŞTURUP örnek örnek
//  karşılaştırıyor (node'da prototip, `swiftc` ile bu dosya).
//
//  ═══ 🔴 GÜRÜLTÜ DETERMİNİSTİK OLMAK ZORUNDA ═══════════════════════════════
//  Seslerin on ikisi `Math.random()` kullanıyor. Rastgele bir dizi ile
//  "eşlik" ölçülemez: iki taraf her koşuda başka sayı üretirdi ve test
//  hiçbir şey söylemezdi. Bu yüzden gürültü kaynağı DIŞARIDAN verilir:
//
//    · ölçümde  → `SKMulberry32(tohum:)` — prototip tarafında da AYNI üreteç
//                 kuruluyor (`referans-uret.mjs` `Math.random`ı onunla
//                 değiştiriyor), yani iki dil aynı sayı dizisini görüyor.
//    · üründe   → `SKSistemGurultusu` (gerçek rastgelelik).
//
//  ⚠ ÇAĞRI SIRASI DA SÖZLEŞMENİN PARÇASI. Üreteç bir AKIŞTIR: bir sesin
//    içinde `noise()` hangi sırayla çağrılıyorsa Swift'te de o sırayla
//    çağrılmalı. `fire` sesi bunun en keskin örneği — önce çıtırtı KURASI
//    çekilir (`Math.random() < 0.0009`), kura tutarsa İKİNCİ bir sayı
//    gürültü olarak alınır. Sırayı bozmak sesi bozmaz, ÖLÇÜMÜ bozar; ve
//    ölçüm bozulunca port "doğru" görünür.
//
//  ⚠ FLOAT32 YUVARLAMASI TAŞINDI. Prototip örnekleri `Float32Array`e yazıyor;
//    yani her örnek üretildiği anda 32 bit'e yuvarlanıyor, normalleştirme de
//    o yuvarlanmış değerler üzerinden yapılıyor. Hesap Double'da, DEPOLAMA
//    `Float`ta — aksi hâlde iki taraf son basamakta ayrışırdı.
//

import Foundation

// MARK: - Gürültü kaynağı

/// Sentezin gürültü kaynağı. Tek iş: `[0, 1)` aralığında bir sayı.
public protocol SKGurultuKaynagi {
    mutating func sonraki() -> Double
}

/// Ölçüm üreteci — JavaScript `mulberry32`nin birebir karşılığı.
/// Aynı tohum iki dilde aynı diziyi verir; eşlik testi buna dayanır.
public struct SKMulberry32: SKGurultuKaynagi {
    private var durum: UInt32

    public init(tohum: UInt32 = 1) { durum = tohum }

    public mutating func sonraki() -> Double {
        durum = durum &+ 0x6d2b_79f5
        var t = durum
        t = (t ^ (t >> 15)) &* (t | 1)
        t = t ^ (t &+ ((t ^ (t >> 7)) &* (t | 61)))
        return Double((t ^ (t >> 14))) / 4_294_967_296.0
    }
}

/// Ürün üreteci — gerçek rastgelelik. Ses her çalışmada birebir aynı olmaz;
/// olması da gerekmez (gürültü gürültüdür).
public struct SKSistemGurultusu: SKGurultuKaynagi {
    public init() {}
    public mutating func sonraki() -> Double { Double.random(in: 0..<1) }
}

// MARK: - Sesler

public enum SKSes: String, CaseIterable, Sendable {
    case click, thock, tick, heartbeat, chime, hiss, whoosh, clang
    case wake, hammer, stamp, rarity, crate, fire, zap, target

    /// Üretilen tamponun saniye cinsinden uzunluğu (prototipteki `render` süresi).
    public var saniye: Double {
        switch self {
        case .click: return 0.05
        case .thock: return 0.14
        case .tick: return 0.03
        case .heartbeat: return 0.5
        case .chime: return 1.2
        case .hiss: return 0.7
        case .whoosh: return 0.45
        case .clang: return 2.2
        case .wake: return 1.1
        case .hammer: return 0.7
        case .stamp: return 0.25
        case .rarity: return 1.1
        case .crate: return 0.55
        case .fire: return 1.4
        case .zap: return 0.12
        case .target: return 0.05
        }
    }
}

/// İki kutuplu rezonatör: gürültüyü perdeli bir "malzeme" çınlamasına çevirir.
struct SKRezonator {
    private let a1: Double
    private let a2: Double
    private let r: Double
    private var y1: Double = 0
    private var y2: Double = 0

    init(frekans: Double, sampleRate: Double, r: Double) {
        let w = (2 * Double.pi * frekans) / sampleRate
        self.a1 = 2 * r * cos(w)
        self.a2 = -r * r
        self.r = r
    }

    mutating func callAsFunction(_ x: Double) -> Double {
        let y = x * (1 - r) + a1 * y1 + a2 * y2
        y2 = y1
        y1 = y
        return y
    }
}

public enum SKSesSentezi {

    /// Normalleştirme tepe değeri (prototip: `0.9`).
    public static let tepe: Double = 0.9

    /// 🔴 SENTEZ SIRASI SÖZLEŞMENİN PARÇASIDIR.
    ///
    /// Prototip on altı sesi TEK bir `synthesize()` çağrısında, TEK bir
    /// rastgelelik akışından üretir: `click`in tükettiği sayılar `thock`un
    /// göreceği sayıları kaydırır. Yani bir sesi tek başına, taze tohumla
    /// üretmek prototiple AYNI ÖRNEKLERİ vermez — ses kulağa aynı gelir ama
    /// örnek örnek eşlik bozulur ve ölçüm yalan söyler.
    ///
    /// Bu dizi prototipteki `buffers.set(...)` sırasıdır. Değiştirilmez;
    /// değiştirilirse `sk_cekirdek_guard` kırmızı yanar.
    public static let sentezSirasi: [SKSes] = [
        .click, .thock, .tick, .heartbeat, .chime, .hiss, .whoosh, .clang,
        .hammer, .stamp, .rarity, .crate, .fire, .zap, .target, .wake,
    ]

    /// Kitin tamamı — prototipin ürettiği gibi, TEK akıştan ve SIRAYLA.
    /// Uygulamada da bu kullanılır: kit bir kez, hep birlikte doğar.
    public static func kitiUret(sampleRate: Double = 48_000, tohum: UInt32 = 1) -> [SKSes: [Float]] {
        var rng = SKMulberry32(tohum: tohum)
        return kitiUret(sampleRate: sampleRate, gurultu: &rng)
    }

    public static func kitiUret<G: SKGurultuKaynagi>(
        sampleRate: Double = 48_000, gurultu: inout G
    ) -> [SKSes: [Float]] {
        var kit: [SKSes: [Float]] = [:]
        kit.reserveCapacity(sentezSirasi.count)
        for ses in sentezSirasi {
            kit[ses] = uret(ses, sampleRate: sampleRate, gurultu: &gurultu)
        }
        return kit
    }

    /// Tek ses — ölçüm için DEĞİL, üretimde tek bir sesi yeniden kurmak için.
    /// Eşlik ölçümü `kitiUret` ile yapılır (yukarıdaki sıra gerekçesi).
    public static func uret(_ ses: SKSes, sampleRate: Double = 48_000, tohum: UInt32 = 1) -> [Float] {
        var rng = SKMulberry32(tohum: tohum)
        return uret(ses, sampleRate: sampleRate, gurultu: &rng)
    }

    /// Bir sesi verilen gürültü kaynağıyla üretir.
    public static func uret<G: SKGurultuKaynagi>(
        _ ses: SKSes, sampleRate: Double = 48_000, gurultu: inout G
    ) -> [Float] {
        switch ses {
        case .click: return click(sampleRate, &gurultu)
        case .thock: return thock(sampleRate, &gurultu)
        case .tick: return tick(sampleRate)
        case .heartbeat: return heartbeat(sampleRate)
        case .chime: return chime(sampleRate)
        case .hiss: return hiss(sampleRate, &gurultu)
        case .whoosh: return whoosh(sampleRate, &gurultu)
        case .clang: return clang(sampleRate, &gurultu)
        case .wake: return wake(sampleRate)
        case .hammer: return hammer(sampleRate, &gurultu)
        case .stamp: return stamp(sampleRate, &gurultu)
        case .rarity: return rarity(sampleRate)
        case .crate: return crate(sampleRate, &gurultu)
        case .fire: return fire(sampleRate, &gurultu)
        case .zap: return zap(sampleRate, &gurultu)
        case .target: return target(sampleRate)
        }
    }

    // MARK: - Ortak çizim

    /// Prototipin `render`ı: üret → `Float`a yaz → tepeye göre normalleştir.
    private static func ciz(_ saniye: Double, _ sampleRate: Double,
                            _ uretici: (_ t: Double, _ i: Int) -> Double) -> [Float] {
        let uzunluk = max(1, Int(saniye * sampleRate))
        var veri = [Float](repeating: 0, count: uzunluk)
        for i in 0..<uzunluk {
            veri[i] = Float(uretici(Double(i) / sampleRate, i))
        }
        var tepeDeger: Double = 0
        for i in 0..<uzunluk {
            tepeDeger = max(tepeDeger, abs(Double(veri[i])))
        }
        if tepeDeger > 0 {
            for i in 0..<uzunluk {
                veri[i] = Float(Double(veri[i]) / tepeDeger * tepe)
            }
        }
        return veri
    }

    /// `noise()` — `[-1, 1)`.
    private static func gurultuOrnegi<G: SKGurultuKaynagi>(_ g: inout G) -> Double {
        g.sonraki() * 2 - 1
    }

    // MARK: - On altı ses

    /// Mekanik tuş: 3,4 kHz çevresinde çınlayan kısa parlak gürültü.
    private static func click<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var rez = SKRezonator(frekans: 3400, sampleRate: sr, r: 0.985)
        return ciz(SKSes.click.saniye, sr) { t, _ in
            // Sıra önemli: önce rezonatöre giren gürültü, sonra üstüne
            // eklenen ikinci gürültü (prototipteki soldan-sağa sıra).
            let icerdeki = rez(gurultuOrnegi(&g) * exp(-t / 0.004))
            return icerdeki + gurultuOrnegi(&g) * exp(-t / 0.0012) * 0.4
        }
    }

    /// Thock: tuşun dibe vurduğu gövde sesi.
    private static func thock<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var rez = SKRezonator(frekans: 190, sampleRate: sr, r: 0.995)
        return ciz(SKSes.thock.saniye, sr) { t, _ in
            rez(gurultuOrnegi(&g) * exp(-t / 0.01)) * 2
                + sin(2 * .pi * 160 * t) * exp(-t / 0.05)
        }
    }

    private static func tick(_ sr: Double) -> [Float] {
        ciz(SKSes.tick.saniye, sr) { t, _ in
            sin(2 * .pi * 1150 * t) * exp(-t / 0.006)
        }
    }

    /// Kalp atışı: lub-dub.
    private static func heartbeat(_ sr: Double) -> [Float] {
        ciz(SKSes.heartbeat.saniye, sr) { t, _ in
            func vurus(_ bas: Double, _ f: Double, _ genlik: Double) -> Double {
                t >= bas ? sin(2 * .pi * f * (t - bas)) * exp(-(t - bas) / 0.06) * genlik : 0
            }
            return vurus(0, 58, 1) + vurus(0.19, 72, 0.7)
        }
    }

    private static func chime(_ sr: Double) -> [Float] {
        ciz(SKSes.chime.saniye, sr) { t, _ in
            (sin(2 * .pi * 1318.5 * t)
                + 0.6 * sin(2 * .pi * 1975.5 * t)
                + 0.3 * sin(2 * .pi * 2637 * t)) * exp(-t / 0.35)
        }
    }

    private static func hiss<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var lp: Double = 0
        return ciz(SKSes.hiss.saniye, sr) { t, _ in
            lp = lp * 0.6 + gurultuOrnegi(&g) * 0.4
            return lp * min(1, t / 0.03) * exp(-t / 0.22)
        }
    }

    private static func whoosh<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var wlp: Double = 0
        let sure = SKSes.whoosh.saniye
        return ciz(sure, sr) { t, _ in
            let k = 0.2 + 0.7 * sin((.pi * t) / sure)
            wlp = wlp * (1 - k * 0.5) + gurultuOrnegi(&g) * k * 0.5
            return wlp * sin((.pi * t) / sure)
        }
    }

    /// Örs sesi: uyumsuz metal kısmi tonları.
    private static func clang<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        let kismiler: [(f: Double, a: Double, d: Double)] = [
            (220, 1, 1.4), (563, 0.7, 0.9), (1187, 0.5, 0.5), (2045, 0.35, 0.3),
        ]
        return ciz(SKSes.clang.saniye, sr) { t, _ in
            var toplam: Double = 0
            for p in kismiler { toplam += p.a * sin(2 * .pi * p.f * t) * exp(-t / p.d) }
            return toplam + gurultuOrnegi(&g) * exp(-t / 0.01) * 0.5
        }
    }

    /// Çekiç: ağır gövde darbesi + kısa metalik çınlama.
    private static func hammer<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var rez = SKRezonator(frekans: 150, sampleRate: sr, r: 0.994)
        return ciz(SKSes.hammer.saniye, sr) { t, _ in
            rez(gurultuOrnegi(&g) * exp(-t / 0.009)) * 1.6
                + sin(2 * .pi * 660 * t) * exp(-t / 0.14) * 0.5
                + sin(2 * .pi * 1483 * t) * exp(-t / 0.07) * 0.3
        }
    }

    /// Damga: + mührünün donuk vuruşu.
    private static func stamp<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        ciz(SKSes.stamp.saniye, sr) { t, _ in
            sin(2 * .pi * 88 * t) * exp(-t / 0.05)
                + gurultuOrnegi(&g) * exp(-t / 0.004) * 0.6
        }
    }

    /// Nadirlik: yükselen parıltı (nadir eşyada daha hızlı çalınır).
    private static func rarity(_ sr: Double) -> [Float] {
        var parilti: Double = 0
        let sure = SKSes.rarity.saniye
        return ciz(sure, sr) { t, _ in
            let f = 520 + 1900 * pow(t / sure, 1.6)
            parilti += (2 * .pi * f) / sr
            let zarf = min(1, t / 0.06) * exp(-max(0, t - 0.75) / 0.12)
            return (sin(parilti) + 0.4 * sin(parilti * 2.02) + 0.2 * sin(parilti * 3.01))
                * zarf * (0.8 + 0.2 * sin(2 * .pi * 7 * t))
        }
    }

    /// Sandık: açılmadan önce takırdayan kutu.
    private static func crate<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var rez = SKRezonator(frekans: 420, sampleRate: sr, r: 0.97)
        let vurusZamanlari: [Double] = [0, 0.07, 0.15, 0.21, 0.32, 0.38]
        return ciz(SKSes.crate.saniye, sr) { t, _ in
            var toplam: Double = 0
            for h in vurusZamanlari {
                // ⚠ Gürültü YALNIZ koşul tutunca çekilir — prototipteki
                //   ternary'nin aynısı. Koşulsuz çekmek akışı kaydırırdı.
                if t >= h { toplam += gurultuOrnegi(&g) * exp(-(t - h) / 0.012) }
            }
            return rez(toplam) * 2
        }
    }

    /// Ateş: alçak uğultu + seyrek çıtırtı.
    private static func fire<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var ugultu: Double = 0
        return ciz(SKSes.fire.saniye, sr) { t, _ in
            ugultu = ugultu * 0.985 + gurultuOrnegi(&g) * 0.015
            // Önce KURA (ham `Math.random()`), sonra —tutarsa— gürültü.
            let kura = g.sonraki()
            let citirti = kura < 0.0009 ? gurultuOrnegi(&g) * 1.5 : 0
            return (ugultu * 6 + citirti) * min(1, t / 0.2) * exp(-max(0, t - 0.9) / 0.25)
        }
    }

    /// Zap: hızlı düşen cıvıltı + parlak kenar.
    private static func zap<G: SKGurultuKaynagi>(_ sr: Double, _ g: inout G) -> [Float] {
        var faz: Double = 0
        return ciz(SKSes.zap.saniye, sr) { t, _ in
            let f = 2600 * exp(-t / 0.03) + 420
            faz += (2 * .pi * f) / sr
            let s = sin(faz)
            // `Math.sign` — sıfırda sıfır.
            let isaret: Double = s > 0 ? 1 : (s < 0 ? -1 : 0)
            return (s + 0.3 * isaret) * exp(-t / 0.045)
                + gurultuOrnegi(&g) * exp(-t / 0.003) * 0.3
        }
    }

    /// Hedef: lazer hedefi yanınca duyulan cılız tiz nokta.
    private static func target(_ sr: Double) -> [Float] {
        ciz(SKSes.target.saniye, sr) { t, _ in
            sin(2 * .pi * 1760 * t) * min(1, t / 0.004) * exp(-t / 0.018)
        }
    }

    /// Uyanış: yükselen uğultu ve sıcak kabarma.
    private static func wake(_ sr: Double) -> [Float] {
        var faz: Double = 0
        let sure = SKSes.wake.saniye
        return ciz(sure, sr) { t, _ in
            let f = 70 + 300 * pow(t / sure, 2)
            faz += (2 * .pi * f) / sr
            let zarf = min(1, t / 0.15) * exp(-max(0, t - 0.7) / 0.18)
            return (sin(faz) + 0.35 * sin(faz * 2.01)) * zarf
        }
    }
}
