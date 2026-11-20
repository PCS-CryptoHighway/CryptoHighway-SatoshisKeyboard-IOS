//
//  SKP11GenislikOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P11b 375 pt sığma ölçümü — P11 «Fees inside R» karne + kart (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  P11-PLAN §3 I-P11b kabulü: defter 10 satır (7 sütun) 375 pt'de sığar; EN+TR taşma yok. Yöntem 549'un K4 yolu
//  (`SKP10GenislikOlcumu`, orkestra KARARI 2026-11-06: XCTest + ImageRenderer, fikstür, canlı hesap yok): bu görünüm
//  `-sk_p11_375` ile açılır (`CryptoHighwayUITests/P11Genislik375Olcum.swift`), P11 karnesini ve kart satırını 375 pt'lik
//  iki cihazın kullanılabilir alanıyla GERÇEK bileşenlerle çizer ve her tek satır yazının gereken ölçeğini sayar.
//  Cihaz tablosu, yerleşim genişliği ve ölçüm döngüsünün kuralları P10'unkiyle AYNI (`SKP10GenislikOlcumu.cihazlar` ·
//  `.genislik`); sonuç etiketi `p11.375.sonuc`, kareler `SK_KARE_DIZIN`e.
//
//  Fikstür Server S-P11-2 çıktısı (`SKP11GenislikFiksturu` ← `sk_p11_karne_fikstur.json`).
//  Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP11GenislikOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p11_375") }

    @State private var sonuc = "p11-375|olculuyor"

    var body: some View {
        ScrollView {
            Text(verbatim: sonuc)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
        }
        .background(Color.rdlZemin)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: sonuc))
        .accessibilityIdentifier("p11.375.sonuc")
        .task { sonuc = Self.olc() }
    }

    struct Parca {
        let ad: String
        let kap: SKP10GenislikOlcumu.Kap
        let gorunum: AnyView
    }

    static func parcalar(dil: SKParaDili) -> [Parca] {
        var p: [Parca] = []
        // Kart satırı (§4 S5): `sureMetni`nin `mumSecimi` dalı, ders kartının satır rolüyle.
        let kart = AppLocale.plural("sk.train.kart.mumSecimi", SKSayi.sayi(10, hane: 0, dil: dil),
                                    SKDersKarti.mumEtiketi("1m"), SKDersKarti.mumEtiketi("15m"), 10)
        p.append(Parca(ad: "kartSatiri", kap: .oynatici, gorunum: AnyView(
            Text(verbatim: kart).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir())))
        if let k = SKP10GenislikOlcumu.cozumle(SKP11GenislikFiksturu.karneUzun) {
            p.append(Parca(ad: "karneUzun", kap: .kart, gorunum: AnyView(
                SKP11Karnesi(karne: k, hedef: 10, seferAcik: false, bitenTur: 10, ucretOrani: 0.001))))
        }
        if let k = SKP10GenislikOlcumu.cozumle(SKP11GenislikFiksturu.karneAra) {
            // Süren tur satırı (S1): Server'ın açık tur görünür durumu (`acikGorunur`: iv · ucretOrani · girisMs); defter
            // 6 kapanan + 2 VOID → açık tur 7. satırda (n + 1). Sabit an = giriş + 1 sa 2 dk (en uzun süre metni «1:02:00»):
            // ImageRenderer tek kare çizer; saniyelik TimelineView ölçüm çiziminde kurulmaz (`sabitSimdiMs`).
            let g = SKP10GenislikOlcumu.cozumle(SKP11GenislikFiksturu.acikGorunur) ?? [:]
            let giris = g["girisMs"]?.sayi ?? 0
            let acik = SKP11KarneSunum.AcikTur(iv: g["iv"]?.metinDegeri, ucretOrani: g["ucretOrani"]?.sayi, girisMs: giris)
            let simdi = giris + 3_720_000
            p.append(Parca(ad: "karneSuren", kap: .kart, gorunum: AnyView(
                SKP11Karnesi(karne: k, hedef: 10, seferAcik: true, bitenTur: 6, acik: acik, ucretOrani: 0.001,
                              sabitSimdiMs: simdi))))
        }
        // I-P11a kart 2–3 parçaları (mum satırı · önizleme · aynı ücret · bilet): `SKP11aGenislikParcalari`.
        // I-P15b: P15 karne (dört durum) + P15 defter satırları — `SKP15GenislikParcalari` (aynı ölçüm, P11a emsali).
        // X56: tp-sl-tur olay tostu (Server cümlesi, EN+TR) — `SKTpSlOlayGenislikParcalari`.
        return p + SKP11aGenislikParcalari.parcalar() + SKP15GenislikParcalari.parcalar() + SKTpSlOlayGenislikParcalari.parcalar()
    }

    /// `p11-375|<dil>|kesik=n|olcekli=m|yazi=k|` + parça satırları (P10 biçimi). KESİK = gereken ölçek < `asgariOlcek`.
    static func olc() -> String {
        let dil = AppLocale.paraDili
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        var satirlar: [String] = []
        var kesik = 0, olcekli = 0, yazi = 0
        for c in SKP10GenislikOlcumu.cihazlar {
            Normalize.olcumBoyutu = c.alan
            for parca in parcalar(dil: dil) {
                let w = SKP10GenislikOlcumu.genislik(parca.kap, cihaz: c.alan.width)
                SKTekSatirOlcumu.basla()
                // #454: P10 ölçümüyle aynı dikey sabitleme — yoksa ImageRenderer yüksekliği sıkıştırıp tek satır yazıları
                // ölçek tabanına indiriyordu (son tarama 9 P15 «Seçimlerin» küçük: uygulamada olmayan küçülme). Train
                // yığınının ortamı (`skKotasyonEtiketiSarar`, `SKDunyaSekmesi` `.train`) parçalara da kurulur.
                let r = ImageRenderer(content: parca.gorunum
                    .environment(\.skKotasyonEtiketiSarar, true)
                    .frame(width: w)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(Color.rdlZemin)
                    .environment(\.colorScheme, .dark))
                r.proposedSize = ProposedViewSize(width: w, height: nil)
                r.scale = 3
                let resim = r.uiImage
                let kayitlar = SKTekSatirOlcumu.bitir()
                let k = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count
                let o = kayitlar.filter { $0.olcek < 1 && $0.olcek >= Double(SKMetinSozlesmesi.asgariOlcek) }.count
                let enDar = kayitlar.map(\.olcek).min() ?? 1
                if c.sayilir { kesik += k; olcekli += o; yazi += kayitlar.count }
                let ayrinti = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }
                    .map { "\($0.dogal)/\($0.yuva)" }.sorted().joined(separator: ",")
                satirlar.append([c.ad, parca.ad, "w2=\(Int((w * 2).rounded()))", "yazi=\(kayitlar.count)", "kesik=\(k)",
                                 "olcekli=\(o)", "enDarYuzde=\(Int((enDar * 100).rounded()))", "cizim=\(resim == nil ? "yok" : "var")",
                                 "kesikler2=" + ayrinti].joined(separator: "|"))
                if resim == nil, c.sayilir { kesik += 1 }
                if let dizin, let png = resim?.pngData() {
                    try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("p11-\(dil == .tr ? "tr" : "en")-\(c.ad)-\(parca.ad).png"))
                }
            }
            Normalize.olcumBoyutu = nil
        }
        return ["p11-375", dil == .tr ? "tr" : "en", "kesik=\(kesik)", "olcekli=\(olcekli)", "yazi=\(yazi)", ""].joined(separator: "|")
            + "\n" + satirlar.joined(separator: "\n")
    }
}
#endif
