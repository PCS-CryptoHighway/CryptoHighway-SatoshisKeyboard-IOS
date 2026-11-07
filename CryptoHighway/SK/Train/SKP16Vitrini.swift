//
//  SKP16Vitrini.swift
//  CryptoHighway · Satoshi's Keyboard · I-P16a görsel kabul vitrini — P16 «Impulse: four paths» (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  P16 dersi (`dersler/p16.json`, C-P16) Server'da henüz yok → ekran canlı açılamaz. Görsel kabul karesi için GERÇEK
//  `SKKalipItki` gövdesi, Server şemalarıyla doğrulanmış fikstürle (`SKP16VitrinFiksturu` ← `sk_p16_vitrin_fikstur.json`)
//  `-sk_p16_vitrin -sk_p16_hal <hal>` ile oturumsuz kökte çizilir (P14 `-sk_p14_375` yalıtımı). Hâller: bekleme · cagri ·
//  secildi · bitti · isinma · cevrimdisi · I-P16b: karne-ara (süren sefer, `araKarne` + önizlemenin piyasa yolları) ·
//  karne-biten (biten sefer, `karne`) — `SKKarne` + `SKDefter` gerçek yoldan. Grafik mumları canlı Binance'tan (ekranın kendi bileşeni); sayılar fikstürün.
//  `cagri` hâlinde son karar anı açılıştan 45 sn sonraya kaydırılır (geri sayım karesi). Karar tuşu ağa gitmez (kayıt yok).
//  Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP16Vitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p16_vitrin") }

    static var hal: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_p16_hal"), i + 1 < a.count else { return "bekleme" }
        return a[i + 1]
    }

    private struct Fikstur: Decodable {
        let ders: SKTrainDersDetayDTO
        let seferler: [String: SKHamJSON]
        let onizleme: SKTrainItkiOnizlemeDTO?
    }

    private static var fikstur: Fikstur? {
        try? JSONDecoder().decode(Fikstur.self, from: Data(SKP16VitrinFiksturu.json.utf8))
    }

    /// Karne hâlinde önizlemenin piyasa yolları (`SKP16Karnesi` ağ yerine bunu okur; Server Zod'lu T9 «dolu»).
    static var piyasa: SKTrainItkiOnizlemeDTO.PiyasaYollari? { fikstur?.onizleme?.piyasaYollari }

    private static let acilis = Date()

    private static var baglam: SKKalipBaglami? {
        guard let f = fikstur, case .nesne(var s)? = f.seferler[hal] else { return nil }
        if hal == "cagri", case .dizi(var turlar)? = s["turlar"] {
            for (i, t) in turlar.enumerated() {
                guard case .nesne(var tur) = t, case .nesne(var g)? = tur["gorunurDurum"], case .yok? = g["yol"] else { continue }
                g["sonKararMs"] = .sayi(((acilis.timeIntervalSince1970 + 45) * 1000).rounded())
                tur["gorunurDurum"] = .nesne(g)
                turlar[i] = .nesne(tur)
            }
            s["turlar"] = .dizi(turlar)
        }
        guard let veri = try? JSONEncoder().encode(SKHamJSON.nesne(s)),
              let sefer = try? JSONDecoder().decode(SKTrainSeferDTO.self, from: veri) else { return nil }
        return SKKalipBaglami(ders: f.ders, sefer: sefer, tur: nil, turAc: { _ in nil }, kararVer: { _, _ in nil },
                              okumaHatasi: nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(verbatim: "p16.vitrin|" + Self.hal)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                    .accessibilityIdentifier("p16.vitrin.hal")
                if Self.hal.hasPrefix("karne"), let b = Self.baglam {
                    SKKarne(sefer: b.sefer, tur: nil, ders: b.ders)
                    SKDefter(turlar: b.sefer.turlar)
                } else if let b = Self.baglam {
                    SKKalipItki(baglam: b)
                } else {
                    SKYuzeyDurumu(metin: "p16.vitrin|fikstür çözülmedi", renk: .rdlZarar)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.rdlZemin)
    }
}
#endif
