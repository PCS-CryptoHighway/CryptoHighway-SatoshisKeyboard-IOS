//
//  SKLaserMotoru.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LASER koşu motoru (I5-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  LASER koşusunun SAF makinesi (arayüz yok, yan etki yok): hedefler klavye
//  tuşlarında doğar, ömrü dolunca söner; basış ya vuruştur ya yanlış tuş.
//  Motor oyuncunun bastığı her şeyi sunucuya gidecek VURUŞ DEFTERİNE yazar
//  (`POST /sk/lfk/laser/finish`); skor, not, gold ve drop SUNUCUNUNdur —
//  buradaki sayılar ÖNİZLEMEdir (M4 notu §4.6 · §9 D2 "LASER tam replay").
//
//  ═══ SÜREKLİ ZAMAN — SUNUCUYLA AYNI ÇİZELGE ══════════════════════════════
//  Sunucu koşuyu `Server/src/features/sk-lfk/laser-replay.rules.ts` ile
//  tohumdan YENİDEN OYNAR ve olayları kare anında değil KENDİ anında işler:
//  hedef tam `nextSpawnAt`te (ya da yer açıldığı an) doğar, tam
//  `bornAt + life`ta söner, kombo tam `windowEnd`de kırılır; aynı anda önce
//  söner, sonra kombo kırılır, sonra doğar. Defter olayı o anın iç
//  olaylarından SONRA işlenir. Bu dosya o çizelgenin birebir portudur
//  (`ilerle` = sunucunun `ilerle`si). Ekran kare hızı (120/60 Hz, takılma)
//  çizelgeyi DEĞİŞTİRMEZ: kare yalnız "şu ana kadar olanları işle" der.
//  ⇒ Motorun canlı saydığı hedef sunucunun da canlı saydığıdır; istemci
//    sönmüş hedefe vuruş yazamaz (sunucu `DEAD_TARGET` → VOID olurdu).
//  Eşlik sınavı: `tools/sk-cekirdek/laser-esligi/` (Swift motoru ↔ sunucu
//  `replayLaser`, nöbet `sk_laser_esligi_guard`).
//
//  ═══ ZAMAN ════════════════════════════════════════════════════════════════
//  Bütün zamanlar koşu başından ms (`Double`), geri sayım bittiği an 0.
//  Saat çağıranın (monoton `CACurrentMediaTime`); motor saat okumaz. Defter
//  olayları kesin artan zamanlıdır (aynı ms'ye düşen ikinci olay bir ulp
//  ileri alınır) — sunucu aynı ms'yi tür sırasıyla dizer, biz ayrı tutarız.
//
//  Kaynak: prototip `src/screens/lfa/ReflexGame.tsx` (hit 168-201 · spawn
//  203-222 · fade 224-234 · breakCombo 125-142 · rollForDrop 144-166 ·
//  activate 266-284 · press 286-301 · start 320-356 · loop 364-381);
//  sayılar `SKLfk` (lfa.ts AYNEN, KARAR 10).
//

import Foundation

/// Yanan bir hedef. `indeks` = doğum sırası (`SKLfk.hedefKodu(tohum, indeks, …)`).
struct SKLaserHedef: Equatable, Sendable {
    let indeks: Int
    let kod: String
    /// Doğum anı (koşu başından ms).
    let dogum: Double
    /// Ömür (ms) — `dogum + omur`da söner.
    let omur: Double
    var sonme: Double { dogum + omur }
}

/// Sunucuya giden defter (`laserBitisSchema`; `SkLfkRun.hitsJson`).
struct SKLaserDefter: Equatable, Sendable, Encodable {
    struct Vurus: Equatable, Sendable, Encodable {
        let i: Int
        let tMs: Double
    }
    struct Guc: Equatable, Sendable, Encodable {
        let itemId: String
        let tMs: Double
    }
    var hits: [Vurus] = []
    /// Yanlış tuş anları (sönen hedefleri sunucu kendisi sayar).
    var misses: [Double] = []
    var powers: [Guc] = []
    var endedMs: Double = 0
}

/// Koşuya donmuş takılı eşya (sunucu `start` cevabındaki `loadout`).
struct SKLaserDonanim: Equatable, Sendable {
    let id: String
    let esya: SKLfkEsya
}

