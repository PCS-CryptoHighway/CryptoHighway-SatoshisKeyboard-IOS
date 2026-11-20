// #136 · x136_son_islem_guard'ın swiftc vakası — `SKTerminalTazelik.swift` ile birlikte derlenir.
// KARAR 169: akış canlı ve sembol sessizse kilit cümlesi «son işlem», gerçek kopmada OFFLINE.
import Foundation

var gecen = 0, toplam = 0
func vaka(_ ad: String, _ kosul: Bool) { toplam += 1; if kosul { gecen += 1 } else { print("🔴 \(ad)") } }

typealias T = SKTerminalTazelik
let bayatYas = T.tazeMs + 1, tazeYas = T.tazeMs

// Hâl → söz: `hal` gerçek okuyucu kararıdır, `kilitSonIslem` sözü seçer.
func soz(_ h: T.Hal, veriTamam: Bool = true) -> String {
    T.kilitSonIslem(durumSonIslem: h == .sonIslem, veriTamam: veriTamam) ? "sonIslem" : "cevrimdisi"
}
let sessiz = T.hal(adresVar: true, soketBagli: true, soketBaglaniyor: false,
                   sonTikYasiMs: bayatYas, akisYasiMs: tazeYas, baglanmaSuresiMs: nil)
let kopuk = T.hal(adresVar: true, soketBagli: false, soketBaglaniyor: false,
                  sonTikYasiMs: bayatYas, akisYasiMs: tazeYas, baglanmaSuresiMs: nil)
let akisOlu = T.hal(adresVar: true, soketBagli: true, soketBaglaniyor: false,
                    sonTikYasiMs: bayatYas, akisYasiMs: bayatYas, baglanmaSuresiMs: nil)
let hicTikYokSureDoldu = T.hal(adresVar: true, soketBagli: true, soketBaglaniyor: false,
                               sonTikYasiMs: nil, akisYasiMs: tazeYas, baglanmaSuresiMs: T.baglanmaMs + 1)
let adresYok = T.hal(adresVar: false, soketBagli: true, soketBaglaniyor: false,
                     sonTikYasiMs: bayatYas, akisYasiMs: tazeYas, baglanmaSuresiMs: nil)

vaka("V1 akış canlı + sembol sessiz → .sonIslem", sessiz == .sonIslem)
vaka("V2 sessiz sembolde söz «son işlem»", soz(sessiz) == "sonIslem")
vaka("V3 soket kopuk → OFFLINE sözü", soz(kopuk) == "cevrimdisi")
vaka("V4 akış ölü (bütün semboller bayat) → OFFLINE sözü", soz(akisOlu) == "cevrimdisi")
vaka("V5 hiç tik yok, bağlanma süresi doldu, akış canlı → «son işlem»", soz(hicTikYokSureDoldu) == "sonIslem")
vaka("V6 adres yok → OFFLINE sözü", soz(adresYok) == "cevrimdisi")
vaka("V7 sessiz ama önizleme eksik → OFFLINE sözü", soz(sessiz, veriTamam: false) == "cevrimdisi")
vaka("V8 bağlanıyor hâli «son işlem» demez", soz(.baglaniyor) == "cevrimdisi")
vaka("V9 canlı hâli «son işlem» demez", soz(.canli) == "cevrimdisi")

print("x136 son islem vakalari \(gecen)/\(toplam)")
exit(gecen == toplam ? 0 : 1)
