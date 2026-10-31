// sk_p02_parcalari_548_probe.swift — iOS Brif 548 (R3 I6) P02 parçaları saf katmanı DAVRANIŞ sınavı.
// `sk_p02_parcalari_548_guard.py` bunu `SKP02Parcalari.swift`in `P02-SAF:BAS…SON` bloğu + `SKDefterSunum.swift` + çekirdek
// (`SKSayi` · `SKSanalDolar` …) + dosyadan kesilen `SKHamJSON` · `SKTrainTurDurumu` ile swiftc'de derler. Fikstürün karneleri
// Server `p02Karnesi`nin GERÇEK çıktısıdır (tsx ile üretildi); beklenen değerler elle, pilot atfıyla yazıldı.
// Satır başı yasa adıdır (D1 çözüm · D2 çıktı); çıkış 0 = her vaka beklenenle birebir.
import Foundation

struct FEgri: Decodable {
    let ad: String
    let karne: String
    let toplam: Int?
    let en: String?
    let tr: String?
    let dusus: [Int]?
    let gun: [Int]
    let rol: String
    let alt: Double
    let ust: Double
    let esik: Int?
    let sayac: String
    let uzunluk: Int
}

struct FYok: Decodable {
    let ad: String
    let karne: String?
}

struct FMini: Decodable {
    let ad: String
    let karne: String?
    let bas: Int
    let bak: Int
    let en: [String?]
    let tr: [String?]
}

struct FGun: Decodable {
    let ad: String
    let karne: String?
    let beklenen: String?
}

struct FDizi: Decodable {
    let ad: String
    let kapanan: [[Int]]
    let beklenen: [Bool]
}

struct FSon: Decodable {
    let ad: String
    let turlar: [[SKHamJSON]]
    let beklenen: String?
}

struct Fikstur: Decodable {
    let karneler: [String: [String: SKHamJSON]]
    let egri: [FEgri]
    let egriYok: [FYok]
    let mini: [FMini]
    let gun: [FGun]
    let dizi: [FDizi]
    let sonSinyal: [FSon]
}

