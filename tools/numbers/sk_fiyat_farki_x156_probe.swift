// sk_fiyat_farki_x156_probe — `sk_fiyat_farki_x156_guard`ın derlediği sınav (X156). Nöbet değildir.
// stdin: her satır `fark|referans` (referans `nil` olabilir) → stdout: `EN\tTR`.

@main
struct SKFiyatFarkiProbe {
    static func sayi(_ s: Substring) -> Double { s == "nan" ? .nan : Double(s) ?? .nan }

    static func main() {
        while let satir = readLine() {
            let p = satir.split(separator: "|")
            let f = sayi(p[0])
            let r: Double? = p[1] == "nil" ? nil : sayi(p[1])
            print(SKSayi.fark(f, referans: r, dil: .en) + "\t" + SKSayi.fark(f, referans: r, dil: .tr))
        }
    }
}
