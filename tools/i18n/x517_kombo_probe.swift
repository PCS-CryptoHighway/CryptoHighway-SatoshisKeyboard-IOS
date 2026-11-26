// x475_uygulama_dili_guard U8 (#517) probe'u — kombo kısa biçimi tek biçimleyiciden (`formatToShortNumber(_:dil:)`).
// Girdi: argv tam sayılar. Çıktı: her satır `<sayı>\t<EN>\t<TR>` (U+00A0 olduğu gibi).
@main
enum X517KomboProbe {
    static func main() {
        for a in CommandLine.arguments.dropFirst() {
            guard let v = Int(a) else { continue }
            print("\(v)\t\(formatToShortNumber(v, dil: .en))\t\(formatToShortNumber(v, dil: .tr))")
        }
    }
}
