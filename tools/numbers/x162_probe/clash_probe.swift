// X162 Clash probe — GERÇEK `ClashViewModel`; geciktirilmiş eski yanıt.
//  eslesme  kuyruk okuması (inQueue:true) uçarken WS `matched` dürtüsü gelir; eski okuma GEÇ döner.
//           Doğru: kuyrukta DEĞİL (inQueue false).
//  tur      maç görünümü A (tur 3) uçarken dürtü yeni okuma B (tur 4) çıkarır; B önce, A GEÇ döner. Doğru: tur 4.
import Foundation

@main
struct X162ClashProbe {
    static func gorunum(_ tur: Int) -> ClashView {
        ClashView(id: "c1", status: "ACTIVE", turn: tur, stake: 1, youAre: "A", yourHand: [], yourPlays: [],
                  opponentPlays: [], fields: [], youSubmitted: false, opponentSubmitted: false, canRaise: false,
                  yourRankPoints: 0, yourRetreatCost: 0, winnerId: nil, stakeAwarded: nil)
    }

    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let vm = ClashViewModel()
        let ag = SahteAg.o
        switch s {
        case "eslesme":
            vm.kuyrukDurumu()
            _ = await ProbeSaat.bekle("kuyruk", 1)
            RealTimeCenter.shared.clashChanges.send(ClashChange(clashId: "c1", reason: "matched", turn: 1, status: "ACTIVE"))
            await ProbeSaat.sakin()
            ag.birak("kuyruk", 0, ClashQueueState(inQueue: true, waitedSeconds: 12, points: 0, windowPoints: 0))
            await ProbeSaat.sakin()
            print("{\"kuyrukta\":\(vm.queue?.inQueue ?? false),\"eslesen\":\"\(vm.eslesenMacId ?? "")\"}")
        case "tur":
            vm.izle(id: "c1")
            _ = await ProbeSaat.bekle("gorunum:c1", 1)
            RealTimeCenter.shared.clashChanges.send(ClashChange(clashId: "c1", reason: "turnRevealed", turn: 4, status: "ACTIVE"))
            _ = await ProbeSaat.bekle("gorunum:c1", 2)
            ag.birak("gorunum:c1", 1, gorunum(4))
            await ProbeSaat.sakin()
            ag.birak("gorunum:c1", 0, gorunum(3))
            await ProbeSaat.sakin()
            print("{\"tur\":\(vm.view?.turn ?? -1)}")
        default:
            print(#"{"hata":"senaryo yok"}"#)
        }
    }
}
