// X162 StoreItems probe — filtre A'nın sonucu uçarken oyuncu filtreyi B'ye çevirir (`refresh`); A GEÇ döner.
// Doğru son hâl: B'nin sonucu. Taban kodda B isteği `guard !isLoadingFirstPage` ile atılır → A son hâl.
import Foundation

@main
struct X162StoreProbe {
    @MainActor
    static func main() async {
        let vm = StoreItemsViewModel()
        let ag = SahteAg.o
        vm.searchText = "A"
        vm.loadFirstPage()
        _ = await ProbeSaat.bekle("items:A", 1)
        vm.searchText = "B"
        vm.refresh()
        await ProbeSaat.sakin()
        if ag.sayi("items:B") > 0 {
            ag.birak("items:B", 0, Sayfa(items: [StoreItem(id: "b1")], nextCursor: nil))
            await ProbeSaat.sakin()
        }
        ag.birak("items:A", 0, Sayfa(items: [StoreItem(id: "a1")], nextCursor: nil))
        await ProbeSaat.sakin()
        print("{\"son\":\"\(vm.items.map(\.id).joined(separator: ","))\",\"filtre\":\"\(vm.searchText ?? "")\",\"yukleniyor\":\(vm.isLoadingFirstPage)}")
    }
}
