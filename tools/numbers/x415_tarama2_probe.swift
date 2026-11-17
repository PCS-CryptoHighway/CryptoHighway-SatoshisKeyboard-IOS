// X415 TARAMA 2 — `x415_tarama2_guard.py` S2 / Ş2 bunu `TallySayi.swift` + `TurkceSayiEki.swift` ile swiftc'de derler ve
// koşar. Satırlar stdin'den gelir (sekmeyle ayrık): `B <dil> <binlik> <şablon> <sayı…>` → biçimli metin;
// `I <adet> <enGenis> <aralik> <genişlik>` → sütun sayısı. Gruplama `binlikGrupla` ile aynı kural (üçlü, `binlik` ayraç).
import Foundation

@main
struct X415Probe {
    static func grupla(_ n: Int64, _ binlik: String) -> String {
        let r = Array(String(n.magnitude))
        var out = ""
        for (i, ch) in r.enumerated() {
            if i > 0 && (r.count - i) % 3 == 0 { out += binlik }
            out.append(ch)
        }
        return (n < 0 ? "-" : "") + out
    }

    static func main() {
        while let satir = readLine() {
            let p = satir.components(separatedBy: "\t")
            if p.first == "B", p.count >= 4 {
                let dil = p[1], binlik = p[2], sablon = p[3]
                let args: [CVarArg] = p.dropFirst(4).map { Int($0) ?? 0 }
                let g = TallySayi.gruplu(sablon, args, bicim: { grupla($0, binlik) })
                print(TurkceSayiEki.bicimle(g.sablon, g.args, dil: dil))
            } else if p.first == "I", p.count == 5 {
                let s = TallySayi.sutunSayisi(adet: Int(p[1]) ?? 0, enGenis: CGFloat(Double(p[2]) ?? 0),
                                              aralik: CGFloat(Double(p[3]) ?? 0), genislik: CGFloat(Double(p[4]) ?? 0))
                print(s)
            } else {
                print("?")
            }
        }
    }
}
