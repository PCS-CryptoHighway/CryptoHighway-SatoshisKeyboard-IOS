//
//  SKMergeFall.swift
//  CryptoHighway · SK çekirdeği
//
//  MERGE FALL — düşen tuşların birleşmesi (çizimsiz)
//  ================================================
//
//  Altı sütun, dokuz satır. Düşen bir tuş kendi kademesinden bir komşuya
//  değerse ikisi BİR ÜST kademeye birleşir, kutu oturur ve oynayan her şey
//  yeniden bakılır. Primal Ancient Legendary tepedir: daha ileri birleşmez.
//
//  Kaynak: `sk-prototype/src/sim/merge-fall.ts`.
//
//  ⚠ KOMŞU SIRASI KURALIN PARÇASI: önce ALT, sonra sol, sağ, üst. Sıra
//    değişirse aynı tahta başka zincir üretir — oyun "biraz" değil BAŞKA
//    olur. Bu yüzden `komsular` sabiti aynen taşındı.
//
//  ⚠ ZİNCİR ÇARPANI: bir düşüşün tetiklediği ikinci birleşme 1,5x, üçüncüsü
//    2x öder. Zincir, düşüş başına sayılır — tahta başına değil.
//
//  ⚠ ÇİZİM YOK: hücreler, olaylar ve puanlar burada; piksel M1-E'de.
//
import Foundation

public struct SKMfTas: Equatable, Sendable {
    public let id: Int
    public let kademe: Int
    public init(id: Int, kademe: Int) { self.id = id; self.kademe = kademe }
}

public struct SKMfOlayi: Equatable, Sendable {
    public let sutun: Int
    public let satir: Int
    public let kademeden: Int
    public let kademeye: Int
    public let zincir: Int
    public let puan: Int
}

public enum SKMergeFall {

    public static let sutun: Int = 6
    public static let satir: Int = 9
    /// 10.000 üzerinden: yeni tuşlar Standard–Legendary arası doğar.
    public static let dogusBps: [Int] = [4_600, 3_000, 1_700, 700]
    public static let yumusakDususMs: Int = 45
    public static let puanBasinaGold: Int = 400
    public static let goldTavani: Int = 25
    /// Sunum zorlaması ölçülen aralığa bunu ekler.
    public static let sivriYuzde: Double = 0.35

    public static let kademeler: [SKKademe] = [
        .standard, .paragon, .ancient, .legendary, .ancientLegendary, .primal, .pal,
    ]
    public static let palKademesi: Int = kademeler.count - 1

    /// Önce ALT, sonra sol, sağ, üst (sıra kuralın parçası).
    private static let komsular: [(Int, Int)] = [(0, 1), (-1, 0), (1, 0), (0, -1)]

    public static func hucreIndeksi(sutun c: Int, satir r: Int) -> Int { r * sutun + c }

    public static func bosHucreler() -> [SKMfTas?] {
        Array(repeating: nil, count: sutun * satir)
    }

    /// Bu sütuna düşen tuşun oturacağı satır; sütun doluysa −1.
    public static func inisSatiri(_ hucreler: [SKMfTas?], sutun c: Int) -> Int {
        var r = satir - 1
        while r >= 0 {
            if hucreler[hucreIndeksi(sutun: c, satir: r)] == nil { return r }
            r -= 1
        }
        return -1
    }

    public static func dogusKademesi(tohum: UInt32, indeks: Int) -> Int {
        var x = SKHash.birim(tohum, indeks * 3 + 1) * 10_000
        for t in 0..<dogusBps.count {
            x -= Double(dogusBps[t])
            if x < 0 { return t }
        }
        return 0
    }

    /// Bir kademeyi YAPMANIN puanı: 20, 60, 180 … 4.860 (PAL).
    public static func kademePuani(_ kademe: Int) -> Int {
        kademe <= 0 ? 0 : 20 * Int(pow(3.0, Double(kademe - 1)))
    }

    public static func zincirCarpani(_ zincir: Int) -> Double {
        1 + 0.5 * Double(max(0, zincir - 1))
    }

    /// BTC'nin son bir dakikadaki aralığı, son fiyatın yüzdesi olarak.
    public static func aralikYuzdesi(_ ornekler: [(t: Int, fiyat: Double)], simdi: Int) -> Double {
        let yakin = ornekler.filter { $0.t >= simdi - 60_000 && $0.t <= simdi }
        guard yakin.count >= 2, let son = yakin.last else { return 0 }
        let lo = yakin.map(\.fiyat).min()!
        let hi = yakin.map(\.fiyat).max()!
        return ((hi - lo) / son.fiyat) * 100
    }

