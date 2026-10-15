// İNGİLİZCE SÖZ BÜYÜK HARFİ — prob (iOS Blok 323 · KARAR 110 (e) eki)
//
// `ingilizce_soz_323_guard.py` bu dosyayı GERÇEK `CryptoHighway/Utils/BuyukHarf.swift`
// ile `swiftc` derler. Uygulama dili süreç argümanından gelir
// (`-app_language tr` → UserDefaults argüman alanı; diske yazılmaz).
//
// Kullanım:  prob <dil|kod> <girdi-dosyası> -app_language <tr|en>
// Girdi: satır başına bir metin. Çıktı: satır başına `yeni \u{1F} eski`
//   · yeni = `metin.buyukHarf(.dil|.kod)` (yardımcının bugünkü hâli)
//   · eski = `metin.uppercased(with: <aynı yerel>)` (kelime düzeyi olmadan)

import Foundation

@main
struct IngilizceSozProbu {
    static func main() {
        let a = CommandLine.arguments
        guard a.count >= 3, let girdi = try? String(contentsOfFile: a[2], encoding: .utf8) else {
            print("PROB-HATA argüman ya da girdi yok")
            exit(2)
        }
        let kip: HarfKipi = a[1] == "kod" ? .kod : .dil
        let yerel = kip == .dil ? UygulamaDili.yerel : UygulamaDili.kodYereli
        var satirlar = girdi.components(separatedBy: "\n")
        if satirlar.last == "" { satirlar.removeLast() }
        var cikti = ""
        for s in satirlar {
            cikti += s.buyukHarf(kip) + "\u{1F}" + s.uppercased(with: yerel) + "\n"
        }
        FileHandle.standardOutput.write(cikti.data(using: .utf8)!)
    }
}
