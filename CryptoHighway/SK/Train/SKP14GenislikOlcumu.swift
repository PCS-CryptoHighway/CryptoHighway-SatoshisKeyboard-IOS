//
//  SKP14GenislikOlcumu.swift
//  CryptoHighway · Satoshi's Keyboard · I-P14a 375 pt sığma ölçümü + görsel kabul karesi — P14 kare 2 (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  I-P14a görsel kabulü (orkestra 11-06): P14 dersi yayında değil, canlı simde açılmaz → kare 549/P11 K4 yoluyla
//  (XCTest + ImageRenderer, fikstür, ağ/yazım/hesap yok). Bu görünüm `-sk_p14_375` ile açılır
//  (`CryptoHighwayUITests/P14Genislik375Olcum.swift`), ÜRÜNÜN kendi yüzeyini (`SKP14KurulumYuzeyi`) Server'ın gerçek
//  önizleme cevabıyla (`SKP14GenislikFiksturu`) 375 pt'lik iki cihazın alanında çizer ve her tek satır yazının gereken
//  ölçeğini sayar (P10 kuralları: `SKP10GenislikOlcumu.cihazlar` · `.genislik`). Sonuç etiketi `p14.375.sonuc`, kareler
//  `SK_KARE_DIZIN`e. Beş hâl: pilot kare 2 (SEÇİM yok → «Pick the plan…») · HIZLI seçili (START açık) · OFFLINE (ara hâl 3) · gösterge yok
//  (ara hâl 2) · önizleme bekleniyor (ara hâl 1, «—») + kilit sebepleri parçası (P06'nın üç sebebi + P14 gösterge yok).
//  Besleme `.canli` verilir (ImageRenderer ağsız; değerler fikstürden).
//

#if DEBUG
import SwiftUI