    /// Sakin bir dakika (%0,02) bir satırı ~0,63 sn'de düşürür; çılgını 0,19 sn.
    public static func dususMsSatirBasina(volatiliteYuzde: Double) -> Int {
        Int(min(760, max(160, 760 / (1 + max(0, volatiliteYuzde) * 10)))
            .rounded(.toNearestOrAwayFromZero))
    }

    /// Her sütun dibe oturur; yer değiştiren tuşların id'leri döner.
    private static func otur(_ hucreler: inout [SKMfTas?]) -> [Int] {
        var oynayan: [Int] = []
        for c in 0..<sutun {
            var yaz = satir - 1
            var r = satir - 1
            while r >= 0 {
                if let t = hucreler[hucreIndeksi(sutun: c, satir: r)] {
                    if r != yaz {
                        hucreler[hucreIndeksi(sutun: c, satir: yaz)] = t
                        hucreler[hucreIndeksi(sutun: c, satir: r)] = nil
                        oynayan.append(t.id)
                    }
                    yaz -= 1
                }
                r -= 1
            }
        }
        return oynayan
    }

    /// Verilen tuşlardan başlayan bütün birleşmeleri çözer.
    public static func birlesmeleriCoz(_ hucreler: inout [SKMfTas?], aktif: [Int]) -> [SKMfOlayi] {
        var olaylar: [SKMfOlayi] = []
        var kuyruk = aktif
        var zincir = 0
        var koruma = 0
        while !kuyruk.isEmpty && koruma < 1_000 {
            koruma += 1
            let id = kuyruk.removeFirst()
            guard let konum = hucreler.firstIndex(where: { $0?.id == id }), let tas = hucreler[konum]
            else { continue }
            if tas.kademe >= palKademesi { continue }
            let c = konum % sutun
            let r = konum / sutun
            var esKonum = -1
            for (dc, dr) in komsular {
                let nc = c + dc, nr = r + dr
                if nc < 0 || nc >= sutun || nr < 0 || nr >= satir { continue }
                if hucreler[hucreIndeksi(sutun: nc, satir: nr)]?.kademe == tas.kademe {
                    esKonum = hucreIndeksi(sutun: nc, satir: nr)
                    break
                }
            }
            if esKonum < 0 { continue }
            let giden = hucreler[esKonum]!.id
            hucreler[esKonum] = nil
            kuyruk.removeAll { $0 == giden }
            zincir += 1
            let yeniKademe = tas.kademe + 1
            hucreler[konum] = SKMfTas(id: tas.id, kademe: yeniKademe)
            olaylar.append(SKMfOlayi(
                sutun: c, satir: r, kademeden: tas.kademe, kademeye: yeniKademe, zincir: zincir,
                puan: Int((Double(kademePuani(yeniKademe)) * zincirCarpani(zincir))
                    .rounded(.toNearestOrAwayFromZero))))
            for m in [tas.id] + otur(&hucreler) where !kuyruk.contains(m) { kuyruk.append(m) }
        }
        return olaylar
    }

    /// Bir tuşu sütuna düşürür ve tetiklediği her birleşmeyi çözer.
    /// `yerlesti` false = kutu taştı.
    public static func tusDusur(_ hucreler: [SKMfTas?], sutun c: Int, tas: SKMfTas)
        -> (hucreler: [SKMfTas?], olaylar: [SKMfOlayi], yerlesti: Bool) {
        var yeni = hucreler
        let r = inisSatiri(yeni, sutun: c)
        if r < 0 { return (yeni, [], false) }
        yeni[hucreIndeksi(sutun: c, satir: r)] = tas
        let olaylar = birlesmeleriCoz(&yeni, aktif: [tas.id])
        return (yeni, olaylar, true)
    }

    private static let dusmeSansi: [Double] = [0, 0, 0.02, 0.05, 0.12, 0.25, 0.6]

    public static func dusmeSansi(kademe: Int) -> Double {
        dusmeSansi[max(0, min(palKademesi, kademe))]
    }

    /// Skordan gold — tavanlı.
    public static func gold(skor: Int) -> Int {
        min(goldTavani, skor / puanBasinaGold)
    }
}
