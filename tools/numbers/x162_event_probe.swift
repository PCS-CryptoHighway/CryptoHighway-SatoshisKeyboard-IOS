// X162 probe — GERÇEK `SKEventServisi` + `SKYanitSirasi`, sahte ağ (`x162_event_probe_stub.swift`).
// Senaryo argümanla seçilir (servis tekil olduğu için her senaryo ayrı süreç);
// çıktı tek satır JSON: {"entries": son hâlin sürümü, "baglanti": "hazir|offline|…", "cikan": istek sayısı}.
//
//  kare   uçuştaki okuma (sürüm 1) sürerken yeni `sk:event` karesi gelir (sunucu artık 2). Doğru son hâl: 2.
//  al     kare okuması A (eski, 1) bekler; `al()` kapıyı atlayıp B'yi çıkarır (2). B önce, A GEÇ döner. Doğru: 2.
//  dusus  aynı sıra; geç dönen eski A ağ düşüşüyle döner. Doğru: B'nin «hazir» hâli kalır.
//
// Yalnız `x162_yanit_sirasi_guard` derler.

import Foundation

@main
struct X162EventProbe {
    @MainActor
    static func sakin() async {
        for _ in 0..<60 {
            await Task.yield()
            try? await Task.sleep(nanoseconds: 1_000_000)
        }
    }

    @MainActor
    static func cagriBekle(_ n: Int) async -> Bool {
        for _ in 0..<3000 {
            if SahteAg.o.bekleyen.count >= n { return true }
            await Task.yield()
            try? await Task.sleep(nanoseconds: 1_000_000)
        }
        return false
    }

    @MainActor
    static func kare() async {
        RealTimeCenter.shared.skUpdates.send(SKYayinKaresi(tur: "sk:event"))
        await sakin()
    }

    /// Kalan her okumayı sunucunun SON sürümüyle döndür (kapının biriktirdiği tur dahil).
    @MainActor
    static func bosalt(_ son: Int) async {
        await sakin()
        var tur = 0
        while !SahteAg.o.bekleyen.isEmpty, tur < 10 {
            SahteAg.o.birak(0, entries: son)
            await sakin()
            tur += 1
        }
    }

    @MainActor
    static func main() async {
        let senaryo = CommandLine.arguments.dropFirst().first ?? ""
        let s = SKEventServisi.ortak
        let ag = SahteAg.o
        s.ac()
        guard await cagriBekle(1) else { print(#"{"hata":"ilk okuma çıkmadı"}"#); return }
        ag.birak(0, entries: 0)
        await sakin()
        switch senaryo {
        case "kare":
            await kare()                                   // A çıkar (sunucu 1)
            guard await cagriBekle(1) else { print(#"{"hata":"kare okuması çıkmadı"}"#); return }
            await kare()                                   // sunucu 2 oldu; A hâlâ uçuşta
            ag.birak(0, entries: 1)                        // A döner: değişiklikten ÖNCEKİ hâl
            await bosalt(2)
        case "al", "dusus":
            await kare()                                   // A (eski) uçuşta
            guard await cagriBekle(1) else { print(#"{"hata":"kare okuması çıkmadı"}"#); return }
            s.sec("m1", .yes)
            s.al()                                         // alım + kapıyı atlayan yenileme B
            guard await cagriBekle(2) else { print(#"{"hata":"alım okuması çıkmadı"}"#); return }
            ag.birak(1, entries: 2)                        // B önce döner (yeni)
            await sakin()
            if senaryo == "al" { ag.birak(0, entries: 1) } else { ag.dusur(0) }   // A GEÇ döner
            await bosalt(2)
        default:
            print(#"{"hata":"senaryo yok"}"#)
            return
        }
        let e = s.piyasalar.first?.entries ?? -1
        print("{\"entries\":\(e),\"baglanti\":\"\(s.baglanti)\",\"cikan\":\(ag.cikan)}")
    }
}