struct SKP14GenislikOlcumu: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_p14_375") }

    @State private var sonuc = "p14-375|olculuyor"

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
        .accessibilityIdentifier("p14.375.sonuc")
        .task { sonuc = Self.olc() }
    }

    static func parcalar() -> [(ad: String, gorunum: AnyView)] {
        guard let sab = try? JSONDecoder().decode([String: SKTrainDersSabitiDTO].self, from: Data(SKP14GenislikFiksturu.sabitler.utf8)),
              let k = SKP14Kurulumu(sab),
              let o = try? JSONDecoder().decode(SKTrainP14OnizlemeDTO.self, from: Data(SKP14GenislikFiksturu.onizleme.utf8)) else { return [] }
        // Ara hâl 2: Server'ın AYNI cevabı, `gosterge` null (Server günler yetmeyince böyle döner; şema nullable).
        var ham = (try? JSONSerialization.jsonObject(with: Data(SKP14GenislikFiksturu.onizleme.utf8)) as? [String: Any]) ?? [:]
        ham["gosterge"] = NSNull()
        let og = (try? JSONSerialization.data(withJSONObject: ham)).flatMap { try? JSONDecoder().decode(SKTrainP14OnizlemeDTO.self, from: $0) }
        let p0 = o.plan
        func yuzey(_ o: SKTrainP14OnizlemeDTO?, secim: SKP14Plan?, durum: SKBeslemeDurumu = .canli, hata: Bool = false) -> AnyView {
            AnyView(SKP14KurulumYuzeyi(kurulum: k, plan: o?.plan ?? p0, o: o, canli: o?.canli ?? [:], onizlemeHatali: hata,
                                       durum: durum, secim: secim, suruyor: false, mesgul: false, kararHatasi: nil,
                                       sec: { _ in }, baslat: {}))
        }
        guard let og else { return [] }
        return [("kare2", yuzey(o, secim: nil)), ("kare2-hizli", yuzey(o, secim: .paced)),
                ("kare2-offline", yuzey(nil, secim: .paced, durum: .cevrimdisi)),
                // #136 · KARAR 169: akış canlı, sembol sessiz (`.sonIslem`), önizleme sağlam → ürünün kapısı «son işlem» der.
                ("kare2-sonislem", yuzey(o, secim: .paced, durum: .sonIslem)),
                ("kare2-gostergeyok", yuzey(og, secim: .paced)),
                ("kare2-yukleniyor", yuzey(nil, secim: .paced)),
                // Rol düzeltmesi (orkestra KARAR): kilit sebebi 2 satıra sarar — P06 zamana-yayma kurulumunun ÜÇ gerçek sebebi
                // + P14 gösterge yok, ürünün `SKPiyasaBirincilTus`u ile (P06 ekranındaki aynı bileşen ve anahtarlar).
                // S-P14-2c (K7): ders kartının adım satırı — `SKDersKarti.sureMetni`'nin `adim` dalıyla aynı söz ve kartın satır
                // rolü (P11 `kartSatiri` emsali). P14 varsayılanı 30 × 1d; 1m/1h aynı aileden.
                ("kart-adim", AnyView(VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    let d = AppLocale.paraDili
                    ForEach([AppLocale.plural("sk.train.kart.adim.1d", SKSayi.sayi(30, hane: 0, dil: d), 30),
                             AppLocale.plural("sk.train.kart.adim.1h", SKSayi.sayi(1, hane: 0, dil: d), 1),
                             AppLocale.plural("sk.train.kart.adim.1m", SKSayi.sayi(60, hane: 0, dil: d), 60)], id: \.self) { satir in
                        Text(verbatim: satir).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                })),
                ("sebepler-p06-p14", AnyView(VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    ForEach([AppLocale.t("sk.train.yayma.suruyorSatir", value: "Both plans are running."),
                             AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits."),
                             AppLocale.t("sk.train.yayma.sonIslem", value: "LAST TRADE: START waits for a fresh price."),
                             AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to."),
                             AppLocale.t("sk.train.p14.gostergeYok", value: "No gauge yet: daily closes have not arrived. START is locked."),
                             // I-P14b: P14 kare 2'nin kendi sebepleri (S-P14-2d, pilot :548-549).
                             AppLocale.t("sk.train.p14.kur.aktif", value: "A campaign is live. See the next screen."),
                             AppLocale.t("sk.train.p14.kur.cevrimdisi", value: "OFFLINE: no live price, START is locked.")],
                            id: \.self) { sebep in
                        SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.yayma.baslat", value: "START BOTH PLANS"), acik: false,
                                            sebep: sebep, yukleniyor: false) {}
                    }
                })),
                // #136 · KARAR 169: Terminal pozisyon kartının iki kilit satırı, kartın kendi bileşeniyle (`SKYuzeyDurumu`).
                ("poz-sozleri", AnyView(VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.poz.sonIslem", value: "Last trade · CLOSE waits for a fresh price"))
                    SKYuzeyDurumu(metin: AppLocale.t("sk.terminal.poz.cevrimdisi",
                                                     value: "Feed offline · position frozen until prices return"))
                }))] + kare34(alimBolgesi: k.alimBolgesi) + [berabere(sab)]
    }

    /// I-P14b kare 3 (canlı sefer) + kare 4 (karne): Server'ın gerçek motorundan çıkan görünür durum ve karneler
    /// (`SKP14GenislikFiksturu.gorunur` · `.karne`), ürünün kendi yüzeyleriyle. Sayaç fikstürün anında donuk.
    static func kare34(alimBolgesi: Double) -> [(ad: String, gorunum: AnyView)] {
        func ham(_ j: String) -> SKHamJSON? { try? JSONDecoder().decode(SKHamJSON.self, from: Data(j.utf8)) }
        let g = Dictionary(uniqueKeysWithValues: SKP14GenislikFiksturu.gorunur.compactMap { v in
            SKTrainP14GorunurDurumu(ham(v.json)).map { (v.ad, $0) } })
        let kr = Dictionary(uniqueKeysWithValues: SKP14GenislikFiksturu.karne.compactMap { v in
            ham(v.json)?.nesneDegeri.map { (v.ad, $0) } })
        let sab = SKP14GenislikFiksturu.sablonlar[AppLocale.paraDili == .tr ? "tr" : "en"] ?? [:]
        func kosu(_ ad: String, simdi: (SKTrainP14GorunurDurumu) -> Double) -> AnyView? {
            guard let d = g[ad] else { return nil }
            return AnyView(SKP14KosuYuzeyi(g: d, alimBolgesi: alimBolgesi, ucretOrani: 0.001, simdiMs: simdi(d)))
        }
        func karne(_ ad: String) -> AnyView? {
            guard let k = kr[ad] else { return nil }
            return AnyView(SKP14Karnesi(karne: k, ucretOrani: 0.001, sablonlar: sab))
        }
        let liste: [(String, AnyView?)] = [
            ("kare3", kosu("gercek-dusuk-yuzdelik") { Double($0.canli?.zamanMs ?? $0.baslangicMs) }),
            ("kare3-void", kosu("gercek-void-adim") { Double($0.canli?.zamanMs ?? $0.baslangicMs) }),
            // Ara hâl: adım anı geçti, canlı fiyat yok → OFFLINE · WAITING + «Offline: the step waits…» (pilot :586/:592). X35:
            // satırın anı sunucunun `cevrimdisiSatirMs`i (bekleyen olay + 60 sn) — ölçüm o anda.
            ("kare3-offline-bekliyor", kosu("ucuz-kuru-canlisiz") { Double($0.cevrimdisiSatirMs ?? $0.planBitisMs) }),
            ("kare4", karne("gercek-dusuk-yuzdelik")),
            ("kare4-void", karne("gercek-void-adim")),
            ("kare4-berabere", karne("ucuz-kuru")),
            ("kare4-bos", AnyView(SKP14Karnesi(karne: [:], seferAcik: true))),
        ]
        // Fikstürden biri çözülmezse parça eksik kalır → `parca=` iddiası (XCUITest) kırmızı.
        return liste.compactMap { a, v in v.map { (a, $0) } }
    }

    /// Onay 233 (orkestra): ortak `ikiplan.berabere` TR «NEREDEYSE BERABERE %@» en uzun hâliyle sığıyor mu. Berabere eşiği
    /// `BERABERE × tutar` (Server karne kuralı) — en büyüğü ders sabitlerinden: BERABERE × en büyük TUTARLAR ($10.00).
    /// P06 karnesinin başlığı (`SKIkiPlanKarnesi`) ve P14'ünki (`SKP14Karnesi`) bu satırı AYNI rol ve genişlikte çizer
    /// (`.buyukDeger` + `skTekSatir`, önde plan adı yok) — tek ölçüm ikisini de kapsar.
    static func berabere(_ sab: [String: SKTrainDersSabitiDTO]) -> (ad: String, gorunum: AnyView) {
        let esik = sab["BERABERE"]?.deger.sayi
        let enBuyuk = (sab["TUTARLAR"].flatMap { d -> [Double]? in
            if case .metin(let m) = d.deger { return m.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) } }
            return nil
        } ?? []).max()
        let metin = (esik.flatMap { e in enBuyuk.map { e * $0 } }).map {
            String(format: AppLocale.t("sk.train.ikiplan.berabere", value: "NEAR TIE %@"), SKSanalDolar.metin($0, dil: AppLocale.paraDili))
        } ?? "—"
        return ("berabere-en-uzun", AnyView(VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.ikiplan.bitis", value: "AT THE FINISH"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
            }
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                Text(verbatim: metin).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
        }))
    }

    /// `p14-375|<dil>|parca=n|kesik=n|olcekli=m|yazi=k|` + parça satırları (P10 biçimi). KESİK = gereken ölçek < `asgariOlcek`.
    static func olc() -> String {
        let dil = AppLocale.paraDili
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        let liste = parcalar()
        var satirlar: [String] = []
        var kesik = liste.isEmpty ? 1 : 0, olcekli = 0, yazi = 0
        for c in SKP10GenislikOlcumu.cihazlar {
            Normalize.olcumBoyutu = c.alan
            for parca in liste {
                let w = SKP10GenislikOlcumu.genislik(.oynatici, cihaz: c.alan.width)
                SKTekSatirOlcumu.basla()
                let r = ImageRenderer(content: parca.gorunum
                    .frame(width: w)
                    .padding(normalize(12))
                    .background(Color.rdlZemin)
                    .environment(\.colorScheme, .dark))
                r.proposedSize = ProposedViewSize(width: w + 2 * normalize(12), height: nil)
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
                    try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("p14-\(dil == .tr ? "tr" : "en")-\(c.ad)-\(parca.ad).png"))
                }
            }
            Normalize.olcumBoyutu = nil
        }
        return ["p14-375", dil == .tr ? "tr" : "en", "parca=\(liste.count)", "kesik=\(kesik)", "olcekli=\(olcekli)", "yazi=\(yazi)", ""]
            .joined(separator: "|") + "\n" + satirlar.joined(separator: "\n")
    }
}
#endif
