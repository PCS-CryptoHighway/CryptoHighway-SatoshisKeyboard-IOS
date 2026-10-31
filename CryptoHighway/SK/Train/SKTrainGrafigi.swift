//
//  SKTrainGrafigi.swift
//  CryptoHighway · Satoshi's Keyboard · Train kalıp grafiği (R3 · Blok 544)
//
//  ═══ NE (R3-PLAN (b) · KARAR 142) ═══════════════════════════════════════════
//  Train kalıplarında grafik DERSİN ARALIĞINDA MUMDUR: aralık dersin `IV`
//  sabitinden (sunucunun ders detayı; P01/P02/P03/P05 15m, P04 5m — burada
//  yazılı değil). Motor `TradingChart` `.mum` (LightweightCharts
//  CandlestickSeries): yükselen `veri`, düşen `zarar`, fitil + gövde. İsteğe
//  bağlı hacim şeridi (P03; ayrı ölçek, ortalama = sunucunun sayısı) ve bant
//  katmanı (P03/P04 bölge dolgusu; SwiftUI, fiyat↔y grafik motorunun ölçeği).
//  Terminal `SKFiyatGrafigi` ve CH 1.3 grafikleri DEĞİŞMEZ (`.alan` varsayılan).
//
//  ═══ VERİ ════════════════════════════════════════════════════════════════
//  Açılışta `GET /market/klines?symbol&interval=IV&limit=40` (kapanmış mumlar +
//  oluşan mum, hacimli; pilot `_canli.js` 39 + 1). Canlı tik (terminalin aynı
//  ≤ 4 Hz `throttle`'ı, yeni zamanlayıcı YOK) son mumun kapanışını/fitilini
//  günceller. Tik yeni aralığa düşünce oluşan mum açılır VE geçmiş yeniden
//  istenir: kapanan mum sunucunun kesin değerine (hacim dahil) oturur.
//  Oluşan mumun hacmi tikten uydurulmaz: sunucunun son okumasıdır.
//
//  ═══ DÜRÜSTLÜK (KARAR 97 aynen) ═══════════════════════════════════════════
//  OFFLINE: son görülen mumlar + hacim + bantlar SOLUK, üstte fiyat + yaş
//  satırı (`SKGrafikCanlilikKatmani`, terminalin aynı yaprağı). Geçmiş yoksa
//  grafik boş, tek satır. Dersin `IV`'si yoksa istek KURULMAZ («kaynak yok»).
//
//  ═══ ÖLÇEK ═══════════════════════════════════════════════════════════════
//  Fiyat ekseni dikey sürüklemesi Train'de kapalı (`fiyatEkseniOlceklenir:
//  false`, sk-lwc-dikey cb4a98ff; `lwc_dikey_guard` L6) — bu sarmalayıcı
//  bayrağı çağırana açmaz.
//

import Combine
import FirebaseAuth
import SwiftUI

// MARK: - Bant (P03/P04 dolgu katmanı)

/// Grafikte iki fiyat arasında dolgu. Renk TEMADAN (`SKTemaHex`) gelir.
struct SKTrainBandi: Equatable, Identifiable {
    let id: String
    let ust: Double
    let alt: Double
    let renkHex: String
    /// Dolgu opaklığı (pilot: aralık .09, sonuçlanmış bölge .10).
    let dolguOpakligi: Double
}

// MARK: - Görünüm

struct SKTrainGrafigi: View {
    let sembol: String
    /// Dersin `IV` sabiti (`SKTrainGrafikSunum.aralik(_:)`); `nil` = kaynak yok.
    let aralik: String?
    var cizgiler: [SKFiyatCizgisi] = []
    var bantlar: [SKTrainBandi] = []
    /// Hacim şeridi açık mı (P03).
    var hacim = false
    /// Sunucunun ortalama hacmi (P03 `karar.ortHacim`); çizgi yalnız bununla.
    var ortalamaHacim: Double? = nil
    /// P04 sürükle-çiz: dokunuş → fiyat (`SKKalipBolge` kendi örneğini verir).
    var cevirici: SKGrafikCevirici? = nil

    @State private var mumlar: [Candle] = []
    @State private var gorunur = false
    /// ⚠ `\.scenePhase` bu uygulamada hep `.background` döner — bildirim okunur.
    @State private var onde = UIApplication.shared.applicationState == .active
    @State private var yuklemeNotu: SKTerminalHatasi?
    @State private var yukluAnahtar = ""
    @State private var uyandirma = 0
    @State private var sonSoket: RealTimeService.State = RealTimeCenter.shared.service.statePublisher.value
    /// Ö1 (sk-acilis-perf): grafik görünür olduğu turdan SONRAKİ turda kurulur.
    @State private var grafikHazir = false
    @State private var cizimYok = false
    @State private var cevrimdisi = false
    /// Bant katmanı için kendi çeviricisi (çağıran vermediyse).
    @State private var kendiCevirici = SKGrafikCevirici()
    /// Bant kimliği → grafikteki dikey konum (üst y, yükseklik).
    @State private var bantKonumlari: [String: SKTrainGrafikSunum.Konum] = [:]
    @State private var eksenGenisligi: CGFloat = 0

