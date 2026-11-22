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
//  ═══ GÖRSEL (R3 I7 · Brif 549 · KARAR 142/145/146) ═════════════════════════
//  Grafik izlemede de ayakta (15m mum + hacim şeridi): aralık bölgesi veri .09
//  dolgu, aralık sınırı veri kesik, kırılan seviye amber noktalı «LVL». Üstte
//  sembol sekmeleri; çağrı yokken izleme kartı (`SKP03BeklemeGovdesi`: soluk
//  bekleme süresi · ÜSTE/ALTA · ızgara — sayılar sunucunun `p03Izleme`si).
//  Çağrı kartı amber kenar + geri sayım çubuğu (kalan ÷ `CALL_S`). Puanlanan
//  çağrı ayrı kartta. Cümle gelene dek bekleyen `.karakter` satırı.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1 · T15) ═════════════
//  Aralık, seviye, ortalama hacim, puanlama n/5, şart, sonuç, "kırılımda
//  girseydin" neti — hepsi sunucunun sayısı (`karar` · `gorunurDurum` ·
//  `sonuc.karsiOlgu`). İstemci saat toplamaz: geri sayım `sonKararMs`.
//  Alan yoksa satır çizilmez (uydurma 0 yok).
//
//  ═══ PENCERE SUNUCUNUN SON ANINDA KAPANIR (#432 karar A · 530-d1'in yerine) ═
//  Geri sayım sunucunun karar son anı `sonKararMs`tir (0:00'da kalır). Sayaç
//  ≤ 0 olunca HEMEN GİR / BEKLE / GEÇ kapanır, yerlerinde «Karar penceresi
//  kapandı.» satırı (`SKTrainHatasi.pencereKapali`, Server `hata.WINDOW_CLOSED`)
//  görünür — sunucunun 409 kuralıyla aynı karşılaştırma (`şimdi ≥ sonKararMs`,
//  `cagri.ts`), saat `SKTrainZaman`. Sunucunun reddedeceği seçim teklif
//  edilmez (KARAR 10). Sunucunun 409 `WINDOW_CLOSED`ı da aynı satırı açar
//  (`kapananTur`); seçimsiz dolan tur `gorunurDurum.secim` `YOK` ile gelir.
//  `sonKararMs` yoksa tuşlar açık kalır («kapandı» uydurulmaz).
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
//  (burada çift çalmaz). Okuma hatası satırına dokunuş `action` + hafif
//  haptik (yeniden sorma; oynatıcı burada ses çalmaz). KAPANDI `win`/`loss`, kaçırma/VOID `dismiss`
//  oynatıcının geçiş sesidir. Yeni ses dosyası yok.
//

import SwiftUI

