//
//  SKKalipTpSlTur.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `tp-sl-tur` (P01 · P05) — TI-3a
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Server `kalip/tp-sl-tur.ts` iki dersi tek kalıpta yürütür; görünüm dersi
//  sabitlerinden tanır (ders adı koda gömülmez — P11/P12 aynı kalıbı alınca
//  sabitleri neyse o kip çizilir):
//   · P01 (sabit `TP_SL_MIN/MAX/ADIM/VARSAYILAN`) — oyuncu turu AÇAR:
//     TP ve SL mesafesini ATR katı olarak seçer (kaydırıcının ızgarası
//     sunucunun sabiti), `POST /sefer/:id/tur {tpAtr, slAtr}`. ATR'yi istemci
//     GÖNDEREMEZ (sunucu kapanmış 15m mumdan ölçer, §3.11). Tur içinde karar
//     yok (bilet kilitli); TP/SL/çıkışı sunucu yazar.
//   · P11 (sabit `STOP_MIN/MAX/ADIM/VARSAYILAN` + `IVLER` + `TP_KAT`; P11-PLAN §3) — oyuncu turu AÇAR:
//     mumu (`IVLER`, varsayılan `IV`) ve stop mesafesini (ATR katı, ızgara `STOP_*`) seçer; TP = `TP_KAT` × stop
//     sunucuda, istemci TP göndermez (`SKTrainP11Istek` `{iv, slAtr}`). Ad `TP_SL_*` DEĞİL: eski build P11'i P01
//     kipiyle çizmesin (KARAR 149, nöbet `sk_tpsl_kip_yok_p11`). Bekleme satırı ve tur defteri bu kipte YOK (I-P11b).
//   · P05 (sabit `FLAG_MS`) — turu SUNUCU açar (canlı işaret, BEKLIYOR);
//     oyuncunun tek kararı pencere içinde `{secim: "gir" | "birak"}`
//     (`POST /tur/:id/karar`). Pencere sonu = `gorunurDurum.pencereBitisMs`
//     (Server 528; istemci işaret anına süre eklemez).
//  Her iki kipte grafik: `SKFiyatGrafigi` (terminalin tek örneği, ≤ 4 Hz,
//  ekranda + öndeyken ister), turun sembolü.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1 · T14) ═════════════
//  TP/SL FİYATI, boyut, ücret, net — istemci hesaplamaz. Çizgiler (Server
//  528; renk Blok 535-a rol tablosu `SKTrainRolSunum`: ENTRY düz veri · TP kesik amber · SL noktalı zarar):
//   · P01 tur yokken: `GET /sefer/:id/onizleme` — ENTRY `canli.fiyat`, TP/SL
//     seçili katın `secenekler` fiyatı (kat eşitliğiyle SEÇİLİR, hesaplanmaz).
//     −/+ basışı istek ATMAZ; çizgi o an `secenekler`den değişir. Stop/hedef
//     net satırı (`plan`) yalnız cevabın `tpAtr/slAtr`ı seçimle aynıysa
//     çizilir (değilse sonraki tikte gelir). `canli`/`atr` null → OFFLINE
//     satırı, çizgi yok. Önizleme her istekte Server'da Binance'ten mum
//     çeker → yalnız ekran görünür + uygulama öndeyken, 5 sn'de bir. Uç
//     oyuncu başına 20/dk sınırlı (528-d1): 429 → tek satır, sıradaki tik.
//   · Süren turda: `TurDto.gorunurDurum` (`giris` · `tp` · `sl`; P05
//     işarette `baslangic` = girince SL'nin konacağı yer + işaret fiyatı).
//     Geri sayım `pencereBitisMs` (işaret) / `bitisMs` (P05 pozisyon) —
//     sunucunun anı; istemci saat toplamaz.
//  Kapanan turun brüt/ücret/net'i karnede (`SKKarne`, `sonuc`).
//
//  ═══ GÖRÜLDÜ (KARAR 42 d) ═════════════════════════════════════════════════
//  P05 penceresinde `GET /sefer/:id` işareti "görüldü" damgalar; kaçırılırsa
//  tur KACIRILDI_HATA olur. Bu görünümün tek isteği P01 önizlemesidir; sefer okuması
//  oynatıcının ritmidir ve o ritim yalnız ekran görünür + uygulama öndeyken
//  döner (`SKDersOynatici.tazelemeRitmi`).
//
//  ═══ OTURUM ═══════════════════════════════════════════════════════════════
//  Yerel seçim (P01 katları, hata satırı) sefer kimliğine bağlıdır: başka
//  sefer (başka hesap, yeni sefer) gelince düşer — eski hesabın seçimi kalmaz.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Kat seçimi `selectionChange` haptiği · tur aç / gir / bırak tuşu `action`
//  · işlem açıldıysa `tradeOpen` · 400 `error` — üçü oynatıcının `turAc`/`kararVer`inde
//  (Blok 535-a rol 4: tek profil `SKTrainRolSunum`)
//  çalar (burada çift çalmaz). KAPANDI `win`/`loss`, VOID/kaçırma `dismiss`
//  oynatıcının geçiş sesidir.
//

import SwiftUI

