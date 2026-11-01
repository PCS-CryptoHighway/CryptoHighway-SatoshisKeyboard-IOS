//
//  SKKalipZamanaYayma.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` (P06)
//
//  P06-PLAN §3 I-P06a (Dalga 1) · pilot `P06-Y012-zamana-yayma.html` kare 2 (plan kurulumu).
//  Segmentler yalnız sunucunun ders sabitlerinden (`SEMBOLLER` · `TUTARLAR` · `PARCALAR` · `ARALIKLAR`;
//  varsayılan `CFG_*`); liste koda gömülmez. Seçim (`secim`) zorunlu: seçilmeden START kilitli. Besleme
//  canlı değilse START kilitli + sebep satırı (KARAR 97). Özet satırlarının değerleri sunucunun önizleme
//  ucundan gelir (S-P06; KARAR 61 · `sk_train_guard` T1 — istemci tutar/ücret/takvim hesaplamaz); uç
//  inene dek «—». START → `POST /sefer/:id/tur` gövdesi `ZamanaYaymaKarariSemasi` (sembol · tutar ·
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
    @ObservedObject private var fiyatlar = PriceStore.shared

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
                              alt: durum == .canli ? fiyat(y, dil: dil) : "—")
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
                ozet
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
        }
    }

    /// Pilot `kur-ozet`: etiketler burada, değerler sunucunun önizlemesinden (S-P06). Uç inene dek «—».
    private var ozet: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: SKIkiPlan.now.ad, deger: "—")
            SKKotasyonSatiri(etiket: SKIkiPlan.spread.ad, deger: "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.ucret", value: "FEE · EACH PLAN"), deger: "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.takvim", value: "SCHEDULE"), deger: "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.biter", value: "CAMPAIGN ENDS"), deger: "—")
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    /// Kilit sırası pilotla aynı: süren sefer → besleme → seçim. `nil` = açık.
    private func kilitSebebi(_ durum: SKBeslemeDurumu) -> String? {
        if suruyor { return AppLocale.t("sk.train.yayma.suruyorSatir", value: "Both plans are running.") }
        if durum != .canli { return AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits.") }
        if secim == nil { return AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to.") }
        return nil
    }

    private func alan<Icerik: View>(_ etiket: String, @ViewBuilder _ icerik: () -> Icerik) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            icerik()
        }
    }

    private func fiyat(_ sembol: String, dil: SKParaDili) -> String {
        let t = SKTerminalBeslemeSaati.temizle(sembol)
        guard let f = (fiyatlar.tickers[t] ?? fiyatlar.tickers[t + "USDT"])?.price else { return "—" }
        return SKSanalDolar.fiyat(f, dil: dil)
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
