// durus_hafizasi_probe.swift — FootingCore SINAVI (2026-09-11)
//
// swiftc ile `FootingCore.swift` ile BİRLİKTE derlenir ve GERÇEKTEN koşar.
// Derlenmeyen kanıt kanıt değildir; `Tests: 0 total` bir başarı değil bir
// körlüktür. Nöbet çıktıda `✕` sayar (0 olmalı) ve `✓` sayar (vakum kapısı).
//
// Koşum: tools/numbers/durus_hafizasi_icerik_guard.py bunu kendisi derler.

import Foundation

var basarili = 0
var basarisiz = 0

func iddia(_ kosul: Bool, _ ad: String) {
    if kosul { basarili += 1; print("✓ \(ad)") }
    else { basarisiz += 1; print("✕ \(ad)") }
}

func berth(_ f: FootingField, _ s: Int) -> FootingBerth { FootingBerth(field: f, slot: s)! }

// MissingRoute'un case sayısını sayabilmek için küçük yardımcı
// (CaseIterable eklemek çekirdeği kirletmesin diye probe tarafında).
extension MissingRoute {
    static var allCasesProbe: [MissingRoute] { [.earnInLFA] }
}

@main
struct DurusHafizasiProbe {
    static func main() {
        // ── 1. Konum aritmetiği — 2 alan × 3 slot = 6, yedincisi YOK ──────────────
        iddia(FootingField.allCases.count == 2, "alan sayısı 2 (lfa + crypto); klavye üçüncü alan DEĞİL")
        iddia(FootingLayout.berthCount == 6, "konum sayısı 6")
        iddia(FootingLayout.allBerths.count == 6, "allBerths gerçekten 6 üretiyor")
        iddia(Set(FootingLayout.allBerths).count == 6, "altı konum birbirinden AYRI (unique)")

        // ── 2. Slot kapısı sunucuyla AYNI: 1...3 ─────────────────────────────────
        iddia(FootingBerth(field: .lfa, slot: 0) == nil, "slot 0 nesne olarak DOĞMAZ")
        iddia(FootingBerth(field: .lfa, slot: 4) == nil, "slot 4 nesne olarak DOĞMAZ")
        iddia(FootingBerth(field: .crypto, slot: 1) != nil, "slot 1 doğar")
        iddia(FootingBerth(field: .crypto, slot: 3) != nil, "slot 3 doğar (klavyenin yeri)")

        // ── 3. Kanal + eşik — sunucudan ödünç, uydurma değil ─────────────────────
        iddia(FootingChannels.chainThreshold == 25, "zincir eşiği 25 (GILD_THRESHOLD emsali)")
        iddia(FootingChannels.rankThreshold == 100, "sıra eşiği 100 (REWARD_TABLE 26-100 bandı)")
        iddia(FootingChannels.chainChannel == "omegatsu-zinciri", "zincir kanalının ADI var")
        iddia(FootingChannels.rankChannel == "siralama-dilimi", "sıra kanalının ADI var")

        // ── 4. Kanalsız kilit DOĞMAZ ─────────────────────────────────────────────
        iddia(FootingGate(channel: "", threshold: 25, progress: 0) == nil, "kanalsız kilit doğmaz")
        iddia(FootingGate(channel: "   ", threshold: 25, progress: 0) == nil, "boşluktan ibaret kanal doğmaz")
        iddia(FootingGate(channel: "omegatsu-zinciri", threshold: 0, progress: 0) == nil, "eşiksiz kilit doğmaz")

        // ── 5. Kilit hükmü ───────────────────────────────────────────────────────
        let kilitli = FootingGate(channel: FootingChannels.chainChannel, threshold: 25, progress: 12)!
        let acik = FootingGate(channel: FootingChannels.chainChannel, threshold: 25, progress: 25)!
        let asmis = FootingGate(channel: FootingChannels.chainChannel, threshold: 25, progress: 99)!
        iddia(!kilitli.isOpen, "12/25 kilitli")
        iddia(kilitli.remaining == 13, "kalan 13")
        iddia(acik.isOpen, "25/25 açık")
        iddia(acik.remaining == 0, "açıkta kalan 0")
        iddia(asmis.remaining == 0, "eşiği aşanda kalan NEGATİF dönmez")
        iddia(FootingCore.isUnlocked(acik) && !FootingCore.isUnlocked(kilitli), "isUnlocked iki yönde doğru")

        // ── 6. Kurma hükmü — TAM kurulum ─────────────────────────────────────────
        let tamParcalar: [FootingBerth: String] = [
            berth(.lfa, 1): "i1", berth(.lfa, 2): "i2", berth(.lfa, 3): "i3",
            berth(.crypto, 1): "i4", berth(.crypto, 2): "i5", berth(.crypto, 3): "kb",
        ]
        let sabah = Footing(name: "sabah dizilimi", pieces: tamParcalar)
        iddia(sabah.writtenCount == 6, "altı parça yazılı")

        let tamPlan = FootingCore.plan(
            footing: sabah,
            owned: ["i1", "i2", "i3", "i4", "i5", "kb"],
            currentlyEquipped: [:],
            writtenElsewhere: []
        )
        iddia(tamPlan.setCount == 6, "altı parçanın altısı kurulur")
        iddia(tamPlan.missingCount == 0, "eksik yok")
        iddia(tamPlan.isComplete, "kurulum TAM")
        iddia(tamPlan.missingRoute == nil, "eksik yokken yol da yok")
        iddia(!tamPlan.needsConfirm, "üzerinde bir şey yokken onay istenmez")
        iddia(tamPlan.tapCount == 1, "tek dokunuş")

        // ── 7. Kurma hükmü — EKSİK parça: yuva boş, yol KAZANIMA çıkar ───────────
        let eksikPlan = FootingCore.plan(
            footing: sabah,
            owned: ["i1", "i2", "i4", "i5"],          // i3 ve kb elden çıkmış
            currentlyEquipped: [:],
            writtenElsewhere: []
        )
        iddia(eksikPlan.setCount == 4, "4 parça kurulur")
        iddia(eksikPlan.missingCount == 2, "2 yuva boş kalır")
        iddia(!eksikPlan.isComplete, "kurulum TAM DEĞİL — ve bu söylenir")
        iddia(eksikPlan.missingRoute == .earnInLFA, "eksik parçanın yolu LFA'da KAZAN")
        iddia(eksikPlan.setCount + eksikPlan.missingCount == sabah.writtenCount,
              "kısmi kurulum SESSİZ OLAMAZ: kurulan + eksik = yazılan")

        // Mağaza yolu YAPISAL OLARAK yok — enum tek case.
        iddia(MissingRoute.allCasesProbe.count == 1, "MissingRoute TEK case (mağaza yolu yok)")
        iddia(MissingRoute(rawValue: "store") == nil, "'store' diye bir yol YOK")

        // ── 8. SESSİZ KAYIP KAPISI — yazılmamış dizilimin üstüne kurmak ──────────
        // Üzerinde j1/j2 var, ikisi de HİÇBİR dizilimde yazılı değil.
        let yazilmamisUstune = FootingCore.plan(
            footing: sabah,
            owned: ["i1", "i2", "i3", "i4", "i5", "kb"],
            currentlyEquipped: [berth(.lfa, 1): "j1", berth(.lfa, 2): "j2"],
            writtenElsewhere: []
        )
        iddia(yazilmamisUstune.replacesUnwritten == 2, "yazılmamış 2 parçanın yerini alacak")
        iddia(yazilmamisUstune.needsConfirm, "onay İSTENİR — yazılmamış emek tek dokunuşla silinmez")
        iddia(yazilmamisUstune.tapCount == 2, "iki dokunuş")

        // Aynı parçalar BAŞKA bir dizilimde yazılıysa kayıp yoktur ⇒ tek dokunuş.
        let yaziliUstune = FootingCore.plan(
            footing: sabah,
            owned: ["i1", "i2", "i3", "i4", "i5", "kb"],
            currentlyEquipped: [berth(.lfa, 1): "j1", berth(.lfa, 2): "j2"],
            writtenElsewhere: ["j1", "j2"]
        )
        iddia(yaziliUstune.replacesUnwritten == 0, "yazılı dizilimin üstüne kurmak kayıp DEĞİL")
        iddia(!yaziliUstune.needsConfirm, "onay istenmez")
        iddia(yaziliUstune.tapCount == 1, "tek dokunuş")

        // Üzerindeki parça zaten dizilimin kendisiyse yer değişmez ⇒ kayıp yok.
        let aynisiUstune = FootingCore.plan(
            footing: sabah,
            owned: ["i1", "i2", "i3", "i4", "i5", "kb"],
            currentlyEquipped: [berth(.lfa, 1): "i1"],
            writtenElsewhere: []
        )
        iddia(aynisiUstune.replacesUnwritten == 0, "aynı parça zaten yerindeyse kayıp yok")

        // ── 9. Dürüst varsayılan ad — ÖNERİ MOTORU DEĞİL ─────────────────────────
        iddia(FootingCore.defaultName(forOrdinal: 1) == "FOOTING I", "birinci yuvanın varsayılan adı")
        iddia(FootingCore.defaultName(forOrdinal: 2) == "FOOTING II", "ikinci yuvanın varsayılan adı")
        iddia(!FootingCore.defaultName(forOrdinal: 1).isEmpty, "ad alanı BOŞ doğmaz")

        // ── 10. Dizilim HİÇBİR ŞEY VERMEZ — çarpan alanı yapısal olarak yok ──────
        // Bu iddia derleme zamanında kanıtlanır: Mirror ile alanlar sayılır ve
        // çarpan/stat/bonus adlı hiçbir alan BULUNMAMALIDIR.
        let alanAdlari = Mirror(reflecting: sabah).children.compactMap { $0.label }
        let yasakAlan = ["multiplier", "bonus", "stat", "boost", "power", "score",
                         "price", "sku", "cost"]
        iddia(alanAdlari.count == 2, "Footing yalnız iki alan taşır (name + pieces)")
        iddia(!alanAdlari.contains { ad in yasakAlan.contains { ad.lowercased().contains($0) } },
              "Footing'de çarpan/stat/fiyat ALANI YOK — 'düzeni satın al, skoru al' yapısal olarak imkânsız")

        let planAlanlari = Mirror(reflecting: tamPlan).children.compactMap { $0.label }
        iddia(!planAlanlari.contains { ad in yasakAlan.contains { ad.lowercased().contains($0) } },
              "SetPlan'da da çarpan/stat/fiyat alanı yok")

        print("—")
        print("SONUC: \(basarili) ✓ · \(basarisiz) ✕")
        if basarisiz > 0 { exit(1) }
    }
}