struct SKKalipTpSlTur: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .tpSlTur
    let baglam: SKKalipBaglami

    /// P01 seçimi (ızgaradaki SIRA, değer değil) — `nil` = sunucunun varsayılanı.
    @State private var tpSira: Int?
    @State private var slSira: Int?
    /// P11 seçimi: mum (`IVLER` öğesi) ve stop ızgarasındaki SIRA — `nil` = sunucunun varsayılanı (`IV` · `STOP_VARSAYILAN`).
    @State private var p11Iv: String?
    @State private var p11StopSira: Int?
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    /// P01 önizlemesi (Server 528) — `nil` = henüz gelmedi ya da düştü.
    @State private var onizleme: SKTrainP01OnizlemeDTO?
    @State private var onizlemeHatasi: SKTrainHatasi?
    /// Ekranda mı + uygulama önde mi (bildirim; `\.scenePhase` bu uygulamada hep `.background`).
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active

    /// Önizleme yoklama aralığı (her istek Server'da 500 mum çeker; sel yok).
    static let onizlemeAraligi: TimeInterval = 5

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if case .p01? = kip {
                p01CanliFiyat
            }
            if let s = grafikSembolu {
                SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: grafikAraligi, cizgiler: cizgiler,
                               dikeyler: p05Dikeyleri)
            }
            switch kip {
            case .p01(let izgara):
                // Brif 547: fikstür önizlemesi kartın YERİNE (ekranda tek P01 izi).
                #if DEBUG
                if SKP01Onizleme.acik { SKP01Onizleme() } else { p01Karti(izgara) }
                #else
                p01Karti(izgara)
                #endif
            case .p11(let kurulum):
                p11Karti(kurulum)
            case .p05:
                #if DEBUG
                if SKP05Onizleme.acik { SKP05Onizleme() } else { p05Karti }
                #else
                p05Karti
                #endif
            case nil: SKTpSlKipYok()
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            tpSira = nil
            slSira = nil
            p11Iv = nil
            p11StopSira = nil
            kararHatasi = nil
            onizleme = nil
            onizlemeHatasi = nil
        }
        .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, etkin: onizlemeEtkin)) { await onizlemeDongusu() }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            onde = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            onde = true
        }
    }

    // MARK: - P01 önizleme (Server 528)

    /// Önizleme sorulabilir mi: P01 · süren tur yok · sefer açık · ekranda · önde.
    private var onizlemeEtkin: Bool {
        guard case .p01? = kip, surenTur == nil, baglam.sefer.durum == .acik else { return false }
        return gorunur && onde
    }

    /// Kapı açıkken 5 sn'de bir (Server sınırı 20/dk'nın altında); 429'da tek satır +
    /// sıradaki tik; öteki hata sürdükçe `IstekGeriCekilme` ile seyrelir;
    /// hesap yok / modül kapalı / önizleme yok / sefer kapalı → biter.
    private func onizlemeDongusu() async {
        var deneme = 0
        while !Task.isCancelled, onizlemeEtkin {
            guard case .p01(let izgara)? = kip else { return }
            switch await onizlemeYukle(izgara) {
            case .dolu: deneme = 0
            case .kalici: return
            // 429 (20/dk): satır yazıldı; seyrelme döngüsü YOK — sıradaki fiyat tikinde (5 sn) bir kez.
            case .sinirli: deneme = 0
            case .bos, .hata: deneme += 1
            }
            let bekle = deneme == 0 ? Self.onizlemeAraligi : max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    private func onizlemeYukle(_ izgara: Izgara) async -> IstekGeriCekilme.Sonuc {
        guard SKTrainServisi.istenebilir else {
            onizleme = nil
            onizlemeHatasi = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
            return .kalici
        }
        do {
            let o = try await SKTrainServisi.ortak.onizleme(seferId: baglam.sefer.id,
                                                             tpAtr: izgara.degerler[tpSira ?? izgara.varsayilan],
                                                             slAtr: izgara.degerler[slSira ?? izgara.varsayilan])
            if Task.isCancelled { return .kalici }
            onizleme = o
            onizlemeHatasi = nil
            return .dolu
        } catch {
            if Task.isCancelled { return .kalici }
            // Düşen önizlemenin eski fiyatı ekranda kalmaz (bayat çizgi yok).
            onizleme = nil
            let h = SKTrainHatasi.sinifla(error)
            onizlemeHatasi = h
            switch h {
            case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return .kalici
            case .sinirli: return .sinirli
            default: return .hata
            }
        }
    }

    /// İki kat aynı ızgara adımı mı (sunucunun yankısıyla seçim karşılaştırması; fiyat hesabı değil).
    private static func ayniKat(_ a: Double, _ b: Double, adim: Double) -> Bool {
        abs(a - b) < adim / 1000
    }

    // MARK: - Kip (ders sabitlerinden)

    private enum Kip {
        /// Kaydırıcının ızgarası (sunucu sabiti MIN…MAX, ADIM) + varsayılanın sırası.
        case p01(Izgara)
        /// P11: stop ızgarası (`STOP_*`) + mum listesi (`IVLER`) + varsayılan mum (`IV`) + TP katı (`TP_KAT`, yalnız etiket).
        case p11(P11Kurulum)
        case p05
    }

    struct P11Kurulum: Equatable {
        let stop: Izgara
        let araliklar: [String]
        let varsayilanIv: String
        let tpKat: Double
    }

    struct Izgara: Equatable {
        let degerler: [Double]
        let varsayilan: Int
        /// Sunucu sabiti `TP_SL_ADIM` (kat eşitliğinin toleransı için).
        let adim: Double
    }

    private var kip: Kip? {
        let s = baglam.ders.sabitler
        if let enAz = s["TP_SL_MIN"]?.deger.sayi, let enCok = s["TP_SL_MAX"]?.deger.sayi,
           let adim = s["TP_SL_ADIM"]?.deger.sayi, adim > 0, enCok >= enAz {
            let d = Array(stride(from: enAz, through: enCok + adim / 1000, by: adim))
            let v = s["TP_SL_VARSAYILAN"]?.deger.sayi
            let i = v.flatMap { v in d.firstIndex { abs($0 - v) < adim / 1000 } } ?? 0
            return d.isEmpty ? nil : .p01(Izgara(degerler: d, varsayilan: i, adim: adim))
        }
        if let enAz = s["STOP_MIN"]?.deger.sayi, let enCok = s["STOP_MAX"]?.deger.sayi,
           let adim = s["STOP_ADIM"]?.deger.sayi, adim > 0, enCok >= enAz,
           let tpKat = s["TP_KAT"]?.deger.sayi, case .metin(let ivler) = s["IVLER"]?.deger ?? .yok {
            let d = Array(stride(from: enAz, through: enCok + adim / 1000, by: adim))
            let v = s["STOP_VARSAYILAN"]?.deger.sayi
            let i = v.flatMap { v in d.firstIndex { abs($0 - v) < adim / 1000 } } ?? 0
            // Mum listesi yalnız sunucunun dizesinden ("1m,15m"; gömülü liste yok); grafiğin tanıdığı aralıklar kalır.
            let a = ivler.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { SKTrainGrafikSunum.aralik($0) != nil }
            let iv: String? = { if case .metin(let x) = s["IV"]?.deger ?? .yok, a.contains(x) { return x }; return a.first }()
            guard !d.isEmpty, let iv else { return nil }
            return .p11(P11Kurulum(stop: Izgara(degerler: d, varsayilan: i, adim: adim), araliklar: a, varsayilanIv: iv, tpKat: tpKat))
        }
        if s["FLAG_MS"]?.deger.sayi != nil { return .p05 }
        return nil
    }

    /// Grafiğin mum aralığı: P11'de süren turun `iv`'si → oyuncunun seçtiği mum → `IV`; P01/P05 dersin `IV` sabiti (birebir).
    private var grafikAraligi: String? {
        guard case .p11(let k)? = kip else { return SKTrainGrafikSunum.aralik(baglam.ders.sabitler) }
        if let t = surenTur, let iv = SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iv { return SKTrainGrafikSunum.aralik(iv) }
        return SKTrainGrafikSunum.aralik(p11Iv ?? k.varsayilanIv)
    }

    // MARK: - Tur

    /// Sunucuda süren tur (BEKLIYOR · ACIK) — en çok bir.
    private var surenTur: SKTrainTurDTO? {
        baglam.sefer.turlar.last { $0.kalip == .tpSlTur && !$0.durum.bittiMi }
    }

    /// Grafik sembolü: süren turun sembolü; P01'de tur yokken dersin sembolü.
    private var grafikSembolu: String? {
        if let t = surenTur { return t.sembol }
        if case .metin(let s) = baglam.ders.sabitler["SEMBOL"]?.deger ?? .yok { return s }
        return nil
    }

    /// Yalnız sunucunun yazdığı fiyatlar (T14: `fiyat:` hep bir DTO alanı, işlem yok).
    /// Süren tur → `gorunurDurum`; yoksa (eski sunucu) dolum + işaret fiyatı.
    /// P01 tur yokken → önizlemenin canlı fiyatı + seçili katın `secenekler` fiyatı.
    private var cizgiler: [SKFiyatCizgisi] {
        typealias R = SKTrainRolSunum
        var c: [R.Cizgi] = []
        if let t = surenTur {
            let flag = isaret(t)?["flagP"].sayi
            if let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum) {
                // Blok 535-a: rol tablosu + P05 BIRAK hâli saf katmanda (`SKTrainRolSunum.tpSlCizgileri`).
                c = R.tpSlCizgileri(faz: g.faz, giris: g.giris, tp: g.tp, sl: g.sl,
                                    birak: g.iz?.decP, isaret: flag, baslangic: g.baslangic)
            } else if let d = t.dolumlar.first, let f = Double(d.fiyat) {
                c.append(R.seviyeCizgisi(.giris, f))
            } else if let f = flag {
                c = R.tpSlCizgileri(faz: "isaret", giris: nil, tp: nil, sl: nil, birak: nil, isaret: f, baslangic: nil)
            }
            return c.map(R.fiyatCizgisi)
        }
        guard case .p01(let izgara)? = kip, let o = onizleme else { return [] }
        if let f = o.canli?.fiyat {
            c.append(R.seviyeCizgisi(.giris, f))
        }
        let adim = izgara.adim
        let tpKat = izgara.degerler[tpSira ?? izgara.varsayilan]
        let slKat = izgara.degerler[slSira ?? izgara.varsayilan]
        if let f = o.secenekler?.tp.first(where: { Self.ayniKat($0.kat, tpKat, adim: adim) })?.fiyat {
            c.append(R.seviyeCizgisi(.tp, f))
        }
        if let f = o.secenekler?.sl.first(where: { Self.ayniKat($0.kat, slKat, adim: adim) })?.fiyat {
            c.append(R.seviyeCizgisi(.sl, f))
        }
        return c.map(R.fiyatCizgisi)
    }

    // MARK: - P01 · TP/SL ATR seçimi

    @ViewBuilder
    private func p01Karti(_ izgara: Izgara) -> some View {
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                // Brif 547 · 1.1: sefer izi (sunucunun hedefTur'u kadar daire).
                if !p01Izi.isEmpty {
                    SKP01TurIzi(izler: p01Izi)
                }
                if let t = surenTur {
                    acikTurSatirlari(t)
                    if let b = p01Bileti { SKP01BiletCubugu(bilet: b) }
                } else {
                    katSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), renk: SKTrainRolSunum.renk(.tp),
                              izgara: izgara, sira: tpSira ?? izgara.varsayilan) { tpSira = $0 }
                    katSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), renk: SKTrainRolSunum.renk(.sl),
                              izgara: izgara, sira: slSira ?? izgara.varsayilan) { slSira = $0 }
                    onizlemeSatirlari(izgara)
                    if let b = p01Bileti { SKP01BiletCubugu(bilet: b) }
                }
                // Brif 547 · 1.5: tuş metni saf tablodan (START ROUND n · ROUND n OPEN · m:ss · CAMPAIGN DONE · OFFLINE/CONNECTING).
                // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
                hataSatiri
                SKP01Tusu(tus: p01Tus, mesgul: mesgul) {
                    Task { await p01Ac(izgara) }
                }
            }
        }
        p01KarakterSatiri
    }

    // MARK: - P01 · görsel çekirdek (Brif 547 · `SKP01Parcalari`)

    /// 1.1 · kapanan turların sunucu netleri sırayla (yalnız KAPANDI; VOID izde yok) + süren tur.
    private var p01Izi: [SKP01Sunum.Iz] {
        guard let n = baglam.sefer.hedefTur else { return [] }
        let netler = baglam.sefer.turlar
            .filter { $0.kalip == .tpSlTur && $0.durum == .kapandi }
            .sorted { $0.sira < $1.sira }
            .compactMap(\.netP1x)
        return SKP01Sunum.turIzi(n: n, kapananNetler: netler, acikVar: surenTur != nil)
    }

    /// 1.6 · süren tur → `gorunurDurum` + canlı fiyat · tur öncesi → önizlemenin canlı fiyatı + seçili katın
    /// `secenekler`i (işaret yok) · yoksa son kapanan tur → `sonuc` + çıkış fiyatı.
    private var p01Bileti: SKP01Sunum.Bilet? {
        if let t = surenTur {
            let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum)
            return SKP01Sunum.bilet(giris: g?.giris, tp: g?.tp, sl: g?.sl, fiyat: g?.canli?.fiyat)
        }
        if baglam.sefer.durum == .acik, case .p01(let izgara)? = kip, let o = onizleme {
            let tpKat = izgara.degerler[tpSira ?? izgara.varsayilan]
            let slKat = izgara.degerler[slSira ?? izgara.varsayilan]
            return SKP01Sunum.bilet(giris: o.canli?.fiyat,
                                    tp: o.secenekler?.tp.first(where: { Self.ayniKat($0.kat, tpKat, adim: izgara.adim) })?.fiyat,
                                    sl: o.secenekler?.sl.first(where: { Self.ayniKat($0.kat, slKat, adim: izgara.adim) })?.fiyat,
                                    fiyat: nil)
        }
        guard let s = baglam.sefer.turlar.last(where: { $0.kalip == .tpSlTur && $0.durum == .kapandi })?.sonuc else { return nil }
        return SKP01Sunum.bilet(giris: s["entry"]?.sayi, tp: s["tp"]?.sayi, sl: s["sl"]?.sayi, fiyat: s["cikis"]?.sayi)
    }

    /// 1.5 · önizlemenin hâli → saf tablonun girdisi.
    private var p01Onizleme: SKP01Sunum.Onizleme {
        if let o = onizleme { return o.canli == nil || o.atr == nil ? .fiyatYok : .canli }
        switch onizlemeHatasi {
        case nil: return .bekleniyor
        case .sinirli?: return .sinirli
        case .modulKapali?, .hesapGerekli?, .bulunamadi?, .seferKapali?, .istekReddi?: return .kalici
        default: return .ulasilamadi
        }
    }

    private var p01Tus: SKP01Sunum.Tus { tpSlTus(p01Onizleme) }

    /// P01 ve P11'in tek tuş kurucusu (aynı kalıp, aynı söz; saf tablo `SKP01Sunum.tus`).
    private func tpSlTus(_ onizleme: SKP01Sunum.Onizleme) -> SKP01Sunum.Tus {
        let t = surenTur
        return SKP01Sunum.tus(seferAcik: baglam.sefer.durum == .acik, bitenTur: baglam.sefer.bitenTur,
                              hedefTur: baglam.sefer.hedefTur, acikTur: t != nil,
                              girisMs: t.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.girisMs },
                              onizleme: onizleme)
    }

    /// 1.4 · büyük canlı fiyat (pilot `.big.ekran` :85): sunucunun son taze fiyatı — süren turda `canli.fiyat`,
    /// tur öncesi önizlemenin `canli.fiyat`ı. Taze fiyat yoksa «—» soluk (OFFLINE uydurma sayı yok).
    private var p01CanliFiyat: some View {
        let f = surenTur.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum)?.canli?.fiyat }
            ?? (surenTur == nil ? onizleme?.canli?.fiyat : nil)
        return Text(verbatim: f.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—")
            .rdlYazi(.buyukDeger)
            .monospacedDigit()
            .foregroundStyle(f == nil ? Color.rdlSoluk : Color.rdlMetin)
            .skTekSatir()
    }

    /// Orkestra eki (543 K2) · pilot P01-T024:188-189 · :721-722: cümle gelmeden önce bekleyen `.karakter` satırı
    /// (KARAR 141 tek bileşen). Sefer açık ve sunucunun ara karnesinde cümle yokken; cümle gelince `SKKarne` çizer.
    @ViewBuilder
    private var p01KarakterSatiri: some View {
        if baglam.sefer.durum == .acik, (baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi.isEmpty ?? true,
           let n = baglam.sefer.hedefTur {
            let dil = AppLocale.paraDili
            SKKarakterSatiri(metin: AppLocale.t("sk.train.p01.karakter.bekliyor", SKSayi.sayi(Double(n), hane: 0, dil: dil))
                             + "\n" + AppLocale.t(n == 1 ? "sk.train.p01.karakter.sayacBir" : "sk.train.p01.karakter.sayac", SKSayi.sayi(Double(baglam.sefer.bitenTur), hane: 0, dil: dil),
                                                  SKSayi.sayi(Double(n), hane: 0, dil: dil)))
        }
    }

    /// TP ya da SL katı: − · değer · + (ızgaranın komşu değeri; uç değerde tuş kapalı).
    /// Etiket soluk (etiket rolü); TP/SL rengi değerde.
    private func katSatiri(etiket: String, renk: Color, izgara: Izgara, sira: Int, kilitli: Bool = false,
                           sec: @escaping (Int) -> Void) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            katTusu("minus", acik: sira > 0 && !mesgul && !kilitli) { sec(sira - 1) }
            Text(verbatim: Self.katMetni(izgara.degerler[sira]))
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(renk)
                .frame(minWidth: normalizeWidth(88))
                .skTekSatir()
            katTusu("plus", acik: sira < izgara.degerler.count - 1 && !mesgul && !kilitli) { sec(sira + 1) }
        }
    }

    private func katTusu(_ glif: String, acik: Bool, eylem: @escaping () -> Void) -> some View {
        // Blok 535-a d1: seçim tuşunun tek haptiği `selectionChange` — bileşenin basış haptiği kapalı (çift titreşim yok).
        SKAksiyonTusu(etiket: "", ikon: .yanda(glif), bicim: .tus(golge: 3), boy: .sabit(genislik: 44, yukseklik: 44), acik: acik,
                      basisHaptigi: false) {
            SFXManager.shared.haptic(.selectionChange)
            kararHatasi = nil
            eylem()
        }
    }

    /// Önizlemenin sunucu sayıları: stop · hedef (fiyat + net) · ATR. Plan yalnız
    /// cevabın katları seçimle aynıysa (−/+ sonrası sonraki tikte gelir).
    /// `canli`/`atr` null → tek OFFLINE satırı (uydurma sayı yok).
    @ViewBuilder
    private func onizlemeSatirlari(_ izgara: Izgara) -> some View {
        let dil = AppLocale.paraDili
        let adim = izgara.adim
        if let o = onizleme {
            if let p = o.plan {
                if Self.ayniKat(o.tpAtr, izgara.degerler[tpSira ?? izgara.varsayilan], adim: adim),
                   Self.ayniKat(o.slAtr, izgara.degerler[slSira ?? izgara.varsayilan], adim: adim) {
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"),
                                         deger: SKSanalDolar.fiyat(p.sl, dil: dil) + " · " + Self.pnl(p.stopNetP1x, dil),
                                         degerRengi: SKTrainRolSunum.renk(.sl))
                        SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"),
                                         deger: SKSanalDolar.fiyat(p.tp, dil: dil) + " · " + Self.pnl(p.hedefNetP1x, dil),
                                         degerRengi: SKTrainRolSunum.renk(.tp))
                        // Blok 534-c · iki olası çıkışın ücreti (giriş + çıkış dolumu, sunucunun) + plan.
                        SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", Self.dolar(p.ucretSlP1x))
                                         + " · " + AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), deger: "")
                        SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", Self.dolar(p.ucretTpP1x))
                                         + " · " + AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), deger: "")
                        SKTrainPlanSatirlari(rrBrut: p.rrBrut, rrNet: p.rrNet,
                                             basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x))
                    }
                }
            } else {
                SKYuzeyDurumu(metin: SKTrainHatasi.fiyatYok.metin, renk: .rdlZarar)
            }
            if let a = o.atr, let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSanalDolar.fiyat(a.deger, dil: dil))
            }
        } else if let h = onizlemeHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: .rdlSoluk)
        }
    }

    private func p01Ac(_ izgara: Izgara) async {
        guard !mesgul else { return }
        mesgul = true
        let karar: [String: SKHamJSON] = [
            "tpAtr": .sayi(izgara.degerler[tpSira ?? izgara.varsayilan]),
            "slAtr": .sayi(izgara.degerler[slSira ?? izgara.varsayilan]),
        ]
        kararHatasi = await baglam.turAc(karar)
        mesgul = false
    }

    // MARK: - P11 · mum + stop seçimi (I-P11a iskeleti; önizleme S-P11-2 ile)

    /// Kare 2 iskeleti: mum seçici (`IVLER`) · TP = `TP_KAT`R · stop satırı (`STOP_*`) · ÜCRET ÷ R + eşik «—» (önizleme
    /// gelene dek, ara hâl 1) · START (P01 tuş tablosu; önizleme yokken «LOADING», kapalı). Açık turda seçiciler kilitli
    /// (ara hâl 4) ve açık turun satırları P01'inki. Bekleme satırı ve tur defteri ÇİZİLMEZ (I-P11b, `SKP11Karnesi`).
    @ViewBuilder
    private func p11Karti(_ k: P11Kurulum) -> some View {
        let t = surenTur
        let kilitli = t != nil || mesgul
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: AppLocale.t("sk.train.p11.mum", value: "CANDLE"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    SKSegmentSecici(ogeler: k.araliklar.map { .init(deger: $0, ad: Self.p11MumAdi($0)) },
                                    secili: p11Iv ?? k.varsayilanIv, acik: !kilitli) {
                        p11Iv = $0
                        kararHatasi = nil
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(Text(verbatim: AppLocale.t("sk.train.p11.mum", value: "CANDLE")))
                    Spacer(minLength: 0)
                    Text(verbatim: AppLocale.t("sk.train.p11.tp2r", value: "TP = 2R"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
                if let t {
                    acikTurSatirlari(t)
                } else {
                    katSatiri(etiket: AppLocale.t("sk.train.p11.stopMesafesi", value: "STOP DISTANCE"),
                              renk: SKTrainRolSunum.renk(.sl), izgara: k.stop, sira: p11StopSira ?? k.stop.varsayilan,
                              kilitli: kilitli) { p11StopSira = $0 }
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.ucretR", value: "FEE ÷ R"), deger: "—")
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.esik", value: "NET TP NEEDS STOP ≥"), deger: "—")
                }
                hataSatiri
                SKP01Tusu(tus: p11Tus, mesgul: mesgul) {
                    Task { await p11Ac(k) }
                }
            }
        }
    }

    /// P01 tuş tablosu aynen (aynı kalıp, aynı söz): önizleme bağlanana dek `.bekleniyor` → «LOADING», kapalı.
    private var p11Tus: SKP01Sunum.Tus { tpSlTus(.bekleniyor) }

    private func p11Ac(_ k: P11Kurulum) async {
        guard !mesgul, surenTur == nil else { return }
        mesgul = true
        kararHatasi = await baglam.turAc(SKTrainP11Istek.turKarari(iv: p11Iv ?? k.varsayilanIv,
                                                                  slAtr: k.stop.degerler[p11StopSira ?? k.stop.varsayilan]))
        mesgul = false
    }

    // MARK: - P05 · işaret penceresi

    /// Brif 546 · P05 kipinin durumu (saf tablo `SKP05Sunum`): faz · OFFLINE · rozet · kilitli tuş.
    private struct P05Hali {
        let faz: SKP05Sunum.Faz?
        let gorunur: SKTrainTpSlGorunurDurumu?
        let cevrimdisi: Bool
        let rozet: SKP05Sunum.Rozet
        let tus: SKP05Sunum.Tus?
    }

    private var p05Hali: P05Hali {
        let t = surenTur
        let g = t.flatMap { SKTrainTpSlGorunurDurumu($0.gorunurDurum) }
        // Eski sunucu fazı yazmıyorsa turun durumu söyler (BEKLIYOR = işaret penceresi).
        let faz: SKP05Sunum.Faz? = t.map { SKP05Sunum.faz(g?.faz) ?? ($0.durum == .bekliyor ? .isaret : .pozisyon) }
        let cd = SKP05Sunum.cevrimdisi(faz: faz, olcerVar: baglam.sefer.p05Olcer != nil, canliVar: g?.canli != nil)
        let acik = baglam.sefer.durum == .acik
        // I-P09c d1 (D2): tanınmayan yön «long» sayılmaz — işaretin yönüne düşer.
        let long = g.flatMap { $0.yon == .bilinmeyen ? nil : $0.yon == .long } ?? t.flatMap(isaret).map { ($0["dir"].sayi ?? 0) > 0 } ?? true
        return P05Hali(faz: faz, gorunur: g, cevrimdisi: cd,
                       rozet: SKP05Sunum.rozet(seferAcik: acik, faz: faz, cevrimdisi: cd, long: long, sembol: t?.sembol ?? ""),
                       tus: SKP05Sunum.tus(seferAcik: acik, faz: faz, cevrimdisi: cd, bitisMs: g?.bitisMs))
    }

    @ViewBuilder
    private var p05Karti: some View {
        let h = p05Hali
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: h.rozet.gorunum) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                if let t = surenTur, t.durum == .bekliyor, let i = isaret(t) {
                    isaretSatirlari(t, i, kilitli: h.cevrimdisi)
                } else if let t = surenTur {
                    acikTurSatirlari(t)
                } else {
                    bekliyorSatiri
                    SKP05Olcerleri(olcerler: olcerler, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler))
                }
                if let iz = canliIz(h.gorunur) {
                    SKP05Izi(iz: iz)
                }
                // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
                hataSatiri
                if let tus = h.tus, tus != .karar {
                    SKP05KilitliTus(tus: tus)
                }
            }
        }
        p05KarakterSatiri
        if let son = sonKapananP05 {
            SKP05Tekrar(tur: son, aralik: SKTrainGrafikSunum.aralik(baglam.ders.sabitler))
        } else if baglam.sefer.durum == .acik {
            SKP05TekrarBos()
        }
    }

    /// 5.1 · sunucunun ölçeri, dersin `SYMS` sırasıyla (null = OFFLINE, satırlar «—»).
    private var olcerler: [SKP05Sunum.Olcer] {
        let semboller: [String]
        if case .metin(let s) = baglam.ders.sabitler["SYMS"]?.deger ?? .yok {
            semboller = s.split(separator: ",").map { SKTerminalBeslemeSaati.temizle(String($0)) }
        } else {
            semboller = (baglam.sefer.p05Olcer ?? []).map { SKTerminalBeslemeSaati.temizle($0.sembol) }
        }
        return SKP05Sunum.olcerler(semboller: semboller, satirlar: baglam.sefer.p05Olcer?.map {
            (sembol: SKTerminalBeslemeSaati.temizle($0.sembol), hareketAtr: $0.hareketAtr, oran: $0.oran,
             esikteMi: $0.esikteMi, ust: $0.ust)
        })
    }

    /// 5.4 · süren turun izi: sunucunun `iz` noktaları + canlı fiyat; ATR etiketleri `simdiGirersen`den.
    private func canliIz(_ g: SKTrainTpSlGorunurDurumu?) -> SKP05Sunum.Iz? {
        // I-P09c d1 (D2): tanınmayan yönde iz çizilmez (yön tahmin edilmez).
        guard let g, let iz = g.iz, g.yon != .bilinmeyen else { return nil }
        return SKP05Sunum.canliIz(long: g.yon == .long, origin: iz.origin, flagP: iz.flagP, simdi: g.canli?.fiyat,
                                  decP: iz.decP, enIyiP: iz.enIyiP, isaretteAtr: g.canli?.simdiGirersen?.stopIsaretteAtr,
                                  simdiAtr: g.canli?.simdiGirersen?.stopATR)
    }

    /// 5.3 · süren P05 turunda işaret ve karar anları (`SKP05Parcalari` › `SKTrainDikeyi.p05`); P01'de yok.
    private var p05Dikeyleri: [SKTrainDikeyi] {
        guard case .p05? = kip, let t = surenTur else { return [] }
        return SKTrainDikeyi.p05(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.iz,
                                 aralikSn: SKTrainGrafikSunum.aralik(baglam.ders.sabitler).flatMap(SKTrainGrafikSunum.aralikSaniye))
    }

    /// 5.7 · K4: son kapanan P05 turu (tekrar + statik iz).
    private var sonKapananP05: SKTrainTurDTO? {
        baglam.sefer.turlar.last {
            $0.kalip == .tpSlTur && $0.durum.bittiMi && $0.sonuc?["ders"]?.metinDegeri == "P05"
                && $0.sonuc?["originT"]?.sayi != nil && $0.sonuc?["exitT"]?.sayi != nil
        }
    }

    /// Orkestra eki (543 K2) · pilot P05-T030:693: cümle gelmeden önce bekleyen `.karakter` satırı (KARAR 141
    /// tek bileşen). Sefer açık ve sunucunun ara karnesinde cümle yokken; cümle gelince `SKKarne` çizer.
    @ViewBuilder
    private var p05KarakterSatiri: some View {
        if baglam.sefer.durum == .acik, ((baglam.sefer.karne ?? baglam.sefer.araKarne)?["cumle"]?.dizi ?? []).isEmpty,
           let n = baglam.ders.sabitler["NEED"]?.deger.sayi {
            SKKarakterSatiri(metin: AppLocale.t(n == 1 ? "sk.train.p05.karakter.bekliyorBir" : "sk.train.p05.karakter.bekliyor",
                                                SKSayi.sayi(n, hane: 0, dil: AppLocale.paraDili)))
        }
    }

    private func isaretSatirlari(_ t: SKTrainTurDTO, _ i: SKHamJSON, kilitli: Bool) -> some View {
        let long = (i["dir"].sayi ?? 0) > 0
        let dil = AppLocale.paraDili
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(long: long)
                Text(verbatim: t.sembol)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                if let bitis = Self.an(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.pencereBitisMs) {
                    Text(AppLocale.t("sk.train.p02.kesme", value: "ENTRY LIMIT"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    TimelineView(CountdownSchedule(deadline: bitis)) { an in
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: an.date))
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))
                            .skTekSatir()
                    }
                }
            }
            if let f = i["flagP"].sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.kapanis", value: "SIGNAL CLOSE"),
                                 deger: SKSanalDolar.fiyat(f, dil: dil))
            }
            if let olcu = i["atr"].sayi, let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSanalDolar.fiyat(olcu, dil: dil))
            }
            // Blok 534-c · şimdi girersen (sunucunun ölçüsü); taze fiyat yoksa OFFLINE.
            if let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum), g.canli == nil || g.canli?.simdiGirersen != nil {
                SKTrainGirisGecikmesiSatirlari(simdi: g.canli?.simdiGirersen)
            }
            // Brif 546 · 5.6: taze fiyat yoksa karar tuşları yerine kilitli «OFFLINE · PAUSED» (pilot `kilitHTML`).
            if !kilitli {
            HStack(spacing: normalizeWidth(8)) {
                SKAksiyonTusu(etiket: long ? AppLocale.t("sk.m3.piyasa.bilet.longAc", value: "OPEN LONG")
                                           : AppLocale.t("sk.m3.piyasa.bilet.shortAc", value: "OPEN SHORT"),
                              ikon: .yanda(long ? "arrow.up" : "arrow.down"), renk: long ? .rdlVeri : .rdlZarar,
                              bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                    Task { await p05Karar(t, Self.gir) }
                }
                SKAksiyonTusu(etiket: AppLocale.t("common.skip", value: "Skip").buyukHarf(.dil),
                              renk: .rdlSoluk, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul, basisHaptigi: false) {
                    Task { await p05Karar(t, Self.birak) }
                }
            }
            }
        }
    }

    private func p05Karar(_ t: SKTrainTurDTO, _ secim: String) async {
        guard !mesgul else { return }
        mesgul = true
        kararHatasi = await baglam.kararVer(t.id, ["secim": .metin(secim)])
        mesgul = false
    }

    /// İşaret yokken: sıradaki 15m kapanışa kalan (sunucunun mum takvimi).
    private var bekliyorSatiri: some View {
        HStack(spacing: normalizeWidth(8)) {
            SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"))
            Spacer(minLength: 0)
            if let siradaki = SKM3Istemci.an(baglam.sefer.siradakiTur) {
                TimelineView(CountdownSchedule(deadline: siradaki)) { an in
                    Text(verbatim: SKM3Bicim.kalan(siradaki, simdi: an.date))
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: siradaki.timeIntervalSince(an.date)))
                        .skTekSatir()
                }
            }
        }
    }

    // MARK: - Ortak: açık tur

    /// Açık tur: yön · sembol · seçilen katlar (`karar`) · giriş dolumu
    /// (fiyat · adet · ücret) — hepsi sunucunun yazdığı sayı.
    private func acikTurSatirlari(_ t: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let long = isaret(t).map { ($0["dir"].sayi ?? 0) > 0 } ?? true
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(8)) {
                yonRozeti(long: long)
                Text(verbatim: t.sembol)
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.rdlMetin)
                    .skTekSatir()
                Spacer(minLength: 0)
                // P05 pozisyon/bırak: süre sonu sunucunun `bitisMs`i (P01'de null → yok).
                if let bitis = Self.an(SKTrainTpSlGorunurDurumu(t.gorunurDurum)?.bitisMs) {
                    TimelineView(CountdownSchedule(deadline: bitis)) { an in
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: an.date))
                            .rdlYazi(.satirMetni)
                            .monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: bitis.timeIntervalSince(an.date)))
                            .skTekSatir()
                    }
                }
            }
            if let k = t.karar["tpAtr"]?.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), deger: Self.katMetni(k),
                                 degerRengi: SKTrainRolSunum.renk(.tp))
            }
            if let k = t.karar["slAtr"]?.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), deger: Self.katMetni(k),
                                 degerRengi: SKTrainRolSunum.renk(.sl))
            }
            if let olcu = (t.karar["atr"]?.sayi ?? isaret(t)?["atr"].sayi),
               let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSanalDolar.fiyat(olcu, dil: dil))
            }
            if let giris = t.dolumlar.first {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                                 deger: Double(giris.fiyat).map { SKSanalDolar.fiyat($0, dil: dil) } ?? giris.fiyat,
                                 degerRengi: SKTrainRolSunum.renk(.giris))
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: giris.adetMetni)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", Self.dolar(giris.ucretP1x)), deger: "")
            }
            // Blok 534-c · kilitli plan + son taze fiyatla CANLI SONUÇ (taze fiyat yoksa OFFLINE).
            if let g = SKTrainTpSlGorunurDurumu(t.gorunurDurum) {
                if let p = g.plan {
                    SKTrainPlanSatirlari(rrBrut: p.rrBrut, rrNet: p.rrNet, basaBas: (p.basaBas.d, p.basaBas.p, p.basaBas.x))
                }
                if g.canli == nil || g.canli?.acik != nil {
                    SKTrainCanliSonucSatirlari(acik: g.canli?.acik)
                }
                // Blok 534-d1 · D2: bırakınca karar fiyatından lehte hareket, ATR katı (Server `canli.birakSonrasiAtr`,
                // pilot P05-T030:652 «AFTER YOU LET GO»); grafikteki BIRAK çizgisinin sözü. Taze fiyat yoksa üstte OFFLINE.
                if g.faz == "birak", let a = g.canli?.birakSonrasiAtr {
                    SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.birakSonrasi", value: "AFTER YOU LET GO"),
                                     deger: SKSayi.carpan(a, dil: dil, hane: 2...2) + " ATR", degerRengi: skParaYonRengi(a))
                }
            }
        }
    }

    // MARK: - Parçalar

    private var rozet: SKRozet? {
        guard baglam.sefer.durum == .acik, let t = surenTur else { return nil }
        return t.durum == .bekliyor
            ? SKRozet(metin: AppLocale.t("sk.train.durum.bekliyor", value: "WAITING"), renk: .rdlAmber, nokta: true)
            : SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN"), renk: .rdlVeri, nokta: true)
    }

    @ViewBuilder
    private var hataSatiri: some View {
        if let h = kararHatasi {
            SKYuzeyDurumu(metin: h.metin, renk: h.kararReddi ? .rdlZarar : .rdlSoluk)
        }
    }

    private func yonRozeti(long: Bool) -> some View {
        SKRozet(metin: long ? AppLocale.t("sk.terminal.long", value: "LONG") : AppLocale.t("sk.terminal.short", value: "SHORT"),
                renk: long ? .rdlVeri : .rdlZarar, bicim: .dolgu)
    }

    /// P05 işareti — sunucunun kurduğu karar (`karar.isaret`).
    private func isaret(_ t: SKTrainTurDTO) -> SKHamJSON? {
        guard let i = t.karar["isaret"], case .nesne = i else { return nil }
        return i
    }

    /// Sunucunun ms anı → `Date` (birim çevirisi; toplama yok).
    private static func an(_ ms: Double?) -> Date? {
        ms.map { Date(timeIntervalSince1970: $0 / 1000) }
    }

    /// P05 karar değerleri (Server `P05OyuncuKarariSemasi`).
    private static let gir = "gir"
    private static let birak = "birak"

    // MARK: - Biçim (birim çevirisi; hesap yok)

    /// P11 mum düğmesinin adı — Server kataloğu `train:p11.mum.<iv>` (TR «1DK · 15DK», KARAR 58 d). Listenin kendisi
    /// sunucunun `IVLER`inden; adı katalogda olmayan aralık «—» (KARAR 149 güvenlik ağı, uydurma ad yok).
    static func p11MumAdi(_ iv: String) -> String {
        switch iv {
        case "1m": return AppLocale.t("sk.train.p11.mum.1m", value: "1M")
        case "15m": return AppLocale.t("sk.train.p11.mum.15m", value: "15M")
        default: return "—"
        }
    }

    /// ATR katı — EN "1.25x ATR" · TR "1,25x ATR" (KARAR 62 kat biçimi).
    private static func katMetni(_ k: Double) -> String {
        SKSayi.carpan(k, dil: AppLocale.paraDili) + " ATR"
    }

    /// Defter sayısı cent'tir; `SKSanalDolar` $ alır (o dosyanın kuralı: "÷100 çağıranda").
    private static func dolar(_ sent: Int) -> String {
        SKSanalDolar.metin(Double(sent) / 100, dil: AppLocale.paraDili)
    }

    private static func pnl(_ sent: Int, _ dil: SKParaDili) -> String {
        SKSanalDolar.pnl(Double(sent) / 100, dil: dil)
    }

}

/// Önizleme görevinin kimliği: sefer değişince ya da kapı açılıp kapanınca yeniden kurulur.
private struct OnizlemeAnahtari: Equatable {
    let sefer: String
    let etkin: Bool
}

/// Ders sabitleri kalıbın iki kipinden birini söylemiyorsa: tek dürüst satır.
private struct SKTpSlKipYok: View {
    var body: some View {
        SKYuzeyDurumu(metin: "No lesson is open to play.", dilAnahtari: "sk.train.kok.kapali")
    }
}
