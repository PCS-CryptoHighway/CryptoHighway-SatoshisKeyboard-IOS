// x542_odak_probe.swift — #542 (sk-orkestra, #365 sürüş) P04 odak kartı davranış sınavı.
// `x542_odak_guard.py` bunu 545 probe'unun kesimiyle derler (aynı fikstür). Çıkış 0 = hepsi birebir.
import Foundation

enum AppLocale {
    static var paraDili: SKParaDili { .en }
    static var code: String { "en" }
    static func t(_ k: String) -> String { k }
    /// I-P12a-1b: `katalogdan`ın çoğul dalı derlensin diye (bu probe katalogu kendi kapanışıyla verir; çağrılmaz).
    static func cogul(tablo: String?, _ k: String, _ a: [CVarArg]) -> String { k }
}

struct Fikstur: Decodable {
    let surum: Int
    let bolgeler: [SKHamJSON]
}

@main
struct Probe {
    static func main() {
        let a = CommandLine.arguments
        guard a.count >= 2, let veri = FileManager.default.contents(atPath: a[1]),
              let f = try? JSONDecoder().decode(Fikstur.self, from: veri) else {
            print("D0 fikstür okunamadı"); exit(2)
        }
        var hata = 0
        var vaka = 0
        func bak(_ kosul: Bool, _ s: @autoclosure () -> String) {
            vaka += 1
            if !kosul { print(s()); hata += 1 }
        }
        let z = f.bolgeler.compactMap(SKTrainBolgeGorunurDurumu.Bolge.init)
        func id(_ l: [SKTrainBolgeGorunurDurumu.Bolge]) -> String { SKBolgeSunum.odak(l)?.id ?? "nil" }
        // D8a · puanlanan (eval) bölge her şeyin önünde: en son değen.
        bak(id(z) == "e2", "D8 a eval varken odak e2 değil: \(id(z))")
        // D8b · #542: bekleyen bölge varken sonuçlanmış (tuttu/kırıldı/tepkisiz) bölge odak OLMAZ — ATR'ce en yakın bekleyen.
        let bekleyenVarSonuclu = z.filter { $0.st != .eval }
        bak(id(bekleyenVarSonuclu) == "w2", "D8 b bekleyen varken odak sonuçlanmış bölgede: \(id(bekleyenVarSonuclu)) (beklenen w2)")
        let w1h1 = z.filter { ["w1", "h1", "b1"].contains($0.id) }
        bak(id(w1h1) == "w1", "D8 b tek bekleyen w1 + sonuçlanmışlar: \(id(w1h1)) (beklenen w1)")
        // D8c · bekleyen yoksa en son sonuçlanan (resT en büyük): h1.
        let sonuclu = z.filter { ["h1", "b1", "v1", "x1"].contains($0.id) }
        bak(id(sonuclu) == "h1", "D8 c bekleyen yokken en son sonuçlanan h1 değil: \(id(sonuclu))")
        // D8d · VOID/SINANMADI sınanmış sayılmaz; bekleyenin uzaklığı yoksa bölge odak olmaz.
        let yalnizVoid = z.filter { ["v1", "x1"].contains($0.id) }
        bak(id(yalnizVoid) == "nil", "D8 d yalnız void/sınanmadı varken odak uyduruldu: \(id(yalnizVoid))")
        bak(id([]) == "nil", "D8 e bölgesizken odak uyduruldu")
        print(hata == 0 ? "PROBE ✅ x542 odak \(vaka) vaka" : "PROBE 🔴 x542")
        exit(hata == 0 ? 0 : 1)
    }
}
