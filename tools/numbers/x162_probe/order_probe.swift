// X162 Order probe — GERÇEK `OrderViewModel`; geciktirilmiş eski liste yanıtı.
//  force  liste A (eski: [X]) uçarken emir sonrası `forceRefresh` B ([X,Y]); A GEÇ döner. Doğru: X,Y.
//  iptal  liste [X,Y] → tazeleme A uçarken X iptal edilir (yerelde düşer, POST başarılı); A ([X,Y]) GEÇ döner. Doğru: Y.
//  sekme  PENDING listesi A uçarken FILLED sekmesi B; A GEÇ döner. Doğru: F1.
import Foundation

@main
struct X162OrderProbe {
    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let vm = OrderViewModel()
        let ag = SahteAg.o
        func sayfa(_ ids: [String]) -> SiparisSayfasi { SiparisSayfasi(orders: ids.map(Order.init), cursor: nil) }
        switch s {
        case "force":
            vm.refreshOrders(targetStatus: "PENDING")
            _ = await ProbeSaat.bekle("liste:PENDING", 1)
            vm.refreshOrders(targetStatus: "PENDING", forceRefresh: true)
            await ProbeSaat.sakin()
            if ag.sayi("liste:PENDING") > 1 { ag.birak("liste:PENDING", 1, sayfa(["X", "Y"])); await ProbeSaat.sakin() }
            ag.birak("liste:PENDING", 0, sayfa(["X"]))
        case "iptal":
            vm.refreshOrders(targetStatus: "PENDING")
            _ = await ProbeSaat.bekle("liste:PENDING", 1)
            ag.birak("liste:PENDING", 0, sayfa(["X", "Y"]))
            await ProbeSaat.sakin()
            vm.refreshOrders(targetStatus: "PENDING")
            _ = await ProbeSaat.bekle("liste:PENDING", 1)
            vm.cancelOrder(id: "X")
            _ = await ProbeSaat.bekle("iptal", 1)
            ag.birak("iptal", 0, true)
            await ProbeSaat.sakin()
            ag.birak("liste:PENDING", 0, sayfa(["X", "Y"]))
        case "sekme":
            vm.refreshOrders(targetStatus: "PENDING")
            _ = await ProbeSaat.bekle("liste:PENDING", 1)
            vm.refreshOrders(targetStatus: "FILLED")
            await ProbeSaat.sakin()
            if ag.sayi("liste:FILLED") > 0 { ag.birak("liste:FILLED", 0, sayfa(["F1"])); await ProbeSaat.sakin() }
            ag.birak("liste:PENDING", 0, sayfa(["P1"]))
        default:
            print(#"{"hata":"senaryo yok"}"#); return
        }
        await ProbeSaat.sakin()
        let ids = vm.orders.map(\.id).joined(separator: ",")
        print("{\"son\":\"\(ids)\",\"yukleniyor\":\(vm.isRefreshing)}")
    }
}
