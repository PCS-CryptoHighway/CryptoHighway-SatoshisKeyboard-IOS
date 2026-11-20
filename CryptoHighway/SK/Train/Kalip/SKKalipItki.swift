//
//  SKKalipItki.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `itki` (P16 «Impulse: four paths») — I-P16a
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/itki.ts` (S-P16-2): çağrıyı OYUNCU AÇAMAZ — sunucu işi BTC/ETH/SOL 15m kapanışında itki mumunu
//  ölçer (aralık ≥ RANGE_K birim · hacim > ortalama · gövde ≥ %70) ve tek karar bekleyen çağrıyı açar. Oyuncunun
//  tek kararı son karar anına kadar (`gorunurDurum.sonKararMs` = canlı örnek anı + CALL_S) `POST /tur/:id/karar
//  {karar: {yol}}`: DOĞRUDAN · GERİ TEST · DİNLENME · BAŞARISIZ. Seçimsiz dolan çağrı `YOK` (puanlanır, turda
//  sayılmaz). Sonraki en çok 12 kapanmış mum yolu yazar (`sonuc.yol` · `isabet` · `j`); 12'de karar yoksa KARARSIZ.
//
//  ═══ GÖRSEL (pilot P16-T106 kare 2–3 · plan §2) ═══════════════════════════
//  Sembol sekmeleri · üçlü (ARALIK BİRİMİ · FİYAT · ORT. HACİM) · grafik (15m mum + hacim; itki mumu amber ▲/▼,
//  itki aralığı tepe/dip veri kesik). Kip (`SKP16Sunum.kip`): ÇEVRİMDIŞI · ısınma · bu mum (üç ölçü + SON İTKİLER) ·
//  çağrı kartı (amber kenar, geri sayım, dört yol alt alta). Karar bekleyen yokken puanlanan ya da son biten kart
//  donmuş çağrı kartı olarak kalır (pilot kare 3 «son gerçek çağrı»); hiç yoksa «henüz itki çağrısı yok».
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · T1) ════════════════════════════════════
//  İtki ölçüsü, yol, isabet, mum sayısı, kayıt beklemesi sunucunun (`p16Izleme` · `gorunurDurum` · `sonuc`).
//  Geri sayım `sonKararMs`ten (0:00'da kalır). #433 (#432 karar A, rol kuralı): sayaç ≤ 0 olunca yol tuşları kalkar,
//  yerlerinde «Karar penceresi kapandı.» (`SKTrainHatasi.pencereKapali`) — P03 ile TEK KAPI `SKKalipCagri.pencereKapandi`
//  (sunucunun 409 kuralı `şimdi ≥ sonKararMs`, saat `SKTrainZaman`). Sunucunun 409 `WINDOW_CLOSED`ı da aynı satırı açar.
//
//  ═══ İSTEK YOK ════════════════════════════════════════════════════════════
//  Görünüm sunucuya kendisi sormaz; tek eylemi `baglam.kararVer`. Yeni çağrıyı oynatıcının sefer ritmi getirir
//  (`sunucuAcar` → 15 sn).
//
//  ═══ SES (P16-PLAN §4 S8 · 535-a) ═════════════════════════════════════════
//  Dört yol karar tuşudur: basış `action`·`.light` oynatıcıda; kabul edilen seçim tahmin kilidi (P04 rolü)
//  `tradeOpen`·`.medium` bir kez (`SKDersOynatici.kararVer`). Bileşenin basış haptiği kapalı (tek profil).
//

import SwiftUI

