// #378 çekirdek sınavı — nöbet `SKUyanisBaglantiKarari` ile `SKUyanisKimlikKlavyesi.coz(tier:…)`
// gövdesini kaynaktan keser, gerçek `SKKlavyeMerdiveni.swift` ile derler. Çıktı tek satır JSON.
// Yalnız `uyanis_kimlik_klavye_378_guard` derler.

import Foundation

public enum SKParaDili { case en, tr }
public enum SKSayi { public static func kaldirac(_ x: Double, dil: SKParaDili, hane: Int = 1) -> String { "" } }

@main
struct P378 {
    static func main() {
        var v: [(String, Bool)] = []
        let a = K378.coz(tier: "STANDARD", plus: 3, legend: false, leverage: 1.3, sunucuAdi: "x")
        v.append(("(a) STANDARD +3 → merdiven adı + sunucu kaldıracı", a == .kusanili(ad: "Satoshi's Keyboard Standard +3", kaldirac: 1.3)))
        let p = K378.coz(tier: "ancient_legendary", plus: 0, legend: false, leverage: 101, sunucuAdi: "x")
        v.append(("Prisma yazımı ANCIENT_LEGENDARY çözülür", p == .kusanili(ad: "Satoshi's Keyboard Ancient Legendary +0", kaldirac: 101)))
        let d = K378.coz(tier: "pal", plus: 0, legend: true, leverage: 250, sunucuAdi: "x")
        v.append(("(d) legend → «Satoshi's Keyboard»", d == .kusanili(ad: "Satoshi's Keyboard", kaldirac: 250)))
        let u = K378.coz(tier: "uydurma", plus: 2, legend: false, leverage: 2, sunucuAdi: "Sunucu Adı")
        v.append(("tanınmayan kademe → sunucunun adı (uydurma yok)", u == .kusanili(ad: "Sunucu Adı", kaldirac: 2)))
        v.append(("(e) canAsk=false → sorulmaz", !SKUyanisBaglantiKarari.sor(bagli: false, canAsk: false)))
        v.append(("canAsk=true → sorulur", SKUyanisBaglantiKarari.sor(bagli: false, canAsk: true)))
        v.append(("connectPrompt yok → sorulur (eski Server)", SKUyanisBaglantiKarari.sor(bagli: false, canAsk: nil)))
        v.append(("bağlı → sorulmaz (canAsk true olsa da)", !SKUyanisBaglantiKarari.sor(bagli: true, canAsk: true)))
        let json = v.map { #"{"ad":"\#($0.0)","tuttu":\#($0.1)}"# }.joined(separator: ",")
        print("[\(json)]")
    }
}