@main
struct Probe {
    static func main() {
        let a = CommandLine.arguments
        guard a.count > 1, let veri = FileManager.default.contents(atPath: a[1]) else {
            print("D1 fikstür okunamadı"); exit(1)
        }
        let f: Fikstur
        do { f = try JSONDecoder().decode(Fikstur.self, from: veri) } catch {
            print("D1 fikstür çözülemedi: \(error)"); exit(1)
        }
        var hata = 0
        func yaz(_ s: String) { print("D2 " + s); hata += 1 }

        for v in f.egri {
            guard let k = f.karneler[v.karne] else { print("D1 \(v.ad): karne `\(v.karne)` yok"); hata += 1; continue }
            for (dil, beklenen) in [(SKParaDili.en, v.en), (SKParaDili.tr, v.tr)] {
                guard let e = SKP02Sunum.egri(k, toplam: v.toplam, dil: dil) else { yaz("\(v.ad)/\(dil): eğri nil"); continue }
                if e.dipEtiketi != beklenen { yaz("\(v.ad)/\(dil): dip etiketi \(e.dipEtiketi ?? "nil") ≠ \(beklenen ?? "nil")") }
                let d = e.dusus.map { [$0.tepeIslem, $0.dipIslem, $0.tepeP1x, $0.dipP1x] }
                if d != v.dusus { yaz("\(v.ad): düşüş \(String(describing: d)) ≠ \(String(describing: v.dusus))") }
                if e.gunAyraclari != v.gun { yaz("\(v.ad): gün ayracı \(e.gunAyraclari) ≠ \(v.gun)") }
                if e.rol.rawValue != v.rol { yaz("\(v.ad): rol \(e.rol.rawValue) ≠ \(v.rol)") }
                if e.alt != v.alt || e.ust != v.ust { yaz("\(v.ad): ölçek \(e.alt)…\(e.ust) ≠ \(v.alt)…\(v.ust)") }
                if e.esikP1x != v.esik { yaz("\(v.ad): ½ END eşiği \(String(describing: e.esikP1x)) ≠ \(String(describing: v.esik))") }
                if e.sayac != v.sayac { yaz("\(v.ad): sayaç \(e.sayac) ≠ \(v.sayac)") }
                if e.uzunluk != v.uzunluk { yaz("\(v.ad): uzunluk \(e.uzunluk) ≠ \(v.uzunluk)") }
                // Noktalar sunucunun `egri[]`'si birebir (sıra · bakiye) — istemci nokta uydurmaz/atlamaz.
                let ham = (k["egri"] ?? .yok).dizi
                if e.noktalar.count != ham.count ||
                    zip(e.noktalar, ham).contains(where: { Double($0.bakiyeP1x) != $1["bakiyeP1x"].sayi || Double($0.islem) != $1["islem"].sayi }) {
                    yaz("\(v.ad): noktalar sunucunun egri[]'sinden farklı")
                }
                // Konum: başlangıç solda, son nokta uzunluk oranında; dip noktası ölçeğin altında (y = 1).
                if e.x(0) != 0 || abs(e.x(Double(e.uzunluk)) - 1) > 1e-12 { yaz("\(v.ad): x ölçeği uçlarda değil") }
                if let dd = e.dusus, Double(dd.dipP1x) == e.alt, abs(e.y(dd.dipP1x) - 1) > 1e-12 { yaz("\(v.ad): dip y≠1") }
            }
        }
        for v in f.egriYok {
            let k = v.karne.flatMap { f.karneler[$0] } ?? [:]
            if SKP02Sunum.egri(k, toplam: 30, dil: .en) != nil { yaz("\(v.ad): eğri çizilmemeliydi (sözleşme dışı)") }
        }
        for v in f.mini {
            let k = v.karne.flatMap { f.karneler[$0] }
            if v.karne != nil && k == nil { print("D1 \(v.ad): karne yok"); hata += 1; continue }
            for (dil, b) in [(SKParaDili.en, v.en), (SKParaDili.tr, v.tr)] {
                let m = SKP02Sunum.miniKart(karne: k, baslangicP1x: v.bas, bakiyeP1x: v.bak, dil: dil)
                if m.bakiye != b[0] { yaz("mini \(v.ad)/\(dil): bakiye \(m.bakiye ?? "nil") ≠ \(b[0] ?? "nil")") }
                if m.degisim != b[1] { yaz("mini \(v.ad)/\(dil): değişim \(m.degisim) ≠ \(b[1] ?? "nil")") }
                if (m.degisim == "—") != (m.degisimDegeri == nil) { yaz("mini \(v.ad): değişim rengi metinle tutarsız") }
            }
        }
        for v in f.gun {
            let k = v.karne.flatMap { f.karneler[$0] }
            for dil in [SKParaDili.en, .tr] {
                let g = SKP02Sunum.gunDoldu(k, dil: dil)
                if g != v.beklenen { yaz("gün \(v.ad)/\(dil): \(g ?? "nil") ≠ \(v.beklenen ?? "nil")") }
            }
        }
        for v in f.dizi {
            let s = SKP02Sunum.sonucDizisi(v.kapanan.map { SKP02Sunum.Kapanan(sira: $0[0], netP1x: $0[1]) })
            if s != v.beklenen { yaz("dizi \(v.ad): \(s) ≠ \(v.beklenen)") }
            if SKP02Sunum.diziYokMetni(s) != (v.beklenen.isEmpty ? "—" : nil) { yaz("dizi \(v.ad): yer tutucu yanlış") }
            if s.count > SKP02Sunum.diziUzunlugu { yaz("dizi \(v.ad): uzunluk \(s.count) > 5") }
        }
        for v in f.sonSinyal {
            let t: [(sira: Int, durum: SKTrainTurDurumu)] = v.turlar.compactMap { r in
                guard let n = r[0].sayi, case .metin(let d) = r[1], let du = SKTrainTurDurumu(rawValue: d) else { return nil }
                return (sira: Int(n), durum: du)
            }
            let s: String? = SKP02Sunum.sonSinyal(t).map { $0 == .hata ? "hata" : "gecerli" }
            if s != v.beklenen { yaz("son sinyal \(v.ad): \(s ?? "nil") ≠ \(v.beklenen ?? "nil")") }
        }
        if SKP02Sunum.diziUzunlugu != 5 { yaz("dizi tavanı \(SKP02Sunum.diziUzunlugu) ≠ 5 (pilot slice(-5))") }
        if hata > 0 { exit(1) }
        print("PROBE ✅ eğri \(f.egri.count) · mini \(f.mini.count) · gün \(f.gun.count) · dizi \(f.dizi.count) · son sinyal \(f.sonSinyal.count) (EN+TR)")
    }
}