    /// Pilot `_canli.js` / P03 `drawChart`: kapanmış 39 + oluşan 1.
    static let mumSayisi = 40

    private var etkin: Bool { gorunur && onde }
    private var anahtar: String { "\(sembol)|\(aralik ?? "")" }
    private var aktifCevirici: SKGrafikCevirici { cevirici ?? kendiCevirici }

    var body: some View {
        grafik
            .frame(height: normalize(240))
            .overlay { bantKatmani }
            .overlay(alignment: .topLeading) {
                SKGrafikCanlilikKatmani(sembol: sembol, mumVar: !mumlar.isEmpty, not: yuklemeNotu, cizimYok: cizimYok,
                                        cevrimdisi: $cevrimdisi)
            }
            .onAppear {
                gorunur = true
                if !grafikHazir { DispatchQueue.main.async { grafikHazir = true } }
            }
            .onDisappear { gorunur = false }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
            .task(id: "\(anahtar)|\(etkin)|\(uyandirma)") {
                guard etkin else { return }
                await IstekGeriCekilme.kos(
                    etkin: { etkin },
                    getir: { await yukle() },
                    uyu: { try await Task.sleep(for: .seconds($0)) })
            }
            .onChange(of: bantlar) { _, _ in Task { await bantlariOlc() } }
            .onReceive(RealTimeCenter.shared.service.statePublisher
                .removeDuplicates()
                .receive(on: DispatchQueue.main)) { s in
                guard s != sonSoket else { return }
                let baglandi = s == .connected
                sonSoket = s
                if baglandi, etkin, mumlar.isEmpty, yuklemeNotu != .hesapGerekli { uyandirma += 1 }
            }
            .onReceive(RealTimeCenter.shared.service.marketPriceUpdates
                .throttle(for: .seconds(SKFiyatGrafigi.tikAraligi), scheduler: DispatchQueue.main, latest: true)) { fiyatlar in
                guard gorunur, yukluAnahtar == anahtar, let sn = aralik.flatMap(SKTrainGrafikSunum.aralikSaniye) else { return }
                guard let f = fiyatlar.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == sembol })?.value, f > 0 else { return }
                tikUygula(f, aralikSn: sn)
            }
    }

    @ViewBuilder private var grafik: some View {
        if grafikHazir, let aralik {
            let renk = SKTrainGrafikSunum.renkler(cevrimdisi: cevrimdisi, veri: SKTemaHex.veri, zarar: SKTemaHex.zarar,
                                                  soluk: SKGrafikCanlilikKatmani.solukRenk)
            TradingChart(candles: mumlar, symbol: sembol, interval: aralik, dil: AppLocale.paraDili,
                         fiyatCizgileri: cizgiler,
                         cizimHatasi: { cizimYok = true },
                         cevirici: aktifCevirici,
                         fiyatEkseniOlceklenir: false,
                         seriTuru: .mum(yukselenHex: renk.yukselen, dusenHex: renk.dusen),
                         hacim: hacim ? TradingChart.Hacim(
                            yuksekHex: renk.yukselen, dusukHex: SKTemaHex.soluk, ortalama: ortalamaHacim,
                            ortalamaHex: cevrimdisi ? renk.yukselen : SKTemaHex.amber,
                            ortalamaBaslik: AppLocale.t("sk.train.etiket.ortalama", value: "AVG")) : nil,
                         olcekDegisti: bantlar.isEmpty ? nil : { Task { await bantlariOlc() } })
        } else {
            Color.clear
        }
    }

    /// Bantlar mumların ARKASINDA görünmez (WKWebView üstte çizer) → üstte, yarı
    /// saydam dolgu; fiyat ekseni şeridine taşmaz. OFFLINE örtüsü bunun üstünde.
    private var bantKatmani: some View {
        GeometryReader { geo in
            ForEach(bantlar) { b in
                if let k = bantKonumlari[b.id],
                   let kes = SKTrainGrafikSunum.kirp(k, yukseklik: geo.size.height) {
                    Rectangle()
                        .fill(Color(hex: b.renkHex).opacity(b.dolguOpakligi))
                        .frame(width: max(0, geo.size.width - eksenGenisligi), height: kes.yukseklik)
                        .offset(y: kes.y)
                }
            }
        }
        .allowsHitTesting(false)
    }

    /// Her bandın iki kenarı grafik motorunun ölçeğinden (`priceToCoordinate`).
    @MainActor private func bantlariOlc() async {
        guard !bantlar.isEmpty else {
            if !bantKonumlari.isEmpty { bantKonumlari = [:] }
            return
        }
        var yeni: [String: SKTrainGrafikSunum.Konum] = [:]
        for b in bantlar {
            guard let y1 = await aktifCevirici.y(b.ust), let y2 = await aktifCevirici.y(b.alt) else { continue }
            yeni[b.id] = SKTrainGrafikSunum.konum(y1, y2)
        }
        if let g = await aktifCevirici.eksenGenisligi(), g != eksenGenisligi { eksenGenisligi = g }
        if yeni != bantKonumlari { bantKonumlari = yeni }
    }

    private func yukle() async -> IstekGeriCekilme.Sonuc {
        guard let aralik else {
            yuklemeNotu = .kaynakYok
            return .kalici
        }
        guard SKPiyasaServisi.ortak.baglanabilir else {
            yuklemeNotu = SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi
            return .kalici
        }
        let istenen = anahtar
        do {
            let ham = try await SKPiyasaServisi.ortak.klines(sembol: sembol, aralik: aralik, limit: Self.mumSayisi)
            let yeni: [Candle] = ham.compactMap { m in
                guard let s = SKTrainGrafikSunum.mum(acilisMs: m.openTime, open: m.open, high: m.high, low: m.low,
                                                     close: m.close, hacim: m.volume, kapanisMs: m.closeTime) else { return nil }
                return Candle(openTime: s.acilis, open: s.open, high: s.high, low: s.low, close: s.close,
                              volume: s.hacim, quoteVolume: 0, closeTime: s.kapanis, takerBuyQuoteVolume: 0)
            }
            guard istenen == anahtar else { return .dolu }
            // Boş yanıt aynı piyasanın son görülen mumlarını silmez (soluk durur).
            if !yeni.isEmpty || yukluAnahtar != anahtar { mumlar = yeni }
            yukluAnahtar = anahtar
            if let son = yeni.last {
                // Oluşan mumun kapanış anı gelecekte olabilir → son GÖRÜLEN an şimdi değil, kaynağınki.
                SKGrafikSonNokta.ortak.yaz(sembol, fiyat: son.close,
                                           an: min(son.closeTime, Date().timeIntervalSince1970))
            }
            yuklemeNotu = yeni.isEmpty ? .kaynakYok : nil
            return yeni.isEmpty ? .bos : .dolu
        } catch {
            if yukluAnahtar != anahtar { mumlar = [] }
            let not = SKTerminalHatasi.sinifla(error)
            yuklemeNotu = not
            if let api = error as? APIError, case .server(let status, _) = api, status == 429 { return .sinirli }
            return not == .hesapGerekli ? .kalici : .hata
        }
    }

    private func tikUygula(_ fiyat: Double, aralikSn: Double) {
        let simdi = Date().timeIntervalSince1970
        SKGrafikSonNokta.ortak.yaz(sembol, fiyat: fiyat, an: simdi)
        let son = mumlar.last.map {
            SKTrainGrafikSunum.Mum(acilis: $0.openTime, open: $0.open, high: $0.high, low: $0.low, close: $0.close,
                                   hacim: $0.volume, kapanis: $0.closeTime)
        }
        switch SKTrainGrafikSunum.tik(son: son, fiyat: fiyat, simdi: simdi, aralikSn: aralikSn) {
        case .guncelle(let m):
            mumlar[mumlar.count - 1] = Candle(openTime: m.acilis, open: m.open, high: m.high, low: m.low, close: m.close,
                                              volume: m.hacim, quoteVolume: 0, closeTime: m.kapanis, takerBuyQuoteVolume: 0)
        case .yeniMum(let m):
            mumlar.append(Candle(openTime: m.acilis, open: m.open, high: m.high, low: m.low, close: m.close,
                                 volume: m.hacim, quoteVolume: 0, closeTime: m.kapanis, takerBuyQuoteVolume: 0))
            if mumlar.count > Self.mumSayisi { mumlar.removeFirst(mumlar.count - Self.mumSayisi) }
            // Kapanan mum sunucunun kesin değerine otursun (hacim dahil).
            uyandirma += 1
        case .yok:
            break
        }
    }
}

