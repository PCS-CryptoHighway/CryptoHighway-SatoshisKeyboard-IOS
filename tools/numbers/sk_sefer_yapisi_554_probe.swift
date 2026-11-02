// sk_sefer_yapisi_554_probe.swift — 554 K1: oynatıcı tazelemesinde reveal yalnız YAPI değişince (DAVRANIŞ sınavı).
// `sk_sefer_yapisi_554_guard.py` bunu `SKSeferYapisi.swift` ile swiftc'de derler ve koşar. Her vaka bir reveal anıdır
// (P01–P09 tur kapanışı → karne · yeni tur · kaçırma · VOID · sefer bitti/iflas) ya da saf veri tazelemesidir (P08 saniyelik
// `gorunurDurum`: reveal YOK). Satır başı vaka adıdır; çıkış 0 = hepsi beklenen gibi.
import Foundation

@main
struct Probe {
    static func main() {
        typealias T = (id: String, durum: String, anlar: Int)
        let t1k: T = ("t1", "KAPANDI", 0), t2a: T = ("t2", "ACIK", 0), t2k: T = ("t2", "KAPANDI", 0)
        func iz(_ durum: String, _ turlar: [T]) -> [String] { SKSeferYapisi.iz(durum: durum, araKarne: false, turlar: turlar) }
        let acik = iz("ACIK", [t1k, t2a])
        var hata = 0
        func vaka(_ ad: String, _ eski: [String]?, _ yeni: [String], beklenen: Bool) {
            let r = SKSeferYapisi.degisti(eski: eski, yeni: yeni)
            if r != beklenen { print("🔴 \(ad): \(r) (beklenen \(beklenen))"); hata += 1 } else { print("✅ \(ad)") }
        }
        vaka("ilk okuma reveal", nil, acik, beklenen: true)
        vaka("saf veri tazelemesi (P08 saniyelik gorunurDurum) reveal YOK", acik, acik, beklenen: false)
        vaka("tur kapanışı → karne (P01/P04/P06/P07/P08)", acik, iz("ACIK", [t1k, t2k]), beklenen: true)
        vaka("yeni tur açıldı", iz("ACIK", [t1k, t2k]),
             iz("ACIK", [t1k, t2k, ("t3", "ACIK", 0)]), beklenen: true)
        vaka("sunucu turu açtı (P02/P03/P05 BEKLIYOR)", acik, iz("ACIK", [t1k, t2a, ("t3", "BEKLIYOR", 0)]), beklenen: true)
        vaka("kaçırıldı (P05 KACIRILDI_GECERLI)", iz("ACIK", [t1k, ("t2", "BEKLIYOR", 0)]),
             iz("ACIK", [t1k, ("t2", "KACIRILDI_GECERLI", 0)]), beklenen: true)
        vaka("VOID (OFFLINE'da dolum)", acik, iz("ACIK", [t1k, ("t2", "VOID", 0)]), beklenen: true)
        vaka("sefer BITTI", iz("ACIK", [t1k, t2k]), iz("BITTI", [t1k, t2k]), beklenen: true)
        vaka("sefer IFLAS (P08)", iz("ACIK", [t1k, t2k]), iz("IFLAS", [t1k, t2k]), beklenen: true)
        // İniş d1 Z1: tur içindeki anlar — P09 ara karnesi (nil → değer) · P09 okuma sayısı · P06 parça dolumu sayısı.
        typealias TA = (id: String, durum: String, anlar: Int)
        let bir: [TA] = [("t1", "ACIK", 1)]
        vaka("P09 ara karne geldi (araKarne nil → değer)", SKSeferYapisi.iz(durum: "ACIK", araKarne: false, turlar: bir),
             SKSeferYapisi.iz(durum: "ACIK", araKarne: true, turlar: bir), beklenen: true)
        vaka("P09 yeni okuma kilitlendi (okuma sayısı 1 → 2)", SKSeferYapisi.iz(durum: "ACIK", araKarne: false, turlar: bir),
             SKSeferYapisi.iz(durum: "ACIK", araKarne: false, turlar: [("t1", "ACIK", 2)]), beklenen: true)
        vaka("P06 parça doldu (dolum sayısı 2 → 3)", SKSeferYapisi.iz(durum: "ACIK", araKarne: false, turlar: [("t1", "ACIK", 2)]),
             SKSeferYapisi.iz(durum: "ACIK", araKarne: false, turlar: [("t1", "ACIK", 3)]), beklenen: true)
        vaka("an sayısı aynı, sayılar değişti → reveal YOK", SKSeferYapisi.iz(durum: "ACIK", araKarne: true, turlar: [("t1", "ACIK", 2)]),
             SKSeferYapisi.iz(durum: "ACIK", araKarne: true, turlar: [("t1", "ACIK", 2)]), beklenen: false)
        let biçim = SKSeferYapisi.iz(durum: "ACIK", araKarne: false, turlar: [("a", "ACIK", 0)])
        if biçim != ["ACIK", "-", "a:ACIK:0"] { print("🔴 iz biçimi: \(biçim)"); hata += 1 } else { print("✅ iz biçimi durum + araKarne + id:durum:anlar") }
        exit(hata == 0 ? 0 : 1)
    }
}
