// X162 iniş 2 · MyOrders probe — GERÇEK `MyOrdersViewModel` (paylaşımlı tekil); geciktirilmiş eski defter.
//  force  defter A (eski: [X]) uçarken emir sonrası `fetchIfStale(force:)` B ([X,Y]); A GEÇ döner. Doğru: X,Y.
//  iptal  defter A ([X,Y]) uçarken X geri çekilir (POST başarılı, yerelde düşer); A GEÇ döner. Doğru: Y.
import Foundation

@main
struct X162MyOrdersProbe {
    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let vm = MyOrdersViewModel.shared
        let ag = SahteAg.o
        func defter(_ ids: [String]) -> EmirlerYaniti { EmirlerYaniti(data: ids.map { MarketOrder(id: $0) }) }
        switch s {
        case "force":
            vm.load()
            _ = await ProbeSaat.bekle("liste", 1)
            vm.fetchIfStale(force: true)
            await ProbeSaat.sakin()
            if ag.sayi("liste") > 1 { ag.birak("liste", 1, defter(["X", "Y"])); await ProbeSaat.sakin() }
            ag.birak("liste", 0, defter(["X"]))
        case "iptal":
            vm.load()
            _ = await ProbeSaat.bekle("liste", 1)
            ag.birak("liste", 0, defter(["X", "Y"]))
            await ProbeSaat.sakin()
            vm.load(force: true)
            _ = await ProbeSaat.bekle("liste", 1)
            vm.cancel(id: "X")
            _ = await ProbeSaat.bekle("iptal", 1)
            ag.birak("iptal", 0, true)
            await ProbeSaat.sakin()
            ag.birak("liste", 0, defter(["X", "Y"]))
        default:
            print(#"{"hata":"senaryo yok"}"#); return
        }
        await ProbeSaat.sakin()
        print("{\"son\":\"\(vm.orders.map(\.id).joined(separator: ","))\",\"yukleniyor\":\(vm.isLoading)}")
    }
}
