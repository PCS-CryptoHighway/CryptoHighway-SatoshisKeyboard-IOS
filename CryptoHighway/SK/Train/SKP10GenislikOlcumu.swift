//
//  SKP10GenislikOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · K4 375 pt sığma ölçümü — P10 «Correlation» (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  K4 kare penceresinde (2026-11-06) 375 pt ölçülemedi: bu Mac'in sim çalışma zamanında Display Zoom yok, 375 pt'lik
//  cihaz (iPhone 13 mini · SE 3) yeni sim ister ve ilk açılışta canlı Firebase misafir hesabı doğar (yasak).
//  Orkestra KARARI: XCTest + ImageRenderer, fikstür DTO'larla, canlı hesap yok. Bu görünüm `-sk_p10_375` ile açılır
//  (`CryptoHighwayUITests/P10Genislik375Olcum.swift` başlatır), P10 parçalarını 375 pt'lik iki cihazın kullanılabilir
//  alanıyla (`Normalize.olcumBoyutu`) ImageRenderer'da GERÇEK bileşenlerle çizer ve her tek satır yazının gereken
//  ölçeğini (`SKTekSatirOlcumu`) sayar. Sonuç tek erişilebilirlik etiketi `p10.375.sonuc`; kareler `SK_KARE_DIZIN`e.
//
//  Fikstür Server'ın kendi çıktısıdır (`SKP10GenislikFiksturu`, üretilmiş); fiyatlar K4 canlı karesindeki değerler
//  (en uzun hane: BTC 6 hane, JUP 4 ondalık). Ağ yok, yazım yok, hesap yok. Release'te derlenmez.
//
//  ═══ KAPSAM ════════════════════════════════════════════════════════════════
//  sayaç · çift seçici · sürgü + kilit tuşu (açık · KİLİTLENİYOR · kapalı + en uzun sebep) · ölçüm alanı · tahmin
//  satırları · karne (uzun · süren). Ölçülmeyen: oynatıcı şeridi (`SKTurDurumu` sefer DTO'su ister; şerit 402'de
//  yarıdan az dolu) · iki çizgi grafiği (yazısı yalnız gün etiketi).
//

#if DEBUG
import SwiftUI

