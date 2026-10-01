//
//  SKBtcFallDefter.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL olay defteri (I5-e)
//
//  ═══ SÖZLEŞME (Server `photon/mergefall/v2.denetim.ts`, S5-d, birebir) ═══
//  `t` = koşu başlangıcından geçen ms, AŞAĞI yuvarlanmış tamsayı.
//    ["d", i, kademe, x, t]     düşürme · i = kaçıncı düşürme (0, 1, 2…),
//                               kademe = `SKBtcFallKurali.dusmeKademesi(tohum, i)`,
//                               x = kutu genişliğinde 0…1 (kaydedilir, denetlenmez)
//    ["m", kademe, t]           iki `kademe` topu → bir `kademe + 1` topu
//                               (⚠ web eşi doğan kademeyi yazıyor; sunucu
//                               BİRLEŞENİ bekler — bu dosya sunucuya uyar)
//    ["p", güç, t]              P2P_SWAP
//    ["p", güç, t, kademe]      TOKEN_BURN · PUMP_IT
//    ["p", güç, t, kademe, n]   DUST_SWEEP (kutu boşsa kademe/n yok)
//
//  ═══ SKOR İSTEMCİNİN DEĞİL (notu §4.6 · §9 D2) ═══════════════════════════
//  `onizleme` ekranın sayısıdır; kesin skor sunucunun denetiminden gelir.
//  İstemci denetim KOŞMAZ — defteri, sahnedeki fiziksel olayın olduğu anda
//  yazar. Sahnenin kuralı: güç, uçuştaki birleşme bitmeden uygulanmaz
//  (`SKBtcFallSahnesi`); böylece defterin saydığı kademeler kutudakiyle aynı.
//
//  ═══ SAAT ═════════════════════════════════════════════════════════════════
//  Duvar saati (`Date`), koşunun `start` cevabından itibaren. Sunucu da duvar
//  saatiyle ölçer (`finish` − `start`); arka planda geçen süre iki tarafta
//  da sayılır, 10 dk geç bitiş kuralı (`LATE_FINISH`) dürüst kalır. Saat
//  geri giderse `t` geri gitmez (`TIME_ORDER` doğmaz).
//

import Foundation

/// Defterin bir olayı.
enum SKBtcFallOlay: Equatable {
    case dusus(i: Int, kademe: Int, x: Double, t: Int)
    /// İki `kademe` topu birleşti (doğan `kademe + 1`).
    case birlesme(kademe: Int, t: Int)
    case guc(SKBtcFallGucu, t: Int, kademe: Int?, adet: Int?)

    var t: Int {
        switch self {
        case .dusus(_, _, _, let t), .birlesme(_, let t), .guc(_, let t, _, _): return t
        }
    }
}

extension SKBtcFallOlay: Codable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.unkeyedContainer()
        switch self {
        case let .dusus(i, kademe, x, t):
            try c.encode("d"); try c.encode(i); try c.encode(kademe); try c.encode(x); try c.encode(t)
        case let .birlesme(kademe, t):
            try c.encode("m"); try c.encode(kademe); try c.encode(t)
        case let .guc(g, t, kademe, adet):
            try c.encode("p"); try c.encode(g.rawValue); try c.encode(t)
            if let kademe { try c.encode(kademe) }
            if let adet { try c.encode(adet) }
        }
    }

    init(from decoder: Decoder) throws {
        var c = try decoder.unkeyedContainer()
        switch try c.decode(String.self) {
        case "d":
            self = .dusus(i: try c.decode(Int.self), kademe: try c.decode(Int.self),
                          x: try c.decode(Double.self), t: try c.decode(Int.self))
        case "m":
            self = .birlesme(kademe: try c.decode(Int.self), t: try c.decode(Int.self))
        case "p":
            guard let g = SKBtcFallGucu(rawValue: try c.decode(String.self)) else {
                throw DecodingError.dataCorruptedError(in: c, debugDescription: "güç?")
            }
            let t = try c.decode(Int.self)
            let kademe = c.isAtEnd ? nil : try c.decode(Int.self)
            let adet = c.isAtEnd ? nil : try c.decode(Int.self)
            self = .guc(g, t: t, kademe: kademe, adet: adet)
        default:
            throw DecodingError.dataCorruptedError(in: c, debugDescription: "olay?")
        }
    }
}

