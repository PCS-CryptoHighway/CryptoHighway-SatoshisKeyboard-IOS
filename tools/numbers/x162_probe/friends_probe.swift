// X162 iniş 2 · Friends probe — GERÇEK `FriendsViewModel`; geciktirilmiş eski liste.
//  kabul  arkadaş (A: [f1]) ve istek (A': [r1]) ilk sayfaları uçarken r1 kabul edilir; kabul `refresh()` ile ikisini
//         zorla tazeler (B: [f1,r1] · B': []); A ve A' GEÇ döner. Doğru: arkadaşlar f1,r1 · istekler boş.
import Foundation

@main
struct X162FriendsProbe {
    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let vm = FriendsViewModel()
        let ag = SahteAg.o
        func sayfa(_ ids: [String]) -> ArkadasSayfasi { ArkadasSayfasi(items: ids.map(Friend.init), nextCursor: nil) }
        guard s == "kabul" else { print(#"{"hata":"senaryo yok"}"#); return }
        vm.loadFirstPage()
        vm.loadRequestFirstPage()
        _ = await ProbeSaat.bekle("istek", 1)
        vm.acceptRequest(id: "r1")
        _ = await ProbeSaat.bekle("kabul", 1)
        ag.birak("kabul", 0, IstekCevabi(data: .init(id: "r1")))
        await ProbeSaat.sakin()
        if ag.sayi("arkadas") > 1 { ag.birak("arkadas", 1, sayfa(["f1", "r1"])) }
        if ag.sayi("istek") > 1 { ag.birak("istek", 1, sayfa([])) }
        await ProbeSaat.sakin()
        ag.birak("arkadas", 0, sayfa(["f1"]))
        ag.birak("istek", 0, sayfa(["r1"]))
        await ProbeSaat.sakin()
        let a = vm.friends.map(\.id).joined(separator: ","), i = vm.requests.map(\.id).joined(separator: ",")
        print("{\"arkadaslar\":\"\(a)\",\"istekler\":\"\(i)\"}")
    }
}
