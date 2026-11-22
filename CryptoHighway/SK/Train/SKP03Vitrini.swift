//
//  SKP03Vitrini.swift
//  CryptoHighway · Satoshi's Keyboard · #462 görsel kabul vitrini — P03 «Kırılım anı» (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  P03'ün çağrı kartı hâlleri canlı kırılıma bağlı: TF 2017 son tarama 7–10'da piyasa şartı tutmadığı için
//  ölçülemedi. Görsel kabul karesi için GERÇEK `SKKalipCagri` gövdesi (ve oynatıcının karne/defter bileşenleri
//  `SKKarne` · `SKDefter`), Server'ın kendi yolundan üretilmiş fikstürle (`SKP03VitrinFiksturu` ←
//  `sk_p03_vitrin_fikstur.json`, üretici `sk_p03_vitrin_uret.py` + `.ts`, Server Zod `sk_p03_vitrin_zod.ts`)
//  `-sk_p03_vitrin -sk_p03_hal <hal>` ile oturumsuz kökte çizilir (P16/P17/P18 vitrini emsali). Hâller:
//    cagri   — çağrı açık, seçim öncesi (son karar anı açılıştan 45 sn sonraya kaydırılır: geri sayım karesi)
//    bekle   — BEKLE seçildi, şart henüz belli değil (#427 «doğrulanırsa»)
//    girildi — HEMEN GİR, kırılım mumu + 2 mum kapandı (#427 «çıkış 5. mumda»)
//    cikti   — 5. mum kapandı, tur KAPANDI (sonuç satırı + oynatıcının tur karnesi: brüt · ücret · net)
//    karne   — sefer BITTI (5 sayılan çağrı): `SKKarne` (P03 «Kırılım defterin» tablosu dahil) + `SKDefter`
//  `-sk_p03_alt`: kaydırma alttan başlar (uzun hâlin alt yarısının karesi) · `-sk_p03_orta`: ortadan (#467 donmuş kart). Karar tuşu ağa gitmez (kayıt yok);
//  grafik mumları canlı Binance'tan (ekranın kendi bileşeni), sayılar fikstürün. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP03Vitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p03_vitrin") }

    static var hal: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_p03_hal"), i + 1 < a.count else { return "cagri" }
        return a[i + 1]
    }

    /// Fikstürün hâlleri (üretici `sk_p03_vitrin_uret.ts` sırası); başkası «fikstür çözülmedi» der.
    static let haller = ["cagri", "bekle", "girildi", "cikti", "karne"]

    static var alttan: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p03_alt") }
    /// #467: kaydırma ortadan başlar (`cikti` hâlinde donmuş çağrı kartının karesi).
    static var ortadan: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p03_orta") }

    private struct Fikstur: Decodable {
        /// Server ders detayı dil başına (başlık, sonuç cümlesi şablonları dilin).
        let dersler: [String: SKTrainDersDetayDTO]
        let seferler: [String: SKHamJSON]
    }

    private static var fikstur: Fikstur? {
        try? JSONDecoder().decode(Fikstur.self, from: Data(SKP03VitrinFiksturu.json.utf8))
    }

    private static let acilis = Date()

    private static var baglam: SKKalipBaglami? {
        guard haller.contains(hal), let f = fikstur, case .nesne(var s)? = f.seferler[hal],
              let ders = f.dersler[AppLocale.paraDili == .tr ? "tr" : "en"] else { return nil }
        if hal == "cagri", case .dizi(var turlar)? = s["turlar"] {
            // Karar bekleyen çağrının son anı şimdiden 45 sn sonraya (P16 `cagri` emsali); başka alan değişmez.
            for (i, t) in turlar.enumerated() {
                guard case .nesne(var tur) = t, case .nesne(var g)? = tur["gorunurDurum"], case .yok? = g["secim"] else { continue }
                g["sonKararMs"] = .sayi(((SKTrainZaman.simdi(acilis).timeIntervalSince1970 + 45) * 1000).rounded())
                tur["gorunurDurum"] = .nesne(g)
                turlar[i] = .nesne(tur)
            }
            s["turlar"] = .dizi(turlar)
        }
        guard let veri = try? JSONEncoder().encode(SKHamJSON.nesne(s)),
              let sefer = try? JSONDecoder().decode(SKTrainSeferDTO.self, from: veri) else { return nil }
        return SKKalipBaglami(ders: ders, sefer: sefer, tur: sefer.turlar.last, turAc: { _ in nil }, kararVer: { _, _ in nil },
                              okumaHatasi: nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(verbatim: "p03.vitrin|" + Self.hal)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                    .accessibilityIdentifier("p03.vitrin.hal")
                if let b = Self.baglam {
                    // Oynatıcının sırası (`SKDersOynatici.seferBolumu`): kalıp gövdesi (sefer açıkken) · karne (sefer bittiyse ya da
                    // tur yeni kapandıysa) · defter.
                    if b.sefer.durum == .acik {
                        SKKalipCagri(baglam: b)
                    }
                    if Self.hal == "cikti" || Self.hal == "karne" {
                        SKKarne(sefer: b.sefer, tur: Self.hal == "cikti" ? b.sefer.turlar.last { $0.durum == .kapandi } : nil, ders: b.ders)
                    }
                    if Self.hal == "karne" {
                        SKDefter(turlar: b.sefer.turlar)
                    }
                } else {
                    SKYuzeyDurumu(metin: "p03.vitrin|fikstür çözülmedi", renk: .rdlZarar)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .defaultScrollAnchor(Self.alttan ? .bottom : Self.ortadan ? .center : .top)
        .background(Color.rdlZemin)
    }
}
#endif
