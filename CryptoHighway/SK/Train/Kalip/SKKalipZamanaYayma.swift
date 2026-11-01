//
//  SKKalipZamanaYayma.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` (P06)
//
//  P06-PLAN §3 I-P06a (Dalga 1) · pilot `P06-Y012-zamana-yayma.html` kare 2 (plan kurulumu).
//  Segmentler yalnız sunucunun ders sabitlerinden (`SEMBOLLER` · `TUTARLAR` · `PARCALAR` · `ARALIKLAR`;
//  varsayılan `CFG_*`); liste koda gömülmez. Seçim (`secim`) zorunlu: seçilmeden START kilitli. Besleme
//  canlı değilse START kilitli + sebep satırı (KARAR 97). Özet satırlarının değerleri ve coin altındaki canlı
//  fiyat sunucunun önizleme ucundan (`GET /sefer/:id/onizleme`, S-P06; KARAR 61 · `sk_train_guard` T1 — istemci
//  tutar/ücret/takvim hesaplamaz, yalnız biçimler); önizleme yoksa ya da seçimle eşleşmiyorsa «—». Önizleme
//  `canli[sembol] == nil` derse OFFLINE (START kilitli). START → `POST /sefer/:id/tur` gövdesi `ZamanaYaymaKarariSemasi` (sembol · tutar ·
//  parca · aralik · secim). Kare 3 (canlı sefer) `gorunurDurum`a bağlanınca Dalga 2'de.
//

import SwiftUI

