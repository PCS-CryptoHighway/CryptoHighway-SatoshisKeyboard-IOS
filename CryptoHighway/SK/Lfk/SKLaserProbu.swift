//
//  SKLaserProbu.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LASER kare kapısı (I5-a) — YALNIZ DEBUG
//
//  Simülatöre parmak verilemeyen oturumlarda (panel dokunuş izni yok,
//  `simctl` dokunamaz) koşunun ORTA ve SONUÇ anlarını kareye almanın yolu.
//  Emsal `-sk_lsa_probe` · `-sk_mf_oto`: hareketi atlar ama dokunuşun
//  çağırdığı KODUN KENDİSİNİ çağırır — `baslat()` sunucudan gerçek tohumu
//  alır, `dokun(kod, an:)` yanan tuşa 250–650 ms sonra basar, defter
//  sunucuya gider ve sunucu YENİDEN OYNAR. Sahte sonuç yok.
//
//    -sk_laser_probe oto    koşu başlar, yanan hedeflere basılır
//    -sk_laser_probe void   aynısı; bitişte defterin ilk vuruşu 5 s kaydırılır
//                           → sunucunun GERÇEK 422'si ("koşu doğrulanamadı")
//    -sk_lfk_esya <n|takili> LFK sayfasında n. (0'dan) ya da ilk TAKILI eşyanın sheet'i
//    -sk_lfk_esya_degistir  sheet açılınca 1,5 s sonra TAK/ÇIKAR'a basılır
//                           (oyuncunun `vm.tak` yolu, gerçek `/equip` isteği)
//
//  Release'te boş.
//

import Foundation
import QuartzCore

@MainActor
enum SKLaserProbu {
    #if DEBUG
    private static var kuruldu = false
    static var defteriBoz = false

    static var kip: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_laser_probe"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    static var esyaSecimi: String? {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_lfk_esya"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }

    static var esyaDegistir: Bool { ProcessInfo.processInfo.arguments.contains("-sk_lfk_esya_degistir") }

    static func kur(_ vm: SKLfkViewModel) {
        guard !kuruldu, let k = kip, k == "oto" || k == "void", vm.baglanti == .hazir else { return }
        kuruldu = true
        defteriBoz = k == "void"
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(1))
            vm.baslat()
            var plan: [Int: Double] = [:]
            var rng = SystemRandomNumberGenerator()
            while true {
                try? await Task.sleep(for: .milliseconds(15))
                switch vm.faz {
                case .geriSayim, .hazir: continue
                case .canli: break
                default: return
                }
                guard let m = vm.motor else { continue }
                let t = vm.kosuMs(CACurrentMediaTime())
                for h in m.hedefler {
                    let p = plan[h.indeks] ?? h.dogum + Double.random(in: 250...650, using: &rng)
                    plan[h.indeks] = p
                    if t >= p { vm.dokun(h.kod, an: CACurrentMediaTime()) }
                }
            }
        }
    }
    #else
    static let defteriBoz = false
    static let esyaSecimi: String? = nil
    static let esyaDegistir = false
    static func kur(_ vm: SKLfkViewModel) {}
    #endif
}
