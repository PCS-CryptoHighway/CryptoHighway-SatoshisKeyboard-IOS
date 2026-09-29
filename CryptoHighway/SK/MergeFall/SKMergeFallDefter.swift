//
//  SKMergeFallDefter.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · SK MERGE FALL hamle defteri (I5-c)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Bir oyunun tahtası + HAMLE DEFTERİ. Kural `SKMergeFall` (çekirdek,
//  dokunulmaz); bu dosya onu oyunun akışına sarar: düşen kapak, bir sonraki
//  kapak, kilit, taşma. Sunucuya giden TEK şey defterdir: `[{i, col}]` —
//  i. kapağın bırakıldığı sütun (M4 notu §2.2 · §9 D2).
//
//  ═══ SUNUCUYLA AYNI SIRA (Server `sk-merge-fall/replay.rules.ts`) ═════════
//   · i. kapağın kademesi `dogusKademesi(tohum, i)`, kimliği i + 1.
//   · Kapak `tusDusur` ile bırakılır; `yerlesti == false` = kutu taştı ⇒
//     o hamle de deftere YAZILIR (sunucu `overflow: true` okur) ve oyun biter.
//   · `enYuksek` hem bırakılan kapağın hem birleşmenin kademesiyle büyür.
//   · Yeni kapak bir öncekinin sütununda doğar (prototip `spawn`).
//  Skor, zincir, gold, drop SUNUCUNUNDUR; buradaki sayılar ÖNİZLEMEdir ve
//  `finish` cevabıyla karşılaştırılır (notu §4.6: fark = eşlik ihlali).
//
//  ⚠ SAAT YOK, AĞ YOK: adım zamanı ekranın `TimelineView`inden, tohum
//    sunucudan gelir. Aynı tohum + aynı dokunuşlar = aynı defter.
//

import Foundation

/// Defterin bir satırı — sunucu gövdesi `{ i, col }`.
struct SKMfHamle: Codable, Equatable, Sendable {
    let i: Int
    let col: Int
}

/// Düşmekte olan kapak. `satir == -1`: kutunun ağzında, henüz girmedi.
struct SKMfParca: Equatable, Sendable {
    let kademe: Int
    var sutun: Int
    var satir: Int
}

struct SKMergeFallDefter: Sendable {
    let tohum: UInt32
    private(set) var hucreler: [SKMfTas?] = SKMergeFall.bosHucreler()
    private(set) var hamleler: [SKMfHamle] = []
    /// Düşen kapak; oyun bitince `nil`.
    private(set) var parca: SKMfParca?
    /// Bir sonraki kapağın kademesi.
    private(set) var sonraki: Int
    private(set) var skor = 0
    private(set) var birlesme = 0
    private(set) var enUzunZincir = 0
    private(set) var enYuksek = 0
    private(set) var palSayisi = 0
    /// Kutu taştı — oyunun kendi sonu.
    private(set) var tasti = false

    /// Prototip `start`: ilk kapak 2. sütunda, ağızda.
    static let ilkSutun = 2

    init(tohum: UInt32) {
        self.tohum = tohum
        parca = SKMfParca(kademe: SKMergeFall.dogusKademesi(tohum: tohum, indeks: 0),
                          sutun: Self.ilkSutun, satir: -1)
        sonraki = SKMergeFall.dogusKademesi(tohum: tohum, indeks: 1)
    }

    /// Düşen kapağın oturacağı satır (hayalet); sütun doluysa −1.
    var inisSatiri: Int {
        guard let p = parca else { return -1 }
        return SKMergeFall.inisSatiri(hucreler, sutun: p.sutun)
    }

    /// Prototip `move`: sütun sınırı ve yan hücre doluysa kıpırdamaz.
    @discardableResult
    mutating func kaydir(_ yon: Int) -> Bool {
        guard var p = parca else { return false }
        let c = p.sutun + yon
        guard c >= 0, c < SKMergeFall.sutun else { return false }
        if p.satir >= 0, hucreler[SKMergeFall.hucreIndeksi(sutun: c, satir: p.satir)] != nil { return false }
        p.sutun = c
        parca = p
        return true
    }

    /// Bir satır adımı (prototip `step`): iner ya da kilitlenir.
    /// Kilitlendiyse doğan birleşmeler döner; indiyse `nil`.
    mutating func adim() -> [SKMfOlayi]? {
        guard var p = parca else { return nil }
        if p.satir < inisSatiri {
            p.satir += 1
            parca = p
            return nil
        }
        return kilitle()
    }

    /// Prototip `hardDrop`: dibe iner ve kilitlenir.
    mutating func sertDusur() -> [SKMfOlayi] {
        guard var p = parca else { return [] }
        let r = inisSatiri
        if r >= 0 { p.satir = r; parca = p }
        return kilitle()
    }

    /// Prototip `pointerdown`: sütuna doğru adım adım kayar (engelde durur),
    /// sonra düşer.
    mutating func sutunaDusur(_ hedef: Int) -> [SKMfOlayi] {
        guard let p = parca else { return [] }
        let h = max(0, min(SKMergeFall.sutun - 1, hedef))
        let yon = h > p.sutun ? 1 : -1
        var c = p.sutun
        while c != h {
            guard kaydir(yon) else { break }
            c += yon
        }
        return sertDusur()
    }

    private mutating func kilitle() -> [SKMfOlayi] {
        guard let p = parca else { return [] }
        let i = hamleler.count
        hamleler.append(SKMfHamle(i: i, col: p.sutun))
        let r = SKMergeFall.tusDusur(hucreler, sutun: p.sutun, tas: SKMfTas(id: i + 1, kademe: p.kademe))
        guard r.yerlesti else {
            tasti = true
            parca = nil
            return []
        }
        hucreler = r.hucreler
        enYuksek = max(enYuksek, p.kademe)
        for e in r.olaylar {
            skor += e.puan
            birlesme += 1
            enUzunZincir = max(enUzunZincir, e.zincir)
            enYuksek = max(enYuksek, e.kademeye)
            if e.kademeye == SKMergeFall.palKademesi { palSayisi += 1 }
        }
        parca = SKMfParca(kademe: sonraki, sutun: p.sutun, satir: -1)
        sonraki = SKMergeFall.dogusKademesi(tohum: tohum, indeks: i + 2)
        return r.olaylar
    }
}
