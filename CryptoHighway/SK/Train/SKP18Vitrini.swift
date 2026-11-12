//
//  SKP18Vitrini.swift
//  CryptoHighway · Satoshi's Keyboard · I-P18b görsel kabul vitrini — P18 «Delta reading» (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  P18 dersi (`dersler/p18.json`) Server'da `denetimli` → ekran canlı açılamaz. Görsel kabul karesi için GERÇEK
//  `SKKalipAkis` gövdesi, Server şemalarıyla doğrulanmış fikstürle (`SKP18VitrinFiksturu` ← `sk_p18_vitrin_fikstur.json`,
//  `sk_p18_vitrin_zod.ts`) `-sk_p18_vitrin -sk_p18_hal <hal>` ile oturumsuz kökte çizilir (P16 vitrini emsali).
//  Hâller: kart (N2 · kare 1 ders kartı) · piyasa (N2 · kare 4 tablo) · pencere · kayit · cagri · kilitli · bitti · cevrimdisi · karne-ara · karne-suresi (`SKKarne` gerçek yoldan) ·
//  eszamanli (X58 N2: kendiliğinden açılan kartın cevabı Server'ın gerçek 400 ESZAMANLI gövdesi → satır gerçek bileşende). Fikstürün zamanları (T0) açılışta şimdiki pencereye
//  kaydırılır; `cagri` hâlinde son karar anı açılıştan 45 sn sonradır (geri sayım karesi). Eylemler ağa gitmez.
//  Grafik mumları canlı Binance'tan (ekranın kendi bileşeni); şerit ve kart sayıları fikstürün. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP18Vitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p18_vitrin") }

    static var hal: String {
        let a = ProcessInfo.processInfo.arguments
        guard let i = a.firstIndex(of: "-sk_p18_hal"), i + 1 < a.count else { return "pencere" }
        return a[i + 1]
    }

    private struct Fikstur: Decodable {
        /// Server ders detayı dil başına (sonuç cümlesi şablonları dilin).
        let dersler: [String: SKTrainDersDetayDTO]
        let seferler: [String: SKHamJSON]
        /// X58 N2: vitrin eyleminin cevabı — Server'ın GERÇEK hata gövdesi (`_kaynak` notuyla, üretici `sk_p18_vitrin_uret.py`).
        let hatalar: [String: SKHamJSON]?
    }

    /// `-sk_p18_hal eszamanli`: ekranın kendiliğinden açtığı kartın cevabı Server'ın 400 ESZAMANLI gövdesi; oynatıcıyla aynı
    /// yol (`sinifla` → `dersle`). Öteki hâllerde eylem ağa gitmez ve hata dönmez.
    private static func vitrinCevabi(_ ders: SKTrainDersDetayDTO) -> SKTrainHatasi? {
        guard let h = fikstur?.hatalar?[hal], let status = h["status"].sayi,
              let veri = try? JSONEncoder().encode(h["govde"]), let govde = String(data: veri, encoding: .utf8) else { return nil }
        return SKTrainHatasi.sinifla(APIError.server(status: Int(status), message: govde)).dersle(ders)
    }

    private static var fikstur: Fikstur? {
        try? JSONDecoder().decode(Fikstur.self, from: Data(SKP18VitrinFiksturu.json.utf8))
    }

    /// Fikstürün zaman tabanı (üreticinin `T0`'ı; sunucu alanı değil → ham JSON'dan okunur, `ios_sozlesme` modeli değil).
    private static var T0: Double? {
        (try? JSONDecoder().decode(SKHamJSON.self, from: Data(SKP18VitrinFiksturu.json.utf8)))?["T0"].sayi
    }

    private static let acilis = Date()

    /// `W` · `dakikaMs` · `sonKararMs` alanlarını `fark` kadar kaydırır.
    private static func kaydir(_ j: SKHamJSON, _ fark: Double) -> SKHamJSON {
        switch j {
        case .nesne(let o):
            var y: [String: SKHamJSON] = [:]
            for (k, v) in o {
                if ["W", "dakikaMs", "sonKararMs"].contains(k), case .sayi(let n) = v { y[k] = .sayi(n + fark) } else { y[k] = kaydir(v, fark) }
            }
            return .nesne(y)
        case .dizi(let a): return .dizi(a.map { kaydir($0, fark) })
        default: return j
        }
    }

    private static var baglam: SKKalipBaglami? {
        guard let f = fikstur, let t0 = T0, let s = f.seferler[hal], let ders = f.dersler[AppLocale.paraDili == .tr ? "tr" : "en"] else { return nil }
        let simdi = SKTrainZaman.simdi(acilis).timeIntervalSince1970 * 1000
        let win = 900_000.0
        let fark = (simdi / win).rounded(.down) * win - t0
        var j = kaydir(s, fark)
        if hal == "cagri", case .nesne(var sn) = j, case .dizi(var turlar)? = sn["turlar"], case .nesne(var tur)? = turlar.first,
           case .nesne(var g)? = tur["gorunurDurum"], case .nesne(var e)? = g["etkinKart"] {
            e["sonKararMs"] = .sayi((simdi + 45_000).rounded())
            g["etkinKart"] = .nesne(e)
            tur["gorunurDurum"] = .nesne(g)
            turlar[0] = .nesne(tur)
            sn["turlar"] = .dizi(turlar)
            j = .nesne(sn)
        }
        guard let veri = try? JSONEncoder().encode(j),
              let sefer = try? JSONDecoder().decode(SKTrainSeferDTO.self, from: veri) else { return nil }
        return SKKalipBaglami(ders: ders, sefer: sefer, tur: sefer.turlar.last, turAc: { _ in vitrinCevabi(ders) }, kararVer: { _, _ in nil },
                              okumaHatasi: hal == "cevrimdisi" ? .ulasilamadi : nil)
    }

    init() {
        // N2 (Blok 565): kare 4 piyasa tablosu ağ yerine Server vektörünün gerçek satırlarından.
        SKP18PiyasaTablosu.vitrinKaynagi = try? JSONDecoder().decode(SKTrainAkisOnizlemeDTO.self, from: Data(SKP18VitrinPiyasa.json.utf8))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(verbatim: "p18.vitrin|" + Self.hal)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                    .accessibilityIdentifier("p18.vitrin.hal")
                if Self.hal == "kart", let d = Self.fikstur?.dersler[AppLocale.paraDili == .tr ? "tr" : "en"] {
                    // N2 (Blok 565): kare 1 ders kartı satırı «6 WINDOWS · 3 COINS · 15M» — gerçek `SKDersKarti`.
                    SKDersKarti(kart: d.kart, ac: {})
                } else if Self.hal == "piyasa" {
                    // N2 (Blok 565): kare 4 piyasa tablosu tek başına (ekranda defterin altında; vitrinde kaydırmasız kare için).
                    SKP18PiyasaTablosu(seferId: "vitrin-sefer", winMs: 900_000)
                } else if Self.hal.hasPrefix("karne"), let b = Self.baglam {
                    SKKarne(sefer: b.sefer, tur: nil, ders: b.ders)
                } else if let b = Self.baglam {
                    SKKalipAkis(baglam: b)
                } else {
                    SKYuzeyDurumu(metin: "p18.vitrin|fikstür çözülmedi", renk: .rdlZarar)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.rdlZemin)
    }
}
#endif
