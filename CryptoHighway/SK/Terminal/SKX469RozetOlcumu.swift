//
//  SKX469RozetOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · #469 rozet puntosu + Terminal satırı sığma ölçümü (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  #469 (TF 2017): `.rdlYazi(.rozet)` puntosu SKRozet dışında ≈ 80 zincirde elle çiziliyordu; çoğu `skTekSatir` ile
//  AX1'de küçülüyor, bir kısmı 18 pt sabit boylu. denetci-3 (#458): AX1 TR Terminal fiyat satırı «son görülen … ·…
//  FK6JTC1W» ve grafik üstü «… · 7…» «…» ile kesik. Bu kök `-sk_x469_rozet_olcum` ile oturumsuz açılır ve süpürülen
//  GERÇEK bileşenleri (Terminal grafik başlığı + canlılık katmanı · akış rozeti · emir yüzde çipi · Ranked kulvar kartı (#481) · Arcade sonuç
//  şeridi + miktar çipleri · P06 iki plan tablosu · P07 tahmin sütunu · Örs rozeti · Terminal pili) ref402 ölçümüyle
//  (iPhone 17 Pro 402 pt, simin yazı boyu — `simctl ui content_size`) çizer ve sayar:
//   · KESİK / ÖLÇEKLİ — kalan her `skTekSatir` yazısının gereken ölçeği (`SKTekSatirOlcumu`, #458 yöntemi);
//   · TAŞAN — bileşenin çizilen eni verilen yuvadan geniş mi (doğal en sözleşmesi küçülmez; sığmayan yer açmalı).
//  Sonuç erişilebilirlik etiketi `x469.sonuc` «x469|<dil>|<boy>|kesik=n|olcekli=m|tasan=k|…» + `SK_KARE_DIZIN`e PNG/txt.
//  Fiyat örneği denetci-3 karesinin sayısı ($60.777,38, 31 sa önce; Terminal'in kendi `SKGrafikSonNokta` kaydı).
//  Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//

#if DEBUG
import SwiftUI

