//
//  omegatsu_gosterim_probe.swift
//  OMEGATSU GÖSTERİMİ = MOTOR — fikstür sınavı (iOS Blok 315, KARAR 109).
//
//  `Model/LFAEquipment.swift` (GERÇEK) + `anteroom_kisa_liste_probe_stub.swift`
//  (yalnız dış uçlar, mantık taklidi yok) birlikte swiftc'ye verilip
//  KOŞTURULUR; koşucu `omegatsu_gosterim_guard.py`. Derlenmeyen kanıt kanıt
//  değildir.
//
//  NİYE VAR: Server motoru Omegatsu çarpanını `max(1, seviye)` uygular
//  (`lfa.service.ts` `mugetsuMultiplier = max(…, level)` → `lfa.redis.ts`
//  `BigInt(Math.max(1, omegatsuItemMul))`). iOS taslağı `1 + seviye`
//  basıyordu: +5'te Forge/yük şeridi 6x, motor 5x. KARAR 109: oyuncuya
//  gösterilen sayı motorun uyguladığı sayıdır; motor değişmez.
//
//  Sınanan yasalar (her biri adıyla basılır):
//   MOTOR          her seviyede `computeStat` = max(1, L) (L0=1 · L1=1 · L2=2 …)
//   METİN          `statMetni` motorun sayısını basar ("1x", "2x")
//   SIFIR KAZANÇ   L0 → L1 motor sayısını değiştirmez ⇒ Reforge kazanç
//                  satırı (`statDeltaMetni`) HİÇ çizilmez; L1 → L2 "1x → 2x"
//   KOMŞULAR       öteki dört taslağın sayısı kıpırdamaz (taban yalnız Omegatsu'da)
//

import Foundation

@main
struct OmegatsuGosterimProbe {
    static var dusen = 0
    static var toplam = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        toplam += 1
        if kosul {
            print("  ✓ \(ad)")
        } else {
            print("  ✕ \(ad)")
            dusen += 1
        }
    }

    /// Server motorunun uyguladığı Omegatsu çarpanı (lfa.redis.ts).
    static func motor(_ seviye: Int) -> Double { Double(max(1, seviye)) }

    static func main() {
        let omg = ItemBlueprint.omegatsuMaster

        print("── MOTOR: computeStat = max(1, L)")
        for l in [0, 1, 2, 3, 5, 9, 10, 11, 15, 100, 11010] {
            let g = omg.computeStat(level: l)
            iddia(g == motor(l), "OMEGATSU L\(l) → \(g) (motor \(motor(l)))")
        }
        iddia(omg.computeStat(level: -3) == 1, "OMEGATSU negatif seviye → 1 (taban altına inmez)")

        print("── METİN: statMetni motorun sayısı")
        iddia(omg.statMetni(level: 0) == "1x", "L0 metni \(omg.statMetni(level: 0) ?? "nil") = 1x")
        iddia(omg.statMetni(level: 1) == "1x", "L1 metni \(omg.statMetni(level: 1) ?? "nil") = 1x")
        iddia(omg.statMetni(level: 2) == "2x", "L2 metni \(omg.statMetni(level: 2) ?? "nil") = 2x")
        iddia(omg.statMetni(level: 5) == "5x", "L5 metni \(omg.statMetni(level: 5) ?? "nil") = 5x")

        print("── SIFIR KAZANÇ: Reforge önce/sonra satırı")
        iddia(omg.statDeltaMetni(from: 0, to: 1) == nil,
              "L0 → L1 kazanç satırı yok (\(omg.statDeltaMetni(from: 0, to: 1) ?? "nil"))")
        iddia(omg.statDeltaMetni(from: 1, to: 2) == "1x → 2x",
              "L1 → L2 \(omg.statDeltaMetni(from: 1, to: 2) ?? "nil") = 1x → 2x")
        iddia(omg.statDeltaMetni(from: 5, to: 6) == "5x → 6x",
              "L5 → L6 \(omg.statDeltaMetni(from: 5, to: 6) ?? "nil") = 5x → 6x")

        print("── KOMŞULAR: öteki taslaklar kıpırdamaz")
        iddia(ItemBlueprint.apsMaster.computeStat(level: 0) == 0, "APS L0 = 0")
        iddia(ItemBlueprint.apsMaster.computeStat(level: 5) == 5, "APS L5 = 5")
        iddia(ItemBlueprint.fireMaster.computeStat(level: 0) == 0, "FIRE L0 = 0")
        iddia(ItemBlueprint.fireMaster.computeStat(level: 3) == 3, "FIRE L3 = 3")
        iddia(ItemBlueprint.atackMaster.computeStat(level: 2) == 2, "ATACK L2 = 2")
        iddia(ItemBlueprint.ultimateMaster.computeStat(level: 0) == 20, "ULTIMATE L0 = 20")
        iddia(ItemBlueprint.ultimateMaster.computeStat(level: 10) == 70, "ULTIMATE L10 = 70")
        iddia(ItemBlueprint.ultimateMaster.computeStat(level: 12) == 72, "ULTIMATE L12 = 72")

        print("── \(toplam) iddia · \(dusen) düştü")
        exit(dusen == 0 ? 0 : 1)
    }
}
