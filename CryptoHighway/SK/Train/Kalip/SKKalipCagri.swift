//
//  SKKalipCagri.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `cagri` (P03) — TI-3c (Blok 530)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/cagri.ts`: çağrıyı OYUNCU AÇAMAZ — sunucu BTC/ETH/SOL canlı
//  fiyatını izler, fiyat son 20 kapanmış 15m mumun aralığından dışarı çıkınca
//  turu BEKLIYOR açar (`karar` = sembol · yön · üst · alt · seviye · ortHacim).
//  Oyuncunun tek kararı son karar anına kadar (`gorunurDurum.sonKararMs` =
//  min(açılış + 60 sn, kırılım mumu kapanışı)) `POST /tur/:id/karar
//  {secim: GIR | BEKLE | GEC}`:
//   · HEMEN GİR — sunucu canlı fiyattan VIRTUAL $1.000 doldurur.
//   · BEKLE — mum dışarıda + ortalama üstü hacimle kapanırsa o kapanıştan.
//   · GEÇ — dışarıda kalır (yine puanlanır, tura sayılır).
//  Seçimsiz dolan çağrı tura ve Daily Streak'e SAYILMAZ (KACIRILDI_GECERLI).
//  5 mum sonra sunucu TUTTU / GERİ DÖNDÜ yazar (`sonuc.tuttu`).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1 · T15) ═════════════
//  Aralık, seviye, ortalama hacim, puanlama n/5, şart, sonuç, "kırılımda
//  girseydin" neti — hepsi sunucunun sayısı (`karar` · `gorunurDurum` ·
//  `sonuc.karsiOlgu`). İstemci saat toplamaz: geri sayım `sonKararMs`.
//  Alan yoksa satır çizilmez (uydurma 0 yok).
//
//  ═══ İSTEK YOK ════════════════════════════════════════════════════════════
//  Bu görünüm sunucuya kendisi sormaz; tek eylemi `baglam.kararVer`. Yeni
//  çağrıyı oynatıcının sefer ritmi getirir (`SKDersOynatici.tazelemeRitmi`,
//  yalnız ekran görünür + uygulama öndeyken; sunucu açılışlı kalıpta süren
//  tur yokken 15 sn — `SKKalipKaydi.sunucuAcar`).
//
//  ═══ OTURUM ═══════════════════════════════════════════════════════════════
//  Yerel durum (meşgul, hata satırı) sefer kimliğine bağlıdır: başka sefer
//  (başka hesap, yeni sefer) gelince düşer.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Karar tuşu `action` · 400 `error` — oynatıcının `kararVer`inde çalar
//  (burada çift çalmaz). KAPANDI `win`/`loss`, kaçırma/VOID `dismiss`
//  oynatıcının geçiş sesidir. Yeni ses dosyası yok.
//

import SwiftUI