struct SKX469RozetOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_x469_rozet_olcum") }

    @State private var sonuc = "x469|olculuyor"
    @State private var pil: SKTerminalSekmesi = .coins

    static let sembol = "BTC"

    /// Terminal'in OFFLINE dalı: grafiğin son gerçek noktası (denetci-3 karesinin fiyatı, 31 sa önce).
    static func tohumla() {
        SKGrafikSonNokta.ortak.yaz(sembol, fiyat: 60_777.38, an: Date().timeIntervalSince1970 - 31 * 3600 - 5 * 60)
    }

    /// (ad, yuva eni, görünüm). Yuva: Terminal kartları 402 − 2·16 dış pay; Train / Arcade kartı 402 − 2·12 − 2·kart iç payı.
    static func ornekler() -> [(String, CGFloat, AnyView)] {
        let terminal: CGFloat = 402 - 2 * normalize(16)
        let kart: CGFloat = 402 - 2 * normalize(12) - 2 * RDLOlcu.kartIcBosluk
        let dil = AppLocale.paraDili
        return [
            ("TERMINAL-BASLIK", terminal, AnyView(SKGrafikBasligi(sembol: sembol).environment(\.skDurumSarar, true))),
            ("TERMINAL-GRAFIK", terminal, AnyView(
                SKGrafikCanlilikKatmani(sembol: sembol, mumVar: true, not: nil, cizimYok: false, cizildi: true,
                                        cevrimdisi: .constant(true))
                    .frame(height: normalizeHeight(120))
                    .environment(\.skDurumSarar, true))),
            ("TERMINAL-ROZET", terminal, AnyView(HStack(spacing: normalize(6)) {
                SKOyunIciRozeti()
                SKYuzdeCipi(etiket: AppLocale.t("sk.terminal.max", value: "MAX"), sikisik: true, sec: {})
                SKOrsRozet(metin: AppLocale.t("sk.ors.merdiven.sizinki", value: "YOUR KEYBOARD"), renk: .rdlVurgu)
            })),
            // #481: kulvar KARTININ tamamı (eskiden yalnız tek çip ölçülüyordu; çip satırda tek değil, iki çip + ⓘ yan yana
            // olduğundan AX1'de kart sola taştı ve ölçüm görmedi). Gerçek gövde `SKKulvarGovdesi`, kartın iç payı ile;
            // kanıt karesinin hâli: iki kulvar «henüz Ranked işlemi yok», kesim 39 dk sonra.
            ("TERMINAL-KULVAR", terminal, AnyView(
                SKKulvarGovdesi(kayit: kulvarKaydi(), tahtalar: {})
                    .padding(RDLOlcu.yogunKartIcBosluk)
                    .environment(\.skDurumSarar, true))),
            ("TERMINAL-PIL", terminal, AnyView(SKTerminalPili(secim: .constant(.coins)))),
            ("ARCADE", kart, AnyView(VStack(alignment: .leading, spacing: normalize(8)) {
                SKSonucSeridi(sonuclar: ["up", "down", "flat", "up", "up"], seri: SKArcadeSeriDTO(side: "up", count: 3))
                SKMiktarCipleri(miktarlar: [10, 25, 50, 100, 250], secili: 25, acik: true, sec: { _ in })
            })),
            // P06 iki plan tablosu: SKP06Parcalari önizlemesinin satırları (başlık rozetleri ALL NOW · SPREAD + PICK).
            ("P06", kart, AnyView(SKIkiPlanTablosu(satirlar: [
                .init(etiket: "AVG + FEE", simdi: SKSanalDolar.metin(64_264.20, dil: dil), parcali: SKSanalDolar.metin(62_903.77, dil: dil)),
                .init(etiket: "BTC", simdi: "0.077803", parcali: "0.079489"),
                .init(etiket: "NET P/L", simdi: SKSanalDolar.pnl(-163.95, dil: dil), parcali: SKSanalDolar.pnl(-54.92, dil: dil),
                      simdiRengi: .rdlZarar, parcaliRengi: .rdlZarar),
            ], secim: .spread))),
            // P07: gerçek sütun dizilişi (`SKTahminSutunlari`, SKKalipLikidite'nin kullandığı) — üç parite, BAĞLANIYOR / OFFLINE.
            ("P07", kart, AnyView(SKTahminSutunlari(semboller: ["BTC", "ETH", "SOL"]) { s in
                SKTahminSutunu(sembol: s, parite: nil, olcek: nil, merdiven: [0.5, 1, 2], tahmin: nil, acik: true,
                               baglaniyor: s == "BTC", sec: { _ in })
            })),
        ]
    }

    /// Kanıt karesindeki kulvar kaydı (işlem yok · kesim 39 dk sonra), sunucunun `cutoffAt` biçiminde.
    static func kulvarKaydi() -> SKKulvarDTO {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return SKKulvarDTO(tradePnlAvg: nil, accountPct: nil, cutoffAt: f.string(from: Date().addingTimeInterval(39 * 60)))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                ForEach(Array(Self.ornekler().enumerated()), id: \.offset) { _, o in
                    Text(verbatim: o.0).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skSatirSarar()
                    o.2.frame(width: o.1, alignment: .leading)
                }
                Text(verbatim: sonuc)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
                    .accessibilityIdentifier("x469.sonuc")
            }
            .padding(normalize(16))
        }
        .background(Color.rdlZemin)
        .task { sonuc = Self.olc() }
    }

    static func olc() -> String {
        let dil = AppLocale.paraDili == .tr ? "tr" : "en"
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        let alan = CGSize(width: 402, height: 778)
        Normalize.olcumBoyutu = alan
        defer { Normalize.olcumBoyutu = nil }
        let k = UIApplication.shared.preferredContentSizeCategory
        let boyAd = k == .large ? "L" : k == .accessibilityMedium ? "AX1" : k.rawValue
        var satirlar: [String] = []
        var kesik = 0, olcekli = 0, tasan = 0, yazi = 0
        for (ad, gw, govde) in ornekler() {
            SKTekSatirOlcumu.basla()
            let r = ImageRenderer(content: govde
                .fixedSize(horizontal: false, vertical: true)
                .background(Color.rdlZemin)
                .environment(\.colorScheme, .dark))
            r.proposedSize = ProposedViewSize(width: gw, height: nil)
            r.scale = 3
            let resim = r.uiImage
            let kayitlar = SKTekSatirOlcumu.bitir()
            let ks = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }.count + (resim == nil ? 1 : 0)
            let os = kayitlar.filter { $0.olcek < 1 && $0.olcek >= Double(SKMetinSozlesmesi.asgariOlcek) }.count
            let en = (resim?.size.width ?? 0)
            let ta = en > gw + 0.5 ? 1 : 0
            kesik += ks; olcekli += os; tasan += ta; yazi += kayitlar.count
            let ayrinti = kayitlar.filter { $0.olcek < 1 }.map(\.ayrinti).sorted().joined(separator: ",")
            satirlar.append([boyAd, ad, "yuva=\(Int(gw.rounded()))", "en=\(Int(en.rounded()))", "yazi=\(kayitlar.count)",
                             "kesik=\(ks)", "olcekli=\(os)", "tasan=\(ta)", "olcekliler=" + ayrinti].joined(separator: "|"))
            if let dizin, let png = resim?.pngData() {
                try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(boyAd)-\(ad)-ref402.png"))
            }
        }
        let s = ["x469", dil, boyAd, "kesik=\(kesik)", "olcekli=\(olcekli)", "tasan=\(tasan)", "yazi=\(yazi)", ""].joined(separator: "|")
            + "\n" + satirlar.joined(separator: "\n")
        if let dizin {
            try? s.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(boyAd)-sonuc.txt"), atomically: true, encoding: .utf8)
        }
        return s
    }
}
#endif
