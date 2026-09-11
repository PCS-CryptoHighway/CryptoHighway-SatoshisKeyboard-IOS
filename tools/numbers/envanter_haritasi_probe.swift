// ENVANTER HARİTASI — SAF HESAP PROBE'U (2026-09-10)
//
// `xcodebuild` bu makinede yok; SwiftUI gövdesi derlenemez. Haritanın SAYIYLA
// konuşan yarısı (`HaritaHesap.swift`) saf Swift'tir ve BURADA derlenip KOŞAR.
// Derlenmeyen kanıt kanıt değildir; bu dosya o kanıtı üretir.
//
// Koşum (depo kökünden):
//   swiftc -o /tmp/envanter_haritasi_probe \
//     CryptoHighway/Components/Inventory/HaritaHesap.swift \
//     tools/numbers/envanter_haritasi_probe.swift && /tmp/envanter_haritasi_probe
//
// Stub: gerçek `HaritaKarti` Decodable + SwiftUI'ya bağlı; burada yalnız
// hesabın gördüğü iki alanı taşıyan bir ikiz. Uyumu `HaritaHesap.swift`teki
// `extension HaritaKarti: HaritaKartiGibi {}` sağlar — stub conformance YAZMAZ.
import Foundation

struct HaritaKarti {
    let itemCode: String
    let sahip: Bool
}

struct Kanal: Equatable {
    let id: String
}

@main
enum Probe {
    static var basarisiz = 0
    static func sina(_ kosul: Bool, _ ad: String) {
        if kosul { print("  ✅ \(ad)") } else { basarisiz += 1; print("  ✕ \(ad)") }
    }

    static func main() {

        // ── Evren: doktrin + sarf DIŞARIDA, sıra SUNUCUNUN ─────────────────────────
        let katalog: [HaritaKarti] = [
            HaritaKarti(itemCode: "APS_MASTER", sahip: true),
            HaritaKarti(itemCode: "BUSHIDO_ZANSHIN_BLADE", sahip: false),   // doktrin → dışarı
            HaritaKarti(itemCode: "GOLD", sahip: true),                     // sarf → dışarı
            HaritaKarti(itemCode: "ITM_003", sahip: false),
            HaritaKarti(itemCode: "KEYBOARD", sahip: true),
            HaritaKarti(itemCode: "MOMENTUM_LENS", sahip: false),
            HaritaKarti(itemCode: "REFINEMENT_BOOST_SCROLL", sahip: false), // sarf → dışarı
        ]
        let doktrin: Set<String> = ["BUSHIDO_ZANSHIN_BLADE"]
        let sarf: Set<String> = ["GOLD", "REFINEMENT_BOOST_SCROLL", "REFINEMENT_COPY_SCROLL"]

        let evren = HaritaBolumuHesap.evren(katalog, doktrinKodlari: doktrin, sarfKodlari: sarf)
        sina(evren.map(\.itemCode) == ["APS_MASTER", "ITM_003", "KEYBOARD", "MOMENTUM_LENS"],
             "evren: doktrin ve sarf dışarıda, sıra korunur")

        // ── Sayım: N = T − H, tek evrenden ─────────────────────────────────────────
        let sayim = HaritaBolumuHesap.sayim(evren)
        sina(sayim == HaritaBolumuHesap.Sayim(haritada: 2, elde: 2, toplam: 4), "sayım: 2 haritada · 2 elde · 4 toplam")
        sina(sayim.tutarli, "sayım tutarlı (N = T − H)")

        // Rastgele evrenlerde de tutarlı: 200 örnek.
        var uretec = SystemRandomNumberGenerator()
        var hepsiTutarli = true
        for _ in 0..<200 {
            let n = Int.random(in: 0...12, using: &uretec)
            let rasgele = (0..<n).map { HaritaKarti(itemCode: "K\($0)", sahip: Bool.random(using: &uretec)) }
            let s = HaritaBolumuHesap.sayim(rasgele)
            if !s.tutarli || s.toplam != n { hepsiTutarli = false }
        }
        sina(hepsiTutarli, "sayım: 200 rastgele evrende N = T − H")

        // ── Elde olmayan: yalnız sahip == false, sıra korunur ───────────────────────
        let acikKartlar = HaritaBolumuHesap.eldeOlmayan(evren)
        sina(acikKartlar.map(\.itemCode) == ["ITM_003", "MOMENTUM_LENS"], "elde olmayan: sıra sunucunun")
        sina(acikKartlar.count == sayim.haritada, "elde olmayan sayısı başlıkla aynı")

        // ── Katlama: tavan 2, sıra DEĞİŞMEZ ────────────────────────────────────────
        let uc = [Kanal(id: "LFA_DROP"), Kanal(id: "RANK_SLICE"), Kanal(id: "TERMINAL_CARAVAN")]
        let kapali = HaritaBolumuHesap.katlanan(uc, acik: false)
        sina(kapali.gorunen == [uc[0], uc[1]] && kapali.gizli == 1, "kapalı: ilk 2 görünür, 1 gizli")
        let acik = HaritaBolumuHesap.katlanan(uc, acik: true)
        sina(acik.gorunen == uc && acik.gizli == 0, "açık: hepsi görünür, 0 gizli")
        let iki = [Kanal(id: "LFA_DROP"), Kanal(id: "TERMINAL_CARAVAN")]
        let ikiKat = HaritaBolumuHesap.katlanan(iki, acik: false)
        sina(ikiKat.gorunen == iki && ikiKat.gizli == 0, "tavanda: katlama yok")
        sina(!HaritaBolumuHesap.katlamaDugmesiVar(2) && HaritaBolumuHesap.katlamaDugmesiVar(3), "'+N' düğmesi yalnız tavan aşılınca")
        let bos: [Kanal] = []
        let bosKat = HaritaBolumuHesap.katlanan(bos, acik: false)
        sina(bosKat.gorunen.isEmpty && bosKat.gizli == 0, "boş kanal listesi: 0 görünür, 0 gizli")

        // Sıra: her hâlde girdinin ÖN EKİ (yeniden sıralama yok).
        var siraKorundu = true
        for n in 0...7 {
            let k = (0..<n).map { Kanal(id: "K\($0)") }
            for a in [false, true] {
                let kat = HaritaBolumuHesap.katlanan(k, acik: a)
                if Array(k.prefix(kat.gorunen.count)) != kat.gorunen { siraKorundu = false }
                if kat.gorunen.count + kat.gizli != n { siraKorundu = false }
            }
        }
        sina(siraKorundu, "katlama: görünen + gizli = n ve görünen daima girdinin ön eki")

        if basarisiz > 0 {
            print("🔴 ENVANTER HARİTASI PROBE — \(basarisiz) sınav düştü")
            exit(1)
        }
        print("✅ ENVANTER HARİTASI PROBE — hesap invaryantları derlendi ve koştu")
    }
}
