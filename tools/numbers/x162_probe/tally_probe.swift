// X162 iniş 2 · Tally probe — GERÇEK `TallyViewModel`; geciktirilmiş eski okuma.
//  cekim  defter okuması A (çekim öncesi: d1) uçarken nişan çekilir; çekim onayı defteri yeniden okutur (B: d2);
//         A GEÇ döner. Doğru: d2 (çekim öncesi defter son hâl olmaz).
import Foundation

@main
struct X162TallyProbe {
    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let vm = TallyViewModel()
        let ag = SahteAg.o
        guard s == "cekim" else { print(#"{"hata":"senaryo yok"}"#); return }
        vm.oku()
        _ = await ProbeSaat.bekle("oku", 1)
        vm.cek(dugum: 1)
        _ = await ProbeSaat.bekle("cek", 1)
        ag.birak("cek", 0, TallyCekimYaniti(data: TallyCekimi(sigilId: "s1", drawn: false, knot: 1)))
        await ProbeSaat.sakin()
        if ag.sayi("oku") > 1 { ag.birak("oku", 1, TallyYaniti(data: TallyDefteri(surum: "d2"))); await ProbeSaat.sakin() }
        ag.birak("oku", 0, TallyYaniti(data: TallyDefteri(surum: "d1")))
        await ProbeSaat.sakin()
        print("{\"defter\":\"\(vm.defter?.surum ?? "-")\",\"okunuyor\":\(vm.okunuyor)}")
    }
}