struct SKKalipCagri: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .cagri
    let baglam: SKKalipBaglami

    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// Sunucunun 409 `WINDOW_CLOSED` dediği tur.
    @State private var kapananTur: String?
    /// #432: sayacı ≤ 0'a inen tur (`sonKararMs` anında `pencereyiBekle` yazar; gövdeyi o anda yeniden kurar).
    @State private var sayaciBitenTur: String?
    /// Oyuncunun seçtiği sembol sekmesi (pilot `S.sel`); `nil` = sunucunun durumuna göre.
    @State private var secili: String?
    #if DEBUG
    /// `-sk_549_p03_onizleme`: fikstür satırlarının dayandığı gerçek son mumlar.
    @State private var onizlemePiyasa: [String: SKP03Onizleme.Piyasa] = [:]
    #endif

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    /// I-P15a-0 (P15-PLAN d1 K5 · §6): bu ekran YALNIZ P03'ün — karar tuşları sabit `GIR/BEKLE/GEC`, kırılım ve hacim
    /// kuralı P03'ün. `cagri` kalıbıyla gelen başka bir ders (ör. ileride P16) bu build'de P03 ekranını açıp olmayan
    /// seçimi yollamaz: dürüst iskelet. P03 ekranı birebir aynı (nöbet `sk_train_guard` T7c).
    static func oynanirMi(dersId: String) -> Bool { dersId == "P03" }

    var body: some View {
        if Self.oynanirMi(dersId: baglam.ders.id) {
            p03Govdesi
        } else {
            SKKalipIskeleti()
        }
    }

    private var p03Govdesi: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Brif 549 (pilot P03-T014 kare 2): grafik izlemede de ayakta — sembolü çağrı › sekme › puanlanan › ilk sembol;
            // sekme değişince yalnız sembol değişir (544 K2: WKWebView yeniden kurulmaz).
            // Pilot kare 2 sırası (denetim K9 b): sekmeler · aralık/fiyat üçlüsü · grafik · VOLUME/AVG satırı.
            if baglam.sefer.durum == .acik, let satirlar = izlemeSatirlari, !satirlar.isEmpty {
                SKP03SembolSekmeleri(satirlar: satirlar, turlar: izlemeTurlari, gosterilen: grafikSembolu) { secili = $0 }
                SKP03FiyatUclusu(satir: satirlar.first { $0.sembol == grafikSembolu })
            }
            if let s = grafikSembolu {
                SKTrainGrafigi(sembol: s, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler), cizgiler: cizgiler(s),
                               bantlar: bantlar(s), hacim: true, ortalamaHacim: turu(s)?.karar["ortHacim"]?.sayi,
                               isaretler: isaretler(s))
                SKP03HacimSatiri(sembol: s, ortHacim: turu(s)?.karar["ortHacim"]?.sayi, mumSayisi: aralikMumu)
            }
            if let t = kararBekleyen {
                // Brif 549 · 543: çağrı kartı amber kenar (pilot `.cagri{border-color:var(--amber)}`).
                SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet(t), vurgu: .rdlAmber) {
                    VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                        cagriSatirlari(t)   // 554 · rol 5: karar cevabı tuşların üstünde, satırların içinde
                    }
                }
            } else {
                SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: beklemeGovdesiVar ? nil : rozet(nil)) {
                    VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                        if beklemeGovdesiVar {
                            SKP03BeklemeGovdesi(satirlar: izlemeSatirlari, turlar: izlemeTurlari, gosterilen: grafikSembolu,
                                                beklemeBasiMs: beklemeBasiMs, sayilan: sayilan,
                                                turBoyu: baglam.ders.sabitler["ROUND"]?.deger.sayi.map { Int($0) })
                        } else {
                            izliyorSatirlari
                        }
                        hataSatiri
                    }
                }
                // #467 · pilot P03-T014 kare 3 (`renderK3` :744-748 · `fillCall` :674-694): süren çağrı yokken son gerçek
                // kırılımın kartı DONMUŞ kalır — yeni çağrı açılana (ya da yeni çağrı puanlanmaya başlayana) dek.
                if let t = puanlanan ?? donmus {
                    SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet(t)) {
                        secimSatirlari(t)
                    }
                }
            }
            bekleyenKarakter
            if !bitenler.isEmpty {
                almadiginKarti
            }
            #if DEBUG
            if SKP03Onizleme.hal == "karne", let k = SKP03Onizleme.karne {
                SKYuzeyKarti(baslik: "549 · FIXTURE · cagriKarnesi") {
                    SKKalipKarnesi(dersId: "P03", karne: k)
                }
            }
            #endif
        }
        #if DEBUG
        .task {
            guard SKP03Onizleme.hal != nil else { return }
            onizlemePiyasa = await SKP03Onizleme.piyasalar(semboller)
        }
        #endif
        .onChange(of: baglam.sefer.id) { _, _ in
            mesgul = false
            kararHatasi = nil
            kapananTur = nil
            sayaciBitenTur = nil
            secili = nil
        }
    }

    // MARK: - Tur

    /// Seferin bitmemiş çağrıları (BEKLIYOR · ACIK).
    private var surenler: [SKTrainTurDTO] {
        #if DEBUG
        if SKP03Onizleme.hal != nil { return SKP03Onizleme.turlar(onizlemePiyasa) }
        #endif
        return baglam.sefer.turlar.filter { $0.kalip == .cagri && !$0.durum.bittiMi }
    }

    /// Karar penceresi açık çağrı (kapı aynı anda en çok bir tane açar): BEKLIYOR ve seçim yok.
    private var kararBekleyen: SKTrainTurDTO? {
        surenler.last { $0.durum == .bekliyor && gorunur($0).secim == nil }
    }

    /// Seçimi verilmiş, puanlanan çağrı (BEKLE kapanış bekleyen dahil).
    private var puanlanan: SKTrainTurDTO? {
        surenler.last { !($0.durum == .bekliyor && gorunur($0).secim == nil) }
    }

    /// #467 · pilot kare 3 donmuş kart (`renderK3`: `S.call` yokken `valid()`in sonu = VOID olmayan son kırılım): sonucu
    /// yazılmış en yeni çağrı (TUTTU / GERİ DÖNDÜ; seçimsiz dolan dahil, VOID hariç — `bitenler`). Süren çağrı varken
    /// `puanlanan` önce gelir; yeni çağrı açılınca karar kartı yerini alır. Sefer bitince bu görünüm çizilmez (karne).
    private var donmus: SKTrainTurDTO? { bitenler.first }

    /// Sembolün süren çağrısı (grafiğin aralığı/seviyesi/ortalama hacmi).
    private func turu(_ sembol: String) -> SKTrainTurDTO? {
        surenler.last { SKTerminalBeslemeSaati.temizle($0.sembol) == sembol }
    }

    /// Sunucunun `p03Izleme`si (Server 542 · KARAR 146); null = OFFLINE ya da sefer açık değil.
    private var izlemeSatirlari: [SKP03Sunum.Satir]? {
        #if DEBUG
        if SKP03Onizleme.hal != nil { return SKP03Onizleme.satirlar(onizlemePiyasa) }
        #endif
        return baglam.sefer.p03Izleme?.map(SKP03Sunum.satir)
    }

    private var izlemeTurlari: [SKP03Sunum.Tur] {
        surenler.map { SKP03Sunum.Tur(sembol: SKTerminalBeslemeSaati.temizle($0.sembol), yon: yonKodu($0), secim: gorunur($0).secim) }
    }

    /// Aralığın mum sayısı (ders sabiti `N`, pilot 20).
    private var aralikMumu: Int? {
        baglam.ders.sabitler["N"]?.deger.sayi.map { Int($0) }
    }

    /// Sunucunun yer verdiği (`turYeri`) çağrı sayısı — pilot `counted` (sayılan kırılım).
    private var sayilan: Int {
        baglam.sefer.turlar.filter { $0.kalip == .cagri && SKTrainTurYeri($0.gorunurDurum?["turYeri"]) != nil }.count
    }

    /// Ders sabiti `SYMS` (sunucunun izlediği semboller), grafik biçiminde.
    private var semboller: [String] {
        guard case .metin(let s) = baglam.ders.sabitler["SYMS"]?.deger ?? .yok else { return [] }
        return s.split(separator: ",").map { SKTerminalBeslemeSaati.temizle(String($0)) }
    }

    private var grafikSembolu: String? {
        SKP03Sunum.grafikSembolu(cagri: kararBekleyen.map { SKTerminalBeslemeSaati.temizle($0.sembol) }, secili: secili,
                                 satirlar: izlemeSatirlari ?? [], semboller: semboller)
    }

    /// İzleme gövdesi: sefer açık ve okuma sağlam (okunamadıysa sebep şerittedir; kartta «izleniyor» denmez).
    private var beklemeGovdesiVar: Bool {
        baglam.sefer.durum == .acik && baglam.okumaHatasi == nil
    }

    /// Bekleme süresinin başı (pilot `waitSince`): son çağrının bittiği an — karar anı, yoksa sunucunun son karar
    /// anı; çağrı yoksa seferin açılışı. Karar bekleyen çağrı hesaba girmez.
    private var beklemeBasiMs: Double? {
        let bitisler: [Double] = baglam.sefer.turlar
            .filter { $0.kalip == .cagri && $0.id != kararBekleyen?.id }
            .compactMap { t in SKM3Istemci.an(t.kararAni).map { $0.timeIntervalSince1970 * 1000 } ?? gorunur(t).sonKararMs }
        return SKP03Sunum.beklemeBasiMs(cagriBitisleri: bitisler,
                                       seferAcildiMs: SKM3Istemci.an(baglam.sefer.acildi).map { $0.timeIntervalSince1970 * 1000 })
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

    /// Grafiğin aralığı: karar bekleyen çağrıda kırılım anının aralığı (`karar`), izlemede sunucunun güncel aralığı
    /// (`p03Izleme`), o da yoksa sembolün süren çağrısının aralığı.
    private func aralik(_ sembol: String) -> (ust: Double, alt: Double)? {
        if let t = kararBekleyen, SKTerminalBeslemeSaati.temizle(t.sembol) == sembol,
           let u = t.karar["ust"]?.sayi, let a = t.karar["alt"]?.sayi { return (u, a) }
        if let s = izlemeSatirlari?.first(where: { $0.sembol == sembol }) { return (s.ust, s.alt) }
        if let t = turu(sembol), let u = t.karar["ust"]?.sayi, let a = t.karar["alt"]?.sayi { return (u, a) }
        return nil
    }

    /// Çizgiler — yalnız sunucunun yazdığı fiyatlar: aralık üst/alt veri kesik (KARAR 145), kırılan seviye amber
    /// noktalı «LVL» (pilot :589, aralık kenarından ayrıysa), giriş (dolum).
    private func cizgiler(_ sembol: String) -> [SKFiyatCizgisi] {
        var c: [SKFiyatCizgisi] = []
        let a = aralik(sembol)
        if let ust = a?.ust {
            c.append(SKFiyatCizgisi(id: "train.ust", fiyat: ust, renkHex: SKTemaHex.veri, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p03.aralikTepe", value: "RANGE HIGH")))
        }
        if let alt = a?.alt {
            c.append(SKFiyatCizgisi(id: "train.alt", fiyat: alt, renkHex: SKTemaHex.veri, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p03.aralikDip", value: "RANGE LOW")))
        }
        let t = turu(sembol)
        if let seviye = t?.karar["seviye"]?.sayi, SKP03Sunum.seviyeAyri(seviye, ust: a?.ust, alt: a?.alt) {
            c.append(SKFiyatCizgisi(id: "train.seviye", fiyat: seviye, renkHex: SKTemaHex.amber, stil: .noktali,
                                    baslik: AppLocale.t("sk.train.p03.seviyeKisa", value: "LVL")))
        }
        if let d = t?.dolumlar.first, let giris = Double(d.fiyat) {
            c.append(SKTrainRolSunum.fiyatCizgisi(SKTrainRolSunum.seviyeCizgisi(.giris, giris)))
        }
        return c
    }

    /// Aralık bölgesi dolgusu (pilot :596-597 `rgba(glow,.09)`; SK'de parıltı = veri).
    private func bantlar(_ sembol: String) -> [SKTrainBandi] {
        guard let a = aralik(sembol) else { return [] }
        // Pilot :596 `i0`: dolgu son N kapanmış mum + oluşan mum (N+1) — denetim K9 c.
        return [SKTrainBandi(id: "train.p03.aralik", ust: a.ust, alt: a.alt, renkHex: SKTemaHex.veri, dolguOpakligi: 0.09,
                             sonMumSayisi: aralikMumu.map { $0 + 1 })]
    }

    /// Olay mumu ▲/▼ (pilot :607-611): sunucunun `olayMumuMs`i + çağrının `karar.yon`u, amber. Yalnız süren çağrının
    /// olayı (Server biten çağrının olay mumunu `p03Izleme`de vermez).
    private func isaretler(_ sembol: String) -> [SKTrainIsareti] {
        let ms = izlemeSatirlari?.first(where: { $0.sembol == sembol })?.olayMumuMs
        guard let i = SKP03Sunum.isaret(olayMumuMs: ms, yon: turu(sembol).flatMap(yonKodu)) else { return [] }
        return [SKTrainIsareti(id: "train.p03.olay." + sembol, zamanSn: i.zamanSn, yukari: i.yukari, renk: .rdlAmber)]
    }

    // MARK: - Çağrı yokken

    /// Kırılım bekleniyor: sunucunun izlediği semboller (ders sabiti `SYMS`) · aralık.
    /// Sunucu okunamadıysa (ritim durdu) «izleniyor» denmez; sebebin tek satırı şerittedir
    /// (dokununca oynatıcı yeniden sorar — Blok 535-a rol 5, kartta ikinci kopya yok).
    private var izliyorSatirlari: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            if baglam.okumaHatasi == nil {
                Text(AppLocale.t("sk.train.p03.izliyor", value: "WATCHING FOR A RANGE BREAK"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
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
    /// ortalama hacim · üç tuş. #432 karar A: sayaç ≤ 0 (ya da sunucunun 409
    /// `WINDOW_CLOSED`ı) → tuşların yerine «pencere kapandı» satırı.
    private func cagriSatirlari(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let bitis = Self.an(gorunur(t).sonKararMs)
        let pencereKapali = kapananTur == t.id || sayaciBitenTur == t.id
            || Self.pencereKapandi(bitis: bitis, simdi: SKTrainZaman.simdi(Date()))
        // X347b (denetim tur 9 delta 7): sayaç ve süre çubuğu KENDİ geri sayım takviminde (yaprak). Eskiden bütün kart
        // (tuşlar, aralık satırları) takvimin kapanışındaydı: tur boyu (son 5 dakikada saniyede bir) yeniden kuruluyordu.
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(t)
                Text(verbatim: SKDefterSunum.kisaAd(t.sembol))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                Text(AppLocale.t("sk.train.p02.kesme", value: "ENTRY LIMIT"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                    let simdi = SKTrainZaman.simdi(an.date)
                    let kalan = bitis?.timeIntervalSince(simdi)
                    // `sonKararMs` yoksa "—" (kapandı denmez); varsa 0:00'da durur.
                    Text(verbatim: SKM3Bicim.kalan(bitis, simdi: simdi))
                        .rdlYazi(.buyukDeger)
                        .monospacedDigit()
                        .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalan))
                        .skTekSatir()
                        .accessibilityLabel(SKM3Bicim.kalanSesli(bitis, simdi: simdi))   // X347: VoiceOver kısaltmasız süre
                }
            }
            // Brif 549 · 3.1: pilot `.sayac` (P03-T014:24-25) — amber, kalan ÷ dersin `CALL_S`'i. Rengi yalnız çubuk;
            // eşik rengi yukarıdaki metinde aynen (535-a tek eşik).
            SKSayacTakvimi(CountdownSchedule(deadline: bitis)) { an in
                let kalan = bitis?.timeIntervalSince(SKTrainZaman.simdi(an.date))
                SKOlcekCubugu(oran: SKP03Sunum.sayacOrani(kalanSn: kalan,
                                                          cagriSn: baglam.ders.sabitler["CALL_S"]?.deger.sayi),
                              rol: .amber, boyut: .ince)
            }
            aralikSatirlari(t, dil)
            kararAniSatirlari(t, dil, pencereKapali: pencereKapali)
            if pencereKapali {
                SKYuzeyDurumu(metin: SKTrainHatasi.pencereKapali.metin, renk: .rdlSoluk)
            } else {
                // Blok 535-a: pilot P03-T014:26 `.cagri{flex-direction:column}` + :363-365 — üç tuş alt alta,
                // tam genişlik (yan yana üçte bir sütunda «HEMEN GİR»/«ENTER NOW» kesiliyordu; metin baytı aynı).
                // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
                hataSatiri
                VStack(spacing: normalizeHeight(8)) {
                    SKAksiyonTusu(etiket: AppLocale.t("sk.train.p03.gir", value: "ENTER NOW"),
                                  ikon: yon(t).map { SKAksiyonTusuIkonu.yanda($0 ? "arrow.up" : "arrow.down") }, renk: yonRengi(t, varsayilan: .rdlVurgu),
                                  bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                        Task { await karar(t, Self.gir) }
                    }
                    SKAksiyonTusu(etiket: AppLocale.t("sk.train.p03.bekle", value: "WAIT"),
                                  renk: .rdlAmber, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                        Task { await karar(t, Self.bekle) }
                    }
                    SKAksiyonTusu(etiket: AppLocale.t("sk.train.p03.gec", value: "PASS"),
                                  renk: .rdlSoluk, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                        Task { await karar(t, Self.gec) }
                    }
                }
            }
        }
        // #432: sayaç 0'a indiği an gövde yeniden kurulur (saniyelik takvim yok; tek uyanış).
        .task(id: "\(t.id)|\(bitis?.timeIntervalSince1970 ?? -1)") { await pencereyiBekle(t.id, bitis) }
    }

    /// #432 karar A · TEK KAPI: karar penceresi kapandı mı — sunucunun son anı `sonKararMs` (`bitis`) ile Train saati.
    /// Sunucunun 409 kuralıyla aynı karşılaştırma (`şimdi ≥ sonKararMs` → kapalı). `bitis` yoksa kapandı denmez.
    static func pencereKapandi(bitis: Date?, simdi: Date) -> Bool {
        guard let bitis else { return false }
        return simdi >= bitis
    }

    /// `sonKararMs` anına dek uyur, sonra o turu «sayacı bitti» yazar (gövde yeniden kurulur, tuşlar kapanır).
    /// Kapı yine `pencereKapandi`; erken uyanışta kalan kadar yeniden uyur (tur / bitiş değişince görev iptal).
    private func pencereyiBekle(_ tur: String, _ bitis: Date?) async {
        if await Self.pencereninKapanmasiniBekle(bitis) { sayaciBitenTur = tur }
    }

    /// #432 + #433 · ORTAK BEKLEYİCİ (P03 · P16 · P18): `bitis` anına dek uyur; pencere `pencereKapandi` kapısına göre
    /// kapanınca `true`. `bitis` yoksa ya da görev iptal edilirse `false` (kapandı denmez). Erken uyanışta kalan kadar
    /// yeniden uyur; saniyelik takvim yok, tek uyanış.
    static func pencereninKapanmasiniBekle(_ bitis: Date?) async -> Bool {
        guard let bitis else { return false }
        while !Task.isCancelled {
            let simdi = SKTrainZaman.simdi(Date())
            if pencereKapandi(bitis: bitis, simdi: simdi) { return true }
            let kalan = max(bitis.timeIntervalSince(simdi), 0.05)
            try? await Task.sleep(nanoseconds: UInt64((kalan * 1_000_000_000).rounded(.up)))
        }
        return false
    }

    /// Aralık tepesi · dibi · kırılan seviye · ortalama hacim — `karar` (sunucunun aralığı).
    @ViewBuilder
    private func aralikSatirlari(_ t: SKTrainTurDTO, _ dil: SKParaDili) -> some View {
        if let seviye = t.karar["seviye"]?.sayi {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.seviye", value: "BREAKOUT LEVEL"),
                             deger: SKSanalDolar.fiyat(seviye, dil: dil), degerRengi: yonRengi(t, varsayilan: .rdlMetin))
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

    /// #422 · pilot P03-T014 (`icerik/pilotlar/P03-T014-kirilim.html:366-368`, cümleler :682-686): karar anında
    /// BEKLE'nin şartı + ücret tahmini (KARAR 10 · 7 a · 27: ücret oyuncunun kararı anında görünür). Eksiltme yasak —
    /// seviye / tepe / dip / hacim satırları aynen kalır; iki satır onların altına, tuşların ÜSTÜNE gelir (karar bilgisi
    /// tuştan önce, 554 · rol 5 emsali). Oran ve boyut sunucunun ders sabitlerinden (`FEE` · `SIZE`), sabit yazılmaz;
    /// yoksa satır çizilmez (sayı uydurulmaz).
    /// #438: pencere kapandı ve seçim yok (tek kapı `pencereKapandi` · 409 · sayaç bitti) → giriş artık olamaz; ücret
    /// satırı karar anı tahmini değil #427'nin «dolum yok · $0,00» hâli (`secimUcreti`, seçim YOK, dolum yok).
    @ViewBuilder
    private func kararAniSatirlari(_ t: SKTrainTurDTO, _ dil: SKParaDili, pencereKapali: Bool) -> some View {
        if let sart = Self.sartSatiri(seviye: t.karar["seviye"]?.sayi, ortHacim: t.karar["ortHacim"]?.sayi,
                                      yukari: yon(t), sembol: t.sembol, dil: dil) {
            Text(verbatim: sart)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
        }
        if pencereKapali {
            if let u = Self.secimUcreti(secim: Self.yok, dogrulandi: nil, dolumUcretleri: [],
                                        oran: baglam.ders.sabitler["FEE"]?.deger.sayi,
                                        boyut: baglam.ders.sabitler["SIZE"]?.deger.sayi, cikisMumu: nil, dil: dil) {
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(oran: baglam.ders.sabitler["FEE"]?.deger.sayi),
                                 deger: u.metin, degerRengi: .rdlSoluk)
            }
        } else if let u = Self.ucretTahmini(oran: baglam.ders.sabitler["FEE"]?.deger.sayi,
                                            boyut: baglam.ders.sabitler["SIZE"]?.deger.sayi, dil: dil) {
            SKKotasyonSatiri(etiket: u.etiket, deger: u.deger, degerRengi: .rdlSoluk)
        }
    }

    /// #422 şart cümlesi (Server `train:p03.sartSatiri.ust|alt`, #423): seviye · ortalama hacim · coin. Biri yoksa `nil`.
    static func sartSatiri(seviye: Double?, ortHacim: Double?, yukari: Bool?, sembol: String, dil: SKParaDili) -> String? {
        guard let seviye, let ortHacim, let yukari else { return nil }
        return AppLocale.t(yukari ? "sk.train.p03.sartSatiri.ust" : "sk.train.p03.sartSatiri.alt",
                           SKSanalDolar.fiyat(seviye, dil: dil), SKSayi.sayi(ortHacim, hane: 0...2, dil: dil),
                           SKDefterSunum.kisaAd(sembol))
    }

    /// #422 ücret satırı: etiket `train:etiket.ucret` («ÜCRET · %0,1», oran sunucudan) · değer `train:etiket.ucretTahmin`
    /// (#423): giriş −(SIZE × FEE), çıkış ≈ aynı (çıkış bu fiyatta olsaydı). Oran ya da boyut yoksa `nil`.
    static func ucretTahmini(oran: Double?, boyut: Double?, dil: SKParaDili) -> (etiket: String, deger: String)? {
        guard let oran, let boyut, oran > 0, boyut > 0 else { return nil }
        let tutar = SKIkiPlanKarneSunum.eksi(boyut * oran, dil)
        return (SKUcretSatiri.etiket(oran: oran), AppLocale.t("sk.train.etiket.ucretTahmin", tutar, tutar))
    }

    /// #427 seçim sonrası ücret satırının dört hâli (Server `train:etiket.ucret*`, #427 · pilot P03-T014:684-690):
    ///   dolum yok + BEKLE + şart henüz belli değil → «−(SIZE×FEE) giriş, doğrulanırsa» · dolum yok (öteki) → «dolum yok ·
    ///   $0,00» (eksisiz) · tek dolum (giriş) → «giriş ücreti giriş, çıkış M. mumda» · iki dolum → «giriş, çıkış» gerçek
    ///   ücretler. Oran / boyut / M sunucunun ders sabitlerinden; gereken biri yoksa `nil` (sayı uydurulmaz).
    static func secimUcreti(secim: String, dogrulandi: Bool?, dolumUcretleri: [Int], oran: Double?, boyut: Double?,
                            cikisMumu: Double?, dil: SKParaDili) -> (metin: String, dolum: Bool)? {
        switch dolumUcretleri.count {
        case 0:
            if secim == Self.bekle && dogrulandi == nil {
                guard let oran, let boyut, oran > 0, boyut > 0 else { return nil }
                return (AppLocale.t("sk.train.etiket.ucretDogrulanirsa", SKIkiPlanKarneSunum.eksi(boyut * oran, dil)), false)
            }
            return (AppLocale.t("sk.train.etiket.ucretDolumYok", SKIkiPlanKarneSunum.eksi(0, dil)), false)
        case 1:
            guard let cikisMumu else { return nil }
            return (AppLocale.t("sk.train.etiket.ucretCikisBekliyor", SKUcretSatiri.deger(dolumUcretleri[0]),
                                SKSayi.sayi(cikisMumu, hane: 0, dil: dil)), true)
        default:
            return (AppLocale.t("sk.train.etiket.ucretGercek", SKUcretSatiri.deger(dolumUcretleri[0]),
                                SKUcretSatiri.deger(dolumUcretleri[1])), true)
        }
    }

    private func karar(_ t: SKTrainTurDTO, _ secim: String) async {
        guard !mesgul else { return }
        mesgul = true
        kararHatasi = await baglam.kararVer(t.id, ["secim": .metin(secim)])
        // 409 WINDOW_CLOSED: sunucunun sözü — o turda tuşların yerine tek satır (oynatıcı tazeledi).
        if kararHatasi == .pencereKapali { kapananTur = t.id }
        mesgul = false
    }

    // MARK: - Seçimden sonra (puanlanıyor)

    /// Seçim · giriş dolumu · kapanış + hacim şartı · puanlama n/5 — `gorunurDurum` + dolum.
    private func secimSatirlari(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let g = gorunur(t)
        let sonuclandi = Self.sonuclandi(t)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(t)
                Text(verbatim: SKDefterSunum.kisaAd(t.sembol))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                // #467 · pilot kare 3 alt satırı `hhmm(last.t)`: donmuş kartta kırılım anı (sunucunun `sonuc.acildiMs`i).
                if sonuclandi, let ms = t.sonuc?["acildiMs"]?.sayi {
                    Text(verbatim: SKP10KarneSunum.saatMetni(ms, .current, dil: dil, simdi: SKTrainZaman.simdi(Date())))
                        .rdlYazi(.etiket)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
            }
            if let s = g.secim {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.secim", value: "YOUR CHOICE"), deger: Self.secimMetni(s),
                                 degerRengi: s == Self.yok ? .rdlSoluk : .rdlMetin)
            }
            aralikSatirlari(t, dil)
            if let d = t.dolumlar.first {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                                 deger: Double(d.fiyat).map { SKSanalDolar.fiyat($0, dil: dil) } ?? d.fiyat,
                                 degerRengi: SKTrainRolSunum.renk(.giris))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: d.adetMetni)
            }
            // #427 · pilot P03-T014:684-690: seçimden sonra ücret satırı dört hâlde (eskiden yalnız dolum varken giriş ücreti).
            if let s = g.secim, let u = Self.secimUcreti(secim: s, dogrulandi: g.dogrulandi,
                                                        dolumUcretleri: t.dolumlar.map(\.ucretP1x),
                                                        oran: baglam.ders.sabitler["FEE"]?.deger.sayi,
                                                        boyut: baglam.ders.sabitler["SIZE"]?.deger.sayi,
                                                        cikisMumu: baglam.ders.sabitler["M"]?.deger.sayi, dil: dil) {
                SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(oran: baglam.ders.sabitler["FEE"]?.deger.sayi), deger: u.metin,
                                 degerRengi: u.dolum ? SKUcretSatiri.renk(t.dolumlar.first?.ucretP1x ?? 0) : .rdlSoluk)
            }
            if let ok = g.dogrulandi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.sart", value: "CLOSE + VOLUME"),
                                 deger: ok ? AppLocale.t("sk.train.p03.sart.evet", value: "MET")
                                           : AppLocale.t("sk.train.p03.sart.hayir", value: "NOT MET"),
                                 degerRengi: ok ? .rdlVeri : .rdlSoluk)
            }
            // #467: puanlaması biten (donmuş) kartta «PUANLANIYOR 5/5» denmez; sonuç rozettedir.
            if !sonuclandi, let n = g.puanlanan, let m = g.puanMumu {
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
        // Blok 535-a rol 3: TUTTU/GERİ DÖNDÜ her yerde renkli (P04 rozeti gibi) — soluk etiketin içinde değil, kendi renginde.
        SKKotasyonSatiri(etiket: ([t.sembol, secim].compactMap { $0 }).joined(separator: " · "),
                         deger: karsi.map(SKTrainPara.pnl) ?? "—",
                         degerRengi: karsi.map(SKTrainPara.renk) ?? .rdlSoluk,
                         etiketSarar: true) { // #443: AX1 «SOLUSDT · NO CHOICE · NO…» kesiliyordu → sarar
            Text(verbatim: sonucMetni)
                .rdlYazi(.satirMetni)
                .foregroundStyle(SKTrainRolSunum.bolgeSonucRengi(tuttu: tuttu))
                .skTekSatir()
        }
    }

    // MARK: - Parçalar

    /// Kart rozeti (KARAR 145 iki renk): karar bekleniyor amber ● · seçimi yazılmış BEKLIYOR (BEKLE kapanışı, süresi
    /// dolmuş YOK) piyasayı bekler → WAITING soluk · ACIK OPEN veri ● · çağrı yokken (izleme
    /// gövdesi çizilemediğinde) WAITING soluk — izleme gövdesinde soluk süre rozeti bunun yerindedir.
    private func rozet(_ t: SKTrainTurDTO?) -> SKRozet? {
        guard baglam.sefer.durum == .acik else { return nil }
        guard let t else {
            return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"),
                           renk: SKP03Sunum.renk(SKP03Sunum.bekliyorRolu(kararBekliyor: false)))
        }
        // #467 · donmuş kart (pilot kare 3 `resL`): sonucu yazılmış çağrının rozeti TUTTU / GERİ DÖNDÜ, kendi renginde.
        if Self.sonuclandi(t), let tuttu = t.sonuc?["tuttu"].flatMap(Self.mantik) {
            return SKRozet(metin: tuttu ? AppLocale.t("sk.train.p03.tuttu", value: "HELD") : AppLocale.t("sk.train.p03.geriDondu", value: "FELL BACK"),
                           renk: SKTrainRolSunum.bolgeSonucRengi(tuttu: tuttu))
        }
        guard t.durum == .bekliyor else {
            return SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
        }
        // #435 rol kuralı (KARAR 10 · #432 karar A): kart 0:00'da «pencere kapandı» derken rozet karar beklemez — tuş
        // kapısıyla AYNI karar (409 ∨ sayaç bitti ∨ tek kapı `pencereKapandi`); kapalı çağrı soluk WAITING, sunucuyu bekler.
        let karar = SKP03Sunum.kararBekliyorMu(bekliyor: true, secim: gorunur(t).secim)
            && !(kapananTur == t.id || sayaciBitenTur == t.id
                 || Self.pencereKapandi(bitis: Self.an(gorunur(t).sonKararMs), simdi: SKTrainZaman.simdi(Date())))
        return SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"),
                       renk: SKP03Sunum.renk(SKP03Sunum.bekliyorRolu(kararBekliyor: karar)), nokta: karar)
    }

    /// Orkestra eki 543 K2 · KARAR 141: cümle gelene dek bekleyen karakter satırı (pilot P03-T014:224) — tek bileşen
    /// `SKKarakterSatiri`; sayı sunucunun yer verdiği (`turYeri`) çağrıların SAYIMI. Cümle gelince satır düşer.
    @ViewBuilder
    private var bekleyenKarakter: some View {
        let cumle = (baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi ?? []
        if baglam.sefer.durum == .acik, cumle.isEmpty {
            // Pilot :224 iki satır (denetim K9 d): cümle + soluk «Counted so far: n».
            SKKarakterSatiri(metin: AppLocale.t("sk.train.p03.karakter.bekliyor",
                                                value: "The sentence comes after 5 counted breaks, from your own choices."),
                             ikinci: AppLocale.t("sk.train.p03.karakter.sayilan", SKSayi.sayi(Double(sayilan), hane: 0, dil: AppLocale.paraDili)))
        }
    }

    @ViewBuilder
    private var hataSatiri: some View {
        // 409 WINDOW_CLOSED tuşların yerinde söylenir (çift satır yok).
        if let h = kararHatasi, h != .pencereKapali {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    /// Kırılımın yönü — sunucunun `karar.yon`u (1 yukarı → `true` · −1 aşağı → `false`);
    /// alan yoksa ya da 0 ise `nil` (SHORT varsayılmaz).
    private func yon(_ t: SKTrainTurDTO) -> Bool? {
        guard let y = t.karar["yon"]?.sayi, y != 0 else { return nil }
        return y > 0
    }

    /// Sunucunun `karar.yon`u tamsayı (1 · −1); yoksa `nil`.
    private func yonKodu(_ t: SKTrainTurDTO) -> Int? {
        yon(t).map { $0 ? 1 : -1 }
    }

    private func yonRengi(_ t: SKTrainTurDTO, varsayilan: Color) -> Color {
        yon(t).map { $0 ? Color.rdlVeri : Color.rdlZarar } ?? varsayilan
    }

    /// Yön rozeti — yalnız sunucu yön yazdıysa.
    @ViewBuilder
    private func yonRozeti(_ t: SKTrainTurDTO) -> some View {
        if let long = yon(t) {
            SKRozet(metin: long ? AppLocale.t("sk.terminal.long", value: "LONG") : AppLocale.t("sk.terminal.short", value: "SHORT"),
                    renk: long ? .rdlVeri : .rdlZarar, bicim: .dolgu)
        }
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

    /// #467: puanlaması bitti mi — sunucu `sonuc.tuttu`yu yazdı (KAPANDI · KACIRILDI_GECERLI; VOID'in sonucu yok).
    static func sonuclandi(_ t: SKTrainTurDTO) -> Bool {
        t.durum.bittiMi && t.sonuc?["tuttu"].flatMap(mantik) != nil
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
