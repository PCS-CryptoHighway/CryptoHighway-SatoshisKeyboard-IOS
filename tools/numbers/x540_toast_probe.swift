// x540_toast_probe.swift — #540 (sk-orkestra, #365 sürüş) P04 tost↔satır eşlemesi davranış sınavı.
// `x540_toast_satir_guard.py` bunu 545 probe'unun kesimiyle derler (aynı fikstür). Çıkış 0 = hepsi birebir.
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
        func s(_ id: String?, _ l: [String]) -> String { SKBolgeSunum.toastSatiri(toastKimligi: id, satirlar: l) ?? "nil" }
        // E1 · tost kimliği «bölge·olay» → tost değen bölgenin satırına yerleşir (#540: tost + satır aynı anda görünür).
        bak(s("e2·degdi", ["e1", "e2", "w1"]) == "e2", "D5 E1 tost değen bölgenin satırında değil: \(s("e2·degdi", ["e1", "e2", "w1"]))")
        bak(s("h1·tuttu", ["h1"]) == "h1", "D5 E1 tuttu tostu satırda değil")
        // E2 · satırı olmayan bölge (önceki tur, ekrandan düşmüş) → satır yok, tost grafikte kalır (sessiz yutma yok).
        bak(s("b9·kirildi", ["e1", "e2"]) == "nil", "D5 E2 satırı olmayan bölgenin tostu bir satıra yapıştı: \(s("b9·kirildi", ["e1", "e2"]))")
        bak(s(nil, ["e1"]) == "nil", "D5 E2 tost yokken satır uyduruldu")
        // E3 · kimlikte ayraç yoksa bölge çıkarılmaz.
        bak(s("e2", ["e2"]) == "nil", "D5 E3 ayraçsız kimlikten bölge uyduruldu")
        // E4 · bölge kimliğinin kendisi ayraç içerse son parça olaydır.
        bak(s("a·b·degdi", ["a·b"]) == "a·b", "D5 E4 ayraçlı bölge kimliği çözülmedi: \(s("a·b·degdi", ["a·b"]))")
        // D6 · kaydırma kapısı: yalnız oyuncu çizmiyor + elle kaydırmıyor + satır zaten görünür değilken kaydır.
        func k(_ c: Bool, _ e: Bool, _ g: Bool) -> Bool { SKBolgeSunum.kaydirilsin(cizimde: c, elleKaydiriyor: e, satirGorunur: g) }
        bak(k(false, false, false) == true, "D6 serbest + satır görünmez → kaydırmalı")
        bak(k(true, false, false) == false, "D6 oyuncu çizerken kaydırıldı (taslak elden kayar)")
        bak(k(false, true, false) == false, "D6 oyuncu elle kaydırırken kaydırıldı (parmakla savaş)")
        bak(k(false, false, true) == false, "D6 satır zaten görünürken kaydırıldı")
        bak(k(true, true, true) == false, "D6 üç engel birden → kaydırıldı")
        print(hata == 0 ? "PROBE ✅ x540 tost-satır \(vaka) vaka" : "PROBE 🔴 x540")
        exit(hata == 0 ? 0 : 1)
    }
}