// MARK: - Saf sunum (swiftc fikstürü: `sk_train_grafik_544_guard`)

// TRAIN-GRAFIK-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation kullanır: nöbet onu kesip `swiftc` ile
// derler ve davranışı fikstürlere karşı koşar. SwiftUI / LWC türü girmez.
enum SKTrainGrafikSunum {
    struct Mum: Equatable {
        let acilis: Double
        let open: Double
        let high: Double
        let low: Double
        let close: Double
        let hacim: Double
        let kapanis: Double
    }

    enum Tik: Equatable {
        /// Aynı aralık: kapanış + fitil güncellenir, hacim sunucunun son değeri kalır.
        case guncelle(Mum)
        /// Yeni aralık: oluşan mum açılır (hacim 0 — sunucu okuması gelene dek), geçmiş yeniden istenir.
        case yeniMum(Mum)
        /// Geçmiş yok ya da tik eski/bozuk: grafik uydurma mum açmaz.
        case yok
    }

    struct Konum: Equatable {
        let y: Double
        let yukseklik: Double
    }

    /// Dersin `IV` sabiti → Server `/market/klines` aralığı. Yalnız `<n><m|h|d|w>`
    /// biçimi; başka bir şey (boş, sayı, «1M» ay) → `nil` (istek kurulmaz).
    static func aralik(_ deger: String?) -> String? {
        guard let d = deger, aralikSaniye(d) != nil else { return nil }
        return d
    }

