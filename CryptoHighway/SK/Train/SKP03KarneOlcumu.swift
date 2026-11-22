//
//  SKP03KarneOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · #458 P03 «Kırılım defterin» sığma ölçümü (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  TF 2017 son tarama 10 (09b9ad0a, AX1, 402 pt): P03 karnesinin «Kırılım defterin» tablosunda son başlık «NET…» kesik,
//  BEKLE tutarı küçük. P03 karnesi canlı sefer ister (dokunuşlu yol); bu görünüm `-sk_p03_karne_olcum` ile oturumsuz
//  kökte açılır ve P03 karnesini GERÇEK bileşenlerle (`SKKalipKarnesi` · `SKDefterIzgarasi`) iki biçimde çizer:
//   · ekranda, simin o anki yazı boyuyla (`simctl ui content_size`) — kare bu;
//   · ImageRenderer'da 402 pt kart eninde, simin yazı boyuyla, her tek satır yazının gereken ölçeği
//     (`SKTekSatirOlcumu`) sayılır → erişilebilirlik etiketi `p03.karne.sonuc` «p03-karne|<dil>|kesik=n|olcekli=m|…».
//  Rol kuralı: aynı dosyanın P05 YAKIN / KOVALAMA tablosu da (aynı eski satır yapısından ızgaraya geçti) ölçülür.
//  denetci-3 (#458 RET ek): Train dışındaki tek sabit sütunlu defter adayı Manipulation TAPE (`SKManipSeritKarti`,
//  yer sütunu `frame(width: 44)` + `skTekSatir`) de aynı ölçümde: «DEFTER» / «BOOK» · «EĞRİ» / «CURVE» kesiliyor mu?
//  ROZET: ortak rozet rolü (`SKRozet` üç biçim + sembol, `SKCanliRozeti` dört hâl, `SKSanalDolarRozeti`) aynı ölçümde —
//  AX1'de yazı 18 pt sabit boya sığmayıp küçülüyordu (#458 ek).
//  Satırlar `SKSeritSatiriDTO` biçiminde (Server `tapeSatiri` alanları); fiyat / tutar en uzun haneli örnek.
//
//  Fikstür: P03 = tarama 10 test hesabının canlı karnesindeki sayılar (TR kare `w3-AX1-p03-karne-NET-kesik.png`:
//  BEKLE 1 · 0 · 1 · −$4,08 · SEÇİLMEDİ 18 · 9 · 9 · ÜCRET −$2,00 · BRÜT → NET −$2,08 → −$4,08 · GEÇTİKLERİN 18 /
//  +$14,57 · VOID 1), P1X birimi (100 P1X = $1). P05 = Server pilot vektörü `tests/sk/train/vektorler/p05.json` ›
//  `karne.pilot.stats`. Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKP03KarneOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p03_karne_olcum") }

    @State private var sonuc = "p03-karne|olculuyor"

    static let p03 = #"{"secimler":{"GIR":{"n":0,"tuttu":0,"geriDondu":0,"islem":0,"brutP1x":null,"netP1x":null,"ucretP1x":0},"BEKLE":{"n":1,"tuttu":0,"geriDondu":1,"islem":1,"brutP1x":-208,"netP1x":-408,"ucretP1x":200},"GEC":{"n":0,"tuttu":0,"geriDondu":0,"islem":0,"brutP1x":null,"netP1x":null,"ucretP1x":0},"YOK":{"n":18,"tuttu":9,"geriDondu":9,"islem":0,"brutP1x":null,"netP1x":null,"ucretP1x":0}},"kirilim":null,"tuttu":null,"geriDondu":null,"brutP1x":-208,"ucretP1x":200,"netP1x":-408,"bekleEngel":{"n":0,"geriDondu":0},"birakilan":{"n":18,"tuttu":9,"karsiOlguNetP1x":1457},"void":{"n":1,"ucretP1x":0}}"#
    static let p05 = #"{"n":4,"past":1.3215353319850902,"delay":167.749,"stop":3.82153533198509,"brutP1x":-438,"ucretP1x":799,"netP1x":-1237,"basaBas":null,"early":{"n":2,"win":2,"R":0.2543564458377448,"stop":2.7483998064080954},"late":{"n":2,"win":0,"R":-0.5455415626492731,"stop":4.894670857562085}}"#

    static let serit: [SKSeritSatiriDTO] = [
        SKSeritSatiriDTO(at: "2026-11-21T05:41:07.000Z", side: "buy", kind: "trade", price: 0.0004321, tokens: 1_157_134, quoteUsd: 500, venue: "book", mine: true),
        SKSeritSatiriDTO(at: "2026-11-21T05:40:52.000Z", side: "sell", kind: "trade", price: 0.0004298, tokens: 2_326_663, quoteUsd: 1_000, venue: "curve", mine: false),
        SKSeritSatiriDTO(at: "2026-11-21T05:40:31.000Z", side: "buy", kind: "trade", price: 0.0004276, tokens: 23_386_342, quoteUsd: 10_000, venue: "book", mine: false),
    ]

    /// Rozet rolünün bütün biçimleri, gerçek sözlerle (en uzunları: «CONNECTING» · «LAST TRADE» · «NO NAMES»).
    static var rozetler: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.sen", "YOU"), renk: .rdlVurgu, bicim: .dolgu)
                SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.serit.adsiz", "NO NAMES"), renk: .rdlSoluk, bicim: .ciplak)
                SKRozet(metin: AppLocale.t("sk.train.p02.seferBitti", value: "Campaign over"), renk: .rdlZarar)
            }
            HStack(spacing: normalizeWidth(6)) {
                SKRozet(metin: "", renk: .rdlKazanc, sembol: "checkmark")
                SKCanliRozeti(durum: .canli)
                SKCanliRozeti(durum: .baglaniyor)
                SKSanalDolarRozeti()
            }
            HStack(spacing: normalizeWidth(6)) {
                SKCanliRozeti(durum: .sonIslem)
                SKCanliRozeti(durum: .cevrimdisi)
            }
        }
    }

    static func cozumle(_ js: String) -> [String: SKHamJSON] {
        (try? JSONDecoder().decode([String: SKHamJSON].self, from: Data(js.utf8))) ?? [:]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                SKYuzeyKarti(baslik: "P03 · #458") {
                    SKKalipKarnesi(dersId: "P03", karne: Self.cozumle(Self.p03))
                }
                SKYuzeyKarti(baslik: "P05 · #458") {
                    SKKalipKarnesi(dersId: "P05", karne: Self.cozumle(Self.p05))
                }
                SKManipSeritKarti(rows: Self.serit)
                Self.rozetler
                Text(verbatim: sonuc)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
                    .accessibilityIdentifier("p03.karne.sonuc")
            }
            .padding(normalize(12))
        }
        .environment(\.skKotasyonEtiketiSarar, true)   // Train yığınının ortamı (`SKDunyaSekmesi` `.train`)
        .background(Color.rdlZemin)
        .task { sonuc = Self.olc() }
    }

    /// ref402 (iPhone 17 Pro 402×874, üst 62 · alt 34) kart eni; L ve AX1.
    static func olc() -> String {
        let dil = AppLocale.paraDili
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        let alan = CGSize(width: 402, height: 778)
        Normalize.olcumBoyutu = alan
        defer { Normalize.olcumBoyutu = nil }
        let w = alan.width - 2 * normalize(12) - 2 * RDLOlcu.kartIcBosluk
        var satirlar: [String] = []
        var kesik = 0, olcekli = 0, yazi = 0
        // Yazı boyu simin kendi ayarından (`simctl ui content_size`): `rdlYazi` puntoyu uygulamanın içerik boyundan okur,
        // `dynamicTypeSize` ortamı ImageRenderer'da puntoyu değiştirmiyor (ilk koşuda L ve AX1 kareleri bayt bayt aynıydı).
        let boyAd = UIApplication.shared.preferredContentSizeCategory == .large ? "L"
            : UIApplication.shared.preferredContentSizeCategory == .accessibilityMedium ? "AX1"
            : UIApplication.shared.preferredContentSizeCategory.rawValue
        do {
            for ad in ["P03", "P05", "TAPE", "ROZET"] {
                SKTekSatirOlcumu.basla()
                let govde: AnyView = ad == "TAPE" ? AnyView(SKManipSeritKarti(rows: serit))
                    : ad == "ROZET" ? AnyView(Self.rozetler)
                    : AnyView(SKKalipKarnesi(dersId: ad, karne: cozumle(ad == "P03" ? p03 : p05)))
                // TAPE kendi kartını çizer, Manipulation kaydırması `padding(normalize(12))`; Train ortamı yok.
                let gw = ad == "TAPE" || ad == "ROZET" ? alan.width - 2 * normalize(12) : w
                let r = ImageRenderer(content: govde
                    .environment(\.skKotasyonEtiketiSarar, ad != "TAPE")
                    .frame(width: gw)
                    .fixedSize(horizontal: false, vertical: true)
                    .background(Color.rdlZemin)
                    .environment(\.colorScheme, .dark))
                r.proposedSize = ProposedViewSize(width: gw, height: nil)
                r.scale = 3
                let resim = r.uiImage
                let kayitlar = SKTekSatirOlcumu.bitir()
                let k = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count
                let o = kayitlar.filter { $0.olcek < 1 && $0.olcek >= Double(SKMetinSozlesmesi.asgariOlcek) }.count
                kesik += k; olcekli += o; yazi += kayitlar.count
                let ayrinti = kayitlar.filter { $0.olcek < 1 }.map(\.ayrinti).sorted().joined(separator: ",")
                satirlar.append([boyAd, ad, "yazi=\(kayitlar.count)", "kesik=\(k)", "olcekli=\(o)",
                                 "cizim=\(resim == nil ? "yok" : "var")", "olcekliler=" + ayrinti].joined(separator: "|"))
                if resim == nil { kesik += 1 }
                if let dizin, let png = resim?.pngData() {
                    try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil == .tr ? "tr" : "en")-\(boyAd)-\(ad)-ref402.png"))
                }
            }
        }
        let s = ["p03-karne", dil == .tr ? "tr" : "en", boyAd, "kesik=\(kesik)", "olcekli=\(olcekli)", "yazi=\(yazi)", ""].joined(separator: "|")
            + "\n" + satirlar.joined(separator: "\n")
        if let dizin {
            try? s.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil == .tr ? "tr" : "en")-\(boyAd)-sonuc.txt"), atomically: true, encoding: .utf8)
        }
        return s
    }
}
#endif
