//
//  SKP12GenislikOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P12b 375 pt sığma ölçümü — P12 «Loss mirror» ayna + tur defteri (YALNIZ DEBUG)
//  + I-P12a kare 2–3 parçaları (`SKP12aGenislikParcalari`).
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  P12-PLAN I-P12b kabulü: ayna kartı + 10 satırlık defter (5 sütun) 375 pt'de EN+TR taşmaz (TR'de en riskli etiketler
//  «ELLE KAZANÇ → SONRA TP» · «KAYIP ÷ KAZANÇ · TUTMA» · ücret etiketi). Yöntem P11'in K4 yolu (`SKP11GenislikOlcumu`,
//  orkestra KARARI 2026-11-06: XCTest + ImageRenderer, fikstür, canlı hesap yok): bu görünüm `-sk_p12_375` ile açılır
//  (`CryptoHighwayUITests/P12Genislik375Olcum.swift`), P12 karnesini 375 pt'lik iki cihazın kullanılabilir alanıyla
//  GERÇEK bileşenle (`SKP12Karnesi` → `SKP12Aynasi` + defter; PROGRESS kartı aynı `SKP12Aynasi`) çizer ve her tek satır
//  yazının gereken ölçeğini sayar. Cihaz tablosu, yerleşim genişliği ve ölçüm döngüsü P10/P11'inkiyle AYNI
//  (`SKP10GenislikOlcumu.cihazlar` · `.genislik`); sonuç etiketi `p12.375.sonuc`, kareler `SK_KARE_DIZIN`e.
//
//  Fikstür Server S-P12-2 çıktısı (`SKP12GenislikFiksturu` ← `sk_p12_karne_fikstur.json`).
//  Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP12GenislikOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p12_375") }

    @State private var sonuc = "p12-375|olculuyor"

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
        .accessibilityIdentifier("p12.375.sonuc")
        .task { sonuc = Self.olc() }
    }

    static func parcalar() -> [SKP11GenislikOlcumu.Parca] {
        typealias P = SKP11GenislikOlcumu.Parca
        var p: [P] = []
        // Biten seferler: sefer kapalı, açık tur yok (cümle `SKKarne`de, bu ölçümün dışında).
        for (ad, js) in [("karneIzleme", SKP12GenislikFiksturu.karneIzleme), ("karneUzunTutma", SKP12GenislikFiksturu.karneUzunTutma),
                         ("karneElleHepsi", SKP12GenislikFiksturu.karneElleHepsi)] {
            if let k = SKP10GenislikOlcumu.cozumle(js) {
                p.append(P(ad: ad, kap: .kart, gorunum: AnyView(
                    SKP12Karnesi(karne: k, hedef: 10, seferAcik: false, bitenTur: 10, ucretOrani: 0.001, sabitSimdiMs: 0))))
            }
        }
        // Süren sefer (6 kapanan + 2 VOID → açık tur 7. satır, n + 1): Server'ın açık tur görünür durumu (`girisMs`).
        // Sabit an = giriş + 1 sa 2 dk (en uzun süre metni «1:02:00»): ImageRenderer tek kare çizer (`sabitSimdiMs`).
        let g = SKP10GenislikOlcumu.cozumle(SKP12GenislikFiksturu.acikGorunur) ?? [:]
        let giris = g["girisMs"]?.sayi ?? 0
        if let k = SKP10GenislikOlcumu.cozumle(SKP12GenislikFiksturu.karneSuren) {
            p.append(P(ad: "karneSuren", kap: .kart, gorunum: AnyView(
                SKP12Karnesi(karne: k, hedef: 10, seferAcik: true, bitenTur: 6, acikVar: true, acikGirisMs: giris,
                             ucretOrani: 0.001, sabitSimdiMs: giris + 3_720_000))))
        }
        if let k = SKP10GenislikOlcumu.cozumle(SKP12GenislikFiksturu.karneBos) {
            p.append(P(ad: "karneBos", kap: .kart, gorunum: AnyView(
                SKP12Karnesi(karne: k, hedef: 10, seferAcik: true, bitenTur: 0, ucretOrani: 0.001, sabitSimdiMs: 0))))
        }
        // Ders kartı (S-P12-3): Server'ın kendi kartı (`dersKarti`, uygulamanın dili), «MIRROR IN · TRAIN › PROGRESS» satırıyla.
        let kartJs = AppLocale.paraDili == .tr ? SKP12GenislikFiksturu.kartTr : SKP12GenislikFiksturu.kartEn
        if let kart = try? JSONDecoder().decode(SKTrainDersKartiDTO.self, from: Data(kartJs.utf8)) {
            p.append(P(ad: "dersKarti", kap: .oynatici, gorunum: AnyView(SKDersKarti(kart: kart) {})))
        }
        // I-P12a kare 2–3 (P11a emsali: ayrı parça dosyası, aynı ölçüm döngüsü).
        p += SKP12aGenislikParcalari.parcalar()
        return p
    }

    /// `p12-375|<dil>|kesik=n|olcekli=m|yazi=k|` + parça satırları (P10/P11 biçimi). KESİK = gereken ölçek < `asgariOlcek`.
    static func olc() -> String {
        let dil = AppLocale.paraDili
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        var satirlar: [String] = []
        var kesik = 0, olcekli = 0, yazi = 0
        for c in SKP10GenislikOlcumu.cihazlar {
            Normalize.olcumBoyutu = c.alan
            for parca in parcalar() {
                let w = SKP10GenislikOlcumu.genislik(parca.kap, cihaz: c.alan.width)
                SKTekSatirOlcumu.basla()
                let r = ImageRenderer(content: parca.gorunum
                    .frame(width: w)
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
                    try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("p12-\(dil == .tr ? "tr" : "en")-\(c.ad)-\(parca.ad).png"))
                }
            }
            Normalize.olcumBoyutu = nil
        }
        return ["p12-375", dil == .tr ? "tr" : "en", "kesik=\(kesik)", "olcekli=\(olcekli)", "yazi=\(yazi)", ""].joined(separator: "|")
            + "\n" + satirlar.joined(separator: "\n")
    }
}
#endif