    /// «15m» → 900 · «5m» → 300 · «1h» → 3600 · «1d» · «1w». Ay («1M») sabit
    /// süresiz → `nil`.
    static func aralikSaniye(_ a: String) -> Double? {
        guard a.count >= 2, let birim = a.last, let n = Int(a.dropLast()), n > 0 else { return nil }
        switch birim {
        case "m": return Double(n) * 60
        case "h": return Double(n) * 3600
        case "d": return Double(n) * 86_400
        case "w": return Double(n) * 604_800
        default: return nil
        }
    }

    /// Server mumu (ms) → grafik mumu (s). Sonlu olmayan ya da fitili gövdeyi
    /// kapsamayan mum düşer (uydurma düzeltme yok).
    static func mum(acilisMs: Double, open: Double, high: Double, low: Double, close: Double,
                    hacim: Double, kapanisMs: Double) -> Mum? {
        let v = [acilisMs, open, high, low, close, hacim, kapanisMs]
        guard v.allSatisfy(\.isFinite), hacim >= 0, low > 0,
              high >= max(open, close), low <= min(open, close) else { return nil }
        return Mum(acilis: acilisMs / 1000, open: open, high: high, low: low, close: close,
                   hacim: hacim, kapanis: kapanisMs / 1000)
    }

    /// Canlı tik: oluşan mumun aralığındaysa onu günceller, sonraki aralıktaysa
    /// yeni mum açar. Geçmiş yokken ya da tik son mumdan ESKİyse hiçbir şey.
    static func tik(son: Mum?, fiyat: Double, simdi: Double, aralikSn: Double) -> Tik {
        guard let son, fiyat.isFinite, fiyat > 0, aralikSn > 0, simdi >= son.acilis else { return .yok }
        if simdi < son.acilis + aralikSn {
            return .guncelle(Mum(acilis: son.acilis, open: son.open, high: max(son.high, fiyat), low: min(son.low, fiyat),
                                 close: fiyat, hacim: son.hacim, kapanis: son.kapanis))
        }
        let bas = floor(simdi / aralikSn) * aralikSn
        return .yeniMum(Mum(acilis: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                            hacim: 0, kapanis: bas + aralikSn - 0.001))
    }

    /// İki kenarın y'si → üst y + yükseklik (sıra fark etmez; en az 1 pt).
    static func konum(_ y1: Double, _ y2: Double) -> Konum {
        Konum(y: min(y1, y2), yukseklik: max(1, abs(y1 - y2)))
    }

    /// Grafik alanına kırp; tümüyle dışarıdaysa `nil` (bant çizilmez).
    static func kirp(_ k: Konum, yukseklik h: Double) -> Konum? {
        let ust = max(0, k.y), alt = min(h, k.y + k.yukseklik)
        guard h > 0, alt > ust else { return nil }
        return Konum(y: ust, yukseklik: alt - ust)
    }

    /// Mum renkleri: yükselen veri · düşen zarar; OFFLINE ikisi de soluk (KARAR 97).
    static func renkler(cevrimdisi: Bool, veri: String, zarar: String, soluk: String) -> (yukselen: String, dusen: String) {
        cevrimdisi ? (soluk, soluk) : (veri, zarar)
    }

}
// TRAIN-GRAFIK-SAF:SON

extension SKTrainGrafikSunum {
    /// Dersin sabitlerinden `IV` (Server ders detayı).
    static func aralik(_ sabitler: [String: SKTrainDersSabitiDTO]) -> String? {
        guard case .metin(let s) = sabitler["IV"]?.deger ?? .yok else { return nil }
        return aralik(s)
    }
}
