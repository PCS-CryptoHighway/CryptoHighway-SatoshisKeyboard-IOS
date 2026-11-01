// faz_parlaklik_547b — `P01Faz547bOlcum` karelerinden LIVE rozet noktası ve P01 açık tur dairesinin parlaklığı.
// Kullanım: swift tools/perf/faz_parlaklik_547b.swift <ölçek> <rozet x y w h> <iz x y w h> <açık daire sırası> <kare.png …>
// Bölge: rozet noktası = rozetin sol iç payı (6 pt iç boşluk + 6 pt nokta); daire = izin `sira`ıncı 14 pt dairesi
// (aralık 6 pt). Çıktı her kare için en parlak %20 pikselin ortalama luminansı (0…255). Nöbet değildir.
import AppKit

let a = CommandLine.arguments
let s = Double(a[1])!
let r = (2...5).map { Double(a[$0])! }, iz = (6...9).map { Double(a[$0])! }
let sira = Double(a[10])!
let rozetBolge = CGRect(x: r[0] + 3, y: r[1] + r[3] / 2 - 6, width: 12, height: 12)
let cap = iz[3] < 14 ? iz[3] : 14
let daireBolge = CGRect(x: iz[0] + sira * (cap + 6), y: iz[1] + (iz[3] - cap) / 2, width: cap, height: cap)

func parlaklik(_ rep: NSBitmapImageRep, _ b: CGRect) -> Double {
    var l: [Double] = []
    for y in Int(b.minY * s)..<Int(b.maxY * s) {
        for x in Int(b.minX * s)..<Int(b.maxX * s) {
            guard let c = rep.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
            l.append(255 * (0.2126 * c.redComponent + 0.7152 * c.greenComponent + 0.0722 * c.blueComponent))
        }
    }
    l.sort(by: >)
    let n = max(1, l.count / 5)
    return l.prefix(n).reduce(0, +) / Double(n)
}

print("kare\trozet\tdaire")
for yol in a.dropFirst(11) {
    guard let rep = NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: yol))) else { continue }
    print(String(format: "%@\t%.1f\t%.1f", (yol as NSString).lastPathComponent, parlaklik(rep, rozetBolge), parlaklik(rep, daireBolge)))
}
