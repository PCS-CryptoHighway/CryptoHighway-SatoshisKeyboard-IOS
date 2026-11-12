//
//  sk_is_tutamaci_probe.swift — `sk_is_tutamaci_guard` D1 yasası (Blok 571b)
//
//  Nöbet Arena `SKArenaViewModel` › `kapat` · `kuyruguKur` · `kuyruguBirak` ve Royale `SKArenaRoyaleViewModel` ›
//  `kapat` · `lobiyiKur` işlevlerini KAYNAKTAN keser ve aşağıdaki iki koşum sınıfının işaret satırlarına koyar; dosya
//  swiftc'de derlenip koşar. Koşum yalnız işlevlerin dokunduğu alanları ve ağsız sayaçlı okumaları taşır (aralık 20 ms).
//

import Combine
import Foundation

struct SKArenaKuyrukDTO { let inQueue: Bool; let market: String; let durationS: Int? }
struct SKArenaRoyaleDTO { let status: String }
final class RTC { func unsubscribeSk() {} }
enum RealTimeCenter { static let shared = RTC() }

@MainActor final class ArenaKosumu {
    static let kuyrukOkumaAraligi: Double = 0.02
    var piyasa = "BTC"
    var sureS = 0
    var kuyruk: SKArenaKuyrukDTO?
    var kuyrukOkundu: Date?
    var abonelikler = Set<AnyCancellable>()
    var acik = true
    var kuyrukIsi: Task<Void, Never>?
    var vadeIsi: Task<Void, Never>?
    var okuma = 0
    func odadanCik() {}
    func kuyruguOku() async { okuma += 1 }
    // ARENA-ISLEVLER
}

@MainActor final class RoyaleKosumu {
    static let lobiOkumaAraligi: Double = 0.02
    var royale: SKArenaRoyaleDTO? = SKArenaRoyaleDTO(status: "LOBBY")
    var abonelikler = Set<AnyCancellable>()
    var acik = true
    var lobiIsi: Task<Void, Never>?
    var okuma = 0
    func odadanCik() {}
    func durumuOku() async { okuma += 1 }
    // ROYALE-ISLEVLER
}

@main
enum Probe {
    static var iddia = 0
    static var kirmizi = 0

    static func dogrula(_ kosul: Bool, _ satir: String) {
        iddia += 1
        if !kosul {
            kirmizi += 1
            print("D1 \(satir)")
        }
    }

    static func bekle() async { try? await Task.sleep(for: .milliseconds(300)) }

    @MainActor static func main() async {
        let q = SKArenaKuyrukDTO(inQueue: true, market: "ETH", durationS: 60)

        // Arena kuyruk yoklaması: kur → okur · kapat → durur · yeniden aç + kur → YENİDEN okur (571b).
        let a = ArenaKosumu()
        a.kuyruguKur(q)
        await bekle()
        dogrula(a.okuma >= 1, "Arena: sıraya girince kuyruk yoklaması başlamalı (okuma \(a.okuma))")
        a.vadeIsi = Task { try? await Task.sleep(for: .seconds(5)) }   // açık pozisyonun vade bekçisi
        a.kapat()
        dogrula(a.kuyrukIsi == nil, "Arena: kapat kuyruk tutamacını nil'e çekmeli")
        dogrula(a.vadeIsi == nil, "Arena: kapat vade tutamacını nil'e çekmeli")
        let kapaninca = a.okuma
        await bekle()
        dogrula(a.okuma == kapaninca, "Arena: kapanınca yoklama durmalı (\(kapaninca) → \(a.okuma))")
        a.acik = true                      // `ac()` yalnız `acik` ve abonelikleri kurar; okuma `yenile` → `kuyruguKur`
        a.kuyruguKur(q)
        await bekle()
        dogrula(a.okuma > kapaninca, "Arena: kapat → yeniden aç → kuyruk yoklaması YENİDEN başlamalı (\(kapaninca) → \(a.okuma))")
        dogrula(a.kuyruk != nil && a.piyasa == "ETH" && a.sureS == 60, "Arena: kuyruguKur sırayı ve süreyi yazmalı")
        // Sıradan düşüş yine durdurur ve yeniden kurulabilir (önceki davranış korunur).
        a.kuyruguKur(nil)
        dogrula(a.kuyrukIsi == nil && a.kuyruk == nil, "Arena: sıradan düşünce tutamaç ve sıra temizlenmeli")
        let birakinca = a.okuma
        await bekle()
        dogrula(a.okuma == birakinca, "Arena: sıradan düşünce yoklama durmalı")
        a.kuyruguKur(q)
        await bekle()
        dogrula(a.okuma > birakinca, "Arena: yeniden sıraya girince yoklama yeniden başlamalı")
        // İkinci kur aynı döngüyü çoğaltmaz (tek tutamaç).
        a.kuyruguKur(q)
        let tek = a.okuma
        await bekle()
        let artis = a.okuma - tek
        dogrula(artis <= 18, "Arena: ikinci kur ikinci döngü açmamalı (300 ms'de \(artis) okuma)")
        a.kapat()

        // Royale lobi yoklaması: aynı yaşam döngüsü.
        let r = RoyaleKosumu()
        r.lobiyiKur()
        await bekle()
        dogrula(r.okuma >= 1, "Royale: lobi yoklaması başlamalı")
        r.kapat()
        dogrula(r.lobiIsi == nil, "Royale: kapat lobi tutamacını nil'e çekmeli")
        let rk = r.okuma
        await bekle()
        dogrula(r.okuma == rk, "Royale: kapanınca yoklama durmalı")
        r.acik = true
        r.lobiyiKur()
        await bekle()
        dogrula(r.okuma > rk, "Royale: kapat → yeniden aç → lobi yoklaması YENİDEN başlamalı")
        r.kapat()

        print("HUKUM iddia=\(iddia) kirmizi=\(kirmizi)")
    }
}