/// Motorun ekrana bildirdiği an (ses, parçacık, afiş, pop). Sayılar önizleme.
enum SKLaserOlay: Equatable, Sendable {
    case dogdu(SKLaserHedef)
    case sondu(SKLaserHedef)
    /// Kombo kırıldı (kaybedilen kombo).
    case komboKirildi(Int)
    /// Cool Head kalkanı komboyu kurtardı.
    case kalkanKurtardi
    case vuruldu(SKLaserHedef, puan: Int, kombo: Int)
    case yanlis(String)
    /// Kombo bir kademe aştı (10, 20, 30, 40…): zar atıldıysa düşüş, zar kalmadıysa nil.
    case komboKademesi(kombo: Int, dusus: SKLfkDusus?)
    /// Güç ateşlendi (eşya kimliği, taban).
    case gucAtesi(String, SKLfkTaban)
    /// Lock-on yalnız odak seansında çalışır (harcanmaz, deftere yazılmaz).
    case kilitOdakta
}

/// Ekranın 50 ms'de bir okuduğu özet (prototip `Hud`).
struct SKLaserHud: Equatable, Sendable {
    var kalanMs: Double = SKLaserSabitleri.kosuMs
    var puan = 0
    var kombo = 0
    /// Kombo penceresinin kalanı 0…1.
    var pencere: Double = 0
    var isabet = 0
    /// Sönen + yanlış.
    var kacan = 0
    var zar = 0
}

/// Sunucu `replayLaser`ın döndürdüğü özetin istemci önizlemesi.
struct SKLaserOnizleme: Equatable, Sendable {
    let puan: Int
    let isabet: Int
    let sonen: Int
    let yanlis: Int
    let enIyiKombo: Int
    let ortTepkiOrani: Double
    let kalite: Double
    let not: SKLfkNot
    let kosuGold: Double
    let keseGold: Double
    let gold: Double
    let dususler: [SKLfkDusus]
    let dogan: Int
}

final class SKLaserMotoru {
    /// İlk hedef koşu başından bu kadar sonra doğar (Server `LASER_FIRST_SPAWN_MS`; prototip `t + 250`).
    static let ilkDogusMs: Double = 250

    let tohum: String
    let kosuId: String
    let donanim: [SKLaserDonanim]
    let etkiler: SKLfkEtkiler
    private let hedefTohumu: UInt32

    private(set) var simdi: Double = 0
    private(set) var hedefler: [SKLaserHedef] = []
    private var sonrakiDogus: Double = SKLaserMotoru.ilkDogusMs
    private(set) var dogan = 0
    private(set) var kombo = 0
    private(set) var enIyiKombo = 0
    private(set) var pencereMaks: Double
    private(set) var pencereSonu: Double = 0
    private(set) var puan = 0
    private(set) var isabet = 0
    private(set) var sonen = 0
    private(set) var yanlis = 0
    private var tepkiToplami: Double = 0
    private(set) var zar = 0
    private(set) var dususler: [SKLfkDusus] = []
    private(set) var keseGold: Double = 0
    private var dusukKademe = 0
    private(set) var yavasSonu: Double = 0
    private var asiriYuk = 0
    private var sansli = false
    private var kalkan = false
    private(set) var kullanilan: Set<String> = []
    private var esyaZorla: Bool

    private(set) var defter = SKLaserDefter()
    private var sonDefterAni: Double = -1
    private(set) var bitti = false

    /// Ekranın tüketeceği olaylar (sırayla).
    private(set) var olaylar: [SKLaserOlay] = []

    /// - Parameters:
    ///   - hedefTohumu: sunucunun `targetSeed`i (`seedHash("\(seed):\(runId)")`).
    ///   - tohum: koşu tohumu (`seed`) — drop zarı onunla.
    ///   - ilkEsyaZorla: hesabın hiç LFK eşyası yoksa ilk drop kesin eşyadır (Server `forceFirstItem`).
    init(hedefTohumu: UInt32, tohum: String, kosuId: String, donanim: [SKLaserDonanim], ilkEsyaZorla: Bool) {
        self.hedefTohumu = hedefTohumu
        self.tohum = tohum
        self.kosuId = kosuId
        self.donanim = donanim
        self.etkiler = SKLfk.donanimEtkileri(donanim.map(\.esya))
        self.pencereMaks = SKLfk.komboPenceresiMs(0, bonusMs: etkiler.pencereMs)
        self.esyaZorla = ilkEsyaZorla
    }

    // MARK: - Olay tüketimi

    func olaylariAl() -> [SKLaserOlay] {
        defer { olaylar.removeAll(keepingCapacity: true) }
        return olaylar
    }

    // MARK: - İç olaylar (sunucu `ilerle`)