struct SKKalipItki: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .itki
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// Sunucunun 409 `WINDOW_CLOSED` dediği tur (yerel saat değil).
    @State private var kapananTur: String?
    /// #433: sayacı ≤ 0'a inen tur (`SKKalipCagri.pencereninKapanmasiniBekle` yazar; gövde o anda yeniden kurulur).
    @State private var sayaciBitenTur: String?
    /// Oyuncunun seçtiği sembol sekmesi; `nil` = çağrının sembolü, yoksa ilk sembol.
    @State private var secili: String?

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            baslikSatiri
            if baglam.sefer.durum == .acik {
                SKP16SembolSekmeleri(semboller: semboller, kartlar: kartlar, olculer: olculer, m: m,
                                     gosterilen: grafikSembolu) { secili = $0 }
                SKP16Uclusu(satir: izlemeSatiri(grafikSembolu))
            }
            if let s = grafikSembolu {
                SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler), cizgiler: cizgiler(s),
                               hacim: true, ortalamaHacim: izlemeSatiri(s)?.ortHacim, isaretler: isaretler(s))
            }
            if baglam.sefer.durum == .acik {
                kipKarti
            }
            if let t = donmus {
                SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet(t)) {
                    cagriGovdesi(t, canli: false)
                }
            } else if kararBekleyen == nil, baglam.sefer.durum == .acik {
                SKYuzeyDurumu(metin: AppLocale.t("sk.train.p16.cagriYok",
                                                 value: "No impulse call yet. When a candle closes with all three, the call opens here."),
                              renk: .rdlSoluk)
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            mesgul = false
            kararHatasi = nil
            kapananTur = nil
            sayaciBitenTur = nil
            secili = nil
        }
    }

    // MARK: - Tur

    private var itkiTurlari: [SKTrainTurDTO] {
        baglam.sefer.turlar.filter { $0.kalip == .itki }
    }

    private func gorunur(_ t: SKTrainTurDTO) -> SKTrainItkiGorunurDurumu? {
        SKTrainItkiGorunurDurumu(t.gorunurDurum.map(SKHamJSON.nesne))
    }

    private func sonuc(_ t: SKTrainTurDTO) -> SKTrainItkiSonucu? {
        SKTrainItkiSonucu(t.sonuc.map(SKHamJSON.nesne))
    }

    /// Seferin bitmemiş kartları.
    private var surenler: [SKTrainTurDTO] {
        itkiTurlari.filter { !$0.durum.bittiMi }
    }

    /// Karar penceresi açık çağrı (sunucunun kapısı aynı anda en çok bir tane açar): seçim yok.
    private var kararBekleyen: SKTrainTurDTO? {
        surenler.last { t in gorunur(t).map { $0.yol == nil } ?? false }
    }

    /// Donmuş kart (pilot kare 3): seçimi yazılmış süren kart; yoksa en son biten kart.
    private var donmus: SKTrainTurDTO? {
        if let p = surenler.last(where: { $0.id != kararBekleyen?.id && gorunur($0)?.yol != nil }) { return p }
        return itkiTurlari.filter { $0.durum.bittiMi }.max { $0.sira < $1.sira }
    }

    private var kartlar: [SKP16Sunum.Kart] {
        surenler.compactMap { t in
            gorunur(t).map { g in
                SKP16Sunum.Kart(sembol: SKTerminalBeslemeSaati.temizle(g.sym), yon: g.yon,
                                secim: g.yol.map(\.rawValue), mumSayisi: g.mumSayisi, kayitBekleniyor: g.kayitBekleniyor)
            }
        }
    }

    // MARK: - Nöbet (p16Izleme)

    private var izleme: [SKTrainP16IzlemeSatiri]? { baglam.sefer.p16Izleme }

    private func izlemeSatiri(_ sembol: String?) -> SKTrainP16IzlemeSatiri? {
        guard let sembol else { return nil }
        return izleme?.first { SKTerminalBeslemeSaati.temizle($0.sembol) == sembol }
    }

    private var olculer: [String: SKP16Sunum.Olcu] {
        var d: [String: SKP16Sunum.Olcu] = [:]
        for s in izleme ?? [] {
            if let o = SKP16Sunum.olcu(s.buMum) { d[SKTerminalBeslemeSaati.temizle(s.sembol)] = o }
        }
        return d
    }

    private var sonItkiler: [SKP16Sunum.Itki] {
        SKP16Sunum.sonItkiler((izleme ?? []).map { $0.sonItkiler.map(SKP16Sunum.itki) })
    }

    /// Ders sabiti `SYMS`, grafik biçiminde.
    private var semboller: [String] {
        guard case .metin(let s) = baglam.ders.sabitler["SYMS"]?.deger ?? .yok else { return [] }
        return s.split(separator: ",").map { SKTerminalBeslemeSaati.temizle(String($0)) }
    }

    /// Ders sabiti `M` (puan mumu, pilot 12); yoksa 0 («n/0» yerine sayaç yine sunucunun sayısını gösterir).
    private var m: Int {
        baglam.ders.sabitler["M"]?.deger.sayi.map { Int($0) } ?? 0
    }

    private var grafikSembolu: String? {
        if let t = kararBekleyen, let g = gorunur(t) { return SKTerminalBeslemeSaati.temizle(g.sym) }
        return secili ?? semboller.first
    }

    private var kip: SKP16Sunum.Kip {
        SKP16Sunum.kip(okumaDustu: baglam.okumaHatasi != nil, izlemeVar: izleme != nil,
                       seciliSatirVar: izlemeSatiri(grafikSembolu) != nil, cagriVar: kararBekleyen != nil)
    }

    // MARK: - Başlık

    private var baslikSatiri: some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(AppLocale.t("sk.train.p16.nobet", value: "IMPULSE WATCH"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            Text(verbatim: (grafikSembolu.map(SKP16Sunum.kisa) ?? "") + AppLocale.t("sk.train.p16.piyasa", value: "USDT · 15M"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    // MARK: - Kip kartı

    @ViewBuilder
    private var kipKarti: some View {
        switch kip {
        case .cevrimdisi:
            // Okuma düştüyse sebebin tek satırı şerittedir (535-a rol 5); kart yalnız dersin ÇEVRİMDIŞI sözünü taşır.
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id),
                         rozet: SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlVurgu)) {
                Text(AppLocale.t("sk.train.p16.cevrimdisi",
                                 value: "No live candles, so no impulse calls. The watch resumes when data returns; a scored card waits for the exchange record."))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .isinma:
            SKYuzeyKarti(baslik: AppLocale.t("sk.train.p16.yukleniyor", value: "Loading the last 400 candles"),
                         bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id)) {
                Text(AppLocale.t("sk.train.p16.aralikNotu", value: "The range unit and the volume average come only from closed live candles."))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .bekleme:
            SKYuzeyKarti(baslik: AppLocale.t("sk.train.p16.buMum", value: "This candle"),
                         bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id)) {
                SKP16BuMumGovdesi(olcu: SKP16Sunum.olcu(izlemeSatiri(grafikSembolu)?.buMum), sabitler: baglam.ders.sabitler,
                                  sonItkiler: sonItkiler, m: m)
            }
        case .cagri:
            if let t = kararBekleyen {
                // Pilot `.cagri` amber kenar (P03 çağrı kartıyla aynı rol).
                SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet(t), vurgu: .rdlAmber) {
                    cagriGovdesi(t, canli: true)
                }
            }
        }
    }

    // MARK: - Çağrı kartı (pilot `tpl-cagri` :329-351 · `fillCall` :665-687)

    private func cagriGovdesi(_ t: SKTrainTurDTO, canli: Bool) -> some View {
        let g = gorunur(t)
        let bitis = g.map { Date(timeIntervalSince1970: Double($0.sonKararMs) / 1000) }
        // #432 karar A tuş kapısı (409 ∨ sayaç bitti ∨ tek kapı); #437: seçim yönergesi de bu kapıyla gizlenir.
        let pencereKapali = canli && (kapananTur == t.id || sayaciBitenTur == t.id
                                      || SKKalipCagri.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date())))
        // X347b (denetim tur 9 delta 7): sayaç ve süre çubuğu KENDİ geri sayım takviminde (yaprak). Eskiden bütün kart
        // `CountdownSchedule(deadline: canli ? bitis : nil)` kapanışındaydı: donmuş kartta (sayaç yok) bitişsiz takvim =
        // koşulsuz 1 Hz, canlıda tuşlar + ölçüler + metinler her tikte yeniden kuruluyordu. Donmuş kartta takvim yok.
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: AppLocale.t("sk.train.p16.itki", g.map { SKP16Sunum.ok($0.yon) + " " + SKP16Sunum.kisa(SKTerminalBeslemeSaati.temizle($0.sym)) } ?? "—"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                if canli {
                    SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                        let simdi = SKTrainZaman.simdi(an.date)
                        let kalan = bitis?.timeIntervalSince(simdi)
                        // `sonKararMs` yoksa «—»; varsa 0:00'da durur (535-a geri sayım rolü).
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: simdi))
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))
                            .skTekSatir()
                            .accessibilityLabel(SKM3Bicim.kalanSesli(bitis, simdi: simdi))   // X347: VoiceOver kısaltmasız süre
                    }
                }
            }
            if let g {
                // Pilot `c-satir` (:332 · :668-669): itki mumunun saati, kapanışı ve aralığı — sunucunun `tur.karar`ı.
                Text(verbatim: SKP16Sunum.cagriSatiri(itkiMumMs: g.itkiMumMs, yon: g.yon,
                                                      kapanis: fiyat(t, "kapanis"), alt: fiyat(t, "alt"), ust: fiyat(t, "ust")))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlMetin)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if canli {
                SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                    let kalan = bitis?.timeIntervalSince(SKTrainZaman.simdi(an.date))
                    SKOlcekCubugu(oran: SKP16Sunum.sayacOrani(kalanSn: kalan, cagriSn: baglam.ders.sabitler["CALL_S"]?.deger.sayi),
                                  rol: .amber, boyut: .ince)
                }
            }
            if let g {
                olcuBlogu(g, kap: SKP16Sunum.kapSozu(kapDurum(t), m: m))
            }
            if pencereKapali {
                SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk)
            } else {
                if canli { hataSatiri }
                yolTuslari(t, canli: canli)
            }
            let a = altDurum(t)
            // #437 (KARAR 10 · karar A eşi): pencere kapalıyken «Birini seç…» denmez; öteki alt sözleri (sonuç) kalır.
            if !(pencereKapali && a == .talimat) {
                Text(verbatim: SKP16Sunum.altSozu(a, m: m))
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(SKP16Sunum.renk(SKP16Sunum.altRolu(a)))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        // #433: sayaç 0'a indiği an gövde yeniden kurulur (donmuş kartta bekleyici yok).
        .task(id: "\(t.id)|\(canli)|\(bitis?.timeIntervalSince1970 ?? -1)") {
            if canli, await SKKalipCagri.pencereninKapanmasiniBekle(bitis) { sayaciBitenTur = t.id }
        }
    }

    /// «IMPULSE · 3 OF 3» + UP/DOWN rozeti · üç ölçü (sunucunun `ol`u, ✓'siz).
    private func olcuBlogu(_ g: SKTrainItkiGorunurDurumu, kap: String) -> some View {
        let dil = AppLocale.paraDili
        let o = SKP16Sunum.cagriOlculeri(SKP16Sunum.Olcu(aralikBirim: g.ol.aralikBirim, hacimKati: g.ol.hacimKati,
                                                          govdeYuzdesi: g.ol.govdeYuzdesi), dil: dil)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p16.cagri.olcu", value: "IMPULSE · 3 OF 3"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                // Yön veri/zarar (yukarı/aşağı, plan §2.1 rol notu) — P03 yön rozetiyle aynı rol.
                let yukari = g.yon > 0
                SKRozet(metin: yukari ? AppLocale.t("sk.train.p16.yukari", value: "UP") : AppLocale.t("sk.train.p16.asagi", value: "DOWN"),
                        renk: yukari ? .rdlVeri : .rdlZarar, bicim: .dolgu)
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.olcu.aralik", value: "RANGE · UNITS"), deger: o.aralik)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.olcu.hacim", value: "VOLUME VS AVG"), deger: o.hacim)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.olcu.govde", value: "BODY"), deger: o.govde)
            // Pilot `c-kap` (:341, «satir soluk tek»): puansız hâl kilitten önce · okunan mum · karar mumu.
            Text(verbatim: kap)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
        }
    }

    /// Dört yol, alt alta tam genişlik (535-a T · pilot `.tuslar` column), varsayılansız. Kilitten sonra tuşlar kapalı:
    /// seçilen vurgu · işleyen yol veri (yalnız sunucu yolu yazınca) · öteki soluk.
    private func yolTuslari(_ t: SKTrainTurDTO, canli: Bool) -> some View {
        let secim = gorunur(t)?.yol.map(\.rawValue)
        let yol = sonuc(t)?.yol.rawValue
        let acik = canli && !mesgul && secim == nil
        return VStack(spacing: normalizeHeight(8)) {
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p16.yol.DOGRUDAN", value: "STRAIGHT ON"),
                          renk: tusRengi("DOGRUDAN", secim, yol), bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                          acik: acik, basisHaptigi: false) {
                Task { await karar(t, .DOGRUDAN) }
            }
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p16.yol.GERI_TEST", value: "RETEST, THEN GO"),
                          renk: tusRengi("GERI_TEST", secim, yol), bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                          acik: acik, basisHaptigi: false) {
                Task { await karar(t, .GERI_TEST) }
            }
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p16.yol.DINLENME", value: "REST, THEN GO"),
                          renk: tusRengi("DINLENME", secim, yol), bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                          acik: acik, basisHaptigi: false) {
                Task { await karar(t, .DINLENME) }
            }
            SKAksiyonTusu(etiket: AppLocale.t("sk.train.p16.yol.BASARISIZ", value: "IT FAILS"),
                          renk: tusRengi("BASARISIZ", secim, yol), bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                          acik: acik, basisHaptigi: false) {
                Task { await karar(t, .BASARISIZ) }
            }
        }
    }

    private func tusRengi(_ y: String, _ secim: String?, _ yol: String?) -> Color {
        switch SKP16Sunum.tusRolu(yol: y, secim: secim, sonucYol: yol) {
        case .secilebilir, .secildi: return .rdlVurgu
        case .dogru, .secildiVeDogru: return .rdlVeri
        case .soluk: return .rdlSoluk
        }
    }

    private func altDurum(_ t: SKTrainTurDTO) -> SKP16Sunum.Alt {
        let g = gorunur(t)
        let s = sonuc(t)
        let voidSebep: String? = {
            if case .metin(let v) = t.sonuc?["void"] ?? .yok { return v }
            return nil
        }()
        return SKP16Sunum.alt(secim: g?.yol.map(\.rawValue) ?? s?.secim.rawValue, voidMu: t.durum == .void, voidSebep: voidSebep,
                              sonucYol: s?.yol.rawValue, isabet: s?.isabet, mumSayisi: g?.mumSayisi ?? 0,
                              kayitBekleniyor: g?.kayitBekleniyor ?? false)
    }

    private func kapDurum(_ t: SKTrainTurDTO) -> SKP16Sunum.Kap {
        let g = gorunur(t)
        let s = sonuc(t)
        let voidSebep: String? = {
            if case .metin(let v) = t.sonuc?["void"] ?? .yok { return v }
            return nil
        }()
        return SKP16Sunum.kap(secim: g?.yol.map(\.rawValue) ?? s?.secim.rawValue, voidMu: t.durum == .void, voidSebep: voidSebep,
                              sonucYol: s?.yol.rawValue, j: s?.j, mumSayisi: g?.mumSayisi ?? 0,
                              kayitBekleniyor: g?.kayitBekleniyor ?? false, m: m)
    }

    /// Sunucunun itki fiyatı — `tur.karar` (açılışta yazılır), yoksa `sonuc` (aynı değerler).
    private func fiyat(_ t: SKTrainTurDTO, _ alan: String) -> Double? {
        t.karar[alan]?.sayi ?? t.sonuc?[alan]?.sayi
    }

    private func karar(_ t: SKTrainTurDTO, _ yol: SKTrainItkiYolu) async {
        guard !mesgul, let govde = SKTrainItkiIstek.karar(yol) else { return }
        mesgul = true
        kararHatasi = await baglam.kararVer(t.id, govde)
        // 409 WINDOW_CLOSED: sunucunun sözü — o turda tuşların yerine tek satır (oynatıcı tazeledi).
        if kararHatasi == .pencereKapali { kapananTur = t.id }
        mesgul = false
    }

    @ViewBuilder
    private var hataSatiri: some View {
        // 409 WINDOW_CLOSED tuşların yerinde söylenir (çift satır yok).
        if let h = kararHatasi, h != .pencereKapali {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    // MARK: - Grafik

    /// Grafiğin itki kartı: karar bekleyen, yoksa donmuş kart (aynı sembolde).
    private func grafikKarti(_ sembol: String) -> SKTrainItkiGorunurDurumu? {
        [kararBekleyen, donmus].compactMap { $0 }.compactMap(gorunur).first { SKTerminalBeslemeSaati.temizle($0.sym) == sembol }
    }

    /// İtki aralığı tepe/dip — sunucunun `karar.ust`/`alt`ı, veri kesik (P03 aralık rolüyle aynı); başlıksız.
    private func cizgiler(_ sembol: String) -> [SKFiyatCizgisi] {
        guard let g = grafikKarti(sembol),
              let t = [kararBekleyen, donmus].compactMap({ $0 }).first(where: { gorunur($0)?.itkiMumMs == g.itkiMumMs }) else { return [] }
        var c: [SKFiyatCizgisi] = []
        if let ust = t.karar["ust"]?.sayi {
            c.append(SKFiyatCizgisi(id: "train.p16.ust", fiyat: ust, renkHex: SKTemaHex.veri, stil: .kesik, baslik: ""))
        }
        if let alt = t.karar["alt"]?.sayi {
            c.append(SKFiyatCizgisi(id: "train.p16.alt", fiyat: alt, renkHex: SKTemaHex.veri, stil: .kesik, baslik: ""))
        }
        return c
    }

    /// İtki mumu ▲/▼ amber — sunucunun `itkiMumMs`i + yönü.
    private func isaretler(_ sembol: String) -> [SKTrainIsareti] {
        guard let g = grafikKarti(sembol) else { return [] }
        return [SKTrainIsareti(id: "train.p16.itki." + sembol, zamanSn: Double(g.itkiMumMs) / 1000, yukari: g.yon > 0, renk: .rdlAmber)]
    }

    // MARK: - Rozet

    /// Kart rozeti (P03 ile aynı rol): karar bekleniyor amber ● · seçimi yazılmış (puanlanıyor) soluk WAITING ·
    /// biten kartın rozeti yok (alt satır sonucu söyler).
    private func rozet(_ t: SKTrainTurDTO) -> SKRozet? {
        guard baglam.sefer.durum == .acik, !t.durum.bittiMi else { return nil }
        // #435 rol kuralı (P03 ile aynı): kapalı pencerede rozet karar beklemez — tuş kapısıyla AYNI karar (409 ∨ sayaç bitti
        // ∨ tek kapı `SKKalipCagri.pencereKapandi`, sayaç `sonKararMs`); kapalı çağrı soluk WAITING, sunucuyu bekler.
        let g = gorunur(t)
        let karar = g?.yol == nil
            && !(kapananTur == t.id || sayaciBitenTur == t.id
                 || SKKalipCagri.pencereKapandi(bitis: g.map { Date(timeIntervalSince1970: Double($0.sonKararMs) / 1000) },
                                                simdi: SKTrainZaman.simdi(Date())))
        return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: karar ? .rdlAmber : .rdlSoluk, nokta: karar)
    }
}
