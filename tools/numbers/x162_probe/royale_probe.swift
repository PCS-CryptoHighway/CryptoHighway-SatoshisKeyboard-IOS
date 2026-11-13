// X162 Royale probe — GERÇEK `SKArenaRoyaleViewModel`; geciktirilmiş eski yanıt.
//  bitis  canlı royale'de tik okuması A (LIVE) uçarken `ended` karesi B (DONE) çıkarır; B önce, A GEÇ döner.
//         Doğru: DONE (taban: LIVE — lobi döngüsü LIVE'da yoklamadığı için ekran takılı kalır).
//  ayril  lobide yoklama A (`current` = r1) uçarken oyuncu ayrılır; A GEÇ döner. Doğru: masa YOK (taban: koltuk geri gelir).
import Foundation

@main
struct X162RoyaleProbe {
    static func royale(_ durum: String) -> SKArenaRoyaleDTO {
        let j = """
        {"id":"r1","status":"\(durum)","market":"BTCUSDT","slotAt":"2026-11-13T10:00:00Z","lobbyOpenAt":"2026-11-13T09:55:00Z",
         "startsInMs":60000,"nextOutAt":null,"nextOutInMs":null,"eliminationMs":30000,"bankrollUsd":1000,"live":true,
         "seatCount":2,"seatsMax":8,"standing":2,"seats":[],"you":null}
        """
        return try! JSONDecoder().decode(SKArenaRoyaleDTO.self, from: Data(j.utf8))
    }

    static func durum(_ current: String?) -> SKArenaRoyaleDurumuDTO {
        let c = current.map { "\"\($0)\"" } ?? "null"
        let j = """
        {"next":{"id":null,"slotAt":"2026-11-13T10:05:00Z","lobbyOpenAt":"2026-11-13T10:00:00Z","startsInMs":300000,
         "market":"BTCUSDT","live":true,"seatCount":0,"seatsMax":8,"seated":false},
         "current":\(c),"bankrollUsd":1000,"eliminationMs":30000}
        """
        return try! JSONDecoder().decode(SKArenaRoyaleDurumuDTO.self, from: Data(j.utf8))
    }

    static func kare(_ tur: String) {
        RealTimeCenter.shared.skUpdates.send(SKYayinKaresi(tur: "sk:arena", alanlar: ["matchId": "r1", "kind": tur]))
    }

    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let vm = SKArenaRoyaleViewModel.ortak
        let ag = SahteAg.o
        vm.ac()                                   // abonelik + lobi döngüsü (tam okuma `ben` bekler, dokunulmaz)
        await ProbeSaat.sakin()
        switch s {
        case "bitis":
            vm.katil()
            _ = await ProbeSaat.bekle("katil", 1)
            ag.birak("katil", 0, royale("LIVE"))
            await ProbeSaat.sakin()               // `katil`in durum okuması bekler (dokunulmaz)
            kare("tick")
            _ = await ProbeSaat.bekle("royale", 1)
            kare("ended")
            _ = await ProbeSaat.bekle("royale", 2)
            ag.birak("royale", 1, royale("DONE"))
            await ProbeSaat.sakin()
            ag.birak("royale", 0, royale("LIVE")) // A GEÇ döner
            await ProbeSaat.sakin()
            print("{\"durum\":\"\(vm.royale?.status ?? "-")\"}")
        case "ayril":
            vm.katil()
            _ = await ProbeSaat.bekle("katil", 1)
            ag.birak("katil", 0, royale("LOBBY"))
            _ = await ProbeSaat.bekle("durum", 1)
            ag.birak("durum", 0, durum("r1"))
            await ProbeSaat.sakin()
            if ag.sayi("royale") > 0 { ag.birak("royale", 0, royale("LOBBY")); await ProbeSaat.sakin() }
            // lobi döngüsünün yoklaması (5 sn) — A
            guard await ProbeSaat.bekle("durum", 1) else { print(#"{"hata":"lobi yoklaması çıkmadı"}"#); return }
            vm.ayril()
            _ = await ProbeSaat.bekle("ayril", 1)
            ag.birak("ayril", 0, try! JSONDecoder().decode(SKArenaKalkisDTO.self, from: Data(#"{"removed":true,"refunded":true}"#.utf8)))
            _ = await ProbeSaat.bekle("durum", 2)
            ag.birak("durum", 1, durum(nil))      // ayrılık sonrası okuma B
            await ProbeSaat.sakin()
            ag.birak("durum", 0, durum("r1"))     // A GEÇ döner (ayrılmadan önce çıkmıştı)
            await ProbeSaat.sakin()
            if ag.sayi("royale") > 0 { ag.birak("royale", 0, royale("LOBBY")); await ProbeSaat.sakin() }
            print("{\"masa\":\"\(vm.royale?.id ?? "-")\"}")
        default:
            print(#"{"hata":"senaryo yok"}"#)
        }
    }
}