    private func kombuKir(_ t: Double) {
        guard kombo > 0 else { return }
        if kalkan {
            kalkan = false
            pencereSonu = t + pencereMaks
            olaylar.append(.kalkanKurtardi)
            return
        }
        let kayip = kombo
        kombo = 0
        pencereMaks = SKLfk.komboPenceresiMs(0, bonusMs: etkiler.pencereMs)
        olaylar.append(.komboKirildi(kayip))
    }

    private func dogur(_ t: Double) {
        let kod = SKLfk.hedefKodu(tohum: hedefTohumu, indeks: dogan, kacin: hedefler.map(\.kod))
        let omur = SKLfk.hedefOmruMs(gecenMs: t, bonusYuzde: etkiler.omurYuzde) * (t < yavasSonu ? 2 : 1)
        let h = SKLaserHedef(indeks: dogan, kod: kod, dogum: t, omur: omur)
        hedefler.append(h)
        dogan += 1
        sonrakiDogus = t + SKLaserSabitleri.aralikMs
        olaylar.append(.dogdu(h))
    }

    private func sondur(_ h: SKLaserHedef) {
        hedefler.removeAll { $0.indeks == h.indeks }
        sonen += 1
        pencereSonu -= SKLaserSabitleri.iskaCezasiMs
        olaylar.append(.sondu(h))
    }

    /// Bir sonraki doğum anı: `sonrakiDogus`tan sonra yer olan ilk an.
    private func dogumAni() -> Double {
        let c = max(sonrakiDogus, simdi)
        if hedefler.count < SKLfk.enCokHedef(gecenMs: c) { return c }
        let k = SKLaserSabitleri.kosuMs
        for b in [k / 3, (2 * k) / 3] where b > c && hedefler.count < SKLfk.enCokHedef(gecenMs: b) {
            return b
        }
        return .infinity
    }

    /// `sinir`e kadar (dâhil ya da hariç) bütün iç olayları sırayla işler; koşu sonu ve sonrası işlenmez.
    private func ilerle(_ sinir: Double, dahil: Bool) {
        while true {
            var sonecek: SKLaserHedef?
            for h in hedefler where sonecek == nil || h.sonme < sonecek!.sonme { sonecek = h }
            let tSonme = sonecek?.sonme ?? .infinity
            let tKirilma = kombo > 0 ? max(pencereSonu, simdi) : .infinity
            let tDogum = dogumAni()
            let t = min(tSonme, tKirilma, tDogum)
            if t >= SKLaserSabitleri.kosuMs || (dahil ? t > sinir : t >= sinir) { return }
            simdi = t
            if t == tSonme { sondur(sonecek!) } else if t == tKirilma { kombuKir(t) } else { dogur(t) }
        }
    }

    /// Ekran karesi: `t`ye kadar olanları işler (dâhil). Geri gitmez.
    func ilerle(_ t: Double) {
        guard !bitti else { return }
        ilerle(min(t, SKLaserSabitleri.kosuMs), dahil: true)
    }

    // MARK: - Defter olayları (oyuncu)

    /// Defter anı: kesin artan ve İŞLENMİŞ son iç olaydan önce değil (geç
    /// teslim edilen dokunuş — ör. kaydırma görünümünün gecikmesi — motorun
    /// zaten işlediği bir sönme/doğumun öncesine yazılırsa sunucu olayları
    /// başka sırayla oynar); koşu sonuna ulaşan basış kabul edilmez.
    private func defterAni(_ t: Double) -> Double? {
        guard !bitti else { return nil }
        let t0 = max(t, simdi)
        let a = t0 <= sonDefterAni ? sonDefterAni.nextUp : t0
        guard a < SKLaserSabitleri.kosuMs else { return nil }
        sonDefterAni = a
        return a
    }

    private func zarAt() -> SKLfkDusus {
        let d = SKLfk.dususAt(tohum: tohum, kosuId: kosuId, indeks: zar, kombo: Double(kombo),
                              bonusYuzde: etkiler.dusmeYuzde + (sansli ? 100 : 0),
                              zorla: esyaZorla ? .item : nil)
        zar += 1
        sansli = false
        dususler.append(d)
        switch d {
        case .gold(let g, _): keseGold += Double(g)
        case .esya: esyaZorla = false
        case .yok: break
        }
        return d
    }