// SÖZLEŞME: PAKET-İÇİ — bu JSON bir AĞ YANITI DEĞİLDİR: cihazın kendi diskindeki
// BTC Fall kaydıdır (Application Support/BtcFall, hesap başına). Sunucuya giden
// tek biçim `SKBtcFallOlay`ın dizi kodlamasıdır.
/// Bir koşunun defteri — sunucu kimliği, tohum, olaylar.
struct SKBtcFallDefter: Codable, Equatable {
    let oyunId: String
    let tohum: String
    /// `start` cevabının geldiği an (duvar saati).
    let baslangic: Date
    private(set) var olaylar: [SKBtcFallOlay] = []
    private(set) var dususSayisi = 0
    /// Ekranın skoru — ÖNİZLEME (sunucu kendi sayar).
    private(set) var onizleme = 0
    private(set) var birlesmeSayisi = 0
    private(set) var enYuksek = 0

    init(oyunId: String, tohum: String, baslangic: Date) {
        self.oyunId = oyunId
        self.tohum = tohum
        self.baslangic = baslangic
        enYuksek = (0..<SKBtcFallKurali.acilisSayisi)
            .map { SKBtcFallKurali.acilisKademesi(tohum: tohum, indeks: $0) }.max() ?? 0
    }

    /// Sıradaki düşürmenin kademesi (Unity `currentItemPrefab`).
    var eldekiKademe: Int { SKBtcFallKurali.dusmeKademesi(tohum: tohum, indeks: dususSayisi) }
    /// Ondan sonrakinin kademesi (Unity `nextItemPrefab` → NEXT paneli).
    var siradakiKademe: Int { SKBtcFallKurali.dusmeKademesi(tohum: tohum, indeks: dususSayisi + 1) }

    /// Şimdiki `t` — floor ms, geri gitmez.
    func simdi(_ an: Date = Date()) -> Int {
        let ms = Int((an.timeIntervalSince(baslangic) * 1000).rounded(.down))
        return max(olaylar.last?.t ?? 0, ms)
    }

    mutating func dusus(x: Double, an: Date = Date()) {
        let kx = min(1, max(0, (x * 1000).rounded() / 1000))
        olaylar.append(.dusus(i: dususSayisi, kademe: eldekiKademe, x: kx, t: simdi(an)))
        dususSayisi += 1
    }

    /// İki `kademe` topu birleşti.
    mutating func birlesme(kademe: Int, an: Date = Date()) {
        olaylar.append(.birlesme(kademe: kademe, t: simdi(an)))
        onizleme += SKBtcFallKurali.birlesmePuani(kademe)
        birlesmeSayisi += 1
        enYuksek = max(enYuksek, kademe + 1)
    }

    /// Güç uygulandı. `kademe`/`adet` sözleşmedeki gibi (yukarıda).
    mutating func guc(_ g: SKBtcFallGucu, kademe: Int?, adet: Int?, an: Date = Date()) {
        olaylar.append(.guc(g, t: simdi(an), kademe: kademe, adet: adet))
        if let kademe {
            onizleme += SKBtcFallKurali.gucPuani(g, kademe: kademe, adet: Double(adet ?? 1))
            if g == .pumpIt { enYuksek = max(enYuksek, kademe + 1) }
        }
    }

    /// Bu koşuda kullanılan güç sayısı.
    func kullanilan(_ g: SKBtcFallGucu) -> Int {
        olaylar.reduce(0) { n, o in
            if case .guc(let x, _, _, _) = o, x == g { return n + 1 }
            return n
        }
    }
}
