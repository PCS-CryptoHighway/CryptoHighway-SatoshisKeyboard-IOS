//
//  son_islem_sinav.swift — `SKTerminalTazelik.hal`in ÇALIŞAN sınavı (X135, 2026-11-13)
//
//  Nöbet (`tools/numbers/sk_besleme_son_islem_guard.py` Y1) bu dosyayı çekirdekle
//  birlikte DERLER ve ÇALIŞTIRIR:
//      xcrun swiftc -O -o <tmp> CryptoHighway/SK/Cekirdek/SKTerminalTazelik.swift \
//                             tools/besleme/son_islem_sinav.swift && <tmp>
//  Çıkış 0 = bütün iddialar tuttu; 1 = bir iddia düştü (düşenler basılır).
//
//  Ölçülen olay (564, 11-12 gece): SOL'de son 60 sn'de 28 tik; soket bağlı,
//  BTC akarken SOL 5 sn sustu ve grafik "OFFLINE · last seen …" dedi. Kural:
//  OFFLINE yalnız gerçek bağlantı kaybı; sembol sessizliği `.sonIslem`.
//
//  ⚠ `CryptoHighway/` dışında durur: Xcode hedefine girmez, yalnız nöbet derler.
//

import Foundation

@main
enum SonIslemSinavi {
    static var dusen: [String] = []
    static var sayac = 0
    static func iddia(_ kosul: Bool, _ ad: String) {
        sayac += 1
        if !kosul { dusen.append(ad) }
    }

    typealias H = SKTerminalTazelik.Hal
    static func hal(adres: Bool = true, bagli: Bool = true, baglaniyor: Bool = false,
                    tik: Int?, akis: Int?, baglanma: Int? = 1_000) -> H {
        SKTerminalTazelik.hal(adresVar: adres, soketBagli: bagli, soketBaglaniyor: baglaniyor,
                              sonTikYasiMs: tik, akisYasiMs: akis, baglanmaSuresiMs: baglanma)
    }

    static func main() {
        // Sayılar sunucuyla tek (`TAZE_MS` 5 s · bağlanma 8 s).
        iddia(SKTerminalTazelik.tazeMs == 5_000, "tazeMs 5000")
        iddia(SKTerminalTazelik.baglanmaMs == 8_000, "baglanmaMs 8000")

        // LIVE: bağlı + sembolün son tiki ≤ 5 s (sınır dahil).
        iddia(hal(tik: 300, akis: 300) == .canli, "taze tik LIVE")
        iddia(hal(tik: 5_000, akis: 5_000) == .canli, "5000 sınırı LIVE")

        // 564 olayı: SOL 5,4 sn sessiz, BTC 0,3 sn önce aktı → LAST TRADE, OFFLINE DEĞİL.
        iddia(hal(tik: 5_400, akis: 300) == .sonIslem, "564 SOL sessizliği LAST TRADE")
        iddia(hal(tik: 5_001, akis: 5_000) == .sonIslem, "akış 5000 sınırı canlı")
        iddia(hal(tik: 60_000, akis: 500) == .sonIslem, "uzun sembol sessizliği, akış canlı → LAST TRADE")

        // Gerçek bağlantı kaybı: akış da sustu → OFFLINE.
        iddia(hal(tik: 5_400, akis: 5_001) == .cevrimdisi, "akış 5001 sessiz → OFFLINE")
        iddia(hal(tik: 9_000, akis: nil) == .cevrimdisi, "akıştan hiç mesaj yok → OFFLINE")

        // WS kesik: taze tik ve akış olsa bile OFFLINE (soket kapalı).
        iddia(hal(bagli: false, tik: 300, akis: 300) == .cevrimdisi, "soket kapalı → OFFLINE")
        iddia(hal(bagli: false, tik: 5_400, akis: 300) == .cevrimdisi, "soket kapalı + sessiz → OFFLINE")
        iddia(hal(adres: false, tik: 300, akis: 300) == .cevrimdisi, "adres yok → OFFLINE")

        // Bağlanırken: eski akış canlılık sayılmaz; taze tik LIVE kalır (eski kural).
        iddia(hal(bagli: false, baglaniyor: true, tik: 300, akis: 300) == .canli, "bağlanırken taze tik LIVE")
        iddia(hal(bagli: false, baglaniyor: true, tik: 5_400, akis: 300) == .cevrimdisi,
              "bağlanırken akış sayılmaz → OFFLINE")

        // Bu sembolden hiç tik yok: 8 s CONNECTING, sonra akış canlıysa LAST TRADE.
        iddia(hal(tik: nil, akis: 300, baglanma: nil) == .baglaniyor, "tik yok, süre yok → CONNECTING")
        iddia(hal(tik: nil, akis: 300, baglanma: 8_000) == .baglaniyor, "8000 sınırı CONNECTING")
        iddia(hal(tik: nil, akis: 300, baglanma: 8_001) == .sonIslem, "8 s doldu, akış canlı → LAST TRADE")
        iddia(hal(tik: nil, akis: 9_000, baglanma: 8_001) == .cevrimdisi, "8 s doldu, akış sessiz → OFFLINE")
        iddia(hal(tik: nil, akis: nil, baglanma: 8_001) == .cevrimdisi, "8 s doldu, akış hiç yok → OFFLINE")

        // akisCanli tek başına (sınır dahil canlı).
        iddia(SKTerminalTazelik.akisCanli(akisYasiMs: 5_000), "akisCanli 5000")
        iddia(!SKTerminalTazelik.akisCanli(akisYasiMs: 5_001), "akisCanli 5001 değil")
        iddia(!SKTerminalTazelik.akisCanli(akisYasiMs: nil), "akisCanli nil değil")

        if dusen.isEmpty {
            print("SON İŞLEM ÇEKİRDEK SINAVI 🟢 — \(sayac) iddia tuttu")
            exit(0)
        } else {
            print("SON İŞLEM ÇEKİRDEK SINAVI 🔴 — \(dusen.count)/\(sayac) düştü: \(dusen.joined(separator: " | "))")
            exit(1)
        }
    }
}