    private func vur(_ h: SKLaserHedef, _ t: Double) {
        hedefler.removeAll { $0.indeks == h.indeks }
        let tepki = t - h.dogum
        kombo += asiriYuk > 0 ? 2 : 1
        if asiriYuk > 0 { asiriYuk -= 1 }
        enIyiKombo = max(enIyiKombo, kombo)
        isabet += 1
        tepkiToplami += min(1, tepki / h.omur)
        let p = SKLfk.vurusPuani(kombo: Double(kombo), tepkiMs: tepki, omurMs: h.omur, bonusYuzde: etkiler.puanYuzde)
        puan += p
        pencereMaks = SKLfk.komboPenceresiMs(Double(kombo), bonusMs: etkiler.pencereMs)
        pencereSonu = t + pencereMaks / (1 - etkiler.erimeYuzde / 100)
        olaylar.append(.vuruldu(h, puan: p, kombo: kombo))
        let kademe = kombo / SKLaserSabitleri.dusmeAraligi
        if kademe > dusukKademe {
            dusukKademe = kademe
            let d: SKLfkDusus? = zar < SKLaserSabitleri.enCokZar ? zarAt() : nil
            olaylar.append(.komboKademesi(kombo: kombo, dusus: d))
        }
    }

    /// Oyuncu `kod` tuşuna `t` anında bastı. Dönüş: vuruş mu.
    /// Yalnız hedef olabilen tuşlar (`SKLfk.hedefKodlari`) çağırır.
    @discardableResult
    func bas(_ kod: String, _ t: Double) -> Bool {
        guard let a = defterAni(t) else { return false }
        ilerle(a, dahil: true)
        simdi = max(simdi, a)
        if let h = hedefler.first(where: { $0.kod == kod }) {
            defter.hits.append(.init(i: h.indeks, tMs: a))
            vur(h, a)
            return true
        }
        defter.misses.append(a)
        yanlis += 1
        olaylar.append(.yanlis(kod))
        kombuKir(a)
        return false
    }

    /// Yuvadaki eşyanın gücü (prototip `activate`): koşu başına bir kez.
    func gucAtes(_ esyaId: String, _ t: Double) {
        guard !bitti, let d = donanim.first(where: { $0.id == esyaId }), !kullanilan.contains(esyaId) else { return }
        if d.esya.taban.aktif.id == "lock-on" {
            olaylar.append(.kilitOdakta)
            return
        }
        guard let a = defterAni(t) else { return }
        ilerle(a, dahil: true)
        simdi = max(simdi, a)
        defter.powers.append(.init(itemId: esyaId, tMs: a))
        kullanilan.insert(esyaId)
        switch d.esya.taban.aktif.id {
        case "slow-glow": yavasSonu = a + Double(d.esya.taban.aktif.sureMs)
        case "overcharge": asiriYuk = 8
        case "lucky-strike": sansli = true
        default: kalkan = true
        }
        olaylar.append(.gucAtesi(esyaId, d.esya.taban))
    }

    /// Koşu sonu: kalan iç olaylar işlenir, defter kapanır.
    @discardableResult
    func bitir() -> SKLaserDefter {
        if !bitti {
            ilerle(SKLaserSabitleri.kosuMs, dahil: false)
            defter.endedMs = SKLaserSabitleri.kosuMs
            bitti = true
        }
        return defter
    }

    // MARK: - Okuma

    func hud(_ t: Double) -> SKLaserHud {
        SKLaserHud(kalanMs: max(0, SKLaserSabitleri.kosuMs - t), puan: puan, kombo: kombo,
                   pencere: kombo > 0 ? max(0, min(1, (pencereSonu - t) / pencereMaks)) : 0,
                   isabet: isabet, kacan: sonen + yanlis, zar: zar)
    }

    /// Sunucu `replayLaser` özetinin önizlemesi (bitişten sonra anlamlı).
    var onizleme: SKLaserOnizleme {
        let ort = isabet > 0 ? tepkiToplami / Double(isabet) : 1
        let k = SKLfk.laserKalitesi(enIyiKombo: Double(enIyiKombo), isabet: Double(isabet), iska: Double(sonen),
                                    yanlis: Double(yanlis), ortTepkiOrani: ort)
        let n = SKLfk.not(kalite: k)
        let kg = isabet > 0 ? SKLfk.kosuGold(not: n, goldYuzde: etkiler.goldYuzde) : 0
        return SKLaserOnizleme(puan: puan, isabet: isabet, sonen: sonen, yanlis: yanlis, enIyiKombo: enIyiKombo,
                               ortTepkiOrani: ort, kalite: k, not: n, kosuGold: kg, keseGold: keseGold,
                               gold: ((kg + keseGold) * 100 + 0.5).rounded(.down) / 100,
                               dususler: dususler, dogan: dogan)
    }
}