struct SKP10GenislikOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p10_375") }

    @State private var sonuc = "p10-375|olculuyor"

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
        .accessibilityIdentifier("p10.375.sonuc")
        .task { sonuc = Self.olc() }
    }

    // MARK: - Cihazlar

    struct Cihaz {
        let ad: String
        /// Kullanılabilir alan (güvenli alan düşülmüş, `Normalize` `.safe` kipi).
        let alan: CGSize
        /// `false` = yalnız kıyas (KESİK toplamına girmez): sorun 375'e mi özgü, her genişlikte mi?
        var sayilir = true
    }

    /// iPhone 13 mini 375×812 (üst 50 · alt 34) · iPhone SE 3 375×667 (üst 20). Genişlik ikisinde 375; ölçek `s`
    /// yüksekliğe göre değişir (mini 0,854 · SE 0,759) → yazı puntosu farklı, ikisi de ölçülür.
    static let cihazlar = [Cihaz(ad: "mini", alan: CGSize(width: 375, height: 728)),
                           Cihaz(ad: "se", alan: CGSize(width: 375, height: 647)),
                           // Kıyas: iPhone 17 Pro 402×874 (üst 62 · alt 34) — K4 canlı karelerinin cihazı.
                           Cihaz(ad: "ref402", alan: CGSize(width: 402, height: 778), sayilir: false)]

    // MARK: - Parçalar

    enum Kap {
        /// Oynatıcı kaydırması `padding(normalize(12))`.
        case oynatici
        /// + kilit paneli `padding(normalize(12))` (`SKKalipIkili.kilitPaneli`).
        case kilitPaneli
        /// + karne kartı iç boşluğu (`SKYuzeyKarti` · `RDLOlcu.kartIcBosluk`).
        case kart
    }

    struct Parca {
        let ad: String
        let kap: Kap
        let gorunum: AnyView
    }

    static func cozumle(_ js: String) -> [String: SKHamJSON]? {
        try? JSONDecoder().decode([String: SKHamJSON].self, from: Data(js.utf8))
    }

    static func parcalar(dil: SKParaDili) -> [Parca] {
        let g = SKTrainIkiliGorunurDurumu(cozumle(SKP10GenislikFiksturu.gorunur))
        let ts = g?.tahminler ?? []
        let fiyatlar: [String: Double] = ["BTC": 76_099.67, "ETH": 2_237.65, "SOL": 90.03, "JUP": 0.2473, "PAXG": 4_057.59]
        var p: [Parca] = [
            Parca(ad: "sayac", kap: .oynatici, gorunum: AnyView(SKP10Sayac(sayac: g?.sayac, dil: dil))),
            Parca(ad: "ciftSecici", kap: .oynatici, gorunum: AnyView(
                SKP10CiftSecici(birinciler: ["BTC", "ETH", "SOL"], ikinciler: ["ETH", "SOL", "JUP", "PAXG"], a: "BTC", b: "PAXG",
                                fiyatlar: fiyatlar, dil: dil, secA: { _ in }, secB: { _ in }))),
            Parca(ad: "kilitAcik", kap: .kilitPaneli, gorunum: AnyView(VStack(spacing: normalizeHeight(8)) {
                SKP10TahminSurgusu(adim: -95, step: 0.01, dil: dil) { _ in }
                SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.p10.kilitle")) {}
            })),
            Parca(ad: "kilitMesgul", kap: .kilitPaneli, gorunum: AnyView(
                SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.p10.kilitleniyor"), acik: false, yukleniyor: true) {})),
            Parca(ad: "kilitKapali", kap: .kilitPaneli, gorunum: AnyView(
                SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.p10.kilitle"), acik: false,
                                    sebep: AppLocale.t("sk.train.p10.kilit.TUR_DOLU")) {})),
            Parca(ad: "olcumAlani", kap: .oynatici, gorunum: AnyView(
                SKP10OlcumAlani(tahmin: SKP10Saf.odak(ts), pencereler: [15, 30, 90, 120], nmax: 120, ivms: 86_400_000,
                                denemeTavani: 10, dil: dil))),
        ]
        for t in ts {
            p.append(Parca(ad: "tahmin\(t.n)", kap: .oynatici, gorunum: AnyView(SKP10TahminSatiri(tahmin: t, denemeTavani: 10, dil: dil))))
        }
        if let k = cozumle(SKP10GenislikFiksturu.karneUzun) {
            p.append(Parca(ad: "karneUzun", kap: .kart, gorunum: AnyView(SKP10Karnesi(karne: k, seferAcik: false))))
        }
        if let k = cozumle(SKP10GenislikFiksturu.karneAra) {
            p.append(Parca(ad: "karneSuren", kap: .kart, gorunum: AnyView(SKP10Karnesi(karne: k, seferAcik: true))))
        }
        return p
    }

    /// Parçanın yerleşimde aldığı genişlik (yan boşluklar `Normalize` ölçeğiyle — o an `olcumBoyutu` etkin).
    static func genislik(_ kap: Kap, cihaz: CGFloat) -> CGFloat {
        let oynatici = cihaz - 2 * normalize(12)
        switch kap {
        case .oynatici: return oynatici
        case .kilitPaneli: return oynatici - 2 * normalize(12)
        case .kart: return oynatici - 2 * RDLOlcu.kartIcBosluk
        }
    }

    // MARK: - Ölçüm

    /// `p10-375|<dil>|kesik=n|olcekli=m|yazi=k|kalibre=a/b|` + parça satırları. KESİK = gereken ölçek < `asgariOlcek`
    /// (`SKTekSatirOlcegi.gereken` adayı seçer, hükmü çizim verir); KALİBRE = ölçer sınamasında cihaz başına K (kesik) / S (sığdı);
    /// KALİBREDIS = aynı satır rolü kapsayıcıda (N2: yeniden çizim ata ortamını taşımalı); SEBEP2 = aynı cümle bugünkü 2 satırlık kilit sebebinde (çizimin hükmü).
    static func olc() -> String {
        let dil = AppLocale.paraDili
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        var satirlar: [String] = []
        var kesik = 0, olcekli = 0, yazi = 0, kalibre = "", kalibreDis = "", bugun = ""
        for c in cihazlar {
            Normalize.olcumBoyutu = c.alan
            // Ölçer sınaması (544): ekranda kesik olan gerçek sebep satırını ölçer de KESİK demeli.
            let kal = SKTekSatirKalibrasyonu.olc(genislik: genislik(.oynatici, cihaz: c.alan.width))
            kalibre += kal.kesik ? "K" : "S"
            kalibreDis += SKTekSatirKalibrasyonu.olcDis(genislik: genislik(.oynatici, cihaz: c.alan.width)) ? "K" : "S"
            bugun += SKTekSatirKalibrasyonu.bugunKesik(genislik: genislik(.oynatici, cihaz: c.alan.width)) ? "K" : "S"
            satirlar.append([c.ad, "kalibre", "kesik=\(kal.kesik ? 1 : 0)", "kayit2=" + kal.ayrinti].joined(separator: "|"))
            // Çizimin kendi hükmüyle iki yönlü sınama: 544 cümlesi (kesik) · P10 TUR_DOLU sebebi (sınırda).
            for (ad, metin) in [("t544", SKTekSatirKalibrasyonu.sebep), ("turDolu", AppLocale.t("sk.train.p10.kilit.TUR_DOLU"))] {
                let sn = SKTekSatirKalibrasyonu.sinir(metin)
                satirlar.append([c.ad, "sinama", ad, "sinir100=\(Int((sn.cizim * 100).rounded()))/\(Int((sn.olcer * 100).rounded()))"]
                    .joined(separator: "|"))
            }
            if let dizin, let png = kal.resim?.pngData() {
                try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil == .tr ? "tr" : "en")-\(c.ad)-kalibre.png"))
            }
            for parca in parcalar(dil: dil) {
                let w = genislik(parca.kap, cihaz: c.alan.width)
                SKTekSatirOlcumu.basla()
                // Parçalar uygulamada `ScrollView` içinde (oynatıcı `kaydirma`): yükseklik önerisi yok, ideal boy. Dikey
                // sabitleme olmadan ImageRenderer yüksekliği sıkıştırabiliyor; VStack küçülebilen tek satır yazıları (ölçek
                // sözleşmesi) %76 tabanına indiriyordu — uygulamada olmayan «kesik» (karneUzun SE/TR: kesik 10 → 0).
                let r = ImageRenderer(content: parca.gorunum
                    .environment(\.skKotasyonEtiketiSarar, true)   // #453: Train yığınının ortamı (`SKDunyaSekmesi` `.train`)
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
                // Makine satırı (`|anahtar=değer`; genişlikler YARIM PUNTO tamsayı, ölçek yüzde): kesik yazıların
                // doğal/yuva genişliği hangi yazı olduğu karede aranırken kullanılır.
                let ayrinti = kayitlar.filter { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }
                    .map(\.ayrinti).sorted().joined(separator: ",")
                satirlar.append([c.ad, parca.ad, "w2=\(Int((w * 2).rounded()))", "yazi=\(kayitlar.count)", "kesik=\(k)",
                                 "olcekli=\(o)", "enDarYuzde=\(Int((enDar * 100).rounded()))", "cizim=\(resim == nil ? "yok" : "var")",
                                 "kesikler2=" + ayrinti].joined(separator: "|"))
                if resim == nil, c.sayilir { kesik += 1 }
                if let dizin, let png = resim?.pngData() {
                    try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil == .tr ? "tr" : "en")-\(c.ad)-\(parca.ad).png"))
                }
            }
            Normalize.olcumBoyutu = nil
        }
        return ["p10-375", dil == .tr ? "tr" : "en", "kesik=\(kesik)", "olcekli=\(olcekli)", "yazi=\(yazi)", "kalibre=\(kalibre)", "kalibreDis=\(kalibreDis)", "sebep2=\(bugun)", ""].joined(separator: "|")
            + "\n" + satirlar.joined(separator: "\n")
    }
}
#endif