struct SKKalipZamanaYayma: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .zamanaYayma
    let baglam: SKKalipBaglami

    @State private var sembol: String?
    @State private var tutar: Int?
    @State private var parca: Int?
    @State private var aralik: String?
    @State private var secim: SKIkiPlan?
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    @State private var onizleme: SKTrainZamanaYaymaOnizlemeDTO?

    /// Önizleme ritmi: seçim değişince hemen, sonra 15 sn'de bir (Server önizleme sınırının altında).
    static let onizlemeAraligi: TimeInterval = 15

    private struct OnizlemeAnahtari: Equatable {
        let sefer: String
        let plan: SKTrainZamanaYaymaOnizlemeDTO.Plan
        let etkin: Bool
    }

    var body: some View {
        if let k = SKYaymaKurulumu(baglam.ders.sabitler) {
            kurulum(k)
        } else {
            SKKalipIskeleti()
        }
    }

    // MARK: - Kare 2 · plan kurulumu

    private var suruyor: Bool {
        guard let t = baglam.tur else { return false }
        return t.durum == .acik || t.durum == .bekliyor
    }

    @ViewBuilder
    private func kurulum(_ k: SKYaymaKurulumu) -> some View {
        let s = sembol ?? k.varsayilanSembol
        let dil = AppLocale.paraDili
        SKTerminalBeslemeOkuyucu(sembol: s) { durum, _, _ in
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                HStack {
                    Text(verbatim: AppLocale.t("sk.train.yayma.kur", value: "SET UP YOUR CAMPAIGN"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    SKRozet(metin: suruyor ? AppLocale.t("sk.train.yayma.suruyor", value: "RUNNING")
                                           : "\(parca ?? k.varsayilanParca) × \(SKTrainZaman.aralik(aralik ?? k.varsayilanAralik))",
                            renk: suruyor ? .rdlVeri : .rdlSoluk)
                }
                alan(AppLocale.t("sk.train.yayma.coin", value: "COIN")) {
                    SKSegmentSecici(ogeler: k.semboller.map { y in
                        .init(deger: y, ad: SKTerminalBeslemeSaati.temizle(y),
                              alt: durum == .canli ? canliFiyat(y, dil: dil) : "—")
                    }, secili: s, acik: !suruyor) { sembol = $0 }
                }
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(verbatim: AppLocale.t("sk.train.yayma.mum24", value: "LAST 24H · 1H CANDLES"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: SKTrainGrafikSunum.aralik(k.kurulumAraligi),
                                   mumSayisi: k.kurulumMumSayisi)
                }
                alan(AppLocale.t("sk.train.yayma.tutar", value: "AMOUNT · VIRTUAL $")) {
                    SKSegmentSecici(ogeler: k.tutarlar.map { .init(deger: $0, ad: SKSanalDolar.metin(Double($0), dil: dil)) },
                                    secili: tutar ?? k.varsayilanTutar, acik: !suruyor) { tutar = $0 }
                }
                HStack(alignment: .top, spacing: normalizeWidth(12)) {
                    alan(AppLocale.t("sk.train.yayma.parca", value: "SLICES")) {
                        SKSegmentSecici(ogeler: k.parcalar.map { .init(deger: $0, ad: "\($0)") },
                                        secili: parca ?? k.varsayilanParca, acik: !suruyor) { parca = $0 }
                    }
                    alan(AppLocale.t("sk.train.yayma.aralik", value: "EVERY")) {
                        SKSegmentSecici(ogeler: k.araliklar.map { .init(deger: $0, ad: SKTrainZaman.aralik($0)) },
                                        secili: aralik ?? k.varsayilanAralik, acik: !suruyor) { aralik = $0 }
                    }
                }
                ozet(k, dil: dil)
                alan(AppLocale.t("sk.train.yayma.secim", value: "YOUR PICK · BOTH STILL GO ON")) {
                    SKSegmentSecici(ogeler: SKIkiPlan.allCases.map { .init(deger: $0, ad: $0.ad) },
                                    secili: secim, acik: !suruyor) { secim = $0 }
                }
                SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.yayma.baslat", value: "START BOTH PLANS"),
                                    acik: kilitSebebi(durum) == nil && !mesgul,
                                    sebep: kilitSebebi(durum),
                                    yukleniyor: mesgul) {
                    Task { await baslat(k) }
                }
                if kilitSebebi(durum) == nil {
                    SKYuzeyDurumu(metin: kararHatasi?.metin
                                  ?? AppLocale.t("sk.train.yayma.bilinmez", value: "Where the price goes next is unknown. Both start now."),
                                  renk: kararHatasi == nil ? .rdlSoluk : .rdlZarar)
                }
            }
            .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, plan: secilenPlan(k), etkin: baglam.sefer.durum == .acik && !suruyor)) {
                await onizlemeDongusu(k)
            }
        }
    }

    /// Pilot `kur-ozet`: etiketler burada, değerler sunucunun önizlemesinden (S-P06) — istemci yalnız biçimler.
    /// Önizleme yoksa ya da şimdiki seçimle eşleşmiyorsa «—» (bayat satır yok).
    private func ozet(_ k: SKYaymaKurulumu, dil: SKParaDili) -> some View {
        let o = onizleme.flatMap { $0.plan == secilenPlan(k) ? $0 : nil }
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: SKIkiPlan.now.ad, deger: o.map {
                String(format: AppLocale.t("sk.train.yayma.ozet.simdi", value: "%@ at START"), SKSanalDolar.metin($0.hepsiSimdiUsd, dil: dil))
            } ?? "—")
            SKKotasyonSatiri(etiket: SKIkiPlan.spread.ad, deger: o.map {
                [String($0.plan.parca), SKSanalDolar.metin($0.parcaUsd, dil: dil)].joined(separator: " × ")
            } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.ucret", value: "FEE · EACH PLAN"), deger: o.map {
                $0.ucret.now == $0.ucret.spread ? SKSanalDolar.metin($0.ucret.now, dil: dil)
                    : [SKSanalDolar.metin($0.ucret.now, dil: dil), SKSanalDolar.metin($0.ucret.spread, dil: dil)].joined(separator: " · ")
            } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.takvim", value: "SCHEDULE"), deger: o.map {
                String(format: AppLocale.t("sk.train.yayma.ozet.takvim", value: "now, then every %@"), SKTrainZaman.aralik($0.plan.aralik))
            } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.biter", value: "CAMPAIGN ENDS"), deger: o.map {
                "≈ " + Self.an($0.bitisMs, dil: dil)
            } ?? "—")
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    /// Kilit sırası pilotla aynı: süren sefer → besleme → seçim. `nil` = açık.
    private func kilitSebebi(_ durum: SKBeslemeDurumu) -> String? {
        if suruyor { return AppLocale.t("sk.train.yayma.suruyorSatir", value: "Both plans are running.") }
        if durum != .canli || onizlemeCevrimdisi { return AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits.") }
        if secim == nil { return AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to.") }
        return nil
    }

    private func alan<Icerik: View>(_ etiket: String, @ViewBuilder _ icerik: () -> Icerik) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            icerik()
        }
    }

    private func secilenPlan(_ k: SKYaymaKurulumu) -> SKTrainZamanaYaymaOnizlemeDTO.Plan {
        .init(sembol: sembol ?? k.varsayilanSembol, tutar: tutar ?? k.varsayilanTutar,
              parca: parca ?? k.varsayilanParca, aralik: aralik ?? k.varsayilanAralik)
    }

    /// Önizleme seçili sembolün canlı fiyatını `nil` diyorsa (bayat / yok) OFFLINE.
    private var onizlemeCevrimdisi: Bool {
        guard let o = onizleme else { return false }
        return (o.canli[o.plan.sembol] ?? nil) == nil
    }

    /// Coin alt satırı: sunucunun önizlemedeki canlı fiyatı; yoksa «—».
    private func canliFiyat(_ sembol: String, dil: SKParaDili) -> String {
        guard let c = onizleme?.canli[sembol] ?? nil else { return "—" }
        return SKSanalDolar.fiyat(c.fiyat, dil: dil)
    }

    /// Sunucunun bitiş anı (ms) → cihaz saatiyle gün + saat; yalnız gösterim.
    private static func an(_ ms: Int, dil: SKParaDili) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        f.setLocalizedDateFormatFromTemplate("dMMMHHmm")
        return f.string(from: Date(timeIntervalSince1970: TimeInterval(ms) / 1_000))
    }

    /// Seçim değişince hemen, sonra `onizlemeAraligi`nda bir; hata sürdükçe `IstekGeriCekilme` ile seyrelir
    /// (429 tek tik bekler); kalıcı hata (sefer kapalı · modül kapalı · hesap yok · önizleme yok) → biter.
    private func onizlemeDongusu(_ k: SKYaymaKurulumu) async {
        guard baglam.sefer.durum == .acik, !suruyor, SKTrainServisi.istenebilir else { return }
        var deneme = 0
        while !Task.isCancelled {
            let p = secilenPlan(k)
            do {
                let o = try await SKTrainServisi.ortak.zamanaYaymaOnizleme(seferId: baglam.sefer.id, sembol: p.sembol,
                                                                          tutar: p.tutar, parca: p.parca, aralik: p.aralik)
                if Task.isCancelled { return }
                onizleme = o
                deneme = 0
            } catch {
                if Task.isCancelled { return }
                onizleme = nil
                switch SKTrainHatasi.sinifla(error) {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                case .sinirli: deneme = 0
                default: deneme += 1
                }
            }
            let bekle = deneme == 0 ? Self.onizlemeAraligi : max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    private func baslat(_ k: SKYaymaKurulumu) async {
        guard !mesgul, let secim else { return }
        mesgul = true
        let karar: [String: SKHamJSON] = [
            "sembol": .metin(sembol ?? k.varsayilanSembol),
            "tutar": .sayi(Double(tutar ?? k.varsayilanTutar)),
            "parca": .sayi(Double(parca ?? k.varsayilanParca)),
            "aralik": .metin(aralik ?? k.varsayilanAralik),
            "secim": .metin(secim.rawValue),
        ]
        kararHatasi = await baglam.turAc(karar)
        mesgul = false
    }
}

/// Ders sabitlerinden kurulum seçenekleri (saf; okuma, hesap değil). Biri okunamazsa `nil` — uydurma yok.
struct SKYaymaKurulumu: Equatable {
    let semboller: [String]
    let tutarlar: [Int]
    let parcalar: [Int]
    let araliklar: [String]
    let varsayilanSembol: String
    let varsayilanTutar: Int
    let varsayilanParca: Int
    let varsayilanAralik: String
    let kurulumAraligi: String
    let kurulumMumSayisi: Int

    init?(_ sabitler: [String: SKTrainDersSabitiDTO]) {
        func metin(_ a: String) -> String? {
            if case .metin(let s) = sabitler[a]?.deger ?? .yok { return s }
            return nil
        }
        func liste(_ a: String) -> [String]? {
            metin(a).map { $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }.flatMap { $0.isEmpty ? nil : $0 }
        }
        func tam(_ a: String) -> Int? { sabitler[a]?.deger.sayi.flatMap { Int(exactly: $0) } }
        guard let s = liste("SEMBOLLER"), let t = liste("TUTARLAR"), let p = liste("PARCALAR"), let a = liste("ARALIKLAR"),
              let vs = metin("CFG_SYM"), let vt = tam("CFG_AMOUNT"), let vp = tam("CFG_N"), let va = metin("CFG_IV"),
              let ki = metin("KUR_MUM_IV"), let kn = tam("KUR_MUM_N") else { return nil }
        let ti = t.compactMap { Int($0) }, pi = p.compactMap { Int($0) }
        guard ti.count == t.count, pi.count == p.count else { return nil }
        semboller = s; tutarlar = ti; parcalar = pi; araliklar = a
        varsayilanSembol = vs; varsayilanTutar = vt; varsayilanParca = vp; varsayilanAralik = va
        kurulumAraligi = ki; kurulumMumSayisi = kn
    }
}
