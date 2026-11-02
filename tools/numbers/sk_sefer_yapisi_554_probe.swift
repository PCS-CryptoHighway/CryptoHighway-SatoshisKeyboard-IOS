// sk_sefer_yapisi_554_probe.swift — 554 K1: oynatıcı tazelemesinde reveal yalnız YAPI değişince (DAVRANIŞ sınavı).
// `sk_sefer_yapisi_554_guard.py` bunu `SKSeferYapisi.swift` ile swiftc'de derler ve koşar. Her vaka bir reveal anıdır
// (P01–P09 tur kapanışı → karne · yeni tur · kaçırma · VOID · sefer bitti/iflas) ya da saf veri tazelemesidir (P08 saniyelik
// `gorunurDurum`: reveal YOK). Satır başı vaka adıdır; çıkış 0 = hepsi beklenen gibi.
import Foundation

@main
struct Probe {
    static func main() {
        typealias T = (id: String, durum: String)
        let t1k: T = ("t1", "KAPANDI"), t2a: T = ("t2", "ACIK"), t2k: T = ("t2", "KAPANDI")
        let acik = SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2a])
        var hata = 0
        func vaka(_ ad: String, _ eski: [String]?, _ yeni: [String], beklenen: Bool) {
            let r = SKSeferYapisi.degisti(eski: eski, yeni: yeni)
            if r != beklenen { print("🔴 \(ad): \(r) (beklenen \(beklenen))"); hata += 1 } else { print("✅ \(ad)") }
        }
        vaka("ilk okuma reveal", nil, acik, beklenen: true)
        vaka("saf veri tazelemesi (P08 saniyelik gorunurDurum) reveal YOK", acik, acik, beklenen: false)
        vaka("tur kapanışı → karne (P01/P04/P06/P07/P08)", acik, SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2k]), beklenen: true)
        vaka("yeni tur açıldı", SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2k]),
             SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2k, ("t3", "ACIK")]), beklenen: true)
        vaka("sunucu turu açtı (P02/P03/P05 BEKLIYOR)", acik, SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2a, ("t3", "BEKLIYOR")]), beklenen: true)
        vaka("kaçırıldı (P05 KACIRILDI_GECERLI)", SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, ("t2", "BEKLIYOR")]),
             SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, ("t2", "KACIRILDI_GECERLI")]), beklenen: true)
        vaka("VOID (OFFLINE'da dolum)", acik, SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, ("t2", "VOID")]), beklenen: true)
        vaka("sefer BITTI", SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2k]), SKSeferYapisi.iz(durum: "BITTI", turlar: [t1k, t2k]), beklenen: true)
        vaka("sefer IFLAS (P08)", SKSeferYapisi.iz(durum: "ACIK", turlar: [t1k, t2k]), SKSeferYapisi.iz(durum: "IFLAS", turlar: [t1k, t2k]), beklenen: true)
        let biçim = SKSeferYapisi.iz(durum: "ACIK", turlar: [("a", "ACIK")])
        if biçim != ["ACIK", "a:ACIK"] { print("🔴 iz biçimi: \(biçim)"); hata += 1 } else { print("✅ iz biçimi durum + id:durum") }
        exit(hata == 0 ? 0 : 1)
    }
}
