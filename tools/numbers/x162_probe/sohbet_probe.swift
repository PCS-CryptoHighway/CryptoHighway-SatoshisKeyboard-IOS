// X162 sohbet probe — geciktirilmiş eski yanıt / geçmiş.
//  kutu   gelen kutusu okuması (okunmamış 0) uçarken o kanala canlı DM gelir (1); eski okuma GEÇ döner. Doğru: 1.
//  dunya  dünya sohbeti geçmişi istenmişken canlı mesaj gelir; geçmiş (o mesaj yok) sonra döner. Doğru: mesaj kalır.
//  dm     DM sohbetinde aynısı. Doğru: mesaj kalır.
import Foundation

@main
struct X162SohbetProbe {
    static func mesaj(_ id: String, _ kanal: String, _ an: String) -> ChatMessage {
        ChatMessage(id: id, channel: kanal, senderId: "p", senderUsername: nil, body: id, createdAt: an)
    }

    @MainActor
    static func main() async {
        let s = CommandLine.arguments.dropFirst().first ?? ""
        let rt = RealTimeCenter.shared
        switch s {
        case "kutu":
            let vm = DmInboxViewModel.shared
            vm.fetch()
            _ = await ProbeSaat.bekle("kutu", 1)
            vm.fetch()   // ilk liste (okunmamış 0) — iki istek: ilki eski
            _ = await ProbeSaat.bekle("kutu", 2)
            let satir = DmThread(channel: "dm:p|u", peerId: "p", peerUsername: "pp", sonMesaj: "eski",
                                 sonMesajAt: "2026-11-13T10:00:00Z", okunmamis: 0)
            SahteAg.o.birak("kutu", 1, DmThreadsResponse(data: [satir]))
            await ProbeSaat.sakin()
            vm.fetch()   // tazeleme A uçarken canlı DM gelir
            _ = await ProbeSaat.bekle("kutu", 2)
            rt.chatMessages.send(mesaj("m9", "dm:p|u", "2026-11-13T10:05:00Z"))
            await ProbeSaat.sakin()
            SahteAg.o.birak("kutu", 1, DmThreadsResponse(data: [satir]))   // A GEÇ döner (canlı DM öncesi)
            await ProbeSaat.sakin()
            SahteAg.o.birak("kutu", 0, DmThreadsResponse(data: [satir]))   // en eski de döner
            await ProbeSaat.sakin()
            print("{\"okunmamis\":\(vm.toplamOkunmamis)}")
        case "dunya", "dm":
            let kanal = s == "dunya" ? "global" : "dm:p|u-probe"
            let gecmis = [mesaj("m1", kanal, "2026-11-13T10:00:00Z")]
            let canli = mesaj("m2", kanal, "2026-11-13T10:01:00Z")
            if s == "dunya" {
                let vm = ChatViewModel()
                rt.chatHistory.send((ChatViewModel.dunyaKanali, gecmis.map { mesaj($0.id, ChatViewModel.dunyaKanali, $0.createdAt) }))
                await ProbeSaat.sakin()
                rt.chatMessages.send(mesaj("m2", ChatViewModel.dunyaKanali, canli.createdAt))
                await ProbeSaat.sakin()
                rt.chatHistory.send((ChatViewModel.dunyaKanali, gecmis.map { mesaj($0.id, ChatViewModel.dunyaKanali, $0.createdAt) }))
                await ProbeSaat.sakin()
                print("{\"mesajlar\":\"\(vm.messages.map(\.id).joined(separator: ","))\"}")
            } else {
                let vm = DirectMessageViewModel(peerId: "p", peerUsername: "pp")
                rt.chatHistory.send((kanal, gecmis))
                await ProbeSaat.sakin()
                rt.chatMessages.send(canli)
                await ProbeSaat.sakin()
                rt.chatHistory.send((kanal, gecmis))
                await ProbeSaat.sakin()
                print("{\"mesajlar\":\"\(vm.messages.map(\.id).joined(separator: ","))\"}")
            }
        default:
            print(#"{"hata":"senaryo yok"}"#)
        }
    }
}
