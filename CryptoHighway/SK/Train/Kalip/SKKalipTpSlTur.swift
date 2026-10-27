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
//   · P05 (sabit `FLAG_MS`) — turu SUNUCU açar (canlı işaret, BEKLIYOR);
//     oyuncunun tek kararı pencere içinde `{secim: "gir" | "birak"}`
//     (`POST /tur/:id/karar`). Pencere sonu = işaret anı + `FLAG_MS` (iki
//     sunucu sayısı; saat çevirisi, para değil).
//  Her iki kipte grafik: `SKFiyatGrafigi` (terminalin tek örneği, ≤ 4 Hz,
//  ekranda + öndeyken ister), turun sembolü.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ═══════════════════
//  TP/SL FİYATI, boyut, ücret, net — istemci hesaplamaz. Server bugün
//  tp-sl-tur için `gorunurDurum` vermiyor ve P01 için tur öncesi önizleme
//  ucu yok: TP/SL fiyat çizgisi ancak giriş ± kat × ATR hesabıyla çizilirdi
//  → ÇİZİLMEZ (uydurma çizgi yok). Grafikte yalnız sunucunun yazdığı sayı
//  durur: ENTRY (dolum fiyatı) ve P05 işaret fiyatı. Kapanan turun TP/SL'si,
//  brüt/ücret/net'i karnede (`SKKarne`, `sonuc`). Çizgiler Server
//  `gorunurDurum` (tp · sl · giriş) gelince eklenir — rapor 527.
//
//  ═══ GÖRÜLDÜ (KARAR 42 d) ═════════════════════════════════════════════════
//  P05 penceresinde `GET /sefer/:id` işareti "görüldü" damgalar; kaçırılırsa
//  tur KACIRILDI_HATA olur. Bu görünüm kendi isteğini atmaz; sefer okuması
//  oynatıcının ritmidir ve o ritim yalnız ekran görünür + uygulama öndeyken
//  döner (`SKDersOynatici.tazelemeRitmi`).
//
//  ═══ OTURUM ═══════════════════════════════════════════════════════════════
//  Yerel seçim (P01 katları, hata satırı) sefer kimliğine bağlıdır: başka
//  sefer (başka hesap, yeni sefer) gelince düşer — eski hesabın seçimi kalmaz.
//
//  ═══ SES (plan §3.3) ══════════════════════════════════════════════════════
//  Kat seçimi `selectionChange` haptiği · tur aç / gir / bırak tuşu `action`
//  · kabul `tradeOpen` · 400 `error` — üçü oynatıcının `turAc`/`kararVer`inde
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
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?

    init(baglam: SKKalipBaglami) {
        self.baglam = baglam
    }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            if let s = grafikSembolu {
                SKFiyatGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), cizgiler: cizgiler)
            }
            switch kip {
            case .p01(let izgara): p01Karti(izgara)
            case .p05: p05Karti
            case nil: SKTpSlKipYok()
            }
        }
        .onChange(of: baglam.sefer.id) { _, _ in
            tpSira = nil
            slSira = nil
            kararHatasi = nil
        }
    }

    // MARK: - Kip (ders sabitlerinden)

    private enum Kip {
        /// Kaydırıcının ızgarası (sunucu sabiti MIN…MAX, ADIM) + varsayılanın sırası.
        case p01(Izgara)
        case p05
    }

    struct Izgara: Equatable {
        let degerler: [Double]
        let varsayilan: Int
    }

    private var kip: Kip? {
        let s = baglam.ders.sabitler
        if let enAz = s["TP_SL_MIN"]?.deger.sayi, let enCok = s["TP_SL_MAX"]?.deger.sayi,
           let adim = s["TP_SL_ADIM"]?.deger.sayi, adim > 0, enCok >= enAz {
            let d = Array(stride(from: enAz, through: enCok + adim / 1000, by: adim))
            let v = s["TP_SL_VARSAYILAN"]?.deger.sayi
            let i = v.flatMap { v in d.firstIndex { abs($0 - v) < adim / 1000 } } ?? 0
            return d.isEmpty ? nil : .p01(Izgara(degerler: d, varsayilan: i))
        }
        if s["FLAG_MS"]?.deger.sayi != nil { return .p05 }
        return nil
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

    /// Yalnız sunucunun yazdığı fiyatlar: giriş dolumu · P05 işaret fiyatı.
    private var cizgiler: [SKFiyatCizgisi] {
        guard let t = surenTur else { return [] }
        var c: [SKFiyatCizgisi] = []
        if let g = t.dolumlar.first, let f = Double(g.fiyat) {
            c.append(SKFiyatCizgisi(id: "train.entry", fiyat: f, renkHex: SKTemaHex.amber, stil: .duz,
                                    baslik: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY")))
        } else if let f = isaret(t)?["flagP"].sayi {
            c.append(SKFiyatCizgisi(id: "train.flag", fiyat: f, renkHex: SKTemaHex.amber, stil: .kesik,
                                    baslik: AppLocale.t("sk.train.p02.kural.kapanis", value: "SIGNAL CLOSE")))
        }
        return c
    }

    // MARK: - P01 · TP/SL ATR seçimi

    private func p01Karti(_ izgara: Izgara) -> some View {
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                if let t = surenTur {
                    acikTurSatirlari(t)
                } else {
                    katSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), renk: .rdlVeri,
                              izgara: izgara, sira: tpSira ?? izgara.varsayilan) { tpSira = $0 }
                    katSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), renk: .rdlZarar,
                              izgara: izgara, sira: slSira ?? izgara.varsayilan) { slSira = $0 }
                    SKAksiyonTusu(etiket: AppLocale.t("sk.m3.piyasa.bilet.longAc", value: "OPEN LONG"),
                                  ikon: .yanda("arrow.up"), renk: .rdlVeri,
                                  bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44),
                                  acik: !mesgul && baglam.sefer.durum == .acik) {
                        Task { await p01Ac(izgara) }
                    }
                }
                hataSatiri
            }
        }
    }

    /// TP ya da SL katı: − · değer · + (ızgaranın komşu değeri; uç değerde tuş kapalı).
    private func katSatiri(etiket: String, renk: Color, izgara: Izgara, sira: Int,
                           sec: @escaping (Int) -> Void) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Text(etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(renk)
                .skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            katTusu("minus", acik: sira > 0 && !mesgul) { sec(sira - 1) }
            Text(verbatim: Self.katMetni(izgara.degerler[sira]))
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .frame(minWidth: normalizeWidth(88))
                .skTekSatir()
            katTusu("plus", acik: sira < izgara.degerler.count - 1 && !mesgul) { sec(sira + 1) }
        }
    }

    private func katTusu(_ ikon: String, acik: Bool, eylem: @escaping () -> Void) -> some View {
        Button {
            SFXManager.shared.haptic(.selectionChange)
            kararHatasi = nil
            eylem()
        } label: {
            Image(systemName: ikon)
                .font(.system(size: normalize(14), weight: .bold))
                .foregroundStyle(acik ? Color.rdlMetin : Color.rdlSoluk)
                .frame(width: normalize(36), height: normalize(36))
                .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(Color.rdlCizgi))
        }
        .buttonStyle(.plain)
        .disabled(!acik)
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

    // MARK: - P05 · işaret penceresi

    @ViewBuilder
    private var p05Karti: some View {
        SKYuzeyKarti(bilgi: SKDersOynatici.bilgiKimligi(baglam.ders.id), rozet: rozet) {
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                if let t = surenTur, t.durum == .bekliyor, let i = isaret(t) {
                    isaretSatirlari(t, i)
                } else if let t = surenTur {
                    acikTurSatirlari(t)
                } else {
                    bekliyorSatiri
                }
                hataSatiri
            }
        }
    }

    private func isaretSatirlari(_ t: SKTrainTurDTO, _ i: SKHamJSON) -> some View {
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
                if let bitis = pencereBitisi(i) {
                    Text(AppLocale.t("sk.train.p02.kesme", value: "ENTRY LIMIT"))
                        .rdlYazi(.etiket)
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                    TimelineView(CountdownSchedule(deadline: bitis)) { an in
                        Text(verbatim: SKM3Bicim.kalan(bitis, simdi: an.date))
                            .rdlYazi(.buyukDeger)
                            .monospacedDigit()
                            .foregroundStyle(bitis.timeIntervalSince(an.date) > 60 ? Color.rdlMetin : Color.rdlAmber)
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
            HStack(spacing: normalizeWidth(8)) {
                SKAksiyonTusu(etiket: long ? AppLocale.t("sk.m3.piyasa.bilet.longAc", value: "OPEN LONG")
                                           : AppLocale.t("sk.m3.piyasa.bilet.shortAc", value: "OPEN SHORT"),
                              ikon: .yanda(long ? "arrow.up" : "arrow.down"), renk: long ? .rdlVeri : .rdlZarar,
                              bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {
                    Task { await p05Karar(t, "gir") }
                }
                SKAksiyonTusu(etiket: AppLocale.t("common.skip", value: "Skip").buyukHarf(.dil),
                              renk: .rdlSoluk, bicim: .tus(golge: 4), boy: .esnek(asgariYukseklik: 44), acik: !mesgul) {
                    Task { await p05Karar(t, "birak") }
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
                        .foregroundStyle(Color.rdlSoluk)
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
            }
            if let k = t.karar["tpAtr"]?.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.tp", value: "TAKE-PROFIT"), deger: Self.katMetni(k),
                                 degerRengi: .rdlVeri)
            }
            if let k = t.karar["slAtr"]?.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.sl", value: "STOP-LOSS"), deger: Self.katMetni(k),
                                 degerRengi: .rdlZarar)
            }
            if let olcu = (t.karar["atr"]?.sayi ?? isaret(t)?["atr"].sayi),
               let n = baglam.ders.sabitler["ATRN"]?.deger.sayi {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p02.kural.atr", SKSayi.sayi(n, hane: 0, dil: dil)),
                                 deger: SKSanalDolar.fiyat(olcu, dil: dil))
            }
            if let giris = t.dolumlar.first {
                SKKotasyonSatiri(etiket: AppLocale.t("sk.m3.piyasa.grafik.giris", value: "ENTRY"),
                                 deger: Double(giris.fiyat).map { SKSanalDolar.fiyat($0, dil: dil) } ?? giris.fiyat)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.terminal.k.size", value: "Size").buyukHarf(.dil), deger: giris.adet)
                SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.ucret", Self.dolar(giris.ucretP1x)), deger: "")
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
            SKYuzeyDurumu(metin: h.metin, renk: h == .gecersizKarar ? .rdlZarar : .rdlSoluk)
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

    /// Pencere sonu = işaret anı + ders sabiti `FLAG_MS` (iki sunucu sayısı; ms → an).
    private func pencereBitisi(_ i: SKHamJSON) -> Date? {
        guard let an = i["flagT"].sayi, let pencere = baglam.ders.sabitler["FLAG_MS"]?.deger.sayi else { return nil }
        return Date(timeIntervalSince1970: (an + pencere) / 1000)
    }

    // MARK: - Biçim (birim çevirisi; hesap yok)

    /// ATR katı — EN "1.25x ATR" · TR "1,25x ATR" (KARAR 62 kat biçimi).
    private static func katMetni(_ k: Double) -> String {
        SKSayi.carpan(k, dil: AppLocale.paraDili) + " ATR"
    }

    /// Defter sayısı cent'tir; `SKSanalDolar` $ alır (o dosyanın kuralı: "÷100 çağıranda").
    private static func dolar(_ sent: Int) -> String {
        SKSanalDolar.metin(Double(sent) / 100, dil: AppLocale.paraDili)
    }
}

/// Ders sabitleri kalıbın iki kipinden birini söylemiyorsa: tek dürüst satır.
private struct SKTpSlKipYok: View {
    var body: some View {
        SKYuzeyDurumu(metin: "No lesson is open to play.", dilAnahtari: "sk.train.kok.kapali")
    }
}
