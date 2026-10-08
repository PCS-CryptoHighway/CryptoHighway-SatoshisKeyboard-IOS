//
//  sk_strike_bicim_probe.swift
//  STRIKE SAYI BİÇİMİ fikstür sınavı (orkestra denetimi 7 · 2026-09-26) —
//  `SKStrikeBicim.swift` + kaynak dosyadan KESİLEN `SKUyanisFiyat` ile birlikte
//  swiftc'e verilip GERÇEKTEN koşturulur. Derlenmeyen kanıt kanıt değildir.
//
//  Tablo: değer önce basamağa yuvarlanır; işaret yuvarlanmış değerden.
//   −0,004 → "$0.00"   (negatif sıfır yok)     0,0049 → "$0.00"
//   −0,005 → "-$0.01"  (yarım sent kayıptır)   −0,0   → "$0.00"
//  Dolar KARAR 52'den beri `SKSanalDolar`dır (ASCII eksi, sıfırda `+`, dil
//  zorunlu); nöbet çekirdeği de derler.
//  Yüzde ve işaretli dolar aynı kuralı okur; renk kararı da (`yuvarla` == 0).
//

import Foundation   // `exit(1)` için; `SKStrikeBicim.swift` zaten Foundation okur

@main
struct StrikeBicimProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func esit(_ gercek: String, _ beklenen: String, _ ad: String) {
        iddia(gercek == beklenen, "\(ad): \"\(gercek)\" (beklenen \"\(beklenen)\")")
    }

    static func main() {
        let eksi = "\u{2212}"
        // ── dolar (KARAR 52 · I1: `SKSanalDolar`a devreder; ASCII eksi, dil zorunlu) ──
        esit(SKStrikeBicim.dolar(-0.004, dil: .en), "$0.00", "dolar −0,004 sıfıra yuvarlanır, işaretsiz")
        esit(SKStrikeBicim.dolar(-0.005, dil: .en), "-$0.01", "dolar −0,005 yarım sent → -$0.01")
        esit(SKStrikeBicim.dolar(0.0049, dil: .en), "$0.00", "dolar 0,0049 → $0.00")
        esit(SKStrikeBicim.dolar(-0.0, dil: .en), "$0.00", "dolar −0,0 → $0.00")
        esit(SKStrikeBicim.dolar(-11, dil: .en), "-$11.00", "dolar −11 → -$11.00")
        esit(SKStrikeBicim.dolar(5000, dil: .en), "$5,000.00", "dolar 5000 binlik ayraç")
        esit(SKStrikeBicim.dolar(5000, dil: .tr), "$5.000,00", "dolar TR 5000 → $5.000,00")
        esit(SKStrikeBicim.dolar(-0.005, dil: .tr), "-$0,01", "dolar TR −0,005 → -$0,01")
        // ── işaretli dolar (KARAR 52: sıfırda +) ─────────────────────────
        esit(SKStrikeBicim.isaretliDolar(-0.004, dil: .en), "$0.00", "işaretli −0,004 → $0.00 (eksi doğmaz; dil-rol K3: sıfır işaretsiz)")
        esit(SKStrikeBicim.isaretliDolar(0.004, dil: .en), "$0.00", "işaretli +0,004 → $0.00 (dil-rol K3: sıfırda işaret yok)")
        esit(SKStrikeBicim.isaretliDolar(0.005, dil: .en), "+$0.01", "işaretli 0,005 → +$0.01")
        esit(SKStrikeBicim.isaretliDolar(-0.005, dil: .en), "-$0.01", "işaretli −0,005 → -$0.01")
        esit(SKStrikeBicim.isaretliDolar(0.03, dil: .en), "+$0.03", "işaretli 0,03 → +$0.03")
        esit(SKStrikeBicim.isaretliDolar(-1234.5, dil: .tr), "-$1.234,50", "işaretli TR −1234,5 → -$1.234,50")
        // ── yüzde (fmtPct) ───────────────────────────────────────────────
        esit(SKStrikeBicim.yuzde(-0.004), "0.00%", "yüzde −0,004 → 0.00% (işaretsiz)")
        esit(SKStrikeBicim.yuzde(-0.005), eksi + "0.01%", "yüzde −0,005 → −0.01%")
        esit(SKStrikeBicim.yuzde(0.0049), "0.00%", "yüzde 0,0049 → 0.00%")
        esit(SKStrikeBicim.yuzde(-1.1), eksi + "1.10%", "yüzde −1,1 → −1.10%")
        esit(SKStrikeBicim.yuzde(0.0004, basamak: 3), "0.000%", "yüzde 3 basamak 0,0004 → 0.000%")
        esit(SKStrikeBicim.yuzde(-0.0005, basamak: 3), eksi + "0.001%", "yüzde 3 basamak −0,0005 → −0.001%")
        // ── renk kararının okuduğu yuvarlama ─────────────────────────────
        iddia(SKStrikeBicim.yuvarla(-0.004, basamak: 2) == 0, "yuvarla(−0,004) == 0 ⇒ nötr renk")
        iddia(SKStrikeBicim.yuvarla(-0.005, basamak: 2) < 0, "yuvarla(−0,005) < 0 ⇒ kayıp rengi")
        iddia(SKStrikeBicim.yuvarla(0.0049, basamak: 2) == 0, "yuvarla(0,0049) == 0 ⇒ nötr")
        iddia(SKStrikeBicim.yuvarla(-0.0, basamak: 2) == 0 && SKStrikeBicim.yuvarla(-0.0, basamak: 2).sign == .plus,
              "yuvarla(−0,0) artı sıfır")
        // ── kaldıraç ve taban puan ───────────────────────────────────────
        esit(SKStrikeBicim.kaldirac(5), "5.0x", "kaldıraç 5 → 5.0x")
        esit(SKStrikeBicim.bps(10), "0.1%", "10 bps → 0.1%")
        esit(SKStrikeBicim.bps(100), "1%", "100 bps → 1%")

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        // `exit(1)`: tamponlanan ✕ satırları koşucuya ulaşsın (fatalError tamponu düşürüyordu).
        if dusen > 0 { exit(1) }
    }
}