struct SKKalipCagri: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .cagri
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if let t = surenTur {
                SKFiyatGrafigi(sembol: SKTerminalBeslemeSaati.temizle(t.sembol), cizgiler: cizgiler(t))
            }
            SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    if let t = surenTur {
                        if t.durum == .bekliyor, gorunur(t).secim == nil {
                            cagriSatirlari(t)
                        } else {
                            secimSatirlari(t)
                        }
                    } else {
                        izliyorSatirlari
                    }
                    hataSatiri
                }
            }
            if !bitenler.isEmpty {
                almadiginKarti
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            mesgul = false
            kararHatasi = nil
        }
    }

    // MARK: - Tur

    /// Sunucuda süren çağrı (BEKLIYOR · ACIK) — kapı aynı anda en çok bir karar bekleyen açar.
    private var surenTur: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .cagri && !$0.durum.bittiMi }
    }

    /// Sonucu yazılmış çağrılar (TUTTU / GERİ DÖNDÜ), en yeni üstte. VOID'in sonucu yok.
    private var bitenler: [SKTrainTurDTO] {
        baglam.sefer.turlar
            .filter { $0.kalip == .cagri && $0.sonuc?["tuttu"].flatMap(Self.mantik) != nil }
            .sorted { $0.sira > $1.sira }
    }

    /// Sunucunun `gorunurDurum`u (Server `kalip.kayit.ts` › cagri): şekli tutmayan alan `nil`.
    private func gorunur(_ t: SKTrainTurDTO) -> CagriGorunur {
        let g = t.gorunurDurum ?? [:]
        return CagriGorunur(secim: g["secim"].flatMap(Self.metin),
                            sonKararMs: g["sonKararMs"]?.sayi,
                            puanlanan: g["puanlanan"]?.sayi,
                            puanMumu: g["puanMumu"]?.sayi,
                            dogrulandi: g["dogrulandi"].flatMap(Self.mantik))
    }

    /// Çizgiler — yalnız sunucunun yazdığı fiyatlar: aralık üst/alt (`karar`), giriş (dolum).
    private func cizgiler(_ t: SKTrainTurDTO) -> [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        if let ust = t.karar["ust"]?.sayi {
            c.append(SKFiyatCizgisi(id: "train.ust", fiyat: ust, renkHex: SKTemaHex.soluk, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p03.aralikTepe", value: "RANGE HIGH")))
        }
        if let alt = t.karar["alt"]?.sayi {
            c.append(SKFiyatCizgisi(id: "train.alt", fiyat: alt, renkHex: SKTemaHex.soluk, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p03.aralikDip", value: "RANGE LOW")))
        }
        if let d = t.dolumlar.first, let giris = Double(d.fiyat) {
            c.append(SKFiyatCizgisi(id: "train.entry", fiyat: giris, renkHex: SKTemaHex.amber, stil: .duz,
                                    baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY")))
        }
        return c
    }

    // MARK: - Çağrı yokken

    /// Kırılım bekleniyor: sunucunun izlediği semboller (ders sabiti `SYMS`) · aralık.
    private var izliyorSatirlari: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(AppLocale.t("sk.train.p03.izliyor", value: "WATCHING FOR A RANGE BREAK"))
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if case .metin(let s) = baglam.ders.sabitler["SYMS"]?.deger ?? .yok {
                Text(verbatim: s.split(separator: ",").joined(separator: " · ") + iv)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
            }
        }
    }

    /// " · 15M" — ders sabiti `IV`; yoksa boş.
    private var iv: String {
        guard case .metin(let a) = baglam.ders.sabitler["IV"]?.deger ?? .yok else { return "" }
        return " · " + SKTrainZaman.aralik(a)
    }

    // MARK: - Karar penceresi

    /// Açık çağrı: yön · sembol · son karar anına geri sayım · aralık · seviye ·
    /// ortalama hacim · üç tuş. Süre dolunca tuşlar kapanır (sunucu da 409 der).
    private func cagriSatirlari(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let bitis = Self.an(gorunur(t).sonKararMs)
        return TimelineView(CountdownSchedule(deadline: bitis)) { an in
            let simdi = SKTrainZaman.simdi(an.date)
            let acik = bitis.map { simdi < $0 } ?? false
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(spacing: normalizeWidth(8)) {
                    yonRozeti(t)
                    Text(verbatim: t.sembol)
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlMetin)
                        .skTekSatir()
                    Spacer(minLength: normalizeWidth(8))
                    if let bitis {
                        Text(AppLocale.t("sk.train.p02.kesme", value: "ENTRY LIMIT"))
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: simdi))
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(bitis.timeIntervalSince(simdi) > 15 ? Color.rdlMetin : Color.rdlAmber)
                            .skTekSatir()
                    }
                }
                aralikSatirlari(t, dil)
                if acik {
                    HStack(spacing: normalizeWidth(8)) {
                        SKAksiyonTusu(etiket: AppLocale.t("sk.train.p03.gir", value: "ENTER NOW"),
                                      ikon: .yanda(long(t) ? "arrow.up" : "arrow.down"), renk: long(t) ? .rdlVeri : .rdlZarar,
                                      bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {
                            Task { await karar(t, Self.gir) }
                        }
                        SKAksiyonTusu(etiket: AppLocale.t("sk.train.p03.bekle", value: "WAIT"),
                                      renk: .rdlAmber, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {
                            Task { await karar(t, Self.bekle) }
                        }
                        SKAksiyonTusu(etiket: AppLocale.t("sk.train.p03.gec", value: "PASS"),
                                      renk: .rdlSoluk, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {
                            Task { await karar(t, Self.gec) }
                        }
                    }
                } else {
                    SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk)
                }
            }
        }
    }

    /// Aralık tepesi · dibi · kırılan seviye · ortalama hacim — `karar` (sunucunun aralığı).
    @ViewBuilder
    private func aralikSatirlari(_ t: SKTrainTurDTO, _ dil: SKParaDili) -> some View {
        if let seviye = t.karar["seviye"]?.sayi {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.seviye", value: "BREAKOUT LEVEL"),
                             deger: SKSanalDolar.fiyat(seviye, dil: dil), degerRengi: long(t) ? .rdlVeri : .rdlZarar)
        }
        if let ust = t.karar["ust"]?.sayi {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.aralikTepe", value: "RANGE HIGH"),
                             deger: SKSanalDolar.fiyat(ust, dil: dil))
        }
        if let alt = t.karar["alt"]?.sayi {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.aralikDip", value: "RANGE LOW"),
                             deger: SKSanalDolar.fiyat(alt, dil: dil))
        }
        if let hacim = t.karar["ortHacim"]?.sayi, let n = baglam.ders.sabitler["N"]?.deger.sayi {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.ortHacim", SKSayi.sayi(n, hane: 0, dil: dil)),
                             deger: SKSayi.sayi(hacim, hane: 0...2, dil: dil))
        }
    }

    private func karar(_ t: SKTrainTurDTO, _ secim: String) async {
        guard !mesgul else { return }
        mesgul = true
        kararHatasi = await baglam.kararVer(t.id, ["secim": .metin(secim)])
        mesgul = false
    }

    // MARK: - Seçimden sonra (puanlanıyor)

    /// Seçim · giriş dolumu · kapanış + hacim şartı · puanlama n/5 — `gorunurDurum` + dolum.
    private func secimSatirlari(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let g = gorunur(t)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(t)
                Text(verbatim: t.sembol)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
            }
            if let s = g.secim {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.secim", value: "YOUR CHOICE"), deger: Self.secimMetni(s),
                                 degerRengi: s == Self.yok ? .rdlSoluk : .rdlMetin)
            }
            aralikSatirlari(t, dil)
            if let d = t.dolumlar.first {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                                 deger: Double(d.fiyat).map { SKSanalDolar.fiyat($0, dil: dil) } ?? d.fiyat)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: d.adet)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", SKTrainPara.metin(d.ucretP1x)), deger: "")
            }
            if let ok = g.dogrulandi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.sart", value: "CLOSE + VOLUME"),
                                 deger: ok ? AppLocale.t("sk.train.p03.sart.evet", value: "MET")
                                           : AppLocale.t("sk.train.p03.sart.hayir", value: "NOT MET"),
                                 degerRengi: ok ? .rdlVeri : .rdlSoluk)
            }
            if let n = g.puanlanan, let m = g.puanMumu {
                Text(AppLocale.t("sk.train.p03.puan", SKSayi.sayi(n, hane: 0, dil: dil), SKSayi.sayi(m, hane: 0, dil: dil)))
                    .rdlYazi(.etiket)
                    .monospacedDigit()
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
        }
    }

    // MARK: - Almadığın seçenekler (defter)

    /// Biten her çağrı: sembol · seçim · TUTTU/GERİ DÖNDÜ · "kırılımda girseydin"
    /// neti (sunucunun `sonuc.karsiOlgu.netP1x`i, ücret düşülmüş).
    private var almadiginKarti: some View {
        SKYuzeyKarti(baslik: AppLocale.t("sk.train.p03.almadigin", value: "PATHS NOT TAKEN"),
                     bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id)) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                Text(AppLocale.t("sk.train.p03.girseydin", value: "HAD YOU ENTERED AT THE BREAK"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                ForEach(bitenler) { t in
                    almadiginSatiri(t)
                }
            }
        }
    }

    @ViewBuilder
    private func almadiginSatiri(_ t: SKTrainTurDTO) -> some View {
        let s = t.sonuc ?? [:]
        let tuttu = s["tuttu"].flatMap(Self.mantik) ?? false
        let secim = s["secim"].flatMap(Self.metin).map(Self.secimMetni)
        let sonucMetni = tuttu ? AppLocale.t("sk.train.p03.tuttu", value: "HELD") : AppLocale.t("sk.train.p03.geriDondu", value: "FELL BACK")
        let karsi = s["karsiOlgu"]?.nesneDegeri?.p1x("netP1x")
        SKKotasyonSatiri(etiket: ([t.sembol, secim, sonucMetni].compactMap { $0 }).joined(separator: " · "),
                         deger: karsi.map(SKTrainPara.pnl) ?? "—",
                         degerRengi: karsi.map(SKTrainPara.renk) ?? .rdlSoluk)
    }

    // MARK: - Parçalar

    private var rozet: SKRozet? {
        guard baglam.sefer.durum == .acik else { return nil }
        guard let t = surenTur else {
            return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlSoluk)
        }
        return t.durum == .bekliyor
            ? SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlAmber, nokta: true)
            : SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    @ViewBuilder
    private var hataSatiri: some View {
        if let h = kararHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: h == .gecersizKarar ? .rdlZarar : .rdlSoluk)
        }
    }

    /// Kırılımın yönü — sunucunun `karar.yon`u (1 yukarı · −1 aşağı).
    private func long(_ t: SKTrainTurDTO) -> Bool {
        (t.karar["yon"]?.sayi ?? 0) > 0
    }

    private func yonRozeti(_ t: SKTrainTurDTO) -> some View {
        SKRozet(metin: long(t) ? AppLocale.t("sk.terminal.long", value: "LONG") : AppLocale.t("sk.terminal.short", value: "SHORT"),
                renk: long(t) ? .rdlVeri : .rdlZarar, bicim: .dolgu)
    }

    /// Server `CAGRI_SECIMLERI` + `YOK` (süre seçimsiz doldu).
    private static let gir = "GIR"
    private static let bekle = "BEKLE"
    private static let gec = "GEC"
    private static let yok = "YOK"

    private static func secimMetni(_ s: String) -> String {
        switch s {
        case gir: return AppLocale.t("sk.train.p03.gir", value: "ENTER NOW")
        case bekle: return AppLocale.t("sk.train.p03.bekle", value: "WAIT")
        case gec: return AppLocale.t("sk.train.p03.gec", value: "PASS")
        case yok: return AppLocale.t("sk.train.p03.secimYok", value: "NO CHOICE · NOT COUNTED")
        default: return s
        }
    }

    /// Sunucunun ms anı → `Date` (birim çevirisi; toplama yok).
    private static func an(_ ms: Double?) -> Date? {
        ms.map { Date(timeIntervalSince1970: $0 / 1000) }
    }

    private static func metin(_ j: SKHamJSON) -> String? {
        if case .metin(let s) = j { return s }
        return nil
    }

    private static func mantik(_ j: SKHamJSON) -> Bool? {
        if case .mantik(let b) = j { return b }
        return nil
    }
}

/// `TurDto.gorunurDurum` — kalıp `cagri` (Server `kalip.kayit.ts`). `nil` = alan yok ya da null.
private struct CagriGorunur {
    let secim: String?
    let sonKararMs: Double?
    let puanlanan: Double?
    let puanMumu: Double?
    let dogrulandi: Bool?
}
