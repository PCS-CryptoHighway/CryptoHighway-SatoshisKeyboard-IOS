//
//  SKFiyatGrafigi.swift
//  CryptoHighway · Satoshi's Keyboard · fiyat grafiği (M1-D I-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `TradingChart` (LightweightChartsIOS, WKWebView) sarmalı, 240 pt (yerleşim
//  B; taslağın 282 px iç yüksekliği taslak kusuru, not §2). Açılışta
//  `GET /market/chart?symbol=BTC&interval=1m` (Redis tik geçmişi, ≤ 2 saat),
//  sonra canlı tik `updateLast` ile — **≤ 4 Hz** (250 ms `throttle`, not §6).
//
//  ═══ FİYAT ÇİZGİLERİ ═════════════════════════════════════════════════════
//  ENTRY düz · LIQ + TP kesik · SL + TRAIL noktalı (ⓘ terminal.chart ile
//  aynı). I-b: emir formundaki TP/SL/TRAIL önizlemesi (girildiği an çizilir);
//  I-c: açık pozisyonun ENTRY/LIQ/TRAIL'i.
//
//  ═══ UYKU (not §6) ═══════════════════════════════════════════════════════
//  Sekme dışında (`onDisappear`) tik beslemesi kesilir; geri gelince
//  (`onAppear`) geçmiş yeniden çekilir — WKWebView boşa çizmez.
//
//  ═══ DÜRÜSTLÜK ════════════════════════════════════════════════════════════
//  Geçmiş yoksa (sunucu/oturum yok) grafik boş kalır ve tek satır söyler;
//  canlı tik gelmiyorsa son mum durur — uydurma nokta yok (FK6JTC1W).
//

import Combine
import FirebaseAuth
import SwiftUI

struct SKFiyatGrafigi: View {
    let sembol: String
    var cizgiler: [SKFiyatCizgisi] = []

    @State private var mumlar: [Candle] = []
    @State private var gorunur = false
    @State private var yuklemeNotu: SKTerminalHatasi?
    @State private var yukluSembol = ""
    /// E2E 09-28 C5: ilk `GET /market/chart` düşünce (açılış yarışı: oturum/HTTP
    /// henüz hazır değil) grafik boş kalıyor, yalnız kaydırıp geri gelince
    /// (`onAppear`) doluyordu. Düşen yükleme görünürken geri çekilmeyle yeniden
    /// denenir; soket bağlanınca boş grafik yeniden ister.
    @State private var denemeSayaci = 0
    static let yenidenDenemeSn: [Double] = [2, 4, 8, 15, 30]

    /// Canlı tikin grafiğe iniş kadansı (not §6: ≤ 4 Hz).
    static let tikAraligi: TimeInterval = 0.25

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            TradingChart(candles: mumlar, symbol: sembol, interval: "1m",
                         tintHex: SKTemaHex.veri, fiyatCizgileri: cizgiler)
                .frame(height: normalize(240))
            if mumlar.isEmpty, let n = yuklemeNotu {
                SKYuzeyDurumu(metin: AppLocale.t(n.metinAnahtari))
                    .padding(normalize(8))
            }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .task(id: "\(sembol)|\(gorunur)|\(denemeSayaci)") {
            guard gorunur else { return }
            await yukle()
            // C5: düştüyse bekleyip yeniden dene (görünürken; task id değişince eskisi düşer).
            guard mumlar.isEmpty, yuklemeNotu != nil, yuklemeNotu != .hesapGerekli else { return }
            let bekle = Self.yenidenDenemeSn[min(denemeSayaci, Self.yenidenDenemeSn.count - 1)]
            try? await Task.sleep(for: .seconds(bekle))
            guard !Task.isCancelled, gorunur else { return }
            denemeSayaci += 1
        }
        .onReceive(RealTimeCenter.shared.service.statePublisher
            .removeDuplicates()
            .receive(on: DispatchQueue.main)) { s in
            // C5: sunucu döndü — boş grafik hemen yeniden ister (geri çekilmeyi beklemez).
            if s == .connected, gorunur, mumlar.isEmpty { denemeSayaci += 1 }
        }
        .onReceive(RealTimeCenter.shared.service.marketPriceUpdates
            .throttle(for: .seconds(Self.tikAraligi), scheduler: DispatchQueue.main, latest: true)) { fiyatlar in
            guard gorunur, yukluSembol == sembol else { return }
            guard let f = fiyatlar.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == sembol })?.value, f > 0 else { return }
            sonMumuGuncelle(f)
        }
    }

    private func yukle() async {
        guard Auth.auth().currentUser != nil, APIConfig.adres != nil else {
            yuklemeNotu = .hesapGerekli
            return
        }
        do {
            let token = try await ilkDeger(FirebaseAuthService.shared.getTokenAsync())
            let yanit = try await ilkDeger(MarketService.shared.getChart(symbol: sembol, interval: "1m", bearerToken: token))
            mumlar = yanit.data.compactMap { nokta in
                guard nokta.count >= 2 else { return nil }
                let ts = nokta[0] / 1000.0, fiyat = nokta[1]
                return Candle(openTime: ts, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                              volume: 0, quoteVolume: 0, closeTime: ts, takerBuyQuoteVolume: 0)
            }
            yukluSembol = sembol
            yuklemeNotu = mumlar.isEmpty ? .kaynakYok : nil
        } catch {
            mumlar = []
            yuklemeNotu = SKTerminalHatasi.sinifla(error)
        }
    }

    /// Aynı dakika: son mumun kapanışı; yeni dakika: yeni mum (1m dilimi).
    private func sonMumuGuncelle(_ fiyat: Double) {
        let simdi = Date().timeIntervalSince1970
        if let son = mumlar.last, simdi - son.openTime < 60 {
            mumlar[mumlar.count - 1] = Candle(openTime: son.openTime, open: son.open,
                                              high: max(son.high, fiyat), low: min(son.low, fiyat), close: fiyat,
                                              volume: 0, quoteVolume: 0, closeTime: simdi, takerBuyQuoteVolume: 0)
        } else {
            let bas = floor(simdi / 60) * 60
            mumlar.append(Candle(openTime: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat,
                                 volume: 0, quoteVolume: 0, closeTime: simdi, takerBuyQuoteVolume: 0))
            if mumlar.count > 400 { mumlar.removeFirst(mumlar.count - 400) }
        }
    }

    private func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        throw URLError(.cannotParseResponse)
    }
}
